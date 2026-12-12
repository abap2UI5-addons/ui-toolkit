"! Sample: z2ui5_cl_utk_pop_attach with a store of the app - the hook
"! z2ui5_if_utk_pop_store. The popup lists, uploads, downloads and deletes
"! through the class named in i_store_class; this sample is that class
"! itself and keeps the files of the current user in the key/value store
"! (z2ui5_cl_utk_util_db), a row per file - so it runs on ABAP Cloud and
"! Standard ABAP alike, where the default store (GOS, sample 26) is
"! Standard ABAP only. The store refuses a file name the object has
"! already: the popup shows the text of the exception.
CLASS /z2ui5/cl_utk_app_smp_19 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.
    INTERFACES /z2ui5/if_utk_pop_store.

    DATA mv_object_key TYPE string.
    DATA mv_file_type  TYPE string.
    DATA mv_read_only  TYPE abap_bool.

  PROTECTED SECTION.
    TYPES:
      "! a file as its row of the key/value store keeps it
      BEGIN OF ty_s_file,
        file_name  TYPE string,
        content    TYPE xstring,
        created_by TYPE string,
        created_on TYPE d,
      END OF ty_s_file.

    "! the handle of the rows of this sample; HANDLE2 the object, HANDLE3 the file
    CONSTANTS cv_handle      TYPE string VALUE `UTK_SMP_19`.
    CONSTANTS cv_object_type TYPE string VALUE `UTK_SAMPLE`.

    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

    "! the object as HANDLE2 - 32 characters whatever the key is
    CLASS-METHODS object_handle
      IMPORTING
        object_type   TYPE string
        object_key    TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_19 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mv_object_key = `4711`.
      mv_file_type  = `txt,csv,pdf,png,jpg`.
      view_display( ).
    ELSEIF client->check_on_nav_back( ) IS NOT INITIAL.
      " the way back from the popup - before check_on_navigated( ), which is
      " true then too
      view_display( ).
      on_navigation( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " the first start is the arm above; this is a restore, where
      " get_app_prev( ) is no popup
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get_event( ).
      WHEN `POPUP`.
        " i_store_class: this class - its name read from the object, never a literal
        client->nav_app_call( /z2ui5/cl_utk_pop_attach=>factory(
            i_object_type = cv_object_type
            i_object_key  = mv_object_key
            i_title       = |Attachments of { mv_object_key }|
            i_read_only   = mv_read_only
            i_file_type   = mv_file_type
            i_max_size    = 1048576
            i_store_class = /z2ui5/cl_utk_util_context=>rtti_get_classname_by_ref( me ) ) ).
    ENDCASE.

  ENDMETHOD.

  METHOD on_navigation.

    DATA popup TYPE REF TO /z2ui5/cl_utk_pop_attach.
      DATA lv_files TYPE i.

    TRY.
        popup ?= client->get_app_prev( ).
      CATCH cx_sy_move_cast_error.
        RETURN.
    ENDTRY.
    IF popup IS BOUND.
      " the app reads its store like the popup does
      lv_files = lines( /z2ui5/if_utk_pop_store~list( object_type = cv_object_type
                                                           object_key  = mv_object_key ) ).
      client->message_toast_display( |{ lv_files } file(s) kept for { mv_object_key }| ).
    ENDIF.

  ENDMETHOD.

  METHOD object_handle.

    DATA lv_key TYPE string.

    lv_key = |{ strlen( object_type ) }:{ object_type }{ object_key }|.
    result = to_upper( /z2ui5/cl_utk_util_context=>hash_string( lv_key ) ).
    IF strlen( result ) > 32.
      result = substring( val = result
                          len = 32 ).
    ENDIF.

  ENDMETHOD.

  METHOD /z2ui5/if_utk_pop_store~list.

    DATA ls_file TYPE ty_s_file.
    DATA ls_gos  TYPE /z2ui5/cl_utk_util_context=>ty_s_gos.
    DATA lv_dot  TYPE i.

    DATA temp1 TYPE /z2ui5/cl_utk_util_db=>ty_t_db.
    DATA ls_db LIKE LINE OF temp1.
    temp1 = /z2ui5/cl_utk_util_db=>load_multi_by_handle( uname = sy-uname handle = cv_handle handle2 = object_handle( object_type = object_type object_key = object_key ) ).
    LOOP AT temp1
         INTO ls_db.
      " a row that cannot be read is no file
      TRY.
          CLEAR ls_file.
          /z2ui5/cl_utk_util_context=>xml_parse( EXPORTING xml = ls_db-data
                                                IMPORTING any = ls_file ).
        CATCH cx_root.
          CONTINUE.
      ENDTRY.
      CLEAR ls_gos.
      ls_gos-doc_id     = ls_db-handle3.
      ls_gos-file_name  = ls_file-file_name.
      lv_dot = find( val = ls_file-file_name
                     sub = `.`
                     occ = -1 ).
      IF lv_dot >= 0.
        ls_gos-file_ext = to_upper( substring( val = ls_file-file_name
                                               off = lv_dot + 1 ) ).
      ENDIF.
      ls_gos-size       = xstrlen( ls_file-content ).
      ls_gos-created_by = ls_file-created_by.
      ls_gos-created_on = ls_file-created_on.
      INSERT ls_gos INTO TABLE result.
    ENDLOOP.
    SORT result BY file_name ASCENDING doc_id ASCENDING.

  ENDMETHOD.

  METHOD /z2ui5/if_utk_pop_store~read.

    DATA ls_file TYPE ty_s_file.

    " the store raises when the row is gone - the popup shows the text
    /z2ui5/cl_utk_util_db=>load_by_handle( EXPORTING uname   = sy-uname
                                                    handle  = cv_handle
                                                    handle2 = object_handle( object_type = object_type
                                                                             object_key  = object_key )
                                                    handle3 = doc_id
                                          IMPORTING result  = ls_file ).
    result = ls_file-content.

  ENDMETHOD.

  METHOD /z2ui5/if_utk_pop_store~add.

    DATA ls_file TYPE ty_s_file.

    " a check of the store: what it refuses, it raises - nothing is stored
    DATA temp2 TYPE /z2ui5/cl_utk_util_context=>ty_t_gos.
    DATA ls_gos LIKE LINE OF temp2.
    temp2 = /z2ui5/if_utk_pop_store~list( object_type = object_type object_key = object_key ).
    LOOP AT temp2 INTO ls_gos.
      IF to_upper( ls_gos-file_name ) = to_upper( file_name ).
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val = |{ file_name } is attached already - delete it first|.
      ENDIF.
    ENDLOOP.

    ls_file-file_name  = file_name.
    ls_file-content    = content.
    ls_file-created_by = sy-uname.
    ls_file-created_on = /z2ui5/cl_utk_util_context=>time_get_user_now( )-date.
    " a row per file, its id a new one: two uploads at the same time are two rows
    /z2ui5/cl_utk_util_db=>save( uname   = sy-uname
                                handle  = cv_handle
                                handle2 = object_handle( object_type = object_type
                                                         object_key  = object_key )
                                handle3 = /z2ui5/cl_utk_util_context=>uuid_get_c32( )
                                data    = ls_file ).

  ENDMETHOD.

  METHOD /z2ui5/if_utk_pop_store~delete.

    /z2ui5/cl_utk_util_db=>delete_by_handle( uname   = sy-uname
                                            handle  = cv_handle
                                            handle2 = object_handle( object_type = object_type
                                                                     object_key  = object_key )
                                            handle3 = doc_id ).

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
            )->a( n = `title`          v = `abap2UI5 - Attachments in a Store of the App`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin`
        )->tag( `Label`
            )->a( n = `text` v = `Object key - every key has its own files`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( mv_object_key )
            )->a( n = `width` v = `20rem`
        )->tag( `Label`
            )->a( n = `text` v = `File types the upload offers (i_file_type)`
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( mv_file_type )
            )->a( n = `width` v = `20rem`
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Read only (i_read_only)`
            )->a( n = `selected` v = client->_bind( mv_read_only )
        )->tag( `Button`
            )->a( n = `text`  v = `Open Popup...`
            )->a( n = `press` v = client->_event( `POPUP` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
