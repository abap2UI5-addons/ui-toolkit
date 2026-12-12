CLASS ltcl_width DEFINITION DEFERRED.
CLASS ltcl_fixed DEFINITION DEFERRED.
CLASS ltcl_move DEFINITION DEFERRED.
CLASS ltcl_reset DEFINITION DEFERRED.
CLASS ltcl_texts DEFINITION DEFERRED.
CLASS /z2ui5/cl_utk_layo_pop DEFINITION LOCAL FRIENDS ltcl_width ltcl_fixed ltcl_move ltcl_reset ltcl_texts.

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

    DATA lv_width TYPE /z2ui5/cl_utk_layo_db=>ty_s_position-width.
    DATA lv_exp   TYPE /z2ui5/cl_utk_layo_db=>ty_s_position-width.

    lv_width = width.
    lv_exp   = exp.
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = /z2ui5/cl_utk_layo_pop=>check_width_unit( lv_width )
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
        VALUE(result) TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    "! the field names of the columns in their order, e.g. `A B C`
    METHODS names
      IMPORTING
        !layout       TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions
      RETURNING
        VALUE(result) TYPE string.

    METHODS set_sequence
      IMPORTING
        fname    TYPE string
        sequence TYPE i
      CHANGING
        !layout  TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
ENDCLASS.


CLASS ltcl_fixed IMPLEMENTATION.

  METHOD columns.

    DATA ls_pos TYPE /z2ui5/cl_utk_layo_manager=>ty_s_positions.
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

    DATA lt_layout TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    lt_layout = columns( ).
    set_sequence( EXPORTING fname    = `D`
                            sequence = 1
                  CHANGING  layout   = lt_layout ).

    cl_abap_unit_assert=>assert_equals( exp = lt_layout
                                        act = /z2ui5/cl_utk_layo_pop=>keep_fixed( layout = lt_layout
                                                                                 before = columns( ) ) ).

  ENDMETHOD.

  METHOD fixed_stays_in_place.

    DATA lt_layout TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
    DATA lt_result TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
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

    lt_result = /z2ui5/cl_utk_layo_pop=>keep_fixed( layout = lt_layout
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

    DATA lt_layout TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
    DATA lt_result TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
    DATA ls_pos    LIKE LINE OF lt_result.
    FIELD-SYMBOLS <pos> LIKE LINE OF lt_layout.

    lt_layout = columns( `B` ).
    LOOP AT lt_layout ASSIGNING <pos>.
      <pos>-visible = abap_false.
    ENDLOOP.

    lt_result = /z2ui5/cl_utk_layo_pop=>keep_fixed( layout = lt_layout
                                                   before = columns( `B` ) ).

    READ TABLE lt_result INTO ls_pos WITH KEY fname = `B`.
    cl_abap_unit_assert=>assert_true( ls_pos-visible ).
    READ TABLE lt_result INTO ls_pos WITH KEY fname = `C`.
    cl_abap_unit_assert=>assert_false( ls_pos-visible ).
    cl_abap_unit_assert=>assert_equals( exp = `A B C D`
                                        act = names( lt_result ) ).

  ENDMETHOD.

  METHOD fixed_by_before_only.

    DATA lt_layout TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
    DATA lt_result TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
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

    lt_result = /z2ui5/cl_utk_layo_pop=>keep_fixed( layout = lt_layout
                                                   before = columns( `D` ) ).

    cl_abap_unit_assert=>assert_equals( exp = `A B C D`
                                        act = names( lt_result ) ).

  ENDMETHOD.

ENDCLASS.

" a column moved by the buttons up and down or a drop - move_column( ),
" row_of_path( )
CLASS ltcl_move DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS move_before FOR TESTING.
    METHODS move_after FOR TESTING.
    METHODS move_to_the_end FOR TESTING.
    METHODS same_place_refused FOR TESTING.
    METHODS unknown_refused FOR TESTING.
    METHODS fixed_not_moved FOR TESTING.
    METHODS not_past_fixed FOR TESTING.
    METHODS beside_fixed FOR TESTING.
    METHODS path_to_row FOR TESTING.

    "! columns A, B, C, D in this order, the ones named in fixed fixed
    METHODS columns
      IMPORTING
        fixed         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    "! the field names and sequences of the columns, e.g. `A1 B2`
    METHODS names
      IMPORTING
        !layout       TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.


CLASS ltcl_move IMPLEMENTATION.

  METHOD columns.

    DATA ls_pos TYPE /z2ui5/cl_utk_layo_manager=>ty_s_positions.
    DATA lt_name TYPE string_table.
    DATA lv_name TYPE string.

    " no sequence yet - as a layout nobody saved
    SPLIT `A B C D` AT ` ` INTO TABLE lt_name.
    LOOP AT lt_name INTO lv_name.
      CLEAR ls_pos.
      ls_pos-fname   = lv_name.
      ls_pos-visible = abap_true.
      IF fixed CS lv_name.
        ls_pos-fixed = abap_true.
      ENDIF.
      INSERT ls_pos INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD names.

    DATA ls_pos LIKE LINE OF layout.

    LOOP AT layout INTO ls_pos.
      result = |{ result } { ls_pos-fname }{ ls_pos-sequence }|.
    ENDLOOP.
    result = condense( result ).

  ENDMETHOD.

  METHOD move_before.

    DATA lt_layout TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
    DATA lt_moved  TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    lt_layout = columns( ).
    lt_moved = /z2ui5/cl_utk_layo_pop=>move_column( fname  = `C`
                                                   target = `A`
                                                   layout = lt_layout ).
    lt_layout = lt_moved.
    cl_abap_unit_assert=>assert_equals( exp = `C1 A2 B3 D4`
                                        act = names( lt_layout ) ).

  ENDMETHOD.

  METHOD move_after.

    DATA lt_layout TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
    DATA lt_moved  TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    " the button down: behind the next one
    lt_layout = columns( ).
    lt_moved = /z2ui5/cl_utk_layo_pop=>move_column( fname  = `A`
                                                   target = `B`
                                                   after  = abap_true
                                                   layout = lt_layout ).
    lt_layout = lt_moved.
    cl_abap_unit_assert=>assert_equals( exp = `B1 A2 C3 D4`
                                        act = names( lt_layout ) ).

  ENDMETHOD.

  METHOD move_to_the_end.

    DATA lt_layout TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
    DATA lt_moved  TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    lt_layout = columns( ).
    lt_moved = /z2ui5/cl_utk_layo_pop=>move_column( fname  = `B`
                                                   target = `D`
                                                   after  = abap_true
                                                   layout = lt_layout ).
    lt_layout = lt_moved.
    cl_abap_unit_assert=>assert_equals( exp = `A1 C2 D3 B4`
                                        act = names( lt_layout ) ).

  ENDMETHOD.

  METHOD same_place_refused.

    DATA lt_layout TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    lt_layout = columns( ).
    " onto itself, and before the one behind it
    cl_abap_unit_assert=>assert_equals( exp = lt_layout
                                        act = /z2ui5/cl_utk_layo_pop=>move_column( fname  = `B`
                                                                                  target = `B`
                                                                                  layout = lt_layout ) ).
    cl_abap_unit_assert=>assert_equals( exp = lt_layout
                                        act = /z2ui5/cl_utk_layo_pop=>move_column( fname  = `B`
                                                                                  target = `C`
                                                                                  layout = lt_layout ) ).
    cl_abap_unit_assert=>assert_equals( exp = columns( )
                                        act = lt_layout ).

  ENDMETHOD.

  METHOD unknown_refused.

    DATA lt_layout TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    lt_layout = columns( ).
    cl_abap_unit_assert=>assert_equals( exp = lt_layout
                                        act = /z2ui5/cl_utk_layo_pop=>move_column( fname  = `X`
                                                                                  target = `A`
                                                                                  layout = lt_layout ) ).
    cl_abap_unit_assert=>assert_equals( exp = lt_layout
                                        act = /z2ui5/cl_utk_layo_pop=>move_column( fname  = `A`
                                                                                  target = `X`
                                                                                  layout = lt_layout ) ).
    cl_abap_unit_assert=>assert_equals( exp = columns( )
                                        act = lt_layout ).

  ENDMETHOD.

  METHOD fixed_not_moved.

    DATA lt_layout TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    lt_layout = columns( `A` ).
    cl_abap_unit_assert=>assert_equals( exp = lt_layout
                                        act = /z2ui5/cl_utk_layo_pop=>move_column( fname  = `A`
                                                                                  target = `C`
                                                                                  layout = lt_layout ) ).
    cl_abap_unit_assert=>assert_equals( exp = columns( `A` )
                                        act = lt_layout ).

  ENDMETHOD.

  METHOD not_past_fixed.

    DATA lt_layout TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    " D before B would push the fixed C one place down
    lt_layout = columns( `C` ).
    cl_abap_unit_assert=>assert_equals( exp = lt_layout
                                        act = /z2ui5/cl_utk_layo_pop=>move_column( fname  = `D`
                                                                                  target = `B`
                                                                                  layout = lt_layout ) ).
    " the button up on D: before the fixed C
    cl_abap_unit_assert=>assert_equals( exp = lt_layout
                                        act = /z2ui5/cl_utk_layo_pop=>move_column( fname  = `D`
                                                                                  target = `C`
                                                                                  layout = lt_layout ) ).
    cl_abap_unit_assert=>assert_equals( exp = columns( `C` )
                                        act = lt_layout ).

  ENDMETHOD.

  METHOD beside_fixed.

    DATA lt_layout TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
    DATA lt_moved  TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    " on one side of the fixed A the others move freely
    lt_layout = columns( `A` ).
    lt_moved = /z2ui5/cl_utk_layo_pop=>move_column( fname  = `D`
                                                   target = `B`
                                                   layout = lt_layout ).
    lt_layout = lt_moved.
    cl_abap_unit_assert=>assert_equals( exp = `A1 D2 B3 C4`
                                        act = names( lt_layout ) ).

  ENDMETHOD.

  METHOD path_to_row.

    DATA lo_popup TYPE REF TO /z2ui5/cl_utk_layo_pop.

    CREATE OBJECT lo_popup.
    lo_popup->mt_layout = columns( ).

    " the paths count from 0
    cl_abap_unit_assert=>assert_equals( exp = `A`
                                        act = lo_popup->row_of_path( `/MT_LAYOUT/0` )-fname ).
    cl_abap_unit_assert=>assert_equals( exp = `D`
                                        act = lo_popup->row_of_path( `/XX/MT_LAYOUT/3` )-fname ).
    cl_abap_unit_assert=>assert_initial( lo_popup->row_of_path( `/MT_LAYOUT/4` ) ).
    cl_abap_unit_assert=>assert_initial( lo_popup->row_of_path( `/MT_LAYOUT/x` ) ).
    cl_abap_unit_assert=>assert_initial( lo_popup->row_of_path( `` ) ).

  ENDMETHOD.

ENDCLASS.

" the layouts the button Reset deletes - own_layouts_to_reset( )
CLASS ltcl_reset DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS own_shown_and_defaults FOR TESTING.
    METHODS shared_never FOR TESTING.

    METHODS head
      IMPORTING
        guid          TYPE clike
        uname         TYPE clike OPTIONAL
        def           TYPE abap_bool OPTIONAL
        format        TYPE clike DEFAULT `L`
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_pop=>ty_s_layo.

    METHODS guids
      IMPORTING
        head          TYPE /z2ui5/cl_utk_layo_pop=>ty_t_layo
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.


CLASS ltcl_reset IMPLEMENTATION.

  METHOD head.

    result-guid          = guid.
    result-uname         = uname.
    result-def           = def.
    result-screen_format = format.

  ENDMETHOD.

  METHOD guids.

    DATA ls_head LIKE LINE OF head.

    LOOP AT head INTO ls_head.
      result = |{ result } { ls_head-guid }|.
    ENDLOOP.
    result = condense( result ).

  ENDMETHOD.

  METHOD own_shown_and_defaults.

    DATA lt_head    TYPE /z2ui5/cl_utk_layo_pop=>ty_t_layo.
    DATA ls_current TYPE /z2ui5/cl_utk_layo_manager=>ty_s_head.

    INSERT head( guid  = `SHOWN`
                 uname = sy-uname ) INTO TABLE lt_head.
    INSERT head( guid  = `OWNDEF`
                 uname = sy-uname
                 def   = abap_true ) INTO TABLE lt_head.
    INSERT head( guid  = `OWNOTHER`
                 uname = sy-uname ) INTO TABLE lt_head.
    INSERT head( guid   = `OWNDEFS`
                 uname  = sy-uname
                 def    = abap_true
                 format = `S` ) INTO TABLE lt_head.

    " a layout opened without a screen format is one of L
    ls_current-guid = `SHOWN`.

    cl_abap_unit_assert=>assert_equals( exp = `SHOWN OWNDEF`
                                        act = guids( /z2ui5/cl_utk_layo_pop=>own_layouts_to_reset(
                                                         head    = lt_head
                                                         current = ls_current ) ) ).

  ENDMETHOD.

  METHOD shared_never.

    DATA lt_head    TYPE /z2ui5/cl_utk_layo_pop=>ty_t_layo.
    DATA ls_current TYPE /z2ui5/cl_utk_layo_manager=>ty_s_head.

    INSERT head( guid = `SHARED`
                 def  = abap_true ) INTO TABLE lt_head.
    INSERT head( guid  = `OTHER`
                 uname = `LTCL_OTHER`
                 def   = abap_true ) INTO TABLE lt_head.

    ls_current-guid = `SHARED`.

    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_layo_pop=>own_layouts_to_reset(
                                             head    = lt_head
                                             current = ls_current ) ).

  ENDMETHOD.

ENDCLASS.

" the texts of the popup - default_texts( ), texts_by_language( ) and
" what factory( ) takes
CLASS ltcl_texts DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS english_as_before FOR TESTING.
    METHODS every_text_filled FOR TESTING.
    METHODS german FOR TESTING.
    METHODS empty_is_english FOR TESTING.
    METHODS factory_layout_texts FOR TESTING.
    METHODS factory_texts_first FOR TESTING.
ENDCLASS.


CLASS ltcl_texts IMPLEMENTATION.

  METHOD english_as_before.

    DATA ls_texts TYPE /z2ui5/cl_utk_layo_pop=>ty_s_texts.

    " the texts the popup had before they could be translated
    ls_texts = /z2ui5/cl_utk_layo_pop=>default_texts( ).
    cl_abap_unit_assert=>assert_equals( exp = `Edit Layout`
                                        act = ls_texts-title_edit ).
    cl_abap_unit_assert=>assert_equals( exp = `Large  - Terminal`
                                        act = ls_texts-format_l ).
    cl_abap_unit_assert=>assert_equals( exp = `Data saved.`
                                        act = ls_texts-msg_saved ).
    cl_abap_unit_assert=>assert_equals( exp = `Maximum number of columns (12) exceeded`
                                        act = ls_texts-msg_grid_max ).

  ENDMETHOD.

  METHOD every_text_filled.

    DATA ls_texts TYPE /z2ui5/cl_utk_layo_pop=>ty_s_texts.
    FIELD-SYMBOLS <text> TYPE any.

    ls_texts = /z2ui5/cl_utk_layo_pop=>default_texts( ).
    DO.
      ASSIGN COMPONENT sy-index OF STRUCTURE ls_texts TO <text>.
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      cl_abap_unit_assert=>assert_not_initial( act = <text>
                                               msg = |English text { sy-index }| ).
    ENDDO.

    ls_texts = /z2ui5/cl_utk_layo_pop=>texts_by_language( `DE` ).
    DO.
      ASSIGN COMPONENT sy-index OF STRUCTURE ls_texts TO <text>.
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      cl_abap_unit_assert=>assert_not_initial( act = <text>
                                               msg = |German text { sy-index }| ).
    ENDDO.

  ENDMETHOD.

  METHOD german.

    cl_abap_unit_assert=>assert_equals( exp = `Layout bearbeiten`
                                        act = /z2ui5/cl_utk_layo_pop=>texts_by_language( `D` )-title_edit ).
    cl_abap_unit_assert=>assert_equals( exp = `Layout bearbeiten`
                                        act = /z2ui5/cl_utk_layo_pop=>texts_by_language( `de` )-title_edit ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_layo_pop=>default_texts( )
                                        act = /z2ui5/cl_utk_layo_pop=>texts_by_language( `F` ) ).

  ENDMETHOD.

  METHOD empty_is_english.

    DATA ls_texts TYPE /z2ui5/cl_utk_layo_pop=>ty_s_texts.

    ls_texts-ok = `Weiter`.
    ls_texts = /z2ui5/cl_utk_layo_pop=>texts_or_default( ls_texts ).

    cl_abap_unit_assert=>assert_equals( exp = `Weiter`
                                        act = ls_texts-ok ).
    cl_abap_unit_assert=>assert_equals( exp = `Close`
                                        act = ls_texts-close ).

  ENDMETHOD.

  METHOD factory_layout_texts.

    DATA lo_layout TYPE REF TO /z2ui5/cl_utk_layo_manager.
    DATA lo_popup  TYPE REF TO /z2ui5/cl_utk_layo_pop.

    CREATE OBJECT lo_layout.
    lo_popup = /z2ui5/cl_utk_layo_pop=>factory( lo_layout ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_layo_pop=>default_texts( )
                                        act = lo_popup->ms_texts ).

    lo_layout->ms_popup-texts = /z2ui5/cl_utk_layo_pop=>texts_by_language( `DE` ).
    lo_popup = /z2ui5/cl_utk_layo_pop=>factory( lo_layout ).
    cl_abap_unit_assert=>assert_equals( exp = `Layout bearbeiten`
                                        act = lo_popup->ms_texts-title_edit ).

  ENDMETHOD.

  METHOD factory_texts_first.

    DATA lo_layout TYPE REF TO /z2ui5/cl_utk_layo_manager.
    DATA lo_popup  TYPE REF TO /z2ui5/cl_utk_layo_pop.
    DATA ls_texts  TYPE /z2ui5/cl_utk_layo_pop=>ty_s_texts.

    CREATE OBJECT lo_layout.
    lo_layout->ms_popup-texts = /z2ui5/cl_utk_layo_pop=>texts_by_language( `DE` ).
    ls_texts-title_edit = `My Layout`.

    lo_popup = /z2ui5/cl_utk_layo_pop=>factory( layout = lo_layout
                                               texts  = ls_texts ).
    cl_abap_unit_assert=>assert_equals( exp = `My Layout`
                                        act = lo_popup->ms_texts-title_edit ).
    cl_abap_unit_assert=>assert_equals( exp = `Close`
                                        act = lo_popup->ms_texts-close ).

  ENDMETHOD.

ENDCLASS.
