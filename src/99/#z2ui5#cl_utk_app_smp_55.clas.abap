"! Sample: select-options for a filter the app keeps itself, and the
"! variant popups called by the app. z2ui5_cl_utk_var_filter=>factory_by_filter( )
"! renders the select-options of the app's own table inline, without the
"! Load and Save of factory_by_name( ) (sample 51); the toolbar of the app
"! opens z2ui5_cl_utk_var_pop_save and z2ui5_cl_utk_var_pop_read under a
"! handle of its own, reads the default variant without a popup
"! (read_default( )) and opens the same filter as a popup
"! (z2ui5_cl_utk_pop_filter=>factory( )). Go filters the table with
"! filter_itab( ). The fields of the table have no data element, so the app
"! passes the labels of the Name column (t_label) - variants and the filter
"! keep the technical names. texts gives the select-options a title;
"! Deutsch / English switches their buttons and the range popup between
"! German and English (set_language( ), texts_by_language( )). Lufthansa
"! sets a value by code (set_value( ), as a start parameter would), Go tells
"! when nothing is restricted (is_empty( )) and shows the range of the
"! airline (range( )).
CLASS /z2ui5/cl_utk_app_smp_55 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_flight,
        carrid   TYPE string,
        connid   TYPE string,
        cityfrom TYPE string,
        cityto   TYPE string,
        seats    TYPE i,
      END OF ty_s_flight.
    TYPES ty_t_flight TYPE STANDARD TABLE OF ty_s_flight WITH EMPTY KEY.

    DATA mt_flight TYPE ty_t_flight.
    "! the select-options - public, their table is bound to them
    DATA mo_filter TYPE REF TO /z2ui5/cl_utk_var_filter.

  PROTECTED SECTION.
    "! the handle the variants of this sample are kept under
    CONSTANTS cv_handle TYPE string VALUE `UTK_SMP_55`.

    CONSTANTS:
      "! the nav tags of the popups the app opens itself - the select-options
      "! tag their own (the range popup of a field)
      BEGIN OF cs_tag,
        save   TYPE string VALUE `SMP_SAVE`,
        load   TYPE string VALUE `SMP_LOAD`,
        filter TYPE string VALUE `SMP_FILTER`,
      END OF cs_tag.

    DATA client TYPE REF TO /z2ui5/if_client.
    "! abap_true: the select-options speak German
    DATA mv_german TYPE abap_bool.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

    METHODS flights
      RETURNING
        VALUE(result) TYPE ty_t_flight.

    "! what the select-options call the fields of ty_s_flight
    METHODS labels
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.

    "! mt_flight: the flights the filter lets through
    METHODS select.

    "! the ranges of a variant or of the filter popup into the select-options
    "! - only for the fields they have
    METHODS filter_take
      IMPORTING
        filter TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_55 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      mt_flight = flights( ).
      " a filter the app keeps: one line per field of the table, no variants
      mo_filter = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                      val     = /z2ui5/cl_utk_util_context=>filter_get_multi_by_data( mt_flight )
                      t_label = labels( )
                      " the title of the select-options; the other texts
                      " (buttons, columns, range popup) are English here
                      texts   = VALUE #( title = `Flights` ) ).
      view_display( ).
    ELSEIF client->check_on_nav_back( ).
      " back from a popup: the select-options take the return of the range
      " popup they opened, every other one is the app's
      IF mo_filter->main( client ) = abap_false.
        on_navigation( ).
      ENDIF.
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      " the events of the select-options first - abap_false: not one of theirs
      IF mo_filter->main( client ) = abap_false.
        on_event( ).
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get_event( ).

      WHEN `GO`.
        select( ).
        IF mo_filter->is_empty( ) = abap_true.
          client->message_toast_display( `No restriction - all flights` ).
        ELSE.
          client->message_toast_display( |Airline: { lines( mo_filter->range( `CARRID` ) ) } condition(s)| ).
        ENDIF.

      WHEN `LANGUAGE`.
        " the texts of the select-options and their range popup - the title
        " the app gave stays
        mv_german = boolc( mv_german = abap_false ).
        mo_filter->set_language( COND string( WHEN mv_german = abap_true THEN `DE` ELSE `EN` ) ).
        view_display( ).

      WHEN `LUFTHANSA`.
        " a value set by code, as a start parameter of the app would
        mo_filter->set_value( name  = `CARRID`
                              val   = `lh`
                              upper = abap_true ).
        select( ).

      WHEN `VARIANT_SAVE`.
        client->nav_app_call( app = /z2ui5/cl_utk_var_pop_save=>factory( val         = mo_filter->result( )
                                                                        var_handle1 = cv_handle )
                              tag = cs_tag-save ).

      WHEN `VARIANT_LOAD`.
        client->nav_app_call( app = /z2ui5/cl_utk_var_pop_read=>factory( var_handle1 = cv_handle )
                              tag = cs_tag-load ).

      WHEN `VARIANT_DEFAULT`.
        " the default variant of the user, else the shared one - no popup
        DATA(ls_default) = /z2ui5/cl_utk_var_pop_read=>read_default( var_handle1 = cv_handle ).
        IF ls_default-s_variant IS INITIAL.
          client->message_toast_display( `No default variant - save one as default first` ).
        ELSE.
          filter_take( ls_default-t_filter ).
          select( ).
          client->message_toast_display( |Default variant { ls_default-s_variant-name } applied| ).
        ENDIF.

      WHEN `FILTER_POPUP`.
        " the same filter as a popup - it hands the changed filter back
        client->nav_app_call( app = /z2ui5/cl_utk_pop_filter=>factory( val     = mo_filter->result( )-t_filter
                                                                      t_label = labels( ) )
                              tag = cs_tag-filter ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_navigation.

    DATA(lo_prev) = client->get_app_prev( ).

    TRY.
        CASE client->get_nav_tag( ).

          WHEN cs_tag-save.
            IF CAST /z2ui5/cl_utk_var_pop_save( lo_prev )->result( )-check_confirmed = abap_true.
              client->message_toast_display( `Variant saved` ).
            ENDIF.

          WHEN cs_tag-load.
            DATA(ls_read) = CAST /z2ui5/cl_utk_var_pop_read( lo_prev )->result( ).
            IF ls_read-check_confirmed = abap_true.
              filter_take( ls_read-t_filter ).
              select( ).
              client->message_toast_display( |Variant { ls_read-s_variant-name } loaded| ).
            ENDIF.

          WHEN cs_tag-filter.
            DATA(ls_filter) = CAST /z2ui5/cl_utk_pop_filter( lo_prev )->result( ).
            IF ls_filter-check_confirmed = abap_true.
              filter_take( ls_filter-t_filter ).
              select( ).
            ENDIF.

        ENDCASE.
      CATCH cx_sy_move_cast_error.
        " not the popup of the tag - nothing to take over
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD filter_take.

    DATA ls_result TYPE /z2ui5/cl_utk_var_filter=>ty_s_result.

    " a variant saved for an older shape of the table may name fields the
    " table no longer has - the fields of the select-options decide
    ls_result = mo_filter->result( ).
    LOOP AT ls_result-t_filter ASSIGNING FIELD-SYMBOL(<ls_field>).
      CLEAR: <ls_field>-t_range, <ls_field>-t_token.
      READ TABLE filter INTO DATA(ls_given) WITH KEY name = <ls_field>-name.
      IF sy-subrc = 0.
        <ls_field>-t_range = ls_given-t_range.
        <ls_field>-t_token = /z2ui5/cl_utk_util_context=>filter_get_token_t_by_range_t( <ls_field>-t_range ).
      ENDIF.
    ENDLOOP.
    mo_filter->ms_result = ls_result.

  ENDMETHOD.

  METHOD select.

    mt_flight = flights( ).
    /z2ui5/cl_utk_util_context=>filter_itab( EXPORTING filter = mo_filter->result( )-t_filter
                                            CHANGING  val    = mt_flight ).

  ENDMETHOD.

  METHOD flights.

    result = VALUE #( ( carrid = `LH` connid = `0400` cityfrom = `Frankfurt` cityto = `New York`  seats = 280 )
                      ( carrid = `LH` connid = `0402` cityfrom = `Frankfurt` cityto = `Chicago`   seats = 260 )
                      ( carrid = `LH` connid = `2402` cityfrom = `Frankfurt` cityto = `Berlin`    seats = 180 )
                      ( carrid = `AA` connid = `0017` cityfrom = `New York`  cityto = `San Francisco` seats = 240 )
                      ( carrid = `AA` connid = `0064` cityfrom = `San Francisco` cityto = `New York` seats = 240 )
                      ( carrid = `SQ` connid = `0002` cityfrom = `Singapore` cityto = `San Francisco` seats = 380 )
                      ( carrid = `SQ` connid = `0015` cityfrom = `San Francisco` cityto = `Singapore` seats = 380 )
                      ( carrid = `JL` connid = `0407` cityfrom = `Tokyo`     cityto = `Frankfurt` seats = 300 ) ).

  ENDMETHOD.

  METHOD labels.

    result = VALUE #( ( name = `CARRID`   label = `Airline` )
                      ( name = `CONNID`   label = `Flight Number` )
                      ( name = `CITYFROM` label = `Departure City` )
                      ( name = `CITYTO`   label = `Arrival City` )
                      ( name = `SEATS`    label = `Seats` ) ).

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
            )->a( n = `title`          v = `abap2UI5 - Select-Options and Variants of the App`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    DATA(panel) = page->ele( `Panel`
        )->a( n = `expandable` v = `true`
        )->a( n = `expanded`   v = `true`
        )->a( n = `headerText` v = `Selection` ).
    mo_filter->set_output( client = client
                           view   = panel ).

    DATA(table) = page->ele( `Table`
        )->a( n = `items` v = client->_bind( mt_flight ) ).
    table->ele( `headerToolbar`
        )->ele( `OverflowToolbar`
            )->tag( `Title`
                )->a( n = `text` v = `Flights`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`  v = COND string( WHEN mv_german = abap_true THEN `English` ELSE `Deutsch` )
                )->a( n = `icon`  v = `sap-icon://globe`
                )->a( n = `press` v = client->_event( `LANGUAGE` )
            )->tag( `Button`
                )->a( n = `text`  v = `Lufthansa`
                )->a( n = `press` v = client->_event( `LUFTHANSA` )
            )->tag( `Button`
                )->a( n = `text`  v = `Filter as Popup...`
                )->a( n = `icon`  v = `sap-icon://filter`
                )->a( n = `press` v = client->_event( `FILTER_POPUP` )
            )->tag( `Button`
                )->a( n = `text`  v = `Load Variant...`
                )->a( n = `press` v = client->_event( `VARIANT_LOAD` )
            )->tag( `Button`
                )->a( n = `text`  v = `Save Variant...`
                )->a( n = `press` v = client->_event( `VARIANT_SAVE` )
            )->tag( `Button`
                )->a( n = `text`  v = `Default Variant`
                )->a( n = `press` v = client->_event( `VARIANT_DEFAULT` )
            )->tag( `Button`
                )->a( n = `text`  v = `Go`
                )->a( n = `type`  v = `Emphasized`
                )->a( n = `press` v = client->_event( `GO` ) ).

    DATA(columns) = table->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Airline` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Connection` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `From` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `To` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Seats` ).
    table->ele( `items`
        )->ele( `ColumnListItem`
            )->tag( `Text`
                )->a( n = `text` v = `{CARRID}`
            )->tag( `Text`
                )->a( n = `text` v = `{CONNID}`
            )->tag( `Text`
                )->a( n = `text` v = `{CITYFROM}`
            )->tag( `Text`
                )->a( n = `text` v = `{CITYTO}`
            )->tag( `Text`
                )->a( n = `text` v = `{SEATS}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
