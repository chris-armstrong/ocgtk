(overrides
  (library "Gio")

  ;; GSettingsBackend requires #define G_SETTINGS_ENABLE_BACKEND before
  ;; including gsettingsbackend.h — not suitable for general use
  (class SettingsBackend (ignore))

  ;; Linux-only C headers from gio-unix-2.0. These are not present in
  ;; Homebrew's GLib on macOS or in FreeBSD's gio. The generator wraps
  ;; them in #ifdef __linux__ in the generated gio_decls.h.
  (header "gio/gunixoutputstream.h" (not_os "windows"))
  (header "gio/gunixmounts.h" (not_os "windows"))
  (header "gio/gunixinputstream.h" (not_os "windows"))
  (header "gio/gunixfdmessage.h" (not_os "windows"))
  (header "gio/gfiledescriptorbased.h" (not_os "windows"))
  (header "gio/gdesktopappinfo.h" (os "linux"))

  ;; Linux-only GIO classes (from gio-unix-2.0 / gio/gunix*.h).
  ;; These headers are not available on macOS (Homebrew) or FreeBSD.
  ;; Bindings are generated but wrapped in #ifdef __linux__ guards so they
  ;; raise caml_failwith at runtime on other platforms.
  (class DesktopAppInfo (os "linux"))
  (interface DesktopAppInfoLookup (os "linux"))
  (interface FileDescriptorBased (os "linux"))
  (class UnixConnection (not_os "windows"))
  (class UnixCredentialsMessage (not_os "windows"))
  ; UNIXFDList should be available on Windows since 2.74, but we don't have a way of expressing this yet
  ; UnixFDMessage is unix only
  (class UnixFDMessage (not_os "windows"))
  (class UnixInputStream (not_os "windows"))
  (record UnixMountEntry (not_os "windows"))
  (class UnixMountMonitor (not_os "windows"))
  (record UnixMountPoint (not_os "windows"))
  (class UnixOutputStream (not_os "windows"))
  (class UnixSocketAddress (not_os "windows"))

  ;; DBusMessage and DBusMethodInvocation methods that take GUnixFDList
  ;; parameters are Linux-only because GUnixFDList is from gio-unix-2.0.
  (class DBusMessage
    (method set_unix_fd_list (not_os "windows"))
    (method get_unix_fd_list (not_os "windows")))
  (class DBusMethodInvocation
    (method return_value_with_unix_fd_list (not_os "windows")))


  ;; It keeps a pointer to the string, which OCaml can move or free. [set_name]
  ;; copies it.
  (class Task (method set_static_name (ignore)))

  (enumeration DBusError
    (member unknown_object (version "2.42"))
    (member unknown_interface (version "2.42"))
    (member unknown_property (version "2.42"))
    (member property_read_only (version "2.42"))
  )

  (enumeration FileAttributeType
    (member stringv (version "2.22"))
  )

  (enumeration FileMonitorEvent
    (member renamed (version "2.46"))
    (member moved_in (version "2.46"))
    (member moved_out (version "2.46"))
  )

  (enumeration IOErrorEnum
    (member too_many_open_files (version "2.20"))
    (member not_initialized (version "2.22"))
    (member address_in_use (version "2.22"))
    (member partial_input (version "2.24"))
    (member invalid_data (version "2.24"))
    (member dbus_error (version "2.26"))
    (member host_unreachable (version "2.26"))
    (member network_unreachable (version "2.26"))
    (member connection_refused (version "2.26"))
    (member proxy_failed (version "2.26"))
    (member proxy_auth_failed (version "2.26"))
    (member proxy_need_auth (version "2.26"))
    (member proxy_not_allowed (version "2.26"))
    (member broken_pipe (version "2.36"))
    (member connection_closed (version "2.44"))
    (member not_connected (version "2.44"))
    (member message_too_large (version "2.48"))
    (member no_such_device (version "2.74"))
    (member destination_unset (version "2.80"))
  )

  (enumeration TlsChannelBindingType
    (member exporter (version "2.74"))
  )

  (enumeration TlsError
    (member inappropriate_fallback (version "2.60"))
    (member bad_certificate_password (version "2.72"))
  )

  (bitfield AppInfoCreateFlags
    (member supports_startup_notification (version "2.26"))
  )

  (bitfield ApplicationFlags
    (member default_flags (version "2.74"))
    (member non_unique (version "2.30"))
    (member can_override_app_id (version "2.48"))
    (member allow_replacement (version "2.60"))
    (member replace (version "2.60"))
  )

  (bitfield AskPasswordFlags
    (member tcrypt (version "2.58"))
  )

  (bitfield BusNameOwnerFlags
    (member do_not_queue (version "2.54"))
  )

  (bitfield DBusCallFlags
    (member allow_interactive_authorization (version "2.46"))
  )

  (bitfield DBusConnectionFlags
    (member authentication_require_same_user (version "2.68"))
    (member cross_namespace (version "2.74"))
  )

  (bitfield DBusMessageFlags
    (member allow_interactive_authorization (version "2.46"))
  )

  (bitfield DBusProxyFlags
    (member get_invalidated_properties (version "2.32"))
    (member no_match_rule (version "2.72"))
  )

  (bitfield DBusServerFlags
    (member authentication_require_same_user (version "2.68"))
  )

  (bitfield FileCopyFlags
    (member target_default_modified_time (version "2.80"))
  )

  (bitfield FileCreateFlags
    (member replace_destination (version "2.20"))
  )

  (bitfield FileMonitorFlags
    (member watch_hard_links (version "2.36"))
    (member watch_moves (version "2.46"))
  )

  (bitfield SubprocessFlags
    (member search_path_from_envp (version "2.72"))
  )

  (bitfield TlsCertificateFlags
    (member no_flags (version "2.74"))
  )

  (bitfield TlsPasswordFlags
    (member pkcs11_user (version "2.70"))
    (member pkcs11_security_officer (version "2.70"))
    (member pkcs11_context_specific (version "2.70"))
  )

  (record AppInfoIface
    (field can_delete (version "2.20"))
    (field do_delete (version "2.20"))
    (field get_commandline (version "2.20"))
    (field get_display_name (version "2.24"))
    (field launch_uris_async (version "2.60"))
    (field launch_uris_finish (version "2.60"))
  )

  (record ApplicationClass
    (field run_mainloop (version "2.32"))
    (field dbus_register (version "2.34"))
    (field dbus_unregister (version "2.34"))
    (field handle_local_options (version "2.40"))
    (field name_lost (version "2.60"))
  )

  (record DBusErrorEntry
    (field dbus_error_name (non_null))
  )
  ;; These eight free what they point to with their last reference. The parser
  ;; of introspection XML refuses elements without the attributes that are marked
  ;; as non_null.
  (record DBusAnnotationInfo
    (ownership deep)
    (field key (non_null))
    (field value (non_null))
  )
  (record DBusArgInfo
    (ownership deep)
    (field signature (non_null))
  )
  (record DBusInterfaceInfo
    (ownership deep)
    (field name (non_null))
  )
  (record DBusMethodInfo
    (ownership deep)
    (field name (non_null))
  )
  (record DBusNodeInfo (ownership deep))
  (record DBusPropertyInfo
    (ownership deep)
    (field name (non_null))
    (field signature (non_null))
  )
  (record DBusSignalInfo
    (ownership deep)
    (field name (non_null))
  )
  (record FileAttributeInfoList
    (ownership deep)
    (field infos (length n_infos))
  )
  (record FileAttributeInfo
    (field name (non_null))
  )
  (record DriveIface
    (field get_start_stop_type (version "2.22"))
    (field can_start (version "2.22"))
    (field can_start_degraded (version "2.22"))
    (field start (version "2.22"))
    (field start_finish (version "2.22"))
    (field can_stop (version "2.22"))
    (field stop (version "2.22"))
    (field stop_finish (version "2.22"))
    (field stop_button (version "2.22"))
    (field eject_with_operation (version "2.22"))
    (field eject_with_operation_finish (version "2.22"))
    (field get_sort_key (version "2.32"))
    (field get_symbolic_icon (version "2.34"))
    (field is_removable (version "2.50"))
  )

  (record DtlsConnectionInterface
    (field set_advertised_protocols (version "2.60"))
    (field get_negotiated_protocol (version "2.60"))
    (field get_binding_data (version "2.66"))
  )

  (record FileIface
    (field move_async (version "2.72"))
    (field move_finish (version "2.72"))
    (field open_readwrite (version "2.22"))
    (field open_readwrite_async (version "2.22"))
    (field open_readwrite_finish (version "2.22"))
    (field create_readwrite (version "2.22"))
    (field create_readwrite_async (version "2.22"))
    (field create_readwrite_finish (version "2.22"))
    (field replace_readwrite (version "2.22"))
    (field replace_readwrite_async (version "2.22"))
    (field replace_readwrite_finish (version "2.22"))
    (field start_mountable (version "2.22"))
    (field start_mountable_finish (version "2.22"))
    (field stop_mountable (version "2.22"))
    (field stop_mountable_finish (version "2.22"))
    (field supports_thread_contexts (version "2.22"))
    (field unmount_mountable_with_operation (version "2.22"))
    (field unmount_mountable_with_operation_finish (version "2.22"))
    (field eject_mountable_with_operation (version "2.22"))
    (field eject_mountable_with_operation_finish (version "2.22"))
    (field poll_mountable (version "2.22"))
    (field poll_mountable_finish (version "2.22"))
    (field measure_disk_usage (version "2.38"))
    (field measure_disk_usage_async (version "2.38"))
    (field measure_disk_usage_finish (version "2.38"))
  )

  (record IconIface
    (field to_tokens (version "2.20"))
    (field from_tokens (version "2.20"))
    (field serialize (version "2.38"))
  )

  (record MountIface
    (field unmount_with_operation (version "2.22"))
    (field unmount_with_operation_finish (version "2.22"))
    (field eject_with_operation (version "2.22"))
    (field eject_with_operation_finish (version "2.22"))
    (field get_default_location (version "2.24"))
    (field get_sort_key (version "2.32"))
    (field get_symbolic_icon (version "2.34"))
  )

  (record SocketConnectableIface
    (field to_string (version "2.48"))
  )

  (record TlsConnectionClass
    (field get_binding_data (version "2.66"))
    (field get_negotiated_protocol (version "2.70"))
  )

  (record VolumeIface
    (field eject_with_operation (version "2.22"))
    (field eject_with_operation_finish (version "2.22"))
    (field get_sort_key (version "2.32"))
    (field get_symbolic_icon (version "2.34"))
  )

  (enumeration CredentialsType
    (member win32_pid (version "2.72"))
    (member apple_xucred (version "2.66"))
    (member netbsd_unpcbid (version "2.42"))
    (member solaris_ucred (version "2.40"))
    (member openbsd_sockpeercred (version "2.30"))
  )

  ; Credentials and Subprocess have methods that are non-Windows
  (class Credentials
    (method get_unix_user (not_os "windows") )
    (method set_unix_user (not_os "windows") )
    (method get_unix_pid (not_os "windows") )
    )

  (class Subprocess
    (method send_signal (not_os "windows"))
    )

  (class SubprocessLauncher
    (method take_fd (not_os "windows"))
    (method close (not_os "windows"))
    (method take_stdout_fd (not_os "windows"))
    (method take_stderr_fd (not_os "windows"))
    (method take_stdin_fd (not_os "windows"))
    (method set_stdout_file_path (not_os "windows"))
    (method set_stderr_file_path (not_os "windows"))
    (method set_stdin_file_path (not_os "windows"))
    )

  (class DBusConnection
    (method call_with_unix_fd_list (not_os "windows"))
    (method call_with_unix_fd_list_sync (not_os "windows"))
    )

  ;; GIR does not say that these parameters are the length of a string.
  (class DataInputStream
    (method read_upto (parameter stop_chars_len (length_of stop_chars)))
  )
  (class TlsCertificate
    (constructor new_from_pem (parameter length (length_of data)))
  )
)
