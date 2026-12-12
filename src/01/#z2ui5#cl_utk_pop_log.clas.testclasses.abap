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

    result = /z2ui5/cl_utk_pop_log=>factory_by_msg( VALUE #( ( type = `E` text = `Failed` id = `ZM` no = `001` )
                                                           ( type = `W` text = `Careful` )
                                                           ( type = `I` text = `Note` )
                                                           ( type = `S` text = `Done` )
                                                           ( type = `A` text = `Aborted` ) ) ).
    result->on_init( ).

  ENDMETHOD.

  METHOD rows_and_counts.

    DATA(lo_pop) = create( ).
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
    cl_abap_unit_assert=>assert_equals( exp = `ZM 001`
                                        act = lo_pop->mt_row[ 1 ]-msgno ).

  ENDMETHOD.

  METHOD filter_errors.

    " the filter shows errors only - the counts stay those of all messages
    DATA(lo_pop) = create( ).
    lo_pop->mv_filter = `Error`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_log=>cs_event-filter ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_pop->mt_row ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lo_pop->mv_count_all ).

  ENDMETHOD.

  METHOD row_types.

    cl_abap_unit_assert=>assert_equals( exp = `Error`
                                        act = /z2ui5/cl_utk_pop_log=>row_by_msg( VALUE #( type = `x` ) )-state ).
    cl_abap_unit_assert=>assert_equals( exp = `Information`
                                        act = /z2ui5/cl_utk_pop_log=>row_by_msg( VALUE #( type = `` ) )-kind ).

  ENDMETHOD.

  METHOD log_not_readable.

    " a log no system has: no rows and a message, never a dump
    DATA(lo_pop) = /z2ui5/cl_utk_pop_log=>factory( i_object    = `ZUTK_NONE`
                                                  i_subobject = `NONE` ).
    lo_pop->on_init( ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mt_row ).
    cl_abap_unit_assert=>assert_not_initial( lo_pop->mv_info ).

  ENDMETHOD.

  METHOD handle_unknown.

    " one log by its handle - a handle no log has: no rows and a message
    DATA(lo_pop) = /z2ui5/cl_utk_pop_log=>factory_by_handle( `ZUTK_NO_LOG_HANDLE` ).
    lo_pop->on_init( ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mt_row ).
    cl_abap_unit_assert=>assert_not_initial( lo_pop->mv_info ).

  ENDMETHOD.

  METHOD close_confirms.

    DATA lr_msg TYPE REF TO /z2ui5/cl_utk_util_context=>ty_t_msg.
    DATA(lo_pop) = create( ).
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
    DATA(lo_pop) = /z2ui5/cl_utk_pop_log=>factory_by_msg( VALUE #( ( type = `E` text = `Failed` ) ) ).
    DATA(lo_view) = /z2ui5/cl_ui5_view_builder=>factory( ).
    lo_pop->mo_parent_view = lo_view->ele( `Page` ).
    roundtrip( io_app   = lo_pop
               iv_event = `` ).
    cl_abap_unit_assert=>assert_true( lo_pop->mv_view_display ).
    DATA(lv_xml) = lo_view->stringify( ).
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
