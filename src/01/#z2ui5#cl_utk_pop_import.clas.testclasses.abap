CLASS ltcl_check DEFINITION FINAL.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_utk_pop_import.

ENDCLASS.


CLASS ltcl_check IMPLEMENTATION.

  METHOD /z2ui5/if_utk_pop_import~check_row.

    DATA ls_message TYPE /z2ui5/if_utk_pop_import=>ty_s_message.
    FIELD-SYMBOLS <name> TYPE any.

    ASSIGN COMPONENT `NAME` OF STRUCTURE row TO <name>.
    IF <name> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    CASE <name>.
      WHEN `Blocked`.
        " no type: an error
        ls_message-field = `name`.
        ls_message-text  = |Row { row_no } is blocked|.
        INSERT ls_message INTO TABLE result.
      WHEN `Odd`.
        ls_message-type = `w`.
        ls_message-text = `An odd name`.
        INSERT ls_message INTO TABLE result.
      WHEN `Dump`.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val = `The check failed`.
    ENDCASE.

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_pure DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_s_row,
        id     TYPE i,
        name   TYPE string,
        datum  TYPE d,
        zeit   TYPE t,
        amount TYPE p LENGTH 10 DECIMALS 2,
        code   TYPE c LENGTH 3,
        numc   TYPE n LENGTH 5,
        flag   TYPE abap_bool,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

  PRIVATE SECTION.

    METHODS fields
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_pop_import=>ty_t_field.

    METHODS csv
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.

    "! the text of the error cell_to_field( ) raised in try_cell( ) - empty
    "! when it took the value
    DATA mv_refused TYPE string.

    METHODS try_cell
      IMPORTING
        val   TYPE string
        kind  TYPE string OPTIONAL
      CHANGING
        field TYPE any.

    METHODS format_by_name       FOR TESTING RAISING cx_static_check.
    METHODS separator            FOR TESTING RAISING cx_static_check.
    METHODS read_csv             FOR TESTING RAISING cx_static_check.
    METHODS read_csv_comma       FOR TESTING RAISING cx_static_check.
    METHODS read_csv_header      FOR TESTING RAISING cx_static_check.
    METHODS read_xlsx            FOR TESTING RAISING cx_static_check.
    METHODS read_xlsx_sheets     FOR TESTING RAISING cx_static_check.
    METHODS read_no_workbook     FOR TESTING RAISING cx_static_check.
    METHODS read_unknown_format  FOR TESTING RAISING cx_static_check.
    METHODS fields_all           FOR TESTING RAISING cx_static_check.
    METHODS fields_given         FOR TESTING RAISING cx_static_check.
    METHODS fields_unknown       FOR TESTING RAISING cx_static_check.
    METHODS map_by_name          FOR TESTING RAISING cx_static_check.
    METHODS map_by_label         FOR TESTING RAISING cx_static_check.
    METHODS map_name_before_label FOR TESTING RAISING cx_static_check.
    METHODS map_mandatory        FOR TESTING RAISING cx_static_check.
    METHODS map_nothing          FOR TESTING RAISING cx_static_check.
    METHODS cell_date            FOR TESTING RAISING cx_static_check.
    METHODS cell_date_refused    FOR TESTING RAISING cx_static_check.
    METHODS cell_time            FOR TESTING RAISING cx_static_check.
    METHODS cell_number          FOR TESTING RAISING cx_static_check.
    METHODS cell_number_refused  FOR TESTING RAISING cx_static_check.
    METHODS cell_integer         FOR TESTING RAISING cx_static_check.
    METHODS cell_char            FOR TESTING RAISING cx_static_check.
    METHODS cell_numc            FOR TESTING RAISING cx_static_check.
    METHODS cell_flag            FOR TESTING RAISING cx_static_check.
    METHODS cell_hex             FOR TESTING RAISING cx_static_check.
    METHODS cell_empty_clears    FOR TESTING RAISING cx_static_check.
    METHODS cell_xlsx_kinds      FOR TESTING RAISING cx_static_check.
    METHODS rows_good_and_bad    FOR TESTING RAISING cx_static_check.
    METHODS rows_all_rows        FOR TESTING RAISING cx_static_check.
    METHODS rows_mandatory_empty FOR TESTING RAISING cx_static_check.
    METHODS rows_check           FOR TESTING RAISING cx_static_check.
    METHODS rows_xlsx_roundtrip  FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_pure IMPLEMENTATION.

  METHOD fields.

    DATA lt_row TYPE ty_t_row.

    result = /z2ui5/cl_utk_pop_import=>fields_by_tab( lt_row ).

  ENDMETHOD.

  METHOD csv.

    result = /z2ui5/cl_utk_pop_import=>file_read(
                 content = /z2ui5/cl_utk_util_context=>conv_get_xstring_by_string( val )
                 format  = /z2ui5/cl_utk_pop_import=>cs_format-csv ).

  ENDMETHOD.

  METHOD try_cell.

    DATA lx_error TYPE REF TO /z2ui5/cx_utk_util_error.

    CLEAR mv_refused.
    TRY.
        /z2ui5/cl_utk_pop_import=>cell_to_field( EXPORTING val   = val
                                                          kind  = kind
                                                CHANGING  field = field ).
      CATCH /z2ui5/cx_utk_util_error INTO lx_error.
        mv_refused = lx_error->get_text( ).
        IF mv_refused IS INITIAL.
          mv_refused = `refused`.
        ENDIF.
    ENDTRY.

  ENDMETHOD.

  METHOD format_by_name.

    cl_abap_unit_assert=>assert_equals( exp = `XLSX`
                                        act = /z2ui5/cl_utk_pop_import=>file_format( `Orders.XLSX` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `CSV`
                                        act = /z2ui5/cl_utk_pop_import=>file_format( `a.b.csv` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_pop_import=>file_format( `orders.xls` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_pop_import=>file_format( `csv` ) ).

  ENDMETHOD.

  METHOD separator.

    cl_abap_unit_assert=>assert_equals( exp = `;`
                                        act = /z2ui5/cl_utk_pop_import=>csv_separator( |A;B;C\n1,5;2;3| ) ).
    cl_abap_unit_assert=>assert_equals( exp = `,`
                                        act = /z2ui5/cl_utk_pop_import=>csv_separator( |A,B,C\r\n1;2;3| ) ).
    cl_abap_unit_assert=>assert_equals( exp = |\t|
                                        act = /z2ui5/cl_utk_pop_import=>csv_separator( |A\tB\n1\t2| ) ).
    cl_abap_unit_assert=>assert_equals( exp = `;`
                                        act = /z2ui5/cl_utk_pop_import=>csv_separator( `A` ) ).

  ENDMETHOD.

  METHOD read_csv.

    DATA ls_grid   TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA ls_column TYPE /z2ui5/cl_utk_pop_import=>ty_s_column.
    DATA ls_cell   TYPE /z2ui5/cl_utk_util_xlsx=>ty_s_cell.

    ls_grid = csv( |Id;Order date;Name\n1;15.03.2024;"Alpha; one"\n2;;Beta\n| ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( ls_grid-t_column ) ).
    READ TABLE ls_grid-t_column INTO ls_column INDEX 2.
    " the header as the file writes it, not the component name ORDER_DATE
    cl_abap_unit_assert=>assert_equals( exp = `Order date`
                                        act = ls_column-header ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = ls_column-col ).
    " the empty cell is no cell
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( ls_grid-t_cell ) ).
    READ TABLE ls_grid-t_cell INTO ls_cell WITH KEY row = 2
                                                    col = 3.
    cl_abap_unit_assert=>assert_equals( exp = `Alpha; one`
                                        act = ls_cell-value ).
    READ TABLE ls_grid-t_cell WITH KEY row = 3
                                       col = 2 TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( exp = 4 ).

  ENDMETHOD.

  METHOD read_csv_comma.

    DATA ls_grid TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA ls_cell TYPE /z2ui5/cl_utk_util_xlsx=>ty_s_cell.

    ls_grid = csv( |ID,AMOUNT\r\n1,"1,5"\r\n| ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_grid-t_column ) ).
    READ TABLE ls_grid-t_cell INTO ls_cell WITH KEY row = 2
                                                    col = 2.
    cl_abap_unit_assert=>assert_equals( exp = `1,5`
                                        act = ls_cell-value ).

    " no row at all
    ls_grid = csv( `` ).
    cl_abap_unit_assert=>assert_initial( ls_grid ).

  ENDMETHOD.

  METHOD read_csv_header.

    DATA ls_grid   TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA ls_column TYPE /z2ui5/cl_utk_pop_import=>ty_s_column.
    DATA ls_cell   TYPE /z2ui5/cl_utk_util_xlsx=>ty_s_cell.
    DATA lt_map    TYPE /z2ui5/cl_utk_pop_import=>ty_t_map.
    DATA ls_map    TYPE /z2ui5/cl_utk_pop_import=>ty_s_map.
    DATA lv_bom    TYPE xstring.
    DATA lv_file   TYPE xstring.

    " a quoted header with the separator and a doubled quote in it, a header
    " twice, a column without one, blanks around a header, a row of
    " separators only above the header and a longer row under it
    ls_grid = csv( |;;;;\r\n"Name; ""first""";2nd value;; Amount ;2nd value\r\nA;b;c;1;e;f\r\n\r\n| ).

    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( ls_grid-t_column ) ).
    READ TABLE ls_grid-t_column INTO ls_column INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `Name; "first"`
                                        act = ls_column-header ).
    READ TABLE ls_grid-t_column INTO ls_column INDEX 2.
    cl_abap_unit_assert=>assert_equals( exp = `2nd value`
                                        act = ls_column-header ).
    " the column without a header is none - the next one keeps its number
    READ TABLE ls_grid-t_column INTO ls_column INDEX 3.
    cl_abap_unit_assert=>assert_equals( exp = `Amount`
                                        act = ls_column-header ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = ls_column-col ).
    READ TABLE ls_grid-t_column INTO ls_column INDEX 4.
    cl_abap_unit_assert=>assert_equals( exp = `2nd value`
                                        act = ls_column-header ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = ls_column-col ).

    " the rows are counted as the file has them without its empty lines
    READ TABLE ls_grid-t_cell INTO ls_cell WITH KEY row = 3
                                                    col = 4.
    cl_abap_unit_assert=>assert_equals( exp = `1`
                                        act = ls_cell-value ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_util_xlsx=>cs_kind-text
                                        act = ls_cell-kind ).

    " and the mapping finds the field by the text
    lt_map = /z2ui5/cl_utk_pop_import=>map_columns( t_column = ls_grid-t_column
                                                   t_field  = fields( ) ).
    READ TABLE lt_map INTO ls_map WITH KEY name = `AMOUNT`.
    cl_abap_unit_assert=>assert_equals( exp = `4`
                                        act = ls_map-column ).

    " a byte order mark in front of the first header is not part of it
    lv_bom = `EFBBBF`.
    lv_file = /z2ui5/cl_utk_util_context=>conv_get_xstring_by_string( |Order date;Name\n1;2\n| ).
    CONCATENATE lv_bom lv_file INTO lv_file IN BYTE MODE.
    ls_grid = /z2ui5/cl_utk_pop_import=>file_read( content = lv_file
                                                  format  = /z2ui5/cl_utk_pop_import=>cs_format-csv ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_grid-t_column ) ).
    READ TABLE ls_grid-t_column INTO ls_column INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `Order date`
                                        act = ls_column-header ).

  ENDMETHOD.

  METHOD read_xlsx.

    DATA lt_row    TYPE ty_t_row.
    DATA ls_row    TYPE ty_s_row.
    DATA lv_file   TYPE xstring.
    DATA ls_grid   TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA ls_column TYPE /z2ui5/cl_utk_pop_import=>ty_s_column.
    DATA ls_cell   TYPE /z2ui5/cl_utk_util_xlsx=>ty_s_cell.

    ls_row-id    = 7.
    ls_row-name  = `Alpha`.
    ls_row-datum = '20240229'.
    INSERT ls_row INTO TABLE lt_row.
    lv_file = /z2ui5/cl_utk_util_xlsx=>xlsx_by_itab( lt_row ).

    ls_grid = /z2ui5/cl_utk_pop_import=>file_read( content = lv_file
                                                  format  = `xlsx` ).
    cl_abap_unit_assert=>assert_equals( exp = 8
                                        act = lines( ls_grid-t_column ) ).
    READ TABLE ls_grid-t_column INTO ls_column INDEX 3.
    cl_abap_unit_assert=>assert_equals( exp = `DATUM`
                                        act = ls_column-header ).
    " the header row is no data
    READ TABLE ls_grid-t_cell WITH KEY row = 1 TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( exp = 4 ).
    READ TABLE ls_grid-t_cell INTO ls_cell WITH KEY row = 2
                                                    col = 3.
    cl_abap_unit_assert=>assert_equals( exp = `2024-02-29`
                                        act = ls_cell-value ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_util_xlsx=>cs_kind-date
                                        act = ls_cell-kind ).

  ENDMETHOD.

  METHOD read_xlsx_sheets.

    DATA lt_row   TYPE ty_t_row.
    DATA ls_row   TYPE ty_s_row.
    DATA lo_xlsx  TYPE REF TO /z2ui5/cl_utk_util_xlsx.
    DATA lv_file  TYPE xstring.
    DATA lt_sheet TYPE string_table.
    DATA lv_sheet TYPE string.
    DATA ls_grid  TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA ls_cell  TYPE /z2ui5/cl_utk_util_xlsx=>ty_s_cell.

    lo_xlsx = /z2ui5/cl_utk_util_xlsx=>factory( ).
    ls_row-id = 1.
    INSERT ls_row INTO TABLE lt_row.
    lo_xlsx->add_sheet( val  = lt_row
                        name = `First` ).
    CLEAR lt_row.
    ls_row-id = 2.
    INSERT ls_row INTO TABLE lt_row.
    lo_xlsx->add_sheet( val  = lt_row
                        name = `Second` ).
    lv_file = lo_xlsx->get_xlsx( ).

    lt_sheet = /z2ui5/cl_utk_pop_import=>file_sheets( lv_file ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_sheet ) ).
    READ TABLE lt_sheet INTO lv_sheet INDEX 2.
    cl_abap_unit_assert=>assert_equals( exp = `Second`
                                        act = lv_sheet ).

    ls_grid = /z2ui5/cl_utk_pop_import=>file_read( content = lv_file
                                                  format  = `XLSX`
                                                  sheet   = `Second` ).
    READ TABLE ls_grid-t_cell INTO ls_cell WITH KEY row = 2
                                                    col = 1.
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = ls_cell-value ).

  ENDMETHOD.

  METHOD read_no_workbook.

    DATA lv_file TYPE xstring.

    lv_file = /z2ui5/cl_utk_util_context=>conv_get_xstring_by_string( `no workbook` ).
    TRY.
        /z2ui5/cl_utk_pop_import=>file_read( content = lv_file
                                            format  = `XLSX` ).
        cl_abap_unit_assert=>fail( `a text is no workbook` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD read_unknown_format.

    DATA lv_file TYPE xstring.

    TRY.
        /z2ui5/cl_utk_pop_import=>file_read( content = lv_file
                                            format  = `JSON` ).
        cl_abap_unit_assert=>fail( `JSON is no format of the import` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD fields_all.

    DATA lt_field TYPE /z2ui5/cl_utk_pop_import=>ty_t_field.
    DATA ls_field TYPE /z2ui5/cl_utk_pop_import=>ty_s_field.

    lt_field = fields( ).
    cl_abap_unit_assert=>assert_equals( exp = 8
                                        act = lines( lt_field ) ).
    READ TABLE lt_field INTO ls_field INDEX 3.
    cl_abap_unit_assert=>assert_equals( exp = `DATUM`
                                        act = ls_field-name ).
    " no data element: the name is the label
    cl_abap_unit_assert=>assert_equals( exp = `DATUM`
                                        act = ls_field-label ).

  ENDMETHOD.

  METHOD fields_given.

    DATA lt_row   TYPE ty_t_row.
    DATA lt_given TYPE /z2ui5/cl_utk_pop_import=>ty_t_field.
    DATA ls_given TYPE /z2ui5/cl_utk_pop_import=>ty_s_field.
    DATA lt_field TYPE /z2ui5/cl_utk_pop_import=>ty_t_field.
    DATA ls_field TYPE /z2ui5/cl_utk_pop_import=>ty_s_field.

    ls_given-name      = `amount`.
    ls_given-label     = `Net amount`.
    ls_given-mandatory = abap_true.
    INSERT ls_given INTO TABLE lt_given.
    CLEAR ls_given.
    ls_given-name = `ID`.
    INSERT ls_given INTO TABLE lt_given.

    lt_field = /z2ui5/cl_utk_pop_import=>fields_by_tab( tab    = lt_row
                                                       fields = lt_given ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_field ) ).
    READ TABLE lt_field INTO ls_field INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `AMOUNT`
                                        act = ls_field-name ).
    cl_abap_unit_assert=>assert_equals( exp = `Net amount`
                                        act = ls_field-label ).
    cl_abap_unit_assert=>assert_true( ls_field-mandatory ).

  ENDMETHOD.

  METHOD fields_unknown.

    DATA lt_row    TYPE ty_t_row.
    DATA lt_given  TYPE /z2ui5/cl_utk_pop_import=>ty_t_field.
    DATA ls_given  TYPE /z2ui5/cl_utk_pop_import=>ty_s_field.
    DATA lt_string TYPE string_table.

    ls_given-name = `NO_FIELD`.
    INSERT ls_given INTO TABLE lt_given.
    TRY.
        /z2ui5/cl_utk_pop_import=>fields_by_tab( tab    = lt_row
                                                fields = lt_given ).
        cl_abap_unit_assert=>fail( `NO_FIELD is no component` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
    ENDTRY.

    " a table of strings has no fields
    TRY.
        /z2ui5/cl_utk_pop_import=>fields_by_tab( lt_string ).
        cl_abap_unit_assert=>fail( `a table of strings has no fields` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD map_by_name.

    DATA ls_grid TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA lt_map  TYPE /z2ui5/cl_utk_pop_import=>ty_t_map.
    DATA ls_map  TYPE /z2ui5/cl_utk_pop_import=>ty_s_map.

    ls_grid = csv( |Name;Other;id;AMOUNT\nA;x;1;2\n| ).
    lt_map = /z2ui5/cl_utk_pop_import=>map_columns( t_column = ls_grid-t_column
                                                   t_field  = fields( ) ).

    cl_abap_unit_assert=>assert_equals( exp = 8
                                        act = lines( lt_map ) ).
    READ TABLE lt_map INTO ls_map WITH KEY name = `ID`.
    cl_abap_unit_assert=>assert_equals( exp = `3`
                                        act = ls_map-column ).
    READ TABLE lt_map INTO ls_map WITH KEY name = `NAME`.
    cl_abap_unit_assert=>assert_equals( exp = `1`
                                        act = ls_map-column ).
    READ TABLE lt_map INTO ls_map WITH KEY name = `DATUM`.
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = ls_map-column ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_pop_import=>map_check( lt_map ) ).

  ENDMETHOD.

  METHOD map_by_label.

    DATA lt_row   TYPE ty_t_row.
    DATA lt_given TYPE /z2ui5/cl_utk_pop_import=>ty_t_field.
    DATA ls_given TYPE /z2ui5/cl_utk_pop_import=>ty_s_field.
    DATA ls_grid  TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA lt_map   TYPE /z2ui5/cl_utk_pop_import=>ty_t_map.
    DATA ls_map   TYPE /z2ui5/cl_utk_pop_import=>ty_s_map.

    ls_given-name  = `DATUM`.
    ls_given-label = `Order date`.
    INSERT ls_given INTO TABLE lt_given.
    CLEAR ls_given.
    ls_given-name  = `AMOUNT`.
    ls_given-label = `Net amount`.
    INSERT `Betrag (netto)` INTO TABLE ls_given-aliases.
    INSERT ls_given INTO TABLE lt_given.

    " the header texts of a CSV file are compared as those of a workbook
    ls_grid = csv( |betrag netto;ORDER-DATE\n1;2\n| ).
    lt_map = /z2ui5/cl_utk_pop_import=>map_columns(
                 t_column = ls_grid-t_column
                 t_field  = /z2ui5/cl_utk_pop_import=>fields_by_tab( tab    = lt_row
                                                                    fields = lt_given ) ).
    READ TABLE lt_map INTO ls_map WITH KEY name = `DATUM`.
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = ls_map-column ).
    cl_abap_unit_assert=>assert_equals( exp = `Order date`
                                        act = ls_map-label ).
    READ TABLE lt_map INTO ls_map WITH KEY name = `AMOUNT`.
    cl_abap_unit_assert=>assert_equals( exp = `1`
                                        act = ls_map-column ).

  ENDMETHOD.

  METHOD map_name_before_label.

    DATA lt_row    TYPE ty_t_row.
    DATA lt_given  TYPE /z2ui5/cl_utk_pop_import=>ty_t_field.
    DATA ls_given  TYPE /z2ui5/cl_utk_pop_import=>ty_s_field.
    DATA lt_column TYPE /z2ui5/cl_utk_pop_import=>ty_t_column.
    DATA ls_column TYPE /z2ui5/cl_utk_pop_import=>ty_s_column.
    DATA lt_map    TYPE /z2ui5/cl_utk_pop_import=>ty_t_map.
    DATA ls_map    TYPE /z2ui5/cl_utk_pop_import=>ty_s_map.

    " the label of ID is the name of another field
    ls_given-name  = `ID`.
    ls_given-label = `Name`.
    INSERT ls_given INTO TABLE lt_given.
    CLEAR ls_given.
    ls_given-name = `NAME`.
    INSERT ls_given INTO TABLE lt_given.

    ls_column-col    = 2.
    ls_column-header = `Name`.
    INSERT ls_column INTO TABLE lt_column.
    ls_column-col    = 5.
    ls_column-header = `Name`.
    INSERT ls_column INTO TABLE lt_column.

    lt_map = /z2ui5/cl_utk_pop_import=>map_columns(
                 t_column = lt_column
                 t_field  = /z2ui5/cl_utk_pop_import=>fields_by_tab( tab    = lt_row
                                                                    fields = lt_given ) ).
    " the field of that name has the first column, the label the next one
    READ TABLE lt_map INTO ls_map WITH KEY name = `NAME`.
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = ls_map-column ).
    READ TABLE lt_map INTO ls_map WITH KEY name = `ID`.
    cl_abap_unit_assert=>assert_equals( exp = `5`
                                        act = ls_map-column ).

  ENDMETHOD.

  METHOD map_mandatory.

    DATA lt_row     TYPE ty_t_row.
    DATA lt_given   TYPE /z2ui5/cl_utk_pop_import=>ty_t_field.
    DATA ls_given   TYPE /z2ui5/cl_utk_pop_import=>ty_s_field.
    DATA ls_grid    TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA lt_map     TYPE /z2ui5/cl_utk_pop_import=>ty_t_map.
    DATA lt_message TYPE /z2ui5/cl_utk_pop_import=>ty_t_message.
    DATA ls_message TYPE /z2ui5/cl_utk_pop_import=>ty_s_message.

    ls_given-name      = `ID`.
    ls_given-mandatory = abap_true.
    INSERT ls_given INTO TABLE lt_given.
    CLEAR ls_given.
    ls_given-name = `NAME`.
    INSERT ls_given INTO TABLE lt_given.

    ls_grid = csv( |NAME;X\nA;1\n| ).
    lt_map = /z2ui5/cl_utk_pop_import=>map_columns(
                 t_column = ls_grid-t_column
                 t_field  = /z2ui5/cl_utk_pop_import=>fields_by_tab( tab    = lt_row
                                                                    fields = lt_given ) ).
    lt_message = /z2ui5/cl_utk_pop_import=>map_check( lt_map ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_message ) ).
    READ TABLE lt_message INTO ls_message INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `ID`
                                        act = ls_message-field ).
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = ls_message-type ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = ls_message-row ).

  ENDMETHOD.

  METHOD map_nothing.

    DATA ls_grid    TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA lt_map     TYPE /z2ui5/cl_utk_pop_import=>ty_t_map.
    DATA lt_message TYPE /z2ui5/cl_utk_pop_import=>ty_t_message.

    ls_grid = csv( |FOO;BAR\n1;2\n| ).
    lt_map = /z2ui5/cl_utk_pop_import=>map_columns( t_column = ls_grid-t_column
                                                   t_field  = fields( ) ).
    lt_message = /z2ui5/cl_utk_pop_import=>map_check( lt_map ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_message ) ).

  ENDMETHOD.

  METHOD cell_date.

    DATA lv_date TYPE d.
    DATA lv_exp  TYPE d VALUE '20240315'.

    try_cell( EXPORTING val   = `20240315`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_initial( mv_refused ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_date ).
    CLEAR lv_date.
    try_cell( EXPORTING val   = `2024-03-15`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_date ).
    CLEAR lv_date.
    try_cell( EXPORTING val   = `15.03.2024`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_date ).
    CLEAR lv_date.
    try_cell( EXPORTING val   = ` 15/3/2024 `
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_date ).
    CLEAR lv_date.
    try_cell( EXPORTING val   = `2024-03-15T10:30:00`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_date ).
    CLEAR lv_date.
    try_cell( EXPORTING val   = `15.03.2024 10:30`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_date ).

    " month in front where the caller says so
    CLEAR lv_date.
    /z2ui5/cl_utk_pop_import=>cell_to_field( EXPORTING val        = `3/15/2024`
                                                      date_order = `mdy`
                                            CHANGING  field      = lv_date ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_date ).

    " the leap day
    lv_exp = '20240229'.
    try_cell( EXPORTING val   = `29.02.2024`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_date ).

  ENDMETHOD.

  METHOD cell_date_refused.

    DATA lv_date TYPE d.

    try_cell( EXPORTING val   = `31.02.2024`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `29.02.2023`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `2024-13-01`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `tomorrow`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `15.03.24`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `2024031`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `15.03.2024x`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    " month in front is not assumed
    try_cell( EXPORTING val   = `3/15/2024`
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    cl_abap_unit_assert=>assert_initial( lv_date ).

  ENDMETHOD.

  METHOD cell_time.

    DATA lv_time TYPE t.
    DATA lv_exp  TYPE t VALUE '103000'.

    try_cell( EXPORTING val   = `10:30:00`
              CHANGING  field = lv_time ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_time ).
    CLEAR lv_time.
    try_cell( EXPORTING val   = `103000`
              CHANGING  field = lv_time ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_time ).
    CLEAR lv_time.
    try_cell( EXPORTING val   = `10:30`
              CHANGING  field = lv_time ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_time ).
    CLEAR lv_time.
    try_cell( EXPORTING val   = `2024-03-15T10:30:00`
                        kind  = /z2ui5/cl_utk_util_xlsx=>cs_kind-timestamp
              CHANGING  field = lv_time ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_time ).
    lv_exp = '213000'.
    try_cell( EXPORTING val   = `9:30 PM`
              CHANGING  field = lv_time ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_time ).

    " midnight is a time
    lv_time = '111111'.
    try_cell( EXPORTING val   = `00:00:00`
              CHANGING  field = lv_time ).
    cl_abap_unit_assert=>assert_initial( mv_refused ).
    cl_abap_unit_assert=>assert_initial( lv_time ).

    try_cell( EXPORTING val   = `25:00:00`
              CHANGING  field = lv_time ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `noon`
              CHANGING  field = lv_time ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `1030`
              CHANGING  field = lv_time ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).

  ENDMETHOD.

  METHOD cell_number.

    DATA lv_amount TYPE p LENGTH 10 DECIMALS 2.
    DATA lv_exp    TYPE p LENGTH 10 DECIMALS 2.
    DATA lv_float  TYPE decfloat34.
    DATA temp1 TYPE decfloat34.

    lv_exp = '1234.56'.
    try_cell( EXPORTING val   = `1234.56`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_amount ).
    CLEAR lv_amount.
    try_cell( EXPORTING val   = `1234,56`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_amount ).
    CLEAR lv_amount.
    try_cell( EXPORTING val   = `1.234,56`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_amount ).
    CLEAR lv_amount.
    try_cell( EXPORTING val   = `1,234.56`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_amount ).
    CLEAR lv_amount.
    try_cell( EXPORTING val   = `1 234,56`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_amount ).
    CLEAR lv_amount.
    try_cell( EXPORTING val   = `+1'234.56`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_amount ).

    lv_exp = '-12.5'.
    try_cell( EXPORTING val   = `-12,5`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_amount ).
    CLEAR lv_amount.
    try_cell( EXPORTING val   = `12.5-`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_amount ).

    " zero is a number, not a refusal
    lv_amount = 1.
    try_cell( EXPORTING val   = `0`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_initial( mv_refused ).
    cl_abap_unit_assert=>assert_initial( lv_amount ).

    try_cell( EXPORTING val   = `0,125`
              CHANGING  field = lv_float ).
    temp1 = '0.125'.
    cl_abap_unit_assert=>assert_equals( exp = temp1
                                        act = lv_float ).

  ENDMETHOD.

  METHOD cell_number_refused.

    DATA lv_amount TYPE p LENGTH 3 DECIMALS 2.

    try_cell( EXPORTING val   = `abc`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `12a`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `1-2`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `--1`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `1,2.3.4`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `-`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `1E3`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    " more decimals than the field has - not rounded
    try_cell( EXPORTING val   = `1,234`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    " too large
    try_cell( EXPORTING val   = `123456`
              CHANGING  field = lv_amount ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    cl_abap_unit_assert=>assert_initial( lv_amount ).

  ENDMETHOD.

  METHOD cell_integer.

    DATA lv_int TYPE i.

    try_cell( EXPORTING val   = `1.000.000`
              CHANGING  field = lv_int ).
    cl_abap_unit_assert=>assert_equals( exp = 1000000
                                        act = lv_int ).
    CLEAR lv_int.
    try_cell( EXPORTING val   = `-42`
              CHANGING  field = lv_int ).
    cl_abap_unit_assert=>assert_equals( exp = -42
                                        act = lv_int ).
    try_cell( EXPORTING val   = `7,0`
              CHANGING  field = lv_int ).
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = lv_int ).

    try_cell( EXPORTING val   = `1,5`
              CHANGING  field = lv_int ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `99999999999999`
              CHANGING  field = lv_int ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `seven`
              CHANGING  field = lv_int ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).

  ENDMETHOD.

  METHOD cell_char.

    DATA lv_code   TYPE c LENGTH 3.
    DATA lv_string TYPE string.

    try_cell( EXPORTING val   = ` AB `
              CHANGING  field = lv_code ).
    cl_abap_unit_assert=>assert_equals( exp = `AB`
                                        act = lv_code ).
    try_cell( EXPORTING val   = `ABC`
              CHANGING  field = lv_code ).
    cl_abap_unit_assert=>assert_equals( exp = `ABC`
                                        act = lv_code ).
    " not cut
    try_cell( EXPORTING val   = `ABCD`
              CHANGING  field = lv_code ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    cl_abap_unit_assert=>assert_initial( lv_code ).

    try_cell( EXPORTING val   = `a text of any length; with "quotes"`
              CHANGING  field = lv_string ).
    cl_abap_unit_assert=>assert_equals( exp = `a text of any length; with "quotes"`
                                        act = lv_string ).

  ENDMETHOD.

  METHOD cell_numc.

    DATA lv_numc TYPE n LENGTH 5.

    try_cell( EXPORTING val   = `42`
              CHANGING  field = lv_numc ).
    cl_abap_unit_assert=>assert_equals( exp = `00042`
                                        act = lv_numc ).
    try_cell( EXPORTING val   = `0000042`
              CHANGING  field = lv_numc ).
    cl_abap_unit_assert=>assert_equals( exp = `00042`
                                        act = lv_numc ).
    try_cell( EXPORTING val   = `123456`
              CHANGING  field = lv_numc ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `4-2`
              CHANGING  field = lv_numc ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `1.5`
              CHANGING  field = lv_numc ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).

  ENDMETHOD.

  METHOD cell_flag.

    DATA lv_flag TYPE abap_bool.

    try_cell( EXPORTING val   = `x`
              CHANGING  field = lv_flag ).
    cl_abap_unit_assert=>assert_true( lv_flag ).
    try_cell( EXPORTING val   = `No`
              CHANGING  field = lv_flag ).
    cl_abap_unit_assert=>assert_false( lv_flag ).
    try_cell( EXPORTING val   = `TRUE`
              CHANGING  field = lv_flag ).
    cl_abap_unit_assert=>assert_true( lv_flag ).
    try_cell( EXPORTING val   = `0`
              CHANGING  field = lv_flag ).
    cl_abap_unit_assert=>assert_false( lv_flag ).
    try_cell( EXPORTING val   = `maybe`
              CHANGING  field = lv_flag ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).

  ENDMETHOD.

  METHOD cell_hex.

    DATA lv_hex  TYPE x LENGTH 2.
    DATA lv_exp  TYPE x LENGTH 2 VALUE 'AB01'.
    DATA lv_xstr TYPE xstring.

    try_cell( EXPORTING val   = `ab01`
              CHANGING  field = lv_hex ).
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lv_hex ).
    try_cell( EXPORTING val   = `AB01FF`
              CHANGING  field = lv_hex ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `XY`
              CHANGING  field = lv_hex ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `ABC`
              CHANGING  field = lv_hex ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `AB01FF`
              CHANGING  field = lv_xstr ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = xstrlen( lv_xstr ) ).

  ENDMETHOD.

  METHOD cell_empty_clears.

    DATA lv_int  TYPE i VALUE 5.
    DATA lv_date TYPE d VALUE '20240101'.

    try_cell( EXPORTING val   = `  `
              CHANGING  field = lv_int ).
    cl_abap_unit_assert=>assert_initial( mv_refused ).
    cl_abap_unit_assert=>assert_initial( lv_int ).
    try_cell( EXPORTING val   = ``
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_initial( lv_date ).

  ENDMETHOD.

  METHOD cell_xlsx_kinds.

    DATA lv_int    TYPE i.
    DATA lv_amount TYPE p LENGTH 10 DECIMALS 2.
    DATA lv_date   TYPE d.
    DATA lv_flag   TYPE abap_bool.
    DATA lv_string TYPE string.
    DATA temp2 TYPE decfloat34.
    DATA temp3 TYPE d.

    " an error of a formula is no value
    try_cell( EXPORTING val   = `#DIV/0!`
                        kind  = /z2ui5/cl_utk_util_xlsx=>cs_kind-error
              CHANGING  field = lv_string ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    " a number cell has a point, whatever the text of a CSV would mean
    try_cell( EXPORTING val   = `1.5`
                        kind  = /z2ui5/cl_utk_util_xlsx=>cs_kind-number
              CHANGING  field = lv_amount ).
    temp2 = '1.5'.
    cl_abap_unit_assert=>assert_equals( exp = temp2
                                        act = lv_amount ).
    try_cell( EXPORTING val   = `-12`
                        kind  = /z2ui5/cl_utk_util_xlsx=>cs_kind-number
              CHANGING  field = lv_int ).
    cl_abap_unit_assert=>assert_equals( exp = -12
                                        act = lv_int ).
    try_cell( EXPORTING val   = `2024-03-15`
                        kind  = /z2ui5/cl_utk_util_xlsx=>cs_kind-date
              CHANGING  field = lv_date ).
    temp3 = '20240315'.
    cl_abap_unit_assert=>assert_equals( exp = temp3
                                        act = lv_date ).
    " a number shown as a number is a date only as YYYYMMDD
    try_cell( EXPORTING val   = `45366`
                        kind  = /z2ui5/cl_utk_util_xlsx=>cs_kind-number
              CHANGING  field = lv_date ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).
    try_cell( EXPORTING val   = `X`
                        kind  = /z2ui5/cl_utk_util_xlsx=>cs_kind-boolean
              CHANGING  field = lv_flag ).
    cl_abap_unit_assert=>assert_true( lv_flag ).
    " a text in a number
    try_cell( EXPORTING val   = `twelve`
                        kind  = /z2ui5/cl_utk_util_xlsx=>cs_kind-text
              CHANGING  field = lv_int ).
    cl_abap_unit_assert=>assert_not_initial( mv_refused ).

  ENDMETHOD.

  METHOD rows_good_and_bad.

    DATA ls_grid    TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA lt_map     TYPE /z2ui5/cl_utk_pop_import=>ty_t_map.
    DATA lt_row     TYPE ty_t_row.
    DATA ls_row     TYPE ty_s_row.
    DATA lt_message TYPE /z2ui5/cl_utk_pop_import=>ty_t_message.
    DATA ls_message TYPE /z2ui5/cl_utk_pop_import=>ty_s_message.
    DATA lt_status  TYPE /z2ui5/cl_utk_pop_import=>ty_t_status.
    DATA ls_status  TYPE /z2ui5/cl_utk_pop_import=>ty_s_status.
    DATA temp4 TYPE d.
    DATA temp5 TYPE decfloat34.
    DATA temp6 TYPE decfloat34.

    ls_grid = csv( |ID;NAME;DATUM;AMOUNT;IGNORED\n|
                && |1;Alpha;15.03.2024;1.234,50;x\n|
                && |two;Beta;31.02.2024;5;x\n|
                && |;;;;only an unmapped column\n|
                && |3;Gamma;;-7,25;x\n| ).
    lt_map = /z2ui5/cl_utk_pop_import=>map_columns( t_column = ls_grid-t_column
                                                   t_field  = fields( ) ).

    /z2ui5/cl_utk_pop_import=>rows_convert( EXPORTING grid      = ls_grid
                                                     t_map     = lt_map
                                           IMPORTING t_message = lt_message
                                                     t_status  = lt_status
                                           CHANGING  rows      = lt_row ).

    " the row with only an unmapped column is no row
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_status ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_row ) ).
    READ TABLE lt_row INTO ls_row INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = ls_row-id ).
    temp4 = '20240315'.
    cl_abap_unit_assert=>assert_equals( exp = temp4
                                        act = ls_row-datum ).
    temp5 = '1234.5'.
    cl_abap_unit_assert=>assert_equals( exp = temp5
                                        act = ls_row-amount ).
    READ TABLE lt_row INTO ls_row INDEX 2.
    cl_abap_unit_assert=>assert_equals( exp = `Gamma`
                                        act = ls_row-name ).
    cl_abap_unit_assert=>assert_initial( ls_row-datum ).
    temp6 = '-7.25'.
    cl_abap_unit_assert=>assert_equals( exp = temp6
                                        act = ls_row-amount ).

    " the bad row: its row in the file, a message per field
    READ TABLE lt_status INTO ls_status INDEX 2.
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = ls_status-row ).
    cl_abap_unit_assert=>assert_false( ls_status-good ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_message ) ).
    READ TABLE lt_message INTO ls_message WITH KEY field = `DATUM`.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = ls_message-row ).
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = ls_message-type ).
    READ TABLE lt_message WITH KEY field = `ID` TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( ).

  ENDMETHOD.

  METHOD rows_all_rows.

    DATA ls_grid   TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA lt_map    TYPE /z2ui5/cl_utk_pop_import=>ty_t_map.
    DATA lt_row    TYPE ty_t_row.
    DATA ls_row    TYPE ty_s_row.
    DATA lt_status TYPE /z2ui5/cl_utk_pop_import=>ty_t_status.

    ls_grid = csv( |ID;NAME\nx;Alpha\n| ).
    lt_map = /z2ui5/cl_utk_pop_import=>map_columns( t_column = ls_grid-t_column
                                                   t_field  = fields( ) ).
    /z2ui5/cl_utk_pop_import=>rows_convert( EXPORTING grid      = ls_grid
                                                     t_map     = lt_map
                                                     good_only = abap_false
                                           IMPORTING t_status  = lt_status
                                           CHANGING  rows      = lt_row ).
    " the bad row with the fields that fit - and the one that does not empty
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_row ) ).
    READ TABLE lt_row INTO ls_row INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `Alpha`
                                        act = ls_row-name ).
    cl_abap_unit_assert=>assert_initial( ls_row-id ).

  ENDMETHOD.

  METHOD rows_mandatory_empty.

    DATA lt_row     TYPE ty_t_row.
    DATA lt_given   TYPE /z2ui5/cl_utk_pop_import=>ty_t_field.
    DATA ls_given   TYPE /z2ui5/cl_utk_pop_import=>ty_s_field.
    DATA ls_grid    TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA lt_map     TYPE /z2ui5/cl_utk_pop_import=>ty_t_map.
    DATA lt_message TYPE /z2ui5/cl_utk_pop_import=>ty_t_message.
    DATA lt_status  TYPE /z2ui5/cl_utk_pop_import=>ty_t_status.

    ls_given-name      = `ID`.
    ls_given-mandatory = abap_true.
    INSERT ls_given INTO TABLE lt_given.
    CLEAR ls_given.
    ls_given-name = `NAME`.
    INSERT ls_given INTO TABLE lt_given.

    ls_grid = csv( |ID;NAME\n1;Alpha\n;Beta\n| ).
    lt_map = /z2ui5/cl_utk_pop_import=>map_columns(
                 t_column = ls_grid-t_column
                 t_field  = /z2ui5/cl_utk_pop_import=>fields_by_tab( tab    = lt_row
                                                                    fields = lt_given ) ).
    /z2ui5/cl_utk_pop_import=>rows_convert( EXPORTING grid      = ls_grid
                                                     t_map     = lt_map
                                           IMPORTING t_message = lt_message
                                                     t_status  = lt_status
                                           CHANGING  rows      = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_row ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_message ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_status ) ).

  ENDMETHOD.

  METHOD rows_check.

    DATA ls_grid    TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA lt_map     TYPE /z2ui5/cl_utk_pop_import=>ty_t_map.
    DATA lt_row     TYPE ty_t_row.
    DATA lt_message TYPE /z2ui5/cl_utk_pop_import=>ty_t_message.
    DATA ls_message TYPE /z2ui5/cl_utk_pop_import=>ty_s_message.
    DATA lt_status  TYPE /z2ui5/cl_utk_pop_import=>ty_t_status.
    DATA ls_status  TYPE /z2ui5/cl_utk_pop_import=>ty_s_status.
    DATA lo_check   TYPE REF TO ltcl_check.

    CREATE OBJECT lo_check.
    ls_grid = csv( |ID;NAME\n1;Fine\n2;Blocked\n3;Odd\n4;Dump\nx;Blocked\n| ).
    lt_map = /z2ui5/cl_utk_pop_import=>map_columns( t_column = ls_grid-t_column
                                                   t_field  = fields( ) ).
    /z2ui5/cl_utk_pop_import=>rows_convert( EXPORTING grid      = ls_grid
                                                     t_map     = lt_map
                                                     check     = lo_check
                                           IMPORTING t_message = lt_message
                                                     t_status  = lt_status
                                           CHANGING  rows      = lt_row ).

    " Fine and Odd - a warning leaves the row a good one
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_row ) ).
    READ TABLE lt_status INTO ls_status WITH KEY row = 4.
    cl_abap_unit_assert=>assert_true( ls_status-good ).
    cl_abap_unit_assert=>assert_true( ls_status-warning ).

    " the message of the check: the row filled in, no type is an error
    READ TABLE lt_message INTO ls_message WITH KEY row = 3.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = ls_message-type ).
    cl_abap_unit_assert=>assert_equals( exp = `NAME`
                                        act = ls_message-field ).
    cl_abap_unit_assert=>assert_equals( exp = `Row 3 is blocked`
                                        act = ls_message-text ).
    READ TABLE lt_message INTO ls_message WITH KEY row = 4.
    cl_abap_unit_assert=>assert_equals( exp = `W`
                                        act = ls_message-type ).
    " an exception of the check is an error of the row
    READ TABLE lt_message INTO ls_message WITH KEY row = 5.
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = ls_message-type ).
    cl_abap_unit_assert=>assert_not_initial( ls_message-text ).
    " a row whose cells do not fit is not checked - one message, of the cell
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( lt_message ) ).
    READ TABLE lt_message INTO ls_message WITH KEY row = 6.
    cl_abap_unit_assert=>assert_equals( exp = `ID`
                                        act = ls_message-field ).

  ENDMETHOD.

  METHOD rows_xlsx_roundtrip.

    DATA lt_row    TYPE ty_t_row.
    DATA ls_row    TYPE ty_s_row.
    DATA lt_read   TYPE ty_t_row.
    DATA ls_grid   TYPE /z2ui5/cl_utk_pop_import=>ty_s_grid.
    DATA lt_map    TYPE /z2ui5/cl_utk_pop_import=>ty_t_map.
    DATA lt_message TYPE /z2ui5/cl_utk_pop_import=>ty_t_message.

    ls_row-id     = 1.
    ls_row-name   = `Alpha`.
    ls_row-datum  = '20240229'.
    ls_row-zeit   = '235959'.
    ls_row-amount = '12.50'.
    ls_row-code   = `AB`.
    ls_row-numc   = '00042'.
    ls_row-flag   = abap_true.
    INSERT ls_row INTO TABLE lt_row.
    CLEAR ls_row.
    ls_row-id     = 2.
    ls_row-name   = `Beta; "quoted"`.
    ls_row-datum  = '20261128'.
    ls_row-zeit   = '080000'.
    ls_row-amount = '-3.00'.
    INSERT ls_row INTO TABLE lt_row.

    ls_grid = /z2ui5/cl_utk_pop_import=>file_read(
                  content = /z2ui5/cl_utk_util_xlsx=>xlsx_by_itab( lt_row )
                  format  = /z2ui5/cl_utk_pop_import=>cs_format-xlsx ).
    lt_map = /z2ui5/cl_utk_pop_import=>map_columns( t_column = ls_grid-t_column
                                                   t_field  = fields( ) ).
    /z2ui5/cl_utk_pop_import=>rows_convert( EXPORTING grid      = ls_grid
                                                     t_map     = lt_map
                                           IMPORTING t_message = lt_message
                                           CHANGING  rows      = lt_read ).

    cl_abap_unit_assert=>assert_initial( lt_message ).
    cl_abap_unit_assert=>assert_equals( exp = lt_row
                                        act = lt_read ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_roundtrip DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_row,
        id     TYPE i,
        name   TYPE string,
        amount TYPE p LENGTH 10 DECIMALS 2,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    DATA mo_action TYPE REF TO /z2ui5/cl_ui5_action.

    METHODS roundtrip
      IMPORTING
        io_app   TYPE REF TO /z2ui5/if_app
        iv_event TYPE string OPTIONAL.

    METHODS upload
      IMPORTING
        io_pop  TYPE REF TO /z2ui5/cl_utk_pop_import
        iv_name TYPE string
        iv_text TYPE string.

    METHODS popup_xml
      RETURNING
        VALUE(result) TYPE string.

    METHODS popup_destroyed
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS rows_of
      IMPORTING
        io_pop        TYPE REF TO /z2ui5/cl_utk_pop_import
      RETURNING
        VALUE(result) TYPE ty_t_row.

    METHODS init_displays_popup   FOR TESTING RAISING cx_static_check.
    METHODS upload_previews       FOR TESTING RAISING cx_static_check.
    METHODS upload_wrong_file     FOR TESTING RAISING cx_static_check.
    METHODS upload_broken_file    FOR TESTING RAISING cx_static_check.
    METHODS confirm_good_rows     FOR TESTING RAISING cx_static_check.
    METHODS confirm_all_or_nothing FOR TESTING RAISING cx_static_check.
    METHODS confirm_without_file  FOR TESTING RAISING cx_static_check.
    METHODS remap_by_user         FOR TESTING RAISING cx_static_check.
    METHODS remap_foreign_column  FOR TESTING RAISING cx_static_check.
    METHODS mandatory_unmapped    FOR TESTING RAISING cx_static_check.
    METHODS cancel                FOR TESTING RAISING cx_static_check.
    METHODS sheet_change          FOR TESTING RAISING cx_static_check.
    METHODS preview_limit         FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_roundtrip IMPLEMENTATION.

  METHOD roundtrip.

    DATA lo_handler TYPE REF TO /z2ui5/cl_ui5_handler.
    DATA lo_client  TYPE REF TO /z2ui5/cl_ui5_client.

    CREATE OBJECT lo_handler EXPORTING val = ``.
    CREATE OBJECT mo_action EXPORTING val = lo_handler.
    mo_action->mo_app->mo_app = io_app.
    IF iv_event IS NOT INITIAL.
      mo_action->mo_app->mv_check_initialized = abap_true.
      mo_action->ms_actual-event = iv_event.
    ENDIF.
    CREATE OBJECT lo_client EXPORTING action = mo_action.
    io_app->main( lo_client ).

  ENDMETHOD.

  METHOD upload.

    io_pop->mv_path  = |C:\\fakepath\\{ iv_name }|.
    io_pop->mv_value = `data:text/csv;base64,` && /z2ui5/cl_utk_util_context=>conv_encode_x_base64(
                           /z2ui5/cl_utk_util_context=>conv_get_xstring_by_string( iv_text ) ).
    roundtrip( io_app   = io_pop
               iv_event = `UPLOAD` ).

  ENDMETHOD.

  METHOD popup_xml.

    DATA ls_action LIKE LINE OF mo_action->ms_next-t_action_front.

    LOOP AT mo_action->ms_next-t_action_front INTO ls_action
         WHERE slot = /z2ui5/if_client=>cs_view-popup AND method = `display`.
      result = ls_action-xml.
    ENDLOOP.

  ENDMETHOD.

  METHOD popup_destroyed.
    DATA temp1 TYPE xsdboolean.

    READ TABLE mo_action->ms_next-t_action_front
         WITH KEY slot   = /z2ui5/if_client=>cs_view-popup
                  method = `destroy` TRANSPORTING NO FIELDS.
    temp1 = boolc( sy-subrc = 0 ).
    result = temp1.

  ENDMETHOD.

  METHOD rows_of.

    DATA lr_value TYPE REF TO data.
    FIELD-SYMBOLS <value> TYPE ty_t_row.

    lr_value = io_pop->value( ).
    ASSIGN lr_value->* TO <value>.
    result = <value>.

  ENDMETHOD.

  METHOD init_displays_popup.

    DATA lt_row TYPE ty_t_row.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_import.
    DATA lv_xml TYPE string.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.

    lo_pop = /z2ui5/cl_utk_pop_import=>factory( i_tab   = lt_row
                                               i_title = `Import Orders` ).
    roundtrip( lo_pop ).

    lv_xml = popup_xml( ).
    temp2 = boolc( lv_xml CS `Import Orders` ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    temp3 = boolc( lv_xml CS `FileUploader` ).
    cl_abap_unit_assert=>assert_true( temp3 ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_initial( lo_pop->value_string( ) ).
    cl_abap_unit_assert=>assert_initial( rows_of( lo_pop ) ).

  ENDMETHOD.

  METHOD upload_previews.

    DATA lt_row    TYPE ty_t_row.
    DATA lo_pop    TYPE REF TO /z2ui5/cl_utk_pop_import.
    DATA ls_result TYPE /z2ui5/cl_utk_pop_import=>ty_s_result.
    DATA lv_xml    TYPE string.
    FIELD-SYMBOLS <preview> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>    TYPE any.
    FIELD-SYMBOLS <field>   TYPE any.
    DATA temp4 TYPE xsdboolean.
    DATA temp5 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.

    lo_pop = /z2ui5/cl_utk_pop_import=>factory( lt_row ).
    upload( io_pop  = lo_pop
            iv_name = `orders.csv`
            iv_text = |Id;Name;Amount\n1;Alpha;1,5\n2;Beta;many\n3;Gamma;3\n| ).

    ls_result = lo_pop->result( ).
    cl_abap_unit_assert=>assert_equals( exp = `orders.csv`
                                        act = ls_result-file_name ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = ls_result-rows_total ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = ls_result-rows_good ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = ls_result-rows_bad ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lo_pop->messages( ) ) ).
    " nothing is taken before Import
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_initial( rows_of( lo_pop ) ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mv_value ).

    " the preview: the bad row first, with its message
    ASSIGN lo_pop->mr_preview->* TO <preview>.
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( <preview> ) ).
    READ TABLE <preview> ASSIGNING <line> INDEX 1.
    ASSIGN COMPONENT `ZROW` OF STRUCTURE <line> TO <field>.
    cl_abap_unit_assert=>assert_equals( exp = `3`
                                        act = <field> ).
    ASSIGN COMPONENT `ZSTATE` OF STRUCTURE <line> TO <field>.
    cl_abap_unit_assert=>assert_equals( exp = `Error`
                                        act = <field> ).
    ASSIGN COMPONENT `ZTEXT` OF STRUCTURE <line> TO <field>.
    cl_abap_unit_assert=>assert_not_initial( <field> ).
    ASSIGN COMPONENT `C3` OF STRUCTURE <line> TO <field>.
    cl_abap_unit_assert=>assert_equals( exp = `many`
                                        act = <field> ).

    lv_xml = popup_xml( ).
    temp4 = boolc( lv_xml CS `3 rows: 2 good, 1 with errors` ).
    cl_abap_unit_assert=>assert_true( temp4 ).
    temp5 = boolc( lv_xml CS `{ZTEXT}` ).
    cl_abap_unit_assert=>assert_true( temp5 ).
    temp6 = boolc( lv_xml CS `{C3}` ).
    cl_abap_unit_assert=>assert_true( temp6 ).

  ENDMETHOD.

  METHOD upload_wrong_file.

    DATA lt_row TYPE ty_t_row.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_import.
    DATA temp7 TYPE xsdboolean.

    lo_pop = /z2ui5/cl_utk_pop_import=>factory( lt_row ).
    upload( io_pop  = lo_pop
            iv_name = `orders.txt`
            iv_text = `ID;NAME` ).
    temp7 = boolc( popup_xml( ) CS `orders.txt is no .xlsx and no .csv file` ).
    cl_abap_unit_assert=>assert_true( temp7 ).
    cl_abap_unit_assert=>assert_initial( lo_pop->result( )-file_name ).

    roundtrip( io_app   = lo_pop
               iv_event = `BUTTON_CONFIRM` ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

  METHOD upload_broken_file.

    DATA lt_row TYPE ty_t_row.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_import.
    DATA temp8 TYPE xsdboolean.

    " a text with the name of a workbook - an error in the popup, no dump
    lo_pop = /z2ui5/cl_utk_pop_import=>factory( lt_row ).
    upload( io_pop  = lo_pop
            iv_name = `orders.xlsx`
            iv_text = `ID;NAME` ).
    temp8 = boolc( popup_xml( ) CS `MessageStrip` ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    cl_abap_unit_assert=>assert_initial( lo_pop->result( )-file_name ).
    cl_abap_unit_assert=>assert_false( popup_destroyed( ) ).

  ENDMETHOD.

  METHOD confirm_good_rows.

    DATA lt_row  TYPE ty_t_row.
    DATA ls_row  TYPE ty_s_row.
    DATA lo_pop  TYPE REF TO /z2ui5/cl_utk_pop_import.
    DATA lt_read TYPE ty_t_row.

    " the caller's rows are not what comes back
    ls_row-id = 99.
    INSERT ls_row INTO TABLE lt_row.

    lo_pop = /z2ui5/cl_utk_pop_import=>factory( i_tab           = lt_row
                                               i_event_confirm = `IMPORTED` ).
    upload( io_pop  = lo_pop
            iv_name = `orders.csv`
            iv_text = |Id;Name;Amount\n1;Alpha;1,5\n2;Beta;many\n3;Gamma;3\n| ).
    roundtrip( io_app   = lo_pop
               iv_event = `BUTTON_CONFIRM` ).

    cl_abap_unit_assert=>assert_true( lo_pop->check_confirmed( ) ).
    lt_read = rows_of( lo_pop ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_read ) ).
    READ TABLE lt_read INTO ls_row INDEX 2.
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = ls_row-id ).
    cl_abap_unit_assert=>assert_equals( exp = `Gamma`
                                        act = ls_row-name ).
    " the message of the row left out stays
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lo_pop->messages( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `orders.csv`
                                        act = lo_pop->result( )-file_name ).
    cl_abap_unit_assert=>assert_equals( exp = `IMPORTED`
                                        act = mo_action->ms_next-next_event ).
    cl_abap_unit_assert=>assert_true( popup_destroyed( ) ).
    cl_abap_unit_assert=>assert_bound( mo_action->ms_next-o_app_leave ).
    " the preview does not travel with the result
    cl_abap_unit_assert=>assert_not_bound( lo_pop->mr_preview ).

  ENDMETHOD.

  METHOD confirm_all_or_nothing.

    DATA lt_row TYPE ty_t_row.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_import.
    DATA temp9 TYPE xsdboolean.

    lo_pop = /z2ui5/cl_utk_pop_import=>factory( i_tab            = lt_row
                                               i_all_or_nothing = abap_true ).
    upload( io_pop  = lo_pop
            iv_name = `orders.csv`
            iv_text = |Id;Name;Amount\n1;Alpha;1,5\n2;Beta;many\n| ).
    temp9 = boolc( popup_xml( ) CS `nothing is imported` ).
    cl_abap_unit_assert=>assert_true( temp9 ).

    " a crafted request presses the disabled button
    roundtrip( io_app   = lo_pop
               iv_event = `BUTTON_CONFIRM` ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_initial( rows_of( lo_pop ) ).
    cl_abap_unit_assert=>assert_false( popup_destroyed( ) ).

    " all good: imported
    upload( io_pop  = lo_pop
            iv_name = `orders.csv`
            iv_text = |Id;Name;Amount\n1;Alpha;1,5\n2;Beta;2\n| ).
    roundtrip( io_app   = lo_pop
               iv_event = `BUTTON_CONFIRM` ).
    cl_abap_unit_assert=>assert_true( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( rows_of( lo_pop ) ) ).

  ENDMETHOD.

  METHOD confirm_without_file.

    DATA lt_row TYPE ty_t_row.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_import.

    lo_pop = /z2ui5/cl_utk_pop_import=>factory( lt_row ).
    roundtrip( io_app   = lo_pop
               iv_event = `BUTTON_CONFIRM` ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_false( popup_destroyed( ) ).

  ENDMETHOD.

  METHOD remap_by_user.

    DATA lt_row  TYPE ty_t_row.
    DATA ls_row  TYPE ty_s_row.
    DATA lo_pop  TYPE REF TO /z2ui5/cl_utk_pop_import.
    DATA lt_read TYPE ty_t_row.
    FIELD-SYMBOLS <map> TYPE /z2ui5/cl_utk_pop_import=>ty_s_map.

    lo_pop = /z2ui5/cl_utk_pop_import=>factory( lt_row ).
    upload( io_pop  = lo_pop
            iv_name = `orders.csv`
            iv_text = |Id;Customer;Amount\n1;Alpha;1,5\n| ).
    READ TABLE lo_pop->mt_map ASSIGNING <map> WITH KEY name = `NAME`.
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = <map>-column ).

    " the user gives NAME the column Customer
    <map>-column = `2`.
    roundtrip( io_app   = lo_pop
               iv_event = `MAP` ).
    roundtrip( io_app   = lo_pop
               iv_event = `BUTTON_CONFIRM` ).
    lt_read = rows_of( lo_pop ).
    READ TABLE lt_read INTO ls_row INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `Alpha`
                                        act = ls_row-name ).

  ENDMETHOD.

  METHOD remap_foreign_column.

    DATA lt_row TYPE ty_t_row.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_import.
    DATA ls_map TYPE /z2ui5/cl_utk_pop_import=>ty_s_map.
    FIELD-SYMBOLS <map> TYPE /z2ui5/cl_utk_pop_import=>ty_s_map.

    lo_pop = /z2ui5/cl_utk_pop_import=>factory( lt_row ).
    upload( io_pop  = lo_pop
            iv_name = `orders.csv`
            iv_text = |Id;Name\n1;Alpha\n| ).

    " what the browser sends is checked: a column the file has not, a
    " field the table has not, a label of its own
    READ TABLE lo_pop->mt_map ASSIGNING <map> WITH KEY name = `NAME`.
    <map>-column = `17`.
    <map>-label  = `Changed`.
    ls_map-name   = `NO_FIELD`.
    ls_map-column = `1`.
    INSERT ls_map INTO TABLE lo_pop->mt_map.
    roundtrip( io_app   = lo_pop
               iv_event = `MAP` ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lo_pop->mt_map ) ).
    READ TABLE lo_pop->mt_map INTO ls_map WITH KEY name = `NAME`.
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = ls_map-column ).
    cl_abap_unit_assert=>assert_equals( exp = `NAME`
                                        act = ls_map-label ).

  ENDMETHOD.

  METHOD mandatory_unmapped.

    DATA lt_row   TYPE ty_t_row.
    DATA lt_field TYPE /z2ui5/cl_utk_pop_import=>ty_t_field.
    DATA ls_field TYPE /z2ui5/cl_utk_pop_import=>ty_s_field.
    DATA lo_pop   TYPE REF TO /z2ui5/cl_utk_pop_import.
    DATA temp10 TYPE xsdboolean.

    ls_field-name      = `AMOUNT`.
    ls_field-label     = `Net amount`.
    ls_field-mandatory = abap_true.
    INSERT ls_field INTO TABLE lt_field.
    CLEAR ls_field.
    ls_field-name = `NAME`.
    INSERT ls_field INTO TABLE lt_field.

    lo_pop = /z2ui5/cl_utk_pop_import=>factory( i_tab    = lt_row
                                               i_fields = lt_field ).
    upload( io_pop  = lo_pop
            iv_name = `orders.csv`
            iv_text = |Name;Price\nAlpha;1\n| ).
    temp10 = boolc( popup_xml( ) CS `The mandatory field Net amount has no column in the file` ).
    cl_abap_unit_assert=>assert_true(
        temp10 ).

    roundtrip( io_app   = lo_pop
               iv_event = `BUTTON_CONFIRM` ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_initial( rows_of( lo_pop ) ).

  ENDMETHOD.

  METHOD cancel.

    DATA lt_row TYPE ty_t_row.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_import.

    lo_pop = /z2ui5/cl_utk_pop_import=>factory( i_tab          = lt_row
                                               i_event_cancel = `NOTHING` ).
    upload( io_pop  = lo_pop
            iv_name = `orders.csv`
            iv_text = |Id;Name\n1;Alpha\n| ).
    roundtrip( io_app   = lo_pop
               iv_event = `BUTTON_CANCEL` ).

    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_initial( rows_of( lo_pop ) ).
    cl_abap_unit_assert=>assert_true( popup_destroyed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `NOTHING`
                                        act = mo_action->ms_next-next_event ).

  ENDMETHOD.

  METHOD sheet_change.

    DATA lt_row   TYPE ty_t_row.
    DATA ls_row   TYPE ty_s_row.
    DATA lt_other TYPE ty_t_row.
    DATA lo_xlsx  TYPE REF TO /z2ui5/cl_utk_util_xlsx.
    DATA lo_pop   TYPE REF TO /z2ui5/cl_utk_pop_import.
    DATA lt_read  TYPE ty_t_row.
    DATA temp11 TYPE xsdboolean.

    ls_row-id   = 1.
    ls_row-name = `First sheet`.
    INSERT ls_row INTO TABLE lt_row.
    ls_row-id   = 2.
    ls_row-name = `Second sheet`.
    INSERT ls_row INTO TABLE lt_other.
    lo_xlsx = /z2ui5/cl_utk_util_xlsx=>factory( ).
    lo_xlsx->add_sheet( val  = lt_row
                        name = `One` ).
    lo_xlsx->add_sheet( val  = lt_other
                        name = `Two` ).

    CLEAR lt_row.
    lo_pop = /z2ui5/cl_utk_pop_import=>factory( lt_row ).
    lo_pop->mv_path  = `book.xlsx`.
    lo_pop->mv_value = `data:application/octet-stream;base64,`
                    && /z2ui5/cl_utk_util_context=>conv_encode_x_base64( lo_xlsx->get_xlsx( ) ).
    roundtrip( io_app   = lo_pop
               iv_event = `UPLOAD` ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_pop->mt_sheet ) ).
    cl_abap_unit_assert=>assert_equals( exp = `One`
                                        act = lo_pop->mv_sheet ).
    temp11 = boolc( popup_xml( ) CS `SHEET` ).
    cl_abap_unit_assert=>assert_true( temp11 ).

    lo_pop->mv_sheet = `Two`.
    roundtrip( io_app   = lo_pop
               iv_event = `SHEET` ).
    roundtrip( io_app   = lo_pop
               iv_event = `BUTTON_CONFIRM` ).
    lt_read = rows_of( lo_pop ).
    READ TABLE lt_read INTO ls_row INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `Second sheet`
                                        act = ls_row-name ).

  ENDMETHOD.

  METHOD preview_limit.

    DATA lt_row TYPE ty_t_row.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_import.
    FIELD-SYMBOLS <preview> TYPE STANDARD TABLE.
    DATA temp12 TYPE xsdboolean.

    lo_pop = /z2ui5/cl_utk_pop_import=>factory( i_tab          = lt_row
                                               i_preview_rows = 2 ).
    upload( io_pop  = lo_pop
            iv_name = `orders.csv`
            iv_text = |Id;Name\n1;A\n2;B\n3;C\n4;D\n| ).
    ASSIGN lo_pop->mr_preview->* TO <preview>.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( <preview> ) ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lo_pop->result( )-rows_total ).
    temp12 = boolc( popup_xml( ) CS `2 of them shown` ).
    cl_abap_unit_assert=>assert_true( temp12 ).

    " every row is imported, shown or not
    roundtrip( io_app   = lo_pop
               iv_event = `BUTTON_CONFIRM` ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( rows_of( lo_pop ) ) ).

  ENDMETHOD.

ENDCLASS.
