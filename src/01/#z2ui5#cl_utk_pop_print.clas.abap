"! Print parameters: output device, copies, print immediately, delete after
"! output and the spool title - the SAP GUI print dialog. The devices come
"! from the system (TSP03D); the user's default device (SU3) is offered
"! first. value( ) is a REF TO ty_s_result, value_string( ) the device's
"! short name, as SUBMIT ... TO SAP-SPOOL and the spool parameters take it.
"!   client->nav_app_call( z2ui5_cl_utk_pop_print=>factory( i_title = `Print Invoice` ) ).
"! Standard ABAP only: ABAP Cloud has no spool, the list stays empty.
CLASS /z2ui5/cl_utk_pop_print DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.
    " check_confirmed( ) - Print pressed; value( ) - REF TO ty_s_result
    " (ms_result); value_string( ) - the device's short name
    "! abap_true when the user confirmed the print parameters
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.
    "! a reference to the print parameters, ty_s_result
    METHODS value
      RETURNING
        VALUE(result) TYPE REF TO data.
    "! the short name of the chosen output device
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.

    CONSTANTS:
      BEGIN OF cs_event,
        confirm TYPE string VALUE `PRINT_CONFIRM`,
        cancel  TYPE string VALUE `PRINT_CANCEL`,
      END OF cs_event.

    TYPES:
      BEGIN OF ty_s_result,
        "! the device's short name (4 characters)
        printer      TYPE string,
        "! the device's long name, as the user chose it
        printer_name TYPE string,
        copies       TYPE i,
        "! print immediately, not only into the spool
        immediately  TYPE abap_bool,
        "! delete the spool request after output
        release      TYPE abap_bool,
        "! the spool request's title
        title        TYPE string,
      END OF ty_s_result.

    TYPES:
      BEGIN OF ty_s_printer,
        key  TYPE string,
        text TYPE string,
        info TYPE string,
      END OF ty_s_printer.
    TYPES ty_t_printer TYPE STANDARD TABLE OF ty_s_printer WITH DEFAULT KEY.

    "! @parameter i_printer     | the device offered first, long or short name -
    "!                            empty: the user's default (SU3)
    "! @parameter i_spool_title | the spool request's title, editable
    "! @parameter i_printers    | the devices to offer instead of all of the
    "!                            system's - KEY the short name, TEXT the long
    "!                            name, INFO the location
    CLASS-METHODS factory
      IMPORTING
        i_printer       TYPE clike OPTIONAL
        i_copies        TYPE i DEFAULT 1
        i_immediately   TYPE abap_bool DEFAULT abap_true
        i_release       TYPE abap_bool DEFAULT abap_true
        i_spool_title   TYPE clike OPTIONAL
        i_title         TYPE string DEFAULT `Print`
        i_printers      TYPE ty_t_printer OPTIONAL
      RETURNING
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_pop_print.

    "! the print parameters, valid when the popup was confirmed
    DATA ms_result TYPE ty_s_result.
    "! what the user edits
    DATA ms_edit   TYPE ty_s_result.
    DATA mt_printer TYPE ty_t_printer.

  PROTECTED SECTION.
    DATA client       TYPE REF TO /z2ui5/if_client.
    DATA title        TYPE string.
    DATA mv_confirmed TYPE abap_bool.

    METHODS display.
    METHODS on_confirm.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_pop_print IMPLEMENTATION.

  METHOD factory.

    DATA lt_device  TYPE /z2ui5/cl_utk_util_context=>ty_t_printer.
    DATA ls_device  TYPE /z2ui5/cl_utk_util_context=>ty_s_printer.
    DATA ls_printer TYPE ty_s_printer.
    DATA lv_printer TYPE string.

    CREATE OBJECT r_result.
    r_result->title = i_title.

    IF i_printers IS NOT INITIAL.
      r_result->mt_printer = i_printers.
    ELSE.
      TRY.
          lt_device = /z2ui5/cl_utk_util_context=>print_get_printers( ).
        CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
          " ABAP Cloud or no access: no devices, the popup says so
      ENDTRY.
      LOOP AT lt_device INTO ls_device.
        ls_printer-key  = ls_device-short_name.
        ls_printer-text = ls_device-name.
        ls_printer-info = ls_device-location.
        INSERT ls_printer INTO TABLE r_result->mt_printer.
      ENDLOOP.
    ENDIF.

    lv_printer = i_printer.
    IF lv_printer IS INITIAL AND i_printers IS INITIAL.
      TRY.
          lv_printer = /z2ui5/cl_utk_util_context=>print_get_default_printer( ).
        CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
          " no default: the first device
      ENDTRY.
    ENDIF.

    " the given device by short or long name, else the first of the list
    LOOP AT r_result->mt_printer INTO ls_printer WHERE key = lv_printer OR text = lv_printer.
      r_result->ms_edit-printer = ls_printer-key.
      EXIT.
    ENDLOOP.
    IF r_result->ms_edit-printer IS INITIAL.
      LOOP AT r_result->mt_printer INTO ls_printer.
        r_result->ms_edit-printer = ls_printer-key.
        EXIT.
      ENDLOOP.
    ENDIF.

    r_result->ms_edit-copies      = i_copies.
    IF r_result->ms_edit-copies < 1.
      r_result->ms_edit-copies = 1.
    ENDIF.
    r_result->ms_edit-immediately = i_immediately.
    r_result->ms_edit-release     = i_release.
    r_result->ms_edit-title       = i_spool_title.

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
      WHEN cs_event-confirm.
        on_confirm( ).
      WHEN cs_event-cancel.
        client->popup_destroy( ).
        client->nav_app_leave( ).
    ENDCASE.

  ENDMETHOD.

  METHOD on_confirm.

    FIELD-SYMBOLS <ls_printer> TYPE ty_s_printer.

    " the device comes from the browser - only one the list offers is taken
    READ TABLE mt_printer WITH KEY key = ms_edit-printer ASSIGNING <ls_printer>.
    IF sy-subrc <> 0 OR ms_edit-printer IS INITIAL.
      client->message_toast_display( `Choose an output device` ).
      RETURN.
    ENDIF.
    IF ms_edit-copies < 1 OR ms_edit-copies > 999.
      client->message_toast_display( `Copies: 1 to 999` ).
      RETURN.
    ENDIF.

    ms_result = ms_edit.
    ms_result-printer_name = <ls_printer>-text.
    " the spool title holds 68 characters
    IF strlen( ms_result-title ) > 68.
      ms_result-title = ms_result-title(68).
    ENDIF.
    mv_confirmed = abap_true.
    client->popup_destroy( ).
    client->nav_app_leave( ).

  ENDMETHOD.

  METHOD display.

    DATA popup  TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA dialog TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA form   TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp3 TYPE string.

    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core`
            )->a( n = `xmlns:f`    v = `sap.ui.layout.form` ).

    dialog = popup->ele( `Dialog`
        )->a( n = `title`        t = title
        )->a( n = `icon`         v = `sap-icon://print`
        )->a( n = `contentWidth` v = `28rem`
        )->a( n = `afterClose`   v = client->_event( cs_event-cancel ) ).
    form = dialog->ele( `content` ).

    IF mt_printer IS INITIAL.
      form->tag( `MessageStrip`
          )->a( n = `text`  v = `No output devices are available on this system.`
          )->a( n = `type`  v = `Warning`
          )->a( n = `class` v = `sapUiSmallMargin` ).
    ENDIF.

    form->ele( n = `SimpleForm` ns = `f`
            )->a( n = `editable` v = `true`
            )->a( n = `layout`   v = `ResponsiveGridLayout`
            )->tag( `Label`
                )->a( n = `text` v = `Output Device`
            )->ele( `Select`
                )->a( n = `selectedKey`         v = client->_bind( ms_edit-printer )
                )->a( n = `items`               v = client->_bind( mt_printer )
                )->a( n = `showSecondaryValues` v = `true`
                )->a( n = `forceSelection`      v = `false`
                )->a( n = `width`               v = `100%`
                )->tag( n = `ListItem` ns = `core`
                    )->a( n = `key`            v = `{KEY}`
                    )->a( n = `text`           v = `{TEXT}`
                    )->a( n = `additionalText` v = `{INFO}`
            )->end(
            )->tag( `Label`
                )->a( n = `text` v = `Number of Copies`
            )->tag( `StepInput`
                )->a( n = `value` v = client->_bind( ms_edit-copies )
                )->a( n = `min`   v = `1`
                )->a( n = `max`   v = `999`
            )->tag( `Label`
                )->a( n = `text` v = `Spool Title`
            )->tag( `Input`
                )->a( n = `value`     v = client->_bind( ms_edit-title )
                )->a( n = `maxLength` v = `68`
            )->tag( `Label`
                )->a( n = `text` v = `Output`
            )->tag( `CheckBox`
                )->a( n = `text`     v = `Print Immediately`
                )->a( n = `selected` v = client->_bind( ms_edit-immediately )
            )->tag( `CheckBox`
                )->a( n = `text`     v = `Delete After Output`
                )->a( n = `selected` v = client->_bind( ms_edit-release ) ).

    IF mt_printer IS INITIAL.
      temp3 = `false`.
    ELSE.
      temp3 = `true`.
    ENDIF.
    dialog->ele( `buttons`
            )->tag( `Button`
                )->a( n = `text`  v = `Cancel`
                )->a( n = `press` v = client->_event( cs_event-cancel )
            )->tag( `Button`
                )->a( n = `text`    v = `Print`
                )->a( n = `type`    v = `Emphasized`
                )->a( n = `enabled` v = temp3
                )->a( n = `press`   v = client->_event( cs_event-confirm ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD check_confirmed.

    result = mv_confirmed.

  ENDMETHOD.

  METHOD value.

    GET REFERENCE OF ms_result INTO result.

  ENDMETHOD.

  METHOD value_string.

    result = ms_result-printer.

  ENDMETHOD.

ENDCLASS.
