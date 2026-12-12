CLASS /z2ui5/cl_utk_app_smp_26 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA mv_object_type TYPE string.
    DATA mv_object_key  TYPE string.
    DATA mv_read_only   TYPE abap_bool.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_26 IMPLEMENTATION.

  METHOD on_navigation.

    " check_confirmed( ) of the attachment popup: a file was uploaded or
    " deleted; value( ) is the list of attachments as the popup last read it
    DATA popup TYPE REF TO /z2ui5/cl_utk_pop_attach.
    DATA files TYPE REF TO /z2ui5/cl_utk_util_context=>ty_t_gos.

    popup ?= client->get_app_prev( ).
    IF popup->check_confirmed( ) = abap_true.
      files ?= popup->value( ).
      client->message_toast_display( |The object now has { lines( files->* ) } attachment(s)| ).
    ENDIF.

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
            )->a( n = `title`          v = `abap2UI5 - Popup Attachments`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin`
        )->tag( `Label`
            )->a( n = `text` v = `Business object type`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( mv_object_type )
            )->a( n = `width` v = `20rem`
        )->tag( `Label`
            )->a( n = `text` v = `Object key`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( mv_object_key )
            )->a( n = `width` v = `20rem`
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Read only`
            )->a( n = `selected` v = client->_bind( mv_read_only )
        )->tag( `Button`
            )->a( n = `text`  v = `Attachments...`
            )->a( n = `icon`  v = `sap-icon://attachment`
            )->a( n = `press` v = client->_event( `POPUP` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD on_event.

    IF client->get( )-event = `POPUP`.
      " the GOS attachments of the object - the ones SAP GUI shows in the
      " Services for Object menu; at most 10 MB per file
      client->nav_app_call( /z2ui5/cl_utk_pop_attach=>factory( i_object_type = mv_object_type
                                                              i_object_key  = mv_object_key
                                                              i_read_only   = mv_read_only
                                                              i_max_size    = 10485760 ) ).
    ENDIF.

  ENDMETHOD.


  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mv_object_type = `BUS2012`.
      mv_object_key  = `4500000000`.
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

ENDCLASS.
