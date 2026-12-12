"! Sample: z2ui5_cl_utk_pop_import - import a spreadsheet into an internal
"! table. Download the sample file (a CSV with one bad date and one row the
"! check of this app refuses), then import it - or any .xlsx or .csv file
"! with the columns Id, Product, Quantity, Price, Delivery date, Active.
"! The sample is the check of its rows itself (z2ui5_if_utk_pop_import).
"! Two options of the factory are on the page: how a date such as
"! 03/04/2027 is read (i_date_order - the last row of the sample file
"! becomes the 3rd of April or the 4th of March) and how many rows the
"! preview shows (i_preview_rows).
CLASS /z2ui5/cl_utk_app_smp_38 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.
    INTERFACES /z2ui5/if_utk_pop_import.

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

    DATA mt_order   TYPE ty_t_order.
    DATA mt_message TYPE /z2ui5/if_utk_pop_import=>ty_t_message.
    DATA mv_all     TYPE abap_bool.
    "! DMY or MDY - the order of a date written with day and month in front
    DATA mv_date_order TYPE string.
    "! the rows the preview shows at most
    DATA mv_preview    TYPE i.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

    "! the sample file: row 3 has no date of the calendar, row 4 a quantity
    "! the check refuses, row 5 a price the check warns about, row 7 a date
    "! that reads differently with DMY and MDY
    METHODS sample_file
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_38 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mv_date_order = `DMY`.
      mv_preview    = 3.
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


  METHOD on_event.

    DATA lt_field TYPE /z2ui5/cl_utk_pop_import=>ty_t_field.
        DATA temp1 TYPE /z2ui5/cl_utk_pop_import=>ty_t_field.
        DATA temp2 LIKE LINE OF temp1.
        DATA temp3 TYPE string_table.
        DATA temp4 LIKE LINE OF temp3.

    CASE client->get( )-event.

      WHEN `IMPORT`.
        " the fields with the headers a file may have for them - without
        " i_fields every component is imported under its own name
        CLEAR temp1.
        CLEAR temp2.
        temp2-name = `ID`.
        temp2-label = `Id`.
        temp2-mandatory = abap_true.
        INSERT temp2 INTO TABLE temp1.
        CLEAR temp2.
        temp2-name = `PRODUCT`.
        temp2-label = `Product`.
        temp2-mandatory = abap_true.
        INSERT temp2 INTO TABLE temp1.
        CLEAR temp2.
        temp2-name = `QUANTITY`.
        temp2-label = `Quantity`.
        INSERT temp2 INTO TABLE temp1.
        CLEAR temp2.
        temp2-name = `PRICE`.
        temp2-label = `Price`.
        INSERT temp2 INTO TABLE temp1.
        CLEAR temp2.
        temp2-name = `DELIVERY`.
        temp2-label = `Delivery date`.
        INSERT temp2 INTO TABLE temp1.
        CLEAR temp2.
        temp2-name = `ACTIVE`.
        temp2-label = `Active`.
        INSERT temp2 INTO TABLE temp1.
        lt_field = temp1.
        " this class checks the rows: z2ui5_if_utk_pop_import~check_row
        client->nav_app_call( /z2ui5/cl_utk_pop_import=>factory(
                                  i_tab            = mt_order
                                  i_fields         = lt_field
                                  i_check_class    = substring_after( val = cl_abap_classdescr=>get_class_name( me )
                                                                      sub = `\CLASS=` )
                                  i_all_or_nothing = mv_all
                                  i_date_order     = mv_date_order
                                  i_preview_rows   = mv_preview
                                  i_title          = `Import Orders` ) ).

      WHEN `SAMPLE`.
        CLEAR temp3.
        temp4 = `data:text/csv;base64,` && /z2ui5/cl_utk_util_context=>conv_encode_x_base64(
/z2ui5/cl_utk_util_context=>conv_get_xstring_by_string( sample_file( ) ) ).
        INSERT temp4 INTO TABLE temp3.
        INSERT `orders.csv` INTO TABLE temp3.
        client->follow_up_action(
            val   = /z2ui5/if_client=>cs_event-download_b64_file
            t_arg = temp3 ).

    ENDCASE.

  ENDMETHOD.


  METHOD on_navigation.

    DATA lo_import TYPE REF TO /z2ui5/cl_utk_pop_import.
    DATA lr_rows   TYPE REF TO data.
    FIELD-SYMBOLS <rows> TYPE ty_t_order.

    lo_import ?= client->get_app_prev( ).
    IF lo_import->check_confirmed( ) = abap_false.
      client->message_toast_display( `Nothing imported` ).
      RETURN.
    ENDIF.

    " value( ) - the good rows, in the line type the popup was called with
    lr_rows = lo_import->value( ).
    ASSIGN lr_rows->* TO <rows>.
    mt_order = <rows>.
    " the messages, those of the rows left out too
    mt_message = lo_import->messages( ).
    client->message_toast_display( |{ lines( mt_order ) } rows imported from { lo_import->result( )-file_name }| ).

  ENDMETHOD.


  METHOD /z2ui5/if_utk_pop_import~check_row.

    DATA ls_order TYPE ty_s_order.
      DATA temp5 TYPE /z2ui5/if_utk_pop_import=>ty_s_message.
      DATA temp6 TYPE /z2ui5/if_utk_pop_import=>ty_s_message.

    ls_order = row.
    IF ls_order-quantity <= 0.
      CLEAR temp5.
      temp5-field = `QUANTITY`.
      temp5-type = `E`.
      temp5-text = |Order { ls_order-id }: the quantity has to be more than 0|.
      INSERT temp5 INTO TABLE result.
    ENDIF.
    IF ls_order-price = 0.
      CLEAR temp6.
      temp6-field = `PRICE`.
      temp6-type = `W`.
      temp6-text = |Order { ls_order-id } has no price|.
      INSERT temp6 INTO TABLE result.
    ENDIF.

  ENDMETHOD.


  METHOD sample_file.

    result = |Id;Product;Quantity;Price;Delivery date;Active\n|
          && |1;Notebook;5;1.299,00;15.03.2027;X\n|
          && |2;Monitor;2;349,90;31.02.2027;X\n|
          && |3;Keyboard;0;49,90;2027-04-01;\n|
          && |4;Cable;10;;01.04.2027;X\n|
          && |5;Mouse;3;19,99;20270402;X\n|
          && |6;Webcam;1;59,00;03/04/2027;X\n|.

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.

    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:core`   v = `sap.ui.core`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Popup Import`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->ele( `HBox`
        )->a( n = `class`      v = `sapUiSmallMargin`
        )->a( n = `alignItems` v = `Center`
        )->tag( `Button`
            )->a( n = `text`  v = `Import...`
            )->a( n = `type`  v = `Emphasized`
            )->a( n = `press` v = client->_event( `IMPORT` )
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Only if all rows are good`
            )->a( n = `selected` v = client->_bind( mv_all )
        )->tag( `Button`
            )->a( n = `text`  v = `Download sample file`
            )->a( n = `press` v = client->_event( `SAMPLE` ) ).

    page->ele( `HBox`
        )->a( n = `class`      v = `sapUiSmallMarginBeginEnd`
        )->a( n = `alignItems` v = `Center`
        )->tag( `Label`
            )->a( n = `text`     v = `03/04/2027 is (i_date_order)`
            )->a( n = `labelFor` v = `selDateOrder`
        )->ele( `Select`
            )->a( n = `id`          v = `selDateOrder`
            )->a( n = `selectedKey` v = client->_bind( mv_date_order )
            )->a( n = `class`       v = `sapUiSmallMarginBeginEnd`
            )->tag( n = `Item` ns = `core`
                )->a( n = `key`  v = `DMY`
                )->a( n = `text` v = `DMY - the 3rd of April`
            )->tag( n = `Item` ns = `core`
                )->a( n = `key`  v = `MDY`
                )->a( n = `text` v = `MDY - the 4th of March`
        )->end(
        )->tag( `Label`
            )->a( n = `text`     v = `Rows in the preview (i_preview_rows)`
            )->a( n = `labelFor` v = `stpPreview`
        )->tag( `StepInput`
            )->a( n = `id`    v = `stpPreview`
            )->a( n = `value` v = client->_bind( mv_preview )
            )->a( n = `min`   v = `1`
            )->a( n = `max`   v = `100`
            )->a( n = `width` v = `8rem`
            )->a( n = `class` v = `sapUiSmallMarginBegin` ).

    page->ele( `Table`
        )->a( n = `items`      v = client->_bind( mt_order )
        )->a( n = `noDataText` v = `Nothing imported yet`
        )->ele( `columns`
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Id`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Product`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Quantity`
            )->end(
            )->ele( `Column`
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
                    )->tag( `CheckBox`
                        )->a( n = `selected` v = `{ACTIVE}`
                        )->a( n = `enabled`  v = `false` ).

    page->ele( `List`
        )->a( n = `headerText` v = `Messages of the import`
        )->a( n = `items`      v = client->_bind( mt_message )
        )->a( n = `noDataText` v = `No messages`
        )->tag( `StandardListItem`
            )->a( n = `title` v = `{TEXT}`
            )->a( n = `info`  v = `Row {ROW}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
