CLASS ltcl_width DEFINITION DEFERRED.
CLASS z2ui5_cl_utk_layo_pop DEFINITION LOCAL FRIENDS ltcl_width.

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
