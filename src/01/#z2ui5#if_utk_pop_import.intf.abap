"! The check of an app on the rows the import popup z2ui5_cl_utk_pop_import
"! reads from a file. The popup converts every cell to the type of its
"! field itself; a class that implements this interface adds what only the
"! app knows - a value that has to exist, two fields that have to fit each
"! other, a row the user may not create. Pass its name to the factory( ) of
"! the popup (i_check_class). The popup creates it anew whenever it reads
"! the file, with the parameterless constructor: keep no state in it that
"! has to survive a roundtrip.
INTERFACE /z2ui5/if_utk_pop_import PUBLIC.

  TYPES:
    "! a message of the import. row is the row of the file it belongs to
    "! (the row number of the sheet, the header row counted; 0: the file or
    "! the mapping as a whole), field the component it is about (empty: the
    "! row), type E, W, I or S. A message of type E, A or X makes its row a
    "! bad one - it is not imported
    BEGIN OF ty_s_message,
      row   TYPE i,
      field TYPE string,
      type  TYPE string,
      text  TYPE string,
    END OF ty_s_message.
  TYPES ty_t_message TYPE STANDARD TABLE OF ty_s_message WITH DEFAULT KEY.

  "! One row of the file, converted - called for every row whose cells all
  "! fit their fields. Return nothing for a row that is fine. The popup
  "! fills the row number of every message itself; a type left empty is E.
  "! An exception that leaves the method is an error message of the row.
  "! @parameter row    | the row, in the line type of the table the popup was called with
  "! @parameter row_no | its row in the file, for a text that names it
  "! @parameter result | the messages of the row
  METHODS check_row
    IMPORTING
      row           TYPE any
      row_no        TYPE i
    RETURNING
      VALUE(result) TYPE ty_t_message.

ENDINTERFACE.
