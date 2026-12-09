CLASS ltcl_width DEFINITION DEFERRED.
CLASS ltcl_fixed DEFINITION DEFERRED.
CLASS z2ui5_cl_utk_layo_pop DEFINITION LOCAL FRIENDS ltcl_width ltcl_fixed.

" the width a user types in the layout popup - check_width_unit( )
CLASS ltcl_width DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS bare_number_is_rem FOR TESTING.
    METHODS units_kept FOR TESTING.
    METHODS unit_case_and_blanks FOR TESTING.
    METHODS unknown_unit_is_rem FOR TESTING.
    METHODS no_number_is_empty FOR TESTING.
    METHODS decimal_and_digits FOR TESTING.

    METHODS assert_width
      IMPORTING
        !width TYPE clike
        !exp   TYPE clike.
ENDCLASS.


CLASS ltcl_width IMPLEMENTATION.

  METHOD assert_width.

    DATA lv_width TYPE z2ui5_cl_utk_layo_db=>ty_s_position-width.
    DATA lv_exp   TYPE z2ui5_cl_utk_layo_db=>ty_s_position-width.

    lv_width = width.
    lv_exp   = exp.
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = z2ui5_cl_utk_layo_pop=>check_width_unit( lv_width )
                                        msg = |{ width }| ).

  ENDMETHOD.

  METHOD bare_number_is_rem.

    assert_width( width = `10`
                  exp   = `10rem` ).
    assert_width( width = `12.5`
                  exp   = `12.5rem` ).

  ENDMETHOD.

  METHOD units_kept.

    assert_width( width = `10rem`
                  exp   = `10rem` ).
    assert_width( width = `120px`
                  exp   = `120px` ).
    assert_width( width = `25%`
                  exp   = `25%` ).
    assert_width( width = `8em`
                  exp   = `8em` ).
    assert_width( width = `7.5em`
                  exp   = `7.5em` ).

  ENDMETHOD.

  METHOD unit_case_and_blanks.

    assert_width( width = `100PX`
                  exp   = `100px` ).
    assert_width( width = `30 %`
                  exp   = `30%` ).
    assert_width( width = `12 Rem`
                  exp   = `12rem` ).

  ENDMETHOD.

  METHOD unknown_unit_is_rem.

    assert_width( width = `10pt`
                  exp   = `10rem` ).
    assert_width( width = `10vw`
                  exp   = `10rem` ).

  ENDMETHOD.

  METHOD no_number_is_empty.

    assert_width( width = `auto`
                  exp   = `` ).
    assert_width( width = `px`
                  exp   = `` ).
    assert_width( width = ``
                  exp   = `` ).

  ENDMETHOD.

  METHOD decimal_and_digits.

    " four digits and one decimal at most, as before
    assert_width( width = `12345`
                  exp   = `1234rem` ).
    assert_width( width = `12.55px`
                  exp   = `12.5px` ).

  ENDMETHOD.

ENDCLASS.

" the fixed columns of the app after the user changed the layout -
" keep_fixed( )
CLASS ltcl_fixed DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS none_fixed_unchanged FOR TESTING.
    METHODS fixed_stays_in_place FOR TESTING.
    METHODS fixed_stays_visible FOR TESTING.
    METHODS fixed_by_before_only FOR TESTING.

    "! columns A, B, C, D in this order with the sequence of their place
    METHODS columns
      IMPORTING
        fixed         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_layo_manager=>ty_t_positions.

    "! the field names of the columns in their order, e.g. `A B C`
    METHODS names
      IMPORTING
        !layout       TYPE z2ui5_cl_utk_layo_manager=>ty_t_positions
      RETURNING
        VALUE(result) TYPE string.

    METHODS set_sequence
      IMPORTING
        fname    TYPE string
        sequence TYPE i
      CHANGING
        !layout  TYPE z2ui5_cl_utk_layo_manager=>ty_t_positions.
ENDCLASS.


CLASS ltcl_fixed IMPLEMENTATION.

  METHOD columns.

    DATA ls_pos TYPE z2ui5_cl_utk_layo_manager=>ty_s_positions.
    DATA lt_name TYPE string_table.
    DATA lv_name TYPE string.

    SPLIT `A B C D` AT ` ` INTO TABLE lt_name.
    LOOP AT lt_name INTO lv_name.
      CLEAR ls_pos.
      ls_pos-fname    = lv_name.
      ls_pos-visible  = abap_true.
      ls_pos-sequence = sy-tabix.
      IF fixed CS lv_name.
        ls_pos-fixed = abap_true.
      ENDIF.
      INSERT ls_pos INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD names.

    DATA ls_pos LIKE LINE OF layout.

    LOOP AT layout INTO ls_pos.
      result = |{ result } { ls_pos-fname }|.
    ENDLOOP.
    result = condense( result ).

  ENDMETHOD.

  METHOD set_sequence.

    FIELD-SYMBOLS <pos> LIKE LINE OF layout.

    READ TABLE layout WITH KEY fname = fname ASSIGNING <pos>.
    cl_abap_unit_assert=>assert_subrc( ).
    <pos>-sequence = sequence.

  ENDMETHOD.

  METHOD none_fixed_unchanged.

    DATA lt_layout TYPE z2ui5_cl_utk_layo_manager=>ty_t_positions.

    lt_layout = columns( ).
    set_sequence( EXPORTING fname    = `D`
                            sequence = 1
                  CHANGING  layout   = lt_layout ).

    cl_abap_unit_assert=>assert_equals( exp = lt_layout
                                        act = z2ui5_cl_utk_layo_pop=>keep_fixed( layout = lt_layout
                                                                                 before = columns( ) ) ).

  ENDMETHOD.

  METHOD fixed_stays_in_place.

    DATA lt_layout TYPE z2ui5_cl_utk_layo_manager=>ty_t_positions.
    DATA lt_result TYPE z2ui5_cl_utk_layo_manager=>ty_t_positions.
    DATA ls_pos    LIKE LINE OF lt_result.
    DATA lv_index    TYPE i.
    DATA lv_sequence TYPE i.

    " D moved to the front, A typed behind it: A is fixed and stays first
    lt_layout = columns( `A` ).
    set_sequence( EXPORTING fname    = `D`
                            sequence = 1
                  CHANGING  layout   = lt_layout ).
    set_sequence( EXPORTING fname    = `A`
                            sequence = 2
                  CHANGING  layout   = lt_layout ).
    set_sequence( EXPORTING fname    = `B`
                            sequence = 3
                  CHANGING  layout   = lt_layout ).
    set_sequence( EXPORTING fname    = `C`
                            sequence = 4
                  CHANGING  layout   = lt_layout ).

    lt_result = z2ui5_cl_utk_layo_pop=>keep_fixed( layout = lt_layout
                                                   before = columns( `A` ) ).

    cl_abap_unit_assert=>assert_equals( exp = `A D B C`
                                        act = names( lt_result ) ).
    " the sequence is the place
    LOOP AT lt_result INTO ls_pos.
      lv_index    = sy-tabix.
      lv_sequence = ls_pos-sequence.
      cl_abap_unit_assert=>assert_equals( exp = lv_index
                                          act = lv_sequence ).
    ENDLOOP.

  ENDMETHOD.

  METHOD fixed_stays_visible.

    DATA lt_layout TYPE z2ui5_cl_utk_layo_manager=>ty_t_positions.
    DATA lt_result TYPE z2ui5_cl_utk_layo_manager=>ty_t_positions.
    DATA ls_pos    LIKE LINE OF lt_result.
    FIELD-SYMBOLS <pos> LIKE LINE OF lt_layout.

    lt_layout = columns( `B` ).
    LOOP AT lt_layout ASSIGNING <pos>.
      <pos>-visible = abap_false.
    ENDLOOP.

    lt_result = z2ui5_cl_utk_layo_pop=>keep_fixed( layout = lt_layout
                                                   before = columns( `B` ) ).

    READ TABLE lt_result INTO ls_pos WITH KEY fname = `B`.
    cl_abap_unit_assert=>assert_true( ls_pos-visible ).
    READ TABLE lt_result INTO ls_pos WITH KEY fname = `C`.
    cl_abap_unit_assert=>assert_false( ls_pos-visible ).
    cl_abap_unit_assert=>assert_equals( exp = `A B C D`
                                        act = names( lt_result ) ).

  ENDMETHOD.

  METHOD fixed_by_before_only.

    DATA lt_layout TYPE z2ui5_cl_utk_layo_manager=>ty_t_positions.
    DATA lt_result TYPE z2ui5_cl_utk_layo_manager=>ty_t_positions.
    FIELD-SYMBOLS <pos> LIKE LINE OF lt_layout.

    " the browser sent the rows back without the flag - the layout of the
    " app still says D is fixed, the last column
    lt_layout = columns( ).
    set_sequence( EXPORTING fname    = `D`
                            sequence = 0
                  CHANGING  layout   = lt_layout ).
    LOOP AT lt_layout ASSIGNING <pos> WHERE fname = `D`.
      <pos>-visible = abap_false.
    ENDLOOP.
    set_sequence( EXPORTING fname    = `C`
                            sequence = 9
                  CHANGING  layout   = lt_layout ).

    lt_result = z2ui5_cl_utk_layo_pop=>keep_fixed( layout = lt_layout
                                                   before = columns( `D` ) ).

    cl_abap_unit_assert=>assert_equals( exp = `A B C D`
                                        act = names( lt_result ) ).

  ENDMETHOD.

ENDCLASS.
