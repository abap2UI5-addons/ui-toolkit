"! A sap.m.MessageStrip in the page of an app: a text, its type and whether it
"! is shown. The app keeps the strip as a public attribute (the view binds
"! its attributes), sets it in its events and renders it into its own view
"! with set_output( ), as it does with the select-options of
"! z2ui5_cl_utk_var_filter.
"!
"! set_by_msg( ) fills it from messages in any format msg_get_t( ) takes -
"! a BAPIRET2 table, sy, an exception, a table of texts: the texts joined,
"! the type of the worst message. clear( ) hides it.
CLASS z2ui5_cl_utk_msg_strip DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    " kept in the draft of the app that holds it
    INTERFACES if_serializable_object.

    CONSTANTS:
      "! the values of the property type of sap.m.MessageStrip
      BEGIN OF cs_type,
        information TYPE string VALUE `Information`,
        success     TYPE string VALUE `Success`,
        warning     TYPE string VALUE `Warning`,
        error       TYPE string VALUE `Error`,
      END OF cs_type.

    "! the text shown - bound by set_output( ), set by set( ) and set_by_msg( )
    DATA mv_text    TYPE string.
    "! one of cs_type
    DATA mv_type    TYPE string VALUE `Information`.
    "! abap_true while there is a text
    DATA mv_visible TYPE abap_bool.

    CLASS-METHODS factory
      IMPORTING
        val           TYPE clike     OPTIONAL
        type          TYPE clike     DEFAULT `Information`
          PREFERRED PARAMETER val
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_msg_strip.

    "! shows a text of a type of cs_type - an empty text hides the strip
    METHODS set
      IMPORTING
        val  TYPE clike
        type TYPE clike DEFAULT `Information`.

    "! shows the messages given: their texts joined by a blank, the type of the
    "! worst of them (error before warning before success before information);
    "! no message hides the strip
    METHODS set_by_msg
      IMPORTING
        val TYPE any.

    "! hides the strip and forgets its text
    METHODS clear.

    "! abap_true when the strip shows an error
    METHODS is_error
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the MessageStrip into the view given, bound to this instance - the app
    "! holds the instance in a public attribute
    "! @parameter style_class | the CSS classes of the strip, its margin
    METHODS set_output
      IMPORTING
        client      TYPE REF TO z2ui5_if_client
        view        TYPE REF TO z2ui5_cl_ui5_view_builder
        style_class TYPE clike DEFAULT `sapUiSmallMarginBottom`.

    "! the text and type of a strip for messages in any format msg_get_t( )
    "! takes - what set_by_msg( ) shows, without an instance
    CLASS-METHODS text_of_msg
      IMPORTING
        val  TYPE any
      EXPORTING
        text TYPE string
        type TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

    CLASS-METHODS type_rank
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE i.

ENDCLASS.


CLASS z2ui5_cl_utk_msg_strip IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT result.
    result->set( val  = val
                 type = type ).

  ENDMETHOD.

  METHOD set.

    mv_text = val.
    mv_type = type.
    IF mv_type IS INITIAL.
      mv_type = cs_type-information.
    ENDIF.
    mv_visible = xsdbool( mv_text IS NOT INITIAL ).

  ENDMETHOD.

  METHOD set_by_msg.

    DATA lv_text TYPE string.
    DATA lv_type TYPE string.

    text_of_msg( EXPORTING val  = val
                 IMPORTING text = lv_text
                           type = lv_type ).
    set( val  = lv_text
         type = lv_type ).

  ENDMETHOD.

  METHOD clear.

    set( `` ).

  ENDMETHOD.

  METHOD is_error.

    result = xsdbool( mv_visible = abap_true AND mv_type = cs_type-error ).

  ENDMETHOD.

  METHOD set_output.

    view->tag( `MessageStrip`
        )->a( n = `text`     v = client->_bind( mv_text )
        )->a( n = `type`     v = client->_bind( mv_type )
        )->a( n = `visible`  v = client->_bind( mv_visible )
        )->a( n = `showIcon` v = `true`
        )->a( n = `class`    v = style_class ).

  ENDMETHOD.

  METHOD text_of_msg.

    DATA lt_msg TYPE z2ui5_cl_utk_util_context=>ty_t_msg.
    DATA ls_msg TYPE z2ui5_cl_utk_util_context=>ty_s_msg.
    DATA lv_type TYPE string.

    CLEAR: text, type.
    type = cs_type-information.

    lt_msg = z2ui5_cl_utk_util_context=>msg_get_t( val ).
    LOOP AT lt_msg INTO ls_msg.
      IF ls_msg-text IS INITIAL.
        CONTINUE.
      ENDIF.
      IF text IS INITIAL.
        text = ls_msg-text.
      ELSE.
        text = |{ text } { ls_msg-text }|.
      ENDIF.
      lv_type = z2ui5_cl_utk_util_context=>ui5_get_msg_type( ls_msg-type ).
      IF type_rank( lv_type ) > type_rank( type ).
        type = lv_type.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD type_rank.

    CASE val.
      WHEN cs_type-error.
        result = 4.
      WHEN cs_type-warning.
        result = 3.
      WHEN cs_type-success.
        result = 2.
      WHEN OTHERS.
        result = 1.
    ENDCASE.

  ENDMETHOD.

ENDCLASS.
