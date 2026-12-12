"! Sample: z2ui5_cl_utk_pop_log - Application Log. Open Popup shows every
"! log of the object and subobject (factory( )), Messages of the App the
"! messages the app has at hand (factory_by_msg( )). Find Logs lists the
"! logs z2ui5_cl_utk_util_context=>bal_search( ) finds - a click on one
"! opens that one log by its handle (factory_by_handle( )).
CLASS /z2ui5/cl_utk_app_smp_31 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_log,
        log_handle  TYPE string,
        external_id TYPE string,
        log_date    TYPE d,
        log_time    TYPE t,
        user        TYPE string,
        msg_count   TYPE i,
      END OF ty_s_log.
    TYPES ty_t_log TYPE STANDARD TABLE OF ty_s_log WITH DEFAULT KEY.

    DATA mv_object    TYPE string.
    DATA mv_subobject TYPE string.
    "! the logs found - one row per log, with its handle
    DATA mt_log       TYPE ty_t_log.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

    "! the logs of the object and subobject of the last 30 days, 50 at most
    METHODS logs_search.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_31 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mv_object = `BCT1`.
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
        DATA temp1 TYPE /z2ui5/cl_utk_util_context=>ty_t_msg.
        DATA temp2 LIKE LINE OF temp1.
        DATA temp3 LIKE sy-subrc.

    CASE client->get( )-event.
      WHEN `POPUP`.
        client->nav_app_call( /z2ui5/cl_utk_pop_log=>factory( i_object    = mv_object
                                                             i_subobject = mv_subobject ) ).
      WHEN `POPUP_MSG`.
        " messages the app has at hand - no stored log needed
        CLEAR temp1.
        temp2-type = `E`.
        temp2-text = `Material 4711 is locked by user MILLER`.
        INSERT temp2 INTO TABLE temp1.
        temp2-type = `W`.
        temp2-text = `Price is older than 30 days`.
        INSERT temp2 INTO TABLE temp1.
        temp2-type = `S`.
        temp2-text = `12 items checked`.
        INSERT temp2 INTO TABLE temp1.
        temp2-type = `I`.
        temp2-text = `Delivery date moved to next Monday`.
        INSERT temp2 INTO TABLE temp1.
        client->nav_app_call( /z2ui5/cl_utk_pop_log=>factory_by_msg( temp1 ) ).
      WHEN `SEARCH`.
        logs_search( ).
      WHEN `POPUP_HANDLE`.
        " one log by its handle - the handle comes from the browser, so only
        " one of the list opens
        READ TABLE mt_log WITH KEY log_handle = client->get_event_arg( ) TRANSPORTING NO FIELDS.
        temp3 = sy-subrc.
        IF temp3 = 0.
          client->nav_app_call( /z2ui5/cl_utk_pop_log=>factory_by_handle(
              i_log_handle = client->get_event_arg( )
              i_title      = `One Log by its Handle` ) ).
        ENDIF.
    ENDCASE.

  ENDMETHOD.


  METHOD logs_search.
        DATA lv_from TYPE /z2ui5/cl_utk_util_context=>ty_s_sy-datum.
        DATA temp4 TYPE /z2ui5/cl_utk_util_context=>ty_t_bal_header.
        DATA ls_header LIKE LINE OF temp4.
          DATA temp5 TYPE /z2ui5/cl_utk_app_smp_31=>ty_s_log.
        DATA lx_error TYPE REF TO cx_root.

    CLEAR mt_log.
    TRY.
        " bal_search( ) answers a header per log - its log_handle is what
        " factory_by_handle( ) takes. The last 30 days, so that an object
        " with many logs stays quick
        lv_from = /z2ui5/cl_utk_util_context=>sy_get( )-datum.
        lv_from = lv_from - 30.
        temp4 = /z2ui5/cl_utk_util_context=>bal_search( object = mv_object subobject = mv_subobject date_from = lv_from ).
        LOOP AT temp4 INTO ls_header.
          IF lines( mt_log ) >= 50.
            EXIT.
          ENDIF.
          CLEAR temp5.
          MOVE-CORRESPONDING ls_header TO temp5.
          INSERT temp5 INTO TABLE mt_log.
        ENDLOOP.
        client->message_toast_display( |{ lines( mt_log ) } log(s) found| ).
      CATCH cx_root INTO lx_error.
        " an object the system does not know, a platform without the log
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.


  METHOD on_navigation.

    DATA popup TYPE REF TO /z2ui5/cl_utk_pop_log.

    popup ?= client->get_app_prev( ).
    IF popup->check_confirmed( ) = abap_false.
      client->message_toast_display( `Cancelled` ).
      RETURN.
    ENDIF.
    client->message_toast_display( `Log closed` ).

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
            )->a( n = `title`          v = `abap2UI5 - Popup Application Log`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin`
        )->tag( `Label`
            )->a( n = `text` v = `Log object (SLG0)`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( mv_object )
            )->a( n = `width` v = `20rem`
        )->tag( `Label`
            )->a( n = `text` v = `Subobject`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( mv_subobject )
            )->a( n = `width` v = `20rem`
        )->tag( `Button`
            )->a( n = `text`  v = `Open Popup...`
            )->a( n = `press` v = client->_event( `POPUP` )
        )->tag( `Button`
            )->a( n = `text`  v = `Messages of the App...`
            )->a( n = `press` v = client->_event( `POPUP_MSG` ) ).

    page->ele( `Table`
        )->a( n = `items`      v = client->_bind( mt_log )
        )->a( n = `noDataText` v = `Find Logs lists the logs of the object of the last 30 days - a click opens one by its handle`
        )->ele( `headerToolbar`
            )->ele( `Toolbar`
                )->tag( `Title`
                    )->a( n = `text` v = `One log by its handle - factory_by_handle( )`
                )->tag( `ToolbarSpacer`
                )->tag( `Button`
                    )->a( n = `text`  v = `Find Logs`
                    )->a( n = `press` v = client->_event( `SEARCH` )
            )->end(
        )->end(
        )->ele( `columns`
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `External number`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Date`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Time`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `User`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Messages`
            )->end(
        )->end(
        )->ele( `items`
            )->ele( `ColumnListItem`
                )->a( n = `type`  v = `Navigation`
                )->a( n = `press` v = client->_event( val = `POPUP_HANDLE`
                                                      arg = `${LOG_HANDLE}` )
                )->ele( `cells`
                    )->tag( `Text`
                        )->a( n = `text` v = `{EXTERNAL_ID}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{LOG_DATE}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{LOG_TIME}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{USER}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{MSG_COUNT}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
