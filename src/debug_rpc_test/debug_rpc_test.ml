open Lwt_expect

module Foo_command = struct
  let type_ = "foo"

  module Arguments = struct
    type t = {
      foo : string;
    }
    [@@deriving yojson]
  end

  module Result = struct
    type t = {
      bar : string;
    }
    [@@deriving yojson]
  end
end

module Null_command = struct
  let type_ = "null"

  module Arguments = struct
    type t = unit
    [@@deriving yojson]
  end

  module Result = struct
    type t = unit
    [@@deriving yojson]
  end
end

module Int_event = struct
  let type_ = "int"

  module Payload = struct
    type t = int
    [@@deriving yojson]
  end
end

let create_rpc_pair () =
  let (server_in, client_out) = Lwt_unix.pipe () in
  let (client_in, server_out) = Lwt_unix.pipe () in
  let client_rpc = Debug_rpc.create ~in_:(client_in |> Lwt_io.of_fd ~mode:Lwt_io.input) ~out:(client_out |> Lwt_io.of_fd ~mode:Lwt_io.output) () in
  let server_rpc = Debug_rpc.create ~in_:(server_in |> Lwt_io.of_fd ~mode:Lwt_io.input) ~out:(server_out |> Lwt_io.of_fd ~mode:Lwt_io.output) () in
  client_rpc, server_rpc

let lwt_reporter () =
  let buf_fmt ~like =
    let b = Buffer.create 512 in
    Fmt.with_buffer ~like b,
    fun () -> let m = Buffer.contents b in Buffer.reset b; m
  in
  let app, app_flush = buf_fmt ~like:Fmt.stdout in
  let dst, dst_flush = buf_fmt ~like:Fmt.stderr in
  let reporter = Logs_fmt.reporter ~app ~dst () in
  let report src level ~over k msgf =
    let k () =
      let write () = match level with
      | Logs.App -> Lwt_io.write Lwt_io.stdout (app_flush ())
      | _ -> Lwt_io.write Lwt_io.stderr (dst_flush ())
      in
      let unblock () = over (); Lwt.return_unit in
      Lwt.finalize write unblock |> Lwt.ignore_result;
      k ()
    in
    reporter.Logs.report src level ~over:(fun () -> ()) k msgf;
  in
  { Logs.report = report }

let%expect_test "exec_command" =
  let client_rpc, server_rpc = create_rpc_pair () in
  let handle_foo_command (arg : Foo_command.Arguments.t) =
    Format.printf "foo: %s\n" arg.foo;
    Lwt.return Foo_command.Result.{bar = "2000"}
  in
  Debug_rpc.set_command_handler server_rpc (module Foo_command) handle_foo_command;
  Lwt.async (fun () -> (
    Debug_rpc.start server_rpc
  ));
  Lwt.async (fun () -> (
    Debug_rpc.start client_rpc
  ));
  let%lwt res = Debug_rpc.exec_command client_rpc (module Foo_command) Foo_command.Arguments.{foo = "1000"} in
  Format.printf "bar: %s\n" res.bar;
  [%expect {|
    foo: 1000
    bar: 2000 |}];
  Lwt.return ()

let%expect_test "cancellation of a command in progress" =
  let client_rpc, server_rpc = create_rpc_pair () in
  (* Cancelled once handled, not while queued *)
  let started, start = Lwt.wait () in
  let handle_null_command (_arg : Null_command.Arguments.t) =
    Format.printf "server: handling\n";
    Lwt.wakeup start ();
    Lwt.catch (fun () -> (
      let%lwt () = Lwt_unix.sleep 1.0 in
      Format.printf "server: handled\n";
      Lwt.return ()
    )) (fun err -> (
      let () = match err with
      | Lwt.Canceled -> Format.printf "server: cancelled\n"
      | _ -> Format.printf "server: failed\n";
      in
      Lwt.return ()
    ));
  in
  Debug_rpc.set_command_handler server_rpc (module Null_command) handle_null_command;
  Lwt.async (fun () -> (
    Debug_rpc.start server_rpc
  ));
  Lwt.async (fun () -> (
    Debug_rpc.start client_rpc
  ));
  Format.printf "client: request sent\n";
  let p = Debug_rpc.exec_command client_rpc (module Null_command) () in
  Lwt.async (fun () -> (
    let%lwt () = started in
    Lwt.cancel p;
    Lwt.return ();
  ));
  let%lwt () =
    try%lwt Lwt.map ignore p with Lwt.Canceled -> (
      Format.printf "client: cancelled\n";
      Lwt.return ()
    )
  in
  [%expect {|
    client: request sent
    server: handling
    server: cancelled
    client: cancelled |}];
  Lwt.return ()

let%expect_test "cancellation of a queued request" =
  let client_rpc, server_rpc = create_rpc_pair () in
  let lock, release_lock = Lwt.wait () in
  let handle_foo_command (arg : Foo_command.Arguments.t) =
    Format.printf "server: handling %s\n" arg.foo;
    let%lwt () = lock in
    Format.printf "server: handled %s\n" arg.foo;
    Lwt.return Foo_command.Result.{bar = arg.foo}
  in
  Debug_rpc.set_command_handler server_rpc (module Foo_command) handle_foo_command;
  Lwt.async (fun () -> (
    Debug_rpc.start server_rpc
  ));
  Lwt.async (fun () -> (
    Debug_rpc.start client_rpc
  ));
  let exec foo = Debug_rpc.exec_command client_rpc (module Foo_command) Foo_command.Arguments.{foo} in
  (* The first request is pending until lock is released, so the others are queued *)
  let first = exec "first" in
  let second = exec "second" in
  let third = exec "third" in
  let%lwt () = Lwt.pause () in
  Lwt.cancel second;
  let%lwt () =
    try%lwt Lwt.map ignore second with Lwt.Canceled -> (
      Format.printf "client: second cancelled\n";
      Lwt.return ()
    )
  in
  Lwt.wakeup release_lock ();
  (* Once the third request is answered, the second one should have been skipped *)
  let%lwt first = first in
  let%lwt third = third in
  Format.printf "client: responses %s, %s\n" first.bar third.bar;
  [%expect {|
    server: handling first
    client: second cancelled
    server: handled first
    server: handling third
    server: handled third
    client: responses first, third |}];
  Lwt.return ()

let%expect_test "send_event" =
  let client_rpc, server_rpc = create_rpc_pair () in
  Lwt.async (fun () -> (
    Debug_rpc.start server_rpc
  ));
  Lwt.async (fun () -> (
    Debug_rpc.start client_rpc
  ));
  Lwt.async (fun () -> (
    let%lwt () = Debug_rpc.send_event client_rpc (module Int_event) 1 in
    let%lwt () = Debug_rpc.send_event client_rpc (module Int_event) 2 in
    let%lwt () = Debug_rpc.send_event client_rpc (module Int_event) 3 in
    let%lwt () = Lwt_unix.sleep 0.0 in
    let%lwt () = Debug_rpc.send_event client_rpc (module Int_event) 4 in
    Lwt.return ()
  ));
  let int_e = Debug_rpc.event server_rpc (module Int_event) |> Lwt_react.E.to_stream in
  let%lwt i = Lwt_stream.next int_e in
  Format.printf "%d\n" i;
  let%lwt i = Lwt_stream.next int_e in
  Format.printf "%d\n" i;
  let%lwt i = Lwt_stream.next int_e in
  Format.printf "%d\n" i;
  let%lwt () = Lwt_unix.sleep 0.0 in
  let%lwt i = Lwt_stream.next int_e in
  Format.printf "%d\n" i;
  [%expect {|
    1
    2
    3
    4 |}];
  Lwt.return ()

(* Regression test for the [RestartArguments] schema hack in
   scripts/gen_protocol.js. A `restart` request carries the updated launch /
   attach configuration in its `arguments` field. If the hack fails to enrich
   the referenced [RestartArguments] definition, the generator falls back to
   [Empty_dict.t], whose [of_yojson] only accepts `{}` — so any real restart
   payload fails to deserialize. This test round-trips such a payload and thus
   fails (Error) against the buggy generator and passes against the fixed one. *)
let%expect_test "restart request preserves its arguments payload" =
  let open Debug_protocol.Restart_command in
  let json = Yojson.Safe.from_string {|{ "arguments": { "noDebug": true } }|} in
  (match Arguments.of_yojson json with
   | Ok args -> Format.printf "%s\n" (Yojson.Safe.to_string (Arguments.to_yojson args))
   | Error e -> Format.printf "ERROR: %s\n" e);
  [%expect {| {"arguments":{"noDebug":true}} |}];
  Lwt.return ()
