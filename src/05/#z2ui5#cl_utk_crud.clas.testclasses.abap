CLASS ltcl_crud DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS lifecycle FOR TESTING.
    METHODS duplicate FOR TESTING.
    METHODS stale_delete FOR TESTING.
ENDCLASS.

CLASS ltcl_crud IMPLEMENTATION.
  METHOD lifecycle.
    DATA lo_store TYPE REF TO /z2ui5/cl_utk_crud.
    DATA ls_row TYPE /z2ui5/cl_utk_crud=>ty_s_row.
    DATA ls_saved TYPE /z2ui5/cl_utk_crud=>ty_s_row.
    CREATE OBJECT lo_store TYPE /z2ui5/cl_utk_crud.
    lo_store->add( id = ` A ` content = `old` ).
    ls_row = lo_store->get( `A` ).
    ls_row-content = `new`.
    lo_store->change( ls_row ).
    ls_saved = lo_store->get( `A` ).
    cl_abap_unit_assert=>assert_equals( act = ls_saved-content exp = `new` ).
    lo_store->remove( ls_saved ).
    cl_abap_unit_assert=>assert_initial( lo_store->list( ) ).
  ENDMETHOD.

  METHOD duplicate.
    DATA lo_store TYPE REF TO /z2ui5/cl_utk_crud.
    CREATE OBJECT lo_store TYPE /z2ui5/cl_utk_crud.
    lo_store->add( id = `A` content = `old` ).
    TRY.
        lo_store->add( id = ` A ` content = `other` ).
        cl_abap_unit_assert=>fail( ).
      CATCH /z2ui5/cx_utk_util_error.
        cl_abap_unit_assert=>assert_equals( act = lo_store->get( `A` )-content exp = `old` ).
    ENDTRY.
  ENDMETHOD.

  METHOD stale_delete.
    DATA lo_store TYPE REF TO /z2ui5/cl_utk_crud.
    DATA ls_row TYPE /z2ui5/cl_utk_crud=>ty_s_row.
    CREATE OBJECT lo_store TYPE /z2ui5/cl_utk_crud.
    lo_store->add( id = `A` content = `old` ).
    ls_row = lo_store->get( `A` ).
    lo_store->remove( ls_row ).
    lo_store->add( id = `A` content = `new` ).
    TRY.
        lo_store->remove( ls_row ).
        cl_abap_unit_assert=>fail( ).
      CATCH /z2ui5/cx_utk_util_error.
        cl_abap_unit_assert=>assert_equals( act = lo_store->get( `A` )-content exp = `new` ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
