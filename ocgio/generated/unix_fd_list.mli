(** A [GUnixFDList] contains a list of file descriptors. It owns the file
    descriptors that it contains, closing them when finalized.

    Its methods, signals and properties are on {!class-type-unix_fd_list_t}. Its
    full description is under {!section-description}. Its constructors are under
    {!section-constructors}. The functions it is built on are in
    {!Ocgio.Raw.Unix_fd_list}. *)

(** {1:class Class} *)

(** {b The methods, signals and properties of a [UnixFDList].}

    A [GUnixFDList] contains a list of file descriptors. It owns the file
    descriptors that it contains, closing them when finalized.

    It may be wrapped in a [GUnixFDMessage] and sent over a
    {{!Ocgio.Socket.class-type-socket_t}[Gio.Socket]} in the
    [G_SOCKET_FAMILY_UNIX] family by using
    {{!Ocgio.Socket.class-type-socket_t.method-send_message}[Gio.Socket.send_message]}
    and received using [Gio.Socket.receive_message].

    Before 2.74, [<gio/gunixfdlist.h>] belonged to the UNIX-specific GIO
    interfaces, thus you had to use the [gio-unix-2.0.pc] pkg-config file when
    using it.

    Since 2.74, the API is available for Windows. *)
class type unix_fd_list_t = object
  (** {2:methods Methods} *)

  method append : int -> (int, GError.t) result
  (** Adds a file descriptor to [list].

      The file descriptor is duplicated using dup(). You keep your copy of the
      descriptor and the copy contained in [list] will be closed when [list] is
      finalized.

      A possible cause of failure is exceeding the per-process or system-wide
      file descriptor limit.

      The index of the file descriptor in the list is returned. If you use this
      index with [g_unix_fd_list_get ()] then you will receive back a duplicated
      copy of the same file descriptor. *)

  method get : int -> (int, GError.t) result
  (** Gets a file descriptor out of [list].

      [index_] specifies the index of the file descriptor to get. It is a
      programmer error for [index_] to be out of range; see
      [g_unix_fd_list_get_length ()].

      The file descriptor is duplicated using dup() and set as close-on-exec
      before being returned. You must call close() on it when you are done.

      A possible cause of failure is exceeding the per-process or system-wide
      file descriptor limit. *)

  method get_length : unit -> int
  (** Gets the length of [list] (ie: the number of file descriptors contained
      within). *)

  method peek_fds : unit -> int array
  (** Returns the array of file descriptors that is contained in this object.

      After this call, the descriptors remain the property of [list]. The caller
      must not close them and must not free the array. The array is valid only
      until [list] is changed in any way.

      If [length] is non-[None] then it is set to the number of file descriptors
      in the returned array. The returned array is also terminated with -1.

      This function never returns [None]. In case there are no file descriptors
      contained in [list], an empty array is returned. *)

  method steal_fds : unit -> int array
  (** Returns the array of file descriptors that is contained in this object.

      After this call, the descriptors are no longer contained in [list].
      Further calls will return an empty list (unless more descriptors have been
      added).

      The caller is also responsible for closing all of the file descriptors.
      The file descriptors in the array are set to close-on-exec.

      If [length] is non-[None] then it is set to the number of file descriptors
      in the returned array. The returned array is also terminated with -1.

      This function never returns [None]. In case there are no file descriptors
      contained in [list], an empty array is returned. *)

  (** {2:conversions Conversions} *)

  method as_unix_fd_list : Raw.Unix_fd_list.t
end

class unix_fd_list : Raw.Unix_fd_list.t -> unix_fd_list_t
(** Wraps a raw handle of {!Ocgio.Raw.Unix_fd_list.t}. *)

(** {1:description Description}

    A [GUnixFDList] contains a list of file descriptors. It owns the file
    descriptors that it contains, closing them when finalized.

    It may be wrapped in a [GUnixFDMessage] and sent over a
    {{!Ocgio.Socket.class-type-socket_t}[Gio.Socket]} in the
    [G_SOCKET_FAMILY_UNIX] family by using
    {{!Ocgio.Socket.class-type-socket_t.method-send_message}[Gio.Socket.send_message]}
    and received using [Gio.Socket.receive_message].

    Before 2.74, [<gio/gunixfdlist.h>] belonged to the UNIX-specific GIO
    interfaces, thus you had to use the [gio-unix-2.0.pc] pkg-config file when
    using it.

    Since 2.74, the API is available for Windows. *)

(** {1:constructors Constructors} *)

val new_ : unit -> unix_fd_list_t
(** Creates a new {{!Ocgio.Unix_fd_list.class-type-unix_fd_list_t}[GUnixFDList]}
    containing no file descriptors. *)

val new_from_array : int array -> unix_fd_list_t
(** Creates a new {{!Ocgio.Unix_fd_list.class-type-unix_fd_list_t}[GUnixFDList]}
    containing the file descriptors given in [fds]. The file descriptors become
    the property of the new list and may no longer be used by the caller. The
    array itself is owned by the caller.

    Each file descriptor in the array should be set to close-on-exec.

    If [n_fds] is -1 then [fds] must be terminated with -1. *)
