"! A chat with a language model - as a popup, or embedded in a page beside
"! the data it is about.
"!   DATA(ls_config) = z2ui5_cl_utk_util_ai=>config_default( z2ui5_cl_utk_util_ai=>cs_provider-anthropic ).
"!   ls_config-destination = `ZANTHROPIC`.
"!   ls_config-system      = `You answer questions about purchase orders.`.
"!   client->nav_app_call( z2ui5_cl_utk_pop_chat=>factory( i_config = ls_config ) ).
"! The answers come from z2ui5_cl_utk_util_ai, or from a class of the app
"! (i_answer_class, z2ui5_if_utk_pop_chat) that decides what goes to a
"! model. What the user types leaves the system: offer the chat only where
"! that is allowed. An answer is shown as text - never run.
"!
"! One answer per roundtrip, no streaming: a long answer shows when it is
"! complete.
CLASS /z2ui5/cl_utk_pop_chat DEFINITION PUBLIC.

  PUBLIC SECTION.
    " abap2ui5lint-disable unbound-public-attribute -- a popup's attributes are its interface to the app that called it, which reads them once the popup returns
    INTERFACES /z2ui5/if_app.
    " check_confirmed( ) - at least one answer came; value( ) - REF TO
    " z2ui5_cl_utk_util_ai=>ty_t_message, the conversation (mt_message);
    " value_string( ) - the last answer
    "! abap_true when at least one answer came
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.
    "! a reference to the conversation, z2ui5_cl_utk_util_ai=>ty_t_message
    METHODS value
      RETURNING
        VALUE(result) TYPE REF TO data.
    "! the last answer
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.

    CONSTANTS:
      BEGIN OF cs_event,
        send  TYPE string VALUE `CHAT_SEND`,
        clear TYPE string VALUE `CHAT_CLEAR`,
        close TYPE string VALUE `CHAT_CLOSE`,
      END OF cs_event.

    TYPES:
      BEGIN OF ty_s_row,
        sender TYPE string,
        icon   TYPE string,
        text   TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    "! @parameter i_config       | the model - z2ui5_cl_utk_util_ai=>config_default( )
    "!                            and a destination; config-system is the system text
    "! @parameter i_answer_class | a class that implements z2ui5_if_utk_pop_chat
    "!                            and answers instead
    "! @parameter i_greeting     | shown as the first message of the assistant
    CLASS-METHODS factory
      IMPORTING
        i_config        TYPE /z2ui5/cl_utk_util_ai=>ty_s_config OPTIONAL
        i_answer_class  TYPE clike OPTIONAL
        i_title         TYPE string DEFAULT `Assistant`
        i_greeting      TYPE string OPTIONAL
      RETURNING
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_pop_chat.

    "! the input field
    DATA mv_input TYPE string.
    "! the conversation as shown
    DATA mt_row   TYPE ty_t_row.
    "! a message above the conversation where an answer failed
    DATA mv_info  TYPE string.

    " embedded mode: with mo_parent_view set by the host, the chat renders
    " into the host's page - no popup, no Close, no nav_app_leave( )
    "! embedded mode: set by the host before main( ) - the node the app appends
    "! its content to; unbound, the app is a popup
    DATA mo_parent_view  TYPE REF TO /z2ui5/cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- the host sets it before every main( )
    "! set by the app: the host must display its view again - the host
    "! clears it after reading it
    DATA mv_view_display TYPE abap_bool.

  PROTECTED SECTION.
    DATA client         TYPE REF TO /z2ui5/if_client.
    DATA title          TYPE string.
    DATA ms_config      TYPE /z2ui5/cl_utk_util_ai=>ty_s_config.
    DATA answer_class   TYPE string.
    DATA greeting       TYPE string.
    "! the conversation as it goes to the model - the greeting is not part of it
    DATA mt_message     TYPE /z2ui5/cl_utk_util_ai=>ty_t_message.
    DATA mv_last_answer TYPE string.

    METHODS on_send.
    METHODS on_clear.
    METHODS rows_build.
    METHODS answer_get
      RETURNING
        VALUE(result) TYPE string.
    METHODS display.
    METHODS render_content
      IMPORTING
        io_parent TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PRIVATE SECTION.
    "! a unit test puts its answers here - no class of the test can be
    "! created by name
    CLASS-DATA gi_answer_test TYPE REF TO /z2ui5/if_utk_pop_chat.

ENDCLASS.


CLASS /z2ui5/cl_utk_pop_chat IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT r_result.
    r_result->title        = i_title.
    r_result->ms_config    = i_config.
    r_result->answer_class = to_upper( i_answer_class ).
    r_result->greeting     = i_greeting.
    r_result->rows_build( ).

  ENDMETHOD.

  METHOD answer_get.

    DATA li_answer TYPE REF TO /z2ui5/if_utk_pop_chat.
    DATA ls_answer TYPE /z2ui5/cl_utk_util_ai=>ty_s_answer.
    DATA lx_error  TYPE REF TO cx_root.

    IF gi_answer_test IS BOUND.
      result = gi_answer_test->answer( mt_message ).
      RETURN.
    ENDIF.

    IF answer_class IS NOT INITIAL.
      TRY.
          CREATE OBJECT li_answer TYPE (answer_class).
        CATCH cx_root INTO lx_error.
          RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
            EXPORTING
              val      = |{ answer_class } gives no answers (z2ui5_if_utk_pop_chat)|
              previous = lx_error.
      ENDTRY.
      result = li_answer->answer( mt_message ).
      RETURN.
    ENDIF.

    ls_answer = /z2ui5/cl_utk_util_ai=>chat( messages = mt_message
                                            config   = ms_config ).
    IF ls_answer-refused = abap_true.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING
          val = `The model declined to answer.`.
    ENDIF.
    result = ls_answer-text.

  ENDMETHOD.

  METHOD on_send.

    DATA ls_message TYPE /z2ui5/cl_utk_util_ai=>ty_s_message.
    DATA lv_answer  TYPE string.
    DATA lx_error   TYPE REF TO cx_root.

    CLEAR mv_info.
    IF mv_input IS INITIAL.
      RETURN.
    ENDIF.

    ls_message-role    = /z2ui5/cl_utk_util_ai=>cs_role-user.
    ls_message-content = mv_input.
    INSERT ls_message INTO TABLE mt_message.
    CLEAR mv_input.

    TRY.
        lv_answer = answer_get( ).
        ls_message-role    = /z2ui5/cl_utk_util_ai=>cs_role-assistant.
        ls_message-content = lv_answer.
        INSERT ls_message INTO TABLE mt_message.
        mv_last_answer = lv_answer.
      CATCH cx_root INTO lx_error.
        " the question stays, so the user can send again
        mv_info = lx_error->get_text( ).
    ENDTRY.
    rows_build( ).

  ENDMETHOD.

  METHOD on_clear.

    CLEAR: mt_message, mv_input, mv_info, mv_last_answer.
    rows_build( ).

  ENDMETHOD.

  METHOD rows_build.

    DATA ls_message TYPE /z2ui5/cl_utk_util_ai=>ty_s_message.
    DATA ls_row     TYPE ty_s_row.

    CLEAR mt_row.
    IF greeting IS NOT INITIAL.
      ls_row-sender = `Assistant`.
      ls_row-icon   = `sap-icon://discussion-2`.
      ls_row-text   = greeting.
      INSERT ls_row INTO TABLE mt_row.
    ENDIF.
    LOOP AT mt_message INTO ls_message WHERE role <> /z2ui5/cl_utk_util_ai=>cs_role-system.
      IF ls_message-role = /z2ui5/cl_utk_util_ai=>cs_role-user.
        ls_row-sender = `You`.
        ls_row-icon   = `sap-icon://person-placeholder`.
      ELSE.
        ls_row-sender = `Assistant`.
        ls_row-icon   = `sap-icon://discussion-2`.
      ENDIF.
      ls_row-text = ls_message-content.
      INSERT ls_row INTO TABLE mt_row.
    ENDLOOP.

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    DATA lv_event TYPE string.

    me->client = client.
    lv_event = client->get( )-event.

    IF mo_parent_view IS BOUND.
      CASE lv_event.
        WHEN cs_event-send.
          on_send( ).
          mv_view_display = abap_true.
        WHEN cs_event-clear.
          on_clear( ).
          mv_view_display = abap_true.
      ENDCASE.
      display( ).
      RETURN.
    ENDIF.

    IF client->check_on_init( ) IS NOT INITIAL.
      display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      display( ).
      RETURN.
    ENDIF.

    CASE lv_event.
      WHEN cs_event-send.
        on_send( ).
        display( ).
      WHEN cs_event-clear.
        on_clear( ).
        display( ).
      WHEN cs_event-close.
        client->popup_destroy( ).
        client->nav_app_leave( ).
    ENDCASE.

  ENDMETHOD.

  METHOD display.

    DATA popup  TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA dialog TYPE REF TO /z2ui5/cl_ui5_view_builder.

    IF mo_parent_view IS BOUND.
      render_content( mo_parent_view ).
      RETURN.
    ENDIF.

    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core` ).

    dialog = popup->ele( `Dialog`
        )->a( n = `title`         t = title
        )->a( n = `icon`          v = `sap-icon://discussion`
        )->a( n = `contentWidth`  v = `40rem`
        )->a( n = `contentHeight` v = `70%`
        )->a( n = `afterClose`    v = client->_event( cs_event-close ) ).

    render_content( dialog->ele( `content` ) ).

    dialog->ele( `buttons`
        )->tag( `Button`
            )->a( n = `text`  v = `New Conversation`
            )->a( n = `icon`  v = `sap-icon://refresh`
            )->a( n = `press` v = client->_event( cs_event-clear )
        )->tag( `Button`
            )->a( n = `text`  v = `Close`
            )->a( n = `press` v = client->_event( cs_event-close ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD render_content.

    DATA content TYPE REF TO /z2ui5/cl_ui5_view_builder.

    content = io_parent->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_info IS NOT INITIAL.
      content->tag( `MessageStrip`
          )->a( n = `text`     t = mv_info
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` v = `true`
          )->a( n = `class`    v = `sapUiSmallMarginBottom` ).
    ENDIF.

    content->ele( `List`
        )->a( n = `noDataText` v = `Ask a question below.`
        )->a( n = `items`      v = client->_bind( mt_row )
        )->ele( `items`
            )->tag( `FeedListItem`
                )->a( n = `sender`             v = `{SENDER}`
                )->a( n = `icon`               v = `{ICON}`
                )->a( n = `text`               v = `{TEXT}`
                )->a( n = `senderActive`       v = `false`
                )->a( n = `iconActive`         v = `false`
                )->a( n = `convertLinksToAnchorTags` v = `None` ).

    content->ele( `HBox`
        )->a( n = `alignItems` v = `End`
        )->a( n = `class`      v = `sapUiSmallMarginTop`
        )->ele( `TextArea`
            )->a( n = `value`       v = client->_bind( mv_input )
            )->a( n = `rows`        v = `3`
            )->a( n = `width`       v = `100%`
            )->a( n = `placeholder` v = `Your question`
            )->ele( `layoutData`
                )->tag( `FlexItemData`
                    )->a( n = `growFactor` v = `1`
            )->end(
        )->end(
        )->tag( `Button`
            )->a( n = `text`  v = `Send`
            )->a( n = `icon`  v = `sap-icon://paper-plane`
            )->a( n = `type`  v = `Emphasized`
            )->a( n = `class` v = `sapUiTinyMarginBegin`
            )->a( n = `press` v = client->_event( cs_event-send ) ).

  ENDMETHOD.

  METHOD check_confirmed.

    DATA temp1 TYPE xsdboolean.
    temp1 = boolc( mv_last_answer IS NOT INITIAL ).
    result = temp1.

  ENDMETHOD.

  METHOD value.

    GET REFERENCE OF mt_message INTO result.

  ENDMETHOD.

  METHOD value_string.

    result = mv_last_answer.

  ENDMETHOD.

ENDCLASS.
