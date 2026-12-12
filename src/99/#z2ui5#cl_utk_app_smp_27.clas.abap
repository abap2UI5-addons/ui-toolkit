"! Sample: z2ui5_cl_utk_pop_chat - Chat
CLASS /z2ui5/cl_utk_app_smp_27 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.
    INTERFACES /z2ui5/if_utk_pop_chat.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_27 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
      " true only on the way back from the popup - not on the first start
      " or on a restore, where get_app_prev( ) is no popup
      IF client->check_on_nav_back( ) IS NOT INITIAL.
        on_navigation( ).
      ENDIF.
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.


  METHOD on_event.

    CASE client->get( )-event.
      WHEN `POPUP`.
        " no model needed: this sample answers itself (z2ui5_if_utk_pop_chat~answer);
        " pass i_config instead to ask a language model through z2ui5_cl_utk_util_ai
        client->nav_app_call( /z2ui5/cl_utk_pop_chat=>factory( i_answer_class = substring_after( val = cl_abap_classdescr=>get_class_name( me )
                                                                                   sub = `\CLASS=` )
                                                              i_greeting     = `Hello - I repeat what you write.` ) ).
    ENDCASE.

  ENDMETHOD.


  METHOD on_navigation.

    DATA popup TYPE REF TO /z2ui5/cl_utk_pop_chat.
    DATA messages TYPE REF TO /z2ui5/cl_utk_util_ai=>ty_t_message.

    popup ?= client->get_app_prev( ).
    IF popup->check_confirmed( ) = abap_false.
      client->message_toast_display( `Cancelled` ).
      RETURN.
    ENDIF.
    messages ?= popup->value( ).
    client->message_toast_display( |The conversation had { lines( messages->* ) } message(s)| ).

  ENDMETHOD.


  METHOD /z2ui5/if_utk_pop_chat~answer.

    " the last message is the user's
    DATA lv_count TYPE i.
      FIELD-SYMBOLS <temp1> LIKE LINE OF messages.
      DATA temp2 LIKE sy-tabix.
    lv_count = lines( messages ).
    IF lv_count > 0.
      temp2 = sy-tabix.
      READ TABLE messages INDEX lv_count ASSIGNING <temp1>.
      sy-tabix = temp2.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result = |You wrote: { <temp1>-content }|.
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.

    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Popup Chat`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin`
        )->tag( `Button`
            )->a( n = `text`  v = `Open Popup...`
            )->a( n = `press` v = client->_event( `POPUP` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
