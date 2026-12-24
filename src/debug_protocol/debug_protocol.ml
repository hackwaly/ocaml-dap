(** The Debug Adapter Protocol defines the protocol used between an editor or IDE and a debugger or runtime. *)
(* Auto-generated from json schema. Do not edit manually. *)

open Util

include Debug_protocol_types

module Protocol_message = struct
  module Type = struct
    (** Message type. *)
    type t =
      | Request [@name "request"]
      | Response [@name "response"]
      | Event [@name "event"]
      | Custom of string

    let of_yojson = function
      | `String "request" -> Ok Request
      | `String "response" -> Ok Response
      | `String "event" -> Ok Event
      | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | Request -> `String "request"
      | Response -> `String "response"
      | Event -> `String "event"
      | Custom str -> `String str
  end

  (** Base class of requests, responses, and events. *)
  type t = {
    seq : int; (** Sequence number of the message (also known as message ID). The `seq` for the first message sent by a client or debug adapter is 1, and for each subsequent message is 1 greater than the previous message sent by that actor. `seq` can be used to order requests, responses, and events, and to associate requests with their corresponding responses. For protocol messages of type `request` the sequence number can be used to cancel the request. *)
    type_ : Type.t [@key "type"]; (** Message type. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Request = struct
  module Type = struct
    type t =
      | Request [@name "request"]

    let of_yojson = function
      | `String "request" -> Ok Request
      | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | Request -> `String "request"

  end

  type t = {
    seq : int; (** Sequence number of the message (also known as message ID). The `seq` for the first message sent by a client or debug adapter is 1, and for each subsequent message is 1 greater than the previous message sent by that actor. `seq` can be used to order requests, responses, and events, and to associate requests with their corresponding responses. For protocol messages of type `request` the sequence number can be used to cancel the request. *)
    type_ : Type.t [@key "type"];
    command : string; (** The command to execute. *)
    arguments : Yojson.Safe.t [@default `Assoc []]; (** Object containing arguments for the command. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Event = struct
  module Type = struct
    type t =
      | Event [@name "event"]

    let of_yojson = function
      | `String "event" -> Ok Event
      | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | Event -> `String "event"

  end

  type t = {
    seq : int; (** Sequence number of the message (also known as message ID). The `seq` for the first message sent by a client or debug adapter is 1, and for each subsequent message is 1 greater than the previous message sent by that actor. `seq` can be used to order requests, responses, and events, and to associate requests with their corresponding responses. For protocol messages of type `request` the sequence number can be used to cancel the request. *)
    type_ : Type.t [@key "type"];
    event : string; (** Type of event. *)
    body : Yojson.Safe.t [@default `Assoc []]; (** Event-specific information. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Response = struct
  module Type = struct
    type t =
      | Response [@name "response"]

    let of_yojson = function
      | `String "response" -> Ok Response
      | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | Response -> `String "response"

  end

  module Message = struct
    (** Contains the raw error in short form if `success` is false.
    This raw error might be interpreted by the client and is not shown in the UI.
    Some predefined values exist. *)
    type t =
      | Cancelled [@name "cancelled"]
      | Not_stopped [@name "notStopped"]
      | Custom of string

    let of_yojson = function
      | `String "cancelled" -> Ok Cancelled
      | `String "notStopped" -> Ok Not_stopped
      | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | Cancelled -> `String "cancelled"
      | Not_stopped -> `String "notStopped"
      | Custom str -> `String str
  end

  type t = {
    seq : int; (** Sequence number of the message (also known as message ID). The `seq` for the first message sent by a client or debug adapter is 1, and for each subsequent message is 1 greater than the previous message sent by that actor. `seq` can be used to order requests, responses, and events, and to associate requests with their corresponding responses. For protocol messages of type `request` the sequence number can be used to cancel the request. *)
    type_ : Type.t [@key "type"];
    request_seq : int; (** Sequence number of the corresponding request. *)
    success : bool; (** Outcome of the request.
    If true, the request was successful and the `body` attribute may contain the result of the request.
    If the value is false, the attribute `message` contains the error in short form and the `body` may contain additional information (see `ErrorResponse.body.error`). *)
    command : string; (** The command requested. *)
    message : Message.t option [@yojson.default None]; (** Contains the raw error in short form if `success` is false.
    This raw error might be interpreted by the client and is not shown in the UI.
    Some predefined values exist. *)
    body : Yojson.Safe.t [@default `Assoc []]; (** Contains request result if success is true and error details if success is false. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Message = struct
  module Variables = struct
    (** An object used as a dictionary for looking up the variables in the format string. *)
    type t = String_dict.t
    [@@deriving yojson]
  end

  (** A structured message object. Used to return errors from requests. *)
  type t = {
    id : int; (** Unique (within a debug adapter implementation) identifier for the message. The purpose of these error IDs is to help extension authors that have the requirement that every user visible error message needs a corresponding error number, so that users or customer support can find information about the specific error more easily. *)
    format : string; (** A format string for the message. Embedded variables have the form `\{name\}`.
    If variable name starts with an underscore character, the variable does not contain user data (PII) and can be safely used for telemetry purposes. *)
    variables : Variables.t option [@yojson.default None]; (** An object used as a dictionary for looking up the variables in the format string. *)
    send_telemetry : bool option [@key "sendTelemetry"] [@yojson.default None]; (** If true send to telemetry. *)
    show_user : bool option [@key "showUser"] [@yojson.default None]; (** If true show user. *)
    url : string option [@yojson.default None]; (** A url where additional information about this message can be found. *)
    url_label : string option [@key "urlLabel"] [@yojson.default None]; (** A label that is presented to the user as the UI for opening the url. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Error_response = struct
  module Body = struct
    type t = {
      error : Message.t option [@yojson.default None]; (** A structured error message. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  type t = {
    seq : int; (** Sequence number of the message (also known as message ID). The `seq` for the first message sent by a client or debug adapter is 1, and for each subsequent message is 1 greater than the previous message sent by that actor. `seq` can be used to order requests, responses, and events, and to associate requests with their corresponding responses. For protocol messages of type `request` the sequence number can be used to cancel the request. *)
    type_ : Response.Type.t [@key "type"];
    request_seq : int; (** Sequence number of the corresponding request. *)
    success : bool; (** Outcome of the request.
    If true, the request was successful and the `body` attribute may contain the result of the request.
    If the value is false, the attribute `message` contains the error in short form and the `body` may contain additional information (see `ErrorResponse.body.error`). *)
    command : string; (** The command requested. *)
    message : Response.Message.t option [@yojson.default None]; (** Contains the raw error in short form if `success` is false.
    This raw error might be interpreted by the client and is not shown in the UI.
    Some predefined values exist. *)
    body : Body.t;
  }
  [@@deriving make, yojson {strict = false}]
end

module Exception_breakpoints_filter = struct
  (** An `ExceptionBreakpointsFilter` is shown in the UI as an filter option for configuring how exceptions are dealt with. *)
  type t = {
    filter : string; (** The internal ID of the filter option. This value is passed to the `setExceptionBreakpoints` request. *)
    label : string; (** The name of the filter option. This is shown in the UI. *)
    description : string option [@yojson.default None]; (** A help text providing additional information about the exception filter. This string is typically shown as a hover and can be translated. *)
    default : bool option [@yojson.default None]; (** Initial value of the filter option. If not specified a value false is assumed. *)
    supports_condition : bool option [@key "supportsCondition"] [@yojson.default None]; (** Controls whether a condition can be specified for this filter option. If false or missing, a condition can not be set. *)
    condition_description : string option [@key "conditionDescription"] [@yojson.default None]; (** A help text providing information about the condition. This string is shown as the placeholder text for a text box and can be translated. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Column_descriptor = struct
  module Type = struct
    (** Datatype of values in this column. Defaults to `string` if not specified. *)
    type t =
      | String [@name "string"]
      | Number [@name "number"]
      | Boolean [@name "boolean"]
      | Unix_timestamp_utc [@name "unixTimestampUTC"]

    let of_yojson = function
      | `String "string" -> Ok String
      | `String "number" -> Ok Number
      | `String "boolean" -> Ok Boolean
      | `String "unixTimestampUTC" -> Ok Unix_timestamp_utc
      | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | String -> `String "string"
      | Number -> `String "number"
      | Boolean -> `String "boolean"
      | Unix_timestamp_utc -> `String "unixTimestampUTC"

  end

  (** A `ColumnDescriptor` specifies what module attribute to show in a column of the modules view, how to format it,
  and what the column's label should be.
  It is only used if the underlying UI actually supports this level of customization. *)
  type t = {
    attribute_name : string [@key "attributeName"]; (** Name of the attribute rendered in this column. *)
    label : string; (** Header UI label of column. *)
    format : string option [@yojson.default None]; (** Format to use for the rendered values in this column. TBD how the format strings looks like. *)
    type_ : Type.t option [@key "type"] [@yojson.default None]; (** Datatype of values in this column. Defaults to `string` if not specified. *)
    width : int option [@yojson.default None]; (** Width of this column in characters (hint only). *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Checksum_algorithm = struct
  (** Names of checksum algorithms that may be supported by a debug adapter. *)
  type t =
    | MD5
    | SHA1
    | SHA256
    | Timestamp [@name "timestamp"]

  let of_yojson = function
    | `String "MD5" -> Ok MD5
    | `String "SHA1" -> Ok SHA1
    | `String "SHA256" -> Ok SHA256
    | `String "timestamp" -> Ok Timestamp
    | _ -> Error (print_exn_at_loc [%here])

  let to_yojson = function
    | MD5 -> `String "MD5"
    | SHA1 -> `String "SHA1"
    | SHA256 -> `String "SHA256"
    | Timestamp -> `String "timestamp"

end

module Breakpoint_mode_applicability = struct
  (** Describes one or more type of breakpoint a `BreakpointMode` applies to. This is a non-exhaustive enumeration and may expand as future breakpoint types are added. *)
  type t =
    | Source [@name "source"]
    | Exception [@name "exception"]
    | Data [@name "data"]
    | Instruction [@name "instruction"]
    | Custom of string

  let of_yojson = function
    | `String "source" -> Ok Source
    | `String "exception" -> Ok Exception
    | `String "data" -> Ok Data
    | `String "instruction" -> Ok Instruction
    | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

  let to_yojson = function
    | Source -> `String "source"
    | Exception -> `String "exception"
    | Data -> `String "data"
    | Instruction -> `String "instruction"
    | Custom str -> `String str
end

module Breakpoint_mode = struct
  (** A `BreakpointMode` is provided as a option when setting breakpoints on sources or instructions. *)
  type t = {
    mode : string; (** The internal ID of the mode. This value is passed to the `setBreakpoints` request. *)
    label : string; (** The name of the breakpoint mode. This is shown in the UI. *)
    description : string option [@yojson.default None]; (** A help text providing additional information about the breakpoint mode. This string is typically shown as a hover and can be translated. *)
    applies_to : Breakpoint_mode_applicability.t list [@key "appliesTo"]; (** Describes one or more type of breakpoint this mode applies to. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Capabilities = struct
  (** Information about the capabilities of a debug adapter. *)
  type t = {
    supports_configuration_done_request : bool option [@key "supportsConfigurationDoneRequest"] [@yojson.default None]; (** The debug adapter supports the `configurationDone` request. *)
    supports_function_breakpoints : bool option [@key "supportsFunctionBreakpoints"] [@yojson.default None]; (** The debug adapter supports function breakpoints. *)
    supports_conditional_breakpoints : bool option [@key "supportsConditionalBreakpoints"] [@yojson.default None]; (** The debug adapter supports conditional breakpoints. *)
    supports_hit_conditional_breakpoints : bool option [@key "supportsHitConditionalBreakpoints"] [@yojson.default None]; (** The debug adapter supports breakpoints that break execution after a specified number of hits. *)
    supports_evaluate_for_hovers : bool option [@key "supportsEvaluateForHovers"] [@yojson.default None]; (** The debug adapter supports a (side effect free) `evaluate` request for data hovers. *)
    exception_breakpoint_filters : Exception_breakpoints_filter.t list option [@key "exceptionBreakpointFilters"] [@yojson.default None]; (** Available exception filter options for the `setExceptionBreakpoints` request. *)
    supports_step_back : bool option [@key "supportsStepBack"] [@yojson.default None]; (** The debug adapter supports stepping back via the `stepBack` and `reverseContinue` requests. *)
    supports_set_variable : bool option [@key "supportsSetVariable"] [@yojson.default None]; (** The debug adapter supports setting a variable to a value. *)
    supports_restart_frame : bool option [@key "supportsRestartFrame"] [@yojson.default None]; (** The debug adapter supports restarting a frame. *)
    supports_goto_targets_request : bool option [@key "supportsGotoTargetsRequest"] [@yojson.default None]; (** The debug adapter supports the `gotoTargets` request. *)
    supports_step_in_targets_request : bool option [@key "supportsStepInTargetsRequest"] [@yojson.default None]; (** The debug adapter supports the `stepInTargets` request. *)
    supports_completions_request : bool option [@key "supportsCompletionsRequest"] [@yojson.default None]; (** The debug adapter supports the `completions` request. *)
    completion_trigger_characters : string list option [@key "completionTriggerCharacters"] [@yojson.default None]; (** The set of characters that should automatically trigger a completion request in a REPL. If not specified, the client should assume the `.` character. The client may trigger additional completion requests on characters such as ones that make up common identifiers, or as otherwise requested by a user. *)
    supports_modules_request : bool option [@key "supportsModulesRequest"] [@yojson.default None]; (** The debug adapter supports the `modules` request. *)
    additional_module_columns : Column_descriptor.t list option [@key "additionalModuleColumns"] [@yojson.default None]; (** The set of additional module information exposed by the debug adapter. *)
    supported_checksum_algorithms : Checksum_algorithm.t list option [@key "supportedChecksumAlgorithms"] [@yojson.default None]; (** Checksum algorithms supported by the debug adapter. *)
    supports_restart_request : bool option [@key "supportsRestartRequest"] [@yojson.default None]; (** The debug adapter supports the `restart` request. In this case a client should not implement `restart` by terminating and relaunching the adapter but by calling the `restart` request. *)
    supports_exception_options : bool option [@key "supportsExceptionOptions"] [@yojson.default None]; (** The debug adapter supports `exceptionOptions` on the `setExceptionBreakpoints` request. *)
    supports_value_formatting_options : bool option [@key "supportsValueFormattingOptions"] [@yojson.default None]; (** The debug adapter supports a `format` attribute on the `stackTrace`, `variables`, and `evaluate` requests. *)
    supports_exception_info_request : bool option [@key "supportsExceptionInfoRequest"] [@yojson.default None]; (** The debug adapter supports the `exceptionInfo` request. *)
    support_terminate_debuggee : bool option [@key "supportTerminateDebuggee"] [@yojson.default None]; (** The debug adapter supports the `terminateDebuggee` attribute on the `disconnect` request. *)
    support_suspend_debuggee : bool option [@key "supportSuspendDebuggee"] [@yojson.default None]; (** The debug adapter supports the `suspendDebuggee` attribute on the `disconnect` request. *)
    supports_delayed_stack_trace_loading : bool option [@key "supportsDelayedStackTraceLoading"] [@yojson.default None]; (** The debug adapter supports the delayed loading of parts of the stack, which requires that both the `startFrame` and `levels` arguments and the `totalFrames` result of the `stackTrace` request are supported. *)
    supports_loaded_sources_request : bool option [@key "supportsLoadedSourcesRequest"] [@yojson.default None]; (** The debug adapter supports the `loadedSources` request. *)
    supports_log_points : bool option [@key "supportsLogPoints"] [@yojson.default None]; (** The debug adapter supports log points by interpreting the `logMessage` attribute of the `SourceBreakpoint`. *)
    supports_terminate_threads_request : bool option [@key "supportsTerminateThreadsRequest"] [@yojson.default None]; (** The debug adapter supports the `terminateThreads` request. *)
    supports_set_expression : bool option [@key "supportsSetExpression"] [@yojson.default None]; (** The debug adapter supports the `setExpression` request. *)
    supports_terminate_request : bool option [@key "supportsTerminateRequest"] [@yojson.default None]; (** The debug adapter supports the `terminate` request. *)
    supports_data_breakpoints : bool option [@key "supportsDataBreakpoints"] [@yojson.default None]; (** The debug adapter supports data breakpoints. *)
    supports_read_memory_request : bool option [@key "supportsReadMemoryRequest"] [@yojson.default None]; (** The debug adapter supports the `readMemory` request. *)
    supports_write_memory_request : bool option [@key "supportsWriteMemoryRequest"] [@yojson.default None]; (** The debug adapter supports the `writeMemory` request. *)
    supports_disassemble_request : bool option [@key "supportsDisassembleRequest"] [@yojson.default None]; (** The debug adapter supports the `disassemble` request. *)
    supports_cancel_request : bool option [@key "supportsCancelRequest"] [@yojson.default None]; (** The debug adapter supports the `cancel` request. *)
    supports_breakpoint_locations_request : bool option [@key "supportsBreakpointLocationsRequest"] [@yojson.default None]; (** The debug adapter supports the `breakpointLocations` request. *)
    supports_clipboard_context : bool option [@key "supportsClipboardContext"] [@yojson.default None]; (** The debug adapter supports the `clipboard` context value in the `evaluate` request. *)
    supports_stepping_granularity : bool option [@key "supportsSteppingGranularity"] [@yojson.default None]; (** The debug adapter supports stepping granularities (argument `granularity`) for the stepping requests. *)
    supports_instruction_breakpoints : bool option [@key "supportsInstructionBreakpoints"] [@yojson.default None]; (** The debug adapter supports adding breakpoints based on instruction references. *)
    supports_exception_filter_options : bool option [@key "supportsExceptionFilterOptions"] [@yojson.default None]; (** The debug adapter supports `filterOptions` as an argument on the `setExceptionBreakpoints` request. *)
    supports_single_thread_execution_requests : bool option [@key "supportsSingleThreadExecutionRequests"] [@yojson.default None]; (** The debug adapter supports the `singleThread` property on the execution requests (`continue`, `next`, `stepIn`, `stepOut`, `reverseContinue`, `stepBack`). *)
    supports_data_breakpoint_bytes : bool option [@key "supportsDataBreakpointBytes"] [@yojson.default None]; (** The debug adapter supports the `asAddress` and `bytes` fields in the `dataBreakpointInfo` request. *)
    breakpoint_modes : Breakpoint_mode.t list option [@key "breakpointModes"] [@yojson.default None]; (** Modes of breakpoints supported by the debug adapter, such as 'hardware' or 'software'. If present, the client may allow the user to select a mode and include it in its `setBreakpoints` request.

    Clients may present the first applicable mode in this array as the 'default' mode in gestures that set breakpoints. *)
    supports_ansistyling : bool option [@key "supportsANSIStyling"] [@yojson.default None]; (** The debug adapter supports ANSI escape sequences in styling of `OutputEvent.output` and `Variable.value` fields. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Module = struct
  (** A Module object represents a row in the modules view.
  The `id` attribute identifies a module in the modules view and is used in a `module` event for identifying a module for adding, updating or deleting.
  The `name` attribute is used to minimally render the module in the UI.

  Additional attributes can be added to the module. They show up in the module view if they have a corresponding `ColumnDescriptor`.

  To avoid an unnecessary proliferation of additional attributes with similar semantics but different names, we recommend to re-use attributes from the 'recommended' list below first, and only introduce new attributes if nothing appropriate could be found. *)
  type t = {
    id : Int_or_string.t; (** Unique identifier for the module. *)
    name : string; (** A name of the module. *)
    path : string option [@yojson.default None]; (** Logical full path to the module. The exact definition is implementation defined, but usually this would be a full path to the on-disk file for the module. *)
    is_optimized : bool option [@key "isOptimized"] [@yojson.default None]; (** True if the module is optimized. *)
    is_user_code : bool option [@key "isUserCode"] [@yojson.default None]; (** True if the module is considered 'user code' by a debugger that supports 'Just My Code'. *)
    version : string option [@yojson.default None]; (** Version of Module. *)
    symbol_status : string option [@key "symbolStatus"] [@yojson.default None]; (** User-understandable description of if symbols were found for the module (ex: 'Symbols Loaded', 'Symbols not found', etc.) *)
    symbol_file_path : string option [@key "symbolFilePath"] [@yojson.default None]; (** Logical full path to the symbol file. The exact definition is implementation defined. *)
    date_time_stamp : string option [@key "dateTimeStamp"] [@yojson.default None]; (** Module created or modified, encoded as a RFC 3339 timestamp. *)
    address_range : string option [@key "addressRange"] [@yojson.default None]; (** Address range covered by this module. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Thread = struct
  (** A Thread *)
  type t = {
    id : int; (** Unique identifier for the thread. *)
    name : string; (** The name of the thread. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Checksum = struct
  (** The checksum of an item calculated by the specified algorithm. *)
  type t = {
    algorithm : Checksum_algorithm.t; (** The algorithm used to calculate this checksum. *)
    checksum : string; (** Value of the checksum, encoded as a hexadecimal value. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Source = struct
  module Presentation_hint = struct
    (** A hint for how to present the source in the UI.
    A value of `deemphasize` can be used to indicate that the source is not available or that it is skipped on stepping. *)
    type t =
      | Normal [@name "normal"]
      | Emphasize [@name "emphasize"]
      | Deemphasize [@name "deemphasize"]

    let of_yojson = function
      | `String "normal" -> Ok Normal
      | `String "emphasize" -> Ok Emphasize
      | `String "deemphasize" -> Ok Deemphasize
      | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | Normal -> `String "normal"
      | Emphasize -> `String "emphasize"
      | Deemphasize -> `String "deemphasize"

  end

  (** A `Source` is a descriptor for source code.
  It is returned from the debug adapter as part of a `StackFrame` and it is used by clients when specifying breakpoints. *)
  type t = {
    name : string option [@yojson.default None]; (** The short name of the source. Every source returned from the debug adapter has a name.
    When sending a source to the debug adapter this name is optional. *)
    path : string option [@yojson.default None]; (** The path of the source to be shown in the UI.
    It is only used to locate and load the content of the source if no `sourceReference` is specified (or its value is 0). *)
    source_reference : int option [@key "sourceReference"] [@yojson.default None]; (** If the value > 0 the contents of the source must be retrieved through the `source` request (even if a path is specified).
    Since a `sourceReference` is only valid for a session, it can not be used to persist a source.
    The value should be less than or equal to 2147483647 (2^31-1). *)
    presentation_hint : Presentation_hint.t option [@key "presentationHint"] [@yojson.default None]; (** A hint for how to present the source in the UI.
    A value of `deemphasize` can be used to indicate that the source is not available or that it is skipped on stepping. *)
    origin : string option [@yojson.default None]; (** The origin of this source. For example, 'internal module', 'inlined content from source map', etc. *)
    sources : t list option [@yojson.default None]; (** A list of sources that are related to this source. These may be the source that generated this source. *)
    adapter_data : Any.t option [@key "adapterData"] [@yojson.default None]; (** Additional data that a debug adapter might want to loop through the client.
    The client should leave the data intact and persist it across sessions. The client should not interpret the data. *)
    checksums : Checksum.t list option [@yojson.default None]; (** The checksums associated with this file. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Stack_frame = struct
  module Presentation_hint = struct
    (** A hint for how to present this frame in the UI.
    A value of `label` can be used to indicate that the frame is an artificial frame that is used as a visual label or separator. A value of `subtle` can be used to change the appearance of a frame in a 'subtle' way. *)
    type t =
      | Normal [@name "normal"]
      | Label [@name "label"]
      | Subtle [@name "subtle"]

    let of_yojson = function
      | `String "normal" -> Ok Normal
      | `String "label" -> Ok Label
      | `String "subtle" -> Ok Subtle
      | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | Normal -> `String "normal"
      | Label -> `String "label"
      | Subtle -> `String "subtle"

  end

  (** A Stackframe contains the source location. *)
  type t = {
    id : int; (** An identifier for the stack frame. It must be unique across all threads.
    This id can be used to retrieve the scopes of the frame with the `scopes` request or to restart the execution of a stack frame. *)
    name : string; (** The name of the stack frame, typically a method name. *)
    source : Source.t option [@yojson.default None]; (** The source of the frame. *)
    line : int; (** The line within the source of the frame. If the source attribute is missing or doesn't exist, `line` is 0 and should be ignored by the client. *)
    column : int; (** Start position of the range covered by the stack frame. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. If attribute `source` is missing or doesn't exist, `column` is 0 and should be ignored by the client. *)
    end_line : int option [@key "endLine"] [@yojson.default None]; (** The end line of the range covered by the stack frame. *)
    end_column : int option [@key "endColumn"] [@yojson.default None]; (** End position of the range covered by the stack frame. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
    can_restart : bool option [@key "canRestart"] [@yojson.default None]; (** Indicates whether this frame can be restarted with the `restartFrame` request. Clients should only use this if the debug adapter supports the `restart` request and the corresponding capability `supportsRestartFrame` is true. If a debug adapter has this capability, then `canRestart` defaults to `true` if the property is absent. *)
    instruction_pointer_reference : string option [@key "instructionPointerReference"] [@yojson.default None]; (** A memory reference for the current instruction pointer in this frame. *)
    module_id : Int_or_string.t option [@key "moduleId"] [@yojson.default None]; (** The module associated with this frame, if any. *)
    presentation_hint : Presentation_hint.t option [@key "presentationHint"] [@yojson.default None]; (** A hint for how to present this frame in the UI.
    A value of `label` can be used to indicate that the frame is an artificial frame that is used as a visual label or separator. A value of `subtle` can be used to change the appearance of a frame in a 'subtle' way. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Scope = struct
  module Presentation_hint = struct
    (** A hint for how to present this scope in the UI. If this attribute is missing, the scope is shown with a generic UI. *)
    type t =
      | Arguments [@name "arguments"]
      | Locals [@name "locals"]
      | Registers [@name "registers"]
      | Return_value [@name "returnValue"]
      | Custom of string

    let of_yojson = function
      | `String "arguments" -> Ok Arguments
      | `String "locals" -> Ok Locals
      | `String "registers" -> Ok Registers
      | `String "returnValue" -> Ok Return_value
      | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | Arguments -> `String "arguments"
      | Locals -> `String "locals"
      | Registers -> `String "registers"
      | Return_value -> `String "returnValue"
      | Custom str -> `String str
  end

  (** A `Scope` is a named container for variables. Optionally a scope can map to a source or a range within a source. *)
  type t = {
    name : string; (** Name of the scope such as 'Arguments', 'Locals', or 'Registers'. This string is shown in the UI as is and can be translated. *)
    presentation_hint : Presentation_hint.t option [@key "presentationHint"] [@yojson.default None]; (** A hint for how to present this scope in the UI. If this attribute is missing, the scope is shown with a generic UI. *)
    variables_reference : int [@key "variablesReference"]; (** The variables of this scope can be retrieved by passing the value of `variablesReference` to the `variables` request as long as execution remains suspended. See 'Lifetime of Object References' in the Overview section for details. *)
    named_variables : int option [@key "namedVariables"] [@yojson.default None]; (** The number of named variables in this scope.
    The client can use this information to present the variables in a paged UI and fetch them in chunks. *)
    indexed_variables : int option [@key "indexedVariables"] [@yojson.default None]; (** The number of indexed variables in this scope.
    The client can use this information to present the variables in a paged UI and fetch them in chunks. *)
    expensive : bool; (** If true, the number of variables in this scope is large or expensive to retrieve. *)
    source : Source.t option [@yojson.default None]; (** The source for this scope. *)
    line : int option [@yojson.default None]; (** The start line of the range covered by this scope. *)
    column : int option [@yojson.default None]; (** Start position of the range covered by the scope. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
    end_line : int option [@key "endLine"] [@yojson.default None]; (** The end line of the range covered by this scope. *)
    end_column : int option [@key "endColumn"] [@yojson.default None]; (** End position of the range covered by the scope. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Variable_presentation_hint = struct
  module Kind = struct
    (** The kind of variable. Before introducing additional values, try to use the listed values. *)
    type t =
      | Property [@name "property"]
      | Method [@name "method"]
      | Class [@name "class"]
      | Data [@name "data"]
      | Event [@name "event"]
      | Base_class [@name "baseClass"]
      | Inner_class [@name "innerClass"]
      | Interface [@name "interface"]
      | Most_derived_class [@name "mostDerivedClass"]
      | Virtual [@name "virtual"]
      | Data_breakpoint [@name "dataBreakpoint"]
      | Custom of string

    let of_yojson = function
      | `String "property" -> Ok Property
      | `String "method" -> Ok Method
      | `String "class" -> Ok Class
      | `String "data" -> Ok Data
      | `String "event" -> Ok Event
      | `String "baseClass" -> Ok Base_class
      | `String "innerClass" -> Ok Inner_class
      | `String "interface" -> Ok Interface
      | `String "mostDerivedClass" -> Ok Most_derived_class
      | `String "virtual" -> Ok Virtual
      | `String "dataBreakpoint" -> Ok Data_breakpoint
      | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | Property -> `String "property"
      | Method -> `String "method"
      | Class -> `String "class"
      | Data -> `String "data"
      | Event -> `String "event"
      | Base_class -> `String "baseClass"
      | Inner_class -> `String "innerClass"
      | Interface -> `String "interface"
      | Most_derived_class -> `String "mostDerivedClass"
      | Virtual -> `String "virtual"
      | Data_breakpoint -> `String "dataBreakpoint"
      | Custom str -> `String str
  end

  module Attributes = struct
    type t =
      | Static [@name "static"]
      | Constant [@name "constant"]
      | Read_only [@name "readOnly"]
      | Raw_string [@name "rawString"]
      | Has_object_id [@name "hasObjectId"]
      | Can_have_object_id [@name "canHaveObjectId"]
      | Has_side_effects [@name "hasSideEffects"]
      | Has_data_breakpoint [@name "hasDataBreakpoint"]
      | Custom of string

    let of_yojson = function
      | `String "static" -> Ok Static
      | `String "constant" -> Ok Constant
      | `String "readOnly" -> Ok Read_only
      | `String "rawString" -> Ok Raw_string
      | `String "hasObjectId" -> Ok Has_object_id
      | `String "canHaveObjectId" -> Ok Can_have_object_id
      | `String "hasSideEffects" -> Ok Has_side_effects
      | `String "hasDataBreakpoint" -> Ok Has_data_breakpoint
      | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | Static -> `String "static"
      | Constant -> `String "constant"
      | Read_only -> `String "readOnly"
      | Raw_string -> `String "rawString"
      | Has_object_id -> `String "hasObjectId"
      | Can_have_object_id -> `String "canHaveObjectId"
      | Has_side_effects -> `String "hasSideEffects"
      | Has_data_breakpoint -> `String "hasDataBreakpoint"
      | Custom str -> `String str
  end

  module Visibility = struct
    (** Visibility of variable. Before introducing additional values, try to use the listed values. *)
    type t =
      | Public [@name "public"]
      | Private [@name "private"]
      | Protected [@name "protected"]
      | Internal [@name "internal"]
      | Final [@name "final"]
      | Custom of string

    let of_yojson = function
      | `String "public" -> Ok Public
      | `String "private" -> Ok Private
      | `String "protected" -> Ok Protected
      | `String "internal" -> Ok Internal
      | `String "final" -> Ok Final
      | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | Public -> `String "public"
      | Private -> `String "private"
      | Protected -> `String "protected"
      | Internal -> `String "internal"
      | Final -> `String "final"
      | Custom str -> `String str
  end

  (** Properties of a variable that can be used to determine how to render the variable in the UI. *)
  type t = {
    kind : Kind.t option [@yojson.default None]; (** The kind of variable. Before introducing additional values, try to use the listed values. *)
    attributes : Attributes.t list option [@yojson.default None]; (** Set of attributes represented as an array of strings. Before introducing additional values, try to use the listed values. *)
    visibility : Visibility.t option [@yojson.default None]; (** Visibility of variable. Before introducing additional values, try to use the listed values. *)
    lazy_ : bool option [@key "lazy"] [@yojson.default None]; (** If true, clients can present the variable with a UI that supports a specific gesture to trigger its evaluation.
    This mechanism can be used for properties that require executing code when retrieving their value and where the code execution can be expensive and/or produce side-effects. A typical example are properties based on a getter function.
    Please note that in addition to the `lazy` flag, the variable's `variablesReference` is expected to refer to a variable that will provide the value through another `variable` request. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Variable = struct
  (** A Variable is a name/value pair.
  The `type` attribute is shown if space permits or when hovering over the variable's name.
  The `kind` attribute is used to render additional properties of the variable, e.g. different icons can be used to indicate that a variable is public or private.
  If the value is structured (has children), a handle is provided to retrieve the children with the `variables` request.
  If the number of named or indexed children is large, the numbers should be returned via the `namedVariables` and `indexedVariables` attributes.
  The client can use this information to present the children in a paged UI and fetch them in chunks. *)
  type t = {
    name : string; (** The variable's name. *)
    value : string; (** The variable's value.
    This can be a multi-line text, e.g. for a function the body of a function.
    For structured variables (which do not have a simple value), it is recommended to provide a one-line representation of the structured object. This helps to identify the structured object in the collapsed state when its children are not yet visible.
    An empty string can be used if no value should be shown in the UI. *)
    type_ : string option [@key "type"] [@yojson.default None]; (** The type of the variable's value. Typically shown in the UI when hovering over the value.
    This attribute should only be returned by a debug adapter if the corresponding capability `supportsVariableType` is true. *)
    presentation_hint : Variable_presentation_hint.t option [@key "presentationHint"] [@yojson.default None]; (** Properties of a variable that can be used to determine how to render the variable in the UI. *)
    evaluate_name : string option [@key "evaluateName"] [@yojson.default None]; (** The evaluatable name of this variable which can be passed to the `evaluate` request to fetch the variable's value. *)
    variables_reference : int [@key "variablesReference"]; (** If `variablesReference` is > 0, the variable is structured and its children can be retrieved by passing `variablesReference` to the `variables` request as long as execution remains suspended. See 'Lifetime of Object References' in the Overview section for details. *)
    named_variables : int option [@key "namedVariables"] [@yojson.default None]; (** The number of named child variables.
    The client can use this information to present the children in a paged UI and fetch them in chunks. *)
    indexed_variables : int option [@key "indexedVariables"] [@yojson.default None]; (** The number of indexed child variables.
    The client can use this information to present the children in a paged UI and fetch them in chunks. *)
    memory_reference : string option [@key "memoryReference"] [@yojson.default None]; (** A memory reference associated with this variable.
    For pointer type variables, this is generally a reference to the memory address contained in the pointer.
    For executable data, this reference may later be used in a `disassemble` request.
    This attribute may be returned by a debug adapter if corresponding capability `supportsMemoryReferences` is true. *)
    declaration_location_reference : int option [@key "declarationLocationReference"] [@yojson.default None]; (** A reference that allows the client to request the location where the variable is declared. This should be present only if the adapter is likely to be able to resolve the location.

    This reference shares the same lifetime as the `variablesReference`. See 'Lifetime of Object References' in the Overview section for details. *)
    value_location_reference : int option [@key "valueLocationReference"] [@yojson.default None]; (** A reference that allows the client to request the location where the variable's value is declared. For example, if the variable contains a function pointer, the adapter may be able to look up the function's location. This should be present only if the adapter is likely to be able to resolve the location.

    This reference shares the same lifetime as the `variablesReference`. See 'Lifetime of Object References' in the Overview section for details. *)
    __vscode_variable_menu_context : string option [@key "__vscodeVariableMenuContext"] [@yojson.default None];
  }
  [@@deriving make, yojson {strict = false}]
end

module Breakpoint_location = struct
  (** Properties of a breakpoint location returned from the `breakpointLocations` request. *)
  type t = {
    line : int; (** Start line of breakpoint location. *)
    column : int option [@yojson.default None]; (** The start position of a breakpoint location. Position is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
    end_line : int option [@key "endLine"] [@yojson.default None]; (** The end line of breakpoint location if the location covers a range. *)
    end_column : int option [@key "endColumn"] [@yojson.default None]; (** The end position of a breakpoint location (if the location covers a range). Position is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Source_breakpoint = struct
  (** Properties of a breakpoint or logpoint passed to the `setBreakpoints` request. *)
  type t = {
    line : int; (** The source line of the breakpoint or logpoint. *)
    column : int option [@yojson.default None]; (** Start position within source line of the breakpoint or logpoint. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
    condition : string option [@yojson.default None]; (** The expression for conditional breakpoints.
    It is only honored by a debug adapter if the corresponding capability `supportsConditionalBreakpoints` is true. *)
    hit_condition : string option [@key "hitCondition"] [@yojson.default None]; (** The expression that controls how many hits of the breakpoint are ignored.
    The debug adapter is expected to interpret the expression as needed.
    The attribute is only honored by a debug adapter if the corresponding capability `supportsHitConditionalBreakpoints` is true.
    If both this property and `condition` are specified, `hitCondition` should be evaluated only if the `condition` is met, and the debug adapter should stop only if both conditions are met. *)
    log_message : string option [@key "logMessage"] [@yojson.default None]; (** If this attribute exists and is non-empty, the debug adapter must not 'break' (stop)
    but log the message instead. Expressions within `\{\}` are interpolated.
    The attribute is only honored by a debug adapter if the corresponding capability `supportsLogPoints` is true.
    If either `hitCondition` or `condition` is specified, then the message should only be logged if those conditions are met. *)
    mode : string option [@yojson.default None]; (** The mode of this breakpoint. If defined, this must be one of the `breakpointModes` the debug adapter advertised in its `Capabilities`. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Function_breakpoint = struct
  (** Properties of a breakpoint passed to the `setFunctionBreakpoints` request. *)
  type t = {
    name : string; (** The name of the function. *)
    condition : string option [@yojson.default None]; (** An expression for conditional breakpoints.
    It is only honored by a debug adapter if the corresponding capability `supportsConditionalBreakpoints` is true. *)
    hit_condition : string option [@key "hitCondition"] [@yojson.default None]; (** An expression that controls how many hits of the breakpoint are ignored.
    The debug adapter is expected to interpret the expression as needed.
    The attribute is only honored by a debug adapter if the corresponding capability `supportsHitConditionalBreakpoints` is true. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Data_breakpoint_access_type = struct
  (** This enumeration defines all possible access types for data breakpoints. *)
  type t =
    | Read [@name "read"]
    | Write [@name "write"]
    | Read_write [@name "readWrite"]

  let of_yojson = function
    | `String "read" -> Ok Read
    | `String "write" -> Ok Write
    | `String "readWrite" -> Ok Read_write
    | _ -> Error (print_exn_at_loc [%here])

  let to_yojson = function
    | Read -> `String "read"
    | Write -> `String "write"
    | Read_write -> `String "readWrite"

end

module Data_breakpoint = struct
  (** Properties of a data breakpoint passed to the `setDataBreakpoints` request. *)
  type t = {
    data_id : string [@key "dataId"]; (** An id representing the data. This id is returned from the `dataBreakpointInfo` request. *)
    access_type : Data_breakpoint_access_type.t option [@key "accessType"] [@yojson.default None]; (** The access type of the data. *)
    condition : string option [@yojson.default None]; (** An expression for conditional breakpoints. *)
    hit_condition : string option [@key "hitCondition"] [@yojson.default None]; (** An expression that controls how many hits of the breakpoint are ignored.
    The debug adapter is expected to interpret the expression as needed. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Instruction_breakpoint = struct
  (** Properties of a breakpoint passed to the `setInstructionBreakpoints` request *)
  type t = {
    instruction_reference : string [@key "instructionReference"]; (** The instruction reference of the breakpoint.
    This should be a memory or instruction pointer reference from an `EvaluateResponse`, `Variable`, `StackFrame`, `GotoTarget`, or `Breakpoint`. *)
    offset : int option [@yojson.default None]; (** The offset from the instruction reference in bytes.
    This can be negative. *)
    condition : string option [@yojson.default None]; (** An expression for conditional breakpoints.
    It is only honored by a debug adapter if the corresponding capability `supportsConditionalBreakpoints` is true. *)
    hit_condition : string option [@key "hitCondition"] [@yojson.default None]; (** An expression that controls how many hits of the breakpoint are ignored.
    The debug adapter is expected to interpret the expression as needed.
    The attribute is only honored by a debug adapter if the corresponding capability `supportsHitConditionalBreakpoints` is true. *)
    mode : string option [@yojson.default None]; (** The mode of this breakpoint. If defined, this must be one of the `breakpointModes` the debug adapter advertised in its `Capabilities`. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Breakpoint = struct
  module Reason = struct
    (** A machine-readable explanation of why a breakpoint may not be verified. If a breakpoint is verified or a specific reason is not known, the adapter should omit this property. Possible values include:

    - `pending`: Indicates a breakpoint might be verified in the future, but the adapter cannot verify it in the current state.
     - `failed`: Indicates a breakpoint was not able to be verified, and the adapter does not believe it can be verified without intervention. *)
    type t =
      | Pending [@name "pending"]
      | Failed [@name "failed"]

    let of_yojson = function
      | `String "pending" -> Ok Pending
      | `String "failed" -> Ok Failed
      | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | Pending -> `String "pending"
      | Failed -> `String "failed"

  end

  (** Information about a breakpoint created in `setBreakpoints`, `setFunctionBreakpoints`, `setInstructionBreakpoints`, or `setDataBreakpoints` requests. *)
  type t = {
    id : int option [@yojson.default None]; (** The identifier for the breakpoint. It is needed if breakpoint events are used to update or remove breakpoints. *)
    verified : bool; (** If true, the breakpoint could be set (but not necessarily at the desired location). *)
    message : string option [@yojson.default None]; (** A message about the state of the breakpoint.
    This is shown to the user and can be used to explain why a breakpoint could not be verified. *)
    source : Source.t option [@yojson.default None]; (** The source where the breakpoint is located. *)
    line : int option [@yojson.default None]; (** The start line of the actual range covered by the breakpoint. *)
    column : int option [@yojson.default None]; (** Start position of the source range covered by the breakpoint. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
    end_line : int option [@key "endLine"] [@yojson.default None]; (** The end line of the actual range covered by the breakpoint. *)
    end_column : int option [@key "endColumn"] [@yojson.default None]; (** End position of the source range covered by the breakpoint. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based.
    If no end line is given, then the end column is assumed to be in the start line. *)
    instruction_reference : string option [@key "instructionReference"] [@yojson.default None]; (** A memory reference to where the breakpoint is set. *)
    offset : int option [@yojson.default None]; (** The offset from the instruction reference.
    This can be negative. *)
    reason : Reason.t option [@yojson.default None]; (** A machine-readable explanation of why a breakpoint may not be verified. If a breakpoint is verified or a specific reason is not known, the adapter should omit this property. Possible values include:

    - `pending`: Indicates a breakpoint might be verified in the future, but the adapter cannot verify it in the current state.
     - `failed`: Indicates a breakpoint was not able to be verified, and the adapter does not believe it can be verified without intervention. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Stepping_granularity = struct
  (** The granularity of one 'step' in the stepping requests `next`, `stepIn`, `stepOut`, and `stepBack`. *)
  type t =
    | Statement [@name "statement"]
    | Line [@name "line"]
    | Instruction [@name "instruction"]

  let of_yojson = function
    | `String "statement" -> Ok Statement
    | `String "line" -> Ok Line
    | `String "instruction" -> Ok Instruction
    | _ -> Error (print_exn_at_loc [%here])

  let to_yojson = function
    | Statement -> `String "statement"
    | Line -> `String "line"
    | Instruction -> `String "instruction"

end

module Step_in_target = struct
  (** A `StepInTarget` can be used in the `stepIn` request and determines into which single target the `stepIn` request should step. *)
  type t = {
    id : int; (** Unique identifier for a step-in target. *)
    label : string; (** The name of the step-in target (shown in the UI). *)
    line : int option [@yojson.default None]; (** The line of the step-in target. *)
    column : int option [@yojson.default None]; (** Start position of the range covered by the step in target. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
    end_line : int option [@key "endLine"] [@yojson.default None]; (** The end line of the range covered by the step-in target. *)
    end_column : int option [@key "endColumn"] [@yojson.default None]; (** End position of the range covered by the step in target. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Goto_target = struct
  (** A `GotoTarget` describes a code location that can be used as a target in the `goto` request.
  The possible goto targets can be determined via the `gotoTargets` request. *)
  type t = {
    id : int; (** Unique identifier for a goto target. This is used in the `goto` request. *)
    label : string; (** The name of the goto target (shown in the UI). *)
    line : int; (** The line of the goto target. *)
    column : int option [@yojson.default None]; (** The column of the goto target. *)
    end_line : int option [@key "endLine"] [@yojson.default None]; (** The end line of the range covered by the goto target. *)
    end_column : int option [@key "endColumn"] [@yojson.default None]; (** The end column of the range covered by the goto target. *)
    instruction_pointer_reference : string option [@key "instructionPointerReference"] [@yojson.default None]; (** A memory reference for the instruction pointer value represented by this target. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Completion_item_type = struct
  (** Some predefined types for the CompletionItem. Please note that not all clients have specific icons for all of them. *)
  type t =
    | Method [@name "method"]
    | Function [@name "function"]
    | Constructor [@name "constructor"]
    | Field [@name "field"]
    | Variable [@name "variable"]
    | Class [@name "class"]
    | Interface [@name "interface"]
    | Module [@name "module"]
    | Property [@name "property"]
    | Unit [@name "unit"]
    | Value [@name "value"]
    | Enum [@name "enum"]
    | Keyword [@name "keyword"]
    | Snippet [@name "snippet"]
    | Text [@name "text"]
    | Color [@name "color"]
    | File [@name "file"]
    | Reference [@name "reference"]
    | Customcolor [@name "customcolor"]

  let of_yojson = function
    | `String "method" -> Ok Method
    | `String "function" -> Ok Function
    | `String "constructor" -> Ok Constructor
    | `String "field" -> Ok Field
    | `String "variable" -> Ok Variable
    | `String "class" -> Ok Class
    | `String "interface" -> Ok Interface
    | `String "module" -> Ok Module
    | `String "property" -> Ok Property
    | `String "unit" -> Ok Unit
    | `String "value" -> Ok Value
    | `String "enum" -> Ok Enum
    | `String "keyword" -> Ok Keyword
    | `String "snippet" -> Ok Snippet
    | `String "text" -> Ok Text
    | `String "color" -> Ok Color
    | `String "file" -> Ok File
    | `String "reference" -> Ok Reference
    | `String "customcolor" -> Ok Customcolor
    | _ -> Error (print_exn_at_loc [%here])

  let to_yojson = function
    | Method -> `String "method"
    | Function -> `String "function"
    | Constructor -> `String "constructor"
    | Field -> `String "field"
    | Variable -> `String "variable"
    | Class -> `String "class"
    | Interface -> `String "interface"
    | Module -> `String "module"
    | Property -> `String "property"
    | Unit -> `String "unit"
    | Value -> `String "value"
    | Enum -> `String "enum"
    | Keyword -> `String "keyword"
    | Snippet -> `String "snippet"
    | Text -> `String "text"
    | Color -> `String "color"
    | File -> `String "file"
    | Reference -> `String "reference"
    | Customcolor -> `String "customcolor"

end

module Completion_item = struct
  (** `CompletionItems` are the suggestions returned from the `completions` request. *)
  type t = {
    label : string; (** The label of this completion item. By default this is also the text that is inserted when selecting this completion. *)
    text : string option [@yojson.default None]; (** If text is returned and not an empty string, then it is inserted instead of the label. *)
    sort_text : string option [@key "sortText"] [@yojson.default None]; (** A string that should be used when comparing this item with other items. If not returned or an empty string, the `label` is used instead. *)
    detail : string option [@yojson.default None]; (** A human-readable string with additional information about this item, like type or symbol information. *)
    type_ : Completion_item_type.t option [@key "type"] [@yojson.default None]; (** The item's type. Typically the client uses this information to render the item in the UI with an icon. *)
    start : int option [@yojson.default None]; (** Start position (within the `text` attribute of the `completions` request) where the completion text is added. The position is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. If the start position is omitted the text is added at the location specified by the `column` attribute of the `completions` request. *)
    length : int option [@yojson.default None]; (** Length determines how many characters are overwritten by the completion text and it is measured in UTF-16 code units. If missing the value 0 is assumed which results in the completion text being inserted. *)
    selection_start : int option [@key "selectionStart"] [@yojson.default None]; (** Determines the start of the new selection after the text has been inserted (or replaced). `selectionStart` is measured in UTF-16 code units and must be in the range 0 and length of the completion text. If omitted the selection starts at the end of the completion text. *)
    selection_length : int option [@key "selectionLength"] [@yojson.default None]; (** Determines the length of the new selection after the text has been inserted (or replaced) and it is measured in UTF-16 code units. The selection can not extend beyond the bounds of the completion text. If omitted the length is assumed to be 0. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Value_format = struct
  (** Provides formatting information for a value. *)
  type t = {
    hex : bool option [@yojson.default None]; (** Display the value in hex. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Stack_frame_format = struct
  type t = {
    hex : bool option [@yojson.default None]; (** Display the value in hex. *)
    parameters : bool option [@yojson.default None]; (** Displays parameters for the stack frame. *)
    parameter_types : bool option [@key "parameterTypes"] [@yojson.default None]; (** Displays the types of parameters for the stack frame. *)
    parameter_names : bool option [@key "parameterNames"] [@yojson.default None]; (** Displays the names of parameters for the stack frame. *)
    parameter_values : bool option [@key "parameterValues"] [@yojson.default None]; (** Displays the values of parameters for the stack frame. *)
    line : bool option [@yojson.default None]; (** Displays the line number of the stack frame. *)
    module_ : bool option [@key "module"] [@yojson.default None]; (** Displays the module of the stack frame. *)
    include_all : bool option [@key "includeAll"] [@yojson.default None]; (** Includes all stack frames, including those the debug adapter might otherwise hide. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Exception_filter_options = struct
  (** An `ExceptionFilterOptions` is used to specify an exception filter together with a condition for the `setExceptionBreakpoints` request. *)
  type t = {
    filter_id : string [@key "filterId"]; (** ID of an exception filter returned by the `exceptionBreakpointFilters` capability. *)
    condition : string option [@yojson.default None]; (** An expression for conditional exceptions.
    The exception breaks into the debugger if the result of the condition is true. *)
    mode : string option [@yojson.default None]; (** The mode of this exception breakpoint. If defined, this must be one of the `breakpointModes` the debug adapter advertised in its `Capabilities`. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Exception_path_segment = struct
  (** An `ExceptionPathSegment` represents a segment in a path that is used to match leafs or nodes in a tree of exceptions.
  If a segment consists of more than one name, it matches the names provided if `negate` is false or missing, or it matches anything except the names provided if `negate` is true. *)
  type t = {
    negate : bool option [@yojson.default None]; (** If false or missing this segment matches the names provided, otherwise it matches anything except the names provided. *)
    names : string list; (** Depending on the value of `negate` the names that should match or not match. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Exception_break_mode = struct
  (** This enumeration defines all possible conditions when a thrown exception should result in a break.
  never: never breaks,
  always: always breaks,
  unhandled: breaks when exception unhandled,
  userUnhandled: breaks if the exception is not handled by user code. *)
  type t =
    | Never [@name "never"]
    | Always [@name "always"]
    | Unhandled [@name "unhandled"]
    | User_unhandled [@name "userUnhandled"]

  let of_yojson = function
    | `String "never" -> Ok Never
    | `String "always" -> Ok Always
    | `String "unhandled" -> Ok Unhandled
    | `String "userUnhandled" -> Ok User_unhandled
    | _ -> Error (print_exn_at_loc [%here])

  let to_yojson = function
    | Never -> `String "never"
    | Always -> `String "always"
    | Unhandled -> `String "unhandled"
    | User_unhandled -> `String "userUnhandled"

end

module Exception_options = struct
  (** An `ExceptionOptions` assigns configuration options to a set of exceptions. *)
  type t = {
    path : Exception_path_segment.t list option [@yojson.default None]; (** A path that selects a single or multiple exceptions in a tree. If `path` is missing, the whole tree is selected.
    By convention the first segment of the path is a category that is used to group exceptions in the UI. *)
    break_mode : Exception_break_mode.t [@key "breakMode"]; (** Condition when a thrown exception should result in a break. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Exception_details = struct
  (** Detailed information about an exception that has occurred. *)
  type t = {
    message : string option [@yojson.default None]; (** Message contained in the exception. *)
    type_name : string option [@key "typeName"] [@yojson.default None]; (** Short type name of the exception object. *)
    full_type_name : string option [@key "fullTypeName"] [@yojson.default None]; (** Fully-qualified type name of the exception object. *)
    evaluate_name : string option [@key "evaluateName"] [@yojson.default None]; (** An expression that can be evaluated in the current scope to obtain the exception object. *)
    stack_trace : string option [@key "stackTrace"] [@yojson.default None]; (** Stack trace at the time the exception was thrown. *)
    inner_exception : t list option [@key "innerException"] [@yojson.default None]; (** Details of the exception contained by this exception, if any. *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Disassembled_instruction = struct
  module Presentation_hint = struct
    (** A hint for how to present the instruction in the UI.

    A value of `invalid` may be used to indicate this instruction is 'filler' and cannot be reached by the program. For example, unreadable memory addresses may be presented is 'invalid.' *)
    type t =
      | Normal [@name "normal"]
      | Invalid [@name "invalid"]

    let of_yojson = function
      | `String "normal" -> Ok Normal
      | `String "invalid" -> Ok Invalid
      | _ -> Error (print_exn_at_loc [%here])

    let to_yojson = function
      | Normal -> `String "normal"
      | Invalid -> `String "invalid"

  end

  (** Represents a single disassembled instruction. *)
  type t = {
    address : string; (** The address of the instruction. Treated as a hex value if prefixed with `0x`, or as a decimal value otherwise. *)
    instruction_bytes : string option [@key "instructionBytes"] [@yojson.default None]; (** Raw bytes representing the instruction and its operands, in an implementation-defined format. *)
    instruction : string; (** Text representing the instruction and its operands, in an implementation-defined format. *)
    symbol : string option [@yojson.default None]; (** Name of the symbol that corresponds with the location of this instruction, if any. *)
    location : Source.t option [@yojson.default None]; (** Source location that corresponds to this instruction, if any.
    Should always be set (if available) on the first instruction returned,
    but can be omitted afterwards if this instruction maps to the same source file as the previous instruction. *)
    line : int option [@yojson.default None]; (** The line within the source location that corresponds to this instruction, if any. *)
    column : int option [@yojson.default None]; (** The column within the line that corresponds to this instruction, if any. *)
    end_line : int option [@key "endLine"] [@yojson.default None]; (** The end line of the range that corresponds to this instruction, if any. *)
    end_column : int option [@key "endColumn"] [@yojson.default None]; (** The end column of the range that corresponds to this instruction, if any. *)
    presentation_hint : Presentation_hint.t option [@key "presentationHint"] [@yojson.default None]; (** A hint for how to present the instruction in the UI.

    A value of `invalid` may be used to indicate this instruction is 'filler' and cannot be reached by the program. For example, unreadable memory addresses may be presented is 'invalid.' *)
  }
  [@@deriving make, yojson {strict = false}]
end

module Invalidated_areas = struct
  (** Logical areas that can be invalidated by the `invalidated` event. *)
  type t =
    | All [@name "all"]
    | Stacks [@name "stacks"]
    | Threads [@name "threads"]
    | Variables [@name "variables"]
    | Custom of string

  let of_yojson = function
    | `String "all" -> Ok All
    | `String "stacks" -> Ok Stacks
    | `String "threads" -> Ok Threads
    | `String "variables" -> Ok Variables
    | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

  let to_yojson = function
    | All -> `String "all"
    | Stacks -> `String "stacks"
    | Threads -> `String "threads"
    | Variables -> `String "variables"
    | Custom str -> `String str
end

module Initialized_event = struct
  let type_ = "initialized"

  module Payload = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

module Stopped_event = struct
  let type_ = "stopped"

  module Payload = struct
    module Reason = struct
      (** The reason for the event.
      For backward compatibility this string is shown in the UI if the `description` attribute is missing (but it must not be translated). *)
      type t =
        | Step [@name "step"]
        | Breakpoint [@name "breakpoint"]
        | Exception [@name "exception"]
        | Pause [@name "pause"]
        | Entry [@name "entry"]
        | Goto [@name "goto"]
        | Function_breakpoint [@name "function breakpoint"]
        | Data_breakpoint [@name "data breakpoint"]
        | Instruction_breakpoint [@name "instruction breakpoint"]
        | Custom of string

      let of_yojson = function
        | `String "step" -> Ok Step
        | `String "breakpoint" -> Ok Breakpoint
        | `String "exception" -> Ok Exception
        | `String "pause" -> Ok Pause
        | `String "entry" -> Ok Entry
        | `String "goto" -> Ok Goto
        | `String "function breakpoint" -> Ok Function_breakpoint
        | `String "data breakpoint" -> Ok Data_breakpoint
        | `String "instruction breakpoint" -> Ok Instruction_breakpoint
        | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | Step -> `String "step"
        | Breakpoint -> `String "breakpoint"
        | Exception -> `String "exception"
        | Pause -> `String "pause"
        | Entry -> `String "entry"
        | Goto -> `String "goto"
        | Function_breakpoint -> `String "function breakpoint"
        | Data_breakpoint -> `String "data breakpoint"
        | Instruction_breakpoint -> `String "instruction breakpoint"
        | Custom str -> `String str
    end

    type t = {
      reason : Reason.t; (** The reason for the event.
      For backward compatibility this string is shown in the UI if the `description` attribute is missing (but it must not be translated). *)
      description : string option [@yojson.default None]; (** The full reason for the event, e.g. 'Paused on exception'. This string is shown in the UI as is and can be translated. *)
      thread_id : int option [@key "threadId"] [@yojson.default None]; (** The thread which was stopped. *)
      preserve_focus_hint : bool option [@key "preserveFocusHint"] [@yojson.default None]; (** A value of true hints to the client that this event should not change the focus. *)
      text : string option [@yojson.default None]; (** Additional information. E.g. if reason is `exception`, text contains the exception name. This string is shown in the UI. *)
      all_threads_stopped : bool option [@key "allThreadsStopped"] [@yojson.default None]; (** If `allThreadsStopped` is true, a debug adapter can announce that all threads have stopped.
      - The client should use this information to enable that all threads can be expanded to access their stacktraces.
      - If the attribute is missing or false, only the thread with the given `threadId` can be expanded. *)
      hit_breakpoint_ids : int list option [@key "hitBreakpointIds"] [@yojson.default None]; (** Ids of the breakpoints that triggered the event. In most cases there is only a single breakpoint but here are some examples for multiple breakpoints:
      - Different types of breakpoints map to the same location.
      - Multiple source breakpoints get collapsed to the same instruction by the compiler/runtime.
      - Multiple function breakpoints with different function names map to the same location. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Continued_event = struct
  let type_ = "continued"

  module Payload = struct
    type t = {
      thread_id : int [@key "threadId"]; (** The thread which was continued. *)
      all_threads_continued : bool option [@key "allThreadsContinued"] [@yojson.default None]; (** If omitted or set to `true`, this event signals to the client that all threads have been resumed. The value `false` indicates that not all threads were resumed. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Exited_event = struct
  let type_ = "exited"

  module Payload = struct
    type t = {
      exit_code : int [@key "exitCode"]; (** The exit code returned from the debuggee. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Terminated_event = struct
  let type_ = "terminated"

  module Payload = struct
    type t = {
      restart : Any.t option [@yojson.default None]; (** A debug adapter may set `restart` to true (or to an arbitrary object) to request that the client restarts the session.
      The value is not interpreted by the client and passed unmodified as an attribute `__restart` to the `launch` and `attach` requests. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Thread_event = struct
  let type_ = "thread"

  module Payload = struct
    module Reason = struct
      (** The reason for the event. *)
      type t =
        | Started [@name "started"]
        | Exited [@name "exited"]
        | Custom of string

      let of_yojson = function
        | `String "started" -> Ok Started
        | `String "exited" -> Ok Exited
        | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | Started -> `String "started"
        | Exited -> `String "exited"
        | Custom str -> `String str
    end

    type t = {
      reason : Reason.t; (** The reason for the event. *)
      thread_id : int [@key "threadId"]; (** The identifier of the thread. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Output_event = struct
  let type_ = "output"

  module Payload = struct
    module Category = struct
      (** The output category. If not specified or if the category is not understood by the client, `console` is assumed. *)
      type t =
        | Console [@name "console"]
        | Important [@name "important"]
        | Stdout [@name "stdout"]
        | Stderr [@name "stderr"]
        | Telemetry [@name "telemetry"]
        | Custom of string

      let of_yojson = function
        | `String "console" -> Ok Console
        | `String "important" -> Ok Important
        | `String "stdout" -> Ok Stdout
        | `String "stderr" -> Ok Stderr
        | `String "telemetry" -> Ok Telemetry
        | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | Console -> `String "console"
        | Important -> `String "important"
        | Stdout -> `String "stdout"
        | Stderr -> `String "stderr"
        | Telemetry -> `String "telemetry"
        | Custom str -> `String str
    end

    module Group = struct
      (** Support for keeping an output log organized by grouping related messages. *)
      type t =
        | Start [@name "start"]
        | Start_collapsed [@name "startCollapsed"]
        | End [@name "end"]

      let of_yojson = function
        | `String "start" -> Ok Start
        | `String "startCollapsed" -> Ok Start_collapsed
        | `String "end" -> Ok End
        | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | Start -> `String "start"
        | Start_collapsed -> `String "startCollapsed"
        | End -> `String "end"

    end

    type t = {
      category : Category.t option [@yojson.default None]; (** The output category. If not specified or if the category is not understood by the client, `console` is assumed. *)
      output : string; (** The output to report.

      ANSI escape sequences may be used to influence text color and styling if `supportsANSIStyling` is present in both the adapter's `Capabilities` and the client's `InitializeRequestArguments`. A client may strip any unrecognized ANSI sequences.

      If the `supportsANSIStyling` capabilities are not both true, then the client should display the output literally. *)
      group : Group.t option [@yojson.default None]; (** Support for keeping an output log organized by grouping related messages. *)
      variables_reference : int option [@key "variablesReference"] [@yojson.default None]; (** If an attribute `variablesReference` exists and its value is > 0, the output contains objects which can be retrieved by passing `variablesReference` to the `variables` request as long as execution remains suspended. See 'Lifetime of Object References' in the Overview section for details. *)
      source : Source.t option [@yojson.default None]; (** The source location where the output was produced. *)
      line : int option [@yojson.default None]; (** The source location's line where the output was produced. *)
      column : int option [@yojson.default None]; (** The position in `line` where the output was produced. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
      data : Any.t option [@yojson.default None]; (** Additional data to report. For the `telemetry` category the data is sent to telemetry, for the other categories the data is shown in JSON format. *)
      location_reference : int option [@key "locationReference"] [@yojson.default None]; (** A reference that allows the client to request the location where the new value is declared. For example, if the logged value is function pointer, the adapter may be able to look up the function's location. This should be present only if the adapter is likely to be able to resolve the location.

      This reference shares the same lifetime as the `variablesReference`. See 'Lifetime of Object References' in the Overview section for details. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Breakpoint_event = struct
  let type_ = "breakpoint"

  module Payload = struct
    module Reason = struct
      (** The reason for the event. *)
      type t =
        | Changed [@name "changed"]
        | New [@name "new"]
        | Removed [@name "removed"]
        | Custom of string

      let of_yojson = function
        | `String "changed" -> Ok Changed
        | `String "new" -> Ok New
        | `String "removed" -> Ok Removed
        | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | Changed -> `String "changed"
        | New -> `String "new"
        | Removed -> `String "removed"
        | Custom str -> `String str
    end

    type t = {
      reason : Reason.t; (** The reason for the event. *)
      breakpoint : Breakpoint.t; (** The `id` attribute is used to find the target breakpoint, the other attributes are used as the new values. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Module_event = struct
  let type_ = "module"

  module Payload = struct
    module Reason = struct
      (** The reason for the event. *)
      type t =
        | New [@name "new"]
        | Changed [@name "changed"]
        | Removed [@name "removed"]

      let of_yojson = function
        | `String "new" -> Ok New
        | `String "changed" -> Ok Changed
        | `String "removed" -> Ok Removed
        | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | New -> `String "new"
        | Changed -> `String "changed"
        | Removed -> `String "removed"

    end

    type t = {
      reason : Reason.t; (** The reason for the event. *)
      module_ : Module.t [@key "module"]; (** The new, changed, or removed module. In case of `removed` only the module id is used. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Loaded_source_event = struct
  let type_ = "loadedSource"

  module Payload = struct
    module Reason = struct
      (** The reason for the event. *)
      type t =
        | New [@name "new"]
        | Changed [@name "changed"]
        | Removed [@name "removed"]

      let of_yojson = function
        | `String "new" -> Ok New
        | `String "changed" -> Ok Changed
        | `String "removed" -> Ok Removed
        | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | New -> `String "new"
        | Changed -> `String "changed"
        | Removed -> `String "removed"

    end

    type t = {
      reason : Reason.t; (** The reason for the event. *)
      source : Source.t; (** The new, changed, or removed source. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Process_event = struct
  let type_ = "process"

  module Payload = struct
    module Start_method = struct
      (** Describes how the debug engine started debugging this process. *)
      type t =
        | Launch [@name "launch"]
        | Attach [@name "attach"]
        | Attach_for_suspended_launch [@name "attachForSuspendedLaunch"]

      let of_yojson = function
        | `String "launch" -> Ok Launch
        | `String "attach" -> Ok Attach
        | `String "attachForSuspendedLaunch" -> Ok Attach_for_suspended_launch
        | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | Launch -> `String "launch"
        | Attach -> `String "attach"
        | Attach_for_suspended_launch -> `String "attachForSuspendedLaunch"

    end

    type t = {
      name : string; (** The logical name of the process. This is usually the full path to process's executable file. Example: /home/example/myproj/program.js. *)
      system_process_id : int option [@key "systemProcessId"] [@yojson.default None]; (** The process ID of the debugged process, as assigned by the operating system. This property should be omitted for logical processes that do not map to operating system processes on the machine. *)
      is_local_process : bool option [@key "isLocalProcess"] [@yojson.default None]; (** If true, the process is running on the same computer as the debug adapter. *)
      start_method : Start_method.t option [@key "startMethod"] [@yojson.default None]; (** Describes how the debug engine started debugging this process. *)
      pointer_size : int option [@key "pointerSize"] [@yojson.default None]; (** The size of a pointer or address for this process, in bits. This value may be used by clients when formatting addresses for display. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Capabilities_event = struct
  let type_ = "capabilities"

  module Payload = struct
    type t = {
      capabilities : Capabilities.t; (** The set of updated capabilities. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Progress_start_event = struct
  let type_ = "progressStart"

  module Payload = struct
    type t = {
      progress_id : string [@key "progressId"]; (** An ID that can be used in subsequent `progressUpdate` and `progressEnd` events to make them refer to the same progress reporting.
      IDs must be unique within a debug session. *)
      title : string; (** Short title of the progress reporting. Shown in the UI to describe the long running operation. *)
      request_id : int option [@key "requestId"] [@yojson.default None]; (** The request ID that this progress report is related to. If specified a debug adapter is expected to emit progress events for the long running request until the request has been either completed or cancelled.
      If the request ID is omitted, the progress report is assumed to be related to some general activity of the debug adapter. *)
      cancellable : bool option [@yojson.default None]; (** If true, the request that reports progress may be cancelled with a `cancel` request.
      So this property basically controls whether the client should use UX that supports cancellation.
      Clients that don't support cancellation are allowed to ignore the setting. *)
      message : string option [@yojson.default None]; (** More detailed progress message. *)
      percentage : float option [@yojson.default None]; (** Progress percentage to display. If omitted no percentage is shown. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Progress_update_event = struct
  let type_ = "progressUpdate"

  module Payload = struct
    type t = {
      progress_id : string [@key "progressId"]; (** The ID that was introduced in the initial `progressStart` event. *)
      message : string option [@yojson.default None]; (** More detailed progress message. If omitted, the previous message (if any) is used. *)
      percentage : float option [@yojson.default None]; (** Progress percentage to display. If omitted no percentage is shown. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Progress_end_event = struct
  let type_ = "progressEnd"

  module Payload = struct
    type t = {
      progress_id : string [@key "progressId"]; (** The ID that was introduced in the initial `ProgressStartEvent`. *)
      message : string option [@yojson.default None]; (** More detailed progress message. If omitted, the previous message (if any) is used. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Invalidated_event = struct
  let type_ = "invalidated"

  module Payload = struct
    type t = {
      areas : Invalidated_areas.t list option [@yojson.default None]; (** Set of logical areas that got invalidated. This property has a hint characteristic: a client can only be expected to make a 'best effort' in honoring the areas but there are no guarantees. If this property is missing, empty, or if values are not understood, the client should assume a single value `all`. *)
      thread_id : int option [@key "threadId"] [@yojson.default None]; (** If specified, the client only needs to refetch data related to this thread. *)
      stack_frame_id : int option [@key "stackFrameId"] [@yojson.default None]; (** If specified, the client only needs to refetch data related to this stack frame (and the `threadId` is ignored). *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

module Memory_event = struct
  let type_ = "memory"

  module Payload = struct
    type t = {
      memory_reference : string [@key "memoryReference"]; (** Memory reference of a memory range that has been updated. *)
      offset : int; (** Starting offset in bytes where memory has been updated. Can be negative. *)
      count : int; (** Number of bytes updated. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** The `cancel` request is used by the client in two situations:
- to indicate that it is no longer interested in the result produced by a specific request issued earlier
- to cancel a progress sequence.
Clients should only call this request if the corresponding capability `supportsCancelRequest` is true.
This request has a hint characteristic: a debug adapter can only be expected to make a 'best effort' in honoring this request but there are no guarantees.
The `cancel` request may return an error if it could not cancel an operation but a client should refrain from presenting this error to end users.
The request that got cancelled still needs to send a response back. This can either be a normal result (`success` attribute true) or an error response (`success` attribute false and the `message` set to `cancelled`).
Returning partial results from a cancelled request is possible but please note that a client has no generic way for detecting that a response is partial or not.
The progress that got cancelled still needs to send a `progressEnd` event back.
 A client should not assume that progress just got cancelled after sending the `cancel` request. *)
module Cancel_command = struct
  let type_ = "cancel"

  module Arguments = struct
    (** Arguments for `cancel` request. *)
    type t = {
      request_id : int option [@key "requestId"] [@yojson.default None]; (** The ID (attribute `seq`) of the request to cancel. If missing no request is cancelled.
      Both a `requestId` and a `progressId` can be specified in one request. *)
      progress_id : string option [@key "progressId"] [@yojson.default None]; (** The ID (attribute `progressId`) of the progress to cancel. If missing no progress is cancelled.
      Both a `requestId` and a `progressId` can be specified in one request. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** This request is sent from the debug adapter to the client to run a command in a terminal.
This is typically used to launch the debuggee in a terminal provided by the client.
This request should only be called if the corresponding client capability `supportsRunInTerminalRequest` is true.
Client implementations of `runInTerminal` are free to run the command however they choose including issuing the command to a command line interpreter (aka 'shell'). Argument strings passed to the `runInTerminal` request must arrive verbatim in the command to be run. As a consequence, clients which use a shell are responsible for escaping any special shell characters in the argument strings to prevent them from being interpreted (and modified) by the shell.
Some users may wish to take advantage of shell processing in the argument strings. For clients which implement `runInTerminal` using an intermediary shell, the `argsCanBeInterpretedByShell` property can be set to true. In this case the client is requested not to escape any special shell characters in the argument strings. *)
module Run_in_terminal_command = struct
  let type_ = "runInTerminal"

  module Arguments = struct
    module Kind = struct
      (** What kind of terminal to launch. Defaults to `integrated` if not specified. *)
      type t =
        | Integrated [@name "integrated"]
        | External [@name "external"]

      let of_yojson = function
        | `String "integrated" -> Ok Integrated
        | `String "external" -> Ok External
        | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | Integrated -> `String "integrated"
        | External -> `String "external"

    end

    module Env = struct
      (** Environment key-value pairs that are added to or removed from the default environment. *)
      type t = String_opt_dict.t
      [@@deriving yojson]
    end

    (** Arguments for `runInTerminal` request. *)
    type t = {
      kind : Kind.t option [@yojson.default None]; (** What kind of terminal to launch. Defaults to `integrated` if not specified. *)
      title : string option [@yojson.default None]; (** Title of the terminal. *)
      cwd : string; (** Working directory for the command. For non-empty, valid paths this typically results in execution of a change directory command. If `pathFormat` is set to `uri` in the `InitializeRequestArguments`, this must be a file URI. *)
      args : string list; (** List of arguments. The first argument is the command to run. *)
      env : Env.t option [@yojson.default None]; (** Environment key-value pairs that are added to or removed from the default environment. *)
      args_can_be_interpreted_by_shell : bool option [@key "argsCanBeInterpretedByShell"] [@yojson.default None]; (** This property should only be set if the corresponding capability `supportsArgsCanBeInterpretedByShell` is true. If the client uses an intermediary shell to launch the application, then the client must not attempt to escape characters with special meanings for the shell. The user is fully responsible for escaping as needed and that arguments using special characters may not be portable across shells. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      process_id : int option [@key "processId"] [@yojson.default None]; (** The process ID. *)
      shell_process_id : int option [@key "shellProcessId"] [@yojson.default None]; (** The process ID of the terminal shell. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** This request is sent from the debug adapter to the client to start a new debug session of the same type as the caller.
This request should only be sent if the corresponding client capability `supportsStartDebuggingRequest` is true.
A client implementation of `startDebugging` should start a new debug session (of the same type as the caller) in the same way that the caller's session was started. If the client supports hierarchical debug sessions, the newly created session can be treated as a child of the caller session. *)
module Start_debugging_command = struct
  let type_ = "startDebugging"

  module Arguments = struct
    module Configuration = struct
      (** Arguments passed to the new debug session. The arguments must only contain properties understood by the `launch` or `attach` requests of the debug adapter and they must not contain any client-specific properties (e.g. `type`) or client-specific features (e.g. substitutable 'variables'). *)
      type t = Yojson.Safe.t
      [@@deriving yojson]
    end

    module Output_presentation = struct
      (** Hints whether output of the child sessions should be presented separately or merged with that of the parent session's. *)
      type t =
        | Separate [@name "separate"]
        | Merge_with_parent [@name "mergeWithParent"]

      let of_yojson = function
        | `String "separate" -> Ok Separate
        | `String "mergeWithParent" -> Ok Merge_with_parent
        | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | Separate -> `String "separate"
        | Merge_with_parent -> `String "mergeWithParent"

    end

    module Request = struct
      (** Indicates whether the new debug session should be started with a `launch` or `attach` request. *)
      type t =
        | Launch [@name "launch"]
        | Attach [@name "attach"]

      let of_yojson = function
        | `String "launch" -> Ok Launch
        | `String "attach" -> Ok Attach
        | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | Launch -> `String "launch"
        | Attach -> `String "attach"

    end

    (** Arguments for `startDebugging` request. *)
    type t = {
      configuration : Configuration.t; (** Arguments passed to the new debug session. The arguments must only contain properties understood by the `launch` or `attach` requests of the debug adapter and they must not contain any client-specific properties (e.g. `type`) or client-specific features (e.g. substitutable 'variables'). *)
      output_presentation : Output_presentation.t option [@key "outputPresentation"] [@yojson.default None]; (** Hints whether output of the child sessions should be presented separately or merged with that of the parent session's. *)
      request : Request.t; (** Indicates whether the new debug session should be started with a `launch` or `attach` request. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** The `initialize` request is sent as the first request from the client to the debug adapter in order to configure it with client capabilities and to retrieve capabilities from the debug adapter.
Until the debug adapter has responded with an `initialize` response, the client must not send any additional requests or events to the debug adapter.
In addition the debug adapter is not allowed to send any requests or events to the client until it has responded with an `initialize` response.
The `initialize` request may only be sent once. *)
module Initialize_command = struct
  let type_ = "initialize"

  module Arguments = struct
    module Path_format = struct
      (** Determines in what format paths are specified. The default is `path`, which is the native format. *)
      type t =
        | Path [@name "path"]
        | Uri [@name "uri"]
        | Custom of string

      let of_yojson = function
        | `String "path" -> Ok Path
        | `String "uri" -> Ok Uri
        | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | Path -> `String "path"
        | Uri -> `String "uri"
        | Custom str -> `String str
    end

    (** Arguments for `initialize` request. *)
    type t = {
      client_id : string option [@key "clientID"] [@yojson.default None]; (** The ID of the client using this adapter. *)
      client_name : string option [@key "clientName"] [@yojson.default None]; (** The human-readable name of the client using this adapter. *)
      adapter_id : string [@key "adapterID"]; (** The ID of the debug adapter. *)
      locale : string option [@yojson.default None]; (** The ISO-639 locale of the client using this adapter, e.g. en-US or de-CH. *)
      lines_start_at1 : bool option [@key "linesStartAt1"] [@yojson.default None]; (** If true all line numbers are 1-based (default). *)
      columns_start_at1 : bool option [@key "columnsStartAt1"] [@yojson.default None]; (** If true all column numbers are 1-based (default). *)
      path_format : Path_format.t option [@key "pathFormat"] [@yojson.default None]; (** Determines in what format paths are specified. The default is `path`, which is the native format. *)
      supports_variable_type : bool option [@key "supportsVariableType"] [@yojson.default None]; (** Client supports the `type` attribute for variables. *)
      supports_variable_paging : bool option [@key "supportsVariablePaging"] [@yojson.default None]; (** Client supports the paging of variables. *)
      supports_run_in_terminal_request : bool option [@key "supportsRunInTerminalRequest"] [@yojson.default None]; (** Client supports the `runInTerminal` request. *)
      supports_memory_references : bool option [@key "supportsMemoryReferences"] [@yojson.default None]; (** Client supports memory references. *)
      supports_progress_reporting : bool option [@key "supportsProgressReporting"] [@yojson.default None]; (** Client supports progress reporting. *)
      supports_invalidated_event : bool option [@key "supportsInvalidatedEvent"] [@yojson.default None]; (** Client supports the `invalidated` event. *)
      supports_memory_event : bool option [@key "supportsMemoryEvent"] [@yojson.default None]; (** Client supports the `memory` event. *)
      supports_args_can_be_interpreted_by_shell : bool option [@key "supportsArgsCanBeInterpretedByShell"] [@yojson.default None]; (** Client supports the `argsCanBeInterpretedByShell` attribute on the `runInTerminal` request. *)
      supports_start_debugging_request : bool option [@key "supportsStartDebuggingRequest"] [@yojson.default None]; (** Client supports the `startDebugging` request. *)
      supports_ansistyling : bool option [@key "supportsANSIStyling"] [@yojson.default None]; (** The client will interpret ANSI escape sequences in the display of `OutputEvent.output` and `Variable.value` fields when `Capabilities.supportsANSIStyling` is also enabled. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    (** Information about the capabilities of a debug adapter. *)
    type t = Capabilities.t
    [@@deriving yojson]
  end
end

(** This request indicates that the client has finished initialization of the debug adapter.
So it is the last request in the sequence of configuration requests (which was started by the `initialized` event).
Clients should only call this request if the corresponding capability `supportsConfigurationDoneRequest` is true. *)
module Configuration_done_command = struct
  let type_ = "configurationDone"

  module Arguments = struct
    (** Arguments for `configurationDone` request. *)
    type t = Empty_dict.t
    [@@deriving yojson]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** This launch request is sent from the client to the debug adapter to start the debuggee with or without debugging (if `noDebug` is true).
Since launching is debugger/runtime specific, the arguments for this request are not part of this specification. *)
module Launch_command = struct
  let type_ = "launch"

  module Arguments = struct
    (** Arguments for `launch` request. Additional attributes are implementation specific. *)
    type t = {
      no_debug : bool option [@key "noDebug"] [@yojson.default None]; (** If true, the launch request should launch the program without enabling debugging. *)
      __restart : Any.t option [@yojson.default None]; (** Arbitrary data from the previous, restarted session.
      The data is sent as the `restart` attribute of the `terminated` event.
      The client should leave the data intact. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** The `attach` request is sent from the client to the debug adapter to attach to a debuggee that is already running.
Since attaching is debugger/runtime specific, the arguments for this request are not part of this specification. *)
module Attach_command = struct
  let type_ = "attach"

  module Arguments = struct
    (** Arguments for `attach` request. Additional attributes are implementation specific. *)
    type t = {
      __restart : Any.t option [@yojson.default None]; (** Arbitrary data from the previous, restarted session.
      The data is sent as the `restart` attribute of the `terminated` event.
      The client should leave the data intact. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** Restarts a debug session. Clients should only call this request if the corresponding capability `supportsRestartRequest` is true.
If the capability is missing or has the value false, a typical client emulates `restart` by terminating the debug adapter first and then launching it anew. *)
module Restart_command = struct
  let type_ = "restart"

  module Arguments = struct
    module Arguments = struct
      type t = {
        no_debug : bool option [@key "noDebug"] [@yojson.default None]; (** If true, the launch request should launch the program without enabling debugging. *)
        __restart : Any.t option [@yojson.default None]; (** Arbitrary data from the previous, restarted session.
        The data is sent as the `restart` attribute of the `terminated` event.
        The client should leave the data intact. *)
      }
      [@@deriving make, yojson {strict = false}]
    end

    (** Arguments for `restart` request. *)
    type t = {
      arguments : Arguments.t option [@yojson.default None];
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** The `disconnect` request asks the debug adapter to disconnect from the debuggee (thus ending the debug session) and then to shut down itself (the debug adapter).
In addition, the debug adapter must terminate the debuggee if it was started with the `launch` request. If an `attach` request was used to connect to the debuggee, then the debug adapter must not terminate the debuggee.
This implicit behavior of when to terminate the debuggee can be overridden with the `terminateDebuggee` argument (which is only supported by a debug adapter if the corresponding capability `supportTerminateDebuggee` is true). *)
module Disconnect_command = struct
  let type_ = "disconnect"

  module Arguments = struct
    (** Arguments for `disconnect` request. *)
    type t = {
      restart : bool option [@yojson.default None]; (** A value of true indicates that this `disconnect` request is part of a restart sequence. *)
      terminate_debuggee : bool option [@key "terminateDebuggee"] [@yojson.default None]; (** Indicates whether the debuggee should be terminated when the debugger is disconnected.
      If unspecified, the debug adapter is free to do whatever it thinks is best.
      The attribute is only honored by a debug adapter if the corresponding capability `supportTerminateDebuggee` is true. *)
      suspend_debuggee : bool option [@key "suspendDebuggee"] [@yojson.default None]; (** Indicates whether the debuggee should stay suspended when the debugger is disconnected.
      If unspecified, the debuggee should resume execution.
      The attribute is only honored by a debug adapter if the corresponding capability `supportSuspendDebuggee` is true. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** The `terminate` request is sent from the client to the debug adapter in order to shut down the debuggee gracefully. Clients should only call this request if the capability `supportsTerminateRequest` is true.
Typically a debug adapter implements `terminate` by sending a software signal which the debuggee intercepts in order to clean things up properly before terminating itself.
Please note that this request does not directly affect the state of the debug session: if the debuggee decides to veto the graceful shutdown for any reason by not terminating itself, then the debug session just continues.
Clients can surface the `terminate` request as an explicit command or they can integrate it into a two stage Stop command that first sends `terminate` to request a graceful shutdown, and if that fails uses `disconnect` for a forceful shutdown. *)
module Terminate_command = struct
  let type_ = "terminate"

  module Arguments = struct
    (** Arguments for `terminate` request. *)
    type t = {
      restart : bool option [@yojson.default None]; (** A value of true indicates that this `terminate` request is part of a restart sequence. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** The `breakpointLocations` request returns all possible locations for source breakpoints in a given range.
Clients should only call this request if the corresponding capability `supportsBreakpointLocationsRequest` is true. *)
module Breakpoint_locations_command = struct
  let type_ = "breakpointLocations"

  module Arguments = struct
    (** Arguments for `breakpointLocations` request. *)
    type t = {
      source : Source.t; (** The source location of the breakpoints; either `source.path` or `source.sourceReference` must be specified. *)
      line : int; (** Start line of range to search possible breakpoint locations in. If only the line is specified, the request returns all possible locations in that line. *)
      column : int option [@yojson.default None]; (** Start position within `line` to search possible breakpoint locations in. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. If no column is given, the first position in the start line is assumed. *)
      end_line : int option [@key "endLine"] [@yojson.default None]; (** End line of range to search possible breakpoint locations in. If no end line is given, then the end line is assumed to be the start line. *)
      end_column : int option [@key "endColumn"] [@yojson.default None]; (** End position within `endLine` to search possible breakpoint locations in. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. If no end column is given, the last position in the end line is assumed. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      breakpoints : Breakpoint_location.t list; (** Sorted set of possible breakpoint locations. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Sets multiple breakpoints for a single source and clears all previous breakpoints in that source.
To clear all breakpoint for a source, specify an empty array.
When a breakpoint is hit, a `stopped` event (with reason `breakpoint`) is generated. *)
module Set_breakpoints_command = struct
  let type_ = "setBreakpoints"

  module Arguments = struct
    (** Arguments for `setBreakpoints` request. *)
    type t = {
      source : Source.t; (** The source location of the breakpoints; either `source.path` or `source.sourceReference` must be specified. *)
      breakpoints : Source_breakpoint.t list option [@yojson.default None]; (** The code locations of the breakpoints. *)
      lines : int list option [@yojson.default None]; (** Deprecated: The code locations of the breakpoints. *)
      source_modified : bool option [@key "sourceModified"] [@yojson.default None]; (** A value of true indicates that the underlying source has been modified which results in new breakpoint locations. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      breakpoints : Breakpoint.t list; (** Information about the breakpoints.
      The array elements are in the same order as the elements of the `breakpoints` (or the deprecated `lines`) array in the arguments. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Replaces all existing function breakpoints with new function breakpoints.
To clear all function breakpoints, specify an empty array.
When a function breakpoint is hit, a `stopped` event (with reason `function breakpoint`) is generated.
Clients should only call this request if the corresponding capability `supportsFunctionBreakpoints` is true. *)
module Set_function_breakpoints_command = struct
  let type_ = "setFunctionBreakpoints"

  module Arguments = struct
    (** Arguments for `setFunctionBreakpoints` request. *)
    type t = {
      breakpoints : Function_breakpoint.t list; (** The function names of the breakpoints. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      breakpoints : Breakpoint.t list; (** Information about the breakpoints. The array elements correspond to the elements of the `breakpoints` array. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** The request configures the debugger's response to thrown exceptions. Each of the `filters`, `filterOptions`, and `exceptionOptions` in the request are independent configurations to a debug adapter indicating a kind of exception to catch. An exception thrown in a program should result in a `stopped` event from the debug adapter (with reason `exception`) if any of the configured filters match.
Clients should only call this request if the corresponding capability `exceptionBreakpointFilters` returns one or more filters. *)
module Set_exception_breakpoints_command = struct
  let type_ = "setExceptionBreakpoints"

  module Arguments = struct
    (** Arguments for `setExceptionBreakpoints` request. *)
    type t = {
      filters : string list; (** Set of exception filters specified by their ID. The set of all possible exception filters is defined by the `exceptionBreakpointFilters` capability. The `filter` and `filterOptions` sets are additive. *)
      filter_options : Exception_filter_options.t list option [@key "filterOptions"] [@yojson.default None]; (** Set of exception filters and their options. The set of all possible exception filters is defined by the `exceptionBreakpointFilters` capability. This attribute is only honored by a debug adapter if the corresponding capability `supportsExceptionFilterOptions` is true. The `filter` and `filterOptions` sets are additive. *)
      exception_options : Exception_options.t list option [@key "exceptionOptions"] [@yojson.default None]; (** Configuration options for selected exceptions.
      The attribute is only honored by a debug adapter if the corresponding capability `supportsExceptionOptions` is true. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      breakpoints : Breakpoint.t list option [@yojson.default None]; (** Information about the exception breakpoints or filters.
      The breakpoints returned are in the same order as the elements of the `filters`, `filterOptions`, `exceptionOptions` arrays in the arguments. If both `filters` and `filterOptions` are given, the returned array must start with `filters` information first, followed by `filterOptions` information. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Obtains information on a possible data breakpoint that could be set on an expression or variable.
Clients should only call this request if the corresponding capability `supportsDataBreakpoints` is true. *)
module Data_breakpoint_info_command = struct
  let type_ = "dataBreakpointInfo"

  module Arguments = struct
    (** Arguments for `dataBreakpointInfo` request. *)
    type t = {
      variables_reference : int option [@key "variablesReference"] [@yojson.default None]; (** Reference to the variable container if the data breakpoint is requested for a child of the container. The `variablesReference` must have been obtained in the current suspended state. See 'Lifetime of Object References' in the Overview section for details. *)
      name : string; (** The name of the variable's child to obtain data breakpoint information for.
      If `variablesReference` isn't specified, this can be an expression, or an address if `asAddress` is also true. *)
      frame_id : int option [@key "frameId"] [@yojson.default None]; (** When `name` is an expression, evaluate it in the scope of this stack frame. If not specified, the expression is evaluated in the global scope. When `variablesReference` is specified, this property has no effect. *)
      bytes : int option [@yojson.default None]; (** If specified, a debug adapter should return information for the range of memory extending `bytes` number of bytes from the address or variable specified by `name`. Breakpoints set using the resulting data ID should pause on data access anywhere within that range.

      Clients may set this property only if the `supportsDataBreakpointBytes` capability is true. *)
      as_address : bool option [@key "asAddress"] [@yojson.default None]; (** If `true`, the `name` is a memory address and the debugger should interpret it as a decimal value, or hex value if it is prefixed with `0x`.

      Clients may set this property only if the `supportsDataBreakpointBytes`
      capability is true. *)
      mode : string option [@yojson.default None]; (** The mode of the desired breakpoint. If defined, this must be one of the `breakpointModes` the debug adapter advertised in its `Capabilities`. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      data_id : string option [@key "dataId"]; (** An identifier for the data on which a data breakpoint can be registered with the `setDataBreakpoints` request or null if no data breakpoint is available. If a `variablesReference` or `frameId` is passed, the `dataId` is valid in the current suspended state, otherwise it's valid indefinitely. See 'Lifetime of Object References' in the Overview section for details. Breakpoints set using the `dataId` in the `setDataBreakpoints` request may outlive the lifetime of the associated `dataId`. *)
      description : string; (** UI string that describes on what data the breakpoint is set on or why a data breakpoint is not available. *)
      access_types : Data_breakpoint_access_type.t list option [@key "accessTypes"] [@yojson.default None]; (** Attribute lists the available access types for a potential data breakpoint. A UI client could surface this information. *)
      can_persist : bool option [@key "canPersist"] [@yojson.default None]; (** Attribute indicates that a potential data breakpoint could be persisted across sessions. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Replaces all existing data breakpoints with new data breakpoints.
To clear all data breakpoints, specify an empty array.
When a data breakpoint is hit, a `stopped` event (with reason `data breakpoint`) is generated.
Clients should only call this request if the corresponding capability `supportsDataBreakpoints` is true. *)
module Set_data_breakpoints_command = struct
  let type_ = "setDataBreakpoints"

  module Arguments = struct
    (** Arguments for `setDataBreakpoints` request. *)
    type t = {
      breakpoints : Data_breakpoint.t list; (** The contents of this array replaces all existing data breakpoints. An empty array clears all data breakpoints. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      breakpoints : Breakpoint.t list; (** Information about the data breakpoints. The array elements correspond to the elements of the input argument `breakpoints` array. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Replaces all existing instruction breakpoints. Typically, instruction breakpoints would be set from a disassembly window. 
To clear all instruction breakpoints, specify an empty array.
When an instruction breakpoint is hit, a `stopped` event (with reason `instruction breakpoint`) is generated.
Clients should only call this request if the corresponding capability `supportsInstructionBreakpoints` is true. *)
module Set_instruction_breakpoints_command = struct
  let type_ = "setInstructionBreakpoints"

  module Arguments = struct
    (** Arguments for `setInstructionBreakpoints` request *)
    type t = {
      breakpoints : Instruction_breakpoint.t list; (** The instruction references of the breakpoints *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      breakpoints : Breakpoint.t list; (** Information about the breakpoints. The array elements correspond to the elements of the `breakpoints` array. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** The request resumes execution of all threads. If the debug adapter supports single thread execution (see capability `supportsSingleThreadExecutionRequests`), setting the `singleThread` argument to true resumes only the specified thread. If not all threads were resumed, the `allThreadsContinued` attribute of the response should be set to false. *)
module Continue_command = struct
  let type_ = "continue"

  module Arguments = struct
    (** Arguments for `continue` request. *)
    type t = {
      thread_id : int [@key "threadId"]; (** Specifies the active thread. If the debug adapter supports single thread execution (see `supportsSingleThreadExecutionRequests`) and the argument `singleThread` is true, only the thread with this ID is resumed. *)
      single_thread : bool option [@key "singleThread"] [@yojson.default None]; (** If this flag is true, execution is resumed only for the thread with given `threadId`. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      all_threads_continued : bool option [@key "allThreadsContinued"] [@yojson.default None]; (** If omitted or set to `true`, this response signals to the client that all threads have been resumed. The value `false` indicates that not all threads were resumed. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** The request executes one step (in the given granularity) for the specified thread and allows all other threads to run freely by resuming them.
If the debug adapter supports single thread execution (see capability `supportsSingleThreadExecutionRequests`), setting the `singleThread` argument to true prevents other suspended threads from resuming.
The debug adapter first sends the response and then a `stopped` event (with reason `step`) after the step has completed. *)
module Next_command = struct
  let type_ = "next"

  module Arguments = struct
    (** Arguments for `next` request. *)
    type t = {
      thread_id : int [@key "threadId"]; (** Specifies the thread for which to resume execution for one step (of the given granularity). *)
      single_thread : bool option [@key "singleThread"] [@yojson.default None]; (** If this flag is true, all other suspended threads are not resumed. *)
      granularity : Stepping_granularity.t option [@yojson.default None]; (** Stepping granularity. If no granularity is specified, a granularity of `statement` is assumed. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** The request resumes the given thread to step into a function/method and allows all other threads to run freely by resuming them.
If the debug adapter supports single thread execution (see capability `supportsSingleThreadExecutionRequests`), setting the `singleThread` argument to true prevents other suspended threads from resuming.
If the request cannot step into a target, `stepIn` behaves like the `next` request.
The debug adapter first sends the response and then a `stopped` event (with reason `step`) after the step has completed.
If there are multiple function/method calls (or other targets) on the source line,
the argument `targetId` can be used to control into which target the `stepIn` should occur.
The list of possible targets for a given source line can be retrieved via the `stepInTargets` request. *)
module Step_in_command = struct
  let type_ = "stepIn"

  module Arguments = struct
    (** Arguments for `stepIn` request. *)
    type t = {
      thread_id : int [@key "threadId"]; (** Specifies the thread for which to resume execution for one step-into (of the given granularity). *)
      single_thread : bool option [@key "singleThread"] [@yojson.default None]; (** If this flag is true, all other suspended threads are not resumed. *)
      target_id : int option [@key "targetId"] [@yojson.default None]; (** Id of the target to step into. *)
      granularity : Stepping_granularity.t option [@yojson.default None]; (** Stepping granularity. If no granularity is specified, a granularity of `statement` is assumed. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** The request resumes the given thread to step out (return) from a function/method and allows all other threads to run freely by resuming them.
If the debug adapter supports single thread execution (see capability `supportsSingleThreadExecutionRequests`), setting the `singleThread` argument to true prevents other suspended threads from resuming.
The debug adapter first sends the response and then a `stopped` event (with reason `step`) after the step has completed. *)
module Step_out_command = struct
  let type_ = "stepOut"

  module Arguments = struct
    (** Arguments for `stepOut` request. *)
    type t = {
      thread_id : int [@key "threadId"]; (** Specifies the thread for which to resume execution for one step-out (of the given granularity). *)
      single_thread : bool option [@key "singleThread"] [@yojson.default None]; (** If this flag is true, all other suspended threads are not resumed. *)
      granularity : Stepping_granularity.t option [@yojson.default None]; (** Stepping granularity. If no granularity is specified, a granularity of `statement` is assumed. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** The request executes one backward step (in the given granularity) for the specified thread and allows all other threads to run backward freely by resuming them.
If the debug adapter supports single thread execution (see capability `supportsSingleThreadExecutionRequests`), setting the `singleThread` argument to true prevents other suspended threads from resuming.
The debug adapter first sends the response and then a `stopped` event (with reason `step`) after the step has completed.
Clients should only call this request if the corresponding capability `supportsStepBack` is true. *)
module Step_back_command = struct
  let type_ = "stepBack"

  module Arguments = struct
    (** Arguments for `stepBack` request. *)
    type t = {
      thread_id : int [@key "threadId"]; (** Specifies the thread for which to resume execution for one step backwards (of the given granularity). *)
      single_thread : bool option [@key "singleThread"] [@yojson.default None]; (** If this flag is true, all other suspended threads are not resumed. *)
      granularity : Stepping_granularity.t option [@yojson.default None]; (** Stepping granularity to step. If no granularity is specified, a granularity of `statement` is assumed. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** The request resumes backward execution of all threads. If the debug adapter supports single thread execution (see capability `supportsSingleThreadExecutionRequests`), setting the `singleThread` argument to true resumes only the specified thread. If not all threads were resumed, the `allThreadsContinued` attribute of the response should be set to false.
Clients should only call this request if the corresponding capability `supportsStepBack` is true. *)
module Reverse_continue_command = struct
  let type_ = "reverseContinue"

  module Arguments = struct
    (** Arguments for `reverseContinue` request. *)
    type t = {
      thread_id : int [@key "threadId"]; (** Specifies the active thread. If the debug adapter supports single thread execution (see `supportsSingleThreadExecutionRequests`) and the `singleThread` argument is true, only the thread with this ID is resumed. *)
      single_thread : bool option [@key "singleThread"] [@yojson.default None]; (** If this flag is true, backward execution is resumed only for the thread with given `threadId`. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** The request restarts execution of the specified stack frame.
The debug adapter first sends the response and then a `stopped` event (with reason `restart`) after the restart has completed.
Clients should only call this request if the corresponding capability `supportsRestartFrame` is true. *)
module Restart_frame_command = struct
  let type_ = "restartFrame"

  module Arguments = struct
    (** Arguments for `restartFrame` request. *)
    type t = {
      frame_id : int [@key "frameId"]; (** Restart the stack frame identified by `frameId`. The `frameId` must have been obtained in the current suspended state. See 'Lifetime of Object References' in the Overview section for details. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** The request sets the location where the debuggee will continue to run.
This makes it possible to skip the execution of code or to execute code again.
The code between the current location and the goto target is not executed but skipped.
The debug adapter first sends the response and then a `stopped` event with reason `goto`.
Clients should only call this request if the corresponding capability `supportsGotoTargetsRequest` is true (because only then goto targets exist that can be passed as arguments). *)
module Goto_command = struct
  let type_ = "goto"

  module Arguments = struct
    (** Arguments for `goto` request. *)
    type t = {
      thread_id : int [@key "threadId"]; (** Set the goto target for this thread. *)
      target_id : int [@key "targetId"]; (** The location where the debuggee will continue to run. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** The request suspends the debuggee.
The debug adapter first sends the response and then a `stopped` event (with reason `pause`) after the thread has been paused successfully. *)
module Pause_command = struct
  let type_ = "pause"

  module Arguments = struct
    (** Arguments for `pause` request. *)
    type t = {
      thread_id : int [@key "threadId"]; (** Pause execution for this thread. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** The request returns a stacktrace from the current execution state of a given thread.
A client can request all stack frames by omitting the startFrame and levels arguments. For performance-conscious clients and if the corresponding capability `supportsDelayedStackTraceLoading` is true, stack frames can be retrieved in a piecemeal way with the `startFrame` and `levels` arguments. The response of the `stackTrace` request may contain a `totalFrames` property that hints at the total number of frames in the stack. If a client needs this total number upfront, it can issue a request for a single (first) frame and depending on the value of `totalFrames` decide how to proceed. In any case a client should be prepared to receive fewer frames than requested, which is an indication that the end of the stack has been reached. *)
module Stack_trace_command = struct
  let type_ = "stackTrace"

  module Arguments = struct
    (** Arguments for `stackTrace` request. *)
    type t = {
      thread_id : int [@key "threadId"]; (** Retrieve the stacktrace for this thread. *)
      start_frame : int option [@key "startFrame"] [@yojson.default None]; (** The index of the first frame to return; if omitted frames start at 0. *)
      levels : int option [@yojson.default None]; (** The maximum number of frames to return. If levels is not specified or 0, all frames are returned. *)
      format : Stack_frame_format.t option [@yojson.default None]; (** Specifies details on how to format the returned `StackFrame.name`. The debug adapter may format requested details in any way that would make sense to a developer.
      The attribute is only honored by a debug adapter if the corresponding capability `supportsValueFormattingOptions` is true. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      stack_frames : Stack_frame.t list [@key "stackFrames"]; (** The frames of the stack frame. If the array has length zero, there are no stack frames available.
      This means that there is no location information available. *)
      total_frames : int option [@key "totalFrames"] [@yojson.default None]; (** The total number of frames available in the stack. If omitted or if `totalFrames` is larger than the available frames, a client is expected to request frames until a request returns less frames than requested (which indicates the end of the stack). Returning monotonically increasing `totalFrames` values for subsequent requests can be used to enforce paging in the client. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** The request returns the variable scopes for a given stack frame ID. *)
module Scopes_command = struct
  let type_ = "scopes"

  module Arguments = struct
    (** Arguments for `scopes` request. *)
    type t = {
      frame_id : int [@key "frameId"]; (** Retrieve the scopes for the stack frame identified by `frameId`. The `frameId` must have been obtained in the current suspended state. See 'Lifetime of Object References' in the Overview section for details. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      scopes : Scope.t list; (** The scopes of the stack frame. If the array has length zero, there are no scopes available. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Retrieves all child variables for the given variable reference.
A filter can be used to limit the fetched children to either named or indexed children. *)
module Variables_command = struct
  let type_ = "variables"

  module Arguments = struct
    module Filter = struct
      (** Filter to limit the child variables to either named or indexed. If omitted, both types are fetched. *)
      type t =
        | Indexed [@name "indexed"]
        | Named [@name "named"]

      let of_yojson = function
        | `String "indexed" -> Ok Indexed
        | `String "named" -> Ok Named
        | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | Indexed -> `String "indexed"
        | Named -> `String "named"

    end

    (** Arguments for `variables` request. *)
    type t = {
      variables_reference : int [@key "variablesReference"]; (** The variable for which to retrieve its children. The `variablesReference` must have been obtained in the current suspended state. See 'Lifetime of Object References' in the Overview section for details. *)
      filter : Filter.t option [@yojson.default None]; (** Filter to limit the child variables to either named or indexed. If omitted, both types are fetched. *)
      start : int option [@yojson.default None]; (** The index of the first variable to return; if omitted children start at 0. If the value of `start` exceeeds the number of available variables, the debug adapter should return an empty array.
      The attribute is only honored by a debug adapter if the corresponding capability `supportsVariablePaging` is true. *)
      count : int option [@yojson.default None]; (** The number of variables to return. If count is missing or 0, all variables are returned. If fewer than `count` variables are returned, the client should assume no further variables are available.
      The attribute is only honored by a debug adapter if the corresponding capability `supportsVariablePaging` is true. *)
      format : Value_format.t option [@yojson.default None]; (** Specifies details on how to format the Variable values.
      The attribute is only honored by a debug adapter if the corresponding capability `supportsValueFormattingOptions` is true. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      variables : Variable.t list; (** All (or a range) of variables for the given variable reference. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Set the variable with the given name in the variable container to a new value. Clients should only call this request if the corresponding capability `supportsSetVariable` is true.
If a debug adapter implements both `setVariable` and `setExpression`, a client will only use `setExpression` if the variable has an `evaluateName` property. *)
module Set_variable_command = struct
  let type_ = "setVariable"

  module Arguments = struct
    (** Arguments for `setVariable` request. *)
    type t = {
      variables_reference : int [@key "variablesReference"]; (** The reference of the variable container. The `variablesReference` must have been obtained in the current suspended state. See 'Lifetime of Object References' in the Overview section for details. *)
      name : string; (** The name of the variable in the container. *)
      value : string; (** The value of the variable. *)
      format : Value_format.t option [@yojson.default None]; (** Specifies details on how to format the response value. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      value : string; (** The new value of the variable. *)
      type_ : string option [@key "type"] [@yojson.default None]; (** The type of the new value. Typically shown in the UI when hovering over the value. *)
      variables_reference : int option [@key "variablesReference"] [@yojson.default None]; (** If `variablesReference` is > 0, the new value is structured and its children can be retrieved by passing `variablesReference` to the `variables` request as long as execution remains suspended. See 'Lifetime of Object References' in the Overview section for details.

      If this property is included in the response, any `variablesReference` previously associated with the updated variable, and those of its children, are no longer valid. *)
      named_variables : int option [@key "namedVariables"] [@yojson.default None]; (** The number of named child variables.
      The client can use this information to present the variables in a paged UI and fetch them in chunks.
      The value should be less than or equal to 2147483647 (2^31-1). *)
      indexed_variables : int option [@key "indexedVariables"] [@yojson.default None]; (** The number of indexed child variables.
      The client can use this information to present the variables in a paged UI and fetch them in chunks.
      The value should be less than or equal to 2147483647 (2^31-1). *)
      memory_reference : string option [@key "memoryReference"] [@yojson.default None]; (** A memory reference to a location appropriate for this result.
      For pointer type eval results, this is generally a reference to the memory address contained in the pointer.
      This attribute may be returned by a debug adapter if corresponding capability `supportsMemoryReferences` is true. *)
      value_location_reference : int option [@key "valueLocationReference"] [@yojson.default None]; (** A reference that allows the client to request the location where the new value is declared. For example, if the new value is function pointer, the adapter may be able to look up the function's location. This should be present only if the adapter is likely to be able to resolve the location.

      This reference shares the same lifetime as the `variablesReference`. See 'Lifetime of Object References' in the Overview section for details. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** The request retrieves the source code for a given source reference. *)
module Source_command = struct
  let type_ = "source"

  module Arguments = struct
    (** Arguments for `source` request. *)
    type t = {
      source : Source.t option [@yojson.default None]; (** Specifies the source content to load. Either `source.path` or `source.sourceReference` must be specified. *)
      source_reference : int [@key "sourceReference"]; (** The reference to the source. This is the same as `source.sourceReference`.
      This is provided for backward compatibility since old clients do not understand the `source` attribute. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      content : string; (** Content of the source reference. *)
      mime_type : string option [@key "mimeType"] [@yojson.default None]; (** Content type (MIME type) of the source. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** The request retrieves a list of all threads. *)
module Threads_command = struct
  let type_ = "threads"

  module Arguments = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end

  module Result = struct
    type t = {
      threads : Thread.t list; (** All threads. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** The request terminates the threads with the given ids.
Clients should only call this request if the corresponding capability `supportsTerminateThreadsRequest` is true. *)
module Terminate_threads_command = struct
  let type_ = "terminateThreads"

  module Arguments = struct
    (** Arguments for `terminateThreads` request. *)
    type t = {
      thread_ids : int list option [@key "threadIds"] [@yojson.default None]; (** Ids of threads to be terminated. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = Empty_dict.t
    [@@deriving yojson]
  end
end

(** Modules can be retrieved from the debug adapter with this request which can either return all modules or a range of modules to support paging.
Clients should only call this request if the corresponding capability `supportsModulesRequest` is true. *)
module Modules_command = struct
  let type_ = "modules"

  module Arguments = struct
    (** Arguments for `modules` request. *)
    type t = {
      start_module : int option [@key "startModule"] [@yojson.default None]; (** The index of the first module to return; if omitted modules start at 0. *)
      module_count : int option [@key "moduleCount"] [@yojson.default None]; (** The number of modules to return. If `moduleCount` is not specified or 0, all modules are returned. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      modules : Module.t list; (** All modules or range of modules. *)
      total_modules : int option [@key "totalModules"] [@yojson.default None]; (** The total number of modules available. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Retrieves the set of all sources currently loaded by the debugged process.
Clients should only call this request if the corresponding capability `supportsLoadedSourcesRequest` is true. *)
module Loaded_sources_command = struct
  let type_ = "loadedSources"

  module Arguments = struct
    (** Arguments for `loadedSources` request. *)
    type t = Empty_dict.t
    [@@deriving yojson]
  end

  module Result = struct
    type t = {
      sources : Source.t list; (** Set of loaded sources. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Evaluates the given expression in the context of a stack frame.
The expression has access to any variables and arguments that are in scope. *)
module Evaluate_command = struct
  let type_ = "evaluate"

  module Arguments = struct
    module Context = struct
      (** The context in which the evaluate request is used. *)
      type t =
        | Watch [@name "watch"]
        | Repl [@name "repl"]
        | Hover [@name "hover"]
        | Clipboard [@name "clipboard"]
        | Variables [@name "variables"]
        | Custom of string

      let of_yojson = function
        | `String "watch" -> Ok Watch
        | `String "repl" -> Ok Repl
        | `String "hover" -> Ok Hover
        | `String "clipboard" -> Ok Clipboard
        | `String "variables" -> Ok Variables
        | `String str -> Ok (Custom str)  | _ -> Error (print_exn_at_loc [%here])

      let to_yojson = function
        | Watch -> `String "watch"
        | Repl -> `String "repl"
        | Hover -> `String "hover"
        | Clipboard -> `String "clipboard"
        | Variables -> `String "variables"
        | Custom str -> `String str
    end

    (** Arguments for `evaluate` request. *)
    type t = {
      expression : string; (** The expression to evaluate. *)
      frame_id : int option [@key "frameId"] [@yojson.default None]; (** Evaluate the expression in the scope of this stack frame. If not specified, the expression is evaluated in the global scope. *)
      line : int option [@yojson.default None]; (** The contextual line where the expression should be evaluated. In the 'hover' context, this should be set to the start of the expression being hovered. *)
      column : int option [@yojson.default None]; (** The contextual column where the expression should be evaluated. This may be provided if `line` is also provided.

      It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
      source : Source.t option [@yojson.default None]; (** The contextual source in which the `line` is found. This must be provided if `line` is provided. *)
      context : Context.t option [@yojson.default None]; (** The context in which the evaluate request is used. *)
      format : Value_format.t option [@yojson.default None]; (** Specifies details on how to format the result.
      The attribute is only honored by a debug adapter if the corresponding capability `supportsValueFormattingOptions` is true. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      result : string; (** The result of the evaluate request. *)
      type_ : string option [@key "type"] [@yojson.default None]; (** The type of the evaluate result.
      This attribute should only be returned by a debug adapter if the corresponding capability `supportsVariableType` is true. *)
      presentation_hint : Variable_presentation_hint.t option [@key "presentationHint"] [@yojson.default None]; (** Properties of an evaluate result that can be used to determine how to render the result in the UI. *)
      variables_reference : int [@key "variablesReference"]; (** If `variablesReference` is > 0, the evaluate result is structured and its children can be retrieved by passing `variablesReference` to the `variables` request as long as execution remains suspended. See 'Lifetime of Object References' in the Overview section for details. *)
      named_variables : int option [@key "namedVariables"] [@yojson.default None]; (** The number of named child variables.
      The client can use this information to present the variables in a paged UI and fetch them in chunks.
      The value should be less than or equal to 2147483647 (2^31-1). *)
      indexed_variables : int option [@key "indexedVariables"] [@yojson.default None]; (** The number of indexed child variables.
      The client can use this information to present the variables in a paged UI and fetch them in chunks.
      The value should be less than or equal to 2147483647 (2^31-1). *)
      memory_reference : string option [@key "memoryReference"] [@yojson.default None]; (** A memory reference to a location appropriate for this result.
      For pointer type eval results, this is generally a reference to the memory address contained in the pointer.
      This attribute may be returned by a debug adapter if corresponding capability `supportsMemoryReferences` is true. *)
      value_location_reference : int option [@key "valueLocationReference"] [@yojson.default None]; (** A reference that allows the client to request the location where the returned value is declared. For example, if a function pointer is returned, the adapter may be able to look up the function's location. This should be present only if the adapter is likely to be able to resolve the location.

      This reference shares the same lifetime as the `variablesReference`. See 'Lifetime of Object References' in the Overview section for details. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Evaluates the given `value` expression and assigns it to the `expression` which must be a modifiable l-value.
The expressions have access to any variables and arguments that are in scope of the specified frame.
Clients should only call this request if the corresponding capability `supportsSetExpression` is true.
If a debug adapter implements both `setExpression` and `setVariable`, a client uses `setExpression` if the variable has an `evaluateName` property. *)
module Set_expression_command = struct
  let type_ = "setExpression"

  module Arguments = struct
    (** Arguments for `setExpression` request. *)
    type t = {
      expression : string; (** The l-value expression to assign to. *)
      value : string; (** The value expression to assign to the l-value expression. *)
      frame_id : int option [@key "frameId"] [@yojson.default None]; (** Evaluate the expressions in the scope of this stack frame. If not specified, the expressions are evaluated in the global scope. *)
      format : Value_format.t option [@yojson.default None]; (** Specifies how the resulting value should be formatted. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      value : string; (** The new value of the expression. *)
      type_ : string option [@key "type"] [@yojson.default None]; (** The type of the value.
      This attribute should only be returned by a debug adapter if the corresponding capability `supportsVariableType` is true. *)
      presentation_hint : Variable_presentation_hint.t option [@key "presentationHint"] [@yojson.default None]; (** Properties of a value that can be used to determine how to render the result in the UI. *)
      variables_reference : int option [@key "variablesReference"] [@yojson.default None]; (** If `variablesReference` is > 0, the evaluate result is structured and its children can be retrieved by passing `variablesReference` to the `variables` request as long as execution remains suspended. See 'Lifetime of Object References' in the Overview section for details. *)
      named_variables : int option [@key "namedVariables"] [@yojson.default None]; (** The number of named child variables.
      The client can use this information to present the variables in a paged UI and fetch them in chunks.
      The value should be less than or equal to 2147483647 (2^31-1). *)
      indexed_variables : int option [@key "indexedVariables"] [@yojson.default None]; (** The number of indexed child variables.
      The client can use this information to present the variables in a paged UI and fetch them in chunks.
      The value should be less than or equal to 2147483647 (2^31-1). *)
      memory_reference : string option [@key "memoryReference"] [@yojson.default None]; (** A memory reference to a location appropriate for this result.
      For pointer type eval results, this is generally a reference to the memory address contained in the pointer.
      This attribute may be returned by a debug adapter if corresponding capability `supportsMemoryReferences` is true. *)
      value_location_reference : int option [@key "valueLocationReference"] [@yojson.default None]; (** A reference that allows the client to request the location where the new value is declared. For example, if the new value is function pointer, the adapter may be able to look up the function's location. This should be present only if the adapter is likely to be able to resolve the location.

      This reference shares the same lifetime as the `variablesReference`. See 'Lifetime of Object References' in the Overview section for details. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** This request retrieves the possible step-in targets for the specified stack frame.
These targets can be used in the `stepIn` request.
Clients should only call this request if the corresponding capability `supportsStepInTargetsRequest` is true. *)
module Step_in_targets_command = struct
  let type_ = "stepInTargets"

  module Arguments = struct
    (** Arguments for `stepInTargets` request. *)
    type t = {
      frame_id : int [@key "frameId"]; (** The stack frame for which to retrieve the possible step-in targets. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      targets : Step_in_target.t list; (** The possible step-in targets of the specified source location. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** This request retrieves the possible goto targets for the specified source location.
These targets can be used in the `goto` request.
Clients should only call this request if the corresponding capability `supportsGotoTargetsRequest` is true. *)
module Goto_targets_command = struct
  let type_ = "gotoTargets"

  module Arguments = struct
    (** Arguments for `gotoTargets` request. *)
    type t = {
      source : Source.t; (** The source location for which the goto targets are determined. *)
      line : int; (** The line location for which the goto targets are determined. *)
      column : int option [@yojson.default None]; (** The position within `line` for which the goto targets are determined. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      targets : Goto_target.t list; (** The possible goto targets of the specified location. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Returns a list of possible completions for a given caret position and text.
Clients should only call this request if the corresponding capability `supportsCompletionsRequest` is true. *)
module Completions_command = struct
  let type_ = "completions"

  module Arguments = struct
    (** Arguments for `completions` request. *)
    type t = {
      frame_id : int option [@key "frameId"] [@yojson.default None]; (** Returns completions in the scope of this stack frame. If not specified, the completions are returned for the global scope. *)
      text : string; (** One or more source lines. Typically this is the text users have typed into the debug console before they asked for completion. *)
      column : int; (** The position within `text` for which to determine the completion proposals. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
      line : int option [@yojson.default None]; (** A line for which to determine the completion proposals. If missing the first line of the text is assumed. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      targets : Completion_item.t list; (** The possible completions for . *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Retrieves the details of the exception that caused this event to be raised.
Clients should only call this request if the corresponding capability `supportsExceptionInfoRequest` is true. *)
module Exception_info_command = struct
  let type_ = "exceptionInfo"

  module Arguments = struct
    (** Arguments for `exceptionInfo` request. *)
    type t = {
      thread_id : int [@key "threadId"]; (** Thread for which exception information should be retrieved. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      exception_id : string [@key "exceptionId"]; (** ID of the exception that was thrown. *)
      description : string option [@yojson.default None]; (** Descriptive text for the exception. *)
      break_mode : Exception_break_mode.t [@key "breakMode"]; (** Mode that caused the exception notification to be raised. *)
      details : Exception_details.t option [@yojson.default None]; (** Detailed information about the exception. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Reads bytes from memory at the provided location.
Clients should only call this request if the corresponding capability `supportsReadMemoryRequest` is true. *)
module Read_memory_command = struct
  let type_ = "readMemory"

  module Arguments = struct
    (** Arguments for `readMemory` request. *)
    type t = {
      memory_reference : string [@key "memoryReference"]; (** Memory reference to the base location from which data should be read. *)
      offset : int option [@yojson.default None]; (** Offset (in bytes) to be applied to the reference location before reading data. Can be negative. *)
      count : int; (** Number of bytes to read at the specified location and offset. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      address : string; (** The address of the first byte of data returned.
      Treated as a hex value if prefixed with `0x`, or as a decimal value otherwise. *)
      unreadable_bytes : int option [@key "unreadableBytes"] [@yojson.default None]; (** The number of unreadable bytes encountered after the last successfully read byte.
      This can be used to determine the number of bytes that should be skipped before a subsequent `readMemory` request succeeds. *)
      data : string option [@yojson.default None]; (** The bytes read from memory, encoded using base64. If the decoded length of `data` is less than the requested `count` in the original `readMemory` request, and `unreadableBytes` is zero or omitted, then the client should assume it's reached the end of readable memory. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Writes bytes to memory at the provided location.
Clients should only call this request if the corresponding capability `supportsWriteMemoryRequest` is true. *)
module Write_memory_command = struct
  let type_ = "writeMemory"

  module Arguments = struct
    (** Arguments for `writeMemory` request. *)
    type t = {
      memory_reference : string [@key "memoryReference"]; (** Memory reference to the base location to which data should be written. *)
      offset : int option [@yojson.default None]; (** Offset (in bytes) to be applied to the reference location before writing data. Can be negative. *)
      allow_partial : bool option [@key "allowPartial"] [@yojson.default None]; (** Property to control partial writes. If true, the debug adapter should attempt to write memory even if the entire memory region is not writable. In such a case the debug adapter should stop after hitting the first byte of memory that cannot be written and return the number of bytes written in the response via the `offset` and `bytesWritten` properties.
      If false or missing, a debug adapter should attempt to verify the region is writable before writing, and fail the response if it is not. *)
      data : string; (** Bytes to write, encoded using base64. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      offset : int option [@yojson.default None]; (** Property that should be returned when `allowPartial` is true to indicate the offset of the first byte of data successfully written. Can be negative. *)
      bytes_written : int option [@key "bytesWritten"] [@yojson.default None]; (** Property that should be returned when `allowPartial` is true to indicate the number of bytes starting from address that were successfully written. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Disassembles code stored at the provided location.
Clients should only call this request if the corresponding capability `supportsDisassembleRequest` is true. *)
module Disassemble_command = struct
  let type_ = "disassemble"

  module Arguments = struct
    (** Arguments for `disassemble` request. *)
    type t = {
      memory_reference : string [@key "memoryReference"]; (** Memory reference to the base location containing the instructions to disassemble. *)
      offset : int option [@yojson.default None]; (** Offset (in bytes) to be applied to the reference location before disassembling. Can be negative. *)
      instruction_offset : int option [@key "instructionOffset"] [@yojson.default None]; (** Offset (in instructions) to be applied after the byte offset (if any) before disassembling. Can be negative. *)
      instruction_count : int [@key "instructionCount"]; (** Number of instructions to disassemble starting at the specified location and offset.
      An adapter must return exactly this number of instructions - any unavailable instructions should be replaced with an implementation-defined 'invalid instruction' value. *)
      resolve_symbols : bool option [@key "resolveSymbols"] [@yojson.default None]; (** If true, the adapter should attempt to resolve memory addresses and other values to symbolic names. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      instructions : Disassembled_instruction.t list; (** The list of disassembled instructions. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

(** Looks up information about a location reference previously returned by the debug adapter. *)
module Locations_command = struct
  let type_ = "locations"

  module Arguments = struct
    (** Arguments for `locations` request. *)
    type t = {
      location_reference : int [@key "locationReference"]; (** Location reference to resolve. *)
    }
    [@@deriving make, yojson {strict = false}]
  end

  module Result = struct
    type t = {
      source : Source.t; (** The source containing the location; either `source.path` or `source.sourceReference` must be specified. *)
      line : int; (** The line number of the location. The client capability `linesStartAt1` determines whether it is 0- or 1-based. *)
      column : int option [@yojson.default None]; (** Position of the location within the `line`. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. If no column is given, the first position in the start line is assumed. *)
      end_line : int option [@key "endLine"] [@yojson.default None]; (** End line of the location, present if the location refers to a range.  The client capability `linesStartAt1` determines whether it is 0- or 1-based. *)
      end_column : int option [@key "endColumn"] [@yojson.default None]; (** End position of the location within `endLine`, present if the location refers to a range. It is measured in UTF-16 code units and the client capability `columnsStartAt1` determines whether it is 0- or 1-based. *)
    }
    [@@deriving make, yojson {strict = false}]
  end
end

