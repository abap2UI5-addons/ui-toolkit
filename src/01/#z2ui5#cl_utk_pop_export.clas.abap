"! Export an internal table as an Excel workbook (.xlsx): the popup shows
"! the columns of the table, the user picks the ones the file gets, names
"! their headers and the file, and the browser downloads it.
"!   client->nav_app_call( z2ui5_cl_utk_pop_export=>factory( i_tab       = mt_order
"!                                                           i_file_name = `orders.xlsx` ) ).
"!   ...
"!   DATA(lo_export) = CAST z2ui5_cl_utk_pop_export( client->get_app_prev( ) ).
"!   IF lo_export->check_confirmed( ) = abap_true.
"!     " the file was handed to the browser - lo_export->value_string( ) is its name
"!   ENDIF.
"! The file is written in the backend with z2ui5_cl_utk_util_xlsx - no
"! library of the frontend, so it runs on every UI5, OpenUI5 included. A
"! number is a number cell, a date a date, a flag a boolean.
"!
"! The columns and the file are static methods without a client
"! (columns_by_tab( ), xlsx_by_columns( ), file_name( )) - an app that does
"! not need the popup calls them itself.
CLASS /z2ui5/cl_utk_pop_export DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.
    " abap2ui5lint-disable unbound-public-attribute -- a popup's attributes are its interface to the app that called it, which reads them once the popup returns
    INTERFACES /z2ui5/if_app.

    TYPES:
      "! a field of the table that can be exported
      BEGIN OF ty_s_field,
        "! the component of the line
        name  TYPE string,
        "! the header of its column - empty: the medium text of its data
        "! element, else the name
        label TYPE string,
      END OF ty_s_field.
    TYPES ty_t_field TYPE STANDARD TABLE OF ty_s_field WITH DEFAULT KEY.

    TYPES:
      "! a column of the file as the popup offers it
      BEGIN OF ty_s_column,
        "! the component of the line
        name     TYPE string,
        "! the text of its header cell - empty: the name
        header   TYPE string,
        "! the file gets the column
        selected TYPE abap_bool,
      END OF ty_s_column.
    TYPES ty_t_column TYPE STANDARD TABLE OF ty_s_column WITH DEFAULT KEY.

    TYPES:
      "! what the popup did
      BEGIN OF ty_s_result,
        check_confirmed TYPE abap_bool,
        "! the name the browser saved the file under
        file_name       TYPE string,
        "! the rows the file has, without the header row
        rows            TYPE i,
        "! the columns as the user left them
        t_column        TYPE ty_t_column,
      END OF ty_s_result.

    "! @parameter i_tab                 | the rows to export - a table of a flat structure
    "! @parameter i_fields              | the columns offered, in this order, with their headers -
    "!                                    empty: every elementary component, headed by its data element
    "! @parameter i_file_name           | the name the file is offered under - `.xlsx` is added
    "! @parameter i_sheet_name          | the name of the sheet - empty: Sheet1
    "! @parameter i_event_confirm       | the event the popup leaves with after the download (empty: none)
    "! @parameter i_event_cancel        | the event it leaves with when cancelled (empty: none)
    "! Raises z2ui5_cx_utk_util_error: i_tab is no table of structures, or i_fields names a
    "!                                    component the line has not or that is not elementary
    CLASS-METHODS factory
      IMPORTING
        i_tab                 TYPE ANY TABLE
        i_fields              TYPE ty_t_field OPTIONAL
        i_file_name           TYPE string     DEFAULT `export.xlsx`
        i_sheet_name          TYPE string     OPTIONAL
        i_title               TYPE string     DEFAULT `Export`
        i_text                TYPE string     DEFAULT `Choose the columns of the file:`
        i_button_text_confirm TYPE string     DEFAULT `Export`
        i_button_text_cancel  TYPE string     DEFAULT `Cancel`
        i_event_confirm       TYPE string     OPTIONAL
        i_event_cancel        TYPE string     OPTIONAL
      RETURNING
        VALUE(r_result)       TYPE REF TO /z2ui5/cl_utk_pop_export.

    " check_confirmed( ) - the file was handed to the browser; value( ) -
    " unbound; value_string( ) - the name of the file
    "! abap_true when the user pressed Export and the browser got the file;
    "! abap_false when cancelled or closed
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! unbound - the file went to the browser, nothing comes back
    METHODS value
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! the name of the file, empty unless confirmed
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.

    METHODS result
      RETURNING
        VALUE(result) TYPE ty_s_result.

    "! The columns of a table: every elementary component of its line, or
    "! the ones fields names, in that order - each selected, headed by the
    "! label given, the medium text of its data element or its name.
    "! Raises z2ui5_cx_utk_util_error: see factory( )
    CLASS-METHODS columns_by_tab
      IMPORTING
        tab           TYPE ANY TABLE
        fields        TYPE ty_t_field OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_column.

    "! The workbook of the rows, one sheet with the selected columns in
    "! their order under a header row.
    "! @parameter sheet         | the name of the sheet - empty: Sheet1
    "! @parameter freeze_header | the header row stays in place while the sheet scrolls
    "! @parameter auto_filter   | a filter in the header row
    "! Raises z2ui5_cx_utk_util_error: no column is selected
    CLASS-METHODS xlsx_by_columns
      IMPORTING
        tab           TYPE ANY TABLE
        t_column      TYPE ty_t_column
        sheet         TYPE clike     OPTIONAL
        freeze_header TYPE abap_bool DEFAULT abap_true
        auto_filter   TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE xstring.

    "! A name a file can have: without \ / : * ? " < > | and the blanks
    "! around it, ending in .xlsx - `export.xlsx` when nothing is left.
    CLASS-METHODS file_name
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    DATA ms_result        TYPE ty_s_result.
    "! the rows to export, a table of the line type of i_tab
    DATA mr_value         TYPE REF TO data.
    DATA mt_column        TYPE ty_t_column.
    DATA mv_file_name     TYPE string.
    DATA mv_sheet_name    TYPE string.
    DATA mv_freeze_header TYPE abap_bool.
    DATA mv_auto_filter   TYPE abap_bool.
    " abap2ui5lint-enable unbound-public-attribute

  PROTECTED SECTION.
    DATA client              TYPE REF TO /z2ui5/if_client.
    DATA title               TYPE string.
    DATA question_text       TYPE string.
    DATA button_text_confirm TYPE string.
    DATA button_text_cancel  TYPE string.
    DATA event_confirm       TYPE string.
    DATA event_canceled      TYPE string.
    DATA mv_error            TYPE string.

    METHODS view_display.

    "! writes the file and hands it to the browser - mv_error when it cannot
    METHODS on_confirm.

    "! closes the popup and goes back to the app, with the event if any
    METHODS leave
      IMPORTING
        event TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_pop_export IMPLEMENTATION.

  METHOD factory.

    FIELD-SYMBOLS <value> TYPE ANY TABLE.

    CREATE OBJECT r_result.
    r_result->mt_column           = columns_by_tab( tab    = i_tab
                                                    fields = i_fields ).
    r_result->title               = i_title.
    r_result->question_text       = i_text.
    r_result->button_text_confirm = i_button_text_confirm.
    r_result->button_text_cancel  = i_button_text_cancel.
    r_result->event_confirm       = i_event_confirm.
    r_result->event_canceled      = i_event_cancel.
    r_result->mv_file_name        = file_name( i_file_name ).
    r_result->mv_sheet_name       = i_sheet_name.
    r_result->mv_freeze_header    = abap_true.
    r_result->mv_auto_filter      = abap_true.

    " a copy of the rows - the popup lives over several roundtrips
    r_result->mr_value = /z2ui5/cl_utk_util_context=>conv_copy_ref_data( i_tab ).
    ASSIGN r_result->mr_value->* TO <value>.
    <value> = i_tab.
    r_result->ms_result-rows = lines( i_tab ).

  ENDMETHOD.

  METHOD check_confirmed.

    result = ms_result-check_confirmed.

  ENDMETHOD.

  METHOD value.

    " no value - the reference stays unbound
    CLEAR result.

  ENDMETHOD.

  METHOD value_string.

    IF ms_result-check_confirmed = abap_true.
      result = ms_result-file_name.
    ENDIF.

  ENDMETHOD.

  METHOD result.

    result = ms_result.

  ENDMETHOD.

  METHOD columns_by_tab.

    DATA lt_comp   TYPE abap_component_tab.
    DATA ls_comp   LIKE LINE OF lt_comp.
    DATA lt_field  TYPE ty_t_field.
    DATA ls_field  TYPE ty_s_field.
    DATA ls_column TYPE ty_s_column.
    DATA lv_given  TYPE abap_bool.
    DATA lx_error  TYPE REF TO cx_root.

    TRY.
        lt_comp = /z2ui5/cl_utk_util_context=>rtti_get_t_attri_by_any( tab ).
      CATCH cx_root INTO lx_error.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val      = `The table to export has to be a table of structures`
            previous = lx_error.
    ENDTRY.

    lt_field = fields.
    IF lt_field IS INITIAL.
      LOOP AT lt_comp INTO ls_comp.
        IF ls_comp-type->kind <> cl_abap_typedescr=>kind_elem.
          CONTINUE.
        ENDIF.
        CLEAR ls_field.
        ls_field-name = ls_comp-name.
        INSERT ls_field INTO TABLE lt_field.
      ENDLOOP.
    ELSE.
      lv_given = abap_true.
    ENDIF.

    LOOP AT lt_field INTO ls_field.
      CLEAR ls_column.
      ls_column-name = to_upper( /z2ui5/cl_utk_util_context=>c_trim( ls_field-name ) ).
      CLEAR ls_comp.
      READ TABLE lt_comp INTO ls_comp WITH KEY name = ls_column-name.
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val = |{ ls_column-name } is no component of the table to export|.
      ENDIF.
      IF ls_comp-type->kind <> cl_abap_typedescr=>kind_elem.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val = |{ ls_column-name } is no elementary component - it cannot be exported|.
      ENDIF.
      IF lv_given = abap_true.
        READ TABLE result WITH KEY name = ls_column-name TRANSPORTING NO FIELDS.
        IF sy-subrc = 0.
          RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
            EXPORTING
              val = |{ ls_column-name } is named twice in the fields to export|.
        ENDIF.
      ENDIF.

      ls_column-header = ls_field-label.
      IF ls_column-header IS INITIAL.
        ls_column-header = /z2ui5/cl_utk_util_context=>rtti_get_label_by_descr( ls_comp-type ).
      ENDIF.
      IF ls_column-header IS INITIAL.
        ls_column-header = ls_column-name.
      ENDIF.
      ls_column-selected = abap_true.
      INSERT ls_column INTO TABLE result.
    ENDLOOP.

    IF result IS INITIAL.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING
          val = `The table to export has no elementary component`.
    ENDIF.

  ENDMETHOD.

  METHOD xlsx_by_columns.

    DATA ls_layout TYPE /z2ui5/cl_utk_util_xlsx=>ty_s_layout.
    DATA ls_xlsx   TYPE /z2ui5/cl_utk_util_xlsx=>ty_s_column.
    DATA ls_column TYPE ty_s_column.
    DATA lx_error  TYPE REF TO cx_root.

    LOOP AT t_column INTO ls_column WHERE selected = abap_true.
      CLEAR ls_xlsx.
      ls_xlsx-name   = to_upper( ls_column-name ).
      ls_xlsx-header = ls_column-header.
      IF ls_xlsx-header IS INITIAL.
        ls_xlsx-header = ls_xlsx-name.
      ENDIF.
      INSERT ls_xlsx INTO TABLE ls_layout-t_column.
    ENDLOOP.
    IF ls_layout-t_column IS INITIAL.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING
          val = `Choose at least one column`.
    ENDIF.

    ls_layout-freeze_header = freeze_header.
    ls_layout-auto_filter   = auto_filter.

    TRY.
        result = /z2ui5/cl_utk_util_xlsx=>factory(
            )->add_sheet( val    = tab
                          name   = sheet
                          layout = ls_layout
            )->get_xlsx( ).
      CATCH cx_root INTO lx_error.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val      = lx_error->get_text( )
            previous = lx_error.
    ENDTRY.

  ENDMETHOD.

  METHOD file_name.

    " what Windows does not take in a file name
    CONSTANTS lc_refused TYPE string VALUE `\/:*?"<>|`.
    DATA lv_char TYPE string.

    result = val.
    DO strlen( lc_refused ) TIMES.
      lv_char = substring( val = lc_refused
                           off = sy-index - 1
                           len = 1 ).
      REPLACE ALL OCCURRENCES OF lv_char IN result WITH ``.
    ENDDO.
    result = /z2ui5/cl_utk_util_context=>c_trim( result ).
    IF result IS INITIAL.
      result = `export`.
    ENDIF.
    IF to_lower( result ) NP `*.xlsx`.
      result = result && `.xlsx`.
    ENDIF.

  ENDMETHOD.

  METHOD on_confirm.

    DATA lv_xlsx  TYPE xstring.
    DATA lx_error TYPE REF TO /z2ui5/cx_utk_util_error.
    FIELD-SYMBOLS <value> TYPE ANY TABLE.
    DATA temp11 TYPE string_table.
    DATA temp1 LIKE LINE OF temp11.
    DATA temp13 TYPE string_table.

    CLEAR mv_error.
    ASSIGN mr_value->* TO <value>.
    TRY.
        lv_xlsx = xlsx_by_columns( tab           = <value>
                                   t_column      = mt_column
                                   sheet         = mv_sheet_name
                                   freeze_header = mv_freeze_header
                                   auto_filter   = mv_auto_filter ).
      CATCH /z2ui5/cx_utk_util_error INTO lx_error.
        mv_error = lx_error->get_text( ).
        RETURN.
    ENDTRY.

    mv_file_name = file_name( mv_file_name ).
    ms_result-file_name = mv_file_name.
    ms_result-t_column  = mt_column.

    " The browser saves the file through the DOWNLOAD_B64_FILE frontend
    " action. The popup stays open for this response and closes on
    " CALLBACK_DOWNLOAD, which the client timer fires right after the
    " download has been handed over: the actions an app queues do not
    " survive its own nav_app_leave( ), so the download and the leave cannot
    " share one roundtrip (as in z2ui5_cl_utk_pop_file_dl).
    CLEAR temp11.
    temp1 = |data:{ /z2ui5/cl_utk_util_xlsx=>mime_type };base64,| &&
/z2ui5/cl_utk_util_context=>conv_encode_x_base64( lv_xlsx ).
    INSERT temp1 INTO TABLE temp11.
    INSERT mv_file_name INTO TABLE temp11.
    client->follow_up_action(
        val   = /z2ui5/if_client=>cs_event-download_b64_file
        t_arg = temp11 ).
    CLEAR temp13.
    INSERT `CALLBACK_DOWNLOAD` INTO TABLE temp13.
    INSERT `0` INTO TABLE temp13.
    client->follow_up_action(
        val   = /z2ui5/if_client=>cs_event-start_timer
        t_arg = temp13 ).

  ENDMETHOD.

  METHOD leave.

    " the rows are not kept with the app that called
    CLEAR mr_value.

    client->popup_destroy( ).
    IF event IS INITIAL.
      client->nav_app_leave( ).
    ELSE.
      client->nav_app_leave( event = event ).
    ENDIF.

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " a restored draft (browser Forward, a reload): the popup went with
      " the page - show it again
      view_display( ).
      RETURN.
    ENDIF.

    CASE client->get( )-event.

      " raised by the start_timer follow-up action of on_confirm( )
      WHEN `CALLBACK_DOWNLOAD`.
        ms_result-check_confirmed = abap_true.
        leave( event_confirm ).

      WHEN `BUTTON_CONFIRM`.
        on_confirm( ).
        IF mv_error IS NOT INITIAL.
          view_display( ).
        ENDIF.

      WHEN `BUTTON_CANCEL`.
        ms_result-check_confirmed = abap_false.
        leave( event_canceled ).

    ENDCASE.

  ENDMETHOD.

  METHOD view_display.

    DATA popup   TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA content TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA lo_table TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA cells   TYPE REF TO /z2ui5/cl_ui5_view_builder.

    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core`
            )->ele( `Dialog`
                )->a( n = `title`        t = title
                )->a( n = `contentWidth` v = `40rem`
                )->a( n = `resizable`    v = `true`
                )->a( n = `draggable`    v = `true`
                )->a( n = `afterClose`   v = client->_event( `BUTTON_CANCEL` ) ).

    content = popup->ele( `content`
        )->ele( `VBox`
            )->a( n = `class` v = `sapUiSmallMargin` ).

    content->tag( `Label`
        )->a( n = `text` v = `File name`
    )->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_file_name )
    )->tag( `Label`
        )->a( n = `text` v = `Sheet`
    )->tag( `Input`
        )->a( n = `value`       v = client->_bind( mv_sheet_name )
        )->a( n = `placeholder` v = `Sheet1`
    )->tag( `CheckBox`
        )->a( n = `text`     v = `Freeze the header row`
        )->a( n = `selected` v = client->_bind( mv_freeze_header )
    )->tag( `CheckBox`
        )->a( n = `text`     v = `Filter in the header row`
        )->a( n = `selected` v = client->_bind( mv_auto_filter ) ).

    IF mv_error IS NOT INITIAL.
      content->tag( `MessageStrip`
          )->a( n = `text`  t = mv_error
          )->a( n = `type`  v = `Error`
          )->a( n = `class` v = `sapUiSmallMarginTop` ).
    ENDIF.

    content->tag( `Label`
        )->a( n = `text`  t = question_text
        )->a( n = `class` v = `sapUiSmallMarginTop` ).

    lo_table = content->ele( `Table`
        )->a( n = `headerText` t = |{ ms_result-rows } rows|
        )->a( n = `items`      v = client->_bind( mt_column ) ).

    lo_table->ele( `columns`
        )->ele( `Column`
            )->a( n = `width` v = `4rem`
            )->tag( `Text`
                )->a( n = `text` v = `Export`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Header`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Field` ).

    cells = lo_table->ele( `items`
        )->ele( `ColumnListItem`
            )->a( n = `vAlign` v = `Middle`
            )->ele( `cells` ).
    cells->tag( `CheckBox`
        )->a( n = `selected` v = `{SELECTED}` ).
    cells->tag( `Input`
        )->a( n = `value`   v = `{HEADER}`
        )->a( n = `enabled` v = `{SELECTED}` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{NAME}` ).

    popup->ele( `buttons`
        )->tag( `Button`
            )->a( n = `text`  t = button_text_cancel
            )->a( n = `press` v = client->_event( `BUTTON_CANCEL` )
        )->tag( `Button`
            )->a( n = `text`  t = button_text_confirm
            )->a( n = `icon`  v = `sap-icon://excel-attachment`
            )->a( n = `press` v = client->_event( `BUTTON_CONFIRM` )
            )->a( n = `type`  v = `Emphasized` ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
