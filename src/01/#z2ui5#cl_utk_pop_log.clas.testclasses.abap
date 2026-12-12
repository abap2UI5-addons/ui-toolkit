CLASS ltcl_test DEFINITION DEFERRED.
CLASS /z2ui5/cl_utk_pop_log DEFINITION LOCAL FRIENDS ltcl_test.
CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS roundtrip
      IMPORTING
        io_app   TYPE REF TO /z2ui5/if_app
        iv_event TYPE string.

    METHODS create
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_pop_log.

    METHODS rows_and_counts   FOR TESTING RAISING cx_static_check.
    METHODS filter_errors     FOR TESTING RAISING cx_static_check.
    METHODS row_types         FOR TESTING RAISING cx_static_check.
    METHODS log_not_readable  FOR TESTING RAISING cx_static_check.
    METHODS handle_unknown    FOR TESTING RAISING cx_static_check.
    METHODS close_confirms    FOR TESTING RAISING cx_static_check.
    METHODS embedded          FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD roundtrip.

    DATA lo_handler TYPE REF TO /z2ui5/cl_ui5_handler.
    DATA lo_client  TYPE REF TO /z2ui5/cl_ui5_client.
    DATA lo_action  TYPE REF TO /z2ui5/cl_ui5_action.

    CREATE OBJECT lo_handler
      EXPORTING
        val = ``.
    CREATE OBJECT lo_action
      EXPORTING
        val = lo_handler.
    lo_action->mo_app->mo_app = io_app.
    lo_action->mo_app->mv_check_initialized = abap_true.
    lo_action->ms_actual-event = iv_event.

    CREATE OBJECT lo_client
      EXPORTING
        action = lo_action.
    io_app->main( lo_client ).

  ENDMETHOD.

  METHOD create.

    DATA temp1 TYPE /z2ui5/cl_utk_util_context=>ty_t_msg.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    CLEAR temp2.
    temp2-type = `E`.
    temp2-text = `Failed`.
    temp2-id = `ZM`.
    temp2-no = `001`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-type = `W`.
    temp2-text = `Careful`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-type = `I`.
    temp2-text = `Note`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-type = `S`.
    temp2-text = `Done`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-type = `A`.
    temp2-text = `Aborted`.
    INSERT temp2 INTO TABLE temp1.
    result = /z2ui5/cl_utk_pop_log=>factory_by_msg( temp1 ).
    result->on_init( ).

  ENDMETHOD.

  METHOD rows_and_counts.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_log.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lo_pop->mt_row.
    DATA temp4 LIKE sy-tabix.
    lo_pop = create( ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( lo_pop->mt_row ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lo_pop->mv_count_all ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lo_pop->mv_count_error ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lo_pop->mv_count_warning ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lo_pop->mv_count_info ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lo_pop->mv_count_success ).
    temp4 = sy-tabix.
    READ TABLE lo_pop->mt_row INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `ZM 001`
                                        act = <temp3>-msgno ).

  ENDMETHOD.

  METHOD filter_errors.

    " the filter shows errors only - the counts stay those of all messages
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_log.
    lo_pop = create( ).
    lo_pop->mv_filter = `Error`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_log=>cs_event-filter ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_pop->mt_row ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lo_pop->mv_count_all ).

  ENDMETHOD.

  METHOD row_types.

    DATA temp5 TYPE /z2ui5/cl_utk_util_context=>ty_s_msg.
    DATA temp6 TYPE /z2ui5/cl_utk_util_context=>ty_s_msg.
    CLEAR temp5.
    temp5-type = `x`.
    cl_abap_unit_assert=>assert_equals( exp = `Error`
                                        act = /z2ui5/cl_utk_pop_log=>row_by_msg( temp5 )-state ).
    CLEAR temp6.
    temp6-type = ``.
    cl_abap_unit_assert=>assert_equals( exp = `Information`
                                        act = /z2ui5/cl_utk_pop_log=>row_by_msg( temp6 )-kind ).

  ENDMETHOD.

  METHOD log_not_readable.

    " a log no system has: no rows and a message, never a dump
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_log.
    lo_pop = /z2ui5/cl_utk_pop_log=>factory( i_object    = `ZUTK_NONE`
                                                  i_subobject = `NONE` ).
    lo_pop->on_init( ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mt_row ).
    cl_abap_unit_assert=>assert_not_initial( lo_pop->mv_info ).

  ENDMETHOD.

  METHOD handle_unknown.

    " one log by its handle - a handle no log has: no rows and a message
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_log.
    lo_pop = /z2ui5/cl_utk_pop_log=>factory_by_handle( `ZUTK_NO_LOG_HANDLE` ).
    lo_pop->on_init( ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mt_row ).
    cl_abap_unit_assert=>assert_not_initial( lo_pop->mv_info ).

  ENDMETHOD.

  METHOD close_confirms.

    DATA lr_msg TYPE REF TO /z2ui5/cl_utk_util_context=>ty_t_msg.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_log.
    lo_pop = create( ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_log=>cs_event-close ).
    cl_abap_unit_assert=>assert_true( lo_pop->check_confirmed( ) ).
    lr_msg ?= lo_pop->value( ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( lr_msg->* ) ).

  ENDMETHOD.

  METHOD embedded.

    " into the page of a host: the first call reads the messages and asks
    " for the view, an event of the host does not, and there is no dialog
    DATA temp7 TYPE /z2ui5/cl_utk_util_context=>ty_t_msg.
    DATA temp8 LIKE LINE OF temp7.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_log.
    DATA lo_view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA lv_xml TYPE string.
    CLEAR temp7.
    temp8-type = `E`.
    temp8-text = `Failed`.
    INSERT temp8 INTO TABLE temp7.
    lo_pop = /z2ui5/cl_utk_pop_log=>factory_by_msg( temp7 ).
    lo_view = /z2ui5/cl_ui5_view_builder=>factory( ).
    lo_pop->mo_parent_view = lo_view->ele( `Page` ).
    roundtrip( io_app   = lo_pop
               iv_event = `` ).
    cl_abap_unit_assert=>assert_true( lo_pop->mv_view_display ).
    lv_xml = lo_view->stringify( ).
    IF lv_xml NS `ColumnListItem` OR lv_xml CS `Dialog`.
      cl_abap_unit_assert=>fail( `not the embedded list` ).
    ENDIF.

    CLEAR lo_pop->mv_view_display.
    lo_view = /z2ui5/cl_ui5_view_builder=>factory( ).
    lo_pop->mo_parent_view = lo_view->ele( `Page` ).
    roundtrip( io_app   = lo_pop
               iv_event = `HOST_EVENT` ).
    cl_abap_unit_assert=>assert_false( lo_pop->mv_view_display ).

  ENDMETHOD.

ENDCLASS.
