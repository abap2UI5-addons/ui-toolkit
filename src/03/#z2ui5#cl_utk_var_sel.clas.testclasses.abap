" z2ui5_cl_utk_var_sel - the selection framework. ltcl_db writes Z2UI5_UTK1
" (a selection key, a variant of the test source); every row of the test
" goes in teardown
CLASS ltd_source DEFINITION FINAL FOR TESTING.
  PUBLIC SECTION.
    INTERFACES /z2ui5/if_utk_var_source.
    DATA ms_selection TYPE /z2ui5/if_utk_var_source=>ty_s_selection.
ENDCLASS.


CLASS ltd_source IMPLEMENTATION.

  METHOD /z2ui5/if_utk_var_source~fields.
    DATA temp1 TYPE /z2ui5/if_utk_var_source=>ty_t_field.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    CLEAR temp2.
    temp2-name = `CARRID`.
    temp2-kind = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-name = `FLDATE`.
    temp2-kind = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    temp2-is_date = abap_true.
    INSERT temp2 INTO TABLE temp1.
    result = temp1.
  ENDMETHOD.

  METHOD /z2ui5/if_utk_var_source~read.
    " answers with the number of restricted fields - and keeps what it was asked
    ms_selection = selection.
    result-count = lines( selection-filter ).
  ENDMETHOD.

ENDCLASS.


CLASS ltcl_selection DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS main_filter_and_blocks FOR TESTING.
    METHODS added_filter_and_max_rows FOR TESTING.

ENDCLASS.


CLASS ltcl_selection IMPLEMENTATION.

  METHOD main_filter_and_blocks.

    DATA lt_value     TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA ls_value     LIKE LINE OF lt_value.
    DATA ls_selection TYPE /z2ui5/if_utk_var_source=>ty_s_selection.
    FIELD-SYMBOLS <temp3> LIKE LINE OF ls_selection-filter.
    DATA temp4 LIKE sy-tabix.
    FIELD-SYMBOLS <temp1> LIKE LINE OF <temp3>-t_range.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp5> LIKE LINE OF ls_selection-blocks.
    DATA temp6 LIKE sy-tabix.
    FIELD-SYMBOLS <temp7> LIKE LINE OF ls_selection-blocks.
    DATA temp8 LIKE sy-tabix.
    FIELD-SYMBOLS <temp4> LIKE LINE OF <temp7>-filter.
    DATA temp5 LIKE sy-tabix.
    FIELD-SYMBOLS <temp2> LIKE LINE OF <temp4>-t_range.
    DATA temp3 LIKE sy-tabix.
    FIELD-SYMBOLS <temp9> LIKE LINE OF ls_selection-blocks.
    DATA temp10 LIKE sy-tabix.
    FIELD-SYMBOLS <temp6> LIKE LINE OF <temp9>-filter.
    DATA temp7 LIKE sy-tabix.
    FIELD-SYMBOLS <temp8> LIKE LINE OF <temp6>-t_range.
    DATA temp9 LIKE sy-tabix.

    ls_value-name   = `CARRID`.
    ls_value-sign   = `I`.
    ls_value-option = `EQ`.
    ls_value-low    = `LH`.
    INSERT ls_value INTO TABLE lt_value.
    ls_value-low    = `AA`.
    ls_value-block  = 2.
    INSERT ls_value INTO TABLE lt_value.
    ls_value-low    = `UA`.
    ls_value-block  = 1.
    INSERT ls_value INTO TABLE lt_value.

    ls_selection = /z2ui5/cl_utk_var_sel=>selection_of_values( values     = lt_value
                                                             count_only = abap_true ).

    cl_abap_unit_assert=>assert_true( ls_selection-count_only ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_selection-filter ) ).
    temp4 = sy-tabix.
    READ TABLE ls_selection-filter INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp2 = sy-tabix.
    READ TABLE <temp3>-t_range INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `LH`
                                        act = <temp1>-low ).
    " the further blocks in their order
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_selection-blocks ) ).
    temp6 = sy-tabix.
    READ TABLE ls_selection-blocks INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = <temp5>-block ).
    temp8 = sy-tabix.
    READ TABLE ls_selection-blocks INDEX 1 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp5 = sy-tabix.
    READ TABLE <temp7>-filter INDEX 1 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp3 = sy-tabix.
    READ TABLE <temp4>-t_range INDEX 1 ASSIGNING <temp2>.
    sy-tabix = temp3.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `UA`
                                        act = <temp2>-low ).
    temp10 = sy-tabix.
    READ TABLE ls_selection-blocks INDEX 2 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp7 = sy-tabix.
    READ TABLE <temp9>-filter INDEX 1 ASSIGNING <temp6>.
    sy-tabix = temp7.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp9 = sy-tabix.
    READ TABLE <temp6>-t_range INDEX 1 ASSIGNING <temp8>.
    sy-tabix = temp9.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `AA`
                                        act = <temp8>-low ).

  ENDMETHOD.

  METHOD added_filter_and_max_rows.

    DATA lt_value     TYPE /z2ui5/cl_utk_var_store=>ty_t_value.
    DATA ls_value     LIKE LINE OF lt_value.
    DATA lt_filter    TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA ls_filter    LIKE LINE OF lt_filter.
    DATA ls_range     LIKE LINE OF ls_filter-t_range.
    DATA ls_selection TYPE /z2ui5/if_utk_var_source=>ty_s_selection.
    FIELD-SYMBOLS <temp11> LIKE LINE OF ls_selection-filter.
    DATA temp12 LIKE sy-tabix.
    FIELD-SYMBOLS <temp8> LIKE LINE OF <temp11>-t_range.
    DATA temp9 LIKE sy-tabix.
    FIELD-SYMBOLS <temp13> LIKE LINE OF ls_selection-filter.
    DATA temp14 LIKE sy-tabix.
    FIELD-SYMBOLS <temp10> LIKE LINE OF <temp13>-t_range.
    DATA temp11 LIKE sy-tabix.

    ls_value-name   = `CARRID`.
    ls_value-sign   = `I`.
    ls_value-option = `EQ`.
    ls_value-low    = `LH`.
    INSERT ls_value INTO TABLE lt_value.

    ls_filter-name = `CARRID`.
    ls_range-sign   = `I`.
    ls_range-option = `CP`.
    ls_range-low    = `L*`.
    INSERT ls_range INTO TABLE ls_filter-t_range.
    INSERT ls_filter INTO TABLE lt_filter.

    ls_selection = /z2ui5/cl_utk_var_sel=>selection_of_values( values   = lt_value
                                                             filter   = lt_filter
                                                             max_rows = 5 ).

    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = ls_selection-max_rows ).
    " the added filter is an entry of its own after the variant's - both apply
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_selection-filter ) ).
    temp12 = sy-tabix.
    READ TABLE ls_selection-filter INDEX 1 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp9 = sy-tabix.
    READ TABLE <temp11>-t_range INDEX 1 ASSIGNING <temp8>.
    sy-tabix = temp9.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `LH`
                                        act = <temp8>-low ).
    temp14 = sy-tabix.
    READ TABLE ls_selection-filter INDEX 2 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp11 = sy-tabix.
    READ TABLE <temp13>-t_range INDEX 1 ASSIGNING <temp10>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `L*`
                                        act = <temp10>-low ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_db DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL DANGEROUS.

  PRIVATE SECTION.
    CONSTANTS cv_key TYPE string VALUE `LTCL_UTK_SEL`.

    DATA mo_source TYPE REF TO ltd_source.

    METHODS setup.
    METHODS teardown.
    METHODS cleanup.

    METHODS keys_save_read_delete FOR TESTING.
    METHODS key_not_a_layout FOR TESTING.
    METHODS run_with_variant FOR TESTING.
    METHODS unknown_variant_raises FOR TESTING.
    METHODS unknown_key_raises FOR TESTING.
    METHODS unknown_class_raises FOR TESTING.
    METHODS run_with_filter FOR TESTING.

ENDCLASS.


CLASS ltcl_db IMPLEMENTATION.

  METHOD setup.
    CREATE OBJECT mo_source.
    cleanup( ).
  ENDMETHOD.

  METHOD teardown.
    cleanup( ).
  ENDMETHOD.

  METHOD cleanup.

    DATA lv_key TYPE /z2ui5/utk1-layout.
    DATA lv_app TYPE /z2ui5/utk1-handle01.

    lv_key = cv_key.
    lv_app = to_upper( /z2ui5/cl_utk_var_sel=>app_of_source( mo_source ) ).
    DELETE FROM /z2ui5/utk1 WHERE layout = lv_key ##SUBRC_OK.
    DELETE FROM /z2ui5/utk1 WHERE handle01 = lv_app ##SUBRC_OK.
    COMMIT WORK.

  ENDMETHOD.

  METHOD keys_save_read_delete.

    DATA ls_key  TYPE /z2ui5/cl_utk_var_sel=>ty_s_key.
    DATA ls_read TYPE /z2ui5/cl_utk_var_sel=>ty_s_key.
    DATA lt_keys TYPE /z2ui5/cl_utk_var_sel=>ty_t_key.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 LIKE sy-subrc.

    ls_key-key     = cv_key.
    ls_key-source  = `ZCL_SOME_SOURCE`.
    ls_key-variant = `V1`.
    ls_key-text    = `first`.
    /z2ui5/cl_utk_var_sel=>save( ls_key ).

    ls_read = /z2ui5/cl_utk_var_sel=>read( to_lower( cv_key ) ).
    cl_abap_unit_assert=>assert_equals( exp = cv_key
                                        act = ls_read-key ).
    cl_abap_unit_assert=>assert_equals( exp = `ZCL_SOME_SOURCE`
                                        act = ls_read-source ).
    cl_abap_unit_assert=>assert_equals( exp = `V1`
                                        act = ls_read-variant ).
    lt_keys = /z2ui5/cl_utk_var_sel=>keys( ).
    READ TABLE lt_keys WITH KEY key = cv_key TRANSPORTING NO FIELDS.
    temp2 = sy-subrc.
    temp1 = boolc( temp2 = 0 ).
    cl_abap_unit_assert=>assert_true( temp1 ).

    " saved again: replaced, not a second key
    ls_key-variant = `V2`.
    /z2ui5/cl_utk_var_sel=>save( ls_key ).
    ls_read = /z2ui5/cl_utk_var_sel=>read( cv_key ).
    cl_abap_unit_assert=>assert_equals( exp = `V2`
                                        act = ls_read-variant ).

    /z2ui5/cl_utk_var_sel=>delete( cv_key ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_var_sel=>read( cv_key ) ).

  ENDMETHOD.

  METHOD key_not_a_layout.

    DATA ls_key  TYPE /z2ui5/cl_utk_var_sel=>ty_s_key.
    DATA lt_head TYPE /z2ui5/cl_utk_layo_db=>ty_t_head.
    DATA temp15 TYPE /z2ui5/cl_utk_layo_db=>ty_r_layout.
    DATA temp16 LIKE LINE OF temp15.

    ls_key-key    = cv_key.
    ls_key-source = `ZCL_SOME_SOURCE`.
    /z2ui5/cl_utk_var_sel=>save( ls_key ).

    " a selection key is no layout - a selection of layouts leaves it out
    CLEAR temp15.
    temp16-sign = `I`.
    temp16-option = `EQ`.
    temp16-low = cv_key.
    INSERT temp16 INTO TABLE temp15.
    lt_head = /z2ui5/cl_utk_layo_db=>select(
        layout = temp15 ).
    cl_abap_unit_assert=>assert_initial( lt_head ).

  ENDMETHOD.

  METHOD run_with_variant.

    DATA ls_variant TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.
    DATA ls_value   LIKE LINE OF ls_variant-values.
    DATA ls_data    TYPE /z2ui5/if_utk_var_source=>ty_s_data.
    DATA ls_filter  LIKE LINE OF mo_source->ms_selection-filter.
    FIELD-SYMBOLS <temp17> LIKE LINE OF ls_filter-t_range.
    DATA temp18 LIKE sy-tabix.

    ls_variant-name   = `LTCL`.
    ls_variant-shared = abap_true.
    ls_value-name   = `CARRID`.
    ls_value-kind   = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    ls_value-sign   = `I`.
    ls_value-option = `EQ`.
    ls_value-low    = `LH`.
    INSERT ls_value INTO TABLE ls_variant-values.
    CLEAR ls_value.
    ls_value-name    = `FLDATE`.
    ls_value-kind    = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    ls_value-sign    = `I`.
    ls_value-option  = `EQ`.
    ls_value-dynamic = `TODAY-1`.
    INSERT ls_value INTO TABLE ls_variant-values.
    /z2ui5/cl_utk_var_store=>factory( )->save( app     = /z2ui5/cl_utk_var_sel=>app_of_source( mo_source )
                                             variant = ls_variant ).

    ls_data = /z2ui5/cl_utk_var_sel=>run_variant( source  = mo_source
                                                 variant = `LTCL`
                                                 today   = '20260215' ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = ls_data-count ).
    READ TABLE mo_source->ms_selection-filter INTO ls_filter WITH KEY name = `FLDATE`.
    cl_abap_unit_assert=>assert_subrc( ).
    temp18 = sy-tabix.
    READ TABLE ls_filter-t_range INDEX 1 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `20260214`
                                        act = <temp17>-low ).

    " no variant: no restriction
    ls_data = /z2ui5/cl_utk_var_sel=>run_variant( mo_source ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = ls_data-count ).

  ENDMETHOD.

  METHOD unknown_variant_raises.

    TRY.
        /z2ui5/cl_utk_var_sel=>run_variant( source  = mo_source
                                           variant = `NONE` ).
        cl_abap_unit_assert=>fail( `a variant that does not exist was run` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
        " refused, as it should be
    ENDTRY.

  ENDMETHOD.

  METHOD unknown_key_raises.

    TRY.
        /z2ui5/cl_utk_var_sel=>run( `LTCL_UTK_SEL_NONE` ).
        cl_abap_unit_assert=>fail( `a key that does not exist was run` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
        " refused, as it should be
    ENDTRY.

  ENDMETHOD.

  METHOD unknown_class_raises.

    TRY.
        /z2ui5/cl_utk_var_sel=>source_of_class( `ZCL_UTK_NO_SUCH_SOURCE` ).
        cl_abap_unit_assert=>fail( `a class that does not exist was created` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
        " refused, as it should be
    ENDTRY.

  ENDMETHOD.

  METHOD run_with_filter.

    DATA lt_filter TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA ls_filter LIKE LINE OF lt_filter.
    DATA ls_data   TYPE /z2ui5/if_utk_var_source=>ty_s_data.

    ls_filter-name = `CARRID`.
    INSERT ls_filter INTO TABLE lt_filter.

    " no variant - only the filter of the caller, and the limit
    ls_data = /z2ui5/cl_utk_var_sel=>run_variant( source   = mo_source
                                                 filter   = lt_filter
                                                 max_rows = 3 ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = ls_data-count ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = mo_source->ms_selection-max_rows ).

  ENDMETHOD.

ENDCLASS.
