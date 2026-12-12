CLASS /z2ui5/cl_utk_pop_filter DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.
    " check_confirmed( ) - OK pressed; value( ) - REF TO
    " z2ui5_cl_utk_util_context=>ty_t_filter_multi, the ranges per field
    " (ms_result-t_filter); value_string( ) - empty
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

    DATA mo_multiselect TYPE REF TO /z2ui5/cl_utk_var_filter.

    "! the filter popup for a filter the caller keeps - no selection
    "! variants (formerly z2ui5_cl_popup_get_ranges of abap2UI5-addons/popups)
    "! @parameter t_label | labels of the fields - a field without one shows
    "! its technical name
    CLASS-METHODS factory
      IMPORTING
        val             TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi
        t_label         TYPE /z2ui5/cl_utk_var_filter=>ty_t_label OPTIONAL
      RETURNING
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_pop_filter.

    "! the filter popup for every field of a table or a structure, with
    "! selection variants stored under the handles
    "! @parameter t_label | labels that replace the texts of the data
    "! elements, and the labels of fields that have none
    CLASS-METHODS factory_by_data
      IMPORTING
        data            TYPE any
        check_db_active TYPE abap_bool DEFAULT abap_true
        var_check_user  TYPE abap_bool DEFAULT abap_true
        var_handle1     TYPE clike     DEFAULT sy-repid
        var_handle2     TYPE clike     OPTIONAL
        var_handle3     TYPE clike     OPTIONAL
        t_label         TYPE /z2ui5/cl_utk_var_filter=>ty_t_label OPTIONAL
      RETURNING
        " check_db_active is not read any more - kept for callers that pass it
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_pop_filter ##NEEDED.

    TYPES:
      BEGIN OF ty_s_result,
        t_filter        TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi,
        check_confirmed TYPE abap_bool,
      END OF ty_s_result.

    METHODS result
      RETURNING
        VALUE(result) TYPE ty_s_result.

  PROTECTED SECTION.
    DATA client     TYPE REF TO /z2ui5/if_client.
    DATA ms_variant TYPE /z2ui5/cl_utk_var_db=>ty_s_db.
    DATA ms_result  TYPE ty_s_result.

    METHODS popup_display.

    METHODS init.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_pop_filter IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT r_result.
    r_result->mo_multiselect = /z2ui5/cl_utk_var_filter=>factory_by_filter( val         = val
                                                                       check_popup = abap_true
                                                                       t_label     = t_label ).
    " result( ) carries the caller's filter until OK replaces it - Cancel
    " hands it back unchanged
    r_result->ms_result-t_filter = val.

  ENDMETHOD.

  METHOD factory_by_data.
    DATA temp17 LIKE r_result->ms_variant-uname.

    CREATE OBJECT r_result.

    CLEAR r_result->ms_variant.

    IF var_check_user = abap_true.
      temp17 = sy-uname.
    ELSE.
      CLEAR temp17.
    ENDIF.
    r_result->ms_variant-uname = temp17.
    r_result->ms_variant-handle01 = var_handle1.
    r_result->ms_variant-handle02 = var_handle2.
    r_result->ms_variant-handle03 = var_handle3.

    r_result->mo_multiselect = /z2ui5/cl_utk_var_filter=>factory_by_data( val         = data
                                                                       s_variant   = r_result->ms_variant
                                                                       check_popup = abap_true
                                                                       t_label     = t_label ).

  ENDMETHOD.

  METHOD init.

    popup_display( ).

  ENDMETHOD.

  METHOD popup_display.

    DATA lo_popup TYPE REF TO /z2ui5/cl_ui5_view_builder.
    lo_popup = /z2ui5/cl_ui5_view_builder=>factory(
                         )->ele( n = `FragmentDefinition` ns = `core`
                         )->a( n = `xmlns` v = `sap.m`
                         )->a( n = `xmlns:core` v = `sap.ui.core` ).
    lo_popup = lo_popup->ele( `Dialog`
                   )->a( n = `afterClose` v = client->_event( `BUTTON_CANCEL` )
                   )->a( n = `contentHeight` v = `50%`
                   )->a( n = `contentWidth` v = `50%`
                   )->a( n = `title` v = `Define Filter Conditions` ).

    mo_multiselect->set_output( client = client
                                view   = lo_popup ).

    lo_popup->ele( `buttons`
        )->tag( `Button`
        )->a( n = `text` v = `Cancel`
        )->a( n = `icon` v = `sap-icon://sys-cancel`
        )->a( n = `press` v = client->_event( `BUTTON_CANCEL` )
        )->tag( `Button`
        )->a( n = `text` v = `OK`
        )->a( n = `press` v = client->_event( `BUTTON_CONFIRM` )
        )->a( n = `type` v = `Emphasized` ).

    client->popup_display( lo_popup->stringify( ) ).

  ENDMETHOD.

  METHOD result.
    result = ms_result.
  ENDMETHOD.

  METHOD /z2ui5/if_app~main.
    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      init( ).
      RETURN.
    ENDIF.

    IF mo_multiselect->main( client ) IS NOT INITIAL.
      IF client->get( )-check_on_navigated = abap_true.
        popup_display( ).
      ENDIF.
      RETURN.
    ENDIF.

    IF client->check_on_navigated( ) IS NOT INITIAL.
      " a restored draft (browser Forward, a reload): the popup went with
      " the page - show it again
      popup_display( ).
      RETURN.
    ENDIF.

    CASE client->get( )-event.

      WHEN `BUTTON_CONFIRM`.
        ms_result-check_confirmed = abap_true.
        ms_result-t_filter = mo_multiselect->ms_result-t_filter.
        client->popup_destroy( ).
        client->nav_app_leave( ).

      WHEN `BUTTON_CANCEL`.
        client->popup_destroy( ).
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD check_confirmed.

    result = ms_result-check_confirmed.

  ENDMETHOD.

  METHOD value.

    GET REFERENCE OF ms_result-t_filter INTO result.

  ENDMETHOD.

  METHOD value_string.

    " no single value - empty
    CLEAR result.

  ENDMETHOD.

ENDCLASS.
