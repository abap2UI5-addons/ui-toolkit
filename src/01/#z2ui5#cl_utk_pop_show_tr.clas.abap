"! The transport request popup - the modifiable requests of the user with a
"! task of the user, to pick one or to go on without a transport (No
"! Transport), as an abap2UI5 popup app:
"!   client->nav_app_call( z2ui5_cl_utk_pop_show_tr=>factory( i_event_confirm = `TRANSPORT` ) ).
"!   ...
"!   DATA(ls_tr) = CAST z2ui5_cl_utk_pop_show_tr( client->get_app_prev( ) )->ms_transport.
"! i_rows offers these requests instead of the system's (bus_tr_read( ) -
"! empty on ABAP Cloud, where only No Transport is left).
CLASS /z2ui5/cl_utk_pop_show_tr DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.
    " check_confirmed( ) - a transport request chosen, or No Transport
    " (ms_transport-locl); abap_false when cancelled or closed;
    " value( ) - REF TO z2ui5_cl_utk_util_context=>ty_s_transport
    " (ms_transport); value_string( ) - the transport request, empty for
    " No Transport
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

    CONSTANTS:
      BEGIN OF cs_event,
        confirmed TYPE string VALUE `z2ui5_cl_utk_pop_show_tr_confirmed`,
        canceled  TYPE string VALUE `z2ui5_cl_utk_pop_show_tr_canceled`,
      END OF cs_event.

    DATA client       TYPE REF TO /z2ui5/if_client.
    DATA ms_transport TYPE /z2ui5/cl_utk_util_context=>ty_s_transport.

    "! Record the keys of the rows in ir_data on the transport request of
    "! is_transport (nothing for a local change, is_transport-locl - and no
    "! commit either, whatever iv_commit says). Raises z2ui5_cx_utk_util_error
    "! when the request refuses the entries, without a ROLLBACK WORK in
    "! either mode - see bus_tr_add( ) and the README, "Commits".
    "! @parameter iv_commit | abap_true (the default) commits the entries at
    "!                       once - and whatever else the caller has open;
    "!                       abap_false leaves the COMMIT WORK to the
    "!                       caller - a caller that writes the rows itself
    "!                       commits both together, or rolls both back
    CLASS-METHODS add_data_to_transport
      IMPORTING
        ir_data      TYPE REF TO data
        iv_tabname   TYPE string
        is_transport TYPE /z2ui5/cl_utk_util_context=>ty_s_transport
        iv_commit    TYPE abap_bool DEFAULT abap_true.

    "! deprecated - the misspelled former name of add_data_to_transport( ),
    "! kept for callers that still use it (abap-cloud-gui)
    CLASS-METHODS add_data_to_tranport
      IMPORTING
        ir_data      TYPE REF TO data
        iv_tabname   TYPE string
        is_transport TYPE /z2ui5/cl_utk_util_context=>ty_s_transport
        iv_commit    TYPE abap_bool DEFAULT abap_true.

    DATA mt_data TYPE /z2ui5/cl_utk_util_context=>ty_t_data.

    "! i_title - the title (empty: the text of the data element SRET_TRORD);
    "! i_rows - the requests to offer instead of bus_tr_read( ) (a test, a
    "! source of the caller's); i_event_confirm - the event the popup leaves
    "! with after a request or No Transport, i_event_cancel after Cancel
    CLASS-METHODS factory
      IMPORTING
        i_title               TYPE string OPTIONAL
        i_rows                TYPE /z2ui5/cl_utk_util_context=>ty_t_data OPTIONAL
        i_event_confirm       TYPE string DEFAULT cs_event-confirmed
        i_event_cancel        TYPE string DEFAULT cs_event-canceled
        i_button_text_select  TYPE string DEFAULT `Select`
        i_button_text_local   TYPE string DEFAULT `No Transport`
        i_button_text_cancel  TYPE string DEFAULT `Cancel`
        i_text_no_data        TYPE string DEFAULT `No modifiable transport request of yours`
        i_text_select         TYPE string DEFAULT `Select a transport request`
        i_text_request        TYPE string OPTIONAL
        i_text_task           TYPE string DEFAULT `Task`
        i_text_description    TYPE string OPTIONAL
      RETURNING
        VALUE(result)         TYPE REF TO /z2ui5/cl_utk_pop_show_tr.

  PROTECTED SECTION.
    "! the requests offered - the server's own copy of mt_data: mt_data is
    "! bound to the browser, which can rewrite any of its cells, so SELECT
    "! takes only the position of the selected row from it
    DATA mt_data_read TYPE /z2ui5/cl_utk_util_context=>ty_t_data.
    DATA check_rows_in        TYPE abap_bool.
    DATA title                TYPE string.
    DATA event_confirm        TYPE string.
    DATA event_cancel         TYPE string.
    DATA button_text_select   TYPE string.
    DATA button_text_local    TYPE string.
    DATA button_text_cancel   TYPE string.
    DATA text_no_data         TYPE string.
    DATA text_select          TYPE string.
    DATA text_request         TYPE string.
    DATA text_task            TYPE string.
    DATA text_description     TYPE string.

    METHODS on_init.
    METHODS render_view.
    METHODS on_event.
    METHODS leave
      IMPORTING
        event TYPE string.

ENDCLASS.


CLASS /z2ui5/cl_utk_pop_show_tr IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      on_init( ).
      render_view( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      render_view( ).
    ELSE.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_init.

    IF check_rows_in = abap_false.
      mt_data = /z2ui5/cl_utk_util_context=>bus_tr_read( ).
    ENDIF.
    mt_data_read = mt_data.
    " the texts of the DDIC where the caller gave none - empty on ABAP Cloud
    IF title IS INITIAL.
      title = /z2ui5/cl_utk_util_context=>rtti_get_data_element_texts( `SRET_TRORD` )-long.
    ENDIF.
    IF text_request IS INITIAL.
      text_request = /z2ui5/cl_utk_util_context=>rtti_get_data_element_texts( `SRET_TRORD` )-short.
    ENDIF.
    IF text_description IS INITIAL.
      text_description = /z2ui5/cl_utk_util_context=>rtti_get_data_element_texts( `CC_TEXT` )-short.
    ENDIF.

  ENDMETHOD.

  METHOD render_view.

    DATA popup TYPE REF TO /z2ui5/cl_ui5_view_builder.
    popup = /z2ui5/cl_ui5_view_builder=>factory(
                      )->ele( n = `FragmentDefinition` ns = `core`
                      )->a( n = `xmlns` v = `sap.m`
                      )->a( n = `xmlns:core` v = `sap.ui.core` ).

    popup->ele( `Dialog`
        )->a( n = `contentWidth` v = `40rem`
        )->a( n = `afterClose` v = client->_event( 'CLOSE' )
        )->a( n = `title` t = title
        )->ele( `Table`
        )->a( n = `mode` v = `SingleSelectLeft`
        )->a( n = `items` v = client->_bind( mt_data )
        )->a( n = `noDataText` t = text_no_data
        )->ele( `columns`
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` t = text_request
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` t = text_task
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` t = text_description
        )->end(
        )->end(
        )->ele( `items`
        )->ele( `ColumnListItem`
        )->a( n = `selected` v = `{SELKZ}`
        )->ele( `cells`
        )->tag( `Text`
        )->a( n = `text` v = `{TRANSPORT}`
        )->tag( `Text`
        )->a( n = `text` v = `{TASK}`
        )->tag( `Text`
        )->a( n = `text` v = `{SHORT_DESCRIPTION}`
        )->end(
        )->end(
        )->end(
        )->end(
        )->ele( `buttons`
        )->tag( `Button`
        )->a( n = `text` t = button_text_local
        )->a( n = `press` v = client->_event( 'LOCL' )
        )->a( n = `type` v = `Default`
        )->tag( `Button`
        )->a( n = `text` t = button_text_cancel
        )->a( n = `press` v = client->_event( 'CLOSE' )
        )->tag( `Button`
        )->a( n = `text` t = button_text_select
        )->a( n = `press` v = client->_event( 'SELECT' )
        )->a( n = `type` v = `Emphasized` ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD on_event.
    DATA lv_index TYPE i.
    FIELD-SYMBOLS <line> TYPE /z2ui5/cl_utk_util_context=>ty_s_transport.

    CASE client->get( )-event.

      WHEN `CLOSE`.

        CLEAR ms_transport.
        leave( event_cancel ).

      WHEN `SELECT`.

        " the request and task come from what was offered, not from the
        " bound row: a crafted request could otherwise name any task, and
        " add_data_to_transport( ) records on it
        READ TABLE mt_data WITH KEY selkz = abap_true TRANSPORTING NO FIELDS.
        IF sy-subrc = 0.
          lv_index = sy-tabix.
          READ TABLE mt_data_read INDEX lv_index ASSIGNING <line>.
        ENDIF.
        IF <line> IS NOT ASSIGNED.
          " no row picked - the popup stays and says so
          client->message_toast_display( text_select ).
          RETURN.
        ENDIF.
        CLEAR ms_transport.
        ms_transport = <line>.
        ms_transport-selkz = abap_true.
        leave( event_confirm ).

      WHEN 'LOCL'.

        CLEAR ms_transport.
        ms_transport-locl = abap_true.
        leave( event_confirm ).

      WHEN OTHERS.

    ENDCASE.
  ENDMETHOD.

  METHOD leave.

    client->popup_destroy( ).
    client->nav_app_leave( event = event ).

  ENDMETHOD.

  METHOD factory.

    CREATE OBJECT result.
    result->title              = i_title.
    result->event_confirm      = i_event_confirm.
    result->event_cancel       = i_event_cancel.
    result->button_text_select = i_button_text_select.
    result->button_text_local  = i_button_text_local.
    result->button_text_cancel = i_button_text_cancel.
    result->text_no_data       = i_text_no_data.
    result->text_select        = i_text_select.
    result->text_request       = i_text_request.
    result->text_task          = i_text_task.
    result->text_description   = i_text_description.
    IF i_rows IS SUPPLIED.
      result->mt_data       = i_rows.
      result->check_rows_in = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD add_data_to_tranport.

    add_data_to_transport( ir_data      = ir_data
                           iv_tabname   = iv_tabname
                           is_transport = is_transport
                           iv_commit    = iv_commit ).

  ENDMETHOD.

  METHOD add_data_to_transport.

    IF is_transport-locl = abap_true.
      RETURN.
    ENDIF.

    /z2ui5/cl_utk_util_context=>bus_tr_add( ir_data      = ir_data
                                        iv_tabname   = iv_tabname
                                        is_transport = is_transport
                                        iv_commit    = iv_commit ).

  ENDMETHOD.

  METHOD check_confirmed.

    DATA temp1 TYPE xsdboolean.
    temp1 = boolc( ms_transport IS NOT INITIAL ).
    result = temp1.

  ENDMETHOD.

  METHOD value.

    GET REFERENCE OF ms_transport INTO result.

  ENDMETHOD.

  METHOD value_string.

    result = ms_transport-transport.

  ENDMETHOD.

ENDCLASS.
