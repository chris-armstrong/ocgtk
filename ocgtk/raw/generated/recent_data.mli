(* GENERATED CODE - DO NOT EDIT *)
(* RecentData: RecentData *)

(** Meta-data to be passed to
    {{!Ocgtk.Raw.Recent_manager.val-add_full}[gtk_recent_manager_add_full ()]}
    when registering a recently used resource.

    Layer 2 code can use {!Ocgtk.Recent_data}, with the same [t]. *)

type t = {
  display_name : string option;
      (** a UTF-8 encoded string, containing the name of the recently used
          resource to be displayed, or [None]; *)
  description : string option;
      (** a UTF-8 encoded string, containing a short description of the
          resource, or [None]; *)
  mime_type : string;  (** the MIME type of the resource; *)
  app_name : string;
      (** the name of the application that is registering this recently used
          resource; *)
  app_exec : string;
      (** command line used to launch this resource; may contain the “\%f” and
          “\%u” escape characters which will be expanded to the resource file
          path and URI respectively when the command line is retrieved; *)
  groups : string array;  (** a vector of strings containing groups names; *)
  is_private : bool;
      (** whether this resource should be displayed only by the applications
          that have registered it or not. *)
}

val make :
  ?display_name:string ->
  ?description:string ->
  mime_type:string ->
  app_name:string ->
  app_exec:string ->
  ?groups:string array ->
  ?is_private:bool ->
  unit ->
  t
(** A record with these fields. *)

(* Methods *)
