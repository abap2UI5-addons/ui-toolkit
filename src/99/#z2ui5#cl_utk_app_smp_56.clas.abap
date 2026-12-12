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
    TYPES ty_t_dynamic TYPE STANDARD TABLE OF ty_s_dynamic WITH EMPTY KEY.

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
    TYPES ty_t_value TYPE STANDARD TABLE OF ty_s_value WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_key,
        key     TYPE string,
        source  TYPE string,
        variant TYPE string,
        text    TYPE string,
        "! the key of this sample - the only one it deletes and transports
        own     TYPE abap_bool,
      END OF ty_s_key.
    TYPES ty_t_key TYPE STANDARD TABLE OF ty_s_key WITH EMPTY KEY.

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

    IF client->check_on_init( ).
      dynamics_show( ).
      values_show( ).
      keys_read( ).
      view_display( ).
    ELSEIF client->check_on_nav_back( ).
      " the way back from a popup - before check_on_navigated( ), which is
      " true then too
      view_display( ).
      on_navigation( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD variant_values.

    " a line per range line. FLDATE has no dates but two dynamic ones - the
    " current month, whenever the variant is read; CONNID is in block 1, a
    " further filter next to the main one
    result = VALUE #(
        ( name = `CARRID` kind = /z2ui5/cl_utk_var_store=>cs_kind-select_option
          sign = `I` option = `EQ` low = `LH` )
        ( name = `FLDATE` kind = /z2ui5/cl_utk_var_store=>cs_kind-select_option
          sign = `I` option = `BT`
          dynamic      = /z2ui5/cl_utk_var_store=>cs_dynamic-month_start
          dynamic_high = /z2ui5/cl_utk_var_store=>cs_dynamic-month_end )
        ( name = `CONNID` kind = /z2ui5/cl_utk_var_store=>cs_kind-select_option
          sign = `I` option = `GE` low = `0400` block = 1 ) ).

  ENDMETHOD.

  METHOD dynamics_show.

    " the names a value of a variant may carry in DYNAMIC / DYNAMIC_HIGH -
    " TODAY and YEAR also with an offset
    DATA(lt_name) = VALUE string_table( ( /z2ui5/cl_utk_var_store=>cs_dynamic-today )
                                        ( `TODAY-7` )
                                        ( /z2ui5/cl_utk_var_store=>cs_dynamic-month_start )
                                        ( /z2ui5/cl_utk_var_store=>cs_dynamic-month_end )
                                        ( /z2ui5/cl_utk_var_store=>cs_dynamic-prev_month_start )
                                        ( /z2ui5/cl_utk_var_store=>cs_dynamic-prev_month_end )
                                        ( /z2ui5/cl_utk_var_store=>cs_dynamic-year_start )
                                        ( /z2ui5/cl_utk_var_store=>cs_dynamic-year_end )
                                        ( /z2ui5/cl_utk_var_store=>cs_dynamic-year )
                                        ( `YEAR-1` ) ).

    CLEAR mt_dynamic.
    LOOP AT lt_name INTO DATA(lv_name).
      " on today - a second parameter takes another day, for a test
      INSERT VALUE #( name  = lv_name
                      value = /z2ui5/cl_utk_var_store=>dynamic_value( lv_name ) ) INTO TABLE mt_dynamic.
    ENDLOOP.

  ENDMETHOD.

  METHOD values_show.

    DATA(lt_kept) = variant_values( ).
    " resolve( ): the same lines, the dynamic dates written into low and high
    DATA(lt_now)  = /z2ui5/cl_utk_var_store=>resolve( lt_kept ).

    CLEAR mt_value.
    LOOP AT lt_kept INTO DATA(ls_kept).
      DATA(ls_now) = lt_now[ sy-tabix ].
      INSERT VALUE #( name     = ls_kept-name
                      block    = ls_kept-block
                      option   = ls_kept-option
                      low      = COND #( WHEN ls_kept-dynamic IS NOT INITIAL THEN ls_kept-dynamic ELSE ls_kept-low )
                      high     = COND #( WHEN ls_kept-dynamic_high IS NOT INITIAL THEN ls_kept-dynamic_high ELSE ls_kept-high )
                      low_now  = ls_now-low
                      high_now = ls_now-high ) INTO TABLE mt_value.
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

    CLEAR mt_key.
    TRY.
        " keys( ): every selection key, by key
        LOOP AT /z2ui5/cl_utk_var_sel=>keys( ) INTO DATA(ls_key).
          INSERT VALUE #( key     = ls_key-key
                          source  = ls_key-source
                          variant = ls_key-variant
                          text    = ls_key-text
                          own     = xsdbool( ls_key-key = cv_key ) ) INTO TABLE mt_key.
        ENDLOOP.
      CATCH cx_root INTO DATA(lx_error).
        " a system the keys cannot be read on: the text instead of a dump
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD source_name.

    " sample 53 is a data source - its variants are kept under its class
    result = /z2ui5/cl_utk_var_sel=>app_of_source( NEW /z2ui5/cl_utk_app_smp_53( ) ).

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

    DATA(lo_prev) = client->get_app_prev( ).

    TRY.
        IF CAST /z2ui5/cl_utk_pop_confirm( lo_prev )->check_confirmed( ) = abap_true.
          key_delete( ).
        ENDIF.
        RETURN.
      CATCH cx_sy_move_cast_error ##NO_HANDLER.
    ENDTRY.

    TRY.
        DATA(lo_transport) = CAST /z2ui5/cl_utk_pop_show_tr( lo_prev ).
        IF lo_transport->check_confirmed( ) = abap_false OR lo_transport->value_string( ) IS INITIAL.
          client->message_toast_display( `No transport request - nothing recorded` ).
        ELSE.
          key_transport( lo_transport->ms_transport ).
        ENDIF.
      CATCH cx_sy_move_cast_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD key_create.

    TRY.
        " the variant - a shared one would be a central variant - and the
        " key that names the source and the variant
        /z2ui5/cl_utk_var_store=>factory( )->save( app     = source_name( )
                                                  variant = VALUE #( name   = cv_key
                                                                     text   = `Lufthansa, this month`
                                                                     values = variant_values( ) ) ).
        /z2ui5/cl_utk_var_sel=>save( VALUE #( key     = cv_key
                                             source  = source_name( )
                                             variant = cv_key
                                             text    = `Sample 56 - Lufthansa, this month` ) ).
        client->message_toast_display( |Key { cv_key } saved - sample 53 runs it| ).
      CATCH cx_root INTO DATA(lx_error).
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.
    keys_read( ).

  ENDMETHOD.

  METHOD key_delete.

    TRY.
        " delete( ) removes the key only - its variant is the store's
        /z2ui5/cl_utk_var_sel=>delete( cv_key ).
        /z2ui5/cl_utk_var_store=>factory( )->delete( app  = source_name( )
                                                    name = cv_key ).
        client->message_toast_display( |Key { cv_key } and its variant deleted| ).
      CATCH cx_root INTO DATA(lx_error).
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.
    keys_read( ).

  ENDMETHOD.

  METHOD key_transport.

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
      CATCH cx_root INTO DATA(lx_error).
        " no key yet, or the request refuses the entries
        ROLLBACK WORK.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD view_display.

    DATA(view) = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    DATA(page) = view->ele( `Shell`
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
