CLASS ltcl_store DEFINITION FINAL.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_utk_pop_store.
    DATA mt_file        TYPE /z2ui5/cl_utk_util_context=>ty_t_gos.
    DATA mv_fail        TYPE abap_bool.
    DATA mv_read_doc_id TYPE string.
    DATA mv_del_doc_id  TYPE string.
    DATA mv_add_name    TYPE string.
    DATA mv_add_content TYPE xstring.

ENDCLASS.


CLASS ltcl_store IMPLEMENTATION.

  METHOD /z2ui5/if_utk_pop_store~list.

    IF mv_fail = abap_true.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING
          val = `gos_list: not available on ABAP Cloud`.
    ENDIF.
    result = mt_file.

  ENDMETHOD.

  METHOD /z2ui5/if_utk_pop_store~read.

    mv_read_doc_id = doc_id.
    result = `414243`.

  ENDMETHOD.

  METHOD /z2ui5/if_utk_pop_store~add.

    DATA ls_file LIKE LINE OF mt_file.

    mv_add_name    = file_name.
    mv_add_content = content.
    ls_file-doc_id    = |DOC{ lines( mt_file ) + 1 }|.
    ls_file-file_name = file_name.
    ls_file-size      = xstrlen( content ).
    INSERT ls_file INTO TABLE mt_file.

  ENDMETHOD.

  METHOD /z2ui5/if_utk_pop_store~delete.

    mv_del_doc_id = doc_id.
    DELETE mt_file WHERE doc_id = doc_id.

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_popup DEFINITION DEFERRED.
CLASS /z2ui5/cl_utk_pop_attach DEFINITION LOCAL FRIENDS ltcl_popup.
CLASS ltcl_popup DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA mo_action TYPE REF TO /z2ui5/cl_ui5_action.
    DATA mo_store  TYPE REF TO ltcl_store.

    METHODS setup.
    METHODS teardown.

    METHODS roundtrip
      IMPORTING
        io_app   TYPE REF TO /z2ui5/if_app
        iv_event TYPE string.

    "! a popup that has read the two files of the store
    METHODS create
      IMPORTING
        iv_read_only  TYPE abap_bool DEFAULT abap_false
        iv_max_size   TYPE i         DEFAULT 0
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_pop_attach.

    METHODS select_row
      IMPORTING
        io_pop   TYPE REF TO /z2ui5/cl_utk_pop_attach
        iv_index TYPE i.

    METHODS test_list                 FOR TESTING RAISING cx_static_check.
    METHODS test_not_changed          FOR TESTING RAISING cx_static_check.
    METHODS test_upload               FOR TESTING RAISING cx_static_check.
    METHODS test_upload_too_large     FOR TESTING RAISING cx_static_check.
    METHODS test_upload_read_only     FOR TESTING RAISING cx_static_check.
    METHODS test_download             FOR TESTING RAISING cx_static_check.
    METHODS test_download_no_row      FOR TESTING RAISING cx_static_check.
    METHODS test_delete_needs_confirm FOR TESTING RAISING cx_static_check.
    METHODS test_delete_confirmed     FOR TESTING RAISING cx_static_check.
    METHODS test_delete_kept          FOR TESTING RAISING cx_static_check.
    METHODS test_delete_read_only     FOR TESTING RAISING cx_static_check.
    METHODS test_ignores_client_rows  FOR TESTING RAISING cx_static_check.
    METHODS test_store_fails          FOR TESTING RAISING cx_static_check.
    METHODS test_unknown_store_class  FOR TESTING RAISING cx_static_check.
    METHODS test_size_text            FOR TESTING RAISING cx_static_check.
    METHODS test_embedded             FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_popup IMPLEMENTATION.

  METHOD setup.

    DATA ls_file LIKE LINE OF mo_store->mt_file.

    CREATE OBJECT mo_store.
    ls_file-doc_id     = `DOC1`.
    ls_file-file_name  = `offer.pdf`.
    ls_file-size       = 2048.
    ls_file-created_by = `DEVELOPER`.
    ls_file-created_on = `20261129`.
    INSERT ls_file INTO TABLE mo_store->mt_file.
    CLEAR ls_file.
    ls_file-doc_id      = `DOC2`.
    ls_file-description = `a note`.
    ls_file-size        = 12.
    INSERT ls_file INTO TABLE mo_store->mt_file.
    /z2ui5/cl_utk_pop_attach=>gi_store_test = mo_store.

  ENDMETHOD.

  METHOD teardown.

    CLEAR /z2ui5/cl_utk_pop_attach=>gi_store_test.

  ENDMETHOD.

  METHOD roundtrip.

    " a roundtrip with an event, after the first one - as the button press
    " of the user
    DATA lo_handler TYPE REF TO /z2ui5/cl_ui5_handler.
    DATA lo_client  TYPE REF TO /z2ui5/cl_ui5_client.

    CREATE OBJECT lo_handler
      EXPORTING
        val = ``.
    CREATE OBJECT mo_action
      EXPORTING
        val = lo_handler.
    mo_action->mo_app->mo_app = io_app.
    mo_action->mo_app->mv_check_initialized = abap_true.
    mo_action->ms_actual-event = iv_event.

    CREATE OBJECT lo_client
      EXPORTING
        action = mo_action.
    io_app->main( lo_client ).

  ENDMETHOD.

  METHOD create.

    result = /z2ui5/cl_utk_pop_attach=>factory( i_object_type = `BUS2012`
                                               i_object_key  = `4500000123`
                                               i_read_only   = iv_read_only
                                               i_max_size    = iv_max_size ).
    result->on_init( ).

  ENDMETHOD.

  METHOD select_row.

    FIELD-SYMBOLS <ls_row> LIKE LINE OF io_pop->mt_data.

    READ TABLE io_pop->mt_data INDEX iv_index ASSIGNING <ls_row>.
    cl_abap_unit_assert=>assert_subrc( ).
    <ls_row>-selkz = abap_true.

  ENDMETHOD.

  METHOD test_list.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_attach.
    DATA ls_row LIKE LINE OF lo_pop->mt_data.

    lo_pop = create( ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_pop->mt_data ) ).
    READ TABLE lo_pop->mt_data INDEX 1 INTO ls_row.
    cl_abap_unit_assert=>assert_equals( exp = `offer.pdf`
                                        act = ls_row-file_name ).
    cl_abap_unit_assert=>assert_equals( exp = `2.0 KB`
                                        act = ls_row-size ).
    cl_abap_unit_assert=>assert_equals( exp = `2026-11-29`
                                        act = ls_row-created_on ).
    " a document without a file name shows its description
    READ TABLE lo_pop->mt_data INDEX 2 INTO ls_row.
    cl_abap_unit_assert=>assert_equals( exp = `a note`
                                        act = ls_row-file_name ).
    cl_abap_unit_assert=>assert_initial( ls_row-created_on ).

  ENDMETHOD.

  METHOD test_not_changed.

    DATA lo_pop    TYPE REF TO /z2ui5/cl_utk_pop_attach.
    DATA lr_file   TYPE REF TO /z2ui5/cl_utk_util_context=>ty_t_gos.

    lo_pop = create( ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-close ).

    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    lr_file ?= lo_pop->value( ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lr_file->* ) ).

  ENDMETHOD.

  METHOD test_upload.

    DATA lo_pop    TYPE REF TO /z2ui5/cl_utk_pop_attach.

    lo_pop = create( ).
    lo_pop->mv_value = `data:text/plain;base64,QUJD`.
    lo_pop->mv_path  = `C:\fakepath\readme.txt`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-upload ).

    cl_abap_unit_assert=>assert_equals( exp = `readme.txt`
                                        act = mo_store->mv_add_name ).
    cl_abap_unit_assert=>assert_equals( exp = `414243`
                                        act = mo_store->mv_add_content ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lo_pop->mt_data ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Success`
                                        act = lo_pop->mv_info_type ).
    " the upload does not stay in the draft
    cl_abap_unit_assert=>assert_initial( lo_pop->mv_value ).
    cl_abap_unit_assert=>assert_true( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

  METHOD test_upload_too_large.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_attach.

    lo_pop = create( iv_max_size = 2 ).
    lo_pop->mv_value = `data:text/plain;base64,QUJD`.
    lo_pop->mv_path  = `readme.txt`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-upload ).

    cl_abap_unit_assert=>assert_initial( mo_store->mv_add_name ).
    cl_abap_unit_assert=>assert_equals( exp = `Error`
                                        act = lo_pop->mv_info_type ).
    cl_abap_unit_assert=>assert_false( lo_pop->mv_check_changed ).

  ENDMETHOD.

  METHOD test_upload_read_only.

    " the uploader is not rendered - a crafted request sends the event anyway
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_attach.

    lo_pop = create( iv_read_only = abap_true ).
    lo_pop->mv_value = `data:text/plain;base64,QUJD`.
    lo_pop->mv_path  = `readme.txt`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-upload ).

    cl_abap_unit_assert=>assert_initial( mo_store->mv_add_name ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( mo_store->mt_file ) ).

  ENDMETHOD.

  METHOD test_download.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_attach.

    lo_pop = create( ).
    select_row( io_pop   = lo_pop
                iv_index = 2 ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-download ).

    cl_abap_unit_assert=>assert_equals( exp = `DOC2`
                                        act = mo_store->mv_read_doc_id ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mv_info ).

  ENDMETHOD.

  METHOD test_download_no_row.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_attach.

    lo_pop = create( ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-download ).

    cl_abap_unit_assert=>assert_initial( mo_store->mv_read_doc_id ).
    cl_abap_unit_assert=>assert_not_initial( lo_pop->mv_info ).

  ENDMETHOD.

  METHOD test_delete_needs_confirm.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_attach.

    lo_pop = create( ).
    select_row( io_pop   = lo_pop
                iv_index = 1 ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-delete ).

    cl_abap_unit_assert=>assert_initial( mo_store->mv_del_doc_id ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lo_pop->mv_delete_index ).

  ENDMETHOD.

  METHOD test_delete_confirmed.

    DATA lo_pop    TYPE REF TO /z2ui5/cl_utk_pop_attach.

    lo_pop = create( ).
    select_row( io_pop   = lo_pop
                iv_index = 1 ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-delete ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-delete_yes ).

    cl_abap_unit_assert=>assert_equals( exp = `DOC1`
                                        act = mo_store->mv_del_doc_id ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lo_pop->mt_data ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = lo_pop->mv_delete_index ).
    cl_abap_unit_assert=>assert_true( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

  METHOD test_delete_kept.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_attach.

    lo_pop = create( ).
    select_row( io_pop   = lo_pop
                iv_index = 1 ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-delete ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-delete_no ).
    " DELETE_YES without a pending row deletes nothing
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-delete_yes ).

    cl_abap_unit_assert=>assert_initial( mo_store->mv_del_doc_id ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( mo_store->mt_file ) ).

  ENDMETHOD.

  METHOD test_delete_read_only.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_attach.

    lo_pop = create( iv_read_only = abap_true ).
    select_row( io_pop   = lo_pop
                iv_index = 1 ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-delete ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-delete_yes ).

    cl_abap_unit_assert=>assert_initial( mo_store->mv_del_doc_id ).

  ENDMETHOD.

  METHOD test_ignores_client_rows.

    " mt_data is bound: a crafted request can add rows and rewrite cells -
    " the store is only ever asked for a document it listed itself
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_attach.
    DATA ls_row LIKE LINE OF lo_pop->mt_data.

    lo_pop = create( ).
    ls_row-file_name = `DOC999`.
    INSERT ls_row INTO TABLE lo_pop->mt_data.
    ls_row-selkz = abap_true.
    INSERT ls_row INTO TABLE lo_pop->mt_data.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-download ).

    cl_abap_unit_assert=>assert_initial( mo_store->mv_read_doc_id ).

  ENDMETHOD.

  METHOD test_store_fails.

    " ABAP Cloud with the GOS store: a message, no dump, nothing to upload
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_attach.

    mo_store->mv_fail = abap_true.
    lo_pop = create( ).

    cl_abap_unit_assert=>assert_true( lo_pop->mv_check_disabled ).
    cl_abap_unit_assert=>assert_not_initial( lo_pop->mv_info ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mt_data ).

    lo_pop->mv_value = `data:text/plain;base64,QUJD`.
    lo_pop->mv_path  = `readme.txt`.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_attach=>cs_event-upload ).
    cl_abap_unit_assert=>assert_initial( mo_store->mv_add_name ).

  ENDMETHOD.

  METHOD test_unknown_store_class.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_attach.

    CLEAR /z2ui5/cl_utk_pop_attach=>gi_store_test.
    lo_pop = /z2ui5/cl_utk_pop_attach=>factory( i_object_type = `BUS2012`
                                               i_object_key  = `4500000123`
                                               i_store_class = `zcl_no_such_class_uik` ).
    lo_pop->on_init( ).

    cl_abap_unit_assert=>assert_true( lo_pop->mv_check_disabled ).
    cl_abap_unit_assert=>assert_not_initial( lo_pop->mv_info ).

  ENDMETHOD.

  METHOD test_size_text.

    cl_abap_unit_assert=>assert_equals( exp = `0 B`
                                        act = /z2ui5/cl_utk_pop_attach=>get_size_text( 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1023 B`
                                        act = /z2ui5/cl_utk_pop_attach=>get_size_text( 1023 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1.0 KB`
                                        act = /z2ui5/cl_utk_pop_attach=>get_size_text( 1024 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1.5 MB`
                                        act = /z2ui5/cl_utk_pop_attach=>get_size_text( 1572864 ) ).

  ENDMETHOD.

  METHOD test_embedded.

    " into the page of a host: the first call reads the files and asks for
    " the view, an event of the host does not, and there is no Close
    DATA lo_pop   TYPE REF TO /z2ui5/cl_utk_pop_attach.
    DATA lo_view  TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA lo_page  TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA lv_xml   TYPE string.

    lo_pop = /z2ui5/cl_utk_pop_attach=>factory( i_object_type = `BUS2012`
                                               i_object_key  = `4500000123` ).

    lo_view = /z2ui5/cl_ui5_view_builder=>factory( ).
    lo_page = lo_view->ele( `Page` ).
    lo_pop->mo_parent_view = lo_page.
    roundtrip( io_app   = lo_pop
               iv_event = `` ).

    cl_abap_unit_assert=>assert_true( lo_pop->mv_view_display ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_pop->mt_data ) ).
    lv_xml = lo_view->stringify( ).
    IF lv_xml NS `ColumnListItem`.
      cl_abap_unit_assert=>fail( `the list is not in the page of the host` ).
    ENDIF.
    IF lv_xml CS `Dialog`.
      cl_abap_unit_assert=>fail( `embedded, there is no dialog` ).
    ENDIF.

    CLEAR lo_pop->mv_view_display.
    lo_view = /z2ui5/cl_ui5_view_builder=>factory( ).
    lo_page = lo_view->ele( `Page` ).
    lo_pop->mo_parent_view = lo_page.
    roundtrip( io_app   = lo_pop
               iv_event = `HOST_EVENT` ).
    cl_abap_unit_assert=>assert_false( lo_pop->mv_view_display ).

  ENDMETHOD.

ENDCLASS.
