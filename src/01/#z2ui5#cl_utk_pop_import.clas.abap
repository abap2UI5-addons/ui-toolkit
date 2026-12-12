"! Import a spreadsheet into an internal table: the user picks an .xlsx or
"! .csv file, the popup maps its columns to the fields of the table by the
"! header row, converts every cell to the type of its field, shows the rows
"! with their messages and hands the good ones back.
"!   client->nav_app_call( z2ui5_cl_utk_pop_import=>factory( i_tab = mt_order ) ).
"!   ...
"!   DATA(lo_import) = CAST z2ui5_cl_utk_pop_import( client->get_app_prev( ) ).
"!   IF lo_import->check_confirmed( ) = abap_true.
"!     DATA(lr_rows) = lo_import->value( ).
"!     ASSIGN lr_rows->* TO &lt;rows&gt;.   " a table of the line type of mt_order
"!   ENDIF.
"! A column goes to the field its header names - the component name, the
"! label handed over, or a text of the data element; the user corrects the
"! mapping in the popup. A cell that does not fit its field is an error of
"! its row, never a dump and never an empty value. i_check_class names a
"! class of the app (z2ui5_if_utk_pop_import) that checks every row.
"!
"! The reading, the mapping and the conversion are static methods without a
"! client and without the database (file_read( ), map_columns( ),
"! rows_convert( ), cell_to_field( )) - an app that has the file already
"! calls them without the popup.
CLASS /z2ui5/cl_utk_pop_import DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.
    " abap2ui5lint-disable unbound-public-attribute -- a popup's attributes are its interface to the app that called it, which reads them once the popup returns
    INTERFACES /z2ui5/if_app.

    CONSTANTS:
      "! the files the popup reads, by the extension of their name
      BEGIN OF cs_format,
        xlsx TYPE string VALUE `XLSX`,
        csv  TYPE string VALUE `CSV`,
      END OF cs_format.

    TYPES ty_s_message TYPE /z2ui5/if_utk_pop_import=>ty_s_message.
    TYPES ty_t_message TYPE /z2ui5/if_utk_pop_import=>ty_t_message.

    TYPES:
      "! a field of the table that is imported
      BEGIN OF ty_s_field,
        "! the component of the line
        name      TYPE string,
        "! the text the popup shows for it, and a header that names it -
        "! empty: the medium text of its data element, else the name
        label     TYPE string,
        "! the file needs a column for it and every row a value
        mandatory TYPE abap_bool,
        "! more headers that name it (a translation, an old name) - the
        "! texts of the data element are added
        aliases   TYPE string_table,
      END OF ty_s_field.
    TYPES ty_t_field TYPE STANDARD TABLE OF ty_s_field WITH DEFAULT KEY.

    TYPES:
      "! a column of the file that has a header
      BEGIN OF ty_s_column,
        "! its number - A is 1
        col    TYPE i,
        header TYPE string,
      END OF ty_s_column.
    TYPES ty_t_column TYPE STANDARD TABLE OF ty_s_column WITH DEFAULT KEY.

    TYPES:
      "! a file as read: the columns of its header row and the cells of
      "! the rows under it, row by row - only cells that hold a value. A
      "! cell of a workbook carries its kind and its value as
      "! z2ui5_cl_utk_util_xlsx=&gt;get_cells( ) gives them, a cell of a CSV
      "! file is a text
      BEGIN OF ty_s_grid,
        t_column TYPE ty_t_column,
        t_cell   TYPE /z2ui5/cl_utk_util_xlsx=>ty_t_cell,
      END OF ty_s_grid.

    TYPES:
      "! a field and the column it is read from
      BEGIN OF ty_s_map,
        name      TYPE string,
        label     TYPE string,
        mandatory TYPE abap_bool,
        "! `mandatory` for a mandatory field - what the popup shows
        info      TYPE string,
        "! the number of the column as text - `0`: none
        column    TYPE string,
      END OF ty_s_map.
    TYPES ty_t_map TYPE STANDARD TABLE OF ty_s_map WITH DEFAULT KEY.

    TYPES:
      "! a row of the file and whether it is a good one
      BEGIN OF ty_s_status,
        row     TYPE i,
        good    TYPE abap_bool,
        "! a good row that has a warning
        warning TYPE abap_bool,
      END OF ty_s_status.
    TYPES ty_t_status TYPE STANDARD TABLE OF ty_s_status WITH DEFAULT KEY.

    TYPES:
      "! an entry of a list box of the popup
      BEGIN OF ty_s_item,
        key  TYPE string,
        text TYPE string,
      END OF ty_s_item.
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.

    TYPES:
      "! what the popup did. rows_total, rows_good and rows_bad count the
      "! rows of the file as last read; t_message holds every message of
      "! that read, those of the rows that were not imported too
      BEGIN OF ty_s_result,
        check_confirmed TYPE abap_bool,
        file_name       TYPE string,
        rows_total      TYPE i,
        rows_good       TYPE i,
        rows_bad        TYPE i,
        t_message       TYPE ty_t_message,
      END OF ty_s_result.

    "! @parameter i_tab            | the table the rows are for - only its line type is taken, a
    "!                               structure of elementary components; its rows are not touched
    "! @parameter i_fields         | the fields to import, with their labels - empty: every
    "!                               elementary component, labelled by its data element
    "! @parameter i_check_class    | a class that implements z2ui5_if_utk_pop_import and checks
    "!                               every row; empty: no check beyond the types
    "! @parameter i_all_or_nothing | import only when every row is a good one
    "! @parameter i_date_order     | of a date written with the day and the month in front
    "!                               (03/04/2024): DMY or MDY
    "! @parameter i_preview_rows   | the rows the preview shows at most, the bad ones first
    "! @parameter i_event_confirm  | the event the popup leaves with after an import (empty: none)
    "! @parameter i_event_cancel   | the event it leaves with when cancelled (empty: none)
    "! Raises z2ui5_cx_utk_util_error: i_tab is no table of structures, or i_fields names a
    "!                                    component the line has not or that is not elementary
    CLASS-METHODS factory
      IMPORTING
        i_tab                 TYPE STANDARD TABLE
        i_fields              TYPE ty_t_field OPTIONAL
        i_check_class         TYPE clike      OPTIONAL
        i_all_or_nothing      TYPE abap_bool  DEFAULT abap_false
        i_date_order          TYPE clike      DEFAULT `DMY`
        i_preview_rows        TYPE i          DEFAULT 100
        i_title               TYPE string     DEFAULT `Import`
        i_text                TYPE string     DEFAULT `Choose an .xlsx or .csv file:`
        i_button_text_confirm TYPE string     DEFAULT `Import`
        i_button_text_cancel  TYPE string     DEFAULT `Cancel`
        i_event_confirm       TYPE string     OPTIONAL
        i_event_cancel        TYPE string     OPTIONAL
      RETURNING
        VALUE(r_result)       TYPE REF TO /z2ui5/cl_utk_pop_import.

    " check_confirmed( ) - Import pressed and rows were taken; value( ) -
    " the rows imported, a standard table of the line type of i_tab
    " (mr_value); value_string( ) - empty; messages( ) - the messages
    "! abap_true when the user pressed Import and at least one row was
    "! taken; abap_false when cancelled or closed
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! a reference to the rows imported - a standard table of the line type
    "! of the table the popup was called with, empty unless confirmed
    METHODS value
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! empty - the value is a table
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.

    "! the messages of the file as last read - conversion errors, the
    "! messages of the app's check, of the rows left out too
    METHODS messages
      RETURNING
        VALUE(result) TYPE ty_t_message.

    METHODS result
      RETURNING
        VALUE(result) TYPE ty_s_result.

    "! one of cs_format by the extension of a file name - empty for any other
    CLASS-METHODS file_format
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! the sheets of a workbook that are not hidden
    CLASS-METHODS file_sheets
      IMPORTING
        content       TYPE xstring
      RETURNING
        VALUE(result) TYPE string_table.

    "! A file as its header row and its cells. The header is the first row
    "! that holds a value. A CSV file is UTF-8 text, its separator the one
    "! of `;`, `,` and the tab its first line has most of; the header of a
    "! CSV column is the text the file has (`Order date`), as that of a
    "! workbook - a column without one is none.
    "! @parameter format | one of cs_format
    "! @parameter sheet  | the sheet of a workbook - empty: the first one
    "! Raises z2ui5_cx_utk_util_error: no such format, the file is not what its format says
    CLASS-METHODS file_read
      IMPORTING
        content       TYPE xstring
        format        TYPE clike
        sheet         TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_grid.

    "! the separator of a CSV text: of `;`, `,` and the tab the one its
    "! first line has most of - `;` when it has none
    CLASS-METHODS csv_separator
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The fields of a table: every elementary component of its line, or
    "! the ones fields names, in that order - each with its label and the
    "! texts of its data element as aliases.
    "! Raises z2ui5_cx_utk_util_error: see factory( )
    CLASS-METHODS fields_by_tab
      IMPORTING
        tab           TYPE ANY TABLE
        fields        TYPE ty_t_field OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_field.

    "! The column of every field, by the header row: first the column whose
    "! header is the name of the field, then the one whose header is its
    "! label or one of its aliases. Upper and lower case and everything that
    "! is no letter and no digit make no difference (`Order-Id` is ORDER_ID);
    "! a column goes to one field only, a column no field takes is left out.
    CLASS-METHODS map_columns
      IMPORTING
        t_column      TYPE ty_t_column
        t_field       TYPE ty_t_field
      RETURNING
        VALUE(result) TYPE ty_t_map.

    "! the errors of a mapping: a mandatory field without a column, a
    "! mapping without any column
    CLASS-METHODS map_check
      IMPORTING
        t_map         TYPE ty_t_map
      RETURNING
        VALUE(result) TYPE ty_t_message.

    "! The text of a cell into a field, converted to its type:
    "! a date as 20240315, 2024-03-15, 15.03.2024, 15/03/2024 or 3/15/2024
    "! (date_order), also with a time behind it; a time as 103000, 10:30:00,
    "! 10:30 or 9:30 PM; a number with a point or a comma as its decimal
    "! separator, with thousands separators and with the sign in front or
    "! behind (`1.234,56`, `1,234.56`, `12-`) - one separator alone is the
    "! decimal one; a flag (abap_bool) as X, TRUE, YES, 1 or empty, FALSE,
    "! NO, 0; a NUMC as digits; a character field through its conversion
    "! exit where it has one (ALPHA pads, CUNIT reads the unit), else as it
    "! is. An empty text clears the field. Nothing is cut and nothing is
    "! rounded: a text too long, a number too large or with more decimals
    "! than the field has raises as a text that is no value of the type does.
    "! @parameter val        | the text of the cell
    "! @parameter kind       | the kind of a workbook cell (z2ui5_cl_utk_util_xlsx=&gt;cs_kind), whose
    "!                         value has the form get_cells( ) gives it - empty: a text
    "! @parameter date_order | DMY or MDY
    "! Raises z2ui5_cx_utk_util_error: the text does not fit the field - its text says why
    CLASS-METHODS cell_to_field
      IMPORTING
        val        TYPE clike
        kind       TYPE clike OPTIONAL
        date_order TYPE clike DEFAULT `DMY`
      CHANGING
        field      TYPE any.

    "! The rows of a file as rows of a table. Every row that has a value in
    "! a mapped column becomes a line: its cells converted with
    "! cell_to_field( ), then checked by check. A cell that does not fit, an
    "! empty cell of a mandatory field and a message of type E, A or X of
    "! the check make the row a bad one.
    "! @parameter grid       | the file, from file_read( )
    "! @parameter t_map      | the column of every field, from map_columns( )
    "! @parameter check      | the check of the app - not bound: none
    "! @parameter good_only  | abap_false: the bad rows are inserted too, with the fields that fit
    "! @parameter t_message  | the messages, by row
    "! @parameter t_status   | every row read, with its state
    "! @parameter rows       | the table the lines are inserted into - not cleared
    CLASS-METHODS rows_convert
      IMPORTING
        grid       TYPE ty_s_grid
        t_map      TYPE ty_t_map
        date_order TYPE clike                              DEFAULT `DMY`
        check      TYPE REF TO /z2ui5/if_utk_pop_import     OPTIONAL
        good_only  TYPE abap_bool                          DEFAULT abap_true
      EXPORTING
        t_message  TYPE ty_t_message
        t_status   TYPE ty_t_status
      CHANGING
        rows       TYPE STANDARD TABLE.

    DATA ms_result  TYPE ty_s_result.
    "! the rows imported, a standard table of the line type of i_tab
    DATA mr_value   TYPE REF TO data.
    "! the rows the preview shows - a table of strings
    DATA mr_preview TYPE REF TO data.
    "! the file the uploader hands over, as a data URI, and its path
    DATA mv_value   TYPE string.
    DATA mv_path    TYPE string.
    "! the sheets of the workbook and the one that is read
    DATA mt_sheet   TYPE ty_t_item.
    DATA mv_sheet   TYPE string.
    "! the fields with their columns - the user changes the columns
    DATA mt_map     TYPE ty_t_map.
    "! the columns of the file a field can take
    DATA mt_column  TYPE ty_t_item.
    " abap2ui5lint-enable unbound-public-attribute

  PROTECTED SECTION.
    DATA client              TYPE REF TO /z2ui5/if_client.
    DATA title               TYPE string.
    DATA question_text       TYPE string.
    DATA button_text_confirm TYPE string.
    DATA button_text_cancel  TYPE string.
    DATA event_confirm       TYPE string.
    DATA event_canceled      TYPE string.
    DATA check_class         TYPE string.
    DATA all_or_nothing      TYPE abap_bool.
    DATA date_order          TYPE string.
    DATA preview_rows        TYPE i.
    "! the fields of the table - what mt_map is checked against
    DATA mt_field            TYPE ty_t_field.
    "! the file as uploaded, kept while the popup is open
    DATA mv_content          TYPE xstring.
    DATA mv_format           TYPE string.
    "! what is wrong with the file or the mapping
    DATA mv_error            TYPE string.
    "! the counts of the preview, as a text and as the type of its strip
    DATA mv_summary          TYPE string.
    DATA mv_summary_type     TYPE string.
    DATA mv_import_enabled   TYPE abap_bool.
    "! the labels of the columns of the preview, C1, C2, ...
    DATA mt_preview_label    TYPE string_table.

    METHODS view_display.

    METHODS view_mapping
      IMPORTING
        content TYPE REF TO /z2ui5/cl_ui5_view_builder.

    METHODS view_preview
      IMPORTING
        content TYPE REF TO /z2ui5/cl_ui5_view_builder.

    METHODS on_upload.
    METHODS on_confirm.

    METHODS leave
      IMPORTING
        event TYPE string.

    "! the file read again: the sheet, the mapping, the rows
    "! @parameter remap | the mapping by the header row - else as the user left it
    METHODS refresh
      IMPORTING
        remap TYPE abap_bool.

    "! the rows of the file converted: the counts, the messages, and - with
    "! accept - the good rows into mr_value
    METHODS convert
      IMPORTING
        grid          TYPE ty_s_grid
        accept        TYPE abap_bool
      RETURNING
        VALUE(result) TYPE ty_t_status.

    "! mt_map as the fields of the table with the columns the user chose -
    "! only columns the file has
    METHODS map_sanitize
      IMPORTING
        grid TYPE ty_s_grid.

    METHODS preview_build
      IMPORTING
        grid     TYPE ty_s_grid
        t_status TYPE ty_t_status.

    METHODS get_check
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/if_utk_pop_import.

    METHODS clear_file.

  PRIVATE SECTION.

    TYPES ty_t_cell_sorted TYPE SORTED TABLE OF /z2ui5/cl_utk_util_xlsx=>ty_s_cell WITH UNIQUE KEY row col.

    CONSTANTS cv_digits TYPE string VALUE `0123456789`.

    "! upper case, letters and digits only - what two headers are compared by
    CLASS-METHODS normalize
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS digits_only
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS file_read_csv
      IMPORTING
        content       TYPE xstring
      RETURNING
        VALUE(result) TYPE ty_s_grid.

    CLASS-METHODS file_read_xlsx
      IMPORTING
        content       TYPE xstring
        sheet         TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_grid.

    CLASS-METHODS text_to_date
      IMPORTING
        val           TYPE string
        kind          TYPE string
        date_order    TYPE string
      RETURNING
        VALUE(result) TYPE d.

    CLASS-METHODS text_to_time
      IMPORTING
        val           TYPE string
        kind          TYPE string
      RETURNING
        VALUE(result) TYPE t.

    CLASS-METHODS text_to_number
      IMPORTING
        val           TYPE string
        kind          TYPE string
      RETURNING
        VALUE(result) TYPE decfloat34.

    CLASS-METHODS set_number
      IMPORTING
        val       TYPE string
        kind      TYPE string
        type_kind TYPE string
      CHANGING
        field     TYPE any.

    CLASS-METHODS set_numc
      IMPORTING
        val   TYPE string
      CHANGING
        field TYPE any.

    CLASS-METHODS set_char
      IMPORTING
        val   TYPE string
      CHANGING
        field TYPE any.

    CLASS-METHODS set_flag
      IMPORTING
        val   TYPE string
      CHANGING
        field TYPE any.

    CLASS-METHODS set_hex
      IMPORTING
        val   TYPE string
      CHANGING
        field TYPE any.

    "! raises z2ui5_cx_utk_util_error with the text
    CLASS-METHODS refuse
      IMPORTING
        val TYPE string.

ENDCLASS.


CLASS /z2ui5/cl_utk_pop_import IMPLEMENTATION.

  METHOD factory.

    FIELD-SYMBOLS <value> TYPE STANDARD TABLE.

    CREATE OBJECT r_result.
    r_result->mt_field            = fields_by_tab( tab    = i_tab
                                                   fields = i_fields ).
    r_result->title               = i_title.
    r_result->question_text       = i_text.
    r_result->button_text_confirm = i_button_text_confirm.
    r_result->button_text_cancel  = i_button_text_cancel.
    r_result->event_confirm       = i_event_confirm.
    r_result->event_canceled      = i_event_cancel.
    r_result->check_class         = to_upper( i_check_class ).
    r_result->all_or_nothing      = i_all_or_nothing.
    r_result->date_order          = to_upper( i_date_order ).
    r_result->preview_rows        = i_preview_rows.
    IF r_result->preview_rows < 1.
      r_result->preview_rows = 1.
    ENDIF.

    " the line type of the caller's table - its rows stay where they are
    r_result->mr_value = /z2ui5/cl_utk_util_context=>conv_copy_ref_data( i_tab ).
    ASSIGN r_result->mr_value->* TO <value>.
    CLEAR <value>.

  ENDMETHOD.

  METHOD check_confirmed.

    result = ms_result-check_confirmed.

  ENDMETHOD.

  METHOD value.

    result = mr_value.

  ENDMETHOD.

  METHOD value_string.

    CLEAR result.

  ENDMETHOD.

  METHOD messages.

    result = ms_result-t_message.

  ENDMETHOD.

  METHOD result.

    result = ms_result.

  ENDMETHOD.

  METHOD refuse.

    RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
      EXPORTING
        val = val.

  ENDMETHOD.

  METHOD file_format.

    DATA lv_name TYPE string.

    lv_name = to_upper( val ).
    lv_name = /z2ui5/cl_utk_util_context=>c_trim( lv_name ).
    IF /z2ui5/cl_utk_util_context=>c_ends_with( val    = lv_name
                                               suffix = `.XLSX` ) = abap_true.
      result = cs_format-xlsx.
    ELSEIF /z2ui5/cl_utk_util_context=>c_ends_with( val    = lv_name
                                                   suffix = `.CSV` ) = abap_true.
      result = cs_format-csv.
    ENDIF.

  ENDMETHOD.

  METHOD file_sheets.

    DATA lo_xlsx TYPE REF TO /z2ui5/cl_utk_util_xlsx.

    lo_xlsx = /z2ui5/cl_utk_util_xlsx=>factory_by_xlsx( content ).
    result = lo_xlsx->get_sheet_names( abap_true ).

  ENDMETHOD.

  METHOD file_read.

    DATA lv_format TYPE string.

    lv_format = to_upper( format ).
    CASE lv_format.
      WHEN cs_format-xlsx.
        result = file_read_xlsx( content = content
                                 sheet   = sheet ).
      WHEN cs_format-csv.
        result = file_read_csv( content ).
      WHEN OTHERS.
        refuse( |No file format { format } - XLSX or CSV| ).
    ENDCASE.

  ENDMETHOD.

  METHOD file_read_xlsx.

    DATA lo_xlsx   TYPE REF TO /z2ui5/cl_utk_util_xlsx.
    DATA lt_cell   TYPE /z2ui5/cl_utk_util_xlsx=>ty_t_cell.
    DATA ls_cell   TYPE /z2ui5/cl_utk_util_xlsx=>ty_s_cell.
    DATA ls_column TYPE ty_s_column.
    DATA lv_header TYPE i.

    lo_xlsx = /z2ui5/cl_utk_util_xlsx=>factory_by_xlsx( content ).
    lt_cell = lo_xlsx->get_cells( sheet = sheet ).

    " the cells come row by row - the first row that has one is the header
    LOOP AT lt_cell INTO ls_cell.
      IF lv_header = 0.
        lv_header = ls_cell-row.
      ENDIF.
      IF ls_cell-row = lv_header.
        CLEAR ls_column.
        ls_column-col    = ls_cell-col.
        ls_column-header = /z2ui5/cl_utk_util_context=>c_trim( ls_cell-value ).
        IF ls_column-header IS NOT INITIAL.
          INSERT ls_column INTO TABLE result-t_column.
        ENDIF.
      ELSE.
        CLEAR ls_cell-formula.
        INSERT ls_cell INTO TABLE result-t_cell.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD file_read_csv.

    DATA lv_text   TYPE string.
    DATA lx_error  TYPE REF TO cx_root.
    DATA lt_rows   TYPE /z2ui5/cl_utk_util_context=>ty_t_csv_cells.
    DATA lt_cells  TYPE string_table.
    DATA lv_value  TYPE string.
    DATA ls_column TYPE ty_s_column.
    DATA ls_cell   TYPE /z2ui5/cl_utk_util_xlsx=>ty_s_cell.
    DATA lv_row    TYPE i.
    DATA lv_col    TYPE i.
    DATA lv_header TYPE abap_bool.

    TRY.
        lv_text = /z2ui5/cl_utk_util_context=>conv_get_string_by_xstring( content ).
      CATCH cx_root INTO lx_error.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val      = `The file is no UTF-8 text - save it as CSV UTF-8`
            previous = lx_error.
    ENDTRY.

    " the cells as the file writes them - the header texts too, as a
    " workbook gives them. Empty lines are no rows
    lt_rows = /z2ui5/cl_utk_util_context=>csv_get_cells( val       = lv_text
                                                        separator = csv_separator( lv_text ) ).

    LOOP AT lt_rows INTO lt_cells.
      lv_row = sy-tabix.

      " the first row that holds a value is the header
      IF lv_header = abap_false.
        LOOP AT lt_cells INTO lv_value.
          CLEAR ls_column.
          ls_column-col    = sy-tabix.
          ls_column-header = /z2ui5/cl_utk_util_context=>c_trim( lv_value ).
          IF ls_column-header IS NOT INITIAL.
            INSERT ls_column INTO TABLE result-t_column.
          ENDIF.
        ENDLOOP.
        IF result-t_column IS NOT INITIAL.
          lv_header = abap_true.
        ENDIF.
        CONTINUE.
      ENDIF.

      LOOP AT lt_cells INTO lv_value.
        lv_col = sy-tabix.
        IF lv_value IS INITIAL.
          CONTINUE.
        ENDIF.
        CLEAR ls_cell.
        ls_cell-row   = lv_row.
        ls_cell-col   = lv_col.
        ls_cell-kind  = /z2ui5/cl_utk_util_xlsx=>cs_kind-text.
        ls_cell-value = lv_value.
        INSERT ls_cell INTO TABLE result-t_cell.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD csv_separator.

    DATA lv_line  TYPE string.
    DATA lv_end   TYPE i.
    DATA lv_count TYPE i.
    DATA lv_best  TYPE i.
    DATA lv_tab   TYPE string.

    lv_line = val.
    lv_end = find( val = lv_line
                   sub = |\n| ).
    IF lv_end >= 0.
      lv_line = substring( val = lv_line
                           len = lv_end ).
    ENDIF.
    lv_end = find( val = lv_line
                   sub = |\r| ).
    IF lv_end >= 0.
      lv_line = substring( val = lv_line
                           len = lv_end ).
    ENDIF.

    result = `;`.
    lv_best = count( val = lv_line
                     sub = `;` ).
    lv_count = count( val = lv_line
                      sub = `,` ).
    IF lv_count > lv_best.
      lv_best = lv_count.
      result = `,`.
    ENDIF.
    lv_tab = |\t|.
    lv_count = count( val = lv_line
                      sub = lv_tab ).
    IF lv_count > lv_best.
      result = lv_tab.
    ENDIF.

  ENDMETHOD.

  METHOD fields_by_tab.

    DATA lt_comp  TYPE abap_component_tab.
    DATA ls_comp  LIKE LINE OF lt_comp.
    DATA lt_field TYPE ty_t_field.
    DATA ls_field TYPE ty_s_field.
    DATA lv_label TYPE string.
    DATA lv_dtel  TYPE string.
    DATA ls_text  TYPE /z2ui5/cl_utk_util_context=>ty_s_data_element_text.
    DATA lv_given TYPE abap_bool.
    DATA lx_error TYPE REF TO cx_root.

    TRY.
        lt_comp = /z2ui5/cl_utk_util_context=>rtti_get_t_attri_by_any( tab ).
      CATCH cx_root INTO lx_error.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val      = `The table to import into has to be a table of structures`
            previous = lx_error.
    ENDTRY.

    lt_field = fields.
    IF lt_field IS INITIAL.
      LOOP AT lt_comp INTO ls_comp.
        IF ls_comp-type->kind <> cl_abap_typedescr=>kind_elem.
          CONTINUE.
        ENDIF.
        CLEAR ls_field.
        ls_field-name = ls_comp-name.
        INSERT ls_field INTO TABLE lt_field.
      ENDLOOP.
    ELSE.
      lv_given = abap_true.
    ENDIF.

    LOOP AT lt_field INTO ls_field.
      ls_field-name = to_upper( /z2ui5/cl_utk_util_context=>c_trim( ls_field-name ) ).
      CLEAR ls_comp.
      READ TABLE lt_comp INTO ls_comp WITH KEY name = ls_field-name.
      IF sy-subrc <> 0.
        refuse( |{ ls_field-name } is no component of the table to import into| ).
      ENDIF.
      IF ls_comp-type->kind <> cl_abap_typedescr=>kind_elem.
        refuse( |{ ls_field-name } is no elementary component - it cannot be imported| ).
      ENDIF.
      IF lv_given = abap_true.
        READ TABLE result WITH KEY name = ls_field-name TRANSPORTING NO FIELDS.
        IF sy-subrc = 0.
          refuse( |{ ls_field-name } is named twice in the fields to import| ).
        ENDIF.
      ENDIF.

      " the texts of the data element: the label, and headers that name it
      lv_label = /z2ui5/cl_utk_util_context=>rtti_get_label_by_descr( ls_comp-type ).
      IF lv_label IS NOT INITIAL.
        lv_dtel = /z2ui5/cl_utk_util_context=>rtti_get_ddic_type_name( ls_comp-type ).
        ls_text = /z2ui5/cl_utk_util_context=>rtti_get_data_element_texts( lv_dtel ).
        INSERT ls_text-medium INTO TABLE ls_field-aliases.
        INSERT ls_text-long INTO TABLE ls_field-aliases.
        INSERT ls_text-short INTO TABLE ls_field-aliases.
        INSERT ls_text-header INTO TABLE ls_field-aliases.
        DELETE ls_field-aliases WHERE table_line IS INITIAL.
      ENDIF.
      IF ls_field-label IS INITIAL.
        ls_field-label = lv_label.
      ENDIF.
      IF ls_field-label IS INITIAL.
        ls_field-label = ls_field-name.
      ENDIF.
      INSERT ls_field INTO TABLE result.
    ENDLOOP.

    IF result IS INITIAL.
      refuse( `The table to import into has no elementary component` ).
    ENDIF.

  ENDMETHOD.

  METHOD normalize.

    DATA lv_text TYPE string.
    DATA lv_len  TYPE i.
    DATA lv_pos  TYPE i.
    DATA lv_char TYPE string.

    lv_text = to_upper( val ).
    lv_len = strlen( lv_text ).
    WHILE lv_pos < lv_len.
      lv_char = substring( val = lv_text
                           off = lv_pos
                           len = 1 ).
      " what a header is written with apart from letters and digits - a
      " letter of another alphabet stays
      IF lv_char NA | _-./\\:;,()[]#*'"\t\n\r|.
        result = result && lv_char.
      ENDIF.
      lv_pos = lv_pos + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD digits_only.

    DATA lv_text TYPE string.
    DATA lv_len  TYPE i.
    DATA lv_pos  TYPE i.
    DATA lv_char TYPE string.

    lv_text = val.
    lv_len = strlen( lv_text ).
    WHILE lv_pos < lv_len.
      lv_char = substring( val = lv_text
                           off = lv_pos
                           len = 1 ).
      IF lv_char CO cv_digits.
        result = result && lv_char.
      ENDIF.
      lv_pos = lv_pos + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD map_columns.

    TYPES:
      BEGIN OF ty_s_head,
        col   TYPE i,
        text  TYPE string,
        taken TYPE abap_bool,
      END OF ty_s_head.
    DATA lt_head   TYPE STANDARD TABLE OF ty_s_head WITH DEFAULT KEY.
    DATA ls_head   TYPE ty_s_head.
    DATA ls_column TYPE ty_s_column.
    DATA ls_field  TYPE ty_s_field.
    DATA ls_map    TYPE ty_s_map.
    DATA lt_name   TYPE string_table.
    DATA lv_name   TYPE string.
    DATA lv_pass   TYPE i.
    FIELD-SYMBOLS <map>  TYPE ty_s_map.
    FIELD-SYMBOLS <head> TYPE ty_s_head.

    LOOP AT t_column INTO ls_column.
      CLEAR ls_head.
      ls_head-col  = ls_column-col.
      ls_head-text = normalize( ls_column-header ).
      IF ls_head-text IS NOT INITIAL.
        INSERT ls_head INTO TABLE lt_head.
      ENDIF.
    ENDLOOP.

    LOOP AT t_field INTO ls_field.
      CLEAR ls_map.
      ls_map-name      = ls_field-name.
      ls_map-label     = ls_field-label.
      ls_map-mandatory = ls_field-mandatory.
      IF ls_map-mandatory = abap_true.
        ls_map-info = `mandatory`.
      ENDIF.
      ls_map-column    = `0`.
      INSERT ls_map INTO TABLE result.
    ENDLOOP.

    " the names first: a column called like a field is that field, whatever
    " label another field has
    DO 2 TIMES.
      lv_pass = sy-index.
      LOOP AT result ASSIGNING <map> WHERE column = `0`.
        CLEAR lt_name.
        IF lv_pass = 1.
          INSERT <map>-name INTO TABLE lt_name.
        ELSE.
          CLEAR ls_field.
          READ TABLE t_field INTO ls_field WITH KEY name = <map>-name.
          INSERT ls_field-label INTO TABLE lt_name.
          INSERT LINES OF ls_field-aliases INTO TABLE lt_name.
        ENDIF.
        LOOP AT lt_name INTO lv_name.
          lv_name = normalize( lv_name ).
          IF lv_name IS INITIAL.
            CONTINUE.
          ENDIF.
          UNASSIGN <head>.
          READ TABLE lt_head ASSIGNING <head> WITH KEY text  = lv_name
                                                       taken = abap_false.
          IF <head> IS ASSIGNED.
            <head>-taken = abap_true.
            <map>-column = |{ <head>-col }|.
            EXIT.
          ENDIF.
        ENDLOOP.
      ENDLOOP.
    ENDDO.

  ENDMETHOD.

  METHOD map_check.

    DATA ls_map     TYPE ty_s_map.
    DATA ls_message TYPE ty_s_message.
    DATA lv_mapped  TYPE abap_bool.

    LOOP AT t_map INTO ls_map.
      IF ls_map-column IS NOT INITIAL AND ls_map-column <> `0`.
        lv_mapped = abap_true.
        CONTINUE.
      ENDIF.
      IF ls_map-mandatory = abap_true.
        CLEAR ls_message.
        ls_message-field = ls_map-name.
        ls_message-type  = `E`.
        ls_message-text  = |The mandatory field { ls_map-label } has no column in the file|.
        INSERT ls_message INTO TABLE result.
      ENDIF.
    ENDLOOP.

    IF lv_mapped = abap_false.
      CLEAR ls_message.
      ls_message-type = `E`.
      ls_message-text = `No column of the file belongs to a field`.
      INSERT ls_message INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD cell_to_field.

    DATA lv_value TYPE string.
    DATA lv_kind  TYPE string.
    DATA lv_type  TYPE string.
    DATA lv_order TYPE string.
    DATA lx_error TYPE REF TO cx_root.

    lv_value = val.
    lv_value = /z2ui5/cl_utk_util_context=>c_trim( lv_value ).
    lv_kind = kind.
    lv_order = to_upper( date_order ).

    IF lv_kind = /z2ui5/cl_utk_util_xlsx=>cs_kind-error.
      refuse( |The cell holds the error { lv_value }| ).
    ENDIF.
    IF lv_value IS INITIAL.
      CLEAR field.
      RETURN.
    ENDIF.

    lv_type = /z2ui5/cl_utk_util_context=>rtti_get_type_kind( field ).
    CASE lv_type.

      WHEN cl_abap_typedescr=>typekind_date.
        field = text_to_date( val        = lv_value
                              kind       = lv_kind
                              date_order = lv_order ).

      WHEN cl_abap_typedescr=>typekind_time.
        field = text_to_time( val  = lv_value
                              kind = lv_kind ).

      WHEN cl_abap_typedescr=>typekind_num.
        set_numc( EXPORTING val   = lv_value
                  CHANGING  field = field ).

      WHEN cl_abap_typedescr=>typekind_char.
        set_char( EXPORTING val   = lv_value
                  CHANGING  field = field ).

      WHEN cl_abap_typedescr=>typekind_string.
        field = lv_value.

      WHEN cl_abap_typedescr=>typekind_hex OR cl_abap_typedescr=>typekind_xstring.
        set_hex( EXPORTING val   = lv_value
                 CHANGING  field = field ).

      WHEN OTHERS.
        IF /z2ui5/cl_utk_util_context=>rtti_check_typekind_number( lv_type ) = abap_true.
          set_number( EXPORTING val       = lv_value
                                kind      = lv_kind
                                type_kind = lv_type
                      CHANGING  field     = field ).
          RETURN.
        ENDIF.
        " a type of a newer release (utclong): as the system converts it
        TRY.
            field = lv_value.
          CATCH cx_root INTO lx_error.
            CLEAR field.
            RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
              EXPORTING
                val      = |"{ lv_value }" does not fit the field|
                previous = lx_error.
        ENDTRY.

    ENDCASE.

  ENDMETHOD.

  METHOD text_to_date.

    DATA lv_text  TYPE string.
    DATA lv_pos   TYPE i.
    DATA lv_sep   TYPE string.
    DATA lt_part  TYPE string_table.
    DATA lv_part  TYPE string.
    DATA lv_p1    TYPE string.
    DATA lv_p2    TYPE string.
    DATA lv_p3    TYPE string.
    DATA lv_year  TYPE i.
    DATA lv_month TYPE i.
    DATA lv_day   TYPE i.
    DATA lv_max   TYPE i.
    DATA lv_n4    TYPE n LENGTH 4.
    DATA lv_n2    TYPE n LENGTH 2.
    DATA lv_date  TYPE string.

    lv_text = val.
    IF kind = /z2ui5/cl_utk_util_xlsx=>cs_kind-time.
      refuse( |"{ val }" is a time, no date| ).
    ENDIF.
    IF kind <> /z2ui5/cl_utk_util_xlsx=>cs_kind-number.
      " a time behind the date - 2024-03-15T10:30:00, 15.03.2024 10:30
      lv_pos = find( val = lv_text
                     sub = `T` ).
      IF lv_pos > 0.
        lv_text = substring( val = lv_text
                             len = lv_pos ).
      ENDIF.
      lv_pos = find( val = lv_text
                     sub = ` ` ).
      IF lv_pos > 0.
        lv_text = substring( val = lv_text
                             len = lv_pos ).
      ENDIF.
    ENDIF.

    IF lv_text CO cv_digits AND strlen( lv_text ) = 8.
      lv_year  = substring( val = lv_text
                            len = 4 ).
      lv_month = substring( val = lv_text
                            off = 4
                            len = 2 ).
      lv_day   = substring( val = lv_text
                            off = 6
                            len = 2 ).
      IF lv_text = `00000000`.
        CLEAR result.
        RETURN.
      ENDIF.
    ELSE.
      IF lv_text CS `-`.
        lv_sep = `-`.
      ELSEIF lv_text CS `.`.
        lv_sep = `.`.
      ELSEIF lv_text CS `/`.
        lv_sep = `/`.
      ELSE.
        refuse( |"{ val }" is no date| ).
      ENDIF.
      SPLIT lv_text AT lv_sep INTO TABLE lt_part.
      IF lines( lt_part ) <> 3.
        refuse( |"{ val }" is no date| ).
      ENDIF.
      LOOP AT lt_part INTO lv_part.
        IF lv_part IS INITIAL OR lv_part CN cv_digits OR strlen( lv_part ) > 4.
          refuse( |"{ val }" is no date| ).
        ENDIF.
        CASE sy-tabix.
          WHEN 1.
            lv_p1 = lv_part.
          WHEN 2.
            lv_p2 = lv_part.
          WHEN 3.
            lv_p3 = lv_part.
        ENDCASE.
      ENDLOOP.
      IF strlen( lv_p1 ) = 4 AND strlen( lv_p2 ) <= 2 AND strlen( lv_p3 ) <= 2.
        lv_year  = lv_p1.
        lv_month = lv_p2.
        lv_day   = lv_p3.
      ELSEIF strlen( lv_p3 ) = 4 AND strlen( lv_p1 ) <= 2 AND strlen( lv_p2 ) <= 2.
        lv_year = lv_p3.
        " 15.03.2024 is day and month everywhere - the order is asked for
        " the other separators only
        IF date_order = `MDY` AND lv_sep <> `.`.
          lv_month = lv_p1.
          lv_day   = lv_p2.
        ELSE.
          lv_day   = lv_p1.
          lv_month = lv_p2.
        ENDIF.
      ELSE.
        refuse( |"{ val }" is no date| ).
      ENDIF.
    ENDIF.

    " the calendar: 31.02. is no date, and a date field would take it
    CASE lv_month.
      WHEN 1 OR 3 OR 5 OR 7 OR 8 OR 10 OR 12.
        lv_max = 31.
      WHEN 4 OR 6 OR 9 OR 11.
        lv_max = 30.
      WHEN 2.
        IF ( lv_year MOD 4 = 0 AND lv_year MOD 100 <> 0 ) OR lv_year MOD 400 = 0.
          lv_max = 29.
        ELSE.
          lv_max = 28.
        ENDIF.
      WHEN OTHERS.
        refuse( |"{ val }" is no date - there is no month { lv_month }| ).
    ENDCASE.
    IF lv_year < 1 OR lv_day < 1 OR lv_day > lv_max.
      refuse( |"{ val }" is no date of the calendar| ).
    ENDIF.

    lv_n4 = lv_year.
    lv_date = lv_n4.
    lv_n2 = lv_month.
    lv_date = lv_date && lv_n2.
    lv_n2 = lv_day.
    lv_date = lv_date && lv_n2.
    result = lv_date.

  ENDMETHOD.

  METHOD text_to_time.

    DATA lv_text   TYPE string.
    DATA lv_upper  TYPE string.
    DATA lv_pos    TYPE i.
    DATA lv_digits TYPE string.

    lv_text = val.
    IF kind = /z2ui5/cl_utk_util_xlsx=>cs_kind-date.
      refuse( |"{ val }" is a date, no time| ).
    ENDIF.
    " the time of a timestamp - 2024-03-15T10:30:00
    lv_pos = find( val = lv_text
                   sub = `T` ).
    IF lv_pos > 0.
      lv_text = substring( val = lv_text
                           off = lv_pos + 1 ).
    ENDIF.

    lv_upper = to_upper( lv_text ).
    lv_digits = digits_only( lv_text ).
    IF lv_upper CN `0123456789:. APM` OR lv_digits IS INITIAL.
      refuse( |"{ val }" is no time| ).
    ENDIF.
    " seconds with a fraction - 10:30:00.000
    lv_pos = find( val = lv_text
                   sub = `.` ).
    IF lv_pos > 0.
      lv_text = substring( val = lv_text
                           len = lv_pos ).
      lv_digits = digits_only( lv_text ).
    ENDIF.
    IF lv_text NS `:` AND strlen( lv_digits ) <> 6.
      refuse( |"{ val }" is no time| ).
    ENDIF.

    result = /z2ui5/cl_utk_util_context=>conv_string_to_time( lv_text ).
    " initial is midnight - or a text that is no time
    IF result IS INITIAL AND lv_digits CN `0`.
      refuse( |"{ val }" is no time| ).
    ENDIF.

  ENDMETHOD.

  METHOD text_to_number.

    DATA lv_text   TYPE string.
    DATA lv_len    TYPE i.
    DATA lv_dots   TYPE i.
    DATA lv_commas TYPE i.
    DATA lv_minus  TYPE i.
    DATA lv_pos    TYPE i.

    lv_text = val.
    IF kind = /z2ui5/cl_utk_util_xlsx=>cs_kind-boolean.
      result = 1.
      RETURN.
    ENDIF.
    IF kind = /z2ui5/cl_utk_util_xlsx=>cs_kind-date
        OR kind = /z2ui5/cl_utk_util_xlsx=>cs_kind-time
        OR kind = /z2ui5/cl_utk_util_xlsx=>cs_kind-timestamp.
      " a date or a timestamp as the number it is in ABAP
      result = digits_only( lv_text ).
      RETURN.
    ENDIF.

    " blanks and apostrophes group the thousands - 1 234,56 and 1'234.56
    lv_text = replace( val  = lv_text
                       sub  = ` `
                       with = ``
                       occ  = 0 ).
    lv_text = replace( val  = lv_text
                       sub  = `'`
                       with = ``
                       occ  = 0 ).
    IF strlen( lv_text ) > 1 AND substring( val = lv_text
                                            len = 1 ) = `+`.
      lv_text = substring( val = lv_text
                           off = 1 ).
    ENDIF.

    lv_len = strlen( lv_text ).
    IF lv_text CN `0123456789.,-` OR lv_text NA cv_digits.
      refuse( |"{ val }" is no number| ).
    ENDIF.
    " the sign in front or behind, once
    lv_minus = count( val = lv_text
                      sub = `-` ).
    IF lv_minus > 1.
      refuse( |"{ val }" is no number| ).
    ENDIF.
    IF lv_minus = 1.
      lv_pos = find( val = lv_text
                     sub = `-` ).
      IF lv_pos <> 0 AND lv_pos <> lv_len - 1.
        refuse( |"{ val }" is no number| ).
      ENDIF.
    ENDIF.

    lv_dots = count( val = lv_text
                     sub = `.` ).
    lv_commas = count( val = lv_text
                       sub = `,` ).
    IF kind = /z2ui5/cl_utk_util_xlsx=>cs_kind-number.
      " a number cell: a point, no grouping
      IF lv_commas > 0 OR lv_dots > 1.
        refuse( |"{ val }" is no number| ).
      ENDIF.
    ELSEIF lv_dots > 0 AND lv_commas > 0.
      " both: the one that comes last is the decimal separator, once
      IF find( val = lv_text
               sub = `.`
               occ = -1 ) > find( val = lv_text
                                  sub = `,`
                                  occ = -1 ).
        IF lv_dots > 1.
          refuse( |"{ val }" is no number| ).
        ENDIF.
      ELSEIF lv_commas > 1.
        refuse( |"{ val }" is no number| ).
      ENDIF.
    ENDIF.

    result = /z2ui5/cl_utk_util_context=>conv_string_to_number( lv_text ).

  ENDMETHOD.

  METHOD set_number.

    DATA lv_number TYPE decfloat34.
    DATA lv_whole  TYPE abap_bool.
    DATA lv_fits   TYPE abap_bool.

    lv_number = text_to_number( val  = val
                                kind = kind ).

    " i, int1, int2, int8 (by its value, a constant lower releases lack)
    IF type_kind = cl_abap_typedescr=>typekind_int OR type_kind = cl_abap_typedescr=>typekind_int1
        OR type_kind = cl_abap_typedescr=>typekind_int2 OR type_kind = `8`.
      lv_whole = abap_true.
    ENDIF.
    IF lv_whole = abap_true AND frac( lv_number ) <> 0.
      refuse( |"{ val }" is no whole number| ).
    ENDIF.

    " the range of the integers, checked here: the assignment raises on a
    " system and is not to be relied on where it does not
    lv_fits = abap_true.
    CASE type_kind.
      WHEN cl_abap_typedescr=>typekind_int.
        IF lv_number < -2147483648 OR lv_number > 2147483647.
          lv_fits = abap_false.
        ENDIF.
      WHEN cl_abap_typedescr=>typekind_int1.
        IF lv_number < 0 OR lv_number > 255.
          lv_fits = abap_false.
        ENDIF.
      WHEN cl_abap_typedescr=>typekind_int2.
        IF lv_number < -32768 OR lv_number > 32767.
          lv_fits = abap_false.
        ENDIF.
    ENDCASE.
    IF lv_fits = abap_true.
      TRY.
          field = lv_number.
        CATCH cx_root.
          lv_fits = abap_false.
      ENDTRY.
    ENDIF.
    " what the field holds now is the number, or the number did not fit: a
    " packed field rounds the decimals it has not, without an exception. A
    " binary float is not compared - it holds the nearest value it can
    IF lv_fits = abap_true AND type_kind <> cl_abap_typedescr=>typekind_float AND field <> lv_number.
      lv_fits = abap_false.
    ENDIF.
    IF lv_fits = abap_false.
      CLEAR field.
      refuse( |"{ val }" does not fit the field - too large, or more decimals than it has| ).
    ENDIF.

  ENDMETHOD.

  METHOD set_numc.

    DATA lv_text  TYPE string.
    DATA lv_field TYPE string.

    lv_text = val.
    IF lv_text CN cv_digits.
      refuse( |"{ val }" has more than digits| ).
    ENDIF.
    field = lv_text.
    " the field cuts what is too long in front - compare without the zeros
    lv_field = field.
    lv_field = shift_left( val = lv_field
                           sub = `0` ).
    lv_text = shift_left( val = lv_text
                          sub = `0` ).
    IF lv_field <> lv_text.
      CLEAR field.
      refuse( |"{ val }" is longer than the field| ).
    ENDIF.

  ENDMETHOD.

  METHOD set_char.

    DATA lo_elem  TYPE REF TO cl_abap_elemdescr.
    DATA lv_mask  TYPE string.
    DATA lv_exit  TYPE string.
    DATA lx_error TYPE REF TO /z2ui5/cx_utk_util_error.
    DATA lv_field TYPE string.

    IF /z2ui5/cl_utk_util_context=>rtti_check_boolean( field ) = abap_true.
      set_flag( EXPORTING val   = val
                CHANGING  field = field ).
      RETURN.
    ENDIF.

    " the conversion exit of the domain - an edit mask ==ALPHA
    lo_elem ?= cl_abap_typedescr=>describe_by_data( field ).
    lv_mask = lo_elem->edit_mask.
    IF strlen( lv_mask ) > 2 AND substring( val = lv_mask
                                            len = 2 ) = `==`.
      lv_exit = to_upper( substring( val = lv_mask
                                     off = 2 ) ).
    ENDIF.

    IF lv_exit IS INITIAL OR lv_exit = `ALPHA`.
      " as it is - and what is cut does not fit. ALPHA cuts as well
      field = val.
      lv_field = field.
      IF lv_field <> val.
        CLEAR field.
        refuse( |"{ val }" is longer than the field| ).
      ENDIF.
    ENDIF.
    IF lv_exit IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        /z2ui5/cl_utk_util_context=>conv_exit( EXPORTING convexit = lv_exit
                                                        from     = val
                                              CHANGING  value    = field ).
      CATCH /z2ui5/cx_utk_util_error INTO lx_error.
        CLEAR field.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val      = |"{ val }": { lx_error->get_text( ) }|
            previous = lx_error.
    ENDTRY.

  ENDMETHOD.

  METHOD set_flag.

    DATA lv_text TYPE string.

    lv_text = to_upper( val ).
    CASE lv_text.
      WHEN `X` OR `TRUE` OR `YES` OR `Y` OR `1`.
        field = abap_true.
      WHEN `FALSE` OR `NO` OR `N` OR `0` OR `-`.
        field = abap_false.
      WHEN OTHERS.
        refuse( |"{ val }" is neither yes nor no - X, TRUE, YES, 1 or empty, FALSE, NO, 0| ).
    ENDCASE.

  ENDMETHOD.

  METHOD set_hex.

    DATA lv_text TYPE string.
    DATA lv_hex  TYPE xstring.
    DATA lv_back TYPE xstring.
    DATA lv_len  TYPE i.

    lv_text = to_upper( val ).
    IF lv_text CN `0123456789ABCDEF` OR strlen( lv_text ) MOD 2 <> 0.
      refuse( |"{ val }" is no hex value| ).
    ENDIF.
    lv_hex = lv_text.
    field = lv_hex.
    lv_back = field.
    " a fixed length fills up with zeros behind - longer is cut
    lv_len = xstrlen( lv_hex ).
    IF xstrlen( lv_back ) < lv_len OR lv_back(lv_len) <> lv_hex.
      CLEAR field.
      refuse( |"{ val }" is longer than the field| ).
    ENDIF.

  ENDMETHOD.

  METHOD rows_convert.

    TYPES:
      BEGIN OF ty_s_active,
        name      TYPE string,
        label     TYPE string,
        mandatory TYPE abap_bool,
        col       TYPE i,
      END OF ty_s_active.
    DATA lt_active   TYPE STANDARD TABLE OF ty_s_active WITH DEFAULT KEY.
    DATA ls_active   TYPE ty_s_active.
    DATA ls_map      TYPE ty_s_map.
    DATA lt_cell     TYPE ty_t_cell_sorted.
    DATA ls_cell     TYPE /z2ui5/cl_utk_util_xlsx=>ty_s_cell.
    DATA lt_row      TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA lv_row      TYPE i.
    DATA lv_last     TYPE i.
    DATA lr_line     TYPE REF TO data.
    DATA lt_message  TYPE ty_t_message.
    DATA lt_check    TYPE ty_t_message.
    DATA ls_message  TYPE ty_s_message.
    DATA ls_status   TYPE ty_s_status.
    DATA lv_any      TYPE abap_bool.
    DATA lv_value    TYPE string.
    DATA lx_error    TYPE REF TO /z2ui5/cx_utk_util_error.
    DATA lx_root     TYPE REF TO cx_root.
    FIELD-SYMBOLS <line>    TYPE any.
    FIELD-SYMBOLS <field>   TYPE any.
    FIELD-SYMBOLS <message> TYPE ty_s_message.

    CLEAR t_message.
    CLEAR t_status.

    LOOP AT t_map INTO ls_map.
      IF ls_map-column IS INITIAL OR ls_map-column CN cv_digits OR strlen( ls_map-column ) > 6.
        CONTINUE.
      ENDIF.
      CLEAR ls_active.
      ls_active-col = ls_map-column.
      IF ls_active-col = 0.
        CONTINUE.
      ENDIF.
      ls_active-name      = ls_map-name.
      ls_active-label     = ls_map-label.
      ls_active-mandatory = ls_map-mandatory.
      INSERT ls_active INTO TABLE lt_active.
    ENDLOOP.
    IF lt_active IS INITIAL.
      RETURN.
    ENDIF.

    " a cell twice is the same cell - the sorted table keeps the first
    LOOP AT grid-t_cell INTO ls_cell.
      INSERT ls_cell INTO TABLE lt_cell.
    ENDLOOP.
    LOOP AT lt_cell INTO ls_cell.
      IF ls_cell-row <> lv_last.
        lv_last = ls_cell-row.
        INSERT lv_last INTO TABLE lt_row.
      ENDIF.
    ENDLOOP.

    CREATE DATA lr_line LIKE LINE OF rows.
    ASSIGN lr_line->* TO <line>.

    LOOP AT lt_row INTO lv_row.

      CLEAR <line>.
      CLEAR lt_message.
      CLEAR ls_status.
      ls_status-row  = lv_row.
      ls_status-good = abap_true.
      lv_any = abap_false.

      LOOP AT lt_active INTO ls_active.
        CLEAR ls_cell.
        READ TABLE lt_cell INTO ls_cell WITH TABLE KEY row = lv_row
                                                       col = ls_active-col.
        lv_value = /z2ui5/cl_utk_util_context=>c_trim( ls_cell-value ).
        CLEAR ls_message.
        ls_message-row   = lv_row.
        ls_message-field = ls_active-name.
        ls_message-type  = `E`.

        UNASSIGN <field>.
        ASSIGN COMPONENT ls_active-name OF STRUCTURE <line> TO <field>.
        IF <field> IS NOT ASSIGNED.
          ls_message-text = |{ ls_active-name } is no field of the table|.
          INSERT ls_message INTO TABLE lt_message.
          CONTINUE.
        ENDIF.
        IF lv_value IS INITIAL.
          IF ls_active-mandatory = abap_true.
            ls_message-text = |{ ls_active-label } is mandatory and empty|.
            INSERT ls_message INTO TABLE lt_message.
          ENDIF.
          CONTINUE.
        ENDIF.
        lv_any = abap_true.
        TRY.
            cell_to_field( EXPORTING val        = lv_value
                                     kind       = ls_cell-kind
                                     date_order = date_order
                           CHANGING  field      = <field> ).
          CATCH /z2ui5/cx_utk_util_error INTO lx_error.
            CLEAR <field>.
            ls_message-text = |{ ls_active-label }: { lx_error->get_text( ) }|.
            INSERT ls_message INTO TABLE lt_message.
        ENDTRY.
      ENDLOOP.

      " a row without a value in any mapped column is no row
      IF lv_any = abap_false.
        CONTINUE.
      ENDIF.

      " the check of the app sees rows that are what the file says only
      IF lt_message IS INITIAL AND check IS BOUND.
        CLEAR lt_check.
        TRY.
            lt_check = check->check_row( row    = <line>
                                         row_no = lv_row ).
          CATCH cx_root INTO lx_root.
            CLEAR lt_check.
            CLEAR ls_message.
            ls_message-type = `E`.
            ls_message-text = lx_root->get_text( ).
            INSERT ls_message INTO TABLE lt_check.
        ENDTRY.
        LOOP AT lt_check ASSIGNING <message>.
          <message>-row   = lv_row.
          <message>-type  = to_upper( <message>-type ).
          <message>-field = to_upper( <message>-field ).
          IF <message>-type IS INITIAL.
            <message>-type = `E`.
          ENDIF.
        ENDLOOP.
        INSERT LINES OF lt_check INTO TABLE lt_message.
      ENDIF.

      LOOP AT lt_message INTO ls_message.
        CASE ls_message-type.
          WHEN `E` OR `A` OR `X`.
            ls_status-good = abap_false.
          WHEN `W`.
            ls_status-warning = abap_true.
        ENDCASE.
      ENDLOOP.
      IF ls_status-good = abap_false.
        ls_status-warning = abap_false.
      ENDIF.

      INSERT ls_status INTO TABLE t_status.
      INSERT LINES OF lt_message INTO TABLE t_message.
      IF ls_status-good = abap_true OR good_only = abap_false.
        INSERT <line> INTO TABLE rows.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD get_check.

    DATA lx_error TYPE REF TO cx_root.

    IF check_class IS INITIAL.
      RETURN.
    ENDIF.
    TRY.
        CREATE OBJECT result TYPE (check_class).
      CATCH cx_root INTO lx_error.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val      = |{ check_class } is no check of an import (z2ui5_if_utk_pop_import)|
            previous = lx_error.
    ENDTRY.

  ENDMETHOD.

  METHOD clear_file.

    FIELD-SYMBOLS <preview> TYPE STANDARD TABLE.

    CLEAR mv_content.
    CLEAR mv_format.
    CLEAR mt_sheet.
    CLEAR mv_sheet.
    CLEAR mt_map.
    CLEAR mt_column.
    CLEAR mt_preview_label.
    CLEAR mv_summary.
    CLEAR mv_summary_type.
    CLEAR mv_import_enabled.
    CLEAR ms_result-file_name.
    CLEAR ms_result-rows_total.
    CLEAR ms_result-rows_good.
    CLEAR ms_result-rows_bad.
    CLEAR ms_result-t_message.
    IF mr_preview IS BOUND.
      ASSIGN mr_preview->* TO <preview>.
      CLEAR <preview>.
    ENDIF.

  ENDMETHOD.

  METHOD on_upload.

    DATA lv_name  TYPE string.
    DATA lv_slash TYPE i.
    DATA lt_sheet TYPE string_table.
    DATA lv_sheet TYPE string.
    DATA ls_item  TYPE ty_s_item.

    clear_file( ).
    CLEAR mv_error.

    " the name without the folder - the browser hands C:\fakepath\name over
    lv_name = mv_path.
    lv_name = replace( val  = lv_name
                       sub  = `\`
                       with = `/`
                       occ  = 0 ).
    lv_slash = find( val = lv_name
                     sub = `/`
                     occ = -1 ).
    IF lv_slash >= 0.
      lv_name = substring( val = lv_name
                           off = lv_slash + 1 ).
    ENDIF.

    mv_content = /z2ui5/cl_utk_util_context=>conv_get_xstring_by_data_uri( mv_value ).
    CLEAR mv_value.
    CLEAR mv_path.

    mv_format = file_format( lv_name ).
    IF mv_format IS INITIAL OR mv_content IS INITIAL.
      CLEAR mv_content.
      mv_error = |{ lv_name } is no .xlsx and no .csv file|.
      RETURN.
    ENDIF.
    ms_result-file_name = lv_name.

    IF mv_format = cs_format-xlsx.
      lt_sheet = file_sheets( mv_content ).
      LOOP AT lt_sheet INTO lv_sheet.
        CLEAR ls_item.
        ls_item-key  = lv_sheet.
        ls_item-text = lv_sheet.
        INSERT ls_item INTO TABLE mt_sheet.
        IF mv_sheet IS INITIAL.
          mv_sheet = lv_sheet.
        ENDIF.
      ENDLOOP.
    ENDIF.

    refresh( abap_true ).

  ENDMETHOD.

  METHOD refresh.

    DATA ls_grid    TYPE ty_s_grid.
    DATA ls_column  TYPE ty_s_column.
    DATA ls_item    TYPE ty_s_item.
    DATA lt_status  TYPE ty_t_status.

    CLEAR mv_error.
    IF mv_content IS INITIAL.
      RETURN.
    ENDIF.

    " the sheet comes from the browser - only one the workbook has
    IF mt_sheet IS NOT INITIAL.
      READ TABLE mt_sheet WITH KEY key = mv_sheet TRANSPORTING NO FIELDS.
      IF sy-subrc <> 0.
        READ TABLE mt_sheet INTO ls_item INDEX 1.
        mv_sheet = ls_item-key.
      ENDIF.
    ENDIF.

    ls_grid = file_read( content = mv_content
                         format  = mv_format
                         sheet   = mv_sheet ).

    CLEAR mt_column.
    CLEAR ls_item.
    ls_item-key  = `0`.
    ls_item-text = `(no column)`.
    INSERT ls_item INTO TABLE mt_column.
    LOOP AT ls_grid-t_column INTO ls_column.
      CLEAR ls_item.
      ls_item-key  = |{ ls_column-col }|.
      ls_item-text = |{ /z2ui5/cl_utk_util_xlsx=>column_to_letters( ls_column-col ) } - { ls_column-header }|.
      INSERT ls_item INTO TABLE mt_column.
    ENDLOOP.

    IF remap = abap_true.
      mt_map = map_columns( t_column = ls_grid-t_column
                            t_field  = mt_field ).
    ELSE.
      map_sanitize( ls_grid ).
    ENDIF.

    lt_status = convert( grid   = ls_grid
                         accept = abap_false ).
    preview_build( grid     = ls_grid
                   t_status = lt_status ).

  ENDMETHOD.

  METHOD map_sanitize.

    DATA lt_user  TYPE ty_t_map.
    DATA ls_user  TYPE ty_s_map.
    DATA lt_empty TYPE ty_t_column.
    DATA lv_col   TYPE i.
    FIELD-SYMBOLS <map> TYPE ty_s_map.

    lt_user = mt_map.
    " the fields and their texts as the table has them, without a column
    mt_map = map_columns( t_column = lt_empty
                          t_field  = mt_field ).
    LOOP AT mt_map ASSIGNING <map>.
      CLEAR ls_user.
      READ TABLE lt_user INTO ls_user WITH KEY name = <map>-name.
      IF sy-subrc <> 0 OR ls_user-column IS INITIAL OR ls_user-column CN cv_digits
          OR strlen( ls_user-column ) > 6.
        CONTINUE.
      ENDIF.
      lv_col = ls_user-column.
      READ TABLE grid-t_column WITH KEY col = lv_col TRANSPORTING NO FIELDS.
      IF sy-subrc = 0.
        <map>-column = |{ lv_col }|.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD convert.

    DATA lt_error   TYPE ty_t_message.
    DATA ls_message TYPE ty_s_message.
    DATA ls_status  TYPE ty_s_status.
    DATA lr_rows    TYPE REF TO data.
    DATA lx_error   TYPE REF TO /z2ui5/cx_utk_util_error.
    FIELD-SYMBOLS <value> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <rows>  TYPE STANDARD TABLE.

    ASSIGN mr_value->* TO <value>.
    CLEAR <value>.
    CREATE DATA lr_rows LIKE <value>.
    ASSIGN lr_rows->* TO <rows>.

    CLEAR ms_result-t_message.
    CLEAR ms_result-rows_total.
    CLEAR ms_result-rows_good.
    CLEAR ms_result-rows_bad.
    CLEAR mv_summary.
    mv_import_enabled = abap_false.
    mv_summary_type = `Error`.

    lt_error = map_check( mt_map ).
    IF lt_error IS NOT INITIAL.
      ms_result-t_message = lt_error.
      LOOP AT lt_error INTO ls_message.
        IF mv_error IS NOT INITIAL.
          mv_error = mv_error && `. `.
        ENDIF.
        mv_error = mv_error && ls_message-text.
      ENDLOOP.
      RETURN.
    ENDIF.

    TRY.
        rows_convert( EXPORTING grid       = grid
                                t_map      = mt_map
                                date_order = date_order
                                check      = get_check( )
                      IMPORTING t_message  = ms_result-t_message
                                t_status   = result
                      CHANGING  rows       = <rows> ).
      CATCH /z2ui5/cx_utk_util_error INTO lx_error.
        CLEAR result.
        CLEAR ms_result-t_message.
        mv_error = lx_error->get_text( ).
        RETURN.
    ENDTRY.

    LOOP AT result INTO ls_status.
      ms_result-rows_total = ms_result-rows_total + 1.
      IF ls_status-good = abap_true.
        ms_result-rows_good = ms_result-rows_good + 1.
      ELSE.
        ms_result-rows_bad = ms_result-rows_bad + 1.
      ENDIF.
    ENDLOOP.

    IF ms_result-rows_total = 0.
      mv_summary = `The file has no row under its header`.
    ELSEIF ms_result-rows_bad = 0.
      mv_summary = |{ ms_result-rows_total } rows, all good|.
      mv_summary_type = `Success`.
      mv_import_enabled = abap_true.
    ELSEIF all_or_nothing = abap_true.
      mv_summary = |{ ms_result-rows_total } rows: { ms_result-rows_good } good, { ms_result-rows_bad }|
                && ` with errors - nothing is imported while a row has an error`.
    ELSEIF ms_result-rows_good = 0.
      mv_summary = |{ ms_result-rows_total } rows, all with errors|.
    ELSE.
      mv_summary = |{ ms_result-rows_total } rows: { ms_result-rows_good } good, { ms_result-rows_bad }|
                && ` with errors - the good rows are imported`.
      mv_summary_type = `Warning`.
      mv_import_enabled = abap_true.
    ENDIF.

    IF accept = abap_true AND mv_import_enabled = abap_true.
      <value> = <rows>.
    ENDIF.

  ENDMETHOD.

  METHOD preview_build.

    DATA lt_name    TYPE string_table.
    DATA ls_map     TYPE ty_s_map.
    DATA lt_col     TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA lv_col     TYPE i.
    DATA lv_index   TYPE i.
    DATA lt_cell    TYPE ty_t_cell_sorted.
    DATA ls_cell    TYPE /z2ui5/cl_utk_util_xlsx=>ty_s_cell.
    DATA lt_status  TYPE ty_t_status.
    DATA ls_status  TYPE ty_s_status.
    DATA ls_message TYPE ty_s_message.
    DATA lv_text    TYPE string.
    DATA lv_pass    TYPE i.
    DATA lv_shown   TYPE i.
    DATA lv_name    TYPE string.
    FIELD-SYMBOLS <preview> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>    TYPE any.
    FIELD-SYMBOLS <field>   TYPE any.

    CLEAR mt_preview_label.
    INSERT `ZROW` INTO TABLE lt_name.
    INSERT `ZICON` INTO TABLE lt_name.
    INSERT `ZSTATE` INTO TABLE lt_name.
    INSERT `ZSTATUS` INTO TABLE lt_name.
    INSERT `ZTEXT` INTO TABLE lt_name.
    LOOP AT mt_map INTO ls_map.
      IF ls_map-column IS INITIAL OR ls_map-column = `0`.
        CONTINUE.
      ENDIF.
      lv_col = ls_map-column.
      INSERT lv_col INTO TABLE lt_col.
      INSERT ls_map-label INTO TABLE mt_preview_label.
      lv_name = |C{ lines( lt_col ) }|.
      INSERT lv_name INTO TABLE lt_name.
    ENDLOOP.

    mr_preview = /z2ui5/cl_utk_util_context=>rtti_create_tab_by_names( lt_name ).
    ASSIGN mr_preview->* TO <preview>.

    LOOP AT grid-t_cell INTO ls_cell.
      INSERT ls_cell INTO TABLE lt_cell.
    ENDLOOP.

    " the bad rows first - they are what the user has to look at
    DO 2 TIMES.
      lv_pass = sy-index.
      LOOP AT t_status INTO ls_status.
        IF ( lv_pass = 1 AND ls_status-good = abap_false ) OR ( lv_pass = 2 AND ls_status-good = abap_true ).
          INSERT ls_status INTO TABLE lt_status.
        ENDIF.
      ENDLOOP.
    ENDDO.

    LOOP AT lt_status INTO ls_status.
      IF lv_shown >= preview_rows.
        EXIT.
      ENDIF.
      lv_shown = lv_shown + 1.
      INSERT INITIAL LINE INTO TABLE <preview> ASSIGNING <line>.

      ASSIGN COMPONENT `ZROW` OF STRUCTURE <line> TO <field>.
      <field> = |{ ls_status-row }|.
      ASSIGN COMPONENT `ZICON` OF STRUCTURE <line> TO <field>.
      IF ls_status-good = abap_false.
        <field> = `sap-icon://message-error`.
      ELSEIF ls_status-warning = abap_true.
        <field> = `sap-icon://message-warning`.
      ELSE.
        <field> = `sap-icon://message-success`.
      ENDIF.
      ASSIGN COMPONENT `ZSTATE` OF STRUCTURE <line> TO <field>.
      IF ls_status-good = abap_false.
        <field> = `Error`.
      ELSEIF ls_status-warning = abap_true.
        <field> = `Warning`.
      ELSE.
        <field> = `Success`.
      ENDIF.
      ASSIGN COMPONENT `ZSTATUS` OF STRUCTURE <line> TO <field>.
      IF ls_status-good = abap_false.
        <field> = `Error`.
      ELSEIF ls_status-warning = abap_true.
        <field> = `Warning`.
      ELSE.
        <field> = `OK`.
      ENDIF.

      CLEAR lv_text.
      LOOP AT ms_result-t_message INTO ls_message WHERE row = ls_status-row.
        IF lv_text IS NOT INITIAL.
          lv_text = lv_text && |\n|.
        ENDIF.
        lv_text = lv_text && ls_message-text.
      ENDLOOP.
      ASSIGN COMPONENT `ZTEXT` OF STRUCTURE <line> TO <field>.
      <field> = lv_text.

      LOOP AT lt_col INTO lv_col.
        lv_index = sy-tabix.
        CLEAR ls_cell.
        READ TABLE lt_cell INTO ls_cell WITH TABLE KEY row = ls_status-row
                                                       col = lv_col.
        lv_name = |C{ lv_index }|.
        ASSIGN COMPONENT lv_name OF STRUCTURE <line> TO <field>.
        <field> = ls_cell-value.
      ENDLOOP.
    ENDLOOP.

    IF lines( lt_status ) > lv_shown.
      mv_summary = mv_summary && | ({ lv_shown } of them shown)|.
    ENDIF.

  ENDMETHOD.

  METHOD on_confirm.

    DATA ls_grid   TYPE ty_s_grid.
    DATA lt_status TYPE ty_t_status.
    FIELD-SYMBOLS <value> TYPE STANDARD TABLE.

    " read again: what is imported is what the file and the mapping give
    " now, not what a preview showed
    IF mv_content IS INITIAL.
      RETURN.
    ENDIF.
    CLEAR mv_error.
    ls_grid = file_read( content = mv_content
                         format  = mv_format
                         sheet   = mv_sheet ).
    map_sanitize( ls_grid ).
    lt_status = convert( grid   = ls_grid
                         accept = abap_true ).

    ASSIGN mr_value->* TO <value>.
    IF <value> IS INITIAL.
      " a mapping changed since the preview, and the rows are not good now
      preview_build( grid     = ls_grid
                     t_status = lt_status ).
      RETURN.
    ENDIF.
    ms_result-check_confirmed = abap_true.

  ENDMETHOD.

  METHOD leave.

    DATA ls_result TYPE ty_s_result.

    " the file and the preview are not kept with the app that called
    ls_result = ms_result.
    clear_file( ).
    ms_result = ls_result.
    CLEAR mr_preview.

    client->popup_destroy( ).
    IF event IS INITIAL.
      client->nav_app_leave( ).
    ELSE.
      client->nav_app_leave( event = event ).
    ENDIF.

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    DATA lv_event TYPE string.
    DATA lx_error TYPE REF TO /z2ui5/cx_utk_util_error.
    FIELD-SYMBOLS <value> TYPE STANDARD TABLE.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " a restored draft (browser Forward, a reload): the popup went with
      " the page - show it again
      view_display( ).
      RETURN.
    ENDIF.

    lv_event = client->get( )-event.
    TRY.
        CASE lv_event.

          WHEN `UPLOAD`.
            on_upload( ).

          WHEN `SHEET`.
            refresh( abap_true ).

          WHEN `MAP`.
            refresh( abap_false ).

          WHEN `BUTTON_CONFIRM`.
            on_confirm( ).
            IF ms_result-check_confirmed = abap_true.
              leave( event_confirm ).
              RETURN.
            ENDIF.

          WHEN `BUTTON_CANCEL`.
            ms_result-check_confirmed = abap_false.
            ASSIGN mr_value->* TO <value>.
            CLEAR <value>.
            leave( event_canceled ).
            RETURN.

          WHEN OTHERS.
            RETURN.

        ENDCASE.

      CATCH /z2ui5/cx_utk_util_error INTO lx_error.
        " a file that is not what its name says, a check class that is none
        clear_file( ).
        mv_error = lx_error->get_text( ).
    ENDTRY.

    view_display( ).

  ENDMETHOD.

  METHOD view_display.

    DATA popup   TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA content TYPE REF TO /z2ui5/cl_ui5_view_builder.

    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`       v = `sap.m`
            )->a( n = `xmlns:core`  v = `sap.ui.core`
            )->a( n = `xmlns:z2ui5` v = `z2ui5.cc`
            )->ele( `Dialog`
                )->a( n = `title`        t = title
                )->a( n = `contentWidth` v = `64rem`
                )->a( n = `resizable`    v = `true`
                )->a( n = `draggable`    v = `true`
                )->a( n = `afterClose`   v = client->_event( `BUTTON_CANCEL` ) ).

    content = popup->ele( `content`
        )->ele( `VBox`
            )->a( n = `class` v = `sapUiSmallMargin` ).

    content->tag( `Label`
        )->a( n = `text` t = question_text ).
    content->tag( n = `FileUploader` ns = `z2ui5`
        )->a( n = `value`             v = client->_bind( mv_value )
        )->a( n = `path`              v = client->_bind( mv_path )
        )->a( n = `placeholder`       v = `Choose a file`
        )->a( n = `checkDirectUpload` v = `true`
        )->a( n = `fileType`          v = `xlsx,csv`
        )->a( n = `upload`            v = client->_event( `UPLOAD` ) ).

    IF mv_error IS NOT INITIAL.
      content->tag( `MessageStrip`
          )->a( n = `text`  t = mv_error
          )->a( n = `type`  v = `Error`
          )->a( n = `class` v = `sapUiSmallMarginTop` ).
    ENDIF.

    IF mv_content IS NOT INITIAL.
      content->tag( `Title`
          )->a( n = `text`  t = ms_result-file_name
          )->a( n = `class` v = `sapUiSmallMarginTop` ).
      IF lines( mt_sheet ) > 1.
        content->tag( `Label`
            )->a( n = `text` v = `Sheet` ).
        content->ele( `Select`
            )->a( n = `selectedKey` v = client->_bind( mv_sheet )
            )->a( n = `items`       v = client->_bind( mt_sheet )
            )->a( n = `change`      v = client->_event( `SHEET` )
            )->tag( n = `Item` ns = `core`
                )->a( n = `key`  v = `{KEY}`
                )->a( n = `text` v = `{TEXT}` ).
      ENDIF.
      IF mt_map IS NOT INITIAL.
        view_mapping( content ).
      ENDIF.
      IF mv_summary IS NOT INITIAL.
        view_preview( content ).
      ENDIF.
    ENDIF.

    popup->ele( `buttons`
        )->tag( `Button`
            )->a( n = `text`  t = button_text_cancel
            )->a( n = `press` v = client->_event( `BUTTON_CANCEL` )
        )->tag( `Button`
            )->a( n = `text`    t = button_text_confirm
            )->a( n = `press`   v = client->_event( `BUTTON_CONFIRM` )
            )->a( n = `enabled` b = mv_import_enabled
            )->a( n = `type`    v = `Emphasized` ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD view_mapping.

    DATA lo_table TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA columns  TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA cells    TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA ls_map   TYPE ty_s_map.
    DATA lv_open  TYPE abap_bool.
    DATA lv_count TYPE i.

    " open while a field has no column - that is what the user has to see
    LOOP AT mt_map INTO ls_map.
      IF ls_map-column IS INITIAL OR ls_map-column = `0`.
        lv_open = abap_true.
      ELSE.
        lv_count = lv_count + 1.
      ENDIF.
    ENDLOOP.

    lo_table = content->ele( `Panel`
        )->a( n = `headerText` t = |Columns of the file - { lv_count } of { lines( mt_map ) } fields have one|
        )->a( n = `expandable` v = `true`
        )->a( n = `expanded`   b = lv_open
        )->a( n = `class`      v = `sapUiSmallMarginTop`
        )->ele( `Table`
            )->a( n = `items` v = client->_bind( mt_map ) ).

    columns = lo_table->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Field` ).
    columns->ele( `Column`
        )->a( n = `width` v = `8rem` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Column of the file` ).

    cells = lo_table->ele( `items`
        )->ele( `ColumnListItem`
            )->a( n = `vAlign` v = `Middle`
            )->ele( `cells` ).
    cells->tag( `ObjectIdentifier`
        )->a( n = `title` v = `{LABEL}`
        )->a( n = `text`  v = `{NAME}` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{INFO}` ).
    cells->ele( `Select`
        )->a( n = `selectedKey` v = `{COLUMN}`
        )->a( n = `items`       v = client->_bind( mt_column )
        )->a( n = `width`       v = `100%`
        )->a( n = `change`      v = client->_event( `MAP` )
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `{KEY}`
            )->a( n = `text` v = `{TEXT}` ).

  ENDMETHOD.

  METHOD view_preview.

    DATA lo_table TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA columns  TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA cells    TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA lv_label TYPE string.
    DATA lv_index TYPE i.
    FIELD-SYMBOLS <preview> TYPE STANDARD TABLE.

    content->tag( `MessageStrip`
        )->a( n = `text`     t = mv_summary
        )->a( n = `type`     v = mv_summary_type
        )->a( n = `showIcon` v = `true`
        )->a( n = `class`    v = `sapUiSmallMarginTop` ).

    IF mr_preview IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN mr_preview->* TO <preview>.
    IF <preview> IS INITIAL.
      RETURN.
    ENDIF.

    lo_table = content->ele( `Table`
        )->a( n = `items`            v = client->_bind( <preview> )
        )->a( n = `growing`          v = `true`
        )->a( n = `growingThreshold` v = `50`
        )->a( n = `class`            v = `sapUiSmallMarginTop` ).

    columns = lo_table->ele( `columns` ).
    columns->ele( `Column`
        )->a( n = `width` v = `4rem`
        )->tag( `Text`
            )->a( n = `text` v = `Row` ).
    columns->ele( `Column`
        )->a( n = `width` v = `7rem`
        )->tag( `Text`
            )->a( n = `text` v = `Status` ).
    LOOP AT mt_preview_label INTO lv_label.
      columns->ele( `Column`
          )->tag( `Text`
              )->a( n = `text` t = lv_label ).
    ENDLOOP.
    columns->ele( `Column`
        )->a( n = `width` v = `30%`
        )->tag( `Text`
            )->a( n = `text` v = `Messages` ).

    cells = lo_table->ele( `items`
        )->ele( `ColumnListItem`
            )->a( n = `vAlign` v = `Top`
            )->ele( `cells` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{ZROW}` ).
    cells->tag( `ObjectStatus`
        )->a( n = `icon`  v = `{ZICON}`
        )->a( n = `state` v = `{ZSTATE}`
        )->a( n = `text`  v = `{ZSTATUS}` ).
    LOOP AT mt_preview_label INTO lv_label.
      lv_index = sy-tabix.
      cells->tag( `Text`
          )->a( n = `text` v = |\{C{ lv_index }\}| ).
    ENDLOOP.
    cells->tag( `Text`
        )->a( n = `text` v = `{ZTEXT}` ).

  ENDMETHOD.

ENDCLASS.
