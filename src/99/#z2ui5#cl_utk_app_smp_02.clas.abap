CLASS /z2ui5/cl_utk_app_smp_02 DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA ms_usr01 TYPE /z2ui5/cl_utk_util_context=>ty_usr01.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS on_init.
    METHODS on_event.
    METHODS render_main.
    METHODS call_search.

  PRIVATE SECTION.
    METHODS on_after_search.

ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_02 IMPLEMENTATION.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN 'BACK'.
        client->nav_app_leave( ).

      WHEN `CALL_POPUP_SEARCH`.
        call_search( ).

      WHEN OTHERS.

    ENDCASE.

  ENDMETHOD.

  METHOD on_init.

    render_main( ).

  ENDMETHOD.

  METHOD render_main.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp1 TYPE string_table.
    view = /z2ui5/cl_ui5_view_builder=>factory(
                     )->ele( n = `View` ns = `mvc`
                     )->a( n = `xmlns` v = `sap.m`
                     )->a( n = `xmlns:mvc` v = `sap.ui.core.mvc`
                     )->a( n = `xmlns:form` v = `sap.ui.layout.form`
                     )->a( n = `displayBlock` v = `true`
                     )->a( n = `height` v = `100%` ).

    page = view->ele( `Shell`
                     )->ele( `Page`
                     )->a( n = `title` v = `Search-Help`
                     )->a( n = `navButtonPress` v = client->_event( 'BACK' )
                     )->a( n = `showNavButton` b = client->check_app_prev_stack( )
                     )->a( n = `class` v = `sapUiContentPadding` ).


    CLEAR temp1.
    INSERT `SPLD` INTO TABLE temp1.
    INSERT `USR01` INTO TABLE temp1.
    page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title` v = `Search-Help`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form`
        )->tag( `Text`
        )->a( n = `text` v = `Table USR01 field SPLD has a Search-Help.`
        )->tag( `Label`
        )->a( n = `text` v = `SPLD`
        )->tag( `Input`
        )->a( n = `value` v = client->_bind( ms_usr01-spld )
        )->a( n = `showValueHelp` b = abap_true
        )->a( n = `valueHelpRequest` v = client->_event( val   = 'CALL_POPUP_SEARCH'
                                                                     t_arg = temp1 ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.
    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      on_init( ).

    ELSEIF client->check_on_nav_back( ) IS NOT INITIAL.
      " back from the search help: read its result, then show the view again
      on_after_search( ).
      render_main( ).

    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " a restored draft - the view is shown again
      render_main( ).

    ELSE.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD call_search.

    DATA lt_arg       TYPE string_table.
    DATA search_field TYPE string.
    DATA search_table TYPE string.
    DATA temp5 LIKE REF TO ms_usr01.
    DATA temp7 TYPE string.

    " field and table come with the event - without them there is nothing
    " to open the search help for
    lt_arg = client->get( )-t_event_arg.
    READ TABLE lt_arg INDEX 1 INTO search_field.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    READ TABLE lt_arg INDEX 2 INTO search_table.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    " the DDIC search helps exist on Standard ABAP only - the text instead of
    " a popup that cannot read one
    IF /z2ui5/cl_utk_util_context=>check_abap_cloud( ) = abap_true.
      client->message_box_display( `The search help popup is not available on ABAP Cloud: DDIC search helps are not released there.` ).
      RETURN.
    ENDIF.

    GET REFERENCE OF ms_usr01 INTO temp5.

    temp7 = ms_usr01-spld.
    client->nav_app_call( /z2ui5/cl_utk_pop_shlp=>factory( i_table = search_table
                                                          i_fname = search_field
                                                          i_value = temp7
                                                          i_data  = temp5 ) ).

  ENDMETHOD.

  METHOD on_after_search.

    " the popup hands its result over through check_confirmed( ), value( ) and value_string( )
    DATA temp6 TYPE REF TO /z2ui5/cl_utk_pop_shlp.
    DATA popup LIKE temp6.
    temp6 ?= client->get_app_prev( ).

    popup = temp6.
    IF popup->check_confirmed( ) = abap_true.
      ms_usr01-spld = popup->value_string( ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
