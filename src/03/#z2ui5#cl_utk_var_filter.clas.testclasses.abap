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

    result = VALUE #( ( name = `JOBNAME` )
                      ( name = `USER` ) ).

  ENDMETHOD.

  METHOD name_without_label.

    DATA(lo_cut) = /z2ui5/cl_utk_var_filter=>factory_by_filter( filter( ) ).

    cl_abap_unit_assert=>assert_equals( exp = `JOBNAME`
                                        act = lo_cut->label( `JOBNAME` ) ).
    " a field the selection has not: its name as given
    cl_abap_unit_assert=>assert_equals( exp = `Other`
                                        act = lo_cut->label( `Other` ) ).

  ENDMETHOD.

  METHOD label_of_caller.

    DATA(lo_cut) = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = VALUE #( ( name = `JOBNAME` label = `Job Name` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `Job Name`
                                        act = lo_cut->label( `JOBNAME` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `USER`
                                        act = lo_cut->label( `USER` ) ).

  ENDMETHOD.

  METHOD case_does_not_matter.

    DATA(lo_cut) = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = VALUE #( ( name = `user` label = `User` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `User`
                                        act = lo_cut->label( `User` ) ).

  ENDMETHOD.

  METHOD unknown_and_empty_ignored.

    DATA(lo_cut) = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = VALUE #( ( name = `JOBNAME` label = `Job Name` ) ) ).

    lo_cut->set_labels( VALUE #( ( name = `NO_FIELD` label = `Nothing` )
                                 ( name = `JOBNAME`  label = `` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_cut->mt_component ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Job Name`
                                        act = lo_cut->label( `JOBNAME` ) ).

  ENDMETHOD.

  METHOD later_label_replaces.

    DATA(lo_cut) = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = VALUE #( ( name = `JOBNAME` label = `Job` ) ) ).

    lo_cut->set_labels( VALUE #( ( name = `JOBNAME` label = `Job Name` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `Job Name`
                                        act = lo_cut->label( `JOBNAME` ) ).

  ENDMETHOD.

  METHOD filter_keeps_names.

    " what a variant stores and the WHERE clause reads is untouched
    DATA(lo_cut) = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                       val     = filter( )
                       t_label = VALUE #( ( name = `JOBNAME` label = `Job Name` ) ) ).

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

    DATA(lo_filter) = /z2ui5/cl_utk_var_filter=>factory_by_filter( VALUE #( ( name = `MATNR` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_var_filter=>default_texts( )
                                        act = lo_filter->ms_texts ).
    cl_abap_unit_assert=>assert_initial( lo_filter->ms_texts-title ).

  ENDMETHOD.

  METHOD texts_completed.

    DATA(lo_filter) = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                          val   = VALUE #( ( name = `MATNR` ) )
                          texts = VALUE #( title = `Selection` clear = `Reset` ) ).

    cl_abap_unit_assert=>assert_equals( exp = `Selection`
                                        act = lo_filter->ms_texts-title ).
    cl_abap_unit_assert=>assert_equals( exp = `Reset`
                                        act = lo_filter->ms_texts-clear ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_var_filter=>default_texts( )-select
                                        act = lo_filter->ms_texts-select ).

  ENDMETHOD.

  METHOD range_texts_kept.

    DATA(lo_filter) = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                          val         = VALUE #( ( name = `MATNR` ) )
                          range_texts = VALUE #( ok = `Weiter` ) ).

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

    result = /z2ui5/cl_utk_var_filter=>factory_by_filter(
                 VALUE #( ( name = `MATNR` t_range = VALUE #( ( sign = `I` option = `EQ` low = ` ab1 ` ) ) )
                          ( name = `WERKS` ) ) ).

  ENDMETHOD.

  METHOD range_as_given.

    cl_abap_unit_assert=>assert_equals( exp = VALUE /z2ui5/cl_utk_util_context=>ty_t_range(
                                                  ( sign = `I` option = `EQ` low = ` ab1 ` ) )
                                        act = cut( )->range( `matnr` ) ).

  ENDMETHOD.

  METHOD range_upper.

    cl_abap_unit_assert=>assert_equals( exp = VALUE /z2ui5/cl_utk_util_context=>ty_t_range(
                                                  ( sign = `I` option = `EQ` low = `AB1` ) )
                                        act = cut( )->range( name  = `MATNR`
                                                             upper = abap_true ) ).

  ENDMETHOD.

  METHOD range_unknown_empty.

    cl_abap_unit_assert=>assert_initial( cut( )->range( `WERKS` ) ).
    cl_abap_unit_assert=>assert_initial( cut( )->range( `NO_FIELD` ) ).

  ENDMETHOD.

  METHOD set_value_eq.

    DATA(lo_cut) = cut( ).

    lo_cut->set_value( name  = `werks`
                       val   = ` 1000 `
                       upper = abap_true ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE /z2ui5/cl_utk_util_context=>ty_t_range(
                                                  ( sign = `I` option = `EQ` low = `1000` ) )
                                        act = lo_cut->range( `WERKS` ) ).
    READ TABLE lo_cut->ms_result-t_filter INTO DATA(ls_filter) WITH KEY name = `WERKS`.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_filter-t_token ) ).

  ENDMETHOD.

  METHOD set_value_pattern.

    DATA(lo_cut) = cut( ).

    lo_cut->set_value( name  = `MATNR`
                       val   = `ab*`
                       upper = abap_true ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE /z2ui5/cl_utk_util_context=>ty_t_range(
                                                  ( sign = `I` option = `CP` low = `AB*` ) )
                                        act = lo_cut->range( `MATNR` ) ).

    lo_cut->set_value( name = `MATNR`
                       val  = `ab*` ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE /z2ui5/cl_utk_util_context=>ty_t_range(
                                                  ( sign = `I` option = `CP` low = `ab*` ) )
                                        act = lo_cut->range( `MATNR` ) ).

  ENDMETHOD.

  METHOD set_value_empty_ignored.

    DATA(lo_cut) = cut( ).

    lo_cut->set_value( name = `MATNR`
                       val  = `  ` ).
    lo_cut->set_value( name = `NO_FIELD`
                       val  = `X` ).

    cl_abap_unit_assert=>assert_equals( exp = cut( )->ms_result
                                        act = lo_cut->ms_result ).

  ENDMETHOD.

  METHOD is_empty.

    DATA(lo_cut) = /z2ui5/cl_utk_var_filter=>factory_by_filter( VALUE #( ( name = `MATNR` ) ) ).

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

    DATA(lo_filter) = /z2ui5/cl_utk_var_filter=>factory_by_filter( val   = VALUE #( ( name = `MATNR` ) )
                                                                  texts = VALUE #( title = `Material` ) ).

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
