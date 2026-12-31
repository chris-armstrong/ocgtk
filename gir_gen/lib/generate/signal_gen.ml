(* Signal code generation — pure-data API.
   Provides classify / emit_l1_val / emit_l1_let / emit_l2_method.
   No file I/O: all functions return strings. *)

open StdLabels
open Gen_buffer
open Types

(* ================================================================= *)
(* OCaml keyword list (shared with parameter sanitization)           *)
(* ================================================================= *)

let ocaml_keywords =
  [
    "and";
    "as";
    "assert";
    "begin";
    "class";
    "constraint";
    "do";
    "done";
    "downto";
    "else";
    "end";
    "exception";
    "external";
    "false";
    "for";
    "fun";
    "function";
    "functor";
    "if";
    "in";
    "include";
    "inherit";
    "initializer";
    "land";
    "lazy";
    "let";
    "lor";
    "lsl";
    "lsr";
    "lxor";
    "match";
    "method";
    "mod";
    "module";
    "mutable";
    "new";
    "nonrec";
    "object";
    "of";
    "open";
    "or";
    "private";
    "rec";
    "sig";
    "struct";
    "then";
    "to";
    "true";
    "try";
    "type";
    "val";
    "virtual";
    "when";
    "while";
    "with";
  ]

(* ================================================================= *)
(* Name sanitization                                                  *)
(* ================================================================= *)

let sanitize_signal_name name =
  let base =
    name
    |> String.map ~f:(function '-' -> '_' | c -> c)
    |> Utils.to_snake_case
  in
  "on_"
  ^
  if List.exists ocaml_keywords ~f:(String.equal base) then base ^ "_" else base

let sanitize_param_name name =
  let base =
    name
    |> String.map ~f:(function '-' -> '_' | c -> c)
    |> Utils.to_snake_case
  in
  if List.exists ocaml_keywords ~f:(String.equal base) then base ^ "_" else base

(* ================================================================= *)
(* signal_emission record                                             *)
(* ================================================================= *)

type signal_emission = {
  signal : gir_signal;
  method_name : string;
  raw_signal_name : string;
  param_marshallers : (gir_param * Signal_marshaller.marshaller) list;
  return_marshaller : Signal_marshaller.marshaller option;
  strategy : [ `Connect_simple | `Closure ];
}

(* ================================================================= *)
(* classify                                                           *)
(* ================================================================= *)

(** Classify a single [gir_param], returning [Ok marshaller] or [Error reason].
    Only [In]-direction parameters are supported. *)
let classify_param ~ctx (param : gir_param) :
    (gir_param * Signal_marshaller.marshaller, string) result =
  match param.direction with
  | Out | InOut -> Fmt.error "non-In direction parameter '%s'" param.param_name
  | In -> (
      let gir_type = Gir_type_pred.type_of_param param in
      match Signal_marshaller.classify ~ctx ~gir_type with
      | Signal_marshaller.Unsupported reason ->
          Fmt.error "unsupported parameter type for '%s': %s" param.param_name
            reason
      | Signal_marshaller.Supported m -> Ok (param, m))

(** Check whether any parameter classification failed; return the first error or
    the list of supported (param, marshaller) pairs. *)
let collect_param_results param_results :
    ((gir_param * Signal_marshaller.marshaller) list, string) result =
  match
    List.find_map
      ~f:(function Error reason -> Some reason | Ok _ -> None)
      param_results
  with
  | Some reason -> Error reason
  | None ->
      let supported =
        List.filter_map
          ~f:(function Ok pair -> Some pair | Error _ -> None)
          param_results
      in
      Ok supported

(** Classify the return type, converting void/unit to [None] and other supported
    types to [Some marshaller]. *)
let classify_return ~ctx (return_type : gir_type) :
    (Signal_marshaller.marshaller option, string) result =
  match Signal_marshaller.classify ~ctx ~gir_type:return_type with
  | Signal_marshaller.Supported m when String.equal m.ocaml_type "unit" ->
      Ok None
  | Signal_marshaller.Supported m -> Ok (Some m)
  | Signal_marshaller.Unsupported reason ->
      Fmt.error "unsupported return type: %s" reason

(** The parameters the handler takes, and the marshaller for its result when the
    signal's last parameter is a record to fill in and its [gboolean] result
    says whether the handler did. A value record can't be filled in, so the
    handler returns it, or [None] for [FALSE]. *)
let classify_filled_record ~ctx (signal : gir_signal) =
  let marshaller, passed =
    match List.rev signal.sig_parameters with
    | { direction = Out; caller_allocates = true; param_type; _ } :: passed
      when Gir_type_pred.is_boolean signal.return_type ->
        (* Position 0 is the object that emits the signal. *)
        ( Signal_marshaller.classify_filled_record ~ctx ~gir_type:param_type
            ~pos:(List.length signal.sig_parameters),
          List.rev passed )
    | _ -> (None, [])
  in
  if Option.is_some marshaller then (passed, marshaller)
  else (signal.sig_parameters, None)

let classify ~ctx (signal : gir_signal) : (signal_emission, string) result =
  let ( let* ) = Result.bind in
  let passed_params, filled_record = classify_filled_record ~ctx signal in
  (* Collect In-direction parameters; fail on Out/InOut or unsupported type *)
  let param_results = List.map passed_params ~f:(classify_param ~ctx) in
  let* supported_params = collect_param_results param_results in
  (* Classify the return type *)
  let* return_marshaller =
    match filled_record with
    | Some marshaller -> Ok (Some marshaller)
    | None -> classify_return ~ctx signal.return_type
  in
  let strategy =
    match (supported_params, return_marshaller) with
    | [], None -> `Connect_simple
    | _ -> `Closure
  in
  let method_name = sanitize_signal_name signal.signal_name in
  Ok
    {
      signal;
      method_name;
      raw_signal_name = signal.signal_name;
      param_marshallers = supported_params;
      return_marshaller;
      strategy;
    }

(* ================================================================= *)
(* Callback type rendering                                            *)
(* ================================================================= *)

(** Build the callback type string for an emission, using [render_param] to
    resolve each marshaller's OCaml type. *)
let build_callback_type ~render_param ~render_return
    (param_marshallers : (gir_param * Signal_marshaller.marshaller) list)
    (return_marshaller : Signal_marshaller.marshaller option) : string =
  let param_parts =
    List.map param_marshallers
      ~f:(fun (param, (m : Signal_marshaller.marshaller)) ->
        Fmt.str "%s:%s" (sanitize_param_name param.param_name) (render_param m))
  in
  let return_type =
    match return_marshaller with None -> "unit" | Some m -> render_return m
  in
  match param_parts with
  | [] -> Fmt.str "unit -> %s" return_type
  | _ -> Fmt.str "%s -> %s" (String.concat ~sep:" -> " param_parts) return_type

let l1_callback_type ~current_class (e : signal_emission) : string =
  let render m = Signal_marshaller.render_l1_type ~current_class m in
  build_callback_type ~render_param:render ~render_return:render
    e.param_marshallers e.return_marshaller

let l2_callback_type ~current_layer2_module (e : signal_emission) : string =
  let render m = Signal_marshaller.render_l2_type ~current_layer2_module m in
  build_callback_type ~render_param:render ~render_return:render
    e.param_marshallers e.return_marshaller

(* ================================================================= *)
(* emit_l1_val                                                        *)
(* ================================================================= *)

(* The GIR doc tells a C handler to fill in the record, which here it returns. *)
let filled_record_note (e : signal_emission) =
  List.find_opt e.signal.sig_parameters ~f:(fun (p : gir_param) ->
      not
        (List.exists e.param_marshallers ~f:(fun ((passed : gir_param), _) ->
             String.equal passed.param_name p.param_name)))
  |> Option.map (fun (p : gir_param) ->
      Fmt.str
        "The handler returns the value of [%s], or [None] where a C handler \
         returns [FALSE]."
        (Utils.ocaml_parameter_name p.param_name))

let lent_records_note (e : signal_emission) =
  let lent =
    List.filter_map e.param_marshallers
      ~f:(fun ((p : gir_param), (m : Signal_marshaller.marshaller)) ->
        if m.is_lent then
          Some (Fmt.str "[%s]" (Utils.ocaml_parameter_name p.param_name))
        else None)
  in
  match List.rev lent with
  | [] -> None
  | [ name ] ->
      Some
        (Fmt.str
           "%s is only valid until the handler returns. Using it after that \
            raises [Failure]. To keep it, use the [copy] function of its \
            module."
           name)
  | last :: others ->
      Some
        (Fmt.str
           "%s and %s are only valid until the handler returns. Using them \
            after that raises [Failure]. To keep one, use the [copy] function \
            of its module."
           (String.concat ~sep:", " (List.rev others))
           last)

let handler_note e =
  match
    List.filter_map ~f:Fun.id [ filled_record_note e; lent_records_note e ]
  with
  | [] -> None
  | notes -> Some (String.concat ~sep:" " notes)

let with_signal_doc ~refs ~indent (e : signal_emission) declaration =
  Doc_emit.around
    (Doc_emit.item_doc ~indent ~refs ~context:Doc_translate.Member
       ?suffix:(handler_note e) e.signal.doc)
    declaration

let emit_l1_val ~refs ~current_class (e : signal_emission) : string =
  with_signal_doc ~refs ~indent:"" e
    (Fmt.str
       "val %s : ?after:bool -> t -> callback:(%s) -> Gobject.Signal.handler_id\n"
       e.method_name
       (l1_callback_type ~current_class e))

(* ================================================================= *)
(* emit_l1_let                                                        *)
(* ================================================================= *)

(** Substitute the placeholder [v] in a [getter_expr] with the actual
    [Gobject.Closure.nth argv ~pos:N] expression for position [pos], resolving
    the [%GTYPE%] expected-type placeholder of object marshallers against the
    class whose module will contain the emitted closure. *)
let substitute_getter_expr ~current_class (m : Signal_marshaller.marshaller)
    (getter_expr : string) (pos : int) : string =
  if m.is_lent then Fmt.str "%s ~pos:%d" getter_expr pos
  else
    let nth_expr = Fmt.str "(Gobject.Closure.nth argv ~pos:%d)" pos in
    let getter_expr =
      Signal_marshaller.substitute_gtype ~current_class m getter_expr
    in
    Fmt.str "(let v = %s in %s)" nth_expr getter_expr

(** Emit the closure body for signals with parameters and/or a return value. *)
let emit_closure_body ~current_class (e : signal_emission) : string =
  let buf = Buffer.create 256 in
  Buffer.add_string buf "Gobject.Closure.create (fun argv ->\n";
  (* Extract each parameter from the closure argv (positions start at 1) *)
  List.iteri e.param_marshallers
    ~f:(fun i (param, (m : Signal_marshaller.marshaller)) ->
      let pos = i + 1 in
      let pname = sanitize_param_name param.param_name in
      bprintf buf "    let %s = %s in\n" pname
        (substitute_getter_expr ~current_class m m.getter_expr pos));
  (* Build the callback application *)
  let callback_args =
    List.map e.param_marshallers ~f:(fun (param, _) ->
        Fmt.str "~%s" (sanitize_param_name param.param_name))
  in
  let callback_call =
    match callback_args with
    | [] -> "callback ()"
    | args -> Fmt.str "callback %s" (String.concat ~sep:" " args)
  in
  (match e.return_marshaller with
  | None -> bprintf buf "    %s)\n" callback_call
  | Some m ->
      bprintf buf "    let result = %s in\n" callback_call;
      (* setter_expr uses x as placeholder for the value to set *)
      let setter =
        (* The setter_expr pattern is like "Gobject.Value.set_boolean v x"
           where v is the target GValue (Gobject.Closure.result argv) and x is
           the OCaml value.  Replace v with the result value argument and x
           with result. *)
        Fmt.str
          "let v = Gobject.Closure.result argv in\n\
          \    let x = result in\n\
          \    %s"
          (Signal_marshaller.substitute_gtype ~current_class m m.setter_expr)
      in
      bprintf buf "    %s)" setter);
  Buffer.contents buf

let emit_l1_let ~current_class (e : signal_emission) : string =
  match e.strategy with
  | `Connect_simple ->
      Fmt.str
        "let %s ?after obj ~callback =\n\
        \  Gobject.Signal.connect_simple obj ~name:\"%s\" ~callback\n\
        \    ~after:(Option.value after ~default:false)\n\n"
        e.method_name e.raw_signal_name
  | `Closure ->
      let buf = Buffer.create 256 in
      bprintf buf "let %s ?after obj ~callback =\n" e.method_name;
      bprintf buf "  let closure = %s in\n" (emit_closure_body ~current_class e);
      bprintf buf
        "  Gobject.Signal.connect obj ~name:\"%s\" ~callback:closure\n"
        e.raw_signal_name;
      bprintf buf "    ~after:(Option.value after ~default:false)\n\n";
      Buffer.contents buf

(* ================================================================= *)
(* emit_l2_method                                                     *)
(* ================================================================= *)

(** True iff at least one param or the return value of this signal carries an
    [l2_class] and therefore requires L1↔L2 wrapping inside the L2 forwarder. *)
let needs_l2_wrapping (e : signal_emission) : bool =
  List.exists e.param_marshallers
    ~f:(fun (_, (m : Signal_marshaller.marshaller)) ->
      Option.is_some m.l2_class)
  || Option.fold e.return_marshaller ~none:false
       ~some:(fun (m : Signal_marshaller.marshaller) ->
         Option.is_some m.l2_class)

let emit_l2_method ~current_layer2_module ~layer1_module_name ~class_snake
    (e : signal_emission) : string =
  if not (needs_l2_wrapping e) then
    (* No GObject params or return — the L1 callback type matches L2 exactly,
       so forward the user's callback through unchanged. *)
    Fmt.str
      "  method %s ?(after = false) ~callback () =\n\
      \    %s.%s ~after self#as_%s ~callback\n\n"
      e.method_name layer1_module_name e.method_name class_snake
  else
    let buf = Buffer.create 256 in
    bprintf buf "  method %s ?(after = false) ~callback () =\n" e.method_name;
    bprintf buf "    %s.%s ~after self#as_%s\n" layer1_module_name e.method_name
      class_snake;
    (* Build the L1→L2 adapter so the runtime marshalling layer stays hidden from user callbacks. *)
    let format_user_arg (p, m) =
      let pname = sanitize_param_name p.param_name in
      let wrapped =
        Signal_marshaller.l2_param_wrap_expr ~current_layer2_module m pname
      in
      if String.equal wrapped pname then Fmt.str "~%s" pname
      else Fmt.str "~%s:%s" pname wrapped
    in
    let fun_param_list, _user_callback_args, user_call =
      match e.param_marshallers with
      | [] -> ("()", "()", "callback ()")
      | params ->
          let names =
            List.map params ~f:(fun (p, _) -> sanitize_param_name p.param_name)
          in
          let fun_params =
            String.concat ~sep:" " (List.map names ~f:(Fmt.str "~%s"))
          in
          let user_callback_args =
            String.concat ~sep:" " (List.map params ~f:format_user_arg)
          in
          ( fun_params,
            user_callback_args,
            Fmt.str "callback %s" user_callback_args )
    in
    let body =
      match e.return_marshaller with
      | None -> user_call
      | Some m -> Signal_marshaller.l2_return_unwrap_expr m user_call
    in
    bprintf buf "      ~callback:(fun %s -> %s)\n\n" fun_param_list body;
    Buffer.contents buf

(* ================================================================= *)
(* emit_l2_method_sig                                                 *)
(* ================================================================= *)

(** Emit a class type method signature for insertion into a generated L2 class
    type body (.mli / class type definition). Unlike [emit_l2_method] (which
    emits a concrete method body), this emits only the method type. *)
let emit_l2_method_sig ~refs ~current_layer2_module (e : signal_emission) :
    string =
  with_signal_doc ~refs ~indent:"    " e
    (Fmt.str
       "    method %s : ?after:bool -> callback:(%s) -> unit -> \
        Gobject.Signal.handler_id\n"
       e.method_name
       (l2_callback_type ~current_layer2_module e))
