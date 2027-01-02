class type content_provider_t = object
  (** {2:signals Signals} *)

  method on_content_changed :
    ?after:bool -> callback:(unit -> unit) -> unit -> Gobject.Signal.handler_id
  (** Emitted whenever the content provided by this provider has changed. *)

  (** {2:methods Methods} *)

  method content_changed : unit -> unit
  (** Emits the ::content-changed signal. *)

  method ref_formats : unit -> Raw.Content_formats.t
  (** Gets the formats that the provider can provide its current contents in. *)

  method ref_storable_formats : unit -> Raw.Content_formats.t
  (** Gets the formats that the provider suggests other applications to store
      the data in.

      An example of such an application would be a clipboard manager.

      This can be assumed to be a subset of [Gdk.ContentProvider.ref_formats].
  *)

  method write_mime_type_finish :
    Ocgio.Async_result.async_result_t -> (bool, GError.t) result
  (** Finishes an asynchronous write operation.

      See [Gdk.ContentProvider.write_mime_type_async]. *)

  (** {2:conversions Conversions} *)

  method as_content_provider : Raw.Content_provider.t
end

(* High-level class for ContentProvider *)
class content_provider (obj : Raw.Content_provider.t) : content_provider_t =
  object (self)
    method on_content_changed ?(after = false) ~callback () =
      Raw.Content_provider.on_content_changed ~after self#as_content_provider
        ~callback

    method content_changed : unit -> unit =
      fun () -> Raw.Content_provider.content_changed obj

    method ref_formats : unit -> Raw.Content_formats.t =
      fun () -> Raw.Content_provider.ref_formats obj

    method ref_storable_formats : unit -> Raw.Content_formats.t =
      fun () -> Raw.Content_provider.ref_storable_formats obj

    method write_mime_type_finish :
        Ocgio.Async_result.async_result_t -> (bool, GError.t) result =
      fun result ->
        let result = result#as_async_result in
        Raw.Content_provider.write_mime_type_finish obj result

    method as_content_provider = obj
  end

let new_for_bytes (mime_type : string) (bytes : Glib_bytes.t) :
    content_provider_t =
  let obj_ = Raw.Content_provider.new_for_bytes mime_type bytes in
  new content_provider obj_

let new_for_value (value : Gobject.Value.t) : content_provider_t =
  let obj_ = Raw.Content_provider.new_for_value value in
  new content_provider obj_

let new_union (providers : content_provider_t array option) : content_provider_t
    =
  let providers =
    Option.map (Array.map (fun c -> c#as_content_provider)) providers
  in
  let obj_ = Raw.Content_provider.new_union providers in
  new content_provider obj_
