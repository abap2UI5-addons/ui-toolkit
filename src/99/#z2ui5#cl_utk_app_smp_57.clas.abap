"! Sample: the search fields of a list with z2ui5_cl_utk_var_filter=>factory_by_fields( ) -
"! the fields named with their labels, the texts in a language and the
"! selection variants of the select-options (Load, Save, the default variant
"! of the user read at once) kept under the name of the app. Deutsch / English
"! builds the select-options again in the other language, the values stay.
"! Go filters the table with filter_itab( ); the message strip
"! (z2ui5_cl_utk_msg_strip) says how many flights are left.
CLASS /z2ui5/cl_utk_app_smp_57 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_flight,
        carrid   TYPE string,
        connid   TYPE string,
        cityfrom TYPE string,
        cityto   TYPE string,
      END OF ty_s_flight.
    TYPES ty_t_flight TYPE STANDARD TABLE OF ty_s_flight WITH EMPTY KEY.

    DATA mt_flight TYPE ty_t_flight.
    "! the select-options - public, the view binds them
    DATA mo_filter TYPE REF TO /z2ui5/cl_utk_var_filter.
    "! the message strip - public, the view binds it
    DATA mo_strip TYPE REF TO /z2ui5/cl_utk_msg_strip.

  PROTECTED SECTION.
    "! the name the selection variants of this sample are kept under
    CONSTANTS cv_app TYPE string VALUE `UTK_SMP_57`.

    DATA client TYPE REF TO /z2ui5/if_client.
    "! the language of the select-options, `E` or `D`
    DATA mv_langu TYPE string VALUE `E`.

    METHODS view_display.
    METHODS on_event.

    "! the select-options in mv_langu - the values of the old ones stay
    METHODS filter_build.

    METHODS flights
      RETURNING
        VALUE(result) TYPE ty_t_flight.

    "! mt_flight: the flights the select-options let through
    METHODS select.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_57 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      mo_strip = /z2ui5/cl_utk_msg_strip=>factory( ).
      filter_build( ).
      select( ).
      view_display( ).
    ELSEIF client->check_on_nav_back( ).
      " back from the range popup or a variant popup of the select-options
      mo_filter->main( client ).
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

      WHEN `LANGUAGE`.
        mv_langu = COND #( WHEN mv_langu = `D` THEN `E` ELSE `D` ).
        filter_build( ).
        view_display( ).

    ENDCASE.

  ENDMETHOD.

  METHOD filter_build.

    DATA ls_result TYPE /z2ui5/cl_utk_var_filter=>ty_s_result.

    IF mo_filter IS BOUND.
      ls_result = mo_filter->result( ).
    ENDIF.

    mo_filter = /z2ui5/cl_utk_var_filter=>factory_by_fields(
                    fields = VALUE #( ( name = `CARRID`   label = COND #( WHEN mv_langu = `D` THEN `Fluggesellschaft` ELSE `Airline` ) )
                                      ( name = `CONNID`   label = COND #( WHEN mv_langu = `D` THEN `Flugnummer` ELSE `Flight Number` ) )
                                      ( name = `CITYFROM` label = COND #( WHEN mv_langu = `D` THEN `Abflugstadt` ELSE `Departure City` ) )
                                      ( name = `CITYTO`   label = COND #( WHEN mv_langu = `D` THEN `Ankunftstadt` ELSE `Arrival City` ) ) )
                    langu  = mv_langu
                    app    = cv_app ).

    IF ls_result IS NOT INITIAL.
      mo_filter->ms_result-t_filter = ls_result-t_filter.
    ENDIF.

  ENDMETHOD.

  METHOD select.

    mt_flight = flights( ).
    /z2ui5/cl_utk_util_context=>filter_itab( EXPORTING filter = mo_filter->result( )-t_filter
                                            CHANGING  val    = mt_flight ).
    mo_strip->set( val  = |{ lines( mt_flight ) } of { lines( flights( ) ) } flights|
                   type = /z2ui5/cl_utk_msg_strip=>cs_type-information ).

  ENDMETHOD.

  METHOD flights.

    result = VALUE #( ( carrid = `LH` connid = `0400` cityfrom = `Frankfurt` cityto = `New York` )
                      ( carrid = `LH` connid = `0402` cityfrom = `Frankfurt` cityto = `Chicago` )
                      ( carrid = `LH` connid = `2402` cityfrom = `Frankfurt` cityto = `Berlin` )
                      ( carrid = `AA` connid = `0017` cityfrom = `New York` cityto = `San Francisco` )
                      ( carrid = `SQ` connid = `0002` cityfrom = `Singapore` cityto = `San Francisco` )
                      ( carrid = `JL` connid = `0407` cityfrom = `Tokyo` cityto = `Frankfurt` ) ).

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
            )->a( n = `title`          v = `abap2UI5 - Search Fields of a List`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    DATA(box) = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    mo_strip->set_output( client = client
                          view   = box ).
    mo_filter->set_output( client = client
                           view   = box ).

    DATA(table) = box->ele( `Table`
        )->a( n = `items` v = client->_bind( mt_flight ) ).
    table->ele( `headerToolbar`
        )->ele( `OverflowToolbar`
            )->tag( `Title`
                )->a( n = `text` v = `Flights`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`  v = COND string( WHEN mv_langu = `D` THEN `English` ELSE `Deutsch` )
                )->a( n = `icon`  v = `sap-icon://globe`
                )->a( n = `press` v = client->_event( `LANGUAGE` )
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
    table->ele( `items`
        )->ele( `ColumnListItem`
            )->tag( `Text`
                )->a( n = `text` v = `{CARRID}`
            )->tag( `Text`
                )->a( n = `text` v = `{CONNID}`
            )->tag( `Text`
                )->a( n = `text` v = `{CITYFROM}`
            )->tag( `Text`
                )->a( n = `text` v = `{CITYTO}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
