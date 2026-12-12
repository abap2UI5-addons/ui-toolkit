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
    TYPES ty_t_flight TYPE STANDARD TABLE OF ty_s_flight WITH DEFAULT KEY.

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

    IF client->check_on_init( ) IS NOT INITIAL.
      mo_strip = /z2ui5/cl_utk_msg_strip=>factory( ).
      filter_build( ).
      select( ).
      view_display( ).
    ELSEIF client->check_on_nav_back( ) IS NOT INITIAL.
      " back from the range popup or a variant popup of the select-options
      mo_filter->main( client ).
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
        DATA temp1 TYPE string.

    CASE client->get_event( ).

      WHEN `GO`.
        select( ).

      WHEN `LANGUAGE`.
        IF mv_langu = `D`.
          temp1 = `E`.
        ELSE.
          temp1 = `D`.
        ENDIF.
        mv_langu = temp1.
        filter_build( ).
        view_display( ).

    ENDCASE.

  ENDMETHOD.

  METHOD filter_build.

    DATA ls_result TYPE /z2ui5/cl_utk_var_filter=>ty_s_result.
    DATA temp2 TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA temp3 LIKE LINE OF temp2.
    DATA temp1 TYPE /z2ui5/cl_utk_var_filter=>ty_s_label-label.
    DATA temp4 TYPE /z2ui5/cl_utk_var_filter=>ty_s_label-label.
    DATA temp5 TYPE /z2ui5/cl_utk_var_filter=>ty_s_label-label.
    DATA temp6 TYPE /z2ui5/cl_utk_var_filter=>ty_s_label-label.

    IF mo_filter IS BOUND.
      ls_result = mo_filter->result( ).
    ENDIF.

    CLEAR temp2.
    temp3-name = `CARRID`.
    IF mv_langu = `D`.
      temp1 = `Fluggesellschaft`.
    ELSE.
      temp1 = `Airline`.
    ENDIF.
    temp3-label = temp1.
    INSERT temp3 INTO TABLE temp2.
    temp3-name = `CONNID`.
    IF mv_langu = `D`.
      temp4 = `Flugnummer`.
    ELSE.
      temp4 = `Flight Number`.
    ENDIF.
    temp3-label = temp4.
    INSERT temp3 INTO TABLE temp2.
    temp3-name = `CITYFROM`.
    IF mv_langu = `D`.
      temp5 = `Abflugstadt`.
    ELSE.
      temp5 = `Departure City`.
    ENDIF.
    temp3-label = temp5.
    INSERT temp3 INTO TABLE temp2.
    temp3-name = `CITYTO`.
    IF mv_langu = `D`.
      temp6 = `Ankunftstadt`.
    ELSE.
      temp6 = `Arrival City`.
    ENDIF.
    temp3-label = temp6.
    INSERT temp3 INTO TABLE temp2.
    mo_filter = /z2ui5/cl_utk_var_filter=>factory_by_fields(
                    fields = temp2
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

    DATA temp4 TYPE /z2ui5/cl_utk_app_smp_57=>ty_t_flight.
    DATA temp5 LIKE LINE OF temp4.
    CLEAR temp4.
    temp5-carrid = `LH`.
    temp5-connid = `0400`.
    temp5-cityfrom = `Frankfurt`.
    temp5-cityto = `New York`.
    INSERT temp5 INTO TABLE temp4.
    temp5-carrid = `LH`.
    temp5-connid = `0402`.
    temp5-cityfrom = `Frankfurt`.
    temp5-cityto = `Chicago`.
    INSERT temp5 INTO TABLE temp4.
    temp5-carrid = `LH`.
    temp5-connid = `2402`.
    temp5-cityfrom = `Frankfurt`.
    temp5-cityto = `Berlin`.
    INSERT temp5 INTO TABLE temp4.
    temp5-carrid = `AA`.
    temp5-connid = `0017`.
    temp5-cityfrom = `New York`.
    temp5-cityto = `San Francisco`.
    INSERT temp5 INTO TABLE temp4.
    temp5-carrid = `SQ`.
    temp5-connid = `0002`.
    temp5-cityfrom = `Singapore`.
    temp5-cityto = `San Francisco`.
    INSERT temp5 INTO TABLE temp4.
    temp5-carrid = `JL`.
    temp5-connid = `0407`.
    temp5-cityfrom = `Tokyo`.
    temp5-cityto = `Frankfurt`.
    INSERT temp5 INTO TABLE temp4.
    result = temp4.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA table TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp6 TYPE string.
    DATA columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Search Fields of a List`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    box = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    mo_strip->set_output( client = client
                          view   = box ).
    mo_filter->set_output( client = client
                           view   = box ).

    table = box->ele( `Table`
        )->a( n = `items` v = client->_bind( mt_flight ) ).
    IF mv_langu = `D`.
      temp6 = `English`.
    ELSE.
      temp6 = `Deutsch`.
    ENDIF.
    table->ele( `headerToolbar`
        )->ele( `OverflowToolbar`
            )->tag( `Title`
                )->a( n = `text` v = `Flights`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`  v = temp6
                )->a( n = `icon`  v = `sap-icon://globe`
                )->a( n = `press` v = client->_event( `LANGUAGE` )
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
