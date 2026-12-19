"! The one table of the saved layouts and selection variants, Z2UI5_UTK1:
"! a row per layout or variant - its head (CONTROL, HANDLE01 - 04, LAYOUT
"! the name, UNAME empty when every user sees it, OWNER, PROTECTED, DEF,
"! SCREEN_FORMAT, CHANGED_AT) and what it holds in DATA, serialized: the
"! columns of a layout (lines of ty_s_position), the values of a
"! variant (CONTROL cv_control_variant); a selection key of
"! z2ui5_cl_utk_var_sel is a row too (CONTROL cv_control_selection). Every read and write of the table
"! goes through this class, and so do the two rules all of them share:
"! one default per scope (demote_defaults) and who may change a row of
"! another user (check_change). It does not commit - the caller does.
CLASS /z2ui5/cl_utk_layo_db DEFINITION PUBLIC FINAL CREATE PRIVATE.

  PUBLIC SECTION.

    "! CONTROL of the selection variants; a layout names its control there
    CONSTANTS cv_control_variant TYPE c LENGTH 15 VALUE 'VARIANT' ##NO_TEXT.
    "! CONTROL of the selection keys of z2ui5_cl_utk_var_sel
    CONSTANTS cv_control_selection TYPE c LENGTH 15 VALUE 'SELECTION' ##NO_TEXT.
    "! the screen format a layout without one is read as
    CONSTANTS cv_format_l        TYPE c LENGTH 1 VALUE 'L' ##NO_TEXT.

    CONSTANTS:
      "! why check_change( ) refuses
      BEGIN OF cs_refusal,
        "! another user's private row
        private   TYPE string VALUE `PRIVATE`,
        "! another user protected it
        protected TYPE string VALUE `PROTECTED`,
      END OF cs_refusal.

    TYPES ty_s_head     TYPE /z2ui5/utk1.
    TYPES ty_t_head     TYPE STANDARD TABLE OF /z2ui5/utk1 WITH DEFAULT KEY.
    TYPES:
      "! a column of a layout - a line of DATA of a layout row
      BEGIN OF ty_s_position,
        mandt            TYPE c LENGTH 3,
        guid             TYPE c LENGTH 32,
        pos_guid         TYPE c LENGTH 32,
        fname            TYPE c LENGTH 30,
        rollname         TYPE c LENGTH 30,
        visible          TYPE xsdboolean,
        merge            TYPE xsdboolean,
        halign           TYPE c LENGTH 7,
        importance       TYPE c LENGTH 7,
        width            TYPE c LENGTH 10,
        sequence         TYPE int2,
        alternative_text TYPE c LENGTH 30,
        reference_field  TYPE c LENGTH 30,
        subcolumn        TYPE c LENGTH 255,
        grid_label_xl    TYPE c LENGTH 2,
        grid_value_xl    TYPE c LENGTH 2,
        grid_label_l     TYPE c LENGTH 2,
        grid_value_l     TYPE c LENGTH 2,
        grid_label_m     TYPE c LENGTH 2,
        grid_value_m     TYPE c LENGTH 2,
        grid_label_s     TYPE c LENGTH 2,
        grid_value_s     TYPE c LENGTH 2,
        sorting          TYPE c LENGTH 10,
        no_convexit      TYPE xsdboolean,
        sort_seq         TYPE int2,
        total            TYPE c LENGTH 1,
        subtotal         TYPE c LENGTH 1,
      END OF ty_s_position.
    TYPES ty_t_position TYPE STANDARD TABLE OF ty_s_position WITH DEFAULT KEY.

    TYPES:
      "! a selection variant - its head and its values, serialized, in DATA
      BEGIN OF ty_s_variant,
        mandt      TYPE c LENGTH 3,
        uuid       TYPE c LENGTH 32,
        classname  TYPE c LENGTH 32,
        name       TYPE c LENGTH 40,
        handle01   TYPE c LENGTH 40,
        handle02   TYPE c LENGTH 40,
        handle03   TYPE c LENGTH 40,
        handle04   TYPE c LENGTH 40,
        uname      TYPE c LENGTH 12,
        descr      TYPE c LENGTH 50,
        check_def  TYPE c LENGTH 1,
        check_usr  TYPE c LENGTH 1,
        owner      TYPE c LENGTH 12,
        protected  TYPE c LENGTH 1,
        changed_at TYPE timestampl,
        data       TYPE string,
      END OF ty_s_variant.

    TYPES ty_r_guid    TYPE RANGE OF /z2ui5/utk1-guid.
    TYPES ty_r_layout  TYPE RANGE OF /z2ui5/utk1-layout.
    TYPES ty_r_control TYPE RANGE OF /z2ui5/utk1-control.
    TYPES ty_r_handle  TYPE RANGE OF /z2ui5/utk1-handle01.
    TYPES ty_r_format  TYPE RANGE OF /z2ui5/utk1-screen_format.
    TYPES ty_r_uname   TYPE RANGE OF /z2ui5/utk1-uname.

    "! the row guid - initial when there is none
    CLASS-METHODS read
      IMPORTING
        guid          TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_head.

    "! the rows the ranges select, ordered by guid - every range is
    "! optional, an empty one selects everything. variants: abap_false
    "! leaves the rows that are no layouts - the selection variants and the
    "! selection keys - out unless control asks for them
    CLASS-METHODS select
      IMPORTING
        guid          TYPE ty_r_guid    OPTIONAL
        !layout       TYPE ty_r_layout  OPTIONAL
        !control      TYPE ty_r_control OPTIONAL
        handle01      TYPE ty_r_handle  OPTIONAL
        handle02      TYPE ty_r_handle  OPTIONAL
        handle03      TYPE ty_r_handle  OPTIONAL
        handle04      TYPE ty_r_handle  OPTIONAL
        !format       TYPE ty_r_format  OPTIONAL
        uname         TYPE ty_r_uname   OPTIONAL
        owner         TYPE ty_r_uname   OPTIONAL
        variants      TYPE abap_bool    DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE ty_t_head.

    "! the columns of a layout, from its DATA - with the guid of the head
    CLASS-METHODS positions
      IMPORTING
        head          TYPE ty_s_head
      RETURNING
        VALUE(result) TYPE ty_t_position.

    "! the columns of a layout as its DATA - with the filter of a list
    "! layout (the filter criteria an ALV variant keeps next to its columns)
    CLASS-METHODS data_of_positions
      IMPORTING
        positions     TYPE ty_t_position
        filter        TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! the filter of a list layout, from its DATA
    CLASS-METHODS filter
      IMPORTING
        head          TYPE ty_s_head
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.

    "! the row guid into the transport request - a central layout or
    "! variant moved with the customizing
    CLASS-METHODS add_to_transport
      IMPORTING
        guid      TYPE clike
        transport TYPE /z2ui5/cl_utk_util_context=>ty_s_transport
        iv_commit TYPE abap_bool DEFAULT abap_true.

    "! inserts or replaces the row - raises when the database refuses it
    CLASS-METHODS save
      IMPORTING
        head TYPE ty_s_head.

    "! inserts new rows - raises when the database refuses one
    CLASS-METHODS insert
      IMPORTING
        heads TYPE ty_t_head.

    CLASS-METHODS delete
      IMPORTING
        guid TYPE clike.

    "! One default per scope: when head is a default, the other defaults of
    "! its scope lose the flag - same CONTROL and HANDLE01 - 04 and
    "! by_owner = abap_false: the same UNAME (a shared default is everyone's)
    "! and screen format, a row without one counting as L;
    "! by_owner = abap_true: the same OWNER (every user has a default of his
    "! own, also among the shared rows). keep: rows that keep their flag -
    "! the other copies of one copy_layouts( )
    CLASS-METHODS demote_defaults
      IMPORTING
        head     TYPE ty_s_head
        by_owner TYPE abap_bool DEFAULT abap_false
        keep     TYPE ty_r_guid OPTIONAL.

    "! Who may save over or delete old: empty when user may, else
    "! cs_refusal-private (the row is another user's and not shared) or
    "! cs_refusal-protected (another user protected it)
    CLASS-METHODS check_change
      IMPORTING
        old           TYPE ty_s_head
        !user         TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! a selection variant as a row of the table
    CLASS-METHODS head_of_variant
      IMPORTING
        variant       TYPE ty_s_variant
      RETURNING
        VALUE(result) TYPE ty_s_head.

    "! a row of the table as a selection variant
    CLASS-METHODS variant_of_head
      IMPORTING
        head          TYPE ty_s_head
      RETURNING
        VALUE(result) TYPE ty_s_variant.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_layo_db IMPLEMENTATION.

  METHOD read.

    DATA lv_guid TYPE /z2ui5/utk1-guid.

    lv_guid = guid.
    IF lv_guid IS INITIAL.
      RETURN.
    ENDIF.

    SELECT SINGLE * FROM /z2ui5/utk1 INTO result
      WHERE guid = lv_guid ##SUBRC_OK.

  ENDMETHOD.

  METHOD select.

    DATA lt_control TYPE ty_r_control.
    DATA ls_control LIKE LINE OF lt_control.
    DATA lt_other   TYPE STANDARD TABLE OF ty_s_head-control WITH DEFAULT KEY.
    DATA lv_other   LIKE LINE OF lt_other.
        DATA temp1 LIKE sy-subrc.
    DATA temp2 LIKE owner.
    DATA temp3 LIKE uname.
    DATA temp4 LIKE handle04.
    DATA temp5 LIKE handle03.
    DATA temp6 LIKE handle02.
    DATA temp7 LIKE handle01.
    DATA temp8 LIKE layout.
    DATA temp9 LIKE guid.

    lt_control = control.
    IF variants = abap_false.
      " the rows that are no layouts only when control names them
      INSERT cv_control_variant INTO TABLE lt_other.
      INSERT cv_control_selection INTO TABLE lt_other.
      LOOP AT lt_other INTO lv_other.
        READ TABLE control WITH KEY sign = `I` option = `EQ` low = lv_other TRANSPORTING NO FIELDS.
        temp1 = sy-subrc.
        IF temp1 = 0.
          CONTINUE.
        ENDIF.
        ls_control-sign   = `E`.
        ls_control-option = `EQ`.
        ls_control-low    = lv_other.
        INSERT ls_control INTO TABLE lt_control.
      ENDLOOP.
    ENDIF.

    temp2 = owner.
    temp3 = uname.
    temp4 = handle04.
    temp5 = handle03.
    temp6 = handle02.
    temp7 = handle01.
    temp8 = layout.
    temp9 = guid.
    SELECT * FROM /z2ui5/utk1 INTO TABLE result
      WHERE guid          IN temp9
        AND layout        IN temp8
        AND control       IN lt_control
        AND handle01      IN temp7
        AND handle02      IN temp6
        AND handle03      IN temp5
        AND handle04      IN temp4
        AND screen_format IN format
        AND uname         IN temp3
        AND owner         IN temp2
      ORDER BY PRIMARY KEY ##SUBRC_OK.

  ENDMETHOD.

  METHOD positions.

    DATA lr_position TYPE REF TO ty_s_position.

    IF head-data IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        CALL TRANSFORMATION id SOURCE XML head-data RESULT positions = result.
      CATCH cx_root.
        " a row that cannot be read has no columns - the layout falls back
        " to the default columns of its list
        CLEAR result.
        RETURN.
    ENDTRY.

    LOOP AT result REFERENCE INTO lr_position.
      lr_position->guid = head-guid.
    ENDLOOP.
    SORT result BY pos_guid.

  ENDMETHOD.

  METHOD data_of_positions.

    DATA lt_positions TYPE ty_t_position.
    DATA lr_position  TYPE REF TO ty_s_position.

    " the guid is the head's - it is set again when the row is read
    lt_positions = positions.
    LOOP AT lt_positions REFERENCE INTO lr_position.
      CLEAR lr_position->mandt.
      CLEAR lr_position->guid.
    ENDLOOP.

    CALL TRANSFORMATION id SOURCE positions = lt_positions
                                  filter    = filter
                           RESULT XML result.

  ENDMETHOD.

  METHOD filter.

    IF head-data IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        CALL TRANSFORMATION id SOURCE XML head-data RESULT filter = result.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD add_to_transport.

    DATA lt_head TYPE ty_t_head.
    DATA ls_head TYPE ty_s_head.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    DATA temp2 LIKE REF TO lt_head.

    ls_head = read( guid ).
    IF ls_head IS INITIAL.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING
          val = |Row { guid } not found|.
    ENDIF.
    INSERT ls_head INTO TABLE lt_head.

    " the table by the type of its row - a renamed installation has another
    " name for it
    lo_type = cl_abap_typedescr=>describe_by_data( ls_head ).
    GET REFERENCE OF lt_head INTO temp2.
/z2ui5/cl_utk_pop_show_tr=>add_data_to_transport( ir_data      = temp2
                                                     iv_tabname   = lo_type->get_relative_name( )
                                                     is_transport = transport
                                                     iv_commit    = iv_commit ).

  ENDMETHOD.

  METHOD save.

    DATA lv_kind TYPE string.

    MODIFY /z2ui5/utk1 FROM head.
    IF sy-subrc <> 0.
      " the table keeps selection variants and keys as well - the text names
      " what the row is
      CASE head-control.
        WHEN cv_control_variant.
          lv_kind = `Variant`.
        WHEN cv_control_selection.
          lv_kind = `Selection key`.
        WHEN OTHERS.
          lv_kind = `Layout`.
      ENDCASE.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING
          val = |{ lv_kind } { head-layout } could not be saved|.
    ENDIF.

  ENDMETHOD.

  METHOD insert.

    IF heads IS INITIAL.
      RETURN.
    ENDIF.

    INSERT /z2ui5/utk1 FROM TABLE heads ACCEPTING DUPLICATE KEYS.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING
          val = `Layout could not be saved - a row with its key exists`.
    ENDIF.

  ENDMETHOD.

  METHOD delete.

    DATA lv_guid TYPE /z2ui5/utk1-guid.

    lv_guid = guid.
    IF lv_guid IS INITIAL.
      RETURN.
    ENDIF.

    DELETE FROM /z2ui5/utk1 WHERE guid = lv_guid ##SUBRC_OK.

  ENDMETHOD.

  METHOD demote_defaults.

    DATA lt_format TYPE ty_r_format.
    DATA ls_format LIKE LINE OF lt_format.
    DATA lt_keep   TYPE ty_r_guid.
    DATA ls_keep   LIKE LINE OF lt_keep.

    IF head-def = abap_false.
      RETURN.
    ENDIF.

    " NOT IN an empty range excludes every row - the head itself is in it
    lt_keep = keep.
    ls_keep-sign   = `I`.
    ls_keep-option = `EQ`.
    ls_keep-low    = head-guid.
    INSERT ls_keep INTO TABLE lt_keep.

    IF by_owner = abap_true.
      UPDATE /z2ui5/utk1 SET def = abap_false
        WHERE control  = head-control
          AND handle01 = head-handle01
          AND handle02 = head-handle02
          AND handle03 = head-handle03
          AND handle04 = head-handle04
          AND owner    = head-owner
          AND def      = abap_true
          AND guid NOT IN lt_keep ##SUBRC_OK.
      RETURN.
    ENDIF.

    " a row saved before the screen format existed has none and is read as
    " L - it is a default of the same scope as an L row
    ls_format-sign   = `I`.
    ls_format-option = `EQ`.
    ls_format-low    = head-screen_format.
    INSERT ls_format INTO TABLE lt_format.
    IF head-screen_format = cv_format_l.
      CLEAR ls_format-low.
      INSERT ls_format INTO TABLE lt_format.
    ELSEIF head-screen_format IS INITIAL.
      ls_format-low = cv_format_l.
      INSERT ls_format INTO TABLE lt_format.
    ENDIF.

    UPDATE /z2ui5/utk1 SET def = abap_false
      WHERE control       = head-control
        AND handle01      = head-handle01
        AND handle02      = head-handle02
        AND handle03      = head-handle03
        AND handle04      = head-handle04
        AND uname         = head-uname
        AND screen_format IN lt_format
        AND def           = abap_true
        AND guid     NOT IN lt_keep ##SUBRC_OK.

  ENDMETHOD.

  METHOD check_change.

    DATA lv_user TYPE string.

    lv_user = user.
    IF old IS INITIAL OR old-owner IS INITIAL OR old-owner = lv_user.
      RETURN.
    ENDIF.

    " another user's private row is not in this user's list - saved over, it
    " was lost and the new one went to its owner, out of sight
    IF old-uname IS NOT INITIAL.
      result = cs_refusal-private.
    ELSEIF old-protected = abap_true.
      result = cs_refusal-protected.
    ENDIF.

  ENDMETHOD.

  METHOD head_of_variant.

    result-guid       = variant-uuid.
    result-control    = cv_control_variant.
    result-layout     = variant-name.
    result-handle01   = variant-handle01.
    result-handle02   = variant-handle02.
    result-handle03   = variant-handle03.
    result-handle04   = variant-handle04.
    result-uname      = variant-uname.
    result-descr      = variant-descr.
    result-def        = variant-check_def.
    result-owner      = variant-owner.
    result-protected  = variant-protected.
    result-changed_at = variant-changed_at.
    result-data       = variant-data.

  ENDMETHOD.

  METHOD variant_of_head.

    result-uuid       = head-guid.
    result-name       = head-layout.
    result-handle01   = head-handle01.
    result-handle02   = head-handle02.
    result-handle03   = head-handle03.
    result-handle04   = head-handle04.
    result-uname      = head-uname.
    result-descr      = head-descr.
    result-check_def  = head-def.
    result-check_usr  = boolc( head-uname IS NOT INITIAL ).
    result-owner      = head-owner.
    result-protected  = head-protected.
    result-changed_at = head-changed_at.
    result-data       = head-data.

  ENDMETHOD.

ENDCLASS.
