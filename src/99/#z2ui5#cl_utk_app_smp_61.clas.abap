"! Sample: z2ui5_cl_utk_msg_strip - a message strip in the page, set by a
"! text and type, by messages of a BAPIRET2-like table (the worst type
"! wins), by an exception, by a table of texts and by texts of one type
"! (set_texts), and hidden again. More than one message: the link of the
"! strip opens them one by one in a popup - main( ) of the strip takes its
"! event first.
CLASS /z2ui5/cl_utk_app_smp_61 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    "! the strip - a public attribute, as the view binds its attributes
    DATA mo_strip TYPE REF TO /z2ui5/cl_utk_msg_strip.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.

  PRIVATE SECTION.

ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_61 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mo_strip = /z2ui5/cl_utk_msg_strip=>factory( `Choose what the strip shows.` ).
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.

  METHOD on_event.

    TYPES:
      BEGIN OF ty_s_msg,
        type    TYPE string,
        id      TYPE string,
        number  TYPE string,
        message TYPE string,
      END OF ty_s_msg.
    DATA lt_msg TYPE STANDARD TABLE OF ty_s_msg WITH DEFAULT KEY.
    DATA ls_msg TYPE ty_s_msg.
    DATA lt_text TYPE string_table.
    DATA lx_error TYPE REF TO cx_root.

    IF mo_strip->main( client ) = abap_true.
      RETURN.
    ENDIF.

    CASE client->get( )-event.

      WHEN `SUCCESS`.
        mo_strip->set( val  = `The order was saved.`
                       type = /z2ui5/cl_utk_msg_strip=>cs_type-success ).

      WHEN `WARNING`.
        mo_strip->set( val  = `Only 3 pieces are in stock.`
                       type = /z2ui5/cl_utk_msg_strip=>cs_type-warning ).

      WHEN `MESSAGES`.
        ls_msg-type    = `S`.
        ls_msg-message = `Delivery read.`.
        APPEND ls_msg TO lt_msg.
        ls_msg-type    = `E`.
        ls_msg-message = `Item 20 is blocked.`.
        APPEND ls_msg TO lt_msg.
        mo_strip->set_by_msg( lt_msg ).

      WHEN `EXCEPTION`.
        TRY.
            RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
              EXPORTING
                val = `Nothing found for this selection.`.
          CATCH cx_root INTO lx_error.
            mo_strip->set_by_msg( lx_error ).
        ENDTRY.

      WHEN `TEXTS`.
        APPEND `2 rows read.` TO lt_text.
        APPEND `1 row changed.` TO lt_text.
        mo_strip->set_by_msg( lt_text ).

      WHEN `CHECKS`.
        APPEND `Quantity is missing.` TO lt_text.
        APPEND `Plant is missing.` TO lt_text.
        APPEND `Delivery date is in the past.` TO lt_text.
        mo_strip->set_texts( val  = lt_text
                             type = /z2ui5/cl_utk_msg_strip=>cs_type-error ).

      WHEN `CLEAR`.
        mo_strip->clear( ).

      WHEN `BACK`.
        client->nav_app_leave( ).
        RETURN.

    ENDCASE.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.

    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
        )->a( n = `xmlns`        v = `sap.m`
        )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
        )->a( n = `displayBlock` v = `true`
        )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Message strip`
            )->a( n = `navButtonPress` v = client->_event( `BACK` )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    box = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    mo_strip->set_output( client = client
                          view   = box ).

    box->ele( `HBox`
        )->a( n = `wrap` v = `Wrap`
        )->tag( `Button`
            )->a( n = `text`  v = `Success`
            )->a( n = `press` v = client->_event( `SUCCESS` )
        )->tag( `Button`
            )->a( n = `text`  v = `Warning`
            )->a( n = `press` v = client->_event( `WARNING` )
        )->tag( `Button`
            )->a( n = `text`  v = `Messages`
            )->a( n = `press` v = client->_event( `MESSAGES` )
        )->tag( `Button`
            )->a( n = `text`  v = `Exception`
            )->a( n = `press` v = client->_event( `EXCEPTION` )
        )->tag( `Button`
            )->a( n = `text`  v = `Texts`
            )->a( n = `press` v = client->_event( `TEXTS` )
        )->tag( `Button`
            )->a( n = `text`  v = `Checks`
            )->a( n = `press` v = client->_event( `CHECKS` )
        )->tag( `Button`
            )->a( n = `text`  v = `Clear`
            )->a( n = `press` v = client->_event( `CLEAR` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
