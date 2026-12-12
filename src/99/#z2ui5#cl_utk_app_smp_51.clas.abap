"! Sample: z2ui5_cl_utk_var_filter - select-options for the fields of the
"! table T100 inline in the page, the rows read with a dynamic WHERE. T100
"! is a table of Standard ABAP: where it is not there or may not be used
"! (ABAP Cloud) the page shows the error text instead of the selection.
"! The Name column shows the text of each field's data element, the
"! technical name under it.
CLASS /z2ui5/cl_utk_app_smp_51 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA mr_table       TYPE REF TO data.
    DATA mo_multiselect TYPE REF TO /z2ui5/cl_utk_var_filter.
    DATA client TYPE REF TO /z2ui5/if_client.
    DATA mv_expanded TYPE abap_bool VALUE abap_true.
    "! why the sample cannot run on this system - empty where it can
    DATA mv_error TYPE string.

    METHODS on_event.
    METHODS view_display.
    METHODS set_data.
    METHODS on_init.

  PROTECTED SECTION.
    DATA mv_tabname TYPE string VALUE `T100`.

  PRIVATE SECTION.

ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_51 IMPLEMENTATION.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `BUTTON_START`.
        IF mo_multiselect IS BOUND.
          set_data( ).
        ENDIF.

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD set_data.

    FIELD-SYMBOLS <tab> TYPE ANY TABLE.

    " the select-options are bound to the view, so their names come back from
    " the browser - only a field of the table goes into the WHERE clause:
    " filter_get_sql_where drops what is no identifier, but an unknown column
    " would end the dynamic SELECT in a CX_SY_DYNAMIC_OSQL_* exception
    DATA lt_filter LIKE mo_multiselect->ms_result-t_filter.
    DATA lt_comp TYPE abap_component_tab.
    DATA ls_filter LIKE LINE OF mo_multiselect->ms_result-t_filter.
      DATA temp1 LIKE sy-subrc.
    DATA lv_where TYPE string.
    DATA lx_error TYPE REF TO cx_root.
    lt_comp = /z2ui5/cl_utk_util_context=>rtti_get_t_attri_by_table_name( mv_tabname ).

    LOOP AT mo_multiselect->ms_result-t_filter INTO ls_filter.

      READ TABLE lt_comp WITH KEY name = ls_filter-name TRANSPORTING NO FIELDS.
      temp1 = sy-subrc.
      IF temp1 = 0.
        INSERT ls_filter INTO TABLE lt_filter.
      ENDIF.
    ENDLOOP.


    lv_where = /z2ui5/cl_utk_util_context=>filter_get_sql_where( lt_filter ).
    ASSIGN mr_table->* TO <tab>.
    " ORDER BY keeps UP TO downportable: without it the 702 downport leaves
    " the statement half rewritten
    " T100 is not released on ABAP Cloud: the text of the error instead of a dump
    TRY.
        SELECT * FROM (mv_tabname)
          WHERE (lv_where)
          ORDER BY PRIMARY KEY
          INTO CORRESPONDING FIELDS OF TABLE @<tab> UP TO 100 ROWS ##SUBRC_OK.
      CATCH cx_root INTO lx_error.
        client->message_box_display( lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA vbox TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA lo_panel TYPE REF TO /z2ui5/cl_ui5_view_builder.
    FIELD-SYMBOLS <table> TYPE data.
    DATA tab TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA lo_columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA lo_cells TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
                     )->ele( n = `View` ns = `mvc`
                     )->a( n = `xmlns` v = `sap.m`
                     )->a( n = `xmlns:mvc` v = `sap.ui.core.mvc`
                     )->a( n = `displayBlock` v = `true`
                     )->a( n = `height` v = `100%` ).

    view = view->ele( `Shell`
               )->ele( `Page`
               )->a( n = `id` v = `page_main`
               )->a( n = `title` v = `abap2UI5 - Select-Options`
               )->a( n = `navButtonPress` v = client->_event( `BACK` )
               )->a( n = `showNavButton` b = client->check_app_prev_stack( ) ).

    " no table to select from: the error text is the page
    IF mv_error IS NOT INITIAL.
      view->tag( `MessageStrip`
          )->a( n = `text`     v = client->_bind( mv_error )
          )->a( n = `type`     v = `Error`
          )->a( n = `showIcon` v = `true`
          )->a( n = `class`    v = `sapUiSmallMargin` ).
      client->view_display( view->stringify( ) ).
      RETURN.
    ENDIF.

    vbox = view->ele( `VBox` ).


    lo_panel = vbox->ele( `Panel`
                         )->a( n = `expandable` b = abap_true
                         )->a( n = `expanded` v = client->_bind( mv_expanded )
                         )->a( n = `headerText` v = `Selection Screen` ).

    mo_multiselect->set_output( client = client
                                view   = lo_panel ).


    ASSIGN mr_table->* TO <table>.

    tab = vbox->ele( `Table`
                    )->a( n = `items` v = client->_bind( <table> )
                    )->ele( `headerToolbar`
                    )->ele( `OverflowToolbar`
                    )->tag( `ToolbarSpacer`
                    )->tag( `Button`
                    )->a( n = `text` v = `Go`
                    )->a( n = `press` v = client->_event( `BUTTON_START` )
                    )->a( n = `type` v = `Emphasized`
                    )->end(
                    )->end( ).


    lo_columns = tab->ele( `columns` ).
    lo_columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `SPRSL` ).
    lo_columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `ARBGB` ).
    lo_columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `MSGNR` ).
    lo_columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `TEXT` ).


    lo_cells = tab->ele( `items`
                         )->ele( `ColumnListItem` ).
    lo_cells->tag( `Text`
        )->a( n = `text` v = `{SPRSL}` ).
    lo_cells->tag( `Text`
        )->a( n = `text` v = `{ARBGB}` ).
    lo_cells->tag( `Text`
        )->a( n = `text` v = `{MSGNR}` ).
    lo_cells->tag( `Text`
        )->a( n = `text` v = `{TEXT}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      on_init( ).
      RETURN.
    ENDIF.

    " not bound where the table is missing - see on_init( )
    IF mo_multiselect IS BOUND.
      IF mo_multiselect->main( client ) IS NOT INITIAL.
        RETURN.
      ENDIF.
    ENDIF.

    " navigated, but not back from a popup of the select-options (a restored
    " draft, a return from another app): the view is shown again
    IF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
      RETURN.
    ENDIF.

    IF client->get( )-event IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_init.

    DATA ls_variant TYPE /z2ui5/cl_utk_var_db=>ty_s_db.
    DATA lx_error   TYPE REF TO cx_root.

    " T100 is not there on every platform: rtti_create_tab_by_name( )
    " answers an unbound reference for a type the system does not know, and
    " a type that may not be used raises - either way the page shows why
    TRY.
        mr_table = /z2ui5/cl_utk_util_context=>rtti_create_tab_by_name( mv_tabname ).
        IF mr_table IS BOUND.
          ls_variant-handle01 = `TEST`.
          mo_multiselect = /z2ui5/cl_utk_var_filter=>factory_by_name( val       = mv_tabname
                                                                     s_variant = ls_variant ).
        ELSE.
          mv_error = |Table { mv_tabname } is not known on this system (ABAP Cloud has no { mv_tabname }) - |
                  && `this sample needs it. The other select-option samples run on every platform.`.
        ENDIF.
      CATCH cx_root INTO lx_error.
        CLEAR mo_multiselect.
        mv_error = lx_error->get_text( ).
    ENDTRY.

    view_display( ).

  ENDMETHOD.

ENDCLASS.
