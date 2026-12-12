"! The attachments of a business object: list, upload, download and delete -
"! what the Services for Object menu does in SAP GUI.
"!   client->nav_app_call( z2ui5_cl_utk_pop_attach=>factory(
"!       i_object_type = `BUS2012`
"!       i_object_key  = lv_ebeln ) ).
"! The files are kept by a store (z2ui5_if_utk_pop_store): by default the GOS
"! attachments of the object, z2ui5_cl_utk_pop_att_gos - Standard ABAP only,
"! and without an authorization check. i_store_class names a class of your
"! own, see the interface.
CLASS /z2ui5/cl_utk_pop_attach DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.
    " abap2ui5lint-disable unbound-public-attribute -- a popup's attributes are its interface to the app that called it, which reads them once the popup returns
    INTERFACES /z2ui5/if_app.
    " check_confirmed( ) - a file was uploaded or deleted; value( ) - REF TO
    " z2ui5_cl_utk_util_context=>ty_t_gos, the attachments as last read
    " (mt_file); value_string( ) - empty
    "! abap_true when a file was uploaded or deleted
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.
    "! a reference to the attachments as last read, ty_t_gos
    METHODS value
      RETURNING
        VALUE(result) TYPE REF TO data.
    "! empty - the popup has no single value
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.
    " embedded mode: with mo_parent_view set by the host, the list renders
    " into the host's page - no popup, no Close, no nav_app_leave( )
    "! embedded mode: set by the host before main( ) - the node the app appends
    "! its content to; unbound, the app is a popup
    DATA mo_parent_view  TYPE REF TO /z2ui5/cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- the host sets it before every main( )
    "! set by the app: the host must display its view again - the host
    "! clears it after reading it
    DATA mv_view_display TYPE abap_bool.

    CONSTANTS:
      "! the events of the popup - prefixed, because embedded they share the
      "! roundtrip with the events of the host
      BEGIN OF cs_event,
        upload     TYPE string VALUE `ATT_UPLOAD`,
        download   TYPE string VALUE `ATT_DOWNLOAD`,
        delete     TYPE string VALUE `ATT_DELETE`,
        delete_yes TYPE string VALUE `ATT_DELETE_YES`,
        delete_no  TYPE string VALUE `ATT_DELETE_NO`,
        close      TYPE string VALUE `ATT_CLOSE`,
      END OF cs_event.

    TYPES:
      "! a row as the table shows it
      BEGIN OF ty_s_row,
        selkz      TYPE abap_bool,
        file_name  TYPE string,
        size       TYPE string,
        created_by TYPE string,
        created_on TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    "! @parameter i_object_type | the object the files belong to - for the
    "!                           GOS store the business object type
    "! @parameter i_object_key  | its key
    "! @parameter i_read_only   | list and download only
    "! @parameter i_file_type   | the extensions the file dialog offers,
    "!                           comma separated (`pdf,docx`); empty: all
    "! @parameter i_max_size    | the largest file accepted, in bytes;
    "!                           0: no limit
    "! @parameter i_store_class | a class that implements
    "!                           z2ui5_if_utk_pop_store; empty: GOS
    CLASS-METHODS factory
      IMPORTING
        i_object_type   TYPE clike
        i_object_key    TYPE clike
        i_title         TYPE string    DEFAULT `Attachments`
        i_read_only     TYPE abap_bool DEFAULT abap_false
        i_file_type     TYPE string    OPTIONAL
        i_max_size      TYPE i         DEFAULT 0
        i_store_class   TYPE clike     OPTIONAL
      RETURNING
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_pop_attach.

    "! the rows shown - bound to the browser, which sends the selection back
    DATA mt_data   TYPE ty_t_row.
    "! the file the uploader hands over, as a data URI, and its path
    DATA mv_value  TYPE string.
    DATA mv_path   TYPE string.
  PROTECTED SECTION.
    DATA client       TYPE REF TO /z2ui5/if_client.
    DATA title        TYPE string.
    DATA object_type  TYPE string.
    DATA object_key   TYPE string.
    DATA read_only    TYPE abap_bool.
    DATA file_type    TYPE string.
    DATA max_size     TYPE i.
    DATA store_class  TYPE string.
    "! a message above the list, and its sap.ui.core.MessageType
    DATA mv_info      TYPE string.
    DATA mv_info_type TYPE string.
    "! the attachments the store returned - the server's own copy of mt_data:
    "! mt_data is bound to the browser, which can rewrite any of its cells,
    "! so download and delete take only the position of the selected row
    "! from it
    DATA mt_file      TYPE /z2ui5/cl_utk_util_context=>ty_t_gos.
    "! the store cannot be used here (ABAP Cloud, no such class): the list
    "! stays empty and nothing can be uploaded
    DATA mv_check_disabled TYPE abap_bool.
    "! the row DELETE was pressed for - removed on DELETE_YES only
    DATA mv_delete_index   TYPE i.
    DATA mv_check_changed  TYPE abap_bool.
    "! embedded mode: on_init( ) ran - check_on_init( ) is the host's
    DATA embed_initialized TYPE abap_bool.

    METHODS on_init.
    "! main( ) in embedded mode - see mo_parent_view
    METHODS main_embedded.
    "! abap_true when the event was one of this popup
    METHODS on_event
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS on_upload.
    METHODS on_download.
    METHODS on_delete.
    METHODS display.
    METHODS render_content
      IMPORTING
        io_parent TYPE REF TO /z2ui5/cl_ui5_view_builder.

    "! mt_file and mt_data from the store
    METHODS read_files.
    "! the position in mt_file of the row selected in the browser, 0 when
    "! none is selected
    METHODS get_selected_index
      RETURNING
        VALUE(result) TYPE i.
    METHODS get_store
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/if_utk_pop_store.
    METHODS set_info
      IMPORTING
        iv_text TYPE string
        iv_type TYPE string DEFAULT `Error`.

    CLASS-METHODS get_size_text
      IMPORTING
        iv_size       TYPE i
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
    "! a unit test puts its store here - no class of the test can be created
    "! by name
    CLASS-DATA gi_store_test TYPE REF TO /z2ui5/if_utk_pop_store.

ENDCLASS.


CLASS /z2ui5/cl_utk_pop_attach IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT r_result.
    r_result->title       = i_title.
    r_result->object_type = i_object_type.
    r_result->object_key  = i_object_key.
    r_result->read_only   = i_read_only.
    r_result->file_type   = i_file_type.
    r_result->max_size    = i_max_size.
    r_result->store_class = to_upper( i_store_class ).

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF mo_parent_view IS BOUND.
      main_embedded( ).
      RETURN.
    ENDIF.

    IF client->check_on_init( ) IS NOT INITIAL.
      on_init( ).
      display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " a restored draft (browser Forward, a reload): the popup went with
      " the page - show it again
      display( ).
      RETURN.
    ENDIF.

    IF client->get( )-event = cs_event-close.
      client->popup_destroy( ).
      client->nav_app_leave( ).
      RETURN.
    ENDIF.

    IF on_event( ) = abap_true.
      display( ).
    ENDIF.

  ENDMETHOD.

  METHOD main_embedded.

    IF embed_initialized = abap_false.
      embed_initialized = abap_true.
      on_init( ).
      mv_view_display = abap_true.
    ELSEIF on_event( ) = abap_true.
      " every other event belongs to the host
      mv_view_display = abap_true.
    ENDIF.

    " the host builds its page anew in every roundtrip: the content is
    " appended each time, the host displays it when mv_view_display is set
    display( ).

  ENDMETHOD.

  METHOD on_init.

    read_files( ).

  ENDMETHOD.

  METHOD on_event.

    result = abap_true.
    CASE client->get( )-event.

      WHEN cs_event-upload.
        CLEAR mv_delete_index.
        on_upload( ).

      WHEN cs_event-download.
        CLEAR mv_delete_index.
        on_download( ).

      WHEN cs_event-delete.
        CLEAR: mv_info, mv_delete_index.
        IF read_only = abap_false.
          mv_delete_index = get_selected_index( ).
          IF mv_delete_index = 0.
            set_info( iv_text = `Select an attachment first.`
                      iv_type = `Information` ).
          ENDIF.
        ENDIF.

      WHEN cs_event-delete_yes.
        on_delete( ).

      WHEN cs_event-delete_no.
        CLEAR mv_delete_index.

      WHEN OTHERS.
        result = abap_false.

    ENDCASE.

  ENDMETHOD.

  METHOD on_upload.

    DATA lv_name    TYPE string.
    DATA lv_content TYPE xstring.
    DATA lv_slash   TYPE i.
    DATA li_store   TYPE REF TO /z2ui5/if_utk_pop_store.
    DATA lx_error   TYPE REF TO cx_root.

    CLEAR mv_info.
    IF read_only = abap_true OR mv_check_disabled = abap_true.
      CLEAR: mv_value, mv_path.
      RETURN.
    ENDIF.

    TRY.
        lv_content = /z2ui5/cl_utk_util_context=>conv_get_xstring_by_data_uri( mv_value ).
        " the name without the folder - the browser hands C:\fakepath\name over
        lv_name = replace( val  = mv_path
                           sub  = `\`
                           with = `/`
                           occ  = 0 ).
        lv_slash = find( val = lv_name
                         sub = `/`
                         occ = -1 ).
        IF lv_slash >= 0.
          lv_name = substring( val = lv_name
                               off = lv_slash + 1 ).
        ENDIF.
        CLEAR: mv_value, mv_path.

        IF lv_name IS INITIAL OR lv_content IS INITIAL.
          set_info( `The file is empty.` ).
          RETURN.
        ENDIF.
        IF max_size > 0 AND xstrlen( lv_content ) > max_size.
          set_info( |{ lv_name } is larger than { get_size_text( max_size ) }.| ).
          RETURN.
        ENDIF.

        li_store = get_store( ).
        li_store->add( object_type = object_type
                       object_key  = object_key
                       file_name   = lv_name
                       content     = lv_content ).
        mv_check_changed = abap_true.
        read_files( ).
        IF mv_info IS INITIAL.
          set_info( iv_text = |{ lv_name } was attached.|
                    iv_type = `Success` ).
        ENDIF.

      CATCH cx_root INTO lx_error.
        CLEAR: mv_value, mv_path.
        set_info( lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD on_download.

    DATA lv_index   TYPE i.
    DATA ls_file    LIKE LINE OF mt_file.
    DATA lv_content TYPE xstring.
    DATA lv_name    TYPE string.
    DATA lt_arg     TYPE string_table.
    DATA lv_arg     TYPE string.
    DATA li_store   TYPE REF TO /z2ui5/if_utk_pop_store.
    DATA lx_error   TYPE REF TO cx_root.

    CLEAR mv_info.
    lv_index = get_selected_index( ).
    IF lv_index = 0.
      set_info( iv_text = `Select an attachment first.`
                iv_type = `Information` ).
      RETURN.
    ENDIF.
    READ TABLE mt_file INDEX lv_index INTO ls_file.

    TRY.
        li_store = get_store( ).
        lv_content = li_store->read( object_type = object_type
                                     object_key  = object_key
                                     doc_id      = ls_file-doc_id ).

        lv_name = ls_file-file_name.
        IF lv_name IS INITIAL.
          lv_name = ls_file-description.
        ENDIF.
        " the browser saves the file through the DOWNLOAD_B64_FILE frontend
        " action (a data: URL on a temporary anchor, named after the file)
        lv_arg = `data:application/octet-stream;base64,` &&
                 /z2ui5/cl_utk_util_context=>conv_encode_x_base64( lv_content ).
        INSERT lv_arg INTO TABLE lt_arg.
        INSERT lv_name INTO TABLE lt_arg.
        client->follow_up_action( val   = /z2ui5/if_client=>cs_event-download_b64_file
                                  t_arg = lt_arg ).

      CATCH cx_root INTO lx_error.
        set_info( lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD on_delete.

    DATA ls_file  LIKE LINE OF mt_file.
    DATA lv_index TYPE i.
    DATA li_store TYPE REF TO /z2ui5/if_utk_pop_store.
    DATA lx_error TYPE REF TO cx_root.

    CLEAR mv_info.
    lv_index = mv_delete_index.
    CLEAR mv_delete_index.
    IF read_only = abap_true OR lv_index = 0.
      RETURN.
    ENDIF.
    READ TABLE mt_file INDEX lv_index INTO ls_file.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    TRY.
        li_store = get_store( ).
        li_store->delete( object_type = object_type
                          object_key  = object_key
                          doc_id      = ls_file-doc_id ).
        mv_check_changed = abap_true.
        read_files( ).
        IF mv_info IS INITIAL.
          set_info( iv_text = |{ ls_file-file_name } was deleted.|
                    iv_type = `Success` ).
        ENDIF.

      CATCH cx_root INTO lx_error.
        set_info( lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD read_files.

    DATA ls_file  LIKE LINE OF mt_file.
    DATA ls_row   TYPE ty_s_row.
    DATA li_store TYPE REF TO /z2ui5/if_utk_pop_store.
    DATA lx_error TYPE REF TO cx_root.

    CLEAR: mt_file, mt_data.
    TRY.
        li_store = get_store( ).
        mt_file = li_store->list( object_type = object_type
                                  object_key  = object_key ).
        mv_check_disabled = abap_false.

      CATCH cx_root INTO lx_error.
        mv_check_disabled = abap_true.
        set_info( lx_error->get_text( ) ).
        RETURN.
    ENDTRY.

    LOOP AT mt_file INTO ls_file.
      CLEAR ls_row.
      ls_row-file_name = ls_file-file_name.
      IF ls_row-file_name IS INITIAL.
        ls_row-file_name = ls_file-description.
      ENDIF.
      ls_row-size       = get_size_text( ls_file-size ).
      ls_row-created_by = ls_file-created_by.
      IF ls_file-created_on IS NOT INITIAL.
        ls_row-created_on = |{ ls_file-created_on DATE = ISO }|.
      ENDIF.
      INSERT ls_row INTO TABLE mt_data.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_selected_index.

    " only the position comes from the browser - and only one that the
    " server's own list has
    READ TABLE mt_data WITH KEY selkz = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc = 0 AND sy-tabix <= lines( mt_file ).
      result = sy-tabix.
    ENDIF.

  ENDMETHOD.

  METHOD get_store.

    DATA lx_error TYPE REF TO cx_root.

    IF gi_store_test IS BOUND.
      result = gi_store_test.
      RETURN.
    ENDIF.

    IF store_class IS INITIAL.
      CREATE OBJECT result TYPE /z2ui5/cl_utk_pop_att_gos.
      RETURN.
    ENDIF.

    TRY.
        CREATE OBJECT result TYPE (store_class).
      CATCH cx_root INTO lx_error.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val      = |{ store_class } is no store of attachments (z2ui5_if_utk_pop_store)|
            previous = lx_error.
    ENDTRY.

  ENDMETHOD.

  METHOD set_info.

    mv_info      = iv_text.
    mv_info_type = iv_type.

  ENDMETHOD.

  METHOD get_size_text.

    DATA lv_kb TYPE p LENGTH 12 DECIMALS 1.

    IF iv_size < 1024.
      result = |{ iv_size } B|.
    ELSEIF iv_size < 1048576.
      lv_kb = iv_size / 1024.
      result = |{ lv_kb } KB|.
    ELSE.
      lv_kb = iv_size / 1048576.
      result = |{ lv_kb } MB|.
    ENDIF.

  ENDMETHOD.

  METHOD display.

    DATA popup  TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA dialog TYPE REF TO /z2ui5/cl_ui5_view_builder.

    IF mo_parent_view IS BOUND.
      render_content( mo_parent_view ).
      RETURN.
    ENDIF.

    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core` ).

    dialog = popup->ele( `Dialog`
        )->a( n = `title`        t = title
        )->a( n = `contentWidth` v = `50rem`
        )->a( n = `afterClose`   v = client->_event( cs_event-close ) ).

    render_content( dialog->ele( `content` ) ).

    dialog->ele( `buttons`
        )->tag( `Button`
            )->a( n = `text`  v = `Close`
            )->a( n = `press` v = client->_event( cs_event-close ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD render_content.

    DATA content    TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA toolbar    TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA table      TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA ls_file    LIKE LINE OF mt_file.
    DATA lv_visible TYPE abap_bool.
    DATA lv_enabled TYPE abap_bool.

    " the namespace of the uploader on the box itself: the view of a host
    " need not declare it
    content = io_parent->ele( `VBox`
        )->a( n = `xmlns:z2ui5` v = `z2ui5.cc`
        )->a( n = `class`       v = `sapUiSmallMargin` ).

    IF mv_info IS NOT INITIAL.
      content->tag( `MessageStrip`
          )->a( n = `text`     t = mv_info
          )->a( n = `type`     v = mv_info_type
          )->a( n = `showIcon` v = `true`
          )->a( n = `class`    v = `sapUiSmallMarginBottom` ).
    ENDIF.

    IF mv_delete_index > 0.
      READ TABLE mt_file INDEX mv_delete_index INTO ls_file.
      content->tag( `MessageStrip`
          )->a( n = `text`     t = |Delete { ls_file-file_name }? This cannot be undone.|
          )->a( n = `type`     v = `Warning`
          )->a( n = `showIcon` v = `true` ).
      content->ele( `HBox`
          )->a( n = `class` v = `sapUiSmallMarginBottom`
          )->tag( `Button`
              )->a( n = `text`  v = `Delete`
              )->a( n = `type`  v = `Reject`
              )->a( n = `press` v = client->_event( cs_event-delete_yes )
          )->tag( `Button`
              )->a( n = `text`  v = `Keep`
              )->a( n = `class` v = `sapUiTinyMarginBegin`
              )->a( n = `press` v = client->_event( cs_event-delete_no ) ).
    ENDIF.

    toolbar = content->ele( `HBox`
        )->a( n = `alignItems` v = `Center`
        )->a( n = `wrap`       v = `Wrap` ).

    lv_visible = boolc( read_only = abap_false AND mv_check_disabled = abap_false ).
    IF lv_visible = abap_true.
      toolbar->tag( n = `FileUploader` ns = `z2ui5`
          )->a( n = `value`       v = client->_bind( mv_value )
          )->a( n = `path`        v = client->_bind( mv_path )
          )->a( n = `placeholder` v = `Choose a file to attach`
          )->a( n = `fileType`    t = file_type
          )->a( n = `upload`      v = client->_event( cs_event-upload ) ).
    ENDIF.

    lv_enabled = boolc( mt_file IS NOT INITIAL ).
    toolbar->tag( `Button`
        )->a( n = `text`    v = `Download`
        )->a( n = `icon`    v = `sap-icon://download`
        )->a( n = `class`   v = `sapUiTinyMarginBegin`
        )->a( n = `enabled` b = lv_enabled
        )->a( n = `press`   v = client->_event( cs_event-download ) ).
    IF lv_visible = abap_true.
      toolbar->tag( `Button`
          )->a( n = `text`    v = `Delete`
          )->a( n = `icon`    v = `sap-icon://delete`
          )->a( n = `class`   v = `sapUiTinyMarginBegin`
          )->a( n = `enabled` b = lv_enabled
          )->a( n = `press`   v = client->_event( cs_event-delete ) ).
    ENDIF.

    table = content->ele( `Table`
        )->a( n = `mode`       v = `SingleSelectLeft`
        )->a( n = `noDataText` v = `No attachments`
        )->a( n = `items`      v = client->_bind( mt_data ) ).

    table->ele( `columns`
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `File`
        )->end(
        )->ele( `Column`
            )->a( n = `width`  v = `7rem`
            )->a( n = `hAlign` v = `End`
            )->tag( `Text`
                )->a( n = `text` v = `Size`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `9rem`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    v = `true`
            )->tag( `Text`
                )->a( n = `text` v = `Created By`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `8rem`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    v = `true`
            )->tag( `Text`
                )->a( n = `text` v = `Created On` ).

    table->ele( `items`
        )->ele( `ColumnListItem`
            )->a( n = `selected` v = `{SELKZ}`
            )->ele( `cells`
                )->tag( `Text`
                    )->a( n = `text` v = `{FILE_NAME}`
                )->tag( `Text`
                    )->a( n = `text` v = `{SIZE}`
                )->tag( `Text`
                    )->a( n = `text` v = `{CREATED_BY}`
                )->tag( `Text`
                    )->a( n = `text` v = `{CREATED_ON}` ).

  ENDMETHOD.

  METHOD check_confirmed.

    result = mv_check_changed.

  ENDMETHOD.

  METHOD value.

    GET REFERENCE OF mt_file INTO result.

  ENDMETHOD.

  METHOD value_string.

    CLEAR result.

  ENDMETHOD.

ENDCLASS.
