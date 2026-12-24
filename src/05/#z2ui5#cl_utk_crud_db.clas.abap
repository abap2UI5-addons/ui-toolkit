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
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.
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
    validate( content ).
    DATA(ls_row) = VALUE /z2ui5/utk5( uname = sy-uname scope_id = scope_id id = key_of( id )
                                      content = content token = /z2ui5/cl_utk_util_context=>uuid_get_c32( ) ).
    INSERT /z2ui5/utk5 FROM @ls_row.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `This ID already exists`.
    ENDIF.
  ENDMETHOD.

  METHOD get.
    DATA(lv_id) = key_of( id ).
    SELECT SINGLE id, content, token FROM /z2ui5/utk5
      WHERE uname = @sy-uname AND scope_id = @scope_id AND id = @lv_id
      INTO CORRESPONDING FIELDS OF @result.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `Record no longer available`.
    ENDIF.
    result-id = lv_id.
  ENDMETHOD.

  METHOD list.
    SELECT id, content, token FROM /z2ui5/utk5
      WHERE uname = @sy-uname AND scope_id = @scope_id
      ORDER BY id INTO CORRESPONDING FIELDS OF TABLE @result.
    LOOP AT result ASSIGNING FIELD-SYMBOL(<row>).
      <row>-id = condense( <row>-id ).
    ENDLOOP.
  ENDMETHOD.

  METHOD change.
    validate( row-content ).
    DATA(lv_id) = key_of( row-id ).
    DATA(lv_token) = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    DATA(lv_scope) = scope_id.
    UPDATE /z2ui5/utk5 SET content = @row-content, token = @lv_token
      WHERE uname = @sy-uname AND scope_id = @lv_scope AND id = @lv_id AND token = @row-token.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `Record changed. Select it again.`.
    ENDIF.
  ENDMETHOD.

  METHOD remove.
    DATA(lv_id) = key_of( row-id ).
    DATA(lv_scope) = scope_id.
    DELETE FROM /z2ui5/utk5
      WHERE uname = @sy-uname AND scope_id = @lv_scope AND id = @lv_id AND token = @row-token.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error EXPORTING val = `Record changed. Select it again.`.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
