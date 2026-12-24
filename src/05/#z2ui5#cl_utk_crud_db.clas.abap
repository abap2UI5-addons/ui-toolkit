"! Personal keyed text records in the current client. The caller owns the LUW.
CLASS /z2ui5/cl_utk_crud_db DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_serializable_object.
    TYPES:
      BEGIN OF ty_s_row,
        id TYPE string,
        content TYPE string,
        token TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.
    DATA scope_id TYPE string READ-ONLY.
    "! Select the application scope within the current user.
    METHODS constructor IMPORTING scope TYPE string.
    "! Create a record without overwriting an existing key.
    METHODS add IMPORTING id TYPE string
                          content TYPE string.
    "! Read a record and its current change token.
    METHODS get IMPORTING id TYPE string RETURNING VALUE(result) TYPE ty_s_row.
    "! Return the current user's records in this scope.
    METHODS list RETURNING VALUE(result) TYPE ty_t_row.
    "! Change the selected revision. A stale token leaves the row intact.
    METHODS change IMPORTING row TYPE ty_s_row.
    "! Delete the selected revision only.
    METHODS remove IMPORTING row TYPE ty_s_row.
  PRIVATE SECTION.
    METHODS key_of IMPORTING val TYPE string RETURNING VALUE(result) TYPE string.
    METHODS validate IMPORTING content TYPE string.
ENDCLASS.

CLASS /z2ui5/cl_utk_crud_db IMPLEMENTATION.
  METHOD constructor.
    scope_id = key_of( scope ).
  ENDMETHOD.

  METHOD key_of.
    result = condense( val ).
    IF result IS INITIAL OR strlen( result ) > 32.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `Enter a key of 1 to 32 characters`.
    ENDIF.
  ENDMETHOD.

  METHOD validate.
    IF condense( content ) = ``.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `Enter a value`.
    ENDIF.
  ENDMETHOD.

  METHOD add.
    DATA temp3 TYPE /z2ui5/utk5.
    DATA ls_row LIKE temp3.
    validate( content ).
    CLEAR temp3.
    temp3-uname = sy-uname.
    temp3-scope_id = scope_id.
    temp3-id = key_of( id ).
    temp3-content = content.
    temp3-token = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    ls_row = temp3.
    INSERT /z2ui5/utk5 FROM ls_row.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `This ID already exists`.
    ENDIF.
  ENDMETHOD.

  METHOD get.
    DATA lv_id TYPE string.
    DATA temp1 LIKE scope_id.
    lv_id = key_of( id ).
    temp1 = scope_id.
    SELECT SINGLE id content token FROM /z2ui5/utk5 INTO CORRESPONDING FIELDS OF result
      WHERE uname = sy-uname AND scope_id = temp1 AND id = lv_id.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `Record no longer available`.
    ENDIF.
    result-id = lv_id.
  ENDMETHOD.

  METHOD list.
    DATA temp2 LIKE scope_id.
    FIELD-SYMBOLS <row> LIKE LINE OF result.
    temp2 = scope_id.
    SELECT id content token FROM /z2ui5/utk5 INTO CORRESPONDING FIELDS OF TABLE result
      WHERE uname = sy-uname AND scope_id = temp2
      ORDER BY id.
    LOOP AT result ASSIGNING <row>.
      <row>-id = condense( <row>-id ).
    ENDLOOP.
  ENDMETHOD.

  METHOD change.
    DATA lv_id TYPE string.
    DATA lv_token TYPE string.
    DATA lv_scope LIKE scope_id.
    validate( row-content ).
    lv_id = key_of( row-id ).
    lv_token = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    lv_scope = scope_id.
    UPDATE /z2ui5/utk5 SET content = row-content, token = lv_token
      WHERE uname = sy-uname AND scope_id = lv_scope AND id = lv_id AND token = row-token.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `Record changed. Select it again.`.
    ENDIF.
  ENDMETHOD.

  METHOD remove.
    DATA lv_id TYPE string.
    DATA lv_scope LIKE scope_id.
    lv_id = key_of( row-id ).
    lv_scope = scope_id.
    DELETE FROM /z2ui5/utk5
      WHERE uname = sy-uname AND scope_id = lv_scope AND id = lv_id AND token = row-token.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `Record changed. Select it again.`.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
