CLASS ltcl_persistent DEFINITION FINAL FOR TESTING RISK LEVEL DANGEROUS DURATION SHORT.
  PRIVATE SECTION.
    METHODS reopen FOR TESTING.
    METHODS stale FOR TESTING.
    METHODS duplicate FOR TESTING.
ENDCLASS.

CLASS ltcl_persistent IMPLEMENTATION.
  METHOD reopen.
    DATA lv_scope TYPE string.
    DATA lo_store TYPE REF TO /z2ui5/cl_utk_crud_db.
    DATA lo_next TYPE REF TO /z2ui5/cl_utk_crud_db.
    DATA ls_row TYPE /z2ui5/cl_utk_crud_db=>ty_s_row.
    DATA lt_rows TYPE /z2ui5/cl_utk_crud_db=>ty_t_row.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_rows.
    DATA temp2 LIKE sy-tabix.
    DATA lo_other TYPE REF TO /z2ui5/cl_utk_crud_db.
    lv_scope = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    CREATE OBJECT lo_store TYPE /z2ui5/cl_utk_crud_db EXPORTING SCOPE = lv_scope.
    lo_store->add( id = `1` content = `First` ).
    CREATE OBJECT lo_next TYPE /z2ui5/cl_utk_crud_db EXPORTING SCOPE = lv_scope.
    ls_row = lo_next->get( `1` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-content exp = `First` ).
    cl_abap_unit_assert=>assert_equals( act = strlen( ls_row-id ) exp = 1 ).
    lt_rows = lo_next->list( ).
    temp2 = sy-tabix.
    READ TABLE lt_rows INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( act = strlen( <temp1>-id ) exp = 1 ).
    CREATE OBJECT lo_other TYPE /z2ui5/cl_utk_crud_db EXPORTING SCOPE = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    cl_abap_unit_assert=>assert_initial( lo_other->list( ) ).
    lo_next->remove( ls_row ).
    cl_abap_unit_assert=>assert_initial( lo_store->list( ) ).
  ENDMETHOD.

  METHOD stale.
    DATA lo_store TYPE REF TO /z2ui5/cl_utk_crud_db.
    DATA ls_row TYPE /z2ui5/cl_utk_crud_db=>ty_s_row.
    CREATE OBJECT lo_store TYPE /z2ui5/cl_utk_crud_db EXPORTING SCOPE = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    lo_store->add( id = `1` content = `Original` ).
    ls_row = lo_store->get( `1` ).
    ls_row-content = `Current`.
    lo_store->change( ls_row ).
    TRY.
        lo_store->change( ls_row ).
        cl_abap_unit_assert=>fail( ).
      CATCH /z2ui5/cx_utk_util_error.
        cl_abap_unit_assert=>assert_equals( act = lo_store->get( `1` )-content exp = `Current` ).
    ENDTRY.
    TRY.
        lo_store->remove( ls_row ).
        cl_abap_unit_assert=>fail( ).
      CATCH /z2ui5/cx_utk_util_error.
        lo_store->remove( lo_store->get( `1` ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD duplicate.
    DATA lo_store TYPE REF TO /z2ui5/cl_utk_crud_db.
    CREATE OBJECT lo_store TYPE /z2ui5/cl_utk_crud_db EXPORTING SCOPE = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    lo_store->add( id = `1` content = `Original` ).
    TRY.
        lo_store->add( id = ` 1 ` content = `Duplicate` ).
        cl_abap_unit_assert=>fail( ).
      CATCH /z2ui5/cx_utk_util_error.
        cl_abap_unit_assert=>assert_equals( act = lo_store->get( `1` )-content exp = `Original` ).
        lo_store->remove( lo_store->get( `1` ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
