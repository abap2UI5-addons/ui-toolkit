CLASS ltcl_strip DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS set_shows_and_hides FOR TESTING.
    METHODS bapiret_worst_type FOR TESTING.
    METHODS texts_are_information FOR TESTING.
    METHODS no_message_hides FOR TESTING.
    METHODS error_is_error FOR TESTING.

ENDCLASS.


CLASS ltcl_strip IMPLEMENTATION.

  METHOD set_shows_and_hides.

    DATA lo_strip TYPE REF TO z2ui5_cl_utk_msg_strip.

    lo_strip = z2ui5_cl_utk_msg_strip=>factory( ).
    cl_abap_unit_assert=>assert_equals( act = lo_strip->mv_visible
                                        exp = abap_false ).

    lo_strip->set( val  = `Saved`
                   type = z2ui5_cl_utk_msg_strip=>cs_type-success ).
    cl_abap_unit_assert=>assert_equals( act = lo_strip->mv_visible
                                        exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lo_strip->mv_type
                                        exp = `Success` ).

    lo_strip->clear( ).
    cl_abap_unit_assert=>assert_equals( act = lo_strip->mv_visible
                                        exp = abap_false ).
    cl_abap_unit_assert=>assert_initial( lo_strip->mv_text ).

  ENDMETHOD.

  METHOD bapiret_worst_type.

    DATA lt_bapiret TYPE bapirettab.
    DATA ls_bapiret LIKE LINE OF lt_bapiret.
    DATA lv_text TYPE string.
    DATA lv_type TYPE string.

    ls_bapiret-type    = `W`.
    ls_bapiret-message = `Stock is low`.
    APPEND ls_bapiret TO lt_bapiret.
    ls_bapiret-type    = `E`.
    ls_bapiret-message = `Order is locked`.
    APPEND ls_bapiret TO lt_bapiret.
    ls_bapiret-type    = `S`.
    ls_bapiret-message = `Read`.
    APPEND ls_bapiret TO lt_bapiret.

    z2ui5_cl_utk_msg_strip=>text_of_msg( EXPORTING val  = lt_bapiret
                                         IMPORTING text = lv_text
                                                   type = lv_type ).

    cl_abap_unit_assert=>assert_equals( act = lv_type
                                        exp = `Error` ).
    cl_abap_unit_assert=>assert_equals( act = lv_text
                                        exp = `Stock is low Order is locked Read` ).

  ENDMETHOD.

  METHOD texts_are_information.

    DATA lt_text TYPE string_table.
    DATA lo_strip TYPE REF TO z2ui5_cl_utk_msg_strip.

    APPEND `First` TO lt_text.
    APPEND `Second` TO lt_text.
    lo_strip = z2ui5_cl_utk_msg_strip=>factory( ).
    lo_strip->set_by_msg( lt_text ).

    cl_abap_unit_assert=>assert_equals( act = lo_strip->mv_text
                                        exp = `First Second` ).
    cl_abap_unit_assert=>assert_equals( act = lo_strip->mv_visible
                                        exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lo_strip->is_error( )
                                        exp = abap_false ).

  ENDMETHOD.

  METHOD no_message_hides.

    DATA lt_bapiret TYPE bapirettab.
    DATA lo_strip TYPE REF TO z2ui5_cl_utk_msg_strip.

    lo_strip = z2ui5_cl_utk_msg_strip=>factory( `Old text` ).
    lo_strip->set_by_msg( lt_bapiret ).

    cl_abap_unit_assert=>assert_equals( act = lo_strip->mv_visible
                                        exp = abap_false ).
    cl_abap_unit_assert=>assert_initial( lo_strip->mv_text ).

  ENDMETHOD.

  METHOD error_is_error.

    DATA lo_strip TYPE REF TO z2ui5_cl_utk_msg_strip.
    DATA lx_error TYPE REF TO cx_root.

    TRY.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = `Nothing found`.
      CATCH cx_root INTO lx_error.
    ENDTRY.

    lo_strip = z2ui5_cl_utk_msg_strip=>factory( ).
    lo_strip->set_by_msg( lx_error ).

    cl_abap_unit_assert=>assert_equals( act = lo_strip->mv_text
                                        exp = `Nothing found` ).
    cl_abap_unit_assert=>assert_equals( act = lo_strip->is_error( )
                                        exp = abap_true ).

  ENDMETHOD.

ENDCLASS.
