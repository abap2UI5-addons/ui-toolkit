"! Sample: variants and selection keys read and moved by code, without a
"! selection screen - three parts, each a table named after its methods:
"! the dynamic dates and what they stand for today
"! (z2ui5_cl_utk_var_store=>dynamic_value( )); the values of a variant with
"! their dynamic dates resolved and as the filter that selects the data
"! (resolve( ), filter_of_values( ) - one filter per block); and the
"! selection keys of the system (z2ui5_cl_utk_var_sel=>keys( )). Create
"! saves a key of this sample with a variant of these values for the data
"! source of sample 53; Delete (delete( )) and Transport (transport( ) of
"! the key and of its variant) work on that key only, and ask first.
CLASS /z2ui5/cl_utk_app_smp_56 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_dynamic,
        name  TYPE string,
        value TYPE string,
      END OF ty_s_dynamic.
    TYPES ty_t_dynamic TYPE STANDARD TABLE OF ty_s_dynamic WITH DEFAULT KEY.

    TYPES:
      "! a value of the variant as it is kept, and resolved
      BEGIN OF ty_s_value,
        name     TYPE string,
        block    TYPE i,
        option   TYPE string,
        low      TYPE string,
        high     TYPE string,
        low_now  TYPE string,
        high_now TYPE string,
      END OF ty_s_value.
    TYPES ty_t_value TYPE STANDARD TABLE OF ty_s_value WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_key,
        key     TYPE string,
        source  TYPE string,
        variant TYPE string,
        text    TYPE string,
        "! the key of this sample - the only one it deletes and transports
        own     TYPE abap_bool,
      END OF ty_s_key.
    TYPES ty_t_key TYPE STANDARD TABLE OF ty_s_key WITH DEFAULT KEY.

    DATA mt_dynamic TYPE ty_t_dynamic.
    DATA mt_value   TYPE ty_t_value.
    "! the WHERE clause of the main filter (block 0) and of block 1
    DATA mv_where_0 TYPE string.
    DATA mv_where_1 TYPE string.
    DATA mt_key     TYPE ty_t_key.

  PROTECTED SECTION.
    "! the key of this sample, and the name of its variant
    CONSTANTS cv_key TYPE string VALUE `UTK_SMP_56`.

    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

    "! the values of the sample's variant - made up, two blocks, a dynamic date
    METHODS variant_values
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_var_store=>ty_t_value.

    "! the first two tables - no database
    METHODS dynamics_show.
    METHODS values_show.

    "! every selection key of the system
    METHODS keys_read.

    "! the app the variant is kept under - the data source of sample 53
    METHODS source_name
      RETURNING
        VALUE(result) TYPE string.

    METHODS key_create.
    "! after the user said yes
    METHODS key_delete.
    "! on the request the user chose
    METHODS key_transport
      IMPORTING
        transport TYPE /z2ui5/cl_utk_util_context=>ty_s_transport.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_56 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      dynamics_show( ).
      values_show( ).
      keys_read( ).
      view_display( ).
    ELSEIF client->check_on_nav_back( ) IS NOT INITIAL.
      " the way back from a popup - before check_on_navigated( ), which is
      " true then too
      view_display( ).
      on_navigation( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD variant_values.

    " a line per range line. FLDATE has no dates but two dynamic ones - the
    " current month, whenever the variant is read; CONNID is in block 1, a
    " further filter next to the main one
    DATA temp1 TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    CLEAR temp2.
    temp2-name = `CARRID`.
    temp2-kind = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    temp2-sign = `I`.
    temp2-option = `EQ`.
    temp2-low = `LH`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-name = `FLDATE`.
    temp2-kind = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    temp2-sign = `I`.
    temp2-option = `BT`.
    temp2-dynamic = /z2ui5/cl_utk_var_store=>cs_dynamic-month_start.
    temp2-dynamic_high = /z2ui5/cl_utk_var_store=>cs_dynamic-month_end.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-name = `CONNID`.
    temp2-kind = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    temp2-sign = `I`.
    temp2-option = `GE`.
    temp2-low = `0400`.
    temp2-block = 1.
    INSERT temp2 INTO TABLE temp1.
    result = temp1.

  ENDMETHOD.

  METHOD dynamics_show.

    " the names a value of a variant may carry in DYNAMIC / DYNAMIC_HIGH -
    " TODAY and YEAR also with an offset
    DATA temp3 TYPE string_table.
    DATA lt_name LIKE temp3.
    DATA lv_name LIKE LINE OF lt_name.
      DATA temp5 TYPE /z2ui5/cl_utk_app_smp_56=>ty_s_dynamic.
    CLEAR temp3.
    INSERT /z2ui5/cl_utk_var_store=>cs_dynamic-today INTO TABLE temp3.
    INSERT `TODAY-7` INTO TABLE temp3.
    INSERT /z2ui5/cl_utk_var_store=>cs_dynamic-month_start INTO TABLE temp3.
    INSERT /z2ui5/cl_utk_var_store=>cs_dynamic-month_end INTO TABLE temp3.
    INSERT /z2ui5/cl_utk_var_store=>cs_dynamic-prev_month_start INTO TABLE temp3.
    INSERT /z2ui5/cl_utk_var_store=>cs_dynamic-prev_month_end INTO TABLE temp3.
    INSERT /z2ui5/cl_utk_var_store=>cs_dynamic-year_start INTO TABLE temp3.
    INSERT /z2ui5/cl_utk_var_store=>cs_dynamic-year_end INTO TABLE temp3.
    INSERT /z2ui5/cl_utk_var_store=>cs_dynamic-year INTO TABLE temp3.
    INSERT `YEAR-1` INTO TABLE temp3.
    lt_name = temp3.

    CLEAR mt_dynamic.
    LOOP AT lt_name INTO lv_name.
      " on today - a second parameter takes another day, for a test
      CLEAR temp5.
      temp5-name = lv_name.
      temp5-value = /z2ui5/cl_utk_var_store=>dynamic_value( lv_name ).
      INSERT temp5 INTO TABLE mt_dynamic.
    ENDLOOP.

  ENDMETHOD.

  METHOD values_show.

    DATA lt_kept TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA lt_now TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA ls_kept LIKE LINE OF lt_kept.
      DATA ls_now LIKE LINE OF lt_now.
      FIELD-SYMBOLS <temp1> LIKE LINE OF lt_now.
      DATA temp2 LIKE sy-tabix.
      DATA temp6 TYPE /z2ui5/cl_utk_app_smp_56=>ty_s_value.
      DATA temp3 TYPE /z2ui5/cl_utk_app_smp_56=>ty_s_value-low.
      DATA temp4 TYPE /z2ui5/cl_utk_app_smp_56=>ty_s_value-high.
    lt_kept = variant_values( ).
    " resolve( ): the same lines, the dynamic dates written into low and high
    lt_now  = /z2ui5/cl_utk_var_store=>resolve( lt_kept ).

    CLEAR mt_value.
    LOOP AT lt_kept INTO ls_kept.
      temp2 = sy-tabix.
      READ TABLE lt_now INDEX sy-tabix ASSIGNING <temp1>.
      sy-tabix = temp2.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_now = <temp1>.
      CLEAR temp6.
      temp6-name = ls_kept-name.
      temp6-block = ls_kept-block.
      temp6-option = ls_kept-option.
      IF ls_kept-dynamic IS NOT INITIAL.
        temp3 = ls_kept-dynamic.
      ELSE.
        temp3 = ls_kept-low.
      ENDIF.
      temp6-low = temp3.
      IF ls_kept-dynamic_high IS NOT INITIAL.
        temp4 = ls_kept-dynamic_high.
      ELSE.
        temp4 = ls_kept-high.
      ENDIF.
      temp6-high = temp4.
      temp6-low_now = ls_now-low.
      temp6-high_now = ls_now-high.
      INSERT temp6 INTO TABLE mt_value.
    ENDLOOP.

    " filter_of_values( ): one block of the values as a filter - an entry per
    " field with its range, what filter_get_sql_where( ) and filter_itab( )
    " take. A variant selects data this way without a selection screen
    mv_where_0 = /z2ui5/cl_utk_util_context=>filter_get_sql_where(
                     /z2ui5/cl_utk_var_store=>filter_of_values( lt_now ) ).
    mv_where_1 = /z2ui5/cl_utk_util_context=>filter_get_sql_where(
                     /z2ui5/cl_utk_var_store=>filter_of_values( values = lt_now
                                                               block  = 1 ) ).

  ENDMETHOD.

  METHOD keys_read.
        DATA temp7 TYPE /z2ui5/cl_utk_var_sel=>ty_t_key.
        DATA ls_key LIKE LINE OF temp7.
          DATA temp8 TYPE /z2ui5/cl_utk_app_smp_56=>ty_s_key.
          DATA temp1 TYPE xsdboolean.
        DATA lx_error TYPE REF TO cx_root.

    CLEAR mt_key.
    TRY.
        " keys( ): every selection key, by key
        temp7 = /z2ui5/cl_utk_var_sel=>keys( ).
        LOOP AT temp7 INTO ls_key.
          CLEAR temp8.
          temp8-key = ls_key-key.
          temp8-source = ls_key-source.
          temp8-variant = ls_key-variant.
          temp8-text = ls_key-text.
          temp1 = boolc( ls_key-key = cv_key ).
          temp8-own = temp1.
          INSERT temp8 INTO TABLE mt_key.
        ENDLOOP.
      CATCH cx_root INTO lx_error.
        " a system the keys cannot be read on: the text instead of a dump
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD source_name.

    " sample 53 is a data source - its variants are kept under its class
    DATA temp9 TYPE REF TO /z2ui5/cl_utk_app_smp_53.
    CREATE OBJECT temp9 TYPE /z2ui5/cl_utk_app_smp_53.
    result = /z2ui5/cl_utk_var_sel=>app_of_source( temp9 ).

  ENDMETHOD.

  METHOD on_event.

    CASE client->get_event( ).

      WHEN `CREATE`.
        key_create( ).

      WHEN `DELETE`.
        " the key comes from the browser - only the sample's own is deleted
        IF client->get_event_arg( ) = cv_key.
          client->nav_app_call( /z2ui5/cl_utk_pop_confirm=>factory(
              i_question_text       = |Delete the selection key { cv_key } and its variant?|
              i_title               = `Delete Selection Key`
              i_button_text_confirm = `Delete` ) ).
        ENDIF.

      WHEN `TRANSPORT`.
        IF client->get_event_arg( ) <> cv_key.
          RETURN.
        ENDIF.
        " table keys are recorded on Standard ABAP only - transport( ) writes
        " nothing on ABAP Cloud, so the sample says so instead
        IF /z2ui5/cl_utk_util_context=>check_abap_cloud( ) = abap_true.
          client->message_box_display( `A selection key is not recorded on a transport request on ABAP Cloud.` ).
          RETURN.
        ENDIF.
        " the popup is the question: Cancel and No Transport write nothing
        client->nav_app_call( /z2ui5/cl_utk_pop_show_tr=>factory(
            i_title = |Transport Request for the Key { cv_key }| ) ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_navigation.

    DATA lo_prev TYPE REF TO /z2ui5/if_app.
        DATA temp10 TYPE REF TO /z2ui5/cl_utk_pop_confirm.
        DATA temp11 TYPE REF TO /z2ui5/cl_utk_pop_show_tr.
        DATA lo_transport LIKE temp11.
    lo_prev = client->get_app_prev( ).

    TRY.
        temp10 ?= lo_prev.
        IF temp10->check_confirmed( ) = abap_true.
          key_delete( ).
        ENDIF.
        RETURN.
      CATCH cx_sy_move_cast_error ##NO_HANDLER.
    ENDTRY.

    TRY.
        temp11 ?= lo_prev.
        lo_transport = temp11.
        IF lo_transport->check_confirmed( ) = abap_false OR lo_transport->value_string( ) IS INITIAL.
          client->message_toast_display( `No transport request - nothing recorded` ).
        ELSE.
          key_transport( lo_transport->ms_transport ).
        ENDIF.
      CATCH cx_sy_move_cast_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD key_create.
        DATA temp12 TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.
        DATA temp13 TYPE /z2ui5/cl_utk_var_sel=>ty_s_key.
        DATA lx_error TYPE REF TO cx_root.

    TRY.
        " the variant - a shared one would be a central variant - and the
        " key that names the source and the variant
        CLEAR temp12.
        temp12-name = cv_key.
        temp12-text = `Lufthansa, this month`.
        temp12-values = variant_values( ).
        /z2ui5/cl_utk_var_store=>factory( )->save( app     = source_name( )
                                                  variant = temp12 ).
        CLEAR temp13.
        temp13-key = cv_key.
        temp13-source = source_name( ).
        temp13-variant = cv_key.
        temp13-text = `Sample 56 - Lufthansa, this month`.
        /z2ui5/cl_utk_var_sel=>save( temp13 ).
        client->message_toast_display( |Key { cv_key } saved - sample 53 runs it| ).
      CATCH cx_root INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.
    keys_read( ).

  ENDMETHOD.

  METHOD key_delete.
        DATA lx_error TYPE REF TO cx_root.

    TRY.
        " delete( ) removes the key only - its variant is the store's
        /z2ui5/cl_utk_var_sel=>delete( cv_key ).
        /z2ui5/cl_utk_var_store=>factory( )->delete( app  = source_name( )
                                                    name = cv_key ).
        client->message_toast_display( |Key { cv_key } and its variant deleted| ).
      CATCH cx_root INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.
    keys_read( ).

  ENDMETHOD.

  METHOD key_transport.
        DATA lx_error TYPE REF TO cx_root.

    TRY.
        " the key and the variant are two rows: each goes with its own
        " transport( ). iv_commit = abap_false leaves the COMMIT WORK to the
        " caller, so that both are recorded or neither
        /z2ui5/cl_utk_var_sel=>transport( key       = cv_key
                                         transport = transport
                                         iv_commit = abap_false ).
        /z2ui5/cl_utk_var_store=>factory( )->transport( app       = source_name( )
                                                       name      = cv_key
                                                       transport = transport
                                                       iv_commit = abap_false ).
        COMMIT WORK AND WAIT.
        client->message_toast_display( |Key { cv_key } and its variant recorded on { transport-transport }| ).
      CATCH cx_root INTO lx_error.
        " no key yet, or the request refuses the entries
        ROLLBACK WORK.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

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
            )->a( n = `title`          v = `abap2UI5 - Variants and Selection Keys by Code`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `class`          v = `sapUiContentPadding` ).

    page->ele( `Table`
        )->a( n = `headerText` v = `Dynamic dates, today - z2ui5_cl_utk_var_store=>dynamic_value( )`
        )->a( n = `items`      v = client->_bind( mt_dynamic )
        )->ele( `columns`
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Dynamic date`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Value`
            )->end(
        )->end(
        )->ele( `items`
            )->ele( `ColumnListItem`
                )->tag( `Text`
                    )->a( n = `text` v = `{NAME}`
                )->tag( `Text`
                    )->a( n = `text` v = `{VALUE}` ).

    page->ele( `Table`
        )->a( n = `headerText` v = `A variant resolved, and as a filter - resolve( ), filter_of_values( )`
        )->a( n = `items`      v = client->_bind( mt_value )
        )->ele( `columns`
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Field`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Block`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Option`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Kept: from - to`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Resolved: from - to`
            )->end(
        )->end(
        )->ele( `items`
            )->ele( `ColumnListItem`
                )->tag( `Text`
                    )->a( n = `text` v = `{NAME}`
                )->tag( `Text`
                    )->a( n = `text` v = `{BLOCK}`
                )->tag( `Text`
                    )->a( n = `text` v = `{OPTION}`
                )->tag( `Text`
                    )->a( n = `text` v = `{LOW} {HIGH}`
                )->tag( `Text`
                    )->a( n = `text` v = `{LOW_NOW} {HIGH_NOW}` ).

    page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMarginBottom`
        )->tag( `ObjectStatus`
            )->a( n = `title` v = `WHERE of the main filter (block 0)`
            )->a( n = `text`  v = client->_bind( mv_where_0 )
        )->tag( `ObjectStatus`
            )->a( n = `title` v = `WHERE of block 1`
            )->a( n = `text`  v = client->_bind( mv_where_1 ) ).

    page->ele( `Table`
        )->a( n = `items`      v = client->_bind( mt_key )
        )->a( n = `noDataText` v = `No selection key yet - Create saves the key of this sample`
        )->ele( `headerToolbar`
            )->ele( `Toolbar`
                )->tag( `Title`
                    )->a( n = `text` v = `Selection keys - z2ui5_cl_utk_var_sel=>keys( ), delete( ), transport( )`
                )->tag( `ToolbarSpacer`
                )->tag( `Button`
                    )->a( n = `text`  v = |Create the Key { cv_key }|
                    )->a( n = `press` v = client->_event( `CREATE` )
            )->end(
        )->end(
        )->ele( `columns`
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Key`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Data source`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Variant`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Text`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Only the key of this sample`
            )->end(
        )->end(
        )->ele( `items`
            )->ele( `ColumnListItem`
                )->tag( `Text`
                    )->a( n = `text` v = `{KEY}`
                )->tag( `Text`
                    )->a( n = `text` v = `{SOURCE}`
                )->tag( `Text`
                    )->a( n = `text` v = `{VARIANT}`
                )->tag( `Text`
                    )->a( n = `text` v = `{TEXT}`
                )->ele( `HBox`
                    )->tag( `Button`
                        )->a( n = `text`    v = `Delete...`
                        )->a( n = `enabled` v = `{OWN}`
                        )->a( n = `press`   v = client->_event( val = `DELETE`
                                                                arg = `${KEY}` )
                    )->tag( `Button`
                        )->a( n = `text`    v = `Transport...`
                        )->a( n = `enabled` v = `{OWN}`
                        )->a( n = `class`   v = `sapUiTinyMarginBegin`
                        )->a( n = `press`   v = client->_event( val = `TRANSPORT`
                                                                arg = `${KEY}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
