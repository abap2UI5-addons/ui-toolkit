CLASS ltcl_ai_answer DEFINITION FINAL.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_utk_pop_chat.
    DATA mt_received TYPE /z2ui5/cl_utk_util_ai=>ty_t_message.

ENDCLASS.


CLASS ltcl_ai_answer IMPLEMENTATION.

  METHOD /z2ui5/if_utk_pop_chat~answer.

    mt_received = messages.
    result = `Better text`.

  ENDMETHOD.

ENDCLASS.



CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS test_factory          FOR TESTING RAISING cx_static_check.
    METHODS test_factory_with_txt FOR TESTING RAISING cx_static_check.
    METHODS test_result_initial   FOR TESTING RAISING cx_static_check.
    METHODS test_factory_title    FOR TESTING RAISING cx_static_check.
    METHODS test_factory_editable FOR TESTING RAISING cx_static_check.
    METHODS test_factory_stretch  FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD test_factory.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory( ).
    cl_abap_unit_assert=>assert_bound( lo_pop ).

  ENDMETHOD.

  METHOD test_factory_with_txt.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    DATA ls_result TYPE /z2ui5/cl_utk_pop_textedit=>ty_s_result.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory(
      i_textarea       = `Some initial text`
      i_title          = `My Editor`
      i_check_editable = abap_true ).


    ls_result = lo_pop->result( ).
    cl_abap_unit_assert=>assert_equals( exp = `Some initial text`
                                        act = ls_result-text ).
    cl_abap_unit_assert=>assert_false( ls_result-check_confirmed ).

  ENDMETHOD.

  METHOD test_result_initial.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    DATA ls_result TYPE /z2ui5/cl_utk_pop_textedit=>ty_s_result.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory( ).

    ls_result = lo_pop->result( ).
    cl_abap_unit_assert=>assert_false( ls_result-check_confirmed ).

  ENDMETHOD.

  METHOD test_factory_title.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory(
      i_textarea = `hello`
      i_title    = `Custom Title` ).

    cl_abap_unit_assert=>assert_equals( exp = `Custom Title`
                                        act = lo_pop->mv_title ).

  ENDMETHOD.

  METHOD test_factory_editable.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    DATA lo_pop2 TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory(
      i_textarea       = `text`
      i_check_editable = abap_true ).

    cl_abap_unit_assert=>assert_true( lo_pop->mv_check_editable ).


    lo_pop2 = /z2ui5/cl_utk_pop_textedit=>factory( ).
    cl_abap_unit_assert=>assert_false( lo_pop2->mv_check_editable ).

  ENDMETHOD.

  METHOD test_factory_stretch.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    DATA lo_pop2 TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory(
      i_stretch_active = abap_false ).

    cl_abap_unit_assert=>assert_false( lo_pop->mv_stretch_active ).


    lo_pop2 = /z2ui5/cl_utk_pop_textedit=>factory( ).
    cl_abap_unit_assert=>assert_true( lo_pop2->mv_stretch_active ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_test_roundtrip DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA mo_action TYPE REF TO /z2ui5/cl_ui5_action.
    DATA mi_client TYPE REF TO /z2ui5/if_client.

    " what the roundtrip queued for the frontend, read off the response
    METHODS popup_xml
      RETURNING
        VALUE(result) TYPE string.
    METHODS popup_destroyed
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS client_create
      IMPORTING
        io_app TYPE REF TO /z2ui5/if_app.

    METHODS roundtrip_event
      IMPORTING
        io_app   TYPE REF TO /z2ui5/if_app
        iv_event TYPE string.

    METHODS test_init_displays_popup FOR TESTING RAISING cx_static_check.
    METHODS test_confirm             FOR TESTING RAISING cx_static_check.
    METHODS test_cancel              FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test_roundtrip IMPLEMENTATION.

  METHOD client_create.

    DATA temp1 TYPE REF TO /z2ui5/cl_ui5_handler.
    CREATE OBJECT temp1 TYPE /z2ui5/cl_ui5_handler EXPORTING VAL = ``.
    CREATE OBJECT mo_action EXPORTING VAL = temp1.
    mo_action->mo_app->mo_app = io_app.
    CREATE OBJECT mi_client TYPE /z2ui5/cl_ui5_client EXPORTING ACTION = mo_action.

  ENDMETHOD.

  METHOD roundtrip_event.

    client_create( io_app ).
    mo_action->mo_app->mv_check_initialized = abap_true.
    mo_action->ms_actual-event = iv_event.
    io_app->main( mi_client ).

  ENDMETHOD.

  METHOD test_init_displays_popup.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    DATA lv_xml TYPE string.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory( i_textarea = `Hello Text`
                                                   i_title    = `Editor Title` ).
    client_create( lo_pop ).

    lo_pop->/z2ui5/if_app~main( mi_client ).


    lv_xml = popup_xml( ).

    temp1 = boolc( lv_xml CS `Editor Title` ).
    cl_abap_unit_assert=>assert_true( temp1 ).

    temp2 = boolc( lv_xml CS `TextArea` ).
    cl_abap_unit_assert=>assert_true( temp2 ).

  ENDMETHOD.

  METHOD test_confirm.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory( `Hello Text` ).
    roundtrip_event( io_app   = lo_pop
                     iv_event = `BUTTON_TEXTAREA_CONFIRM` ).

    cl_abap_unit_assert=>assert_true( lo_pop->result( )-check_confirmed ).
    cl_abap_unit_assert=>assert_equals( exp = `Hello Text`
                                        act = lo_pop->result( )-text ).
    cl_abap_unit_assert=>assert_true( popup_destroyed( ) ).
    cl_abap_unit_assert=>assert_bound( mo_action->ms_next-o_app_leave ).

  ENDMETHOD.

  METHOD test_cancel.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory( `Hello Text` ).
    roundtrip_event( io_app   = lo_pop
                     iv_event = `BUTTON_TEXTAREA_CANCEL` ).

    cl_abap_unit_assert=>assert_false( lo_pop->result( )-check_confirmed ).
    cl_abap_unit_assert=>assert_true( popup_destroyed( ) ).

  ENDMETHOD.

  METHOD popup_xml.

    DATA ls_action LIKE LINE OF mo_action->ms_next-t_action_front.
    LOOP AT mo_action->ms_next-t_action_front INTO ls_action
         WHERE slot = /z2ui5/if_client=>cs_view-popup AND method = `display`.
      result = ls_action-xml.
    ENDLOOP.

  ENDMETHOD.

  METHOD popup_destroyed.

    DATA temp1 LIKE sy-subrc.
    DATA temp3 TYPE xsdboolean.
    READ TABLE mo_action->ms_next-t_action_front WITH KEY slot = /z2ui5/if_client=>cs_view-popup method = `destroy` TRANSPORTING NO FIELDS.
    temp1 = sy-subrc.

    temp3 = boolc( temp1 = 0 ).
    result = temp3.

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_popup_result DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA mo_action TYPE REF TO /z2ui5/cl_ui5_action.

    METHODS roundtrip
      IMPORTING
        io_app   TYPE REF TO /z2ui5/if_app
        iv_event TYPE string
        it_arg   TYPE string_table OPTIONAL.

    METHODS test_initial_not_confirmed FOR TESTING RAISING cx_static_check.
    METHODS test_confirmed             FOR TESTING RAISING cx_static_check.
    METHODS test_cancelled             FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_popup_result IMPLEMENTATION.

  METHOD roundtrip.

    " a roundtrip with an event, after the first one - as the button press
    " of the user
    DATA temp3 TYPE REF TO /z2ui5/cl_ui5_handler.
    DATA temp2 TYPE REF TO /z2ui5/cl_ui5_client.
    CREATE OBJECT temp3 TYPE /z2ui5/cl_ui5_handler EXPORTING VAL = ``.
    CREATE OBJECT mo_action EXPORTING VAL = temp3.
    mo_action->mo_app->mo_app = io_app.
    mo_action->mo_app->mv_check_initialized = abap_true.
    mo_action->ms_actual-event = iv_event.
    mo_action->ms_actual-t_event_arg = it_arg.

    CREATE OBJECT temp2 TYPE /z2ui5/cl_ui5_client EXPORTING ACTION = mo_action.
    io_app->main( temp2 ).

  ENDMETHOD.

  METHOD test_initial_not_confirmed.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    DATA temp3 TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    DATA li_result LIKE temp3.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory( `text` ).

    temp3 ?= lo_pop.

    li_result = temp3.

    cl_abap_unit_assert=>assert_false( li_result->check_confirmed( ) ).

  ENDMETHOD.

  METHOD test_confirmed.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    DATA temp4 TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    DATA li_result LIKE temp4.
    DATA temp5 TYPE REF TO string.
    DATA lr_value LIKE temp5.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory( `text` ).
    roundtrip( io_app   = lo_pop
               iv_event = `BUTTON_TEXTAREA_CONFIRM` ).

    temp4 ?= lo_pop.

    li_result = temp4.

    cl_abap_unit_assert=>assert_true( li_result->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `text`
                                        act = li_result->value_string( ) ).

    temp5 ?= li_result->value( ).

    lr_value = temp5.
    cl_abap_unit_assert=>assert_equals( exp = `text`
                                        act = lr_value->* ).

  ENDMETHOD.

  METHOD test_cancelled.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    DATA temp6 TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    DATA li_result LIKE temp6.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory( `text` ).
    roundtrip( io_app   = lo_pop
               iv_event = `BUTTON_TEXTAREA_CANCEL` ).

    temp6 ?= lo_pop.

    li_result = temp6.

    cl_abap_unit_assert=>assert_false( li_result->check_confirmed( ) ).

  ENDMETHOD.

ENDCLASS.



CLASS ltcl_ai DEFINITION DEFERRED.
CLASS /z2ui5/cl_utk_pop_textedit DEFINITION LOCAL FRIENDS ltcl_ai.
CLASS ltcl_ai DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA mo_answer TYPE REF TO ltcl_ai_answer.

    METHODS setup.
    METHODS teardown.
    METHODS create
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_pop_textedit.

    METHODS off_without_config  FOR TESTING RAISING cx_static_check.
    METHODS off_when_read_only  FOR TESTING RAISING cx_static_check.
    METHODS improve_and_undo    FOR TESTING RAISING cx_static_check.
    METHODS translate_language  FOR TESTING RAISING cx_static_check.
    METHODS no_text             FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_ai IMPLEMENTATION.

  METHOD setup.

    CREATE OBJECT mo_answer.
    /z2ui5/cl_utk_pop_textedit=>gi_answer_test = mo_answer.

  ENDMETHOD.

  METHOD teardown.

    CLEAR /z2ui5/cl_utk_pop_textedit=>gi_answer_test.

  ENDMETHOD.

  METHOD create.

    result = /z2ui5/cl_utk_pop_textedit=>factory( i_textarea       = `My text`
                                                 i_check_editable = abap_true
                                                 i_answer_class   = `zcl_any`
                                                 i_ai_language    = `German` ).

  ENDMETHOD.

  METHOD off_without_config.

    " without a model and without an answer class the popup is as before
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory( i_textarea       = `My text`
                                                       i_check_editable = abap_true ).
    cl_abap_unit_assert=>assert_false( lo_pop->mv_ai_active ).
    lo_pop->on_ai( /z2ui5/cl_utk_pop_textedit=>cs_event-improve ).
    cl_abap_unit_assert=>assert_equals( exp = `My text`
                                        act = lo_pop->ms_result-text ).
    cl_abap_unit_assert=>assert_initial( mo_answer->mt_received ).

  ENDMETHOD.

  METHOD off_when_read_only.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    lo_pop = /z2ui5/cl_utk_pop_textedit=>factory( i_textarea     = `My text`
                                                       i_answer_class = `zcl_any` ).
    cl_abap_unit_assert=>assert_false( lo_pop->mv_ai_active ).

  ENDMETHOD.

  METHOD improve_and_undo.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    FIELD-SYMBOLS <temp1> LIKE LINE OF mo_answer->mt_received.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp3> LIKE LINE OF mo_answer->mt_received.
    DATA temp4 LIKE sy-tabix.
    lo_pop = create( ).
    cl_abap_unit_assert=>assert_true( lo_pop->mv_ai_active ).
    lo_pop->on_ai( /z2ui5/cl_utk_pop_textedit=>cs_event-improve ).
    cl_abap_unit_assert=>assert_equals( exp = `Better text`
                                        act = lo_pop->ms_result-text ).
    temp2 = sy-tabix.
    READ TABLE mo_answer->mt_received INDEX 2 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `My text`
                                        act = <temp1>-content ).
    temp4 = sy-tabix.
    READ TABLE mo_answer->mt_received INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `system`
                                        act = <temp3>-role ).

    lo_pop->on_ai( /z2ui5/cl_utk_pop_textedit=>cs_event-undo ).
    cl_abap_unit_assert=>assert_equals( exp = `My text`
                                        act = lo_pop->ms_result-text ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mv_text_before ).

  ENDMETHOD.

  METHOD translate_language.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    FIELD-SYMBOLS <temp5> LIKE LINE OF mo_answer->mt_received.
    DATA temp6 LIKE sy-tabix.
    lo_pop = create( ).
    lo_pop->on_ai( /z2ui5/cl_utk_pop_textedit=>cs_event-translate ).
    temp6 = sy-tabix.
    READ TABLE mo_answer->mt_received INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_char_cp( act = <temp5>-content
                                         exp = `*into German*` ).

  ENDMETHOD.

  METHOD no_text.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_textedit.
    lo_pop = create( ).
    CLEAR lo_pop->ms_result-text.
    lo_pop->on_ai( /z2ui5/cl_utk_pop_textedit=>cs_event-shorten ).
    cl_abap_unit_assert=>assert_not_initial( lo_pop->mv_ai_info ).
    cl_abap_unit_assert=>assert_initial( mo_answer->mt_received ).

  ENDMETHOD.

ENDCLASS.
