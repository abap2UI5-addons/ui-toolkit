CLASS /z2ui5/cl_utk_var_filter DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_serializable_object.

    DATA mv_check_popup TYPE abap_bool.

    "! abap_true: the toolbar offers Load and Save of selection variants -
    "! set by factory_by_data( ) and factory_by_name( ), not by
    "! factory_by_filter( ), whose caller keeps the filter itself
    DATA mv_check_variant TYPE abap_bool.

    DATA ms_variant TYPE /z2ui5/cl_utk_var_db=>ty_s_db.

    TYPES:
      BEGIN OF ty_s_result,
        tab_name        TYPE string,
        var_name        TYPE string,
        t_filter        TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi,
        check_confirmed TYPE abap_bool,
      END OF ty_s_result.

    DATA ms_result     TYPE ty_s_result.
    DATA mv_popup_name TYPE string.

    TYPES:
      BEGIN OF ty_s_component,
        name             TYPE string,
        visible          TYPE abap_bool,
        check_value_help TYPE abap_bool,
        "! what the Name column shows for the field - the text of its data
        "! element or what the caller passed (t_label, set_labels( )); empty:
        "! the technical name
        label            TYPE string,
      END OF ty_s_component.

    DATA mt_component TYPE STANDARD TABLE OF ty_s_component WITH DEFAULT KEY.

    TYPES:
      "! the label of a select-option: name is the technical field name
      "! (case does not matter), label what the user reads
      BEGIN OF ty_s_label,
        name  TYPE string,
        label TYPE string,
      END OF ty_s_label.
    TYPES ty_t_label TYPE STANDARD TABLE OF ty_s_label WITH DEFAULT KEY.

    TYPES:
      "! the texts of the select-options - default_texts( ) has the English
      "! ones; title empty: the name of the table (ms_result-tab_name)
      BEGIN OF ty_s_texts,
        title   TYPE string,
        name    TYPE string,
        options TYPE string,
        select  TYPE string,
        clear   TYPE string,
        load    TYPE string,
        save    TYPE string,
      END OF ty_s_texts.

    DATA ms_texts       TYPE ty_s_texts.
    "! the texts of the range popup a field opens - empty: its English ones
    DATA ms_range_texts TYPE /z2ui5/cl_utk_pop_range=>ty_s_texts.

    "! The select-options of the fields named, labelled, in a language, with
    "! selection variants when app is given - the factory of a list's search
    "! fields. The texts of the select-options and of the range popup of a
    "! field are those of the language (texts_by_language( ) of both).
    "! @parameter fields | name and label of every field, in their order - a
    "! field without a label shows its technical name
    "! @parameter langu  | the language of the texts, sy-langu (`D`) or its ISO
    "! code (`DE`) - German for `D` and `DE`, English for any other
    "! @parameter title  | the title above the fields - empty: the English or
    "! German "Selection"
    "! @parameter app    | the name the selection variants are kept under (the
    "! buttons Load and Save, the default variant of the user read at once) -
    "! empty: no variants
    CLASS-METHODS factory_by_fields
      IMPORTING
        fields        TYPE ty_t_label
        langu         TYPE clike DEFAULT sy-langu
        title         TYPE clike OPTIONAL
        app           TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_var_filter.

    "! @parameter t_label     | labels of the fields - a field without one shows
    "! its technical name
    "! @parameter texts       | the texts of the select-options - an empty one
    "! the English one
    "! @parameter range_texts | the texts of the range popup of a field
    CLASS-METHODS factory_by_filter
      IMPORTING
        val             TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi
        check_popup     TYPE abap_bool OPTIONAL
        t_label         TYPE ty_t_label OPTIONAL
        texts           TYPE ty_s_texts OPTIONAL
        range_texts     TYPE /z2ui5/cl_utk_pop_range=>ty_s_texts OPTIONAL
      RETURNING
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_var_filter.

    "! the English texts of the select-options
    CLASS-METHODS default_texts
      RETURNING
        VALUE(result) TYPE ty_s_texts.

    "! the texts of the select-options in a language - German for `D` and
    "! `DE` (case does not matter), English for any other; title stays empty
    "! @parameter langu | the language, sy-langu (`D`) or its ISO code (`DE`)
    CLASS-METHODS texts_by_language
      IMPORTING
        langu         TYPE clike DEFAULT sy-langu
      RETURNING
        VALUE(result) TYPE ty_s_texts.

    "! the texts of the select-options and of the range popup of a field in
    "! a language (texts_by_language( ) of both) - a title already set stays
    METHODS set_language
      IMPORTING
        langu TYPE clike DEFAULT sy-langu.

    "! the range of a field (case of the name does not matter) - empty when
    "! the field has no values or the selection has no such field
    "! @parameter upper | abap_true: low and high condensed and in upper case
    METHODS range
      IMPORTING
        name          TYPE clike
        upper         TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_util_context=>ty_t_range.

    "! a value into a field (case of the name does not matter), replacing
    "! its values: `I EQ value`, or `I CP value` when it holds `*` or `+`;
    "! the value condensed. An empty value or a name the selection has not
    "! leaves the selection as it is - for a start parameter
    "! @parameter upper | abap_true: the value in upper case
    METHODS set_value
      IMPORTING
        name  TYPE clike
        val   TYPE clike
        upper TYPE abap_bool DEFAULT abap_false.

    "! abap_true when no field has a value
    METHODS is_empty
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! @parameter t_label | labels that replace the texts of the data elements
    CLASS-METHODS factory_by_name
      IMPORTING
        val             TYPE clike
        s_variant       TYPE /z2ui5/cl_utk_var_db=>ty_s_db OPTIONAL
        t_label         TYPE ty_t_label OPTIONAL
      RETURNING
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_var_filter.

    "! The fields of val as select-options. A field typed with a data element
    "! is labelled with its text (labels_by_data( )).
    "! @parameter t_label | labels that replace those texts, and the labels of
    "! fields that have no data element
    CLASS-METHODS factory_by_data
      IMPORTING
        val             TYPE any
        s_variant       TYPE /z2ui5/cl_utk_var_db=>ty_s_db OPTIONAL
        check_popup     TYPE abap_bool OPTIONAL
        t_label         TYPE ty_t_label OPTIONAL
      RETURNING
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_var_filter.

    "! the texts of the data elements of the fields of val (a structure or a
    "! table) - no row for a field without a data element or without a text
    CLASS-METHODS labels_by_data
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_t_label.

    "! Labels for the Name column: each row sets the label of the field it
    "! names (case does not matter), a name the selection has not is ignored,
    "! a field not named keeps its label. Variants and the range dialog go on
    "! working with the technical name. Shown with the next set_output( ).
    METHODS set_labels
      IMPORTING
        val TYPE ty_t_label.

    "! the label of a field - its technical name when it has none
    METHODS label
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    METHODS result
      RETURNING
        VALUE(result) TYPE ty_s_result.

    METHODS set_output
      IMPORTING
        client TYPE REF TO /z2ui5/if_client
        view   TYPE REF TO /z2ui5/cl_ui5_view_builder.

    METHODS main
      IMPORTING
        client        TYPE REF TO /z2ui5/if_client
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS set_var_default.

  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS:
      BEGIN OF cs_nav,
        range    TYPE string VALUE `RANGE`,
        var_read TYPE string VALUE `VAR_READ`,
        var_save TYPE string VALUE `VAR_SAVE`,
      END OF cs_nav.

    "! the id of this instance in its nav tags - set on its first popup, kept
    "! in the draft with the instance
    DATA mv_nav_id TYPE string.

    "! the tag of a popup this instance calls: its own id and what for - so
    "! a return is claimed only by the instance that called the popup, and
    "! not by another selection of the host or the host's own popup call
    METHODS nav_tag
      IMPORTING
        kind          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! the texts given, an empty one the English one
    CLASS-METHODS texts_or_default
      IMPORTING
        texts         TYPE ty_s_texts
      RETURNING
        VALUE(result) TYPE ty_s_texts.

    "! the popup this instance called has returned: its result taken over
    METHODS on_nav_back
      IMPORTING
        client TYPE REF TO /z2ui5/if_client
        kind   TYPE string.

ENDCLASS.


CLASS /z2ui5/cl_utk_var_filter IMPLEMENTATION.

  METHOD factory_by_fields.

    DATA lt_filter TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA ls_filter LIKE LINE OF lt_filter.
    DATA ls_field  LIKE LINE OF fields.
    DATA ls_texts  TYPE ty_s_texts.
      DATA temp1 TYPE string.

    LOOP AT fields INTO ls_field.
      CLEAR ls_filter.
      ls_filter-name = ls_field-name.
      INSERT ls_filter INTO TABLE lt_filter.
    ENDLOOP.

    ls_texts = texts_by_language( langu ).
    ls_texts-title = title.
    IF ls_texts-title IS INITIAL.
      temp1 = to_upper( condense( langu ) ).
      CASE temp1.
        WHEN `D` OR `DE`.
          ls_texts-title = `Selektion`.
        WHEN OTHERS.
          ls_texts-title = `Selection`.
      ENDCASE.
    ENDIF.

    result = factory_by_filter( val         = lt_filter
                                t_label     = fields
                                texts       = ls_texts
                                range_texts = /z2ui5/cl_utk_pop_range=>texts_by_language( langu ) ).
    IF app IS INITIAL.
      RETURN.
    ENDIF.

    result->mv_check_variant    = abap_true.
    result->ms_variant-handle01 = app.
    result->set_var_default( ).

  ENDMETHOD.

  METHOD factory_by_filter.
    DATA temp1 LIKE LINE OF r_result->ms_result-t_filter.
    DATA lr_filter LIKE REF TO temp1.
      DATA temp2 TYPE /z2ui5/cl_utk_var_filter=>ty_s_component.

    CREATE OBJECT r_result.
    r_result->mv_check_popup = check_popup.
    r_result->ms_result-t_filter = val.



    LOOP AT r_result->ms_result-t_filter REFERENCE INTO lr_filter.

      CLEAR temp2.
      temp2-name = lr_filter->name.
      temp2-visible = abap_true.
      INSERT temp2 INTO TABLE r_result->mt_component.
    ENDLOOP.
    r_result->set_labels( t_label ).
    r_result->ms_texts       = texts_or_default( texts ).
    r_result->ms_range_texts = range_texts.

  ENDMETHOD.

  METHOD default_texts.

    result-name    = `Name`.
    result-options = `Options`.
    result-select  = `Select`.
    result-clear   = `Clear`.
    result-load    = `Load`.
    result-save    = `Save`.

  ENDMETHOD.

  METHOD texts_by_language.

    DATA lv_langu TYPE string.

    lv_langu = to_upper( condense( langu ) ).
    IF lv_langu <> `D` AND lv_langu <> `DE`.
      result = default_texts( ).
      RETURN.
    ENDIF.

    result-name    = `Feld`.
    result-options = `Werte`.
    result-select  = `Auswählen`.
    result-clear   = `Löschen`.
    result-load    = `Variante laden`.
    result-save    = `Variante sichern`.

  ENDMETHOD.

  METHOD set_language.

    DATA lv_title TYPE string.

    lv_title = ms_texts-title.
    ms_texts = texts_by_language( langu ).
    ms_texts-title = lv_title.
    ms_range_texts = /z2ui5/cl_utk_pop_range=>texts_by_language( langu ).

  ENDMETHOD.

  METHOD range.

    DATA lv_name TYPE string.
    DATA ls_range TYPE /z2ui5/cl_utk_util_context=>ty_s_range.
    FIELD-SYMBOLS <ls_filter> TYPE /z2ui5/cl_utk_util_context=>ty_s_filter_multi.

    lv_name = to_upper( name ).
    LOOP AT ms_result-t_filter ASSIGNING <ls_filter>.
      IF to_upper( <ls_filter>-name ) <> lv_name.
        CONTINUE.
      ENDIF.
      IF upper = abap_false.
        result = <ls_filter>-t_range.
        RETURN.
      ENDIF.
      LOOP AT <ls_filter>-t_range INTO ls_range.
        ls_range-low  = to_upper( condense( ls_range-low ) ).
        ls_range-high = to_upper( condense( ls_range-high ) ).
        INSERT ls_range INTO TABLE result.
      ENDLOOP.
      RETURN.
    ENDLOOP.

  ENDMETHOD.

  METHOD set_value.

    DATA lv_name TYPE string.
    DATA lv_value TYPE string.
    DATA ls_range TYPE /z2ui5/cl_utk_util_context=>ty_s_range.
    FIELD-SYMBOLS <ls_filter> TYPE /z2ui5/cl_utk_util_context=>ty_s_filter_multi.

    lv_value = condense( val ).
    IF upper = abap_true.
      lv_value = to_upper( lv_value ).
    ENDIF.
    IF lv_value IS INITIAL.
      RETURN.
    ENDIF.

    ls_range-sign = `I`.
    IF lv_value CA `*+`.
      ls_range-option = `CP`.
    ELSE.
      ls_range-option = `EQ`.
    ENDIF.
    ls_range-low = lv_value.

    lv_name = to_upper( name ).
    LOOP AT ms_result-t_filter ASSIGNING <ls_filter>.
      IF to_upper( <ls_filter>-name ) = lv_name.
        CLEAR <ls_filter>-t_range.
        INSERT ls_range INTO TABLE <ls_filter>-t_range.
        <ls_filter>-t_token = /z2ui5/cl_utk_util_context=>filter_get_token_t_by_range_t( <ls_filter>-t_range ).
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD is_empty.

    result = abap_true.
    LOOP AT ms_result-t_filter TRANSPORTING NO FIELDS WHERE t_range IS NOT INITIAL.
      result = abap_false.
      RETURN.
    ENDLOOP.

  ENDMETHOD.

  METHOD texts_or_default.

    FIELD-SYMBOLS <text>    TYPE any.
    FIELD-SYMBOLS <default> TYPE any.
    DATA ls_default TYPE /z2ui5/cl_utk_var_filter=>ty_s_texts.

    result = texts.
    ls_default = default_texts( ).
    DO.
      ASSIGN COMPONENT sy-index OF STRUCTURE result TO <text>.
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      ASSIGN COMPONENT sy-index OF STRUCTURE ls_default TO <default>.
      IF <text> IS INITIAL.
        <text> = <default>.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD factory_by_data.

    r_result = factory_by_filter( /z2ui5/cl_utk_util_context=>filter_get_multi_by_data( val ) ).
    r_result->set_labels( labels_by_data( val ) ).
    r_result->set_labels( t_label ).
    r_result->mv_check_popup = check_popup.
    r_result->mv_check_variant = abap_true.
    r_result->ms_variant = s_variant.
    r_result->set_var_default( ).

  ENDMETHOD.

  METHOD result.
    result = ms_result.
  ENDMETHOD.

  METHOD set_output.

    DATA lv_label TYPE string.
    DATA lv_name TYPE string.
    DATA lv_index TYPE i.
    FIELD-SYMBOLS <filter> TYPE /z2ui5/cl_utk_util_context=>ty_s_filter_multi.

    DATA tab TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA toolbar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp39 TYPE string.
    DATA columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA items TYPE REF TO /z2ui5/cl_ui5_view_builder.
      DATA cells TYPE REF TO /z2ui5/cl_ui5_view_builder.
      DATA temp40 TYPE string_table.
      DATA temp42 TYPE string_table.
    tab = view->ele( `Table` ).

    toolbar = tab->ele( `headerToolbar`
                        )->ele( `OverflowToolbar` ).

    IF ms_texts-title IS INITIAL.
      temp39 = ms_result-tab_name.
    ELSE.
      temp39 = ms_texts-title.
    ENDIF.
    toolbar->tag( `Title`
        )->a( n = `text` t = temp39 ).
    toolbar->tag( `ToolbarSpacer` ).
    toolbar->tag( `Button`
        )->a( n = `text`  t = ms_texts-clear
        )->a( n = `icon`  v = `sap-icon://delete`
        )->a( n = `type`  v = `Transparent`
        )->a( n = `press` v = client->_event( val = `DELETE_ALL` ) ).

    IF mv_check_variant = abap_true.
      toolbar->tag( `Button`
          )->a( n = `text`  t = ms_texts-load
          )->a( n = `icon`  v = `sap-icon://download-from-cloud`
          )->a( n = `press` v = client->_event( `BUTTON_LOAD` ) ).
      toolbar->tag( `Button`
          )->a( n = `text`  t = ms_texts-save
          )->a( n = `icon`  v = `sap-icon://save`
          )->a( n = `press` v = client->_event( `BUTTON_SAVE` ) ).
    ENDIF.

    " The name of a field takes what the others leave: the values have a
    " share of the width, the two buttons what a button needs. Below a tablet
    " the values move under their row (demandPopin), so the name is never
    " squeezed into a few characters. Popped in as a Block: without a header
    " (WithoutHeader) UI5 renders the value as an inline-block, which shrinks
    " an empty field to the size of its input - half the row on a phone
    columns = tab->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` t = ms_texts-name ).
    columns->ele( `Column`
        )->a( n = `width`          v = `55%`
        )->a( n = `minScreenWidth` v = `Tablet`
        )->a( n = `demandPopin`    v = `true`
        )->a( n = `popinDisplay`   v = `Block`
        )->tag( `Text`
            )->a( n = `text` t = ms_texts-options ).
    columns->ele( `Column`
        )->a( n = `width` v = `5.5rem`
        )->tag( `Text`
            )->a( n = `text` t = ms_texts-select ).
    columns->ele( `Column`
        )->a( n = `width` v = `4rem`
        )->tag( `Text`
            )->a( n = `text` t = ms_texts-clear ).

    " One row per field, written out instead of a row template: the label of
    " a field is not part of ms_result-t_filter - variants keep that table,
    " under the technical names. The tokens stay bound to its rows
    items = tab->ele( `items` ).
    LOOP AT ms_result-t_filter ASSIGNING <filter>.
      lv_index = sy-tabix.
      lv_label = label( <filter>-name ).
      " the technical name as the second line - it is what a variant and
      " the WHERE clause name; not twice where the field has no label
      CLEAR lv_name.
      IF lv_label <> <filter>-name.
        lv_name = <filter>-name.
      ENDIF.

      cells = items->ele( `ColumnListItem`
                        )->a( n = `vAlign` v = `Middle`
                        )->ele( `cells` ).
      cells->tag( `ObjectIdentifier`
          )->a( n = `title`   t = lv_label
          )->a( n = `text`    t = lv_name
          )->a( n = `tooltip` t = <filter>-name ).

      cells->ele( `MultiInput`
          )->a( n = `tokens`  v = client->_bind( val       = <filter>-t_token
                                                 tab       = ms_result-t_filter
                                                 tab_index = lv_index )
          )->a( n = `enabled` b = abap_false
          )->a( n = `width`   v = `100%`
          )->ele( `tokens`
              )->tag( `Token`
                  )->a( n = `key`      v = `{KEY}`
                  )->a( n = `text`     v = `{TEXT}`
                  )->a( n = `visible`  v = `{VISIBLE}`
                  )->a( n = `selected` v = `{SELKZ}`
                  )->a( n = `editable` v = `{EDITABLE}` ).

      CLEAR temp40.
      INSERT <filter>-name INTO TABLE temp40.
      cells->tag( `Button`
          )->a( n = `text`  t = ms_texts-select
          )->a( n = `press` v = client->_event( val   = `LIST_OPEN`
                                                t_arg = temp40 ) ).

      CLEAR temp42.
      INSERT <filter>-name INTO TABLE temp42.
      cells->tag( `Button`
          )->a( n = `icon`    v = `sap-icon://delete`
          )->a( n = `type`    v = `Transparent`
          )->a( n = `tooltip` t = ms_texts-clear
          )->a( n = `press`   v = client->_event( val   = `LIST_DELETE`
                                                  t_arg = temp42 ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD labels_by_data.
        DATA temp44 TYPE abap_component_tab.
        DATA temp6 LIKE LINE OF temp44.
        DATA lr_comp LIKE REF TO temp6.
          DATA lv_label TYPE string.
            DATA temp45 TYPE /z2ui5/cl_utk_var_filter=>ty_s_label.

    TRY.
        temp44 = /z2ui5/cl_utk_util_context=>rtti_get_t_attri_by_any( val ).
        LOOP AT temp44 REFERENCE INTO lr_comp.
          IF lr_comp->type IS NOT BOUND.
            CONTINUE.
          ENDIF.
          lv_label = /z2ui5/cl_utk_util_context=>rtti_get_label_by_descr( lr_comp->type ).
          IF lv_label IS NOT INITIAL.
            CLEAR temp45.
            temp45-name = lr_comp->name.
            temp45-label = lv_label.
            INSERT temp45 INTO TABLE result.
          ENDIF.
        ENDLOOP.
      CATCH cx_root ##NO_HANDLER.
        " no dictionary to read the texts from - the technical names stay
    ENDTRY.

  ENDMETHOD.

  METHOD set_labels.

    FIELD-SYMBOLS <component> LIKE LINE OF mt_component.

    DATA ls_label LIKE LINE OF val.
      DATA lv_name TYPE string.
    LOOP AT val INTO ls_label.
      IF ls_label-label IS INITIAL.
        CONTINUE.
      ENDIF.
      lv_name = to_upper( ls_label-name ).
      LOOP AT mt_component ASSIGNING <component>.
        IF to_upper( <component>-name ) = lv_name.
          <component>-label = ls_label-label.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD label.

    DATA lv_name TYPE string.
    DATA ls_component LIKE LINE OF mt_component.
    lv_name = to_upper( name ).

    LOOP AT mt_component INTO ls_component.
      IF to_upper( ls_component-name ) = lv_name AND ls_component-label IS NOT INITIAL.
        result = ls_component-label.
        RETURN.
      ENDIF.
    ENDLOOP.
    result = name.

  ENDMETHOD.

  METHOD main.
      DATA lv_tag TYPE string.
      DATA lv_prefix TYPE string.
        FIELD-SYMBOLS <ls_open> TYPE /z2ui5/cl_utk_util_context=>ty_s_filter_multi.
        FIELD-SYMBOLS <ls_filter> TYPE /z2ui5/cl_utk_util_context=>ty_s_filter_multi.
        DATA lo_popup3 TYPE REF TO /z2ui5/cl_utk_var_pop_read.
        DATA lo_popup4 TYPE REF TO /z2ui5/cl_utk_var_pop_save.
        DATA temp9 LIKE LINE OF ms_result-t_filter.
        DATA lr_sql LIKE REF TO temp9.
        DATA temp46 TYPE /z2ui5/cl_utk_pop_range=>ty_s_setting.

    result = abap_true.

    " only the return of a popup THIS instance called (its nav tag): a host
    " with two selections, or one that opens a range or variant popup
    " itself, keeps its own returns. Handled on cancel too: the caller has
    " to display its view again, and the popup's events must not reach it
    IF client->check_on_nav_back( ) = abap_true AND mv_nav_id IS NOT INITIAL.

      lv_tag = client->get_nav_tag( ).

      lv_prefix = |{ mv_nav_id }_|.
      IF strlen( lv_tag ) > strlen( lv_prefix ) AND lv_tag CP |{ lv_prefix }*|.
        on_nav_back( client = client
                     kind   = substring( val = lv_tag
                                         off = strlen( lv_prefix ) ) ).
        RETURN.
      ENDIF.
    ENDIF.

    CASE client->get( )-event.

      WHEN `LIST_OPEN`.
        " the name comes from the client - an unknown one is ignored instead
        " of raising CX_SY_ITAB_LINE_NOT_FOUND

        READ TABLE ms_result-t_filter WITH KEY name = client->get_event_arg( 1 ) ASSIGNING <ls_open>.
        IF <ls_open> IS NOT ASSIGNED.
          RETURN.
        ENDIF.
        mv_popup_name = <ls_open>-name.
        " the label of the field as the title of the dialog
        CLEAR temp46.
        temp46-title = label( <ls_open>-name ).
        client->nav_app_call( app = /z2ui5/cl_utk_pop_range=>factory(
                                        t_range = <ls_open>-t_range
                                        setting = temp46
                                        texts   = ms_range_texts )
                              tag = nav_tag( cs_nav-range ) ).

      WHEN `LIST_DELETE`.
        mv_popup_name = client->get_event_arg( 1 ).
        " a field symbol, not CLEAR itab[ ... ]-component: the 702 downport
        " cannot rewrite that

        READ TABLE ms_result-t_filter WITH KEY name = mv_popup_name ASSIGNING <ls_filter>.
        IF <ls_filter> IS ASSIGNED.
          CLEAR <ls_filter>-t_range.
          CLEAR <ls_filter>-t_token.
        ENDIF.

      WHEN `BUTTON_LOAD`.

        lo_popup3 = /z2ui5/cl_utk_var_pop_read=>factory( var_check_user = abap_true
                                                              var_handle1    = ms_variant-handle01
                                                              var_handle2    = ms_variant-handle02
                                                              var_handle3    = ms_variant-handle03 ).
        client->nav_app_call( app = lo_popup3
                              tag = nav_tag( cs_nav-var_read ) ).

      WHEN `BUTTON_SAVE`.

        lo_popup4 = /z2ui5/cl_utk_var_pop_save=>factory( val            = ms_result
                                                              var_check_user = abap_true
                                                              var_handle1    = ms_variant-handle01
                                                              var_handle2    = ms_variant-handle02
                                                              var_handle3    = ms_variant-handle03 ).
        client->nav_app_call( app = lo_popup4
                              tag = nav_tag( cs_nav-var_save ) ).

      WHEN `DELETE_ALL`.


        LOOP AT ms_result-t_filter REFERENCE INTO lr_sql.
          CLEAR lr_sql->t_token.
          CLEAR lr_sql->t_range.
        ENDLOOP.

      WHEN OTHERS.
        result = abap_false.

    ENDCASE.

  ENDMETHOD.

  METHOD factory_by_name.

    r_result = factory_by_data( val       = /z2ui5/cl_utk_util_context=>rtti_create_tab_by_name( val )
                                s_variant = s_variant
                                t_label   = t_label ).
    r_result->ms_result-tab_name = val.

  ENDMETHOD.

  METHOD nav_tag.

    IF mv_nav_id IS INITIAL.
      mv_nav_id = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
    ENDIF.
    result = |{ mv_nav_id }_{ kind }|.

  ENDMETHOD.

  METHOD on_nav_back.

    FIELD-SYMBOLS <tab> TYPE /z2ui5/cl_utk_util_context=>ty_s_filter_multi.

    " the popup once - get_app_prev( ) loads and parses its draft
    DATA li_prev TYPE REF TO /z2ui5/if_app.
    DATA temp10 TYPE REF TO /z2ui5/cl_utk_pop_range.
    DATA temp11 TYPE abap_bool.
    DATA temp1 TYPE REF TO /z2ui5/cl_utk_var_pop_read.
    DATA temp2 TYPE abap_bool.
      DATA temp12 TYPE REF TO /z2ui5/cl_utk_pop_range.
      DATA ls_range TYPE /z2ui5/cl_utk_pop_range=>ty_s_result.
      DATA temp15 TYPE REF TO /z2ui5/cl_utk_var_pop_read.
      DATA ls_value TYPE /z2ui5/cl_utk_var_pop_read=>ty_s_result.
      DATA ls_result LIKE ms_result.
    li_prev = client->get_app_prev( ).



    TRY.
        temp10 ?= li_prev.
        temp11 = boolc( temp10 IS BOUND ).
      CATCH cx_sy_move_cast_error.
        temp11 = abap_false.
    ENDTRY.


    TRY.
        temp1 ?= li_prev.
        temp2 = boolc( temp1 IS BOUND ).
      CATCH cx_sy_move_cast_error.
        temp2 = abap_false.
    ENDTRY.
    IF kind = cs_nav-range AND temp11 = abap_true.

      temp12 ?= li_prev.

      ls_range = temp12->result( ).
      IF ls_range-check_confirmed = abap_true.
        READ TABLE ms_result-t_filter WITH KEY name = mv_popup_name ASSIGNING <tab>.
        IF <tab> IS ASSIGNED.
          <tab>-t_range = ls_range-t_range.
          <tab>-t_token = /z2ui5/cl_utk_util_context=>filter_get_token_t_by_range_t( <tab>-t_range ).
        ENDIF.
      ENDIF.

    ELSEIF kind = cs_nav-var_read AND temp2 = abap_true.

      temp15 ?= li_prev.

      ls_value = temp15->result( ).
      IF ls_value-check_confirmed = abap_true.
        " parsed into a copy - a parse that fails halfway must not leave
        " the selection half overwritten
        ls_result = ms_result.
        TRY.
            /z2ui5/cl_utk_util_context=>xml_parse( EXPORTING xml = ls_value-s_variant-data
                                             IMPORTING any = ls_result ).
            ms_result = ls_result.
          CATCH cx_root ##NO_HANDLER.
            " a variant that no longer fits the selection - the selection stays
        ENDTRY.
      ENDIF.

    ENDIF.
    " the save popup has stored its variant itself - nothing to take over

  ENDMETHOD.

  METHOD set_var_default.

    DATA ls_default TYPE /z2ui5/cl_utk_var_db=>ty_s_db.
      DATA ls_result LIKE ms_result.
    ls_default = /z2ui5/cl_utk_var_db=>db_read_default( ms_variant ).

    IF ls_default-data IS NOT INITIAL.
      " a default saved for an older shape of the selection no longer
      " parses (xml_parse raises) - the selection the caller handed in stays

      ls_result = ms_result.
      TRY.
          /z2ui5/cl_utk_util_context=>xml_parse( EXPORTING xml = ls_default-data
                                           IMPORTING any = ls_result ).
          ms_result = ls_result.
        CATCH cx_root ##NO_HANDLER.
      ENDTRY.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
