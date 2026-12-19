"! A sap.m.MessageStrip in the page of an app: a text, its type and whether it
"! is shown. The app keeps the strip as a public attribute (the view binds
"! its attributes), sets it in its events and renders it into its own view
"! with set_output( ), as it does with the select-options of
"! z2ui5_cl_utk_var_filter.
"!
"! set_by_msg( ) fills it from messages in any format msg_get_t( ) takes -
"! a BAPIRET2 table, sy, an exception, a table of texts: the texts joined,
"! the type of the worst message. set_texts( ) takes a table of texts and
"! the one type they share. clear( ) hides it.
"!
"! More than one message: the strip shows a link "n messages" that opens
"! them one by one in z2ui5_cl_utk_pop_messages. The host hands its events
"! to main( ) first - it opens the popup on the link and answers
"! abap_true; back from the popup the host displays its view again, as
"! after any popup.
CLASS /z2ui5/cl_utk_msg_strip DEFINITION PUBLIC FINAL CREATE PUBLIC.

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
    "! the messages one by one - for the popup of the link
    DATA mt_msg     TYPE /z2ui5/cl_utk_pop_messages=>ty_t_msg.
    "! the text of the link, e.g. "3 messages" - empty: no link
    DATA mv_link    TYPE string.
    "! abap_true while there is more than one message
    DATA mv_link_visible TYPE abap_bool.
    "! this strip among others in a view - the argument of its link event
    DATA mv_id      TYPE string.

    CONSTANTS:
      "! the event of the link; its argument is mv_id
      cv_event_details TYPE string VALUE `UTK_MSG_STRIP_DETAILS`.

    CLASS-METHODS factory
      IMPORTING
        val           TYPE clike     OPTIONAL
        type          TYPE clike     DEFAULT `Information`
          PREFERRED PARAMETER val
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_msg_strip.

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

    "! shows texts joined by a blank, all of one type of cs_type - with a
    "! link to them one by one when there is more than one; empty rows are
    "! left out, no text hides the strip
    "! @parameter val | a table of texts (string or character-like rows)
    METHODS set_texts
      IMPORTING
        val  TYPE STANDARD TABLE
        type TYPE clike DEFAULT `Information`.

    "! hides the strip and forgets its text
    METHODS clear.

    "! the event of the link: opens the messages in z2ui5_cl_utk_pop_messages
    "! and answers abap_true; abap_false for any other event
    "! @parameter title | the title of the popup
    METHODS main
      IMPORTING
        client        TYPE REF TO /z2ui5/if_client
        title         TYPE clike DEFAULT `Messages`
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! abap_true when the strip shows an error
    METHODS is_error
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the MessageStrip into the view given, bound to this instance - the app
    "! holds the instance in a public attribute
    "! @parameter style_class | the CSS classes of the strip, its margin
    METHODS set_output
      IMPORTING
        client      TYPE REF TO /z2ui5/if_client
        view        TYPE REF TO /z2ui5/cl_ui5_view_builder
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

    "! the link from the messages kept
    METHODS link_set.

ENDCLASS.


CLASS /z2ui5/cl_utk_msg_strip IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT result.
    result->mv_id = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    result->set( val  = val
                 type = type ).

  ENDMETHOD.

  METHOD set.
    DATA temp1 TYPE xsdboolean.

    mv_text = val.
    mv_type = type.
    IF mv_type IS INITIAL.
      mv_type = cs_type-information.
    ENDIF.
    temp1 = boolc( mv_text IS NOT INITIAL ).
    mv_visible = temp1.
    CLEAR mt_msg.
    link_set( ).

  ENDMETHOD.

  METHOD set_by_msg.

    DATA lv_text TYPE string.
    DATA lv_type TYPE string.
    DATA lt_msg  TYPE /z2ui5/cl_utk_util_context=>ty_t_msg.
    DATA ls_msg  TYPE /z2ui5/cl_utk_util_context=>ty_s_msg.
    DATA ls_row  TYPE /z2ui5/cl_utk_pop_messages=>ty_s_msg.

    text_of_msg( EXPORTING val  = val
                 IMPORTING text = lv_text
                           type = lv_type ).
    set( val  = lv_text
         type = lv_type ).

    lt_msg = /z2ui5/cl_utk_util_context=>msg_get_t( val ).
    LOOP AT lt_msg INTO ls_msg.
      IF ls_msg-text IS INITIAL.
        CONTINUE.
      ENDIF.
      CLEAR ls_row.
      ls_row-type  = /z2ui5/cl_utk_util_context=>ui5_get_msg_type( ls_msg-type ).
      ls_row-title = ls_msg-text.
      INSERT ls_row INTO TABLE mt_msg.
    ENDLOOP.
    link_set( ).

  ENDMETHOD.

  METHOD set_texts.

    DATA lv_text TYPE string.
    DATA lv_line TYPE string.
    DATA lt_text TYPE string_table.
    DATA ls_row  TYPE /z2ui5/cl_utk_pop_messages=>ty_s_msg.
    FIELD-SYMBOLS <line> TYPE any.

    " an empty row is no message - it would add a blank to the text, and
    " rows that are all empty would show the strip without a text
    LOOP AT val ASSIGNING <line>.
      lv_line = <line>.
      IF lv_line IS INITIAL.
        CONTINUE.
      ENDIF.
      INSERT lv_line INTO TABLE lt_text.
    ENDLOOP.
    lv_text = concat_lines_of( table = lt_text
                               sep   = ` ` ).
    set( val  = lv_text
         type = type ).

    LOOP AT lt_text INTO lv_line.
      CLEAR ls_row.
      ls_row-type  = mv_type.
      ls_row-title = lv_line.
      INSERT ls_row INTO TABLE mt_msg.
    ENDLOOP.
    link_set( ).

  ENDMETHOD.

  METHOD link_set.

    DATA temp2 TYPE xsdboolean.
    temp2 = boolc( lines( mt_msg ) > 1 ).
    mv_link_visible = temp2.
    IF mv_link_visible = abap_true.
      mv_link = |{ lines( mt_msg ) } messages|.
    ELSE.
      CLEAR mv_link.
    ENDIF.

  ENDMETHOD.

  METHOD main.

    DATA lo_popup TYPE REF TO /z2ui5/cl_utk_pop_messages.
    DATA lt_none  TYPE string_table.

    IF client->get_event( ) <> cv_event_details OR client->get_event_arg( ) <> mv_id.
      RETURN.
    ENDIF.
    result = abap_true.

    lo_popup = /z2ui5/cl_utk_pop_messages=>factory( i_messages = lt_none
                                                   i_title    = title ).
    lo_popup->mt_msg = mt_msg.
    client->nav_app_call( lo_popup ).

  ENDMETHOD.

  METHOD clear.

    set( `` ).

  ENDMETHOD.

  METHOD is_error.

    DATA temp3 TYPE xsdboolean.
    temp3 = boolc( mv_visible = abap_true AND mv_type = cs_type-error ).
    result = temp3.

  ENDMETHOD.

  METHOD set_output.

    DATA temp1 TYPE string_table.
    CLEAR temp1.
    INSERT mv_id INTO TABLE temp1.
    view->ele( `MessageStrip`
        )->a( n = `text`     v = client->_bind( mv_text )
        )->a( n = `type`     v = client->_bind( mv_type )
        )->a( n = `visible`  v = client->_bind( mv_visible )
        )->a( n = `showIcon` v = `true`
        )->a( n = `class`    v = style_class
        )->ele( `link`
            )->tag( `Link`
                )->a( n = `text`    v = client->_bind( mv_link )
                )->a( n = `visible` v = client->_bind( mv_link_visible )
                )->a( n = `press`   v = client->_event( val   = cv_event_details
                                                        t_arg = temp1 ) ).

  ENDMETHOD.

  METHOD text_of_msg.

    DATA lt_msg TYPE /z2ui5/cl_utk_util_context=>ty_t_msg.
    DATA ls_msg TYPE /z2ui5/cl_utk_util_context=>ty_s_msg.
    DATA lv_type TYPE string.

    CLEAR: text, type.
    type = cs_type-information.

    lt_msg = /z2ui5/cl_utk_util_context=>msg_get_t( val ).
    LOOP AT lt_msg INTO ls_msg.
      IF ls_msg-text IS INITIAL.
        CONTINUE.
      ENDIF.
      IF text IS INITIAL.
        text = ls_msg-text.
      ELSE.
        text = |{ text } { ls_msg-text }|.
      ENDIF.
      lv_type = /z2ui5/cl_utk_util_context=>ui5_get_msg_type( ls_msg-type ).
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
