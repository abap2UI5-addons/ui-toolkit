"! Sample: a table with a layout and the cell controls of the layouts - a
"! column typed with one of the types ty_s_cell_* of
"! z2ui5_cl_utk_layo_builder is drawn as that
"! control: icon, generic tag, progress indicator, radial micro chart and
"! status indicator, object status, object number and object identifier
"! to look at, input, switch, button and link to work with. The input is
"! bound to the row, the switch, the button, the link and the title of the
"! object identifier raise the event named in the row (CHANGE / PRESS) with
"! its argument (CHANGE_VALUE / PRESS_VALUE). A click on a column header sorts (i_col_sort).
"! The check boxes above the table switch the other options of
"! xml_build_table( ) on and off, one each - render_main( ) has the call:
"! a selection bound to the rows (i_sel_mode, i_sel_bind_to), a colour per
"! row (i_row_color), controls and subcolumns in one cell
"! (i_sub_col_controls), the table without its toolbar (i_toolbar) and a
"! press on a row with two of its fields (i_col_bind_to, i_t_col_bind_to). The
"! search field (i_search_value), a button of the app in the toolbar
"! (i_t_toolbar_button) and the column Light, a structure of the app drawn
"! as an icon (i_t_cell_control), are always there. The column Approve is a
"! button of the app's own type (*_CELL_BUTTON) with VISIBLE per row, the
"! column Actions two buttons in one cell (an own type *_CELL_BUTTONS of
"! button structures, ENABLED per row). The column Status indicator moves
"! into the row on a screen narrower than a desktop (min_screen_width of
"! the app's t_column, see init_layout( )). The column Names is fixed
"! (fixed of t_column): the layout popup neither hides nor moves it. The
"! popup moves the other columns with buttons and by drag and drop
"! (ms_popup-move of the layout), and its button Reset deletes the user's
"! own layout and loads the default one (ms_popup-reset). Its texts are
"! those of the logon language (ms_popup-texts).
CLASS /z2ui5/cl_utk_app_smp_41 DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      "! a structure of the app - i_t_cell_control maps it to the icon
      BEGIN OF ty_s_light,
        src   TYPE string,
        size  TYPE string,
        color TYPE string,
      END OF ty_s_light.
    TYPES:
      "! a button of the app's own - a type named *_CELL_BUTTON is drawn as
      "! a button; ENABLED and VISIBLE per row are only taken from such a type
      BEGIN OF ty_s_approve_cell_button,
        text        TYPE string,
        icon        TYPE string,
        visible     TYPE abap_bool,
        press       TYPE string,
        press_value TYPE string,
      END OF ty_s_approve_cell_button.
    TYPES:
      "! a button of the cell Actions - any structure of the button fields
      BEGIN OF ty_s_copy_button,
        text        TYPE string,
        icon        TYPE string,
        press       TYPE string,
        press_value TYPE string,
      END OF ty_s_copy_button.
    TYPES:
      "! the other button of the cell Actions, ENABLED per row
      BEGIN OF ty_s_remove_button,
        text        TYPE string,
        icon        TYPE string,
        type        TYPE string,
        enabled     TYPE abap_bool,
        press       TYPE string,
        press_value TYPE string,
      END OF ty_s_remove_button.
    TYPES:
      "! several buttons in one cell - a type named *_CELL_BUTTONS whose
      "! components are button structures, drawn side by side in their order
      BEGIN OF ty_s_row_cell_buttons,
        copy   TYPE ty_s_copy_button,
        remove TYPE ty_s_remove_button,
      END OF ty_s_row_cell_buttons.

    TYPES:
      BEGIN OF ty_s_tab,
        names             TYPE string,
        icon              TYPE /z2ui5/cl_utk_layo_builder=>ty_s_cell_icon,
        generictag        TYPE /z2ui5/cl_utk_layo_builder=>ty_s_cell_generictag,
        progressindicator TYPE /z2ui5/cl_utk_layo_builder=>ty_s_cell_progressind,
        radialmicrochart  TYPE /z2ui5/cl_utk_layo_builder=>ty_s_cell_radialchart,
        statusindicator   TYPE /z2ui5/cl_utk_layo_builder=>ty_s_cell_statusind,
        remark            TYPE /z2ui5/cl_utk_layo_builder=>ty_s_cell_input,
        active            TYPE /z2ui5/cl_utk_layo_builder=>ty_s_cell_switch,
        action            TYPE /z2ui5/cl_utk_layo_builder=>ty_s_cell_button,
        status            TYPE /z2ui5/cl_utk_layo_builder=>ty_s_cell_objstatus,
        amount            TYPE /z2ui5/cl_utk_layo_builder=>ty_s_cell_objnumber,
        object            TYPE /z2ui5/cl_utk_layo_builder=>ty_s_cell_objident,
        details           TYPE /z2ui5/cl_utk_layo_builder=>ty_s_cell_link,
        light             TYPE ty_s_light,
        approve           TYPE ty_s_approve_cell_button,
        actions           TYPE ty_s_row_cell_buttons,
        "! the colour key of the row - i_row_color writes it to the DOM
        color             TYPE string,
        selkz             TYPE abap_bool,
      END OF ty_s_tab.
    TYPES ty_t_table TYPE STANDARD TABLE OF ty_s_tab WITH DEFAULT KEY.

    DATA mt_table  TYPE ty_t_table.
    DATA mo_layout TYPE REF TO /z2ui5/cl_utk_layo_manager.

    "! the search field of the toolbar (i_search_value)
    DATA mv_search      TYPE string.
    " the options of xml_build_table( ) the check boxes switch
    DATA mv_opt_select  TYPE abap_bool.
    DATA mv_opt_color   TYPE abap_bool.
    DATA mv_opt_stack   TYPE abap_bool.
    DATA mv_opt_toolbar TYPE abap_bool.
    DATA mv_opt_press   TYPE abap_bool.

  PROTECTED SECTION.
    DATA client            TYPE REF TO /z2ui5/if_client.

    METHODS on_init.
    METHODS on_event.
    METHODS render_main.
    METHODS get_data.
    METHODS init_layout.
    METHODS on_after_navigation.

    "! a row of the table - its controls by the state of the row
    METHODS row
      IMPORTING
        name          TYPE string
        icon          TYPE string
        percent       TYPE string
        state         TYPE string
        active        TYPE abap_bool
      RETURNING
        VALUE(result) TYPE ty_s_tab.

  PRIVATE SECTION.

ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_41 IMPLEMENTATION.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN 'ROW_SELECT'.
        IF mv_opt_press = abap_true.
          " the press on a row: its fields as the arguments
          client->message_toast_display( |{ client->get_event_arg( ) }: { client->get_event_arg( 2 ) }| ).
        ELSE.
          mo_layout->set_selkz( t_event_arg = client->get( )-t_event_arg
                                data        = REF #( mt_table ) ).
        ENDIF.

      WHEN 'BACK'.
        client->nav_app_leave( ).

      WHEN 'ROW_ACTION'.
        " the button of a row: its event is the PRESS of the row, the
        " argument its PRESS_VALUE - and the input of the row has travelled
        " back with the table
        READ TABLE mt_table INTO DATA(ls_row) WITH KEY names = client->get_event_arg( ).
        IF sy-subrc = 0.
          client->message_toast_display( |{ ls_row-names }: remark "{ ls_row-remark-value }", active "{ ls_row-active-state }"| ).
        ENDIF.

      WHEN `ROW_APPROVE`.
        " the button of the app's own type, visible only where the row is
        " not on track
        client->message_toast_display( |{ client->get_event_arg( ) } approved| ).

      WHEN `ROW_COPY` OR `ROW_REMOVE`.
        " a button of the cell Actions: its own PRESS and PRESS_VALUE
        client->message_toast_display( |{ COND #( WHEN client->get( )-event = `ROW_COPY` THEN `Copy` ELSE `Remove` ) } { client->get_event_arg( ) }| ).

      WHEN 'ROW_LINK'.
        " the link and the title of the object identifier: PRESS and
        " PRESS_VALUE, as the button
        client->message_toast_display( |Details of { client->get_event_arg( ) }| ).

      WHEN 'ROW_SWITCH'.
        " the switch of a row: CHANGE and CHANGE_VALUE
        client->message_toast_display( |Switch of { client->get_event_arg( ) } changed| ).

      WHEN `RELOAD`.
        " the button of the app in the toolbar (i_t_toolbar_button)
        get_data( ).
        client->message_toast_display( `Rows read again` ).

      WHEN `OPTION`.
        " a check box above the table: the table is built anew with it
        render_main( ).

      WHEN `SELECTION_CHANGE`.
        " i_sel_mode with i_sel_bind_to: the selection is a field of the
        " row and has come back with the table
        client->message_toast_display( |{ REDUCE i( INIT n = 0
                                                    FOR ls_sel IN mt_table WHERE ( selkz = abap_true )
                                                    NEXT n = n + 1 ) } row(s) selected| ).

      WHEN `SEARCH`.
        " i_search_value: the field is bound to mv_search and raises SEARCH -
        " which rows match is the app's part. The sample builds its rows
        " anew and keeps those whose name matches
        get_data( ).
        /z2ui5/cl_utk_util_context=>itab_filter_by_val( EXPORTING val         = mv_search
                                                                 fields      = VALUE #( ( `NAMES` ) )
                                                                 ignore_case = abap_true
                                                       CHANGING  tab         = mt_table ).

      WHEN OTHERS.
        " the settings button, and a click on a column header (i_col_sort)
        /z2ui5/cl_utk_layo_pop=>on_event_layout( client = client
                                                layout = mo_layout
                                                data   = REF #( mt_table ) ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_init.

    mv_opt_toolbar = abap_true.
    get_data( ).
    init_layout( ).
    render_main( ).

  ENDMETHOD.

  METHOD render_main.

    DATA(view) = /z2ui5/cl_ui5_view_builder=>factory(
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

    DATA(page) = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `Layout`
            )->a( n = `navButtonPress` v = client->_event( 'BACK' )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `class`          v = `sapUiContentPadding` ).

    " the options of xml_build_table( ), one check box each
    page->ele( `Toolbar`
        )->tag( `Title`
            )->a( n = `text` v = `Table options`
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Selection (i_sel_mode, i_sel_bind_to)`
            )->a( n = `selected` v = client->_bind( mv_opt_select )
            )->a( n = `select`   v = client->_event( `OPTION` )
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Row colour (i_row_color)`
            )->a( n = `selected` v = client->_bind( mv_opt_color )
            )->a( n = `select`   v = client->_event( `OPTION` )
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Subcolumns in the cell (i_sub_col_controls)`
            )->a( n = `selected` v = client->_bind( mv_opt_stack )
            )->a( n = `select`   v = client->_event( `OPTION` )
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Toolbar (i_toolbar)`
            )->a( n = `selected` v = client->_bind( mv_opt_toolbar )
            )->a( n = `select`   v = client->_event( `OPTION` )
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Press on a row (i_col_type, i_col_bind_to, i_t_col_bind_to)`
            )->a( n = `selected` v = client->_bind( mv_opt_press )
            )->a( n = `select`   v = client->_event( `OPTION` ) ).

    " i_row_color only writes the key of the row to the DOM
    " (<tr data-color="warn">) - the colour of a key is CSS of the app
    IF mv_opt_color = abap_true.
      page->tag( n = `HTML` ns = `core`
          )->a( n = `content` t = `<style>`
                               && `tr[data-color="warn"] > td { background-color: #FFF8D6; } `
                               && `tr[data-color="bad"] > td { background-color: #FFEAF4; }`
                               && `</style>` ).
    ENDIF.

    /z2ui5/cl_utk_layo_builder=>xml_build_table(
        i_data             = REF #( mt_table )
        i_xml              = page
        i_client           = client
        i_layout           = mo_layout
        i_headertext       = `Cell controls`
        i_col_sort         = abap_true
        " a search field in the toolbar, bound to mv_search - its event is SEARCH
        i_search_value     = REF #( mv_search )
        " a button of the app in the toolbar, before the settings button
        i_t_toolbar_button = VALUE #( ( text  = `Reload`
                                        icon  = `sap-icon://refresh`
                                        press = client->_event( `RELOAD` ) ) )
        " the structure of the app (the column LIGHT) drawn as an icon - the
        " rollname is the name of its type, a pattern
        i_t_cell_control   = VALUE #( ( rollname = `TY_S_LIGHT`
                                        control  = /z2ui5/cl_utk_layo_builder=>cs_cell_control-icon ) )
        " a mode of sap.m.Table, and the field of the row that is the
        " selection - the event is SELECTION_CHANGE (or i_sel_event)
        i_sel_mode         = COND #( WHEN mv_opt_select = abap_true THEN `MultiSelect` )
        i_sel_bind_to      = COND #( WHEN mv_opt_select = abap_true THEN `SELKZ` )
        " the field of the row with the colour key
        i_row_color        = COND #( WHEN mv_opt_color = abap_true THEN `COLOR` )
        " a control column shows its subcolumns below the control - without
        " it the column Icon shows the icon only (see init_layout( ))
        i_sub_col_controls = mv_opt_stack
        " abap_false: no header toolbar - no settings button, no search
        " field, the header text is the table's own
        i_toolbar          = mv_opt_toolbar
        " a row that can be pressed: ROW_SELECT with the name of the row and
        " the text of its status - a field of a structured column - as the
        " arguments
        i_col_type         = COND #( WHEN mv_opt_press = abap_true THEN `Navigation` )
        i_col_bind_to      = COND #( WHEN mv_opt_press = abap_true THEN `NAMES` )
        i_t_col_bind_to    = COND #( WHEN mv_opt_press = abap_true THEN VALUE #( ( `STATUS-TEXT` ) ) ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      on_init( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      on_after_navigation( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

    " the table again: the restored draft holds the layout's reference to a
    " copy of it (z2ui5_cl_utk_layo_manager=>set_data)
    mo_layout->sort( data = REF #( mt_table ) ).

  ENDMETHOD.

  METHOD get_data.

    mt_table = VALUE #(
        ( row( name = `Viktor` icon = `sap-icon://customer` percent = `70` state = `Warning` active = abap_true ) )
        ( row( name = `Lars`   icon = `sap-icon://end-user-experience-monitoring` percent = `20` state = `Success` active = abap_false ) )
        ( row( name = `Anna`   icon = `sap-icon://employee` percent = `95` state = `Error` active = abap_true ) ) ).

  ENDMETHOD.

  METHOD row.

    result-names             = name.
    result-icon              = VALUE #( src       = icon
                                        icon_size = '2rem' ).
    result-generictag        = VALUE #( text   = name
                                        status = state
                                        design = 'StatusIconHidden' ).
    result-progressindicator = VALUE #( percentvalue = percent
                                        state        = state ).
    result-radialmicrochart  = VALUE #( percentage            = percent
                                        valuecolor            = SWITCH #( state
                                                                          WHEN `Success` THEN 'Good'
                                                                          WHEN `Warning` THEN 'Critical'
                                                                          ELSE 'Error' )
                                        radialmicrochart_size = 'S' ).
    result-statusindicator   = VALUE #( value                = percent
                                        fillcolor_error      = '100'
                                        fillcolor_critical   = '80'
                                        fillcolor_good       = '40'
                                        shapeid              = 'tool'
                                        statusindicator_size = 'Medium' ).
    result-remark            = VALUE #( placeholder = 'Remark'
                                        enabled     = abap_true
                                        editable    = abap_true
                                        visible     = abap_true ).
    result-active            = VALUE #( state         = active
                                        customtexton  = 'Yes'
                                        customtextoff = 'No'
                                        enabled       = abap_true
                                        change        = 'ROW_SWITCH'
                                        change_value  = name ).
    result-action            = VALUE #( text        = 'Show'
                                        icon        = 'sap-icon://detail-view'
                                        press       = 'ROW_ACTION'
                                        press_value = name ).
    " an empty STATE is drawn as None
    result-status            = VALUE #( text  = SWITCH #( state
                                                          WHEN `Success` THEN `On track`
                                                          WHEN `Warning` THEN `Delayed`
                                                          ELSE `Blocked` )
                                        state = state
                                        icon  = SWITCH #( state
                                                          WHEN `Error` THEN `sap-icon://alert` ) ).
    result-amount            = VALUE #( number = percent
                                        unit   = `%`
                                        state  = state ).
    result-object            = VALUE #( title       = name
                                        text        = |Object { name }|
                                        press       = 'ROW_LINK'
                                        press_value = name ).
    result-details           = VALUE #( text        = 'Details'
                                        press       = 'ROW_LINK'
                                        press_value = name ).
    " the button of the app's own type: only the rows not on track show it
    result-approve           = VALUE #( text        = `Approve`
                                        icon        = `sap-icon://accept`
                                        visible     = boolc( state <> `Success` )
                                        press       = `ROW_APPROVE`
                                        press_value = name ).
    " two buttons in one cell: Remove only for a row that is not active
    result-actions           = VALUE #( copy   = VALUE #( text        = `Copy`
                                                          icon        = `sap-icon://copy`
                                                          press       = `ROW_COPY`
                                                          press_value = name )
                                        remove = VALUE #( text        = `Remove`
                                                          icon        = `sap-icon://delete`
                                                          type        = `Reject`
                                                          enabled     = boolc( active = abap_false )
                                                          press       = `ROW_REMOVE`
                                                          press_value = name ) ).
    " the structure of the app, drawn as an icon: SRC, SIZE and COLOR
    result-light             = VALUE #( src   = `sap-icon://circle-task-2`
                                        size  = `1.25rem`
                                        color = SWITCH #( state
                                                          WHEN `Success` THEN `Positive`
                                                          WHEN `Warning` THEN `Critical`
                                                          ELSE `Negative` ) ).
    " the colour key of the row - empty: no colour
    result-color             = SWITCH #( state
                                         WHEN `Warning` THEN `warn`
                                         WHEN `Error`   THEN `bad` ).

  ENDMETHOD.

  METHOD init_layout.

    IF mo_layout IS BOUND.
      RETURN.
    ENDIF.

    mo_layout = /z2ui5/cl_utk_layo_manager=>factory( control  = /z2ui5/cl_utk_layo_manager=>m_table
                                                    data     = REF #( mt_table )
                                                    handle01 = /z2ui5/cl_utk_util_context=>rtti_get_classname_by_ref( me )
                                                    handle02 = `T_01`
                                                    handle03 = ''
                                                    handle04 = ''
                                                    " the buttons at the end of their cell, and the
                                                    " status indicator below the row on a narrow screen,
                                                    " the names a column the user can neither hide nor
                                                    " move - in every layout, a saved one as well
                                                    t_column = VALUE #( ( fname = `NAMES`
                                                                          fixed = abap_true )
                                                                        ( fname  = `ACTIONS`
                                                                          text   = `Actions`
                                                                          halign = `End` )
                                                                        ( fname            = `STATUSINDICATOR`
                                                                          min_screen_width = `Desktop` ) ) ).

    " the layout popup with the buttons that move a column, drag and drop,
    " and the button Reset
    mo_layout->ms_popup-move  = abap_true.
    mo_layout->ms_popup-reset = abap_true.
    " in the logon language - German or English
    mo_layout->ms_popup-texts = /z2ui5/cl_utk_layo_pop=>texts_by_language( sy-langu ).

    " a subcolumn is what the user chooses in the layout popup. The sample
    " gives the column Icon one where the layout has none - the name - so
    " that i_sub_col_controls has something to show
    LOOP AT mo_layout->ms_layout-t_layout ASSIGNING FIELD-SYMBOL(<position>)
         WHERE fname = `ICON` AND subcolumn IS INITIAL.
      <position>-subcolumn = `NAMES`.
    ENDLOOP.
    mo_layout->ms_layout-t_layout = /z2ui5/cl_utk_layo_manager=>set_sub_columns( mo_layout->ms_layout-t_layout ).

  ENDMETHOD.

  METHOD on_after_navigation.

    " back from the layout popup: take over the layout chosen there; on
    " any other navigation (e.g. a restored draft) take_over( ) does
    " nothing - the view is displayed either way
    /z2ui5/cl_utk_layo_pop=>take_over( client = client layout = mo_layout ).
    render_main( ).

  ENDMETHOD.

ENDCLASS.
