(* GENERATED CODE - DO NOT EDIT *)

(** A [PangoMatrix] specifies a transformation between user-space and device
    coordinates.

    The transformation is given by

    {[
    x_device = x_user * matrix->xx + y_user * matrix->xy + matrix->x0;
    y_device = x_user * matrix->yx + y_user * matrix->yy + matrix->y0;
    ]}

    The same type and functions as {!Ocpango.Raw.Matrix}. *)

include module type of struct
  include Raw.Matrix
end
