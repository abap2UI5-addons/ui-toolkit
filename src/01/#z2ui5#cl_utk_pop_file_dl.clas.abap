CLASS /z2ui5/cl_utk_pop_file_dl DEFINITION PUBLIC.

  PUBLIC SECTION.
    " abap2ui5lint-disable unbound-public-attribute -- a popup's attributes are its interface to the app that called it, which reads them once the popup returns
    INTERFACES /z2ui5/if_app.
    " check_confirmed( ) - the file was downloaded (as result( ));
    " value( ) - unbound; value_string( ) - empty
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
        i_text                TYPE string DEFAULT `Choose the file to download:`
        i_title               TYPE string DEFAULT `File Download`
        i_button_text_confirm TYPE string DEFAULT `Download`
        i_button_text_cancel  TYPE string DEFAULT `Cancel`
        i_file                TYPE string
        i_type                TYPE string DEFAULT `data:text/csv;base64,`
        i_name                TYPE string OPTIONAL
      RETURNING
        VALUE(r_result)       TYPE REF TO /z2ui5/cl_utk_pop_file_dl.

    DATA mv_name           TYPE string.
    DATA mv_type           TYPE string.
    DATA mv_size           TYPE string.
    DATA mv_value          TYPE string.
    DATA mv_check_download TYPE abap_bool.

    METHODS result
      RETURNING
        VALUE(result) TYPE abap_bool.
    " abap2ui5lint-enable unbound-public-attribute

  PROTECTED SECTION.
    DATA check_downloaded     TYPE abap_bool.
    DATA client              TYPE REF TO /z2ui5/if_client.
    DATA title               TYPE string.
    DATA question_text       TYPE string.
    DATA button_text_confirm TYPE string.
    DATA button_text_cancel  TYPE string.

    METHODS view_display.
    METHODS download.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_pop_file_dl IMPLEMENTATION.

  METHOD factory.

    DATA lv_size_kb TYPE p LENGTH 8 DECIMALS 2.
    DATA temp10 TYPE string.

    CREATE OBJECT r_result.
    r_result->title               = i_title.

    r_result->question_text       = i_text.
    r_result->button_text_confirm = i_button_text_confirm.
    r_result->button_text_cancel  = i_button_text_cancel.
    r_result->mv_type             = i_type.
    r_result->mv_name             = i_name.
    r_result->mv_value            = i_file.
    " packed target avoids the integer division that displayed 0 for small
    " files, condense drops the trailing sign blank of the conversion
    lv_size_kb                    = strlen( i_file ) / 1000.

    temp10 = lv_size_kb.
    r_result->mv_size             = condense( temp10 ).

  ENDMETHOD.

  METHOD result.

    result = check_downloaded.

  ENDMETHOD.

  METHOD view_display.

    DATA popup TYPE REF TO /z2ui5/cl_ui5_view_builder.
    popup = /z2ui5/cl_ui5_view_builder=>factory(
                      )->ele( n = `FragmentDefinition` ns = `core`
                      )->a( n = `xmlns` v = `sap.m`
                      )->a( n = `xmlns:core` v = `sap.ui.core`
                      )->ele( `Dialog`
                      )->a( n = `title` t = title
                      )->a( n = `afterClose` v = client->_event( `BUTTON_CANCEL` )
                      )->ele( `content` ).

    popup->ele( `VBox`
        )->a( n = `class` v = `sapUiMediumMargin`
        )->tag( `Label`
        )->a( n = `text` v = `Name`
        )->tag( `Input`
        )->a( n = `value` t = mv_name
        )->a( n = `enabled` b = abap_false
        )->tag( `Label`
        )->a( n = `text` v = `Type`
        )->tag( `Input`
        )->a( n = `value` t = mv_type
        )->a( n = `enabled` b = abap_false
        )->tag( `Label`
        )->a( n = `text` v = `Size`
        )->tag( `Input`
        )->a( n = `value` t = mv_size
        )->a( n = `enabled` b = abap_false
        )->end(
        )->end(
        )->ele( `buttons`
        )->tag( `Button`
        )->a( n = `text` t = button_text_cancel
        )->a( n = `press` v = client->_event( `BUTTON_CANCEL` )
        )->tag( `Button`
        )->a( n = `text` t = button_text_confirm
        )->a( n = `press` v = client->_event( `BUTTON_CONFIRM` )
        )->a( n = `type` v = `Emphasized` ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD download.

    " The browser saves the file through the DOWNLOAD_B64_FILE frontend action
    " (a data: URL on a temporary anchor, named after mv_name). The popup
    " stays open for this response and closes on CALLBACK_DOWNLOAD, which the
    " client timer fires right after the download has been handed over: the
    " actions an app queues do not survive its own nav_app_leave( ), so the
    " download and the leave cannot share one roundtrip.
    DATA lv_csv_x TYPE xstring.
    DATA lv_base64 TYPE string.
    DATA temp11 TYPE string_table.
    DATA temp3 LIKE LINE OF temp11.
    DATA temp13 TYPE string_table.
    lv_csv_x = /z2ui5/cl_utk_util_context=>conv_get_xstring_by_string( mv_value ).

    lv_base64 = /z2ui5/cl_utk_util_context=>conv_encode_x_base64( lv_csv_x ).


    CLEAR temp11.

    temp3 = mv_type && lv_base64.
    INSERT temp3 INTO TABLE temp11.
    INSERT mv_name INTO TABLE temp11.
    client->follow_up_action( val   = /z2ui5/if_client=>cs_event-download_b64_file
                              t_arg = temp11 ).

    CLEAR temp13.
    INSERT `CALLBACK_DOWNLOAD` INTO TABLE temp13.
    INSERT `0` INTO TABLE temp13.
    client->follow_up_action( val   = /z2ui5/if_client=>cs_event-start_timer
                              t_arg = temp13 ).

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " a restored draft (browser Forward, a reload): the popup went with
      " the page - show it again
      view_display( ).
      RETURN.
    ENDIF.

    CASE client->get( )-event.

      " abap2ui5lint-disable-next-line handler-without-event -- raised by the start_timer follow-up action of download( )
      WHEN `CALLBACK_DOWNLOAD`.
        check_downloaded = abap_true.
        client->popup_destroy( ).
        client->nav_app_leave( ).

      WHEN `BUTTON_CONFIRM`.
        mv_check_download = abap_true.
        download( ).

      WHEN `BUTTON_CANCEL`.
        client->popup_destroy( ).
        client->nav_app_leave( ).
    ENDCASE.

  ENDMETHOD.

  METHOD check_confirmed.

    result = check_downloaded.

  ENDMETHOD.

  METHOD value.

    " no value - the reference stays unbound
    CLEAR result.

  ENDMETHOD.

  METHOD value_string.

    " no single value - empty
    CLEAR result.

  ENDMETHOD.

ENDCLASS.
