CLASS ltcl_answer DEFINITION FINAL.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_utk_pop_chat.
    DATA mv_fail     TYPE abap_bool.
    DATA mt_received TYPE /z2ui5/cl_utk_util_ai=>ty_t_message.

ENDCLASS.


CLASS ltcl_answer IMPLEMENTATION.

  METHOD /z2ui5/if_utk_pop_chat~answer.

    mt_received = messages.
    IF mv_fail = abap_true.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING
          val = `model not reachable`.
    ENDIF.
    result = |Answer { lines( messages ) }|.

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_test DEFINITION DEFERRED.
CLASS /z2ui5/cl_utk_pop_chat DEFINITION LOCAL FRIENDS ltcl_test.
CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA mo_answer TYPE REF TO ltcl_answer.

    METHODS setup.
    METHODS teardown.
    METHODS roundtrip
      IMPORTING
        io_app   TYPE REF TO /z2ui5/if_app
        iv_event TYPE string.

    METHODS greeting_shown       FOR TESTING RAISING cx_static_check.
    METHODS send_and_answer      FOR TESTING RAISING cx_static_check.
    METHODS conversation_grows   FOR TESTING RAISING cx_static_check.
    METHODS empty_input          FOR TESTING RAISING cx_static_check.
    METHODS answer_fails         FOR TESTING RAISING cx_static_check.
    METHODS clear                FOR TESTING RAISING cx_static_check.
    METHODS unknown_class        FOR TESTING RAISING cx_static_check.
    METHODS embedded             FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD setup.

    CREATE OBJECT mo_answer.
    /z2ui5/cl_utk_pop_chat=>gi_answer_test = mo_answer.

  ENDMETHOD.

  METHOD teardown.

    CLEAR /z2ui5/cl_utk_pop_chat=>gi_answer_test.

  ENDMETHOD.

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

  METHOD greeting_shown.

    " the greeting is shown, but is not part of what goes to the model
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_chat.
    lo_pop = /z2ui5/cl_utk_pop_chat=>factory( i_greeting = `How can I help?` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lo_pop->mt_row ) ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mt_message ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

  METHOD send_and_answer.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_chat.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lo_pop->mt_row.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp3> LIKE LINE OF mo_answer->mt_received.
    DATA temp4 LIKE sy-tabix.
    lo_pop = /z2ui5/cl_utk_pop_chat=>factory( ).
    lo_pop->mv_input = `What is open?`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_chat=>cs_event-send ).

    cl_abap_unit_assert=>assert_equals( exp = `Answer 1`
                                        act = lo_pop->value_string( ) ).
    cl_abap_unit_assert=>assert_true( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mv_input ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_pop->mt_row ) ).
    temp2 = sy-tabix.
    READ TABLE lo_pop->mt_row INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `You`
                                        act = <temp1>-sender ).
    temp4 = sy-tabix.
    READ TABLE mo_answer->mt_received INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `user`
                                        act = <temp3>-role ).

  ENDMETHOD.

  METHOD conversation_grows.

    " the whole conversation goes along with every question
    DATA lr_conversation TYPE REF TO /z2ui5/cl_utk_util_ai=>ty_t_message.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_chat.
    lo_pop = /z2ui5/cl_utk_pop_chat=>factory( ).
    lo_pop->mv_input = `First`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_chat=>cs_event-send ).
    lo_pop->mv_input = `Second`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_chat=>cs_event-send ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( mo_answer->mt_received ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Answer 3`
                                        act = lo_pop->value_string( ) ).
    lr_conversation ?= lo_pop->value( ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( lr_conversation->* ) ).

  ENDMETHOD.

  METHOD empty_input.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_chat.
    lo_pop = /z2ui5/cl_utk_pop_chat=>factory( ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_chat=>cs_event-send ).
    cl_abap_unit_assert=>assert_initial( mo_answer->mt_received ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mt_row ).

  ENDMETHOD.

  METHOD answer_fails.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_chat.

    " the question stays in the conversation, the error is shown
    mo_answer->mv_fail = abap_true.
    lo_pop = /z2ui5/cl_utk_pop_chat=>factory( ).
    lo_pop->mv_input = `Hello`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_chat=>cs_event-send ).

    cl_abap_unit_assert=>assert_equals( exp = `model not reachable`
                                        act = lo_pop->mv_info ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lo_pop->mt_row ) ).

  ENDMETHOD.

  METHOD clear.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_chat.
    lo_pop = /z2ui5/cl_utk_pop_chat=>factory( ).
    lo_pop->mv_input = `Hello`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_chat=>cs_event-send ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_chat=>cs_event-clear ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mt_message ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mt_row ).

  ENDMETHOD.

  METHOD unknown_class.
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_chat.

    " a class that does not exist: a message, never a dump
    CLEAR /z2ui5/cl_utk_pop_chat=>gi_answer_test.
    lo_pop = /z2ui5/cl_utk_pop_chat=>factory( i_answer_class = `zcl_utk_no_such_class` ).
    lo_pop->mv_input = `Hello`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_chat=>cs_event-send ).
    cl_abap_unit_assert=>assert_char_cp( act = lo_pop->mv_info
                                         exp = `*ZCL_UTK_NO_SUCH_CLASS*` ).

  ENDMETHOD.

  METHOD embedded.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_chat.
    DATA lo_view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA lv_xml TYPE string.
    lo_pop = /z2ui5/cl_utk_pop_chat=>factory( ).
    lo_view = /z2ui5/cl_ui5_view_builder=>factory( ).
    lo_pop->mo_parent_view = lo_view->ele( `Page` ).
    lo_pop->mv_input = `Hello`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_chat=>cs_event-send ).
    cl_abap_unit_assert=>assert_true( lo_pop->mv_view_display ).
    lv_xml = lo_view->stringify( ).
    IF lv_xml NS `FeedListItem` OR lv_xml CS `Dialog`.
      cl_abap_unit_assert=>fail( `not the embedded chat` ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
