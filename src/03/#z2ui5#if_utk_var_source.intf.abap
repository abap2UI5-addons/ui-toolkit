"! A data source of the selection framework (z2ui5_cl_utk_var_sel): it names
"! the fields a selection variant may restrict and reads its data for the
"! values of a variant - a head table and, optionally, a position table.
"! The variants of a source are those of z2ui5_cl_utk_var_store with the
"! name of the source's class as app; z2ui5_cl_utk_var_pop_edit maintains
"! them. A source run by its selection key is created by the name of its
"! class: it needs a public constructor without parameters.
INTERFACE /z2ui5/if_utk_var_source PUBLIC.

  TYPES:
    "! a field a variant may restrict
    BEGIN OF ty_s_field,
      "! the name the values of a variant give it
      name     TYPE string,
      "! its label in the editor
      text     TYPE string,
      "! z2ui5_cl_utk_var_store=>cs_kind - a parameter (one value) or a
      "! select-option (a range)
      kind     TYPE string,
      "! a date field - the editor offers the dynamic dates
      is_date  TYPE abap_bool,
    END OF ty_s_field.
  TYPES ty_t_field TYPE STANDARD TABLE OF ty_s_field WITH DEFAULT KEY.

  TYPES:
    "! a further filter block of a variant
    BEGIN OF ty_s_block,
      block  TYPE i,
      filter TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi,
    END OF ty_s_block.
  TYPES ty_t_block TYPE STANDARD TABLE OF ty_s_block WITH DEFAULT KEY.

  TYPES:
    "! what a source is asked for
    BEGIN OF ty_s_selection,
      "! the main filter of the variant (block 0), its dynamic dates resolved,
      "! and after it the filter the caller added at run time - a field can
      "! come twice then, and a row has to match both entries
      filter     TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi,
      "! the further filter blocks of the variant
      blocks     TYPE ty_t_block,
      "! only the number of head rows is asked - a tile, a badge
      count_only TYPE abap_bool,
      "! at most this many head rows - 0: no limit
      max_rows   TYPE i,
    END OF ty_s_selection.

  TYPES:
    "! what a source answers
    BEGIN OF ty_s_data,
      "! the head rows - a table
      head  TYPE REF TO data,
      "! the position rows, when the source has any - a table
      pos   TYPE REF TO data,
      "! the number of head rows - also when only it was asked
      count TYPE i,
    END OF ty_s_data.

  "! the fields a variant of this source may restrict
  METHODS fields
    RETURNING
      VALUE(result) TYPE ty_t_field.

  "! the data for a selection
  METHODS read
    IMPORTING
      selection     TYPE ty_s_selection
    RETURNING
      VALUE(result) TYPE ty_s_data.

ENDINTERFACE.
