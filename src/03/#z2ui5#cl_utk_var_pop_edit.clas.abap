"! The variants of a data source (z2ui5_if_utk_var_source) - load, change,
"! test (the number of rows selected), save, delete and transport them: the maintenance of the central
"! variants z2ui5_cl_utk_var_sel runs with. A variant is a list of lines -
"! a field of the source, its block (0 the main filter, 1 - 4 further
"! ones), sign, option, low and high, or a dynamic date in place of low
"! and high (z2ui5_cl_utk_var_store=>cs_dynamic). The variants are kept by
"! z2ui5_cl_utk_var_store under the name of the source's class.
CLASS /z2ui5/cl_utk_var_pop_edit DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      "! a line of the variant in the editor
      BEGIN OF ty_s_line,
        selkz        TYPE abap_bool,
        name         TYPE string,
        block        TYPE i,
        sign         TYPE string,
        option       TYPE string,
        low          TYPE string,
        high         TYPE string,
        dynamic      TYPE string,
        dynamic_high TYPE string,
      END OF ty_s_line.
    TYPES ty_t_line TYPE STANDARD TABLE OF ty_s_line WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_name,
        name TYPE string,
        text TYPE string,
      END OF ty_s_name.
    TYPES ty_t_name TYPE STANDARD TABLE OF ty_s_name WITH DEFAULT KEY.

    "! source - its fields and the name its variants are kept under;
    "! variant - the variant opened first
    CLASS-METHODS factory
      IMPORTING
        !source       TYPE REF TO /z2ui5/if_utk_var_source
        variant       TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_var_pop_edit.

    "! the editor leaves with abap_true when a variant was saved
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the name of the variant shown last
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.

    DATA mv_name      TYPE string.
    DATA mv_text      TYPE string.
    DATA mv_shared    TYPE abap_bool.
    DATA mv_protected TYPE abap_bool.
    DATA mt_line      TYPE ty_t_line.
    DATA mt_field     TYPE ty_t_name.
    DATA mt_variant   TYPE ty_t_name.
    DATA mt_option    TYPE ty_t_name.

  PROTECTED SECTION.
    " protected, not private: the draft of the app reaches no private
    " attribute
    DATA client       TYPE REF TO /z2ui5/if_client.
    DATA mv_app       TYPE string.
    DATA mt_kind      TYPE /z2ui5/if_utk_var_source=>ty_t_field.
    DATA mv_saved     TYPE abap_bool.

    METHODS popup_display.
    METHODS on_event.
    METHODS on_transport_back.
    METHODS variants_read.
    METHODS variant_load.

    "! the number of rows the source selects with the lines as they are -
    "! the source created by the name of its class
    METHODS on_test.

    "! abap_false with a message when the lines cannot be saved
    METHODS check_lines
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the lines as the values of a variant
    METHODS values_of_lines
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_var_store=>ty_t_value.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_var_pop_edit IMPLEMENTATION.

  METHOD factory.

    DATA lt_field TYPE /z2ui5/if_utk_var_source=>ty_t_field.
    DATA ls_field LIKE LINE OF lt_field.
    DATA ls_name  TYPE ty_s_name.
    DATA lv_option TYPE string.
    DATA lt_option TYPE string_table.
      DATA temp1 TYPE /z2ui5/cl_utk_var_pop_edit=>ty_s_name-text.
    DATA temp2 TYPE string_table.

    CREATE OBJECT result.
    result->mv_app    = /z2ui5/cl_utk_var_sel=>app_of_source( source ).
    result->mv_name   = variant.
    " a central variant every user sees
    result->mv_shared = abap_true.

    lt_field = source->fields( ).
    result->mt_kind = lt_field.
    LOOP AT lt_field INTO ls_field.
      ls_name-name = ls_field-name.
      IF ls_field-text IS INITIAL.
        temp1 = ls_field-name.
      ELSE.
        temp1 = ls_field-text.
      ENDIF.
      ls_name-text = temp1.
      INSERT ls_name INTO TABLE result->mt_field.
    ENDLOOP.

    CLEAR temp2.
    INSERT `EQ` INTO TABLE temp2.
    INSERT `NE` INTO TABLE temp2.
    INSERT `BT` INTO TABLE temp2.
    INSERT `NB` INTO TABLE temp2.
    INSERT `CP` INTO TABLE temp2.
    INSERT `NP` INTO TABLE temp2.
    INSERT `GT` INTO TABLE temp2.
    INSERT `GE` INTO TABLE temp2.
    INSERT `LT` INTO TABLE temp2.
    INSERT `LE` INTO TABLE temp2.
    lt_option = temp2.
    LOOP AT lt_option INTO lv_option.
      ls_name-name = lv_option.
      ls_name-text = lv_option.
      INSERT ls_name INTO TABLE result->mt_option.
    ENDLOOP.

  ENDMETHOD.

  METHOD check_confirmed.
    result = mv_saved.
  ENDMETHOD.

  METHOD value_string.
    result = mv_name.
  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      variants_read( ).
      IF mv_name IS NOT INITIAL.
        variant_load( ).
      ENDIF.
      popup_display( ).
      RETURN.
    ENDIF.

    IF client->check_on_navigated( ) IS NOT INITIAL.
      " back from the transport popup - or a restored draft: the popup went
      " with the page, show it again
      on_transport_back( ).
      popup_display( ).
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.

  METHOD variants_read.

    DATA lt_variant TYPE /z2ui5/cl_utk_var_store=>ty_t_variant.
    DATA ls_variant LIKE LINE OF lt_variant.
    DATA ls_name    TYPE ty_s_name.

    CLEAR mt_variant.
    lt_variant = /z2ui5/cl_utk_var_store=>factory( )->load( mv_app ).
    LOOP AT lt_variant INTO ls_variant.
      ls_name-name = ls_variant-name.
      ls_name-text = ls_variant-text.
      INSERT ls_name INTO TABLE mt_variant.
    ENDLOOP.

  ENDMETHOD.

  METHOD variant_load.

    DATA lt_variant TYPE /z2ui5/cl_utk_var_store=>ty_t_variant.
    DATA ls_variant LIKE LINE OF lt_variant.
    DATA ls_value   LIKE LINE OF ls_variant-values.
    DATA ls_line    TYPE ty_s_line.

    lt_variant = /z2ui5/cl_utk_var_store=>factory( )->load( mv_app ).
    READ TABLE lt_variant INTO ls_variant WITH KEY name = mv_name.
    IF sy-subrc <> 0.
      client->message_toast_display( |Variant { mv_name } is new| ).
      RETURN.
    ENDIF.

    mv_text      = ls_variant-text.
    mv_shared    = ls_variant-shared.
    mv_protected = ls_variant-protected.
    CLEAR mt_line.
    " the lines without sign only say that a select-option is empty
    LOOP AT ls_variant-values INTO ls_value WHERE sign IS NOT INITIAL OR dynamic IS NOT INITIAL.
      CLEAR ls_line.
      ls_line-name         = ls_value-name.
      ls_line-block        = ls_value-block.
      ls_line-sign         = ls_value-sign.
      ls_line-option       = ls_value-option.
      ls_line-low          = ls_value-low.
      ls_line-high         = ls_value-high.
      ls_line-dynamic      = ls_value-dynamic.
      ls_line-dynamic_high = ls_value-dynamic_high.
      INSERT ls_line INTO TABLE mt_line.
    ENDLOOP.

  ENDMETHOD.

  METHOD on_event.

    DATA ls_line    TYPE ty_s_line.
    DATA ls_variant TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.
    DATA lx         TYPE REF TO /z2ui5/cx_utk_util_error.
        DATA temp4 LIKE sy-subrc.

    CASE client->get( )-event.

      WHEN `ADD`.
        ls_line-sign   = `I`.
        ls_line-option = `EQ`.
        INSERT ls_line INTO TABLE mt_line.
        popup_display( ).

      WHEN `REMOVE`.
        DELETE mt_line WHERE selkz = abap_true.
        popup_display( ).

      WHEN `LOAD`.
        IF mv_name IS INITIAL.
          client->message_toast_display( `Enter or choose a variant` ).
          RETURN.
        ENDIF.
        variant_load( ).
        popup_display( ).

      WHEN `SAVE`.
        IF mv_name IS INITIAL.
          client->message_toast_display( `Enter a name for the variant` ).
          RETURN.
        ENDIF.
        IF check_lines( ) = abap_false.
          RETURN.
        ENDIF.
        ls_variant-name      = mv_name.
        ls_variant-text      = mv_text.
        ls_variant-shared    = mv_shared.
        ls_variant-protected = mv_protected.
        ls_variant-values    = values_of_lines( ).
        TRY.
            /z2ui5/cl_utk_var_store=>factory( )->save( app     = mv_app
                                                     variant = ls_variant ).
            mv_saved = abap_true.
            variants_read( ).
            client->message_toast_display( |Variant { mv_name } saved| ).
            popup_display( ).
          CATCH /z2ui5/cx_utk_util_error INTO lx.
            client->message_box_display( text = lx->get_text( )
                                         type = `error` ).
        ENDTRY.

      WHEN `DELETE`.
        TRY.
            /z2ui5/cl_utk_var_store=>factory( )->delete( app  = mv_app
                                                       name = mv_name ).
            client->message_toast_display( |Variant { mv_name } deleted| ).
            CLEAR: mv_name, mv_text, mt_line.
            variants_read( ).
            popup_display( ).
          CATCH /z2ui5/cx_utk_util_error INTO lx.
            client->message_box_display( text = lx->get_text( )
                                         type = `error` ).
        ENDTRY.

      WHEN `TRANSPORT`.
        READ TABLE mt_variant WITH KEY name = mv_name TRANSPORTING NO FIELDS.
        temp4 = sy-subrc.
        IF NOT temp4 = 0.
          client->message_toast_display( `Save the variant before it is transported` ).
          RETURN.
        ENDIF.
        client->popup_destroy( ).
        client->nav_app_call( /z2ui5/cl_utk_pop_show_tr=>factory( ) ).

      WHEN `TEST`.
        on_test( ).

      WHEN `CLOSE`.
        client->popup_destroy( ).
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_transport_back.

    DATA lo_prev      TYPE REF TO object.
    DATA lo_transport TYPE REF TO /z2ui5/cl_utk_pop_show_tr.
    DATA lr_transport TYPE REF TO /z2ui5/cl_utk_util_context=>ty_s_transport.
    DATA lx           TYPE REF TO /z2ui5/cx_utk_util_error.
    DATA temp5 TYPE REF TO /z2ui5/cl_utk_pop_show_tr.
    DATA temp6 TYPE abap_bool.

    TRY.
        lo_prev = client->get_app_prev( ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    TRY.
        temp5 ?= lo_prev.
        temp6 = boolc( temp5 IS BOUND ).
      CATCH cx_sy_move_cast_error.
        temp6 = abap_false.
    ENDTRY.
    IF temp6 = abap_false.
      RETURN.
    ENDIF.

    lo_transport ?= lo_prev.
    IF lo_transport->check_confirmed( ) = abap_false.
      RETURN.
    ENDIF.
    lr_transport ?= lo_transport->value( ).
    IF lr_transport IS NOT BOUND OR lr_transport->transport IS INITIAL.
      client->message_toast_display( `No transport request - nothing recorded` ).
      RETURN.
    ENDIF.

    TRY.
        /z2ui5/cl_utk_var_store=>factory( )->transport( app       = mv_app
                                                      name      = mv_name
                                                      transport = lr_transport->* ).
        client->message_toast_display( |Variant { mv_name } recorded in { lr_transport->transport }| ).
      CATCH /z2ui5/cx_utk_util_error INTO lx.
        client->message_box_display( text = lx->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD on_test.

    DATA lo_source TYPE REF TO /z2ui5/if_utk_var_source.
    DATA ls_data   TYPE /z2ui5/if_utk_var_source=>ty_s_data.
    DATA lx        TYPE REF TO /z2ui5/cx_utk_util_error.

    IF check_lines( ) = abap_false.
      RETURN.
    ENDIF.

    TRY.
        lo_source = /z2ui5/cl_utk_var_sel=>source_of_class( mv_app ).
        ls_data = lo_source->read( /z2ui5/cl_utk_var_sel=>selection_of_values(
            values     = /z2ui5/cl_utk_var_store=>resolve( values_of_lines( ) )
            count_only = abap_true ) ).
        client->message_toast_display( |{ ls_data-count } rows selected| ).
      CATCH /z2ui5/cx_utk_util_error INTO lx.
        client->message_box_display( text = lx->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD check_lines.

    DATA ls_line  TYPE ty_s_line.
    DATA lv_index TYPE i.
      DATA temp7 LIKE sy-subrc.
      DATA temp8 LIKE sy-tabix.

    LOOP AT mt_line INTO ls_line.
      lv_index = sy-tabix.
      temp8 = sy-tabix.
      READ TABLE mt_kind WITH KEY name = ls_line-name TRANSPORTING NO FIELDS.
      temp7 = sy-subrc.
      sy-tabix = temp8.
      IF NOT temp7 = 0.
        client->message_toast_display( |Line { lv_index }: choose a field| ).
        RETURN.
      ENDIF.
      IF ls_line-block < 0 OR ls_line-block > 4.
        client->message_toast_display( |Line { lv_index }: the block is 0 to 4| ).
        RETURN.
      ENDIF.
      IF ls_line-dynamic IS NOT INITIAL
          AND /z2ui5/cl_utk_var_store=>dynamic_value( ls_line-dynamic ) IS INITIAL.
        client->message_toast_display( |Line { lv_index }: { ls_line-dynamic } is no dynamic date| ).
        RETURN.
      ENDIF.
      IF ls_line-dynamic_high IS NOT INITIAL
          AND /z2ui5/cl_utk_var_store=>dynamic_value( ls_line-dynamic_high ) IS INITIAL.
        client->message_toast_display( |Line { lv_index }: { ls_line-dynamic_high } is no dynamic date| ).
        RETURN.
      ENDIF.
    ENDLOOP.

    result = abap_true.

  ENDMETHOD.

  METHOD values_of_lines.

    DATA ls_line  TYPE ty_s_line.
    DATA ls_value LIKE LINE OF result.
    DATA ls_kind  LIKE LINE OF mt_kind.

    LOOP AT mt_line INTO ls_line.
      CLEAR ls_value.
      READ TABLE mt_kind INTO ls_kind WITH KEY name = ls_line-name.
      ls_value-name         = ls_line-name.
      ls_value-kind         = ls_kind-kind.
      ls_value-block        = ls_line-block.
      ls_value-sign         = to_upper( ls_line-sign ).
      ls_value-option       = to_upper( ls_line-option ).
      ls_value-low          = ls_line-low.
      ls_value-high         = ls_line-high.
      ls_value-dynamic      = to_upper( ls_line-dynamic ).
      ls_value-dynamic_high = to_upper( ls_line-dynamic_high ).
      IF ls_value-sign IS INITIAL.
        ls_value-sign = `I`.
      ENDIF.
      IF ls_value-option IS INITIAL.
        ls_value-option = `EQ`.
      ENDIF.
      INSERT ls_value INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD popup_display.

    DATA popup   TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA dialog  TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA form    TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA table   TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA toolbar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA cells   TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA sign    TYPE REF TO /z2ui5/cl_ui5_view_builder.

    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core`
            )->a( n = `xmlns:form` v = `sap.ui.layout.form` ).

    " no afterClose: the dialog also closes on the way to the transport
    " popup, and that must not leave the editor
    dialog = popup->ele( `Dialog`
        )->a( n = `title`         t = |Variants - { mv_app }|
        )->a( n = `contentWidth`  v = `80%`
        )->a( n = `contentHeight` v = `70%` ).

    form = dialog->ele( n = `SimpleForm` ns = `form`
        )->a( n = `editable`        b = abap_true
        )->a( n = `labelSpanL`      v = `3`
        )->a( n = `labelSpanM`      v = `3`
        )->a( n = `adjustLabelSpan` b = abap_false
        )->ele( n = `content` ns = `form` ).

    form->tag( `Label`
        )->a( n = `text` v = `Variant` ).
    form->ele( `ComboBox`
        )->a( n = `value` v = client->_bind( mv_name )
        )->a( n = `items` v = |\{ path: '{ client->_bind_path( mt_variant ) }', templateShareable: false \}|
        )->ele( n = `Item` ns = `core`
            )->a( n = `key`  v = `{NAME}`
            )->a( n = `text` v = `{NAME} {TEXT}` ).
    form->tag( `Button`
        )->a( n = `text`  v = `Load`
        )->a( n = `icon`  v = `sap-icon://open-folder`
        )->a( n = `press` v = client->_event( `LOAD` ) ).

    form->tag( `Label`
        )->a( n = `text` v = `Description`
        )->tag( `Input`
        )->a( n = `value`     v = client->_bind( mv_text )
        )->a( n = `maxLength` v = `50` ).

    form->tag( `Label`
        )->a( n = `text` v = `Shared`
        )->tag( `Switch`
        )->a( n = `state` v = client->_bind( mv_shared )
        )->tag( `Label`
        )->a( n = `text` v = `Protected`
        )->tag( `Switch`
        )->a( n = `state` v = client->_bind( mv_protected ) ).

    table = dialog->ele( `Table`
        )->a( n = `items` v = client->_bind( mt_line )
        )->a( n = `mode`  v = `MultiSelect` ).

    toolbar = table->ele( `headerToolbar`
        )->ele( `OverflowToolbar` ).
    toolbar->tag( `Title`
        )->a( n = `text` v = `Block 0 is the main filter, 1 to 4 further ones; a dynamic date (TODAY-1, MONTH_START, YEAR) replaces low or high`
        )->tag( `ToolbarSpacer`
        )->tag( `Button`
        )->a( n = `text`  v = `Add`
        )->a( n = `icon`  v = `sap-icon://add`
        )->a( n = `press` v = client->_event( `ADD` )
        )->tag( `Button`
        )->a( n = `text`  v = `Remove`
        )->a( n = `icon`  v = `sap-icon://less`
        )->a( n = `press` v = client->_event( `REMOVE` ) ).

    columns = table->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Field` ).
    columns->ele( `Column`
        )->a( n = `width` v = `5rem`
        )->tag( `Text`
        )->a( n = `text` v = `Block` ).
    columns->ele( `Column`
        )->a( n = `width` v = `5rem`
        )->tag( `Text`
        )->a( n = `text` v = `Sign` ).
    columns->ele( `Column`
        )->a( n = `width` v = `6rem`
        )->tag( `Text`
        )->a( n = `text` v = `Option` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Low` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `High` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Dynamic low` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Dynamic high` ).

    cells = table->ele( `items`
        )->ele( `ColumnListItem`
        )->a( n = `selected` v = `{SELKZ}`
        )->ele( `cells` ).

    cells->ele( `ComboBox`
        )->a( n = `selectedKey` v = `{NAME}`
        )->a( n = `items`       v = |\{ path: '{ client->_bind_path( mt_field ) }', templateShareable: false \}|
        )->ele( n = `Item` ns = `core`
            )->a( n = `key`  v = `{NAME}`
            )->a( n = `text` v = `{TEXT}` ).
    cells->tag( `Input`
        )->a( n = `value` v = `{BLOCK}`
        )->a( n = `type`  v = `Number` ).
    sign = cells->ele( `Select`
        )->a( n = `selectedKey` v = `{SIGN}` ).
    sign->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = `I`
        )->a( n = `text` v = `I`
        )->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = `E`
        )->a( n = `text` v = `E` ).
    cells->ele( `Select`
        )->a( n = `selectedKey` v = `{OPTION}`
        )->a( n = `items`       v = |\{ path: '{ client->_bind_path( mt_option ) }', templateShareable: false \}|
        )->ele( n = `Item` ns = `core`
            )->a( n = `key`  v = `{NAME}`
            )->a( n = `text` v = `{TEXT}` ).
    cells->tag( `Input`
        )->a( n = `value` v = `{LOW}`
        )->tag( `Input`
        )->a( n = `value` v = `{HIGH}`
        )->tag( `Input`
        )->a( n = `value`       v = `{DYNAMIC}`
        )->a( n = `placeholder` v = `TODAY-1`
        )->tag( `Input`
        )->a( n = `value`       v = `{DYNAMIC_HIGH}`
        )->a( n = `placeholder` v = `TODAY` ).

    dialog->ele( `buttons`
        )->tag( `Button`
        )->a( n = `text`  v = `Test`
        )->a( n = `icon`  v = `sap-icon://inspection`
        )->a( n = `press` v = client->_event( `TEST` )
        )->tag( `Button`
        )->a( n = `text`  v = `Delete`
        )->a( n = `icon`  v = `sap-icon://delete`
        )->a( n = `press` v = client->_event( `DELETE` )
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
