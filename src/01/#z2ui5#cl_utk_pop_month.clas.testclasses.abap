CLASS ltcl_test DEFINITION DEFERRED.
CLASS /z2ui5/cl_utk_pop_month DEFINITION LOCAL FRIENDS ltcl_test.
CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS roundtrip
      IMPORTING
        io_app   TYPE REF TO /z2ui5/if_app
        iv_event TYPE string.

    METHODS given_month     FOR TESTING RAISING cx_static_check.
    METHODS invalid_given   FOR TESTING RAISING cx_static_check.
    METHODS confirm         FOR TESTING RAISING cx_static_check.
    METHODS crafted_month   FOR TESTING RAISING cx_static_check.
    METHODS cancel          FOR TESTING RAISING cx_static_check.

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

  METHOD given_month.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_month.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lo_pop->mt_month.
    DATA temp2 LIKE sy-tabix.
    lo_pop = /z2ui5/cl_utk_pop_month=>factory( `202602` ).
    cl_abap_unit_assert=>assert_equals( exp = 2026
                                        act = lo_pop->mv_year ).
    cl_abap_unit_assert=>assert_equals( exp = `02`
                                        act = lo_pop->mv_month ).
    cl_abap_unit_assert=>assert_equals( exp = 12
                                        act = lines( lo_pop->mt_month ) ).
    temp2 = sy-tabix.
    READ TABLE lo_pop->mt_month WITH KEY key = `02` ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `February`
                                        act = <temp1>-text ).

  ENDMETHOD.

  METHOD invalid_given.

    " no month 13: the current month instead
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_month.
    DATA temp3 TYPE string.
    lo_pop = /z2ui5/cl_utk_pop_month=>factory( `202613` ).
    temp3 = sy-datum+4(2).
    cl_abap_unit_assert=>assert_equals( exp = temp3
                                        act = lo_pop->mv_month ).

  ENDMETHOD.

  METHOD confirm.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_month.
    lo_pop = /z2ui5/cl_utk_pop_month=>factory( `202602` ).
    lo_pop->mv_month = `11`.
    lo_pop->mv_year  = 2027.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_month=>cs_event-confirm ).
    cl_abap_unit_assert=>assert_true( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `202711`
                                        act = lo_pop->value_string( ) ).

  ENDMETHOD.

  METHOD crafted_month.

    " the month comes from the browser - only one of the twelve is taken
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_month.
    lo_pop = /z2ui5/cl_utk_pop_month=>factory( `202602` ).
    lo_pop->mv_month = `99`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_month=>cs_event-confirm ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_initial( lo_pop->value_string( ) ).

  ENDMETHOD.

  METHOD cancel.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_month.
    lo_pop = /z2ui5/cl_utk_pop_month=>factory( `202602` ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_month=>cs_event-cancel ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

ENDCLASS.
