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
    TYPES ty_t_flight TYPE STANDARD TABLE OF ty_s_flight WITH DEFAULT KEY.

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
      DATA temp1 TYPE /z2ui5/cl_utk_var_filter=>ty_s_texts.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mt_flight = flights( ).
      " a filter the app keeps: one line per field of the table, no variants
      CLEAR temp1.
      temp1-title = `Flights`.
      mo_filter = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                      val     = /z2ui5/cl_utk_util_context=>filter_get_multi_by_data( mt_flight )
                      t_label = labels( )
                      " the title of the select-options; the other texts
                      " (buttons, columns, range popup) are English here
                      texts   = temp1 ).
      view_display( ).
    ELSEIF client->check_on_nav_back( ) IS NOT INITIAL.
      " back from a popup: the select-options take the return of the range
      " popup they opened, every other one is the app's
      IF mo_filter->main( client ) = abap_false.
        on_navigation( ).
      ENDIF.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      " the events of the select-options first - abap_false: not one of theirs
      IF mo_filter->main( client ) = abap_false.
        on_event( ).
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA temp2 TYPE string.
        DATA ls_default TYPE /z2ui5/cl_utk_var_pop_read=>ty_s_result.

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
        IF mv_german = abap_true.
          temp2 = `DE`.
        ELSE.
          temp2 = `EN`.
        ENDIF.
        mo_filter->set_language( temp2 ).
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
        ls_default = /z2ui5/cl_utk_var_pop_read=>read_default( var_handle1 = cv_handle ).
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

    DATA lo_prev TYPE REF TO /z2ui5/if_app.
            DATA temp3 TYPE REF TO /z2ui5/cl_utk_var_pop_save.
            DATA temp4 TYPE REF TO /z2ui5/cl_utk_var_pop_read.
            DATA ls_read TYPE /z2ui5/cl_utk_var_pop_read=>ty_s_result.
            DATA temp5 TYPE REF TO /z2ui5/cl_utk_pop_filter.
            DATA ls_filter TYPE /z2ui5/cl_utk_pop_filter=>ty_s_result.
    lo_prev = client->get_app_prev( ).

    TRY.
        CASE client->get_nav_tag( ).

          WHEN cs_tag-save.
            temp3 ?= lo_prev.
            IF temp3->result( )-check_confirmed = abap_true.
              client->message_toast_display( `Variant saved` ).
            ENDIF.

          WHEN cs_tag-load.
            temp4 ?= lo_prev.
            ls_read = temp4->result( ).
            IF ls_read-check_confirmed = abap_true.
              filter_take( ls_read-t_filter ).
              select( ).
              client->message_toast_display( |Variant { ls_read-s_variant-name } loaded| ).
            ENDIF.

          WHEN cs_tag-filter.
            temp5 ?= lo_prev.
            ls_filter = temp5->result( ).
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
    FIELD-SYMBOLS <ls_field> LIKE LINE OF ls_result-t_filter.
      DATA ls_given TYPE /z2ui5/cl_utk_util_context=>ty_s_filter_multi.

    " a variant saved for an older shape of the table may name fields the
    " table no longer has - the fields of the select-options decide
    ls_result = mo_filter->result( ).
    LOOP AT ls_result-t_filter ASSIGNING <ls_field>.
      CLEAR: <ls_field>-t_range, <ls_field>-t_token.
      READ TABLE filter INTO ls_given WITH KEY name = <ls_field>-name.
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

    DATA temp6 TYPE /z2ui5/cl_utk_app_smp_55=>ty_t_flight.
    DATA temp7 LIKE LINE OF temp6.
    CLEAR temp6.
    temp7-carrid = `LH`.
    temp7-connid = `0400`.
    temp7-cityfrom = `Frankfurt`.
    temp7-cityto = `New York`.
    temp7-seats = 280.
    INSERT temp7 INTO TABLE temp6.
    temp7-carrid = `LH`.
    temp7-connid = `0402`.
    temp7-cityfrom = `Frankfurt`.
    temp7-cityto = `Chicago`.
    temp7-seats = 260.
    INSERT temp7 INTO TABLE temp6.
    temp7-carrid = `LH`.
    temp7-connid = `2402`.
    temp7-cityfrom = `Frankfurt`.
    temp7-cityto = `Berlin`.
    temp7-seats = 180.
    INSERT temp7 INTO TABLE temp6.
    temp7-carrid = `AA`.
    temp7-connid = `0017`.
    temp7-cityfrom = `New York`.
    temp7-cityto = `San Francisco`.
    temp7-seats = 240.
    INSERT temp7 INTO TABLE temp6.
    temp7-carrid = `AA`.
    temp7-connid = `0064`.
    temp7-cityfrom = `San Francisco`.
    temp7-cityto = `New York`.
    temp7-seats = 240.
    INSERT temp7 INTO TABLE temp6.
    temp7-carrid = `SQ`.
    temp7-connid = `0002`.
    temp7-cityfrom = `Singapore`.
    temp7-cityto = `San Francisco`.
    temp7-seats = 380.
    INSERT temp7 INTO TABLE temp6.
    temp7-carrid = `SQ`.
    temp7-connid = `0015`.
    temp7-cityfrom = `San Francisco`.
    temp7-cityto = `Singapore`.
    temp7-seats = 380.
    INSERT temp7 INTO TABLE temp6.
    temp7-carrid = `JL`.
    temp7-connid = `0407`.
    temp7-cityfrom = `Tokyo`.
    temp7-cityto = `Frankfurt`.
    temp7-seats = 300.
    INSERT temp7 INTO TABLE temp6.
    result = temp6.

  ENDMETHOD.

  METHOD labels.

    DATA temp8 TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA temp9 LIKE LINE OF temp8.
    CLEAR temp8.
    temp9-name = `CARRID`.
    temp9-label = `Airline`.
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `CONNID`.
    temp9-label = `Flight Number`.
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `CITYFROM`.
    temp9-label = `Departure City`.
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `CITYTO`.
    temp9-label = `Arrival City`.
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `SEATS`.
    temp9-label = `Seats`.
    INSERT temp9 INTO TABLE temp8.
    result = temp8.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA panel TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA table TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp10 TYPE string.
    DATA columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Select-Options and Variants of the App`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    panel = page->ele( `Panel`
        )->a( n = `expandable` v = `true`
        )->a( n = `expanded`   v = `true`
        )->a( n = `headerText` v = `Selection` ).
    mo_filter->set_output( client = client
                           view   = panel ).

    table = page->ele( `Table`
        )->a( n = `items` v = client->_bind( mt_flight ) ).
    IF mv_german = abap_true.
      temp10 = `English`.
    ELSE.
      temp10 = `Deutsch`.
    ENDIF.
    table->ele( `headerToolbar`
        )->ele( `OverflowToolbar`
            )->tag( `Title`
                )->a( n = `text` v = `Flights`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`  v = temp10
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

    columns = table->ele( `columns` ).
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
