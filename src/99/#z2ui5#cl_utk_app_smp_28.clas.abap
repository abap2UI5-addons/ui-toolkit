"! Sample: z2ui5_cl_utk_pop_data - Show Data
CLASS /z2ui5/cl_utk_app_smp_28 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_flight,
        carrid    TYPE string,
        connid    TYPE string,
        city_from TYPE string,
        city_to   TYPE string,
      END OF ty_s_flight.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    DATA mt_flight TYPE STANDARD TABLE OF ty_s_flight WITH DEFAULT KEY.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_28 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 LIKE mt_flight.
      DATA temp2 LIKE LINE OF temp1.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      CLEAR temp1.
      temp2-carrid = `LH`.
      temp2-connid = `0400`.
      temp2-city_from = `Frankfurt`.
      temp2-city_to = `New York`.
      INSERT temp2 INTO TABLE temp1.
      temp2-carrid = `AA`.
      temp2-connid = `0017`.
      temp2-city_from = `New York`.
      temp2-city_to = `San Francisco`.
      INSERT temp2 INTO TABLE temp1.
      temp2-carrid = `SQ`.
      temp2-connid = `0026`.
      temp2-city_from = `Frankfurt`.
      temp2-city_to = `Singapore`.
      INSERT temp2 INTO TABLE temp1.
      mt_flight = temp1.
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
      " true only on the way back from the popup - not on the first start
      " or on a restore, where get_app_prev( ) is no popup
      IF client->check_on_nav_back( ) IS NOT INITIAL.
        on_navigation( ).
      ENDIF.
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.


  METHOD on_event.

    CASE client->get( )-event.
      WHEN `POPUP`.
        client->nav_app_call( /z2ui5/cl_utk_pop_data=>factory( val   = mt_flight
                                                              title = `Flights` ) ).
    ENDCASE.

  ENDMETHOD.


  METHOD on_navigation.

    DATA popup TYPE REF TO /z2ui5/cl_utk_pop_data.

    popup ?= client->get_app_prev( ).
    IF popup->check_confirmed( ) = abap_false.
      client->message_toast_display( `Cancelled` ).
      RETURN.
    ENDIF.
    client->message_toast_display( `Closed` ).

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
            )->a( n = `title`          v = `abap2UI5 - Popup Show Data`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin`
        )->tag( `Button`
            )->a( n = `text`  v = `Open Popup...`
            )->a( n = `press` v = client->_event( `POPUP` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
