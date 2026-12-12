"! Sample: z2ui5_cl_utk_pop_range - Select-Options. Open Popup edits the
"! range in the popup. Below it the helpers of the popup an app calls
"! without it - they are static and need no client: a pasted text as lines
"! (rows_from_text( )), picked values as lines (rows_add_values( )), a value
"! into one line (row_set_value( )), the lines into a range and back
"! (rows_to_range( ), rows_from_range( )) and a line appended to a range
"! (line_append( )). The lines are the popup's own form of a range: text,
"! with a key per line.
CLASS /z2ui5/cl_utk_app_smp_35 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    "! the text to paste - values separated by line breaks, tabs or semicolons
    DATA mv_text  TYPE string.
    "! the lines, as the popup keeps them
    DATA mt_row   TYPE /z2ui5/cl_utk_pop_range=>ty_t_row.
    "! the range as text, and what the helper called last did
    DATA mv_range TYPE string.
    DATA mv_info  TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    DATA mt_range TYPE /z2ui5/cl_utk_util_context=>ty_t_range.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

    "! mt_range as the text the page shows
    METHODS range_text.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_35 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mv_text = `LH;AA;U*`.
      mv_info = `Call a helper - the lines and the range show what it did.`.
      range_text( ).
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
      " true only on the way back from the popup - not on the first start
      " or on a restore, where get_app_prev( ) is no popup
      IF client->check_on_nav_back( ) IS NOT INITIAL.
        on_navigation( ).
      ENDIF.
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.


  METHOD on_event.

    DATA lv_error TYPE string.
        DATA temp1 TYPE string_table.
          FIELD-SYMBOLS <temp3> LIKE LINE OF mt_row.
          DATA temp4 LIKE sy-tabix.
        DATA temp5 TYPE string.
            DATA lx_error TYPE REF TO cx_sy_conversion_error.

    CASE client->get( )-event.

      WHEN `POPUP`.
        client->nav_app_call( /z2ui5/cl_utk_pop_range=>factory( mt_range ) ).

      WHEN `FROM_TEXT`.
        " a pasted text as lines I EQ - I CP for a pattern (U*)
        mt_row  = /z2ui5/cl_utk_pop_range=>rows_from_text( mv_text ).
        mv_info = |rows_from_text( ): { lines( mt_row ) } line(s) from the text|.

      WHEN `ADD_VALUES`.
        " values picked with F4 as lines I EQ - an empty line is filled
        " first, a value that is there already is not added twice
        CLEAR temp1.
        INSERT `LH` INTO TABLE temp1.
        INSERT `SQ` INTO TABLE temp1.
        /z2ui5/cl_utk_pop_range=>rows_add_values( EXPORTING values = temp1
                                                 CHANGING  rows   = mt_row ).
        mv_info = `rows_add_values( ): LH and SQ added - LH only when it was not there`.

      WHEN `SET_VALUE`.
        " the value picked with F4 on one line - by the key of the line
        IF mt_row IS INITIAL.
          mv_info = `row_set_value( ): no line to set a value in`.
        ELSE.
          temp4 = sy-tabix.
          READ TABLE mt_row INDEX 1 ASSIGNING <temp3>.
          sy-tabix = temp4.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          /z2ui5/cl_utk_pop_range=>row_set_value( EXPORTING row_key = <temp3>-key
                                                           part    = /z2ui5/cl_utk_pop_range=>cs_part-low
                                                           value   = `QF`
                                                 CHANGING  rows    = mt_row ).
          mv_info = `row_set_value( ): QF is the lower limit of the first line`.
        ENDIF.

      WHEN `TO_RANGE`.
        " the lines into the range: empty lines dropped, EQ with a pattern
        " turned into CP - with an error the range stays as it was
        /z2ui5/cl_utk_pop_range=>rows_to_range( EXPORTING rows  = mt_row
                                                         upper = abap_true
                                               IMPORTING error = lv_error
                                               CHANGING  range = mt_range ).
        IF lv_error IS INITIAL.
          temp5 = |rows_to_range( ): the range has { lines( mt_range ) } line(s)|.
        ELSE.
          temp5 = |rows_to_range( ): { lv_error }|.
        ENDIF.
        mv_info = temp5.

      WHEN `APPEND`.
        " a line of the range itself - low and high converted to its type
        TRY.
            /z2ui5/cl_utk_pop_range=>line_append( EXPORTING option = `BT`
                                                           low    = `AA`
                                                           high   = `AZ`
                                                 CHANGING  range  = mt_range ).
            mv_info = `line_append( ): I BT AA - AZ appended to the range`.
          CATCH cx_sy_conversion_error INTO lx_error.
            mv_info = |line_append( ): { lx_error->get_text( ) }|.
        ENDTRY.

      WHEN `FROM_RANGE`.
        " the range as lines - what the popup starts with
        mt_row  = /z2ui5/cl_utk_pop_range=>rows_from_range( mt_range ).
        mv_info = |rows_from_range( ): { lines( mt_row ) } line(s) from the range|.

    ENDCASE.
    range_text( ).

  ENDMETHOD.


  METHOD on_navigation.

    DATA popup TYPE REF TO /z2ui5/cl_utk_pop_range.
    DATA range TYPE REF TO /z2ui5/cl_utk_util_context=>ty_t_range.

    popup ?= client->get_app_prev( ).
    IF popup->check_confirmed( ) = abap_false.
      client->message_toast_display( `Cancelled` ).
      RETURN.
    ENDIF.
    range ?= popup->value( ).
    mt_range = range->*.
    range_text( ).
    client->message_toast_display( |{ lines( mt_range ) } condition(s)| ).

  ENDMETHOD.


  METHOD range_text.
    DATA ls_range LIKE LINE OF mt_range.
      DATA temp6 TYPE string.

    CLEAR mv_range.
    LOOP AT mt_range INTO ls_range.
      IF ls_range-high IS NOT INITIAL.
        temp6 = | - { ls_range-high }|.
      ELSE.
        CLEAR temp6.
      ENDIF.
      mv_range = |{ mv_range }{ ls_range-sign } { ls_range-option } { ls_range-low }|
              && |{ temp6 }; |.
    ENDLOOP.
    IF mv_range IS INITIAL.
      mv_range = `(empty)`.
    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.

    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Popup Select-Options`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin`
        )->tag( `Title`
            )->a( n = `text` v = `The popup`
        )->tag( `Button`
            )->a( n = `text`  v = `Open Popup...`
            )->a( n = `press` v = client->_event( `POPUP` )
        )->tag( `ObjectStatus`
            )->a( n = `title` v = `The range`
            )->a( n = `text`  v = client->_bind( mv_range )
        )->tag( `Title`
            )->a( n = `text`  v = `The helpers, without the popup`
            )->a( n = `class` v = `sapUiMediumMarginTop`
        )->tag( `MessageStrip`
            )->a( n = `text`     v = client->_bind( mv_info )
            )->a( n = `showIcon` v = `true`
        )->tag( `Label`
            )->a( n = `text`     v = `Text to paste`
            )->a( n = `labelFor` v = `inpText`
        )->tag( `Input`
            )->a( n = `id`    v = `inpText`
            )->a( n = `value` v = client->_bind( mv_text )
            )->a( n = `width` v = `20rem` ).

    page->ele( `Table`
        )->a( n = `items`      v = client->_bind( mt_row )
        )->a( n = `noDataText` v = `No lines`
        )->ele( `headerToolbar`
            )->ele( `OverflowToolbar`
                )->tag( `Title`
                    )->a( n = `text` v = `Lines`
                )->tag( `ToolbarSpacer`
                )->tag( `Button`
                    )->a( n = `text`  v = `rows_from_text( )`
                    )->a( n = `press` v = client->_event( `FROM_TEXT` )
                )->tag( `Button`
                    )->a( n = `text`  v = `rows_add_values( )`
                    )->a( n = `press` v = client->_event( `ADD_VALUES` )
                )->tag( `Button`
                    )->a( n = `text`  v = `row_set_value( )`
                    )->a( n = `press` v = client->_event( `SET_VALUE` )
                )->tag( `Button`
                    )->a( n = `text`  v = `rows_to_range( )`
                    )->a( n = `type`  v = `Emphasized`
                    )->a( n = `press` v = client->_event( `TO_RANGE` )
                )->tag( `Button`
                    )->a( n = `text`  v = `line_append( )`
                    )->a( n = `press` v = client->_event( `APPEND` )
                )->tag( `Button`
                    )->a( n = `text`  v = `rows_from_range( )`
                    )->a( n = `press` v = client->_event( `FROM_RANGE` )
            )->end(
        )->end(
        )->ele( `columns`
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Sign`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Option`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `From`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `To`
            )->end(
        )->end(
        )->ele( `items`
            )->ele( `ColumnListItem`
                )->ele( `cells`
                    )->tag( `Text`
                        )->a( n = `text` v = `{SIGN}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{OPTION}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{LOW}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{HIGH}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
