"! Where the attachment popup z2ui5_cl_utk_pop_attach keeps its files. The
"! shipped z2ui5_cl_utk_pop_att_gos stores them as GOS attachments of a
"! business object (Standard ABAP). A class of your own that implements
"! this interface - or inherits from the GOS one - stores them elsewhere
"! (DMS, an attachment service, a table) or adds the authorization checks
"! of your system; pass its name to the factory( ) of the popup
"! (i_store_class). The popup creates it anew in every roundtrip, with the
"! parameterless constructor: keep no state in it.
"!
"! Every method raises z2ui5_cx_utk_util_error when it refuses or fails; the
"! popup shows the text and changes nothing.
INTERFACE /z2ui5/if_utk_pop_store PUBLIC.

  "! The files of the object. doc_id identifies one of them for read( ) and
  "! delete( ) and is never shown.
  METHODS list
    IMPORTING
      object_type   TYPE string
      object_key    TYPE string
    RETURNING
      VALUE(result) TYPE /z2ui5/cl_utk_util_context=>ty_t_gos.

  "! The bytes of one file. doc_id is one that list( ) returned for this
  "! object in this roundtrip - the popup never passes on what the browser
  "! sent.
  METHODS read
    IMPORTING
      object_type   TYPE string
      object_key    TYPE string
      doc_id        TYPE string
    RETURNING
      VALUE(result) TYPE xstring.

  "! Store a new file with the object.
  METHODS add
    IMPORTING
      object_type TYPE string
      object_key  TYPE string
      file_name   TYPE string
      content     TYPE xstring.

  "! Remove one file - doc_id as for read( ).
  METHODS delete
    IMPORTING
      object_type TYPE string
      object_key  TYPE string
      doc_id      TYPE string.

ENDINTERFACE.
