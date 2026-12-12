"! Sample: z2ui5_cl_utk_pop_export - export an internal table as an Excel
"! workbook. Export... opens the popup: the user picks the columns, names
"! their headers, the file and the sheet, and the browser downloads the
"! .xlsx. Download at once writes the same file without the popup, with the
"! static methods columns_by_tab( ) and xlsx_by_columns( ). Both write the
"! file in the backend - it runs on OpenUI5 too.
CLASS /z2ui5/cl_utk_app_smp_39 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_order,
        id       TYPE i,
        product  TYPE string,
        quantity TYPE i,
        price    TYPE p LENGTH 10 DECIMALS 2,
        delivery TYPE d,
        active   TYPE abap_bool,
      END OF ty_s_order.
    TYPES ty_t_order TYPE STANDARD TABLE OF ty_s_order WITH DEFAULT KEY.

    DATA mt_order TYPE ty_t_order.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

    "! the columns of the file and their headers - the popup offers these
    METHODS fields
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_pop_export=>ty_t_field.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_39 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE /z2ui5/cl_utk_app_smp_39=>ty_t_order.
      DATA temp2 LIKE LINE OF temp1.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      CLEAR temp1.
      CLEAR temp2.
      temp2-id = 1.
      temp2-product = `Notebook`.
      temp2-quantity = 5.
      temp2-price = `1299.00`.
      temp2-delivery = `20270315`.
      temp2-active = abap_true.
      INSERT temp2 INTO TABLE temp1.
      CLEAR temp2.
      temp2-id = 2.
      temp2-product = `Monitor`.
      temp2-quantity = 2.
      temp2-price = `349.90`.
      temp2-delivery = `20270401`.
      temp2-active = abap_true.
      INSERT temp2 INTO TABLE temp1.
      CLEAR temp2.
      temp2-id = 3.
      temp2-product = `Keyboard`.
      temp2-quantity = 12.
      temp2-price = `49.90`.
      temp2-delivery = `20270402`.
      INSERT temp2 INTO TABLE temp1.
      CLEAR temp2.
      temp2-id = 4.
      temp2-product = `Cable`.
      temp2-quantity = 40.
      temp2-price = `4.99`.
      temp2-delivery = `20270410`.
      temp2-active = abap_true.
      INSERT temp2 INTO TABLE temp1.
      CLEAR temp2.
      temp2-id = 5.
      temp2-product = `Webcam`.
      temp2-quantity = 1.
      temp2-price = `59.00`.
      temp2-delivery = `20270502`.
      temp2-active = abap_true.
      INSERT temp2 INTO TABLE temp1.
      mt_order = temp1.
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " true only on the way back from the popup - not on a restore, where
      " get_app_prev( ) is no popup
      IF client->check_on_nav_back( ) IS NOT INITIAL.
        on_navigation( ).
      ENDIF.
      view_display( ).
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.


  METHOD fields.

    DATA temp3 TYPE /z2ui5/cl_utk_pop_export=>ty_t_field.
    DATA temp4 LIKE LINE OF temp3.
    CLEAR temp3.
    temp4-name = `ID`.
    temp4-label = `Order`.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `PRODUCT`.
    temp4-label = `Product`.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `QUANTITY`.
    temp4-label = `Quantity`.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `PRICE`.
    temp4-label = `Price`.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `DELIVERY`.
    temp4-label = `Delivery date`.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `ACTIVE`.
    temp4-label = `Active`.
    INSERT temp4 INTO TABLE temp3.
    result = temp3.

  ENDMETHOD.


  METHOD on_event.

    DATA lv_xlsx  TYPE xstring.
    DATA lx_error TYPE REF TO /z2ui5/cx_utk_util_error.
            DATA temp5 TYPE string_table.
            DATA temp1 LIKE LINE OF temp5.

    TRY.
        CASE client->get( )-event.

          WHEN `EXPORT`.
            " without i_fields every component is offered under the text of
            " its data element
            client->nav_app_call( /z2ui5/cl_utk_pop_export=>factory( i_tab        = mt_order
                                                                    i_fields     = fields( )
                                                                    i_file_name  = `orders.xlsx`
                                                                    i_sheet_name = `Orders`
                                                                    i_title      = `Export Orders` ) ).

          WHEN `DOWNLOAD`.
            " the same file without the popup - every column, as fields( ) names them
            lv_xlsx = /z2ui5/cl_utk_pop_export=>xlsx_by_columns(
                tab      = mt_order
                t_column = /z2ui5/cl_utk_pop_export=>columns_by_tab( tab    = mt_order
                                                                    fields = fields( ) )
                sheet    = `Orders` ).
            CLEAR temp5.
            temp1 = |data:{ /z2ui5/cl_utk_util_xlsx=>mime_type };base64,| &&
/z2ui5/cl_utk_util_context=>conv_encode_x_base64( lv_xlsx ).
            INSERT temp1 INTO TABLE temp5.
            INSERT `orders.xlsx` INTO TABLE temp5.
            client->follow_up_action(
                val   = /z2ui5/if_client=>cs_event-download_b64_file
                t_arg = temp5 ).

        ENDCASE.

      CATCH /z2ui5/cx_utk_util_error INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.


  METHOD on_navigation.

    DATA lo_export TYPE REF TO /z2ui5/cl_utk_pop_export.

    lo_export ?= client->get_app_prev( ).
    IF lo_export->check_confirmed( ) = abap_false.
      client->message_toast_display( `Nothing exported` ).
      RETURN.
    ENDIF.

    client->message_toast_display( |{ lo_export->result( )-rows } rows exported to { lo_export->value_string( ) }| ).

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
            )->a( n = `title`          v = `abap2UI5 - Popup Export`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->ele( `HBox`
        )->a( n = `class`      v = `sapUiSmallMargin`
        )->a( n = `alignItems` v = `Center`
        )->tag( `Button`
            )->a( n = `text`  v = `Export...`
            )->a( n = `icon`  v = `sap-icon://excel-attachment`
            )->a( n = `type`  v = `Emphasized`
            )->a( n = `press` v = client->_event( `EXPORT` )
        )->tag( `Button`
            )->a( n = `text`  v = `Download at once`
            )->a( n = `class` v = `sapUiSmallMarginBegin`
            )->a( n = `press` v = client->_event( `DOWNLOAD` ) ).

    page->ele( `Table`
        )->a( n = `items` v = client->_bind( mt_order )
        )->ele( `columns`
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Order`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Product`
            )->end(
            )->ele( `Column`
                )->a( n = `hAlign` v = `End`
                )->tag( `Text`
                    )->a( n = `text` v = `Quantity`
            )->end(
            )->ele( `Column`
                )->a( n = `hAlign` v = `End`
                )->tag( `Text`
                    )->a( n = `text` v = `Price`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Delivery date`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Active`
            )->end(
        )->end(
        )->ele( `items`
            )->ele( `ColumnListItem`
                )->ele( `cells`
                    )->tag( `Text`
                        )->a( n = `text` v = `{ID}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{PRODUCT}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{QUANTITY}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{PRICE}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{DELIVERY}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{ACTIVE}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
