"! Sample: z2ui5_cl_utk_layo_store - the layouts of a list kept by the app
"! itself, without the layout popup. The app has its own column editor:
"! hide a column, move it, sort by it, total it. save( ) keeps the columns
"! under a name - the user's default, shared with every user or not -
"! load( ) lists the layouts the user sees, delete( ) removes one. On the
"! start the user's default layout is applied, the way an ALV report loads
"! its default variant. Transport records a saved layout on a transport
"! request (transport( )) - the request is chosen in a popup first, whose
"! Cancel and No Transport write nothing.
CLASS /z2ui5/cl_utk_app_smp_48 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_flight,
        carrid   TYPE string,
        connid   TYPE string,
        cityfrom TYPE string,
        cityto   TYPE string,
        distance TYPE i,
      END OF ty_s_flight.
    TYPES ty_t_flight TYPE STANDARD TABLE OF ty_s_flight WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_row,
        name       TYPE string,
        is_default TYPE abap_bool,
        shared     TYPE abap_bool,
        owner      TYPE string,
        info       TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    DATA mt_flight  TYPE ty_t_flight.
    DATA mt_column  TYPE /z2ui5/cl_utk_layo_store=>ty_t_column.
    DATA mt_row     TYPE ty_t_row.
    DATA mv_name    TYPE string.
    DATA mv_default TYPE abap_bool.
    DATA mv_shared  TYPE abap_bool.
    DATA mv_sharing TYPE abap_bool.
    DATA mv_total   TYPE string.

  PROTECTED SECTION.
    "! the list whose layouts are kept - the second key next to the app
    CONSTANTS cv_handle TYPE string VALUE `FLIGHTS`.

    DATA client TYPE REF TO /z2ui5/if_client.
    "! the layout the transport popup was opened for
    DATA mv_transport_name TYPE string.

    METHODS model_init.
    METHODS view_display.
    METHODS on_event.
    METHODS layouts_load
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_store=>ty_t_saved.
    METHODS layout_save.
    METHODS layout_apply
      IMPORTING
        saved TYPE /z2ui5/cl_utk_layo_store=>ty_s_saved.
    METHODS layout_delete
      IMPORTING
        name TYPE string.
    "! asks for the transport request of a layout - nothing is written yet
    METHODS layout_transport_ask
      IMPORTING
        name TYPE string.
    "! back from the transport popup: records the layout on the request chosen
    METHODS layout_transport.
    "! sort the list and total its columns as the columns say
    METHODS list_arrange.

    "! the key of the layouts - the name of this class
    METHODS app_name
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_48 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    DATA lt_saved TYPE /z2ui5/cl_utk_layo_store=>ty_t_saved.
    DATA ls_saved TYPE /z2ui5/cl_utk_layo_store=>ty_s_saved.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      model_init( ).
      mv_sharing = /z2ui5/cl_utk_layo_store=>factory( )->check_sharing( ).
      " the user's default layout, when there is one
      lt_saved = layouts_load( ).
      READ TABLE lt_saved INTO ls_saved WITH KEY is_default = abap_true.
      IF sy-subrc = 0.
        layout_apply( ls_saved ).
      ENDIF.
      list_arrange( ).
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
      " true only on the way back from the transport popup - not on a
      " restore, where get_app_prev( ) is no popup
      IF client->check_on_nav_back( ) IS NOT INITIAL.
        layout_transport( ).
      ENDIF.
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.


  METHOD model_init.

    DATA temp1 TYPE /z2ui5/cl_utk_app_smp_48=>ty_t_flight.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE /z2ui5/cl_utk_layo_store=>ty_t_column.
    DATA temp4 LIKE LINE OF temp3.
    CLEAR temp1.
    temp2-carrid = `LH`.
    temp2-connid = `0400`.
    temp2-cityfrom = `Frankfurt`.
    temp2-cityto = `New York`.
    temp2-distance = 6162.
    INSERT temp2 INTO TABLE temp1.
    temp2-carrid = `LH`.
    temp2-connid = `2402`.
    temp2-cityfrom = `Frankfurt`.
    temp2-cityto = `Berlin`.
    temp2-distance = 555.
    INSERT temp2 INTO TABLE temp1.
    temp2-carrid = `AA`.
    temp2-connid = `0017`.
    temp2-cityfrom = `New York`.
    temp2-cityto = `San Francisco`.
    temp2-distance = 4139.
    INSERT temp2 INTO TABLE temp1.
    temp2-carrid = `UA`.
    temp2-connid = `0941`.
    temp2-cityfrom = `Frankfurt`.
    temp2-cityto = `San Francisco`.
    temp2-distance = 9100.
    INSERT temp2 INTO TABLE temp1.
    temp2-carrid = `AZ`.
    temp2-connid = `0555`.
    temp2-cityfrom = `Rome`.
    temp2-cityto = `Frankfurt`.
    temp2-distance = 965.
    INSERT temp2 INTO TABLE temp1.
    mt_flight = temp1.

    " the columns of the list - text and numeric describe them and are not
    " kept with a layout
    CLEAR temp3.
    temp4-name = `CARRID`.
    temp4-text = `Airline`.
    temp4-position = 1.
    temp4-numeric = abap_false.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `CONNID`.
    temp4-text = `Connection`.
    temp4-position = 2.
    temp4-numeric = abap_false.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `CITYFROM`.
    temp4-text = `From`.
    temp4-position = 3.
    temp4-numeric = abap_false.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `CITYTO`.
    temp4-text = `To`.
    temp4-position = 4.
    temp4-numeric = abap_false.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `DISTANCE`.
    temp4-text = `Distance`.
    temp4-position = 5.
    temp4-numeric = abap_true.
    INSERT temp4 INTO TABLE temp3.
    mt_column = temp3.

  ENDMETHOD.


  METHOD on_event.

    DATA lt_arg   TYPE string_table.
    DATA lt_saved TYPE /z2ui5/cl_utk_layo_store=>ty_t_saved.
    DATA ls_saved TYPE /z2ui5/cl_utk_layo_store=>ty_s_saved.
        FIELD-SYMBOLS <temp5> LIKE LINE OF lt_arg.
        DATA temp6 LIKE sy-tabix.
          FIELD-SYMBOLS <temp7> LIKE LINE OF lt_arg.
          DATA temp8 LIKE sy-tabix.
          FIELD-SYMBOLS <temp9> LIKE LINE OF lt_arg.
          DATA temp10 LIKE sy-tabix.

    lt_arg = client->get( )-t_event_arg.

    CASE client->get( )-event.
      WHEN `APPLY`.
        list_arrange( ).
        view_display( ).
      WHEN `RESET`.
        model_init( ).
        list_arrange( ).
        view_display( ).
      WHEN `SAVE`.
        layout_save( ).
      WHEN `LOAD`.
        IF lt_arg IS INITIAL.
          RETURN.
        ENDIF.
        lt_saved = layouts_load( ).
        temp6 = sy-tabix.
        READ TABLE lt_arg INDEX 1 ASSIGNING <temp5>.
        sy-tabix = temp6.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        READ TABLE lt_saved INTO ls_saved WITH KEY name = <temp5>.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        layout_apply( ls_saved ).
        list_arrange( ).
        view_display( ).
        client->message_toast_display( |Layout { ls_saved-name } loaded| ).
      WHEN `DELETE`.
        IF lt_arg IS NOT INITIAL.
          temp8 = sy-tabix.
          READ TABLE lt_arg INDEX 1 ASSIGNING <temp7>.
          sy-tabix = temp8.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          layout_delete( <temp7> ).
        ENDIF.
      WHEN `TRANSPORT`.
        IF lt_arg IS NOT INITIAL.
          temp10 = sy-tabix.
          READ TABLE lt_arg INDEX 1 ASSIGNING <temp9>.
          sy-tabix = temp10.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          layout_transport_ask( <temp9> ).
        ENDIF.
    ENDCASE.

  ENDMETHOD.


  METHOD layouts_load.

    DATA ls_saved TYPE /z2ui5/cl_utk_layo_store=>ty_s_saved.
    DATA ls_row   TYPE ty_s_row.

    " the own layouts first, then the shared ones of the other users
    result = /z2ui5/cl_utk_layo_store=>factory( )->load( app    = app_name( )
                                                        handle = cv_handle ).

    CLEAR mt_row.
    LOOP AT result INTO ls_saved.
      CLEAR ls_row.
      ls_row-name       = ls_saved-name.
      ls_row-is_default = ls_saved-is_default.
      ls_row-shared     = ls_saved-shared.
      ls_row-owner      = ls_saved-owner.
      IF ls_saved-is_default = abap_true.
        ls_row-info = `Default`.
      ELSEIF ls_saved-shared = abap_true.
        ls_row-info = `Shared`.
      ENDIF.
      INSERT ls_row INTO TABLE mt_row.
    ENDLOOP.

  ENDMETHOD.


  METHOD layout_save.

    DATA ls_saved TYPE /z2ui5/cl_utk_layo_store=>ty_s_saved.
    DATA lx_error TYPE REF TO /z2ui5/cx_utk_util_error.

    IF mv_name IS INITIAL.
      client->message_toast_display( `Enter a name for the layout` ).
      RETURN.
    ENDIF.

    list_arrange( ).
    ls_saved-name       = mv_name.
    ls_saved-is_default = mv_default.
    ls_saved-shared     = mv_shared.
    ls_saved-layout     = mt_column.

    TRY.
        " a default layout takes the flag from the user's other layouts
        /z2ui5/cl_utk_layo_store=>factory( )->save( app    = app_name( )
                                                   handle = cv_handle
                                                   layout = ls_saved ).
      CATCH /z2ui5/cx_utk_util_error INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
        RETURN.
    ENDTRY.

    layouts_load( ).
    view_display( ).
    client->message_toast_display( |Layout { mv_name } saved| ).

  ENDMETHOD.


  METHOD layout_apply.

    DATA ls_kept TYPE /z2ui5/cl_utk_layo_store=>ty_s_column.
    FIELD-SYMBOLS <column> TYPE /z2ui5/cl_utk_layo_store=>ty_s_column.

    " a layout keeps what the user chose - the text of a column and whether
    " it is numeric stay the list's own
    LOOP AT mt_column ASSIGNING <column>.
      READ TABLE saved-layout INTO ls_kept WITH KEY name = <column>-name.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      <column>-hidden   = ls_kept-hidden.
      <column>-position = ls_kept-position.
      <column>-sort     = ls_kept-sort.
      <column>-sort_seq = ls_kept-sort_seq.
      <column>-sum      = ls_kept-sum.
      <column>-subtotal = ls_kept-subtotal.
    ENDLOOP.

    mv_name    = saved-name.
    mv_default = saved-is_default.
    mv_shared  = saved-shared.

  ENDMETHOD.


  METHOD layout_delete.

    DATA lx_error TYPE REF TO /z2ui5/cx_utk_util_error.

    TRY.
        /z2ui5/cl_utk_layo_store=>factory( )->delete( app    = app_name( )
                                                     handle = cv_handle
                                                     name   = name ).
      CATCH /z2ui5/cx_utk_util_error INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
        RETURN.
    ENDTRY.

    layouts_load( ).
    view_display( ).
    client->message_toast_display( |Layout { name } deleted| ).

  ENDMETHOD.


  METHOD layout_transport_ask.

    " table keys are recorded on Standard ABAP only - transport( ) writes
    " nothing on ABAP Cloud, so the sample says so instead
    IF /z2ui5/cl_utk_util_context=>check_abap_cloud( ) = abap_true.
      client->message_box_display( `A layout is not recorded on a transport request on ABAP Cloud.` ).
      RETURN.
    ENDIF.

    " the name comes from the browser - only a layout of the list
    READ TABLE mt_row TRANSPORTING NO FIELDS WITH KEY name = name.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    mv_transport_name = name.
    client->nav_app_call( /z2ui5/cl_utk_pop_show_tr=>factory( i_title = |Transport Request for Layout { name }| ) ).

  ENDMETHOD.


  METHOD layout_transport.

    DATA lo_popup TYPE REF TO /z2ui5/cl_utk_pop_show_tr.
    DATA lx_error TYPE REF TO /z2ui5/cx_utk_util_error.

    TRY.
        lo_popup ?= client->get_app_prev( ).
      CATCH cx_sy_move_cast_error.
        RETURN.
    ENDTRY.
    " Cancel, or No Transport - a local change: nothing to record
    IF lo_popup->check_confirmed( ) = abap_false OR lo_popup->value_string( ) IS INITIAL.
      client->message_toast_display( `No transport request - nothing recorded` ).
      RETURN.
    ENDIF.

    TRY.
        " the row of the layout goes on the request, committed at once -
        " iv_commit = abap_false leaves the COMMIT WORK to the caller
        /z2ui5/cl_utk_layo_store=>factory( )->transport( app       = app_name( )
                                                        handle    = cv_handle
                                                        name      = mv_transport_name
                                                        transport = lo_popup->ms_transport ).
      CATCH /z2ui5/cx_utk_util_error INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
        RETURN.
    ENDTRY.
    client->message_toast_display( |Layout { mv_transport_name } recorded on { lo_popup->value_string( ) }| ).

  ENDMETHOD.


  METHOD list_arrange.

    DATA lt_order  TYPE abap_sortorder_tab.
    DATA ls_order  TYPE abap_sortorder.
    DATA lv_seq    TYPE i.
    DATA lv_total  TYPE i.
    DATA ls_flight TYPE ty_s_flight.
    FIELD-SYMBOLS <column> TYPE /z2ui5/cl_utk_layo_store=>ty_s_column.
    FIELD-SYMBOLS <value>  TYPE any.

    " the sorted columns ranked by their position, as the layout keeps them
    SORT mt_column BY position.
    LOOP AT mt_column ASSIGNING <column>.
      CLEAR <column>-sort_seq.
      IF <column>-sort IS INITIAL.
        CONTINUE.
      ENDIF.
      lv_seq = lv_seq + 1.
      <column>-sort_seq = lv_seq.
      CLEAR ls_order.
      ls_order-name       = <column>-name.
      ls_order-descending = boolc( <column>-sort = /z2ui5/cl_utk_layo_store=>cs_sort-descending ).
      INSERT ls_order INTO TABLE lt_order.
    ENDLOOP.
    IF lt_order IS NOT INITIAL.
      SORT mt_flight BY (lt_order).
    ENDIF.

    " the totals of the summed numeric columns
    CLEAR mv_total.
    LOOP AT mt_column ASSIGNING <column> WHERE sum = abap_true AND numeric = abap_true AND hidden = abap_false.
      lv_total = 0.
      LOOP AT mt_flight INTO ls_flight.
        ASSIGN COMPONENT <column>-name OF STRUCTURE ls_flight TO <value>.
        IF sy-subrc = 0.
          lv_total = lv_total + <value>.
        ENDIF.
      ENDLOOP.
      mv_total = |{ mv_total }Total { <column>-text }: { lv_total } |.
    ENDLOOP.

  ENDMETHOD.


  METHOD app_name.

    result = cl_abap_classdescr=>get_class_name( me ).
    result = shift_left( val = result
                         sub = `\CLASS=` ).

  ENDMETHOD.


  METHOD view_display.

    DATA view    TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page    TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA table   TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA cells   TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA form    TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA ls_col  TYPE /z2ui5/cl_utk_layo_store=>ty_s_column.

    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:core`   v = `sap.ui.core`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Layout Store of a List`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    " the list as the columns say - their order, hidden ones left out
    table = page->ele( `Table`
        )->a( n = `headerText` v = `Flights`
        )->a( n = `items`      v = client->_bind( mt_flight ) ).
    columns = table->ele( `columns` ).
    cells = table->ele( `items`
        )->ele( `ColumnListItem`
        )->ele( `cells` ).
    LOOP AT mt_column INTO ls_col WHERE hidden = abap_false.
      columns->ele( `Column`
          )->tag( `Text`
          )->a( n = `text` t = ls_col-text ).
      cells->tag( `Text`
          )->a( n = `text` v = |\{{ /z2ui5/cl_ui5_view_builder=>component_path( ls_col-name ) }\}| ).
    ENDLOOP.

    page->tag( `Text`
        )->a( n = `text`  v = client->_bind( mv_total )
        )->a( n = `class` v = `sapUiSmallMargin` ).

    " the column editor - what a layout keeps
    table = page->ele( `Table`
        )->a( n = `headerText` v = `Columns`
        )->a( n = `items`      v = client->_bind( mt_column ) ).
    columns = table->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Column` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Hidden` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Position` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Sort` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Total` ).

    cells = table->ele( `items`
        )->ele( `ColumnListItem`
        )->ele( `cells` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{TEXT}` ).
    cells->tag( `CheckBox`
        )->a( n = `selected` v = `{HIDDEN}` ).
    cells->tag( `Input`
        )->a( n = `value` v = `{POSITION}`
        )->a( n = `type`  v = `Number`
        )->a( n = `width` v = `5rem` ).
    cells->ele( `Select`
        )->a( n = `selectedKey` v = `{SORT}`
        )->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = ``
        )->a( n = `text` v = `-`
        )->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = /z2ui5/cl_utk_layo_store=>cs_sort-ascending
        )->a( n = `text` v = `Ascending`
        )->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = /z2ui5/cl_utk_layo_store=>cs_sort-descending
        )->a( n = `text` v = `Descending` ).
    cells->tag( `CheckBox`
        )->a( n = `selected` v = `{SUM}`
        )->a( n = `enabled`  v = `{NUMERIC}` ).

    form = page->ele( `Toolbar` ).
    form->tag( `Button`
        )->a( n = `text`  v = `Apply`
        )->a( n = `press` v = client->_event( `APPLY` )
        )->tag( `Button`
        )->a( n = `text`  v = `Reset`
        )->a( n = `press` v = client->_event( `RESET` )
        )->tag( `ToolbarSpacer`
        )->tag( `Input`
        )->a( n = `value`       v = client->_bind( mv_name )
        )->a( n = `placeholder` v = `Layout name`
        )->a( n = `width`       v = `12rem`
        )->tag( `CheckBox`
        )->a( n = `text`     v = `Default`
        )->a( n = `selected` v = client->_bind( mv_default )
        )->tag( `CheckBox`
        )->a( n = `text`     v = `Shared`
        )->a( n = `selected` v = client->_bind( mv_shared )
        )->a( n = `enabled`  b = mv_sharing
        )->tag( `Button`
        )->a( n = `text`  v = `Save Layout`
        )->a( n = `type`  v = `Emphasized`
        )->a( n = `press` v = client->_event( `SAVE` ) ).

    " the layouts the user sees
    table = page->ele( `Table`
        )->a( n = `headerText` v = `Saved Layouts`
        )->a( n = `items`      v = client->_bind( mt_row ) ).
    columns = table->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Name` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Owner` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Info` ).
    columns->tag( `Column` ).
    columns->tag( `Column` ).
    columns->tag( `Column` ).

    cells = table->ele( `items`
        )->ele( `ColumnListItem`
        )->ele( `cells` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{NAME}`
        )->tag( `Text`
        )->a( n = `text` v = `{OWNER}`
        )->tag( `Text`
        )->a( n = `text` v = `{INFO}`
        )->tag( `Button`
        )->a( n = `text`  v = `Load`
        )->a( n = `press` v = client->_event( val = `LOAD`
                                              arg = `${NAME}` )
        )->tag( `Button`
        )->a( n = `text`  v = `Transport...`
        )->a( n = `press` v = client->_event( val = `TRANSPORT`
                                              arg = `${NAME}` )
        )->tag( `Button`
        )->a( n = `icon`    v = `sap-icon://delete`
        )->a( n = `tooltip` v = `Delete`
        )->a( n = `press`   v = client->_event( val = `DELETE`
                                                arg = `${NAME}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
