(* GENERATED CODE - DO NOT EDIT *)

(** Provides information about supported DMA buffer formats.

    You can query whether a given format is supported with
    {{!Ocgdk.Dmabuf_formats.val-contains}[Gdk.DmabufFormats.contains]} and you
    can iterate over the list of all supported formats with
    {{!Ocgdk.Dmabuf_formats.val-get_n_formats}[Gdk.DmabufFormats.get_n_formats]}
    and {{!Ocgdk.Dmabuf_formats.val-get_format}[Gdk.DmabufFormats.get_format]}.

    The list of supported formats is sorted by preference, with the best formats
    coming first.

    The list may contains (format, modifier) pairs where the modifier is
    [DMA_FORMAT_MOD_INVALID], indicating that {b _implicit modifiers_} may be
    used with this format.

    See
    {{!Ocgdk.Dmabuf_texture_builder.class-type-dmabuf_texture_builder_t}[Gdk.DmabufTextureBuilder]}
    for more information about DMA buffers.

    Note that DMA buffers only exist on Linux.

    The same type and functions as {!Ocgdk.Raw.Dmabuf_formats}. *)

include module type of struct
  include Raw.Dmabuf_formats
end
