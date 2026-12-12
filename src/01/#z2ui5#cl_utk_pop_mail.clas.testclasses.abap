CLASS ltcl_test DEFINITION DEFERRED.
CLASS /z2ui5/cl_utk_pop_mail DEFINITION LOCAL FRIENDS ltcl_test.
CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS roundtrip
      IMPORTING
        io_app   TYPE REF TO /z2ui5/if_app
        iv_event TYPE string.

    METHODS prefilled          FOR TESTING RAISING cx_static_check.
    METHODS no_recipient       FOR TESTING RAISING cx_static_check.
    METHODS no_subject         FOR TESTING RAISING cx_static_check.
    METHODS cancel_not_sent    FOR TESTING RAISING cx_static_check.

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

  METHOD prefilled.

    DATA temp1 TYPE /z2ui5/cl_utk_util_context=>ty_t_mail_attachment.
    DATA temp2 LIKE LINE OF temp1.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_mail.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lo_pop->mt_name.
    DATA temp4 LIKE sy-tabix.
    CLEAR temp1.
    temp2-name = `report.xlsx`.
    temp2-content = `00`.
    INSERT temp2 INTO TABLE temp1.
    lo_pop = /z2ui5/cl_utk_pop_mail=>factory(
        i_to          = `a@example.com`
        i_subject     = `Report`
        i_body        = `Hello`
        i_attachments = temp1 ).
    cl_abap_unit_assert=>assert_equals( exp = `a@example.com`
                                        act = lo_pop->ms_mail-to ).
    temp4 = sy-tabix.
    READ TABLE lo_pop->mt_name INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `report.xlsx`
                                        act = <temp3>-name ).
    cl_abap_unit_assert=>assert_equals( exp = `a@example.com`
                                        act = lo_pop->value_string( ) ).

  ENDMETHOD.

  METHOD no_recipient.

    " nothing is sent without a recipient - the user is told
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_mail.
    lo_pop = /z2ui5/cl_utk_pop_mail=>factory( i_subject = `Report` ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_mail=>cs_event-send ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Warning`
                                        act = lo_pop->mv_info_type ).

  ENDMETHOD.

  METHOD no_subject.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_mail.
    lo_pop = /z2ui5/cl_utk_pop_mail=>factory( i_to = `a@example.com` ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_mail=>cs_event-send ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_char_cp( act = lo_pop->mv_info
                                         exp = `*subject*` ).

  ENDMETHOD.

  METHOD cancel_not_sent.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_mail.
    lo_pop = /z2ui5/cl_utk_pop_mail=>factory( i_to      = `a@example.com`
                                                   i_subject = `Report` ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_mail=>cs_event-cancel ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

ENDCLASS.
