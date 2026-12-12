CLASS ltcl_test DEFINITION DEFERRED.
CLASS /z2ui5/cl_utk_pop_print DEFINITION LOCAL FRIENDS ltcl_test.
CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS roundtrip
      IMPORTING
        io_app   TYPE REF TO /z2ui5/if_app
        iv_event TYPE string.

    METHODS printers
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_pop_print=>ty_t_printer.

    METHODS given_by_long_name FOR TESTING RAISING cx_static_check.
    METHODS first_by_default   FOR TESTING RAISING cx_static_check.
    METHODS confirm            FOR TESTING RAISING cx_static_check.
    METHODS crafted_printer    FOR TESTING RAISING cx_static_check.
    METHODS copies_checked     FOR TESTING RAISING cx_static_check.
    METHODS title_cut          FOR TESTING RAISING cx_static_check.
    METHODS cancel             FOR TESTING RAISING cx_static_check.
    METHODS display_renders    FOR TESTING RAISING cx_static_check.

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

  METHOD printers.

    DATA temp1 TYPE /z2ui5/cl_utk_pop_print=>ty_t_printer.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2-key = `LP01`.
    temp2-text = `Floor 1`.
    temp2-info = `Building A`.
    INSERT temp2 INTO TABLE temp1.
    temp2-key = `LP02`.
    temp2-text = `Floor 2`.
    temp2-info = `Building A`.
    INSERT temp2 INTO TABLE temp1.
    temp2-key = `PDF1`.
    temp2-text = `PDF Spool`.
    temp2-info = ``.
    INSERT temp2 INTO TABLE temp1.
    result = temp1.

  ENDMETHOD.

  METHOD given_by_long_name.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_print.
    lo_pop = /z2ui5/cl_utk_pop_print=>factory( i_printer  = `Floor 2`
                                                    i_printers = printers( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `LP02`
                                        act = lo_pop->ms_edit-printer ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lo_pop->ms_edit-copies ).

  ENDMETHOD.

  METHOD first_by_default.

    " an unknown device and no copies: the first device, one copy
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_print.
    lo_pop = /z2ui5/cl_utk_pop_print=>factory( i_printer  = `NONE`
                                                    i_copies   = 0
                                                    i_printers = printers( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `LP01`
                                        act = lo_pop->ms_edit-printer ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lo_pop->ms_edit-copies ).

  ENDMETHOD.

  METHOD confirm.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_print.
    lo_pop = /z2ui5/cl_utk_pop_print=>factory( i_printers    = printers( )
                                                    i_spool_title = `Invoice 4711` ).
    lo_pop->ms_edit-printer     = `PDF1`.
    lo_pop->ms_edit-copies      = 3.
    lo_pop->ms_edit-immediately = abap_false.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_print=>cs_event-confirm ).
    cl_abap_unit_assert=>assert_true( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `PDF1`
                                        act = lo_pop->value_string( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `PDF Spool`
                                        act = lo_pop->ms_result-printer_name ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lo_pop->ms_result-copies ).
    cl_abap_unit_assert=>assert_false( lo_pop->ms_result-immediately ).
    cl_abap_unit_assert=>assert_true( lo_pop->ms_result-release ).
    cl_abap_unit_assert=>assert_equals( exp = `Invoice 4711`
                                        act = lo_pop->ms_result-title ).

  ENDMETHOD.

  METHOD crafted_printer.

    " the device comes from the browser - one the list does not offer is refused
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_print.
    lo_pop = /z2ui5/cl_utk_pop_print=>factory( i_printers = printers( ) ).
    lo_pop->ms_edit-printer = `XXXX`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_print=>cs_event-confirm ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_initial( lo_pop->value_string( ) ).

  ENDMETHOD.

  METHOD copies_checked.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_print.
    lo_pop = /z2ui5/cl_utk_pop_print=>factory( i_printers = printers( ) ).
    lo_pop->ms_edit-copies = 1000.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_print=>cs_event-confirm ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

  METHOD title_cut.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_print.
    lo_pop = /z2ui5/cl_utk_pop_print=>factory( i_printers = printers( ) ).
    lo_pop->ms_edit-title = repeat( val = `x`
                                    occ = 80 ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_print=>cs_event-confirm ).
    cl_abap_unit_assert=>assert_true( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 68
                                        act = strlen( lo_pop->ms_result-title ) ).

  ENDMETHOD.

  METHOD cancel.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_print.
    lo_pop = /z2ui5/cl_utk_pop_print=>factory( i_printers = printers( ) ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_print=>cs_event-cancel ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

  METHOD display_renders.

    " no devices given and none in the test runtime: the warning, Print disabled
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_print.
    lo_pop = /z2ui5/cl_utk_pop_print=>factory( ).
    roundtrip( io_app   = lo_pop
               iv_event = `` ).
    lo_pop->display( ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

ENDCLASS.
