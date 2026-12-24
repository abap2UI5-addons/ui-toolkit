"! A customer directory for the current user.
CLASS /z2ui5/cl_utk_app_smp_62 DEFINITION PUBLIC CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.
    DATA customer_id TYPE string.
    DATA customer_name TYPE string.
    DATA customers TYPE STANDARD TABLE OF /z2ui5/cl_utk_crud_db=>ty_s_row WITH EMPTY KEY.
  PROTECTED SECTION.
    DATA mo_store TYPE REF TO /z2ui5/cl_utk_crud_db.
    DATA ms_selected TYPE /z2ui5/cl_utk_crud_db=>ty_s_row.
ENDCLASS.

CLASS /z2ui5/cl_utk_app_smp_62 IMPLEMENTATION.
  METHOD /z2ui5/if_app~main.
    DATA lt_arg TYPE string_table.
    IF mo_store IS NOT BOUND.
      mo_store = NEW #( `UTK_SAMPLE_62` ).
    ENDIF.
    TRY.
        CASE client->get_event( ).
          WHEN `ADD`.
            mo_store->add( id = customer_id content = customer_name ).
            COMMIT WORK AND WAIT.
            CLEAR: customer_id, customer_name, ms_selected.
          WHEN `LOAD`.
            lt_arg = client->get( )-t_event_arg.
            ms_selected = mo_store->get( lt_arg[ 1 ] ).
            customer_id = ms_selected-id.
            customer_name = ms_selected-content.
          WHEN `SAVE` OR `DELETE`.
            IF ms_selected-id IS INITIAL OR ms_selected-id <> customer_id.
              client->message_toast_display( `Select a customer first` ).
            ELSE.
              IF client->get_event( ) = `SAVE`.
                ms_selected-content = customer_name.
                mo_store->change( ms_selected ).
              ELSE.
                mo_store->remove( ms_selected ).
              ENDIF.
              COMMIT WORK AND WAIT.
              CLEAR: customer_id, customer_name, ms_selected.
            ENDIF.
        ENDCASE.
      CATCH cx_root INTO DATA(lx_error).
        client->message_toast_display( lx_error->get_text( ) ).
    ENDTRY.
    customers = mo_store->list( ).
    DATA(lo_view) = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
        )->a( n = `xmlns` v = `sap.m`
        )->a( n = `xmlns:mvc` v = `sap.ui.core.mvc`
        )->a( n = `height` v = `100%` ).
    DATA(lo_page) = lo_view->ele( `Page`
        )->a( n = `title` v = `Customer directory`
        )->a( n = `showNavButton` b = client->check_app_prev_stack( )
        )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
        )->a( n = `class` v = `sapUiContentPadding` ).
    lo_page->tag( `Text` )->a( n = `text` v = `Personal sample records. Select a customer to edit or delete it.` ).
    lo_page->tag( `Input` )->a( n = `placeholder` v = `Customer ID` )->a( n = `value` v = client->_bind( customer_id ) ).
    lo_page->tag( `Input` )->a( n = `placeholder` v = `Name` )->a( n = `value` v = client->_bind( customer_name ) ).
    lo_page->tag( `Button` )->a( n = `text` v = `Create` )->a( n = `press` v = client->_event( `ADD` ) ).
    lo_page->tag( `Button` )->a( n = `text` v = `Save` )->a( n = `press` v = client->_event( `SAVE` ) ).
    lo_page->tag( `Button` )->a( n = `text` v = `Delete` )->a( n = `press` v = client->_event( `DELETE` ) ).
    lo_page->ele( `List` )->a( n = `items` v = client->_bind( customers )
        )->tag( `StandardListItem` )->a( n = `title` v = `{CONTENT}`
        )->a( n = `description` v = `{ID}` )->a( n = `type` v = `Navigation`
        )->a( n = `press` v = client->_event( val = `LOAD` arg = `${ID}` ) ).
    client->view_display( lo_view->stringify( ) ).
  ENDMETHOD.
ENDCLASS.
