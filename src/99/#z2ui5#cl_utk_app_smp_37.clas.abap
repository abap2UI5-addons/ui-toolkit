"! Sample: z2ui5_cl_utk_pop_values - Get Values
CLASS /z2ui5/cl_utk_app_smp_37 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_37 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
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
        DATA temp1 TYPE /z2ui5/cl_utk_pop_values=>ty_t_field.
        DATA temp2 LIKE LINE OF temp1.

    CASE client->get( )-event.
      WHEN `POPUP`.
        CLEAR temp1.
        CLEAR temp2.
        temp2-name = `CARRID`.
        temp2-text = `Airline`.
        temp2-required = abap_true.
        INSERT temp2 INTO TABLE temp1.
        CLEAR temp2.
        temp2-name = `FLDATE`.
        temp2-text = `Date`.
        temp2-kind = /z2ui5/cl_utk_pop_values=>cs_kind-date.
        INSERT temp2 INTO TABLE temp1.
        client->nav_app_call( /z2ui5/cl_utk_pop_values=>factory(
                                  i_fields = temp1 ) ).
    ENDCASE.

  ENDMETHOD.


  METHOD on_navigation.

    DATA popup TYPE REF TO /z2ui5/cl_utk_pop_values.

    popup ?= client->get_app_prev( ).
    IF popup->check_confirmed( ) = abap_false.
      client->message_toast_display( `Cancelled` ).
      RETURN.
    ENDIF.
    client->message_toast_display( |Airline { popup->result_value( `CARRID` ) }, date { popup->result_value( `FLDATE` ) }| ).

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
            )->a( n = `title`          v = `abap2UI5 - Popup Get Values`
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
