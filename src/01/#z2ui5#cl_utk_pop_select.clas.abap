"! Value selection - a hit list to pick one row or several from, the popup
"! behind a value help (F4), as an abap2UI5 popup app. The columns come from
"! the line type of the table (RTTI), their headers from the DDIC labels,
"! dates and times are shown in the user's format; the search filters on
"! the server across all columns and keeps the rows already picked. The
"! dialog holds the first 100 hits; with more, its title says how many there
"! are and the search narrows them. A column ZZSELKZ of the table preselects its rows
"! and is not shown:
"!   client->nav_app_call( z2ui5_cl_utk_pop_select=>factory( i_tab         = lt_carrier
"!                                                          i_title       = `Airline`
"!                                                          i_multiselect = abap_true ) ).
"!   ...
"!   DATA(ls_result) = CAST z2ui5_cl_utk_pop_select( client->get_app_prev( ) )->result( ).
"!   IF ls_result-check_confirmed = abap_true.
"!     lr_picked = ls_result-table.
"! result-row is the first row picked, result-table all of them - both
"! typed like the table passed, in its order (i_sort_field sorts the hits).
CLASS /z2ui5/cl_utk_pop_select DEFINITION PUBLIC.

  PUBLIC SECTION.
    " abap2ui5lint-disable unbound-public-attribute -- a popup's attributes are its interface to the app that called it, which reads them once the popup returns
    INTERFACES /z2ui5/if_app.
    " check_confirmed( ) - Confirm pressed; value( ) - the chosen row
    " (ms_result-row, LIKE LINE OF the table), with i_multiselect the chosen
    " rows (ms_result-table, LIKE the table); value_string( ) - without
    " i_multiselect the chosen line of a table of elementary lines, else the
    " first component of the chosen row; empty with i_multiselect
    "! abap_true when the user confirmed the popup - OK, Save, a chosen row,
    "! an option, a transport; abap_false when cancelled or closed without a
    "! choice. A popup that only shows something returns abap_true
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! a reference to the popup's own attribute that holds its value, typed
    "! as said above - unbound for a popup without a value
    METHODS value
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! the value as text, for a popup with a single value - else empty
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.

    CONSTANTS:
      BEGIN OF cs_event,
        confirm TYPE string VALUE `CONFIRM`,
        cancel  TYPE string VALUE `CANCEL`,
        search  TYPE string VALUE `SEARCH`,
      END OF cs_event.

    "! the hits the dialog holds at most - the rows a list binding shows
    CONSTANTS cv_window TYPE i VALUE 100.
    "! the column that marks a row as picked - in the table passed it
    "! preselects
    CONSTANTS cv_selkz TYPE string VALUE `ZZSELKZ`.
    "! the column of the rows shown that holds the index of the row passed
    CONSTANTS cv_row   TYPE string VALUE `ZZROW`.

    TYPES:
      BEGIN OF ty_s_result,
        row             TYPE REF TO data,
        table           TYPE REF TO data,
        check_confirmed TYPE abap_bool,
      END OF ty_s_result.

    TYPES:
      BEGIN OF ty_s_column,
        name  TYPE string,
        label TYPE string,
      END OF ty_s_column.
    TYPES ty_t_column TYPE STANDARD TABLE OF ty_s_column WITH DEFAULT KEY.

    DATA ms_result TYPE ty_s_result.
    "! the caller's table, as factory( ) received it. It stays filled after
    "! the popup has returned: callers read it next to the result, e.g. to
    "! tell which of the offered rows were left unticked
    DATA mr_tab    TYPE REF TO data.
    "! the rows shown - a text column per column of the table, ZZSELKZ and
    "! ZZROW: the hits loaded so far, in their order. Bound to the dialog
    DATA mr_view   TYPE REF TO data.
    "! the hits in all
    DATA mv_total  TYPE i.
    "! the title shown - with the hits held and the hits in all when the
    "! dialog does not hold every one. Bound to the dialog
    DATA mv_title  TYPE string.
    "! every row as text - public for the draft of abap2UI5, which keeps a
    "! data reference between two roundtrips only as a public attribute.
    "! Not to be changed from outside
    DATA mr_all    TYPE REF TO data.

    "! @parameter i_t_column | the columns shown and their headers, in this
    "!                         order - an empty header is the DDIC label, a name
    "!                         the line type lacks is left out; not supplied:
    "!                         every elementary column. The rows returned keep
    "!                         all their columns
    CLASS-METHODS factory
      IMPORTING
        i_tab              TYPE STANDARD TABLE
        i_title            TYPE clike     OPTIONAL
        i_sort_field       TYPE clike     OPTIONAL
        i_descending       TYPE abap_bool OPTIONAL
        i_contentwidth     TYPE clike     OPTIONAL
        i_contentheight    TYPE clike     OPTIONAL
        i_growingthreshold TYPE clike     OPTIONAL
        i_multiselect      TYPE abap_bool OPTIONAL
        i_event_canceled   TYPE string    OPTIONAL
        i_event_confirmed  TYPE string    OPTIONAL
        i_t_column         TYPE ty_t_column OPTIONAL
      RETURNING
        VALUE(r_result)    TYPE REF TO /z2ui5/cl_utk_pop_select.

    METHODS result
      RETURNING
        VALUE(result) TYPE ty_s_result.

    "! the columns shown, in their order
    METHODS get_columns
      RETURNING
        VALUE(result) TYPE ty_t_column.

    "! mark row index of the table passed as picked - what a click does
    METHODS select_row
      IMPORTING
        index TYPE i.
    " abap2ui5lint-enable unbound-public-attribute

  PROTECTED SECTION.
    DATA client            TYPE REF TO /z2ui5/if_client.
    DATA title             TYPE string.
    DATA content_width     TYPE string.
    DATA content_height    TYPE string.
    DATA growing_threshold TYPE string.
    DATA multiselect       TYPE abap_bool.
    DATA event_confirmed   TYPE string.
    DATA event_canceled    TYPE string.
    DATA check_table_line  TYPE abap_bool.
    DATA mt_column         TYPE ty_t_column.
    "! the hits of the search - per hit its row of mr_all, in their order
    DATA mt_hit            TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    "! the order of the rows of the table passed: i_sort_field
    DATA mt_order          TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    METHODS rows_build
      IMPORTING
        sort_field TYPE string
        descending TYPE abap_bool.

    "! hits skip + 1 to skip + top into the rows shown - the ones before
    "! stay, as the dialog holds them
    METHODS rows_load
      IMPORTING
        skip TYPE i
        top  TYPE i.

    "! the marks of the rows shown into all rows - before a search replaces
    "! the rows shown and before the pick is read
    METHODS marks_keep.

    METHODS on_search
      IMPORTING
        val TYPE string.

    METHODS on_confirm
      IMPORTING
        path TYPE string.

    METHODS view_display.

    "! the columns of the line type narrowed to those given, in their order,
    "! with their headers - an empty header keeps the DDIC label
    METHODS columns_choose
      IMPORTING
        columns TYPE ty_t_column.

    "! the DDIC label of an elementary type - empty without one
    CLASS-METHODS label_of
      IMPORTING
        descr         TYPE REF TO cl_abap_typedescr
      RETURNING
        VALUE(result) TYPE string.

    "! a value as the list shows it - dates and times in the user's format
    CLASS-METHODS text_of
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! a value as a key that sorts as the value does: a date, a time and a
    "! text as they are, a number zero-padded behind its sign
    CLASS-METHODS sort_key_of
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_pop_select IMPLEMENTATION.

  METHOD factory.

    FIELD-SYMBOLS <source> TYPE STANDARD TABLE.
    DATA lo_line   TYPE REF TO cl_abap_typedescr.
    DATA lo_struct TYPE REF TO cl_abap_structdescr.
    DATA lo_table  TYPE REF TO cl_abap_tabledescr.
    DATA lt_comp   TYPE abap_component_tab.
    DATA ls_comp   LIKE LINE OF lt_comp.
    DATA ls_column TYPE ty_s_column.

    CREATE OBJECT r_result.
    r_result->multiselect       = i_multiselect.
    r_result->event_confirmed   = i_event_confirmed.
    r_result->event_canceled    = i_event_canceled.
    r_result->content_width     = i_contentwidth.
    r_result->content_height    = i_contentheight.
    r_result->growing_threshold = i_growingthreshold.
    r_result->title             = i_title.
    IF r_result->title IS INITIAL.
      IF i_multiselect = abap_true.
        r_result->title = `Multi Select`.
      ELSE.
        r_result->title = `Single Select`.
      ENDIF.
    ENDIF.

    CREATE DATA r_result->mr_tab LIKE i_tab.
    ASSIGN r_result->mr_tab->* TO <source>.
    <source> = i_tab.
    CREATE DATA r_result->ms_result-row LIKE LINE OF i_tab.
    CREATE DATA r_result->ms_result-table LIKE i_tab.
    " empty - the transpiled runtime copies the rows along with LIKE
    ASSIGN r_result->ms_result-table->* TO <source>.
    CLEAR <source>.

    " the columns: the elementary components, or the line itself
    lo_table ?= cl_abap_typedescr=>describe_by_data( i_tab ).
    lo_line = lo_table->get_table_line_type( ).
    IF lo_line->kind = cl_abap_typedescr=>kind_struct.
      lo_struct ?= lo_line.
      lt_comp = lo_struct->get_components( ).
      LOOP AT lt_comp INTO ls_comp WHERE name <> cv_selkz AND as_include = abap_false.
        IF ls_comp-type->kind <> cl_abap_typedescr=>kind_elem.
          CONTINUE.
        ENDIF.
        CLEAR ls_column.
        ls_column-name  = ls_comp-name.
        ls_column-label = label_of( ls_comp-type ).
        IF ls_column-label IS INITIAL.
          ls_column-label = ls_comp-name.
        ENDIF.
        INSERT ls_column INTO TABLE r_result->mt_column.
      ENDLOOP.
      IF i_t_column IS NOT INITIAL.
        r_result->columns_choose( i_t_column ).
      ENDIF.
    ELSE.
      r_result->check_table_line = abap_true.
      CLEAR ls_column.
      ls_column-name  = `TAB_LINE`.
      ls_column-label = label_of( lo_line ).
      IF ls_column-label IS INITIAL.
        ls_column-label = `Value`.
      ENDIF.
      INSERT ls_column INTO TABLE r_result->mt_column.
    ENDIF.

    r_result->rows_build( sort_field = to_upper( i_sort_field )
                          descending = i_descending ).

  ENDMETHOD.

  METHOD columns_choose.

    DATA lt_all    TYPE ty_t_column.
    DATA ls_given  TYPE ty_s_column.
    DATA ls_column TYPE ty_s_column.
    DATA lv_name   TYPE string.

    lt_all = mt_column.
    CLEAR mt_column.
    LOOP AT columns INTO ls_given.
      lv_name = to_upper( ls_given-name ).
      READ TABLE lt_all INTO ls_column WITH KEY name = lv_name.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      IF ls_given-label IS NOT INITIAL.
        ls_column-label = ls_given-label.
      ENDIF.
      INSERT ls_column INTO TABLE mt_column.
    ENDLOOP.

  ENDMETHOD.

  METHOD label_of.

    DATA lv_name  TYPE string.
    DATA ls_texts TYPE /z2ui5/cl_utk_util_context=>ty_s_data_element_text.

    IF descr->kind <> cl_abap_typedescr=>kind_elem.
      RETURN.
    ENDIF.
    IF descr->is_ddic_type( ) = abap_false.
      RETURN.
    ENDIF.
    IF descr->absolute_name CS `\TYPE-POOL=`.
      RETURN.
    ENDIF.
    lv_name = substring_after( val = descr->absolute_name
                               sub = `\TYPE=` ).
    IF lv_name IS INITIAL.
      RETURN.
    ENDIF.

    ls_texts = /z2ui5/cl_utk_util_context=>rtti_get_data_element_texts( lv_name ).
    result = ls_texts-medium.
    IF result IS INITIAL.
      result = ls_texts-long.
    ENDIF.
    IF result = lv_name.
      CLEAR result.
    ENDIF.

  ENDMETHOD.

  METHOD text_of.

    DATA lv_date TYPE d.
    DATA lv_time TYPE t.

    CASE cl_abap_typedescr=>describe_by_data( val )->type_kind.
      WHEN cl_abap_typedescr=>typekind_date.
        lv_date = val.
        IF lv_date IS NOT INITIAL.
          result = |{ lv_date DATE = USER }|.
        ENDIF.
      WHEN cl_abap_typedescr=>typekind_time.
        lv_time = val.
        result = |{ lv_time TIME = USER }|.
      WHEN OTHERS.
        result = |{ val }|.
    ENDCASE.

  ENDMETHOD.

  METHOD sort_key_of.

    DATA lv_number TYPE string.
    DATA lv_dot    TYPE i.

    CASE cl_abap_typedescr=>describe_by_data( val )->type_kind.
      WHEN cl_abap_typedescr=>typekind_int OR cl_abap_typedescr=>typekind_int1
          OR cl_abap_typedescr=>typekind_int2 OR cl_abap_typedescr=>typekind_packed
          OR cl_abap_typedescr=>typekind_float OR `8`
          OR cl_abap_typedescr=>typekind_decfloat16 OR cl_abap_typedescr=>typekind_decfloat34.
        lv_number = |{ abs( val ) }|.
        " the integer part padded to 31 digits - 9 before 10
        lv_dot = find( val = lv_number sub = `.` ).
        IF lv_dot < 0.
          lv_dot = strlen( lv_number ).
        ENDIF.
        WHILE lv_dot < 31.
          lv_number = `0` && lv_number.
          lv_dot = lv_dot + 1.
        ENDWHILE.
        IF val < 0.
          result = `0` && lv_number.
        ELSE.
          result = `1` && lv_number.
        ENDIF.
      WHEN OTHERS.
        result = |{ val }|.
    ENDCASE.

  ENDMETHOD.

  METHOD rows_build.

    TYPES:
      BEGIN OF ty_s_sort,
        key   TYPE string,
        index TYPE i,
      END OF ty_s_sort.
    DATA lt_sort    TYPE STANDARD TABLE OF ty_s_sort WITH DEFAULT KEY.
    DATA ls_sort    TYPE ty_s_sort.
    DATA lt_comp    TYPE abap_component_tab.
    DATA ls_comp    LIKE LINE OF lt_comp.
    DATA lv_flag    TYPE abap_bool.
    DATA lr_row     TYPE REF TO data.
    DATA lv_index   TYPE i.
    DATA ls_column  TYPE ty_s_column.
    DATA lo_table   TYPE REF TO cl_abap_tabledescr.
    DATA lo_struct  TYPE REF TO cl_abap_structdescr.
    DATA lo_flag    TYPE REF TO cl_abap_datadescr.
    FIELD-SYMBOLS <source> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <all>    TYPE STANDARD TABLE.
    FIELD-SYMBOLS <src>    TYPE any.
    FIELD-SYMBOLS <row>    TYPE any.
    FIELD-SYMBOLS <value>  TYPE any.
    FIELD-SYMBOLS <text>   TYPE any.
    FIELD-SYMBOLS <mark>   TYPE any.

    " every column as text - the user's format and a search on all of them
    LOOP AT mt_column INTO ls_column.
      CLEAR ls_comp.
      ls_comp-name = ls_column-name.
      ls_comp-type = cl_abap_elemdescr=>get_string( ).
      INSERT ls_comp INTO TABLE lt_comp.
    ENDLOOP.
    lo_flag ?= cl_abap_typedescr=>describe_by_data( lv_flag ).
    CLEAR ls_comp.
    ls_comp-name = cv_selkz.
    ls_comp-type = lo_flag.
    INSERT ls_comp INTO TABLE lt_comp.
    CLEAR ls_comp.
    ls_comp-name = cv_row.
    ls_comp-type = cl_abap_elemdescr=>get_i( ).
    INSERT ls_comp INTO TABLE lt_comp.
    lo_struct = cl_abap_structdescr=>create( lt_comp ).
    lo_table = cl_abap_tabledescr=>create( lo_struct ).

    CREATE DATA mr_all TYPE HANDLE lo_table.
    CREATE DATA mr_view TYPE HANDLE lo_table.
    ASSIGN mr_all->* TO <all>.
    ASSIGN mr_tab->* TO <source>.

    LOOP AT <source> ASSIGNING <src>.
      lv_index = sy-tabix.
      CREATE DATA lr_row LIKE LINE OF <all>.
      ASSIGN lr_row->* TO <row>.

      LOOP AT mt_column INTO ls_column.
        ASSIGN COMPONENT ls_column-name OF STRUCTURE <row> TO <text>.
        UNASSIGN <value>.
        IF check_table_line = abap_true.
          ASSIGN <src> TO <value>.
        ELSE.
          ASSIGN COMPONENT ls_column-name OF STRUCTURE <src> TO <value>.
        ENDIF.
        IF <value> IS ASSIGNED.
          <text> = text_of( <value> ).
          IF ls_column-name = sort_field.
            ls_sort-key = sort_key_of( <value> ).
          ENDIF.
        ENDIF.
      ENDLOOP.

      IF check_table_line = abap_false.
        UNASSIGN <value>.
        ASSIGN COMPONENT cv_selkz OF STRUCTURE <src> TO <value>.
        IF <value> IS ASSIGNED.
          ASSIGN COMPONENT cv_selkz OF STRUCTURE <row> TO <mark>.
          <mark> = <value>.
        ENDIF.
      ENDIF.
      ASSIGN COMPONENT cv_row OF STRUCTURE <row> TO <mark>.
      <mark> = lv_index.

      INSERT <row> INTO TABLE <all>.
      ls_sort-index = lv_index.
      INSERT ls_sort INTO TABLE lt_sort.
      CLEAR ls_sort.
    ENDLOOP.

    " the order of the hits - i_sort_field, else the order of the table
    IF sort_field IS NOT INITIAL.
      IF descending = abap_true.
        SORT lt_sort BY key DESCENDING index ASCENDING.
      ELSE.
        SORT lt_sort BY key ASCENDING index ASCENDING.
      ENDIF.
    ENDIF.
    CLEAR mt_order.
    LOOP AT lt_sort INTO ls_sort.
      INSERT ls_sort-index INTO TABLE mt_order.
    ENDLOOP.
    mt_hit = mt_order.

    rows_load( skip = 0
               top  = cv_window ).

  ENDMETHOD.

  METHOD rows_load.

    FIELD-SYMBOLS <view> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <all>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>  TYPE any.
    DATA lv_hit  TYPE i.
    DATA lv_from TYPE i.

    ASSIGN mr_view->* TO <view>.
    ASSIGN mr_all->* TO <all>.
    IF skip = 0.
      CLEAR <view>.
    ENDIF.
    lv_from = lines( <view> ) + 1.
    LOOP AT mt_hit INTO lv_hit FROM lv_from.
      IF lines( <view> ) >= skip + top.
        EXIT.
      ENDIF.
      READ TABLE <all> ASSIGNING <row> INDEX lv_hit.
      IF sy-subrc = 0.
        INSERT <row> INTO TABLE <view>.
      ENDIF.
    ENDLOOP.
    mv_total = lines( mt_hit ).
    IF mv_total > lines( <view> ).
      mv_title = |{ title } ({ lines( <view> ) } of { mv_total } - search to narrow)|.
    ELSE.
      mv_title = title.
    ENDIF.

  ENDMETHOD.

  METHOD result.

    result = ms_result.

  ENDMETHOD.

  METHOD get_columns.

    result = mt_column.

  ENDMETHOD.

  METHOD select_row.

    FIELD-SYMBOLS <tab>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>  TYPE any.
    FIELD-SYMBOLS <comp> TYPE any.
    DATA lt_tab TYPE STANDARD TABLE OF REF TO data WITH DEFAULT KEY.
    DATA lr_tab TYPE REF TO data.

    " the rows shown and all rows - a row need not be loaded to be picked
    INSERT mr_view INTO TABLE lt_tab.
    INSERT mr_all INTO TABLE lt_tab.
    LOOP AT lt_tab INTO lr_tab.
      ASSIGN lr_tab->* TO <tab>.
      LOOP AT <tab> ASSIGNING <row>.
        ASSIGN COMPONENT cv_row OF STRUCTURE <row> TO <comp>.
        IF <comp> = index.
          ASSIGN COMPONENT cv_selkz OF STRUCTURE <row> TO <comp>.
          <comp> = abap_true.
        ELSEIF multiselect = abap_false.
          ASSIGN COMPONENT cv_selkz OF STRUCTURE <row> TO <comp>.
          <comp> = abap_false.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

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
      WHEN cs_event-search.
        on_search( client->get_event_arg( ) ).
      WHEN cs_event-confirm.
        on_confirm( client->get_event_arg( ) ).
      WHEN cs_event-cancel.
        client->popup_destroy( ).
        client->nav_app_leave( event = event_canceled ).
    ENDCASE.

  ENDMETHOD.

  METHOD marks_keep.

    FIELD-SYMBOLS <view>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <all>   TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>   TYPE any.
    FIELD-SYMBOLS <index> TYPE any.
    FIELD-SYMBOLS <mark>  TYPE any.
    FIELD-SYMBOLS <line>  TYPE any.
    FIELD-SYMBOLS <keep>  TYPE any.

    ASSIGN mr_view->* TO <view>.
    ASSIGN mr_all->* TO <all>.

    LOOP AT <view> ASSIGNING <row>.
      ASSIGN COMPONENT cv_row OF STRUCTURE <row> TO <index>.
      ASSIGN COMPONENT cv_selkz OF STRUCTURE <row> TO <mark>.
      READ TABLE <all> ASSIGNING <line> INDEX <index>.
      IF sy-subrc = 0.
        ASSIGN COMPONENT cv_selkz OF STRUCTURE <line> TO <keep>.
        <keep> = <mark>.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD on_search.

    FIELD-SYMBOLS <all>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>  TYPE any.
    FIELD-SYMBOLS <text> TYPE any.
    DATA lv_search TYPE string.
    DATA lv_index  TYPE i.
    DATA ls_column TYPE ty_s_column.

    marks_keep( ).
    ASSIGN mr_all->* TO <all>.

    " the hits anew, in the order of the rows, and the first of them - the
    " response sends them
    CLEAR mt_hit.
    lv_search = condense( val ).
    " CS ignores the case
    LOOP AT mt_order INTO lv_index.
      READ TABLE <all> ASSIGNING <row> INDEX lv_index.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      LOOP AT mt_column INTO ls_column.
        ASSIGN COMPONENT ls_column-name OF STRUCTURE <row> TO <text>.
        IF lv_search IS INITIAL OR <text> CS lv_search.
          INSERT lv_index INTO TABLE mt_hit.
          EXIT.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
    rows_load( skip = 0
               top  = cv_window ).

  ENDMETHOD.

  METHOD on_confirm.

    FIELD-SYMBOLS <view>   TYPE STANDARD TABLE.
    FIELD-SYMBOLS <all>    TYPE STANDARD TABLE.
    FIELD-SYMBOLS <source> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <picked> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <first>  TYPE any.
    FIELD-SYMBOLS <row>    TYPE any.
    FIELD-SYMBOLS <comp>   TYPE any.
    FIELD-SYMBOLS <src>    TYPE any.
    DATA lv_pick  TYPE i.
    DATA lv_index TYPE i.
    DATA lv_last  TYPE string.

    marks_keep( ).
    ASSIGN mr_view->* TO <view>.
    ASSIGN mr_all->* TO <all>.
    ASSIGN mr_tab->* TO <source>.
    ASSIGN ms_result-table->* TO <picked>.
    ASSIGN ms_result-row->* TO <first>.
    CLEAR: <picked>, <first>.

    " a single pick comes as the path of the row clicked: /NAME/index
    IF multiselect = abap_false AND path IS NOT INITIAL.
      lv_last = segment( val   = path
                         sep   = `/`
                         index = -1 ).
      IF lv_last CO `0123456789` AND strlen( lv_last ) <= 9.
        " the rows shown are what the dialog shows - the position is the row
        lv_index = lv_last + 1.
        READ TABLE <view> ASSIGNING <row> INDEX lv_index.
        IF sy-subrc = 0.
          ASSIGN COMPONENT cv_row OF STRUCTURE <row> TO <comp>.
          lv_pick = <comp>.
        ENDIF.
      ENDIF.
    ENDIF.

    " the picks in the order of the table passed
    LOOP AT <all> ASSIGNING <row>.
      ASSIGN COMPONENT cv_row OF STRUCTURE <row> TO <comp>.
      lv_index = <comp>.
      IF lv_pick > 0.
        IF lv_index <> lv_pick.
          CONTINUE.
        ENDIF.
      ELSE.
        ASSIGN COMPONENT cv_selkz OF STRUCTURE <row> TO <comp>.
        IF <comp> = abap_false.
          CONTINUE.
        ENDIF.
      ENDIF.

      READ TABLE <source> ASSIGNING <src> INDEX lv_index.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      IF <picked> IS INITIAL.
        <first> = <src>.
      ENDIF.
      INSERT <src> INTO TABLE <picked>.
      IF multiselect = abap_false.
        EXIT.
      ENDIF.
    ENDLOOP.

    ms_result-check_confirmed = abap_true.
    client->popup_destroy( ).
    client->nav_app_leave( event = event_confirmed ).

  ENDMETHOD.

  METHOD view_display.

    FIELD-SYMBOLS <view> TYPE STANDARD TABLE.
    DATA lo_dialog  TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA lo_cells   TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA lo_columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA ls_column  TYPE ty_s_column.
    DATA lv_width   TYPE string.

    ASSIGN mr_view->* TO <view>.

    lv_width = content_width.
    IF lv_width IS INITIAL.
      IF lines( mt_column ) > 3.
        lv_width = `60rem`.
      ELSE.
        lv_width = `40rem`.
      ENDIF.
    ENDIF.

    lo_dialog = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
        )->a( n = `xmlns`      v = `sap.m`
        )->a( n = `xmlns:core` v = `sap.ui.core`
        )->ele( `TableSelectDialog`
        )->a( n = `title`         v = client->_bind( mv_title )
        " a hit list can be long: the browser gets the first 100 hits, the
        " search filters on the server and the response sends the first
        " hits of the result
        )->a( n = `items`         v = client->_bind( <view> )
        )->a( n = `multiSelect`   b = multiselect
        )->a( n = `growing`       b = abap_true
        )->a( n = `contentWidth`  v = lv_width
        )->a( n = `search`        v = client->_event( val = cs_event-search
                                                      arg = `${$parameters>/value}` )
        " the path of the row picked - selectedContexts[0] cannot be read in
        " the browser (a binding path has no index syntax), the item can
        )->a( n = `confirm`       v = client->_event( val = cs_event-confirm
                                                      arg = `${$parameters>/selectedItem} ? ${$parameters>/selectedItem}.getBindingContext().getPath() : ''` )
        )->a( n = `cancel`        v = client->_event( cs_event-cancel ) ).
    IF content_height IS NOT INITIAL.
      lo_dialog->a( n = `contentHeight` v = content_height ).
    ENDIF.
    IF growing_threshold IS NOT INITIAL.
      lo_dialog->a( n = `growingThreshold` v = growing_threshold ).
    ENDIF.

    lo_cells = lo_dialog->ele( `ColumnListItem`
        )->a( n = `vAlign`   v = `Top`
        )->a( n = `selected` v = |\{{ cv_selkz }\}|
        )->ele( `cells` ).
    LOOP AT mt_column INTO ls_column.
      lo_cells->tag( `Text`
          )->a( n = `text` v = |\{{ /z2ui5/cl_ui5_view_builder=>component_path( ls_column-name ) }\}| ).
    ENDLOOP.

    lo_columns = lo_dialog->ele( `columns` ).
    LOOP AT mt_column INTO ls_column.
      lo_columns->ele( `Column`
          )->ele( `header`
          )->tag( `Text`
          )->a( n = `text` t = ls_column-label ).
    ENDLOOP.

    client->popup_display( lo_dialog->stringify( ) ).

  ENDMETHOD.

  METHOD check_confirmed.

    result = ms_result-check_confirmed.

  ENDMETHOD.

  METHOD value.

    IF multiselect = abap_true.
      result = ms_result-table.
    ELSE.
      result = ms_result-row.
    ENDIF.

  ENDMETHOD.

  METHOD value_string.

    FIELD-SYMBOLS <row>   TYPE any.
    FIELD-SYMBOLS <value> TYPE any.

    IF multiselect = abap_true OR ms_result-check_confirmed = abap_false OR ms_result-row IS NOT BOUND.
      RETURN.
    ENDIF.

    ASSIGN ms_result-row->* TO <row>.
    IF check_table_line = abap_true.
      result = <row>.
      RETURN.
    ENDIF.

    ASSIGN COMPONENT 1 OF STRUCTURE <row> TO <value>.
    IF sy-subrc = 0.
      result = <value>.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
