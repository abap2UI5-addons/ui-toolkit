"! Create, read, update and remove keyed text records in one app session.
CLASS /z2ui5/cl_utk_crud DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_serializable_object.
    TYPES:
      BEGIN OF ty_s_row,
        id       TYPE string,
        content  TYPE string,
        revision TYPE i,
      END OF ty_s_row.
    TYPES ty_t_row TYPE SORTED TABLE OF ty_s_row WITH UNIQUE KEY id.
    "! Create a record. Duplicate or blank keys raise an exception.
    METHODS add IMPORTING id TYPE string
                          content TYPE string.
    "! Read a snapshot by key.
    METHODS get IMPORTING id TYPE string RETURNING VALUE(result) TYPE ty_s_row.
    "! List a copy of the current records in key order.
    METHODS list RETURNING VALUE(result) TYPE ty_t_row.
    "! Replace one record if its revision is still current.
    METHODS change IMPORTING row TYPE ty_s_row.
    "! Remove one record if its revision is still current.
    METHODS remove IMPORTING row TYPE ty_s_row.
    DATA mt_rows TYPE ty_t_row READ-ONLY.
    DATA mv_revision TYPE i READ-ONLY.
  PRIVATE SECTION.
    METHODS check_revision IMPORTING row TYPE ty_s_row.
ENDCLASS.

CLASS /z2ui5/cl_utk_crud IMPLEMENTATION.
  METHOD add.
    DATA lv_id TYPE string.
    DATA temp1 LIKE sy-subrc.
    DATA temp2 TYPE /z2ui5/cl_utk_crud=>ty_s_row.
    lv_id = condense( id ).
    IF NOT ( lv_id IS INITIAL ) AND NOT ( condense( content ) = `` ).
      READ TABLE mt_rows WITH KEY id = lv_id TRANSPORTING NO FIELDS.
      temp1 = sy-subrc.
    ENDIF.
    IF lv_id IS INITIAL OR condense( content ) = `` OR temp1 = 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `Enter a unique ID and a value`.
    ENDIF.
    mv_revision = mv_revision + 1.
    CLEAR temp2.
    temp2-id = lv_id.
    temp2-content = content.
    temp2-revision = mv_revision.
    INSERT temp2 INTO TABLE mt_rows.
  ENDMETHOD.

  METHOD get.
    DATA temp1 TYPE string.
    temp1 = condense( id ).
    READ TABLE mt_rows INTO result WITH TABLE KEY id = temp1.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `Unknown record`.
    ENDIF.
  ENDMETHOD.

  METHOD list.
    result = mt_rows.
  ENDMETHOD.

  METHOD check_revision.
    IF get( row-id )-revision <> row-revision.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `Record changed. Reload it first.`.
    ENDIF.
  ENDMETHOD.

  METHOD change.
    DATA temp3 TYPE /z2ui5/cl_utk_crud=>ty_s_row.
    check_revision( row ).
    IF condense( row-content ) = ``.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `Enter a value`.
    ENDIF.
    mv_revision = mv_revision + 1.
    CLEAR temp3.
    temp3-id = condense( row-id ).
    temp3-content = row-content.
    temp3-revision = mv_revision.
    MODIFY TABLE mt_rows FROM temp3.
  ENDMETHOD.

  METHOD remove.
    check_revision( row ).
    DELETE TABLE mt_rows WITH TABLE KEY id = condense( row-id ).
  ENDMETHOD.
ENDCLASS.
