"! A text to read or edit. With i_ai_config (or i_answer_class) the user
"! gets assistance from a language model above the text: improve, shorten,
"! translate - each replaces the text, Undo brings back the one before.
"! Without either the popup is what it always was. The text goes to the
"! model only when the user presses one of the buttons.
CLASS /z2ui5/cl_utk_pop_textedit DEFINITION PUBLIC.

  PUBLIC SECTION.
    " abap2ui5lint-disable unbound-public-attribute -- a popup's attributes are its interface to the app that called it, which reads them once the popup returns
    INTERFACES /z2ui5/if_app.
    " check_confirmed( ) - OK pressed; value( ) - REF TO string, the text
    " (ms_result-text); value_string( ) - the same text
    "! abap_true when the user confirmed the popup - OK, Save, a chosen row,
    "! an option, a transport; abap_false when cancelled or closed without a
    "! choice. A popup that only shows something returns abap_true
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! a reference to the popup's own attribute that holds its value, typed
    "! as said above - unbound for a popup without a value
    METHODS value
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! the value as text, for a popup with a single value - else empty
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS factory
      IMPORTING
        i_stretch_active TYPE abap_bool DEFAULT abap_true
        i_textarea       TYPE string    OPTIONAL
        i_title          TYPE string    DEFAULT `Editor`
        i_check_editable TYPE abap_bool DEFAULT abap_false
        i_ai_config      TYPE /z2ui5/cl_utk_util_ai=>ty_s_config OPTIONAL
        i_answer_class   TYPE clike OPTIONAL
        i_ai_language    TYPE string DEFAULT `English`
          PREFERRED PARAMETER i_textarea
      RETURNING
        VALUE(r_result)  TYPE REF TO /z2ui5/cl_utk_pop_textedit.

    DATA mv_stretch_active TYPE abap_bool.
    DATA mv_title          TYPE string.
    DATA mv_check_editable TYPE abap_bool.

    TYPES:
      BEGIN OF ty_s_result,
        text            TYPE string,
        check_confirmed TYPE abap_bool,
      END OF ty_s_result.

    DATA ms_result TYPE ty_s_result.

    CONSTANTS:
      BEGIN OF cs_event,
        improve   TYPE string VALUE `TEXT_AI_IMPROVE`,
        shorten   TYPE string VALUE `TEXT_AI_SHORTEN`,
        translate TYPE string VALUE `TEXT_AI_TRANSLATE`,
        undo      TYPE string VALUE `TEXT_AI_UNDO`,
      END OF cs_event.

    "! the assistance is offered: a model or an answer class was given and
    "! the text is editable
    DATA mv_ai_active    TYPE abap_bool.
    "! the language translate translates into
    DATA mv_ai_language  TYPE string.
    "! a message above the text where the assistance failed
    DATA mv_ai_info      TYPE string.
    "! the text before the last assistance - Undo is offered while it is set
    DATA mv_text_before  TYPE string.

    METHODS display.

    METHODS result
      RETURNING
        VALUE(result) TYPE ty_s_result.
    " abap2ui5lint-enable unbound-public-attribute

  PROTECTED SECTION.
    DATA client       TYPE REF TO /z2ui5/if_client.
    DATA ms_ai_config TYPE /z2ui5/cl_utk_util_ai=>ty_s_config.
    DATA answer_class TYPE string.

    "! the instruction of an assistance button, sent with the text
    METHODS ai_instruction
      IMPORTING
        iv_event      TYPE string
      RETURNING
        VALUE(result) TYPE string.
    METHODS on_ai
      IMPORTING
        iv_event TYPE string.

  PRIVATE SECTION.
    "! a unit test puts its answers here
    CLASS-DATA gi_answer_test TYPE REF TO /z2ui5/if_utk_pop_chat.

ENDCLASS.


CLASS /z2ui5/cl_utk_pop_textedit IMPLEMENTATION.

  METHOD factory.
    DATA temp1 TYPE xsdboolean.

    CREATE OBJECT r_result.
    r_result->mv_stretch_active = i_stretch_active.
    r_result->ms_result-text = i_textarea.
    r_result->mv_title          = i_title.
    r_result->mv_check_editable = i_check_editable.
    r_result->ms_ai_config      = i_ai_config.
    r_result->answer_class      = to_upper( i_answer_class ).
    r_result->mv_ai_language    = i_ai_language.
    temp1 = boolc( i_check_editable = abap_true
AND ( i_ai_config-provider IS NOT INITIAL OR i_answer_class IS NOT INITIAL ) ).
    r_result->mv_ai_active      = temp1.

  ENDMETHOD.

  METHOD ai_instruction.

    CASE iv_event.
      WHEN cs_event-improve.
        result = `Improve the wording, spelling and grammar of the text below. Keep its meaning, its language and its format.`.
      WHEN cs_event-shorten.
        result = `Shorten the text below to about half its length. Keep the facts, its language and its format.`.
      WHEN cs_event-translate.
        result = |Translate the text below into { mv_ai_language }. Keep its format.|.
    ENDCASE.
    result = |{ result } Answer with the text only, without any remark before or after it.|.

  ENDMETHOD.

  METHOD on_ai.

    DATA lt_message TYPE /z2ui5/cl_utk_util_ai=>ty_t_message.
    DATA ls_message TYPE /z2ui5/cl_utk_util_ai=>ty_s_message.
    DATA ls_answer  TYPE /z2ui5/cl_utk_util_ai=>ty_s_answer.
    DATA li_answer  TYPE REF TO /z2ui5/if_utk_pop_chat.
    DATA lv_text    TYPE string.
    DATA lx_error   TYPE REF TO cx_root.

    CLEAR mv_ai_info.
    IF mv_ai_active = abap_false.
      RETURN.
    ENDIF.
    IF iv_event = cs_event-undo.
      ms_result-text = mv_text_before.
      CLEAR mv_text_before.
      RETURN.
    ENDIF.
    IF ms_result-text IS INITIAL.
      mv_ai_info = `There is no text yet.`.
      RETURN.
    ENDIF.

    ls_message-role    = /z2ui5/cl_utk_util_ai=>cs_role-system.
    ls_message-content = ai_instruction( iv_event ).
    INSERT ls_message INTO TABLE lt_message.
    ls_message-role    = /z2ui5/cl_utk_util_ai=>cs_role-user.
    ls_message-content = ms_result-text.
    INSERT ls_message INTO TABLE lt_message.

    TRY.
        IF gi_answer_test IS BOUND.
          lv_text = gi_answer_test->answer( lt_message ).
        ELSEIF answer_class IS NOT INITIAL.
          CREATE OBJECT li_answer TYPE (answer_class).
          lv_text = li_answer->answer( lt_message ).
        ELSE.
          ls_answer = /z2ui5/cl_utk_util_ai=>chat( messages = lt_message
                                                  config   = ms_ai_config ).
          IF ls_answer-refused = abap_true.
            mv_ai_info = `The model declined to answer.`.
            RETURN.
          ENDIF.
          lv_text = ls_answer-text.
        ENDIF.
      CATCH cx_root INTO lx_error.
        mv_ai_info = lx_error->get_text( ).
        RETURN.
    ENDTRY.

    IF lv_text IS INITIAL.
      mv_ai_info = `No text came back.`.
      RETURN.
    ENDIF.
    mv_text_before = ms_result-text.
    ms_result-text = lv_text.

  ENDMETHOD.

  METHOD display.

    DATA popup TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp2 TYPE xsdboolean.
    DATA temp1 TYPE xsdboolean.
    temp2 = boolc( mv_ai_info IS NOT INITIAL ).
    temp1 = boolc( mv_text_before IS NOT INITIAL ).
    popup = /z2ui5/cl_ui5_view_builder=>factory(
                      )->ele( n = `FragmentDefinition` ns = `core`
                      )->a( n = `xmlns` v = `sap.m`
                      )->a( n = `xmlns:core` v = `sap.ui.core`
                      )->ele( `Dialog`
                      )->a( n = `afterClose` v = client->_event( `BUTTON_TEXTAREA_CANCEL` )
                      )->a( n = `stretch` b = mv_stretch_active
                      )->a( n = `title` t = mv_title
                      )->a( n = `icon` v = `sap-icon://edit`
                      )->ele( `content`
                      )->ele( `VBox`
                      )->a( n = `visible` b = mv_ai_active
                      )->a( n = `class` v = `sapUiTinyMargin`
                      )->tag( `MessageStrip`
                      )->a( n = `text` t = mv_ai_info
                      )->a( n = `type` v = `Error`
                      )->a( n = `visible` b = temp2
                      )->ele( `HBox`
                      )->a( n = `wrap` v = `Wrap`
                      )->tag( `Button`
                      )->a( n = `text` v = `Improve`
                      )->a( n = `icon` v = `sap-icon://edit`
                      )->a( n = `press` v = client->_event( cs_event-improve )
                      )->tag( `Button`
                      )->a( n = `text` v = `Shorten`
                      )->a( n = `icon` v = `sap-icon://collapse`
                      )->a( n = `press` v = client->_event( cs_event-shorten )
                      )->tag( `Button`
                      )->a( n = `text` t = |Translate into { mv_ai_language }|
                      )->a( n = `icon` v = `sap-icon://globe`
                      )->a( n = `press` v = client->_event( cs_event-translate )
                      )->tag( `Button`
                      )->a( n = `text` v = `Undo`
                      )->a( n = `icon` v = `sap-icon://undo`
                      )->a( n = `visible` b = temp1
                      )->a( n = `press` v = client->_event( cs_event-undo )
                      )->end(
                      )->end(
                      )->tag( `TextArea`
                      )->a( n = `growing` b = abap_true
                      )->a( n = `editable` b = mv_check_editable
                      )->a( n = `value` v = client->_bind( ms_result-text )
                      )->end(
                      )->ele( `buttons`
                      )->tag( `Button`
                      )->a( n = `text` v = `Cancel`
                      )->a( n = `press` v = client->_event( `BUTTON_TEXTAREA_CANCEL` )
                      )->tag( `Button`
                      )->a( n = `text` v = `Confirm`
                      )->a( n = `press` v = client->_event( `BUTTON_TEXTAREA_CONFIRM` )
                      )->a( n = `type` v = `Emphasized` ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " a restored draft (browser Forward, a reload): the popup went with
      " the page - show it again
      display( ).
      RETURN.
    ENDIF.

    CASE client->get( )-event.
      WHEN cs_event-improve OR cs_event-shorten OR cs_event-translate OR cs_event-undo.
        on_ai( client->get( )-event ).
        display( ).

      WHEN `BUTTON_TEXTAREA_CONFIRM`.
        ms_result-check_confirmed = abap_true.
        client->popup_destroy( ).
        client->nav_app_leave( ).

      WHEN `BUTTON_TEXTAREA_CANCEL`.
        client->popup_destroy( ).
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD result.
    result = ms_result.
  ENDMETHOD.

  METHOD check_confirmed.

    result = ms_result-check_confirmed.

  ENDMETHOD.

  METHOD value.

    GET REFERENCE OF ms_result-text INTO result.

  ENDMETHOD.

  METHOD value_string.

    result = ms_result-text.

  ENDMETHOD.

ENDCLASS.
