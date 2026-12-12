"! Sample: a table from a database table with a layout - and the layouts of
"! that table handled by the app's code, each under its own heading in the
"! panel above the table:
"! the layout popup on its Select or Delete tab
"! (z2ui5_cl_utk_layo_pop=>factory( ) with open_layout / delete_layout),
"! a saved layout chosen from a list and loaded by its guid
"! (z2ui5_cl_utk_layo_manager=>choose_layout( ), factory_by_guid( )), and
"! the user's layouts copied to other handles (copy_layouts( )) - here to
"! the list COPY of the same table (HANDLE03), which the switch shows. The
"! copy asks before it writes and copies a layout only once; the copies are
"! deleted like every layout, on the Delete tab.
CLASS /z2ui5/cl_utk_app_smp_43 DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES BEGIN OF ty_s_tab.
    INCLUDE TYPE /z2ui5/utk1.
    TYPES selkz TYPE abap_bool.
    TYPES END OF ty_s_tab.
    TYPES ty_t_table TYPE STANDARD TABLE OF ty_s_tab WITH DEFAULT KEY.

    CONSTANTS:
      "! the two lists whose layouts the sample keeps apart - the key of the switch
      BEGIN OF cs_list,
        main TYPE string VALUE `MAIN`,
        copy TYPE string VALUE `COPY`,
      END OF cs_list.

    DATA mt_table  TYPE ty_t_table.
    DATA mo_layout TYPE REF TO /z2ui5/cl_utk_layo_manager.
    "! the list shown, one of cs_list
    DATA mv_list   TYPE string.

  PROTECTED SECTION.
    "! HANDLE02 of the layouts - a name for the table of this page
    CONSTANTS cv_table TYPE string VALUE `T_01`.

    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS on_init.
    METHODS on_event.
    METHODS render_main.
    METHODS get_data.
    METHODS init_layout.
    METHODS on_after_navigation.

    "! HANDLE01 of the layouts - the name of this class
    METHODS app_name
      RETURNING
        VALUE(result) TYPE string.

    "! HANDLE03 of a list: empty for the main list, COPY for the other
    METHODS handle_of_list
      IMPORTING
        list          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! the saved layouts of a list the user sees
    METHODS layouts_of_list
      IMPORTING
        list          TYPE string
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_manager=>ty_t_head.

    "! back from choose_layout( ): the layout chosen, loaded by its guid
    METHODS layout_chosen
      IMPORTING
        popup TYPE REF TO /z2ui5/cl_utk_layo_pop_sel.

    "! the user's own layouts of the main list the COPY list has none of that name for
    METHODS layouts_to_copy
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_manager=>ty_t_copy.

    "! asks whether to copy - nothing is written here
    METHODS copy_ask.
    "! copies, after the user said yes
    METHODS copy.

  PRIVATE SECTION.

ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_43 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      on_init( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      on_after_navigation( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_init.

    mv_list = cs_list-main.
    init_layout( ).
    get_data( ).
    render_main( ).

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN 'BACK'.
        client->nav_app_leave( ).

      WHEN `LAYOUT_OPEN`.
        " the popup of the settings button, on its Select tab
        client->nav_app_call( /z2ui5/cl_utk_layo_pop=>factory( layout      = mo_layout
                                                              open_layout = abap_true ) ).

      WHEN `LAYOUT_DELETE`.
        " ... and on its Delete tab - the user chooses there what goes
        client->nav_app_call( /z2ui5/cl_utk_layo_pop=>factory( layout        = mo_layout
                                                              delete_layout = abap_true ) ).

      WHEN `LAYOUT_CHOOSE`.
        " the saved layouts of these handles in a popup to select one - a
        " z2ui5_cl_utk_layo_pop_sel, see layout_chosen( ) for its result
        IF layouts_of_list( mv_list ) IS INITIAL.
          client->message_box_display( `No saved layout to choose from - save one with the settings button of the table first.` ).
          RETURN.
        ENDIF.
        client->nav_app_call( /z2ui5/cl_utk_layo_manager=>choose_layout(
            control  = /z2ui5/cl_utk_layo_manager=>m_table
            handle01 = app_name( )
            handle02 = cv_table
            handle03 = handle_of_list( mv_list ) ) ).

      WHEN `LIST`.
        " mv_list came with the event: the layout of the other list - its
        " default, or the columns as they are
        IF mv_list <> cs_list-copy.
          mv_list = cs_list-main.
        ENDIF.
        CLEAR mo_layout.
        init_layout( ).
        render_main( ).

      WHEN `COPY`.
        copy_ask( ).

      WHEN OTHERS.
        " the settings button of the table
        /z2ui5/cl_utk_layo_pop=>on_event_layout( client = client
                                                layout = mo_layout ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_after_navigation.
      DATA lo_prev TYPE REF TO /z2ui5/if_app.
          DATA temp1 TYPE REF TO /z2ui5/cl_utk_layo_pop_sel.
          DATA temp2 TYPE REF TO /z2ui5/cl_utk_pop_confirm.

    IF client->check_on_nav_back( ) IS NOT INITIAL.
      " back from one of the sample's own popups - only the cast is caught
      lo_prev = client->get_app_prev( ).
      TRY.
          temp1 ?= lo_prev.
          layout_chosen( temp1 ).
        CATCH cx_sy_move_cast_error ##NO_HANDLER.
      ENDTRY.
      TRY.
          temp2 ?= lo_prev.
          IF temp2->check_confirmed( ) = abap_true.
            copy( ).
          ENDIF.
        CATCH cx_sy_move_cast_error ##NO_HANDLER.
      ENDTRY.
    ENDIF.

    " back from the layout popup - opened by the settings button or by this
    " sample on another tab: take over the layout chosen there. On any
    " other navigation take_over( ) changes nothing; the view is displayed
    " either way
    /z2ui5/cl_utk_layo_pop=>take_over( client = client
                                      layout = mo_layout ).
    render_main( ).

  ENDMETHOD.

  METHOD layout_chosen.

    FIELD-SYMBOLS <head> TYPE /z2ui5/cl_utk_layo_manager=>ty_s_head.

    DATA ls_result TYPE /z2ui5/cl_utk_layo_pop_sel=>ty_s_result.
    DATA temp3 LIKE REF TO mt_table.
    ls_result = popup->result( ).
    IF ls_result-check_confirmed = abap_false OR ls_result-row IS NOT BOUND.
      RETURN.
    ENDIF.

    " the row chosen is the head of a layout. factory_by_guid( ) loads its
    " positions over the columns of the layout shown - a column the saved
    " layout does not know keeps its place - and the layout is pointed at
    " the table again
    ASSIGN ls_result-row->* TO <head>.
    mo_layout = /z2ui5/cl_utk_layo_manager=>factory_by_guid( layout_guid = <head>-guid
                                                            t_comps     = mo_layout->ms_layout-t_layout ).
    GET REFERENCE OF mt_table INTO temp3.
mo_layout->set_data( temp3 ).
    client->message_toast_display( |Layout { <head>-layout } loaded by its guid| ).

  ENDMETHOD.

  METHOD layouts_to_copy.

    DATA lt_there TYPE /z2ui5/cl_utk_layo_manager=>ty_t_head.
    DATA lv_uname TYPE /z2ui5/cl_utk_util_context=>ty_s_sy-uname.
    DATA temp4 TYPE /z2ui5/cl_utk_layo_manager=>ty_t_head.
    DATA ls_head LIKE LINE OF temp4.
      DATA temp5 LIKE sy-subrc.
      DATA temp6 TYPE /z2ui5/cl_utk_layo_manager=>ty_s_copy.
    lt_there = layouts_of_list( cs_list-copy ).
    lv_uname = /z2ui5/cl_utk_util_context=>sy_get( )-uname.

    " ty_s_copy: the guid of the original and the handles of the copy - the
    " same app and table, the other list
    temp4 = layouts_of_list( cs_list-main ).
    LOOP AT temp4 INTO ls_head WHERE uname = lv_uname.
      READ TABLE lt_there WITH KEY layout = ls_head-layout uname = ls_head-uname TRANSPORTING NO FIELDS.
      temp5 = sy-subrc.
      IF temp5 = 0.
        CONTINUE.
      ENDIF.
      CLEAR temp6.
      temp6-guid = ls_head-guid.
      temp6-handle01 = ls_head-handle01.
      temp6-handle02 = ls_head-handle02.
      temp6-handle03 = handle_of_list( cs_list-copy ).
      temp6-handle04 = ls_head-handle04.
      INSERT temp6 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD copy_ask.

    DATA lv_count TYPE i.
    lv_count = lines( layouts_to_copy( ) ).
    IF lv_count = 0.
      client->message_box_display( `Nothing to copy: save a layout of your own in the main list first - one the COPY list already has is not copied again.` ).
      RETURN.
    ENDIF.
    client->nav_app_call( /z2ui5/cl_utk_pop_confirm=>factory(
        i_question_text       = |Copy { lv_count } layout(s) of yours from the main list to the list COPY?|
        i_title               = `Copy Layouts`
        i_button_text_confirm = `Copy` ) ).

  ENDMETHOD.

  METHOD copy.
        DATA lt_new TYPE /z2ui5/cl_utk_layo_manager=>ty_t_head.
        DATA lx_error TYPE REF TO /z2ui5/cx_utk_util_error.

    TRY.
        " one LUW, committed (iv_commit = abap_true, the default); every copy
        " is checked with z2ui5_if_utk_layo_auth like a save in the popup,
        " and nothing is written when one is refused
        lt_new = /z2ui5/cl_utk_layo_manager=>copy_layouts( layouts_to_copy( ) ).
        client->message_toast_display( |{ lines( lt_new ) } layout(s) copied - switch to the list COPY to see them| ).
      CATCH /z2ui5/cx_utk_util_error INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.
    get_data( ).

  ENDMETHOD.

  METHOD layouts_of_list.

    result = /z2ui5/cl_utk_layo_manager=>select_layouts( control  = /z2ui5/cl_utk_layo_manager=>m_table
                                                        handle01 = app_name( )
                                                        handle02 = cv_table
                                                        handle03 = handle_of_list( list ) ).

  ENDMETHOD.

  METHOD handle_of_list.

    IF list = cs_list-copy.
      result = `COPY`.
    ENDIF.

  ENDMETHOD.

  METHOD app_name.

    result = /z2ui5/cl_utk_util_context=>rtti_get_classname_by_ref( me ).

  ENDMETHOD.

  METHOD render_main.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp7 LIKE REF TO mt_table.
DATA temp1 TYPE string.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            " abap2ui5lint-disable unused-namespace-declaration -- z2ui5_cl_utk_layo_builder writes controls with these prefixes into this view
            )->a( n = `xmlns:core`   v = `sap.ui.core`
            )->a( n = `xmlns:form`   v = `sap.ui.layout.form`
            )->a( n = `xmlns:mchart` v = `sap.suite.ui.microchart`
            )->a( n = `xmlns:si`     v = `sap.suite.ui.commons.statusindicator`
            " abap2ui5lint-enable unused-namespace-declaration
            )->a( n = `displayBlock` b = abap_true
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `Layout`
            )->a( n = `navButtonPress` v = client->_event( 'BACK' )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `class`          v = `sapUiContentPadding` ).

    box = page->ele( `Panel`
        )->a( n = `headerText` v = `The layouts of this table, by the app's code`
        )->a( n = `expandable` v = `true`
        )->a( n = `expanded`   v = `true`
        )->ele( `VBox` ).

    box->tag( `Title`
            )->a( n = `text` v = `The layout popup on another tab - factory( open_layout / delete_layout )`
        )->ele( `HBox`
            )->tag( `Button`
                )->a( n = `text`  v = `Select Layout...`
                )->a( n = `press` v = client->_event( `LAYOUT_OPEN` )
            )->tag( `Button`
                )->a( n = `text`  v = `Delete Layout...`
                )->a( n = `class` v = `sapUiTinyMarginBegin`
                )->a( n = `press` v = client->_event( `LAYOUT_DELETE` ) ).

    box->tag( `Title`
            )->a( n = `text`  v = `A saved layout from a list, loaded by its guid - choose_layout( ), factory_by_guid( )`
            )->a( n = `class` v = `sapUiSmallMarginTop`
        )->tag( `Button`
            )->a( n = `text`  v = `Choose from a List...`
            )->a( n = `press` v = client->_event( `LAYOUT_CHOOSE` ) ).

    box->tag( `Title`
            )->a( n = `text`  v = `Layouts copied to other handles - copy_layouts( )`
            )->a( n = `class` v = `sapUiSmallMarginTop`
        )->ele( `HBox`
            )->a( n = `alignItems` v = `Center`
            )->ele( `SegmentedButton`
                )->a( n = `selectedKey`     v = client->_bind( mv_list )
                )->a( n = `selectionChange` v = client->_event( `LIST` )
                )->ele( `items`
                    )->tag( `SegmentedButtonItem`
                        )->a( n = `key`  v = cs_list-main
                        )->a( n = `text` v = `Main list`
                    )->tag( `SegmentedButtonItem`
                        )->a( n = `key`  v = cs_list-copy
                        )->a( n = `text` v = `List COPY (HANDLE03)`
                )->end(
            )->end(
            )->tag( `Button`
                )->a( n = `text`  v = `Copy my Layouts to the List COPY...`
                )->a( n = `class` v = `sapUiTinyMarginBegin`
                )->a( n = `press` v = client->_event( `COPY` ) ).

    GET REFERENCE OF mt_table INTO temp7.
IF mv_list = cs_list-copy.
  temp1 = `Rows of the layout table, with the layout of the list COPY`.
ELSE.
  temp1 = `Rows of the layout table, with the layout of the main list`.
ENDIF.
/z2ui5/cl_utk_layo_builder=>xml_build_table( i_data       = temp7
                                                i_xml        = page
                                                i_client     = client
                                                i_layout     = mo_layout
                                                i_headertext = temp1 ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD get_data.

    " the rows have a column of their own (SELKZ) behind those of the table
    SELECT * FROM /z2ui5/utk1 UP TO 10 ROWS INTO CORRESPONDING FIELDS OF TABLE mt_table
      ORDER BY PRIMARY KEY ##SUBRC_OK.

  ENDMETHOD.

  METHOD init_layout.
    DATA temp8 LIKE REF TO mt_table.

    IF mo_layout IS BOUND.
      RETURN.
    ENDIF.

    " the four handles are the key of the layouts: the app, its table and -
    " here - the list; the default layout of these handles is loaded
    GET REFERENCE OF mt_table INTO temp8.
mo_layout = /z2ui5/cl_utk_layo_manager=>factory( control  = /z2ui5/cl_utk_layo_manager=>m_table
                                                    data     = temp8
                                                    handle01 = app_name( )
                                                    handle02 = cv_table
                                                    handle03 = handle_of_list( mv_list )
                                                    handle04 = '' ).

  ENDMETHOD.

ENDCLASS.
