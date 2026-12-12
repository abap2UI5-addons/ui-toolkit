"! Choose a month: month and year, as a posting period or a reporting
"! month is asked for. value_string( ) is the month as YYYYMM.
"!   client->nav_app_call( z2ui5_cl_utk_pop_month=>factory( `202611` ) ).
CLASS /z2ui5/cl_utk_pop_month DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.
    " check_confirmed( ) - OK pressed; value( ) - REF TO string, the month as
    " YYYYMM (mv_value); value_string( ) - the same
    "! abap_true when the user confirmed a month
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.
    "! a reference to the month as YYYYMM
    METHODS value
      RETURNING
        VALUE(result) TYPE REF TO data.
    "! the month as YYYYMM
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.

    CONSTANTS:
      BEGIN OF cs_event,
        confirm TYPE string VALUE `MONTH_CONFIRM`,
        cancel  TYPE string VALUE `MONTH_CANCEL`,
      END OF cs_event.

    TYPES:
      BEGIN OF ty_s_month,
        key  TYPE string,
        text TYPE string,
      END OF ty_s_month.
    TYPES ty_t_month TYPE STANDARD TABLE OF ty_s_month WITH DEFAULT KEY.

    "! @parameter i_value | the month offered first, YYYYMM - empty: the
    "!                     current month
    CLASS-METHODS factory
      IMPORTING
        i_value         TYPE clike OPTIONAL
        i_title         TYPE string DEFAULT `Choose a Month`
          PREFERRED PARAMETER i_value
      RETURNING
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_pop_month.

    "! the month as YYYYMM, valid when the popup was confirmed
    DATA mv_value TYPE string.
    "! what the user chooses: 01 - 12, and the year
    DATA mv_month TYPE string.
    DATA mv_year  TYPE i.
    DATA mt_month TYPE ty_t_month.

  PROTECTED SECTION.
    DATA client       TYPE REF TO /z2ui5/if_client.
    DATA title        TYPE string.
    DATA mv_confirmed TYPE abap_bool.

    METHODS display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_pop_month IMPLEMENTATION.

  METHOD factory.

    DATA lv_value TYPE string.
    DATA lv_index TYPE i.
    DATA ls_month TYPE ty_s_month.
    DATA lt_name  TYPE string_table.
    DATA lv_name  TYPE string.

    CREATE OBJECT r_result.
    r_result->title = i_title.

    lv_value = i_value.
    IF strlen( lv_value ) <> 6 OR lv_value CN `0123456789` OR lv_value+4(2) < `01` OR lv_value+4(2) > `12`.
      lv_value = sy-datum(6).
    ENDIF.
    r_result->mv_year  = lv_value(4).
    r_result->mv_month = lv_value+4(2).

    SPLIT `January,February,March,April,May,June,July,August,September,October,November,December`
      AT `,` INTO TABLE lt_name.
    LOOP AT lt_name INTO lv_name.
      lv_index = sy-tabix.
      ls_month-key  = |{ lv_index WIDTH = 2 ALIGN = RIGHT PAD = `0` }|.
      ls_month-text = lv_name.
      INSERT ls_month INTO TABLE r_result->mt_month.
    ENDLOOP.

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.
        DATA temp4 LIKE sy-subrc.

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
        " only what the lists offer: a month of the twelve, a year of four digits
        IF NOT ( mv_year < 1000 ) AND NOT ( mv_year > 9999 ).
          READ TABLE mt_month WITH KEY key = mv_month TRANSPORTING NO FIELDS.
          temp4 = sy-subrc.
        ENDIF.
        IF mv_year < 1000 OR mv_year > 9999 OR NOT temp4 = 0.
          client->message_toast_display( `Choose a month and a year` ).
          RETURN.
        ENDIF.
        mv_value     = |{ mv_year }{ mv_month }|.
        mv_confirmed = abap_true.
        client->popup_destroy( ).
        client->nav_app_leave( ).
      WHEN cs_event-cancel.
        client->popup_destroy( ).
        client->nav_app_leave( ).
    ENDCASE.

  ENDMETHOD.

  METHOD display.

    DATA popup TYPE REF TO /z2ui5/cl_ui5_view_builder.

    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core` ).

    popup->ele( `Dialog`
        )->a( n = `title`      t = title
        )->a( n = `icon`       v = `sap-icon://calendar`
        )->a( n = `afterClose` v = client->_event( cs_event-cancel )
        )->ele( `content`
            )->ele( `HBox`
                )->a( n = `class` v = `sapUiSmallMargin`
                )->ele( `Select`
                    )->a( n = `selectedKey` v = client->_bind( mv_month )
                    )->a( n = `items`       v = client->_bind( mt_month )
                    )->tag( n = `Item` ns = `core`
                        )->a( n = `key`  v = `{KEY}`
                        )->a( n = `text` v = `{TEXT}`
                )->end(
                )->tag( `StepInput`
                    )->a( n = `value` v = client->_bind( mv_year )
                    )->a( n = `min`   v = `1000`
                    )->a( n = `max`   v = `9999`
                    )->a( n = `width` v = `9rem`
                    )->a( n = `class` v = `sapUiSmallMarginBegin`
            )->end(
        )->end(
        )->ele( `buttons`
            )->tag( `Button`
                )->a( n = `text`  v = `Cancel`
                )->a( n = `press` v = client->_event( cs_event-cancel )
            )->tag( `Button`
                )->a( n = `text`  v = `OK`
                )->a( n = `type`  v = `Emphasized`
                )->a( n = `press` v = client->_event( cs_event-confirm ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD check_confirmed.

    result = mv_confirmed.

  ENDMETHOD.

  METHOD value.

    GET REFERENCE OF mv_value INTO result.

  ENDMETHOD.

  METHOD value_string.

    result = mv_value.

  ENDMETHOD.

ENDCLASS.
