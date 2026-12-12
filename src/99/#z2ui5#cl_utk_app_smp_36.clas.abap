"! Sample: z2ui5_cl_utk_pop_show_tr - Transport Request. Open Popup offers
"! the user's modifiable requests; the page keeps the one chosen. Record
"! then puts table rows on it with add_data_to_transport( ) - here the
"! layouts the samples saved for the user (rows of the layout table, read
"! with select_layouts_by_range( )). It asks before it writes, and says
"! so where nothing can be recorded: no request chosen, a local change, or
"! ABAP Cloud, where table keys are not recorded this way.
CLASS /z2ui5/cl_utk_app_smp_36 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    "! the request chosen, as the page shows it
    DATA mv_request TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    "! the request chosen in the popup
    DATA ms_transport TYPE /z2ui5/cl_utk_util_context=>ty_s_transport.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

    "! the layouts the samples saved - the rows to record
    METHODS sample_rows
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_manager=>ty_t_head.

    "! asks whether to record - nothing is written here
    METHODS record_ask.
    "! records the rows, after the user said yes
    METHODS record.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_36 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mv_request = `none chosen yet`.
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

    CASE client->get( )-event.
      WHEN `POPUP`.
        " the user's modifiable transport requests - empty on a system without any
        client->nav_app_call( /z2ui5/cl_utk_pop_show_tr=>factory( ) ).
      WHEN `RECORD`.
        record_ask( ).
    ENDCASE.

  ENDMETHOD.


  METHOD on_navigation.

    DATA(lo_prev) = client->get_app_prev( ).

    " back from the transport popup - or from the question of record_ask( )
    TRY.
        DATA(lo_transport) = CAST /z2ui5/cl_utk_pop_show_tr( lo_prev ).
        IF lo_transport->check_confirmed( ) = abap_false.
          client->message_toast_display( `Cancelled` ).
          RETURN.
        ENDIF.
        ms_transport = lo_transport->ms_transport.
        mv_request   = COND #( WHEN ms_transport-locl = abap_true
                               THEN `No Transport - a local change`
                               ELSE |{ ms_transport-transport } { ms_transport-short_description }| ).
        RETURN.
      CATCH cx_sy_move_cast_error ##NO_HANDLER.
    ENDTRY.

    TRY.
        IF CAST /z2ui5/cl_utk_pop_confirm( lo_prev )->check_confirmed( ) = abap_true.
          record( ).
        ENDIF.
      CATCH cx_sy_move_cast_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.


  METHOD sample_rows.

    DATA lt_handle TYPE /z2ui5/cl_utk_layo_manager=>ty_r_handle.
    DATA lv_class  TYPE string.

    " the samples save their layouts under the name of their class
    " (HANDLE01) - all of them start as this one does, up to its number
    lv_class = /z2ui5/cl_utk_util_context=>rtti_get_classname_by_ref( me ).
    lt_handle = VALUE #( ( sign   = `I`
                           option = `CP`
                           low    = substring( val = lv_class
                                               len = strlen( lv_class ) - 2 ) && `*` ) ).
    result = /z2ui5/cl_utk_layo_manager=>select_layouts_by_range( handle01 = lt_handle ).

  ENDMETHOD.


  METHOD record_ask.

    " every reason not to write, before the question
    IF /z2ui5/cl_utk_util_context=>check_abap_cloud( ) = abap_true.
      client->message_box_display( `Table keys are not recorded this way on ABAP Cloud - add_data_to_transport( ) writes nothing there.` ).
      RETURN.
    ENDIF.
    IF ms_transport-transport IS INITIAL OR ms_transport-locl = abap_true.
      client->message_box_display( `Choose a transport request first - without one nothing is recorded.` ).
      RETURN.
    ENDIF.
    DATA(lv_rows) = lines( sample_rows( ) ).
    IF lv_rows = 0.
      client->message_box_display( `The samples have saved no layout for you yet - save one in the layout popup of sample 41, then record it here.` ).
      RETURN.
    ENDIF.

    client->nav_app_call( /z2ui5/cl_utk_pop_confirm=>factory(
        i_question_text       = |Record the keys of { lv_rows } layout(s) of the samples on { ms_transport-transport }?|
        i_title               = `Record on the Transport Request`
        i_button_text_confirm = `Record` ) ).

  ENDMETHOD.


  METHOD record.

    DATA(lt_row) = sample_rows( ).
    " the table by the type of its row - no literal, a renamed installation
    " has another name for it
    DATA(lv_table) = cl_abap_typedescr=>describe_by_data( VALUE /z2ui5/cl_utk_layo_manager=>ty_s_head( ) )->get_relative_name( ).

    TRY.
        " iv_commit = abap_true (the default): the entries are committed at
        " once - an app that writes the rows itself passes abap_false and
        " commits both together
        /z2ui5/cl_utk_pop_show_tr=>add_data_to_transport( ir_data      = REF #( lt_row )
                                                         iv_tabname   = lv_table
                                                         is_transport = ms_transport ).
        client->message_toast_display( |{ lines( lt_row ) } row(s) of { lv_table } recorded on { ms_transport-transport }| ).
      CATCH cx_root INTO DATA(lx_error).
        " the request refuses the entries - released meanwhile, another client
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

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
            )->a( n = `title`          v = `abap2UI5 - Popup Transport Request`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin`
        )->tag( `Title`
            )->a( n = `text` v = `Choose a request`
        )->tag( `Button`
            )->a( n = `text`  v = `Open Popup...`
            )->a( n = `press` v = client->_event( `POPUP` )
        )->tag( `ObjectStatus`
            )->a( n = `title` v = `Transport request`
            )->a( n = `text`  v = client->_bind( mv_request )
        )->tag( `Title`
            )->a( n = `text`  v = `Record rows on it - add_data_to_transport( )`
            )->a( n = `class` v = `sapUiMediumMarginTop`
        )->tag( `Text`
            )->a( n = `text` v = `The layouts the samples saved for you, as keys of the layout table. The sample asks before it writes.`
        )->tag( `Button`
            )->a( n = `text`  v = `Record the Layouts of the Samples...`
            )->a( n = `press` v = client->_event( `RECORD` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
