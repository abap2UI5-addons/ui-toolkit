"! Sample: the authorization hook of the layouts, z2ui5_if_utk_layo_auth.
"! The page shows what the active hook - z2ui5_cl_utk_layo_auth=>check( ),
"! what the layout popup asks before every write - decides for the current
"! user, and the layouts z2ui5_cl_utk_layo_manager=>select_layouts_by_range( )
"! reads with all_users: another user's personal layout only when the hook
"! allows READ_OTHERS. The switch puts a hook of this sample in place with
"! set_instance( ) for the roundtrips of this page - a local class, see
"! there; a system installs its hook as a global class that implements the
"! interface, which the layouts find by themselves.
CLASS /z2ui5/cl_utk_app_smp_49 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_decision,
        action  TYPE string,
        layout  TYPE string,
        allowed TYPE string,
        state   TYPE string,
      END OF ty_s_decision.
    TYPES ty_t_decision TYPE STANDARD TABLE OF ty_s_decision WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_layout,
        layout   TYPE string,
        control  TYPE string,
        handle01 TYPE string,
        handle02 TYPE string,
        uname    TYPE string,
        deletable TYPE string,
      END OF ty_s_layout.
    TYPES ty_t_layout TYPE STANDARD TABLE OF ty_s_layout WITH DEFAULT KEY.

    "! the hook of this sample decides instead of the system's
    DATA mv_sample_hook TYPE abap_bool.
    DATA mv_hook_class  TYPE string.
    DATA mv_info        TYPE string.
    DATA mt_decision    TYPE ty_t_decision.
    DATA mt_layout      TYPE ty_t_layout.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.

    "! the decisions and the layouts as the active hook gives them
    METHODS data_read.

    METHODS decision_add
      IMPORTING
        action TYPE string
        layout TYPE string
        uname  TYPE clike.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_49 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      data_read( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      CASE client->get_event( ).
        WHEN `REFRESH`.
          " mv_sample_hook came with the event - the bound tables follow
          data_read( ).
      ENDCASE.
    ENDIF.

  ENDMETHOD.

  METHOD data_read.

    DATA ls_layout TYPE ty_s_layout.
    DATA lv_others TYPE i.
      DATA temp1 TYPE REF TO lcl_hook.
        DATA temp2 TYPE /z2ui5/cl_utk_layo_manager=>ty_t_head.
        DATA ls_head LIKE LINE OF temp2.
          DATA temp3 TYPE /z2ui5/cl_utk_app_smp_49=>ty_s_layout-deletable.
        DATA lx_error TYPE REF TO cx_root.

    " set_instance( ) replaces the lookup for this session - the sample
    " restores it below, so that the layouts of the other apps keep the
    " hook of the system
    IF mv_sample_hook = abap_true.
      CREATE OBJECT temp1 TYPE lcl_hook.
      /z2ui5/cl_utk_layo_auth=>set_instance( temp1 ).
    ENDIF.

    TRY.
        mv_hook_class = /z2ui5/cl_utk_util_context=>rtti_get_classname_by_ref( /z2ui5/cl_utk_layo_auth=>get_instance( ) ).

        CLEAR mt_decision.
        decision_add( action = /z2ui5/if_utk_layo_auth=>cs_action-save_own
                      layout = `a layout of the user's own`
                      uname  = sy-uname ).
        decision_add( action = /z2ui5/if_utk_layo_auth=>cs_action-save_shared
                      layout = `a shared layout (no user)`
                      uname  = `` ).
        decision_add( action = /z2ui5/if_utk_layo_auth=>cs_action-delete
                      layout = `a layout of the user's own`
                      uname  = sy-uname ).
        decision_add( action = /z2ui5/if_utk_layo_auth=>cs_action-delete
                      layout = `a shared layout (no user)`
                      uname  = `` ).
        decision_add( action = /z2ui5/if_utk_layo_auth=>cs_action-delete
                      layout = `a personal layout of another user`
                      uname  = `SOMEBODY` ).
        decision_add( action = /z2ui5/if_utk_layo_auth=>cs_action-read_others
                      layout = `a personal layout of another user`
                      uname  = `SOMEBODY` ).

        " every layout of the system the user may read - of all apps
        CLEAR mt_layout.
        temp2 = /z2ui5/cl_utk_layo_manager=>select_layouts_by_range( all_users = abap_true ).
        LOOP AT temp2 INTO ls_head.
          CLEAR ls_layout.
          ls_layout-layout   = ls_head-layout.
          ls_layout-control  = ls_head-control.
          ls_layout-handle01 = ls_head-handle01.
          ls_layout-handle02 = ls_head-handle02.
          ls_layout-uname    = ls_head-uname.
          IF ls_head-uname IS NOT INITIAL AND ls_head-uname <> sy-uname.
            lv_others = lv_others + 1.
          ENDIF.
          IF /z2ui5/cl_utk_layo_auth=>check(
action = /z2ui5/if_utk_layo_auth=>cs_action-delete
head = ls_head ) = abap_true.
            temp3 = `yes`.
          ELSE.
            temp3 = `no`.
          ENDIF.
          ls_layout-deletable = temp3.
          INSERT ls_layout INTO TABLE mt_layout.
        ENDLOOP.
        mv_info = |{ lines( mt_layout ) } layout(s) read with all_users, { lv_others } of them personal layouts of other users|.

      CATCH cx_root INTO lx_error.
        " a system the layouts cannot be read on: the text instead of a dump
        mv_info = lx_error->get_text( ).
    ENDTRY.

    IF mv_sample_hook = abap_true.
      /z2ui5/cl_utk_layo_auth=>set_instance( ).
    ENDIF.

  ENDMETHOD.

  METHOD decision_add.

    DATA ls_head     TYPE /z2ui5/cl_utk_layo_manager=>ty_s_head.
    DATA ls_decision TYPE ty_s_decision.

    " a made-up head: its handles say which app and table, its uname who owns it
    ls_head-layout   = `SAMPLE`.
    ls_head-control  = /z2ui5/cl_utk_layo_manager=>m_table.
    ls_head-handle01 = `UTK_SMP_49`.
    ls_head-uname    = uname.

    ls_decision-action = action.
    ls_decision-layout = layout.
    IF /z2ui5/cl_utk_layo_auth=>check( action = action
                                      head   = ls_head ) = abap_true.
      ls_decision-allowed = `allowed`.
      ls_decision-state   = `Success`.
    ELSE.
      ls_decision-allowed = `refused`.
      ls_decision-state   = `Error`.
    ENDIF.
    INSERT ls_decision INTO TABLE mt_decision.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA decisions TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA layouts TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Layout Authorization Hook`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `class`          v = `sapUiContentPadding` ).

    page->ele( `HBox`
        )->a( n = `alignItems` v = `Center`
        )->tag( `Switch`
            )->a( n = `state`  v = client->_bind( mv_sample_hook )
            )->a( n = `change` v = client->_event( `REFRESH` )
        )->tag( `Label`
            )->a( n = `text`  v = `Hook of this sample: shared layouts are for key users, others' layouts may be read`
            )->a( n = `class` v = `sapUiSmallMarginBegin` ).

    page->tag( `ObjectStatus`
        )->a( n = `title` v = `Deciding class`
        )->a( n = `text`  v = client->_bind( mv_hook_class ) ).

    decisions = page->ele( `Table`
        )->a( n = `headerText` v = `z2ui5_cl_utk_layo_auth=>check( ) for the current user`
        )->a( n = `items`      v = client->_bind( mt_decision ) ).
    decisions->ele( `columns`
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Action`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `On`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Decision` ).
    decisions->ele( `items`
        )->ele( `ColumnListItem`
            )->tag( `Text`
                )->a( n = `text` v = `{ACTION}`
            )->tag( `Text`
                )->a( n = `text` v = `{LAYOUT}`
            )->tag( `ObjectStatus`
                )->a( n = `text`  v = `{ALLOWED}`
                )->a( n = `state` v = `{STATE}` ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = client->_bind( mv_info )
        )->a( n = `showIcon` v = `true`
        )->a( n = `class`    v = `sapUiSmallMarginTopBottom` ).

    layouts = page->ele( `Table`
        )->a( n = `headerText` v = `select_layouts_by_range( all_users = abap_true )`
        )->a( n = `growing`    v = `true`
        )->a( n = `items`      v = client->_bind( mt_layout ) ).
    columns = layouts->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Layout` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Control` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `App (HANDLE01)` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Table (HANDLE02)` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `User - empty: shared` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `May delete` ).
    layouts->ele( `items`
        )->ele( `ColumnListItem`
            )->tag( `Text`
                )->a( n = `text` v = `{LAYOUT}`
            )->tag( `Text`
                )->a( n = `text` v = `{CONTROL}`
            )->tag( `Text`
                )->a( n = `text` v = `{HANDLE01}`
            )->tag( `Text`
                )->a( n = `text` v = `{HANDLE02}`
            )->tag( `Text`
                )->a( n = `text` v = `{UNAME}`
            )->tag( `Text`
                )->a( n = `text` v = `{DELETABLE}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
