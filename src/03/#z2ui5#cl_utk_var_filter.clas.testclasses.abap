" the labels of the select-options - no client and no database
CLASS ltcl_label DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_sel,
        jobname TYPE string,
        user    TYPE string,
      END OF ty_s_sel.

    METHODS filter
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.

    METHODS name_without_label FOR TESTING.
    METHODS label_of_caller FOR TESTING.
    METHODS case_does_not_matter FOR TESTING.
    METHODS unknown_and_empty_ignored FOR TESTING.
    METHODS later_label_replaces FOR TESTING.
    METHODS filter_keeps_names FOR TESTING.
    METHODS no_data_element_no_label FOR TESTING.

ENDCLASS.


CLASS ltcl_label IMPLEMENTATION.

  METHOD filter.

    DATA temp1 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2-name = `JOBNAME`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `USER`.
    INSERT temp2 INTO TABLE temp1.
    result = temp1.

  ENDMETHOD.

  METHOD name_without_label.

    DATA lo_cut TYPE REF TO /z2ui5/cl_utk_var_filter.
    lo_cut = /z2ui5/cl_utk_var_filter=>factory_by_filter( filter( ) ).

    cl_abap_unit_assert=>assert_equals( exp = `JOBNAME`
                                        act = lo_cut->label( `JOBNAME` ) ).
    " a field the selection has not: its name as given
    cl_abap_unit_assert=>assert_equals( exp = `Other`
                                        act = lo_cut->label( `Other` ) ).

  ENDMETHOD.

  METHOD label_of_caller.

    DATA temp3 TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA temp4 LIKE LINE OF temp3.
    DATA lo_cut TYPE REF TO /z2ui5/cl_utk_var_filter.
    CLEAR temp3.
    temp4-name = `JOBNAME`.
    temp4-label = `Job Name`.
    INSERT temp4 INTO TABLE temp3.
    lo_cut = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = temp3 ).

    cl_abap_unit_assert=>assert_equals( exp = `Job Name`
                                        act = lo_cut->label( `JOBNAME` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `USER`
                                        act = lo_cut->label( `USER` ) ).

  ENDMETHOD.

  METHOD case_does_not_matter.

    DATA temp5 TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA temp6 LIKE LINE OF temp5.
    DATA lo_cut TYPE REF TO /z2ui5/cl_utk_var_filter.
    CLEAR temp5.
    temp6-name = `user`.
    temp6-label = `User`.
    INSERT temp6 INTO TABLE temp5.
    lo_cut = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = temp5 ).

    cl_abap_unit_assert=>assert_equals( exp = `User`
                                        act = lo_cut->label( `User` ) ).

  ENDMETHOD.

  METHOD unknown_and_empty_ignored.

    DATA temp7 TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA temp8 LIKE LINE OF temp7.
    DATA lo_cut TYPE REF TO /z2ui5/cl_utk_var_filter.
    DATA temp9 TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA temp10 LIKE LINE OF temp9.
    CLEAR temp7.
    temp8-name = `JOBNAME`.
    temp8-label = `Job Name`.
    INSERT temp8 INTO TABLE temp7.
    lo_cut = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = temp7 ).

    CLEAR temp9.
    temp10-name = `NO_FIELD`.
    temp10-label = `Nothing`.
    INSERT temp10 INTO TABLE temp9.
    temp10-name = `JOBNAME`.
    temp10-label = ``.
    INSERT temp10 INTO TABLE temp9.
    lo_cut->set_labels( temp9 ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_cut->mt_component ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Job Name`
                                        act = lo_cut->label( `JOBNAME` ) ).

  ENDMETHOD.

  METHOD later_label_replaces.

    DATA temp11 TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA temp12 LIKE LINE OF temp11.
    DATA lo_cut TYPE REF TO /z2ui5/cl_utk_var_filter.
    DATA temp13 TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA temp14 LIKE LINE OF temp13.
    CLEAR temp11.
    temp12-name = `JOBNAME`.
    temp12-label = `Job`.
    INSERT temp12 INTO TABLE temp11.
    lo_cut = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = temp11 ).

    CLEAR temp13.
    temp14-name = `JOBNAME`.
    temp14-label = `Job Name`.
    INSERT temp14 INTO TABLE temp13.
    lo_cut->set_labels( temp13 ).

    cl_abap_unit_assert=>assert_equals( exp = `Job Name`
                                        act = lo_cut->label( `JOBNAME` ) ).

  ENDMETHOD.

  METHOD filter_keeps_names.

    " what a variant stores and the WHERE clause reads is untouched
    DATA temp15 TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA temp16 LIKE LINE OF temp15.
    DATA lo_cut TYPE REF TO /z2ui5/cl_utk_var_filter.
    CLEAR temp15.
    temp16-name = `JOBNAME`.
    temp16-label = `Job Name`.
    INSERT temp16 INTO TABLE temp15.
    lo_cut = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = temp15 ).

    cl_abap_unit_assert=>assert_equals( exp = filter( )
                                        act = lo_cut->result( )-t_filter ).

  ENDMETHOD.

  METHOD no_data_element_no_label.

    DATA ls_sel TYPE ty_s_sel.

    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_var_filter=>labels_by_data( ls_sel ) ).

  ENDMETHOD.

ENDCLASS.

" the texts of the select-options - no client, no database
CLASS ltcl_texts DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS english_without_texts FOR TESTING.
    METHODS texts_completed FOR TESTING.
    METHODS range_texts_kept FOR TESTING.
ENDCLASS.


CLASS ltcl_texts IMPLEMENTATION.

  METHOD english_without_texts.

    DATA temp17 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp18 LIKE LINE OF temp17.
    DATA lo_filter TYPE REF TO /z2ui5/cl_utk_var_filter.
    CLEAR temp17.
    temp18-name = `MATNR`.
    INSERT temp18 INTO TABLE temp17.
    lo_filter = /z2ui5/cl_utk_var_filter=>factory_by_filter( temp17 ).

    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_var_filter=>default_texts( )
                                        act = lo_filter->ms_texts ).
    cl_abap_unit_assert=>assert_initial( lo_filter->ms_texts-title ).

  ENDMETHOD.

  METHOD texts_completed.

    DATA temp19 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp20 LIKE LINE OF temp19.
    DATA temp1 TYPE /z2ui5/cl_utk_var_filter=>ty_s_texts.
    DATA lo_filter TYPE REF TO /z2ui5/cl_utk_var_filter.
    CLEAR temp19.
    temp20-name = `MATNR`.
    INSERT temp20 INTO TABLE temp19.
    CLEAR temp1.
    temp1-title = `Selection`.
    temp1-clear = `Reset`.
    lo_filter = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                          val   = temp19
                          texts = temp1 ).

    cl_abap_unit_assert=>assert_equals( exp = `Selection`
                                        act = lo_filter->ms_texts-title ).
    cl_abap_unit_assert=>assert_equals( exp = `Reset`
                                        act = lo_filter->ms_texts-clear ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_var_filter=>default_texts( )-select
                                        act = lo_filter->ms_texts-select ).

  ENDMETHOD.

  METHOD range_texts_kept.

    DATA temp21 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp22 LIKE LINE OF temp21.
    DATA temp2 TYPE /z2ui5/cl_utk_pop_range=>ty_s_texts.
    DATA lo_filter TYPE REF TO /z2ui5/cl_utk_var_filter.
    CLEAR temp21.
    temp22-name = `MATNR`.
    INSERT temp22 INTO TABLE temp21.
    CLEAR temp2.
    temp2-ok = `Weiter`.
    lo_filter = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                          val         = temp21
                          range_texts = temp2 ).

    cl_abap_unit_assert=>assert_equals( exp = `Weiter`
                                        act = lo_filter->ms_range_texts-ok ).

  ENDMETHOD.

ENDCLASS.

" the values of the fields read and set by the app - no client, no database
CLASS ltcl_values DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS cut
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_var_filter.

    METHODS range_as_given FOR TESTING.
    METHODS range_upper FOR TESTING.
    METHODS range_unknown_empty FOR TESTING.
    METHODS set_value_eq FOR TESTING.
    METHODS set_value_pattern FOR TESTING.
    METHODS set_value_empty_ignored FOR TESTING.
    METHODS is_empty FOR TESTING.
ENDCLASS.


CLASS ltcl_values IMPLEMENTATION.

  METHOD cut.

    DATA temp23 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp24 LIKE LINE OF temp23.
    DATA temp3 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp4 LIKE LINE OF temp3.
    CLEAR temp23.
    CLEAR temp24.
    temp24-name = `MATNR`.
    CLEAR temp3.
    temp4-sign = `I`.
    temp4-option = `EQ`.
    temp4-low = ` ab1 `.
    INSERT temp4 INTO TABLE temp3.
    temp24-t_range = temp3.
    INSERT temp24 INTO TABLE temp23.
    CLEAR temp24.
    temp24-name = `WERKS`.
    INSERT temp24 INTO TABLE temp23.
    result = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                 temp23 ).

  ENDMETHOD.

  METHOD range_as_given.

    DATA temp25 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp26 LIKE LINE OF temp25.
    CLEAR temp25.
    temp26-sign = `I`.
    temp26-option = `EQ`.
    temp26-low = ` ab1 `.
    INSERT temp26 INTO TABLE temp25.
    cl_abap_unit_assert=>assert_equals( exp = temp25
                                        act = cut( )->range( `matnr` ) ).

  ENDMETHOD.

  METHOD range_upper.

    DATA temp27 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp28 LIKE LINE OF temp27.
    CLEAR temp27.
    temp28-sign = `I`.
    temp28-option = `EQ`.
    temp28-low = `AB1`.
    INSERT temp28 INTO TABLE temp27.
    cl_abap_unit_assert=>assert_equals( exp = temp27
                                        act = cut( )->range( name  = `MATNR`
                                                             upper = abap_true ) ).

  ENDMETHOD.

  METHOD range_unknown_empty.

    cl_abap_unit_assert=>assert_initial( cut( )->range( `WERKS` ) ).
    cl_abap_unit_assert=>assert_initial( cut( )->range( `NO_FIELD` ) ).

  ENDMETHOD.

  METHOD set_value_eq.

    DATA lo_cut TYPE REF TO /z2ui5/cl_utk_var_filter.
    DATA temp29 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp30 LIKE LINE OF temp29.
    DATA ls_filter TYPE /z2ui5/cl_utk_util_context=>ty_s_filter_multi.
    lo_cut = cut( ).

    lo_cut->set_value( name  = `werks`
                       val   = ` 1000 `
                       upper = abap_true ).

    CLEAR temp29.
    temp30-sign = `I`.
    temp30-option = `EQ`.
    temp30-low = `1000`.
    INSERT temp30 INTO TABLE temp29.
    cl_abap_unit_assert=>assert_equals( exp = temp29
                                        act = lo_cut->range( `WERKS` ) ).
    READ TABLE lo_cut->ms_result-t_filter INTO ls_filter WITH KEY name = `WERKS`.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_filter-t_token ) ).

  ENDMETHOD.

  METHOD set_value_pattern.

    DATA lo_cut TYPE REF TO /z2ui5/cl_utk_var_filter.
    DATA temp31 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp32 LIKE LINE OF temp31.
    DATA temp33 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp34 LIKE LINE OF temp33.
    lo_cut = cut( ).

    lo_cut->set_value( name  = `MATNR`
                       val   = `ab*`
                       upper = abap_true ).

    CLEAR temp31.
    temp32-sign = `I`.
    temp32-option = `CP`.
    temp32-low = `AB*`.
    INSERT temp32 INTO TABLE temp31.
    cl_abap_unit_assert=>assert_equals( exp = temp31
                                        act = lo_cut->range( `MATNR` ) ).

    lo_cut->set_value( name = `MATNR`
                       val  = `ab*` ).

    CLEAR temp33.
    temp34-sign = `I`.
    temp34-option = `CP`.
    temp34-low = `ab*`.
    INSERT temp34 INTO TABLE temp33.
    cl_abap_unit_assert=>assert_equals( exp = temp33
                                        act = lo_cut->range( `MATNR` ) ).

  ENDMETHOD.

  METHOD set_value_empty_ignored.

    DATA lo_cut TYPE REF TO /z2ui5/cl_utk_var_filter.
    lo_cut = cut( ).

    lo_cut->set_value( name = `MATNR`
                       val  = `  ` ).
    lo_cut->set_value( name = `NO_FIELD`
                       val  = `X` ).

    cl_abap_unit_assert=>assert_equals( exp = cut( )->ms_result
                                        act = lo_cut->ms_result ).

  ENDMETHOD.

  METHOD is_empty.

    DATA temp35 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp36 LIKE LINE OF temp35.
    DATA lo_cut TYPE REF TO /z2ui5/cl_utk_var_filter.
    CLEAR temp35.
    temp36-name = `MATNR`.
    INSERT temp36 INTO TABLE temp35.
    lo_cut = /z2ui5/cl_utk_var_filter=>factory_by_filter( temp35 ).

    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = lo_cut->is_empty( ) ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = cut( )->is_empty( ) ).

  ENDMETHOD.

ENDCLASS.

" the texts in a language - no client, no database
CLASS ltcl_language DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS german FOR TESTING.
    METHODS english_for_others FOR TESTING.
    METHODS set_language_keeps_title FOR TESTING.
ENDCLASS.


CLASS ltcl_language IMPLEMENTATION.

  METHOD german.

    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_var_filter=>texts_by_language( `DE` )
                                        act = /z2ui5/cl_utk_var_filter=>texts_by_language( `d` ) ).
    " assert_differs takes simple types only - compare one text, not the structure
    cl_abap_unit_assert=>assert_differs( exp = /z2ui5/cl_utk_var_filter=>default_texts( )-name
                                         act = /z2ui5/cl_utk_var_filter=>texts_by_language( `D` )-name ).
    cl_abap_unit_assert=>assert_differs( exp = /z2ui5/cl_utk_pop_range=>default_texts( )-title
                                         act = /z2ui5/cl_utk_pop_range=>texts_by_language( `DE` )-title ).

  ENDMETHOD.

  METHOD english_for_others.

    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_var_filter=>default_texts( )
                                        act = /z2ui5/cl_utk_var_filter=>texts_by_language( `E` ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_pop_range=>default_texts( )
                                        act = /z2ui5/cl_utk_pop_range=>texts_by_language( `FR` ) ).

  ENDMETHOD.

  METHOD set_language_keeps_title.

    DATA temp37 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp38 LIKE LINE OF temp37.
    DATA temp5 TYPE /z2ui5/cl_utk_var_filter=>ty_s_texts.
    DATA lo_filter TYPE REF TO /z2ui5/cl_utk_var_filter.
    CLEAR temp37.
    temp38-name = `MATNR`.
    INSERT temp38 INTO TABLE temp37.
    CLEAR temp5.
    temp5-title = `Material`.
    lo_filter = /z2ui5/cl_utk_var_filter=>factory_by_filter( val   = temp37
                                                                  texts = temp5 ).

    lo_filter->set_language( `DE` ).

    cl_abap_unit_assert=>assert_equals( exp = `Material`
                                        act = lo_filter->ms_texts-title ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_var_filter=>texts_by_language( `DE` )-load
                                        act = lo_filter->ms_texts-load ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_pop_range=>texts_by_language( `DE` )
                                        act = lo_filter->ms_range_texts ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_fields DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS fields_in_order_labelled FOR TESTING.
    METHODS english_title_by_default FOR TESTING.
    METHODS german_texts_and_title FOR TESTING.
    METHODS title_given_kept FOR TESTING.
ENDCLASS.


CLASS ltcl_fields IMPLEMENTATION.

  METHOD fields_in_order_labelled.

    DATA lt_field TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA ls_field LIKE LINE OF lt_field.
    DATA lo_filter TYPE REF TO /z2ui5/cl_utk_var_filter.
    DATA ls_filter LIKE LINE OF lo_filter->ms_result-t_filter.

    ls_field-name  = `PLANT`.
    ls_field-label = `Plant`.
    APPEND ls_field TO lt_field.
    ls_field-name  = `MATERIAL`.
    ls_field-label = ``.
    APPEND ls_field TO lt_field.

    lo_filter = /z2ui5/cl_utk_var_filter=>factory_by_fields( fields = lt_field
                                                            langu  = `E` ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_filter->ms_result-t_filter ) ).
    READ TABLE lo_filter->ms_result-t_filter INDEX 1 INTO ls_filter.
    cl_abap_unit_assert=>assert_equals( exp = `PLANT`
                                        act = ls_filter-name ).
    cl_abap_unit_assert=>assert_equals( exp = `Plant`
                                        act = lo_filter->label( `PLANT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `MATERIAL`
                                        act = lo_filter->label( `MATERIAL` ) ).
    " no app: no variants
    cl_abap_unit_assert=>assert_false( lo_filter->mv_check_variant ).

  ENDMETHOD.

  METHOD english_title_by_default.

    DATA lt_field TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA ls_field LIKE LINE OF lt_field.
    DATA lo_filter TYPE REF TO /z2ui5/cl_utk_var_filter.
    DATA ls_exp TYPE /z2ui5/cl_utk_var_filter=>ty_s_texts.

    ls_field-name = `PLANT`.
    APPEND ls_field TO lt_field.

    lo_filter = /z2ui5/cl_utk_var_filter=>factory_by_fields( fields = lt_field
                                                            langu  = `EN` ).

    ls_exp = /z2ui5/cl_utk_var_filter=>default_texts( ).
    ls_exp-title = `Selection`.
    cl_abap_unit_assert=>assert_equals( exp = ls_exp
                                        act = lo_filter->ms_texts ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_pop_range=>default_texts( )
                                        act = lo_filter->ms_range_texts ).

  ENDMETHOD.

  METHOD german_texts_and_title.

    DATA lt_field TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA ls_field LIKE LINE OF lt_field.
    DATA lo_filter TYPE REF TO /z2ui5/cl_utk_var_filter.
    DATA ls_exp TYPE /z2ui5/cl_utk_var_filter=>ty_s_texts.

    ls_field-name = `WERKS`.
    APPEND ls_field TO lt_field.

    lo_filter = /z2ui5/cl_utk_var_filter=>factory_by_fields( fields = lt_field
                                                            langu  = ` de` ).

    ls_exp = /z2ui5/cl_utk_var_filter=>texts_by_language( `D` ).
    ls_exp-title = `Selektion`.
    cl_abap_unit_assert=>assert_equals( exp = ls_exp
                                        act = lo_filter->ms_texts ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_pop_range=>texts_by_language( `D` )
                                        act = lo_filter->ms_range_texts ).

  ENDMETHOD.

  METHOD title_given_kept.

    DATA lt_field TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA ls_field LIKE LINE OF lt_field.
    DATA lo_filter TYPE REF TO /z2ui5/cl_utk_var_filter.

    ls_field-name = `PLANT`.
    APPEND ls_field TO lt_field.

    lo_filter = /z2ui5/cl_utk_var_filter=>factory_by_fields( fields = lt_field
                                                            langu  = `D`
                                                            title  = `Search` ).

    cl_abap_unit_assert=>assert_equals( exp = `Search`
                                        act = lo_filter->ms_texts-title ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_fields_app DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL DANGEROUS.

  PRIVATE SECTION.
    METHODS app_turns_on_variants FOR TESTING.
ENDCLASS.


CLASS ltcl_fields_app IMPLEMENTATION.

  METHOD app_turns_on_variants.

    DATA lt_field TYPE /z2ui5/cl_utk_var_filter=>ty_t_label.
    DATA ls_field LIKE LINE OF lt_field.
    DATA lo_filter TYPE REF TO /z2ui5/cl_utk_var_filter.

    ls_field-name = `PLANT`.
    APPEND ls_field TO lt_field.

    " reads the default variant of the user - none for this name
    lo_filter = /z2ui5/cl_utk_var_filter=>factory_by_fields( fields = lt_field
                                                            app    = `LTCL_FIELDS_APP_NO_VARIANT` ).

    cl_abap_unit_assert=>assert_true( lo_filter->mv_check_variant ).
    cl_abap_unit_assert=>assert_equals( exp = `LTCL_FIELDS_APP_NO_VARIANT`
                                        act = lo_filter->ms_variant-handle01 ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lo_filter->ms_result-t_filter ) ).

  ENDMETHOD.

ENDCLASS.
