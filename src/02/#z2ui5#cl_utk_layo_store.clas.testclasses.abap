" the server store of the list layouts against its tables - DANGEROUS, it
" writes Z2UI5_UTK1; every row of the test app goes in teardown
CLASS ltcl_test DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL DANGEROUS.

  PRIVATE SECTION.
    CONSTANTS cv_app    TYPE string VALUE `ZZ_GUI_TEST_LAYO_STORE`.
    CONSTANTS cv_handle TYPE string VALUE `MT_ROW`.

    DATA mo_store TYPE REF TO /z2ui5/cl_utk_layo_store.

    METHODS setup.
    METHODS teardown.
    "! every row of the test app - SETUP and TEARDOWN cannot call each other
    METHODS delete_test_rows.

    METHODS layout
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_store=>ty_t_column.

    "! a row of another user, written past the store
    METHODS other_user
      IMPORTING
        name         TYPE clike
        is_shared    TYPE abap_bool
        is_protected TYPE abap_bool.

    METHODS save_load_delete FOR TESTING.
    METHODS one_default_per_user FOR TESTING.
    METHODS other_users_layouts FOR TESTING.
    METHODS handles_apart FOR TESTING.
    METHODS filter_kept FOR TESTING.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD setup.

    mo_store = /z2ui5/cl_utk_layo_store=>factory( ).
    delete_test_rows( ).

  ENDMETHOD.

  METHOD teardown.

    delete_test_rows( ).

  ENDMETHOD.

  METHOD delete_test_rows.

    DATA temp1 TYPE /z2ui5/utk1-handle01.
    DATA lv_app LIKE temp1.
    temp1 = cv_app.

    lv_app = temp1.


    " head and columns are one row of Z2UI5_UTK1
    DELETE FROM /z2ui5/utk1 WHERE handle01 = lv_app.
    " the store commits its writes, so the cleanup commits too
    COMMIT WORK.

  ENDMETHOD.

  METHOD layout.

    DATA temp3 TYPE /z2ui5/cl_utk_layo_store=>ty_t_column.
    DATA temp4 LIKE LINE OF temp3.
    CLEAR temp3.

    temp4-name = `CARRID`.
    temp4-text = `Airline`.
    temp4-hidden = abap_false.
    temp4-position = 2.
    temp4-sort = /z2ui5/cl_utk_layo_store=>cs_sort-ascending.
    temp4-sort_seq = 1.
    temp4-sum = abap_false.
    temp4-subtotal = abap_true.
    temp4-numeric = abap_false.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `PRICE`.
    temp4-text = `Price`.
    temp4-hidden = abap_true.
    temp4-position = 1.
    temp4-sort = ``.
    temp4-sort_seq = 0.
    temp4-sum = abap_true.
    temp4-subtotal = abap_false.
    temp4-numeric = abap_true.
    INSERT temp4 INTO TABLE temp3.
    result = temp3.

  ENDMETHOD.

  METHOD other_user.

    DATA ls_head TYPE /z2ui5/utk1.
    DATA lt_positions TYPE /z2ui5/cl_utk_layo_store=>ty_t_position.

    ls_head-guid      = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    ls_head-control   = /z2ui5/cl_utk_layo_store=>cv_control.
    ls_head-handle01  = cv_app.
    ls_head-handle02  = cv_handle.
    ls_head-layout    = name.
    ls_head-owner     = `ZZ_OTHER`.
    ls_head-protected = is_protected.
    ls_head-def       = abap_true.
    IF is_shared = abap_false.
      ls_head-uname = `ZZ_OTHER`.
    ENDIF.
    lt_positions = /z2ui5/cl_utk_layo_store=>positions_of_columns( guid    = ls_head-guid
                                                                       columns = layout( ) ).
    ls_head-data = /z2ui5/cl_utk_layo_db=>data_of_positions( lt_positions ).
    MODIFY /z2ui5/utk1 FROM ls_head.

  ENDMETHOD.

  METHOD save_load_delete.

    DATA temp5 TYPE /z2ui5/cl_utk_layo_store=>ty_s_saved.
    DATA lt_saved TYPE /z2ui5/cl_utk_layo_store=>ty_t_saved.
    DATA ls_saved LIKE LINE OF lt_saved.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_saved.
    DATA temp2 LIKE sy-tabix.
    DATA temp6 TYPE string.
    DATA lt_exp TYPE /z2ui5/cl_utk_layo_store=>ty_t_column.
    DATA temp7 LIKE LINE OF lt_exp.
    DATA lr_exp LIKE REF TO temp7.
    CLEAR temp5.
    temp5-name = `MINE`.
    temp5-layout = layout( ).
    temp5-shared = abap_true.
    mo_store->save( app    = cv_app
                    handle = cv_handle
                    layout = temp5 ).


    lt_saved = mo_store->load( app    = cv_app
                                     handle = cv_handle ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_saved )
                                        exp = 1 ).



    temp2 = sy-tabix.
    READ TABLE lt_saved INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_saved = <temp1>.
    cl_abap_unit_assert=>assert_equals( act = ls_saved-name
                                        exp = `MINE` ).

    temp6 = sy-uname.
    cl_abap_unit_assert=>assert_equals( act = ls_saved-owner
                                        exp = temp6 ).
    cl_abap_unit_assert=>assert_true( ls_saved-shared ).
    " the columns as they were saved, by position - text and numeric are
    " the list's, not kept

    lt_exp = layout( ).


    LOOP AT lt_exp REFERENCE INTO lr_exp.
      CLEAR: lr_exp->text, lr_exp->numeric.
    ENDLOOP.
    SORT lt_exp BY position.
    cl_abap_unit_assert=>assert_equals( act = ls_saved-layout
                                        exp = lt_exp ).
    cl_abap_unit_assert=>assert_true( mo_store->check_sharing( ) ).

    mo_store->delete( app    = cv_app
                      handle = cv_handle
                      name   = `MINE` ).
    cl_abap_unit_assert=>assert_initial( mo_store->load( app    = cv_app
                                                         handle = cv_handle ) ).

  ENDMETHOD.

  METHOD one_default_per_user.

    DATA temp8 TYPE /z2ui5/cl_utk_layo_store=>ty_s_saved.
    DATA temp9 TYPE /z2ui5/cl_utk_layo_store=>ty_s_saved.
    DATA lt_saved TYPE /z2ui5/cl_utk_layo_store=>ty_t_saved.
    FIELD-SYMBOLS <temp10> LIKE LINE OF lt_saved.
    DATA temp11 LIKE sy-tabix.
    FIELD-SYMBOLS <temp12> LIKE LINE OF lt_saved.
    DATA temp13 LIKE sy-tabix.
    CLEAR temp8.
    temp8-name = `FIRST`.
    temp8-layout = layout( ).
    temp8-is_default = abap_true.
    mo_store->save( app    = cv_app
                    handle = cv_handle
                    layout = temp8 ).

    CLEAR temp9.
    temp9-name = `SECOND`.
    temp9-layout = layout( ).
    temp9-is_default = abap_true.
    mo_store->save( app    = cv_app
                    handle = cv_handle
                    layout = temp9 ).


    lt_saved = mo_store->load( app    = cv_app
                                     handle = cv_handle ).


    temp11 = sy-tabix.
    READ TABLE lt_saved WITH KEY name = `FIRST` ASSIGNING <temp10>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_false( <temp10>-is_default ).


    temp13 = sy-tabix.
    READ TABLE lt_saved WITH KEY name = `SECOND` ASSIGNING <temp12>.
    sy-tabix = temp13.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_true( <temp12>-is_default ).

  ENDMETHOD.

  METHOD other_users_layouts.
    DATA lt_saved TYPE /z2ui5/cl_utk_layo_store=>ty_t_saved.
    FIELD-SYMBOLS <temp14> LIKE LINE OF lt_saved.
    DATA temp15 LIKE sy-tabix.
    FIELD-SYMBOLS <temp16> LIKE LINE OF lt_saved.
    DATA temp17 LIKE sy-tabix.
        DATA temp18 TYPE /z2ui5/cl_utk_layo_store=>ty_s_saved.
        DATA temp19 TYPE /z2ui5/cl_utk_layo_store=>ty_s_saved.
    DATA temp20 TYPE /z2ui5/utk1-handle01.
    DATA lv_app LIKE temp20.
    DATA temp21 TYPE /z2ui5/utk1-layout.
    DATA lv_private LIKE temp21.
    DATA lv_owner TYPE /z2ui5/utk1-owner.

    other_user( name         = `THEIRS`
                is_shared    = abap_true
                is_protected = abap_true ).
    other_user( name         = `PRIVATE`
                is_shared    = abap_false
                is_protected = abap_false ).

    " the shared one only - and its default is its owner's

    lt_saved = mo_store->load( app    = cv_app
                                     handle = cv_handle ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_saved )
                                        exp = 1 ).


    temp15 = sy-tabix.
    READ TABLE lt_saved INDEX 1 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( act = <temp14>-name
                                        exp = `THEIRS` ).


    temp17 = sy-tabix.
    READ TABLE lt_saved INDEX 1 ASSIGNING <temp16>.
    sy-tabix = temp17.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_false( <temp16>-is_default ).

    " protected - neither changed nor deleted by another user
    TRY.

        CLEAR temp18.
        temp18-name = `THEIRS`.
        temp18-layout = layout( ).
        mo_store->save( app    = cv_app
                        handle = cv_handle
                        layout = temp18 ).
        cl_abap_unit_assert=>fail( `a protected layout of another user was changed` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
        " refused, as it should be
    ENDTRY.
    TRY.
        mo_store->delete( app    = cv_app
                          handle = cv_handle
                          name   = `THEIRS` ).
        cl_abap_unit_assert=>fail( `a protected layout of another user was deleted` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
        " refused, as it should be
    ENDTRY.

    " private - not saved over: it was lost, and the new one went to its owner
    TRY.

        CLEAR temp19.
        temp19-name = `PRIVATE`.
        temp19-layout = layout( ).
        mo_store->save( app    = cv_app
                        handle = cv_handle
                        layout = temp19 ).
        cl_abap_unit_assert=>fail( `a private layout of another user was saved over` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
        " refused, as it should be
    ENDTRY.
    TRY.
        mo_store->delete( app    = cv_app
                          handle = cv_handle
                          name   = `PRIVATE` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
        " refused is fine as well - the row must stay either way
    ENDTRY.

    temp20 = cv_app.

    lv_app = temp20.

    temp21 = `PRIVATE`.

    lv_private = temp21.

    SELECT SINGLE owner FROM /z2ui5/utk1 INTO lv_owner
      WHERE handle01 = lv_app AND layout = lv_private
      .
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    cl_abap_unit_assert=>assert_equals( act = lv_owner
                                        exp = `ZZ_OTHER` ).

  ENDMETHOD.

  METHOD filter_kept.

    DATA ls_layout TYPE /z2ui5/cl_utk_layo_store=>ty_s_saved.
    DATA ls_filter LIKE LINE OF ls_layout-filter.
    DATA ls_range  LIKE LINE OF ls_filter-t_range.
    DATA lt_saved  TYPE /z2ui5/cl_utk_layo_store=>ty_t_saved.
    DATA ls_saved  LIKE LINE OF lt_saved.
    FIELD-SYMBOLS <temp1> LIKE LINE OF ls_filter-t_range.
    DATA temp2 LIKE sy-tabix.

    ls_layout-name   = `FILTERED`.
    ls_layout-layout = layout( ).
    ls_filter-name   = `CARRID`.
    ls_range-sign    = `I`.
    ls_range-option  = `EQ`.
    ls_range-low     = `LH`.
    INSERT ls_range INTO TABLE ls_filter-t_range.
    INSERT ls_filter INTO TABLE ls_layout-filter.
    mo_store->save( app    = cv_app
                    handle = cv_handle
                    layout = ls_layout ).

    lt_saved = mo_store->load( app    = cv_app
                               handle = cv_handle ).
    READ TABLE lt_saved INTO ls_saved WITH KEY name = `FILTERED`.
    cl_abap_unit_assert=>assert_subrc( ).
    " the columns and the filter, both out of the one row
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_saved-layout ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_saved-filter ) ).
    READ TABLE ls_saved-filter INTO ls_filter INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `CARRID`
                                        act = ls_filter-name ).
    temp2 = sy-tabix.
    READ TABLE ls_filter-t_range INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `LH`
                                        act = <temp1>-low ).

  ENDMETHOD.

  METHOD handles_apart.

    DATA temp22 TYPE /z2ui5/cl_utk_layo_store=>ty_s_saved.
    CLEAR temp22.
    temp22-name = `MINE`.
    temp22-layout = layout( ).
    mo_store->save( app    = cv_app
                    handle = cv_handle
                    layout = temp22 ).

    cl_abap_unit_assert=>assert_initial( mo_store->load( app    = cv_app
                                                         handle = `MT_OTHER` ) ).

  ENDMETHOD.

ENDCLASS.
