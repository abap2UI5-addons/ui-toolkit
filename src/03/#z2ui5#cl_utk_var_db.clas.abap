CLASS /z2ui5/cl_utk_var_db DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES ty_s_db TYPE /z2ui5/cl_utk_layo_db=>ty_s_variant.
    TYPES ty_t_db TYPE STANDARD TABLE OF ty_s_db WITH DEFAULT KEY.

    CLASS-METHODS db_read_default
      IMPORTING
        s_info        TYPE ty_s_db
      RETURNING
        VALUE(result) TYPE ty_s_db.

    CLASS-METHODS db_read
      IMPORTING
        s_info        TYPE ty_s_db
      RETURNING
        VALUE(result) TYPE ty_t_db.

    CLASS-METHODS db_save
      IMPORTING
        s_info TYPE ty_s_db
        data   TYPE data.

    "! abap_true when a variant of the name in s_info exists in its scope -
    "! the same user (or shared) and handles - which db_save( ) replaces
    CLASS-METHODS db_check_exists
      IMPORTING
        s_info        TYPE ty_s_db
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! deletes a variant of the current user. A variant saved for every user
    "! (no user) is left: it is shared, and the popup offers no deletion of
    "! a shared variant even to its owner (OWNER of the row)
    CLASS-METHODS db_delete
      IMPORTING
        uuid          TYPE ty_s_db-uuid
      RETURNING
        VALUE(result) TYPE abap_bool.

  PROTECTED SECTION.
  PRIVATE SECTION.
    "! the variants of the handles of s_info - every user's
    CLASS-METHODS scope_read
      IMPORTING
        s_info        TYPE ty_s_db
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_db=>ty_t_head.

    "! the variant of the name in s_info in its scope, initial when none
    CLASS-METHODS get_uuid
      IMPORTING
        s_info        TYPE ty_s_db
      RETURNING
        VALUE(result) TYPE ty_s_db-uuid.

ENDCLASS.


CLASS /z2ui5/cl_utk_var_db IMPLEMENTATION.

  METHOD db_read.

    DATA lv_uname LIKE sy-uname.
    DATA lt_head  TYPE /z2ui5/cl_utk_layo_db=>ty_t_head.
    DATA ls_head  LIKE LINE OF lt_head.

    " the user's own variants and the ones saved for everybody (no user),
    " of exactly this caller - all three handles. The own ones also for a
    " caller without var_check_user: "User specific" in the save popup
    " stores a variant under the user then, and db_read_default( ) applies
    " it - it has to be in the list as well
    IF s_info-uname IS INITIAL.
      lv_uname = sy-uname.
    ELSE.
      lv_uname = s_info-uname.
    ENDIF.

    lt_head = scope_read( s_info ).
    LOOP AT lt_head INTO ls_head WHERE uname = lv_uname OR uname IS INITIAL.
      INSERT /z2ui5/cl_utk_layo_db=>variant_of_head( ls_head ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD db_save.

    DATA ls_db LIKE s_info.
    DATA ls_head TYPE /z2ui5/cl_utk_layo_db=>ty_s_head.

    ls_db = s_info.
    CLEAR ls_db-handle04.

    " saving under a name that exists replaces that variant
    ls_db-uuid = get_uuid( s_info ).
    IF ls_db-uuid IS INITIAL.
      ls_db-uuid = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    ENDIF.
    ls_db-data = /z2ui5/cl_utk_util_context=>xml_stringify( data ).
    GET TIME STAMP FIELD ls_db-changed_at.

    ls_head = /z2ui5/cl_utk_layo_db=>head_of_variant( ls_db ).
    IF ls_head-owner IS INITIAL.
      ls_head-owner = sy-uname.
    ENDIF.

    " one default per scope - same user (or shared) and handles: a new
    " default takes the flag from the variant that had it
    TRY.
        /z2ui5/cl_utk_layo_db=>save( ls_head ).
        /z2ui5/cl_utk_layo_db=>demote_defaults( ls_head ).
        COMMIT WORK AND WAIT.
      CATCH /z2ui5/cx_utk_util_error.
        " the save popup says nothing either way - as before
        ROLLBACK WORK.
    ENDTRY.

  ENDMETHOD.

  METHOD db_check_exists.

    result = boolc( get_uuid( s_info ) IS NOT INITIAL ).

  ENDMETHOD.

  METHOD get_uuid.

    DATA lt_head TYPE /z2ui5/cl_utk_layo_db=>ty_t_head.
    DATA ls_head LIKE LINE OF lt_head.

    lt_head = scope_read( s_info ).
    READ TABLE lt_head INTO ls_head WITH KEY uname  = s_info-uname
                                             layout = s_info-name.
    IF sy-subrc = 0.
      result = ls_head-guid.
    ENDIF.

  ENDMETHOD.

  METHOD db_delete.

    DATA ls_head TYPE /z2ui5/cl_utk_layo_db=>ty_s_head.

    ls_head = /z2ui5/cl_utk_layo_db=>read( uuid ).
    IF ls_head IS INITIAL
        OR ls_head-control <> /z2ui5/cl_utk_layo_db=>cv_control_variant
        OR ls_head-uname <> sy-uname.
      RETURN.
    ENDIF.

    /z2ui5/cl_utk_layo_db=>delete( ls_head-guid ).
    COMMIT WORK AND WAIT.
    result = abap_true.

  ENDMETHOD.

  METHOD db_read_default.

    DATA lv_uname LIKE sy-uname.
    DATA lt_head  TYPE /z2ui5/cl_utk_layo_db=>ty_t_head.
    DATA ls_head  LIKE LINE OF lt_head.

    IF s_info-uname IS INITIAL.
      lv_uname = sy-uname.
    ELSE.
      lv_uname = s_info-uname.
    ENDIF.

    " the user's default first, then the one saved for everybody
    lt_head = scope_read( s_info ).
    READ TABLE lt_head INTO ls_head WITH KEY uname = lv_uname
                                             def   = abap_true.
    IF sy-subrc <> 0.
      READ TABLE lt_head INTO ls_head WITH KEY uname = space
                                               def   = abap_true.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
    ENDIF.
    result = /z2ui5/cl_utk_layo_db=>variant_of_head( ls_head ).

  ENDMETHOD.

  METHOD scope_read.

    DATA temp1 TYPE /z2ui5/cl_utk_layo_db=>ty_r_control.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE /z2ui5/cl_utk_layo_db=>ty_r_handle.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp5 TYPE /z2ui5/cl_utk_layo_db=>ty_r_handle.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp7 TYPE /z2ui5/cl_utk_layo_db=>ty_r_handle.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp9 TYPE /z2ui5/cl_utk_layo_db=>ty_r_handle.
    DATA temp10 LIKE LINE OF temp9.
    CLEAR temp1.
    temp2-sign = `I`.
    temp2-option = `EQ`.
    temp2-low = /z2ui5/cl_utk_layo_db=>cv_control_variant.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp3.
    temp4-sign = `I`.
    temp4-option = `EQ`.
    temp4-low = s_info-handle01.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp5.
    temp6-sign = `I`.
    temp6-option = `EQ`.
    temp6-low = s_info-handle02.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp7.
    temp8-sign = `I`.
    temp8-option = `EQ`.
    temp8-low = s_info-handle03.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp9.
    temp10-sign = `I`.
    temp10-option = `EQ`.
    temp10-low = space.
    INSERT temp10 INTO TABLE temp9.
    result = /z2ui5/cl_utk_layo_db=>select(
        control  = temp1
        handle01 = temp3
        handle02 = temp5
        handle03 = temp7
        handle04 = temp9 ).

  ENDMETHOD.

ENDCLASS.
