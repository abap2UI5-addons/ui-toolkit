"! Send as mail: recipient, copy, subject and text, the files the caller
"! hands over as attachments - the "Send" dialog of SAP GUI lists.
"!   client->nav_app_call( z2ui5_cl_utk_pop_mail=>factory( i_subject     = `Open items`
"!                                                        i_body        = lv_text
"!                                                        i_attachments = lt_files ) ).
"! The mail goes out through z2ui5_cl_utk_util_context=>mail_send (SAPconnect
"! on Standard ABAP, the mail API on ABAP Cloud). The recipient is what the
"! user types: an app that may send only to certain addresses does not offer
"! the popup, or prefills the recipient and checks it after the popup returns.
CLASS /z2ui5/cl_utk_pop_mail DEFINITION PUBLIC.

  PUBLIC SECTION.
    " abap2ui5lint-disable unbound-public-attribute -- a popup's attributes are its interface to the app that called it, which reads them once the popup returns
    INTERFACES /z2ui5/if_app.
    " check_confirmed( ) - the mail was sent; value( ) - REF TO ty_s_mail,
    " what was sent (ms_mail); value_string( ) - the recipients
    "! abap_true when the mail was handed over to the mail system
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.
    "! a reference to the mail as sent, ty_s_mail
    METHODS value
      RETURNING
        VALUE(result) TYPE REF TO data.
    "! the recipients
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.

    CONSTANTS:
      BEGIN OF cs_event,
        send   TYPE string VALUE `MAIL_SEND`,
        cancel TYPE string VALUE `MAIL_CANCEL`,
      END OF cs_event.

    TYPES:
      BEGIN OF ty_s_mail,
        to      TYPE string,
        cc      TYPE string,
        subject TYPE string,
        body    TYPE string,
      END OF ty_s_mail.

    TYPES:
      BEGIN OF ty_s_name,
        name TYPE string,
      END OF ty_s_name.
    TYPES ty_t_name TYPE STANDARD TABLE OF ty_s_name WITH DEFAULT KEY.

    "! @parameter i_html        | the body is HTML - the popup then shows it
    "!                           read-only, the user changes recipient and
    "!                           subject only
    "! @parameter i_attachments | files sent along; the user sees their names
    CLASS-METHODS factory
      IMPORTING
        i_to            TYPE string OPTIONAL
        i_cc            TYPE string OPTIONAL
        i_subject       TYPE string OPTIONAL
        i_body          TYPE string OPTIONAL
        i_html          TYPE abap_bool DEFAULT abap_false
        i_attachments   TYPE /z2ui5/cl_utk_util_context=>ty_t_mail_attachment OPTIONAL
        i_title         TYPE string DEFAULT `Send as Mail`
      RETURNING
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_pop_mail.

    "! the fields the user edits
    DATA ms_mail TYPE ty_s_mail.
    "! the names of the attachments, shown below the text
    DATA mt_name TYPE ty_t_name.
    "! a message above the fields, and its sap.ui.core.MessageType
    DATA mv_info      TYPE string.
    DATA mv_info_type TYPE string.

  PROTECTED SECTION.
    DATA client         TYPE REF TO /z2ui5/if_client.
    DATA title          TYPE string.
    DATA html           TYPE abap_bool.
    DATA mt_attachment  TYPE /z2ui5/cl_utk_util_context=>ty_t_mail_attachment.
    DATA mv_sent        TYPE abap_bool.

    METHODS display.
    METHODS on_send.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_pop_mail IMPLEMENTATION.

  METHOD factory.

    DATA ls_attachment TYPE /z2ui5/cl_utk_util_context=>ty_s_mail_attachment.
    DATA ls_name       TYPE ty_s_name.

    CREATE OBJECT r_result.
    r_result->title           = i_title.
    r_result->html            = i_html.
    r_result->ms_mail-to      = i_to.
    r_result->ms_mail-cc      = i_cc.
    r_result->ms_mail-subject = i_subject.
    r_result->ms_mail-body    = i_body.
    r_result->mt_attachment   = i_attachments.
    LOOP AT i_attachments INTO ls_attachment.
      ls_name-name = ls_attachment-name.
      INSERT ls_name INTO TABLE r_result->mt_name.
    ENDLOOP.

  ENDMETHOD.

  METHOD on_send.

    DATA lx_error TYPE REF TO cx_root.

    CLEAR mv_info.
    IF ms_mail-to IS INITIAL.
      mv_info      = `Enter a recipient.`.
      mv_info_type = `Warning`.
      RETURN.
    ENDIF.
    IF ms_mail-subject IS INITIAL.
      mv_info      = `Enter a subject.`.
      mv_info_type = `Warning`.
      RETURN.
    ENDIF.

    TRY.
        mv_sent = /z2ui5/cl_utk_util_context=>mail_send( to          = ms_mail-to
                                                        cc          = ms_mail-cc
                                                        subject     = ms_mail-subject
                                                        body        = ms_mail-body
                                                        html        = html
                                                        attachments = mt_attachment ).
        IF mv_sent = abap_false.
          mv_info      = `The mail system did not accept the mail.`.
          mv_info_type = `Error`.
        ENDIF.
      CATCH cx_root INTO lx_error.
        mv_info      = lx_error->get_text( ).
        mv_info_type = `Error`.
    ENDTRY.

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      display( ).
      RETURN.
    ENDIF.

    CASE client->get( )-event.
      WHEN cs_event-send.
        on_send( ).
        IF mv_sent = abap_true.
          client->popup_destroy( ).
          client->nav_app_leave( ).
        ELSE.
          display( ).
        ENDIF.
      WHEN cs_event-cancel.
        client->popup_destroy( ).
        client->nav_app_leave( ).
    ENDCASE.

  ENDMETHOD.

  METHOD display.

    DATA popup  TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA dialog TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA form   TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp1 TYPE xsdboolean.

    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core` ).

    dialog = popup->ele( `Dialog`
        )->a( n = `title`        t = title
        )->a( n = `icon`         v = `sap-icon://email`
        )->a( n = `contentWidth` v = `40rem`
        )->a( n = `afterClose`   v = client->_event( cs_event-cancel ) ).

    form = dialog->ele( `content`
        )->ele( `VBox`
            )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_info IS NOT INITIAL.
      form->tag( `MessageStrip`
          )->a( n = `text`     t = mv_info
          )->a( n = `type`     v = mv_info_type
          )->a( n = `showIcon` v = `true`
          )->a( n = `class`    v = `sapUiSmallMarginBottom` ).
    ENDIF.

    temp1 = boolc( html = abap_false ).
    form->tag( `Label`
            )->a( n = `text`     v = `To`
            )->a( n = `required` v = `true`
        )->tag( `Input`
            )->a( n = `value`       v = client->_bind( ms_mail-to )
            )->a( n = `type`        v = `Email`
            )->a( n = `placeholder` v = `name@example.com; several separated by ;`
        )->tag( `Label`
            )->a( n = `text` v = `Cc`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( ms_mail-cc )
        )->tag( `Label`
            )->a( n = `text`     v = `Subject`
            )->a( n = `required` v = `true`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( ms_mail-subject )
        )->tag( `Label`
            )->a( n = `text` v = `Text`
        )->tag( `TextArea`
            )->a( n = `value`    v = client->_bind( ms_mail-body )
            )->a( n = `rows`     v = `8`
            )->a( n = `width`    v = `100%`
            )->a( n = `editable` b = temp1 ).

    IF mt_name IS NOT INITIAL.
      form->ele( `List`
          )->a( n = `headerText` v = `Attachments`
          )->a( n = `items`      v = client->_bind( mt_name )
          )->ele( `items`
              )->tag( `StandardListItem`
                  )->a( n = `title` v = `{NAME}`
                  )->a( n = `icon`  v = `sap-icon://attachment` ).
    ENDIF.

    dialog->ele( `buttons`
        )->tag( `Button`
            )->a( n = `text`  v = `Cancel`
            )->a( n = `press` v = client->_event( cs_event-cancel )
        )->tag( `Button`
            )->a( n = `text`  v = `Send`
            )->a( n = `icon`  v = `sap-icon://paper-plane`
            )->a( n = `type`  v = `Emphasized`
            )->a( n = `press` v = client->_event( cs_event-send ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD check_confirmed.

    result = mv_sent.

  ENDMETHOD.

  METHOD value.

    GET REFERENCE OF ms_mail INTO result.

  ENDMETHOD.

  METHOD value_string.

    result = ms_mail-to.

  ENDMETHOD.

ENDCLASS.
