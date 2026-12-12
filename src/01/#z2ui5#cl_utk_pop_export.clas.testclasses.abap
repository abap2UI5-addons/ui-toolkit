CLASS ltcl_static DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_row,
        id       TYPE i,
        product  TYPE string,
        delivery TYPE d,
        active   TYPE abap_bool,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    METHODS rows
      RETURNING
        VALUE(result) TYPE ty_t_row.

    METHODS columns_all_components FOR TESTING RAISING cx_static_check.
    METHODS columns_by_fields      FOR TESTING RAISING cx_static_check.
    METHODS columns_unknown_field  FOR TESTING RAISING cx_static_check.
    METHODS columns_field_twice    FOR TESTING RAISING cx_static_check.
    METHODS xlsx_selected_columns  FOR TESTING RAISING cx_static_check.
    METHODS xlsx_no_column         FOR TESTING RAISING cx_static_check.
    METHODS file_name_cleaned      FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_static IMPLEMENTATION.

  METHOD rows.

    DATA temp1 TYPE ltcl_static=>ty_t_row.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    CLEAR temp2.
    temp2-id = 1.
    temp2-product = `Notebook`.
    temp2-delivery = `20270315`.
    temp2-active = abap_true.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-id = 2.
    temp2-product = `Monitor`.
    temp2-delivery = `20270401`.
    INSERT temp2 INTO TABLE temp1.
    result = temp1.

  ENDMETHOD.

  METHOD columns_all_components.

    DATA lt_column TYPE /z2ui5/cl_utk_pop_export=>ty_t_column.
    DATA ls_column TYPE /z2ui5/cl_utk_pop_export=>ty_s_column.

    lt_column = /z2ui5/cl_utk_pop_export=>columns_by_tab( rows( ) ).

    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( lt_column ) ).
    READ TABLE lt_column INTO ls_column INDEX 2.
    cl_abap_unit_assert=>assert_equals( exp = `PRODUCT`
                                        act = ls_column-name ).
    cl_abap_unit_assert=>assert_equals( exp = `PRODUCT`
                                        act = ls_column-header ).
    cl_abap_unit_assert=>assert_true( ls_column-selected ).

  ENDMETHOD.

  METHOD columns_by_fields.

    DATA lt_column TYPE /z2ui5/cl_utk_pop_export=>ty_t_column.
    DATA ls_column TYPE /z2ui5/cl_utk_pop_export=>ty_s_column.

    DATA temp3 TYPE /z2ui5/cl_utk_pop_export=>ty_t_field.
    DATA temp4 LIKE LINE OF temp3.
    CLEAR temp3.
    CLEAR temp4.
    temp4-name = `product`.
    temp4-label = `Product`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-name = `ID`.
    INSERT temp4 INTO TABLE temp3.
    lt_column = /z2ui5/cl_utk_pop_export=>columns_by_tab(
        tab    = rows( )
        fields = temp3 ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_column ) ).
    READ TABLE lt_column INTO ls_column INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `PRODUCT`
                                        act = ls_column-name ).
    cl_abap_unit_assert=>assert_equals( exp = `Product`
                                        act = ls_column-header ).

  ENDMETHOD.

  METHOD columns_unknown_field.
        DATA temp5 TYPE /z2ui5/cl_utk_pop_export=>ty_t_field.
        DATA temp6 LIKE LINE OF temp5.

    TRY.
        CLEAR temp5.
        temp6-name = `PRICE`.
        INSERT temp6 INTO TABLE temp5.
        /z2ui5/cl_utk_pop_export=>columns_by_tab( tab    = rows( )
                                                 fields = temp5 ).
        cl_abap_unit_assert=>fail( `PRICE is no component - it has to be refused` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD columns_field_twice.
        DATA temp7 TYPE /z2ui5/cl_utk_pop_export=>ty_t_field.
        DATA temp8 LIKE LINE OF temp7.

    TRY.
        CLEAR temp7.
        temp8-name = `ID`.
        INSERT temp8 INTO TABLE temp7.
        temp8-name = `id`.
        INSERT temp8 INTO TABLE temp7.
        /z2ui5/cl_utk_pop_export=>columns_by_tab( tab    = rows( )
                                                 fields = temp7 ).
        cl_abap_unit_assert=>fail( `ID is named twice - it has to be refused` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD xlsx_selected_columns.

    DATA lt_column TYPE /z2ui5/cl_utk_pop_export=>ty_t_column.
    DATA lv_xlsx   TYPE xstring.
    DATA lt_cell   TYPE /z2ui5/cl_utk_util_xlsx=>ty_t_cell.
    DATA ls_cell   LIKE LINE OF lt_cell.
    DATA lv_max    TYPE i.
    FIELD-SYMBOLS <column> LIKE LINE OF lt_column.

    lt_column = /z2ui5/cl_utk_pop_export=>columns_by_tab( rows( ) ).
    " leave out the delivery date, rename the product
    LOOP AT lt_column ASSIGNING <column>.
      CASE <column>-name.
        WHEN `DELIVERY`.
          <column>-selected = abap_false.
        WHEN `PRODUCT`.
          <column>-header = `Article`.
      ENDCASE.
    ENDLOOP.

    lv_xlsx = /z2ui5/cl_utk_pop_export=>xlsx_by_columns( tab      = rows( )
                                                        t_column = lt_column
                                                        sheet    = `Orders` ).

    cl_abap_unit_assert=>assert_equals(
        exp = `Orders`
        act = concat_lines_of( /z2ui5/cl_utk_util_xlsx=>factory_by_xlsx( lv_xlsx )->get_sheet_names( ) ) ).

    lt_cell = /z2ui5/cl_utk_util_xlsx=>factory_by_xlsx( lv_xlsx )->get_cells( ).
    LOOP AT lt_cell INTO ls_cell.
      IF ls_cell-col > lv_max.
        lv_max = ls_cell-col.
      ENDIF.
    ENDLOOP.
    " three columns: id, product, active
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lv_max ).
    READ TABLE lt_cell INTO ls_cell WITH KEY row = 1 col = 2.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( exp = `Article`
                                        act = ls_cell-value ).
    READ TABLE lt_cell INTO ls_cell WITH KEY row = 3 col = 2.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( exp = `Monitor`
                                        act = ls_cell-value ).

  ENDMETHOD.

  METHOD xlsx_no_column.

    DATA lt_column TYPE /z2ui5/cl_utk_pop_export=>ty_t_column.
    FIELD-SYMBOLS <column> LIKE LINE OF lt_column.

    lt_column = /z2ui5/cl_utk_pop_export=>columns_by_tab( rows( ) ).
    LOOP AT lt_column ASSIGNING <column>.
      <column>-selected = abap_false.
    ENDLOOP.

    TRY.
        /z2ui5/cl_utk_pop_export=>xlsx_by_columns( tab      = rows( )
                                                  t_column = lt_column ).
        cl_abap_unit_assert=>fail( `Without a column there is no file` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD file_name_cleaned.

    cl_abap_unit_assert=>assert_equals( exp = `orders.xlsx`
                                        act = /z2ui5/cl_utk_pop_export=>file_name( `orders` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Orders.XLSX`
                                        act = /z2ui5/cl_utk_pop_export=>file_name( ` Orders.XLSX ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ab.xlsx`
                                        act = /z2ui5/cl_utk_pop_export=>file_name( `a/b` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `export.xlsx`
                                        act = /z2ui5/cl_utk_pop_export=>file_name( `:?*` ) ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_roundtrip DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_row,
        id      TYPE i,
        product TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    DATA mo_action TYPE REF TO /z2ui5/cl_ui5_action.
    DATA mi_client TYPE REF TO /z2ui5/if_client.

    METHODS popup
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_pop_export.

    METHODS client_create
      IMPORTING
        io_app TYPE REF TO /z2ui5/if_app.

    METHODS roundtrip_event
      IMPORTING
        io_app   TYPE REF TO /z2ui5/if_app
        iv_event TYPE string.

    METHODS popup_xml
      RETURNING
        VALUE(result) TYPE string.

    METHODS popup_destroyed
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS follow_up_actions
      RETURNING
        VALUE(result) TYPE string_table
      RAISING
        /z2ui5/cx_ui5_ajs_error.

    METHODS init_displays_popup  FOR TESTING RAISING cx_static_check.
    METHODS confirm_starts_dl    FOR TESTING RAISING cx_static_check.
    METHODS confirm_no_column    FOR TESTING RAISING cx_static_check.
    METHODS callback_closes      FOR TESTING RAISING cx_static_check.
    METHODS cancel_closes        FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_roundtrip IMPLEMENTATION.

  METHOD popup.

    DATA lt_row TYPE ty_t_row.

    DATA temp9 TYPE ltcl_roundtrip=>ty_t_row.
    DATA temp10 LIKE LINE OF temp9.
    CLEAR temp9.
    temp10-id = 1.
    temp10-product = `Notebook`.
    INSERT temp10 INTO TABLE temp9.
    temp10-id = 2.
    temp10-product = `Monitor`.
    INSERT temp10 INTO TABLE temp9.
    lt_row = temp9.
    result = /z2ui5/cl_utk_pop_export=>factory( i_tab       = lt_row
                                               i_file_name = `orders`
                                               i_title     = `Export Orders` ).

  ENDMETHOD.

  METHOD client_create.

    DATA lo_handler TYPE REF TO /z2ui5/cl_ui5_handler.
    CREATE OBJECT lo_handler TYPE /z2ui5/cl_ui5_handler EXPORTING val = ``.
    CREATE OBJECT mo_action EXPORTING val = lo_handler.
    mo_action->mo_app->mo_app = io_app.
    CREATE OBJECT mi_client TYPE /z2ui5/cl_ui5_client EXPORTING action = mo_action.

  ENDMETHOD.

  METHOD roundtrip_event.

    client_create( io_app ).
    mo_action->mo_app->mv_check_initialized = abap_true.
    mo_action->ms_actual-event = iv_event.
    io_app->main( mi_client ).

  ENDMETHOD.

  METHOD init_displays_popup.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_export.
    DATA lv_xml TYPE string.

    lo_pop = popup( ).
    client_create( lo_pop ).
    lo_pop->/z2ui5/if_app~main( mi_client ).

    lv_xml = popup_xml( ).
    cl_abap_unit_assert=>assert_true( boolc( lv_xml CS `Export Orders` ) ).
    cl_abap_unit_assert=>assert_true( boolc( lv_xml CS `2 rows` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `orders.xlsx`
                                        act = lo_pop->mv_file_name ).
    cl_abap_unit_assert=>assert_initial( follow_up_actions( ) ).

  ENDMETHOD.

  METHOD confirm_starts_dl.

    DATA lo_pop    TYPE REF TO /z2ui5/cl_utk_pop_export.
    DATA lt_action TYPE string_table.
    DATA lv_action TYPE string.

    lo_pop = popup( ).
    roundtrip_event( io_app   = lo_pop
                     iv_event = `BUTTON_CONFIRM` ).

    " the file goes to the browser, the timer closes the popup afterwards
    lt_action = follow_up_actions( ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_action ) ).
    READ TABLE lt_action INTO lv_action INDEX 1.
    cl_abap_unit_assert=>assert_true( boolc( lv_action CP `["DOWNLOAD_B64_FILE","data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64,*","orders.xlsx"]` ) ).
    READ TABLE lt_action INTO lv_action INDEX 2.
    cl_abap_unit_assert=>assert_equals( exp = `["START_TIMER","CALLBACK_DOWNLOAD","0"]`
                                        act = lv_action ).
    cl_abap_unit_assert=>assert_false( popup_destroyed( ) ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

  METHOD confirm_no_column.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_export.
    FIELD-SYMBOLS <column> LIKE LINE OF lo_pop->mt_column.

    lo_pop = popup( ).
    LOOP AT lo_pop->mt_column ASSIGNING <column>.
      <column>-selected = abap_false.
    ENDLOOP.
    roundtrip_event( io_app   = lo_pop
                     iv_event = `BUTTON_CONFIRM` ).

    " no file, the popup again with the error
    cl_abap_unit_assert=>assert_initial( follow_up_actions( ) ).
    cl_abap_unit_assert=>assert_true( boolc( popup_xml( ) CS `Choose at least one column` ) ).

  ENDMETHOD.

  METHOD callback_closes.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_export.

    lo_pop = popup( ).
    roundtrip_event( io_app   = lo_pop
                     iv_event = `BUTTON_CONFIRM` ).
    roundtrip_event( io_app   = lo_pop
                     iv_event = `CALLBACK_DOWNLOAD` ).

    cl_abap_unit_assert=>assert_true( popup_destroyed( ) ).
    cl_abap_unit_assert=>assert_bound( mo_action->ms_next-o_app_leave ).
    cl_abap_unit_assert=>assert_true( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `orders.xlsx`
                                        act = lo_pop->value_string( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lo_pop->result( )-rows ).
    cl_abap_unit_assert=>assert_not_bound( lo_pop->value( ) ).

  ENDMETHOD.

  METHOD cancel_closes.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_export.

    lo_pop = popup( ).
    roundtrip_event( io_app   = lo_pop
                     iv_event = `BUTTON_CANCEL` ).

    cl_abap_unit_assert=>assert_true( popup_destroyed( ) ).
    cl_abap_unit_assert=>assert_bound( mo_action->ms_next-o_app_leave ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_initial( lo_pop->value_string( ) ).

  ENDMETHOD.

  METHOD popup_xml.

    DATA ls_action LIKE LINE OF mo_action->ms_next-t_action_front.
    LOOP AT mo_action->ms_next-t_action_front INTO ls_action
         WHERE slot = /z2ui5/if_client=>cs_view-popup AND method = `display`.
      result = ls_action-xml.
    ENDLOOP.

  ENDMETHOD.

  METHOD follow_up_actions.

    DATA ls_action LIKE LINE OF mo_action->ms_next-s_action-t_custom.
    LOOP AT mo_action->ms_next-s_action-t_custom INTO ls_action.
      INSERT ls_action-o_json->stringify( ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD popup_destroyed.

    READ TABLE mo_action->ms_next-t_action_front
         WITH KEY slot = /z2ui5/if_client=>cs_view-popup method = `destroy` TRANSPORTING NO FIELDS.
    result = boolc( sy-subrc = 0 ).

  ENDMETHOD.

ENDCLASS.
