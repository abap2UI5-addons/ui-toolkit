" the server store of the selection variants against its table - DANGEROUS,
" it writes Z2UI5_UTK1; every row of the test app goes in teardown
CLASS ltcl_test DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL DANGEROUS.

  PRIVATE SECTION.
    CONSTANTS cv_app TYPE string VALUE `ZZ_GUI_TEST_VAR_STORE`.

    DATA mo_store TYPE REF TO /z2ui5/cl_utk_var_store.

    METHODS setup.
    METHODS teardown.
    "! every row of the test app - SETUP and TEARDOWN cannot call each other
    METHODS delete_test_rows.

    METHODS variant
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.

    "! a row of another user, written past the store
    METHODS row_of_other
      IMPORTING
        name      TYPE clike
        is_shared    TYPE abap_bool
        is_protected TYPE abap_bool.

    METHODS save_load_delete FOR TESTING.
    METHODS other_users_variants FOR TESTING.
    METHODS long_name_and_payload FOR TESTING.
    METHODS read_resolves_dynamic FOR TESTING.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD setup.

    mo_store = /z2ui5/cl_utk_var_store=>factory( ).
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
    DELETE FROM /z2ui5/utk1 WHERE handle01 = lv_app
                             AND control  = /z2ui5/cl_utk_layo_db=>cv_control_variant.
    " the store commits its writes, so the cleanup commits too
    COMMIT WORK.

  ENDMETHOD.

  METHOD variant.
    DATA temp2 TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA temp3 LIKE LINE OF temp2.
    DATA temp4 TYPE string_table.

    result-name = name.
    result-text = `Lufthansa in the first quarter`.

    CLEAR temp2.

    temp3-name = `P_CARRID`.
    temp3-kind = /z2ui5/cl_utk_var_store=>cs_kind-parameter.
    temp3-sign = `I`.
    temp3-option = `EQ`.
    temp3-low = `LH`.
    temp3-high = ``.
    INSERT temp3 INTO TABLE temp2.
    temp3-name = `S_DATE`.
    temp3-kind = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    temp3-sign = `I`.
    temp3-option = `BT`.
    temp3-low = `20260101`.
    temp3-high = `20260331`.
    INSERT temp3 INTO TABLE temp2.
    result-values = temp2.

    CLEAR temp4.
    INSERT `P_CARRID` INTO TABLE temp4.
    result-protect = temp4.

  ENDMETHOD.

  METHOD row_of_other.

    DATA ls_db TYPE /z2ui5/cl_utk_layo_db=>ty_s_variant.
    DATA ls_head TYPE /z2ui5/utk1.

    ls_db-uuid      = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    ls_db-handle01  = cv_app.
    ls_db-handle04  = /z2ui5/cl_utk_var_store=>cv_kind.
    ls_db-name      = name.
    ls_db-owner     = `ZZ_OTHER`.
    ls_db-protected = is_protected.
    IF is_shared = abap_false.
      ls_db-uname = `ZZ_OTHER`.
    ENDIF.
    ls_db-data = /z2ui5/cl_utk_var_store=>data_of_variant( variant( name ) ).
    ls_head = /z2ui5/cl_utk_layo_db=>head_of_variant( ls_db ).
    MODIFY /z2ui5/utk1 FROM ls_head.

  ENDMETHOD.

  METHOD save_load_delete.

    DATA ls_variant TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.
    DATA lt_variant TYPE /z2ui5/cl_utk_var_store=>ty_t_variant.
    DATA ls_loaded LIKE LINE OF lt_variant.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_variant.
    DATA temp2 LIKE sy-tabix.
    DATA temp6 TYPE string.
    FIELD-SYMBOLS <temp7> LIKE LINE OF lt_variant.
    DATA temp8 LIKE sy-tabix.
    ls_variant = variant( `Q1` ).
    ls_variant-shared = abap_true.
    mo_store->save( app     = cv_app
                    variant = ls_variant ).


    lt_variant = mo_store->load( cv_app ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_variant )
                                        exp = 1 ).



    temp2 = sy-tabix.
    READ TABLE lt_variant INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_loaded = <temp1>.
    cl_abap_unit_assert=>assert_equals( act = ls_loaded-name
                                        exp = `Q1` ).
    cl_abap_unit_assert=>assert_equals( act = ls_loaded-text
                                        exp = ls_variant-text ).
    cl_abap_unit_assert=>assert_equals( act = ls_loaded-values
                                        exp = ls_variant-values ).
    cl_abap_unit_assert=>assert_equals( act = ls_loaded-protect
                                        exp = ls_variant-protect ).

    temp6 = sy-uname.
    cl_abap_unit_assert=>assert_equals( act = ls_loaded-owner
                                        exp = temp6 ).
    cl_abap_unit_assert=>assert_true( ls_loaded-shared ).
    cl_abap_unit_assert=>assert_true( mo_store->check_sharing( ) ).

    " saved again, private: one row, no longer shared
    ls_variant-shared = abap_false.
    mo_store->save( app     = cv_app
                    variant = ls_variant ).
    lt_variant = mo_store->load( cv_app ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_variant )
                                        exp = 1 ).


    temp8 = sy-tabix.
    READ TABLE lt_variant INDEX 1 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_false( <temp7>-shared ).

    mo_store->delete( app  = cv_app
                      name = `Q1` ).
    cl_abap_unit_assert=>assert_initial( mo_store->load( cv_app ) ).

  ENDMETHOD.

  METHOD read_resolves_dynamic.

    DATA ls_variant TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.
    DATA ls_value   LIKE LINE OF ls_variant-values.
    DATA ls_read    TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.

    ls_variant = variant( `DYN` ).
    ls_value-name         = `S_DAY`.
    ls_value-kind         = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    ls_value-sign         = `I`.
    ls_value-option       = `BT`.
    ls_value-dynamic      = `TODAY-7`.
    ls_value-dynamic_high = /z2ui5/cl_utk_var_store=>cs_dynamic-today.
    INSERT ls_value INTO TABLE ls_variant-values.
    mo_store->save( app     = cv_app
                    variant = ls_variant ).

    ls_read = mo_store->read( app   = cv_app
                              name  = `DYN`
                              today = '20260215' ).
    READ TABLE ls_read-values INTO ls_value WITH KEY name = `S_DAY`.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( exp = `20260208`
                                        act = ls_value-low ).
    cl_abap_unit_assert=>assert_equals( exp = `20260215`
                                        act = ls_value-high ).

    ls_read = mo_store->read( app  = cv_app
                              name = `NONE` ).
    cl_abap_unit_assert=>assert_initial( ls_read ).

  ENDMETHOD.

  METHOD long_name_and_payload.

    " a name of 40 characters, the payload as the store writes it
    DATA ls_variant TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.
    DATA lt_variant TYPE /z2ui5/cl_utk_var_store=>ty_t_variant.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_variant.
    DATA temp10 LIKE sy-tabix.
    DATA ls_back TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.
    ls_variant = variant( `A123456789B123456789C123456789D123456789` ).
    mo_store->save( app     = cv_app
                    variant = ls_variant ).

    lt_variant = mo_store->load( cv_app ).


    temp10 = sy-tabix.
    READ TABLE lt_variant INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( act = <temp9>-name
                                        exp = ls_variant-name ).

    ls_back = /z2ui5/cl_utk_var_store=>variant_of_data( /z2ui5/cl_utk_var_store=>data_of_variant( ls_variant ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_back-values
                                        exp = ls_variant-values ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_var_store=>variant_of_data( `no XML` ) ).

  ENDMETHOD.

  METHOD other_users_variants.
    DATA lt_variant TYPE /z2ui5/cl_utk_var_store=>ty_t_variant.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_variant.
    DATA temp12 LIKE sy-tabix.
    DATA temp13 TYPE /z2ui5/utk1-handle01.
    DATA lv_app LIKE temp13.
    DATA temp14 TYPE /z2ui5/utk1-layout.
    DATA lv_private LIKE temp14.
    DATA lv_owner TYPE /z2ui5/utk1-owner.
    DATA ls_open TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.
    DATA temp15 TYPE /z2ui5/utk1-layout.
    DATA lv_open LIKE temp15.
DATA BEGIN OF ls_saved.
DATA owner TYPE /z2ui5/utk1-owner.
DATA uname TYPE /z2ui5/utk1-uname.
DATA END OF ls_saved.

    " a protected, shared variant of another user and a private one
    row_of_other( name         = `THEIRS`
                  is_shared    = abap_true
                  is_protected = abap_true ).
    row_of_other( name         = `PRIVATE`
                  is_shared    = abap_false
                  is_protected = abap_false ).


    lt_variant = mo_store->load( cv_app ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_variant )
                                        exp = 1 ).


    temp12 = sy-tabix.
    READ TABLE lt_variant INDEX 1 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( act = <temp11>-name
                                        exp = `THEIRS` ).

    TRY.
        mo_store->save( app     = cv_app
                        variant = variant( `THEIRS` ) ).
        cl_abap_unit_assert=>fail( `a protected variant of another user was changed` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
        " refused, as it should be
    ENDTRY.
    TRY.
        mo_store->delete( app  = cv_app
                          name = `THEIRS` ).
        cl_abap_unit_assert=>fail( `a protected variant of another user was deleted` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
        " refused, as it should be
    ENDTRY.

    " private - not saved over: it was lost, and the new one went to its owner
    TRY.
        mo_store->save( app     = cv_app
                        variant = variant( `PRIVATE` ) ).
        cl_abap_unit_assert=>fail( `a private variant of another user was saved over` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
        " refused, as it should be
    ENDTRY.
    mo_store->delete( app  = cv_app
                      name = `PRIVATE` ).

    temp13 = cv_app.

    lv_app = temp13.

    temp14 = `PRIVATE`.

    lv_private = temp14.

    SELECT SINGLE owner FROM /z2ui5/utk1 INTO lv_owner
      WHERE handle01 = lv_app AND layout = lv_private
      .
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    cl_abap_unit_assert=>assert_equals( act = lv_owner
                                        exp = `ZZ_OTHER` ).

    " shared, not protected: saved over by this user, it stays shared - the
    " sharing is the owner's, not the checkbox of who saved it
    row_of_other( name         = `OPEN`
                  is_shared    = abap_true
                  is_protected = abap_false ).

    ls_open = variant( `OPEN` ).
    ls_open-shared = abap_false.
    mo_store->save( app     = cv_app
                    variant = ls_open ).

    temp15 = `OPEN`.

    lv_open = temp15.

    SELECT SINGLE owner uname FROM /z2ui5/utk1 INTO ls_saved
      WHERE handle01 = lv_app AND layout = lv_open
      .
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    cl_abap_unit_assert=>assert_equals( act = ls_saved-owner
                                        exp = `ZZ_OTHER` ).
    cl_abap_unit_assert=>assert_initial( ls_saved-uname ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_dynamic DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS dates FOR TESTING.
    METHODS unknown FOR TESTING.
    METHODS filter_by_field_and_block FOR TESTING.

ENDCLASS.


CLASS ltcl_dynamic IMPLEMENTATION.

  METHOD dates.

    DATA lv_today TYPE d VALUE '20260215'.

    cl_abap_unit_assert=>assert_equals( exp = `20260215`
                                        act = /z2ui5/cl_utk_var_store=>dynamic_value( dynamic = `TODAY` today = lv_today ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20260212`
                                        act = /z2ui5/cl_utk_var_store=>dynamic_value( dynamic = `today-3` today = lv_today ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20260222`
                                        act = /z2ui5/cl_utk_var_store=>dynamic_value( dynamic = `TODAY+7` today = lv_today ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20260201`
                                        act = /z2ui5/cl_utk_var_store=>dynamic_value( dynamic = `MONTH_START` today = lv_today ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20260228`
                                        act = /z2ui5/cl_utk_var_store=>dynamic_value( dynamic = `MONTH_END` today = lv_today ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20260101`
                                        act = /z2ui5/cl_utk_var_store=>dynamic_value( dynamic = `PREV_MONTH_START` today = lv_today ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20260131`
                                        act = /z2ui5/cl_utk_var_store=>dynamic_value( dynamic = `PREV_MONTH_END` today = lv_today ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20260101`
                                        act = /z2ui5/cl_utk_var_store=>dynamic_value( dynamic = `YEAR_START` today = lv_today ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20261231`
                                        act = /z2ui5/cl_utk_var_store=>dynamic_value( dynamic = `YEAR_END` today = lv_today ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2026`
                                        act = /z2ui5/cl_utk_var_store=>dynamic_value( dynamic = `YEAR` today = lv_today ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2025`
                                        act = /z2ui5/cl_utk_var_store=>dynamic_value( dynamic = `YEAR-1` today = lv_today ) ).
    " the month end of December and the start of the month before January
    cl_abap_unit_assert=>assert_equals( exp = `20261231`
                                        act = /z2ui5/cl_utk_var_store=>dynamic_value( dynamic = `MONTH_END` today = '20261210' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20251201`
                                        act = /z2ui5/cl_utk_var_store=>dynamic_value( dynamic = `PREV_MONTH_START` today = '20260110' ) ).

  ENDMETHOD.

  METHOD unknown.

    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_var_store=>dynamic_value( `TOMORROW` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_var_store=>dynamic_value( `TODAY*2` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_var_store=>dynamic_value( `TODAY-X` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_var_store=>dynamic_value( `` ) ).

  ENDMETHOD.

  METHOD filter_by_field_and_block.

    DATA lt_value  TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA ls_value  LIKE LINE OF lt_value.
    DATA lt_filter TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA ls_filter LIKE LINE OF lt_filter.
    FIELD-SYMBOLS <temp1> LIKE LINE OF ls_filter-t_range.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp3> LIKE LINE OF ls_filter-t_range.
    DATA temp4 LIKE sy-tabix.

    ls_value-name = `P_CARRID`.
    ls_value-kind = /z2ui5/cl_utk_var_store=>cs_kind-parameter.
    ls_value-sign = `I`.
    ls_value-low  = `LH`.
    INSERT ls_value INTO TABLE lt_value.
    CLEAR ls_value.
    ls_value-name   = `S_CONNID`.
    ls_value-kind   = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    ls_value-sign   = `I`.
    ls_value-option = `EQ`.
    ls_value-low    = `0400`.
    INSERT ls_value INTO TABLE lt_value.
    ls_value-sign   = `E`.
    ls_value-option = `EQ`.
    ls_value-low    = `0401`.
    INSERT ls_value INTO TABLE lt_value.
    " an empty select-option: only the line without sign
    CLEAR ls_value.
    ls_value-name = `S_FLDATE`.
    ls_value-kind = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    INSERT ls_value INTO TABLE lt_value.
    " a further block
    CLEAR ls_value.
    ls_value-name   = `S_CONNID`.
    ls_value-sign   = `I`.
    ls_value-option = `EQ`.
    ls_value-low    = `0900`.
    ls_value-block  = 1.
    INSERT ls_value INTO TABLE lt_value.

    lt_filter = /z2ui5/cl_utk_var_store=>filter_of_values( lt_value ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_filter ) ).
    READ TABLE lt_filter INTO ls_filter WITH KEY name = `P_CARRID`.
    cl_abap_unit_assert=>assert_subrc( ).
    temp2 = sy-tabix.
    READ TABLE ls_filter-t_range INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `EQ`
                                        act = <temp1>-option ).
    READ TABLE lt_filter INTO ls_filter WITH KEY name = `S_CONNID`.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_filter-t_range ) ).

    lt_filter = /z2ui5/cl_utk_var_store=>filter_of_values( values = lt_value
                                                          block  = 1 ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_filter ) ).
    READ TABLE lt_filter INTO ls_filter INDEX 1.
    temp4 = sy-tabix.
    READ TABLE ls_filter-t_range INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0900`
                                        act = <temp3>-low ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_screen DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_t_range TYPE RANGE OF i.
    DATA p_carrid TYPE c LENGTH 3.
    DATA p_date   TYPE d.
    DATA s_connid TYPE ty_t_range.

ENDCLASS.


CLASS ltcl_screen IMPLEMENTATION.
ENDCLASS.


CLASS ltcl_object DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS values_read FOR TESTING.
    METHODS values_read_empty_range FOR TESTING.
    METHODS values_written FOR TESTING.
    METHODS values_clear_range FOR TESTING.
    METHODS values_dynamic FOR TESTING.
    METHODS values_left_out FOR TESTING.
    METHODS round_trip FOR TESTING.

ENDCLASS.


CLASS ltcl_object IMPLEMENTATION.

  METHOD values_read.

    DATA lo_screen TYPE REF TO ltcl_screen.
    DATA temp5 TYPE ltcl_screen=>ty_t_range.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp7 TYPE string_table.
    DATA lt_value TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_value.
    DATA temp10 LIKE sy-tabix.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_value.
    DATA temp12 LIKE sy-tabix.
    FIELD-SYMBOLS <temp13> LIKE LINE OF lt_value.
    DATA temp14 LIKE sy-tabix.
    FIELD-SYMBOLS <temp15> LIKE LINE OF lt_value.
    DATA temp16 LIKE sy-tabix.
    FIELD-SYMBOLS <temp17> LIKE LINE OF lt_value.
    DATA temp18 LIKE sy-tabix.
    FIELD-SYMBOLS <temp19> LIKE LINE OF lt_value.
    DATA temp20 LIKE sy-tabix.
    FIELD-SYMBOLS <temp21> LIKE LINE OF lt_value.
    DATA temp22 LIKE sy-tabix.
    CREATE OBJECT lo_screen TYPE ltcl_screen.
    lo_screen->p_carrid = `LH`.
    CLEAR temp5.
    CLEAR temp6.
    temp6-sign = `I`.
    temp6-option = `BT`.
    temp6-low = 400.
    temp6-high = 500.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp6.
    temp6-sign = `E`.
    temp6-option = `EQ`.
    temp6-low = 450.
    INSERT temp6 INTO TABLE temp5.
    lo_screen->s_connid = temp5.

    CLEAR temp7.
    INSERT `P_CARRID` INTO TABLE temp7.
    INSERT `S_CONNID` INTO TABLE temp7.
    INSERT `P_UNKNOWN` INTO TABLE temp7.
    lt_value = /z2ui5/cl_utk_var_store=>values_of_object(
                         app   = lo_screen
                         names = temp7 ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_value ) ).
    temp10 = sy-tabix.
    READ TABLE lt_value INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_var_store=>cs_kind-parameter
                                        act = <temp9>-kind ).
    temp12 = sy-tabix.
    READ TABLE lt_value INDEX 1 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `LH`
                                        act = <temp11>-low ).
    temp14 = sy-tabix.
    READ TABLE lt_value INDEX 1 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp13>-sign ).
    temp16 = sy-tabix.
    READ TABLE lt_value INDEX 2 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_var_store=>cs_kind-select_option
                                        act = <temp15>-kind ).
    temp18 = sy-tabix.
    READ TABLE lt_value INDEX 2 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `BT`
                                        act = <temp17>-option ).
    temp20 = sy-tabix.
    READ TABLE lt_value INDEX 2 ASSIGNING <temp19>.
    sy-tabix = temp20.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `500`
                                        act = condense( <temp19>-high ) ).
    temp22 = sy-tabix.
    READ TABLE lt_value INDEX 3 ASSIGNING <temp21>.
    sy-tabix = temp22.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `E`
                                        act = <temp21>-sign ).

  ENDMETHOD.

  METHOD values_read_empty_range.

    DATA lo_none TYPE REF TO ltcl_screen.

    " an empty select-option is one line without sign - loading it clears
    DATA temp23 TYPE string_table.
    DATA lt_value TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA temp1 TYPE REF TO ltcl_screen.
    FIELD-SYMBOLS <temp25> LIKE LINE OF lt_value.
    DATA temp26 LIKE sy-tabix.
    FIELD-SYMBOLS <temp27> LIKE LINE OF lt_value.
    DATA temp28 LIKE sy-tabix.
    DATA temp29 TYPE string_table.
    CLEAR temp23.
    INSERT `S_CONNID` INTO TABLE temp23.
    CREATE OBJECT temp1 TYPE ltcl_screen.
    lt_value = /z2ui5/cl_utk_var_store=>values_of_object( app   = temp1
                                                               names = temp23 ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_value ) ).
    temp26 = sy-tabix.
    READ TABLE lt_value INDEX 1 ASSIGNING <temp25>.
    sy-tabix = temp26.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `S_CONNID`
                                        act = <temp25>-name ).
    temp28 = sy-tabix.
    READ TABLE lt_value INDEX 1 ASSIGNING <temp27>.
    sy-tabix = temp28.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp27>-sign ).

    " no object, no values
    CLEAR temp29.
    INSERT `S_CONNID` INTO TABLE temp29.
    lt_value = /z2ui5/cl_utk_var_store=>values_of_object( app   = lo_none
                                                         names = temp29 ).
    cl_abap_unit_assert=>assert_initial( lt_value ).

  ENDMETHOD.

  METHOD values_written.

    DATA lo_screen TYPE REF TO ltcl_screen.
    DATA temp31 TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA temp32 LIKE LINE OF temp31.
    FIELD-SYMBOLS <temp33> LIKE LINE OF lo_screen->s_connid.
    DATA temp34 LIKE sy-tabix.
    FIELD-SYMBOLS <temp35> LIKE LINE OF lo_screen->s_connid.
    DATA temp36 LIKE sy-tabix.
    DATA temp37 TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA temp38 LIKE LINE OF temp37.
    FIELD-SYMBOLS <temp39> LIKE LINE OF lo_screen->s_connid.
    DATA temp40 LIKE sy-tabix.
    FIELD-SYMBOLS <temp41> LIKE LINE OF lo_screen->s_connid.
    DATA temp42 LIKE sy-tabix.
    CREATE OBJECT lo_screen TYPE ltcl_screen.
    CLEAR temp31.
    CLEAR temp32.
    temp32-name = `P_CARRID`.
    temp32-kind = `P`.
    temp32-low = `AA`.
    INSERT temp32 INTO TABLE temp31.
    CLEAR temp32.
    temp32-name = `S_CONNID`.
    temp32-kind = `S`.
    temp32-sign = `I`.
    temp32-option = `EQ`.
    temp32-low = `17`.
    INSERT temp32 INTO TABLE temp31.
    CLEAR temp32.
    temp32-name = `S_CONNID`.
    temp32-kind = `S`.
    temp32-sign = `I`.
    temp32-option = `BT`.
    temp32-low = `20`.
    temp32-high = `30`.
    INSERT temp32 INTO TABLE temp31.
    /z2ui5/cl_utk_var_store=>values_to_object(
        app    = lo_screen
        values = temp31 ).

    cl_abap_unit_assert=>assert_equals( exp = `AA`
                                        act = lo_screen->p_carrid ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_screen->s_connid ) ).
    temp34 = sy-tabix.
    READ TABLE lo_screen->s_connid INDEX 1 ASSIGNING <temp33>.
    sy-tabix = temp34.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 17
                                        act = <temp33>-low ).
    temp36 = sy-tabix.
    READ TABLE lo_screen->s_connid INDEX 2 ASSIGNING <temp35>.
    sy-tabix = temp36.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 30
                                        act = <temp35>-high ).

    " a parameter value for a select-option is one line I EQ
    CLEAR temp37.
    temp38-name = `S_CONNID`.
    temp38-kind = `P`.
    temp38-low = `99`.
    INSERT temp38 INTO TABLE temp37.
    /z2ui5/cl_utk_var_store=>values_to_object(
        app    = lo_screen
        values = temp37 ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lo_screen->s_connid ) ).
    temp40 = sy-tabix.
    READ TABLE lo_screen->s_connid INDEX 1 ASSIGNING <temp39>.
    sy-tabix = temp40.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `EQ`
                                        act = <temp39>-option ).
    temp42 = sy-tabix.
    READ TABLE lo_screen->s_connid INDEX 1 ASSIGNING <temp41>.
    sy-tabix = temp42.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 99
                                        act = <temp41>-low ).

  ENDMETHOD.

  METHOD values_clear_range.

    DATA lo_screen TYPE REF TO ltcl_screen.
    DATA temp43 TYPE ltcl_screen=>ty_t_range.
    DATA temp44 LIKE LINE OF temp43.
    DATA temp45 TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA temp46 LIKE LINE OF temp45.
    CREATE OBJECT lo_screen TYPE ltcl_screen.
    CLEAR temp43.
    temp44-sign = `I`.
    temp44-option = `EQ`.
    temp44-low = 1.
    INSERT temp44 INTO TABLE temp43.
    lo_screen->s_connid = temp43.
    lo_screen->p_carrid = `LH`.

    CLEAR temp45.
    temp46-name = `S_CONNID`.
    temp46-kind = `S`.
    INSERT temp46 INTO TABLE temp45.
    temp46-name = `P_CARRID`.
    temp46-kind = `S`.
    INSERT temp46 INTO TABLE temp45.
    /z2ui5/cl_utk_var_store=>values_to_object(
        app    = lo_screen
        values = temp45 ).

    cl_abap_unit_assert=>assert_initial( lo_screen->s_connid ).
    " a line without sign for a field that is no table changes nothing
    cl_abap_unit_assert=>assert_equals( exp = `LH`
                                        act = lo_screen->p_carrid ).

  ENDMETHOD.

  METHOD values_dynamic.

    DATA lv_today TYPE d VALUE '20260315'.
    DATA lv_exp   TYPE d VALUE '20260301'.

    DATA lo_screen TYPE REF TO ltcl_screen.
    DATA temp47 TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA temp48 LIKE LINE OF temp47.
    CREATE OBJECT lo_screen TYPE ltcl_screen.
    CLEAR temp47.
    temp48-name = `P_DATE`.
    temp48-kind = `P`.
    temp48-low = `19990101`.
    temp48-dynamic = /z2ui5/cl_utk_var_store=>cs_dynamic-month_start.
    INSERT temp48 INTO TABLE temp47.
    /z2ui5/cl_utk_var_store=>values_to_object(
        app    = lo_screen
        today  = lv_today
        values = temp47 ).

    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = lo_screen->p_date ).

  ENDMETHOD.

  METHOD values_left_out.

    DATA lo_none TYPE REF TO ltcl_screen.

    " an attribute that is gone and a value that does not convert are left out
    DATA lo_screen TYPE REF TO ltcl_screen.
    DATA temp49 TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA temp50 LIKE LINE OF temp49.
    DATA temp51 TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA temp52 LIKE LINE OF temp51.
    CREATE OBJECT lo_screen TYPE ltcl_screen.
    CLEAR temp49.
    CLEAR temp50.
    temp50-name = `P_GONE`.
    temp50-kind = `P`.
    temp50-low = `X`.
    INSERT temp50 INTO TABLE temp49.
    CLEAR temp50.
    temp50-name = `S_CONNID`.
    temp50-kind = `S`.
    temp50-sign = `I`.
    temp50-option = `EQ`.
    temp50-low = `no number`.
    INSERT temp50 INTO TABLE temp49.
    CLEAR temp50.
    temp50-name = `P_CARRID`.
    temp50-kind = `P`.
    temp50-low = `UA`.
    INSERT temp50 INTO TABLE temp49.
    /z2ui5/cl_utk_var_store=>values_to_object(
        app    = lo_screen
        values = temp49 ).

    cl_abap_unit_assert=>assert_initial( lo_screen->s_connid ).
    cl_abap_unit_assert=>assert_equals( exp = `UA`
                                        act = lo_screen->p_carrid ).

    " no object: nothing happens
    CLEAR temp51.
    temp52-name = `P_CARRID`.
    temp52-kind = `P`.
    temp52-low = `UA`.
    INSERT temp52 INTO TABLE temp51.
    /z2ui5/cl_utk_var_store=>values_to_object( app    = lo_none
                                              values = temp51 ).

  ENDMETHOD.

  METHOD round_trip.

    DATA temp53 TYPE string_table.
    DATA lt_name LIKE temp53.
    DATA lo_from TYPE REF TO ltcl_screen.
    DATA temp55 TYPE ltcl_screen=>ty_t_range.
    DATA temp56 LIKE LINE OF temp55.
    DATA lo_to TYPE REF TO ltcl_screen.
    DATA temp57 TYPE ltcl_screen=>ty_t_range.
    DATA temp58 LIKE LINE OF temp57.
    CLEAR temp53.
    INSERT `P_CARRID` INTO TABLE temp53.
    INSERT `S_CONNID` INTO TABLE temp53.
    lt_name = temp53.
    CREATE OBJECT lo_from TYPE ltcl_screen.
    lo_from->p_carrid = `LH`.
    CLEAR temp55.
    temp56-sign = `I`.
    temp56-option = `BT`.
    temp56-low = 400.
    temp56-high = 500.
    INSERT temp56 INTO TABLE temp55.
    lo_from->s_connid = temp55.

    CREATE OBJECT lo_to TYPE ltcl_screen.
    CLEAR temp57.
    temp58-sign = `I`.
    temp58-option = `EQ`.
    temp58-low = 1.
    INSERT temp58 INTO TABLE temp57.
    lo_to->s_connid = temp57.
    /z2ui5/cl_utk_var_store=>values_to_object( app    = lo_to
                                              values = /z2ui5/cl_utk_var_store=>values_of_object( app   = lo_from
                                                                                               names = lt_name ) ).

    cl_abap_unit_assert=>assert_equals( exp = lo_from->p_carrid
                                        act = lo_to->p_carrid ).
    cl_abap_unit_assert=>assert_equals( exp = lo_from->s_connid
                                        act = lo_to->s_connid ).

  ENDMETHOD.

ENDCLASS.
