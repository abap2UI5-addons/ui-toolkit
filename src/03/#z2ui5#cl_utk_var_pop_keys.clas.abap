"! The selection keys of z2ui5_cl_utk_var_sel - list, add, change, test
"! (the number of rows each selected key selects), delete and transport
"! them, a key with its variant; Variants opens z2ui5_cl_utk_var_pop_edit
"! for the source of the selected key. A key names a data source - a class
"! of z2ui5_if_utk_var_source - and one of its variants.
CLASS /z2ui5/cl_utk_var_pop_keys DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      "! a key in the list
      BEGIN OF ty_s_line,
        selkz   TYPE abap_bool,
        key     TYPE string,
        source  TYPE string,
        variant TYPE string,
        text    TYPE string,
        count   TYPE string,
      END OF ty_s_line.
    TYPES ty_t_line TYPE STANDARD TABLE OF ty_s_line WITH DEFAULT KEY.

    CLASS-METHODS factory
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_var_pop_keys.

    "! the keys as they are in the database - one line each
    CLASS-METHODS lines_of_keys
      RETURNING
        VALUE(result) TYPE ty_t_line.

    "! the popup leaves with abap_true when a key was saved or deleted
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.

    DATA mt_line TYPE ty_t_line.

  PROTECTED SECTION.
    " protected, not private: the draft of the app reaches no private
    " attribute
    DATA client   TYPE REF TO /z2ui5/if_client.
    DATA mv_saved TYPE abap_bool.

    METHODS popup_display.
    METHODS on_event.
    METHODS on_save.
    METHODS on_test.
    METHODS on_variants.
    METHODS on_back.
    METHODS on_transport_back
      IMPORTING
        !transport TYPE REF TO /z2ui5/cl_utk_pop_show_tr.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_var_pop_keys IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT result.
    result->mt_line = lines_of_keys( ).

  ENDMETHOD.

  METHOD lines_of_keys.

    DATA lt_key  TYPE /z2ui5/cl_utk_var_sel=>ty_t_key.
    DATA ls_key  LIKE LINE OF lt_key.
    DATA ls_line TYPE ty_s_line.

    lt_key = /z2ui5/cl_utk_var_sel=>keys( ).
    LOOP AT lt_key INTO ls_key.
      CLEAR ls_line.
      ls_line-key     = ls_key-key.
      ls_line-source  = ls_key-source.
      ls_line-variant = ls_key-variant.
      ls_line-text    = ls_key-text.
      INSERT ls_line INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD check_confirmed.
    result = mv_saved.
  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      popup_display( ).
      RETURN.
    ENDIF.

    IF client->check_on_navigated( ) IS NOT INITIAL.
      " back from the transport popup or the variant editor - or a restored
      " draft: the popup went with the page, show it again
      on_back( ).
      popup_display( ).
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.

  METHOD on_event.

    DATA ls_line TYPE ty_s_line.
        DATA temp1 LIKE sy-subrc.

    CASE client->get( )-event.

      WHEN `ADD`.
        INSERT ls_line INTO TABLE mt_line.
        popup_display( ).

      WHEN `REMOVE`.
        LOOP AT mt_line INTO ls_line WHERE selkz = abap_true AND key IS NOT INITIAL.
          /z2ui5/cl_utk_var_sel=>delete( ls_line-key ).
          mv_saved = abap_true.
        ENDLOOP.
        DELETE mt_line WHERE selkz = abap_true.
        popup_display( ).

      WHEN `SAVE`.
        on_save( ).

      WHEN `TEST`.
        on_test( ).

      WHEN `VARIANTS`.
        on_variants( ).

      WHEN `TRANSPORT`.
        READ TABLE mt_line WITH KEY selkz = abap_true TRANSPORTING NO FIELDS.
        temp1 = sy-subrc.
        IF NOT temp1 = 0.
          client->message_toast_display( `Select the keys to transport` ).
          RETURN.
        ENDIF.
        client->popup_destroy( ).
        client->nav_app_call( /z2ui5/cl_utk_pop_show_tr=>factory( ) ).

      WHEN `CLOSE`.
        client->popup_destroy( ).
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_save.

    DATA ls_line  TYPE ty_s_line.
    DATA ls_key   TYPE /z2ui5/cl_utk_var_sel=>ty_s_key.
    DATA lx       TYPE REF TO /z2ui5/cx_utk_util_error.
    DATA lv_count TYPE i.

    TRY.
        LOOP AT mt_line INTO ls_line.
          ls_key-key     = ls_line-key.
          ls_key-source  = ls_line-source.
          ls_key-variant = ls_line-variant.
          ls_key-text    = ls_line-text.
          /z2ui5/cl_utk_var_sel=>save( ls_key ).
          lv_count = lv_count + 1.
        ENDLOOP.
      CATCH /z2ui5/cx_utk_util_error INTO lx.
        client->message_box_display( text = lx->get_text( )
                                     type = `error` ).
        RETURN.
    ENDTRY.

    mv_saved = abap_true.
    mt_line = lines_of_keys( ).
    client->message_toast_display( |{ lv_count } keys saved| ).
    popup_display( ).

  ENDMETHOD.

  METHOD on_test.

    FIELD-SYMBOLS <line> TYPE ty_s_line.
    DATA lx TYPE REF TO /z2ui5/cx_utk_util_error.

    DATA temp2 LIKE sy-subrc.
    READ TABLE mt_line WITH KEY selkz = abap_true TRANSPORTING NO FIELDS.
    temp2 = sy-subrc.
    IF NOT temp2 = 0.
      client->message_toast_display( `Select the keys to test` ).
      RETURN.
    ENDIF.

    LOOP AT mt_line ASSIGNING <line> WHERE selkz = abap_true.
      TRY.
          <line>-count = |{ /z2ui5/cl_utk_var_sel=>run( key        = <line>-key
                                                       count_only = abap_true )-count }|.
        CATCH /z2ui5/cx_utk_util_error INTO lx.
          <line>-count = lx->get_text( ).
      ENDTRY.
    ENDLOOP.
    popup_display( ).

  ENDMETHOD.

  METHOD on_variants.

    DATA ls_line   TYPE ty_s_line.
    DATA lo_source TYPE REF TO /z2ui5/if_utk_var_source.
    DATA lx        TYPE REF TO /z2ui5/cx_utk_util_error.

    READ TABLE mt_line INTO ls_line WITH KEY selkz = abap_true.
    IF sy-subrc <> 0.
      client->message_toast_display( `Select a key` ).
      RETURN.
    ENDIF.

    TRY.
        lo_source = /z2ui5/cl_utk_var_sel=>source_of_class( ls_line-source ).
      CATCH /z2ui5/cx_utk_util_error INTO lx.
        client->message_box_display( text = lx->get_text( )
                                     type = `error` ).
        RETURN.
    ENDTRY.
    client->popup_destroy( ).
    client->nav_app_call( /z2ui5/cl_utk_var_pop_edit=>factory( source  = lo_source
                                                              variant = ls_line-variant ) ).

  ENDMETHOD.

  METHOD on_back.

    DATA lo_prev TYPE REF TO object.
    DATA lo_tr   TYPE REF TO /z2ui5/cl_utk_pop_show_tr.
    DATA temp3 TYPE REF TO /z2ui5/cl_utk_pop_show_tr.
    DATA temp4 TYPE abap_bool.

    TRY.
        lo_prev = client->get_app_prev( ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    TRY.
        temp3 ?= lo_prev.
        temp4 = boolc( temp3 IS BOUND ).
      CATCH cx_sy_move_cast_error.
        temp4 = abap_false.
    ENDTRY.
    IF temp4 = abap_true.
      lo_tr ?= lo_prev.
      on_transport_back( lo_tr ).
    ENDIF.

  ENDMETHOD.

  METHOD on_transport_back.

    DATA lr_transport TYPE REF TO /z2ui5/cl_utk_util_context=>ty_s_transport.
    DATA ls_line      TYPE ty_s_line.
    DATA lx           TYPE REF TO /z2ui5/cx_utk_util_error.
    DATA lv_count     TYPE i.

    IF transport->check_confirmed( ) = abap_false.
      RETURN.
    ENDIF.
    lr_transport ?= transport->value( ).
    IF lr_transport IS NOT BOUND OR lr_transport->transport IS INITIAL.
      client->message_toast_display( `No transport request - nothing recorded` ).
      RETURN.
    ENDIF.

    TRY.
        " the key and its variant - in the target system the key runs only
        " with both
        LOOP AT mt_line INTO ls_line WHERE selkz = abap_true.
          /z2ui5/cl_utk_var_sel=>transport( key       = ls_line-key
                                           transport = lr_transport->* ).
          IF ls_line-variant IS NOT INITIAL.
            /z2ui5/cl_utk_var_store=>factory( )->transport( app       = to_upper( ls_line-source )
                                                          name      = ls_line-variant
                                                          transport = lr_transport->* ).
          ENDIF.
          lv_count = lv_count + 1.
        ENDLOOP.
        client->message_toast_display( |{ lv_count } keys recorded in { lr_transport->transport }| ).
      CATCH /z2ui5/cx_utk_util_error INTO lx.
        client->message_box_display( text = lx->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD popup_display.

    DATA popup   TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA dialog  TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA table   TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA toolbar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA cells   TYPE REF TO /z2ui5/cl_ui5_view_builder.

    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core` ).

    " no afterClose: the dialog also closes on the way to the transport
    " popup and the variant editor, and that must not leave the list
    dialog = popup->ele( `Dialog`
        )->a( n = `title`         v = `Selection Keys`
        )->a( n = `contentWidth`  v = `80%`
        )->a( n = `contentHeight` v = `70%` ).

    table = dialog->ele( `Table`
        )->a( n = `items` v = client->_bind( mt_line )
        )->a( n = `mode`  v = `MultiSelect` ).

    toolbar = table->ele( `headerToolbar`
        )->ele( `OverflowToolbar` ).
    toolbar->tag( `Title`
        )->a( n = `text` v = `A key runs the variant of a data source - the class of the source and the name of the variant`
        )->tag( `ToolbarSpacer`
        )->tag( `Button`
        )->a( n = `text`  v = `Add`
        )->a( n = `icon`  v = `sap-icon://add`
        )->a( n = `press` v = client->_event( `ADD` )
        )->tag( `Button`
        )->a( n = `text`  v = `Delete`
        )->a( n = `icon`  v = `sap-icon://delete`
        )->a( n = `press` v = client->_event( `REMOVE` ) ).

    columns = table->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Key` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Data source (class)` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Variant` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Description` ).
    columns->ele( `Column`
        )->a( n = `width` v = `8rem`
        )->tag( `Text`
        )->a( n = `text` v = `Rows` ).

    cells = table->ele( `items`
        )->ele( `ColumnListItem`
        )->a( n = `selected` v = `{SELKZ}`
        )->ele( `cells` ).
    cells->tag( `Input`
        )->a( n = `value`     v = `{KEY}`
        )->a( n = `maxLength` v = `40`
        )->tag( `Input`
        )->a( n = `value` v = `{SOURCE}`
        )->tag( `Input`
        )->a( n = `value` v = `{VARIANT}`
        )->tag( `Input`
        )->a( n = `value` v = `{TEXT}`
        )->tag( `Text`
        )->a( n = `text` v = `{COUNT}` ).

    dialog->ele( `buttons`
        )->tag( `Button`
        )->a( n = `text`  v = `Test`
        )->a( n = `icon`  v = `sap-icon://inspection`
        )->a( n = `press` v = client->_event( `TEST` )
        )->tag( `Button`
        )->a( n = `text`  v = `Variants`
        )->a( n = `icon`  v = `sap-icon://edit`
        )->a( n = `press` v = client->_event( `VARIANTS` )
        )->tag( `Button`
        )->a( n = `text`  v = `Transport`
        )->a( n = `icon`  v = `sap-icon://shipping-status`
        )->a( n = `press` v = client->_event( `TRANSPORT` )
        )->tag( `Button`
        )->a( n = `text`  v = `Save`
        )->a( n = `type`  v = `Emphasized`
        )->a( n = `icon`  v = `sap-icon://save`
        )->a( n = `press` v = client->_event( `SAVE` )
        )->tag( `Button`
        )->a( n = `text`  v = `Close`
        )->a( n = `press` v = client->_event( `CLOSE` ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
