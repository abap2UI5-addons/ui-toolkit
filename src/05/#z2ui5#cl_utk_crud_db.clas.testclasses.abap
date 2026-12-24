CLASS ltcl_persistent DEFINITION FINAL FOR TESTING RISK LEVEL DANGEROUS DURATION SHORT.
  PRIVATE SECTION.
    METHODS reopen FOR TESTING.
    METHODS stale FOR TESTING.
    METHODS duplicate FOR TESTING.
ENDCLASS.

CLASS ltcl_persistent IMPLEMENTATION.
  METHOD reopen.
    DATA(lv_scope) = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    DATA(lo_store) = NEW /z2ui5/cl_utk_crud_db( lv_scope ).
    lo_store->add( id = `1` content = `First` ).
    DATA(lo_next) = NEW /z2ui5/cl_utk_crud_db( lv_scope ).
    DATA(ls_row) = lo_next->get( `1` ).
    cl_abap_unit_assert=>assert_equals( act = ls_row-content exp = `First` ).
    cl_abap_unit_assert=>assert_equals( act = strlen( ls_row-id ) exp = 1 ).
    DATA(lt_rows) = lo_next->list( ).
    cl_abap_unit_assert=>assert_equals( act = strlen( lt_rows[ 1 ]-id ) exp = 1 ).
    DATA(lo_other) = NEW /z2ui5/cl_utk_crud_db( /z2ui5/cl_utk_util_context=>uuid_get_c32( ) ).
    cl_abap_unit_assert=>assert_initial( lo_other->list( ) ).
    lo_next->remove( ls_row ).
    cl_abap_unit_assert=>assert_initial( lo_store->list( ) ).
  ENDMETHOD.

  METHOD stale.
    DATA(lo_store) = NEW /z2ui5/cl_utk_crud_db( /z2ui5/cl_utk_util_context=>uuid_get_c32( ) ).
    lo_store->add( id = `1` content = `Original` ).
    DATA(ls_row) = lo_store->get( `1` ).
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
    DATA(lo_store) = NEW /z2ui5/cl_utk_crud_db( /z2ui5/cl_utk_util_context=>uuid_get_c32( ) ).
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
