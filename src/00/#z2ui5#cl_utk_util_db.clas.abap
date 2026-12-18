CLASS /z2ui5/cl_utk_util_db DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CLASS-METHODS delete_by_handle
      IMPORTING
        uname        TYPE clike OPTIONAL
        handle       TYPE clike OPTIONAL
        handle2      TYPE clike OPTIONAL
        handle3      TYPE clike OPTIONAL
        check_commit TYPE abap_bool DEFAULT abap_true.

    CLASS-METHODS save
      IMPORTING
        uname         TYPE clike OPTIONAL
        handle        TYPE clike OPTIONAL
        handle2       TYPE clike OPTIONAL
        handle3       TYPE clike OPTIONAL
        data          TYPE any
        check_commit  TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE string.


    CLASS-METHODS load_by_handle
      IMPORTING
        uname         TYPE clike OPTIONAL
        handle        TYPE clike OPTIONAL
        handle2       TYPE clike OPTIONAL
        handle3       TYPE clike OPTIONAL
      EXPORTING
        VALUE(result) TYPE any.

    TYPES ty_s_db TYPE /z2ui5/utk4.
    TYPES ty_t_db TYPE STANDARD TABLE OF ty_s_db WITH DEFAULT KEY.

    " only supplied parameters filter the selection, initial values of
    " unsupplied parameters do not restrict the result
    CLASS-METHODS load_multi_by_handle
      IMPORTING
        uname         TYPE clike OPTIONAL
        handle        TYPE clike OPTIONAL
        handle2       TYPE clike OPTIONAL
        handle3       TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_db.

  PROTECTED SECTION.
  PRIVATE SECTION.

    " The id of a new row, derived from its handles - see save
    CLASS-METHODS get_id_by_handle
      IMPORTING
        is_db         TYPE ty_s_db
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.



CLASS /z2ui5/cl_utk_util_db IMPLEMENTATION.



  METHOD delete_by_handle.

    DATA temp1 TYPE string.
    DATA temp2 TYPE string.
    DATA temp3 TYPE string.
    DATA temp4 TYPE string.
    temp1 = handle3.
    temp2 = handle2.
    temp3 = handle.
    temp4 = uname.
    DELETE FROM /z2ui5/utk4
        WHERE
           uname = temp4
            AND handle = temp3
            AND handle2 = temp2
            AND handle3 = temp1.

    IF check_commit = abap_true.
      COMMIT WORK AND WAIT.
    ENDIF.

  ENDMETHOD.


  METHOD load_by_handle.

    DATA lv_data TYPE /z2ui5/utk4-data.
    DATA temp4 TYPE string.
    DATA temp5 TYPE string.
    DATA temp1 TYPE string.
    DATA temp2 TYPE string.
    temp4 = handle3.
    temp5 = handle2.
    temp1 = handle.
    temp2 = uname.
    SELECT SINGLE data
      FROM /z2ui5/utk4 INTO lv_data
       WHERE
        uname = temp2
        AND handle = temp1
        AND handle2 = temp5
        AND handle3 = temp4 "#EC WARNOK
      .
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING
          val = `NO_ENTRY_FOR_HANDLE_EXISTS`.
    ENDIF.

    /z2ui5/cl_utk_util_context=>xml_parse(
      EXPORTING
        xml = lv_data
      IMPORTING
        any = result ).

  ENDMETHOD.


  METHOD load_multi_by_handle.

    DATA lr_uname   TYPE RANGE OF /z2ui5/utk4-uname.
    DATA lr_handle  TYPE RANGE OF /z2ui5/utk4-handle.
    DATA lr_handle2 TYPE RANGE OF /z2ui5/utk4-handle2.
    DATA lr_handle3 TYPE RANGE OF /z2ui5/utk4-handle3.
      DATA temp2 LIKE lr_uname.
      DATA temp3 LIKE LINE OF temp2.
      DATA temp4 LIKE lr_handle.
      DATA temp5 LIKE LINE OF temp4.
      DATA temp6 LIKE lr_handle2.
      DATA temp7 LIKE LINE OF temp6.
      DATA temp8 LIKE lr_handle3.
      DATA temp9 LIKE LINE OF temp8.

    IF uname IS SUPPLIED.
      CLEAR temp2.
      temp3-sign = `I`.
      temp3-option = `EQ`.
      temp3-low = uname.
      INSERT temp3 INTO TABLE temp2.
      lr_uname = temp2.
    ENDIF.
    IF handle IS SUPPLIED.
      CLEAR temp4.
      temp5-sign = `I`.
      temp5-option = `EQ`.
      temp5-low = handle.
      INSERT temp5 INTO TABLE temp4.
      lr_handle = temp4.
    ENDIF.
    IF handle2 IS SUPPLIED.
      CLEAR temp6.
      temp7-sign = `I`.
      temp7-option = `EQ`.
      temp7-low = handle2.
      INSERT temp7 INTO TABLE temp6.
      lr_handle2 = temp6.
    ENDIF.
    IF handle3 IS SUPPLIED.
      CLEAR temp8.
      temp9-sign = `I`.
      temp9-option = `EQ`.
      temp9-low = handle3.
      INSERT temp9 INTO TABLE temp8.
      lr_handle3 = temp8.
    ENDIF.

    SELECT * FROM /z2ui5/utk4 INTO CORRESPONDING FIELDS OF TABLE result

      WHERE uname   IN lr_uname
        AND handle  IN lr_handle
        AND handle2 IN lr_handle2
        AND handle3 IN lr_handle3                          "#EC WARNOK
      ORDER BY PRIMARY KEY.

  ENDMETHOD.



  METHOD save.

    DATA lv_id TYPE /z2ui5/utk4-id.
    DATA temp5 TYPE string.
    DATA temp6 TYPE string.
    DATA temp2 TYPE string.
    DATA temp3 TYPE string.
    DATA temp10 TYPE /z2ui5/utk4.
    DATA ls_db LIKE temp10.
        DATA x TYPE REF TO cx_transformation_error.
    temp5 = handle3.
    temp6 = handle2.
    temp2 = handle.
    temp3 = uname.
    SELECT SINGLE id
      FROM /z2ui5/utk4 INTO lv_id
       WHERE
        uname = temp3
        AND handle = temp2
        AND handle2 = temp6 "#EC WARNOK
        AND handle3 = temp5 ##SUBRC_OK.

    CLEAR temp10.
    temp10-uname = uname.
    temp10-handle = handle.
    temp10-handle2 = handle2.
    temp10-handle3 = handle3.
    ls_db = temp10.
    " the declared static exception of xml_stringify (data it cannot
    " serialize) left save( ) as CX_SY_NO_HANDLER
    TRY.
        ls_db-data = /z2ui5/cl_utk_util_context=>xml_stringify( data ).
      CATCH cx_transformation_error INTO x.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING val      = `DB_SAVE_FAILED - the data cannot be serialized`
                    previous = x.
    ENDTRY.

    " The table's key is the id alone, and nothing locks the handles: two
    " saves of the same handles running in parallel both found no row,
    " each inserted one under a random id, and from then on save and
    " load_by_handle picked either row - a lost update that looked like
    " random data. An id derived from the handles makes the second MODIFY
    " an update of the first. A row that already exists keeps its id
    IF lv_id IS NOT INITIAL.
      ls_db-id = lv_id.
    ELSE.
      ls_db-id = get_id_by_handle( ls_db ).
    ENDIF.

    MODIFY /z2ui5/utk4 FROM ls_db.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING
          val = `DB_SAVE_FAILED`.
    ENDIF.

    IF check_commit = abap_true.
      COMMIT WORK AND WAIT.
    ENDIF.

    result = ls_db-id.

  ENDMETHOD.


  METHOD get_id_by_handle.

    " each handle with its length in front, so that no two tuples give the
    " same text; SHA-256 in hex, its first 32 characters fill the id
    DATA lv_key TYPE string.
    DATA lv_hash TYPE string.
    lv_key = |{ strlen( is_db-uname ) }:{ is_db-uname }|
                && |{ strlen( is_db-handle ) }:{ is_db-handle }|
                && |{ strlen( is_db-handle2 ) }:{ is_db-handle2 }|
                && |{ strlen( is_db-handle3 ) }:{ is_db-handle3 }|.
    lv_hash = to_upper( /z2ui5/cl_utk_util_context=>hash_string( lv_key ) ).

    " no digest class answers: hash_string gives the text back - a random
    " id then, as before
    IF strlen( lv_hash ) = 64 AND lv_hash CO `0123456789ABCDEF`.
      result = lv_hash(32).
    ELSE.
      result = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
