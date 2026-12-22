CLASS z2ui5_cl_utk_util_context DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.

    " abap-toolkit - Utility Functions for ABAP Cloud & Standard ABAP
    " version: `0.0.1`.
    " origin: https://github.com/oblomov-dev/abap-toolkit
    " author: https://github.com/oblomov-dev
    " license: MIT.

    CONSTANTS:
      BEGIN OF cs_ui5_msg_type,
        e TYPE string VALUE `Error` ##NO_TEXT,
        s TYPE string VALUE `Success` ##NO_TEXT,
        w TYPE string VALUE `Warning` ##NO_TEXT,
        i TYPE string VALUE `Information` ##NO_TEXT,
      END OF cs_ui5_msg_type.

    " Environment-abstracted character/format constants. Callers must read
    " these from z2ui5_cl_util instead of referencing cl_abap_char_utilities /
    " cl_abap_format directly, so the dependency on those SAP standard classes
    " lives in exactly one place (this class' class_constructor) and can be
    " ported once for non-ABAP runtimes (e.g. transpiled JS).
    CLASS-DATA cv_char_util_newline        TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_char_util_cr_lf          TYPE c LENGTH 2 READ-ONLY.
    CLASS-DATA cv_char_util_horizontal_tab TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_char_util_charsize       TYPE i          READ-ONLY.
    CLASS-DATA cv_format_e_xml_attr             TYPE i          READ-ONLY.

    " RTTI type-kind / kind / visibility constants, so callers can branch on
    " stored type_kind/kind fields without referencing cl_abap_typedescr /
    " cl_abap_objectdescr directly.
    CLASS-DATA cv_typedescr_typekind_table   TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_dref    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_oref    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_struct1 TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_struct2 TYPE c LENGTH 1 READ-ONLY.

    " the three elementary kinds whose JSON form is not their ABAP form
    " (ISO date/time strings, ISO timestamps) - what a caller converting a
    " scalar between the two representations has to branch on
    CLASS-DATA cv_typedescr_typekind_date    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_time    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_packed  TYPE c LENGTH 1 READ-ONLY.

    " the elementary kinds a caller has to tell apart to write a value into
    " a file and to read it back (the XLSX reader and writer): text, a
    " NUMC with its leading zeros, bytes
    CLASS-DATA cv_typedescr_typekind_char    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_num     TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_string  TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_hex     TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_xstring TYPE c LENGTH 1 READ-ONLY.

    CLASS-DATA cv_typedescr_kind_struct      TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_kind_elem        TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_kind_ref         TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_objectdescr_public         TYPE c LENGTH 1 READ-ONLY.

    CLASS-METHODS class_constructor.

    TYPES:
      BEGIN OF ty_s_name_value,
        n TYPE string,
        v TYPE string,
      END OF ty_s_name_value.
    TYPES ty_t_name_value TYPE STANDARD TABLE OF ty_s_name_value WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_token,
        key      TYPE string,
        text     TYPE string,
        visible  TYPE abap_bool,
        selkz    TYPE abap_bool,
        editable TYPE abap_bool,
      END OF ty_s_token.
    TYPES ty_t_token TYPE STANDARD TABLE OF ty_s_token WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_range,
        sign   TYPE c LENGTH 1,
        option TYPE c LENGTH 2,
        low    TYPE string,
        high   TYPE string,
      END OF ty_s_range.
    TYPES ty_t_range TYPE STANDARD TABLE OF ty_s_range WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_filter_multi,
        name            TYPE string,
        t_range         TYPE ty_t_range,
        t_token         TYPE ty_t_token,
        t_token_added   TYPE ty_t_token,
        t_token_removed TYPE ty_t_token,
      END OF ty_s_filter_multi.
    TYPES ty_t_filter_multi TYPE STANDARD TABLE OF ty_s_filter_multi WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_sql,
        tabname        TYPE string,
        check_autoload TYPE abap_bool,
        layout_name    TYPE string,
        layout_id      TYPE string,
        count          TYPE i,
        t_ref          TYPE REF TO data,
        where          TYPE string,
        t_filter       TYPE ty_t_filter_multi,
      END OF ty_s_sql.

    TYPES:
      BEGIN OF ty_s_msg,
        text       TYPE string,
        id         TYPE string,
        no         TYPE string,
        type       TYPE string,
        v1         TYPE string,
        v2         TYPE string,
        v3         TYPE string,
        v4         TYPE string,
        timestampl TYPE timestampl,
        t_meta     TYPE ty_t_name_value,
      END OF ty_s_msg,
      ty_t_msg TYPE STANDARD TABLE OF ty_s_msg WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_msg_box,
        text    TYPE string,
        type    TYPE string,
        title   TYPE string,
        details TYPE string,
        skip    TYPE abap_bool,
      END OF ty_s_msg_box.

    CLASS-METHODS ui5_get_msg_type
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    TYPES:
      "! the DDIC reference field of an amount (CURR, referencing a CUKY)
      "! or a quantity (QUAN, referencing a UNIT): the component of the
      "! same structure that holds the currency or the unit
      BEGIN OF ty_s_ref_field,
        name     TYPE string,
        currency TYPE abap_bool,
      END OF ty_s_ref_field.

    "! the core:require of the types the ui5_binding_* methods name: the
    "! aliases DateType, TimeType, FloatType, IntType, CurrType and
    "! UnitType. Set it once on the View or on any control above the bound
    "! ones - the aliases work on UI5 1.71 and on 2.x, where the global
    "! names of the types are gone
    CLASS-METHODS ui5_get_type_require
      RETURNING
        VALUE(result) TYPE string.

    "! the type alias of ui5_get_type_require( ) for an ABAP type kind
    "! (cl_abap_typedescr=>typekind_*) - empty for a kind that is shown as
    "! it is (characters, NUMC, strings, ...). check_currency / check_unit
    "! choose CurrType / UnitType for an amount or a quantity whose
    "! currency or unit is bound beside it
    CLASS-METHODS ui5_get_model_type
      IMPORTING
        type_kind      TYPE clike
        check_currency TYPE abap_bool DEFAULT abap_false
        check_unit     TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)  TYPE string.

    "! the formatOptions that go with ui5_get_model_type( ), as a binding
    "! object literal: the source pattern of a date or a time as the model
    "! carries it (yyyy-MM-dd, HH:mm:ss), the decimals of a packed number,
    "! the grouping of every number, no measure for an amount or a
    "! quantity. Empty when the kind has no type
    CLASS-METHODS ui5_get_format_options
      IMPORTING
        type_kind      TYPE clike
        decimals       TYPE i         DEFAULT 0
        check_currency TYPE abap_bool DEFAULT abap_false
        check_unit     TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)  TYPE string.

    "! the binding of path with the type and the format options of an ABAP
    "! type kind - {path} when the kind has no type. currency_path /
    "! unit_path bind the currency or the unit as the second part of a
    "! Currency / Unit type. The types are the aliases of
    "! ui5_get_type_require( ), which the view has to carry
    CLASS-METHODS ui5_binding_by_kind
      IMPORTING
        path          TYPE clike
        type_kind     TYPE clike
        decimals      TYPE i     DEFAULT 0
        currency_path TYPE clike OPTIONAL
        unit_path     TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! the binding of path with the type of val - val is only described,
    "! never read: a field of the bound attribute, or of a row of the same
    "! type for a relative path in a table template. A TIMESTAMP or a
    "! TIMESTAMPL travels as an ISO text and stays {path}
    CLASS-METHODS ui5_binding_typed
      IMPORTING
        path          TYPE clike
        val           TYPE any
        currency_path TYPE clike OPTIONAL
        unit_path     TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! the binding of the component comp of struc with a path relative to
    "! the row (`PRICE`) - for a cell of a table template. An amount or a
    "! quantity whose reference field the DDIC names in the same structure
    "! is bound with it as Currency / Unit (rtti_get_ref_field)
    CLASS-METHODS ui5_binding_typed_comp
      IMPORTING
        struc         TYPE any
        comp          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! the reference field of the component comp of struc as the DDIC has
    "! it - empty for a type that is no DDIC structure, a reference field
    "! outside struc, and always on ABAP Cloud and in the transpiled
    "! runtime (DDFIELDS is not released)
    CLASS-METHODS rtti_get_ref_field
      IMPORTING
        struc         TYPE any
        comp          TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_ref_field.

    CLASS-METHODS msg_get_t
      IMPORTING
        !val          TYPE any
        !val2         TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS rtti_get_data_element_text_l
      IMPORTING
        !val          TYPE any
      RETURNING
        VALUE(result) TYPE string.

    " Extracts the DDIC data element name (`\TYPE=...` part of the absolute
    " name) from a component's elementary type, so callers do not reference
    " cl_abap_elemdescr directly.
    CLASS-METHODS rtti_get_ddic_type_name
      IMPORTING
        type          TYPE REF TO cl_abap_datadescr
      RETURNING
        VALUE(result) TYPE string.

    " one component of a flat structure, with the one fact a JSON writer
    " decides by: json_kind is B for a boolean (abap_bool and its DDIC
    " twins, by type name - as ajson tells them apart), N for a number
    " (every numeric kind), S for a string (character, numeric text, string
    " and binary - all of which |{ }| renders as ajson does), D for a date
    " and T for a time (which ajson writes as ISO text, YYYY-MM-DD and
    " HH:MM:SS, and empty when initial), U for a packed field TYPED
    " timestamp and L for one typed timestampl (by type name as well -
    " ajson writes both as an ISO instant in UTC, time_get_iso_by_stamp
    " and time_get_iso_by_stampl), and empty for a kind no such writer
    " should take on - utclong and an enumeration
    TYPES:
      BEGIN OF ty_s_flat_comp,
        name      TYPE string,
        json_kind TYPE c LENGTH 1,
      END OF ty_s_flat_comp.
    TYPES ty_t_flat_comp TYPE STANDARD TABLE OF ty_s_flat_comp WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_sel_tab_type,
        tabledescr       TYPE REF TO cl_abap_tabledescr,
        check_table_line TYPE abap_bool,
      END OF ty_s_sel_tab_type.

    " Builds a working table type from the line type of the source table. If
    " the source line is elementary it is wrapped into a `TAB_LINE` component
    " (check_table_line reports whether that happened). By default no extra
    " column is added; when add_sel_field = abap_true an additional boolean
    " flag column named sel_field_name (default `ZZSELKZ`) is inserted.
    " Keeps the dynamic RTTI type construction (describe_by_data / create) in
    " one place so it can be ported once for non-ABAP runtimes.
    " `ir_tab` keeps its Hungarian name against the `val` convention used by
    " the rest of this class: abap2UI5's frozen src/99 package passes it as a
    " NAMED argument and cannot be edited, so renaming it there is blocked -
    " and a rename only in this catalog would show up as drift on every sync.
    " Rename it once that consumer drops the call.
    CLASS-METHODS rtti_create_sel_tab_type
      IMPORTING
        ir_tab         TYPE REF TO data
        add_sel_field  TYPE abap_bool DEFAULT abap_false
        sel_field_name TYPE clike     DEFAULT `ZZSELKZ`
      RETURNING
        VALUE(result)  TYPE ty_s_sel_tab_type.

    CLASS-METHODS msg_get
      IMPORTING
        VALUE(val)    TYPE any
        VALUE(val2)   TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    CLASS-METHODS msg_get_by_msg
      IMPORTING
        id            TYPE any
        no            TYPE any
        v1            TYPE any OPTIONAL
        v2            TYPE any OPTIONAL
        v3            TYPE any OPTIONAL
        v4            TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    " depth guards the mutual recursion between these two (an include whose
    " expansion reaches itself would otherwise be an unbounded stack).
    " Optional and last in the list, so every existing caller is unaffected
    CLASS-METHODS rtti_get_t_attri_by_include
      IMPORTING
        !type         TYPE REF TO cl_abap_datadescr
        depth         TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE abap_component_tab.

    CLASS-METHODS expand_components
      IMPORTING
        val           TYPE abap_component_tab
        depth         TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE abap_component_tab.

    TYPES:
      BEGIN OF ty_s_fix_val,
        low   TYPE string,
        high  TYPE string,
        descr TYPE string,
      END OF ty_s_fix_val.
    TYPES ty_t_fix_val TYPE STANDARD TABLE OF ty_s_fix_val WITH DEFAULT KEY.

    CLASS-METHODS rtti_get_t_ddic_fixed_values
      IMPORTING
        rollname      TYPE clike
        langu         TYPE clike DEFAULT sy-langu
      RETURNING
        VALUE(result) TYPE ty_t_fix_val ##NEEDED.

    CLASS-METHODS unassign_data
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! separator: the character between the cells, `;` as before the
    "! parameter existed (`,` or a tab for files of other locales)
    CLASS-METHODS itab_get_itab_by_csv
      IMPORTING
        val           TYPE string
        separator     TYPE string DEFAULT `;`
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! separator as in itab_get_itab_by_csv. A table of elementary lines
    "! (string_table) is one column TABLE_LINE
    CLASS-METHODS itab_get_csv_by_itab
      IMPORTING
        val           TYPE any
        separator     TYPE string DEFAULT `;`
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS filter_itab
      IMPORTING
        filter TYPE ty_t_filter_multi
      CHANGING
        val     TYPE STANDARD TABLE.

    CLASS-METHODS filter_get_multi_by_data
      IMPORTING
        val           TYPE data
      RETURNING
        VALUE(result) TYPE ty_t_filter_multi.

    "! Renders a filter as the WHERE clause of a dynamic SELECT.
    "! Never raises: an entry without a range, without a name or with a
    "! name of other characters than letters, digits, _ and / is left
    "! out, and so is a range line with an unknown option. An empty
    "! option counts as EQ, option and sign are read in any case. Quotes
    "! in the values are doubled; an excluding line is written as its
    "! negation and joined with AND.
    "! @parameter val       | the filter; only name and t_range of an entry are read, the tokens are not
    "! @parameter with_null | abap_true: an including row EQ with an empty value also selects NULL - ( A = '' OR A IS NULL ), for a column a join or a later added field left without value
    "! @parameter result    | the conditions without the word WHERE, e.g. ( A = '1' OR A = '2' ) AND ( B LIKE 'X%' ESCAPE '#' ); empty when no entry has a range
    CLASS-METHODS filter_get_sql_where
      IMPORTING
        val           TYPE ty_t_filter_multi
        with_null     TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS url_param_get
      IMPORTING
        val           TYPE clike
        url           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS rtti_get_classname_by_ref
      IMPORTING
        val           TYPE REF TO object
      RETURNING
        VALUE(result) TYPE string.

    "! Serializes any ABAP data to JSON (ajson).
    "! Raises when the data cannot be serialized.
    "! @parameter any       | a structure, an internal table or a single value
    "! @parameter name_case | how a component name becomes a member name: initial in lower case (ORDER_ID is order_id), CAMEL orderId, PASCAL OrderId
    "! @parameter result    | the JSON text; an empty string for an initial value - an empty table, an initial structure
    CLASS-METHODS json_stringify
      IMPORTING
        !any          TYPE any
        name_case     TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS xml_parse
      IMPORTING
        !xml TYPE clike
      EXPORTING
        !any TYPE any.

    CLASS-METHODS xml_stringify
      IMPORTING
        !any          TYPE any
      RETURNING
        VALUE(result) TYPE string
      RAISING
        cx_xslt_serialization_error.

    CLASS-METHODS boolean_check_by_data
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS boolean_abap_2_json
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! Deserializes JSON into ABAP data (ajson).
    "! Raises when the text is no valid JSON or a value does not fit the
    "! target.
    "! @parameter val       | the JSON text
    "! @parameter name_case | how a member name is written: initial as the component name in any case, CAMEL or PASCAL - orderId and OrderId fill ORDER_ID
    "! @parameter data      | the target, typed to fit the JSON; cleared first, members go by name, one without a component is ignored
    CLASS-METHODS json_parse
      IMPORTING
        val       TYPE any
        name_case TYPE clike OPTIONAL
      CHANGING
        !data TYPE any.

    CLASS-METHODS c_trim_upper
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS xml_srtti_stringify
      IMPORTING
        !data         TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS xml_srtti_parse
      IMPORTING
        rtti_data     TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO data.

    CLASS-METHODS time_get_timestampl
      RETURNING
        VALUE(result) TYPE timestampl.

    "! The current time stamp in whole seconds, as GET TIME STAMP fills a
    "! TIMESTAMP: truncated. time_get_timestampl assigned to a TIMESTAMP
    "! field rounds instead, and can land a second in the future.
    CLASS-METHODS time_get_timestamp
      RETURNING
        VALUE(result) TYPE timestamp.

    CLASS-METHODS c_trim
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS c_trim_lower
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS url_param_get_tab
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    CLASS-METHODS rtti_get_t_attri_by_oref
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_attrdescr_tab.

    CLASS-METHODS rtti_get_t_attri_by_any
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE cl_abap_structdescr=>component_table.

    CLASS-METHODS rtti_get_t_attri_by_table_name
      IMPORTING
        table_name    TYPE any
      RETURNING
        VALUE(result) TYPE cl_abap_structdescr=>component_table.

    CLASS-METHODS rtti_get_type_name
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! The type of the name - raises z2ui5_cx_utk_util_error where there is
    "! none, where describe_by_name ends the program
    CLASS-METHODS rtti_describe_by_name
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO cl_abap_typedescr.

    CLASS-METHODS rtti_check_class_exists
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS rtti_create_tab_by_name
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! A standard table whose line is built from components - the
    "! structdescr, the tabledescr and the CREATE DATA in one call.
    "! cx_sy_struct_creation and cx_sy_table_creation reach the caller.
    "! @parameter val    | the components, e.g. from rtti_get_t_attri_by_table_name
    "! @parameter result | a reference to the new, empty table
    CLASS-METHODS rtti_create_tab_by_comps
      IMPORTING
        val           TYPE abap_component_tab
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! A standard table whose line has one string component per name - the
    "! table for a file whose columns are only known when it is read (CSV,
    "! XLSX). The names have to be valid and unique component names.
    "! @parameter val    | the component names, in the order of the columns
    "! @parameter result | a reference to the new, empty table
    CLASS-METHODS rtti_create_tab_by_names
      IMPORTING
        val           TYPE string_table
      RETURNING
        VALUE(result) TYPE REF TO data.

    CLASS-METHODS rtti_get_type_kind
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS rtti_check_ref_data
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS boolean_check_by_name
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS filter_get_token_t_by_range_t
      IMPORTING
        val           TYPE ANY TABLE
      RETURNING
        VALUE(result) TYPE ty_t_token ##NEEDED.

    CLASS-METHODS filter_get_token_range_mapping
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    CLASS-METHODS itab_corresponding
      IMPORTING
        val  TYPE STANDARD TABLE
      CHANGING
        !tab TYPE STANDARD TABLE.

    CLASS-METHODS itab_filter_by_val
      IMPORTING
        val         TYPE clike
        fields      TYPE string_table OPTIONAL
        ignore_case TYPE abap_bool DEFAULT abap_false
      CHANGING
        !tab        TYPE STANDARD TABLE.

    CLASS-METHODS itab_get_by_struc
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    CLASS-METHODS itab_filter_by_t_range
      IMPORTING
        val  TYPE ty_t_filter_multi
      CHANGING
        !tab TYPE STANDARD TABLE.

    CLASS-METHODS conv_copy_ref_data
      IMPORTING
        !from         TYPE any
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! The content of a data URI (data:[mime][;base64],payload) - see
    "! conv_get_file_by_data_uri. A bare base64 payload without the
    "! `data:...,` prefix is decoded as base64.
    CLASS-METHODS conv_get_xstring_by_data_uri
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE xstring.

    TYPES:
      BEGIN OF ty_s_data_uri,
        mime_type TYPE string,
        content   TYPE xstring,
      END OF ty_s_data_uri.

    "! A data URI (RFC 2397, data:[mime][;charset=...][;base64],payload) as
    "! MIME type and content: the payload base64-decoded when the header
    "! says `;base64`, otherwise percent-decoded to its bytes (text between
    "! the escapes as UTF-8). The MIME type is lower case; when the URI
    "! names none, or only application/octet-stream, it is taken from
    "! file_name (file_get_mimetype) if one is given. A bare base64 payload
    "! without the `data:...,` prefix is decoded as base64.
    CLASS-METHODS conv_get_file_by_data_uri
      IMPORTING
        val           TYPE clike
        file_name     TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_data_uri.

    "! Run a conversion exit: CONVERSION_EXIT_&lt;convexit&gt;_INPUT, or _OUTPUT.
    "!
    "!   conv_exit( EXPORTING convexit = `MATN1` CHANGING value = lv_matnr ).
    "!   conv_exit( EXPORTING convexit = `ALPHA` from = i_vbeln CHANGING value = lv_docno ).
    "!
    "! A value the exit refuses - a unit that does not exist, a material
    "! number too long - raises z2ui5_cx_utk_util_error with the exit's own
    "! message; VALUE is then left as it was. A caller that can live with
    "! the unconverted value catches it and carries on.
    "!
    "! @parameter convexit | the exit's name: ALPHA, MATN1, CUNIT, HUID, ...
    "! @parameter output   | abap_true: the _OUTPUT direction
    "! @parameter from     | the value to convert, when it is not VALUE itself. The
    "!                       target's type decides the result - ALPHA pads to its length
    "! @parameter value    | converted in place, or the target of FROM
    "! Raises z2ui5_cx_utk_util_error: the exit refused the value, or does not exist
    CLASS-METHODS conv_exit
      IMPORTING
        convexit TYPE clike
        output   TYPE abap_bool DEFAULT abap_false
        from     TYPE any       OPTIONAL
      CHANGING
        value    TYPE data.

    CLASS-METHODS rtti_check_clike
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS c_starts_with
      IMPORTING
        val           TYPE clike
        prefix        TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS c_ends_with
      IMPORTING
        val           TYPE clike
        suffix        TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS c_split
      IMPORTING
        val           TYPE clike
        sep           TYPE clike
      RETURNING
        VALUE(result) TYPE string_table.

    CLASS-METHODS rtti_check_table
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS rtti_check_structure
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! whether a type kind is a number: i, int1, int2, int8, p, f,
    "! decfloat16, decfloat34 - the one list the number checks share. int8
    "! by its value `8`, a constant lower releases do not have. Public for
    "! a caller that holds the type kind of a component, not its value
    CLASS-METHODS rtti_check_typekind_number
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    " ========== String Extras ==========

    " ========== Number Formatting ==========

    CLASS-METHODS conv_string_to_number
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE decfloat34.

    " ========== Barcodes (own formats) ==========

    TYPES:
      "! one field of a barcode format that is not GS1 - a label of one's own
      "! or of a supplier. Which components count depends on the method:
      "! barcode_split_separator reads the fields in their order,
      "! barcode_split_position by pos and len, barcode_split_prefix by prefix
      BEGIN OF ty_s_barcode_field,
        "! name of the field in the result
        name     TYPE string,
        "! what the field starts with (barcode_split_prefix)
        prefix   TYPE string,
        "! first character of the field, counted from 1 (barcode_split_position)
        pos      TYPE i,
        "! number of characters. barcode_split_position: 0 = to the end;
        "! the other two: the most the field may hold, 0 = any number
        len      TYPE i,
        "! the field may be missing or empty
        optional TYPE abap_bool,
      END OF ty_s_barcode_field.
    TYPES ty_t_barcode_field TYPE STANDARD TABLE OF ty_s_barcode_field WITH EMPTY KEY.

    TYPES:
      "! one field of a split barcode
      BEGIN OF ty_s_barcode_value,
        name  TYPE string,
        value TYPE string,
      END OF ty_s_barcode_value.
    TYPES ty_t_barcode_value TYPE STANDARD TABLE OF ty_s_barcode_value WITH EMPTY KEY.

    " ========== Binary tables ==========

    "! The bytes of a binary table (SOLIX, BAPICONTEN, W3MIME, TLINE holding
    "! raw bytes, ...) as one xstring - the inverse of conv_get_bintab_by_xstring.
    "! @parameter length | number of bytes to keep, default all lines in full
    CLASS-METHODS conv_get_xstring_by_bintab
      IMPORTING
        val           TYPE STANDARD TABLE
        length        TYPE i OPTIONAL
      RETURNING
        VALUE(result) TYPE xstring.

    " ========== Parallel Processing ==========

    TYPES ty_t_object TYPE STANDARD TABLE OF REF TO object WITH EMPTY KEY.
    TYPES:
      BEGIN OF ty_s_parallel,
        "! position of the task in t_task
        index   TYPE i,
        "! the task after it ran - in parallel mode the copy that came back
        "! from the parallel session, holding the results it set
        task    TYPE REF TO object,
        "! error text if the task failed, initial otherwise
        message TYPE string,
      END OF ty_s_parallel.
    TYPES ty_t_parallel TYPE STANDARD TABLE OF ty_s_parallel WITH EMPTY KEY.

    " ========== Long Texts (SAPscript) ==========

    TYPES:
      BEGIN OF ty_s_longtext_line,
        "! paragraph format: `*` new paragraph, `/` new line, `=` continuous,
        "! initial = continuation separated by a blank
        format TYPE string,
        line   TYPE string,
      END OF ty_s_longtext_line.
    TYPES ty_t_longtext_line TYPE STANDARD TABLE OF ty_s_longtext_line WITH EMPTY KEY.

    " ========== RFC ==========

    " ========== qRFC inbound queues ==========

    TYPES:
      BEGIN OF ty_s_qrfc_queue,
        client  TYPE string,
        qname   TYPE string,
        dest    TYPE string,
        "! READY, RUNNING, STOP, SYSFAIL, CPICERR, RETRY, WAITING, ...
        qstate  TYPE string,
        "! number of entries in the queue
        qdeep   TYPE i,
        errmess TYPE string,
      END OF ty_s_qrfc_queue.
    TYPES ty_t_qrfc_queue TYPE STANDARD TABLE OF ty_s_qrfc_queue WITH EMPTY KEY.

    "! The qRFC inbound queues with their status and number of entries
    "! (TRFC_QIN_OVERVIEW, the list of SMQ2). Standard ABAP only.
    "! @parameter qname  | queue name, generic with `*`
    "! @parameter client | initial: the current client
    CLASS-METHODS qrfc_in_get_overview
      IMPORTING
        qname         TYPE clike DEFAULT `*`
        client        TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_qrfc_queue.

    "! The qRFC outbound queues with their status and number of entries
    "! (TRFC_QOUT_OVERVIEW, the list of SMQ1) - the counterpart of
    "! qrfc_in_get_overview. Standard ABAP only.
    "! @parameter qname  | queue name, generic with `*`
    "! @parameter dest   | destination, generic with `*`; initial: all
    "! @parameter client | initial: the current client
    CLASS-METHODS qrfc_out_get_overview
      IMPORTING
        qname         TYPE clike DEFAULT `*`
        dest          TYPE clike OPTIONAL
        client        TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_qrfc_queue.

    " ========== Interface monitoring: tRFC, IDoc, short dumps ==========

    TYPES:
      BEGIN OF ty_s_trfc,
        "! the transaction id of the LUW, 24 characters
        tid        TYPE string,
        "! the number of the call within its LUW
        luw_count  TYPE string,
        dest       TYPE string,
        function   TYPE string,
        "! CPICERR, SYSFAIL, RECORDED, EXECUTED, SYSLOAD, VBRECORD, ...
        status     TYPE string,
        error_text TYPE string,
        user       TYPE string,
        date       TYPE d,
        time       TYPE t,
        "! the number of attempts made so far
        retries    TYPE i,
        "! the transaction that made the call
        tcode      TYPE string,
        "! the host the call was made on
        host       TYPE string,
      END OF ty_s_trfc.
    TYPES ty_t_trfc TYPE STANDARD TABLE OF ty_s_trfc WITH EMPTY KEY.

    "! The transactional RFC calls that are not through (table ARFCSSTATE,
    "! the list of SM58), newest first: a row is a function call of an LUW
    "! that was recorded and not yet sent, or that failed (CPICERR,
    "! SYSFAIL) - a call that went through is deleted from the table. The
    "! ranges select as select-options do; date_from / date_to limit the
    "! date of the call. max_rows 0 reads all. Read-only. Standard ABAP
    "! only.
    CLASS-METHODS trfc_search
      IMPORTING
        t_dest        TYPE ty_t_range OPTIONAL
        t_function    TYPE ty_t_range OPTIONAL
        t_status      TYPE ty_t_range OPTIONAL
        t_user        TYPE ty_t_range OPTIONAL
        date_from     TYPE d OPTIONAL
        date_to       TYPE d OPTIONAL
        max_rows      TYPE i DEFAULT 500
      RETURNING
        VALUE(result) TYPE ty_t_trfc.

    TYPES:
      BEGIN OF ty_s_idoc,
        "! the IDoc number, 16 digits
        docnum           TYPE string,
        "! 03 passed to port, 12 dispatched, 51 application error,
        "! 53 posted, 64 ready for the application, ...
        status           TYPE string,
        "! 1 outbound, 2 inbound
        direction        TYPE string,
        message_type     TYPE string,
        basic_type       TYPE string,
        extension        TYPE string,
        sender_port      TYPE string,
        "! partner type of the sender: LS, KU, LI, ...
        sender_type      TYPE string,
        sender_partner   TYPE string,
        receiver_port    TYPE string,
        receiver_type    TYPE string,
        receiver_partner TYPE string,
        created_date     TYPE d,
        created_time     TYPE t,
        changed_date     TYPE d,
        changed_time     TYPE t,
      END OF ty_s_idoc.
    TYPES ty_t_idoc TYPE STANDARD TABLE OF ty_s_idoc WITH EMPTY KEY.

    "! IDoc control records (table EDIDC, the list of WE02 / WE05), newest
    "! first. The ranges select as select-options do: t_docnum takes a
    "! number without its leading zeros, t_partner finds an IDoc by its
    "! sender or its receiver partner number; date_from / date_to limit the
    "! date the IDoc was created. max_rows 0 reads all. Read-only. Standard
    "! ABAP only.
    CLASS-METHODS idoc_search
      IMPORTING
        t_docnum       TYPE ty_t_range OPTIONAL
        t_status       TYPE ty_t_range OPTIONAL
        t_direction    TYPE ty_t_range OPTIONAL
        t_message_type TYPE ty_t_range OPTIONAL
        t_basic_type   TYPE ty_t_range OPTIONAL
        t_partner      TYPE ty_t_range OPTIONAL
        date_from      TYPE d OPTIONAL
        date_to        TYPE d OPTIONAL
        max_rows       TYPE i DEFAULT 500
      RETURNING
        VALUE(result)  TYPE ty_t_idoc.

    TYPES:
      BEGIN OF ty_s_idoc_status,
        "! the number of the status record within its second
        counter     TYPE string,
        date        TYPE d,
        time        TYPE t,
        status      TYPE string,
        "! the description of the status in the logon language (TEDS2)
        status_text TYPE string,
        "! the message of the status record with its variables filled in
        text        TYPE string,
        "! message type: S, I, W, E, A
        msgtype     TYPE string,
        msgid       TYPE string,
        msgno       TYPE string,
        user        TYPE string,
        program     TYPE string,
        "! the number of the segment the status is about
        segment     TYPE string,
        "! the field of that segment
        field       TYPE string,
      END OF ty_s_idoc_status.
    TYPES ty_t_idoc_status TYPE STANDARD TABLE OF ty_s_idoc_status WITH EMPTY KEY.

    "! The status records of an IDoc (table EDIDS), oldest first, each with
    "! the description of its status (TEDS2) and its message as a text: the
    "! T100 message of STAMID / STAMNO with STAPA1 to STAPA4, or for a
    "! record without a message id the text STATXT with its `&amp;`
    "! placeholders filled. docnum: with or without leading zeros. An IDoc
    "! that does not exist gives an empty table. Read-only. Standard ABAP
    "! only.
    CLASS-METHODS idoc_get_status
      IMPORTING
        docnum        TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_idoc_status.

    TYPES:
      BEGIN OF ty_s_dump,
        date          TYPE d,
        time          TYPE t,
        "! the application server the dump was written on
        host          TYPE string,
        user          TYPE string,
        client        TYPE string,
        "! the work process index, which tells apart two dumps of one second
        modno         TYPE string,
        "! the runtime error: MESSAGE_TYPE_X, TIME_OUT, ...
        runtime_error TYPE string,
        "! the program that was running
        program       TYPE string,
      END OF ty_s_dump.
    TYPES ty_t_dump TYPE STANDARD TABLE OF ty_s_dump WITH EMPTY KEY.

    "! Short dumps, newest first - what the list of ST22 shows. It relies
    "! on the table SNAP, read without a function module (none has the
    "! same interface on every release): the first row of a dump (SEQNO
    "! 000) carries date, time, host, user and client as key fields, and
    "! in FLIST a list of fields - a two-character id, three digits of
    "! length, the value - from which the runtime error (id FC) and the
    "! program (id AP) are taken; one the row does not carry stays empty.
    "! t_user selects as a select-option, date_from / date_to limit the
    "! date - without either it is today. max_rows 0 reads all. Dumps of
    "! all clients are listed, as in ST22. Read-only. Standard ABAP only.
    CLASS-METHODS dump_search
      IMPORTING
        t_user        TYPE ty_t_range OPTIONAL
        date_from     TYPE d OPTIONAL
        date_to       TYPE d OPTIONAL
        max_rows      TYPE i DEFAULT 200
      RETURNING
        VALUE(result) TYPE ty_t_dump.

    " ========== Workflow inbox (SAP Business Workflow) ==========
    " The work items of a user and what an approver does with them, by the
    " SAP_WAPI_* function modules, each called by name. Standard ABAP only.
    " A module that answers with a return code other than 0 raises
    " z2ui5_cx_utk_util_error with its messages. with_commit: the
    " module commits (DO_COMMIT, the default); abap_false for a caller that
    " must not commit.

    TYPES:
      BEGIN OF ty_s_wf_item,
        "! the work item id, 12 digits
        workitem_id  TYPE string,
        "! the task: TS&lt;number&gt; a standard task, WS a workflow, ...
        task_id      TYPE string,
        "! the subject of the work item
        text         TYPE string,
        "! READY, SELECTED (reserved), STARTED (in process), COMMITTED
        "! (executed, to be confirmed), ...
        status       TYPE string,
        "! 1 highest to 9 lowest, 5 is normal
        priority     TYPE string,
        created_date TYPE d,
        created_time TYPE t,
        "! the latest end, initial for an item without a deadline
        due_date     TYPE d,
        due_time     TYPE t,
        "! the user who started the workflow
        creator      TYPE string,
        "! the user who forwarded the item, initial if nobody did
        forwarded_by TYPE string,
        "! a user decision (task TS00008267): wf_get_detail lists its
        "! alternatives, wf_decide completes it
        is_decision  TYPE abap_bool,
      END OF ty_s_wf_item.
    TYPES ty_t_wf_item TYPE STANDARD TABLE OF ty_s_wf_item WITH EMPTY KEY.

    "! The work items in the inbox of a user (SAP_WAPI_CREATE_WORKLIST),
    "! newest first. user: initial is the current user. t_task selects by
    "! task id as a select-option. only_open: the items to work on - READY,
    "! SELECTED and STARTED; abap_false lists every item of the worklist.
    "! max_rows 0 lists all. is_decision is set for the generic decision
    "! task TS00008267; a decision task of a customer's own is recognized
    "! by wf_get_detail, which reads the alternatives. Standard ABAP only.
    CLASS-METHODS wf_get_worklist
      IMPORTING
        user          TYPE clike OPTIONAL
        t_task        TYPE ty_t_range OPTIONAL
        only_open     TYPE abap_bool DEFAULT abap_true
        max_rows      TYPE i DEFAULT 200
      RETURNING
        VALUE(result) TYPE ty_t_wf_item.

    TYPES:
      BEGIN OF ty_s_wf_object,
        "! BO a business object type, CL a class
        category TYPE string,
        "! the object type: BUS2012, ...
        type     TYPE string,
        "! the key of the object
        key      TYPE string,
      END OF ty_s_wf_object.
    TYPES ty_t_wf_object TYPE STANDARD TABLE OF ty_s_wf_object WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_wf_alternative,
        "! the key wf_decide takes
        key  TYPE string,
        text TYPE string,
      END OF ty_s_wf_alternative.
    TYPES ty_t_wf_alternative TYPE STANDARD TABLE OF ty_s_wf_alternative WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_wf_detail,
        workitem_id    TYPE string,
        "! the description of the task, its lines joined by a line feed
        description    TYPE string,
        "! the container elements with a single value: n the element, v
        "! the value
        t_container    TYPE ty_t_name_value,
        "! the objects attached to the work item
        t_object       TYPE ty_t_wf_object,
        "! abap_true if the item is a user decision
        is_decision    TYPE abap_bool,
        "! the question of a user decision
        decision_title TYPE string,
        "! the alternatives of a user decision
        t_alternative  TYPE ty_t_wf_alternative,
      END OF ty_s_wf_detail.

    "! What an approver needs to decide on a work item: the description
    "! (SAP_WAPI_WORKITEM_DESCRIPTION), the container values
    "! (SAP_WAPI_READ_CONTAINER), the attached objects
    "! (SAP_WAPI_GET_OBJECTS) and, for a user decision, its title and
    "! alternatives (SAP_WAPI_DECISION_READ - an item that module does not
    "! answer for is no decision). Raises z2ui5_cx_utk_util_error for
    "! an id that is no work item id; a part that cannot be read stays
    "! empty. Standard ABAP only.
    CLASS-METHODS wf_get_detail
      IMPORTING
        workitem_id   TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_wf_detail.

    "! Completes a user decision with one of its alternatives
    "! (SAP_WAPI_DECISION_COMPLETE). decision_key: the key of
    "! wf_get_detail's t_alternative. note: a text that is attached to the
    "! work item first (SAP_WAPI_ATTACHMENT_ADD) - if it cannot be
    "! attached the decision is not made. Raises
    "! z2ui5_cx_utk_util_error with the messages of the module if it
    "! refuses. Standard ABAP only.
    CLASS-METHODS wf_decide
      IMPORTING
        workitem_id  TYPE clike
        decision_key TYPE clike
        note         TYPE clike OPTIONAL
        with_commit  TYPE abap_bool DEFAULT abap_true.

    "! Completes a dialog work item that is no user decision
    "! (SAP_WAPI_WORKITEM_COMPLETE). t_container: container elements to
    "! set with the completion - n the element, v the value. Raises
    "! z2ui5_cx_utk_util_error with the messages of the module if it
    "! refuses. Standard ABAP only.
    CLASS-METHODS wf_complete
      IMPORTING
        workitem_id TYPE clike
        t_container TYPE ty_t_name_value OPTIONAL
        with_commit TYPE abap_bool DEFAULT abap_true.

    "! Reserves a work item for the current user (SAP_WAPI_RESERVE_WORKITEM)
    "! - it leaves the inboxes of the other recipients. Standard ABAP only.
    CLASS-METHODS wf_reserve
      IMPORTING
        workitem_id TYPE clike
        with_commit TYPE abap_bool DEFAULT abap_true.

    "! Puts a reserved work item back (SAP_WAPI_PUT_BACK_WORKITEM) - every
    "! recipient sees it again. Standard ABAP only.
    CLASS-METHODS wf_release
      IMPORTING
        workitem_id TYPE clike
        with_commit TYPE abap_bool DEFAULT abap_true.

    "! Forwards a work item to another user (SAP_WAPI_FORWARD_WORKITEM).
    "! Standard ABAP only.
    CLASS-METHODS wf_forward
      IMPORTING
        workitem_id TYPE clike
        user        TYPE clike
        with_commit TYPE abap_bool DEFAULT abap_true.

    " ========== BAPI ==========
    " Calling BAPIs and function modules: one message table, one LUW
    " contract. The message table (ct_bapiret / it_bapiret) is ANY table
    " whose rows carry the components of BAPIRET2 - TYPE, ID, NUMBER,
    " MESSAGE, MESSAGE_V1 to MESSAGE_V4 (BAPIRET2, BAPIRET1, BAPIRETURN1 and
    " the like; a component the row type does not have stays out). No DDIC
    " type in a signature and every module called by name, so the class
    " compiles everywhere - the modules themselves are Standard ABAP.

    " ========== MIME Repository ==========

    " ========== Spool & Forms ==========

    TYPES:
      BEGIN OF ty_s_printer,
        "! the short name (4 characters) that SUBMIT ... TO SAP-SPOOL and
        "! the spool parameters take
        short_name  TYPE string,
        "! the long name the user sees (SPAD)
        name        TYPE string,
        device_type TYPE string,
        location    TYPE string,
        "! the comment maintained in SPAD
        message     TYPE string,
      END OF ty_s_printer.
    TYPES ty_t_printer TYPE STANDARD TABLE OF ty_s_printer WITH EMPTY KEY.

    "! The output devices of the system (TSP03D) that are not locked in SPAD,
    "! sorted by long name - the list behind the printer field of the SAP GUI
    "! print dialog. t_name selects them by long name as a select-option.
    "! max_rows 0 reads all. Not on ABAP Cloud.
    CLASS-METHODS print_get_printers
      IMPORTING
        t_name        TYPE ty_t_range OPTIONAL
        max_rows      TYPE i DEFAULT 500
      RETURNING
        VALUE(result) TYPE ty_t_printer.

    "! The default output device of a user (USR01-SPLD, maintained in SU3),
    "! as its long name; empty when the user has none. Not on ABAP Cloud.
    CLASS-METHODS print_get_default_printer
      IMPORTING
        user          TYPE clike DEFAULT sy-uname
      RETURNING
        VALUE(result) TYPE string.

    " ========== Report Variants ==========

    TYPES:
      BEGIN OF ty_s_variant,
        variant TYPE string,
        text    TYPE string,
      END OF ty_s_variant.
    TYPES ty_t_variant TYPE STANDARD TABLE OF ty_s_variant WITH EMPTY KEY.
    TYPES:
      BEGIN OF ty_s_variant_value,
        "! name of the parameter or select-option
        selname TYPE string,
        "! `P` parameter, `S` select-option
        kind    TYPE string,
        sign    TYPE string,
        option  TYPE string,
        low     TYPE string,
        high    TYPE string,
      END OF ty_s_variant_value.
    TYPES ty_t_variant_value TYPE STANDARD TABLE OF ty_s_variant_value WITH EMPTY KEY.

    " ========== ABAP Messaging Channels ==========

    " ========== Attachments (Generic Object Services) ==========

    TYPES:
      BEGIN OF ty_s_gos,
        doc_id      TYPE string,
        file_name   TYPE string,
        description TYPE string,
        file_ext    TYPE string,
        size        TYPE i,
        created_by  TYPE string,
        created_on  TYPE d,
      END OF ty_s_gos.
    TYPES ty_t_gos TYPE STANDARD TABLE OF ty_s_gos WITH EMPTY KEY.

    "! Attaches a file to a business object (GOS attachment list), e.g.
    "! object_type `BUS2012` with a purchase order number. Commits the
    "! relationship (BINARY_RELATION_CREATE_COMMIT). Standard ABAP only.
    CLASS-METHODS gos_attach
      IMPORTING
        object_type   TYPE clike
        object_key    TYPE clike
        file_name     TYPE clike
        content       TYPE xstring
        description   TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! The GOS attachments of a business object. Standard ABAP only.
    CLASS-METHODS gos_list
      IMPORTING
        object_type   TYPE clike
        object_key    TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_gos.

    "! The content of a GOS attachment (doc_id from gos_list). Standard ABAP
    "! only. Any SAPoffice document is read, with no authorization check - a
    "! caller that takes doc_id from a user checks that the user may see the
    "! business object it belongs to.
    CLASS-METHODS gos_read
      IMPORTING
        doc_id        TYPE clike
      RETURNING
        VALUE(result) TYPE xstring.

    "! Removes a GOS attachment (doc_id from gos_list) from a business
    "! object and deletes its document. Only a document that is attached to
    "! this object is touched - a doc_id from a user cannot name any other
    "! SAPoffice document. Commits (BINARY_RELATION_DELETE_COMMIT). Standard
    "! ABAP only.
    CLASS-METHODS gos_delete
      IMPORTING
        object_type TYPE clike
        object_key  TYPE clike
        doc_id      TYPE clike.

    " ========== Business Document Service (BDS) ==========

    " One document of a BDS object (CL_BDS_DOCUMENT_SET, transaction OAOR):
    " doc_id identifies it within classname / classtype / object_key,
    " created_at and changed_at are the KPro time stamps as they are stored
    " (YYYYMMDDhhmmss).
    TYPES:
      BEGIN OF ty_s_bds,
        doc_id      TYPE string,
        file_name   TYPE string,
        description TYPE string,
        mime_type   TYPE string,
        file_ext    TYPE string,
        doc_class   TYPE string,
        doc_type    TYPE string,
        size        TYPE i,
        created_by  TYPE string,
        created_at  TYPE string,
        changed_by  TYPE string,
        changed_at  TYPE string,
      END OF ty_s_bds.
    TYPES ty_t_bds TYPE STANDARD TABLE OF ty_s_bds WITH EMPTY KEY.

    " A class registered for BDS (table BDS_LOCL) with the table that links
    " its objects to their documents.
    TYPES:
      BEGIN OF ty_s_bds_class,
        classname  TYPE string,
        classtype  TYPE string,
        link_table TYPE string,
      END OF ty_s_bds_class.
    TYPES ty_t_bds_class TYPE STANDARD TABLE OF ty_s_bds_class WITH EMPTY KEY.

    "! The documents of a BDS object (CL_BDS_DOCUMENT_SET=>GET_INFO) - what
    "! transaction OAOR shows for classname / classtype / object_key. No
    "! document is an empty result. Standard ABAP only.
    "! @parameter classname  | e.g. `/FLEXUS/YAR2_SIGNATURE`
    "! @parameter classtype  | `OT` (other objects), `BO` (business object) or `CL` (class)
    "! @parameter object_key | the key of the object, e.g. a document number
    CLASS-METHODS bds_list
      IMPORTING
        classname     TYPE clike
        classtype     TYPE clike DEFAULT `OT`
        object_key    TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_bds.

    "! The content of a BDS document (doc_id from bds_list,
    "! CL_BDS_DOCUMENT_SET=>GET_WITH_TABLE). Only a document of this object
    "! is read - a doc_id from a user cannot name any other one; BDS checks
    "! the authorization (S_BDS_DS). Standard ABAP only.
    CLASS-METHODS bds_read
      IMPORTING
        classname     TYPE clike
        classtype     TYPE clike DEFAULT `OT`
        object_key    TYPE clike
        doc_id        TYPE clike
      RETURNING
        VALUE(result) TYPE xstring.

    "! Stores a file as a BDS document of an object
    "! (CL_BDS_DOCUMENT_SET=>CREATE_WITH_TABLE) and returns its doc_id.
    "! Standard ABAP only.
    "! @parameter mime_type         | initial: from the extension (file_get_mimetype)
    "! @parameter doc_type          | BDS document type, initial: `BDS_IMAGE` for an image, `BDS_ATTACH` otherwise
    "! @parameter replace_pattern   | documents of the object whose file name matches this pattern
    "!                                (CP, e.g. `SIGNATURE_*`) are deleted once the new one is stored
    "! @parameter register          | abap_true: a class that is not in BDS_LOCL is registered first,
    "!                                as a copy of the entry of register_template
    "! @parameter register_template | the class whose BDS_LOCL entry (content repository, document
    "!                                classes, link table) a new class takes over
    "! @parameter with_commit       | COMMIT WORK at the end - abap_false for a caller that must not commit
    CLASS-METHODS bds_save
      IMPORTING
        classname         TYPE clike
        classtype         TYPE clike DEFAULT `OT`
        object_key        TYPE clike
        file_name         TYPE clike
        content           TYPE xstring
        description       TYPE clike OPTIONAL
        mime_type         TYPE clike OPTIONAL
        doc_type          TYPE clike OPTIONAL
        replace_pattern   TYPE clike OPTIONAL
        register          TYPE abap_bool DEFAULT abap_false
        register_template TYPE clike DEFAULT `SOFFICEINTEGRATION`
        with_commit       TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result)     TYPE string.

    "! Deletes a BDS document (doc_id from bds_list) of an object
    "! (CL_BDS_DOCUMENT_SET=>DELETE). Only a document of this object is
    "! touched - a doc_id from a user cannot name any other one. Standard
    "! ABAP only.
    "! @parameter with_commit | COMMIT WORK at the end - abap_false for a caller that must not commit
    CLASS-METHODS bds_delete
      IMPORTING
        classname   TYPE clike
        classtype   TYPE clike DEFAULT `OT`
        object_key  TYPE clike
        doc_id      TYPE clike
        with_commit TYPE abap_bool DEFAULT abap_true.

    "! The classes registered for BDS (table BDS_LOCL), for a value help.
    "! Standard ABAP only.
    "! @parameter classname | CP pattern on the class name, initial: all
    CLASS-METHODS bds_list_classes
      IMPORTING
        classname     TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_bds_class.

    "! The keys of the objects of a BDS class that have documents: read from
    "! the link table of the class (BDS_LOCL, BDS_CONN00 by default), sorted.
    "! Standard ABAP only.
    "! @parameter max_rows | 0: all
    CLASS-METHODS bds_list_keys
      IMPORTING
        classname     TYPE clike
        classtype     TYPE clike DEFAULT `OT`
        max_rows      TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE string_table.

    " ========== Deep Comparison ==========

    TYPES:
      BEGIN OF ty_s_field_diff,
        fieldname TYPE string,
        old_value TYPE string,
        new_value TYPE string,
      END OF ty_s_field_diff.
    TYPES ty_t_field_diff TYPE STANDARD TABLE OF ty_s_field_diff WITH EMPTY KEY.

    " ========== Stopwatch ==========

    " ========== Authorization Check ==========

    " ========== Enum/Domain Helpers ==========

    " ========== Deep Field Access ==========

    " ========== Lock Extensions ==========

    " ========== Number Range ==========

    " ========== Change Documents ==========

    " ========== Background Job ==========

    " ========== Email ==========

    TYPES:
      BEGIN OF ty_syst,
        index TYPE i,
        pagno TYPE i,
        tabix TYPE i,
        tfill TYPE i,
        tlopc TYPE i,
        tmaxl TYPE i,
        toccu TYPE i,
        ttabc TYPE i,
        tstis TYPE i,
        ttabi TYPE i,
        dbcnt TYPE i,
        fdpos TYPE i,
        colno TYPE i,
        linct TYPE i,
        linno TYPE i,
        linsz TYPE i,
        pagct TYPE i,
        macol TYPE i,
        marow TYPE i,
        tleng TYPE i,
        sfoff TYPE i,
        willi TYPE i,
        lilli TYPE i,
        subrc TYPE i,
        fleng TYPE i,
        cucol TYPE i,
        curow TYPE i,
        lsind TYPE i,
        listi TYPE i,
        stepl TYPE i,
        tpagi TYPE i,
        winx1 TYPE i,
        winy1 TYPE i,
        winx2 TYPE i,
        winy2 TYPE i,
        winco TYPE i,
        winro TYPE i,
        windi TYPE i,
        srows TYPE i,
        scols TYPE i,
        loopc TYPE i,
        folen TYPE i,
        fodec TYPE i,
        tzone TYPE i,
        dayst TYPE c LENGTH 1,
        ftype TYPE c LENGTH 1,
        appli TYPE x LENGTH 2,
        fdayw TYPE int1,
        ccurs TYPE p LENGTH 9 DECIMALS 0,
        ccurt TYPE p LENGTH 9 DECIMALS 0,
        debug TYPE c LENGTH 1,
        ctype TYPE c LENGTH 1,
        input TYPE c LENGTH 1,
        langu TYPE c LENGTH 1,
        modno TYPE i,
        batch TYPE c LENGTH 1,
        binpt TYPE c LENGTH 1,
        calld TYPE c LENGTH 1,
        dynnr TYPE c LENGTH 4,
        dyngr TYPE c LENGTH 4,
        newpa TYPE c LENGTH 1,
        pri40 TYPE c LENGTH 1,
        rstrt TYPE c LENGTH 1,
        wtitl TYPE c LENGTH 1,
        cpage TYPE i,
        dbnam TYPE c LENGTH 20,
        mandt TYPE c LENGTH 3,
        prefx TYPE c LENGTH 3,
        fmkey TYPE c LENGTH 3,
        pexpi TYPE n LENGTH 1,
        prini TYPE n LENGTH 1,
        primm TYPE c LENGTH 1,
        prrel TYPE c LENGTH 1,
        playo TYPE c LENGTH 5,
        prbig TYPE c LENGTH 1,
        playp TYPE c LENGTH 1,
        prnew TYPE c LENGTH 1,
        prlog TYPE c LENGTH 1,
        pdest TYPE c LENGTH 4,
        plist TYPE c LENGTH 12,
        pauth TYPE n LENGTH 2,
        prdsn TYPE c LENGTH 6,
        pnwpa TYPE c LENGTH 1,
        callr TYPE c LENGTH 8,
        repi2 TYPE c LENGTH 40,
        rtitl TYPE c LENGTH 70,
        prrec TYPE c LENGTH 12,
        prtxt TYPE c LENGTH 68,
        prabt TYPE c LENGTH 12,
        lpass TYPE c LENGTH 4,
        nrpag TYPE c LENGTH 1,
        paart TYPE c LENGTH 16,
        prcop TYPE n LENGTH 3,
        batzs TYPE c LENGTH 1,
        bspld TYPE c LENGTH 1,
        brep4 TYPE c LENGTH 4,
        batzo TYPE c LENGTH 1,
        batzd TYPE c LENGTH 1,
        batzw TYPE c LENGTH 1,
        batzm TYPE c LENGTH 1,
        ctabl TYPE c LENGTH 4,
        dbsys TYPE c LENGTH 10,
        dcsys TYPE c LENGTH 4,
        macdb TYPE c LENGTH 4,
        sysid TYPE c LENGTH 8,
        opsys TYPE c LENGTH 10,
        pfkey TYPE c LENGTH 20,
        saprl TYPE c LENGTH 4,
        tcode TYPE c LENGTH 20,
        ucomm TYPE c LENGTH 70,
        cfwae TYPE c LENGTH 5,
        chwae TYPE c LENGTH 5,
        spono TYPE n LENGTH 10,
        sponr TYPE n LENGTH 10,
        waers TYPE c LENGTH 5,
        cdate TYPE d,
        datum TYPE d,
        slset TYPE c LENGTH 14,
        subty TYPE x LENGTH 1,
        subcs TYPE c LENGTH 1,
        group TYPE c LENGTH 1,
        ffile TYPE c LENGTH 8,
        uzeit TYPE t,
        dsnam TYPE c LENGTH 8,
        tabid TYPE c LENGTH 8,
        tfdsn TYPE c LENGTH 8,
        uname TYPE c LENGTH 12,
        lstat TYPE c LENGTH 16,
        abcde TYPE c LENGTH 26,
        marky TYPE c LENGTH 1,
        sfnam TYPE c LENGTH 30,
        tname TYPE c LENGTH 30,
        msgli TYPE c LENGTH 60,
        title TYPE c LENGTH 70,
        entry TYPE c LENGTH 72,
        lisel TYPE c LENGTH 255,
        uline TYPE c LENGTH 255,
        xcode TYPE c LENGTH 70,
        cprog TYPE c LENGTH 40,
        xprog TYPE c LENGTH 40,
        xform TYPE c LENGTH 30,
        ldbpg TYPE c LENGTH 40,
        tvar0 TYPE c LENGTH 20,
        tvar1 TYPE c LENGTH 20,
        tvar2 TYPE c LENGTH 20,
        tvar3 TYPE c LENGTH 20,
        tvar4 TYPE c LENGTH 20,
        tvar5 TYPE c LENGTH 20,
        tvar6 TYPE c LENGTH 20,
        tvar7 TYPE c LENGTH 20,
        tvar8 TYPE c LENGTH 20,
        tvar9 TYPE c LENGTH 20,
        msgid TYPE c LENGTH 20,
        msgty TYPE c LENGTH 1,
        msgno TYPE n LENGTH 3,
        msgv1 TYPE c LENGTH 50,
        msgv2 TYPE c LENGTH 50,
        msgv3 TYPE c LENGTH 50,
        msgv4 TYPE c LENGTH 50,
        oncom TYPE c LENGTH 1,
        vline TYPE c LENGTH 1,
        winsl TYPE c LENGTH 79,
        staco TYPE i,
        staro TYPE i,
        datar TYPE c LENGTH 1,
        host  TYPE c LENGTH 32,
        locdb TYPE c LENGTH 1,
        locop TYPE c LENGTH 1,
        datlo TYPE d,
        timlo TYPE t,
        zonlo TYPE c LENGTH 6,
      END OF ty_syst.

    TYPES:
      BEGIN OF ty_s_data_element_text,
        header TYPE string,
        short  TYPE string,
        medium TYPE string,
        long   TYPE string,
      END OF ty_s_data_element_text.

    TYPES:
      BEGIN OF ty_s_class_descr,
        classname   TYPE string,
        description TYPE string,
      END OF ty_s_class_descr.
    TYPES ty_t_classes TYPE STANDARD TABLE OF ty_s_class_descr WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_stack,
        class   TYPE string,
        include TYPE string,
        method  TYPE string,
        line    TYPE string,
      END OF ty_s_stack.
    TYPES ty_t_stack TYPE STANDARD TABLE OF ty_s_stack WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_tenant,
        id                TYPE string,
        guid              TYPE string,
        subaccount_id     TYPE string,
        global_account_id TYPE string,
        ui_url            TYPE string,
      END OF ty_s_tenant.

    CLASS-METHODS context_get_sy
      RETURNING
        VALUE(result) TYPE ty_syst.

    CLASS-METHODS check_abap_cloud
      RETURNING
        VALUE(result) TYPE abap_bool.

    " the system fields sy_get hands out, in the types SYST gives them
    TYPES:
      BEGIN OF ty_s_sy,
        datum TYPE d,
        uzeit TYPE t,
        uname TYPE c LENGTH 12,
        sysid TYPE c LENGTH 8,
        saprl TYPE c LENGTH 4,
      END OF ty_s_sy.

    " THE one place that reads a system field for its VALUE - date, time,
    " user, system id, release. Every other class asks here
    " (sy_get( )-uname), for two reasons: ABAP for Cloud Development reports
    " the old system fields on every statement that names one ("The old
    " variant of SY-DATUM should not be used ..."), so one reader is one
    " finding per field instead of one per use; and the day one of them
    " has to come from another API, it changes here and nowhere else.
    " Not meant: sy-subrc, sy-tabix and sy-index - those are the result of
    " the statement before them and have to be read where it stands
    CLASS-METHODS sy_get
      RETURNING
        VALUE(result) TYPE ty_s_sy.

    CLASS-METHODS uuid_get_c32
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS rtti_get_data_element_texts
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_data_element_text.

    CLASS-METHODS conv_decode_x_base64
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

    CLASS-METHODS conv_encode_x_base64
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS conv_get_string_by_xstring
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS conv_get_xstring_by_string
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

    "! Cut an XSTRING into the lines of a binary table, as
    "! SCMS_XSTRING_TO_BINARY does - without the function module, so it
    "! runs on ABAP Cloud too. The line length comes from the table: a line
    "! of one byte field (x255, SOLIX) or a structure whose first component
    "! is one (BAPICONTEN-LINE, x1022). The last line is padded with zero
    "! bytes; xstrlen( val ) is the real length.
    "! @parameter val    | the bytes
    "! @parameter result | the binary table, any of the two line shapes
    CLASS-METHODS conv_get_bintab_by_xstring
      IMPORTING
        val    TYPE xstring
      EXPORTING
        result TYPE STANDARD TABLE.

    " read_description defaults to off: filling it costs one repository
    " read PER implementing class (SEO_CLASS_READ / XCO), and the common
    " caller - interface implementer discovery - only ever reads the
    " classname. Optional and last in the list, so it is additive
    CLASS-METHODS rtti_get_classes_impl_intf
      IMPORTING
        val              TYPE clike
        read_description TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)    TYPE ty_t_classes.

    " abap_true for values that can be rendered into a text without a
    " conversion dump - the elementary types. Anything structured (struct,
    " table, reference) must be excluded before a generic `|{ val }|`.
    CLASS-METHODS rtti_check_printable
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    " The source-code position an exception was raised at, as
    " `<program> / <include> / line <n>`; empty when the runtime supplies
    " none. Wraps cx_root->get_source_position so the dependency on the SAP
    " standard exception API stays inside this class. This is what identifies
    " the failing method for exceptions that carry no text of their own -
    " a CX_SY_MOVE_CAST_ERROR only says which types did not match, the
    " position says where.
    CLASS-METHODS error_get_source_position
      IMPORTING
        val           TYPE REF TO cx_root
      RETURNING
        VALUE(result) TYPE string.

    " Every public, non-static, non-constant attribute of an exception that
    " has a printable value - the class-specific payload the text alone does
    " not carry (source/target type of a cast error, the offending value of a
    " conversion error, DB object of an SQL error, ...). The general cx_root
    " attributes (PREVIOUS, TEXTID, IS_RESUMABLE, KERNEL_ERRID) are skipped -
    " the caller renders them itself or they carry no information.
    CLASS-METHODS error_get_attributes
      IMPORTING
        val           TYPE REF TO cx_root
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    CLASS-METHODS rtti_get_t_fixvalues
      IMPORTING
        elemdescr     TYPE REF TO cl_abap_elemdescr
        langu         TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_fix_val.

    CLASS-METHODS rtti_get_table_desrc
      IMPORTING
        tabname       TYPE clike
        langu         TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE string ##NEEDED.

    CLASS-METHODS msg_map
      IMPORTING
        name          TYPE clike
        val           TYPE data
        msg           TYPE ty_s_msg
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    TYPES: BEGIN OF ty_usr01,
             mandt         TYPE c LENGTH 3,     " Client
             bname         TYPE c LENGTH 12,    " User Name
             stcod         TYPE c LENGTH 20,    " Start Menu (old)
             spld          TYPE c LENGTH 4,     " Output Device
             splg          TYPE c LENGTH 1,     " Print Parameter 1
             spdb          TYPE c LENGTH 1,     " Print Parameter 2
             spda          TYPE c LENGTH 1,     " Print Parameter 3
             datfm         TYPE c LENGTH 1,     " Date Format
             dcpfm         TYPE c LENGTH 1,     " Decimal Format
             hdest         TYPE c LENGTH 8,     " Host Destination
             hmand         TYPE c LENGTH 3,     " Default Host Client
             hname         TYPE c LENGTH 12,    " Default Host Username
             menon         TYPE c LENGTH 1,     " Automatic Start
             menue         TYPE c LENGTH 20,    " Menu Name
             strtt         TYPE c LENGTH 20,    " Start Menu (again)
             langu         TYPE c LENGTH 1,     " Logon Language
             cattkennz     TYPE c LENGTH 1,     " CATT Test Status
             timefm        TYPE c LENGTH 1,     " Time Format (12h/24h)
             ianatzonecode TYPE n LENGTH 4,     " IANA Timezone Code
           END OF ty_usr01.

    TYPES:
      BEGIN OF ty_s_dfies,
        tabname     TYPE c LENGTH 30,
        fieldname   TYPE c LENGTH 30,
        langu       TYPE string,
        position    TYPE n LENGTH 4,
        offset      TYPE n LENGTH 6,
        domname     TYPE c LENGTH 30,
        rollname    TYPE c LENGTH 30,
        checktable  TYPE c LENGTH 30,
        leng        TYPE n LENGTH 6,
        intlen      TYPE n LENGTH 6,
        outputlen   TYPE n LENGTH 6,
        decimals    TYPE n LENGTH 6,
        datatype    TYPE c LENGTH 4,
        inttype     TYPE c LENGTH 1,
        reftable    TYPE c LENGTH 30,
        reffield    TYPE c LENGTH 30,
        precfield   TYPE c LENGTH 30,
        authorid    TYPE c LENGTH 3,
        memoryid    TYPE c LENGTH 20,
        logflag     TYPE c LENGTH 1,
        mask        TYPE c LENGTH 20,
        masklen     TYPE n LENGTH 4,
        convexit    TYPE c LENGTH 5,
        headlen     TYPE n LENGTH 2,
        scrlen1     TYPE n LENGTH 2,
        scrlen2     TYPE n LENGTH 2,
        scrlen3     TYPE n LENGTH 2,
        fieldtext   TYPE c LENGTH 60,
        reptext     TYPE c LENGTH 55,
        scrtext_s   TYPE c LENGTH 10,
        scrtext_m   TYPE c LENGTH 20,
        scrtext_l   TYPE c LENGTH 40,
        keyflag     TYPE c LENGTH 1,
        lowercase   TYPE c LENGTH 1,
        mac         TYPE c LENGTH 1,
        genkey      TYPE c LENGTH 1,
        noforkey    TYPE c LENGTH 1,
        valexi      TYPE c LENGTH 1,
        noauthch    TYPE c LENGTH 1,
        sign        TYPE c LENGTH 1,
        dynpfld     TYPE c LENGTH 1,
        f4availabl  TYPE c LENGTH 1,
        comptype    TYPE c LENGTH 1,
        lfieldname  TYPE c LENGTH 132,
        ltrflddis   TYPE c LENGTH 1,
        bidictrlc   TYPE c LENGTH 1,
        outputstyle TYPE n LENGTH 2,
        nohistory   TYPE c LENGTH 1,
        ampmformat  TYPE c LENGTH 1,
      END OF ty_s_dfies,
      ty_t_dfies TYPE STANDARD TABLE OF ty_s_dfies WITH DEFAULT KEY.

    CLASS-METHODS rtti_get_t_dfies_by_table_name
      IMPORTING
        table_name    TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_dfies.

    CLASS-METHODS tab_get_where_by_dfies
      IMPORTING
        mv_check_tab_field TYPE string
        ms_data_row        TYPE REF TO data
        it_dfies           TYPE ty_t_dfies
      RETURNING
        VALUE(result)      TYPE string.

    TYPES trobj_name     TYPE c LENGTH 120.
    TYPES sxco_transport TYPE c LENGTH 20.
    TYPES:
      BEGIN OF ty_s_transport,
        short_description TYPE string,
        transport         TYPE sxco_transport,
        task              TYPE sxco_transport,
        selkz             TYPE abap_bool,
        locl              TYPE abap_bool,
      END OF ty_s_transport.

    TYPES ty_t_data TYPE STANDARD TABLE OF ty_s_transport WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_dfies_2,
        tabname     TYPE c LENGTH 30,  " Table Name
        fieldname   TYPE c LENGTH 30,  " Field Name
        langu       TYPE c LENGTH 1,   " Language Key
        position    TYPE n LENGTH 4,   " Position of the field in the table
        offset      TYPE n LENGTH 6,   " Offset of a field
        domname     TYPE c LENGTH 30,  " Domain name
        rollname    TYPE c LENGTH 30,  " Data element (semantic domain)
        checktable  TYPE c LENGTH 30,  " Check Table
        leng        TYPE n LENGTH 6,   " Length (Characters)
        intlen      TYPE n LENGTH 6,   " Internal Length (Bytes)
        outputlen   TYPE n LENGTH 6,   " Output Length
        decimals    TYPE n LENGTH 6,   " Number of Decimal Places
        datatype    TYPE c LENGTH 4,   " Dynpro Data Type
        inttype     TYPE c LENGTH 1,   " ABAP Data Type (C,D,N,...)
        reftable    TYPE c LENGTH 30,  " Reference Table
        reffield    TYPE c LENGTH 30,  " Reference Field
        precfield   TYPE c LENGTH 30,  " Included Table Name
        authorid    TYPE c LENGTH 3,   " Authorization Class
        memoryid    TYPE c LENGTH 20,  " Set/Get Parameter ID
        logflag     TYPE c LENGTH 1,   " Change Documents Indicator
        mask        TYPE c LENGTH 20,  " Template
        masklen     TYPE n LENGTH 4,   " Template Length
        convexit    TYPE c LENGTH 5,   " Conversion Routine
        headlen     TYPE n LENGTH 2,   " Heading Length
        scrlen1     TYPE n LENGTH 2,   " Short Field Label Length
        scrlen2     TYPE n LENGTH 2,   " Medium Field Label Length
        scrlen3     TYPE n LENGTH 2,   " Long Field Label Length
        fieldtext   TYPE c LENGTH 60,  " Short Description
        reptext     TYPE c LENGTH 55,  " Heading
        scrtext_s   TYPE c LENGTH 10,  " Short Field Label
        scrtext_m   TYPE c LENGTH 20,  " Medium Field Label
        scrtext_l   TYPE c LENGTH 40,  " Long Field Label
        keyflag     TYPE c LENGTH 1,   " Key Field Indicator
        lowercase   TYPE c LENGTH 1,   " Lowercase Allowed
        mac         TYPE c LENGTH 1,   " Search Help Attached
        genkey      TYPE c LENGTH 1,   " Flag (X or Blank)
        noforkey    TYPE c LENGTH 1,   " Flag (X or Blank)
        valexi      TYPE c LENGTH 1,   " Fixed Values Exist
        noauthch    TYPE c LENGTH 1,   " Flag (X or Blank)
        sign        TYPE c LENGTH 1,   " Sign Flag
        dynpfld     TYPE c LENGTH 1,   " Field Displayed on Dynpro
        f4availabl  TYPE c LENGTH 1,   " Input Help Available
        comptype    TYPE c LENGTH 1,   " Component Type
        lfieldname  TYPE c LENGTH 132, " Long Field Name
        ltrflddis   TYPE c LENGTH 1,   " Left-to-Right Write Direction
        bidictrlc   TYPE c LENGTH 1,   " No BIDI Character Filtering
        outputstyle TYPE n LENGTH 2,   " Output Style (Decfloat Types)
        nohistory   TYPE c LENGTH 1,   " Input History Deactivated
        ampmformat  TYPE c LENGTH 1,   " AM/PM Time Format Indicator
      END OF ty_s_dfies_2.
    TYPES ty_t_dfies_2 TYPE STANDARD TABLE OF ty_s_dfies_2 WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_shlp_intdescr,
        issimple         TYPE c LENGTH 1,   " Elementary Search Help Flag
        hotkey           TYPE c LENGTH 1,   " Hot Key
        selmtype         TYPE c LENGTH 1,   " Category of Selection Method
        selmethod        TYPE c LENGTH 30,  " Selection Method Name
        texttab          TYPE c LENGTH 30,  " Text Table Name
        selmexit         TYPE c LENGTH 30,  " Search Help Exit
        dialogtype       TYPE c LENGTH 1,   " Dialog Type
        ddlanguage       TYPE c LENGTH 1,   " Language Key
        ddtext           TYPE c LENGTH 60,  " Short Text
        dialoginfo       TYPE c LENGTH 1,   " Flag: SELFIELDS/LISTFIELDS read
        f4state          TYPE c LENGTH 1,   " Internal Usage Only
        tabname          TYPE c LENGTH 30,  " Table Name
        fieldname        TYPE c LENGTH 30,  " Field Name
        title            TYPE c LENGTH 60,  " Title Text
        history          TYPE c LENGTH 1,   " Deprecated Usage
        handle           TYPE int4,         " Reference Handle (int4)
        autosuggest      TYPE c LENGTH 1,   " Autosuggest Flag
        fuzzy_search     TYPE c LENGTH 1,   " Fuzzy Search Flag
        fuzzy_similarity TYPE p DECIMALS 1 LENGTH 2, " Accuracy for Fuzzy Search (DEC 2,1)
      END OF ty_shlp_intdescr.

    TYPES:
      BEGIN OF ty_ddshiface,
        shlpfield  TYPE c LENGTH 30,  " Field Name for Pass by Value to F4 Help
        valtabname TYPE c LENGTH 30,  " Structure Name for Input Help Assignment
        valfield   TYPE c LENGTH 132, " Field for Input Help Assignment
        value      TYPE c LENGTH 132, " Field Content from Dynpro
        internal   TYPE c LENGTH 1,   " Flag: Internal Representation
        dispfield  TYPE c LENGTH 1,   " Display-Only Field Flag
        f4field    TYPE c LENGTH 1,   " F4 Pressed Flag
        topshlpnam TYPE c LENGTH 30,  " Higher-Level Search Help Name
        topshlpfld TYPE c LENGTH 30,  " Field of Higher-Level Search Help
      END OF ty_ddshiface.

    TYPES:
      BEGIN OF ty_ddshfprop,
        fieldname  TYPE c LENGTH 30, " Name of Search Help Parameter
        shlpinput  TYPE c LENGTH 1,  " IMPORT Parameter Flag
        shlpoutput TYPE c LENGTH 1,  " EXPORT Parameter Flag
        shlpselpos TYPE n LENGTH 2,  " Position in Dialog Box
        shlplispos TYPE n LENGTH 2,  " Position in Hit List
        shlpseldis TYPE c LENGTH 1,  " Display Field in Dialog Box
        defaultval TYPE c LENGTH 21, " Default Value
      END OF ty_ddshfprop.

    TYPES:
      BEGIN OF ty_ddshselopt,
        shlpname  TYPE c LENGTH 30, " Name of Search Help
        shlpfield TYPE c LENGTH 30, " Name of Search Help Parameter
        sign      TYPE c LENGTH 1,  " Include/Exclude Flag (I/E)
        option    TYPE c LENGTH 2,  " Selection Option (EQ/BT/CP/..)
        low       TYPE c LENGTH 45, " Low Value for Selection
        high      TYPE c LENGTH 45, " High Value for Selection
      END OF ty_ddshselopt.

    TYPES:
      BEGIN OF ty_ddshtextsearch_field,
        fieldname TYPE c LENGTH 30, " Name of a searchable field (freely chosen, not specified by SAP)
      END OF ty_ddshtextsearch_field.

    TYPES tt_ddshtextsearch_fields TYPE STANDARD TABLE OF ty_ddshtextsearch_field WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_ddshtextsearch,
        request TYPE c LENGTH 60,              " Text Search Request
        fields  TYPE tt_ddshtextsearch_fields, " Fields eligible for text search
      END OF ty_ddshtextsearch.

    TYPES:
      BEGIN OF ty_shlp_descr,
        shlpname   TYPE c LENGTH 30,       " Name of a Search Help
        shlptype   TYPE c LENGTH 2,        " Type of an input help (fixed values)
        intdescr   TYPE ty_shlp_intdescr,  " Placeholder for Internal Info of Search Help
        interface  TYPE STANDARD TABLE OF ty_ddshiface WITH EMPTY KEY,                      " Placeholder for Interface of Search Help
        fielddescr TYPE STANDARD TABLE OF ty_s_dfies_2 WITH EMPTY KEY,
        fieldprop  TYPE STANDARD TABLE OF ty_ddshfprop WITH EMPTY KEY,
        selopt     TYPE STANDARD TABLE OF ty_ddshselopt WITH EMPTY KEY,
        textsearch TYPE ty_ddshtextsearch,
      END OF ty_shlp_descr.

    "! Resolves the default of a search help parameter (DDSHFPROP-DEFAULTVAL) as the SAP F4 does.
    "! 'literal' as it is, SY-field from the system field, anything else is a
    "! parameter ID: the user's value of it (USR05) - empty if there is none
    CLASS-METHODS bus_search_help_default
      IMPORTING
        iv_default    TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS bus_tr_read
      RETURNING
        VALUE(mt_data) TYPE ty_t_data.

    CLASS-METHODS bus_tr_add
      IMPORTING
        ir_data      TYPE REF TO data
        iv_tabname   TYPE string
        is_transport TYPE ty_s_transport
        iv_commit    TYPE abap_bool DEFAULT abap_true.

    "! iv_max_rows - at most this many rows (F4IF_SELECT_VALUES-MAXROWS);
    "! 0 reads all of them, as before the parameter existed
    CLASS-METHODS bus_search_help_read
      IMPORTING
        iv_max_rows    TYPE i DEFAULT 0
      CHANGING
        ms_shlp        TYPE ty_shlp_descr
        mv_fname       TYPE string
        mv_table       TYPE string
        mr_data        TYPE REF TO data
        mt_result_desc TYPE ty_t_dfies_2
        mv_shlpfield   TYPE string
        mt_data        TYPE REF TO data
        ms_data_row    TYPE REF TO data.

    " ========== Business Application Log (BAL) ==========

    TYPES:
      BEGIN OF ty_s_bal_header,
        log_handle  TYPE string,
        object      TYPE string,
        subobject   TYPE string,
        external_id TYPE string,
        log_date    TYPE d,
        log_time    TYPE t,
        user        TYPE string,
        "! the number of messages (BALHDR-MSG_CNT_AL); 0 on ABAP Cloud,
        "! where the search reads the headers only
        msg_count   TYPE i,
      END OF ty_s_bal_header.
    TYPES ty_t_bal_header TYPE STANDARD TABLE OF ty_s_bal_header WITH EMPTY KEY.

    CLASS-METHODS bal_search
      IMPORTING
        object        TYPE clike OPTIONAL
        subobject     TYPE clike OPTIONAL
        id            TYPE clike OPTIONAL
        date_from     TYPE d OPTIONAL
        date_to       TYPE d OPTIONAL
        !user         TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_bal_header.

    CLASS-METHODS bal_read_latest
      IMPORTING
        object        TYPE clike
        subobject     TYPE clike
        id            TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    CLASS-METHODS bal_read_by_type
      IMPORTING
        object        TYPE clike
        subobject     TYPE clike
        id            TYPE clike
        msg_type      TYPE clike DEFAULT `E`
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS bal_count
      IMPORTING
        object        TYPE clike
        subobject     TYPE clike
        id            TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    CLASS-METHODS bal_read
      IMPORTING
        object        TYPE clike
        subobject     TYPE clike
        id            TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    "! The messages of one log, by the handle bal_search returned
    "! (log_handle) - bal_read reads every log of an object, subobject and
    "! external number. An unknown handle raises.
    CLASS-METHODS bal_read_by_handle
      IMPORTING
        log_handle    TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    " ========== Transport Requests ==========

    TYPES:
      BEGIN OF ty_s_tr_object,
        pgmid    TYPE string,
        object   TYPE string,
        obj_name TYPE string,
      END OF ty_s_tr_object.
    TYPES ty_t_tr_object TYPE STANDARD TABLE OF ty_s_tr_object WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_tr_request,
        trkorr      TYPE string,
        description TYPE string,
        owner       TYPE string,
        status      TYPE string,
        type        TYPE string,
      END OF ty_s_tr_request.
    TYPES ty_t_tr_request TYPE STANDARD TABLE OF ty_s_tr_request WITH EMPTY KEY.

    CLASS-METHODS tr_get_user_requests
      IMPORTING
        !user         TYPE clike DEFAULT sy-uname
        request_type  TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_tr_request.

    CLASS-METHODS tr_get_description
      IMPORTING
        trkorr        TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS tr_is_released
      IMPORTING
        trkorr        TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS tr_create
      IMPORTING
        text          TYPE clike
        target        TYPE clike
        type          TYPE clike DEFAULT `T`
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS tr_release
      IMPORTING
        trkorr       TYPE clike
        ignore_locks TYPE abap_bool DEFAULT abap_true.

    CLASS-METHODS tr_copy_objects
      IMPORTING
        source      TYPE clike
        destination TYPE clike.

    "! Imports a request into a target system with TMS and returns the
    "! return code of tp (0 ok, 4 warnings, 152 not in the import queue yet).
    "! target_system: `SYSTEM` or `SYSTEM.CLIENT` (tr_get_target_systems).
    "! destination: an RFC destination into the target system - the import
    "! modules then run there, as a transport of copies needs it where the
    "! domain controller cannot import into the target itself. max_wait_seconds:
    "! a request that is not in the import queue yet (152) is tried again,
    "! once a second, until it is or the time is up. Not on ABAP Cloud.
    CLASS-METHODS tr_import
      IMPORTING
        trkorr           TYPE clike
        target_system    TYPE clike
        client           TYPE clike OPTIONAL
        ignore_version   TYPE abap_bool DEFAULT abap_true
        destination      TYPE clike OPTIONAL
        max_wait_seconds TYPE i DEFAULT 0
      RETURNING
        VALUE(result)    TYPE i.

    CLASS-METHODS tr_check_status
      IMPORTING
        trkorr   TYPE clike
        system   TYPE clike
      EXPORTING
        imported TYPE abap_bool
        rc       TYPE i.

    "! The systems a transport target stands for, each as `SYSTEM.CLIENT`
    "! (`SYSTEM` where the target has no client) - the form tr_import takes.
    "! A target that is no transport group is the one system itself; a
    "! transport group (a name starting with `/`) is read from TCETARG in its
    "! newest version. Not on ABAP Cloud.
    CLASS-METHODS tr_get_target_systems
      IMPORTING
        target        TYPE clike
      RETURNING
        VALUE(result) TYPE string_table.

    TYPES:
      BEGIN OF ty_s_tr_header,
        trkorr      TYPE string,
        description TYPE string,
        owner       TYPE string,
        "! D modifiable, L locked, R / N released
        status      TYPE string,
        "! K workbench, W customizing, T transport of copies, ... (E070-TRFUNCTION)
        type        TYPE string,
        target      TYPE string,
        "! the request of a task, empty for a request
        parent      TYPE string,
        date        TYPE d,
        time        TYPE t,
      END OF ty_s_tr_header.
    TYPES ty_t_tr_header TYPE STANDARD TABLE OF ty_s_tr_header WITH EMPTY KEY.

    "! Requests (and tasks) from E070 with their text from E07T - the logon
    "! language, another one where it has none -, newest first. The ranges
    "! select by number, owner and text as select-options do (`*` patterns
    "! with CP). Modifiable ones only unless with_released, requests only
    "! unless with_tasks, transports of copies (type T) only with
    "! with_copies. max_rows 0 reads all. Not on ABAP Cloud.
    CLASS-METHODS tr_get_requests
      IMPORTING
        t_trkorr      TYPE ty_t_range OPTIONAL
        t_owner       TYPE ty_t_range OPTIONAL
        t_text        TYPE ty_t_range OPTIONAL
        with_released TYPE abap_bool DEFAULT abap_false
        with_tasks    TYPE abap_bool DEFAULT abap_false
        with_copies   TYPE abap_bool DEFAULT abap_false
        max_rows      TYPE i DEFAULT 500
      RETURNING
        VALUE(result) TYPE ty_t_tr_header.

    " ========== Enqueue/Dequeue Locks ==========

    TYPES:
      BEGIN OF ty_s_lock_param,
        name  TYPE c LENGTH 30,
        value TYPE string,
      END OF ty_s_lock_param.
    TYPES ty_t_lock_param TYPE STANDARD TABLE OF ty_s_lock_param WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_lock,
        lock_object TYPE string,
        argument    TYPE string,
        user        TYPE string,
        mode        TYPE string,
        client      TYPE string,
        date        TYPE d,
        time        TYPE t,
        owner       TYPE string,
        owner_vb    TYPE string,
      END OF ty_s_lock.
    TYPES ty_t_lock TYPE STANDARD TABLE OF ty_s_lock WITH DEFAULT KEY.

    " calls a lock module by name: result = it succeeded. subrc: 0, 1 for
    " FOREIGN_LOCK of an ENQUEUE_ module, 4 for any other exception it
    " raised, 99 when the call itself failed (no such module, a parameter
    " it does not have). Each value is typed like the module's parameter
    " (a STRING for a VBAK-VBELN parameter is a CALL_FUNCTION_CONFLICT_TYPE).
    " ABAP Cloud: the lock object behind the name through
    " CL_ABAP_LOCK_OBJECT_FACTORY, ENQUEUE or DEQUEUE with the values as
    " parameters - CX_ABAP_FOREIGN_LOCK is subrc 1
    " owner: the user holding the lock where subrc is 1 - the first message
    " variable of the kernel, on ABAP Cloud the USER_NAME of the exception;
    " empty for every other outcome
    "! Calls an ENQUEUE_ / DEQUEUE_ module by name with its parameters; subrc, message and the lock owner come back
    CLASS-METHODS lock_call_function
      IMPORTING
        val     TYPE clike
        t_param TYPE ty_t_lock_param OPTIONAL
      EXPORTING
        subrc   TYPE i
        result  TYPE abap_bool
        message TYPE string
        owner   TYPE string.

    "! abap_true when val names the ENQUEUE_ or DEQUEUE_ module of an active
    "! lock object (DD25L, aggregate type E) - namespaced names included
    "! (`/ABC/ENQUEUE_EZOBJ`). A caller that takes the name from a request
    "! checks it here before it calls the module. ABAP Cloud: the lock
    "! object API knows the object.
    CLASS-METHODS lock_check_function
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    TYPES:
      BEGIN OF ty_s_lock_object,
        "! the lock object (DD25L-VIEWNAME), ENQUEUE_&lt;name&gt; its module
        name    TYPE string,
        tabname TYPE string,
      END OF ty_s_lock_object.
    TYPES ty_t_lock_object TYPE STANDARD TABLE OF ty_s_lock_object WITH EMPTY KEY.

    "! The active lock objects with their tables (DD25L, DD26S), one row per
    "! table, sorted by name. t_name selects the lock objects as a
    "! select-option. max_rows 0 reads all. Not on ABAP Cloud.
    CLASS-METHODS lock_get_objects
      IMPORTING
        t_name        TYPE ty_t_range OPTIONAL
        max_rows      TYPE i DEFAULT 500
      RETURNING
        VALUE(result) TYPE ty_t_lock_object.

    CLASS-METHODS lock_set
      IMPORTING
        val           TYPE clike
        t_param       TYPE ty_t_lock_param OPTIONAL
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS lock_get_dequeue_by_enqueue
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS lock_read
      IMPORTING
        lock_object   TYPE clike OPTIONAL
        !user         TYPE clike OPTIONAL
        client        TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_lock.

    CLASS-METHODS lock_delete
      IMPORTING
        val           TYPE clike
        t_param       TYPE ty_t_lock_param OPTIONAL
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS lock_delete_entries
      IMPORTING
        t_lock        TYPE ty_t_lock
      RETURNING
        VALUE(result) TYPE abap_bool.

    " ========== System Services ==========

    TYPES:
      BEGIN OF ty_s_changdoc,
        changenr  TYPE string,
        username  TYPE string,
        udate     TYPE d,
        utime     TYPE t,
        tcode     TYPE string,
        fieldname TYPE string,
        old_value TYPE string,
        new_value TYPE string,
        tabname   TYPE string,
        chngind   TYPE string,
      END OF ty_s_changdoc.
    TYPES ty_t_changdoc TYPE STANDARD TABLE OF ty_s_changdoc WITH EMPTY KEY.

    "! AUTHORITY-CHECK of one field and the activity. activity initial
    "! checks the field alone - for an object without ACTVT (S_ADMI_FCD,
    "! S_TCODE), where naming ACTVT would always fail.
    CLASS-METHODS auth_check
      IMPORTING
        object        TYPE clike
        field         TYPE clike
        !value        TYPE clike
        activity      TYPE clike DEFAULT '03'
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! May the user display the contents of a table - the check SE16 makes:
    "! S_TABU_DIS for the authorization group of the table (TDDAT, `&NC&`
    "! when it has none), and where that fails S_TABU_NAM for the table by
    "! name, both with activity 03. A name that is not a plain table name
    "! (anything but A-Z, 0-9, _ and /, i.e. a join, an alias or a subquery
    "! put into FROM) is refused before any check. On ABAP Cloud the answer
    "! is abap_true for every plain name: there are no table authorization
    "! objects there, access is decided by the release state of the object.
    CLASS-METHODS auth_check_table_display
      IMPORTING
        tabname       TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! May the user start a transaction - S_TCODE for the code, the check
    "! the SAP GUI makes when a code is typed into the command field. The
    "! additional object a transaction may carry (SE93, TSTCA) is not
    "! checked; that check belongs to the transaction itself. Standard ABAP
    "! only - there are no transaction codes on ABAP Cloud.
    CLASS-METHODS auth_check_tcode
      IMPORTING
        tcode         TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! The text of a message with its variables. langu: the language of
    "! the text on-premise (read from T100); on ABAP Cloud the text is the
    "! one of the logon language whatever langu says. A message that has
    "! no text comes back as `ID NO: v1 v2 v3 v4`.
    CLASS-METHODS text_get
      IMPORTING
        msgid         TYPE clike
        msgno         TYPE clike
        v1            TYPE clike OPTIONAL
        v2            TYPE clike OPTIONAL
        v3            TYPE clike OPTIONAL
        v4            TYPE clike OPTIONAL
        langu         TYPE clike DEFAULT sy-langu
      RETURNING
        VALUE(result) TYPE string.

    TYPES:
      BEGIN OF ty_s_mail_attachment,
        " the file name the recipient sees, with its extension
        name      TYPE string,
        " initial: from the extension of the name (file_get_mimetype)
        mime_type TYPE string,
        content   TYPE xstring,
      END OF ty_s_mail_attachment,
      ty_t_mail_attachment TYPE STANDARD TABLE OF ty_s_mail_attachment WITH EMPTY KEY.

    "! Sends a mail. to: the recipient - several separated by `;` or `,`.
    "! cc, bcc: copy and blind copy recipients, the same way. attachments:
    "! files sent along. result: the mail system accepted it; a mail that
    "! cannot be built or handed over raises z2ui5_cx_utk_util_error.
    "! sender: the sender address - initial is the current user on-premise
    "! and the configured default sender on ABAP Cloud. with_commit: COMMIT
    "! WORK after sending on-premise (the default, as before the parameter
    "! existed) - that commits the caller's open work too; abap_false
    "! leaves it to the caller, and the mail leaves with the caller's
    "! commit.
    CLASS-METHODS mail_send
      IMPORTING
        !to           TYPE string
        subject       TYPE string
        body          TYPE string
        html          TYPE abap_bool DEFAULT abap_false
        sender        TYPE string OPTIONAL
        with_commit   TYPE abap_bool DEFAULT abap_true
        cc            TYPE string OPTIONAL
        bcc           TYPE string OPTIONAL
        attachments   TYPE ty_t_mail_attachment OPTIONAL
      RETURNING
        VALUE(result) TYPE abap_bool.

    TYPES:
      BEGIN OF ty_s_job,
        jobname  TYPE string,
        jobcount TYPE string,
      END OF ty_s_job.

    TYPES:
      BEGIN OF ty_s_job_param,
        "! the name of the parameter or select-option of the job template
        name    TYPE string,
        "! its values as select-option rows; a row without sign and option
        "! is I EQ, a value has 255 characters at most
        t_range TYPE ty_t_range,
      END OF ty_s_job_param.
    TYPES ty_t_job_param TYPE STANDARD TABLE OF ty_s_job_param WITH EMPTY KEY.

    "! Starts a background job and returns its name and count, the key
    "! job_get_status, job_cancel and job_get_log take.
    "! <br/>Standard ABAP: the report with its variant (JOB_OPEN, JOB_SUBMIT,
    "! JOB_CLOSE). job_name: initial is JOB_&lt;date&gt;&lt;time&gt;. A job
    "! that cannot be submitted or closed is deleted again and raises
    "! z2ui5_cx_utk_util_error. template, job_text and t_param are
    "! ignored there - a report takes its values from the variant.
    "! <br/>ABAP Cloud: an application job of the job template `template`
    "! (CL_APJ_RT_API=&gt;SCHEDULE_JOB). report, variant and job_name are
    "! ignored there - the framework gives the job its name, which comes
    "! back in the result. Without a template the call raises, as a report
    "! cannot be submitted on ABAP Cloud. job_text: the description the
    "! Application Jobs app shows, initial is the template name. t_param:
    "! the values of the template's parameters. The API has to be called
    "! where a COMMIT WORK may follow - in a RAP business object that is the
    "! late save phase.
    "! <br/>start_date / start_time: the job starts then instead of at once
    "! (start_immediate is then ignored), read in the time zone of
    "! time_get_zone_local; without either and without start_immediate a
    "! Standard ABAP job is only scheduled, on ABAP Cloud the call raises.
    "! <br/>A period repeats the job from its start. Standard ABAP: minutes,
    "! hours, days, weeks, months - more than one adds up. ABAP Cloud: days
    "! or weeks only (periodic_granularity D or W; a weekly job runs on the
    "! weekday of its start) - minutes, hours, months and more than one unit
    "! raise.
    "! @parameter template | ABAP Cloud: the job template to schedule
    "! @parameter job_text | ABAP Cloud: the description of the job
    "! @parameter t_param  | ABAP Cloud: the parameter values of the template
    CLASS-METHODS job_submit
      IMPORTING
        report          TYPE clike
        variant         TYPE clike OPTIONAL
        start_immediate TYPE abap_bool DEFAULT abap_true
        job_name        TYPE clike OPTIONAL
        start_date      TYPE d OPTIONAL
        start_time      TYPE t OPTIONAL
        period_minutes  TYPE i DEFAULT 0
        period_hours    TYPE i DEFAULT 0
        period_days     TYPE i DEFAULT 0
        period_weeks    TYPE i DEFAULT 0
        period_months   TYPE i DEFAULT 0
        template        TYPE clike OPTIONAL
        job_text        TYPE clike OPTIONAL
        t_param         TYPE ty_t_job_param OPTIONAL
      RETURNING
        VALUE(result)   TYPE ty_s_job.

    "! The next number of a number range object. subobject: the number
    "! range INTERVAL (NR_RANGE_NR) - the name is kept for the callers that
    "! pass it. nr_subobject and toyear: the subobject and the year of an
    "! object that depends on them (a company code, a fiscal year), passed
    "! on as SUBOBJECT and TOYEAR.
    "! Every call takes one number from the interval. Raises when the
    "! number range refuses the call, e.g. for an object or interval it
    "! does not know. The return code of the interval (warning level,
    "! last number) is not returned - numrange_get has it.
    "! @parameter object       | the number range object (SNRO), at most 10 characters - longer is cut
    "! @parameter subobject    | the number of the interval, two characters, default 01 - not the subobject of the object
    "! @parameter nr_subobject | the subobject of the object, at most 6 characters; initial: the object has none
    "! @parameter toyear       | the to-year of the interval, four digits; initial: the object does not depend on a year
    "! @parameter ignore_buffer | abap_true takes the number from the database, past the buffer of the interval - as numrange_get
    "! @parameter result        | the number as the interval gives it, as text without surrounding blanks
    CLASS-METHODS numrange_get_next
      IMPORTING
        object        TYPE clike
        subobject     TYPE clike DEFAULT `01`
        nr_subobject  TYPE clike OPTIONAL
        toyear        TYPE clike OPTIONAL
        ignore_buffer TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string.

    TYPES:
      BEGIN OF ty_s_numrange,
        number            TYPE string,
        returned_quantity TYPE i,
        returncode        TYPE string,
      END OF ty_s_numrange.

    "! Numbers of a number range interval - quantity of them at once.
    "! number: the last number given, returned_quantity: how many the
    "! interval gave (fewer at its end, the numbers before number),
    "! returncode as the interval reports it: initial fine, 1 the warning
    "! level is reached, 2 the last number was given, 3 fewer than
    "! quantity were left. object, subobject, nr_subobject and toyear as
    "! in numrange_get_next.
    "! Every call takes the numbers from the interval. Raises for a
    "! quantity below 1 and when the number range refuses the call, e.g.
    "! for an object or interval it does not know.
    "! @parameter object       | the number range object (SNRO), at most 10 characters - longer is cut
    "! @parameter subobject    | the number of the interval, two characters, default 01 - not the subobject of the object
    "! @parameter nr_subobject | the subobject of the object, at most 6 characters; initial: the object has none
    "! @parameter toyear       | the to-year of the interval, four digits; initial: the object does not depend on a year
    "! @parameter quantity      | how many numbers to take, at least 1 - 0 or a negative number raises
    "! @parameter ignore_buffer | abap_true takes the numbers from the database, past the buffer of the interval - no gaps, but a lock per call; not yet verified on a system
    "! @parameter result        | number, returned_quantity and returncode as described above, the texts without surrounding blanks
    CLASS-METHODS numrange_get
      IMPORTING
        object        TYPE clike
        subobject     TYPE clike DEFAULT `01`
        nr_subobject  TYPE clike OPTIONAL
        toyear        TYPE clike OPTIONAL
        quantity      TYPE i DEFAULT 1
        ignore_buffer TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE ty_s_numrange.

    TYPES:
      BEGIN OF ty_s_numrange_interval,
        object      TYPE string,
        subobject   TYPE string,
        "! the interval (NR_RANGE_NR)
        interval    TYPE string,
        toyear      TYPE string,
        from_number TYPE string,
        to_number   TYPE string,
        "! the last number given
        current     TYPE string,
        "! numbers are given by the caller, not by the interval
        external    TYPE abap_bool,
      END OF ty_s_numrange_interval.
    TYPES ty_t_numrange_interval TYPE STANDARD TABLE OF ty_s_numrange_interval WITH EMPTY KEY.

    "! The intervals of number range objects with their current numbers
    "! (NRIV) - what SNRO / SNUM show. t_object selects the objects as a
    "! select-option. max_rows 0 reads all. Not on ABAP Cloud.
    CLASS-METHODS numrange_get_intervals
      IMPORTING
        t_object      TYPE ty_t_range OPTIONAL
        max_rows      TYPE i DEFAULT 500
      RETURNING
        VALUE(result) TYPE ty_t_numrange_interval.

    CLASS-METHODS changdoc_read
      IMPORTING
        objectclass   TYPE clike
        objectid      TYPE clike
        date_from     TYPE d DEFAULT '19000101'
        date_to       TYPE d DEFAULT '99991231'
      RETURNING
        VALUE(result) TYPE ty_t_changdoc.

    " ========== Source Code / Dev Tools ==========

    " ========== Calendar / Workdays ==========

    " ========== XLSX / ZIP ==========

    TYPES:
      BEGIN OF ty_s_zip_file,
        name    TYPE string,
        content TYPE xstring,
      END OF ty_s_zip_file.
    TYPES ty_t_zip_file TYPE STANDARD TABLE OF ty_s_zip_file WITH EMPTY KEY.

    CLASS-METHODS zip_pack
      IMPORTING
        !files        TYPE ty_t_zip_file
      RETURNING
        VALUE(result) TYPE xstring.

    CLASS-METHODS zip_unpack
      IMPORTING
        !val          TYPE xstring
      RETURNING
        VALUE(result) TYPE ty_t_zip_file.

    "! A ZIP archive opened, its files unpacked one at a time with
    "! zip_get( ) - for an archive of which a few files are read. Raises,
    "! like zip_unpack( ), for data that is no ZIP archive.
    CLASS-METHODS zip_load
      IMPORTING
        !val          TYPE xstring
      RETURNING
        VALUE(result) TYPE REF TO object.

    "! the names of the files of an archive opened with zip_load( )
    CLASS-METHODS zip_names
      IMPORTING
        !zip          TYPE REF TO object
      RETURNING
        VALUE(result) TYPE string_table.

    "! one file of an archive opened with zip_load( ), unpacked - raises
    "! for a name the archive does not have, or a file that cannot be unpacked
    CLASS-METHODS zip_get
      IMPORTING
        !zip          TYPE REF TO object
        !name         TYPE clike
      RETURNING
        VALUE(result) TYPE xstring.

    " ========== XML pull reader ==========

    TYPES:
      BEGIN OF ty_s_xml_attribute,
        name  TYPE string,
        value TYPE string,
      END OF ty_s_xml_attribute.
    TYPES ty_t_xml_attribute TYPE STANDARD TABLE OF ty_s_xml_attribute WITH EMPTY KEY.

    CONSTANTS:
      "! the kinds of node xml_reader_next( ) hands out - `end` (initial) when
      "! the document is read to its end
      BEGIN OF cs_xml_node,
        open  TYPE string VALUE `O` ##NO_TEXT,
        close TYPE string VALUE `C` ##NO_TEXT,
        value TYPE string VALUE `V` ##NO_TEXT,
        end   TYPE string VALUE `` ##NO_TEXT,
      END OF cs_xml_node.

    "! A reader over an XML document, node by node and without building a
    "! tree - what a large document (the sheet of a workbook) needs. The
    "! handle goes to xml_reader_next( ); it is the sXML reader, which is
    "! there on every release down to 7.02 and released on ABAP Cloud, and
    "! this class is the only one that names it. A text of blanks only
    "! arrives where it is all an element holds; the indentation between
    "! two elements is not reported
    CLASS-METHODS xml_reader_create
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE REF TO object.

    "! The next node of the document: an element opening (name, and its
    "! attributes when t_attribute is asked for), its text (value) or its
    "! end (name). Names come without their namespace prefix. kind is
    "! initial (cs_xml_node-end) behind the last node
    CLASS-METHODS xml_reader_next
      IMPORTING
        reader      TYPE REF TO object
      EXPORTING
        kind        TYPE string
        name        TYPE string
        value       TYPE string
        t_attribute TYPE ty_t_xml_attribute.

    TYPES ty_t_codepoint TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    "! The Unicode code points of a text, one row per character. A
    "! character outside the Basic Multilingual Plane, which a string
    "! holds as two UTF-16 code units, is one row
    CLASS-METHODS c_get_codepoints
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_codepoint.

    TYPES:
      BEGIN OF ty_s_http_response,
        code   TYPE i,
        reason TYPE string,
        body   TYPE string,
      END OF ty_s_http_response.

    TYPES:
      BEGIN OF ty_s_user_info,
        uname          TYPE string,
        name_formatted TYPE string,
        email          TYPE string,
        langu          TYPE string,
        timezone       TYPE string,
        date_format    TYPE string,
        decimal_format TYPE string,
        alias          TYPE string,
      END OF ty_s_user_info.

    "! Escape a text for an XML attribute value: `&`, `<`, `>`, `"` as
    "! entities, LF, CR and TAB as character references (attribute-value
    "! normalization would turn them into blanks), and the control
    "! characters XML 1.0 forbids outright dropped. Degrades when the
    "! codepage API is missing - see the method.
    CLASS-METHODS c_escape_xml
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS file_get_mimetype
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    TYPES:
      BEGIN OF ty_s_now,
        date       TYPE d,
        time       TYPE t,
        time_zone  TYPE string,
        timestampl TYPE timestampl,
      END OF ty_s_now.

    "! tz: an SAP time zone key (TTZZ, at most six characters: `UTC`,
    "! `CET`, `EST`) - not an IANA name like Europe/Berlin. A zone that is
    "! no key, or a conversion that fails, raises z2ui5_cx_utk_util_error;
    "! it returned an empty or wrong date and time.
    CLASS-METHODS time_stampl_to_tz
      IMPORTING
        val  TYPE timestampl
        tz   TYPE clike DEFAULT `UTC`
      EXPORTING
        date TYPE d
        time TYPE t.

    "! Reset the table buffer of a database table on the application server,
    "! so a buffered customizing table shows a change at once and not only
    "! after the buffer synchronisation. Nothing happens on ABAP Cloud, which
    "! has no SBUF_GENERIC_RESET, nor for an unbuffered table.
    "! @parameter val | the database table
    CLASS-METHODS db_reset_table_buffer
      IMPORTING
        val TYPE clike.

    "! check_auth = abap_true: raises z2ui5_cx_utk_util_error unless the user
    "! may display the table (auth_check_table_display) - for a caller that
    "! reads a table the user names, as a table browser does. Off by default,
    "! so an application reading its own tables keeps working for users who
    "! have no table display authorization.
    CLASS-METHODS db_select_by_name
      IMPORTING
        tabname       TYPE clike
        where         TYPE clike OPTIONAL
        max_rows      TYPE i DEFAULT 0
        check_auth    TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! check_auth: as for db_select_by_name
    CLASS-METHODS db_count_by_name
      IMPORTING
        tabname       TYPE clike
        where         TYPE clike OPTIONAL
        check_auth    TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE i.

    "! The status of a background job, empty for a job that does not exist
    "! (or, on ABAP Cloud, cannot be read). Standard ABAP: TBTCO-STATUS - P
    "! scheduled, S released, Y ready, R active, F finished, A cancelled,
    "! Z put active. ABAP Cloud: the status letter of
    "! CL_APJ_RT_API=&gt;GET_JOB_STATUS, handed on as it is - the
    "! application job framework uses the letters of the background
    "! processing it runs on: F finished, A failed, R in process are the
    "! ones to rely on, S and Y stand for a job that waits; it may answer
    "! with letters TBTCO does not have (a job cancelled by a user, one that
    "! was skipped), which a caller treats as "not finished successfully".
    "! job_status_is_final tells whether a job still runs or waits.
    CLASS-METHODS job_get_status
      IMPORTING
        jobname       TYPE clike
        jobcount      TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! abap_true for a status of job_get_status after which nothing happens
    "! any more: F finished, A cancelled / failed - and every letter that is
    "! none of those of a job that waits or runs (P, S, Y, Z, R). An empty
    "! status (no such job) is not final.
    CLASS-METHODS job_status_is_final
      IMPORTING
        status        TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! Cancels a job: one that runs is aborted, one that has not started is
    "! deleted. Standard ABAP: BP_JOB_ABORT for status R, BP_JOB_DELETE for
    "! P, S and Y; a job that is finished or cancelled already, or does not
    "! exist, raises z2ui5_cx_utk_util_error - its log is not deleted.
    "! ABAP Cloud: CL_APJ_RT_API=&gt;CANCEL_JOB, which does the same and for
    "! a periodic job deletes the whole chain of repetitions. Raises
    "! z2ui5_cx_utk_util_error where the system refuses.
    CLASS-METHODS job_cancel
      IMPORTING
        jobname  TYPE clike
        jobcount TYPE clike.

    TYPES:
      BEGIN OF ty_s_job_runtime,
        jobname  TYPE string,
        jobcount TYPE string,
        "! ABAP Cloud only: the job catalog entry
        catalog  TYPE string,
        "! ABAP Cloud only: the job template
        template TYPE string,
      END OF ty_s_job_runtime.

    "! The background job the code runs in - empty when it does not run in
    "! a job. Standard ABAP: SY-BATCH and GET_JOB_RUNTIME_INFO (name and
    "! count). ABAP Cloud: CL_APJ_RT_API=&gt;GET_JOB_RUNTIME_INFO (name,
    "! count, job catalog entry and job template).
    CLASS-METHODS job_get_runtime_info
      RETURNING
        VALUE(result) TYPE ty_s_job_runtime.

    TYPES:
      BEGIN OF ty_s_job_info,
        jobname    TYPE string,
        jobcount   TYPE string,
        "! P scheduled, S released, Y ready, R active, F finished, A cancelled, Z put active
        status     TYPE string,
        "! the user who scheduled the job
        user       TYPE string,
        start_date TYPE d,
        start_time TYPE t,
        end_date   TYPE d,
        end_time   TYPE t,
      END OF ty_s_job_info.
    TYPES ty_t_job_info TYPE STANDARD TABLE OF ty_s_job_info WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_job_step,
        jobname   TYPE c LENGTH 32,
        jobcount  TYPE c LENGTH 8,
        stepcount TYPE i,
        progname  TYPE c LENGTH 40,
        variant   TYPE c LENGTH 14,
      END OF ty_s_job_step.
    TYPES ty_t_job_step TYPE SORTED TABLE OF ty_s_job_step WITH UNIQUE KEY jobname jobcount stepcount.

    "! Report steps of the given background jobs (TBTCP). Standard ABAP only.
    "! The caller checks permission to inspect the jobs and their variants.
    "! @parameter jobs   | jobs returned by job_search, matched by name and count
    "! @parameter result | steps ordered by job and step number, empty for an empty request
    CLASS-METHODS job_steps
      IMPORTING
        jobs          TYPE ty_t_job_info
      RETURNING
        VALUE(result) TYPE ty_t_job_step.
    CLASS-METHODS variant_read
      IMPORTING
        report        TYPE clike
        variant       TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_variant_value.


    "! Background jobs (TBTCO), newest first - the list SM37 shows. The
    "! ranges select by job name, user and status as select-options do;
    "! date_from / date_to limit the start date (a job not started yet by
    "! the date it was scheduled for). max_rows 0 reads all. Standard ABAP
    "! only: ABAP Cloud has no released API that lists application jobs
    "! (CL_APJ_RT_API answers for one job by its name and count only) - the
    "! call raises there.
    CLASS-METHODS job_search
      IMPORTING
        t_name        TYPE ty_t_range OPTIONAL
        t_user        TYPE ty_t_range OPTIONAL
        t_status      TYPE ty_t_range OPTIONAL
        date_from     TYPE d OPTIONAL
        date_to       TYPE d OPTIONAL
        max_rows      TYPE i DEFAULT 500
      RETURNING
        VALUE(result) TYPE ty_t_job_info.

    TYPES:
      BEGIN OF ty_s_client,
        client TYPE string,
        text   TYPE string,
      END OF ty_s_client.
    TYPES ty_t_client TYPE STANDARD TABLE OF ty_s_client WITH EMPTY KEY.

    "! The clients of the system (T000) with their names. ABAP Cloud has one
    "! client to a tenant: the current one, without a name.
    CLASS-METHODS sys_get_clients
      RETURNING
        VALUE(result) TYPE ty_t_client.

    TYPES:
      BEGIN OF ty_s_user,
        name      TYPE string,
        full_name TYPE string,
      END OF ty_s_user.
    TYPES ty_t_user TYPE STANDARD TABLE OF ty_s_user WITH EMPTY KEY.

    "! Users of the client (USR02) with their full names (USER_ADDR), sorted
    "! by name. t_name selects them as a select-option; only_valid leaves out
    "! locked users and those outside their validity. max_rows 0 reads all.
    "! Not on ABAP Cloud.
    CLASS-METHODS user_get_list
      IMPORTING
        t_name        TYPE ty_t_range OPTIONAL
        only_valid    TYPE abap_bool DEFAULT abap_true
        max_rows      TYPE i DEFAULT 200
      RETURNING
        VALUE(result) TYPE ty_t_user.

    "! Raises a background event (SM64), which starts the jobs waiting for
    "! it. param: the event parameter. Not on ABAP Cloud.
    CLASS-METHODS job_event_raise
      IMPORTING
        eventid TYPE clike
        param   TYPE clike OPTIONAL.

    TYPES:
      BEGIN OF ty_s_job_log,
        date    TYPE d,
        time    TYPE t,
        msgtype TYPE string,
        msgid   TYPE string,
        msgno   TYPE string,
        text    TYPE string,
      END OF ty_s_job_log.
    TYPES ty_t_job_log TYPE STANDARD TABLE OF ty_s_job_log WITH EMPTY KEY.

    "! The job log of a background job (BP_JOBLOG_READ), oldest entry first.
    "! A job without a log, a job that does not exist and a log the user may
    "! not read (the function module checks S_BTCH_ADM / S_BTCH_JOB itself)
    "! give an empty table, as job_get_status gives an empty status. Standard
    "! ABAP only: ABAP Cloud has no released API that reads the log of an
    "! application job (it is an application log, shown by the Application
    "! Jobs app) - the call raises there.
    CLASS-METHODS job_get_log
      IMPORTING
        jobname       TYPE clike
        jobcount      TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_job_log.

    "! A digest of a text for EQUALITY comparisons only - a fixed 64
    "! characters standing in for a text nobody has to read back (the
    "! client-model snapshot a draft carries, z2ui5_cl_ui5_app_cont). SHA-256
    "! over the characters through cl_abap_message_digest (7.02 and up,
    "! released in ABAP Cloud, open-abap-core has it too; named dynamically);
    "! where the class is absent or cannot answer, the text itself is the
    "! answer, so a comparison still holds. The same input always gives the
    "! same answer within one system; it is never stored for longer than a
    "! draft lives
    CLASS-METHODS hash_string
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The way back for xml_srtti_stringify_pair: one parse per document
    CLASS-METHODS xml_srtti_parse_pair
      IMPORTING
        iv_type       TYPE clike
        iv_data       TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! The decimals of a currency: TCURX on premise, I_Currency on ABAP
    "! Cloud - 2 for one the system does not list (SAP's rule: a currency
    "! without an entry has two), and for one that cannot be read.
    CLASS-METHODS currency_get_decimals
      IMPORTING
        currency      TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    "! The decimals a unit of measure is shown with: T006-DECAN on premise,
    "! I_UnitOfMeasure on ABAP Cloud - -1 for a unit the system does not
    "! list, or that cannot be read.
    CLASS-METHODS unit_get_decimals
      IMPORTING
        unit          TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    "! The name in upper case when it is a single name of a DDIC structure
    "! type - a database table or view - and empty for anything else: a
    "! dynamic FROM built from it holds no join, alias or further clause.
    "! Never raises.
    CLASS-METHODS db_get_table_name
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    " ---- report runtime helpers, synced back from abap-cloud-gui (2026-11): the
    " field catalog of a table, a select-option as text and as a check, the
    " value helps (fixed values, value tables, search helps, CDS entities), F1
    " texts of a data element, and the conversions a report needs on every
    " release and in the transpiled runtime

    TYPES:
      BEGIN OF ty_s_comp,
        name      TYPE string,
        label     TYPE string,
        type_kind TYPE string,
        " the decimals of a packed number, the output length of the type
        " and whether it is an ABAP boolean - what the ALV formats a
        " column with
        decimals  TYPE i,
        length    TYPE i,
        boolean   TYPE abap_bool,
      END OF ty_s_comp.

    TYPES ty_t_comp TYPE STANDARD TABLE OF ty_s_comp WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_fix_value,
        low  TYPE string,
        high TYPE string,
        text TYPE string,
      END OF ty_s_fix_value.

    TYPES ty_t_fix_value TYPE STANDARD TABLE OF ty_s_fix_value WITH EMPTY KEY.

    TYPES:
      "! the value table of a domain: the table, its key field with the
      "! domain, and the fields worth showing - every field but the client
      BEGIN OF ty_s_value_table,
        table  TYPE string,
        field  TYPE string,
        fields TYPE string_table,
      END OF ty_s_value_table.

    " the name of the PUBLIC attribute of app that val is - compared by
    " reference, so val must be the attribute itself (passed by reference),
    " not a copy of it. Empty when val is no attribute of app
    CLASS-METHODS attri_name_by_ref
      IMPORTING
        app           TYPE REF TO object
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    " the medium field label of the data element val is typed with, empty
    " for a built-in or local type
    CLASS-METHODS rtti_get_label
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! is the type an ABAP boolean (ABAP_BOOL, XSDBOOLEAN, BOOLE_D, ...)
    CLASS-METHODS rtti_check_boolean
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    TYPES:
      "! the elementary search help of a data element - name and the field
      "! of the search help the value is taken from; empty when there is
      "! none (and always on ABAP Cloud)
      BEGIN OF ty_s_search_help,
        name  TYPE string,
        field TYPE string,
      END OF ty_s_search_help.

    CLASS-METHODS rtti_get_search_help
      IMPORTING
        descr         TYPE REF TO cl_abap_typedescr
      RETURNING
        VALUE(result) TYPE ty_s_search_help.

    "! the hit list of search help help, its list fields as columns - read
    "! without a dialog by F4IF_SELECT_VALUES; unbound when it cannot be
    "! read
    CLASS-METHODS search_help_select
      IMPORTING
        help          TYPE ty_s_search_help
        max           TYPE i DEFAULT 500
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! the rows of entity - a CDS view entity, or a table or view of the
    "! DDIC - as the value help of a field:
    "! what @Consumption.valueHelpDefinition names. On ABAP Cloud as on premise;
    "! unbound when it cannot be read. Sorted by column (else the first
    "! one), and restricted by pattern on it - what the user typed with a
    "! * or + - as the classic F4 does
    CLASS-METHODS entity_select
      IMPORTING
        entity        TYPE clike
        max           TYPE i DEFAULT 500
        column        TYPE clike OPTIONAL
        pattern       TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! the rows of value table table with the text of its text table in
    "! the logon language as last column - unbound when it cannot be read;
    "! sorted by its key field and restricted by pattern on it
    CLASS-METHODS value_table_select
      IMPORTING
        table         TYPE ty_s_value_table
        max           TYPE i DEFAULT 500
        pattern       TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! a condition column LIKE pattern for a dynamic WHERE: * and + of
    "! pattern are the wildcards, % _ # and quotes are escaped - empty
    "! without a * or + in pattern
    CLASS-METHODS sql_like
      IMPORTING
        column        TYPE clike
        pattern       TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS rtti_check_boolean_descr
      IMPORTING
        descr         TYPE REF TO cl_abap_typedescr
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the conversion exit ALPHA of the data element of val, as SAP GUI
    "! runs it on input: 4711 into a KUNNR is 0000004711 - else val stays
    CLASS-METHODS conv_alpha_in_by_type
      CHANGING
        val TYPE any.

    " the elementary components of the line type of a table of structures,
    " with their DDIC label (or the component name) - the ALV field catalog
    CLASS-METHODS rtti_get_t_comp
      IMPORTING
        val           TYPE ANY TABLE
      RETURNING
        VALUE(result) TYPE ty_t_comp.

    " a value as WRITE would put it on a list - dates and times in the
    " user's format, everything else as its plain text
    CLASS-METHODS conv_to_text
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    " a range table as the one-line summary a select-option shows
    CLASS-METHODS range_to_text
      IMPORTING
        val           TYPE ANY TABLE
      RETURNING
        VALUE(result) TYPE string.

    " val IN range - the semantics of a select-option (an empty range
    " matches everything, E lines exclude), written out so it also runs where
    " IN is not complete: the transpiled JavaScript runtime only knows I/EQ,
    " E/EQ and I/CP. On an SAP system IN and SELECT ... WHERE IN do the same
    CLASS-METHODS range_check
      IMPORTING
        val           TYPE any
        range         TYPE ANY TABLE
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS rtti_get_label_by_descr
      IMPORTING
        descr         TYPE REF TO cl_abap_typedescr
      RETURNING
        VALUE(result) TYPE string.

    "! the type a value help is looked up for: val itself, or the LOW
    "! component of a range table
    CLASS-METHODS rtti_get_value_descr
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE REF TO cl_abap_typedescr.

    "! the fixed values of the domain of a DDIC type - empty for any other
    "! type. On ABAP Cloud as on premise, and in the transpiled runtime
    CLASS-METHODS rtti_get_fixed_values
      IMPORTING
        descr         TYPE REF TO cl_abap_typedescr
      RETURNING
        VALUE(result) TYPE ty_t_fix_value.

    "! the value table of the domain of a DDIC type - on premise only, empty
    "! on ABAP Cloud, where the DDIC is not read
    CLASS-METHODS rtti_get_value_table
      IMPORTING
        descr         TYPE REF TO cl_abap_typedescr
      RETURNING
        VALUE(result) TYPE ty_s_value_table.

    "! does the type have a standard F4 - fixed values or a value table
    CLASS-METHODS rtti_check_value_help
      IMPORTING
        descr         TYPE REF TO cl_abap_typedescr
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the data element a value (or the LOW of a range) is typed with -
    "! empty for a built-in or local type
    CLASS-METHODS rtti_get_dtel_name
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! has the data element documentation (F1) - on premise
    CLASS-METHODS dtel_docu_check
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the documentation of the data element as paragraphs of plain text -
    "! the SAPscript formatting dropped; in the logon language, else English
    CLASS-METHODS dtel_docu_read
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE string_table.

    "! VALUE CHECK - is val one of the fixed values of its domain or a key
    "! of its value table. abap_true too when there is nothing to check
    "! against, or val is initial
    CLASS-METHODS value_check
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the bytes of percent-encoded val - %XX is the byte XX, every other
    "! character its UTF-8, a + stays a + (the data of a data URI, RFC 2397;
    "! not a form field)
    CLASS-METHODS url_unescape_x
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

    "! val in width characters, aligned LEFT, RIGHT or CENTER with blanks -
    "! a string template's WIDTH and ALIGN, which the transpiled runtime
    "! aligns left only. A longer val stays as it is
    CLASS-METHODS text_align
      IMPORTING
        val           TYPE string
        width         TYPE i
        align         TYPE string DEFAULT `LEFT`
      RETURNING
        VALUE(result) TYPE string.

    "! val for a URL: every byte of its UTF-8 but the unreserved characters
    "! A-Z a-z 0-9 - _ . ~ as %XX
    CLASS-METHODS url_escape
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    TYPES ty_t_csv_cells TYPE STANDARD TABLE OF string_table WITH EMPTY KEY.

    "! A CSV text as a grid of cell texts, one string_table per row, read by
    "! RFC 4180 and nothing converted: the first row is the header as the
    "! file writes it (`Order date`, not the component name ORDER_DATE
    "! itab_get_itab_by_csv makes of it). A cell in double quotes may carry
    "! the separator, a line break and a doubled quote (one quote of the
    "! text); rows end with CRLF, LF or CR; an empty row - the one behind the
    "! last line end too - is left out; a leading byte order mark is dropped.
    "! Rows keep the number of cells they were written with - a separator
    "! behind the last cell is one more, empty cell.
    "! separator: the character between the cells, `;` by default
    CLASS-METHODS csv_get_cells
      IMPORTING
        val           TYPE string
        separator     TYPE string DEFAULT `;`
      RETURNING
        VALUE(result) TYPE ty_t_csv_cells.

    "! One CSV cell: wrapped in double quotes when it carries the separator,
    "! a quote or a line break, quotes doubled.
    CLASS-METHODS csv_escape_cell
      IMPORTING
        val           TYPE string
        separator     TYPE string DEFAULT `;`
      RETURNING
        VALUE(result) TYPE string.

    "! tab sorted by several fields, each ascending or descending - stable,
    "! see itab_sort_index.
    CLASS-METHODS itab_sort_by_order
      IMPORTING
        order TYPE abap_sortorder_tab
      CHANGING
        tab   TYPE STANDARD TABLE.

    TYPES ty_t_index TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    "! The row numbers in index, brought into the order of the sort fields:
    "! a stable merge sort over the components order names, each ascending or
    "! descending - rows that are equal in all of them keep their order. It
    "! compares the values as they are typed and needs no SORT ... BY (otab),
    "! which the transpiled runtime does not sort by. A component the rows do
    "! not have is skipped. The rows themselves stay where they are: sort
    "! the numbers of a subset, or of a window, of a table too large to copy.
    "! @parameter tab   | the table the numbers point into
    "! @parameter order | the sort fields, the first one first
    "! @parameter index | row numbers of tab
    CLASS-METHODS itab_sort_index
      IMPORTING
        tab   TYPE STANDARD TABLE
        order TYPE abap_sortorder_tab
      CHANGING
        index TYPE ty_t_index.

    "! The text of an HTML fragment: the tags are taken out, a line ends at
    "! a break and at the end of a paragraph, a block, a heading, a table row
    "! or a list item, any other tag is a blank; `&nbsp;` is a blank. The
    "! other entities stay as they are written.
    CLASS-METHODS c_html_to_text
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! val through an edit mask, as WRITE ... USING EDIT MASK writes it: every
    "! `_` of the mask takes the next character of the value, every other
    "! character of the mask stands as it is. `LL` in front fills from the
    "! left (the default), `RR` from the right; `==ALPHA` takes the leading
    "! zeros away, any other conversion exit (`==XXXXX`) leaves the value as
    "! it is. Blanks at both ends of the result are cut.
    CLASS-METHODS text_edit_mask
      IMPORTING
        val           TYPE any
        mask          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! A time as a user types it - HH:MM:SS, HH:MM, with AM / PM, or the six
    "! digits HHMMSS - as a time. Initial for a text that is none (and for
    "! midnight: check the text when the two have to be told apart).
    CLASS-METHODS conv_string_to_time
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE t.

    CLASS-METHODS c_escape_json
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS url_decode
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! Now in the user's time zone (or in tz): the date and time the user
    "! sees, not the system's - SY-DATUM and SY-UZEIT are the system time
    "! zone's, on ABAP Cloud UTC. timestampl: the same moment in UTC.
    CLASS-METHODS time_get_user_now
      IMPORTING
        tz            TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_now.

    "! tz as in time_stampl_to_tz
    CLASS-METHODS time_stampl_from_tz
      IMPORTING
        date          TYPE d
        time          TYPE t
        tz            TYPE clike DEFAULT `UTC`
      RETURNING
        VALUE(result) TYPE timestampl.

    CLASS-METHODS cal_get_weekday
      IMPORTING
        !date         TYPE d
      RETURNING
        VALUE(result) TYPE i.

    CLASS-METHODS time_get_user_timezone
      RETURNING
        VALUE(result) TYPE string.

    " the name of the class or interface an UNBOUND object reference
    " variable is typed with, upper case: `DATA li TYPE REF TO zif_any.`
    " answers `ZIF_ANY`. The way to hand an object name to a dynamic lookup
    " without spelling it as a string literal - the declaration is a
    " reference the compiler, abaplint and a namespace rename (`abaplint
    " --rename`) all see and rewrite, a literal is none of the three. Pass
    " the variable unbound: the transpiled runtime describes a bound one by
    " the class of the object it points to
    "! Name of the type a data reference is typed with
    CLASS-METHODS rtti_get_ref_type_name
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! Dictionary name of a type description: its relative name where the
    "! type is a dictionary type (the data element of a component, as
    "! rtti_get_data_element_texts takes it), empty for a type declared in a
    "! program or a class and for a description that is not bound.
    CLASS-METHODS rtti_get_ddic_name
      IMPORTING
        type          TYPE REF TO cl_abap_typedescr
      RETURNING
        VALUE(result) TYPE string.

    TYPES:
      BEGIN OF ty_s_bal_header_count,
        log_handle TYPE string,
        "! the transaction (BALHDR-ALTCODE), the program (ALPROG), the log
        "! mode (ALMODE) and the problem class (PROBCLASS) of the log
        tcode      TYPE string,
        program    TYPE string,
        mode       TYPE string,
        probclass  TYPE string,
        "! the number of messages, of all (MSG_CNT_AL) and of each type
        cnt_all    TYPE i,
        cnt_a      TYPE i,
        cnt_e      TYPE i,
        cnt_w      TYPE i,
        cnt_i      TYPE i,
        cnt_s      TYPE i,
      END OF ty_s_bal_header_count.
    TYPES ty_t_bal_header_count TYPE STANDARD TABLE OF ty_s_bal_header_count WITH EMPTY KEY.

    "! The header fields of logs a search does not return (BALHDR by handle):
    "! transaction, program, log mode, problem class and the message counts
    "! of each type. A handle without a header has no row; no handle reads
    "! nothing. Standard ABAP only - BALHDR is not released on ABAP Cloud.
    CLASS-METHODS bal_get_headers
      IMPORTING
        t_handle      TYPE string_table
      RETURNING
        VALUE(result) TYPE ty_t_bal_header_count.

    "! Takes the logs behind the handles out of the memory of the session
    "! again (BAL_GLB_MEMORY_REFRESH) - for a caller that reads many logs by
    "! handle and keeps none. Never raises: a log that is not in memory is
    "! what this asks for. Nothing to do on ABAP Cloud, where a log is an
    "! object of the caller.
    CLASS-METHODS bal_refresh
      IMPORTING
        t_handle TYPE string_table.

    TYPES:
      BEGIN OF ty_s_tr_table_key,
        tabname TYPE string,
        "! the key of the entries (E071K-TABKEY), generic with `*`
        tabkey  TYPE string,
      END OF ty_s_tr_table_key.
    TYPES ty_t_tr_table_key TYPE STANDARD TABLE OF ty_s_tr_table_key WITH EMPTY KEY.

    "! Records table entries on a task: per row the table as R3TR TABU with
    "! object function K (E071) and its key (E071K), through
    "! TR_APPEND_TO_COMM_OBJS_KEYS without a dialog, then
    "! TR_SORT_AND_COMPRESS_COMM. No COMMIT WORK - the caller commits, or
    "! rolls back. No row records nothing. Raises z2ui5_cx_utk_util_error
    "! when the request refuses the entries. Standard ABAP only.
    CLASS-METHODS tr_add_table_keys
      IMPORTING
        task  TYPE clike
        t_key TYPE ty_t_tr_table_key.

    TYPES:
      BEGIN OF ty_s_client_settings,
        client     TYPE string,
        "! the role of the client (T000-CCCATEGORY)
        cccategory TYPE string,
        "! changes and transports for client-specific objects (T000-CCCORACTIV)
        cccoractiv TYPE string,
      END OF ty_s_client_settings.

    "! The settings of a client as SCC4 keeps them (T000): its role and the
    "! option for changes and transports of client-specific objects. Never
    "! raises: the fields stay empty where the client is not in T000, is no
    "! three-digit client, or T000 cannot be read (ABAP Cloud).
    CLASS-METHODS sys_get_client_settings
      IMPORTING
        client        TYPE clike DEFAULT sy-mandt
      RETURNING
        VALUE(result) TYPE ty_s_client_settings.

    TYPES:
      BEGIN OF ty_s_ddic_table_info,
        tabname    TYPE string,
        "! abap_true when the dictionary has an active version of the table
        "! (DD02L) - the three fields below are read from it
        found      TYPE abap_bool,
        "! the table category (DD02L-TABCLASS): TRANSP, POOL, CLUSTER, INTTAB, VIEW, APPEND
        tabclass   TYPE string,
        "! the delivery class (DD02L-CONTFLAG)
        contflag   TYPE string,
        "! abap_true for a client-dependent table (DD02L-CLIDEP)
        clidep     TYPE abap_bool,
        "! the authorization group (TDDAT-CCLASS), empty when the table has none
        auth_group TYPE string,
        "! the original system of the table (TADIR-SRCSYSTEM of R3TR TABL)
        srcsystem  TYPE string,
      END OF ty_s_ddic_table_info.

    "! What the dictionary and the repository say about a table: category,
    "! delivery class and client dependency (DD02L, active version), the
    "! authorization group (TDDAT) and the original system (TADIR). Never
    "! raises: what cannot be read stays empty - a table the dictionary does
    "! not answer for, a name longer than 30 characters, and every field on
    "! ABAP Cloud, where none of the three tables is released.
    CLASS-METHODS ddic_get_table_info
      IMPORTING
        tabname       TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_ddic_table_info.

    "! The names of the active transparent tables a select-option on the
    "! name finds (DD02L, TABCLASS TRANSP), sorted by name. An empty
    "! selection finds nothing; max_rows 0 reads all. Raises
    "! z2ui5_cx_utk_util_error when the dictionary cannot be read.
    "! Standard ABAP only.
    CLASS-METHODS ddic_find_tables
      IMPORTING
        t_name        TYPE ty_t_range
        max_rows      TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE string_table.

    " a float, which a JSON writer never quotes (it IS a double, see
    " rtti_check_wide_number)
    CLASS-DATA cv_typedescr_typekind_float   TYPE c LENGTH 1 READ-ONLY.

    "! Is the data object behind the reference a STANDARD table - false for
    "! a sorted or hashed table, for anything that is no table, and for a
    "! reference RTTI cannot describe.
    "! Never raises.
    "! @parameter val    | the data reference; an unbound one answers abap_false
    "! @parameter result | abap_true only for a standard table; abap_false in every other case
    CLASS-METHODS rtti_check_table_standard
      IMPORTING
        val           TYPE REF TO data
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! Parses a date given as text in the format named (default YYYY-MM-DD).
    "! Never raises. The result is not checked for a date that exists:
    "! day 31 of month 02 comes back as it was written.
    "! @parameter val    | the date as text; with separators it is read part by part (5.3.2024), a time behind it is ignored
    "! @parameter format | the letters Y, M and D in upper case give the order and the lengths (YYYY, MM or M, DD or D - one letter reads one or two digits of a part); every other character is ignored
    "! @parameter result | initial when the text has fewer digits than the format or a part longer than the format allows, and for a format without a year of four digits, a month and a day
    CLASS-METHODS conv_string_to_date
      IMPORTING
        val           TYPE clike
        format        TYPE clike DEFAULT `YYYY-MM-DD`
      RETURNING
        VALUE(result) TYPE d.

    "! True if the text is a date of the calendar in the format named.
    "! Never raises: whatever cannot be read as a date in this format is
    "! abap_false.
    "! @parameter val    | the date as text; with separators a day or a month may have one digit (`5.3.2024`), digits in one run are as many as the format has letters
    "! @parameter format | the pattern of Y, M and D in upper case, e.g. `DD.MM.YYYY` or `YYYYMMDD`; any other character is a separator
    "! @parameter result | abap_false for a day or a month the calendar does not have (30 February), for the year 0 and for a text that is no date
    CLASS-METHODS check_is_date_valid
      IMPORTING
        val           TYPE clike
        format        TYPE clike DEFAULT `YYYY-MM-DD`
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! Converts an ISO language code (EN) to the SAP language key (E).
    "! Never raises: the result is empty for a code that is neither in
    "! the built-in list nor in T002 (I_Language on ABAP Cloud), and when
    "! the table cannot be read.
    "! @parameter val    | the two-letter ISO code, upper or lower case; blanks around it are ignored
    "! @parameter result | the internal one-character language key; empty when the code is not known
    CLASS-METHODS lang_iso_to_sap
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

    CLASS-METHODS rtti_get_class_descr_on_cloud
      IMPORTING
        classname     TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_internal
      IMPORTING
        val           TYPE any
        " the RAP-shape check of a structure is a property of its TYPE - a
        " table decides it once for its rows (msg_get_internal_tab) and hands
        " the answer down, instead of asking for every row
        iv_check_rap  TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS msg_get_by_oref
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS check_is_rap_struct
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS msg_get_rap
      IMPORTING
        val           TYPE any
        entity_name   TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS msg_get_rap_row
      IMPORTING
        val         TYPE any
        entity_name TYPE string OPTIONAL
      EXPORTING
        messages    TYPE ty_t_msg
        is_row      TYPE abap_bool.

    CLASS-METHODS msg_get_rap_element
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_state_area
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_action
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_pid
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_cid
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_tky
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_flatten
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS get_comp_str
      IMPORTING
        val           TYPE any
        comp          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS scan_flag_prefix
      IMPORTING
        val           TYPE any
        prefix        TYPE clike
      RETURNING
        VALUE(result) TYPE string_table.

    CLASS-METHODS msg_get_rap_meta
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    CLASS-METHODS msg_get_rap_fail_text
      IMPORTING
        cause         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    " The base value of an IF_ABAP_BEHV=>T_FAIL_CAUSE value, from its name;
    " -1 for a name this release does not know.
    CLASS-METHODS msg_get_rap_cause_value
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    " What a rendered box stays inside. A data dump is a diagnostic, not a
    " report: a message box that carries 10.000 rows or follows a reference
    " graph until it runs out of stack helps nobody, and the roundtrip pays
    " for every character of it. Both limits are announced in the output
    " rather than applied silently.
    CONSTANTS cv_data_max_rows  TYPE i VALUE 100.
    CONSTANTS cv_data_max_depth TYPE i VALUE 5.
    " the headline is one line of a message box - what does not fit there is
    " in the details anyway
    CONSTANTS cv_data_max_text  TYPE i VALUE 200.

    "! Any elementary value as its text, and never an exception.
    CLASS-METHODS data_get_string
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS _set_e071k
      IMPORTING
        ir_data       TYPE REF TO data
        iv_tabname    TYPE string
        is_transport  TYPE ty_s_transport
      RETURNING
        VALUE(result) TYPE REF TO data.

    CLASS-METHODS _set_e071
      IMPORTING
        iv_tabname    TYPE string
        is_transport  TYPE ty_s_transport
      RETURNING
        VALUE(result) TYPE REF TO data.

    CLASS-METHODS _get_e071k_tabkey
      IMPORTING
        line             TYPE any
        dfies            TYPE ty_t_dfies
      RETURNING
        VALUE(rv_tabkey) TYPE trobj_name.

    CLASS-METHODS _read_e070
      CHANGING
        mt_data TYPE ty_t_data.

    CLASS-METHODS set_mandt
      IMPORTING
        ir_data TYPE REF TO data.

    CLASS-METHODS rtti_get_t_attri_on_prem
      IMPORTING
        tabname       TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_dfies.

    CLASS-METHODS rtti_get_t_attri_on_cloud
      IMPORTING
        tabname       TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_dfies ##NEEDED.

  PRIVATE SECTION.

    "! the values of fields of row, one text - a row of a value table and
    "! a row of its text table compared on the fields they share
    CLASS-METHODS row_key
      IMPORTING
        row           TYPE any
        fields        TYPE string_table
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS conv_decode_x_base64_abap
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

    CLASS-METHODS conv_encode_x_base64_abap
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE string.

    "! a line of a SAPscript text without its tags <..> and its symbols
    "! &NAME& - by hand, there are no regular expressions here
    CLASS-METHODS docu_strip
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS range_line_to_text
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS range_line_check
      IMPORTING
        val           TYPE any
        option        TYPE any
        low           TYPE any
        high          TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    " ---- Business Document Service ----

    " a value of the type of a parameter of CL_BDS_DOCUMENT_SET=>method,
    " converted from val where it is given (dyn_value)
    CLASS-METHODS bds_param
      IMPORTING
        method        TYPE clike
        name          TYPE clike
        val           TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO data.

    " calls CL_BDS_DOCUMENT_SET=>method with classname, classtype, object_key
    " and the parameters in t_param (name and value, a value made with
    " bds_param) - the kind of each parameter is taken from the method.
    " result: 0 done, 2 nothing found, 3 not authorized, 1 any other error
    CLASS-METHODS bds_call
      IMPORTING
        method        TYPE clike
        classname     TYPE clike
        classtype     TYPE clike
        object_key    TYPE clike
        t_param       TYPE abap_parmbind_tab OPTIONAL
      RETURNING
        VALUE(result) TYPE i.

    " GET_INFO: the signature (BAPISIGNAT) and components (BAPICOMPON) of
    " all documents of an object - an empty table each when there is none
    CLASS-METHODS bds_info
      IMPORTING
        classname  TYPE clike
        classtype  TYPE clike
        object_key TYPE clike
        caller     TYPE clike
      EXPORTING
        signature  TYPE REF TO data
        components TYPE REF TO data.

    " the documents described by a signature and its components, one row
    " per DOC_COUNT
    CLASS-METHODS bds_docs
      IMPORTING
        signature     TYPE STANDARD TABLE
        components    TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE ty_t_bds.

    " keeps the rows of the document doc_id in signature and components and
    " numbers them as document 1 - what GET_WITH_TABLE and DELETE take to
    " name one document; found = abap_false when the object has no such one
    CLASS-METHODS bds_doc_rows
      IMPORTING
        doc_id     TYPE clike
      EXPORTING
        found      TYPE abap_bool
      CHANGING
        signature  TYPE STANDARD TABLE
        components TYPE STANDARD TABLE.

    " a component of a structure as trimmed text, empty where it has none
    CLASS-METHODS bds_comp
      IMPORTING
        line          TYPE any
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    " registers classname / classtype in BDS_LOCL as a copy of the entry of
    " template, unless it is there
    CLASS-METHODS bds_register
      IMPORTING
        classname TYPE clike
        classtype TYPE clike
        template  TYPE clike.

    " SAP language key : ISO 639-1 code of the common languages, read by
    " lang_sap_to_iso and lang_iso_to_sap before T002 is asked. The SAP key
    " is case-sensitive - lower-case keys are other languages (c Catalan,
    " i Indonesian, ...) and must never be upper-cased onto this list
    CONSTANTS cv_lang_map TYPE string VALUE `0:sr;1:zh;2:th;3:ko;4:ro;5:sl;6:hr;7:ms;8:uk;9:et;A:ar;B:he;C:cs;D:de;E:en;F:fr;G:el;H:hu;I:it;J:ja;K:da;L:pl;M:zf;N:nl;O:no;P:pt;Q:sk;R:ru;S:es;T:tr;U:fi;V:sv;W:bg;X:lt;Y:lv`.

    " a function module parameter as RFC_GET_FUNCTION_INTERFACE describes it
    TYPES:
      BEGIN OF ty_s_fm_param,
        " I importing, E exporting, C changing, T tables, X exception
        paramclass TYPE string,
        parameter  TYPE string,
        typename   TYPE string,
        optional   TYPE abap_bool,
        " a built-in type without a DDIC name: its ABAP type id, internal
        " length in bytes and decimals (RFC_FUNINT-EXID, -INTLENGTH,
        " -DECIMALS)
        exid       TYPE string,
        intlength  TYPE i,
        decimals   TYPE i,
      END OF ty_s_fm_param.
    TYPES ty_t_fm_param TYPE STANDARD TABLE OF ty_s_fm_param WITH EMPTY KEY.

    " what CL_APJ_RT_API=>SCHEDULE_JOB takes, in the component names of its
    " types (ty_start_info, ty_scheduling_info), so that dyn_call fills its
    " parameters by name
    TYPES:
      BEGIN OF ty_s_apj_start,
        start_immediately TYPE abap_bool,
        timestamp         TYPE p LENGTH 8 DECIMALS 0,
      END OF ty_s_apj_start.
    TYPES:
      BEGIN OF ty_s_apj_weekday,
        on_monday    TYPE abap_bool,
        on_tuesday   TYPE abap_bool,
        on_wednesday TYPE abap_bool,
        on_thursday  TYPE abap_bool,
        on_friday    TYPE abap_bool,
        on_saturday  TYPE abap_bool,
        on_sunday    TYPE abap_bool,
      END OF ty_s_apj_weekday.
    TYPES:
      BEGIN OF ty_s_apj_scheduling,
        periodic_granularity TYPE c LENGTH 2,
        periodic_value       TYPE n LENGTH 3,
        timezone             TYPE c LENGTH 6,
        weekday_info         TYPE ty_s_apj_weekday,
      END OF ty_s_apj_scheduling.
    TYPES:
      BEGIN OF ty_s_apj_request,
        template   TYPE string,
        job_text   TYPE string,
        periodic   TYPE abap_bool,
        start      TYPE ty_s_apj_start,
        scheduling TYPE ty_s_apj_scheduling,
        t_param    TYPE ty_t_job_param,
      END OF ty_s_apj_request.

    " the request of job_submit for an application job - raises for what
    " an application job cannot be given: no template, no start, a period
    " other than days or weeks. today and tz: the date and the time zone
    " start_date / start_time are read in
    CLASS-METHODS job_cloud_request
      IMPORTING
        template        TYPE clike
        job_text        TYPE clike
        start_immediate TYPE abap_bool
        start_date      TYPE d
        start_time      TYPE t
        period_minutes  TYPE i
        period_hours    TYPE i
        period_days     TYPE i
        period_weeks    TYPE i
        period_months   TYPE i
        t_param         TYPE ty_t_job_param
        today           TYPE d
        tz              TYPE clike
      RETURNING
        VALUE(result)   TYPE ty_s_apj_request.

    " the parameter values of an application job: names in upper case,
    " a row without sign and option is I EQ - raises for a row without a
    " name and a value longer than 255 characters
    CLASS-METHODS job_cloud_params
      IMPORTING
        val           TYPE ty_t_job_param
      RETURNING
        VALUE(result) TYPE ty_t_job_param.

    " schedules the request with CL_APJ_RT_API=>SCHEDULE_JOB
    CLASS-METHODS job_cloud_schedule
      IMPORTING
        request       TYPE ty_s_apj_request
      RETURNING
        VALUE(result) TYPE ty_s_job.

    " what job_cancel does with a Standard ABAP job of that status: ABORT,
    " DELETE or nothing (initial)
    CLASS-METHODS job_cancel_action
      IMPORTING
        status        TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    " the component `name` of a row as a trimmed text - initial for a
    " component the row does not have
    CLASS-METHODS row_get_text
      IMPORTING
        row           TYPE any
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    " SELECT * of a table named at runtime with WHERE and ORDER BY - the
    " rows in the table's own line type
    CLASS-METHODS db_select_ordered
      IMPORTING
        tabname       TYPE clike
        where         TYPE clike
        order_by      TYPE clike
        max_rows      TYPE i
      RETURNING
        VALUE(result) TYPE REF TO data.

    " where AND column between the two dates (an initial date is no limit)
    CLASS-METHODS filter_sql_add_dates
      IMPORTING
        where         TYPE clike
        column        TYPE clike
        date_from     TYPE d
        date_to       TYPE d
      RETURNING
        VALUE(result) TYPE string.

    " the overview of the qRFC queues of one direction
    CLASS-METHODS qrfc_get_overview
      IMPORTING
        function      TYPE clike
        qname         TYPE clike
        dest          TYPE clike OPTIONAL
        client        TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_qrfc_queue.

    " a row of TRFCQVIEW and the like, read by name
    CLASS-METHODS qrfc_map_queue
      IMPORTING
        row           TYPE any
      RETURNING
        VALUE(result) TYPE ty_s_qrfc_queue.

    " a row of ARFCSSTATE
    CLASS-METHODS trfc_map_row
      IMPORTING
        row           TYPE any
      RETURNING
        VALUE(result) TYPE ty_s_trfc.

    " a row of EDIDC
    CLASS-METHODS idoc_map_row
      IMPORTING
        row           TYPE any
      RETURNING
        VALUE(result) TYPE ty_s_idoc.

    " a row of EDIDS, with the message text of idoc_status_text
    CLASS-METHODS idoc_map_status
      IMPORTING
        row           TYPE any
      RETURNING
        VALUE(result) TYPE ty_s_idoc_status.

    " an IDoc number of digits only with its leading zeros (16 digits) -
    " anything else (a pattern) as it is
    CLASS-METHODS idoc_docnum_in
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    " a status text with its placeholders filled: &1 to &4 by number, a
    " plain & by its position
    CLASS-METHODS idoc_status_text
      IMPORTING
        text          TYPE clike
        v1            TYPE clike OPTIONAL
        v2            TYPE clike OPTIONAL
        v3            TYPE clike OPTIONAL
        v4            TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    " the fields of SNAP-FLIST: id (2 characters), length (3 digits), value
    CLASS-METHODS dump_parse_flist
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    " the first row of a dump in SNAP
    CLASS-METHODS dump_map_row
      IMPORTING
        row           TYPE any
      RETURNING
        VALUE(result) TYPE ty_s_dump.

    " a work item id as the SAP_WAPI modules take it: 12 digits with
    " leading zeros - raises for anything that is no number of 12 digits
    " at most
    CLASS-METHODS wf_workitem_id
      IMPORTING
        val           TYPE clike
        method        TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    " calls a SAP_WAPI module: workitem_id as WORKITEM_ID, t_value the
    " importing parameters it must have, t_optional those passed where it
    " has them, t_container as SIMPLE_CONTAINER, t_out the exporting and
    " tables parameters to hand back (one the module does not have is left
    " out). Raises for a return code other than 0 unless no_raise is set -
    " the result is then empty
    CLASS-METHODS wf_call
      IMPORTING
        function      TYPE clike
        workitem_id   TYPE clike OPTIONAL
        t_value       TYPE ty_t_name_value OPTIONAL
        t_optional    TYPE ty_t_name_value OPTIONAL
        t_container   TYPE ty_t_name_value OPTIONAL
        t_out         TYPE string_table OPTIONAL
        no_raise      TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE abap_func_parmbind_tab.

    " the messages of a SAP_WAPI module (MESSAGE_LINES: MSG_TYPE, LINE) as
    " one text - the errors if there are any, else all lines
    CLASS-METHODS wf_message_text
      IMPORTING
        t_lines       TYPE ANY TABLE
      RETURNING
        VALUE(result) TYPE string.

    " a row of the worklist (SWR_WIHDR)
    CLASS-METHODS wf_map_item
      IMPORTING
        row           TYPE any
      RETURNING
        VALUE(result) TYPE ty_s_wf_item.

    " DO_COMMIT for with_commit
    CLASS-METHODS wf_commit_param
      IMPORTING
        with_commit   TYPE abap_bool
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    " one field of a line of E071 / E071K, created by name - raises where
    " the structure has no such field
    CLASS-METHODS tr_set_field
      IMPORTING
        !name     TYPE string
        !value    TYPE any
      CHANGING
        structure TYPE any.

    " raises "<method>: not available on ABAP Cloud" there
    CLASS-METHODS x_raise_on_cloud
      IMPORTING
        method TYPE clike.

    " one import with TMS, in this system or through destination in the
    " target system - the return code of tp (152: the request is not in the
    " import queue yet)
    CLASS-METHODS tr_import_call
      IMPORTING
        trkorr         TYPE clike
        system         TYPE clike
        client         TYPE clike
        ignore_version TYPE abap_bool
        destination    TYPE clike OPTIONAL
      RETURNING
        VALUE(result)  TYPE i.

    CLASS-METHODS sys_fm_get_interface
      IMPORTING
        function      TYPE clike
        destination   TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_fm_param.

    " a data object of the type of one function module parameter
    CLASS-METHODS sys_fm_create_param
      IMPORTING
        param         TYPE ty_s_fm_param
      RETURNING
        VALUE(result) TYPE REF TO data.

    " CALL FUNCTION with parameter and exception table in this session -
    " returns sy-subrc. Never through a destination: releases below 7.57
    " refuse PARAMETER-TABLE and EXCEPTION-TABLE in RFC, and the class would
    " not activate (abap2UI5-addons/ui-toolkit#73)
    CLASS-METHODS sys_fm_call
      IMPORTING
        function      TYPE clike
        t_param       TYPE abap_func_parmbind_tab
        t_exception   TYPE abap_func_excpbind_tab
      RETURNING
        VALUE(result) TYPE i.

    " a data object of the type of a method parameter, optionally filled
    CLASS-METHODS sys_method_param
      IMPORTING
        type_name     TYPE clike
        method        TYPE clike
        parameter     TYPE clike
        value         TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO data.

    TYPES ty_p_seconds TYPE p LENGTH 16 DECIMALS 7.

    " hash_string: the dynamic call raised once in this roll area, so the
    " class is absent here - the text answers from then on without a
    " raise per call (two per roundtrip)
    CLASS-DATA gv_hash_absent TYPE abap_bool.

    " the character set c_escape_xml guards against, concatenated once per
    " roll area instead of once per attribute value. Lazily filled on first
    " use - a public class_constructor is the alternative and a known trap
    CLASS-DATA gv_xml_escape_specials TYPE string.
    CLASS-DATA gv_xml_escape_controls TYPE string.

    TYPES:
      BEGIN OF ty_s_regex_match,
        off TYPE i,
        len TYPE i,
      END OF ty_s_regex_match.
    TYPES ty_t_regex_match TYPE STANDARD TABLE OF ty_s_regex_match WITH EMPTY KEY.

    CLASS-METHODS rtti_get_classes_intf_cloud
      IMPORTING
        val              TYPE clike
        read_description TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)    TYPE ty_t_classes.

    CLASS-METHODS rtti_get_classes_intf_std
      IMPORTING
        val              TYPE clike
        read_description TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)    TYPE ty_t_classes.

    CLASS-METHODS rtti_get_dtel_texts_by_ddic
      IMPORTING
        name        TYPE string
      EXPORTING
        texts       TYPE ty_s_data_element_text
        do_fallback TYPE abap_bool.

    CLASS-METHODS rtti_get_dtel_texts_by_xco
      IMPORTING
        name        TYPE string
      EXPORTING
        texts       TYPE ty_s_data_element_text
        do_fallback TYPE abap_bool.

    TYPES:
      BEGIN OF ty_s_bool_cache,
        typedescr TYPE REF TO cl_abap_typedescr,
        is_bool   TYPE abap_bool,
      END OF ty_s_bool_cache.

    CLASS-DATA mt_bool_cache TYPE HASHED TABLE OF ty_s_bool_cache WITH UNIQUE KEY typedescr.

    TYPES:
      BEGIN OF ty_s_attri_cache,
        absolute_name TYPE string,
        o_struct      TYPE REF TO cl_abap_structdescr,
        t_attri       TYPE cl_abap_structdescr=>component_table,
      END OF ty_s_attri_cache.

    CLASS-DATA mt_attri_cache TYPE HASHED TABLE OF ty_s_attri_cache WITH UNIQUE KEY absolute_name.

    " answers of rtti_check_class_exists, per roll area - the repository
    " lookup behind it is not free and the same names are asked again and
    " again by callers that probe for an optional class on every call.
    " A class created at runtime after a negative answer is the one caller
    " this cache can mislead, within one roll area only - same trade as
    " gv_check_cloud below
    TYPES:
      BEGIN OF ty_s_class_exists,
        name   TYPE string,
        exists TYPE abap_bool,
      END OF ty_s_class_exists.

    CLASS-DATA gt_class_exists TYPE HASHED TABLE OF ty_s_class_exists WITH UNIQUE KEY name.

    CLASS-METHODS filter_get_sql_cond_by_range
      IMPORTING
        fieldname     TYPE clike
        range         TYPE ty_s_range
      RETURNING
        VALUE(result) TYPE string.

    CLASS-DATA gv_check_cloud TYPE abap_bool.
    " the user CX_ABAP_FOREIGN_LOCK named at the last failed enqueue (ABAP
    " Cloud) - lock_get_owner answers with it there
    CLASS-DATA gv_lock_owner TYPE string.
    CLASS-DATA gv_check_cloud_cached TYPE abap_bool.

    " Guards uuid_get_c32 against re-entering itself through the exception it
    " raises (z2ui5_cx_utk_util_error reads a uuid for its full report).
    CLASS-DATA gv_uuid_failed TYPE abap_bool.

    " A member of an object - or, without obj, a static member of the class
    " class_name - reached dynamically, as XCO and the cloud mail API need
    " it: the method or attribute name, found on the class itself or on one
    " of the interfaces it implements (IF_...~NAME) - a dynamic call by the
    " bare name of an interface method only works where the class declares
    " an alias. result: a reference to the RETURNING value of the method,
    " or to the attribute. arg: the value of the importing parameter
    " arg_name - without arg_name of the first mandatory one not in
    " t_param, so its name need not be known - converted to its type (a
    " table line by line: object references cast, structures by their
    " component names). t_param: further parameters, passed as they are. A
    " member the object does not have raises z2ui5_cx_utk_util_error.
    CLASS-METHODS dyn_call
      IMPORTING
        obj           TYPE REF TO object OPTIONAL
        class_name    TYPE clike OPTIONAL
        name          TYPE clike
        arg           TYPE any OPTIONAL
        arg_name      TYPE clike OPTIONAL
        t_param       TYPE abap_parmbind_tab OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO data.

    " a new value of the type of a parameter, converted from val: a
    " reference cast, a structure by its component names, a table line by
    " line - a reference to val itself where the type is generic
    CLASS-METHODS dyn_value
      IMPORTING
        !type         TYPE REF TO cl_abap_datadescr
        val           TYPE any
      RETURNING
        VALUE(result) TYPE REF TO data.

    TYPES:
      BEGIN OF ty_s_user_format,
        date_format    TYPE string,
        decimal_format TYPE string,
      END OF ty_s_user_format.

    " the addresses of a list separated by `;` or `,`, blanks trimmed
    CLASS-METHODS mail_split_addresses
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string_table.

    " dyn_call for a member that is an object: the object
    CLASS-METHODS dyn_call_obj
      IMPORTING
        obj           TYPE REF TO object OPTIONAL
        class_name    TYPE clike OPTIONAL
        name          TYPE clike
        arg           TYPE any OPTIONAL
        arg_name      TYPE clike OPTIONAL
        t_param       TYPE abap_parmbind_tab OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO object.

    " the object in a static attribute, `XCO_CP_CTS=>TRANSPORT` - an XCO
    " factory is an attribute, not a method
    CLASS-METHODS dyn_static
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO object.

    " XCO_CP_CTS=>TRANSPORT->FOR( trkorr )
    CLASS-METHODS xco_transport
      IMPORTING
        trkorr        TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO object.

    " the text of an XCO value: an object gives its VALUE (or NAME)
    " attribute, anything else its own value
    CLASS-METHODS xco_text
      IMPORTING
        val           TYPE REF TO data
      RETURNING
        VALUE(result) TYPE string.

    " the zone trimmed - raises when it is longer than the six characters
    " of an SAP time zone key: `Europe/Berlin` was cut to `Europe`
    CLASS-METHODS time_check_zone
      IMPORTING
        tz            TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    " CL_BALI_LOG_FILTER with the keys and, where given, the creation
    " dates - raises where the dates cannot be set
    CLASS-METHODS bal_cloud_build_filter
      IMPORTING
        object        TYPE clike
        subobject     TYPE clike
        id            TYPE clike
        date_from     TYPE d OPTIONAL
        date_to       TYPE d OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO object.

    " the logs (IF_BALI_LOG) of the keys
    CLASS-METHODS bal_cloud_load
      IMPORTING
        object        TYPE clike
        subobject     TYPE clike
        id            TYPE clike
        date_from     TYPE d OPTIONAL
        date_to       TYPE d OPTIONAL
        header_only   TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE ty_t_object.

    CLASS-METHODS bal_cloud_db
      RETURNING
        VALUE(result) TYPE REF TO object.

    " the first of the comma-separated attributes or methods (without a
    " parameter) obj has, as text - initial when it has none of them. The
    " getters of the released APIs differ by release: an attribute in one,
    " a GET_ method in another
    CLASS-METHODS dyn_text
      IMPORTING
        obj           TYPE REF TO object
        names         TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    " a time stamp from its text: a packed one or ISO 8601
    CLASS-METHODS bal_cloud_stamp
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE timestampl.

    " the handles (BAL_T_LOGH) of the logs loaded for the keys - unbound
    " when none matches. latest_only: only the newest one (ALDATE, ALTIME,
    " LOGNUMBER)
    "! the messages of the logs behind the handles (BAL_T_LOGH)
    CLASS-METHODS bal_std_read_msgs
      IMPORTING
        handles       TYPE ANY TABLE
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    "! the messages of one log object (IF_BALI_LOG)
    CLASS-METHODS bal_cloud_read_items
      IMPORTING
        !log          TYPE REF TO object
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS bal_std_load_handles
      IMPORTING
        object        TYPE clike
        subobject     TYPE clike
        id            TYPE clike
        latest_only   TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE REF TO data.

    " the headers (BALHDR_T) BAL_DB_SEARCH finds for a BAL_S_LFIL filter -
    " unbound when none matches
    CLASS-METHODS bal_std_search
      IMPORTING
        filter        TYPE any
      RETURNING
        VALUE(result) TYPE REF TO data.

    CLASS-METHODS bal_std_build_filter
      IMPORTING
        object        TYPE clike
        subobject     TYPE clike
        id            TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO data.

    " adds `I <option> value [high]` to the range component comp of a
    " BAL_S_LFIL filter - an initial value adds nothing
    CLASS-METHODS bal_std_filter_add
      IMPORTING
        comp   TYPE clike
        value  TYPE clike
        option TYPE clike DEFAULT `EQ`
        high   TYPE clike OPTIONAL
      CHANGING
        filter TYPE any.

    "! a message of a log (BAL_S_MSG) as ty_s_msg - its problem class goes
    "! into the meta data (t_meta, name PROBCLASS)
    CLASS-METHODS bal_std_map_msg
      IMPORTING
        msg           TYPE any
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    " the rows of CHANGEDOCUMENT_READ (CDRED) or of the cloud API
    " (CDREDADD) as ty_t_changdoc - objectid: only that object, date_to:
    " nothing changed after it
    CLASS-METHODS changdoc_map
      IMPORTING
        rows          TYPE ANY TABLE
        objectid      TYPE clike
        date_to       TYPE d
      RETURNING
        VALUE(result) TYPE ty_t_changdoc.

    CLASS-METHODS check_msg_container
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    " a token template of filter_get_token_range_mapping with {LOW} and
    " {HIGH} filled in as written
    CLASS-METHODS filter_token_fill
      IMPORTING
        template      TYPE string
        low           TYPE string
        high          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    " hash_string with the digest class named by the caller, INITIAL when
    " that class cannot answer - the test class reaches that branch through
    " a class that does not exist
    CLASS-METHODS hash_string_by_class
      IMPORTING
        val           TYPE clike
        classname     TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! the public attributes of an object that carry a message part (TEXT,
    "! TYPE, MSGV1 ...), mapped over is_msg - see msg_map
    CLASS-METHODS msg_get_by_oref_attri
      IMPORTING
        io_obj        TYPE REF TO object
        is_msg        TYPE ty_s_msg
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    "! the rows of a table, the RAP shape decided on the first structured row
    CLASS-METHODS msg_get_internal_tab
      IMPORTING
        it_tab        TYPE ANY TABLE
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    " The control characters below U+0020 that c_escape_json has no short
    " escape for (all but tab, line feed and carriage return), and every
    " character it escapes at all - built once, on first use: the control
    " half needs the codepage API, see gv_xml_escape_specials.
    CLASS-DATA gv_json_ctrl     TYPE string.
    CLASS-DATA gv_json_specials TYPE string.

    " Splits CSV text into rows of cells, RFC 4180: a cell may be wrapped in
    " double quotes and then carry the separator, a line break and a doubled
    " quote. Rows end with CRLF, LF or CR. Empty rows are left out.
    TYPES ty_t_csv_rows TYPE STANDARD TABLE OF string_table WITH EMPTY KEY.

    CLASS-METHODS csv_split_rows
      IMPORTING
        val           TYPE string
        separator     TYPE string DEFAULT `;`
      RETURNING
        VALUE(result) TYPE ty_t_csv_rows.

    " Reads a quoted cell: pos stands on the opening quote and is moved
    " behind the closing one; a doubled quote inside is one quote.
    CLASS-METHODS csv_read_quoted
      IMPORTING
        val  TYPE string
      CHANGING
        pos  TYPE i
        cell TYPE string.

    " The text without the byte order mark Excel's "CSV UTF-8" starts a
    " file with.
    CLASS-METHODS csv_strip_bom
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    " A header cell as a component name: letters, digits and underscores,
    " not empty, not starting with a digit, at most 30 characters.
    CLASS-METHODS csv_get_column_name
      IMPORTING
        val           TYPE string
        index         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    " The option that selects the complement: EQ <-> NE, LT <-> GE, LE <-> GT,
    " CP <-> NP, BT <-> NB. Any other option comes back as it is.
    CLASS-METHODS filter_option_negate
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    " A value as an Open SQL character literal for a dynamic WHERE: in
    " single quotes, a quote inside doubled.
    CLASS-METHODS filter_sql_quote
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    " codepage: the IANA name CL_ABAP_CONV_CODEPAGE takes; encoding: the
    " name or SAP code page number CL_ABAP_CONV_IN_CE takes. invalid is set
    " when a converter ran and rejected the bytes; no converter at all
    " raises UNSUPPORTED_CODEPAGE_API.
    CLASS-METHODS conv_get_string_by_xstring_cp
      IMPORTING
        val      TYPE xstring
        codepage TYPE string
        encoding TYPE string
      EXPORTING
        result   TYPE string
        invalid  TYPE abap_bool.

    " the text half of itab_filter_check_field: abap_true when text holds
    " search - upper case already when ignore_case is set
    CLASS-METHODS itab_filter_check_text
      IMPORTING
        !text         TYPE string
        search        TYPE string
        ignore_case   TYPE abap_bool
      RETURNING
        VALUE(result) TYPE abap_bool.

    " the bytes of a percent-encoded text (a data URI payload): an escape is
    " its byte, the text between escapes its UTF-8 bytes; `+` is a plus
    CLASS-METHODS conv_get_xstring_by_percent
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

    "! Whether a stored S-RTTI document names no class but the S-RTTI ones:
    "! CALL TRANSFORMATION creates an object of every class the document
    "! names, and a document read back from the database was written by
    "! whoever could write that row
    CLASS-METHODS xml_srtti_check_classes
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! takes the logs behind the handles (BAL_T_LOGH) out of the memory of
    "! the session again (BAL_LOG_REFRESH) - for logs a read loaded itself
    CLASS-METHODS bal_std_refresh
      IMPORTING
        handles TYPE ANY TABLE.

    " the decimals of a currency by ISO 4217 - for a system whose currency
    " table cannot be read
    CLASS-METHODS currency_iso_decimals
      IMPORTING
        currency      TYPE string
      RETURNING
        VALUE(result) TYPE i.

    " whether row a of tab comes before row b in the order of the sort
    " fields - abap_false for rows that are equal in all of them
    CLASS-METHODS itab_sort_rows_less
      IMPORTING
        tab           TYPE STANDARD TABLE
        order         TYPE abap_sortorder_tab
        a             TYPE i
        b             TYPE i
      RETURNING
        VALUE(result) TYPE abap_bool.

    " the runs of digits of val, in their order
    CLASS-METHODS c_digit_groups
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string_table.

    " a run of percent escapes of url_decode as text: the bytes as UTF-8,
    " or the escapes as they were written (raw) when they are no UTF-8
    CLASS-METHODS url_decode_bytes
      IMPORTING
        hex           TYPE string
        raw           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    " the handles (BAL_T_LOGH) the last bal_std_load_handles read from the
    " database itself - without the logs that were in memory already
    CLASS-DATA gr_bal_std_loaded TYPE REF TO data.

    " the time zone of the local date and time: SY-ZONLO, on ABAP Cloud the
    " user's time zone
    CLASS-METHODS time_get_zone_local
      RETURNING
        VALUE(result) TYPE string.

    " raises "<function> raised <exception>: <message>" for a sy-subrc
    " of sys_fm_call that is not 0
    CLASS-METHODS sys_fm_raise_subrc
      IMPORTING
        function    TYPE clike
        subrc       TYPE i
        t_exception TYPE abap_func_excpbind_tab.

    " binds a text to the importing parameter `name`, typed as the module
    " declares it - raises if the module has no such parameter or the
    " text is longer than the parameter
    CLASS-METHODS sys_fm_param_set
      IMPORTING
        function    TYPE clike
        t_interface TYPE ty_t_fm_param
        name        TYPE clike
        value       TYPE clike
      CHANGING
        t_param     TYPE abap_func_parmbind_tab.

    " a data object of the type of the parameter `name` of an interface -
    " not bound if the module has no such parameter
    CLASS-METHODS sys_fm_param_ref
      IMPORTING
        t_interface   TYPE ty_t_fm_param
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO data.

    " a method of CL_ABAP_CONTEXT_INFO without parameters, or for the user
    " uname in its one importing parameter - raises where it has none
    CLASS-METHODS context_info_call
      IMPORTING
        method        TYPE clike
        uname         TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    " the ajson mapping of json_stringify and json_parse for name_case -
    " not bound for the lower case ajson writes without one; raises for
    " another value
    CLASS-METHODS json_get_mapping
      IMPORTING
        name_case     TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_if_utk_ajs_map.

    CLASS-METHODS sys_langu
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The type of a column of the hit list of a search help: the data
    "! element of the field, and a text of the output length for a field
    "! that has none - the records hold every value as text of that length.
    CLASS-METHODS bus_search_help_field_type
      IMPORTING
        val           TYPE ty_s_dfies_2
      RETURNING
        VALUE(result) TYPE REF TO cl_abap_datadescr.

    " PCRE wherever CL_ABAP_REGEX=>CREATE_PCRE exists (7.55 and ABAP
    " Cloud), POSIX only below - one pattern means the same everywhere
    CLASS-METHODS regex_create_matcher
      IMPORTING
        val           TYPE clike
        regex         TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO object.

    " every non-empty match of regex in val, as offset and length - the
    " loop regex_find_all and regex_replace_all share
    CLASS-METHODS regex_get_matches
      IMPORTING
        val           TYPE string
        regex         TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_regex_match.

ENDCLASS.

CLASS z2ui5_cl_utk_util_context IMPLEMENTATION.

  METHOD class_constructor.

    cv_char_util_newline        = cl_abap_char_utilities=>newline.
    cv_char_util_cr_lf          = cl_abap_char_utilities=>cr_lf.
    cv_char_util_horizontal_tab = cl_abap_char_utilities=>horizontal_tab.
    cv_char_util_charsize       = cl_abap_char_utilities=>charsize.
    cv_format_e_xml_attr        = cl_abap_format=>e_xml_attr.

    cv_typedescr_typekind_table      = cl_abap_typedescr=>typekind_table.
    cv_typedescr_typekind_dref       = cl_abap_typedescr=>typekind_dref.
    cv_typedescr_typekind_oref       = cl_abap_typedescr=>typekind_oref.
    cv_typedescr_typekind_struct1    = cl_abap_typedescr=>typekind_struct1.
    cv_typedescr_typekind_struct2    = cl_abap_typedescr=>typekind_struct2.
    cv_typedescr_typekind_date       = cl_abap_typedescr=>typekind_date.
    cv_typedescr_typekind_time       = cl_abap_typedescr=>typekind_time.
    cv_typedescr_typekind_packed     = cl_abap_typedescr=>typekind_packed.
    cv_typedescr_typekind_float      = cl_abap_typedescr=>typekind_float.
    cv_typedescr_typekind_char       = cl_abap_typedescr=>typekind_char.
    cv_typedescr_typekind_num        = cl_abap_typedescr=>typekind_num.
    cv_typedescr_typekind_string     = cl_abap_typedescr=>typekind_string.
    cv_typedescr_typekind_hex        = cl_abap_typedescr=>typekind_hex.
    cv_typedescr_typekind_xstring    = cl_abap_typedescr=>typekind_xstring.
    cv_typedescr_kind_struct         = cl_abap_typedescr=>kind_struct.
    cv_typedescr_kind_elem           = cl_abap_typedescr=>kind_elem.
    cv_typedescr_kind_ref            = cl_abap_typedescr=>kind_ref.
    cv_objectdescr_public            = cl_abap_objectdescr=>public.

  ENDMETHOD.

  METHOD boolean_abap_2_json.

    IF boolean_check_by_data( val ).
      result = COND #( WHEN val = abap_true THEN `true` ELSE `false` ).
    ELSE.
      result = val.
    ENDIF.

  ENDMETHOD.

  METHOD boolean_check_by_data.

    TRY.
        DATA(lo_descr) = cl_abap_elemdescr=>describe_by_data( val ).

        " all supported boolean types are character-like flags, this check
        " filters out every other type before the cache lookup
        IF lo_descr->type_kind <> cl_abap_typedescr=>typekind_char.
          RETURN.
        ENDIF.

        " type descriptors are singletons, so the reference identifies the
        " type without converting/hashing the absolute name on every call
        ASSIGN mt_bool_cache[ typedescr = lo_descr ] TO FIELD-SYMBOL(<ls_bool_cache>).
        IF <ls_bool_cache> IS ASSIGNED.
          result = <ls_bool_cache>-is_bool.
          RETURN.
        ENDIF.

        result = boolean_check_by_name( lo_descr->get_relative_name( ) ).

        INSERT VALUE #( typedescr = lo_descr is_bool = result ) INTO TABLE mt_bool_cache.

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD boolean_check_by_name.

    CASE val.
      WHEN `ABAP_BOOL`
          OR `XSDBOOLEAN`
          OR `FLAG`
          OR `XFLAG`
          OR `XFELD`
          OR `ABAP_BOOLEAN`
          OR `WDY_BOOLEAN`
          OR `BOOLE_D`
          OR `OS_BOOLEAN`.
        result = abap_true.
    ENDCASE.

  ENDMETHOD.

  METHOD conv_copy_ref_data.

    FIELD-SYMBOLS <from>   TYPE data.
    FIELD-SYMBOLS <result> TYPE data.

    IF rtti_check_ref_data( from ).
      ASSIGN from->* TO <from>.
      IF <from> IS NOT ASSIGNED.
        " unbound data reference - nothing to copy, return an initial reference
        RETURN.
      ENDIF.
    ELSE.
      ASSIGN from TO <from>.
    ENDIF.
    CREATE DATA result LIKE <from>.
    ASSIGN result->* TO <result>.

    <result> = <from>.

  ENDMETHOD.

  METHOD conv_get_xstring_by_data_uri.

    result = conv_get_file_by_data_uri( val )-content.

  ENDMETHOD.

  METHOD conv_get_file_by_data_uri.

    DATA lv_header TYPE string.
    DATA lv_data   TYPE string.

    DATA(lv_val) = CONV string( val ).
    IF lv_val NS `,`.
      " a bare base64 payload, without the `data:...;base64,` prefix - the
      " SPLIT put the whole value into the metadata half and the payload
      " decoded to an empty xstring without a word
      result-content = conv_decode_x_base64( lv_val ).
      RETURN.
    ENDIF.
    SPLIT lv_val AT `,` INTO lv_header lv_data.

    " data:[<mime type>][;charset=...][;base64] - the payload used to be
    " base64-decoded whatever the header said, so a percent-encoded one
    " (`data:text/plain,a%20b`) came out as garbage
    DATA(lv_base64) = abap_true.
    IF strlen( lv_header ) >= 5 AND to_lower( lv_header(5) ) = `data:`.
      lv_base64 = abap_false.
      SPLIT substring( val = lv_header
                       off = 5 ) AT `;` INTO TABLE DATA(lt_part).
      LOOP AT lt_part REFERENCE INTO DATA(lr_part).
        DATA(lv_part) = to_lower( c_trim( lr_part->* ) ).
        IF sy-tabix = 1.
          result-mime_type = lv_part.
        ELSEIF lv_part = `base64`.
          lv_base64 = abap_true.
        ENDIF.
      ENDLOOP.
    ENDIF.

    IF lv_base64 = abap_true.
      result-content = conv_decode_x_base64( lv_data ).
    ELSE.
      result-content = conv_get_xstring_by_percent( lv_data ).
    ENDIF.

    IF ( result-mime_type IS INITIAL OR result-mime_type = `application/octet-stream` )
        AND file_name IS NOT INITIAL.
      result-mime_type = file_get_mimetype( file_name ).
    ENDIF.

  ENDMETHOD.

  METHOD conv_get_xstring_by_percent.

    " the bytes as hex digits, converted in one step at the end - a byte
    " string has no expression that appends to it (see url_decode)
    DATA lv_hex TYPE string.
    DATA lv_run TYPE string.
    DATA lv_x   TYPE x LENGTH 1.

    DATA(lv_len) = strlen( val ).
    DATA(lv_pos) = 0.
    WHILE lv_pos < lv_len.
      DATA(lv_char) = substring( val = val
                                 off = lv_pos
                                 len = 1 ).
      DATA(lv_code) = ``.
      IF lv_char = `%` AND lv_pos + 2 < lv_len.
        lv_code = to_upper( substring( val = val
                                       off = lv_pos + 1
                                       len = 2 ) ).
      ENDIF.
      IF lv_code IS NOT INITIAL AND lv_code CO `0123456789ABCDEF`.
        IF lv_run IS NOT INITIAL.
          DATA(lv_run_x) = conv_get_xstring_by_string( lv_run ).
          lv_hex = |{ lv_hex }{ lv_run_x }|.
          CLEAR lv_run.
        ENDIF.
        lv_x = lv_code.
        lv_hex = |{ lv_hex }{ lv_x }|.
        lv_pos = lv_pos + 3.
        CONTINUE.
      ENDIF.
      lv_run = lv_run && lv_char.
      lv_pos = lv_pos + 1.
    ENDWHILE.
    IF lv_run IS NOT INITIAL.
      lv_run_x = conv_get_xstring_by_string( lv_run ).
      lv_hex = |{ lv_hex }{ lv_run_x }|.
    ENDIF.

    result = lv_hex.

  ENDMETHOD.

  METHOD c_trim.

    result = val.
    " spaces and tabs alternate at either end (`\t \tx`) - one pass of each
    " leaves the inner layer standing, so strip until nothing changes. No
    " fixed number of passes: ten left the eleventh layer of a padded value
    " standing. Every pass that changes something shortens the string, so
    " the loop ends
    DO.
      DATA(lv_before) = result.
      result = shift_left( shift_right( result ) ).
      result = shift_right( val = result
                            sub = cv_char_util_horizontal_tab ).
      result = shift_left( val = result
                           sub = cv_char_util_horizontal_tab ).
      IF result = lv_before.
        EXIT.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD c_trim_lower.

    result = to_lower( c_trim( val ) ).

  ENDMETHOD.

  METHOD c_trim_upper.

    result = to_upper( c_trim( val ) ).

  ENDMETHOD.

  METHOD filter_itab.

    " the same filter as itab_filter_by_t_range - a field whose range is
    " empty keeps every row there too
    itab_filter_by_t_range( EXPORTING val = filter
                            CHANGING  tab = val ).

  ENDMETHOD.

  METHOD filter_get_multi_by_data.

    LOOP AT rtti_get_t_attri_by_any( val ) REFERENCE INTO DATA(lr_comp).
      INSERT VALUE #( name = lr_comp->name ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD filter_get_token_range_mapping.

    result = VALUE #( (   n = `EQ`      v = `={LOW}` )
                      (   n = `LT`      v = `<{LOW}` )
                      (   n = `LE`      v = `<={LOW}` )
                      (   n = `GT`      v = `>{LOW}` )
                      (   n = `GE`      v = `>={LOW}` )
                      (   n = `CP`      v = `*{LOW}*` )
                      (   n = `BT`      v = `{LOW}...{HIGH}` )
                      (   n = `NB`      v = `!({LOW}...{HIGH})` )
                      (   n = `NE`      v = `!(={LOW})` )
                      (   n = `NP`      v = `!(*{LOW}*)` )
                      " no options of a range: the empty value (EQ an empty
                      " LOW) and the non-empty one (NE an empty LOW). The
                      " popups' range dialog offers them in its option list
                      " and maps them itself; filter_get_range_by_token
                      " reads the token `<leer>` as EQ ``
                      (   n = `!<leer>` v = `!(<leer>)` )
                      (   n = `<leer>`  v = `<leer>` ) ).

  ENDMETHOD.

  METHOD filter_get_token_t_by_range_t.

    DATA(lt_mapping) = filter_get_token_range_mapping( ).

    DATA lt_tab TYPE ty_t_range.

    itab_corresponding( EXPORTING val = val
                        CHANGING  tab = lt_tab ).

    " LOW / HIGH again from the source row, through data_get_string: the
    " move into the string fields above wrote a number the way a MOVE does
    " - sign behind it and padded (`5- `), so a select-option on an integer
    " field showed `=42 ` and `5-...10 `
    " UNASSIGN + IS ASSIGNED, not sy-subrc, in the loop (#1937)
    FIELD-SYMBOLS <lt_source> TYPE ANY TABLE.
    FIELD-SYMBOLS <ls_range>  TYPE ty_s_range.
    FIELD-SYMBOLS <lv_part>   TYPE any.
    ASSIGN val TO <lt_source>.
    IF <lt_source> IS ASSIGNED.
      DATA(lv_index) = 0.
      LOOP AT <lt_source> ASSIGNING FIELD-SYMBOL(<ls_source>).
        lv_index = lv_index + 1.
        UNASSIGN <ls_range>.
        ASSIGN lt_tab[ lv_index ] TO <ls_range>.
        IF <ls_range> IS NOT ASSIGNED.
          EXIT.
        ENDIF.
        UNASSIGN <lv_part>.
        ASSIGN COMPONENT `LOW` OF STRUCTURE <ls_source> TO <lv_part>.
        IF <lv_part> IS ASSIGNED.
          <ls_range>-low = data_get_string( <lv_part> ).
        ENDIF.
        UNASSIGN <lv_part>.
        ASSIGN COMPONENT `HIGH` OF STRUCTURE <ls_source> TO <lv_part>.
        IF <lv_part> IS ASSIGNED.
          <ls_range>-high = data_get_string( <lv_part> ).
        ENDIF.
      ENDLOOP.
    ENDIF.

    LOOP AT lt_tab REFERENCE INTO DATA(lr_row).

      " an option the mapping does not know - initial (a row appended with
      " sign and low only) or lower-case - used to raise a raw
      " CX_SY_ITAB_LINE_NOT_FOUND out of the whole call; it renders as the
      " equality token, which is what a range row without an option means
      DATA lv_option TYPE string.
      DATA lv_value  TYPE string.
      lv_option = to_upper( lr_row->option ).
      lv_value = VALUE #( lt_mapping[ n = lv_option ]-v OPTIONAL ). "#EC CI_SORTSEQ
      IF lv_value IS INITIAL.
        lv_value = lt_mapping[ n = `EQ` ]-v.            "#EC CI_SORTSEQ
      ENDIF.
      IF ( lv_option = `CP` OR lv_option = `NP` ) AND lr_row->low CA `*`.
        " LOW is a pattern already - wrapping it in the template's asterisks
        " would turn `abc*` into `*abc**`
        lv_value = COND #( WHEN lv_option = `CP` THEN lr_row->low
                           ELSE |!({ lr_row->low })| ).
      ELSE.
        lv_value = filter_token_fill( template = lv_value
                                      low      = lr_row->low
                                      high     = lr_row->high ).
      ENDIF.

      " an excluding row must not render like its including twin - negate the
      " token so the MultiInput shows the filter's real meaning
      IF to_upper( lr_row->sign ) = `E`.
        lv_value = |!({ lv_value })|.
      ENDIF.

      INSERT VALUE #( key      = lv_value
                      text     = lv_value
                      visible  = abap_true
                      editable = abap_true ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD itab_filter_by_val.
    " TRANSPILER NOTE: ABAP CS is always case-insensitive, so the two match
    " branches below differ deliberately: ignore_case = abap_true uses
    " to_upper + CS (JS: toLowerCase().includes(toLowerCase())), the default
    " uses find( ) for a genuinely case-sensitive match (JS: plain includes()).
    FIELD-SYMBOLS <row>   TYPE any.
    FIELD-SYMBOLS <field> TYPE any.
    FIELD-SYMBOLS <kept>  TYPE STANDARD TABLE.
    " the components that hold text: by position without a field list, by
    " name with one
    DATA lt_index TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    DATA lt_name  TYPE string_table.
    DATA lv_whole_row TYPE abap_bool.
    DATA lr_kept TYPE REF TO data.

    DATA(lv_search) = COND string( WHEN ignore_case = abap_true
                                   THEN to_upper( val )
                                   ELSE val ).
    " an empty search is no filter: every row stays. Said here rather than
    " left to the match below - whether find( ) or CS reports a hit for an
    " empty substring is not something to build on, and a row with nothing
    " printable in it (only a table of children, only a reference) matched
    " nothing and was deleted
    IF lv_search IS INITIAL.
      RETURN.
    ENDIF.

    " Which component holds text is a property of the line type: decided
    " once, on the first row, instead of describing every cell of every
    " row - this runs on every search keystroke over the whole table. A
    " table, a deep structure or a reference cannot go into a string
    " template - such a component holds no text to match
    ASSIGN tab[ 1 ] TO <row>.
    IF <row> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    IF fields IS INITIAL.
      DATA(lv_index) = 1.
      DO.
        ASSIGN COMPONENT lv_index OF STRUCTURE <row> TO <field>.
        IF sy-subrc <> 0.
          EXIT.
        ENDIF.
        IF rtti_check_printable( <field> ) = abap_true.
          INSERT lv_index INTO TABLE lt_index.
        ENDIF.
        lv_index = lv_index + 1.
      ENDDO.
      " elementary line type (e.g. string_table) has no components -
      " match against the whole line instead of deleting every row
      IF lv_index = 1.
        lv_whole_row = rtti_check_printable( <row> ).
      ENDIF.
    ELSE.
      DATA(lv_known) = abap_false.
      LOOP AT fields REFERENCE INTO DATA(lr_field).
        " a component name is upper case, whatever the caller wrote
        DATA(lv_name) = to_upper( lr_field->* ).
        ASSIGN COMPONENT lv_name OF STRUCTURE <row> TO <field>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        lv_known = abap_true.
        IF rtti_check_printable( <field> ) = abap_true.
          INSERT lv_name INTO TABLE lt_name.
        ENDIF.
      ENDLOOP.
      " none of the names is a component: a filter on nothing, as in
      " itab_filter_by_t_range - a mistyped name must not empty the table
      IF lv_known = abap_false.
        RETURN.
      ENDIF.
    ENDIF.

    " the matching rows go into a copy - a DELETE ... INDEX per dropped row
    " shifted the rest of the table every time
    CREATE DATA lr_kept LIKE tab.
    ASSIGN lr_kept->* TO <kept>.

    LOOP AT tab ASSIGNING <row>.

      DATA(lv_check_found) = abap_false.
      IF lv_whole_row = abap_true.
        lv_check_found = itab_filter_check_text( text        = |{ <row> }|
                                                 search      = lv_search
                                                 ignore_case = ignore_case ).
      ENDIF.
      LOOP AT lt_index REFERENCE INTO DATA(lr_index).
        ASSIGN COMPONENT lr_index->* OF STRUCTURE <row> TO <field>.
        IF itab_filter_check_text( text        = |{ <field> }|
                                   search      = lv_search
                                   ignore_case = ignore_case ) = abap_true.
          lv_check_found = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.
      LOOP AT lt_name REFERENCE INTO DATA(lr_name).
        ASSIGN COMPONENT lr_name->* OF STRUCTURE <row> TO <field>.
        IF itab_filter_check_text( text        = |{ <field> }|
                                   search      = lv_search
                                   ignore_case = ignore_case ) = abap_true.
          lv_check_found = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.

      IF lv_check_found = abap_true.
        INSERT <row> INTO TABLE <kept>.
      ENDIF.

    ENDLOOP.

    IF lines( <kept> ) <> lines( tab ).
      tab = <kept>.
    ENDIF.

  ENDMETHOD.

  METHOD itab_get_csv_by_itab.
    FIELD-SYMBOLS <tab>   TYPE table.
    FIELD-SYMBOLS <row>   TYPE any.
    FIELD-SYMBOLS <field> TYPE any.
    DATA lt_lines TYPE string_table.
    DATA lt_cells TYPE string_table.
    " the component per column, empty for a column without text
    DATA lt_names TYPE string_table.

    IF cl_abap_typedescr=>describe_by_data( val )->kind <> cl_abap_typedescr=>kind_table.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `ITAB_GET_CSV_BY_ITAB: val is no table`.
    ENDIF.
    ASSIGN val TO <tab>.
    DATA(tab) = CAST cl_abap_tabledescr( cl_abap_typedescr=>describe_by_data( <tab> ) ).

    " a table of elementary lines (string_table) has no components: one
    " column TABLE_LINE, as conv_get_xlsx_by_itab writes it - the cast to a
    " structure descriptor was a runtime error
    IF tab->get_table_line_type( )->kind = cl_abap_typedescr=>kind_elem.
      INSERT csv_escape_cell( val       = `TABLE_LINE`
                              separator = separator ) INTO TABLE lt_lines.
      LOOP AT <tab> ASSIGNING <row>.
        INSERT csv_escape_cell( val       = |{ <row> }|
                                separator = separator ) INTO TABLE lt_lines.
      ENDLOOP.
      result = concat_lines_of( table = lt_lines
                                sep   = cv_char_util_cr_lf ).
      RETURN.
    ENDIF.

    " a table of tables or of references has no cells: the cast below was
    " CX_SY_MOVE_CAST_ERROR, which this method declares nowhere
    IF tab->get_table_line_type( )->kind <> cl_abap_typedescr=>kind_struct.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `ITAB_GET_CSV_BY_ITAB: a table of tables or references has no cells`.
    ENDIF.
    DATA(struc) = CAST cl_abap_structdescr( tab->get_table_line_type( ) ).

    " the included view, not get_components( ): an include (a DDIC
    " table's .INCLUDE, an append, INCLUDE TYPE) is ONE nameless component
    " there, so the header had an empty cell where the rows had one cell
    " per field of the include, and every column behind it shifted. The
    " kind is a property of the line type - decided here once per column,
    " not described again for every cell. A table, a structure or a
    " reference has no text - in a string template it is a runtime error,
    " so its cell stays empty
    LOOP AT struc->get_included_view( ) REFERENCE INTO DATA(lr_comp).
      INSERT csv_escape_cell( val       = lr_comp->name
                              separator = separator ) INTO TABLE lt_cells.
      INSERT COND string( WHEN lr_comp->type->kind = cl_abap_typedescr=>kind_elem
                          THEN lr_comp->name ) INTO TABLE lt_names.
    ENDLOOP.
    INSERT concat_lines_of( table = lt_cells
                            sep   = separator ) INTO TABLE lt_lines.

    LOOP AT <tab> ASSIGNING <row>.

      CLEAR lt_cells.
      LOOP AT lt_names REFERENCE INTO DATA(lr_name).
        IF lr_name->* IS INITIAL.
          INSERT `` INTO TABLE lt_cells.
          CONTINUE.
        ENDIF.
        ASSIGN COMPONENT lr_name->* OF STRUCTURE <row> TO <field>.
        " the value as it is - a separator, a quote or a line break inside
        " it is quoted, not replaced
        INSERT csv_escape_cell( val       = |{ <field> }|
                                separator = separator ) INTO TABLE lt_cells.
      ENDLOOP.
      INSERT concat_lines_of( table = lt_cells
                              sep   = separator ) INTO TABLE lt_lines.
    ENDLOOP.

    result = concat_lines_of( table = lt_lines
                              sep   = cv_char_util_cr_lf ).
  ENDMETHOD.

  METHOD itab_get_itab_by_csv.
    DATA lt_comp TYPE cl_abap_structdescr=>component_table.
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    DATA lr_row TYPE REF TO data.
    DATA lt_names TYPE string_table.
    FIELD-SYMBOLS <field> TYPE any.

    DATA(lt_rows) = csv_split_rows( val       = csv_strip_bom( val )
                                    separator = separator ).
    " no row, no header to build a table from
    IF lt_rows IS INITIAL.
      RETURN.
    ENDIF.

    DATA(lt_cols) = lt_rows[ 1 ].
    " a header written with a separator behind the last column
    DATA(lv_last) = lines( lt_cols ).
    IF lv_last > 1 AND lt_cols[ lv_last ] IS INITIAL.
      DELETE lt_cols INDEX lv_last.
    ENDIF.

    LOOP AT lt_cols REFERENCE INTO DATA(lr_col).
      DATA(lv_tabix) = sy-tabix.

      DATA(lv_name) = csv_get_column_name( val   = lr_col->*
                                           index = lv_tabix ).
      " a name the header carries twice - and the fallback name may be
      " taken too (`A;COL3;A`), which made the structure creation below
      " raise CX_SY_STRUCT_COMP_NAME out of the method
      IF line_exists( lt_names[ table_line = lv_name ] ).
        lv_name = |COL{ lv_tabix }|.
        " DO with an EXIT, not WHILE line_exists( ): the 7.02 downport
        " evaluates a WHILE condition with a table expression once, in
        " front of the loop, and the loop never ended
        DATA(lv_suffix) = 1.
        DO.
          IF NOT line_exists( lt_names[ table_line = lv_name ] ).
            EXIT.
          ENDIF.
          lv_suffix = lv_suffix + 1.
          lv_name = |COL{ lv_tabix }_{ lv_suffix }|.
        ENDDO.
      ENDIF.
      INSERT lv_name INTO TABLE lt_names.

      " a string per column - a fixed length cut every longer value
      INSERT VALUE #( name = lv_name
                      type = cl_abap_elemdescr=>get_string( ) ) INTO TABLE lt_comp.
    ENDLOOP.

    DATA(struc) = cl_abap_structdescr=>create( lt_comp ).
    DATA(data) = CAST cl_abap_datadescr( struc ).
    DATA(o_table_desc) = cl_abap_tabledescr=>create( p_line_type  = data
                                                     p_table_kind = cl_abap_tabledescr=>tablekind_std
                                                     p_unique     = abap_false ).

    CREATE DATA result TYPE HANDLE o_table_desc.
    ASSIGN result->* TO <tab>.

    LOOP AT lt_rows REFERENCE INTO DATA(lr_rows) FROM 2.

      CREATE DATA lr_row TYPE HANDLE struc.
      ASSIGN lr_row->* TO FIELD-SYMBOL(<row>).

      DATA(lv_index) = 0.
      LOOP AT lr_rows->* REFERENCE INTO lr_col.
        lv_index = lv_index + 1.
        UNASSIGN <field>.
        ASSIGN COMPONENT lv_index OF STRUCTURE <row> TO <field>.
        IF <field> IS NOT ASSIGNED.
          EXIT.
        ENDIF.
        <field> = lr_col->*.
      ENDLOOP.

      INSERT <row> INTO TABLE <tab>.
    ENDLOOP.
  ENDMETHOD.

  METHOD json_parse.
    TRY.

        z2ui5_cl_utk_ajs=>parse( iv_json           = val
                                      ii_custom_mapping = json_get_mapping( name_case )
            )->to_abap( EXPORTING iv_corresponding = abap_true
                        IMPORTING ev_container     = data ).

      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.
  ENDMETHOD.

  METHOD json_stringify.
    TRY.

        DATA(li_ajson) = CAST z2ui5_if_utk_ajs( z2ui5_cl_utk_ajs=>create_empty(
                                                         ii_custom_mapping = json_get_mapping( name_case ) ) ).
        result = li_ajson->set( iv_path = `/`
                                iv_val  = any )->stringify( ).

      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.
  ENDMETHOD.

  METHOD rtti_describe_by_name.

    " TYPE_NOT_FOUND is a classic exception: called functionally, an unknown
    " name ends the program - no CATCH sees it
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = to_upper( val )
                                         RECEIVING  p_descr_ref    = result
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0 OR result IS NOT BOUND.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |Type { val } not found|.
    ENDIF.

  ENDMETHOD.

  METHOD rtti_check_class_exists.

    " cached per name - see gt_class_exists at the declaration
    DATA lv_name TYPE string.
    lv_name = to_upper( val ).

    ASSIGN gt_class_exists[ name = lv_name ] TO FIELD-SYMBOL(<ls_hit>).
    IF <ls_hit> IS ASSIGNED.
      result = <ls_hit>-exists.
      RETURN.
    ENDIF.

    TRY.
        " the cached spelling, not the caller's: the answer is stored under
        " the upper-case name, so the question has to be asked in it too -
        " otherwise the first caller's spelling decides every later answer
        " describe_by_name knows every type - a DDIC table, a structure, a
        " data element of that name is no class
        DATA lo_type TYPE REF TO cl_abap_typedescr.
        cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = lv_name
                                             RECEIVING  p_descr_ref    = lo_type
                                             EXCEPTIONS type_not_found = 1 ).
        IF sy-subrc = 0 AND lo_type IS BOUND.
          result = xsdbool( lo_type->kind = cl_abap_typedescr=>kind_class ).
        ENDIF.

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    INSERT VALUE #( name   = lv_name
                    exists = result ) INTO TABLE gt_class_exists.

  ENDMETHOD.

  METHOD rtti_check_ref_data.

    TRY.
        " a kind comparison, not a CAST probe: the cast raised
        " CX_SY_MOVE_CAST_ERROR for every NON-reference value, and the
        " non-reference is the COMMON case on this path (every value routed
        " through conv_copy_ref_data asks) - deciding a type question by
        " exception is orders of magnitude more expensive than comparing.
        " cl_abap_refdescr covers data and object references alike, and so
        " does kind_ref
        DATA(lo_typdescr) = cl_abap_typedescr=>describe_by_data( val ).
        IF lo_typdescr->kind <> cl_abap_typedescr=>kind_ref.
          RETURN.
        ENDIF.
        " kind_ref covers object references too, and the one caller that
        " dereferences on a true answer (conv_copy_ref_data: `from->*`)
        " cannot do that to an object reference. Only a reference to DATA
        " answers true
        DATA(lo_referenced) = CAST cl_abap_refdescr( lo_typdescr )->get_referenced_type( ).
        result = xsdbool( lo_referenced->kind <> cl_abap_typedescr=>kind_class
                      AND lo_referenced->kind <> cl_abap_typedescr=>kind_intf ).
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_classname_by_ref.

    " an unbound reference has no class - answer with an empty name instead
    " of letting the RTTI call fail. Callers ask this while rendering (error
    " context, response header), where a half-built object graph is normal
    IF val IS NOT BOUND.
      RETURN.
    ENDIF.

    result = substring_after( val = cl_abap_classdescr=>get_class_name( val )
                              sub = `\CLASS=` ).

  ENDMETHOD.

  METHOD rtti_get_type_kind.

    result = cl_abap_datadescr=>get_data_type_kind( val ).

  ENDMETHOD.

  METHOD rtti_get_type_name.
    TRY.

        DATA(lo_descr) = cl_abap_elemdescr=>describe_by_data( val ).
        DATA(lo_ele) = CAST cl_abap_elemdescr( lo_descr ).
        result = lo_ele->get_relative_name( ).

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD rtti_get_t_attri_by_include.

    " `type` IS the include's descriptor - the component the caller took it
    " from (as_include = abap_true) carries the structure descriptor, and
    " RTTI descriptors are singletons. It used to be re-described by name,
    " an RTTI lookup per include on the binding path that could only hand
    " back the object already in hand - or fail for a local include type
    " whose absolute name does not resolve, where the direct cast cannot
    DATA sdescr TYPE REF TO cl_abap_structdescr.
    TRY.
        sdescr ?= type.
      CATCH cx_sy_move_cast_error INTO DATA(lx_cast).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |Include type '{ type->absolute_name }' is not a structure|
            previous = lx_cast.
    ENDTRY.
    result = expand_components( val   = sdescr->get_components( )
                                depth = depth ).

  ENDMETHOD.

  METHOD expand_components.

    " see the declaration: bounded so a cyclic include chain surfaces as a
    " readable error instead of a stack-overflow dump. 16 nested include
    " levels is far beyond any real DDIC structure
    IF depth > 16.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `RTTI_INCLUDE_RECURSION - include expansion exceeded 16 levels (cyclic include?)`.
    ENDIF.

    LOOP AT val REFERENCE INTO DATA(lr_comp).
      IF lr_comp->as_include = abap_true.
        " INCLUDE ... RENAMING WITH SUFFIX: the structure's components are
        " named <component><suffix>, and every nested level adds its own -
        " the bare include names do not exist on the structure, so a
        " binding path or ASSIGN COMPONENT built from them fails
        DATA(lt_include) = rtti_get_t_attri_by_include( type  = lr_comp->type
                                                        depth = depth + 1 ).
        IF lr_comp->suffix IS NOT INITIAL.
          LOOP AT lt_include REFERENCE INTO DATA(lr_include).
            lr_include->name = lr_include->name && lr_comp->suffix.
          ENDLOOP.
        ENDIF.
        INSERT LINES OF lt_include INTO TABLE result.
      ELSE.
        INSERT lr_comp->* INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_get_t_attri_by_oref.

    DATA lo_descr TYPE REF TO cl_abap_typedescr.

    " describe_by_object_ref raises the classic exception REFERENCE_IS_INITIAL
    " for an initial reference - called functionally that is a runtime error no
    " CATCH reaches
    cl_abap_objectdescr=>describe_by_object_ref( EXPORTING  p_object_ref         = val
                                                 RECEIVING p_descr_ref           = lo_descr
                                                 EXCEPTIONS reference_is_initial = 1
                                                            OTHERS               = 2 ).
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `RTTI_REFERENCE_IS_INITIAL`.
    ENDIF.
    result = CAST cl_abap_classdescr( lo_descr )->attributes.

  ENDMETHOD.

  METHOD rtti_get_t_attri_by_any.

    DATA lo_struct        TYPE REF TO cl_abap_structdescr.
    DATA lo_type          TYPE REF TO cl_abap_typedescr.
    " declared, not CONV string( ) - see error_get_attributes
    DATA lv_absolute_name TYPE string.

    " describe_by_data never fails for a data object, and the reference case
    " is the one branch. The fallback chain that used to sit here - a second
    " describe_by_data_ref, then describe_by_name( val ) - could rescue no
    " input: the first only re-raised what the branch above had raised, and
    " a data object is no type name
    lo_type = cl_abap_typedescr=>describe_by_data( val ).
    IF lo_type->kind = cl_abap_typedescr=>kind_ref.
      " REFERENCE_IS_INITIAL - see rtti_get_t_attri_by_oref
      cl_abap_typedescr=>describe_by_data_ref( EXPORTING  p_data_ref           = val
                                               RECEIVING p_descr_ref           = lo_type
                                               EXCEPTIONS reference_is_initial = 1
                                                          OTHERS               = 2 ).
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = `RTTI_REFERENCE_IS_INITIAL`.
      ENDIF.
    ENDIF.

    " a scalar, a table of scalars and a reference to one have no
    " components: the failing cast leaves as the exception of this catalog,
    " not as CX_SY_MOVE_CAST_ERROR
    TRY.
        CASE lo_type->kind.
          WHEN cl_abap_typedescr=>kind_struct.
            lo_struct = CAST #( lo_type ).
          WHEN cl_abap_typedescr=>kind_table.
            lo_struct = CAST #( CAST cl_abap_tabledescr( lo_type )->get_table_line_type( ) ).
          WHEN OTHERS.
            lo_struct ?= lo_type.
        ENDCASE.
      CATCH cx_sy_move_cast_error INTO DATA(lx_cast).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = `RTTI_GET_T_ATTRI_BY_ANY: val is no structure and no table of structures`
            previous = lx_cast.
    ENDTRY.

    " descriptor instances are singletons per type, so the identity check
    " guards against absolute names reused by other (local/anonymous) types
    lv_absolute_name = lo_struct->absolute_name.
    ASSIGN mt_attri_cache[ absolute_name = lv_absolute_name ] TO FIELD-SYMBOL(<ls_attri_cache>).
    IF <ls_attri_cache> IS ASSIGNED AND <ls_attri_cache>-o_struct = lo_struct.
      result = <ls_attri_cache>-t_attri.
      RETURN.
    ENDIF.

    result = expand_components( lo_struct->get_components( ) ).

    IF <ls_attri_cache> IS ASSIGNED.
      <ls_attri_cache>-o_struct = lo_struct.
      <ls_attri_cache>-t_attri  = result.
    ELSE.
      INSERT VALUE #( absolute_name = lv_absolute_name
                      o_struct      = lo_struct
                      t_attri       = result ) INTO TABLE mt_attri_cache.
    ENDIF.

  ENDMETHOD.

  METHOD rtti_get_t_ddic_fixed_values.

    IF rollname IS INITIAL.
      RETURN.
    ENDIF.

    TRY.

        " upper case, as rtti_describe_by_name and rtti_check_class_exists ask
        cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = to_upper( rollname )
                                             RECEIVING  p_descr_ref    = DATA(typedescr)
                                             EXCEPTIONS type_not_found = 1
                                                        OTHERS         = 2 ).
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.

        DATA(elemdescr) = CAST cl_abap_elemdescr( typedescr ).

        result = rtti_get_t_fixvalues( elemdescr = elemdescr
                                       langu     = langu ).

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD conv_exit.

    DATA lv_message TYPE string.
    DATA lx_error   TYPE REF TO cx_root.

    DATA(conex) = COND string( WHEN output = abap_true
                               THEN |CONVERSION_EXIT_{ convexit }_OUTPUT|
                               ELSE |CONVERSION_EXIT_{ convexit }_INPUT| ).

    TRY.
        " CUNIT reads the unit in a language; the others take no such parameter
        IF from IS SUPPLIED AND convexit = `CUNIT`.
          CALL FUNCTION conex
            EXPORTING
              input    = from
              language = sy-langu
            IMPORTING
              output   = value
            EXCEPTIONS
              " a plain MESSAGE TYPE E of the exit ends the request without it
              error_message = 98
              OTHERS        = 99.
        ELSEIF from IS SUPPLIED.
          CALL FUNCTION conex
            EXPORTING
              input  = from
            IMPORTING
              output = value
            EXCEPTIONS
              error_message = 98
              OTHERS        = 99.
        ELSEIF convexit = `CUNIT`.
          CALL FUNCTION conex
            EXPORTING
              input    = value
              language = sy-langu
            IMPORTING
              output   = value
            EXCEPTIONS
              error_message = 98
              OTHERS        = 99.
        ELSE.
          CALL FUNCTION conex
            EXPORTING
              input  = value
            IMPORTING
              output = value
            EXCEPTIONS
              error_message = 98
              OTHERS        = 99.
        ENDIF.

      CATCH cx_root INTO lx_error.
        " no such exit, or a parameter it does not accept
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = lx_error.
    ENDTRY.

    IF sy-subrc <> 0.
      " the exit raised its exception with MESSAGE ... RAISING, or sent a
      " plain MESSAGE TYPE E (error_message) - both leave it in sy-msg*
      IF sy-msgid IS NOT INITIAL.
        MESSAGE ID sy-msgid TYPE `E` NUMBER sy-msgno
                WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 INTO lv_message.
      ELSE.
        lv_message = |{ conex } failed|.
      ENDIF.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = lv_message.
    ENDIF.

  ENDMETHOD.

  METHOD time_get_timestamp.
    GET TIME STAMP FIELD result.
  ENDMETHOD.

  METHOD time_get_timestampl.
    GET TIME STAMP FIELD result.
  ENDMETHOD.

  METHOD unassign_data.

    FIELD-SYMBOLS <unassign> TYPE any.

    " IS ASSIGNED, not sy-subrc: on some runtimes ASSIGN ref->* of an
    " unbound reference leaves sy-subrc untouched, so a stale value from an
    " earlier statement decided the answer - a stale 4 read as "not
    " assigned" and a stale 0 let the initial field symbol through. The
    " symbol is declared fresh in this method and assigned exactly once, so
    " no UNASSIGN is needed before the test
    ASSIGN val->* TO <unassign>.
    IF <unassign> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    result = <unassign>.

  ENDMETHOD.

  METHOD url_param_get.

    DATA(lt_params) = url_param_get_tab( url ).
    DATA(lv_val) = c_trim_lower( val ).
    result = VALUE #( lt_params[ n = lv_val ]-v OPTIONAL ).

  ENDMETHOD.

  METHOD url_param_get_tab.

    " a full URL or a request URI carries a path before its query: cut at
    " the FIRST `?` only. A later `?` is a legal, unencoded character of a
    " value (`title=why?`) - cutting there dropped every parameter before
    " it, app_start included, and the shell fell back to the start page
    " declared, not inline: DATA( ) from a generic CLIKE parameter is
    " "fixed type STRING used for generic type CLIKE" in the extended check
    DATA lv_search TYPE string.
    lv_search = val.
    DATA(lv_has_query) = xsdbool( lv_search CS `?` ).
    IF lv_has_query = abap_true.
      lv_search = substring_after( val = lv_search
                                   sub = `?` ).
    ENDIF.
    " the fragment behind the query is no part of it (RFC 3986) - it stayed
    " in the value of the last parameter. Cut behind the `?`, not in front:
    " a launchpad intent (`#Object-action?p=v`) carries its query in the hash
    IF lv_search CS `#`.
      lv_search = substring_before( val = lv_search
                                    sub = `#` ).
    ENDIF.
    " without a `?` the text is a bare query - or a URL that has none. A
    " slash in front of the first `=` or `&` tells the two apart: the name
    " of a parameter has none. Read as a query, `http://host/path` was one
    " parameter of that name, and url_param_set answered
    " `http://host/path=&a=1`
    IF lv_has_query = abap_false.
      DATA(lv_name_end) = find_any_of( val = lv_search
                                       sub = `=&` ).
      IF lv_name_end < 0.
        lv_name_end = strlen( lv_search ).
      ENDIF.
      IF substring( val = lv_search
                    len = lv_name_end ) CS `/`.
        RETURN.
      ENDIF.
    ENDIF.

    " The FLP packs the target's own parameters into ONE value,
    " sap-startup-params, with its `=` and `&` percent-encoded. Prepend &
    " before searching so it is also unwrapped when it is the first/only
    " query parameter (typical FLP target mapping). Only THAT value is
    " decoded: decoding the whole query first tore every legitimately
    " encoded `&` or `=` in any other value apart (`a=x%26y` became the
    " two parameters a=x and y=), and app_get_url wrote the damage back
    " into every generated link
    DATA(lv_startup) = substring_after( val = |&{ lv_search }|
                                        sub = `&sap-startup-params=` ).
    IF lv_startup IS NOT INITIAL.
      " what stands BEFORE the wrapper is as much a parameter as what follows
      " it: `?app_start=x&sap-startup-params=...` used to lose app_start, and
      " a `sap-client` in front of the wrapper was gone from every link
      " app_get_url rebuilt from this table. lv_before keeps the prepended
      " `&`, so the empty first segment it produces below is skipped like a
      " trailing one
      DATA(lv_before) = substring_before( val = |&{ lv_search }|
                                          sub = `&sap-startup-params=` ).
      SPLIT lv_startup AT `&` INTO DATA(lv_packed) DATA(lv_rest).
      lv_packed = replace( val  = lv_packed
                           sub  = `%3D`
                           with = `=`
                           occ  = 0 ).
      " RFC 3986 allows lowercase hex digits in percent-encodings, so decode
      " %3d the same way as %3D (%26 contains no letters and needs no twin)
      lv_packed = replace( val  = lv_packed
                           sub  = `%3d`
                           with = `=`
                           occ  = 0 ).
      lv_packed = replace( val  = lv_packed
                           sub  = `%26`
                           with = `&`
                           occ  = 0 ).
      lv_search = lv_packed.
      IF lv_rest IS NOT INITIAL.
        lv_search = |{ lv_packed }&{ lv_rest }|.
      ENDIF.
      IF lv_before IS NOT INITIAL.
        lv_search = |{ lv_before }&{ lv_search }|.
      ENDIF.
    ENDIF.

    SPLIT lv_search AT `&` INTO TABLE DATA(lt_param).

    LOOP AT lt_param REFERENCE INTO DATA(lr_param).
      SPLIT lr_param->* AT `=` INTO DATA(lv_name) DATA(lv_value).
      " an empty segment (empty search string, trailing &) would otherwise
      " produce a phantom nameless parameter that url_param_create_url
      " writes back out as a stray `=&`
      IF lv_name IS INITIAL.
        CONTINUE.
      ENDIF.
      " normalize the name so lookups are case-insensitive on every input
      " shape (with or without a leading path/question mark) - the value
      " keeps its original case
      INSERT VALUE #( n = c_trim_lower( lv_name )
                      v = lv_value ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD xml_parse.

    IF xml IS INITIAL.
      CLEAR any.
      RETURN.
    ENDIF.

    " a broken document, or one written for a type that has changed since,
    " raises a static transformation error - out of a method without RAISING
    " it reached the caller as CX_SY_NO_HANDLER, which no CATCH of this
    " repository's one exception class sees
    TRY.
        CALL TRANSFORMATION id
             SOURCE XML xml
             RESULT data = any.
      CATCH cx_transformation_error INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING val      = `XML_PARSE_ERROR - the XML does not fit the target`
                    previous = x.
    ENDTRY.

  ENDMETHOD.

  METHOD xml_srtti_parse.

    " the one combined document holds both elements, so it is the pair
    " parse with the same document on both sides - one copy of the
    " GET_RTTI / cast / CREATE DATA TYPE HANDLE sequence instead of two
    " that drift apart. Only a draft written before the split still comes
    " here (z2ui5_cl_ui5_srv_model=>attri_srtti_parse)
    result = xml_srtti_parse_pair( iv_type = rtti_data
                                   iv_data = rtti_data ).

  ENDMETHOD.

  METHOD xml_srtti_stringify.

    IF rtti_check_class_exists( `ZCL_SRTTI_TYPEDESCR` ) = abap_true.

      DATA srtti TYPE REF TO object.
      DATA(lv_classname) = `ZCL_SRTTI_TYPEDESCR`.
      " as the branch below: an error of the dynamic call or of the
      " transformation left this method, which declares none, unwrapped
      TRY.
          CALL METHOD (lv_classname)=>(`CREATE_BY_DATA_OBJECT`)
            EXPORTING
              data_object = data
            RECEIVING
              srtti       = srtti.
          CALL TRANSFORMATION id SOURCE srtti = srtti dobj = data RESULT XML result.
        CATCH cx_root INTO DATA(lx_installed).
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val      = `UNSUPPORTED_FEATURE`
              previous = lx_installed.
      ENDTRY.

    ELSE.

      TRY.
          CALL METHOD z2ui5_cl_utk_srt_type=>(`CREATE_BY_DATA_OBJECT`)
            EXPORTING
              data_object = data
            RECEIVING
              srtti       = srtti.
          CALL TRANSFORMATION id SOURCE srtti = srtti dobj = data RESULT XML result.

        CATCH cx_root INTO DATA(lx_srtti).

          " keep the root cause - a transformation error on the caller's own
          " data must not be masked behind a bare UNSUPPORTED_FEATURE
          DATA(lv_text) = `UNSUPPORTED_FEATURE`.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val      = lv_text
              previous = lx_srtti.

      ENDTRY.
    ENDIF.

  ENDMETHOD.

  METHOD xml_stringify.

    CALL TRANSFORMATION id
         SOURCE data = any
         RESULT XML result
         OPTIONS data_refs = `heap-or-create`.

  ENDMETHOD.

  METHOD rtti_get_t_attri_by_table_name.

    DATA lo_obj    TYPE REF TO cl_abap_typedescr.
    DATA lo_struct TYPE REF TO cl_abap_structdescr.
    DATA lv_name   TYPE string.

    IF table_name IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `TABLE_NAME_INITIAL_ERROR`.
    ENDIF.

    " upper case, as rtti_describe_by_name and rtti_check_class_exists ask
    lv_name = table_name.
    lv_name = to_upper( lv_name ).
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = lv_name
                                         RECEIVING  p_descr_ref    = lo_obj
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0.
      " an unknown name has no columns - the result stays empty, as it always
      " did (the former TABLE_NOT_FOUND raise sat inside its own CATCH cx_root)
      RETURN.
    ENDIF.

    " one describe: a structure (DDIC table, structure, view) or a table
    " type, whose line type is the structure. Anything else has no columns
    TRY.
        CASE lo_obj->kind.
          WHEN cl_abap_typedescr=>kind_struct.
            lo_struct = CAST #( lo_obj ).
          WHEN cl_abap_typedescr=>kind_table.
            lo_struct = CAST #( CAST cl_abap_tabledescr( lo_obj )->get_table_line_type( ) ).
          WHEN OTHERS.
            RETURN.
        ENDCASE.
      CATCH cx_sy_move_cast_error.
        RETURN.
    ENDTRY.

    " expand_components also applies the RENAMING WITH SUFFIX of an include
    result = expand_components( lo_struct->get_components( ) ).

  ENDMETHOD.

  METHOD itab_corresponding.

    FIELD-SYMBOLS <row_in>  TYPE any.
    FIELD-SYMBOLS <row_out> TYPE any.

    LOOP AT val ASSIGNING <row_in>.
      INSERT INITIAL LINE INTO TABLE tab ASSIGNING <row_out>.
      MOVE-CORRESPONDING <row_in> TO <row_out>.
    ENDLOOP.

  ENDMETHOD.

  METHOD itab_get_by_struc.

    DATA(lt_attri) = rtti_get_t_attri_by_any( val ).
    LOOP AT lt_attri REFERENCE INTO DATA(lr_attri).

      ASSIGN COMPONENT lr_attri->name OF STRUCTURE val TO FIELD-SYMBOL(<component>).
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      CASE rtti_get_type_kind( <component> ).

        " skip components that cannot be moved into the string value: tables,
        " nested structures and references would raise an unhandled move
        " error at runtime
        WHEN cl_abap_typedescr=>typekind_table OR
             cl_abap_typedescr=>typekind_struct1 OR
             cl_abap_typedescr=>typekind_struct2 OR
             cl_abap_typedescr=>typekind_dref OR
             cl_abap_typedescr=>typekind_oref.

        WHEN OTHERS.
          " through data_get_string, not a plain MOVE: that writes the sign
          " BEHIND a number, so -5 read `5-` and a packed -12.50 `12.50-`
          INSERT VALUE #(
            n = lr_attri->name
            v = data_get_string( <component> )
            ) INTO TABLE result.
      ENDCASE.

    ENDLOOP.

  ENDMETHOD.

  METHOD itab_filter_by_t_range.

    DATA ref TYPE REF TO data.

    LOOP AT tab REFERENCE INTO ref.
      FIELD-SYMBOLS <field> TYPE any.
      LOOP AT val INTO DATA(ls_filter).

        IF ls_filter-t_range IS INITIAL.
          CONTINUE.
        ENDIF.

        " in upper case: filter_get_multi_by_sql_where hands the name over as
        " the statement wrote it, and a dynamic component is not found in
        " lower case - the filter was not applied and every row stayed
        DATA(lv_name) = to_upper( ls_filter-name ).
        UNASSIGN <field>.
        ASSIGN ref->(lv_name) TO <field>.
        IF <field> IS NOT ASSIGNED.
          CONTINUE.
        ENDIF.
        IF <field> NOT IN ls_filter-t_range.
          DELETE tab.
          EXIT.
        ENDIF.

      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD filter_get_sql_where.

    LOOP AT val INTO DATA(ls_filter).

      IF ls_filter-t_range IS INITIAL.
        CONTINUE.
      ENDIF.

      " the select-options are bound to the view, so the name comes back from
      " the browser - only a plain field name goes into the WHERE clause, never
      " a condition or a subquery on another table
      " a character set instead of a regex: PCRE is not on 7.02, POSIX not
      " on ABAP Cloud
      IF ls_filter-name IS INITIAL
          OR ls_filter-name CN `ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_/`.
        CONTINUE.
      ENDIF.

      " select-option semantics: a row matches one of the including ranges
      " and none of the excluding ones. An excluding range arrives here
      " already negated (filter_get_sql_cond_by_range), so the includes are
      " joined with OR and the excludes with AND - OR-ing them too let
      " every row through that missed a single exclude
      DATA(lv_include) = ``.
      DATA(lv_exclude) = ``.
      LOOP AT ls_filter-t_range INTO DATA(ls_range).
        DATA(lv_cond) = filter_get_sql_cond_by_range( fieldname = ls_filter-name
                                                      range     = ls_range ).
        IF lv_cond IS INITIAL.
          CONTINUE.
        ENDIF.
        " a NULL is no empty value in SQL: A = '' misses the rows a join or a
        " field added later left without one. An excluding row needs nothing -
        " A <> '' is not true for a NULL either
        IF with_null = abap_true
            AND to_upper( ls_range-sign ) <> `E`
            AND ( to_upper( ls_range-option ) = `EQ` OR ls_range-option IS INITIAL )
            AND ls_range-low IS INITIAL.
          lv_cond = |( { lv_cond } OR { ls_filter-name } IS NULL )|.
        ENDIF.
        IF to_upper( ls_range-sign ) = `E`.
          lv_exclude = COND #( WHEN lv_exclude IS INITIAL THEN lv_cond
                               ELSE |{ lv_exclude } AND { lv_cond }| ).
        ELSE.
          lv_include = COND #( WHEN lv_include IS INITIAL THEN lv_cond
                               ELSE |{ lv_include } OR { lv_cond }| ).
        ENDIF.
      ENDLOOP.

      DATA(lv_field_where) = COND string(
        WHEN lv_include IS NOT INITIAL AND lv_exclude IS NOT INITIAL
        THEN |( { lv_include } ) AND { lv_exclude }|
        WHEN lv_include IS NOT INITIAL
        THEN lv_include
        ELSE lv_exclude ).

      IF lv_field_where IS INITIAL.
        CONTINUE.
      ENDIF.

      IF result IS INITIAL.
        result = |( { lv_field_where } )|.
      ELSE.
        result = |{ result } AND ( { lv_field_where } )|.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD filter_get_sql_cond_by_range.

    DATA(lv_low) = replace( val  = range-low
                            sub  = `'`
                            with = `''`
                            occ  = 0 ).
    DATA(lv_high) = replace( val  = range-high
                             sub  = `'`
                             with = `''`
                             occ  = 0 ).
    " a row appended with sign and low only, or one with `eq`: the token
    " list and range_check read both as EQ, here the row fell out of the
    " WHERE and the SELECT answered with rows the filter does not allow
    DATA(lv_option) = to_upper( range-option ).
    IF lv_option IS INITIAL.
      lv_option = `EQ`.
    ENDIF.

    IF to_upper( range-sign ) = `E`.
      lv_option = filter_option_negate( lv_option ).
    ENDIF.

    " CP: * and + are the wildcards and # makes the next character a plain
    " one (`#*` is a star), as in an IN range. A _ or % the user typed is a
    " plain character, so it is escaped for LIKE
    DATA(lv_like) = ``.
    DATA(lv_pos) = 0.
    DATA(lv_len) = strlen( lv_low ).
    WHILE lv_pos < lv_len.
      DATA(lv_char) = substring( val = lv_low
                                 off = lv_pos
                                 len = 1 ).
      IF lv_char = `#` AND lv_pos + 1 < lv_len.
        lv_pos = lv_pos + 1.
        lv_char = substring( val = lv_low
                             off = lv_pos
                             len = 1 ).
        IF lv_char CA `#%_`.
          lv_like = lv_like && `#` && lv_char.
        ELSE.
          lv_like = lv_like && lv_char.
        ENDIF.
      ELSEIF lv_char = `*`.
        lv_like = lv_like && `%`.
      ELSEIF lv_char = `+`.
        lv_like = lv_like && `_`.
      ELSEIF lv_char CA `#%_`.
        lv_like = lv_like && `#` && lv_char.
      ELSE.
        lv_like = lv_like && lv_char.
      ENDIF.
      lv_pos = lv_pos + 1.
    ENDWHILE.

    CASE lv_option.
      WHEN `EQ`.
        result = |{ fieldname } = '{ lv_low }'|.
      WHEN `NE`.
        result = |{ fieldname } <> '{ lv_low }'|.
      WHEN `LT`.
        result = |{ fieldname } < '{ lv_low }'|.
      WHEN `LE`.
        result = |{ fieldname } <= '{ lv_low }'|.
      WHEN `GT`.
        result = |{ fieldname } > '{ lv_low }'|.
      WHEN `GE`.
        result = |{ fieldname } >= '{ lv_low }'|.
      WHEN `CP`.
        result = |{ fieldname } LIKE '{ lv_like }' ESCAPE '#'|.
      WHEN `NP`.
        result = |{ fieldname } NOT LIKE '{ lv_like }' ESCAPE '#'|.
      WHEN `BT`.
        result = |{ fieldname } BETWEEN '{ lv_low }' AND '{ lv_high }'|.
      WHEN `NB`.
        result = |{ fieldname } NOT BETWEEN '{ lv_low }' AND '{ lv_high }'|.
    ENDCASE.

  ENDMETHOD.

  METHOD msg_get_t.

    result = msg_get_internal( val ).
    IF result IS INITIAL AND val2 IS NOT INITIAL.
      result = msg_get_internal( val2 ).
    ENDIF.

  ENDMETHOD.

  METHOD rtti_check_clike.

    CASE rtti_get_type_kind( val ).
      " typekind_clike/_csequence are generic kinds of formal parameters and
      " can never be returned for a concrete data object - list the concrete
      " character-like kinds (c, string, n, d, t) instead
      WHEN cl_abap_datadescr=>typekind_char OR
          cl_abap_datadescr=>typekind_string OR
          cl_abap_datadescr=>typekind_num OR
          cl_abap_datadescr=>typekind_date OR
          cl_abap_datadescr=>typekind_time.
        result = abap_true.
    ENDCASE.

  ENDMETHOD.

  METHOD rtti_check_printable.

    IF rtti_check_clike( val ) = abap_true.
      result = abap_true.
      RETURN.
    ENDIF.

    DATA(lv_type_kind) = rtti_get_type_kind( val ).
    result = xsdbool( lv_type_kind = cl_abap_datadescr=>typekind_hex
                      OR rtti_check_typekind_number( lv_type_kind ) = abap_true ).

  ENDMETHOD.

  METHOD error_get_source_position.

    " typed like the EXPORTING parameters of get_source_position (syrepid is
    " CHAR40) - they are passed by reference, so a string would not be
    " type-compatible here
    DATA lv_program TYPE c LENGTH 40.
    DATA lv_include TYPE c LENGTH 40.
    DATA lv_line    TYPE i.

    IF val IS NOT BOUND.
      RETURN.
    ENDIF.

    " open-abap - the transpiled JS runtime behind the node tests - implements
    " get_source_position by reading a field that only the RAISE statement
    " writes, and fails with a JS TypeError for every other exception (a
    " runtime-thrown one, or one built with NEW). That error is not an ABAP
    " exception, so the TRY below cannot intercept it and the caller would go
    " down instead of reporting the error it was diagnosing. sy-saprl is
    " `OPEN` on that runtime and a real release everywhere else.
    IF sy_get( )-saprl = `OPEN`.
      RETURN.
    ENDIF.

    TRY.
        val->get_source_position( IMPORTING program_name = lv_program
                                            include_name = lv_include
                                            source_line  = lv_line ).
      CATCH cx_root ##NO_HANDLER.
        " never let the diagnostic be the reason a caller fails
    ENDTRY.

    IF lv_program IS INITIAL AND lv_line IS INITIAL.
      RETURN.
    ENDIF.

    result = c_trim( lv_program ).
    " the include is the interesting part for a class (...CM001 = the method
    " that raised); repeating it when it equals the program adds nothing
    IF lv_include IS NOT INITIAL AND lv_include <> lv_program.
      result = |{ result } / { c_trim( lv_include ) }|.
    ENDIF.
    IF lv_line IS NOT INITIAL.
      result = |{ result } / line { lv_line }|.
    ENDIF.

  ENDMETHOD.

  METHOD error_get_attributes.

    " declared, NOT `DATA(lv_name) = CONV string( lr_attri->name )`: a CONV
    " that is the whole right-hand side of an assignment is "Redundant
    " conversion for type STRING" in SLIN - the assignment converts by
    " itself. The variable stays a string on purpose: the RTTI name is a
    " CHAR field whose trailing blanks have no business in the rendered name
    DATA lv_name TYPE string.

    FIELD-SYMBOLS <comp> TYPE any.

    IF val IS NOT BOUND.
      RETURN.
    ENDIF.

    TRY.
        DATA(lt_attri) = rtti_get_t_attri_by_oref( val ).
      CATCH cx_root.
        RETURN.
    ENDTRY.

    LOOP AT lt_attri REFERENCE INTO DATA(lr_attri) "#EC CI_SORTSEQ
         WHERE visibility  = cv_objectdescr_public
           AND is_constant = abap_false
           AND is_class    = abap_false.

      CASE lr_attri->name.
          " rendered by the caller (PREVIOUS as the next chain entry,
          " KERNEL_ERRID as its own line) or without information value
        WHEN `PREVIOUS` OR `TEXTID` OR `IS_RESUMABLE` OR `KERNEL_ERRID`.
          CONTINUE.
      ENDCASE.

      lv_name = lr_attri->name.
      " UNASSIGN + IS ASSIGNED, not sy-subrc - see unassign_data for the
      " release behaviour (#1937). INSIDE A LOOP the stale-subrc reading is
      " not just "skipped one attribute": a failed ASSIGN leaves the symbol
      " on the PREVIOUS iteration's attribute, so a stale 0 renders that
      " value under this attribute's name - a wrong value in the error dump,
      " which is the one place a reader has nothing else to go by
      UNASSIGN <comp>.
      ASSIGN val->(lv_name) TO <comp>.
      IF <comp> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      IF rtti_check_printable( <comp> ) = abap_false OR <comp> IS INITIAL.
        CONTINUE.
      ENDIF.

      INSERT VALUE #( n = lv_name
                      v = c_trim( |{ <comp> }| ) ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD ui5_get_msg_type.

    " A (abort) and X (exit) are the two SAP message types above E - a
    " BAPIRET2 or SYMSG row of either is an error, never an information.
    " Upper-cased and trimmed as msg_get_type_rank does: a lower case `e`
    " was an information
    CASE to_upper( c_trim( CONV string( val ) ) ).
      WHEN `E` OR `A` OR `X`.
        result = cs_ui5_msg_type-e.
      WHEN `S`.
        result = cs_ui5_msg_type-s.
      WHEN `W`.
        result = cs_ui5_msg_type-w.
      WHEN OTHERS.
        result = cs_ui5_msg_type-i.
    ENDCASE.

  ENDMETHOD.

  METHOD rtti_create_tab_by_names.

    DATA lt_comp TYPE abap_component_tab.

    LOOP AT val INTO DATA(lv_name).
      " a string per column - a fixed length would cut every longer value
      INSERT VALUE #( name = lv_name
                      type = cl_abap_elemdescr=>get_string( ) ) INTO TABLE lt_comp.
    ENDLOOP.
    result = rtti_create_tab_by_comps( lt_comp ).

  ENDMETHOD.

  METHOD rtti_create_tab_by_comps.

    DATA lo_struct TYPE REF TO cl_abap_structdescr.
    DATA lo_table  TYPE REF TO cl_abap_tabledescr.

    lo_struct = cl_abap_structdescr=>create( val ).
    lo_table = cl_abap_tabledescr=>create( p_line_type  = lo_struct
                                           p_table_kind = cl_abap_tabledescr=>tablekind_std ).
    CREATE DATA result TYPE HANDLE lo_table.

  ENDMETHOD.

  METHOD rtti_create_tab_by_name.

    " type_not_found is a classic exception: called functionally, an unknown
    " name ends in a short dump no CATCH stops - so it is handled here and
    " the caller gets an unbound reference instead
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    " upper case, as rtti_describe_by_name and rtti_check_class_exists ask
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = to_upper( val )
                                         RECEIVING  p_descr_ref    = lo_type
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    " a class or an interface of that name is no data type
    IF lo_type IS NOT INSTANCE OF cl_abap_datadescr.
      RETURN.
    ENDIF.
    DATA(data_desc) = CAST cl_abap_datadescr( lo_type ).
    DATA(gr_dyntable_typ) = cl_abap_tabledescr=>create( data_desc ).
    CREATE DATA result TYPE HANDLE gr_dyntable_typ.

  ENDMETHOD.

  METHOD msg_get.

    DATA(lt_msg) = msg_get_t( val  = val
                              val2 = val2 ).
    result = VALUE #( lt_msg[ 1 ] OPTIONAL ).

  ENDMETHOD.

  METHOD rtti_get_data_element_text_l.

    result = rtti_get_data_element_texts( val )-long.

  ENDMETHOD.

  METHOD rtti_get_ddic_type_name.

    " no description and one that is not elementary name no data element:
    " an empty name, as rtti_get_ddic_name gives it - the cast and the
    " dereference failed with exceptions of the runtime
    IF type IS NOT BOUND OR type->kind <> cl_abap_typedescr=>kind_elem.
      RETURN.
    ENDIF.
    result = substring_after( val = type->absolute_name
                              sub = `\TYPE=` ).

  ENDMETHOD.

  METHOD rtti_create_sel_tab_type.

    DATA lt_comp TYPE cl_abap_structdescr=>component_table.

    FIELD-SYMBOLS <tab> TYPE ANY TABLE.

    " an unbound reference left <tab> unassigned and describe_by_data dumped
    " with GETWA_NOT_ASSIGNED; a reference to a scalar failed the cast below.
    " Both are the caller's mistake and answer as the framework's exception
    IF ir_tab IS NOT BOUND.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `RTTI_CREATE_SEL_TAB_TYPE: no table reference supplied`.
    ENDIF.
    " asked before the ASSIGN: a reference to a structure or a value does
    " not fit the table-typed field symbol, and that ends the program
    " (ASSIGN_TYPE_CONFLICT) before the cast below can fail
    DATA lo_ref_type TYPE REF TO cl_abap_typedescr.
    cl_abap_typedescr=>describe_by_data_ref( EXPORTING  p_data_ref           = ir_tab
                                             RECEIVING  p_descr_ref          = lo_ref_type
                                             EXCEPTIONS reference_is_initial = 1
                                                        OTHERS               = 2 ).
    IF sy-subrc <> 0 OR lo_ref_type->kind <> cl_abap_typedescr=>kind_table.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `RTTI_CREATE_SEL_TAB_TYPE: the reference points to no internal table`.
    ENDIF.
    ASSIGN ir_tab->* TO <tab>.

    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    TRY.
        lo_table = CAST cl_abap_tabledescr( cl_abap_typedescr=>describe_by_data( <tab> ) ).
      CATCH cx_root INTO DATA(lx_cast).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = lx_cast.
    ENDTRY.

    " decide the line kind by RTTI instead of by a failing cast: the CATCH
    " branch cast to cl_abap_elemdescr sat outside any TRY, so a table whose
    " line is itself a table or a reference raised CX_SY_MOVE_CAST_ERROR
    DATA(lo_line) = lo_table->get_table_line_type( ).
    CASE lo_line->kind.
      WHEN cv_typedescr_kind_struct.
        DATA(lo_struct) = CAST cl_abap_structdescr( lo_line ).
        lt_comp = lo_struct->get_components( ).
      WHEN cv_typedescr_kind_elem.
        result-check_table_line = abap_true.
        DATA(lo_elem) = CAST cl_abap_elemdescr( lo_line ).
        INSERT VALUE #( name = `TAB_LINE`
                        type = lo_elem ) INTO TABLE lt_comp.
      WHEN OTHERS.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = `RTTI_CREATE_SEL_TAB_TYPE: a table of tables or references has no selectable line`.
    ENDCASE.

    IF add_sel_field = abap_true
        AND NOT line_exists( lt_comp[ name = sel_field_name ] ). "#EC CI_SORTSEQ
      DATA(lo_type_bool) = cl_abap_typedescr=>describe_by_name( `ABAP_BOOL` ).
      INSERT VALUE #( name = sel_field_name
                      type = CAST #( lo_type_bool ) ) INTO TABLE lt_comp.
    ENDIF.

    DATA(lo_line_type) = cl_abap_structdescr=>create( lt_comp ).
    result-tabledescr = cl_abap_tabledescr=>create( lo_line_type ).

  ENDMETHOD.

  METHOD msg_get_by_msg.

    DATA(ls_msg) = VALUE ty_s_msg(
      id         = id
      no         = no
      v1         = v1
      v2         = v2
      v3         = v3
      v4         = v4 ).
    result = msg_get( ls_msg ).

  ENDMETHOD.

  METHOD c_starts_with.

    DATA(lv_val) = CONV string( val ).
    DATA(lv_prefix) = CONV string( prefix ).
    DATA(lv_len) = strlen( lv_prefix ).

    IF strlen( lv_val ) < lv_len.
      result = abap_false.
      RETURN.
    ENDIF.

    result = xsdbool( lv_val(lv_len) = lv_prefix ).

  ENDMETHOD.

  METHOD c_ends_with.

    DATA(lv_val) = CONV string( val ).
    DATA(lv_suffix) = CONV string( suffix ).
    DATA(lv_len_suffix) = strlen( lv_suffix ).
    DATA(lv_len_val) = strlen( lv_val ).

    IF lv_len_val < lv_len_suffix.
      result = abap_false.
      RETURN.
    ENDIF.

    DATA(lv_off) = lv_len_val - lv_len_suffix.
    result = xsdbool( lv_val+lv_off(lv_len_suffix) = lv_suffix ).

  ENDMETHOD.

  METHOD c_split.

    SPLIT val AT sep INTO TABLE result.

  ENDMETHOD.

  METHOD rtti_check_table.

    result = xsdbool( rtti_get_type_kind( val ) = cl_abap_typedescr=>typekind_table ).

  ENDMETHOD.

  METHOD rtti_check_structure.

    TRY.
        DATA(lo_type) = cl_abap_typedescr=>describe_by_data( val ).
        result = xsdbool( lo_type->kind = cl_abap_typedescr=>kind_struct ).
      CATCH cx_root.
        result = abap_false.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_check_typekind_number.

    CASE val.
      WHEN cl_abap_typedescr=>typekind_int
          OR cl_abap_typedescr=>typekind_int1
          OR cl_abap_typedescr=>typekind_int2
          OR cl_abap_typedescr=>typekind_packed
          OR cl_abap_typedescr=>typekind_float
          OR cl_abap_typedescr=>typekind_decfloat16
          OR cl_abap_typedescr=>typekind_decfloat34
          OR `8`.
        result = abap_true.
    ENDCASE.

  ENDMETHOD.

  METHOD data_get_string.

    " the plain assignment is what turns an elementary value into its text
    " - the same trick get_comp_str( ) uses. A value the runtime refuses to
    " convert must not be the reason a box does not appear
    TRY.
        " a number through a string template: the assignment puts the sign
        " BEHIND it - -5 came out as `5-`, a packed -12.50 as `12.50-`
        IF rtti_check_typekind_number( rtti_get_type_kind( val ) ) = abap_true.
          result = |{ val }|.
        ELSE.
          result = val.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    " a number reaches a character target right-aligned in the length its
    " type needs (` 12` for an i on some runtimes), and a CHAR field brings
    " its padding along - neither is what the value says
    result = c_trim( result ).

  ENDMETHOD.

  METHOD conv_string_to_number.

    DATA(lv_val) = c_trim( CONV string( val ) ).

    " Which separator is the decimal one:
    " - both a dot and a comma occur: the one that occurs LAST
    "   (`1.234,56` and `1,234.56` are both 1234.56)
    " - only one kind, more than once: thousands separators, no decimals
    "   (`1.234.567`, `1,000,000`)
    " - only one kind, once: the decimal separator (`3,14`, `3.14`). So
    "   `1,000` is 1 (European convention) - a single separator cannot be
    "   told apart from a thousands separator, the decimal reading wins
    " Every other separator is a thousands separator and is skipped.
    DATA lv_dot_count   TYPE i.
    DATA lv_comma_count TYPE i.
    DATA lv_decimal     TYPE string.
    DATA(lv_i) = 0.
    DATA(lv_len) = strlen( lv_val ).
    DATA(lv_last) = lv_len - 1.
    WHILE lv_i < lv_len.
      CASE lv_val+lv_i(1).
        WHEN `.`.
          lv_dot_count = lv_dot_count + 1.
          lv_decimal = `.`.
        WHEN `,`.
          lv_comma_count = lv_comma_count + 1.
          lv_decimal = `,`.
      ENDCASE.
      lv_i = lv_i + 1.
    ENDWHILE.
    " lv_decimal holds the last separator - right when both kinds occur
    IF ( lv_dot_count = 0 OR lv_comma_count = 0 ) AND ( lv_dot_count > 1 OR lv_comma_count > 1 ).
      CLEAR lv_decimal.
    ENDIF.

    " Normalize: keep only digits, minus, and the decimal separator as `.`
    DATA(lv_clean) = ``.
    lv_i = 0.
    WHILE lv_i < lv_len.
      DATA(lv_c) = lv_val+lv_i(1).
      IF lv_c >= `0` AND lv_c <= `9`.
        lv_clean = lv_clean && lv_c.
      ELSEIF lv_c = `-` AND lv_i = 0.
        lv_clean = lv_clean && lv_c.
      ELSEIF lv_c = `-` AND lv_i = lv_last AND lv_val(1) <> `-`.
        " the sign behind the number, as a MOVE and WRITE put it
        lv_clean = `-` && lv_clean.
      ELSEIF lv_c = lv_decimal.
        lv_clean = lv_clean && `.`.
      ENDIF.
      " any other separator is a thousands separator - skipped
      lv_i = lv_i + 1.
    ENDWHILE.

    " Validate the normalized value explicitly: it needs at least one
    " digit and at most one decimal point (`1,234.5.6` keeps two). Return 0
    " for invalid input - the JS transpiler converts such strings leniently
    " instead of raising
    DATA(lv_point_count) = count( val = lv_clean
                                  sub = `.` ).
    IF lv_point_count > 1 OR lv_clean NA `0123456789`.
      result = 0.
      RETURN.
    ENDIF.

    TRY.
        result = lv_clean.
      CATCH cx_root.
        result = 0.
    ENDTRY.

  ENDMETHOD.

  METHOD check_abap_cloud.

    IF gv_check_cloud_cached = abap_true.
      result = gv_check_cloud.
      RETURN.
    ENDIF.

    TRY.
        cl_abap_typedescr=>describe_by_name( `T100` ).
        gv_check_cloud = abap_false.
      CATCH cx_root.
        gv_check_cloud = abap_true.
    ENDTRY.
    gv_check_cloud_cached = abap_true.
    result = gv_check_cloud.

  ENDMETHOD.

  METHOD sy_get.

    result-datum = sy-datum.
    result-uzeit = sy-uzeit.
    result-uname = sy-uname.
    result-sysid = sy-sysid.
    result-saprl = sy-saprl.

  ENDMETHOD.

  METHOD rtti_get_t_fixvalues.

    TYPES:
      BEGIN OF fixvalue,
        low        TYPE c LENGTH 10,
        high       TYPE c LENGTH 10,
        option     TYPE c LENGTH 2,
        ddlanguage TYPE c LENGTH 1,
        ddtext     TYPE c LENGTH 60,
      END OF fixvalue.
    TYPES fixvalues TYPE STANDARD TABLE OF fixvalue WITH DEFAULT KEY.
    DATA lt_values TYPE fixvalues.

    DATA lv_langu  TYPE c LENGTH 1.
    DATA temp1     LIKE LINE OF lt_values.
    DATA lr_fix    LIKE REF TO temp1.
    DATA temp2     TYPE ty_s_fix_val.

    lv_langu = ` `.
    lv_langu = langu.

    CALL METHOD elemdescr->(`GET_DDIC_FIXED_VALUES`)
      EXPORTING
        p_langu        = lv_langu
      RECEIVING
        p_fixed_values = lt_values
      EXCEPTIONS
        not_found      = 1
        no_ddic_type   = 2
        OTHERS         = 3.

    LOOP AT lt_values REFERENCE INTO lr_fix.

      CLEAR temp2.
      temp2-low   = lr_fix->low.
      temp2-high  = lr_fix->high.
      temp2-descr = lr_fix->ddtext.
      INSERT temp2
             INTO TABLE result.

    ENDLOOP.

  ENDMETHOD.

  METHOD conv_decode_x_base64.
    DATA lv_web_http_name TYPE c LENGTH 19.
    DATA classname        TYPE c LENGTH 15.

    " the line breaks and blanks of a wrapped encoding are no characters of it
    DATA(lv_val) = replace( val  = replace( val  = replace( val  = val
                                                             sub  = |\n|
                                                             with = ``
                                                             occ  = 0 )
                                             sub  = |\r|
                                             with = ``
                                             occ  = 0 )
                            sub  = ` `
                            with = ``
                            occ  = 0 ).

    TRY.

        lv_web_http_name = `CL_WEB_HTTP_UTILITY`.
        CALL METHOD (lv_web_http_name)=>(`DECODE_X_BASE64`)
          EXPORTING
            encoded = lv_val
          RECEIVING
            decoded = result.
        RETURN.

      CATCH cx_root ##NO_HANDLER.
        " not there - the classic class below
    ENDTRY.

    TRY.

        classname = `CL_HTTP_UTILITY`.
        CALL METHOD (classname)=>(`DECODE_X_BASE64`)
          EXPORTING
            encoded = lv_val
          RECEIVING
            decoded = result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
        " neither (the transpiled runtime) - plain ABAP below
    ENDTRY.

    result = conv_decode_x_base64_abap( lv_val ).

  ENDMETHOD.

  METHOD conv_encode_x_base64.
    DATA lv_web_http_name TYPE c LENGTH 19.
    DATA classname        TYPE c LENGTH 15.

    TRY.

        lv_web_http_name = `CL_WEB_HTTP_UTILITY`.
        CALL METHOD (lv_web_http_name)=>(`ENCODE_X_BASE64`)
          EXPORTING
            unencoded = val
          RECEIVING
            encoded   = result.
        RETURN.

      CATCH cx_root ##NO_HANDLER.
        " not there - the classic class below
    ENDTRY.

    TRY.

        classname = `CL_HTTP_UTILITY`.
        CALL METHOD (classname)=>(`ENCODE_X_BASE64`)
          EXPORTING
            unencoded = val
          RECEIVING
            encoded   = result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
        " neither (the transpiled runtime) - plain ABAP below
    ENDTRY.

    result = conv_encode_x_base64_abap( val ).

  ENDMETHOD.

  METHOD conv_get_string_by_xstring.

    DATA lv_invalid TYPE abap_bool.

    " UTF-8 through the code-page method: one implementation of the two
    " conversion APIs and their fallback, not two
    conv_get_string_by_xstring_cp( EXPORTING val      = val
                                             codepage = `UTF-8`
                                             encoding = `UTF-8`
                                   IMPORTING result   = result
                                             invalid  = lv_invalid ).
    IF lv_invalid = abap_true.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `INVALID_UTF8 - the bytes are no valid UTF-8`.
    ENDIF.

  ENDMETHOD.

  METHOD conv_get_bintab_by_xstring.

    DATA lr_line   TYPE REF TO data.
    DATA lv_len    TYPE i.
    DATA lv_total  TYPE i.
    DATA lv_offset TYPE i.
    DATA lv_chunk  TYPE i.
    FIELD-SYMBOLS <line>  TYPE any.
    FIELD-SYMBOLS <field> TYPE any.

    CLEAR result.

    CREATE DATA lr_line LIKE LINE OF result.
    ASSIGN lr_line->* TO <line>.

    " BAPICONTEN-LINE and the like: the bytes go into the first component
    ASSIGN COMPONENT 1 OF STRUCTURE <line> TO <field>.
    IF sy-subrc <> 0.
      ASSIGN <line> TO <field>.
    ENDIF.

    " the byte length - DESCRIBE FIELD is no statement of ABAP Cloud
    lv_len = cl_abap_typedescr=>describe_by_data( <field> )->length.
    IF lv_len <= 0.
      RETURN.
    ENDIF.

    lv_total = xstrlen( val ).
    WHILE lv_offset < lv_total.
      lv_chunk = nmin( val1 = lv_len
                       val2 = lv_total - lv_offset ).
      CLEAR <line>.
      <field> = val+lv_offset(lv_chunk).
      INSERT <line> INTO TABLE result.
      lv_offset = lv_offset + lv_chunk.
    ENDWHILE.

  ENDMETHOD.

  METHOD conv_get_xstring_by_string.

    DATA conv           TYPE REF TO object.
    DATA conv_codepage  TYPE c LENGTH 21.
    DATA conv_out_class TYPE c LENGTH 19.
    DATA lx_first       TYPE REF TO cx_root.

    TRY.

        conv_codepage = `CL_ABAP_CONV_CODEPAGE`.
        CALL METHOD (conv_codepage)=>create_out
          RECEIVING
            instance = conv.

        CALL METHOD conv->(`IF_ABAP_CONV_OUT~CONVERT`)
          EXPORTING
            source = val
          RECEIVING
            result = result.
        RETURN.

      CATCH cx_root INTO lx_first ##NO_HANDLER.
        " deliberate, same as conv_get_string_by_xstring: the capture is the
        " handling, the fall-through is the point
    ENDTRY.

    " Guarded for the same reason as its counterpart above: an unguarded
    " fallback let a raw dynamic-call exception out of a utility method.
    TRY.

        conv_out_class = `CL_ABAP_CONV_OUT_CE`.
        CALL METHOD (conv_out_class)=>create
          EXPORTING
            encoding = `UTF-8`
          RECEIVING
            conv     = conv.

        CALL METHOD conv->(`CONVERT`)
          EXPORTING
            data   = val
          IMPORTING
            buffer = result.

      CATCH cx_root.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |UNSUPPORTED_CODEPAGE_API - neither CL_ABAP_CONV_CODEPAGE | &&
                       |nor CL_ABAP_CONV_OUT_CE could convert here|
            previous = lx_first.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_classes_impl_intf.

    IF check_abap_cloud( ).
      result = rtti_get_classes_intf_cloud( val              = val
                                            read_description = read_description ).
    ELSE.
      result = rtti_get_classes_intf_std( val              = val
                                          read_description = read_description ).
    ENDIF.

  ENDMETHOD.

  METHOD rtti_get_classes_intf_cloud.

    DATA obj TYPE REF TO object.
    FIELD-SYMBOLS <any> TYPE any.
    DATA lt_implementation_names TYPE string_table.
    DATA BEGIN OF ls_clskey.
    DATA clsname TYPE c LENGTH 30.
    DATA END OF ls_clskey.
    DATA xco_cp_abap         TYPE c LENGTH 11.
    DATA implementation_name LIKE LINE OF lt_implementation_names.
    DATA ls_class            LIKE LINE OF result.

    ls_clskey-clsname = val.

    xco_cp_abap = `XCO_CP_ABAP`.
    " what XCO raises leaves as the exception of this catalog - and not as
    " an empty list, which the caller reads as "nobody implements it"
    TRY.
        CALL METHOD (xco_cp_abap)=>interface
          EXPORTING
            iv_name      = ls_clskey-clsname
          RECEIVING
            ro_interface = obj.
      CATCH cx_root INTO DATA(lx_error).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |RTTI_GET_CLASSES_IMPL_INTF: { val } cannot be read|
            previous = lx_error.
    ENDTRY.

    " an XCO object without the attribute knows no implementations: the
    " answer is the empty list the on-prem twin gives for an interface
    " nobody implements - not a kernel exception raised by hand
    " UNASSIGN + IS ASSIGNED, not sy-subrc - see unassign_data (#1937). The
    " SECOND hop is the one that bites: the symbol still holds the first
    " attribute when its ASSIGN fails, so a stale 0 would hand the WRONG
    " object to the GET_NAMES call below - and the caller reads the empty or
    " failed answer as "no user exit configured anywhere", the #2564 damage
    " picture, with nothing to point at
    UNASSIGN <any>.
    ASSIGN obj->(`IF_XCO_AO_INTERFACE~IMPLEMENTATIONS`) TO <any>.
    IF <any> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    obj = <any>.

    UNASSIGN <any>.
    ASSIGN obj->(`IF_XCO_INTF_IMPLEMENTATIONS_FC~ALL`) TO <any>.
    IF <any> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    obj = <any>.

    TRY.
        CALL METHOD obj->(`IF_XCO_INTF_IMPLEMENTATIONS~GET_NAMES`)
          RECEIVING
            rt_names = lt_implementation_names.
      CATCH cx_root INTO lx_error.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |RTTI_GET_CLASSES_IMPL_INTF: { val } cannot be read|
            previous = lx_error.
    ENDTRY.

    LOOP AT lt_implementation_names INTO implementation_name.

      CLEAR ls_class.
      ls_class-classname = implementation_name.
      IF read_description = abap_true.
        " a class the XCO layer cannot describe (deleted mid-list, locked)
        " keeps its slot with a blank description - one broken implementer
        " must not hide every other one from the caller
        TRY.
            ls_class-description = rtti_get_class_descr_on_cloud( implementation_name ).
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
      ENDIF.
      INSERT ls_class INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_get_classes_intf_std.

    TYPES BEGIN OF ty_s_impl.
    TYPES clsname    TYPE c LENGTH 30.
    TYPES refclsname TYPE c LENGTH 30.
    TYPES END OF ty_s_impl.
    " DEFAULT KEY on purpose: this table is passed to the classic function
    " module SEO_INTERFACE_IMPLEM_GET_ALL (impkeys), whose formal parameter is
    " a STANDARD TABLE WITH DEFAULT KEY. WITH EMPTY KEY makes the table type
    " incompatible, so the CALL FUNCTION fails and no implementers are returned
    " (silently breaking user-exit discovery). Never change this key type.
    DATA lt_impl TYPE STANDARD TABLE OF ty_s_impl WITH DEFAULT KEY.
    "#EC DEFAULT_KEY
    TYPES BEGIN OF ty_s_key.
    TYPES intkey TYPE c LENGTH 30.
    TYPES END OF ty_s_key.
    DATA ls_key TYPE ty_s_key.
    DATA BEGIN OF ls_clskey.
    DATA clsname TYPE c LENGTH 30.
    DATA END OF ls_clskey.
    DATA class    TYPE REF TO data.
    DATA type     TYPE c LENGTH 12.
    FIELD-SYMBOLS <class> TYPE data.
    DATA lr_impl  TYPE REF TO ty_s_impl.
    FIELD-SYMBOLS <description> TYPE any.
    DATA ls_class TYPE ty_s_class_descr.
    DATA lv_fm    TYPE string.

    ls_key-intkey = val.

    lv_fm = `SEO_INTERFACE_IMPLEM_GET_ALL`.
    CALL FUNCTION lv_fm
      EXPORTING
        intkey        = ls_key
      IMPORTING
        impkeys       = lt_impl
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    LOOP AT lt_impl REFERENCE INTO lr_impl.

      CLEAR ls_class.
      ls_class-classname = lr_impl->clsname.

      IF read_description = abap_true.

        " the repository structure only when a description is asked for -
        " the user-exit lookup (get_user_exit_class) never asks, and in a
        " stateless ICF session it runs once per request, so the dynamic
        " CREATE DATA of SEOC_CLASS_R was paid on every request for nothing
        IF class IS NOT BOUND.
          type = `SEOC_CLASS_R`.
          CREATE DATA class TYPE (type).
          ASSIGN class->* TO <class>.
        ENDIF.

        CLEAR <class>.
        ls_clskey-clsname = lr_impl->clsname.

        lv_fm = `SEO_CLASS_READ`.
        CALL FUNCTION lv_fm
          EXPORTING
            clskey        = ls_clskey
          IMPORTING
            class         = <class>
          EXCEPTIONS
            error_message = 1
            OTHERS        = 2.
        " a class the repository cannot read (deleted mid-list, inactive,
        " locked) keeps its slot with a blank description. This used to
        " RAISE, which turned ONE broken implementer into an empty result
        " for the caller - and the framework caller swallows that into
        " "no user exit configured anywhere", the #2564 damage picture,
        " with no error to point at
        IF sy-subrc = 0.
          ASSIGN
            COMPONENT `DESCRIPT`
            OF STRUCTURE <class>
            TO <description>.
          " ...and the same for a structure that does not carry the
          " component: skipped, blank description, not an ASSERT. An
          " ASSERTION_FAILED is a short dump no TRY can take (the reasoning
          " is written out at z2ui5_cl_ui5_view_builder=>a), so it would
          " bypass the single top-level catch in
          " z2ui5_cl_ui5_http_handler=>_main and answer the request with
          " nothing at all - to report that one description is missing.
          " sy-subrc is the right check HERE: ASSIGN COMPONENT sets it to
          " tell "component not found" from "assigned", which is the one
          " ASSIGN shape the #1937 rule does not cover (see unassign_data)
          IF sy-subrc = 0.
            ls_class-description = <description>.
          ENDIF.
        ENDIF.

      ENDIF.

      INSERT
        ls_class
        INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_get_data_element_texts.

    DATA data_element_name TYPE string.
    DATA lv_do_fallback    TYPE abap_bool.

    data_element_name = val.

    TRY.
        rtti_get_dtel_texts_by_ddic( EXPORTING name        = data_element_name
                                     IMPORTING texts       = result
                                               do_fallback = lv_do_fallback ).
      CATCH cx_root.
        rtti_get_dtel_texts_by_xco( EXPORTING name        = data_element_name
                                    IMPORTING texts       = result
                                              do_fallback = lv_do_fallback ).
    ENDTRY.

    IF lv_do_fallback = abap_true AND result IS INITIAL.
      result-header = val.
      result-long = val.
      result-medium = val.
      result-short = val.
    ENDIF.

  ENDMETHOD.

  METHOD rtti_get_dtel_texts_by_ddic.

    DATA ddic_ref TYPE REF TO data.
    DATA: BEGIN OF ddic,
            reptext   TYPE string,
            scrtext_s TYPE string,
            scrtext_m TYPE string,
            scrtext_l TYPE string,
          END OF ddic.
    DATA struct_descr TYPE REF TO cl_abap_structdescr.
    FIELD-SYMBOLS <ddic> TYPE data.
    DATA lo_typedescr TYPE REF TO cl_abap_typedescr.

    CLEAR texts.
    do_fallback = abap_false.

    cl_abap_typedescr=>describe_by_name( `T100` ).

    struct_descr ?= cl_abap_structdescr=>describe_by_name( `DFIES` ).

    CREATE DATA ddic_ref TYPE HANDLE struct_descr.

    " IS ASSIGNED, not sy-subrc, and a RETURN rather than an ASSERT: the
    " symbol is the unassign_data shape (#1937), and an ASSERTION_FAILED
    " here is a short dump the caller's own TRY cannot take - so the XCO
    " fallback it exists for would never run. The two branches below answer
    " a failure the same way
    ASSIGN ddic_ref->* TO <ddic>.
    IF <ddic> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    cl_abap_elemdescr=>describe_by_name( EXPORTING  p_name     = name
                                         RECEIVING p_descr_ref = lo_typedescr
                                         EXCEPTIONS OTHERS     = 1 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    CALL METHOD lo_typedescr->(`GET_DDIC_FIELD`)
      RECEIVING
        p_flddescr   = <ddic>
      EXCEPTIONS
        not_found    = 1
        no_ddic_type = 2
        OTHERS       = 3.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    MOVE-CORRESPONDING <ddic> TO ddic.
    texts-header = ddic-reptext.
    texts-short  = ddic-scrtext_s.
    texts-medium = ddic-scrtext_m.
    texts-long   = ddic-scrtext_l.
    do_fallback  = abap_true.

  ENDMETHOD.

  METHOD rtti_get_dtel_texts_by_xco.

    DATA data_element TYPE REF TO object.
    DATA content      TYPE REF TO object.
    DATA exists       TYPE abap_bool.
    DATA lv_xco_cp_abap_dictionary TYPE string.
    " A dynamic call checks its actual parameters against the formal ones at
    " runtime and converts nothing, so both sides are typed exactly as XCO
    " declares them. The name is sxco_ad_object_name (CHAR30), passed by
    " reference - a string there raised CX_SY_DYN_CALL_ILLEGAL_TYPE. Each
    " label is if_xco_dtel_content=>ts_field_label, a text (CHAR60) and its
    " length (NUMC2) - received into a string, every one raised the same.
    " Both ended in the CATCH below, so on ABAP Cloud every data element came
    " back with empty texts (or its own name, as the caller's fallback). The
    " shapes are written out because the XCO types exist on cloud only
    DATA lv_name TYPE c LENGTH 30.
    DATA: BEGIN OF ls_label,
            text   TYPE c LENGTH 60,
            length TYPE n LENGTH 2,
          END OF ls_label.

    CLEAR texts.
    do_fallback = abap_false.

    TRY.
        lv_name = name.
        lv_xco_cp_abap_dictionary = `XCO_CP_ABAP_DICTIONARY`.
        CALL METHOD (lv_xco_cp_abap_dictionary)=>(`DATA_ELEMENT`)
          EXPORTING
            iv_name         = lv_name
          RECEIVING
            ro_data_element = data_element.

        CALL METHOD data_element->(`IF_XCO_AD_DATA_ELEMENT~EXISTS`)
          RECEIVING
            rv_exists = exists.

        IF exists = abap_false.
          RETURN.
        ENDIF.

        CALL METHOD data_element->(`IF_XCO_AD_DATA_ELEMENT~CONTENT`)
          RECEIVING
            ro_content = content.

        CALL METHOD content->(`IF_XCO_DTEL_CONTENT~GET_HEADING_FIELD_LABEL`)
          RECEIVING
            rs_heading_field_label = ls_label.
        texts-header = ls_label-text.

        CALL METHOD content->(`IF_XCO_DTEL_CONTENT~GET_SHORT_FIELD_LABEL`)
          RECEIVING
            rs_short_field_label = ls_label.
        texts-short = ls_label-text.

        CALL METHOD content->(`IF_XCO_DTEL_CONTENT~GET_MEDIUM_FIELD_LABEL`)
          RECEIVING
            rs_medium_field_label = ls_label.
        texts-medium = ls_label-text.

        CALL METHOD content->(`IF_XCO_DTEL_CONTENT~GET_LONG_FIELD_LABEL`)
          RECEIVING
            rs_long_field_label = ls_label.
        texts-long = ls_label-text.

        do_fallback = abap_true.

      CATCH cx_root.
        do_fallback = abap_true.
    ENDTRY.

  ENDMETHOD.

  METHOD uuid_get_c32.
    DATA lv_uuid      TYPE c LENGTH 32.
    DATA lv_classname TYPE string.
    DATA lv_fm        TYPE string.

    TRY.

        TRY.

            lv_classname = `CL_SYSTEM_UUID`.
            CALL METHOD (lv_classname)=>if_system_uuid_static~create_uuid_c32
              RECEIVING
                uuid = lv_uuid.

          CATCH cx_root.

            lv_fm = `GUID_CREATE`.
            " error_message: a message the module sends would otherwise end
            " the request, which no CATCH reaches
            CALL FUNCTION lv_fm
              IMPORTING
                ev_guid_32    = lv_uuid
              EXCEPTIONS
                error_message = 1
                OTHERS        = 2.
            IF sy-subrc <> 0.
              RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
                EXPORTING
                  val = `GUID_CREATE_FAILED`.
            ENDIF.

        ENDTRY.

        result = lv_uuid.

      CATCH cx_root INTO DATA(lx_uuid).
        " both UUID mechanisms failed - raise the framework exception so the
        " consumer's single top-level catch can turn it into a handled error.
        " ASSERT would raise the uncatchable ASSERTION_FAILED and bypass that
        " catch (short dump instead of a handled error response).
        " z2ui5_cx_utk_util_error reads a uuid when it renders its full report,
        " so a renderer running while the raise below is on its way would
        " re-enter this method. gv_uuid_failed makes that nested call return an
        " empty UUID instead of raising again.
        IF gv_uuid_failed = abap_true.
          RETURN.
        ENDIF.
        gv_uuid_failed = abap_true.
        TRY.
            RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
              EXPORTING
                val = lx_uuid.
          CLEANUP.
            CLEAR gv_uuid_failed.
        ENDTRY.
    ENDTRY.
  ENDMETHOD.

  METHOD rtti_get_class_descr_on_cloud.
    TRY.

        DATA obj          TYPE REF TO object.
        DATA content      TYPE REF TO object.
        DATA lv_classname   TYPE c LENGTH 30.
        DATA xco_cp_abap    TYPE c LENGTH 11.
        DATA lv_description TYPE c LENGTH 60.

        lv_classname = classname.

        xco_cp_abap = `XCO_CP_ABAP`.
        CALL METHOD (xco_cp_abap)=>(`CLASS`)
          EXPORTING
            iv_name  = lv_classname
          RECEIVING
            ro_class = obj.

        CALL METHOD obj->(`IF_XCO_AO_CLASS~CONTENT`)
          RECEIVING
            ro_content = content.

        " sxco_ar_short_description, CHAR60 - typed exactly, for the same
        " reason as the labels in rtti_get_dtel_texts_by_xco
        CALL METHOD content->(`IF_XCO_CLAS_CONTENT~GET_SHORT_DESCRIPTION`)
          RECEIVING
            rv_short_description = lv_description.
        result = lv_description.

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD context_get_sy.

    result = CORRESPONDING #( sy ).

  ENDMETHOD.

  METHOD msg_get_internal.

    CASE rtti_get_type_kind( val ).

      WHEN cl_abap_datadescr=>typekind_table.
        FIELD-SYMBOLS <tab> TYPE ANY TABLE.
        " guarded like data_render_tab and data_get_headline - handing an
        " UNASSIGNED symbol to the method below is a GETWA_NOT_ASSIGNED
        " dump. No messages then, which is what "nothing in here is a
        " message" means to the caller: it falls back to the data renderer
        ASSIGN val TO <tab>.
        IF <tab> IS NOT ASSIGNED.
          RETURN.
        ENDIF.
        result = msg_get_internal_tab( <tab> ).

      WHEN cl_abap_datadescr=>typekind_struct1 OR cl_abap_datadescr=>typekind_struct2.

        IF val IS INITIAL.
          RETURN.
        ENDIF.

        IF iv_check_rap = abap_true AND check_is_rap_struct( val ) = abap_true.
          result = msg_get_rap( val ).
          RETURN.
        ENDIF.

        DATA(lt_attri) = rtti_get_t_attri_by_any( val ).

        DATA(ls_result) = VALUE ty_s_msg( ).
        LOOP AT lt_attri REFERENCE INTO DATA(ls_attri).
          ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO FIELD-SYMBOL(<comp>).
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.

          " only an ITEM that can HOLD messages is the envelope's payload -
          " a table, a structure or an object (the BALI item). A plain
          " ITEM field (a position number) became the whole message and
          " dropped the structure's other fields
          IF ls_attri->name = `ITEM` AND check_msg_container( <comp> ) = abap_true.
            result = msg_get_internal( <comp> ).
            RETURN.
          ENDIF.
          ls_result = msg_map( name = ls_attri->name
                               val  = <comp>
                               msg  = ls_result ).

        ENDLOOP.
        " a T100 message is a class AND a number. A component called ID
        " alone is the key column of any business row - built into a
        " message, it gave `I:0001:` (a missing class still answers a text)
        " and the data never reached the data renderer it was meant for
        IF ls_result-text IS INITIAL AND ls_result-id IS NOT INITIAL AND ls_result-no IS NOT INITIAL.
          ls_result-id = to_upper( ls_result-id ).
          MESSAGE ID ls_result-id TYPE `I` NUMBER ls_result-no
                  WITH ls_result-v1 ls_result-v2 ls_result-v3 ls_result-v4
                  INTO ls_result-text.
        ENDIF.
        INSERT ls_result INTO TABLE result.

      WHEN cl_abap_datadescr=>typekind_oref.
        " an unbound reference carries no message - guarded like the struct
        " and table branches guard theirs. Unguarded it fell through the
        " three handlers of msg_get_by_oref into a describe on the null
        " reference, and message_box_display( unbound ) ended in a 500
        " instead of the documented silence
        IF val IS NOT INITIAL.
          result = msg_get_by_oref( val ).
        ENDIF.

      WHEN OTHERS.

        " skip an empty character value like the struct branch does -
        " otherwise msg_get_t's val2 fallback can never take over and the
        " caller renders a message box with blank text
        IF rtti_check_clike( val ) AND val IS NOT INITIAL.
          INSERT VALUE #( text = val ) INTO TABLE result.
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD msg_get_by_oref.

    " four shapes, tried in turn and each on its own level - the nested
    " TRY/CATCH pyramid this used to be carried the attribute mapping twice,
    " three CATCH blocks deep, one fix away from drifting. Every attempt
    " that fails falls through to the next; the last one cannot fail
    " quietly, it maps whatever public attributes the object has

    " 1. an exception: its text, and its public attributes over it
    TRY.
        DATA(lx) = CAST cx_root( val ).
        INSERT msg_get_by_oref_attri( io_obj = lx
                                      is_msg = VALUE #( type = `E`
                                                        text = lx->get_text( ) ) ) INTO TABLE result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    DATA obj TYPE REF TO object.
    obj = val.
    DATA lr_tab TYPE REF TO data.
    FIELD-SYMBOLS <tab> TYPE any.

    " 2. an application log (IF_BALI_LOG)
    TRY.
        CREATE DATA lr_tab TYPE (`if_bali_log=>ty_item_table`).
        ASSIGN lr_tab->* TO <tab>.
        CALL METHOD obj->(`IF_BALI_LOG~GET_ALL_ITEMS`)
          RECEIVING
            item_table = <tab>.
        INSERT LINES OF msg_get_internal( <tab> ) INTO TABLE result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    " 3. a logger (ZIF_LOGGER)
    TRY.
        CREATE DATA lr_tab TYPE (`BAPIRETTAB`).
        ASSIGN lr_tab->* TO <tab>.
        CALL METHOD obj->(`ZIF_LOGGER~EXPORT_TO_TABLE`)
          RECEIVING
            rt_bapiret = <tab>.
        INSERT LINES OF msg_get_internal( <tab> ) INTO TABLE result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    " 4. any object: whatever public attributes carry a message part
    INSERT msg_get_by_oref_attri( io_obj = obj
                                  is_msg = VALUE #( ) ) INTO TABLE result.

  ENDMETHOD.

  METHOD msg_map.

    result = msg.

    " The value is a component of an ARBITRARY structure: msg_get_internal
    " walks whatever an app hands to message_box_display( ) and maps every
    " component BY NAME. A business structure with a component that happens
    " to be called TEXT, ID, TYPE or V1 and is a TABLE, a nested structure
    " or a reference is not a message part - and the assignments below are
    " no class-based exception for it, they are a MOVE type conflict
    " (OBJECTS_MOVE_NOT_SUPPORTED on a system, "table, no header line" in
    " the transpiled runtime). So the box that was supposed to REPORT a
    " problem was the crash: nothing between here and the app's own main( )
    " catches it, and the roundtrip ended as a 500.
    " Decided BEFORE anything is assigned, which is the same rule
    " z2ui5_cl_ui5_srv_model=>delta_apply_field follows for the same reason
    " - a runtime error cannot be caught after the fact. A skipped component
    " simply is not a message part: the entry ends up without a text,
    " ui5_msg_box_format drops it, and the caller falls back to the DATA
    " renderer, which shows the whole structure including that component
    IF rtti_check_printable( val ) = abap_false.
      RETURN.
    ENDIF.

    CASE name.
      WHEN `ID` OR `MSGID` OR `ARBGB`.
        result-id = val.
      WHEN `NO` OR `NUMBER` OR `MSGNO` OR `TXTNR`.
        result-no = val.
      WHEN `MESSAGE` OR `TEXT`.
        result-text = val.
      WHEN `TYPE` OR `MSGTY` OR `M_SEVERITY`.
        result-type = val.
      WHEN `MESSAGE_V1` OR `MSGV1` OR `V1`.
        result-v1 = val.
      WHEN `MESSAGE_V2` OR `MSGV2` OR `V2`.
        result-v2 = val.
      WHEN `MESSAGE_V3` OR `MSGV3` OR `V3`.
        result-v3 = val.
      WHEN `MESSAGE_V4` OR `MSGV4` OR `V4`.
        result-v4 = val.
      WHEN `TIME_STMP`.
        " the one target that is not a string: a printable but non-numeric
        " value (`2026-09-16 10:00` in a char field of that name) converts
        " into the packed timestamp with CX_SY_CONVERSION_NO_NUMBER, which
        " is catchable where the MOVE conflict above is not - caught, and
        " the entry keeps no timestamp rather than costing the whole box
        TRY.
            result-timestampl = val.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
    ENDCASE.

  ENDMETHOD.

  METHOD check_is_rap_struct.

    DATA(lt_attri) = rtti_get_t_attri_by_any( val ).

    LOOP AT lt_attri REFERENCE INTO DATA(ls_attri).
      CASE ls_attri->name.
        WHEN `%MSG` OR `%FAIL` OR `%OTHER`.
          result = abap_true.
          RETURN.
      ENDCASE.
    ENDLOOP.

    LOOP AT lt_attri REFERENCE INTO ls_attri.
      " the component's descriptor is already in the attribute table - no
      " ASSIGN and no describe_by_data per component
      IF ls_attri->type->kind <> cl_abap_typedescr=>kind_table.
        CONTINUE.
      ENDIF.

      TRY.
          DATA(lo_line) = CAST cl_abap_tabledescr( ls_attri->type )->get_table_line_type( ).
          IF lo_line->kind <> cl_abap_typedescr=>kind_struct.
            CONTINUE.
          ENDIF.
          DATA(lt_comps) = CAST cl_abap_structdescr( lo_line )->get_components( ).
          LOOP AT lt_comps REFERENCE INTO DATA(ls_comp).
            IF ls_comp->name = `%MSG` OR ls_comp->name = `%FAIL`.
              result = abap_true.
              RETURN.
            ENDIF.
          ENDLOOP.
        CATCH cx_root ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_rap.

    DATA(lv_kind) = rtti_get_type_kind( val ).
    IF lv_kind <> cl_abap_datadescr=>typekind_struct1
        AND lv_kind <> cl_abap_datadescr=>typekind_struct2.
      RETURN.
    ENDIF.

    msg_get_rap_row( EXPORTING val         = val
                               entity_name = entity_name
                     IMPORTING messages    = result
                               is_row      = DATA(lv_is_row) ).
    IF lv_is_row = abap_true.
      RETURN.
    ENDIF.

    DATA(lt_attri) = rtti_get_t_attri_by_any( val ).
    LOOP AT lt_attri REFERENCE INTO DATA(ls_attri).
      ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO FIELD-SYMBOL(<tab>).
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      IF rtti_get_type_kind( <tab> ) <> cl_abap_datadescr=>typekind_table.
        CONTINUE.
      ENDIF.

      " guarded like data_render_tab, msg_get_internal and
      " data_get_headline - and here the symbol is LOOP-CARRIED, so an
      " ASSIGN that fails leaves it on the PREVIOUS component's table and
      " the rows below would be read out of that one
      FIELD-SYMBOLS <ftab> TYPE ANY TABLE.
      UNASSIGN <ftab>.
      ASSIGN <tab> TO <ftab>.
      IF <ftab> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      " the row kind is a property of the table TYPE - decided once per
      " table, not asked of every row (same idea as msg_get_internal_tab)
      DATA(lo_line) = CAST cl_abap_tabledescr( ls_attri->type )->get_table_line_type( ).
      LOOP AT <ftab> ASSIGNING FIELD-SYMBOL(<row>).
        IF lo_line->type_kind = cl_abap_datadescr=>typekind_oref.
          IF <row> IS NOT INITIAL.
            TRY.
                INSERT LINES OF msg_get_t( <row> ) INTO TABLE result.
              CATCH cx_root ##NO_HANDLER.
            ENDTRY.
          ENDIF.
        ELSE.
          INSERT LINES OF msg_get_rap( val         = <row>
                                       entity_name = ls_attri->name ) INTO TABLE result.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_rap_row.
    CLEAR messages.
    is_row = abap_false.

    " the meta block is built LAZILY: msg_get_rap_meta walks the row's
    " components three times over (element/action/tky scans), and the
    " common row in a RAP response table carries neither a filled %MSG nor
    " a %FAIL - building the block up front threw that work away per row
    DATA lv_meta_built TYPE abap_bool.
    DATA lt_meta TYPE ty_t_name_value.

    ASSIGN COMPONENT `%MSG` OF STRUCTURE val TO FIELD-SYMBOL(<msg>).
    IF sy-subrc = 0.
      is_row = abap_true.
      IF <msg> IS NOT INITIAL.
        lt_meta = msg_get_rap_meta( val ).
        lv_meta_built = abap_true.
        TRY.
            DATA(lt_one) = msg_get_t( <msg> ).
            LOOP AT lt_one ASSIGNING FIELD-SYMBOL(<m>).
              <m>-t_meta = lt_meta.
            ENDLOOP.
            INSERT LINES OF lt_one INTO TABLE messages.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
      ENDIF.
    ENDIF.

    ASSIGN COMPONENT `%FAIL` OF STRUCTURE val TO FIELD-SYMBOL(<fail>).
    IF sy-subrc = 0.
      is_row = abap_true.
      ASSIGN COMPONENT `CAUSE` OF STRUCTURE <fail> TO FIELD-SYMBOL(<cause>).
      IF sy-subrc = 0.
        IF lv_meta_built = abap_false.
          lt_meta = msg_get_rap_meta( val ).
        ENDIF.
        " %FAIL-CAUSE is the enumeration IF_ABAP_BEHV=>T_FAIL_CAUSE (base
        " type i). An enumerated value does not convert to i - a plain MOVE
        " is the runtime error UC_OBJECTS_NOT_CONVERTIBLE - so it is read by
        " its name (a string template writes the name) and mapped to the
        " base value. Type kind `k` is the enumeration (literal: the
        " constant typekind_enum does not exist on 7.02).
        DATA lv_cause TYPE i.
        IF cl_abap_typedescr=>describe_by_data( <cause> )->type_kind = `k`.
          lv_cause = msg_get_rap_cause_value( |{ <cause> }| ).
        ELSE.
          lv_cause = <cause>.
        ENDIF.
        DATA(lv_text) = msg_get_rap_fail_text( lv_cause ).
        IF entity_name IS NOT INITIAL.
          lv_text = |{ entity_name }: { lv_text }|.
        ENDIF.
        INSERT VALUE #( type   = `E`
                        text   = lv_text
                        t_meta = lt_meta ) INTO TABLE messages.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD get_comp_str.

    " printable first, then the assignment: the component comes out of a
    " structure this class did not declare, and a table or a nested
    " structure into a string is a MOVE type conflict, not an exception -
    " see msg_map, which learnt it the expensive way.
    " One chained AND and not the nested IFs z2ui5_cl_ui5_handler=>
    " request_context_info argues for: abaplint's if_in_if refuses the
    " nesting here (nothing sits between the two tests), and the second
    " operand is safe on a failed ASSIGN either way - ABAP evaluates a
    " logical expression left to right and stops once the result is decided
    ASSIGN COMPONENT comp OF STRUCTURE val TO FIELD-SYMBOL(<comp>).
    IF sy-subrc = 0 AND rtti_check_printable( <comp> ) = abap_true.
      result = <comp>.
    ENDIF.

  ENDMETHOD.

  METHOD scan_flag_prefix.

    DATA(lv_kind) = rtti_get_type_kind( val ).
    IF lv_kind <> cl_abap_datadescr=>typekind_struct1
        AND lv_kind <> cl_abap_datadescr=>typekind_struct2.
      RETURN.
    ENDIF.

    " a `-` in the prefix is a path, not part of a component name - no
    " component name can contain one: %ELEMENT-<field> and
    " %OP-%ACTION-<name> are components of the NESTED structures %ELEMENT
    " and %OP-%ACTION. Compared against the row's own component names, the
    " two RAP prefixes never matched, and no message ever carried its
    " element or action
    DATA(lv_prefix) = CONV string( prefix ).
    DATA(lv_off) = find( val = lv_prefix
                         sub = `-` ).
    IF lv_off >= 0.
      ASSIGN COMPONENT lv_prefix(lv_off) OF STRUCTURE val TO FIELD-SYMBOL(<sub>).
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      result = scan_flag_prefix( val    = <sub>
                                 prefix = substring( val = lv_prefix
                                                     off = lv_off + 1 ) ).
      RETURN.
    ENDIF.

    DATA(lv_len) = strlen( lv_prefix ).
    DATA(lt_attri) = rtti_get_t_attri_by_any( val ).
    LOOP AT lt_attri REFERENCE INTO DATA(ls_attri).
      IF strlen( ls_attri->name ) <= lv_len.
        CONTINUE.
      ENDIF.
      IF NOT ( lv_len = 0 OR ls_attri->name(lv_len) = lv_prefix ).
        CONTINUE.
      ENDIF.
      ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO FIELD-SYMBOL(<flag>).
      IF sy-subrc <> 0 OR <flag> IS INITIAL.
        CONTINUE.
      ENDIF.
      INSERT ls_attri->name+lv_len INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_rap_element.

    DATA(lt_suffix) = scan_flag_prefix( val       = val
                                        prefix = `%ELEMENT-` ).
    result = concat_lines_of( table = lt_suffix
                              sep   = `, ` ).

  ENDMETHOD.

  METHOD msg_get_rap_state_area.

    result = get_comp_str( val     = val
                           comp = `%STATE_AREA` ).

  ENDMETHOD.

  METHOD msg_get_rap_action.

    DATA(lt_suffix) = scan_flag_prefix( val       = val
                                        prefix = `%OP-%ACTION-` ).
    result = VALUE #( lt_suffix[ 1 ] OPTIONAL ).

  ENDMETHOD.

  METHOD msg_get_rap_pid.

    result = get_comp_str( val     = val
                           comp = `%PID` ).

  ENDMETHOD.

  METHOD msg_get_rap_cid.

    result = get_comp_str( val     = val
                           comp = `%CID` ).

  ENDMETHOD.

  METHOD msg_get_rap_tky.

    ASSIGN COMPONENT `%TKY` OF STRUCTURE val TO FIELD-SYMBOL(<tky>).
    IF sy-subrc <> 0 OR <tky> IS INITIAL.
      RETURN.
    ENDIF.
    result = msg_get_rap_flatten( <tky> ).

  ENDMETHOD.

  METHOD msg_get_rap_flatten.

    DATA(lv_kind) = rtti_get_type_kind( val ).
    IF lv_kind <> cl_abap_datadescr=>typekind_struct1
        AND lv_kind <> cl_abap_datadescr=>typekind_struct2.
      RETURN.
    ENDIF.

    DATA(lt_attri) = rtti_get_t_attri_by_any( val ).
    DATA lt_part TYPE string_table.

    LOOP AT lt_attri REFERENCE INTO DATA(ls_attri).
      ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO FIELD-SYMBOL(<comp>).
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      DATA(lv_sub_kind) = rtti_get_type_kind( <comp> ).
      IF lv_sub_kind = cl_abap_datadescr=>typekind_struct1
          OR lv_sub_kind = cl_abap_datadescr=>typekind_struct2.
        DATA(lv_sub) = msg_get_rap_flatten( <comp> ).
        IF lv_sub IS NOT INITIAL.
          INSERT lv_sub INTO TABLE lt_part.
        ENDIF.
      ELSEIF <comp> IS NOT INITIAL AND rtti_check_printable( <comp> ) = abap_true.
        " the printable test does what the TRY around this could not: a
        " TABLE component into the string below is a MOVE type conflict and
        " therefore a runtime error, which no CATCH takes (see msg_map). The
        " TRY stays for the conversions that ARE class-based - a character
        " value the packed/numeric target refuses
        TRY.
            DATA lv_str TYPE string.
            lv_str = <comp>.
            INSERT |{ ls_attri->name }={ lv_str }| INTO TABLE lt_part.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
      ENDIF.
    ENDLOOP.

    result = concat_lines_of( table = lt_part
                              sep   = `, ` ).

  ENDMETHOD.

  METHOD msg_get_rap_meta.

    DATA lv TYPE string.

    lv = msg_get_rap_element( val ).
    IF lv IS NOT INITIAL.
      INSERT VALUE #( n = `element` v = lv ) INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_state_area( val ).
    IF lv IS NOT INITIAL.
      INSERT VALUE #( n = `state_area` v = lv ) INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_action( val ).
    IF lv IS NOT INITIAL.
      INSERT VALUE #( n = `action` v = lv ) INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_pid( val ).
    IF lv IS NOT INITIAL.
      INSERT VALUE #( n = `pid` v = lv ) INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_cid( val ).
    IF lv IS NOT INITIAL.
      INSERT VALUE #( n = `cid` v = lv ) INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_tky( val ).
    IF lv IS NOT INITIAL.
      INSERT VALUE #( n = `tky` v = lv ) INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD msg_get_rap_fail_text.
    " the base values of IF_ABAP_BEHV=>T_FAIL_CAUSE, read on an S/4HANA
    " system (2026-11-13) - HTTP-like codes, not a running number
    result = SWITCH string( cause
      WHEN 0    THEN `Operation failed`
      WHEN 401  THEN `Authorization failure`
      WHEN 404  THEN `Entity not found`
      WHEN 409  THEN `Concurrent modification`
      WHEN 423  THEN `Entity is locked`
      WHEN 424  THEN `Dependent operation failed`
      WHEN 501  THEN `Operation not implemented`
      WHEN 4221 THEN `Operation disabled`
      WHEN 4222 THEN `Entity is read-only`
      ELSE |Operation failed (cause code { cause })| ).
  ENDMETHOD.

  METHOD rtti_get_t_attri_on_prem.

    DATA structdescr TYPE REF TO cl_abap_structdescr.
    DATA dfies       TYPE REF TO data.
    DATA s_dfies     TYPE ty_s_dfies.

    FIELD-SYMBOLS <dfies> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>  TYPE any.

    DATA temp9           TYPE cl_abap_structdescr=>component_table.
    DATA comps           LIKE temp9.
    DATA temp10          TYPE REF TO cl_abap_structdescr.
    DATA lo_struct       LIKE temp10.
    DATA new_struct_desc TYPE REF TO cl_abap_structdescr.
    DATA new_table_desc  TYPE REF TO cl_abap_tabledescr.
    DATA comp            LIKE LINE OF comps.
    FIELD-SYMBOLS <value>      TYPE any.
    FIELD-SYMBOLS <value_dest> TYPE any.

    comps = temp9.

    temp10 ?= cl_abap_structdescr=>describe_by_name( `DFIES` ).

    lo_struct = temp10.
    comps = lo_struct->get_components( ).

    TRY.

        new_struct_desc = cl_abap_structdescr=>create( comps ).

        new_table_desc = cl_abap_tabledescr=>create( p_line_type  = new_struct_desc
                                                     p_table_kind = cl_abap_tabledescr=>tablekind_std ).

        CREATE DATA dfies TYPE HANDLE new_table_desc.

        ASSIGN dfies->* TO <dfies>.
        IF <dfies> IS NOT ASSIGNED.
          RETURN.
        ENDIF.

        IF tabname IS INITIAL.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = `RTTI_BY_NAME_TAB_INITIAL`.
        ENDIF.

        structdescr ?= rtti_describe_by_name( tabname ).
        " a structure type of a class has no DDIC field list. NOT_FOUND and
        " NO_DDIC_TYPE are classic exceptions: called functionally, such a
        " type ended the program - the CATCH does not see them
        IF structdescr->is_ddic_type( ) = abap_false.
          RETURN.
        ENDIF.
        structdescr->get_ddic_field_list( RECEIVING  p_field_list = <dfies>
                                          EXCEPTIONS not_found    = 1
                                                     no_ddic_type = 2
                                                     OTHERS       = 3 ).
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.

        LOOP AT <dfies> ASSIGNING <line>.

          LOOP AT comps INTO comp.

            UNASSIGN <value>.
            ASSIGN COMPONENT comp-name OF STRUCTURE <line> TO <value>.
            IF <value> IS NOT ASSIGNED.
              CONTINUE.
            ENDIF.

            UNASSIGN <value_dest>.
            ASSIGN COMPONENT comp-name OF STRUCTURE s_dfies TO <value_dest>.
            IF <value_dest> IS NOT ASSIGNED.
              CONTINUE.
            ENDIF.

            <value_dest> = <value>.

            UNASSIGN <value>.
            UNASSIGN <value_dest>.

          ENDLOOP.

          INSERT s_dfies INTO TABLE result.
          CLEAR s_dfies.

        ENDLOOP.

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_t_attri_on_cloud.

    DATA obj TYPE REF TO object.
    DATA lv_tabname TYPE c LENGTH 16.
    DATA lr_ddfields TYPE REF TO data.
    TYPES ty_c30 TYPE c LENGTH 30.
    DATA names TYPE STANDARD TABLE OF ty_c30 WITH EMPTY KEY.
    FIELD-SYMBOLS <any> TYPE any.
    FIELD-SYMBOLS <field> TYPE simple.
    FIELD-SYMBOLS <ddfields> TYPE ANY TABLE.

* convert to correct type,
    lv_tabname = tabname.

    TRY.
        TRY.
            " XCO takes the name of a database table, 16 characters. A longer
            " name is none, and cut to 16 it would ask for another object -
            " so it goes the way of the RTTI below, under its whole name
            IF strlen( tabname ) > 16.
              RAISE EXCEPTION TYPE cx_sy_dyn_call_illegal_class.
            ENDIF.
            DATA(lv_method2) = `XCO_CP_ABAP_DICTIONARY`.
            CALL METHOD (lv_method2)=>(`DATABASE_TABLE`)
              EXPORTING
                iv_name           = lv_tabname
              RECEIVING
                ro_database_table = obj.
            ASSIGN obj->(`IF_XCO_DATABASE_TABLE~FIELDS->IF_XCO_DBT_FIELDS_FACTORY~KEY`) TO <any>.
            IF <any> IS NOT ASSIGNED.
* fallback to RTTI, KEY field does not exist in S/4 2020
              RAISE EXCEPTION TYPE cx_sy_dyn_call_illegal_class.
            ENDIF.
            obj = <any>.
            CALL METHOD obj->(`IF_XCO_DBT_FIELDS~GET_NAMES`)
              RECEIVING
                rt_names = names.
          CATCH cx_sy_dyn_call_illegal_class.
            DATA(workaround) = `DDFIELDS`.
            CREATE DATA lr_ddfields TYPE (workaround).
            ASSIGN lr_ddfields->* TO <ddfields>.
            ASSERT <ddfields> IS ASSIGNED.
            " no key fields for a type that is no DDIC type - NOT_FOUND and
            " NO_DDIC_TYPE are classic exceptions no CATCH sees, so the list
            " is asked for non-functionally and the names stay empty then
            DATA(lo_ddic) = CAST cl_abap_structdescr( rtti_describe_by_name( tabname ) ).
            IF lo_ddic->is_ddic_type( ) = abap_true.
              lo_ddic->get_ddic_field_list( RECEIVING  p_field_list = <ddfields>
                                            EXCEPTIONS not_found    = 1
                                                       no_ddic_type = 2
                                                       OTHERS       = 3 ).
              IF sy-subrc <> 0.
                CLEAR <ddfields>.
              ENDIF.
            ENDIF.
            LOOP AT <ddfields> ASSIGNING <any>.
              ASSIGN COMPONENT `KEYFLAG` OF STRUCTURE <any> TO <field>.
              IF sy-subrc <> 0 OR <field> <> abap_true.
                CONTINUE.
              ENDIF.
              ASSIGN COMPONENT `FIELDNAME` OF STRUCTURE <any> TO <field>.
              ASSERT sy-subrc = 0.
              INSERT <field> INTO TABLE names.
            ENDLOOP.
        ENDTRY.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    " by NAME: rtti_get_t_attri_by_any( tabname ) described the string
    " holding the name, and the cast to a structure failed every time
    DATA(lt_comp) = rtti_get_t_attri_by_table_name( tabname ).
    LOOP AT lt_comp REFERENCE INTO DATA(lr_comp).

      DATA(lv_check_key) = abap_false.
      IF line_exists( names[ table_line = lr_comp->name ] ).
        lv_check_key = abap_true.
      ENDIF.

      INSERT VALUE #(
          fieldname = lr_comp->name
          rollname  = lr_comp->name
          keyflag = lv_check_key
        scrtext_s =  lr_comp->name
        scrtext_m =  lr_comp->name
        scrtext_l =  lr_comp->name
        ) INTO TABLE result.

    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_get_t_dfies_by_table_name.

    IF check_abap_cloud( ) IS NOT INITIAL.
      result = rtti_get_t_attri_on_cloud( table_name ).
    ELSE.
      result = rtti_get_t_attri_on_prem( table_name ).
    ENDIF.

  ENDMETHOD.

  METHOD rtti_get_table_desrc.

    DATA ddtext TYPE c LENGTH 60.

    IF langu IS NOT SUPPLIED.
      DATA(lan) = sy-langu.
    ELSE.
      lan = langu.
    ENDIF.

    IF check_abap_cloud( ).

      ddtext = tabname.

    ELSE.

      TRY.
          DATA(lv_tabname) = `dd02t`.
          SELECT SINGLE ddtext
            FROM (lv_tabname)
            WHERE tabname    = @tabname
              AND ddlanguage = @lan
            INTO @ddtext.
        CATCH cx_root ##NO_HANDLER.
          " DD02T not available (e.g. JS transpiler runtime) - fall
          " back to the table name below
      ENDTRY.

    ENDIF.

    IF ddtext IS NOT INITIAL.
      result = ddtext.
    ELSE.
      result = tabname.
    ENDIF.

  ENDMETHOD.

  METHOD bus_search_help_default.

    DATA lv_default TYPE string.
    DATA lv_parid   TYPE c LENGTH 20.

    lv_default = condense( iv_default ).
    IF lv_default IS INITIAL.
      RETURN.
    ENDIF.

    IF lv_default(1) = `'`.
      result = replace( val = lv_default sub = `'` with = `` occ = 0 ).
      RETURN.
    ENDIF.

    IF strlen( lv_default ) > 3 AND to_upper( lv_default(3) ) = `SY-`.
      FIELD-SYMBOLS <sy_value> TYPE any.
      ASSIGN COMPONENT to_upper( substring( val = lv_default off = 3 ) ) OF STRUCTURE sy TO <sy_value>.
      IF sy-subrc = 0.
        result = <sy_value>.
      ENDIF.
      RETURN.
    ENDIF.

    " the user's parameter values (SU3) - GET PARAMETER ID is no ABAP Cloud
    " statement, and in a request of abap2UI5 its memory holds nothing else
    lv_parid = to_upper( lv_default ).
    DATA(lv_tabname) = `USR05`.
    TRY.
        SELECT SINGLE parva
          FROM (lv_tabname)
          WHERE bname = @sy-uname
            AND parid = @lv_parid
          INTO @result.
      CATCH cx_sy_dynamic_osql_error.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD bus_search_help_read.

    DATA lt_result_tab TYPE string_table.
    DATA ls_comp       TYPE abap_componentdescr.
    DATA lt_comps      TYPE abap_component_tab.
    DATA lo_datadescr  TYPE REF TO cl_abap_datadescr.
    DATA lr_line       TYPE REF TO data.

    " data ls_shlp type shlp_descr.

    DATA lr_shlp       TYPE REF TO data.

    " SHLP_DESCR and the F4IF_ modules are not there on ABAP Cloud: the
    " CREATE DATA below left as CX_SY_CREATE_DATA_ERROR, which this method
    " declares nowhere - so no CATCH of the framework's exception took it
    x_raise_on_cloud( `bus_search_help_read` ).

    " the hits go through a field symbol of a standard table: a bound
    " mt_data of another kind is a type conflict of the ASSIGN below - a
    " short dump, and only after the search help was read
    IF mt_data IS BOUND AND rtti_check_table_standard( mt_data ) = abap_false.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `bus_search_help_read: mt_data is no reference to a standard table`.
    ENDIF.

    DATA(lv_type) = `SHLP_DESCR`.
    CREATE DATA lr_shlp TYPE (lv_type).
    FIELD-SYMBOLS <shlp> TYPE any.
    ASSIGN lr_shlp->* TO <shlp>.

    DATA lv_tabname   TYPE c LENGTH 30.
    DATA lv_fieldname TYPE c LENGTH 30.
    lv_tabname = mv_table.
    lv_fieldname = mv_fname.

    IF ms_shlp IS INITIAL.
      " Suchhilfe lesen
      DATA(lv_fm) = `F4IF_DETERMINE_SEARCHHELP`.
      CALL FUNCTION lv_fm
        EXPORTING
          tabname           = lv_tabname
          fieldname         = lv_fieldname
        IMPORTING
          shlp              = <shlp>
        EXCEPTIONS
          field_not_found   = 1
          no_help_for_field = 2
          inconsistent_help = 3
          error_message     = 4
          OTHERS            = 5.
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |F4IF_DETERMINE_SEARCHHELP failed for { lv_tabname }-{ lv_fieldname }|.
      ENDIF.
      ms_shlp = CORRESPONDING #( <shlp> ).

      IF ms_shlp-intdescr-issimple = abap_false.

        DATA lr_t_shlp TYPE REF TO data.
        DATA(lv_type2) = `SHLP_DESCT`.
        CREATE DATA lr_t_shlp TYPE (lv_type2).
        FIELD-SYMBOLS <shlp2> TYPE STANDARD TABLE.
        ASSIGN lr_t_shlp->* TO <shlp2>.

        lv_fm = `F4IF_EXPAND_SEARCHHELP`.
        " shlp_top is typed SHLP_DESCR - pass the DDIC-typed result of
        " F4IF_DETERMINE_SEARCHHELP, not the local rebuild ms_shlp: a
        " function module called by name wants the exact type
        CALL FUNCTION lv_fm
          EXPORTING
            shlp_top      = <shlp>
          IMPORTING
            shlp_tab      = <shlp2>
          EXCEPTIONS
            " a MESSAGE TYPE E would end the request - on failure <shlp2>
            " stays empty and the collective help is used as it is
            error_message = 1
            OTHERS        = 2.

        FIELD-SYMBOLS <row2> TYPE any.
        ASSIGN <shlp2>[ 1 ] TO <row2>.
        IF <row2> IS ASSIGNED.
          ms_shlp = CORRESPONDING #( <row2> ).
        ENDIF.
      ENDIF.
    ENDIF.

    IF mr_data IS BOUND.
      " Values from Caller app to Interface Values
      LOOP AT ms_shlp-interface REFERENCE INTO DATA(r_interface) WHERE value IS INITIAL.

        FIELD-SYMBOLS <any> TYPE any.
        ASSIGN mr_data->* TO <any>.
        FIELD-SYMBOLS <value> TYPE any.
        ASSIGN COMPONENT r_interface->shlpfield OF STRUCTURE <any> TO <value>.

        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.

        r_interface->value = <value>.

      ENDLOOP.
    ENDIF.

    " Interface Fixed Values to Selopt
    LOOP AT ms_shlp-interface INTO DATA(interface).

      " Match the name of the SH Field to the Input field name
      IF interface-valfield = mv_fname.
        mv_shlpfield = interface-shlpfield.
      ENDIF.

      IF interface-value IS NOT INITIAL.

        ms_shlp-selopt = VALUE #( BASE ms_shlp-selopt
                                  ( shlpfield = interface-shlpfield
                                    shlpname  = ms_shlp-shlpname
                                    option    = COND #( WHEN interface-value CA `*` THEN `CP` ELSE `EQ` )
                                    sign      = `I`
                                    low       = interface-value  ) ).

      ENDIF.

    ENDLOOP.

    " Default values of the search help, resolved as the SAP F4 does: a quoted
    " literal as it is, SY-<field> from the system field, anything else is a
    " parameter ID. A field the caller or the user already restricts keeps
    " that restriction, an empty default restricts nothing
    LOOP AT ms_shlp-fieldprop INTO DATA(fieldrop).

      IF fieldrop-defaultval IS INITIAL.
        CONTINUE.
      ENDIF.

      IF line_exists( ms_shlp-selopt[ shlpfield = fieldrop-fieldname ] ).
        CONTINUE.
      ENDIF.

      DATA(default_value) = bus_search_help_default( fieldrop-defaultval ).
      IF default_value IS INITIAL.
        CONTINUE.
      ENDIF.

      ms_shlp-selopt = VALUE #( BASE ms_shlp-selopt
                                ( shlpfield = fieldrop-fieldname
                                  shlpname  = ms_shlp-shlpname
                                  option    = COND #( WHEN default_value CA `*+` THEN `CP` ELSE `EQ` )
                                  sign      = `I`
                                  low       = default_value  ) ).

    ENDLOOP.

    CREATE DATA lr_shlp TYPE (lv_type).
    ASSIGN lr_shlp->* TO <shlp>.
    CLEAR <shlp>.
    MOVE-CORRESPONDING ms_shlp TO <shlp>.

    lv_fm = `F4IF_SELECT_VALUES`.
    CALL FUNCTION lv_fm
      EXPORTING
        shlp           = <shlp>
        maxrows        = iv_max_rows
        sort           = space
        call_shlp_exit = abap_true
      TABLES
        record_tab     = lt_result_tab
        recdescr_tab   = mt_result_desc
      EXCEPTIONS
        " a search help exit may send MESSAGE TYPE E - without this the
        " request ends there
        error_message  = 1
        OTHERS         = 2.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |F4IF_SELECT_VALUES failed for { ms_shlp-shlpname }|.
    ENDIF.

    SORT ms_shlp-fieldprop BY shlplispos ASCENDING.

    LOOP AT ms_shlp-fieldprop INTO DATA(field_props) WHERE shlplispos IS NOT INITIAL.

      DATA(descption) = VALUE #( mt_result_desc[ fieldname = field_props-fieldname ] OPTIONAL ).

      " a list field the hit list does not describe has no column in the
      " records: no component - one without a name cannot be created
      IF descption-fieldname IS INITIAL.
        CONTINUE.
      ENDIF.

      ls_comp-name = descption-fieldname.
      ls_comp-type = bus_search_help_field_type( descption ).
      INSERT ls_comp INTO TABLE lt_comps.

    ENDLOOP.

    IF NOT line_exists( lt_comps[ name = `ROW_ID` ] ).
      lo_datadescr ?= cl_abap_datadescr=>describe_by_name( `INT4` ).
      ls_comp-name  = `ROW_ID`.
      ls_comp-type ?= lo_datadescr.
      INSERT ls_comp INTO TABLE lt_comps.
    ENDIF.

    DATA(strucdescr) = cl_abap_structdescr=>create( lt_comps ).

    DATA(tabdescr) = cl_abap_tabledescr=>create( strucdescr ).

    IF mt_data IS NOT BOUND.
      CREATE DATA mt_data TYPE HANDLE tabdescr.
    ENDIF.

    FIELD-SYMBOLS <fs_target_tab> TYPE STANDARD TABLE.
    ASSIGN mt_data->* TO <fs_target_tab>.

    CLEAR <fs_target_tab>.

    " we don`t want to lose all inputs in row ...
    IF ms_data_row IS NOT BOUND.
      CREATE DATA ms_data_row TYPE HANDLE strucdescr.
    ENDIF.

    LOOP AT lt_result_tab INTO DATA(result_line).

      CREATE DATA lr_line TYPE HANDLE strucdescr.
      ASSIGN lr_line->* TO FIELD-SYMBOL(<fs_line>).

      LOOP AT mt_result_desc INTO DATA(result_desc).

        ASSIGN COMPONENT result_desc-fieldname OF STRUCTURE <fs_line>
               TO FIELD-SYMBOL(<line_content>).

        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.

        IF result_desc-leng < result_desc-intlen.
          " internal and external representation differ
          " Unicode: halve the offset
          result_desc-offset = result_desc-offset / 2.
        ENDIF.

        TRY.
            <line_content> = result_line+result_desc-offset(result_desc-outputlen).
          CATCH cx_root.

            TRY.
                " String table will crash if value length <> outputlen
                <line_content> = result_line+result_desc-offset.
              CATCH cx_root ##NO_HANDLER.
            ENDTRY.
        ENDTRY.

      ENDLOOP.

      INSERT <fs_line> INTO TABLE <fs_target_tab>.

    ENDLOOP.

    " Set default values
    LOOP AT ms_shlp-interface INTO interface.

      IF interface-value IS NOT INITIAL.

        UNASSIGN <any>.
        ASSIGN ms_data_row->* TO <any>.
        ASSIGN COMPONENT interface-shlpfield OF STRUCTURE <any> TO <value>.

        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        <value> = interface-value.

      ENDIF.

    ENDLOOP.

    FIELD-SYMBOLS <tab>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line> TYPE any.

    ASSIGN mt_data->* TO <tab>.

    LOOP AT <tab> ASSIGNING <line>.

      FIELD-SYMBOLS <row> TYPE any.
      UNASSIGN <row>.
      ASSIGN COMPONENT 'ROW_ID' OF STRUCTURE <line> TO <row>.
      IF <row> IS ASSIGNED.
        <row> = sy-tabix.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD tab_get_where_by_dfies.

    DATA val TYPE string.

    " no row, no value to restrict by: an unbound reference left <row>
    " unassigned, and reading a component of it is GETWA_NOT_ASSIGNED - a
    " short dump no CATCH of the caller takes
    IF ms_data_row IS NOT BOUND.
      RETURN.
    ENDIF.

    LOOP AT it_dfies REFERENCE INTO DATA(dfies).

      IF NOT ( dfies->keyflag = abap_true OR dfies->fieldname = mv_check_tab_field ).
        CONTINUE.
      ENDIF.

      ASSIGN ms_data_row->* TO FIELD-SYMBOL(<row>).

      FIELD-SYMBOLS <value> TYPE any.
      UNASSIGN <value>.
      ASSIGN COMPONENT dfies->fieldname OF STRUCTURE <row> TO <value>.
      IF <value> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      IF <value> IS INITIAL.
        CONTINUE.
      ENDIF.

      IF result IS NOT INITIAL.
        DATA(and) = ` AND `.
      ENDIF.

      val = <value>.

      " the value goes into a literal of a dynamic WHERE: the escape character
      " first, then the LIKE wildcards, so that they match only themselves,
      " and a quote is doubled so that it cannot end the literal
      val = replace( val = val sub = `#` with = `##` occ = 0 ).
      val = replace( val = val sub = `%` with = `#%` occ = 0 ).
      val = replace( val = val sub = `_` with = `#_` occ = 0 ).
      val = replace( val = val sub = `'` with = `''` occ = 0 ).

      result = |{ result }{ and } ( { dfies->fieldname } LIKE '%{ val }%' ESCAPE '#' )|.

    ENDLOOP.

  ENDMETHOD.

  METHOD _get_e071k_tabkey.

    DATA lv_type       TYPE c LENGTH 1.
    DATA lv_tabkey     TYPE c LENGTH 999.
    DATA lv_tabkey_len TYPE i.
    DATA lv_field_len  TYPE i.

    LOOP AT dfies INTO DATA(s_dfies) WHERE keyflag = abap_true.

      FIELD-SYMBOLS <value> TYPE any.
      UNASSIGN <value>.
      ASSIGN COMPONENT s_dfies-fieldname OF STRUCTURE line TO <value>.
      IF <value> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      DATA(lo_value_type) = cl_abap_typedescr=>describe_by_data( <value> ).
      lv_type = lo_value_type->type_kind.

      IF lv_type NA 'CDNT'.
        lv_tabkey+lv_tabkey_len = '*'.
        rv_tabkey = lv_tabkey.
        RETURN.
      ENDIF.

      lv_field_len = lo_value_type->length / cv_char_util_charsize.
      lv_tabkey+lv_tabkey_len(lv_field_len) = <value>.
      lv_tabkey_len = lv_tabkey_len + lv_field_len.

    ENDLOOP.

    " TABKEY is CHAR120: a longer key becomes generic at its last position.
    " Cutting at the first `_` anywhere in the key put the `*` outside the
    " 120 characters when that `_` came late, and the key was not generic
    IF lv_tabkey_len > 119.
      lv_tabkey+119 = '*'.
    ENDIF.
    rv_tabkey = lv_tabkey.
  ENDMETHOD.

  METHOD bus_tr_add.
    " E071 / E071K and the TR_ modules are not there on ABAP Cloud: the
    " call came back without recording anything and the caller took the
    " entries for recorded - it raises, as tr_add_table_keys does
    x_raise_on_cloud( `bus_tr_add` ).

    " the rows are read through a field symbol of a standard table: an
    " unbound reference left it unassigned (GETWA_NOT_ASSIGNED), a sorted
    " table or a structure is a type conflict of the ASSIGN - both short
    " dumps no CATCH of the caller takes
    IF rtti_check_table_standard( ir_data ) = abap_false.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `bus_tr_add: ir_data is no reference to a standard table`.
    ENDIF.

    IF check_abap_cloud( ) = abap_false.

      FIELD-SYMBOLS <e071>    TYPE any.
      FIELD-SYMBOLS <t_e071k> TYPE STANDARD TABLE.
      FIELD-SYMBOLS <t_e071>  TYPE STANDARD TABLE.

      " We need to set the MANDT is necessary
      set_mandt( ir_data ).

      DATA(r_e071k) = _set_e071k( ir_data      = ir_data
                                  iv_tabname   = iv_tabname
                                  is_transport = is_transport ).
      ASSIGN r_e071k->* TO <e071>.
      IF <e071> IS INITIAL.
        RETURN.
      ENDIF.

      DATA(r_e071) = _set_e071( iv_tabname   = iv_tabname
                                is_transport = is_transport ).

      ASSIGN r_e071k->* TO <t_e071k>.
      ASSIGN r_e071->* TO <t_e071>.

      DATA(fb1) = 'TR_APPEND_TO_COMM_OBJS_KEYS'.
      CALL FUNCTION fb1
        EXPORTING
          " the task: the keys belong to it, E071/E071K carry its number
          wi_trkorr     = is_transport-task
          iv_dialog     = abap_false
        TABLES
          wt_e071       = <t_e071>
          wt_e071k      = <t_e071k>
        EXCEPTIONS
          error_message = 1
          OTHERS        = 2.
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |{ fb1 }: { sy-msgid } { sy-msgno } { sy-msgv1 } { sy-msgv2 } { sy-msgv3 } { sy-msgv4 }|.
      ENDIF.

      DATA(fb2) = 'TR_SORT_AND_COMPRESS_COMM'.
      CALL FUNCTION fb2
        EXPORTING
          iv_trkorr     = is_transport-task
        EXCEPTIONS
          error_message = 1
          OTHERS        = 2.
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |{ fb2 }: { sy-msgid } { sy-msgno } { sy-msgv1 } { sy-msgv2 } { sy-msgv3 } { sy-msgv4 }|.
      ELSEIF iv_commit = abap_true.
        COMMIT WORK AND WAIT.
      ENDIF.

    ENDIF.
  ENDMETHOD.

  METHOD _set_e071k.
    DATA t_e071k TYPE REF TO data.
    DATA s_e071k TYPE REF TO data.

    FIELD-SYMBOLS <t_e071k> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <s_e071k> TYPE any.
    FIELD-SYMBOLS <value>   TYPE any.
    FIELD-SYMBOLS <tab>     TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>    TYPE any.

    DATA(t_comp) = rtti_get_t_attri_by_table_name( 'E071K' ).

    TRY.

        DATA(struct_desc) = cl_abap_structdescr=>create( t_comp ).

        DATA(table_desc) = cl_abap_tabledescr=>create( p_line_type  = struct_desc
                                                       p_table_kind = cl_abap_tabledescr=>tablekind_std ).

        CREATE DATA t_e071k TYPE HANDLE table_desc.
        CREATE DATA s_e071k TYPE HANDLE struct_desc.

        ASSIGN t_e071k->* TO <t_e071k>.
        ASSIGN s_e071k->* TO <s_e071k>.

      CATCH cx_root INTO DATA(x).
        " without the E071K line type nothing below can be filled - say why
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |E071K line type could not be built: { x->get_text( ) }|
            previous = x.
    ENDTRY.

    DATA(dfies) = rtti_get_t_dfies_by_table_name( iv_tabname ).

*   is_transport-transport = assign_value( component = 'TRKORR'
*                                          structure = <s_e071k> ).                                         )

    ASSIGN COMPONENT 'TRKORR' OF STRUCTURE <s_e071k> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    <value> = is_transport-task.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'PGMID' OF STRUCTURE <s_e071k> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    <value> = 'R3TR'.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'MASTERTYPE' OF STRUCTURE <s_e071k> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    <value> = 'TABU'.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'OBJECT' OF STRUCTURE <s_e071k> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    <value> = 'TABU'.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'MASTERNAME' OF STRUCTURE <s_e071k> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    <value> = iv_tabname.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'OBJNAME' OF STRUCTURE <s_e071k> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    <value> = iv_tabname.
    UNASSIGN <value>.

    ASSIGN ir_data->* TO <tab>.

*    IF <tab> IS INITIAL.
*      RETURN.
*    ENDIF.

    LOOP AT <tab> ASSIGNING <line>.

      UNASSIGN <value>.
      ASSIGN COMPONENT 'TABKEY' OF STRUCTURE <s_e071k> TO <value>.
      IF <value> IS NOT ASSIGNED.
        RETURN.
      ENDIF.
      <value> = _get_e071k_tabkey( dfies = dfies
                                   line  = <line> ).

      INSERT <s_e071k> INTO TABLE <t_e071k>.

    ENDLOOP.

    result = t_e071k.
  ENDMETHOD.

  METHOD _set_e071.

    DATA t_e071 TYPE REF TO data.
    DATA s_e071 TYPE REF TO data.

    FIELD-SYMBOLS <t_e071> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <s_e071> TYPE any.
    FIELD-SYMBOLS <value>  TYPE any.

    DATA(t_comp) = rtti_get_t_attri_by_table_name( 'E071' ).

    TRY.

        DATA(struct_desc_new) = cl_abap_structdescr=>create( t_comp ).

        DATA(table_desc_new) = cl_abap_tabledescr=>create( p_line_type  = struct_desc_new
                                                           p_table_kind = cl_abap_tabledescr=>tablekind_std ).

        CREATE DATA t_e071 TYPE HANDLE table_desc_new.
        CREATE DATA s_e071 TYPE HANDLE struct_desc_new.

        ASSIGN t_e071->* TO <t_e071>.
        ASSIGN s_e071->* TO <s_e071>.

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    ASSIGN COMPONENT 'TRKORR' OF STRUCTURE <s_e071> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    <value> = is_transport-task.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'PGMID' OF STRUCTURE <s_e071> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    <value> = 'R3TR'.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'OBJECT' OF STRUCTURE <s_e071> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    <value> = 'TABU'.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'OBJ_NAME' OF STRUCTURE <s_e071> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    <value> = iv_tabname.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'OBJFUNC' OF STRUCTURE <s_e071> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    <value> = 'K'.
    UNASSIGN <value>.

    INSERT <s_e071> INTO TABLE <t_e071>.

    result = t_e071.

  ENDMETHOD.

  METHOD _read_e070.

    DATA lo_tab  TYPE REF TO data.
    DATA lo_line TYPE REF TO data.
    DATA ls_data TYPE ty_s_transport.

    FIELD-SYMBOLS <table> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>  TYPE any.
    FIELD-SYMBOLS <value> TYPE any.

    DATA(table_name) = 'E070'.

    TRY.
        DATA(t_comp) = rtti_get_t_attri_by_table_name( table_name ).

        DATA(new_struct_desc) = cl_abap_structdescr=>create( t_comp ).

        DATA(new_table_desc) = cl_abap_tabledescr=>create( p_line_type  = new_struct_desc
                                                           p_table_kind = cl_abap_tabledescr=>tablekind_std ).

        CREATE DATA lo_tab TYPE HANDLE new_table_desc.
        CREATE DATA lo_line TYPE HANDLE new_struct_desc.

        ASSIGN lo_tab->* TO <table>.
        ASSIGN lo_line->* TO <line>.

        DATA(where) =
          |( TRFUNCTION EQ 'Q' ) AND ( TRSTATUS EQ 'D' ) AND ( KORRDEV EQ 'CUST' ) AND ( AS4USER EQ '{ sy-uname }' )|.

        SELECT trkorr,
               trfunction,
               trstatus,
               tarsystem,
               korrdev,
               as4user,
               as4date,
               as4time,
               strkorr
          FROM (table_name)
          WHERE (where)
          ORDER BY trkorr
          INTO TABLE @<table>.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.
    IF <table> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    " the rows are TASKS (TRFUNCTION Q): TRKORR is the task, STRKORR the
    " request it belongs to - the other way round, as it was, bus_tr_add
    " wrote the keys under the request number
    LOOP AT <table> INTO <line>.

      UNASSIGN <value>.
      ASSIGN COMPONENT 'TRKORR' OF STRUCTURE <line> TO <value>.
      IF <value> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      ls_data-task = <value>.

      UNASSIGN <value>.

      ASSIGN COMPONENT 'STRKORR' OF STRUCTURE <line> TO <value>.
      IF <value> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      ls_data-transport = <value>.

      UNASSIGN <value>.

      INSERT ls_data INTO TABLE mt_data.

    ENDLOOP.

  ENDMETHOD.

  METHOD bus_tr_read.

    IF check_abap_cloud( ).

      " Cloud: XCO_CP_CTS=>TRANSPORTS->WHERE( task, owner, modifiable,
      " customizing task )->RESOLVE( request ), then the tasks of each
      " request that belong to the user - the rows bus_tr_add records on
      DATA lt_filter_c TYPE STANDARD TABLE OF REF TO object WITH EMPTY KEY.
      DATA lo_req_c    TYPE REF TO object.
      DATA lo_task_c   TYPE REF TO object.
      DATA lv_user_c   TYPE c LENGTH 12.
      FIELD-SYMBOLS <lt_req_c>  TYPE ANY TABLE.
      FIELD-SYMBOLS <lt_task_c> TYPE ANY TABLE.
      FIELD-SYMBOLS <lo_any_c>  TYPE any.
      FIELD-SYMBOLS <prop_c>    TYPE any.
      FIELD-SYMBOLS <pcomp_c>   TYPE any.
      FIELD-SYMBOLS <owner_c>   TYPE any.
      TRY.
          lv_user_c = sy-uname.
          DATA(lo_filter_c) = dyn_static( `XCO_CP_TRANSPORT=>FILTER` ).
          INSERT dyn_call_obj( obj  = lo_filter_c
                               name = `KIND`
                               arg  = dyn_call_obj( obj  = dyn_static( `XCO_CP_TRANSPORT=>KIND` )
                                                    name = `TASK` ) ) INTO TABLE lt_filter_c.
          INSERT dyn_call_obj( obj  = lo_filter_c
                               name = `OWNER`
                               arg  = dyn_call_obj( obj  = dyn_static( `XCO_CP_ABAP_SQL=>CONSTRAINT` )
                                                    name = `EQUAL`
                                                    arg  = lv_user_c ) ) INTO TABLE lt_filter_c.
          INSERT dyn_call_obj( obj  = lo_filter_c
                               name = `STATUS`
                               arg  = dyn_call_obj( obj  = dyn_static( `XCO_CP_TRANSPORT=>STATUS` )
                                                    name = `MODIFIABLE` ) ) INTO TABLE lt_filter_c.
          INSERT dyn_call_obj( obj  = lo_filter_c
                               name = `TYPE`
                               arg  = dyn_call_obj( obj  = dyn_static( `XCO_CP_TRANSPORT=>TYPE` )
                                                    name = `CUSTOMIZING_TASK` ) ) INTO TABLE lt_filter_c.

          DATA(lr_req_c) = dyn_call( obj  = dyn_call_obj( obj  = dyn_static( `XCO_CP_CTS=>TRANSPORTS` )
                                                          name = `WHERE`
                                                          arg  = lt_filter_c )
                                     name = `RESOLVE`
                                     arg  = dyn_call_obj( obj  = dyn_static( `XCO_CP_TRANSPORT=>RESOLUTION` )
                                                          name = `REQUEST` ) ).
          ASSIGN lr_req_c->* TO <lt_req_c>.

          LOOP AT <lt_req_c> ASSIGNING <lo_any_c>.
            lo_req_c ?= <lo_any_c>.
            DATA(ls_data_c) = VALUE ty_s_transport( ).
            ls_data_c-transport = xco_text( dyn_call( obj  = lo_req_c
                                                      name = `VALUE` ) ).
            DATA(lr_prop_c) = dyn_call( obj  = dyn_call_obj( obj  = lo_req_c
                                                             name = `PROPERTIES` )
                                        name = `GET` ).
            ASSIGN lr_prop_c->* TO <prop_c>.
            ASSIGN COMPONENT `SHORT_DESCRIPTION` OF STRUCTURE <prop_c> TO <pcomp_c>.
            IF sy-subrc = 0.
              ls_data_c-short_description = <pcomp_c>.
            ENDIF.

            DATA(lr_task_c) = dyn_call( obj  = lo_req_c
                                        name = `GET_TASKS` ).
            ASSIGN lr_task_c->* TO <lt_task_c>.
            LOOP AT <lt_task_c> ASSIGNING <lo_any_c>.
              lo_task_c ?= <lo_any_c>.
              " the owner is an object with the user name as attribute NAME
              DATA(lr_owner_c) = dyn_call( obj  = dyn_call_obj( obj  = lo_task_c
                                                                name = `PROPERTIES` )
                                           name = `GET_OWNER` ).
              ASSIGN lr_owner_c->* TO <owner_c>.
              DATA lo_owner_c TYPE REF TO object.
              lo_owner_c ?= <owner_c>.
              UNASSIGN <pcomp_c>.
              ASSIGN lo_owner_c->(`NAME`) TO <pcomp_c>.
              IF <pcomp_c> IS NOT ASSIGNED OR <pcomp_c> <> lv_user_c.
                CONTINUE.
              ENDIF.
              ls_data_c-task = xco_text( dyn_call( obj  = lo_task_c
                                                   name = `VALUE` ) ).
              INSERT ls_data_c INTO TABLE mt_data.
            ENDLOOP.
          ENDLOOP.

        CATCH cx_root INTO DATA(lx_read_c).
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = lx_read_c.
      ENDTRY.

    ELSE.

      DATA lo_tab  TYPE REF TO data.
      DATA lo_line TYPE REF TO data.

      FIELD-SYMBOLS <table> TYPE STANDARD TABLE.
      FIELD-SYMBOLS <line>  TYPE any.
      FIELD-SYMBOLS <value> TYPE any.

      _read_e070( CHANGING mt_data = mt_data ).
      " no task - an empty dynamic WHERE would read every text of E07T
      IF mt_data IS INITIAL.
        RETURN.
      ENDIF.

      DATA(table_name) = 'E07T'.

      TRY.
          DATA(t_comp) = rtti_get_t_attri_by_table_name( table_name ).

          DATA(new_struct_desc) = cl_abap_structdescr=>create( t_comp ).

          DATA(new_table_desc) = cl_abap_tabledescr=>create( p_line_type  = new_struct_desc
                                                             p_table_kind = cl_abap_tabledescr=>tablekind_std ).

          CREATE DATA lo_tab TYPE HANDLE new_table_desc.
          CREATE DATA lo_line TYPE HANDLE new_struct_desc.

          ASSIGN lo_tab->* TO <table>.
          ASSIGN lo_line->* TO <line>.

          DATA(index) = 0.

          " the description shown is the one of the request
          LOOP AT mt_data INTO DATA(line).
            index = index + 1.
            IF index = 1.
              DATA(where) = |TRKORR EQ { filter_sql_quote( line-transport ) }|.
            ELSE.
              where = |{ where } OR TRKORR EQ { filter_sql_quote( line-transport ) }|.
            ENDIF.
            where = |( { where } )|.
          ENDLOOP.

          SELECT trkorr,
                 langu,
                 as4text
            FROM (table_name)
            WHERE (where)
            ORDER BY trkorr, langu
            INTO TABLE @<table>.
          IF sy-subrc <> 0.
            RETURN.
          ENDIF.

        CATCH cx_root ##NO_HANDLER.
      ENDTRY.

      IF <table> IS NOT ASSIGNED.
        RETURN.
      ENDIF.

      " every task of a request gets its text - the logon language wins,
      " another language only fills a text that is still empty
      LOOP AT <table> INTO <line>.

        UNASSIGN <value>.
        ASSIGN COMPONENT 'TRKORR' OF STRUCTURE <line> TO <value>.
        IF <value> IS NOT ASSIGNED.
          CONTINUE.
        ENDIF.
        DATA(lv_trkorr) = CONV sxco_transport( <value> ).

        UNASSIGN <value>.
        ASSIGN COMPONENT 'LANGU' OF STRUCTURE <line> TO <value>.
        DATA(lv_logon_langu) = xsdbool( <value> IS ASSIGNED AND <value> = sy-langu ).

        UNASSIGN <value>.
        ASSIGN COMPONENT 'AS4TEXT' OF STRUCTURE <line> TO <value>.
        IF <value> IS NOT ASSIGNED.
          CONTINUE.
        ENDIF.

        LOOP AT mt_data ASSIGNING FIELD-SYMBOL(<ls_data>) WHERE transport = lv_trkorr.
          IF <ls_data>-short_description IS INITIAL OR lv_logon_langu = abap_true.
            <ls_data>-short_description = <value>.
          ENDIF.
        ENDLOOP.

      ENDLOOP.

    ENDIF.

  ENDMETHOD.

  METHOD set_mandt.

    FIELD-SYMBOLS <tab>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line> TYPE any.

    ASSIGN ir_data->* TO <tab>.

    LOOP AT <tab> ASSIGNING <line>.

      FIELD-SYMBOLS <row> TYPE any.
      UNASSIGN <row>.
      ASSIGN COMPONENT `MANDT` OF STRUCTURE <line> TO <row>.
      IF <row> IS ASSIGNED.

        TRY.
            <row> = sy-mandt.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.

      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD bal_search.

    IF check_abap_cloud( ).
      TRY.
          DATA(lt_logs_s) = bal_cloud_load( object      = object
                                            subobject   = subobject
                                            id          = id
                                            date_from   = date_from
                                            date_to     = date_to
                                            header_only = abap_true ).
          LOOP AT lt_logs_s INTO DATA(lo_log_s).
            DATA(ls_hdr_c) = VALUE ty_s_bal_header( ).
            ls_hdr_c-log_handle = dyn_text( obj   = lo_log_s
                                                  names = `GET_HANDLE` ).
            DATA(lo_header_s) = dyn_call_obj( obj  = lo_log_s
                                              name = `GET_HEADER` ).
            ls_hdr_c-object = dyn_text( obj   = lo_header_s
                                              names = `OBJECT,GET_OBJECT` ).
            ls_hdr_c-subobject = dyn_text( obj   = lo_header_s
                                                 names = `SUBOBJECT,GET_SUBOBJECT` ).
            ls_hdr_c-external_id = dyn_text( obj   = lo_header_s
                                                   names = `EXTERNAL_ID,GET_EXTERNAL_ID` ).
            ls_hdr_c-user = dyn_text( obj   = lo_header_s
                                            names = `CREATE_USER,USER_NAME,USER_ID,GET_CREATE_USER` ).
            DATA(lv_stamp_s) = bal_cloud_stamp( dyn_text( obj   = lo_header_s
                                                                names = `CREATE_TIMESTAMP,TIMESTAMP,GET_CREATE_TIMESTAMP` ) ).
            IF lv_stamp_s IS NOT INITIAL.
              CONVERT TIME STAMP lv_stamp_s TIME ZONE `UTC`
                      INTO DATE ls_hdr_c-log_date TIME ls_hdr_c-log_time.
            ENDIF.
            " the user is no criterion of the released filter: compared here,
            " where the header tells it
            IF user IS NOT INITIAL AND ls_hdr_c-user IS NOT INITIAL
                AND to_upper( ls_hdr_c-user ) <> to_upper( user ).
              CONTINUE.
            ENDIF.
            INSERT ls_hdr_c INTO TABLE result.
          ENDLOOP.

        CATCH cx_root INTO DATA(lx_search_c).
          " a failed search is no empty result - the on-premise branch and
          " bal_read raise the same way
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = lx_search_c.
      ENDTRY.
      RETURN.
    ENDIF.

    " Standard ABAP: use BAL_DB_SEARCH
    DATA lr_filter  TYPE REF TO data.
    DATA lr_headers TYPE REF TO data.
    FIELD-SYMBOLS <filter>  TYPE any.
    " generic: BALHDR_T is read by bal_std_load_handles the same way
    FIELD-SYMBOLS <headers> TYPE ANY TABLE.
    FIELD-SYMBOLS <header>  TYPE any.
    FIELD-SYMBOLS <comp>    TYPE any.

    TRY.
        lr_filter = bal_std_build_filter( object    = object
                                          subobject = subobject
                                          id        = id ).
        ASSIGN lr_filter->* TO <filter>.

        IF date_from IS NOT INITIAL OR date_to IS NOT INITIAL.
          bal_std_filter_add( EXPORTING comp   = `ALDATE`
                                        value  = COND d( WHEN date_from IS NOT INITIAL THEN date_from ELSE '19000101' )
                                        option = `BT`
                                        high   = COND d( WHEN date_to IS NOT INITIAL THEN date_to ELSE sy-datum )
                              CHANGING  filter = <filter> ).
        ENDIF.
        bal_std_filter_add( EXPORTING comp   = `ALUSER`
                                      value  = user
                            CHANGING  filter = <filter> ).

        lr_headers = bal_std_search( <filter> ).
        " LOG_NOT_FOUND: nothing matches the filter
        IF lr_headers IS NOT BOUND.
          RETURN.
        ENDIF.
        ASSIGN lr_headers->* TO <headers>.

        LOOP AT <headers> ASSIGNING <header>.
          DATA(ls_hdr) = VALUE ty_s_bal_header( ).
          ASSIGN COMPONENT `LOG_HANDLE` OF STRUCTURE <header> TO <comp>.
          IF sy-subrc = 0. ls_hdr-log_handle = <comp>. ENDIF.
          ASSIGN COMPONENT `OBJECT` OF STRUCTURE <header> TO <comp>.
          IF sy-subrc = 0. ls_hdr-object = <comp>. ENDIF.
          ASSIGN COMPONENT `SUBOBJECT` OF STRUCTURE <header> TO <comp>.
          IF sy-subrc = 0. ls_hdr-subobject = <comp>. ENDIF.
          ASSIGN COMPONENT `EXTNUMBER` OF STRUCTURE <header> TO <comp>.
          IF sy-subrc = 0. ls_hdr-external_id = <comp>. ENDIF.
          ASSIGN COMPONENT `ALDATE` OF STRUCTURE <header> TO <comp>.
          IF sy-subrc = 0. ls_hdr-log_date = <comp>. ENDIF.
          ASSIGN COMPONENT `ALTIME` OF STRUCTURE <header> TO <comp>.
          IF sy-subrc = 0. ls_hdr-log_time = <comp>. ENDIF.
          ASSIGN COMPONENT `ALUSER` OF STRUCTURE <header> TO <comp>.
          IF sy-subrc = 0. ls_hdr-user = <comp>. ENDIF.
          ASSIGN COMPONENT `MSG_CNT_AL` OF STRUCTURE <header> TO <comp>.
          IF sy-subrc = 0. ls_hdr-msg_count = <comp>. ENDIF.
          INSERT ls_hdr INTO TABLE result.
        ENDLOOP.

      CATCH cx_root INTO DATA(lx_search).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = lx_search.
    ENDTRY.

  ENDMETHOD.

  METHOD bal_read_latest.

    DATA(lt_msgs) = bal_read( object    = object
                              subobject = subobject
                              id        = id ).
    " the logs come in the order of their handles, not of their age: the
    " newest message is the one with the latest time stamp (filled
    " on-premise - on ABAP Cloud the order stays as read)
    SORT lt_msgs STABLE BY timestampl.
    IF lt_msgs IS NOT INITIAL.
      result = lt_msgs[ lines( lt_msgs ) ].
    ENDIF.

  ENDMETHOD.

  METHOD bal_read_by_type.

    DATA(lt_all) = bal_read( object    = object
                             subobject = subobject
                             id        = id ).

    LOOP AT lt_all INTO DATA(ls_msg)
         WHERE type = msg_type.
      INSERT ls_msg INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD bal_count.

    DATA(lt_msgs) = bal_read( object    = object
                              subobject = subobject
                              id        = id ).
    result = lines( lt_msgs ).

  ENDMETHOD.

  METHOD bal_read.

    IF check_abap_cloud( ).

      TRY.
          DATA(lt_logs_r) = bal_cloud_load( object    = object
                                            subobject = subobject
                                            id        = id ).
          LOOP AT lt_logs_r INTO DATA(lo_log_r).
            INSERT LINES OF bal_cloud_read_items( lo_log_r ) INTO TABLE result.
          ENDLOOP.

        CATCH cx_root INTO DATA(lx_read_c).
          " a failed read is no empty log - as in the on-premise branch
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = lx_read_c.
      ENDTRY.

    ELSE.

      DATA lr_handles TYPE REF TO data.
      FIELD-SYMBOLS <handles> TYPE ANY TABLE.

      TRY.
          lr_handles = bal_std_load_handles( object    = object
                                             subobject = subobject
                                             id        = id ).
          IF lr_handles IS NOT BOUND.
            RETURN.
          ENDIF.
          ASSIGN lr_handles->* TO <handles>.
          result = bal_std_read_msgs( <handles> ).
          " a read keeps nothing in memory: the logs it loaded go out
          " again - a log that was there before (written or changed in this
          " session and not saved yet) stays
          IF gr_bal_std_loaded IS BOUND.
            FIELD-SYMBOLS <loaded_r> TYPE ANY TABLE.
            ASSIGN gr_bal_std_loaded->* TO <loaded_r>.
            bal_std_refresh( <loaded_r> ).
            CLEAR gr_bal_std_loaded.
          ENDIF.

        CATCH cx_root INTO DATA(lx_read).
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = lx_read.
      ENDTRY.

    ENDIF.

  ENDMETHOD.

  METHOD bal_read_by_handle.

    DATA(lv_handle) = c_trim( log_handle ).
    IF lv_handle IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `bal_read_by_handle: no log handle`.
    ENDIF.

    IF check_abap_cloud( ).

      TRY.
          DATA(lt_param) = VALUE abap_parmbind_tab( ( name  = `HANDLE`
                                                      kind  = cl_abap_objectdescr=>exporting
                                                      value = REF #( lv_handle ) ) ).
          DATA(lo_log) = dyn_call_obj( obj     = bal_cloud_db( )
                                       name    = `LOAD_LOG`
                                       t_param = lt_param ).
          result = bal_cloud_read_items( lo_log ).
        CATCH cx_root INTO DATA(lx_handle_c).
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = lx_handle_c.
      ENDTRY.

    ELSE.

      DATA lv_fm      TYPE string.
      DATA lr_handles TYPE REF TO data.
      FIELD-SYMBOLS <handles> TYPE ANY TABLE.
      FIELD-SYMBOLS <handle>  TYPE any.

      TRY.
          CREATE DATA lr_handles TYPE ('BAL_T_LOGH').
          ASSIGN lr_handles->* TO <handles>.
          DATA lr_line TYPE REF TO data.
          CREATE DATA lr_line TYPE ('BALLOGHNDL').
          ASSIGN lr_line->* TO <handle>.
          <handle> = lv_handle.
          INSERT <handle> INTO TABLE <handles>.

          " a log already in memory (LOG_ALREADY_LOADED, sy-subrc 3) is read
          " from there
          lv_fm = `BAL_DB_LOAD`.
          CALL FUNCTION lv_fm
            EXPORTING
              i_t_log_handle     = <handles>
            EXCEPTIONS
              no_logs_specified  = 1
              log_not_found      = 2
              log_already_loaded = 3
              error_message      = 4
              OTHERS             = 5.
          DATA(lv_load_subrc) = sy-subrc.
          IF lv_load_subrc <> 0 AND lv_load_subrc <> 3.
            RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
              EXPORTING
                val = |bal_read_by_handle: log { lv_handle } not found (BAL_DB_LOAD sy-subrc { lv_load_subrc })|.
          ENDIF.
          result = bal_std_read_msgs( <handles> ).
          " loaded here (sy-subrc 0): out of memory again - a log that was
          " in memory already (3) belongs to whoever put it there
          IF lv_load_subrc = 0.
            bal_std_refresh( <handles> ).
          ENDIF.

        CATCH z2ui5_cx_utk_util_error INTO DATA(lx_own).
          RAISE EXCEPTION lx_own.
        CATCH cx_root INTO DATA(lx_handle).
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = lx_handle.
      ENDTRY.

    ENDIF.

  ENDMETHOD.

  METHOD tr_get_user_requests.

    IF check_abap_cloud( ).
      " Cloud: XCO_CP_CTS=>TRANSPORTS->WHERE( owner, status modifiable )
      " ->RESOLVE( request ), as the template in bus_tr_read
      DATA lt_filter TYPE STANDARD TABLE OF REF TO object WITH EMPTY KEY.
      DATA lo_tr     TYPE REF TO object.
      FIELD-SYMBOLS <lt_transports> TYPE ANY TABLE.
      FIELD-SYMBOLS <lo_tr>         TYPE any.
      FIELD-SYMBOLS <prop>          TYPE any.
      FIELD-SYMBOLS <pcomp>         TYPE any.
      TRY.
          DATA lv_user_c TYPE c LENGTH 12.
          lv_user_c = COND #( WHEN user IS NOT INITIAL THEN user ELSE sy-uname ).

          DATA(lo_tr_filter) = dyn_static( `XCO_CP_TRANSPORT=>FILTER` ).
          DATA(lo_constraint) = dyn_call_obj( obj  = dyn_static( `XCO_CP_ABAP_SQL=>CONSTRAINT` )
                                              name = `EQUAL`
                                              arg  = lv_user_c ).
          INSERT dyn_call_obj( obj  = lo_tr_filter
                               name = `OWNER`
                               arg  = lo_constraint ) INTO TABLE lt_filter.
          INSERT dyn_call_obj( obj  = lo_tr_filter
                               name = `STATUS`
                               arg  = dyn_call_obj( obj  = dyn_static( `XCO_CP_TRANSPORT=>STATUS` )
                                                    name = `MODIFIABLE` ) ) INTO TABLE lt_filter.

          DATA(lo_query) = dyn_call_obj( obj  = dyn_static( `XCO_CP_CTS=>TRANSPORTS` )
                                         name = `WHERE`
                                         arg  = lt_filter ).
          DATA(lr_transports) = dyn_call( obj  = lo_query
                                          name = `RESOLVE`
                                          arg  = dyn_call_obj( obj  = dyn_static( `XCO_CP_TRANSPORT=>RESOLUTION` )
                                                               name = `REQUEST` ) ).
          ASSIGN lr_transports->* TO <lt_transports>.

          LOOP AT <lt_transports> ASSIGNING <lo_tr>.
            lo_tr ?= <lo_tr>.
            DATA(ls_req_c) = VALUE ty_s_tr_request( owner  = lv_user_c
                                                    status = `D` ).
            ls_req_c-trkorr = xco_text( dyn_call( obj  = lo_tr
                                                  name = `VALUE` ) ).
            DATA(lr_prop) = dyn_call( obj  = dyn_call_obj( obj  = lo_tr
                                                           name = `PROPERTIES` )
                                      name = `GET` ).
            ASSIGN lr_prop->* TO <prop>.
            ASSIGN COMPONENT `SHORT_DESCRIPTION` OF STRUCTURE <prop> TO <pcomp>.
            IF sy-subrc = 0.
              ls_req_c-description = <pcomp>.
            ENDIF.
            ls_req_c-type = xco_text( dyn_call( obj  = lo_tr
                                                name = `GET_TYPE` ) ).
            IF request_type IS NOT INITIAL AND ls_req_c-type <> request_type.
              CONTINUE.
            ENDIF.
            INSERT ls_req_c INTO TABLE result.
          ENDLOOP.

        CATCH cx_root INTO DATA(lx_requests_c).
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = lx_requests_c.
      ENDTRY.
      RETURN.
    ENDIF.

    " Standard ABAP: dynamic SELECT from E070, the texts from E07T
    DATA lv_user  TYPE c LENGTH 12.
    DATA lv_type  TYPE c LENGTH 1.
    DATA lr_data  TYPE REF TO data.
    FIELD-SYMBOLS <tab>   TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>   TYPE any.
    FIELD-SYMBOLS <comp>  TYPE any.

    TRY.
        lv_user = user.
        lv_type = request_type.

        DATA(lv_tab1) = `E070`.
        DATA(lv_tab2) = `E07T`.
        DATA(lv_where) = |AS4USER = { filter_sql_quote( lv_user ) } AND TRSTATUS IN ('D','L')|.

        " First read transports from E070
        DATA(lt_comp) = rtti_get_t_attri_by_table_name( lv_tab1 ).
        DATA(lo_struct) = cl_abap_structdescr=>create( lt_comp ).
        DATA(lo_table) = cl_abap_tabledescr=>create( lo_struct ).
        CREATE DATA lr_data TYPE HANDLE lo_table.
        ASSIGN lr_data->* TO <tab>.

        SELECT trkorr, as4user, trstatus, trfunction
          FROM (lv_tab1)
          WHERE (lv_where)
          ORDER BY trkorr
          INTO CORRESPONDING FIELDS OF TABLE @<tab>.

        LOOP AT <tab> ASSIGNING <row>.
          DATA(ls_req) = VALUE ty_s_tr_request( ).
          ASSIGN COMPONENT `TRKORR` OF STRUCTURE <row> TO <comp>.
          IF sy-subrc = 0. ls_req-trkorr = <comp>. ENDIF.
          ASSIGN COMPONENT `AS4USER` OF STRUCTURE <row> TO <comp>.
          IF sy-subrc = 0. ls_req-owner = <comp>. ENDIF.
          ASSIGN COMPONENT `TRSTATUS` OF STRUCTURE <row> TO <comp>.
          IF sy-subrc = 0. ls_req-status = <comp>. ENDIF.
          ASSIGN COMPONENT `TRFUNCTION` OF STRUCTURE <row> TO <comp>.
          IF sy-subrc = 0. ls_req-type = <comp>. ENDIF.

          IF lv_type IS NOT INITIAL AND ls_req-type <> lv_type.
            CONTINUE.
          ENDIF.

          INSERT ls_req INTO TABLE result.
        ENDLOOP.

        " the texts in one SELECT per 50 requests instead of one per request
        TYPES:
          BEGIN OF ty_s_text,
            trkorr  TYPE c LENGTH 20,
            as4text TYPE c LENGTH 60,
          END OF ty_s_text.
        DATA lt_text TYPE STANDARD TABLE OF ty_s_text WITH EMPTY KEY.
        DATA lt_part TYPE STANDARD TABLE OF ty_s_text WITH EMPTY KEY.
        DATA(lv_keys) = ``.
        DATA(lv_count) = 0.
        DATA(lv_index) = 0.
        LOOP AT result INTO ls_req.
          lv_index = lv_index + 1.
          lv_keys = COND #( WHEN lv_keys IS INITIAL THEN |TRKORR = { filter_sql_quote( ls_req-trkorr ) }|
                            ELSE |{ lv_keys } OR TRKORR = { filter_sql_quote( ls_req-trkorr ) }| ).
          lv_count = lv_count + 1.
          IF lv_count = 50 OR lv_index = lines( result ).
            lv_where = |LANGU = { filter_sql_quote( sy-langu ) } AND ( { lv_keys } )|.
            CLEAR lt_part.
            SELECT trkorr, as4text
              FROM (lv_tab2)
              WHERE (lv_where)
              ORDER BY trkorr
              INTO CORRESPONDING FIELDS OF TABLE @lt_part.
            INSERT LINES OF lt_part INTO TABLE lt_text.
            CLEAR lv_keys.
            lv_count = 0.
          ENDIF.
        ENDLOOP.

        LOOP AT result REFERENCE INTO DATA(lr_req).
          LOOP AT lt_text INTO DATA(ls_text) WHERE trkorr = lr_req->trkorr.
            lr_req->description = ls_text-as4text.
            EXIT.
          ENDLOOP.
        ENDLOOP.

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD tr_get_description.

    IF check_abap_cloud( ).
      " Cloud: XCO_CP_CTS=>TRANSPORT->FOR( )->PROPERTIES( )->GET( )
      FIELD-SYMBOLS <prop_d>  TYPE any.
      FIELD-SYMBOLS <pcomp_d> TYPE any.
      TRY.
          DATA(lr_prop_d) = dyn_call( obj  = dyn_call_obj( obj  = xco_transport( trkorr )
                                                           name = `PROPERTIES` )
                                      name = `GET` ).
          ASSIGN lr_prop_d->* TO <prop_d>.
          ASSIGN COMPONENT `SHORT_DESCRIPTION` OF STRUCTURE <prop_d> TO <pcomp_d>.
          IF sy-subrc = 0.
            result = <pcomp_d>.
          ENDIF.
        CATCH cx_root INTO DATA(lx_descr_c).
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = lx_descr_c.
      ENDTRY.
      RETURN.
    ENDIF.

    " Standard: dynamic SELECT from E07T
    DATA lv_trkorr TYPE c LENGTH 20.
    lv_trkorr = trkorr.

    TRY.
        DATA(lv_tab) = `E07T`.
        DATA(lv_where) = |TRKORR = { filter_sql_quote( lv_trkorr ) } AND LANGU = { filter_sql_quote( sy-langu ) }|.

        SELECT SINGLE as4text
          FROM (lv_tab)
          WHERE (lv_where)
          INTO @result.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD tr_is_released.

    IF check_abap_cloud( ).
      " Cloud: XCO_CP_CTS=>TRANSPORT->FOR( )->GET_STATUS( ), compared with
      " XCO_CP_TRANSPORT=>STATUS->RELEASED. A failure raises - it read as
      " "not released"
      TRY.
          DATA(lo_status_r) = dyn_call_obj( obj  = xco_transport( trkorr )
                                            name = `GET_STATUS` ).
          DATA(lo_released) = dyn_call_obj( obj  = dyn_static( `XCO_CP_TRANSPORT=>STATUS` )
                                            name = `RELEASED` ).
          result = xsdbool( lo_status_r = lo_released ).
          IF result = abap_false.
            " not the same instance - the same value then
            TRY.
                result = xsdbool( xco_text( REF #( lo_status_r ) ) = xco_text( REF #( lo_released ) ) ).
              CATCH z2ui5_cx_utk_util_error ##NO_HANDLER.
            ENDTRY.
          ENDIF.
        CATCH cx_root INTO DATA(lx_status_c).
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = lx_status_c.
      ENDTRY.
      RETURN.
    ENDIF.

    " Standard: dynamic SELECT from E070
    DATA lv_trkorr TYPE c LENGTH 20.
    DATA lv_status TYPE c LENGTH 1.
    lv_trkorr = trkorr.

    TRY.
        DATA(lv_tab) = `E070`.
        DATA(lv_where) = |TRKORR = { filter_sql_quote( lv_trkorr ) }|.

        SELECT SINGLE trstatus
          FROM (lv_tab)
          WHERE (lv_where)
          INTO @lv_status.
        " R released, N released with import protection for repaired
        " objects - N read as not released
        result = xsdbool( lv_status = `R` OR lv_status = `N` ).
      CATCH cx_root.
        result = abap_false.
    ENDTRY.

  ENDMETHOD.

  METHOD tr_create.

    " Create an empty transport request (default type `T` = transport of copies).
    " Uses the released class CL_ADT_CTS_MANAGEMENT, available on standard ABAP
    " (>= 7.51) and ABAP Cloud. Called dynamically so the source stays compilable
    " on all targets - on releases where the class is missing a clean
    " z2ui5_cx_util_error is raised instead of a short dump.
    TRY.

        DATA lr_header TYPE REF TO data.
        FIELD-SYMBOLS <header> TYPE any.
        FIELD-SYMBOLS <trkorr> TYPE any.
        DATA lv_class TYPE string.

        CREATE DATA lr_header TYPE (`TRWBO_REQUEST_HEADER`).
        ASSIGN lr_header->* TO <header>.

        lv_class = `CL_ADT_CTS_MANAGEMENT`.
        CALL METHOD (lv_class)=>(`CREATE_EMPTY_REQUEST`)
          EXPORTING
            iv_type           = type
            iv_text           = text
            iv_target         = target
          IMPORTING
            es_request_header = <header>.

        ASSIGN COMPONENT `TRKORR` OF STRUCTURE <header> TO <trkorr>.
        result = <trkorr>.

      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            previous = x.
    ENDTRY.

  ENDMETHOD.

  METHOD tr_release.

    " a request number as the modules type it - a CLIKE actual of another
    " length or a string is a type conflict of the dynamic call
    DATA lv_trkorr_c TYPE c LENGTH 20.
    lv_trkorr_c = trkorr.

    " Release a transport request via the released CTS REST API
    " (CL_CTS_REST_API_FACTORY). Works on standard ABAP and ABAP Cloud.
    TRY.

        DATA lo_api   TYPE REF TO object.
        DATA lv_class TYPE string.

        lv_class = `CL_CTS_REST_API_FACTORY`.
        CALL METHOD (lv_class)=>(`CREATE_INSTANCE`)
          RECEIVING
            result = lo_api.

        CALL METHOD lo_api->(`RELEASE`)
          EXPORTING
            iv_trkorr       = lv_trkorr_c
            iv_ignore_locks = ignore_locks.

      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            previous = x.
    ENDTRY.

  ENDMETHOD.

  METHOD tr_copy_objects.

    " a request number as the modules type it - a CLIKE actual of another
    " length or a string is a type conflict of the dynamic call
    DATA lv_source_c TYPE c LENGTH 20.
    lv_source_c = source.
    DATA lv_dest_c TYPE c LENGTH 20.
    lv_dest_c = destination.

    " Copying objects between requests relies on the classic transport
    " functions (TR_COPY_COMM) which are not released on ABAP Cloud.
    IF check_abap_cloud( ).
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `tr_copy_objects is not supported on ABAP Cloud`.
    ENDIF.

    " Copy all objects/commands of a source request (and its tasks) into a
    " target request via the classic transport functions. Called dynamically
    " so the statement stays compilable on ABAP Cloud as well, even though the
    " function modules only exist on-premise.
    TRY.

        DATA lr_headers TYPE REF TO data.
        FIELD-SYMBOLS <headers> TYPE ANY TABLE.
        FIELD-SYMBOLS <header>  TYPE any.
        FIELD-SYMBOLS <trkorr>  TYPE any.
        FIELD-SYMBOLS <strkorr> TYPE any.
        DATA lv_fm TYPE string.

        CREATE DATA lr_headers TYPE (`TRWBO_REQUEST_HEADERS`).
        ASSIGN lr_headers->* TO <headers>.

        lv_fm = `TR_READ_REQUEST_WITH_TASKS`.
        CALL FUNCTION lv_fm
          EXPORTING
            iv_trkorr          = lv_source_c
          IMPORTING
            et_request_headers = <headers>
          EXCEPTIONS
            invalid_input      = 1
            error_message      = 2
            OTHERS             = 2.
        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = `TR_READ_REQUEST_WITH_TASKS failed`.
        ENDIF.

        LOOP AT <headers> ASSIGNING <header>.

          ASSIGN COMPONENT `TRKORR`  OF STRUCTURE <header> TO <trkorr>.
          ASSIGN COMPONENT `STRKORR` OF STRUCTURE <header> TO <strkorr>.
          IF <trkorr> <> source AND <strkorr> <> source.
            CONTINUE.
          ENDIF.

          lv_fm = `TR_COPY_COMM`.
          CALL FUNCTION lv_fm
            EXPORTING
              wi_dialog                = abap_false
              wi_trkorr_from           = <trkorr>
              wi_trkorr_to             = lv_dest_c
              wi_without_documentation = abap_false
            EXCEPTIONS
              error_message            = 1
              OTHERS                   = 1.
          IF sy-subrc <> 0.
            RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
              EXPORTING
                val = `TR_COPY_COMM failed`.
          ENDIF.

        ENDLOOP.

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx_known).
        RAISE EXCEPTION lx_known.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            previous = x.
    ENDTRY.

  ENDMETHOD.

  METHOD tr_import.

    DATA lv_system  TYPE c LENGTH 10.
    DATA lv_client  TYPE c LENGTH 3.
    DATA lv_seconds TYPE i VALUE 1.
    DATA lv_fm      TYPE string.

    " Importing transports via TMS (TMS_MGR_*) is not available on ABAP Cloud.
    IF check_abap_cloud( ).
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `tr_import is not supported on ABAP Cloud`.
    ENDIF.

    " The target system may be given as `SYSTEM` or `SYSTEM.CLIENT`; an
    " explicit client parameter takes precedence, otherwise the current
    " client is used.
    SPLIT target_system AT `.` INTO lv_system lv_client.
    IF lv_client IS INITIAL.
      lv_client = COND #( WHEN client IS NOT INITIAL THEN client ELSE sy-mandt ).
    ENDIF.

    TRY.
        DATA(lv_tries) = max_wait_seconds.
        DO.
          result = tr_import_call( trkorr         = trkorr
                                   system         = lv_system
                                   client         = lv_client
                                   ignore_version = ignore_version
                                   destination    = destination ).
          " 152: the request is not in the import queue of the target yet -
          " a request released a moment ago reaches it after a while
          IF result <> 152 OR lv_tries <= 0.
            EXIT.
          ENDIF.
          lv_tries = lv_tries - 1.
          " WAIT UP TO is no statement of ABAP Cloud, where this class has
          " to activate as well: the pause is a function module by name
          TRY.
              lv_fm = `ENQUE_SLEEP`.
              CALL FUNCTION lv_fm
                EXPORTING
                  seconds       = lv_seconds
                EXCEPTIONS
                  error_message = 2
                  OTHERS        = 1.
            CATCH cx_root ##NO_HANDLER.
          ENDTRY.
        ENDDO.

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx_known).
        RAISE EXCEPTION lx_known.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            previous = x.
    ENDTRY.

  ENDMETHOD.

  METHOD tr_check_status.

    " a request number as the modules type it - a CLIKE actual of another
    " length or a string is a type conflict of the dynamic call
    DATA lv_trkorr_c TYPE c LENGTH 20.
    lv_trkorr_c = trkorr.

    " Reading the transport log (TR_READ_GLOBAL_INFO_OF_REQUEST) is not
    " available on ABAP Cloud.
    IF check_abap_cloud( ).
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `tr_check_status is not supported on ABAP Cloud`.
    ENDIF.

    " Read the import status (imported flag + return code) of a request in a
    " given system via the classic transport log API.
    TRY.

        DATA lr_settings TYPE REF TO data.
        DATA lr_cofile   TYPE REF TO data.
        DATA lr_sysline  TYPE REF TO data.
        FIELD-SYMBOLS <settings> TYPE any.
        FIELD-SYMBOLS <systems>  TYPE ANY TABLE.
        FIELD-SYMBOLS <sysline>  TYPE any.
        FIELD-SYMBOLS <cofile>   TYPE any.
        FIELD-SYMBOLS <comp>     TYPE any.
        DATA lv_fm TYPE string.

        CREATE DATA lr_settings TYPE (`CTSLG_SETTINGS`).
        ASSIGN lr_settings->* TO <settings>.
        ASSIGN COMPONENT `SYSTEMS` OF STRUCTURE <settings> TO <systems>.

        CREATE DATA lr_sysline LIKE LINE OF <systems>.
        ASSIGN lr_sysline->* TO <sysline>.
        <sysline> = system.
        INSERT <sysline> INTO TABLE <systems>.

        CREATE DATA lr_cofile TYPE (`CTSLG_COFILE`).
        ASSIGN lr_cofile->* TO <cofile>.

        " ERROR_MESSAGE: a MESSAGE TYPE E of the module would end the
        " request where no CATCH reaches it
        lv_fm = `TR_READ_GLOBAL_INFO_OF_REQUEST`.
        CALL FUNCTION lv_fm
          EXPORTING
            iv_trkorr     = lv_trkorr_c
            is_settings   = <settings>
          IMPORTING
            es_cofile     = <cofile>
          EXCEPTIONS
            error_message = 2.
        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |TR_READ_GLOBAL_INFO_OF_REQUEST failed (sy-subrc { sy-subrc })|.
        ENDIF.

        ASSIGN COMPONENT `EXISTS` OF STRUCTURE <cofile> TO <comp>.
        IF <comp> = abap_false.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = `request does not exist in target system`.
        ENDIF.

        ASSIGN COMPONENT `IMPORTED` OF STRUCTURE <cofile> TO <comp>.
        imported = <comp>.
        ASSIGN COMPONENT `RC` OF STRUCTURE <cofile> TO <comp>.
        rc = <comp>.

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx_known).
        RAISE EXCEPTION lx_known.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            previous = x.
    ENDTRY.

  ENDMETHOD.

  METHOD dyn_call.

    DATA lo_descr  TYPE REF TO cl_abap_typedescr.
    DATA lo_class  TYPE REF TO cl_abap_objectdescr.
    DATA lo_owner  TYPE REF TO cl_abap_objectdescr.
    DATA lo_type   TYPE REF TO cl_abap_datadescr.
    DATA lv_member TYPE string.
    DATA lt_param  TYPE abap_parmbind_tab.
    DATA lr_arg    TYPE REF TO data.
    FIELD-SYMBOLS <ls_method> TYPE abap_methdescr.
    FIELD-SYMBOLS <ls_param>  TYPE abap_parmdescr.
    FIELD-SYMBOLS <attr>      TYPE any.
    FIELD-SYMBOLS <arg>       TYPE any.

    DATA(lv_name) = to_upper( name ).
    DATA(lv_class_name) = to_upper( CONV string( class_name ) ).
    IF obj IS BOUND.
      " REFERENCE_IS_INITIAL - see rtti_get_t_attri_by_oref
      cl_abap_typedescr=>describe_by_object_ref( EXPORTING  p_object_ref         = obj
                                                 RECEIVING  p_descr_ref          = lo_descr
                                                 EXCEPTIONS reference_is_initial = 1
                                                            OTHERS               = 2 ).
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = `RTTI_REFERENCE_IS_INITIAL`.
      ENDIF.
      lo_class ?= lo_descr.
    ELSE.
      lo_class ?= rtti_describe_by_name( lv_class_name ).
    ENDIF.
    lo_owner = lo_class.

    ASSIGN lo_class->methods[ name = lv_name ] TO <ls_method>.
    IF <ls_method> IS ASSIGNED.
      lv_member = lv_name.
    ELSE.
      LOOP AT lo_class->interfaces INTO DATA(ls_intf).
        lo_owner ?= rtti_describe_by_name( ls_intf-name ).
        UNASSIGN <ls_method>.
        ASSIGN lo_owner->methods[ name = lv_name ] TO <ls_method>.
        IF <ls_method> IS ASSIGNED.
          lv_member = |{ ls_intf-name }~{ lv_name }|.
          EXIT.
        ENDIF.
      ENDLOOP.
    ENDIF.

    IF lv_member IS INITIAL.
      " no method - an attribute (XCO: `transport->objects->all`)
      IF obj IS BOUND.
        ASSIGN obj->(lv_name) TO <attr>.
      ELSE.
        DATA(lv_static) = |{ lv_class_name }=>{ lv_name }|.
        ASSIGN (lv_static) TO <attr>.
      ENDIF.
      IF <attr> IS NOT ASSIGNED AND obj IS BOUND.
        LOOP AT lo_class->interfaces INTO ls_intf.
          DATA(lv_attr) = |{ ls_intf-name }~{ lv_name }|.
          UNASSIGN <attr>.
          ASSIGN obj->(lv_attr) TO <attr>.
          IF <attr> IS ASSIGNED.
            EXIT.
          ENDIF.
        ENDLOOP.
      ENDIF.
      IF <attr> IS NOT ASSIGNED.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |{ lo_class->get_relative_name( ) } has no member { lv_name }|.
      ENDIF.
      result = REF #( <attr> ).
      RETURN.
    ENDIF.

    " the values the caller passes in: typed like the parameter - a dynamic
    " call does not convert, a string for a CHAR parameter is a dump
    LOOP AT t_param INTO DATA(ls_in).
      UNASSIGN <ls_param>.
      ASSIGN <ls_method>-parameters[ name = to_upper( ls_in-name ) ] TO <ls_param>.
      IF <ls_param> IS ASSIGNED AND ls_in-kind = cl_abap_objectdescr=>exporting AND ls_in-value IS BOUND.
        " PARAMETER_NOT_FOUND and METHOD_NOT_FOUND are classic exceptions:
        " called functionally, they end the program where no CATCH sees them
        lo_owner->get_method_parameter_type( EXPORTING  p_method_name       = <ls_method>-name
                                                        p_parameter_name    = <ls_param>-name
                                             RECEIVING  p_descr_ref         = lo_type
                                             EXCEPTIONS parameter_not_found = 1
                                                        method_not_found    = 2
                                                        OTHERS              = 3 ).
        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |DYN_CALL: no type for parameter { <ls_param>-name } of { <ls_method>-name }|.
        ENDIF.
        ASSIGN ls_in-value->* TO <arg>.
        ls_in-value = dyn_value( type = lo_type
                                 val  = <arg> ).
        UNASSIGN <arg>.
      ENDIF.
      ls_in-name = to_upper( ls_in-name ).
      INSERT ls_in INTO TABLE lt_param.
    ENDLOOP.
    LOOP AT <ls_method>-parameters ASSIGNING <ls_param>.

      IF line_exists( lt_param[ name = <ls_param>-name ] ).
        CONTINUE.
      ENDIF.

      " every parameter of the method has a type - see the loop above
      lo_owner->get_method_parameter_type( EXPORTING  p_method_name       = <ls_method>-name
                                                      p_parameter_name    = <ls_param>-name
                                           RECEIVING  p_descr_ref         = lo_type
                                           EXCEPTIONS parameter_not_found = 1
                                                      method_not_found    = 2
                                                      OTHERS              = 3 ).
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |DYN_CALL: no type for parameter { <ls_param>-name } of { <ls_method>-name }|.
      ENDIF.

      IF <ls_param>-parm_kind = cl_abap_objectdescr=>returning.
        CREATE DATA result TYPE HANDLE lo_type.
        INSERT VALUE #( name  = <ls_param>-name
                        kind  = cl_abap_objectdescr=>receiving
                        value = result ) INTO TABLE lt_param.

      ELSEIF <ls_param>-parm_kind = cl_abap_objectdescr=>importing
          AND arg IS SUPPLIED
          AND lr_arg IS NOT BOUND
          AND ( ( arg_name IS INITIAL AND <ls_param>-is_optional = abap_false )
             OR <ls_param>-name = to_upper( arg_name ) ).
        lr_arg = dyn_value( type = lo_type
                            val  = arg ).
        INSERT VALUE #( name  = <ls_param>-name
                        kind  = cl_abap_objectdescr=>exporting
                        value = lr_arg ) INTO TABLE lt_param.
      ENDIF.

    ENDLOOP.

    IF obj IS BOUND.
      CALL METHOD obj->(lv_member)
        PARAMETER-TABLE lt_param.
    ELSE.
      CALL METHOD (lv_class_name)=>(lv_member)
        PARAMETER-TABLE lt_param.
    ENDIF.

  ENDMETHOD.

  METHOD dyn_value.

    DATA lr_line TYPE REF TO data.
    FIELD-SYMBOLS <value> TYPE any.
    FIELD-SYMBOLS <lt_out> TYPE ANY TABLE.
    FIELD-SYMBOLS <lt_in>  TYPE ANY TABLE.
    FIELD-SYMBOLS <line>   TYPE any.
    FIELD-SYMBOLS <ls_in>  TYPE any.

    TRY.
        CREATE DATA result TYPE HANDLE type.
      CATCH cx_sy_create_data_error.
        " a generic parameter (CLIKE, ANY, DATA): the value as it is
        result = REF #( val ).
        RETURN.
    ENDTRY.
    ASSIGN result->* TO <value>.

    CASE type->kind.
      WHEN cl_abap_typedescr=>kind_ref.
        <value> ?= val.
      WHEN cl_abap_typedescr=>kind_table.
        " a table of filters and the like: one cast per line
        DATA(lo_line_type) = CAST cl_abap_tabledescr( type )->get_table_line_type( ).
        ASSIGN <value> TO <lt_out>.
        ASSIGN val TO <lt_in>.
        LOOP AT <lt_in> ASSIGNING <ls_in>.
          CREATE DATA lr_line TYPE HANDLE lo_line_type.
          ASSIGN lr_line->* TO <line>.
          CASE lo_line_type->kind.
            WHEN cl_abap_typedescr=>kind_ref.
              <line> ?= <ls_in>.
            WHEN cl_abap_typedescr=>kind_struct.
              MOVE-CORRESPONDING <ls_in> TO <line>.
            WHEN OTHERS.
              <line> = <ls_in>.
          ENDCASE.
          INSERT <line> INTO TABLE <lt_out>.
        ENDLOOP.
      WHEN cl_abap_typedescr=>kind_struct.
        IF cl_abap_typedescr=>describe_by_data( val )->kind = cl_abap_typedescr=>kind_struct.
          MOVE-CORRESPONDING val TO <value>.
        ELSE.
          <value> = val.
        ENDIF.
      WHEN OTHERS.
        <value> = val.
    ENDCASE.

  ENDMETHOD.

  METHOD dyn_call_obj.

    FIELD-SYMBOLS <obj> TYPE any.

    IF arg IS SUPPLIED.
      DATA(lr_value) = dyn_call( obj        = obj
                                 class_name = class_name
                                 name       = name
                                 arg        = arg
                                 arg_name   = arg_name
                                 t_param    = t_param ).
    ELSE.
      lr_value = dyn_call( obj        = obj
                           class_name = class_name
                           name       = name
                           t_param    = t_param ).
    ENDIF.
    IF lr_value IS NOT BOUND.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ name } returns nothing|.
    ENDIF.
    ASSIGN lr_value->* TO <obj>.
    result ?= <obj>.

  ENDMETHOD.

  METHOD dyn_static.

    FIELD-SYMBOLS <obj> TYPE any.

    ASSIGN (val) TO <obj>.
    IF <obj> IS NOT ASSIGNED.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ val } is not available|.
    ENDIF.
    result ?= <obj>.

  ENDMETHOD.

  METHOD xco_transport.

    DATA lv_trkorr TYPE c LENGTH 20.

    lv_trkorr = trkorr.
    result = dyn_call_obj( obj  = dyn_static( `XCO_CP_CTS=>TRANSPORT` )
                           name = `FOR`
                           arg  = lv_trkorr ).

  ENDMETHOD.

  METHOD xco_text.

    DATA lo_obj TYPE REF TO object.
    FIELD-SYMBOLS <value> TYPE any.

    IF val IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN val->* TO <value>.

    IF cl_abap_typedescr=>describe_by_data( <value> )->kind <> cl_abap_typedescr=>kind_ref.
      result = <value>.
      RETURN.
    ENDIF.

    lo_obj ?= <value>.
    IF lo_obj IS NOT BOUND.
      RETURN.
    ENDIF.
    TRY.
        result = xco_text( dyn_call( obj  = lo_obj
                                     name = `VALUE` ) ).
      CATCH z2ui5_cx_utk_util_error.
        result = xco_text( dyn_call( obj  = lo_obj
                                     name = `NAME` ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD bal_cloud_build_filter.

    DATA lv_ts    TYPE timestamp.
    DATA lv_tsiso TYPE string.

    DATA(lv_object)    = CONV string( object ).
    DATA(lv_subobject) = CONV string( subobject ).
    DATA(lv_id)        = CONV string( id ).

    " the interval as time stamps in UTC: a packed time stamp first, an
    " ISO text for a parameter typed UTCLONG. Checked before the filter is
    " built, as cal_add_workdays checks: a date that is no day of the
    " calendar (20240230) is not converted, and the time stamp stayed as it
    " was - an initial start (bal_search: every log up to date_to) or an
    " end equal to the start (no log at all)
    DATA(lv_from) = COND d( WHEN date_from IS NOT INITIAL THEN date_from ELSE '19000101' ).
    DATA(lv_to)   = COND d( WHEN date_to IS NOT INITIAL THEN date_to ELSE '99991231' ).
    IF check_is_date_valid( |{ lv_from(4) }-{ lv_from+4(2) }-{ lv_from+6(2) }| ) = abap_false.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |Application log: date_from { lv_from } is no valid date|.
    ENDIF.
    IF check_is_date_valid( |{ lv_to(4) }-{ lv_to+4(2) }-{ lv_to+6(2) }| ) = abap_false.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |Application log: date_to { lv_to } is no valid date|.
    ENDIF.
    CONVERT DATE lv_from TIME '000000' INTO TIME STAMP lv_ts TIME ZONE `UTC`.
    DATA(lv_ts_from) = lv_ts.
    CONVERT DATE lv_to TIME '235959' INTO TIME STAMP lv_ts TIME ZONE `UTC`.
    DATA(lv_ts_to) = lv_ts.

    result = dyn_call_obj( class_name = `CL_BALI_LOG_FILTER`
                           name       = `CREATE` ).
    dyn_call( obj     = result
              name    = `SET_DESCRIPTOR`
              t_param = VALUE #( kind = cl_abap_objectdescr=>exporting
                                 ( name = `OBJECT`      value = REF #( lv_object ) )
                                 ( name = `SUBOBJECT`   value = REF #( lv_subobject ) )
                                 ( name = `EXTERNAL_ID` value = REF #( lv_id ) ) ) ).

    IF date_from IS INITIAL AND date_to IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        dyn_call( obj     = result
                  name    = `SET_TIME_INTERVAL`
                  t_param = VALUE #( kind = cl_abap_objectdescr=>exporting
                                     ( name = `START_TIME` value = REF #( lv_ts_from ) )
                                     ( name = `END_TIME`   value = REF #( lv_ts_to ) ) ) ).
      CATCH cx_root.
        lv_tsiso = |{ lv_from(4) }-{ lv_from+4(2) }-{ lv_from+6(2) }T00:00:00|.
        DATA(lv_tsiso_to) = |{ lv_to(4) }-{ lv_to+4(2) }-{ lv_to+6(2) }T23:59:59|.
        " no fallback to an unrestricted filter: a delete would hit every log
        dyn_call( obj     = result
                  name    = `SET_TIME_INTERVAL`
                  t_param = VALUE #( kind = cl_abap_objectdescr=>exporting
                                     ( name = `START_TIME` value = REF #( lv_tsiso ) )
                                     ( name = `END_TIME`   value = REF #( lv_tsiso_to ) ) ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD bal_cloud_load.

    DATA lo_log TYPE REF TO object.
    FIELD-SYMBOLS <logs> TYPE ANY TABLE.
    FIELD-SYMBOLS <log>  TYPE any.

    DATA(lo_filter) = bal_cloud_build_filter( object    = object
                                              subobject = subobject
                                              id        = id
                                              date_from = date_from
                                              date_to   = date_to ).
    DATA(lv_header_only) = header_only.
    DATA(lt_param) = VALUE abap_parmbind_tab( ).
    IF header_only = abap_true.
      INSERT VALUE #( name  = `READ_ONLY_HEADER`
                      kind  = cl_abap_objectdescr=>exporting
                      value = REF #( lv_header_only ) ) INTO TABLE lt_param.
    ENDIF.
    DATA(lr_logs) = dyn_call( obj      = bal_cloud_db( )
                              name     = `LOAD_LOGS_VIA_FILTER`
                              arg      = lo_filter
                              arg_name = `FILTER`
                              t_param  = lt_param ).
    IF lr_logs IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN lr_logs->* TO <logs>.
    LOOP AT <logs> ASSIGNING <log>.
      lo_log ?= <log>.
      INSERT lo_log INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD bal_cloud_db.

    result = dyn_call_obj( class_name = `CL_BALI_LOG_DB`
                           name       = `GET_INSTANCE` ).

  ENDMETHOD.

  METHOD dyn_text.

    FIELD-SYMBOLS <value> TYPE any.

    SPLIT names AT `,` INTO TABLE DATA(lt_names).
    LOOP AT lt_names INTO DATA(lv_name).
      TRY.
          DATA(lr_value) = dyn_call( obj  = obj
                                     name = lv_name ).
          IF lr_value IS BOUND.
            ASSIGN lr_value->* TO <value>.
            result = |{ <value> }|.
            RETURN.
          ENDIF.
        CATCH cx_root ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD bal_cloud_stamp.

    " a packed time stamp or an ISO text - the digits in their order
    " (no regex: POSIX is deprecated, PCRE is not there before 7.55)
    DATA lv_digits TYPE string.
    DATA(lv_text) = CONV string( val ).
    DATA(lv_off) = 0.
    WHILE lv_off < strlen( lv_text ).
      IF lv_text+lv_off(1) CA `0123456789`.
        lv_digits = lv_digits && lv_text+lv_off(1).
      ENDIF.
      lv_off = lv_off + 1.
    ENDWHILE.
    IF strlen( lv_digits ) < 14.
      RETURN.
    ENDIF.
    IF strlen( lv_digits ) > 21.
      lv_digits = lv_digits(21).
    ENDIF.
    IF strlen( lv_digits ) > 14.
      result = |{ lv_digits(14) }.{ lv_digits+14 }|.
    ELSE.
      result = lv_digits.
    ENDIF.

  ENDMETHOD.

  METHOD bal_cloud_read_items.

    FIELD-SYMBOLS <items> TYPE ANY TABLE.
    FIELD-SYMBOLS <entry> TYPE any.
    FIELD-SYMBOLS <item>  TYPE any.
    DATA lo_item TYPE REF TO object.

    DATA(lr_items) = dyn_call( obj  = log
                               name = `GET_ALL_ITEMS` ).
    ASSIGN lr_items->* TO <items>.
    LOOP AT <items> ASSIGNING <entry>.
      ASSIGN COMPONENT `ITEM` OF STRUCTURE <entry> TO <item>.
      IF sy-subrc <> 0 OR <item> IS INITIAL.
        CONTINUE.
      ENDIF.
      lo_item ?= <item>.
      " the getters are attributes of the released interfaces -
      " a method of the same purpose is the fallback
      DATA(ls_msg) = VALUE ty_s_msg(
          text = dyn_text( obj   = lo_item
                                 names = `GET_MESSAGE_TEXT` )
          type = dyn_text( obj   = lo_item
                                 names = `SEVERITY,GET_SEVERITY` )
          id   = dyn_text( obj   = lo_item
                                 names = `ID,MESSAGE_ID,GET_MESSAGE_ID` )
          no   = dyn_text( obj   = lo_item
                                 names = `NUMBER,MESSAGE_NUMBER,GET_MESSAGE_NUMBER` )
          v1   = dyn_text( obj   = lo_item
                                 names = `VARIABLE_1,GET_MESSAGE_VARIABLE_1` )
          v2   = dyn_text( obj   = lo_item
                                 names = `VARIABLE_2,GET_MESSAGE_VARIABLE_2` )
          v3   = dyn_text( obj   = lo_item
                                 names = `VARIABLE_3,GET_MESSAGE_VARIABLE_3` )
          v4   = dyn_text( obj   = lo_item
                                 names = `VARIABLE_4,GET_MESSAGE_VARIABLE_4` )
          timestampl = bal_cloud_stamp( dyn_text( obj   = lo_item
                                                        names = `TIMESTAMP,GET_TIMESTAMP` ) ) ).
      IF ls_msg-no CO `0123456789` AND ls_msg-no IS NOT INITIAL.
        ls_msg-no = |{ CONV i( ls_msg-no ) WIDTH = 3 ALIGN = RIGHT PAD = `0` }|.
      ENDIF.
      INSERT ls_msg INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD bal_std_read_msgs.

    DATA lv_fm     TYPE string.
    DATA lr_single TYPE REF TO data.
    DATA lr_msgh   TYPE REF TO data.
    DATA lr_msg    TYPE REF TO data.
    " generic: the table kinds of the DDIC types BAL_T_LOGH / BAL_T_MSGH
    " are not ours to assume - a SORTED vs STANDARD mismatch is a dump
    FIELD-SYMBOLS <handle> TYPE any.
    FIELD-SYMBOLS <single> TYPE ANY TABLE.
    FIELD-SYMBOLS <msgh>   TYPE ANY TABLE.
    FIELD-SYMBOLS <mh>     TYPE any.
    FIELD-SYMBOLS <msg>    TYPE any.

    CREATE DATA lr_single TYPE ('BAL_T_LOGH').
    ASSIGN lr_single->* TO <single>.
    CREATE DATA lr_msgh TYPE ('BAL_T_MSGH').
    ASSIGN lr_msgh->* TO <msgh>.
    CREATE DATA lr_msg TYPE ('BAL_S_MSG').
    ASSIGN lr_msg->* TO <msg>.

    LOOP AT handles ASSIGNING <handle>.

      CLEAR <single>.
      INSERT <handle> INTO TABLE <single>.

      CLEAR <msgh>.
      lv_fm = `BAL_GLB_SEARCH_MSG`.
      CALL FUNCTION lv_fm
        EXPORTING
          i_t_log_handle = <single>
        IMPORTING
          e_t_msg_handle = <msgh>
        EXCEPTIONS
          error_message  = 2
          OTHERS         = 1.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      LOOP AT <msgh> ASSIGNING <mh>.
        CLEAR <msg>.
        lv_fm = `BAL_LOG_MSG_READ`.
        CALL FUNCTION lv_fm
          EXPORTING
            i_s_msg_handle = <mh>
          IMPORTING
            e_s_msg        = <msg>
          EXCEPTIONS
            error_message  = 2
            OTHERS         = 1.
        IF sy-subrc = 0.
          INSERT bal_std_map_msg( <msg> ) INTO TABLE result.
        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD bal_std_load_handles.

    DATA lv_fm      TYPE string.
    DATA lr_filter  TYPE REF TO data.
    DATA lr_headers TYPE REF TO data.
    DATA lr_latest  TYPE REF TO data.
    DATA lr_newest  TYPE REF TO data.
    DATA lv_newest  TYPE string.
    DATA lv_key     TYPE string.
    FIELD-SYMBOLS <filter>  TYPE any.
    " generic: BALHDR_T and BAL_T_LOGH are typed STANDARD in bal_search and
    " bal_read - with SORTED here one of the two sides could only dump
    FIELD-SYMBOLS <headers> TYPE ANY TABLE.
    FIELD-SYMBOLS <latest>  TYPE ANY TABLE.
    FIELD-SYMBOLS <header>  TYPE any.
    FIELD-SYMBOLS <comp>    TYPE any.
    FIELD-SYMBOLS <handles> TYPE ANY TABLE.

    lr_filter = bal_std_build_filter( object    = object
                                      subobject = subobject
                                      id        = id ).
    ASSIGN lr_filter->* TO <filter>.

    CLEAR gr_bal_std_loaded.
    lr_headers = bal_std_search( <filter> ).
    IF lr_headers IS NOT BOUND.
      RETURN.
    ENDIF.
    ASSIGN lr_headers->* TO <headers>.

    " the newest log by date, time and number - BAL_DB_SEARCH does not
    " return them by age, and the first one was an arbitrary old log
    IF latest_only = abap_true AND lines( <headers> ) > 1.
      LOOP AT <headers> ASSIGNING <header>.
        CLEAR lv_key.
        ASSIGN COMPONENT `ALDATE` OF STRUCTURE <header> TO <comp>.
        IF sy-subrc = 0.
          lv_key = |{ <comp> }|.
        ENDIF.
        ASSIGN COMPONENT `ALTIME` OF STRUCTURE <header> TO <comp>.
        IF sy-subrc = 0.
          lv_key = |{ lv_key }{ <comp> }|.
        ENDIF.
        ASSIGN COMPONENT `LOGNUMBER` OF STRUCTURE <header> TO <comp>.
        IF sy-subrc = 0.
          lv_key = |{ lv_key }{ <comp> }|.
        ENDIF.
        IF lr_newest IS NOT BOUND OR lv_key > lv_newest.
          lv_newest = lv_key.
          lr_newest = REF #( <header> ).
        ENDIF.
      ENDLOOP.
      CREATE DATA lr_latest TYPE ('BALHDR_T').
      ASSIGN lr_latest->* TO <latest>.
      ASSIGN lr_newest->* TO <header>.
      INSERT <header> INTO TABLE <latest>.
      ASSIGN lr_latest->* TO <headers>.
    ENDIF.

    CREATE DATA result TYPE ('BAL_T_LOGH').
    ASSIGN result->* TO <handles>.

    lv_fm = `BAL_DB_LOAD`.
    CALL FUNCTION lv_fm
      EXPORTING
        i_t_log_header = <headers>
      IMPORTING
        e_t_log_handle = <handles>
      EXCEPTIONS
        error_message  = 2
        OTHERS         = 1.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |BAL_DB_LOAD failed (sy-subrc { sy-subrc })|.
    ENDIF.

    " what this call loaded: a read takes exactly these out of memory again
    CREATE DATA gr_bal_std_loaded TYPE ('BAL_T_LOGH').
    ASSIGN gr_bal_std_loaded->* TO FIELD-SYMBOL(<loaded>).
    <loaded> = <handles>.

    " a log already in memory (written or read before in this session) is
    " not loaded again and its handle is not returned - it comes from the
    " header, or the log would be missing from bal_read and bal_update
    " would create a second one
    LOOP AT <headers> ASSIGNING <header>.
      ASSIGN COMPONENT `LOG_HANDLE` OF STRUCTURE <header> TO <comp>.
      IF sy-subrc <> 0 OR <comp> IS INITIAL.
        CONTINUE.
      ENDIF.
      DATA(lv_found) = abap_false.
      LOOP AT <handles> ASSIGNING FIELD-SYMBOL(<known>).
        IF <known> = <comp>.
          lv_found = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.
      IF lv_found = abap_false.
        INSERT <comp> INTO TABLE <handles>.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD bal_std_search.

    DATA lv_fm TYPE string.
    FIELD-SYMBOLS <headers> TYPE ANY TABLE.

    CREATE DATA result TYPE ('BALHDR_T').
    ASSIGN result->* TO <headers>.

    lv_fm = `BAL_DB_SEARCH`.
    CALL FUNCTION lv_fm
      EXPORTING
        i_s_log_filter     = filter
      IMPORTING
        e_t_log_header     = <headers>
      EXCEPTIONS
        log_not_found      = 1
        no_filter_criteria = 2
        error_message      = 3
        OTHERS             = 4.
    DATA(lv_subrc) = sy-subrc.
    " LOG_NOT_FOUND: nothing matches the filter. Every other failure is a
    " search that was not made - it read as "no log", and a delete then
    " deleted nothing without a word
    IF lv_subrc = 2.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `BAL_DB_SEARCH failed: no filter criteria - give an object, a subobject, an id, a date or a user`.
    ELSEIF lv_subrc > 2.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |BAL_DB_SEARCH failed (sy-subrc { lv_subrc })|.
    ENDIF.
    IF lv_subrc <> 0 OR <headers> IS INITIAL.
      CLEAR result.
    ENDIF.

  ENDMETHOD.

  METHOD bal_std_build_filter.

    FIELD-SYMBOLS <filter> TYPE any.

    CREATE DATA result TYPE ('BAL_S_LFIL').
    ASSIGN result->* TO <filter>.

    bal_std_filter_add( EXPORTING comp   = `OBJECT`
                                  value  = object
                        CHANGING  filter = <filter> ).
    bal_std_filter_add( EXPORTING comp   = `SUBOBJECT`
                                  value  = subobject
                        CHANGING  filter = <filter> ).
    bal_std_filter_add( EXPORTING comp   = `EXTNUMBER`
                                  value  = id
                        CHANGING  filter = <filter> ).

  ENDMETHOD.

  METHOD bal_std_filter_add.

    DATA lr_line TYPE REF TO data.
    FIELD-SYMBOLS <range> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>  TYPE any.
    FIELD-SYMBOLS <comp>  TYPE any.

    IF value IS INITIAL.
      RETURN.
    ENDIF.

    ASSIGN COMPONENT comp OF STRUCTURE filter TO <range>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    CREATE DATA lr_line LIKE LINE OF <range>.
    ASSIGN lr_line->* TO <line>.
    ASSIGN COMPONENT `SIGN` OF STRUCTURE <line> TO <comp>.
    <comp> = `I`.
    ASSIGN COMPONENT `OPTION` OF STRUCTURE <line> TO <comp>.
    <comp> = option.
    ASSIGN COMPONENT `LOW` OF STRUCTURE <line> TO <comp>.
    <comp> = value.
    IF high IS NOT INITIAL.
      ASSIGN COMPONENT `HIGH` OF STRUCTURE <line> TO <comp>.
      <comp> = high.
    ENDIF.
    INSERT <line> INTO TABLE <range>.

  ENDMETHOD.

  METHOD bal_std_map_msg.

    FIELD-SYMBOLS <comp> TYPE any.

    ASSIGN COMPONENT `MSGTY` OF STRUCTURE msg TO <comp>.
    IF sy-subrc = 0.
      result-type = <comp>.
    ENDIF.
    ASSIGN COMPONENT `MSGID` OF STRUCTURE msg TO <comp>.
    IF sy-subrc = 0.
      result-id = <comp>.
    ENDIF.
    ASSIGN COMPONENT `MSGNO` OF STRUCTURE msg TO <comp>.
    IF sy-subrc = 0.
      result-no = <comp>.
    ENDIF.
    ASSIGN COMPONENT `MSGV1` OF STRUCTURE msg TO <comp>.
    IF sy-subrc = 0.
      result-v1 = <comp>.
    ENDIF.
    ASSIGN COMPONENT `MSGV2` OF STRUCTURE msg TO <comp>.
    IF sy-subrc = 0.
      result-v2 = <comp>.
    ENDIF.
    ASSIGN COMPONENT `MSGV3` OF STRUCTURE msg TO <comp>.
    IF sy-subrc = 0.
      result-v3 = <comp>.
    ENDIF.
    ASSIGN COMPONENT `MSGV4` OF STRUCTURE msg TO <comp>.
    IF sy-subrc = 0.
      result-v4 = <comp>.
    ENDIF.
    ASSIGN COMPONENT `TIME_STMP` OF STRUCTURE msg TO <comp>.
    IF sy-subrc = 0.
      result-timestampl = <comp>.
    ENDIF.
    " the problem class of the message (1 very important ... 4 additional
    " information, initial: none given) - ty_s_msg has no field for it, so
    " it travels in the meta data, also when it is initial
    ASSIGN COMPONENT `PROBCLASS` OF STRUCTURE msg TO <comp>.
    IF sy-subrc = 0.
      INSERT VALUE #( n = `PROBCLASS`
                      v = condense( CONV string( <comp> ) ) ) INTO TABLE result-t_meta.
    ENDIF.

    " text_get types the variables as the message needs them - the
    " module got the strings of ty_s_msg
    IF result-id IS INITIAL.
      result-text = result-v1.
    ELSE.
      result-text = text_get( msgid = result-id
                              msgno = result-no
                              v1    = result-v1
                              v2    = result-v2
                              v3    = result-v3
                              v4    = result-v4 ).
    ENDIF.

  ENDMETHOD.

  METHOD lock_set.

    lock_call_function( EXPORTING val     = val
                                  t_param = t_param
                        IMPORTING result  = result ).

  ENDMETHOD.

  METHOD lock_get_dequeue_by_enqueue.

    result = replace( val  = c_trim_upper( val )
                      sub  = `ENQUEUE_`
                      with = `DEQUEUE_` ).

  ENDMETHOD.

  METHOD lock_read.

    DATA lr_enq TYPE REF TO data.
    FIELD-SYMBOLS <lt_enq>   TYPE STANDARD TABLE.
    FIELD-SYMBOLS <ls_enq>   TYPE any.
    FIELD-SYMBOLS <lv_value> TYPE any.
    DATA lv_client     TYPE c LENGTH 3.
    DATA lv_name       TYPE c LENGTH 30.
    DATA lv_uname      TYPE c LENGTH 12.
    DATA lt_param      TYPE abap_func_parmbind_tab.
    DATA ls_param      TYPE abap_func_parmbind.
    DATA lt_exception  TYPE abap_func_excpbind_tab.
    DATA ls_exception  TYPE abap_func_excpbind.
    DATA lv_function   TYPE string.
    DATA ls_lock       TYPE ty_s_lock.

    x_raise_on_cloud( `lock_read` ).

    TRY.
        CREATE DATA lr_enq TYPE STANDARD TABLE OF (`SEQG3`).
        ASSIGN lr_enq->* TO <lt_enq>.

        IF client IS INITIAL.
          lv_client = context_get_sy( )-mandt.
        ELSE.
          lv_client = client.
        ENDIF.
        " table and user names are upper case in the lock table - a name
        " given in lower case found no entry
        lv_name  = to_upper( lock_object ).
        lv_uname = to_upper( user ).

        ls_param-name = `GCLIENT`.
        ls_param-kind = abap_func_exporting.
        ls_param-value = REF #( lv_client ).
        INSERT ls_param INTO TABLE lt_param.

        ls_param-name = `GNAME`.
        ls_param-value = REF #( lv_name ).
        INSERT ls_param INTO TABLE lt_param.

        ls_param-name = `GUNAME`.
        ls_param-value = REF #( lv_uname ).
        INSERT ls_param INTO TABLE lt_param.

        ls_param-name = `ENQ`.
        ls_param-kind = abap_func_tables.
        ls_param-value = REF #( <lt_enq> ).
        INSERT ls_param INTO TABLE lt_param.

        ls_exception-name  = `ERROR_MESSAGE`.
        ls_exception-value = 4.
        INSERT ls_exception INTO TABLE lt_exception.
        ls_exception-name  = `OTHERS`.
        ls_exception-value = 4.
        INSERT ls_exception INTO TABLE lt_exception.

        lv_function = `ENQUEUE_READ`.
        CALL FUNCTION lv_function
          PARAMETER-TABLE lt_param
          EXCEPTION-TABLE lt_exception.
        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error EXPORTING val = `LOCK_READ_FAILED`.
        ENDIF.

        LOOP AT <lt_enq> ASSIGNING <ls_enq>.
          CLEAR ls_lock.
          ASSIGN COMPONENT `GNAME` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            ls_lock-lock_object = <lv_value>.
          ENDIF.
          ASSIGN COMPONENT `GARG` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            ls_lock-argument = <lv_value>.
          ENDIF.
          ASSIGN COMPONENT `GUNAME` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            ls_lock-user = <lv_value>.
          ENDIF.
          ASSIGN COMPONENT `GMODE` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            ls_lock-mode = <lv_value>.
          ENDIF.
          ASSIGN COMPONENT `GCLIENT` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            ls_lock-client = <lv_value>.
          ENDIF.
          ASSIGN COMPONENT `GTDATE` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            ls_lock-date = <lv_value>.
          ENDIF.
          ASSIGN COMPONENT `GTTIME` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            ls_lock-time = <lv_value>.
          ENDIF.
          ASSIGN COMPONENT `GUSR` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            ls_lock-owner = <lv_value>.
          ENDIF.
          ASSIGN COMPONENT `GUSRVB` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            ls_lock-owner_vb = <lv_value>.
          ENDIF.
          INSERT ls_lock INTO TABLE result.
        ENDLOOP.

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx_error).
        RAISE EXCEPTION lx_error.
      CATCH cx_root INTO DATA(lx_root).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error EXPORTING val = lx_root.
    ENDTRY.

  ENDMETHOD.

  METHOD lock_delete.

    lock_call_function( EXPORTING val     = lock_get_dequeue_by_enqueue( val )
                                  t_param = t_param
                        IMPORTING result  = result ).

  ENDMETHOD.

  METHOD lock_delete_entries.

    DATA lr_enq TYPE REF TO data.
    FIELD-SYMBOLS <lt_enq>   TYPE STANDARD TABLE.
    FIELD-SYMBOLS <ls_enq>   TYPE any.
    FIELD-SYMBOLS <lv_value> TYPE any.
    DATA lr_row        TYPE REF TO data.
    DATA ls_lock       TYPE ty_s_lock.
    DATA lv_check_upd  TYPE i.
    DATA lv_subrc      TYPE sy-subrc.
    DATA lt_param      TYPE abap_func_parmbind_tab.
    DATA ls_param      TYPE abap_func_parmbind.
    DATA lt_exception  TYPE abap_func_excpbind_tab.
    DATA ls_exception  TYPE abap_func_excpbind.
    DATA lv_function   TYPE string.

    " the lock table is not there on ABAP Cloud: abap_false read as
    " "ENQUE_DELETE refused them"
    x_raise_on_cloud( `lock_delete_entries` ).

    TRY.
        CREATE DATA lr_enq TYPE STANDARD TABLE OF (`SEQG3`).
        ASSIGN lr_enq->* TO <lt_enq>.
        CREATE DATA lr_row TYPE (`SEQG3`).
        ASSIGN lr_row->* TO <ls_enq>.

        LOOP AT t_lock INTO ls_lock.
          CLEAR <ls_enq>.
          ASSIGN COMPONENT `GNAME` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            <lv_value> = ls_lock-lock_object.
          ENDIF.
          ASSIGN COMPONENT `GARG` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            <lv_value> = ls_lock-argument.
          ENDIF.
          ASSIGN COMPONENT `GUNAME` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            <lv_value> = ls_lock-user.
          ENDIF.
          ASSIGN COMPONENT `GMODE` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            <lv_value> = ls_lock-mode.
          ENDIF.
          ASSIGN COMPONENT `GCLIENT` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            <lv_value> = ls_lock-client.
          ENDIF.
          ASSIGN COMPONENT `GUSR` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            <lv_value> = ls_lock-owner.
          ENDIF.
          ASSIGN COMPONENT `GUSRVB` OF STRUCTURE <ls_enq> TO <lv_value>.
          IF sy-subrc = 0.
            <lv_value> = ls_lock-owner_vb.
          ENDIF.
          INSERT <ls_enq> INTO TABLE <lt_enq>.
        ENDLOOP.

        IF <lt_enq> IS INITIAL.
          result = abap_true.
          RETURN.
        ENDIF.

        ls_param-name = `CHECK_UPD_REQUESTS`.
        ls_param-kind = abap_func_exporting.
        ls_param-value = REF #( lv_check_upd ).
        INSERT ls_param INTO TABLE lt_param.

        ls_param-name = `SUBRC`.
        ls_param-kind = abap_func_importing.
        ls_param-value = REF #( lv_subrc ).
        INSERT ls_param INTO TABLE lt_param.

        ls_param-name = `ENQ`.
        ls_param-kind = abap_func_tables.
        ls_param-value = REF #( <lt_enq> ).
        INSERT ls_param INTO TABLE lt_param.

        ls_exception-name  = `ERROR_MESSAGE`.
        ls_exception-value = 4.
        INSERT ls_exception INTO TABLE lt_exception.
        ls_exception-name  = `OTHERS`.
        ls_exception-value = 4.
        INSERT ls_exception INTO TABLE lt_exception.

        lv_function = `ENQUE_DELETE`.
        CALL FUNCTION lv_function
          PARAMETER-TABLE lt_param
          EXCEPTION-TABLE lt_exception.

        result = xsdbool( sy-subrc = 0 AND lv_subrc = 0 ).

      CATCH cx_root.
        result = abap_false.
    ENDTRY.

  ENDMETHOD.

  METHOD auth_check.

    DATA lv_object   TYPE c LENGTH 10.
    DATA lv_field    TYPE c LENGTH 10.
    DATA lv_value    TYPE c LENGTH 40.
    DATA lv_activity TYPE c LENGTH 2.

    lv_object   = object.
    lv_field    = field.
    lv_value    = value.
    lv_activity = activity.

    " an object without the field ACTVT (S_ADMI_FCD, S_TCODE) is checked
    " with an empty activity - naming a field the object does not have is
    " a failed check, never a granted one
    IF lv_activity IS INITIAL.
      AUTHORITY-CHECK OBJECT lv_object
        ID lv_field FIELD lv_value.
    ELSE.
      AUTHORITY-CHECK OBJECT lv_object
        ID lv_field FIELD lv_value
        ID 'ACTVT' FIELD lv_activity.
    ENDIF.

    result = xsdbool( sy-subrc = 0 ).

  ENDMETHOD.

  METHOD auth_check_table_display.

    DATA lv_object TYPE c LENGTH 10.
    DATA lv_table  TYPE c LENGTH 30.
    DATA lv_group  TYPE c LENGTH 4.
    DATA lv_actvt  TYPE c LENGTH 2 VALUE '03'.
    DATA lv_tab    TYPE string.

    " the name goes into FROM ( ... ) as it is - anything but a plain name
    " (a join, an alias, a subquery) would read other tables under the
    " authorization group of a name TDDAT does not know
    DATA(lv_name) = to_upper( c_trim( tabname ) ).
    IF lv_name IS INITIAL OR strlen( lv_name ) > 30.
      RETURN.
    ENDIF.
    IF lv_name CN `ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_/`.
      RETURN.
    ENDIF.

    IF check_abap_cloud( ).
      result = abap_true.
      RETURN.
    ENDIF.

    lv_table = lv_name.
    TRY.
        lv_tab = `TDDAT`.
        SELECT SINGLE cclass FROM (lv_tab) WHERE tabname = @lv_table INTO @lv_group.
        IF sy-subrc <> 0.
          CLEAR lv_group.
        ENDIF.
      CATCH cx_root.
        CLEAR lv_group.
    ENDTRY.
    IF lv_group IS INITIAL.
      lv_group = `&NC&`.
    ENDIF.

    lv_object = `S_TABU_DIS`.
    AUTHORITY-CHECK OBJECT lv_object
      ID 'DICBERCLS' FIELD lv_group
      ID 'ACTVT' FIELD lv_actvt.
    IF sy-subrc = 0.
      result = abap_true.
      RETURN.
    ENDIF.

    lv_object = `S_TABU_NAM`.
    AUTHORITY-CHECK OBJECT lv_object
      ID 'ACTVT' FIELD lv_actvt
      ID 'TABLE' FIELD lv_table.
    result = xsdbool( sy-subrc = 0 ).

  ENDMETHOD.

  METHOD auth_check_tcode.

    DATA lv_object TYPE c LENGTH 10.
    DATA lv_tcode  TYPE c LENGTH 20.

    x_raise_on_cloud( `auth_check_tcode` ).

    DATA(lv_name) = to_upper( c_trim( tcode ) ).
    IF lv_name IS INITIAL OR strlen( lv_name ) > 20.
      RETURN.
    ENDIF.

    lv_tcode  = lv_name.
    lv_object = `S_TCODE`.
    AUTHORITY-CHECK OBJECT lv_object
      ID 'TCD' FIELD lv_tcode.
    result = xsdbool( sy-subrc = 0 ).

  ENDMETHOD.

  METHOD text_get.

    DATA lv_msgid TYPE c LENGTH 20.
    DATA lv_msgno TYPE n LENGTH 3.
    DATA lv_msgv1 TYPE c LENGTH 50.
    DATA lv_msgv2 TYPE c LENGTH 50.
    DATA lv_msgv3 TYPE c LENGTH 50.
    DATA lv_msgv4 TYPE c LENGTH 50.
    DATA lv_langu TYPE c LENGTH 1.
    DATA lv_text  TYPE c LENGTH 73.

    lv_msgid = msgid.
    lv_msgno = msgno.
    lv_msgv1 = v1.
    lv_msgv2 = v2.
    lv_msgv3 = v3.
    lv_msgv4 = v4.
    " a two-letter ISO code is the SAP key first: moved as it is, `ES` was
    " cut to `E` and read the English text
    lv_langu = sys_langu( langu ).

    " another language than the logon one: the text from T100, the
    " variables put in as MESSAGE does (&1..&4, or & in their order)
    IF lv_langu IS NOT INITIAL AND lv_langu <> sy-langu AND check_abap_cloud( ) = abap_false.
      TRY.
          DATA(lv_tab) = `T100`.
          SELECT SINGLE text FROM (lv_tab)
            WHERE sprsl = @lv_langu AND arbgb = @lv_msgid AND msgnr = @lv_msgno
            INTO @lv_text.
          IF sy-subrc = 0.
            result = lv_text.
            DATA(lt_var) = VALUE string_table( ( condense( lv_msgv1 ) ) ( condense( lv_msgv2 ) )
                                               ( condense( lv_msgv3 ) ) ( condense( lv_msgv4 ) ) ).
            IF result CS `&1` OR result CS `&2` OR result CS `&3` OR result CS `&4`.
              LOOP AT lt_var INTO DATA(lv_var).
                result = replace( val  = result
                                  sub  = |&{ sy-tabix }|
                                  with = lv_var
                                  occ  = 0 ).
              ENDLOOP.
            ELSE.
              LOOP AT lt_var INTO lv_var.
                result = replace( val  = result
                                  sub  = `&`
                                  with = lv_var ).
              ENDLOOP.
            ENDIF.
            RETURN.
          ENDIF.
        CATCH cx_root ##NO_HANDLER.
      ENDTRY.
    ENDIF.

    " MESSAGE ... INTO builds the text on every release and on ABAP Cloud,
    " where MESSAGE_TEXT_BUILD is not released
    TRY.
        MESSAGE ID lv_msgid TYPE `I` NUMBER lv_msgno
                WITH lv_msgv1 lv_msgv2 lv_msgv3 lv_msgv4
                INTO result.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    IF result IS INITIAL.
      result = |{ lv_msgid } { lv_msgno }: { lv_msgv1 } { lv_msgv2 } { lv_msgv3 } { lv_msgv4 }|.
    ENDIF.

  ENDMETHOD.

  METHOD mail_send.

    TYPES:
      BEGIN OF ty_s_rcpt,
        address TYPE string,
        " T to, C copy, B blind copy
        kind    TYPE c LENGTH 1,
      END OF ty_s_rcpt.
    DATA lt_rcpt TYPE STANDARD TABLE OF ty_s_rcpt WITH EMPTY KEY.

    DATA(lv_content_type) = COND string( WHEN html = abap_true THEN `text/html` ELSE `text/plain` ).

    LOOP AT mail_split_addresses( to ) INTO DATA(lv_address_t).
      INSERT VALUE #( address = lv_address_t kind = `T` ) INTO TABLE lt_rcpt.
    ENDLOOP.
    LOOP AT mail_split_addresses( cc ) INTO DATA(lv_address_c).
      INSERT VALUE #( address = lv_address_c kind = `C` ) INTO TABLE lt_rcpt.
    ENDLOOP.
    LOOP AT mail_split_addresses( bcc ) INTO DATA(lv_address_b).
      INSERT VALUE #( address = lv_address_b kind = `B` ) INTO TABLE lt_rcpt.
    ENDLOOP.
    IF lt_rcpt IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `MAIL_SEND: no recipient`.
    ENDIF.

    IF check_abap_cloud( ).
      " Cloud: CL_BCS_MAIL_MESSAGE - the body is a CL_BCS_MAIL_TEXTPART, and
      " SEND reports per recipient in ET_STATUS (it has no RETURNING value)
      DATA lo_mail_c   TYPE REF TO object.
      DATA lr_status_c TYPE REF TO data.
      FIELD-SYMBOLS <lt_status_c> TYPE ANY TABLE.
      FIELD-SYMBOLS <ls_status_c> TYPE any.
      FIELD-SYMBOLS <lv_status_c> TYPE any.
      FIELD-SYMBOLS <lv_copy_c>   TYPE any.

      TRY.
          lo_mail_c = dyn_call_obj( class_name = `CL_BCS_MAIL_MESSAGE`
                                    name       = `CREATE_INSTANCE` ).

          " without a sender the mail configuration sets it - a made-up
          " address was rejected
          IF sender IS NOT INITIAL.
            dyn_call( obj  = lo_mail_c
                      name = `SET_SENDER`
                      arg  = sender ).
          ENDIF.
          LOOP AT lt_rcpt INTO DATA(ls_rcpt_c).
            DATA(lt_copy_c) = VALUE abap_parmbind_tab( ).
            IF ls_rcpt_c-kind <> `T`.
              " the kind of copy is a constant of the class
              DATA(lv_const_c) = COND string( WHEN ls_rcpt_c-kind = `C`
                                              THEN `CL_BCS_MAIL_MESSAGE=>CC`
                                              ELSE `CL_BCS_MAIL_MESSAGE=>BCC` ).
              UNASSIGN <lv_copy_c>.
              ASSIGN (lv_const_c) TO <lv_copy_c>.
              IF <lv_copy_c> IS NOT ASSIGNED.
                RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
                  EXPORTING
                    val = |{ lv_const_c } is not available|.
              ENDIF.
              DATA(lv_copy_value_c) = CONV string( <lv_copy_c> ).
              INSERT VALUE #( name  = `IV_COPY`
                              kind  = cl_abap_objectdescr=>exporting
                              value = REF #( lv_copy_value_c ) ) INTO TABLE lt_copy_c.
            ENDIF.
            dyn_call( obj      = lo_mail_c
                      name     = `ADD_RECIPIENT`
                      arg      = ls_rcpt_c-address
                      arg_name = `IV_ADDRESS`
                      t_param  = lt_copy_c ).
          ENDLOOP.
          dyn_call( obj  = lo_mail_c
                    name = `SET_SUBJECT`
                    arg  = subject ).

          DATA(lo_part_c) = dyn_call_obj(
                                class_name = `CL_BCS_MAIL_TEXTPART`
                                name       = `CREATE_INSTANCE`
                                arg        = body
                                t_param    = VALUE #( ( name  = `IV_CONTENT_TYPE`
                                                        kind  = cl_abap_objectdescr=>exporting
                                                        value = REF #( lv_content_type ) ) ) ).
          dyn_call( obj  = lo_mail_c
                    name = `SET_MAIN`
                    arg  = lo_part_c ).

          LOOP AT attachments INTO DATA(ls_att_c).
            DATA(lv_att_type_c) = COND string( WHEN ls_att_c-mime_type IS NOT INITIAL THEN ls_att_c-mime_type
                                               ELSE file_get_mimetype( ls_att_c-name ) ).
            DATA(lo_att_c) = dyn_call_obj(
                                 class_name = `CL_BCS_MAIL_BINARYPART`
                                 name       = `CREATE_INSTANCE`
                                 arg        = ls_att_c-content
                                 arg_name   = `IV_CONTENT`
                                 t_param    = VALUE #( kind = cl_abap_objectdescr=>exporting
                                                       ( name = `IV_CONTENT_TYPE` value = REF #( lv_att_type_c ) )
                                                       ( name = `IV_FILENAME`     value = REF #( ls_att_c-name ) ) ) ).
            dyn_call( obj  = lo_mail_c
                      name = `ADD_ATTACHMENT`
                      arg  = lo_att_c ).
          ENDLOOP.

          " sys_method_param: asked of the class descriptor functionally, a
          " parameter the release names differently was a classic exception
          " (PARAMETER_NOT_FOUND) - a short dump, not the CATCH below
          lr_status_c = sys_method_param( type_name = `CL_BCS_MAIL_MESSAGE`
                                          method    = `SEND`
                                          parameter = `ET_STATUS` ).
          ASSIGN lr_status_c->* TO <lt_status_c>.
          CALL METHOD lo_mail_c->(`SEND`)
            IMPORTING
              et_status = <lt_status_c>.

          " sent unless a recipient came back with an error
          result = abap_true.
          LOOP AT <lt_status_c> ASSIGNING <ls_status_c>.
            ASSIGN COMPONENT `STATUS` OF STRUCTURE <ls_status_c> TO <lv_status_c>.
            IF sy-subrc = 0 AND <lv_status_c> = `E`.
              result = abap_false.
            ENDIF.
          ENDLOOP.

        CATCH cx_root INTO DATA(lx_mail_c).
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = lx_mail_c.
      ENDTRY.
      RETURN.
    ENDIF.

    " Standard ABAP: CL_BCS - every call through dyn_call, which casts the
    " object references to the interfaces the parameters are typed with
    DATA lo_mail      TYPE REF TO object.
    DATA lo_sender    TYPE REF TO object.
    DATA lo_recipient TYPE REF TO object.
    DATA lo_doc       TYPE REF TO object.
    DATA lr_body      TYPE REF TO data.
    DATA lr_line      TYPE REF TO data.
    DATA lr_hex       TYPE REF TO data.
    DATA lr_hex_line  TYPE REF TO data.
    DATA lv_subject   TYPE c LENGTH 50.
    DATA lv_type      TYPE c LENGTH 3.
    DATA lv_flag      TYPE c LENGTH 1 VALUE 'X'.
    FIELD-SYMBOLS <body>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>  TYPE any.
    FIELD-SYMBOLS <field> TYPE any.
    FIELD-SYMBOLS <hex>   TYPE STANDARD TABLE.

    lv_subject = subject.
    lv_type    = COND #( WHEN html = abap_true THEN `HTM` ELSE `RAW` ).

    TRY.
        lo_mail = dyn_call_obj( class_name = `CL_BCS`
                                name       = `CREATE_PERSISTENT` ).

        " Sender
        IF sender IS INITIAL.
          lo_sender = dyn_call_obj( class_name = `CL_SAPUSER_BCS`
                                    name       = `CREATE`
                                    arg        = sy_get( )-uname ).
        ELSE.
          lo_sender = dyn_call_obj( class_name = `CL_CAM_ADDRESS_BCS`
                                    name       = `CREATE_INTERNET_ADDRESS`
                                    arg        = sender
                                    arg_name   = `I_ADDRESS_STRING` ).
        ENDIF.
        dyn_call( obj  = lo_mail
                  name = `SET_SENDER`
                  arg  = lo_sender ).

        " Recipients - a copy and a blind copy flagged
        LOOP AT lt_rcpt INTO DATA(ls_rcpt).
          lo_recipient = dyn_call_obj( class_name = `CL_CAM_ADDRESS_BCS`
                                       name       = `CREATE_INTERNET_ADDRESS`
                                       arg        = ls_rcpt-address
                                       arg_name   = `I_ADDRESS_STRING` ).
          DATA(lt_copy) = VALUE abap_parmbind_tab( ).
          CASE ls_rcpt-kind.
            WHEN `C`.
              INSERT VALUE #( name  = `I_COPY`
                              kind  = cl_abap_objectdescr=>exporting
                              value = REF #( lv_flag ) ) INTO TABLE lt_copy.
            WHEN `B`.
              INSERT VALUE #( name  = `I_BLIND_COPY`
                              kind  = cl_abap_objectdescr=>exporting
                              value = REF #( lv_flag ) ) INTO TABLE lt_copy.
          ENDCASE.
          dyn_call( obj      = lo_mail
                    name     = `ADD_RECIPIENT`
                    arg      = lo_recipient
                    arg_name = `I_RECIPIENT`
                    t_param  = lt_copy ).
        ENDLOOP.

        " the body as SOLI lines (CHAR255). HTML is one text: cut into
        " pieces of 255 with its line breaks kept as characters - one line
        " per row cut every longer line, and an HTML body is mostly one
        " line. Plain text keeps one row per line, a longer line goes on in
        " the next row instead of being cut off
        CREATE DATA lr_body TYPE (`BCSY_TEXT`).
        ASSIGN lr_body->* TO <body>.
        CREATE DATA lr_line TYPE (`SOLI`).
        ASSIGN lr_line->* TO <line>.
        ASSIGN COMPONENT `LINE` OF STRUCTURE <line> TO <field>.

        DATA(lt_lines) = COND string_table( WHEN html = abap_true
                                            THEN VALUE #( ( body ) )
                                            ELSE c_split( val = body
                                                          sep = cv_char_util_newline ) ).
        LOOP AT lt_lines INTO DATA(lv_body_line).
          DO.
            <field> = lv_body_line.
            INSERT <line> INTO TABLE <body>.
            IF strlen( lv_body_line ) <= 255.
              EXIT.
            ENDIF.
            lv_body_line = substring( val = lv_body_line
                                      off = 255 ).
          ENDDO.
        ENDLOOP.

        lo_doc = dyn_call_obj( class_name = `CL_DOCUMENT_BCS`
                               name       = `CREATE_DOCUMENT`
                               t_param    = VALUE #( kind = cl_abap_objectdescr=>exporting
                                                     ( name = `I_TYPE`    value = REF #( lv_type ) )
                                                     ( name = `I_TEXT`    value = lr_body )
                                                     ( name = `I_SUBJECT` value = REF #( lv_subject ) ) ) ).

        " the attachments as SOLIX lines (RAW255), the type from the
        " extension of the name - the document needs it to show the file
        LOOP AT attachments INTO DATA(ls_att).
          CREATE DATA lr_hex TYPE (`SOLIX_TAB`).
          ASSIGN lr_hex->* TO <hex>.
          CREATE DATA lr_hex_line TYPE (`SOLIX`).
          ASSIGN lr_hex_line->* TO <line>.
          ASSIGN COMPONENT `LINE` OF STRUCTURE <line> TO <field>.
          DATA(lv_size) = xstrlen( ls_att-content ).
          DATA(lv_off) = 0.
          WHILE lv_off < lv_size.
            DATA(lv_len) = nmin( val1 = 255
                                 val2 = lv_size - lv_off ).
            CLEAR <field>.
            <field> = ls_att-content+lv_off(lv_len).
            INSERT <line> INTO TABLE <hex>.
            lv_off = lv_off + lv_len.
          ENDWHILE.
          DATA(lv_ext) = to_upper( substring_after( val = ls_att-name
                                                    sub = `.`
                                                    occ = -1 ) ).
          DATA(lv_att_type) = COND string( WHEN lv_ext IS INITIAL OR strlen( lv_ext ) > 3 THEN `BIN` ELSE lv_ext ).
          DATA(lv_att_name) = ls_att-name.
          DATA(lv_att_size) = |{ lv_size }|.
          " the type has three characters, so report.xlsx goes as BIN: the
          " file name is told in the header, or the recipient gets a file
          " named by subject and type that no program opens
          DATA lr_att_head TYPE REF TO data.
          FIELD-SYMBOLS <att_head> TYPE STANDARD TABLE.
          CREATE DATA lr_att_head TYPE (`SOLI_TAB`).
          ASSIGN lr_att_head->* TO <att_head>.
          ASSIGN lr_line->* TO <line>.
          ASSIGN COMPONENT `LINE` OF STRUCTURE <line> TO <field>.
          <field> = |&SO_FILENAME={ lv_att_name }|.
          INSERT <line> INTO TABLE <att_head>.
          dyn_call( obj     = lo_doc
                    name    = `ADD_ATTACHMENT`
                    t_param = VALUE #( kind = cl_abap_objectdescr=>exporting
                                       ( name = `I_ATTACHMENT_TYPE`    value = REF #( lv_att_type ) )
                                       ( name = `I_ATTACHMENT_SUBJECT` value = REF #( lv_att_name ) )
                                       ( name = `I_ATTACHMENT_SIZE`    value = REF #( lv_att_size ) )
                                       ( name = `I_ATT_CONTENT_HEX`    value = lr_hex )
                                       ( name = `I_ATTACHMENT_HEADER`  value = lr_att_head ) ) ).
        ENDLOOP.

        dyn_call( obj  = lo_mail
                  name = `SET_DOCUMENT`
                  arg  = lo_doc ).

        " the document subject is CHAR50 - a longer one goes on the mail
        " itself, where the release has the method
        IF strlen( subject ) > 50.
          TRY.
              dyn_call( obj  = lo_mail
                        name = `SET_MESSAGE_SUBJECT`
                        arg  = subject ).
            CATCH cx_root ##NO_HANDLER.
          ENDTRY.
        ENDIF.

        dyn_call( obj  = lo_mail
                  name = `SET_SEND_IMMEDIATELY`
                  arg  = lv_flag ).

        DATA(lr_sent) = dyn_call( obj  = lo_mail
                                  name = `SEND` ).
        IF lr_sent IS BOUND.
          ASSIGN lr_sent->* TO <field>.
          result = <field>.
        ENDIF.
        IF with_commit = abap_true.
          COMMIT WORK AND WAIT.
        ENDIF.

      CATCH cx_root INTO DATA(lx_mail).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = lx_mail.
    ENDTRY.

  ENDMETHOD.

  METHOD mail_split_addresses.

    DATA(lv_list) = translate( val  = CONV string( val )
                               from = `,`
                               to   = `;` ).
    SPLIT lv_list AT `;` INTO TABLE DATA(lt_parts).
    LOOP AT lt_parts INTO DATA(lv_part).
      lv_part = condense( lv_part ).
      IF lv_part IS NOT INITIAL.
        INSERT lv_part INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD job_submit.

    IF check_abap_cloud( ).
      " an application job of a job template - a report cannot be submitted
      DATA(lv_tz) = time_get_zone_local( ).
      IF lv_tz IS INITIAL.
        lv_tz = `UTC`.
      ENDIF.
      result = job_cloud_schedule( job_cloud_request( template        = template
                                                      job_text        = job_text
                                                      start_immediate = start_immediate
                                                      start_date      = start_date
                                                      start_time      = start_time
                                                      period_minutes  = period_minutes
                                                      period_hours    = period_hours
                                                      period_days     = period_days
                                                      period_weeks    = period_weeks
                                                      period_months   = period_months
                                                      t_param         = t_param
                                                      today           = time_get_user_now( lv_tz )-date
                                                      tz              = lv_tz ) ).
      RETURN.
    ENDIF.

    " Standard ABAP: JOB_OPEN / JOB_SUBMIT / JOB_CLOSE
    DATA lv_fm       TYPE string.
    DATA lv_jobname  TYPE c LENGTH 32.
    DATA lv_jobcount TYPE c LENGTH 8.
    DATA lv_report   TYPE c LENGTH 40.
    DATA lv_variant  TYPE c LENGTH 14.
    DATA lx_failed   TYPE REF TO cx_root.
    DATA lx_util     TYPE REF TO z2ui5_cx_utk_util_error.

    lv_report = report.
    lv_variant = variant.
    lv_jobname = COND #( WHEN job_name IS NOT INITIAL THEN job_name
                         ELSE |JOB_{ sy-datum }{ sy-uzeit }| ).

    lv_fm = `JOB_OPEN`.
    TRY.
        CALL FUNCTION lv_fm
          EXPORTING
            jobname  = lv_jobname
          IMPORTING
            jobcount = lv_jobcount
          EXCEPTIONS
            error_message = 1
            OTHERS        = 1.
        DATA(lv_open_subrc) = sy-subrc.
      CATCH cx_root INTO DATA(x_open).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x_open.
    ENDTRY.
    IF lv_open_subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `JOB_OPEN failed`.
    ENDIF.

    TRY.
        lv_fm = `JOB_SUBMIT`.
        CALL FUNCTION lv_fm
          EXPORTING
            authcknam = sy-uname
            jobcount  = lv_jobcount
            jobname   = lv_jobname
            report    = lv_report
            variant   = lv_variant
          EXCEPTIONS
            error_message = 1
            OTHERS        = 1.
        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = `JOB_SUBMIT failed`.
        ENDIF.

        lv_fm = `JOB_CLOSE`.
        " only what is asked for goes to JOB_CLOSE, each value typed like
        " its parameter (PRDDAYS is NUMC 3, the other periods NUMC 2)
        DATA lt_close     TYPE abap_func_parmbind_tab.
        DATA lt_close_exc TYPE abap_func_excpbind_tab.
        DATA lr_close     TYPE REF TO data.
        FIELD-SYMBOLS <close> TYPE any.
        DATA(lt_close_if) = sys_fm_get_interface( lv_fm ).
        DATA(lv_periodic) = xsdbool( period_minutes > 0 OR period_hours > 0 OR period_days > 0
                                     OR period_weeks > 0 OR period_months > 0 ).
        DATA(lv_at) = xsdbool( start_date IS NOT INITIAL OR start_time IS NOT INITIAL ).
        TYPES:
          BEGIN OF ty_s_close,
            name  TYPE string,
            value TYPE string,
          END OF ty_s_close.
        DATA lt_close_val TYPE STANDARD TABLE OF ty_s_close WITH EMPTY KEY.
        INSERT VALUE #( name = `JOBCOUNT` value = lv_jobcount ) INTO TABLE lt_close_val.
        INSERT VALUE #( name = `JOBNAME`  value = lv_jobname ) INTO TABLE lt_close_val.
        IF lv_at = abap_true.
          INSERT VALUE #( name  = `SDLSTRTDT`
                          value = COND #( WHEN start_date IS NOT INITIAL THEN start_date ELSE sy-datum ) )
                 INTO TABLE lt_close_val.
          INSERT VALUE #( name = `SDLSTRTTM` value = start_time ) INTO TABLE lt_close_val.
        ELSEIF start_immediate = abap_true.
          INSERT VALUE #( name = `STRTIMMED` value = abap_true ) INTO TABLE lt_close_val.
        ENDIF.
        IF lv_periodic = abap_true.
          INSERT VALUE #( name = `PRDMINS`   value = period_minutes ) INTO TABLE lt_close_val.
          INSERT VALUE #( name = `PRDHOURS`  value = period_hours ) INTO TABLE lt_close_val.
          INSERT VALUE #( name = `PRDDAYS`   value = period_days ) INTO TABLE lt_close_val.
          INSERT VALUE #( name = `PRDWEEKS`  value = period_weeks ) INTO TABLE lt_close_val.
          INSERT VALUE #( name = `PRDMONTHS` value = period_months ) INTO TABLE lt_close_val.
        ENDIF.
        FIELD-SYMBOLS <close_if> LIKE LINE OF lt_close_if.
        LOOP AT lt_close_val INTO DATA(ls_close_val).
          DATA(ls_close_if) = VALUE ty_s_fm_param( ).
          UNASSIGN <close_if>.
          ASSIGN lt_close_if[ parameter = ls_close_val-name ] TO <close_if>.
          IF <close_if> IS ASSIGNED.
            ls_close_if = <close_if>.
          ELSE.
            RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
              EXPORTING
                val = |JOB_CLOSE has no parameter { ls_close_val-name }|.
          ENDIF.
          lr_close = sys_fm_create_param( ls_close_if ).
          ASSIGN lr_close->* TO <close>.
          <close> = ls_close_val-value.
          INSERT VALUE #( name  = ls_close_val-name
                          kind  = abap_func_exporting
                          value = lr_close ) INTO TABLE lt_close.
        ENDLOOP.
        INSERT VALUE #( name = `ERROR_MESSAGE` value = 1 ) INTO TABLE lt_close_exc.
        INSERT VALUE #( name = `OTHERS`        value = 1 ) INTO TABLE lt_close_exc.
        IF sys_fm_call( function    = lv_fm
                        t_param     = lt_close
                        t_exception = lt_close_exc ) <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = `JOB_CLOSE failed`.
        ENDIF.

        result-jobname  = lv_jobname.
        result-jobcount = lv_jobcount.

      CATCH cx_root INTO lx_failed.
    ENDTRY.

    IF lx_failed IS BOUND.
      " the job JOB_OPEN created would stay in SM37 without a step or
      " without a start
      TRY.
          lv_fm = `BP_JOB_DELETE`.
          CALL FUNCTION lv_fm
            EXPORTING
              jobcount = lv_jobcount
              jobname  = lv_jobname
            EXCEPTIONS
              error_message = 1
              OTHERS        = 1.
        CATCH cx_root ##NO_HANDLER.
      ENDTRY.
      TRY.
          lx_util ?= lx_failed.
        CATCH cx_sy_move_cast_error ##NO_HANDLER.
      ENDTRY.
      IF lx_util IS BOUND.
        RAISE EXCEPTION lx_util.
      ENDIF.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = lx_failed.
    ENDIF.

  ENDMETHOD.

  METHOD numrange_get_next.

    result = numrange_get( object        = object
                           subobject     = subobject
                           nr_subobject  = nr_subobject
                           toyear        = toyear
                           ignore_buffer = ignore_buffer )-number.

  ENDMETHOD.

  METHOD numrange_get.

    DATA lv_object   TYPE c LENGTH 10.
    DATA lv_nr_sub   TYPE c LENGTH 2.
    DATA lv_sub      TYPE c LENGTH 6.
    DATA lv_toyear   TYPE n LENGTH 4.
    DATA lv_ignore_buffer TYPE abap_bool.
    " NUMBER is generic in both APIs - the number as the interval has it
    DATA lv_number   TYPE c LENGTH 20.
    DATA lr_quantity TYPE REF TO data.
    DATA lr_returned TYPE REF TO data.
    DATA lr_rcode    TYPE REF TO data.
    FIELD-SYMBOLS <quantity> TYPE any.
    FIELD-SYMBOLS <returned> TYPE any.
    FIELD-SYMBOLS <rcode>    TYPE any.

    lv_object = object.
    lv_nr_sub = subobject.
    lv_sub    = nr_subobject.
    lv_toyear = toyear.
    lv_ignore_buffer = ignore_buffer.

    IF quantity < 1.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |NUMRANGE_GET: quantity { quantity } is no quantity|.
    ENDIF.

    TRY.
        IF check_abap_cloud( ).
          " Cloud: CL_NUMBERRANGE_RUNTIME=>NUMBER_GET - every value typed like
          " its parameter, a dynamic call does not convert
          DATA(lv_cls) = `CL_NUMBERRANGE_RUNTIME`.
          lr_returned = sys_method_param( type_name = lv_cls
                                          method    = `NUMBER_GET`
                                          parameter = `RETURNED_QUANTITY` ).
          lr_rcode = sys_method_param( type_name = lv_cls
                                       method    = `NUMBER_GET`
                                       parameter = `RETURNCODE` ).
          DATA(lv_quantity) = quantity.
          DATA(lt_param_c) = VALUE abap_parmbind_tab(
              ( name = `NR_RANGE_NR`       kind = cl_abap_objectdescr=>exporting value = REF #( lv_nr_sub ) )
              ( name = `OBJECT`            kind = cl_abap_objectdescr=>exporting value = REF #( lv_object ) )
              ( name = `QUANTITY`          kind = cl_abap_objectdescr=>exporting value = REF #( lv_quantity ) )
              ( name = `NUMBER`            kind = cl_abap_objectdescr=>importing value = REF #( lv_number ) )
              ( name = `RETURNED_QUANTITY` kind = cl_abap_objectdescr=>importing value = lr_returned )
              ( name = `RETURNCODE`        kind = cl_abap_objectdescr=>importing value = lr_rcode ) ).
          IF lv_sub IS NOT INITIAL.
            INSERT VALUE #( name  = `SUBOBJECT`
                            kind  = cl_abap_objectdescr=>exporting
                            value = REF #( lv_sub ) ) INTO TABLE lt_param_c.
          ENDIF.
          IF lv_toyear IS NOT INITIAL.
            INSERT VALUE #( name  = `TOYEAR`
                            kind  = cl_abap_objectdescr=>exporting
                            value = REF #( lv_toyear ) ) INTO TABLE lt_param_c.
          ENDIF.
          IF ignore_buffer = abap_true.
            INSERT VALUE #( name  = `IGNORE_BUFFER`
                            kind  = cl_abap_objectdescr=>exporting
                            value = REF #( lv_ignore_buffer ) ) INTO TABLE lt_param_c.
          ENDIF.
          dyn_call( class_name = lv_cls
                    name       = `NUMBER_GET`
                    t_param    = lt_param_c ).
        ELSE.
          " Standard: NUMBER_GET_NEXT
          CREATE DATA lr_quantity TYPE (`INRI-QUANTITY`).
          ASSIGN lr_quantity->* TO <quantity>.
          <quantity> = quantity.
          CREATE DATA lr_returned TYPE (`INRI-QUANTITY`).
          CREATE DATA lr_rcode TYPE (`INRI-RETURNCODE`).
          ASSIGN lr_returned->* TO <returned>.
          ASSIGN lr_rcode->* TO <rcode>.
          " QUANTITY is a parameter in both directions - a parameter table
          " has one row per name, the call names it twice. SUBOBJECT and
          " TOYEAR initial are their defaults
          DATA(lv_fm) = `NUMBER_GET_NEXT`.
          CALL FUNCTION lv_fm
            EXPORTING
              nr_range_nr   = lv_nr_sub
              object        = lv_object
              quantity      = <quantity>
              subobject     = lv_sub
              toyear        = lv_toyear
              ignore_buffer = lv_ignore_buffer
            IMPORTING
              number        = lv_number
              quantity      = <returned>
              returncode    = <rcode>
            EXCEPTIONS
              error_message = 2
              OTHERS        = 1.
          IF sy-subrc <> 0.
            RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
              EXPORTING
                val = |NUMBER_GET_NEXT failed for { lv_object }/{ lv_nr_sub }|.
          ENDIF.
        ENDIF.

        ASSIGN lr_returned->* TO <returned>.
        ASSIGN lr_rcode->* TO <rcode>.
        result-number = condense( CONV string( lv_number ) ).
        result-returned_quantity = <returned>.
        result-returncode = condense( CONV string( <rcode> ) ).

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
        RAISE EXCEPTION lx.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD changdoc_read.

    DATA lr_rows  TYPE REF TO data.
    FIELD-SYMBOLS <rows>    TYPE ANY TABLE.
    FIELD-SYMBOLS <editpos> TYPE STANDARD TABLE.

    " without an id both APIs answer with every object of the class, in
    " rows that do not say which object they belong to
    IF c_trim( objectid ) IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |CHANGDOC_READ: no object id given for object class { objectclass }|.
    ENDIF.

    TRY.
        IF check_abap_cloud( ).

          " Cloud: CL_CHDO_READ_TOOLS=>CHANGEDOCUMENT_READ, the change
          " documents of the object class from a day on, header and item in
          " one row (ET_CDREDADD_TAB) - the object id and the upper bound
          " are compared here
          DATA(lv_objectclass) = CONV string( objectclass ).
          DATA(lv_date_from) = date_from.
          " by sys_method_param: it raises where the release has no such
          " parameter - get_method_parameter_type ends the program there
          lr_rows = sys_method_param( type_name = `CL_CHDO_READ_TOOLS`
                                      method    = `CHANGEDOCUMENT_READ`
                                      parameter = `ET_CDREDADD_TAB` ).
          dyn_call( class_name = `CL_CHDO_READ_TOOLS`
                    name       = `CHANGEDOCUMENT_READ`
                    t_param    = VALUE #( ( name  = `I_OBJECTCLASS`
                                            kind  = cl_abap_objectdescr=>exporting
                                            value = REF #( lv_objectclass ) )
                                          ( name  = `I_DATE_OF_CHANGE`
                                            kind  = cl_abap_objectdescr=>exporting
                                            value = REF #( lv_date_from ) )
                                          ( name  = `ET_CDREDADD_TAB`
                                            kind  = cl_abap_objectdescr=>importing
                                            value = lr_rows ) ) ).
          ASSIGN lr_rows->* TO <rows>.
          result = changdoc_map( rows     = <rows>
                                 objectid = objectid
                                 date_to  = date_to ).
          RETURN.
        ENDIF.

        " Standard ABAP: CHANGEDOCUMENT_READ - headers and items in one call
        " (CDRED), the same row shape as the cloud API
        DATA lv_fm         TYPE string.
        DATA lv_objectclas TYPE c LENGTH 15.
        DATA lv_objectid   TYPE c LENGTH 90.
        lv_objectclas = objectclass.
        lv_objectid   = objectid.

        " a TABLES parameter takes a standard table only
        CREATE DATA lr_rows TYPE STANDARD TABLE OF (`CDRED`).
        ASSIGN lr_rows->* TO <editpos>.

        lv_fm = `CHANGEDOCUMENT_READ`.
        CALL FUNCTION lv_fm
          EXPORTING
            objectclass    = lv_objectclas
            objectid       = lv_objectid
            date_of_change = date_from
            date_until     = date_to
          TABLES
            editpos        = <editpos>
          EXCEPTIONS
            no_position_found = 1
            error_message     = 2
            OTHERS            = 3.
        CASE sy-subrc.
          WHEN 0.
          WHEN 1.
            " nothing changed in the interval
            RETURN.
          WHEN OTHERS.
            RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
              EXPORTING
                val = |CHANGEDOCUMENT_READ failed (sy-subrc { sy-subrc })|.
        ENDCASE.
        result = changdoc_map( rows     = <editpos>
                               objectid = ``
                               date_to  = '99991231' ).

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx_util).
        RAISE EXCEPTION lx_util.
      CATCH cx_root INTO DATA(lx_root).
        " a failed read is no empty history
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = lx_root.
    ENDTRY.

  ENDMETHOD.

  METHOD changdoc_map.

    FIELD-SYMBOLS <row>  TYPE any.
    FIELD-SYMBOLS <comp> TYPE any.

    LOOP AT rows ASSIGNING <row>.
      IF objectid IS NOT INITIAL.
        ASSIGN COMPONENT `OBJECTID` OF STRUCTURE <row> TO <comp>.
        IF sy-subrc = 0 AND condense( CONV string( <comp> ) ) <> condense( CONV string( objectid ) ).
          CONTINUE.
        ENDIF.
      ENDIF.
      DATA(ls_doc) = VALUE ty_s_changdoc( ).
      ASSIGN COMPONENT `UDATE` OF STRUCTURE <row> TO <comp>.
      IF sy-subrc = 0.
        ls_doc-udate = <comp>.
        IF ls_doc-udate > date_to.
          CONTINUE.
        ENDIF.
      ENDIF.
      ASSIGN COMPONENT `CHANGENR` OF STRUCTURE <row> TO <comp>.
      IF sy-subrc = 0. ls_doc-changenr = <comp>. ENDIF.
      ASSIGN COMPONENT `USERNAME` OF STRUCTURE <row> TO <comp>.
      IF sy-subrc = 0. ls_doc-username = <comp>. ENDIF.
      ASSIGN COMPONENT `UTIME` OF STRUCTURE <row> TO <comp>.
      IF sy-subrc = 0. ls_doc-utime = <comp>. ENDIF.
      ASSIGN COMPONENT `TCODE` OF STRUCTURE <row> TO <comp>.
      IF sy-subrc = 0. ls_doc-tcode = <comp>. ENDIF.
      ASSIGN COMPONENT `FNAME` OF STRUCTURE <row> TO <comp>.
      IF sy-subrc = 0. ls_doc-fieldname = <comp>. ENDIF.
      ASSIGN COMPONENT `F_OLD` OF STRUCTURE <row> TO <comp>.
      IF sy-subrc = 0. ls_doc-old_value = condense( CONV string( <comp> ) ). ENDIF.
      ASSIGN COMPONENT `F_NEW` OF STRUCTURE <row> TO <comp>.
      IF sy-subrc = 0. ls_doc-new_value = condense( CONV string( <comp> ) ). ENDIF.
      ASSIGN COMPONENT `TABNAME` OF STRUCTURE <row> TO <comp>.
      IF sy-subrc = 0. ls_doc-tabname = <comp>. ENDIF.
      ASSIGN COMPONENT `CHNGIND` OF STRUCTURE <row> TO <comp>.
      IF sy-subrc = 0. ls_doc-chngind = <comp>. ENDIF.
      INSERT ls_doc INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD lock_call_function.

    DATA lt_param      TYPE abap_func_parmbind_tab.
    DATA ls_param      TYPE abap_func_parmbind.
    DATA ls_lock_param TYPE ty_s_lock_param.
    DATA lr_value      TYPE REF TO data.
    DATA lt_exception  TYPE abap_func_excpbind_tab.
    DATA ls_exception  TYPE abap_func_excpbind.
    DATA lv_function   TYPE string.
    DATA lt_interface  TYPE ty_t_fm_param.
    FIELD-SYMBOLS <value> TYPE any.

    CLEAR subrc.
    CLEAR result.
    CLEAR message.
    CLEAR owner.
    lv_function = c_trim_upper( val ).
    " the name without a namespace in front (/ABC/ENQUEUE_EZOBJ): ENQUEUE_
    " or DEQUEUE_ is read from there, the lock object keeps the namespace
    DATA(lv_namespace) = ``.
    DATA(lv_base) = lv_function.
    IF strlen( lv_function ) > 1 AND lv_function(1) = `/`.
      DATA(lv_ns_end) = find( val = lv_function
                              sub = `/`
                              off = 1 ).
      IF lv_ns_end > 1.
        lv_namespace = substring( val = lv_function
                                  len = lv_ns_end + 1 ).
        lv_base = substring( val = lv_function
                             off = lv_ns_end + 1 ).
      ENDIF.
    ENDIF.

    IF check_abap_cloud( ) = abap_true.
      " the function modules are not released - the lock object API is.
      " What the generated module takes as parameters of its own is a
      " parameter of its own there too: MODE_<table> the lock mode of a
      " table (IT_TABLE_MODE), _SCOPE and _WAIT; the key fields are the
      " lock argument (IT_PARAMETER). X_<field> and _COLLECT have no
      " counterpart and are left out
      TYPES:
        BEGIN OF ty_s_cloud_param,
          name  TYPE string,
          value TYPE REF TO data,
        END OF ty_s_cloud_param.
      TYPES:
        BEGIN OF ty_s_table_mode,
          table_name TYPE string,
          mode       TYPE string,
        END OF ty_s_table_mode.
      DATA lt_cloud_param TYPE STANDARD TABLE OF ty_s_cloud_param WITH EMPTY KEY.
      DATA lt_table_mode  TYPE STANDARD TABLE OF ty_s_table_mode WITH EMPTY KEY.
      DATA lt_extra       TYPE abap_parmbind_tab.
      FIELD-SYMBOLS <owner> TYPE any.
      CLEAR gv_lock_owner.
      TRY.
          DATA(lv_lock_object) = lv_namespace && substring( val = lv_base
                                                            off = 8 ).
          LOOP AT t_param INTO ls_lock_param.
            DATA(lv_pname) = c_trim_upper( ls_lock_param-name ).
            CREATE DATA lr_value TYPE string.
            ASSIGN lr_value->* TO <value>.
            <value> = ls_lock_param-value.
            IF lv_pname = `_SCOPE` OR lv_pname = `_WAIT`.
              INSERT VALUE #( name  = lv_pname
                              kind  = cl_abap_objectdescr=>exporting
                              value = lr_value ) INTO TABLE lt_extra.
            ELSEIF lv_pname CP `MODE_*`.
              INSERT VALUE #( table_name = substring( val = lv_pname
                                                      off = 5 )
                              mode       = ls_lock_param-value ) INTO TABLE lt_table_mode.
            ELSEIF lv_pname CP `X_*` OR lv_pname = `_COLLECT`.
              CONTINUE.
            ELSE.
              INSERT VALUE #( name  = lv_pname
                              value = lr_value ) INTO TABLE lt_cloud_param.
            ENDIF.
          ENDLOOP.
          IF lt_table_mode IS NOT INITIAL AND lv_base CP `ENQUEUE_*`.
            INSERT VALUE #( name  = `IT_TABLE_MODE`
                            kind  = cl_abap_objectdescr=>exporting
                            value = REF #( lt_table_mode ) ) INTO TABLE lt_extra.
          ENDIF.
          IF lv_base CP `DEQUEUE_*`.
            " _WAIT is a parameter of the enqueue only
            DELETE lt_extra WHERE name = CONV abap_parmname( `_WAIT` ).
          ENDIF.
          DATA(lo_lock) = dyn_call_obj( class_name = `CL_ABAP_LOCK_OBJECT_FACTORY`
                                        name       = `GET_INSTANCE`
                                        arg        = lv_lock_object ).
          dyn_call( obj      = lo_lock
                    name     = COND #( WHEN lv_base CP `DEQUEUE_*` THEN `DEQUEUE` ELSE `ENQUEUE` )
                    arg      = lt_cloud_param
                    arg_name = `IT_PARAMETER`
                    t_param  = lt_extra ).
          subrc = 0.
        CATCH cx_root INTO DATA(lx_cloud).
          subrc = COND #( WHEN cl_abap_classdescr=>get_class_name( lx_cloud ) CS `FOREIGN_LOCK` THEN 1
                          WHEN cl_abap_classdescr=>get_class_name( lx_cloud ) CS `LOCK` THEN 4
                          ELSE 99 ).
          " the user holding the lock is an attribute of the exception -
          " lock_get_owner reads it from here, the lock table is not
          " released
          IF subrc = 1.
            ASSIGN lx_cloud->(`USER_NAME`) TO <owner>.
            IF <owner> IS ASSIGNED.
              gv_lock_owner = <owner>.
            ENDIF.
          ENDIF.
      ENDTRY.
      result = xsdbool( subrc = 0 ).
      IF subrc = 1.
        owner = gv_lock_owner.
        message = |{ lv_function }: locked by { gv_lock_owner }|.
      ELSEIF subrc <> 0 AND lx_cloud IS BOUND.
        message = |{ lv_function }: { lx_cloud->get_text( ) }|.
      ENDIF.
      RETURN.
    ENDIF.

    TRY.
        " the types of the module's parameters - where they cannot be read
        " the values go as strings, as before
        TRY.
            lt_interface = sys_fm_get_interface( lv_function ).
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.

        LOOP AT t_param INTO ls_lock_param.
          ls_param-name = c_trim_upper( ls_lock_param-name ).
          ls_param-kind = abap_func_exporting.
          CLEAR lr_value.
          LOOP AT lt_interface INTO DATA(ls_interface)
               WHERE parameter = ls_param-name AND paramclass = `I`.
            TRY.
                lr_value = sys_fm_create_param( ls_interface ).
              CATCH cx_root ##NO_HANDLER.
            ENDTRY.
            EXIT.
          ENDLOOP.
          IF lr_value IS NOT BOUND.
            CREATE DATA lr_value TYPE string.
          ENDIF.
          ASSIGN lr_value->* TO <value>.
          <value> = ls_lock_param-value.
          ls_param-value = lr_value.
          INSERT ls_param INTO TABLE lt_param.
        ENDLOOP.

        " every generated ENQUEUE_ module has FOREIGN_LOCK - the one
        " failure that means "someone else holds it"
        IF lv_base CP `ENQUEUE_*`.
          ls_exception-name  = `FOREIGN_LOCK`.
          ls_exception-value = 1.
          INSERT ls_exception INTO TABLE lt_exception.
        ENDIF.
        " a MESSAGE TYPE E of the module would end the request
        ls_exception-name  = `ERROR_MESSAGE`.
        ls_exception-value = 4.
        INSERT ls_exception INTO TABLE lt_exception.
        ls_exception-name  = `OTHERS`.
        ls_exception-value = 4.
        INSERT ls_exception INTO TABLE lt_exception.

        CALL FUNCTION lv_function
          PARAMETER-TABLE lt_param
          EXCEPTION-TABLE lt_exception.

        subrc = sy-subrc.
        result = xsdbool( subrc = 0 ).
        " the kernel names the user holding the lock in the first message
        " variable; any other failure has the message of the module
        IF subrc = 1.
          owner = sy-msgv1.
          message = |{ lv_function }: locked by { sy-msgv1 }|.
        ELSEIF subrc <> 0 AND sy-msgid IS NOT INITIAL.
          message = |{ lv_function }: { text_get( msgid = sy-msgid
                                                  msgno = sy-msgno
                                                  v1    = sy-msgv1
                                                  v2    = sy-msgv2
                                                  v3    = sy-msgv3
                                                  v4    = sy-msgv4 ) }|.
        ELSEIF subrc <> 0.
          message = |{ lv_function } failed (sy-subrc { subrc })|.
        ENDIF.

      CATCH cx_root INTO DATA(lx_call).
        subrc = 99.
        result = abap_false.
        message = |{ lv_function }: { lx_call->get_text( ) }|.
    ENDTRY.

  ENDMETHOD.

  METHOD zip_pack.

    DATA lo_zip TYPE REF TO object.

    TRY.

        CREATE OBJECT lo_zip TYPE ('CL_ABAP_ZIP').
        LOOP AT files INTO DATA(ls_file).
          CALL METHOD lo_zip->('ADD')
            EXPORTING
              name    = ls_file-name
              content = ls_file-content.
        ENDLOOP.
        CALL METHOD lo_zip->('SAVE')
          RECEIVING
            zip = result.

      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error EXPORTING val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD xml_reader_create.

    TRY.
        " no option set: as it comes, the reader reports a text of blanks
        " only where it is the whole content of an element and leaves out
        " the indentation between two elements - what a caller wants
        result = cl_sxml_string_reader=>create( val ).
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = `XML_READER_ERROR - the document cannot be read`
            previous = x.
    ENDTRY.

  ENDMETHOD.

  METHOD xml_reader_next.

    DATA lo_reader TYPE REF TO if_sxml_reader.

    CLEAR kind.
    CLEAR name.
    CLEAR value.
    CLEAR t_attribute.

    TRY.
        lo_reader ?= reader.
        lo_reader->next_node( ).

        CASE lo_reader->node_type.
          WHEN if_sxml_node=>co_nt_element_open.
            kind = cs_xml_node-open.
            name = lo_reader->name.
            IF t_attribute IS SUPPLIED.
              " next_attribute( ) walks the attributes of the element the
              " reader stands on and leaves the attribute kind behind the
              " last one - the way that is there since 7.02
              DO.
                lo_reader->next_attribute( ).
                IF lo_reader->node_type <> if_sxml_node=>co_nt_attribute.
                  EXIT.
                ENDIF.
                INSERT VALUE #( name  = lo_reader->name
                                value = lo_reader->value ) INTO TABLE t_attribute.
              ENDDO.
            ENDIF.
          WHEN if_sxml_node=>co_nt_element_close.
            kind = cs_xml_node-close.
            name = lo_reader->name.
          WHEN if_sxml_node=>co_nt_value.
            kind = cs_xml_node-value.
            value = lo_reader->value.
          WHEN OTHERS.
            " co_nt_final, and whatever a later release may add
            kind = cs_xml_node-end.
        ENDCASE.

      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = `XML_READER_ERROR - the document is not well-formed XML`
            previous = x.
    ENDTRY.

  ENDMETHOD.

  METHOD zip_unpack.

    CONSTANTS lc_signature TYPE x LENGTH 2 VALUE '504B'.
    DATA lo_zip    TYPE REF TO object.
    DATA lv_name   TYPE string.
    DATA lv_error  TYPE string.
    DATA ls_result LIKE LINE OF result.

    FIELD-SYMBOLS <files> TYPE ANY TABLE.
    FIELD-SYMBOLS <file>  TYPE any.
    FIELD-SYMBOLS <name>  TYPE any.

    " every ZIP archive starts with PK. Checked here, for the same answer
    " on every runtime: what the ZIP class does with other bytes differs,
    " and the transpiled one takes them without a word
    IF xstrlen( val ) < 4 OR val(2) <> lc_signature.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `ZIP_PARSE_ERROR - the data is no ZIP archive`.
    ENDIF.

    TRY.

        CREATE OBJECT lo_zip TYPE ('CL_ABAP_ZIP').
        " LOAD and GET report a broken archive with a classic exception -
        " not taken here, it ends the program with a dump, and a file a
        " user uploads is broken often enough (cut off, or damaged)
        CALL METHOD lo_zip->('LOAD')
          EXPORTING
            zip             = val
          EXCEPTIONS
            zip_parse_error = 1
            OTHERS          = 2.
        IF sy-subrc <> 0.
          lv_error = `ZIP_PARSE_ERROR - the data is no ZIP archive`.
        ELSE.
          ASSIGN lo_zip->('FILES') TO <files>.
          LOOP AT <files> ASSIGNING <file>.
            ASSIGN COMPONENT `NAME` OF STRUCTURE <file> TO <name>.
            lv_name = <name>.

            ls_result = VALUE #( name = lv_name ).
            CALL METHOD lo_zip->('GET')
              EXPORTING
                name                    = lv_name
              IMPORTING
                content                 = ls_result-content
              EXCEPTIONS
                zip_index_error         = 1
                zip_decompression_error = 2
                OTHERS                  = 3.
            IF sy-subrc <> 0.
              lv_error = |ZIP_PARSE_ERROR - the file { lv_name } of the archive cannot be unpacked|.
              EXIT.
            ENDIF.
            INSERT ls_result INTO TABLE result.
          ENDLOOP.
        ENDIF.

      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = `ZIP_PARSE_ERROR - the ZIP archive cannot be read`
            previous = x.
    ENDTRY.

    " raised behind the TRY: in it, the handler above would wrap it again
    IF lv_error IS NOT INITIAL.
      CLEAR result.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = lv_error.
    ENDIF.

  ENDMETHOD.

  METHOD zip_load.

    CONSTANTS lc_signature TYPE x LENGTH 2 VALUE '504B'.
    DATA lv_error TYPE string.

    IF xstrlen( val ) < 4 OR val(2) <> lc_signature.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `ZIP_PARSE_ERROR - the data is no ZIP archive`.
    ENDIF.

    TRY.
        CREATE OBJECT result TYPE ('CL_ABAP_ZIP').
        " a broken archive is reported with a classic exception, which
        " would end the program with a dump
        CALL METHOD result->('LOAD')
          EXPORTING
            zip             = val
          EXCEPTIONS
            zip_parse_error = 1
            OTHERS          = 2.
        IF sy-subrc <> 0.
          lv_error = `ZIP_PARSE_ERROR - the data is no ZIP archive`.
        ENDIF.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = `ZIP_PARSE_ERROR - the ZIP archive cannot be read`
            previous = x.
    ENDTRY.
    IF lv_error IS NOT INITIAL.
      CLEAR result.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = lv_error.
    ENDIF.

  ENDMETHOD.

  METHOD zip_names.

    FIELD-SYMBOLS <files> TYPE ANY TABLE.
    FIELD-SYMBOLS <file>  TYPE any.
    FIELD-SYMBOLS <name>  TYPE any.

    ASSIGN zip->('FILES') TO <files>.
    IF <files> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    LOOP AT <files> ASSIGNING <file>.
      ASSIGN COMPONENT `NAME` OF STRUCTURE <file> TO <name>.
      INSERT CONV string( <name> ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD zip_get.

    DATA lv_name TYPE string.

    lv_name = name.
    TRY.
        CALL METHOD zip->('GET')
          EXPORTING
            name                    = lv_name
          IMPORTING
            content                 = result
          EXCEPTIONS
            zip_index_error         = 1
            zip_decompression_error = 2
            OTHERS                  = 3.
        DATA(lv_subrc) = sy-subrc.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |ZIP_PARSE_ERROR - the file { lv_name } of the archive cannot be unpacked|
            previous = x.
    ENDTRY.
    IF lv_subrc <> 0.
      CLEAR result.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |ZIP_PARSE_ERROR - the file { lv_name } of the archive cannot be unpacked|.
    ENDIF.

  ENDMETHOD.

  METHOD c_get_codepoints.

    DATA lv_x     TYPE xstring.
    DATA lv_byte  TYPE i.
    DATA lv_cp    TYPE i.
    DATA lv_more  TYPE i.
    DATA lv_off   TYPE i.
    DATA lv_high  TYPE i.
    DATA lv_lines TYPE i.

    " the UTF-8 bytes, decoded by hand: the one conversion every release
    " and the transpiler have, and no character-code API is needed
    lv_x = conv_get_xstring_by_string( CONV string( val ) ).
    DATA(lv_len) = xstrlen( lv_x ).

    WHILE lv_off < lv_len.

      lv_byte = lv_x+lv_off(1).
      lv_off = lv_off + 1.
      IF lv_byte < 128.
        lv_cp = lv_byte.
        lv_more = 0.
      ELSEIF lv_byte < 224.
        lv_cp = lv_byte MOD 32.
        lv_more = 1.
      ELSEIF lv_byte < 240.
        lv_cp = lv_byte MOD 16.
        lv_more = 2.
      ELSE.
        lv_cp = lv_byte MOD 8.
        lv_more = 3.
      ENDIF.

      DO lv_more TIMES.
        IF lv_off >= lv_len.
          EXIT.
        ENDIF.
        lv_byte = lv_x+lv_off(1).
        lv_off = lv_off + 1.
        lv_cp = lv_cp * 64 + ( lv_byte MOD 64 ).
      ENDDO.

      " a converter that writes a surrogate pair as two three-byte
      " sequences (CESU-8): the low half joins the high half before it
      IF lv_cp >= 56320 AND lv_cp <= 57343 AND lv_high > 0.
        lv_cp = 65536 + ( lv_high - 55296 ) * 1024 + ( lv_cp - 56320 ).
        lv_lines = lines( result ).
        DELETE result INDEX lv_lines.
      ENDIF.
      IF lv_cp >= 55296 AND lv_cp <= 56319.
        lv_high = lv_cp.
      ELSE.
        lv_high = 0.
      ENDIF.

      INSERT lv_cp INTO TABLE result.

    ENDWHILE.

  ENDMETHOD.

  METHOD c_escape_xml.

    " one CA scan up front: replace( occ = 0 ) copies the whole string on
    " every call even when nothing matches, and a value without any special
    " character is the COMMON case - that made every attribute value pay for
    " seven full copies. A value that does carry one still runs all seven
    " replaces below, unchanged
    IF gv_xml_escape_specials IS INITIAL.
      " the XML-illegal control characters as one string, so the CA scan
      " stays a single statement; built from their UTF-8 bytes. Behind them
      " the two non-characters U+FFFE and U+FFFF (EF BF BE, EF BF BF): a
      " legacy long text through a broken codepage conversion carries them,
      " and the XMLView parser refuses the whole document for one of them
      TRY.
          gv_xml_escape_controls = conv_get_string_by_xstring(
              CONV xstring( `000102030405060708` && `0B0C` && `0E0F101112131415161718191A1B1C1D1E1F`
                            && `EFBFBE` && `EFBFBF` ) ).
        CATCH z2ui5_cx_utk_util_error.
          " No codepage API here (UNSUPPORTED_CODEPAGE_API). Degrade instead of
          " failing: the set stays empty, the CA scan below then matches no
          " control character and the drop loop never runs, while `&`, `<`, `>`,
          " `"`, newline, CR and tab are escaped exactly as before. Dropping
          " those 30 exotic bytes is a repair for legacy long texts, not a
          " correctness requirement of the view - so losing it must not cost
          " the render. Before this, a missing class raised out of the utility
          " and took down every view on the first escape of the process.
          CLEAR gv_xml_escape_controls.
      ENDTRY.
      gv_xml_escape_specials = |&<>"{ cv_char_util_newline }{ cv_char_util_cr_lf(1) }{ cv_char_util_horizontal_tab }| &&
          gv_xml_escape_controls.
    ENDIF.
    result = val.
    IF result NA gv_xml_escape_specials.
      RETURN.
    ENDIF.

    result = replace( val  = result
                      sub  = `&`
                      with = `&amp;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `<`
                      with = `&lt;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `>`
                      with = `&gt;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `"`
                      with = `&quot;`
                      occ  = 0 ).
    " whitespace as character references - a literal LF/CR/TAB in an attribute
    " value is turned into a plain space by XML attribute-value normalization,
    " so line breaks (e.g. a two-line noDataText) would silently disappear
    result = replace( val  = result
                      sub  = cv_char_util_newline
                      with = `&#xA;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = cv_char_util_cr_lf(1)
                      with = `&#xD;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = cv_char_util_horizontal_tab
                      with = `&#x9;`
                      occ  = 0 ).

    " what is left of the control range is illegal in XML 1.0 outright -
    " U+0000-U+0008, U+000B, U+000C, U+000E-U+001F cannot even be written
    " as character references, and UI5's XMLView parser rejects the whole
    " document over one such byte (a form feed or record separator out of a
    " legacy long text blanks the view). They carry no meaning in an
    " attribute value, so they are dropped. Only reached for a value that
    " passed the CA scan above - see gv_xml_escape_specials
    IF result CA gv_xml_escape_controls.
      " one replace per character, no regex: [[:cntrl:]] is not a class every
      " runtime this code runs on knows (the transpiled one left every byte
      " in place), and this branch is the rare one
      DATA(lv_off) = 0.
      DATA(lv_len) = strlen( gv_xml_escape_controls ).
      WHILE lv_off < lv_len.
        result = replace( val  = result
                          sub  = gv_xml_escape_controls+lv_off(1)
                          with = ``
                          occ  = 0 ).
        lv_off = lv_off + 1.
      ENDWHILE.
    ENDIF.

  ENDMETHOD.

  METHOD file_get_mimetype.

    DATA(lv_name) = to_lower( c_trim( val ) ).
    SPLIT lv_name AT `.` INTO TABLE DATA(lt_parts).
    " no name, no extension - an empty name splits into no part at all, a
    " name without a dot into one: `pdf` is a file called pdf, not a PDF
    IF lines( lt_parts ) < 2.
      result = `application/octet-stream`.
      RETURN.
    ENDIF.
    DATA(lv_ext) = lt_parts[ lines( lt_parts ) ].

    CASE lv_ext.
      WHEN `txt` OR `text` OR `log` OR `md`.
        result = `text/plain`.
      WHEN `html` OR `htm`.
        result = `text/html`.
      WHEN `css`.
        result = `text/css`.
      WHEN `csv`.
        result = `text/csv`.
      WHEN `js` OR `mjs`.
        result = `text/javascript`.
      WHEN `json`.
        result = `application/json`.
      WHEN `xml`.
        result = `application/xml`.
      WHEN `pdf`.
        result = `application/pdf`.
      WHEN `zip`.
        result = `application/zip`.
      WHEN `png`.
        result = `image/png`.
      WHEN `jpg` OR `jpeg`.
        result = `image/jpeg`.
      WHEN `gif`.
        result = `image/gif`.
      WHEN `svg`.
        result = `image/svg+xml`.
      WHEN `webp`.
        result = `image/webp`.
      WHEN `ico`.
        result = `image/x-icon`.
      WHEN `mp3`.
        result = `audio/mpeg`.
      WHEN `mp4`.
        result = `video/mp4`.
      WHEN `woff`.
        result = `font/woff`.
      WHEN `woff2`.
        result = `font/woff2`.
      WHEN `ttf`.
        result = `font/ttf`.
      WHEN `otf`.
        result = `font/otf`.
      WHEN `xlsx`.
        result = `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`.
      WHEN `xls`.
        result = `application/vnd.ms-excel`.
      WHEN `docx`.
        result = `application/vnd.openxmlformats-officedocument.wordprocessingml.document`.
      WHEN `doc`.
        result = `application/msword`.
      WHEN `pptx`.
        result = `application/vnd.openxmlformats-officedocument.presentationml.presentation`.
      WHEN `ppt`.
        result = `application/vnd.ms-powerpoint`.
      WHEN OTHERS.
        result = `application/octet-stream`.
    ENDCASE.

  ENDMETHOD.

  METHOD time_stampl_to_tz.

    DATA lv_tz TYPE c LENGTH 6.

    CLEAR date.
    CLEAR time.
    lv_tz = time_check_zone( tz ).

    " 8: the zone is not in TTZZ, 12: the time stamp is no valid one
    CONVERT TIME STAMP val TIME ZONE lv_tz INTO DATE date TIME time.
    IF sy-subrc >= 8.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |TIME_STAMPL_TO_TZ: { val } cannot be converted to time zone { lv_tz } (sy-subrc { sy-subrc })|.
    ENDIF.

  ENDMETHOD.

  METHOD time_check_zone.

    result = c_trim( tz ).
    IF strlen( result ) > 6.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ result } is no SAP time zone key (TTZZ, at most six characters)|.
    ENDIF.

  ENDMETHOD.

  METHOD currency_get_decimals.

    DATA lr_row TYPE REF TO data.
    FIELD-SYMBOLS <row>  TYPE any.
    FIELD-SYMBOLS <comp> TYPE any.

    result = 2.
    DATA(lv_key) = to_upper( c_trim( currency ) ).
    IF lv_key IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        IF check_abap_cloud( ) = abap_true.
          DATA(lv_tab) = `I_CURRENCY`.
        ELSE.
          lv_tab = `TCURX`.
        ENDIF.
        CREATE DATA lr_row TYPE (lv_tab).
        ASSIGN lr_row->* TO <row>.
        IF check_abap_cloud( ) = abap_true.
          SELECT SINGLE *
            FROM (lv_tab)
            WHERE currency = @lv_key
            INTO CORRESPONDING FIELDS OF @<row>.
        ELSE.
          SELECT SINGLE *
            FROM (lv_tab)
            WHERE currkey = @lv_key
            INTO CORRESPONDING FIELDS OF @<row>.
        ENDIF.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        ASSIGN COMPONENT `DECIMALS` OF STRUCTURE <row> TO <comp>.
        IF <comp> IS NOT ASSIGNED.
          ASSIGN COMPONENT `CURRDEC` OF STRUCTURE <row> TO <comp>.
        ENDIF.
        IF <comp> IS ASSIGNED.
          result = <comp>.
        ENDIF.
      CATCH cx_root.
        " no table to read (not released, not there): ISO 4217
        result = currency_iso_decimals( lv_key ).
    ENDTRY.

  ENDMETHOD.

  METHOD unit_get_decimals.

    DATA lr_row TYPE REF TO data.
    FIELD-SYMBOLS <row>  TYPE any.
    FIELD-SYMBOLS <comp> TYPE any.

    result = -1.
    DATA(lv_key) = to_upper( c_trim( unit ) ).
    IF lv_key IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        IF check_abap_cloud( ) = abap_true.
          DATA(lv_tab) = `I_UNITOFMEASURE`.
        ELSE.
          lv_tab = `T006`.
        ENDIF.
        CREATE DATA lr_row TYPE (lv_tab).
        ASSIGN lr_row->* TO <row>.
        IF check_abap_cloud( ) = abap_true.
          SELECT SINGLE *
            FROM (lv_tab)
            WHERE unitofmeasure = @lv_key
            INTO CORRESPONDING FIELDS OF @<row>.
        ELSE.
          SELECT SINGLE *
            FROM (lv_tab)
            WHERE msehi = @lv_key
            INTO CORRESPONDING FIELDS OF @<row>.
        ENDIF.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        " the decimals for display - the view names them one way, T006 another
        ASSIGN COMPONENT `UNITOFMEASUREDSPNMBROFDCMLS` OF STRUCTURE <row> TO <comp>.
        IF <comp> IS NOT ASSIGNED.
          ASSIGN COMPONENT `DECAN` OF STRUCTURE <row> TO <comp>.
        ENDIF.
        IF <comp> IS ASSIGNED.
          result = <comp>.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
        " no table to read - unknown
    ENDTRY.

  ENDMETHOD.

  METHOD db_reset_table_buffer.

    DATA lv_fm      TYPE c LENGTH 30 VALUE `SBUF_GENERIC_RESET`.
    DATA lv_tabname TYPE c LENGTH 30.

    IF check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.

    lv_tabname = val.
    " called by name, so the class compiles where the module does not exist
    TRY.
        CALL FUNCTION lv_fm
          EXPORTING
            sync    = abap_true
            tabname = lv_tabname
          EXCEPTIONS
            error_message = 1
            OTHERS        = 2.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD db_select_by_name.

    DATA(lv_tab) = to_upper( c_trim( tabname ) ).
    DATA(lv_where) = CONV string( where ).

    IF check_auth = abap_true AND auth_check_table_display( lv_tab ) = abap_false.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |DB_NO_AUTHORIZATION - no display authorization for table { lv_tab }|.
    ENDIF.

    result = rtti_create_tab_by_name( lv_tab ).
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    ASSIGN result->* TO <tab>.
    " rtti_create_tab_by_name answers an unknown name with an unbound
    " reference - the SELECT below would dump on the unassigned target
    IF <tab> IS NOT ASSIGNED.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |DB_TABLE_NOT_FOUND - no table or view { lv_tab }|.
    ENDIF.

    TRY.
        IF max_rows > 0.
          SELECT * FROM (lv_tab) WHERE (lv_where) ORDER BY PRIMARY KEY INTO TABLE @<tab> UP TO @max_rows ROWS.
        ELSE.
          SELECT * FROM (lv_tab) WHERE (lv_where) ORDER BY PRIMARY KEY INTO TABLE @<tab>.
        ENDIF.
      CATCH cx_root INTO DATA(lx_error).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = lx_error.
    ENDTRY.

  ENDMETHOD.

  METHOD db_count_by_name.

    DATA(lv_tab) = to_upper( c_trim( tabname ) ).
    DATA(lv_where) = CONV string( where ).

    IF check_auth = abap_true AND auth_check_table_display( lv_tab ) = abap_false.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |DB_NO_AUTHORIZATION - no display authorization for table { lv_tab }|.
    ENDIF.

    TRY.
        SELECT COUNT(*) FROM (lv_tab) WHERE (lv_where) INTO @result.
      CATCH cx_root INTO DATA(lx_error).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = lx_error.
    ENDTRY.

  ENDMETHOD.

  METHOD job_get_status.

    DATA lv_tab TYPE string.

    DATA(lv_jobname) = to_upper( c_trim( jobname ) ).
    DATA(lv_jobcount) = c_trim( jobcount ).

    IF check_abap_cloud( ).
      IF lv_jobname IS INITIAL OR lv_jobcount IS INITIAL.
        RETURN.
      ENDIF.
      TRY.
          " the name as it was given: the framework's names are not ours to change
          lv_jobname = c_trim( jobname ).
          DATA(lr_status) = sys_method_param( type_name = `CL_APJ_RT_API`
                                              method    = `GET_JOB_STATUS`
                                              parameter = `EV_JOB_STATUS` ).
          DATA(lt_call) = VALUE abap_parmbind_tab(
              ( name = `IV_JOBNAME`    kind = cl_abap_objectdescr=>exporting value = REF #( lv_jobname ) )
              ( name = `IV_JOBCOUNT`   kind = cl_abap_objectdescr=>exporting value = REF #( lv_jobcount ) )
              ( name = `EV_JOB_STATUS` kind = cl_abap_objectdescr=>importing value = lr_status ) ).
          dyn_call( class_name = `CL_APJ_RT_API`
                    name       = `GET_JOB_STATUS`
                    t_param    = lt_call ).
          FIELD-SYMBOLS <status> TYPE any.
          ASSIGN lr_status->* TO <status>.
          result = c_trim( CONV string( <status> ) ).
        CATCH cx_root.
          CLEAR result.
      ENDTRY.
      RETURN.
    ENDIF.

    TRY.
        lv_tab = `TBTCO`.
        SELECT SINGLE status FROM (lv_tab) WHERE jobname = @lv_jobname AND jobcount = @lv_jobcount INTO @result.
        IF sy-subrc <> 0.
          CLEAR result.
        ENDIF.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD job_get_log.

    DATA lr_log      TYPE REF TO data.
    DATA lv_jobname  TYPE c LENGTH 32.
    DATA lv_jobcount TYPE c LENGTH 8.
    FIELD-SYMBOLS <log>   TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>   TYPE any.
    FIELD-SYMBOLS <field> TYPE any.

    x_raise_on_cloud( `job_get_log` ).

    lv_jobname  = to_upper( c_trim( jobname ) ).
    lv_jobcount = c_trim( jobcount ).
    IF lv_jobname IS INITIAL OR lv_jobcount IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        CREATE DATA lr_log TYPE STANDARD TABLE OF (`TBTC5`).
        ASSIGN lr_log->* TO <log>.

        DATA(lv_fm) = `BP_JOBLOG_READ`.
        CALL FUNCTION lv_fm
          EXPORTING
            jobcount      = lv_jobcount
            jobname       = lv_jobname
          TABLES
            joblogtbl     = <log>
          EXCEPTIONS
            error_message = 1
            OTHERS        = 2.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.

        LOOP AT <log> ASSIGNING <row>.
          DATA(ls_entry) = VALUE ty_s_job_log( ).
          UNASSIGN <field>.
          ASSIGN COMPONENT `ENTERDATE` OF STRUCTURE <row> TO <field>.
          IF <field> IS ASSIGNED.
            ls_entry-date = <field>.
          ENDIF.
          UNASSIGN <field>.
          ASSIGN COMPONENT `ENTERTIME` OF STRUCTURE <row> TO <field>.
          IF <field> IS ASSIGNED.
            ls_entry-time = <field>.
          ENDIF.
          UNASSIGN <field>.
          ASSIGN COMPONENT `MSGTYPE` OF STRUCTURE <row> TO <field>.
          IF <field> IS ASSIGNED.
            ls_entry-msgtype = <field>.
          ENDIF.
          UNASSIGN <field>.
          ASSIGN COMPONENT `MSGID` OF STRUCTURE <row> TO <field>.
          IF <field> IS ASSIGNED.
            ls_entry-msgid = <field>.
          ENDIF.
          UNASSIGN <field>.
          ASSIGN COMPONENT `MSGNO` OF STRUCTURE <row> TO <field>.
          IF <field> IS ASSIGNED.
            ls_entry-msgno = <field>.
          ENDIF.
          UNASSIGN <field>.
          ASSIGN COMPONENT `TEXT` OF STRUCTURE <row> TO <field>.
          IF <field> IS ASSIGNED.
            ls_entry-text = c_trim( CONV string( <field> ) ).
          ENDIF.
          INSERT ls_entry INTO TABLE result.
        ENDLOOP.

      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD check_msg_container.

    DATA(lv_kind) = rtti_get_type_kind( val ).
    result = xsdbool( lv_kind = cl_abap_datadescr=>typekind_table
                   OR lv_kind = cl_abap_datadescr=>typekind_struct1
                   OR lv_kind = cl_abap_datadescr=>typekind_struct2
                   OR lv_kind = cl_abap_datadescr=>typekind_oref ).

  ENDMETHOD.

  METHOD filter_token_fill.

    " built by concatenation, not REPLACE ... WITH: LOW and HIGH are data,
    " and the transpiled runtime reads a WITH text like a regex replacement
    " ( `$&`, `$$`, `\{` change - backlog item runtime-replace-with-literal ).
    " HIGH first: a LOW that spells `{HIGH}` is then never substituted a
    " second time ( {LOW} stands before {HIGH} in every template )
    DATA lv_off  TYPE i.
    DATA lv_rest TYPE i.

    result = template.
    lv_off = find( val = result
                   sub = `{HIGH}` ).
    IF lv_off >= 0.
      lv_rest = lv_off + 6.
      result = substring( val = result
                          len = lv_off ) && high && substring( val = result
                                                               off = lv_rest ).
    ENDIF.
    lv_off = find( val = result
                   sub = `{LOW}` ).
    IF lv_off >= 0.
      lv_rest = lv_off + 5.
      result = substring( val = result
                          len = lv_off ) && low && substring( val = result
                                                              off = lv_rest ).
    ENDIF.

  ENDMETHOD.

  METHOD hash_string.

    IF gv_hash_absent = abap_true.
      result = val.
      RETURN.
    ENDIF.
    result = hash_string_by_class( val       = val
                                   classname = `CL_ABAP_MESSAGE_DIGEST` ).
    IF result IS INITIAL.
      " no digest class, or one that cannot answer: the text itself, which
      " compares exactly as before
      gv_hash_absent = abap_true.
      result = val.
    ENDIF.

  ENDMETHOD.

  METHOD hash_string_by_class.

    DATA lv_classname TYPE string.
    DATA lv_data      TYPE string.
    DATA lv_algorithm TYPE string.

    lv_classname = classname.
    lv_data      = val.
    lv_algorithm = `SHA256`.
    TRY.
        CALL METHOD (lv_classname)=>calculate_hash_for_char
          EXPORTING
            if_algorithm  = lv_algorithm
            if_data       = lv_data
          IMPORTING
            ef_hashstring = result.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD itab_filter_check_text.

    IF ignore_case = abap_true.
      IF to_upper( text ) CS search.
        result = abap_true.
      ENDIF.
    ELSEIF find( val = text
                 sub = search ) >= 0.
      result = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD msg_get_by_oref_attri.

    FIELD-SYMBOLS <comp> TYPE any.

    result = is_msg.
    DATA(lt_attri_o) = rtti_get_t_attri_by_oref( io_obj ).
    LOOP AT lt_attri_o REFERENCE INTO DATA(ls_attri_o) "#EC CI_SORTSEQ
         WHERE visibility = cv_objectdescr_public.
      " UNASSIGN + IS ASSIGNED, not sy-subrc - the loop-carried case (see
      " error_get_attributes). Here a stale 0 maps the PREVIOUS attribute's
      " value onto this one's name, i.e. a message id, number or placeholder
      " taken from the wrong attribute
      UNASSIGN <comp>.
      ASSIGN io_obj->(ls_attri_o->name) TO <comp>.
      IF <comp> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      result = msg_map( name = ls_attri_o->name
                        val  = <comp>
                        msg  = result ).
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_internal_tab.

    " the RAP shape is a property of the ROW TYPE: decided on the first
    " structured row and handed down, not asked of every row - the check
    " describes every table component of a row, which a business table of a
    " few thousand rows paid a few thousand times before the box even
    " decided it carries no message at all
    DATA(lv_rap)   = abap_false.
    DATA(lv_first) = abap_true.
    LOOP AT it_tab ASSIGNING FIELD-SYMBOL(<row>).
      IF lv_first = abap_true.
        lv_first = abap_false.
        DATA(lv_row_kind) = rtti_get_type_kind( <row> ).
        IF lv_row_kind = cl_abap_datadescr=>typekind_struct1
            OR lv_row_kind = cl_abap_datadescr=>typekind_struct2.
          lv_rap = check_is_rap_struct( <row> ).
        ENDIF.
      ENDIF.
      IF lv_rap = abap_true AND <row> IS NOT INITIAL.
        INSERT LINES OF msg_get_rap( <row> ) INTO TABLE result.
      ELSE.
        INSERT LINES OF msg_get_internal( val          = <row>
                                          iv_check_rap = abap_false ) INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD xml_srtti_parse_pair.
    DATA srtti TYPE REF TO object.
    DATA rtti_type TYPE REF TO cl_abap_typedescr.
    DATA lo_datadescr TYPE REF TO cl_abap_datadescr.
    FIELD-SYMBOLS <variable> TYPE data.

    " both documents come from the database - nothing is deserialized before
    " each is known to hold S-RTTI objects only (the data document too: the
    " type it is read into can hold object references)
    IF xml_srtti_check_classes( iv_type ) = abap_false OR xml_srtti_check_classes( iv_data ) = abap_false.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `The stored document names a class that is not part of S-RTTI - it is not read`.
    ENDIF.

    CALL TRANSFORMATION id SOURCE XML iv_type RESULT srtti = srtti.
    IF srtti IS NOT BOUND.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `The stored document holds no S-RTTI type description`.
    ENDIF.

    CALL METHOD srtti->(`GET_RTTI`)
      RECEIVING
        rtti = rtti_type.

    lo_datadescr ?= rtti_type.

    CREATE DATA result TYPE HANDLE lo_datadescr.

    ASSIGN result->* TO <variable>.
    CALL TRANSFORMATION id SOURCE XML iv_data RESULT dobj = <variable>.

  ENDMETHOD.

  METHOD ui5_get_type_require.

    result = `{DateType: 'sap/ui/model/type/Date', TimeType: 'sap/ui/model/type/Time', `
          && `FloatType: 'sap/ui/model/type/Float', IntType: 'sap/ui/model/type/Integer', `
          && `CurrType: 'sap/ui/model/type/Currency', UnitType: 'sap/ui/model/type/Unit'}`.

  ENDMETHOD.

  METHOD ui5_get_model_type.

    IF check_currency = abap_true.
      result = `CurrType`.
      RETURN.
    ENDIF.
    IF check_unit = abap_true.
      result = `UnitType`.
      RETURN.
    ENDIF.

    CASE type_kind.
      WHEN cl_abap_typedescr=>typekind_date.
        result = `DateType`.
      WHEN cl_abap_typedescr=>typekind_time.
        result = `TimeType`.
      WHEN cl_abap_typedescr=>typekind_int
          OR cl_abap_typedescr=>typekind_int1
          OR cl_abap_typedescr=>typekind_int2
          OR `8`.
        " `8`: typekind_int8, a constant lower releases do not have
        result = `IntType`.
      WHEN cl_abap_typedescr=>typekind_packed
          OR cl_abap_typedescr=>typekind_float
          OR cl_abap_typedescr=>typekind_decfloat16
          OR cl_abap_typedescr=>typekind_decfloat34.
        result = `FloatType`.
    ENDCASE.

  ENDMETHOD.

  METHOD ui5_get_format_options.

    IF check_currency = abap_true OR check_unit = abap_true.
      " the digits come with the currency or the unit (CLDR), the code is
      " a column or a field of its own
      result = `{showMeasure: false}`.
      RETURN.
    ENDIF.

    CASE ui5_get_model_type( type_kind ).
      WHEN `DateType`.
        result = `{source: {pattern: 'yyyy-MM-dd'}}`.
      WHEN `TimeType`.
        result = `{source: {pattern: 'HH:mm:ss'}}`.
      WHEN `IntType`.
        result = `{groupingEnabled: true}`.
      WHEN `FloatType`.
        IF type_kind = cl_abap_typedescr=>typekind_packed.
          result = |\{minFractionDigits: { decimals }, maxFractionDigits: { decimals }, groupingEnabled: true\}|.
        ELSE.
          result = `{groupingEnabled: true}`.
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD ui5_binding_by_kind.

    DATA(lv_currency) = xsdbool( currency_path IS NOT INITIAL ).
    DATA(lv_unit) = xsdbool( lv_currency = abap_false AND unit_path IS NOT INITIAL ).

    DATA(lv_type) = ui5_get_model_type( type_kind      = type_kind
                                        check_currency = lv_currency
                                        check_unit     = lv_unit ).
    IF lv_type IS INITIAL.
      result = |\{{ path }\}|.
      RETURN.
    ENDIF.

    DATA(lv_options) = ui5_get_format_options( type_kind      = type_kind
                                               decimals       = decimals
                                               check_currency = lv_currency
                                               check_unit     = lv_unit ).

    IF lv_currency = abap_true.
      result = |\{parts: [\{path: '{ path }'\}, \{path: '{ currency_path }'\}], type: '{ lv_type }', formatOptions: { lv_options }\}|.
    ELSEIF lv_unit = abap_true.
      result = |\{parts: [\{path: '{ path }'\}, \{path: '{ unit_path }'\}], type: '{ lv_type }', formatOptions: { lv_options }\}|.
    ELSE.
      result = |\{path: '{ path }', type: '{ lv_type }', formatOptions: { lv_options }\}|.
    ENDIF.

  ENDMETHOD.

  METHOD ui5_binding_typed.

    DATA(lo_descr) = cl_abap_typedescr=>describe_by_data( val ).
    " a TIMESTAMP / TIMESTAMPL is a packed number here and an ISO text in
    " the model - a FloatType would refuse to parse it
    IF lo_descr->kind <> cl_abap_typedescr=>kind_elem
        OR lo_descr->absolute_name = `\TYPE=TIMESTAMP`
        OR lo_descr->absolute_name = `\TYPE=TIMESTAMPL`.
      result = |\{{ path }\}|.
      RETURN.
    ENDIF.

    DATA(lo_elem) = CAST cl_abap_elemdescr( lo_descr ).
    result = ui5_binding_by_kind( path          = path
                                  type_kind     = lo_descr->type_kind
                                  decimals      = lo_elem->decimals
                                  currency_path = currency_path
                                  unit_path     = unit_path ).

  ENDMETHOD.

  METHOD ui5_binding_typed_comp.

    DATA lv_currency TYPE string.
    DATA lv_unit     TYPE string.
    FIELD-SYMBOLS <val> TYPE any.

    DATA(lv_comp) = to_upper( condense( comp ) ).
    ASSIGN COMPONENT lv_comp OF STRUCTURE struc TO <val>.
    IF sy-subrc <> 0.
      result = |\{{ lv_comp }\}|.
      RETURN.
    ENDIF.

    DATA(ls_ref) = rtti_get_ref_field( struc = struc
                                       comp  = lv_comp ).
    IF ls_ref-currency = abap_true.
      lv_currency = ls_ref-name.
    ELSE.
      lv_unit = ls_ref-name.
    ENDIF.

    result = ui5_binding_typed( path          = lv_comp
                                val           = <val>
                                currency_path = lv_currency
                                unit_path     = lv_unit ).

  ENDMETHOD.

  METHOD rtti_get_ref_field.

    DATA lr_fields TYPE REF TO data.
    DATA lo_type   TYPE REF TO cl_abap_datadescr.
    DATA lv_ref    TYPE string.
    FIELD-SYMBOLS <fields>   TYPE STANDARD TABLE.
    FIELD-SYMBOLS <field>    TYPE any.
    FIELD-SYMBOLS <name>     TYPE any.
    FIELD-SYMBOLS <reffield> TYPE any.
    FIELD-SYMBOLS <datatype> TYPE any.
    FIELD-SYMBOLS <ref>      TYPE any.

    DATA(lv_comp) = to_upper( condense( comp ) ).

    TRY.
        DATA(lo_descr) = cl_abap_typedescr=>describe_by_data( struc ).
        IF lo_descr->kind <> cl_abap_typedescr=>kind_struct OR lo_descr->is_ddic_type( ) = abap_false.
          RETURN.
        ENDIF.
        DATA(lo_struct) = CAST cl_abap_structdescr( lo_descr ).

        " DDFIELDS is not released on ABAP Cloud - there the lookup raises
        " and the field has no reference field
        lo_type ?= rtti_describe_by_name( `DDFIELDS` ).
        CREATE DATA lr_fields TYPE HANDLE lo_type.
        ASSIGN lr_fields->* TO <fields>.

        CALL METHOD lo_struct->(`GET_DDIC_FIELD_LIST`)
          RECEIVING
            p_field_list = <fields>
          EXCEPTIONS
            not_found    = 1
            no_ddic_type = 2
            OTHERS       = 3.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.

        LOOP AT <fields> ASSIGNING <field>.
          UNASSIGN: <name>, <reffield>, <datatype>.
          ASSIGN COMPONENT `FIELDNAME` OF STRUCTURE <field> TO <name>.
          IF <name> IS NOT ASSIGNED.
            RETURN.
          ENDIF.
          IF to_upper( condense( CONV string( <name> ) ) ) <> lv_comp.
            CONTINUE.
          ENDIF.

          ASSIGN COMPONENT `REFFIELD` OF STRUCTURE <field> TO <reffield>.
          ASSIGN COMPONENT `DATATYPE` OF STRUCTURE <field> TO <datatype>.
          IF <reffield> IS NOT ASSIGNED OR <datatype> IS NOT ASSIGNED.
            RETURN.
          ENDIF.
          IF <datatype> <> `CURR` AND <datatype> <> `QUAN`.
            RETURN.
          ENDIF.
          lv_ref = to_upper( condense( CONV string( <reffield> ) ) ).
          IF lv_ref IS INITIAL.
            RETURN.
          ENDIF.
          " the DDIC may name a field of another table (T001-WAERS) - only
          " a field of the same row can be bound beside the amount
          ASSIGN COMPONENT lv_ref OF STRUCTURE struc TO <ref>.
          IF sy-subrc <> 0.
            RETURN.
          ENDIF.

          result-name     = lv_ref.
          result-currency = xsdbool( <datatype> = `CURR` ).
          RETURN.
        ENDLOOP.

      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD conv_get_xstring_by_bintab.

    DATA lv_hex TYPE string.
    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <x>    TYPE x.

    " the bytes of every line in hex, then one conversion: an xstring has no
    " append operator, and CONCATENATE ... IN BYTE MODE is not used here
    LOOP AT val ASSIGNING <line>.
      ASSIGN <line> TO <x> CASTING.
      lv_hex = lv_hex && CONV string( <x> ).
    ENDLOOP.

    IF length > 0 AND strlen( lv_hex ) > length * 2.
      lv_hex = substring( val = lv_hex
                          len = length * 2 ).
    ENDIF.
    result = lv_hex.

  ENDMETHOD.

  METHOD rtti_get_ref_type_name.

    DATA lo_refdescr TYPE REF TO cl_abap_refdescr.

    TRY.
        " the relative name, not the absolute one: `\INTERFACE=ZIF_ANY` on a
        " system, `\CLASS=ZIF_ANY` in the transpiled runtime - the relative
        " name is `ZIF_ANY` on both
        lo_refdescr ?= cl_abap_typedescr=>describe_by_data( val ).
        result = lo_refdescr->get_referenced_type( )->get_relative_name( ).
      CATCH cx_root INTO DATA(lx).
        " not a reference variable - a programming error at the caller
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = `RTTI_NOT_AN_OBJECT_REFERENCE`
            previous = lx.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_ddic_name.

    IF type IS NOT BOUND.
      RETURN.
    ENDIF.
    IF type->is_ddic_type( ) = abap_true.
      result = type->get_relative_name( ).
    ENDIF.

  ENDMETHOD.

  METHOD bal_get_headers.

    TYPES:
      BEGIN OF ty_s_row,
        log_handle TYPE c LENGTH 22,
        altcode    TYPE c LENGTH 20,
        alprog     TYPE c LENGTH 40,
        almode     TYPE c LENGTH 1,
        probclass  TYPE c LENGTH 1,
        msg_cnt_al TYPE i,
        msg_cnt_a  TYPE i,
        msg_cnt_e  TYPE i,
        msg_cnt_w  TYPE i,
        msg_cnt_i  TYPE i,
        msg_cnt_s  TYPE i,
      END OF ty_s_row.
    TYPES ty_handle TYPE c LENGTH 22.
    DATA lt_key    TYPE STANDARD TABLE OF ty_handle WITH EMPTY KEY.
    DATA lt_row    TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.
    DATA lv_handle TYPE ty_handle.

    x_raise_on_cloud( `bal_get_headers` ).

    LOOP AT t_handle INTO DATA(lv_text).
      lv_handle = lv_text.
      INSERT lv_handle INTO TABLE lt_key.
    ENDLOOP.
    " FOR ALL ENTRIES of an empty table reads them all
    IF lt_key IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        DATA(lv_tab) = `BALHDR`.
        SELECT log_handle, altcode, alprog, almode, probclass,
               msg_cnt_al, msg_cnt_a, msg_cnt_e, msg_cnt_w, msg_cnt_i, msg_cnt_s
          FROM (lv_tab)
          FOR ALL ENTRIES IN @lt_key
          WHERE log_handle = @lt_key-table_line
          INTO CORRESPONDING FIELDS OF TABLE @lt_row.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

    LOOP AT lt_row INTO DATA(ls_row).
      DATA(ls_head) = VALUE ty_s_bal_header_count( ).
      ls_head-log_handle = ls_row-log_handle.
      ls_head-tcode      = ls_row-altcode.
      ls_head-program    = ls_row-alprog.
      ls_head-mode       = ls_row-almode.
      ls_head-probclass  = ls_row-probclass.
      ls_head-cnt_all    = ls_row-msg_cnt_al.
      ls_head-cnt_a      = ls_row-msg_cnt_a.
      ls_head-cnt_e      = ls_row-msg_cnt_e.
      ls_head-cnt_w      = ls_row-msg_cnt_w.
      ls_head-cnt_i      = ls_row-msg_cnt_i.
      ls_head-cnt_s      = ls_row-msg_cnt_s.
      INSERT ls_head INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD bal_refresh.

    DATA lr_handles TYPE REF TO data.
    DATA lr_line    TYPE REF TO data.
    FIELD-SYMBOLS <handles> TYPE ANY TABLE.
    FIELD-SYMBOLS <handle>  TYPE any.

    IF t_handle IS INITIAL OR check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.

    " by name, so the class compiles where the types do not exist
    TRY.
        CREATE DATA lr_handles TYPE ('BAL_T_LOGH').
        ASSIGN lr_handles->* TO <handles>.
        CREATE DATA lr_line TYPE ('BALLOGHNDL').
        ASSIGN lr_line->* TO <handle>.
        LOOP AT t_handle INTO DATA(lv_handle).
          <handle> = lv_handle.
          INSERT <handle> INTO TABLE <handles>.
        ENDLOOP.

        DATA(lv_fm) = `BAL_GLB_MEMORY_REFRESH`.
        CALL FUNCTION lv_fm
          EXPORTING
            i_refresh_all            = space
            i_t_logs_to_be_refreshed = <handles>
          EXCEPTIONS
            not_authorized           = 1
            error_message            = 2
            OTHERS                   = 3.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
        " the memory stays as it is - the caller goes on
    ENDTRY.

  ENDMETHOD.

  METHOD tr_set_field.

    FIELD-SYMBOLS <value> TYPE any.

    ASSIGN COMPONENT name OF STRUCTURE structure TO <value>.
    IF <value> IS NOT ASSIGNED.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |The transport tables have no field { name }|.
    ENDIF.
    <value> = value.

  ENDMETHOD.

  METHOD tr_add_table_keys.

    DATA lr_e071   TYPE REF TO data.
    DATA lr_e071k  TYPE REF TO data.
    DATA lr_line   TYPE REF TO data.
    DATA lr_line_k TYPE REF TO data.
    DATA lv_fm     TYPE string.
    DATA lv_trkorr TYPE c LENGTH 20.
    FIELD-SYMBOLS <t_e071>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <t_e071k> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <e071>    TYPE any.
    FIELD-SYMBOLS <e071k>   TYPE any.

    x_raise_on_cloud( `tr_add_table_keys` ).

    IF t_key IS INITIAL.
      RETURN.
    ENDIF.
    lv_trkorr = task.

    " by name: E071, E071K and the modules are not released for ABAP Cloud,
    " where the class has to compile as well
    DATA(lv_e071)  = `E071`.
    DATA(lv_e071k) = `E071K`.
    TRY.
        CREATE DATA lr_e071 TYPE STANDARD TABLE OF (lv_e071).
        CREATE DATA lr_e071k TYPE STANDARD TABLE OF (lv_e071k).
        CREATE DATA lr_line TYPE (lv_e071).
        CREATE DATA lr_line_k TYPE (lv_e071k).
      CATCH cx_root.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = `The transport tables E071 and E071K are not known here`.
    ENDTRY.
    ASSIGN lr_e071->* TO <t_e071>.
    ASSIGN lr_e071k->* TO <t_e071k>.
    ASSIGN lr_line->* TO <e071>.
    ASSIGN lr_line_k->* TO <e071k>.

    LOOP AT t_key INTO DATA(ls_key).

      CLEAR <e071>.
      tr_set_field( EXPORTING name = `TRKORR`   value = lv_trkorr      CHANGING structure = <e071> ).
      tr_set_field( EXPORTING name = `PGMID`    value = `R3TR`         CHANGING structure = <e071> ).
      tr_set_field( EXPORTING name = `OBJECT`   value = `TABU`         CHANGING structure = <e071> ).
      tr_set_field( EXPORTING name = `OBJ_NAME` value = ls_key-tabname CHANGING structure = <e071> ).
      " K: the object stands for the keys of E071K
      tr_set_field( EXPORTING name = `OBJFUNC`  value = `K`            CHANGING structure = <e071> ).
      INSERT <e071> INTO TABLE <t_e071>.

      CLEAR <e071k>.
      tr_set_field( EXPORTING name = `TRKORR`     value = lv_trkorr      CHANGING structure = <e071k> ).
      tr_set_field( EXPORTING name = `PGMID`      value = `R3TR`         CHANGING structure = <e071k> ).
      tr_set_field( EXPORTING name = `OBJECT`     value = `TABU`         CHANGING structure = <e071k> ).
      tr_set_field( EXPORTING name = `OBJNAME`    value = ls_key-tabname CHANGING structure = <e071k> ).
      tr_set_field( EXPORTING name = `MASTERTYPE` value = `TABU`         CHANGING structure = <e071k> ).
      tr_set_field( EXPORTING name = `MASTERNAME` value = ls_key-tabname CHANGING structure = <e071k> ).
      tr_set_field( EXPORTING name = `TABKEY`     value = ls_key-tabkey  CHANGING structure = <e071k> ).
      INSERT <e071k> INTO TABLE <t_e071k>.

    ENDLOOP.

    lv_fm = `TR_APPEND_TO_COMM_OBJS_KEYS`.
    CALL FUNCTION lv_fm
      EXPORTING
        wi_trkorr     = lv_trkorr
        iv_dialog     = abap_false
      TABLES
        wt_e071       = <t_e071>
        wt_e071k      = <t_e071k>
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |The request refused the entries: { sy-msgid } { sy-msgno } { sy-msgv1 } { sy-msgv2 } { sy-msgv3 } { sy-msgv4 }|.
    ENDIF.

    lv_fm = `TR_SORT_AND_COMPRESS_COMM`.
    CALL FUNCTION lv_fm
      EXPORTING
        iv_trkorr     = lv_trkorr
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |The request could not be sorted: { sy-msgid } { sy-msgno } { sy-msgv1 } { sy-msgv2 } { sy-msgv3 } { sy-msgv4 }|.
    ENDIF.

  ENDMETHOD.

  METHOD sys_get_client_settings.

    TYPES:
      BEGIN OF ty_s_t000,
        cccategory TYPE c LENGTH 1,
        cccoractiv TYPE c LENGTH 1,
      END OF ty_s_t000.
    DATA ls_t000 TYPE ty_s_t000.

    " the client goes into the condition as text - three digits only
    DATA(lv_client) = c_trim( client ).
    IF strlen( lv_client ) <> 3 OR lv_client CN `0123456789`.
      RETURN.
    ENDIF.
    result-client = lv_client.

    " T000 is not released
    IF check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.

    " T000 is cross-client: its MANDT is the key to read, not the client
    " handling of the statement - a dynamic condition, as for a dynamic
    " table
    DATA(lv_tab) = `T000`.
    DATA(lv_where) = |MANDT = '{ lv_client }'|.
    TRY.
        SELECT SINGLE cccategory, cccoractiv
          FROM (lv_tab)
          WHERE (lv_where)
          INTO CORRESPONDING FIELDS OF @ls_t000.
        IF sy-subrc = 0.
          result-cccategory = ls_t000-cccategory.
          result-cccoractiv = ls_t000-cccoractiv.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
        " not readable here - the settings stay empty
    ENDTRY.

  ENDMETHOD.

  METHOD ddic_get_table_info.

    TYPES:
      BEGIN OF ty_s_dd02l,
        tabclass TYPE c LENGTH 8,
        contflag TYPE c LENGTH 1,
        clidep   TYPE c LENGTH 1,
      END OF ty_s_dd02l.
    DATA lv_table     TYPE c LENGTH 40.
    DATA lv_tabname   TYPE c LENGTH 30.
    DATA lv_group     TYPE c LENGTH 4.
    DATA lv_srcsystem TYPE c LENGTH 10.
    DATA lv_tab       TYPE string.
    DATA ls_dd02l     TYPE ty_s_dd02l.

    DATA(lv_name) = to_upper( c_trim( tabname ) ).
    IF lv_name IS INITIAL OR strlen( lv_name ) > 30.
      RETURN.
    ENDIF.
    result-tabname = lv_name.

    " none of the three tables is released
    IF check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.
    lv_table   = lv_name.
    lv_tabname = lv_name.

    " by name: the dictionary tables are not released for ABAP Cloud, where
    " the class has to compile as well. What cannot be read stays empty
    TRY.
        lv_tab = `DD02L`.
        SELECT SINGLE tabclass, contflag, clidep
          FROM (lv_tab)
          WHERE tabname  = @lv_tabname
            AND as4local = 'A'
            AND as4vers  = '0000'
          INTO CORRESPONDING FIELDS OF @ls_dd02l.
        IF sy-subrc = 0.
          result-found    = abap_true.
          result-tabclass = ls_dd02l-tabclass.
          result-contflag = ls_dd02l-contflag.
          result-clidep   = ls_dd02l-clidep.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    TRY.
        lv_tab = `TDDAT`.
        SELECT SINGLE cclass
          FROM (lv_tab)
          WHERE tabname = @lv_tabname
          INTO @lv_group.
        IF sy-subrc = 0.
          result-auth_group = lv_group.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    TRY.
        lv_tab = `TADIR`.
        SELECT SINGLE srcsystem
          FROM (lv_tab)
          WHERE pgmid    = 'R3TR'
            AND object   = 'TABL'
            AND obj_name = @lv_table
          INTO @lv_srcsystem.
        IF sy-subrc = 0.
          result-srcsystem = lv_srcsystem.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD ddic_find_tables.

    TYPES:
      BEGIN OF ty_s_name_range,
        sign   TYPE c LENGTH 1,
        option TYPE c LENGTH 2,
        low    TYPE c LENGTH 30,
        high   TYPE c LENGTH 30,
      END OF ty_s_name_range.
    TYPES ty_tabname TYPE c LENGTH 30.
    DATA lt_range TYPE STANDARD TABLE OF ty_s_name_range WITH EMPTY KEY.
    DATA lt_name  TYPE STANDARD TABLE OF ty_tabname WITH EMPTY KEY.

    x_raise_on_cloud( `ddic_find_tables` ).

    IF t_name IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT t_name INTO DATA(ls_name).
      INSERT VALUE #( sign   = ls_name-sign
                      option = ls_name-option
                      low    = ls_name-low
                      high   = ls_name-high ) INTO TABLE lt_range.
    ENDLOOP.

    " by name: DD02L is not released for ABAP Cloud, where the class has to
    " compile as well
    DATA(lv_tab) = `DD02L`.
    TRY.
        SELECT tabname
          FROM (lv_tab)
          WHERE tabname  IN @lt_range
            AND tabclass = 'TRANSP'
            AND as4local = 'A'
            AND as4vers  = '0000'
          ORDER BY tabname
          INTO TABLE @lt_name
          UP TO @max_rows ROWS.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |The dictionary cannot be read: { x->get_text( ) }|.
    ENDTRY.

    LOOP AT lt_name INTO DATA(lv_name).
      INSERT CONV string( lv_name ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD x_raise_on_cloud.

    IF check_abap_cloud( ).
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ method }: not available on ABAP Cloud|.
    ENDIF.

  ENDMETHOD.

  METHOD sys_fm_call.

    DATA lv_function TYPE c LENGTH 30.

    lv_function = c_trim_upper( function ).

    CALL FUNCTION lv_function
      PARAMETER-TABLE t_param
      EXCEPTION-TABLE t_exception.
    result = sy-subrc.

  ENDMETHOD.

  METHOD sys_fm_get_interface.

    DATA lr_params      TYPE REF TO data.
    DATA lv_funcname    TYPE c LENGTH 30.
    DATA lv_destination TYPE c LENGTH 32.
    DATA lv_fm          TYPE string.
    FIELD-SYMBOLS <params> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <param>  TYPE any.
    FIELD-SYMBOLS <field>  TYPE any.

    lv_funcname    = c_trim_upper( function ).
    lv_destination = destination.
    CREATE DATA lr_params TYPE STANDARD TABLE OF (`RFC_FUNINT`).
    ASSIGN lr_params->* TO <params>.

    " a static parameter list: RFC takes no parameter table below 7.57
    " (sys_fm_call), the name stays dynamic for ABAP Cloud
    lv_fm = `RFC_GET_FUNCTION_INTERFACE`.
    IF lv_destination IS INITIAL.
      CALL FUNCTION lv_fm
        EXPORTING
          funcname      = lv_funcname
        TABLES
          params        = <params>
        EXCEPTIONS
          fu_not_found  = 1
          error_message = 3
          OTHERS        = 2.
    ELSE.
      CALL FUNCTION lv_fm
        DESTINATION lv_destination
        EXPORTING
          funcname              = lv_funcname
        TABLES
          params                = <params>
        EXCEPTIONS
          fu_not_found          = 1
          system_failure        = 2
          communication_failure = 2
          OTHERS                = 2.
    ENDIF.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |function module { lv_funcname } not found|.
    ENDIF.

    LOOP AT <params> ASSIGNING <param>.
      DATA(ls_param) = VALUE ty_s_fm_param( ).
      ASSIGN COMPONENT `PARAMCLASS` OF STRUCTURE <param> TO <field>.
      ls_param-paramclass = <field>.
      ASSIGN COMPONENT `PARAMETER` OF STRUCTURE <param> TO <field>.
      ls_param-parameter = c_trim( CONV string( <field> ) ).
      ASSIGN COMPONENT `OPTIONAL` OF STRUCTURE <param> TO <field>.
      ls_param-optional = xsdbool( <field> IS NOT INITIAL ).

      ASSIGN COMPONENT `TABNAME` OF STRUCTURE <param> TO <field>.
      DATA(lv_tabname) = c_trim( CONV string( <field> ) ).
      ASSIGN COMPONENT `FIELDNAME` OF STRUCTURE <param> TO <field>.
      DATA(lv_fieldname) = c_trim( CONV string( <field> ) ).
      IF lv_tabname IS NOT INITIAL AND lv_fieldname IS NOT INITIAL.
        ls_param-typename = |{ lv_tabname }-{ lv_fieldname }|.
      ELSEIF lv_tabname IS NOT INITIAL.
        ls_param-typename = lv_tabname.
      ELSE.
        " a built-in type: EXID is the ABAP type id - C, N, D, T, P, X keep
        " their length (sys_fm_create_param), a string for them was a type
        " conflict of the dynamic call
        ASSIGN COMPONENT `EXID` OF STRUCTURE <param> TO <field>.
        ls_param-exid = <field>.
        ASSIGN COMPONENT `INTLENGTH` OF STRUCTURE <param> TO <field>.
        IF sy-subrc = 0.
          ls_param-intlength = <field>.
        ENDIF.
        ASSIGN COMPONENT `DECIMALS` OF STRUCTURE <param> TO <field>.
        IF sy-subrc = 0.
          ls_param-decimals = <field>.
        ENDIF.
        CASE ls_param-exid.
          WHEN `y`.
            ls_param-typename = `XSTRING`.
          WHEN `I`.
            ls_param-typename = `INT4`.
          WHEN `C` OR `N` OR `D` OR `T` OR `P` OR `X` OR `F`.
            " no name - sys_fm_create_param builds the type
          WHEN OTHERS.
            ls_param-typename = `STRING`.
        ENDCASE.
      ENDIF.

      INSERT ls_param INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD sys_fm_create_param.

    DATA lo_elem TYPE REF TO cl_abap_elemdescr.

    IF param-typename IS INITIAL AND param-exid IS NOT INITIAL.
      DATA(lv_chars) = COND i( WHEN param-intlength > 0 THEN param-intlength / cv_char_util_charsize ELSE 1 ).
      DATA(lv_bytes) = COND i( WHEN param-intlength > 0 THEN param-intlength ELSE 1 ).
      CASE param-exid.
        WHEN `C`.
          lo_elem = cl_abap_elemdescr=>get_c( lv_chars ).
        WHEN `N`.
          lo_elem = cl_abap_elemdescr=>get_n( lv_chars ).
        WHEN `D`.
          lo_elem = cl_abap_elemdescr=>get_d( ).
        WHEN `T`.
          lo_elem = cl_abap_elemdescr=>get_t( ).
        WHEN `P`.
          lo_elem = cl_abap_elemdescr=>get_p( p_length   = lv_bytes
                                              p_decimals = param-decimals ).
        WHEN `X`.
          lo_elem = cl_abap_elemdescr=>get_x( lv_bytes ).
        WHEN `F`.
          lo_elem = cl_abap_elemdescr=>get_f( ).
      ENDCASE.
      IF lo_elem IS BOUND.
        IF param-paramclass = `T`.
          DATA(lo_table) = cl_abap_tabledescr=>create( lo_elem ).
          CREATE DATA result TYPE HANDLE lo_table.
        ELSE.
          CREATE DATA result TYPE HANDLE lo_elem.
        ENDIF.
        RETURN.
      ENDIF.
    ENDIF.

    IF param-paramclass = `T`.
      CREATE DATA result TYPE STANDARD TABLE OF (param-typename).
    ELSE.
      CREATE DATA result TYPE (param-typename).
    ENDIF.

  ENDMETHOD.

  METHOD gos_attach.

    DATA lr_folder   TYPE REF TO data.
    DATA lr_docdata  TYPE REF TO data.
    DATA lr_docinfo  TYPE REF TO data.
    DATA lr_header   TYPE REF TO data.
    DATA lr_hex      TYPE REF TO data.
    DATA lr_object_a TYPE REF TO data.
    DATA lr_object_b TYPE REF TO data.
    DATA lv_doctype  TYPE c LENGTH 3.
    DATA lv_doc_id   TYPE c LENGTH 46.
    DATA lv_reltype  TYPE c LENGTH 4 VALUE `ATTA`.
    DATA lv_region   TYPE c LENGTH 1 VALUE `B`.
    FIELD-SYMBOLS <folder>   TYPE any.
    FIELD-SYMBOLS <docdata>  TYPE any.
    FIELD-SYMBOLS <docinfo>  TYPE any.
    FIELD-SYMBOLS <header>   TYPE STANDARD TABLE.
    FIELD-SYMBOLS <hex>      TYPE STANDARD TABLE.
    FIELD-SYMBOLS <object_a> TYPE any.
    FIELD-SYMBOLS <object_b> TYPE any.
    FIELD-SYMBOLS <line>     TYPE any.
    FIELD-SYMBOLS <field>    TYPE any.

    x_raise_on_cloud( `gos_attach` ).

    DATA(lv_file) = c_trim( CONV string( file_name ) ).
    DATA(lv_ext) = ``.
    DATA(lv_dot) = find( val = lv_file
                         sub = `.`
                         occ = -1 ).
    IF lv_dot >= 0.
      lv_ext = to_upper( substring( val = lv_file
                                    off = lv_dot + 1 ) ).
    ENDIF.
    " the document type is three characters (SOOD-OBJ_TP): DOCX, XLSX and
    " JPEG are stored as DOC, XLS and JPE - the full name, which the
    " attachment opens by, is in &SO_FILENAME. A file without an extension
    " was an empty type, which SO_DOCUMENT_INSERT_API1 rejects
    lv_doctype = COND #( WHEN lv_ext IS INITIAL THEN `BIN` ELSE lv_ext ).
    DATA(lv_descr) = COND string( WHEN description IS NOT INITIAL THEN description
                                  WHEN lv_dot > 0 THEN substring( val = lv_file
                                                                  len = lv_dot )
                                  ELSE lv_file ).

    TRY.
        " the attachment is an office document in the user's root folder
        DATA(lt_interface) = sys_fm_get_interface( `SO_DOCUMENT_INSERT_API1` ).
        lr_folder = sys_fm_create_param( VALUE #( lt_interface[ parameter = `FOLDER_ID` ] OPTIONAL ) ).
        ASSIGN lr_folder->* TO <folder>.
        CREATE DATA lr_object_a TYPE (`SOODK`).
        ASSIGN lr_object_a->* TO <object_a>.
        DATA(lv_fm) = `SO_FOLDER_ROOT_ID_GET`.
        CALL FUNCTION lv_fm
          EXPORTING
            region    = lv_region
          IMPORTING
            folder_id = <object_a>
          EXCEPTIONS
            error_message = 1
            OTHERS        = 1.
        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = `gos_attach: no office root folder`.
        ENDIF.
        <folder> = <object_a>.

        CREATE DATA lr_docdata TYPE (`SODOCCHGI1`).
        ASSIGN lr_docdata->* TO <docdata>.
        ASSIGN COMPONENT `OBJ_DESCR` OF STRUCTURE <docdata> TO <field>.
        <field> = lv_descr.
        ASSIGN COMPONENT `OBJ_NAME` OF STRUCTURE <docdata> TO <field>.
        <field> = `MESSAGE`.
        ASSIGN COMPONENT `DOC_SIZE` OF STRUCTURE <docdata> TO <field>.
        <field> = xstrlen( content ).

        CREATE DATA lr_header TYPE STANDARD TABLE OF (`SOLISTI1`).
        ASSIGN lr_header->* TO <header>.
        INSERT INITIAL LINE INTO TABLE <header> ASSIGNING <line>.
        ASSIGN COMPONENT 1 OF STRUCTURE <line> TO <field>.
        <field> = |&SO_FILENAME={ lv_file }|.
        INSERT INITIAL LINE INTO TABLE <header> ASSIGNING <line>.
        ASSIGN COMPONENT 1 OF STRUCTURE <line> TO <field>.
        <field> = `&SO_FORMAT=BIN`.

        CREATE DATA lr_hex TYPE STANDARD TABLE OF (`SOLIX`).
        ASSIGN lr_hex->* TO <hex>.
        conv_get_bintab_by_xstring( EXPORTING val    = content
                                    IMPORTING result = <hex> ).

        CREATE DATA lr_docinfo TYPE (`SOFOLENTI1`).
        ASSIGN lr_docinfo->* TO <docinfo>.
        lv_fm = `SO_DOCUMENT_INSERT_API1`.
        CALL FUNCTION lv_fm
          EXPORTING
            folder_id     = <folder>
            document_data = <docdata>
            document_type = lv_doctype
          IMPORTING
            document_info = <docinfo>
          TABLES
            object_header = <header>
            contents_hex  = <hex>
          EXCEPTIONS
            error_message = 1
            OTHERS        = 1.
        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |gos_attach: { lv_file } could not be stored|.
        ENDIF.
        ASSIGN COMPONENT `DOC_ID` OF STRUCTURE <docinfo> TO <field>.
        result = c_trim( CONV string( <field> ) ).

        " link it to the business object as an attachment
        CREATE DATA lr_object_a TYPE (`BORIDENT`).
        ASSIGN lr_object_a->* TO <object_a>.
        ASSIGN COMPONENT `OBJKEY` OF STRUCTURE <object_a> TO <field>.
        <field> = object_key.
        ASSIGN COMPONENT `OBJTYPE` OF STRUCTURE <object_a> TO <field>.
        <field> = object_type.
        CREATE DATA lr_object_b TYPE (`BORIDENT`).
        ASSIGN lr_object_b->* TO <object_b>.
        ASSIGN COMPONENT `OBJKEY` OF STRUCTURE <object_b> TO <field>.
        <field> = result.
        ASSIGN COMPONENT `OBJTYPE` OF STRUCTURE <object_b> TO <field>.
        <field> = `MESSAGE`.

        lv_fm = `BINARY_RELATION_CREATE_COMMIT`.
        CALL FUNCTION lv_fm
          EXPORTING
            obj_rolea    = <object_a>
            obj_roleb    = <object_b>
            relationtype = lv_reltype
          EXCEPTIONS
            error_message = 1
            OTHERS        = 1.
        IF sy-subrc <> 0.
          " stored and not attached: no attachment list shows the document
          " and the next commit of the caller would keep it - it goes
          " again, without a commit, as gos_delete deletes one
          TRY.
              lv_fm = `SO_DOCUMENT_DELETE_API1`.
              lv_doc_id = result.
              CALL FUNCTION lv_fm
                EXPORTING
                  document_id   = lv_doc_id
                  unread_delete = abap_true
                EXCEPTIONS
                  error_message = 1
                  OTHERS        = 1.
              IF sy-subrc <> 0.
                CLEAR sy-subrc.
              ENDIF.
            CATCH cx_root ##NO_HANDLER.
          ENDTRY.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |gos_attach: { lv_file } could not be linked to { object_type } { object_key }|.
        ENDIF.

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
        RAISE EXCEPTION lx.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD gos_list.

    DATA lr_object  TYPE REF TO data.
    DATA lr_options TYPE REF TO data.
    DATA lr_links   TYPE REF TO data.
    DATA lr_docdata TYPE REF TO data.
    DATA lr_header  TYPE REF TO data.
    DATA lv_doc_id  TYPE c LENGTH 46.
    FIELD-SYMBOLS <object>  TYPE any.
    FIELD-SYMBOLS <options> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <links>   TYPE STANDARD TABLE.
    FIELD-SYMBOLS <link>    TYPE any.
    FIELD-SYMBOLS <docdata> TYPE any.
    FIELD-SYMBOLS <header>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>    TYPE any.
    FIELD-SYMBOLS <field>   TYPE any.

    x_raise_on_cloud( `gos_list` ).

    TRY.
        " the parameter types are read from the class - by sys_method_param:
        " PARAMETER_NOT_FOUND of the functional call was a classic exception
        " no CATCH sees
        DATA(lv_class) = `CL_BINARY_RELATION`.
        DATA(lv_method) = `READ_LINKS_OF_BINRELS`.
        " by sys_method_param: a parameter the release does not have
        " raises there, get_method_parameter_type ends the program
        lr_object = sys_method_param( type_name = lv_class
                                      method    = lv_method
                                      parameter = `IS_OBJECT` ).
        ASSIGN lr_object->* TO <object>.
        ASSIGN COMPONENT `INSTID` OF STRUCTURE <object> TO <field>.
        <field> = object_key.
        ASSIGN COMPONENT `TYPEID` OF STRUCTURE <object> TO <field>.
        <field> = object_type.
        ASSIGN COMPONENT `CATID` OF STRUCTURE <object> TO <field>.
        <field> = `BO`.

        lr_options = sys_method_param( type_name = lv_class
                                       method    = lv_method
                                       parameter = `IT_RELATION_OPTIONS` ).
        ASSIGN lr_options->* TO <options>.
        INSERT INITIAL LINE INTO TABLE <options> ASSIGNING <line>.
        ASSIGN COMPONENT `SIGN` OF STRUCTURE <line> TO <field>.
        <field> = `I`.
        ASSIGN COMPONENT `OPTION` OF STRUCTURE <line> TO <field>.
        <field> = `EQ`.
        ASSIGN COMPONENT `LOW` OF STRUCTURE <line> TO <field>.
        <field> = `ATTA`.

        lr_links = sys_method_param( type_name = lv_class
                                     method    = lv_method
                                     parameter = `ET_LINKS` ).
        ASSIGN lr_links->* TO <links>.

        DATA(lt_param) = VALUE abap_parmbind_tab(
            ( name = `IS_OBJECT`           kind = cl_abap_objectdescr=>exporting value = lr_object )
            ( name = `IT_RELATION_OPTIONS` kind = cl_abap_objectdescr=>exporting value = lr_options )
            ( name = `ET_LINKS`            kind = cl_abap_objectdescr=>importing value = lr_links ) ).
        TRY.
            CALL METHOD (lv_class)=>(lv_method)
              PARAMETER-TABLE lt_param.
          CATCH cx_sy_dyn_call_error INTO DATA(x_call).
            " the call itself was not made (no such method, a parameter it
            " does not have): that says nothing about the attachments - it
            " read as "none", and gos_delete as "not attached". The CATCH
            " below wraps it
            RAISE EXCEPTION x_call.
          CATCH cx_root.
            " no links at all is reported as an exception
            RETURN.
        ENDTRY.

        CREATE DATA lr_docdata TYPE (`SOFOLENTI1`).
        ASSIGN lr_docdata->* TO <docdata>.
        CREATE DATA lr_header TYPE STANDARD TABLE OF (`SOLISTI1`).
        ASSIGN lr_header->* TO <header>.

        LOOP AT <links> ASSIGNING <link>.
          DATA(ls_result) = VALUE ty_s_gos( ).
          ASSIGN COMPONENT `INSTID_B` OF STRUCTURE <link> TO <field>.
          ls_result-doc_id = c_trim( CONV string( <field> ) ).

          CLEAR <docdata>.
          CLEAR <header>.
          DATA(lv_fm) = `SO_DOCUMENT_READ_API1`.
          lv_doc_id = ls_result-doc_id.
          CALL FUNCTION lv_fm
            EXPORTING
              document_id   = lv_doc_id
            IMPORTING
              document_data = <docdata>
            TABLES
              object_header = <header>
            EXCEPTIONS
              error_message = 1
              OTHERS        = 1.
          IF sy-subrc = 0.
            ASSIGN COMPONENT `OBJ_DESCR` OF STRUCTURE <docdata> TO <field>.
            IF sy-subrc = 0.
              ls_result-description = c_trim( CONV string( <field> ) ).
            ENDIF.
            ASSIGN COMPONENT `DOC_SIZE` OF STRUCTURE <docdata> TO <field>.
            IF sy-subrc = 0.
              ls_result-size = <field>.
            ENDIF.
            ASSIGN COMPONENT `CREAT_NAME` OF STRUCTURE <docdata> TO <field>.
            IF sy-subrc = 0.
              ls_result-created_by = c_trim( CONV string( <field> ) ).
            ENDIF.
            ASSIGN COMPONENT `CREAT_DATE` OF STRUCTURE <docdata> TO <field>.
            IF sy-subrc = 0.
              ls_result-created_on = <field>.
            ENDIF.
            LOOP AT <header> ASSIGNING <line>.
              ASSIGN COMPONENT 1 OF STRUCTURE <line> TO <field>.
              DATA(lv_header) = c_trim( CONV string( <field> ) ).
              IF c_starts_with( val    = lv_header
                                prefix = `&SO_FILENAME=` ).
                ls_result-file_name = substring( val = lv_header
                                                 off = 13 ).
              ENDIF.
            ENDLOOP.
          ENDIF.

          DATA(lv_dot) = find( val = ls_result-file_name
                               sub = `.`
                               occ = -1 ).
          IF lv_dot >= 0.
            ls_result-file_ext = to_upper( substring( val = ls_result-file_name
                                                      off = lv_dot + 1 ) ).
          ENDIF.
          INSERT ls_result INTO TABLE result.
        ENDLOOP.

      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD gos_read.

    DATA lr_docdata TYPE REF TO data.
    DATA lr_hex     TYPE REF TO data.
    DATA lr_content TYPE REF TO data.
    DATA lv_size    TYPE i.
    DATA lv_text    TYPE string.
    DATA lv_doc_id  TYPE c LENGTH 46.
    FIELD-SYMBOLS <docdata> TYPE any.
    FIELD-SYMBOLS <hex>     TYPE STANDARD TABLE.
    FIELD-SYMBOLS <content> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>    TYPE any.
    FIELD-SYMBOLS <field>   TYPE any.

    x_raise_on_cloud( `gos_read` ).

    TRY.
        CREATE DATA lr_docdata TYPE (`SOFOLENTI1`).
        ASSIGN lr_docdata->* TO <docdata>.
        CREATE DATA lr_hex TYPE STANDARD TABLE OF (`SOLIX`).
        ASSIGN lr_hex->* TO <hex>.
        CREATE DATA lr_content TYPE STANDARD TABLE OF (`SOLISTI1`).
        ASSIGN lr_content->* TO <content>.

        DATA(lv_fm) = `SO_DOCUMENT_READ_API1`.
        lv_doc_id = doc_id.
        CALL FUNCTION lv_fm
          EXPORTING
            document_id    = lv_doc_id
          IMPORTING
            document_data  = <docdata>
          TABLES
            object_content = <content>
            contents_hex   = <hex>
          EXCEPTIONS
            error_message  = 1
            OTHERS         = 1.
        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |gos_read: document { doc_id } not found|.
        ENDIF.

        ASSIGN COMPONENT `DOC_SIZE` OF STRUCTURE <docdata> TO <field>.
        IF sy-subrc = 0.
          lv_size = <field>.
        ENDIF.

        IF <hex> IS NOT INITIAL.
          result = conv_get_xstring_by_bintab( val    = <hex>
                                               length = lv_size ).
          RETURN.
        ENDIF.

        " a text document (notes): the content comes as text lines
        LOOP AT <content> ASSIGNING <line>.
          ASSIGN COMPONENT 1 OF STRUCTURE <line> TO <field>.
          lv_text = COND #( WHEN sy-tabix = 1 THEN <field>
                            ELSE lv_text && cv_char_util_newline && <field> ).
        ENDLOOP.
        result = conv_get_xstring_by_string( lv_text ).

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
        RAISE EXCEPTION lx.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD gos_delete.

    DATA lr_object_a TYPE REF TO data.
    DATA lr_object_b TYPE REF TO data.
    DATA lv_doc_id   TYPE c LENGTH 46.
    DATA lv_reltype  TYPE c LENGTH 4 VALUE `ATTA`.
    FIELD-SYMBOLS <object_a> TYPE any.
    FIELD-SYMBOLS <object_b> TYPE any.
    FIELD-SYMBOLS <field>    TYPE any.

    x_raise_on_cloud( `gos_delete` ).

    TRY.
        " only what is attached to this object - doc_id may come from a user
        DATA(lv_id) = c_trim( CONV string( doc_id ) ).
        DATA(lt_attached) = gos_list( object_type = object_type
                                      object_key  = object_key ).
        IF lv_id IS INITIAL OR NOT line_exists( lt_attached[ doc_id = lv_id ] ).
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |gos_delete: document { lv_id } is not attached to { object_type } { object_key }|.
        ENDIF.

        " the document first, without a commit: the user may not be allowed
        " to delete a document of somebody else's folder - the attachment
        " is removed all the same, as GOS does it
        DATA(lv_fm) = `SO_DOCUMENT_DELETE_API1`.
        lv_doc_id = lv_id.
        CALL FUNCTION lv_fm
          EXPORTING
            document_id   = lv_doc_id
            unread_delete = abap_true
          EXCEPTIONS
            error_message = 1
            OTHERS        = 1.
        IF sy-subrc <> 0.
          CLEAR sy-subrc.
        ENDIF.

        CREATE DATA lr_object_a TYPE (`BORIDENT`).
        ASSIGN lr_object_a->* TO <object_a>.
        ASSIGN COMPONENT `OBJKEY` OF STRUCTURE <object_a> TO <field>.
        <field> = object_key.
        ASSIGN COMPONENT `OBJTYPE` OF STRUCTURE <object_a> TO <field>.
        <field> = object_type.
        CREATE DATA lr_object_b TYPE (`BORIDENT`).
        ASSIGN lr_object_b->* TO <object_b>.
        ASSIGN COMPONENT `OBJKEY` OF STRUCTURE <object_b> TO <field>.
        <field> = lv_id.
        ASSIGN COMPONENT `OBJTYPE` OF STRUCTURE <object_b> TO <field>.
        <field> = `MESSAGE`.

        lv_fm = `BINARY_RELATION_DELETE_COMMIT`.
        CALL FUNCTION lv_fm
          EXPORTING
            obj_rolea     = <object_a>
            obj_roleb     = <object_b>
            relationtype  = lv_reltype
          EXCEPTIONS
            error_message = 1
            OTHERS        = 1.
        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |gos_delete: document { lv_id } could not be removed from { object_type } { object_key }|.
        ENDIF.

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
        RAISE EXCEPTION lx.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD bds_list.

    DATA lr_signature  TYPE REF TO data.
    DATA lr_components TYPE REF TO data.
    FIELD-SYMBOLS <signature>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <components> TYPE STANDARD TABLE.

    x_raise_on_cloud( `bds_list` ).

    TRY.
        bds_info( EXPORTING classname  = classname
                            classtype  = classtype
                            object_key = object_key
                            caller     = `bds_list`
                  IMPORTING signature  = lr_signature
                            components = lr_components ).
        ASSIGN lr_signature->* TO <signature>.
        ASSIGN lr_components->* TO <components>.
        result = bds_docs( signature  = <signature>
                           components = <components> ).

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
        RAISE EXCEPTION lx.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD bds_read.

    DATA lr_signature  TYPE REF TO data.
    DATA lr_components TYPE REF TO data.
    DATA lr_content    TYPE REF TO data.
    DATA lv_found      TYPE abap_bool.
    DATA lv_size       TYPE i.
    FIELD-SYMBOLS <signature>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <components> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <content>    TYPE STANDARD TABLE.

    x_raise_on_cloud( `bds_read` ).

    TRY.
        " only a document of this object - doc_id may come from a user
        bds_info( EXPORTING classname  = classname
                            classtype  = classtype
                            object_key = object_key
                            caller     = `bds_read`
                  IMPORTING signature  = lr_signature
                            components = lr_components ).
        ASSIGN lr_signature->* TO <signature>.
        ASSIGN lr_components->* TO <components>.
        bds_doc_rows( EXPORTING doc_id     = doc_id
                      IMPORTING found      = lv_found
                      CHANGING  signature  = <signature>
                                components = <components> ).
        IF lv_found = abap_false.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |bds_read: document { doc_id } not found in { classname } { object_key }|.
        ENDIF.
        DATA(lt_doc) = bds_docs( signature  = <signature>
                                 components = <components> ).
        lv_size = VALUE #( lt_doc[ 1 ]-size OPTIONAL ).

        DATA(lr_sign_get) = bds_param( method = `GET_WITH_TABLE`
                                       name   = `SIGNATURE`
                                       val    = <signature> ).
        lr_content = bds_param( method = `GET_WITH_TABLE`
                                name   = `CONTENT` ).
        DATA(lv_subrc) = bds_call( method     = `GET_WITH_TABLE`
                                   classname  = classname
                                   classtype  = classtype
                                   object_key = object_key
                                   t_param    = VALUE #( ( name = `SIGNATURE` value = lr_sign_get )
                                                         ( name = `CONTENT`   value = lr_content ) ) ).
        IF lv_subrc = 3.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |bds_read: no authorization for document { doc_id } of { classname } { object_key }|.
        ELSEIF lv_subrc <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |bds_read: document { doc_id } of { classname } { object_key } could not be read|.
        ENDIF.

        ASSIGN lr_content->* TO <content>.
        IF lv_size > 0.
          result = conv_get_xstring_by_bintab( val    = <content>
                                               length = lv_size ).
        ELSE.
          result = conv_get_xstring_by_bintab( <content> ).
        ENDIF.

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
        RAISE EXCEPTION lx.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD bds_save.

    DATA lr_signature  TYPE REF TO data.
    DATA lr_components TYPE REF TO data.
    DATA lr_content    TYPE REF TO data.
    DATA lt_old        TYPE ty_t_bds.
    FIELD-SYMBOLS <signature>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <components> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <content>    TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>       TYPE any.
    FIELD-SYMBOLS <field>      TYPE any.

    x_raise_on_cloud( `bds_save` ).

    DATA(lv_file) = c_trim( file_name ).
    IF lv_file IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `bds_save: no file name`.
    ENDIF.
    DATA(lv_ext) = ``.
    DATA(lv_dot) = find( val = lv_file
                         sub = `.`
                         occ = -1 ).
    IF lv_dot >= 0.
      lv_ext = to_upper( substring( val = lv_file
                                    off = lv_dot + 1 ) ).
    ENDIF.
    DATA(lv_mime) = COND string( WHEN mime_type IS NOT INITIAL THEN c_trim( mime_type )
                                 ELSE file_get_mimetype( lv_file ) ).
    DATA(lv_doc_type) = COND string( WHEN doc_type IS NOT INITIAL THEN c_trim_upper( doc_type )
                                     WHEN c_starts_with( val    = lv_mime
                                                         prefix = `image/` ) THEN `BDS_IMAGE`
                                     ELSE `BDS_ATTACH` ).
    DATA(lv_descr) = COND string( WHEN description IS NOT INITIAL THEN description
                                  WHEN lv_dot > 0 THEN substring( val = lv_file
                                                                  len = lv_dot )
                                  ELSE lv_file ).
    DATA(lv_pattern) = c_trim( replace_pattern ).

    TRY.
        IF register = abap_true.
          bds_register( classname = classname
                        classtype = classtype
                        template  = register_template ).
        ENDIF.

        " what is there before - the documents to replace, and what the new
        " one is told apart from if CREATE_WITH_TABLE does not hand its id back
        DATA(lt_before) = bds_list( classname  = classname
                                    classtype  = classtype
                                    object_key = object_key ).
        IF lv_pattern IS NOT INITIAL.
          LOOP AT lt_before INTO DATA(ls_before).
            IF ls_before-file_name CP lv_pattern.
              INSERT ls_before INTO TABLE lt_old.
            ENDIF.
          ENDLOOP.
        ENDIF.

        " one document with one component: the file
        lr_components = bds_param( method = `CREATE_WITH_TABLE`
                                   name   = `COMPONENTS` ).
        ASSIGN lr_components->* TO <components>.
        INSERT INITIAL LINE INTO TABLE <components> ASSIGNING <line>.
        ASSIGN COMPONENT `DOC_COUNT` OF STRUCTURE <line> TO <field>.
        <field> = 1.
        ASSIGN COMPONENT `COMP_COUNT` OF STRUCTURE <line> TO <field>.
        <field> = 1.
        ASSIGN COMPONENT `COMP_ID` OF STRUCTURE <line> TO <field>.
        <field> = lv_file.
        ASSIGN COMPONENT `MIMETYPE` OF STRUCTURE <line> TO <field>.
        <field> = lv_mime.
        ASSIGN COMPONENT `COMP_SIZE` OF STRUCTURE <line> TO <field>.
        <field> = xstrlen( content ).

        " its properties
        lr_signature = bds_param( method = `CREATE_WITH_TABLE`
                                  name   = `SIGNATURE` ).
        ASSIGN lr_signature->* TO <signature>.
        DATA(lt_prop) = VALUE ty_t_name_value( ( n = `BDS_DOCUMENTCLASS` v = COND #( WHEN lv_ext IS INITIAL THEN `BIN` ELSE lv_ext ) )
                                               ( n = `BDS_DOCUMENTTYPE`  v = lv_doc_type )
                                               ( n = `DESCRIPTION`       v = lv_descr )
                                               ( n = `LANGUAGE`          v = sy-langu ) ).
        LOOP AT lt_prop INTO DATA(ls_prop).
          INSERT INITIAL LINE INTO TABLE <signature> ASSIGNING <line>.
          ASSIGN COMPONENT `DOC_COUNT` OF STRUCTURE <line> TO <field>.
          <field> = 1.
          ASSIGN COMPONENT `COMP_COUNT` OF STRUCTURE <line> TO <field>.
          <field> = 1.
          ASSIGN COMPONENT `PROP_NAME` OF STRUCTURE <line> TO <field>.
          <field> = ls_prop-n.
          ASSIGN COMPONENT `PROP_VALUE` OF STRUCTURE <line> TO <field>.
          <field> = ls_prop-v.
        ENDLOOP.

        lr_content = bds_param( method = `CREATE_WITH_TABLE`
                                name   = `CONTENT` ).
        ASSIGN lr_content->* TO <content>.
        conv_get_bintab_by_xstring( EXPORTING val    = content
                                    IMPORTING result = <content> ).

        DATA(lv_subrc) = bds_call( method     = `CREATE_WITH_TABLE`
                                   classname  = classname
                                   classtype  = classtype
                                   object_key = object_key
                                   t_param    = VALUE #( ( name = `COMPONENTS` value = lr_components )
                                                         ( name = `SIGNATURE`  value = lr_signature )
                                                         ( name = `CONTENT`    value = lr_content ) ) ).
        IF lv_subrc = 3.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |bds_save: no authorization to store { lv_file } in { classname } { object_key }|.
        ELSEIF lv_subrc <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |bds_save: { lv_file } could not be stored in { classname } { object_key }|.
        ENDIF.

        " the id of the new document: from the signature handed back, else
        " the document of this name that was not there before
        LOOP AT <signature> ASSIGNING <line>.
          result = bds_comp( line = <line>
                             name = `DOC_ID` ).
          IF result IS NOT INITIAL.
            EXIT.
          ENDIF.
        ENDLOOP.
        IF result IS INITIAL.
          DATA(lt_after) = bds_list( classname  = classname
                                     classtype  = classtype
                                     object_key = object_key ).
          LOOP AT lt_after INTO DATA(ls_after) WHERE file_name = lv_file.
            IF NOT line_exists( lt_before[ doc_id = ls_after-doc_id ] ).
              result = ls_after-doc_id.
            ENDIF.
          ENDLOOP.
        ENDIF.

        " then the ones it replaces - never the new one
        LOOP AT lt_old INTO DATA(ls_old) WHERE doc_id <> result.
          bds_delete( classname   = classname
                      classtype   = classtype
                      object_key  = object_key
                      doc_id      = ls_old-doc_id
                      with_commit = abap_false ).
        ENDLOOP.

        IF with_commit = abap_true.
          COMMIT WORK.
        ENDIF.

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
        RAISE EXCEPTION lx.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD bds_delete.

    DATA lr_signature  TYPE REF TO data.
    DATA lr_components TYPE REF TO data.
    DATA lv_found      TYPE abap_bool.
    FIELD-SYMBOLS <signature>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <components> TYPE STANDARD TABLE.

    x_raise_on_cloud( `bds_delete` ).

    TRY.
        " only a document of this object - doc_id may come from a user
        bds_info( EXPORTING classname  = classname
                            classtype  = classtype
                            object_key = object_key
                            caller     = `bds_delete`
                  IMPORTING signature  = lr_signature
                            components = lr_components ).
        ASSIGN lr_signature->* TO <signature>.
        ASSIGN lr_components->* TO <components>.
        bds_doc_rows( EXPORTING doc_id     = doc_id
                      IMPORTING found      = lv_found
                      CHANGING  signature  = <signature>
                                components = <components> ).
        IF lv_found = abap_false.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |bds_delete: document { doc_id } is not a document of { classname } { object_key }|.
        ENDIF.

        DATA(lr_sign_del) = bds_param( method = `DELETE`
                                       name   = `SIGNATURE`
                                       val    = <signature> ).
        DATA(lv_subrc) = bds_call( method     = `DELETE`
                                   classname  = classname
                                   classtype  = classtype
                                   object_key = object_key
                                   t_param    = VALUE #( ( name = `SIGNATURE` value = lr_sign_del ) ) ).
        IF lv_subrc = 3.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |bds_delete: no authorization to delete document { doc_id } of { classname } { object_key }|.
        ELSEIF lv_subrc <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |bds_delete: document { doc_id } of { classname } { object_key } could not be deleted|.
        ENDIF.

        IF with_commit = abap_true.
          COMMIT WORK.
        ENDIF.

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
        RAISE EXCEPTION lx.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD bds_list_classes.

    FIELD-SYMBOLS <tab>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line> TYPE any.

    x_raise_on_cloud( `bds_list_classes` ).

    DATA(lv_pattern) = c_trim_upper( classname ).
    DATA(lr_tab) = db_select_by_name( `BDS_LOCL` ).
    ASSIGN lr_tab->* TO <tab>.

    LOOP AT <tab> ASSIGNING <line>.
      DATA(ls_class) = VALUE ty_s_bds_class( classname = bds_comp( line = <line>
                                                                   name = `CLASSNAME` )
                                             classtype = bds_comp( line = <line>
                                                                   name = `CLASSTYPE` ) ).
      IF lv_pattern IS NOT INITIAL AND ls_class-classname NP lv_pattern.
        CONTINUE.
      ENDIF.
      " the link table: BDS_CONN00 unless the class has one of its own
      ls_class-link_table = to_upper( bds_comp( line = <line>
                                                name = `TAB_NAME` ) ).
      IF ls_class-link_table IS INITIAL.
        ls_class-link_table = to_upper( bds_comp( line = <line>
                                                  name = `TABNAME` ) ).
      ENDIF.
      IF ls_class-link_table IS INITIAL.
        ls_class-link_table = `BDS_CONN00`.
      ENDIF.
      INSERT ls_class INTO TABLE result.
    ENDLOOP.

    SORT result BY classname
                   classtype.
    DELETE ADJACENT DUPLICATES FROM result COMPARING classname classtype.

  ENDMETHOD.

  METHOD bds_list_keys.

    TYPES ty_key TYPE c LENGTH 70.
    DATA lt_key TYPE STANDARD TABLE OF ty_key WITH EMPTY KEY.

    x_raise_on_cloud( `bds_list_keys` ).

    DATA(lv_class) = c_trim_upper( classname ).
    DATA(lv_type) = c_trim_upper( classtype ).

    DATA(lt_class) = bds_list_classes( ).
    DATA(lv_tab) = VALUE string( lt_class[ classname = lv_class
                                           classtype = lv_type ]-link_table OPTIONAL ).
    IF lv_tab IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |bds_list_keys: { lv_class } { lv_type } is not registered for BDS (BDS_LOCL)|.
    ENDIF.

    TRY.
        DATA(lv_where) = |CLASSNAME = { filter_sql_quote( lv_class ) } AND CLASSTYPE = { filter_sql_quote( lv_type ) }|.
        IF max_rows > 0.
          SELECT DISTINCT object_key FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY object_key
            INTO TABLE @lt_key
            UP TO @max_rows ROWS.
        ELSE.
          SELECT DISTINCT object_key FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY object_key
            INTO TABLE @lt_key.
        ENDIF.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

    LOOP AT lt_key INTO DATA(lv_key).
      INSERT c_trim( lv_key ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD bds_param.

    DATA lo_type TYPE REF TO cl_abap_datadescr.

    DATA(lo_class) = CAST cl_abap_classdescr( rtti_describe_by_name( `CL_BDS_DOCUMENT_SET` ) ).
    lo_class->get_method_parameter_type( EXPORTING  p_method_name       = to_upper( method )
                                                    p_parameter_name    = to_upper( name )
                                         RECEIVING  p_descr_ref         = lo_type
                                         EXCEPTIONS parameter_not_found = 1
                                                    method_not_found    = 2
                                                    OTHERS              = 3 ).
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |CL_BDS_DOCUMENT_SET=>{ method } has no parameter { name }|.
    ENDIF.

    IF val IS SUPPLIED.
      result = dyn_value( type = lo_type
                          val  = val ).
    ELSE.
      CREATE DATA result TYPE HANDLE lo_type.
    ENDIF.

  ENDMETHOD.

  METHOD bds_call.

    DATA lt_exception TYPE abap_excpbind_tab.
    FIELD-SYMBOLS <value> TYPE any.

    DATA(lv_class) = `CL_BDS_DOCUMENT_SET`.
    DATA(lv_method) = to_upper( method ).
    IF c_trim( classname ) IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ lv_class }=>{ lv_method }: no class name|.
    ENDIF.

    DATA(lo_class) = CAST cl_abap_classdescr( rtti_describe_by_name( lv_class ) ).
    ASSIGN lo_class->methods[ name = lv_method ] TO FIELD-SYMBOL(<method>).
    IF <method> IS NOT ASSIGNED.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ lv_class } has no method { lv_method }|.
    ENDIF.

    " the object: class name and type as BDS keeps them, in upper case
    DATA(lt_param) = t_param.
    DATA(lr_value) = bds_param( method = lv_method
                                name   = `CLASSNAME` ).
    ASSIGN lr_value->* TO <value>.
    <value> = c_trim_upper( classname ).
    INSERT VALUE #( name = `CLASSNAME` value = lr_value ) INTO TABLE lt_param.
    lr_value = bds_param( method = lv_method
                          name   = `CLASSTYPE` ).
    ASSIGN lr_value->* TO <value>.
    <value> = c_trim_upper( classtype ).
    INSERT VALUE #( name = `CLASSTYPE` value = lr_value ) INTO TABLE lt_param.
    lr_value = bds_param( method = lv_method
                          name   = `OBJECT_KEY` ).
    ASSIGN lr_value->* TO <value>.
    <value> = c_trim( object_key ).
    INSERT VALUE #( name = `OBJECT_KEY` value = lr_value ) INTO TABLE lt_param.

    " the kind of every parameter as the method declares it - OBJECT_KEY is
    " importing for most methods and changing for CREATE_WITH_TABLE
    FIELD-SYMBOLS <formal> TYPE abap_parmdescr.
    LOOP AT lt_param ASSIGNING FIELD-SYMBOL(<param>).
      UNASSIGN <formal>.
      ASSIGN <method>-parameters[ name = <param>-name ] TO <formal>.
      IF <formal> IS NOT ASSIGNED.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |{ lv_class }=>{ lv_method } has no parameter { <param>-name }|.
      ENDIF.
      CASE <formal>-parm_kind.
        WHEN cl_abap_objectdescr=>importing.
          <param>-kind = cl_abap_objectdescr=>exporting.
        WHEN cl_abap_objectdescr=>exporting.
          <param>-kind = cl_abap_objectdescr=>importing.
        WHEN OTHERS.
          <param>-kind = <formal>-parm_kind.
      ENDCASE.
    ENDLOOP.

    " the classic exceptions the method has: no document, no authorization
    IF line_exists( <method>-exceptions[ name = `NOTHING_FOUND` ] ).
      INSERT VALUE #( name = `NOTHING_FOUND` value = 2 ) INTO TABLE lt_exception.
    ENDIF.
    IF line_exists( <method>-exceptions[ name = `NOT_AUTHORIZED` ] ).
      INSERT VALUE #( name = `NOT_AUTHORIZED` value = 3 ) INTO TABLE lt_exception.
    ENDIF.
    INSERT VALUE #( name = `OTHERS` value = 1 ) INTO TABLE lt_exception.

    CALL METHOD (lv_class)=>(lv_method)
      PARAMETER-TABLE lt_param
      EXCEPTION-TABLE lt_exception.
    result = sy-subrc.

  ENDMETHOD.

  METHOD bds_info.

    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.

    signature = bds_param( method = `GET_INFO`
                           name   = `SIGNATURE` ).
    components = bds_param( method = `GET_INFO`
                            name   = `COMPONENTS` ).
    DATA(lv_subrc) = bds_call( method     = `GET_INFO`
                               classname  = classname
                               classtype  = classtype
                               object_key = object_key
                               t_param    = VALUE #( ( name = `SIGNATURE`  value = signature )
                                                     ( name = `COMPONENTS` value = components ) ) ).
    CASE lv_subrc.
      WHEN 0.
      WHEN 2.
        " the object has no document
        ASSIGN signature->* TO <tab>.
        CLEAR <tab>.
        ASSIGN components->* TO <tab>.
        CLEAR <tab>.
      WHEN 3.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |{ caller }: no authorization for the documents of { classname } { classtype } { object_key }|.
      WHEN OTHERS.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |{ caller }: the documents of { classname } { classtype } { object_key } could not be read|.
    ENDCASE.

  ENDMETHOD.

  METHOD bds_docs.

    TYPES:
      BEGIN OF ty_s_doc,
        count TYPE i,
        doc   TYPE ty_s_bds,
      END OF ty_s_doc.
    DATA lt_doc TYPE SORTED TABLE OF ty_s_doc WITH UNIQUE KEY count.
    DATA lv_count TYPE i.
    FIELD-SYMBOLS <doc>  TYPE ty_s_doc.
    FIELD-SYMBOLS <line> TYPE any.

    " the signature: one row per property, DOC_COUNT says whose
    LOOP AT signature ASSIGNING <line>.
      lv_count = bds_comp( line = <line>
                           name = `DOC_COUNT` ).
      UNASSIGN <doc>.
      ASSIGN lt_doc[ count = lv_count ] TO <doc>.
      IF <doc> IS NOT ASSIGNED.
        INSERT VALUE #( count = lv_count ) INTO TABLE lt_doc ASSIGNING <doc>.
      ENDIF.
      IF <doc>-doc-doc_id IS INITIAL.
        <doc>-doc-doc_id = bds_comp( line = <line>
                                     name = `DOC_ID` ).
      ENDIF.
      DATA(lv_value) = bds_comp( line = <line>
                                 name = `PROP_VALUE` ).
      DATA(lv_name) = to_upper( bds_comp( line = <line>
                                          name = `PROP_NAME` ) ).
      CASE lv_name.
        WHEN `DESCRIPTION`.
          <doc>-doc-description = lv_value.
        WHEN `BDS_DOCUMENTCLASS`.
          <doc>-doc-doc_class = lv_value.
        WHEN `BDS_DOCUMENTTYPE`.
          <doc>-doc-doc_type = lv_value.
        WHEN `CREATED_BY`.
          <doc>-doc-created_by = lv_value.
        WHEN `CREATED_AT`.
          <doc>-doc-created_at = lv_value.
        WHEN `LAST_CHANGED_BY`.
          <doc>-doc-changed_by = lv_value.
        WHEN `LAST_CHANGED_AT`.
          <doc>-doc-changed_at = lv_value.
      ENDCASE.
    ENDLOOP.

    " the components: the files - the first one names the document
    LOOP AT components ASSIGNING <line>.
      lv_count = bds_comp( line = <line>
                           name = `DOC_COUNT` ).
      UNASSIGN <doc>.
      ASSIGN lt_doc[ count = lv_count ] TO <doc>.
      IF <doc> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      IF <doc>-doc-file_name IS INITIAL.
        <doc>-doc-file_name = bds_comp( line = <line>
                                        name = `COMP_ID` ).
        <doc>-doc-mime_type = bds_comp( line = <line>
                                        name = `MIMETYPE` ).
      ENDIF.
      DATA(lv_size) = bds_comp( line = <line>
                                name = `COMP_SIZE` ).
      IF lv_size CO `0123456789` AND lv_size IS NOT INITIAL.
        <doc>-doc-size = <doc>-doc-size + CONV i( lv_size ).
      ENDIF.
    ENDLOOP.

    LOOP AT lt_doc ASSIGNING <doc>.
      DATA(lv_dot) = find( val = <doc>-doc-file_name
                           sub = `.`
                           occ = -1 ).
      IF lv_dot >= 0.
        <doc>-doc-file_ext = to_upper( substring( val = <doc>-doc-file_name
                                                  off = lv_dot + 1 ) ).
      ENDIF.
      IF <doc>-doc-mime_type IS INITIAL AND <doc>-doc-file_name IS NOT INITIAL.
        <doc>-doc-mime_type = file_get_mimetype( <doc>-doc-file_name ).
      ENDIF.
      INSERT <doc>-doc INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD bds_doc_rows.

    DATA lr_keep  TYPE REF TO data.
    DATA lv_count TYPE string.
    FIELD-SYMBOLS <keep>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>  TYPE any.
    FIELD-SYMBOLS <kept>  TYPE any.
    FIELD-SYMBOLS <field> TYPE any.

    found = abap_false.
    DATA(lv_id) = c_trim( doc_id ).
    IF lv_id IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT signature ASSIGNING <line>.
      IF bds_comp( line = <line>
                   name = `DOC_ID` ) = lv_id.
        lv_count = bds_comp( line = <line>
                             name = `DOC_COUNT` ).
        found = abap_true.
        EXIT.
      ENDIF.
    ENDLOOP.
    IF found = abap_false.
      RETURN.
    ENDIF.

    CREATE DATA lr_keep LIKE signature.
    ASSIGN lr_keep->* TO <keep>.
    LOOP AT signature ASSIGNING <line>.
      IF bds_comp( line = <line>
                   name = `DOC_COUNT` ) = lv_count.
        " the copy gets a field symbol of its own: the one of the LOOP
        " must not be assigned again inside it (ITAB_ILLEGAL_REG)
        INSERT <line> INTO TABLE <keep> ASSIGNING <kept>.
        ASSIGN COMPONENT `DOC_COUNT` OF STRUCTURE <kept> TO <field>.
        <field> = 1.
      ENDIF.
    ENDLOOP.
    signature = <keep>.

    CREATE DATA lr_keep LIKE components.
    ASSIGN lr_keep->* TO <keep>.
    LOOP AT components ASSIGNING <line>.
      IF bds_comp( line = <line>
                   name = `DOC_COUNT` ) = lv_count.
        INSERT <line> INTO TABLE <keep> ASSIGNING <kept>.
        ASSIGN COMPONENT `DOC_COUNT` OF STRUCTURE <kept> TO <field>.
        <field> = 1.
      ENDIF.
    ENDLOOP.
    components = <keep>.

  ENDMETHOD.

  METHOD bds_comp.

    FIELD-SYMBOLS <field> TYPE any.

    ASSIGN COMPONENT name OF STRUCTURE line TO <field>.
    IF sy-subrc = 0.
      result = c_trim( <field> ).
    ENDIF.

  ENDMETHOD.

  METHOD bds_register.

    DATA lr_row TYPE REF TO data.
    FIELD-SYMBOLS <row>   TYPE any.
    FIELD-SYMBOLS <field> TYPE any.

    DATA(lv_tab) = `BDS_LOCL`.
    DATA(lv_class) = c_trim_upper( classname ).
    DATA(lv_type) = c_trim_upper( classtype ).
    DATA(lv_template) = c_trim_upper( template ).
    DATA(lv_where) = |CLASSNAME = { filter_sql_quote( lv_class ) } AND CLASSTYPE = { filter_sql_quote( lv_type ) }|.
    IF db_count_by_name( tabname = lv_tab
                         where   = lv_where ) > 0.
      RETURN.
    ENDIF.

    " the entry of the template: content repository, document classes and
    " link table come from there
    CREATE DATA lr_row TYPE (lv_tab).
    ASSIGN lr_row->* TO <row>.
    lv_where = |CLASSNAME = { filter_sql_quote( lv_template ) }|.
    SELECT SINGLE * FROM (lv_tab) WHERE (lv_where) INTO @<row>.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |bds_save: { lv_class } is not registered for BDS and template { lv_template } is not there|.
    ENDIF.
    ASSIGN COMPONENT `CLASSNAME` OF STRUCTURE <row> TO <field>.
    <field> = lv_class.
    ASSIGN COMPONENT `CLASSTYPE` OF STRUCTURE <row> TO <field>.
    <field> = lv_type.

    INSERT (lv_tab) FROM @<row>.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |bds_save: { lv_class } { lv_type } could not be registered for BDS|.
    ENDIF.

  ENDMETHOD.

  METHOD sys_method_param.

    DATA lo_type TYPE REF TO cl_abap_datadescr.

    DATA(lo_descr) = CAST cl_abap_objectdescr( rtti_describe_by_name( type_name ) ).
    " METHOD_NOT_FOUND and PARAMETER_NOT_FOUND are classic exceptions:
    " called functionally, a method or a parameter this release does not
    " have ended the program - no CATCH of a caller saw it
    lo_descr->get_method_parameter_type( EXPORTING  p_method_name       = to_upper( method )
                                                    p_parameter_name    = to_upper( parameter )
                                         RECEIVING  p_descr_ref         = lo_type
                                         EXCEPTIONS parameter_not_found = 1
                                                    method_not_found    = 2
                                                    OTHERS              = 3 ).
    IF sy-subrc <> 0 OR lo_type IS NOT BOUND.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ to_upper( type_name ) }=>{ to_upper( method ) } has no parameter { to_upper( parameter ) }|.
    ENDIF.
    CREATE DATA result TYPE HANDLE lo_type.
    IF value IS SUPPLIED.
      ASSIGN result->* TO FIELD-SYMBOL(<value>).
      <value> = value.
    ENDIF.

  ENDMETHOD.

  METHOD csv_get_cells.

    result = csv_split_rows( val       = csv_strip_bom( val )
                             separator = separator ).

  ENDMETHOD.

  METHOD csv_escape_cell.

    result = val.
    " no separator, none to look for: find( ) raises CX_SY_STRG_PAR_VAL for
    " an empty sub. Quotes and line breaks still need the quotes
    IF result NA |"\n\r|.
      IF separator IS INITIAL.
        RETURN.
      ENDIF.
      IF find( val = result
               sub = separator ) < 0.
        RETURN.
      ENDIF.
    ENDIF.
    result = replace( val  = result
                      sub  = `"`
                      with = `""`
                      occ  = 0 ).
    result = |"{ result }"|.

  ENDMETHOD.

  METHOD csv_split_rows.
    DATA lt_cells TYPE string_table.
    DATA lv_cell  TYPE string.
    " the cell was opened with a quote - an empty quoted cell is content
    DATA lv_was_quoted TYPE abap_bool.
    DATA lv_pos   TYPE i.
    DATA lv_next  TYPE string.
    " the next separator, CR and LF at or behind lv_pos, lv_len for none:
    " the text between two of them goes into the cell in one piece - one
    " concatenation per character made a long cell cost its length squared.
    " Each is searched again only when lv_pos has passed it
    DATA lv_next_sep TYPE i VALUE -1.
    DATA lv_next_cr  TYPE i VALUE -1.
    DATA lv_next_lf  TYPE i VALUE -1.

    DATA(lv_len) = strlen( val ).
    DATA(lv_sep_len) = strlen( separator ).
    IF lv_sep_len = 0.
      RETURN.
    ENDIF.

    WHILE lv_pos < lv_len.

      DATA(lv_char) = substring( val = val
                                 off = lv_pos
                                 len = 1 ).

      IF lv_char = `"` AND lv_cell IS INITIAL AND lv_was_quoted = abap_false.
        csv_read_quoted( EXPORTING val  = val
                         CHANGING  pos  = lv_pos
                                   cell = lv_cell ).
        lv_was_quoted = abap_true.
        CONTINUE.
      ENDIF.

      IF lv_next_sep < lv_pos.
        lv_next_sep = find( val = val
                            sub = separator
                            off = lv_pos ).
        IF lv_next_sep < 0.
          lv_next_sep = lv_len.
        ENDIF.
      ENDIF.
      IF lv_next_cr < lv_pos.
        lv_next_cr = find( val = val
                           sub = |\r|
                           off = lv_pos ).
        IF lv_next_cr < 0.
          lv_next_cr = lv_len.
        ENDIF.
      ENDIF.
      IF lv_next_lf < lv_pos.
        lv_next_lf = find( val = val
                           sub = |\n|
                           off = lv_pos ).
        IF lv_next_lf < 0.
          lv_next_lf = lv_len.
        ENDIF.
      ENDIF.

      IF lv_next_sep = lv_pos.
        INSERT lv_cell INTO TABLE lt_cells.
        CLEAR lv_cell.
        lv_was_quoted = abap_false.
        lv_pos = lv_pos + lv_sep_len.
        CONTINUE.
      ENDIF.

      IF lv_char <> |\n| AND lv_char <> |\r|.
        DATA(lv_end) = nmin( val1 = lv_next_sep
                             val2 = nmin( val1 = lv_next_cr
                                          val2 = lv_next_lf ) ).
        lv_cell = lv_cell && substring( val = val
                                        off = lv_pos
                                        len = lv_end - lv_pos ).
        lv_pos = lv_end.
        CONTINUE.
      ENDIF.

      " the end of a row - CRLF is one line end. An empty row is left out
      lv_next = substring( val = val
                           off = lv_pos + 1
                           len = nmin( val1 = 1
                                       val2 = lv_len - lv_pos - 1 ) ).
      IF lv_char = |\r| AND lv_next = |\n|.
        lv_pos = lv_pos + 1.
      ENDIF.
      lv_pos = lv_pos + 1.
      IF lt_cells IS NOT INITIAL OR lv_cell IS NOT INITIAL OR lv_was_quoted = abap_true.
        INSERT lv_cell INTO TABLE lt_cells.
        INSERT lt_cells INTO TABLE result.
      ENDIF.
      CLEAR lt_cells.
      CLEAR lv_cell.
      lv_was_quoted = abap_false.

    ENDWHILE.

    IF lt_cells IS NOT INITIAL OR lv_cell IS NOT INITIAL OR lv_was_quoted = abap_true.
      INSERT lv_cell INTO TABLE lt_cells.
      INSERT lt_cells INTO TABLE result.
    ENDIF.
  ENDMETHOD.

  METHOD filter_option_negate.

    result = val.
    CASE result.
      WHEN `EQ`. result = `NE`.
      WHEN `NE`. result = `EQ`.
      WHEN `LT`. result = `GE`.
      WHEN `LE`. result = `GT`.
      WHEN `GT`. result = `LE`.
      WHEN `GE`. result = `LT`.
      WHEN `CP`. result = `NP`.
      WHEN `NP`. result = `CP`.
      WHEN `BT`. result = `NB`.
      WHEN `NB`. result = `BT`.
    ENDCASE.

  ENDMETHOD.

  METHOD filter_sql_quote.

    result = |'{ replace( val  = CONV string( val )
                          sub  = `'`
                          with = `''`
                          occ  = 0 ) }'|.

  ENDMETHOD.

  METHOD csv_read_quoted.

    " the text up to the next quote in one piece, not one concatenation
    " per character
    DATA(lv_len) = strlen( val ).
    pos = pos + 1.

    WHILE pos < lv_len.
      DATA(lv_quote) = find( val = val
                             sub = `"`
                             off = pos ).
      " a quote that is never closed: the cell runs to the end of the text
      IF lv_quote < 0.
        cell = cell && substring( val = val
                                  off = pos ).
        pos = lv_len.
        RETURN.
      ENDIF.
      cell = cell && substring( val = val
                                off = pos
                                len = lv_quote - pos ).
      pos = lv_quote + 1.
      " a quote: doubled it is one quote of the text, alone it closes the cell
      IF pos >= lv_len OR substring( val = val
                                     off = pos
                                     len = 1 ) <> `"`.
        RETURN.
      ENDIF.
      cell = cell && `"`.
      pos = pos + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD csv_strip_bom.

    " the UTF-8 decoding keeps the mark EF BB BF as the character U+FEFF in
    " front of the first column name. Built at run time from its bytes - a
    " literal U+FEFF in the source breaks the 7-bit rule and the downport.
    " Where the decoding drops it, it is empty
    result = val.
    TRY.
        DATA(lv_bom) = conv_get_string_by_xstring( CONV xstring( `EFBBBF` ) ).
        IF lv_bom IS NOT INITIAL AND find( val = result
                                           sub = lv_bom ) = 0.
          result = substring( val = result
                              off = strlen( lv_bom ) ).
        ENDIF.
      CATCH z2ui5_cx_utk_util_error ##NO_HANDLER.
        " no codepage API: the text cannot have come through one either
    ENDTRY.

  ENDMETHOD.

  METHOD csv_get_column_name.

    DATA lv_pos TYPE i.

    DATA(lv_name) = c_trim_upper( val ).
    DATA(lv_len) = strlen( lv_name ).

    WHILE lv_pos < lv_len.
      DATA(lv_char) = substring( val = lv_name
                                 off = lv_pos
                                 len = 1 ).
      IF lv_char CA `ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_`.
        result = result && lv_char.
      ELSE.
        result = result && `_`.
      ENDIF.
      lv_pos = lv_pos + 1.
    ENDWHILE.

    IF result IS INITIAL.
      result = |COL{ index }|.
    ELSEIF result(1) CA `0123456789`.
      result = `C_` && result.
    ENDIF.
    IF strlen( result ) > 30.
      result = result(30).
    ENDIF.

  ENDMETHOD.

  METHOD msg_get_rap_cause_value.

    " the name of an IF_ABAP_BEHV=>T_FAIL_CAUSE value to its base value;
    " -1 for a name this release does not know, which the text keeps
    " the name in a variable: a SWITCH on to_upper( ) becomes a CASE on it
    " in the 7.02 downport, which 7.02 does not take
    DATA(lv_cause) = to_upper( name ).
    result = SWITCH i( lv_cause
      WHEN `UNSPECIFIC`      THEN 0
      WHEN `UNAUTHORIZED`    THEN 401
      WHEN `NOT_FOUND`       THEN 404
      WHEN `CONFLICT`        THEN 409
      WHEN `LOCKED`          THEN 423
      WHEN `DEPENDENCY`      THEN 424
      WHEN `NOT_IMPLEMENTED` THEN 501
      WHEN `DISABLED`        THEN 4221
      WHEN `READONLY`        THEN 4222
      ELSE -1 ).

  ENDMETHOD.

  METHOD conv_get_string_by_xstring_cp.

    DATA conv          TYPE REF TO object.
    DATA conv_codepage TYPE c LENGTH 21.
    DATA conv_in_class TYPE c LENGTH 18.
    DATA lv_encoding   TYPE c LENGTH 20.
    DATA lx_first      TYPE REF TO cx_root.

    CLEAR result.
    invalid = abap_false.

    TRY.

        conv_codepage = `CL_ABAP_CONV_CODEPAGE`.
        CALL METHOD (conv_codepage)=>create_in
          EXPORTING
            codepage = codepage
          RECEIVING
            instance = conv.

        CALL METHOD conv->(`IF_ABAP_CONV_IN~CONVERT`)
          EXPORTING
            source = val
          RECEIVING
            result = result.
        RETURN.

      CATCH cx_sy_conversion_codepage.
        " the API is there and the bytes are not valid in this code page -
        " the classic API would reject them too
        CLEAR result.
        invalid = abap_true.
        RETURN.

      CATCH cx_root INTO lx_first ##NO_HANDLER.
        " deliberate: capturing the cause IS the handling - it is chained into
        " UNSUPPORTED_CODEPAGE_API below if the classic API fails too. Falling
        " through is the point; the modern class is absent on older releases,
        " which is the whole reason both paths exist. A code page the modern
        " class does not know (CX_PARAMETER_INVALID_RANGE) falls through too
    ENDTRY.

    " The classic API. Guarded by its own TRY since 2026-09: it used to be the
    " BODY of the CATCH above, so when it failed too the dynamic-call
    " exception left this method raw. On a release that has neither class -
    " and in any runtime that is not an SAP system, where a dynamic
    " CALL METHOD resolves nothing - that reached the caller as
    " CX_SY_DYN_CALL_ILLEGAL_CLASS, which nothing here catches by name.
    " The view builder is one of those callers and builds its
    " control-character set through this method, so a missing codepage class
    " took down every view render with an exception that named a kernel
    " class rather than the framework.
    TRY.

        conv_in_class = `CL_ABAP_CONV_IN_CE`.
        lv_encoding = encoding.
        CALL METHOD (conv_in_class)=>create
          EXPORTING
            encoding = lv_encoding
          RECEIVING
            conv     = conv.

        CALL METHOD conv->(`CONVERT`)
          EXPORTING
            input = val
          IMPORTING
            data  = result.

      CATCH cx_sy_conversion_codepage.
        CLEAR result.
        invalid = abap_true.

      CATCH cx_root.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |UNSUPPORTED_CODEPAGE_API - neither CL_ABAP_CONV_CODEPAGE | &&
                       |nor CL_ABAP_CONV_IN_CE could convert here|
            previous = lx_first.
    ENDTRY.

  ENDMETHOD.

  METHOD tr_get_target_systems.

    TYPES:
      BEGIN OF ty_s_target,
        tarsystem TYPE c LENGTH 10,
        tarclient TYPE c LENGTH 3,
        version   TYPE n LENGTH 10,
      END OF ty_s_target.
    DATA lt_target TYPE STANDARD TABLE OF ty_s_target WITH EMPTY KEY.
    DATA lv_group  TYPE c LENGTH 10.

    DATA(lv_target) = c_trim_upper( target ).
    IF lv_target IS INITIAL.
      RETURN.
    ENDIF.
    IF lv_target(1) <> `/`.
      INSERT lv_target INTO TABLE result.
      RETURN.
    ENDIF.

    x_raise_on_cloud( `tr_get_target_systems` ).

    lv_group = lv_target.
    TRY.
        DATA(lv_tab) = `TCETARG`.
        SELECT tarsystem, tarclient, version
          FROM (lv_tab)
          WHERE targ_group = @lv_group
          ORDER BY tarsystem, tarclient
          INTO CORRESPONDING FIELDS OF TABLE @lt_target.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

    " the group in its newest version - the older ones are its history
    SORT lt_target BY version DESCENDING.
    DATA lv_version TYPE n LENGTH 10.
    ASSIGN lt_target[ 1 ] TO FIELD-SYMBOL(<newest>).
    IF <newest> IS ASSIGNED.
      lv_version = <newest>-version.
    ENDIF.
    LOOP AT lt_target INTO DATA(ls_target) WHERE version = lv_version.
      DATA(lv_system) = c_trim( CONV string( ls_target-tarsystem ) ).
      IF ls_target-tarclient IS NOT INITIAL.
        lv_system = |{ lv_system }.{ ls_target-tarclient }|.
      ENDIF.
      INSERT lv_system INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD tr_get_requests.

    TYPES:
      BEGIN OF ty_s_e070,
        trkorr     TYPE c LENGTH 20,
        trfunction TYPE c LENGTH 1,
        trstatus   TYPE c LENGTH 1,
        tarsystem  TYPE c LENGTH 10,
        as4user    TYPE c LENGTH 12,
        as4date    TYPE d,
        as4time    TYPE t,
        strkorr    TYPE c LENGTH 20,
      END OF ty_s_e070.
    TYPES:
      BEGIN OF ty_s_e07t,
        trkorr  TYPE c LENGTH 20,
        langu   TYPE c LENGTH 1,
        as4text TYPE c LENGTH 60,
      END OF ty_s_e07t.
    DATA lt_e070   TYPE STANDARD TABLE OF ty_s_e070 WITH EMPTY KEY.
    DATA lt_e07t   TYPE STANDARD TABLE OF ty_s_e07t WITH EMPTY KEY.
    DATA lt_part   TYPE STANDARD TABLE OF ty_s_e07t WITH EMPTY KEY.
    DATA lt_filter TYPE ty_t_filter_multi.

    x_raise_on_cloud( `tr_get_requests` ).

    " number and owner go into the WHERE clause as select-options do; the
    " text is filtered below - it is in E07T, not in E070
    INSERT VALUE #( name    = `TRKORR`
                    t_range = t_trkorr ) INTO TABLE lt_filter.
    INSERT VALUE #( name    = `AS4USER`
                    t_range = t_owner ) INTO TABLE lt_filter.
    DATA(lv_where) = filter_get_sql_where( lt_filter ).
    DATA(lv_more) = ``.
    IF with_released = abap_false.
      lv_more = `TRSTATUS IN ('D','L')`.
    ENDIF.
    IF with_tasks = abap_false.
      lv_more = COND #( WHEN lv_more IS INITIAL THEN `STRKORR = ' '`
                        ELSE |{ lv_more } AND STRKORR = ' '| ).
    ENDIF.
    IF with_copies = abap_false.
      lv_more = COND #( WHEN lv_more IS INITIAL THEN `TRFUNCTION <> 'T'`
                        ELSE |{ lv_more } AND TRFUNCTION <> 'T'| ).
    ENDIF.
    IF lv_more IS NOT INITIAL.
      lv_where = COND #( WHEN lv_where IS INITIAL THEN lv_more
                         ELSE |( { lv_where } ) AND { lv_more }| ).
    ENDIF.

    TRY.
        DATA(lv_tab) = `E070`.
        IF max_rows > 0.
          SELECT trkorr, trfunction, trstatus, tarsystem, as4user, as4date, as4time, strkorr
            FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY as4date DESCENDING, as4time DESCENDING, trkorr DESCENDING
            INTO CORRESPONDING FIELDS OF TABLE @lt_e070
            UP TO @max_rows ROWS.
        ELSE.
          SELECT trkorr, trfunction, trstatus, tarsystem, as4user, as4date, as4time, strkorr
            FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY as4date DESCENDING, as4time DESCENDING, trkorr DESCENDING
            INTO CORRESPONDING FIELDS OF TABLE @lt_e070.
        ENDIF.

        " the texts in one SELECT per 50 requests
        DATA(lv_tab_text) = `E07T`.
        DATA(lv_in) = ``.
        DATA(lv_count) = 0.
        LOOP AT lt_e070 INTO DATA(ls_e070).
          lv_in = COND #( WHEN lv_in IS INITIAL THEN filter_sql_quote( ls_e070-trkorr )
                          ELSE |{ lv_in },{ filter_sql_quote( ls_e070-trkorr ) }| ).
          lv_count = lv_count + 1.
          IF lv_count = 50 OR sy-tabix = lines( lt_e070 ).
            DATA(lv_where_text) = |TRKORR IN ({ lv_in })|.
            CLEAR lt_part.
            SELECT trkorr, langu, as4text
              FROM (lv_tab_text)
              WHERE (lv_where_text)
              ORDER BY trkorr, langu
              INTO CORRESPONDING FIELDS OF TABLE @lt_part.
            INSERT LINES OF lt_part INTO TABLE lt_e07t.
            CLEAR lv_in.
            lv_count = 0.
          ENDIF.
        ENDLOOP.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

    LOOP AT lt_e070 INTO ls_e070.
      DATA(ls_result) = VALUE ty_s_tr_header( trkorr = c_trim( CONV string( ls_e070-trkorr ) )
                                              owner  = c_trim( CONV string( ls_e070-as4user ) )
                                              status = ls_e070-trstatus
                                              type   = ls_e070-trfunction
                                              target = c_trim( CONV string( ls_e070-tarsystem ) )
                                              parent = c_trim( CONV string( ls_e070-strkorr ) )
                                              date   = ls_e070-as4date
                                              time   = ls_e070-as4time ).
      " the logon language wins, another one only fills a text still empty
      LOOP AT lt_e07t INTO DATA(ls_e07t) WHERE trkorr = ls_e070-trkorr.
        IF ls_result-description IS INITIAL OR ls_e07t-langu = sy-langu.
          ls_result-description = c_trim( CONV string( ls_e07t-as4text ) ).
        ENDIF.
      ENDLOOP.
      INSERT ls_result INTO TABLE result.
    ENDLOOP.

    IF t_text IS NOT INITIAL.
      CLEAR lt_filter.
      INSERT VALUE #( name    = `DESCRIPTION`
                      t_range = t_text ) INTO TABLE lt_filter.
      filter_itab( EXPORTING filter = lt_filter
                   CHANGING  val    = result ).
    ENDIF.

  ENDMETHOD.

  METHOD tr_import_call.

    DATA lv_system      TYPE c LENGTH 10.
    DATA lv_client      TYPE c LENGTH 3.
    DATA lv_trkorr      TYPE c LENGTH 20.
    DATA lv_ignore      TYPE c LENGTH 1.
    DATA lv_retcode     TYPE c LENGTH 4.
    DATA lv_destination TYPE c LENGTH 32.
    DATA lv_message     TYPE c LENGTH 200.
    DATA lr_exc         TYPE REF TO data.
    DATA lv_fm          TYPE string.
    FIELD-SYMBOLS <exc> TYPE any.

    lv_system      = system.
    lv_client      = client.
    lv_trkorr      = trkorr.
    lv_ignore      = ignore_version.
    lv_destination = destination.

    CREATE DATA lr_exc TYPE (`STMSCALERT`).
    ASSIGN lr_exc->* TO <exc>.

    lv_fm = `TMS_MGR_REFRESH_IMPORT_QUEUES`.
    IF lv_destination IS INITIAL.
      CALL FUNCTION lv_fm
        EXPORTING
          iv_system     = lv_system
          iv_monitor    = abap_true
          iv_verbose    = abap_true
        IMPORTING
          es_exception  = <exc>
        EXCEPTIONS
          error_message = 99
          OTHERS        = 99.
    ELSE.
      CALL FUNCTION lv_fm
        DESTINATION lv_destination
        EXPORTING
          iv_system             = lv_system
          iv_monitor            = abap_true
          iv_verbose            = abap_true
        IMPORTING
          es_exception          = <exc>
        EXCEPTIONS
          system_failure        = 98 MESSAGE lv_message
          communication_failure = 98 MESSAGE lv_message
          OTHERS                = 99.
    ENDIF.
    IF sy-subrc = 98.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ lv_fm } through { lv_destination }: { lv_message }|.
    ELSEIF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ lv_fm } failed|.
    ENDIF.

    lv_fm = `TMS_MGR_IMPORT_TR_REQUEST`.
    IF lv_destination IS INITIAL.
      CALL FUNCTION lv_fm
        EXPORTING
          iv_system                  = lv_system
          iv_request                 = lv_trkorr
          iv_client                  = lv_client
          iv_ignore_cvers            = lv_ignore
        IMPORTING
          ev_tp_ret_code             = lv_retcode
        EXCEPTIONS
          read_config_failed         = 1
          table_of_requests_is_empty = 2
          error_message              = 3
          OTHERS                     = 3.
    ELSE.
      CALL FUNCTION lv_fm
        DESTINATION lv_destination
        EXPORTING
          iv_system                  = lv_system
          iv_request                 = lv_trkorr
          iv_client                  = lv_client
          iv_ignore_cvers            = lv_ignore
        IMPORTING
          ev_tp_ret_code             = lv_retcode
        EXCEPTIONS
          read_config_failed         = 1
          table_of_requests_is_empty = 2
          system_failure             = 98 MESSAGE lv_message
          communication_failure      = 98 MESSAGE lv_message
          OTHERS                     = 3.
    ENDIF.
    IF sy-subrc = 98.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ lv_fm } through { lv_destination }: { lv_message }|.
    ELSEIF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ lv_fm } failed|.
    ENDIF.

    result = lv_retcode.

  ENDMETHOD.

  METHOD lock_check_function.

    DATA lv_view TYPE c LENGTH 16.
    DATA lv_rest TYPE string.

    DATA(lv_function) = c_trim_upper( val ).
    DATA(lv_namespace) = ``.

    " a namespace in front: /ABC/ENQUEUE_EZOBJ - the lock object is /ABC/EZOBJ
    IF strlen( lv_function ) > 1 AND lv_function(1) = `/`.
      DATA(lv_end) = find( val = lv_function
                           sub = `/`
                           off = 1 ).
      IF lv_end <= 1.
        RETURN.
      ENDIF.
      lv_namespace = substring( val = lv_function
                                len = lv_end + 1 ).
      lv_rest = substring( val = lv_function
                           off = lv_end + 1 ).
    ELSE.
      lv_rest = lv_function.
    ENDIF.

    IF c_starts_with( val    = lv_rest
                      prefix = `ENQUEUE_` ) = abap_true
        OR c_starts_with( val    = lv_rest
                          prefix = `DEQUEUE_` ) = abap_true.
      lv_rest = substring( val = lv_rest
                           off = 8 ).
    ELSE.
      RETURN.
    ENDIF.

    " a character set instead of a regex: PCRE is not on 7.02, POSIX not
    " on ABAP Cloud
    DATA(lv_name) = |{ lv_namespace }{ lv_rest }|.
    IF lv_rest IS INITIAL
        OR lv_name CN `ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_/`
        OR strlen( lv_name ) > 16.
      RETURN.
    ENDIF.

    IF check_abap_cloud( ) = abap_true.
      TRY.
          dyn_call_obj( class_name = `CL_ABAP_LOCK_OBJECT_FACTORY`
                        name       = `GET_INSTANCE`
                        arg        = lv_name ).
          result = abap_true.
        CATCH cx_root.
          result = abap_false.
      ENDTRY.
      RETURN.
    ENDIF.

    lv_view = lv_name.
    TRY.
        DATA(lv_tab) = `DD25L`.
        SELECT SINGLE viewname
          FROM (lv_tab)
          WHERE viewname = @lv_view
            AND aggtype  = 'E'
            AND as4local = 'A'
          INTO @lv_view.
        result = xsdbool( sy-subrc = 0 ).
      CATCH cx_root.
        result = abap_false.
    ENDTRY.

  ENDMETHOD.

  METHOD lock_get_objects.

    TYPES:
      BEGIN OF ty_s_dd25l,
        viewname TYPE c LENGTH 16,
      END OF ty_s_dd25l.
    TYPES:
      BEGIN OF ty_s_dd26s,
        viewname TYPE c LENGTH 16,
        tabname  TYPE c LENGTH 30,
        tabpos   TYPE n LENGTH 4,
      END OF ty_s_dd26s.
    DATA lt_view   TYPE STANDARD TABLE OF ty_s_dd25l WITH EMPTY KEY.
    DATA lt_table  TYPE STANDARD TABLE OF ty_s_dd26s WITH EMPTY KEY.
    DATA lt_part   TYPE STANDARD TABLE OF ty_s_dd26s WITH EMPTY KEY.
    DATA lt_filter TYPE ty_t_filter_multi.

    x_raise_on_cloud( `lock_get_objects` ).

    INSERT VALUE #( name    = `VIEWNAME`
                    t_range = t_name ) INTO TABLE lt_filter.
    DATA(lv_where) = filter_get_sql_where( lt_filter ).
    lv_where = COND #( WHEN lv_where IS INITIAL THEN `AGGTYPE = 'E' AND AS4LOCAL = 'A'`
                       ELSE |( { lv_where } ) AND AGGTYPE = 'E' AND AS4LOCAL = 'A'| ).

    TRY.
        DATA(lv_tab) = `DD25L`.
        IF max_rows > 0.
          SELECT viewname
            FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY viewname
            INTO CORRESPONDING FIELDS OF TABLE @lt_view
            UP TO @max_rows ROWS.
        ELSE.
          SELECT viewname
            FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY viewname
            INTO CORRESPONDING FIELDS OF TABLE @lt_view.
        ENDIF.

        " the tables of the lock objects in one SELECT per 50 objects
        DATA(lv_tab_table) = `DD26S`.
        DATA(lv_in) = ``.
        DATA(lv_count) = 0.
        LOOP AT lt_view INTO DATA(ls_view).
          lv_in = COND #( WHEN lv_in IS INITIAL THEN filter_sql_quote( ls_view-viewname )
                          ELSE |{ lv_in },{ filter_sql_quote( ls_view-viewname ) }| ).
          lv_count = lv_count + 1.
          IF lv_count = 50 OR sy-tabix = lines( lt_view ).
            DATA(lv_where_table) = |VIEWNAME IN ({ lv_in }) AND AS4LOCAL = 'A'|.
            CLEAR lt_part.
            SELECT viewname, tabname, tabpos
              FROM (lv_tab_table)
              WHERE (lv_where_table)
              ORDER BY viewname, tabpos
              INTO CORRESPONDING FIELDS OF TABLE @lt_part.
            INSERT LINES OF lt_part INTO TABLE lt_table.
            CLEAR lv_in.
            lv_count = 0.
          ENDIF.
        ENDLOOP.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

    SORT lt_table BY viewname tabpos.
    LOOP AT lt_view INTO ls_view.
      DATA(lv_found) = abap_false.
      LOOP AT lt_table INTO DATA(ls_table) WHERE viewname = ls_view-viewname.
        INSERT VALUE #( name    = c_trim( CONV string( ls_view-viewname ) )
                        tabname = c_trim( CONV string( ls_table-tabname ) ) ) INTO TABLE result.
        lv_found = abap_true.
      ENDLOOP.
      IF lv_found = abap_false.
        INSERT VALUE #( name = c_trim( CONV string( ls_view-viewname ) ) ) INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD sys_get_clients.

    TYPES:
      BEGIN OF ty_s_t000,
        mandt TYPE c LENGTH 3,
        mtext TYPE c LENGTH 25,
      END OF ty_s_t000.
    DATA lt_t000 TYPE STANDARD TABLE OF ty_s_t000 WITH EMPTY KEY.

    " one client to a tenant, and T000 is not released
    IF check_abap_cloud( ) = abap_true.
      INSERT VALUE #( client = sy-mandt ) INTO TABLE result.
      RETURN.
    ENDIF.

    TRY.
        DATA(lv_tab) = `T000`.
        SELECT mandt, mtext
          FROM (lv_tab)
          ORDER BY mandt
          INTO CORRESPONDING FIELDS OF TABLE @lt_t000.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

    LOOP AT lt_t000 INTO DATA(ls_t000).
      INSERT VALUE #( client = ls_t000-mandt
                      text   = c_trim( CONV string( ls_t000-mtext ) ) ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD user_get_list.

    TYPES:
      BEGIN OF ty_s_usr02,
        bname TYPE c LENGTH 12,
        gltgv TYPE d,
        gltgb TYPE d,
        uflag TYPE i,
      END OF ty_s_usr02.
    TYPES:
      BEGIN OF ty_s_addr,
        bname      TYPE c LENGTH 12,
        name_textc TYPE c LENGTH 80,
      END OF ty_s_addr.
    DATA lt_usr02  TYPE STANDARD TABLE OF ty_s_usr02 WITH EMPTY KEY.
    DATA lt_addr   TYPE STANDARD TABLE OF ty_s_addr WITH EMPTY KEY.
    DATA lt_part   TYPE STANDARD TABLE OF ty_s_addr WITH EMPTY KEY.
    DATA lt_filter TYPE ty_t_filter_multi.

    x_raise_on_cloud( `user_get_list` ).

    INSERT VALUE #( name    = `BNAME`
                    t_range = t_name ) INTO TABLE lt_filter.
    DATA(lv_where) = filter_get_sql_where( lt_filter ).
    IF only_valid = abap_true.
      " not locked (UFLAG 0) - the validity is checked below, an empty
      " date there means no limit
      lv_where = COND #( WHEN lv_where IS INITIAL THEN `UFLAG = 0`
                         ELSE |( { lv_where } ) AND UFLAG = 0| ).
    ENDIF.

    TRY.
        DATA(lv_tab) = `USR02`.
        " the validity filters after the SELECT: read a few more rows so the
        " list still has max_rows where some are out of their validity
        DATA(lv_rows) = COND i( WHEN max_rows > 0 AND only_valid = abap_true THEN max_rows * 2
                                ELSE max_rows ).
        IF lv_rows > 0.
          SELECT bname, gltgv, gltgb, uflag
            FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY bname
            INTO CORRESPONDING FIELDS OF TABLE @lt_usr02
            UP TO @lv_rows ROWS.
        ELSE.
          SELECT bname, gltgv, gltgb, uflag
            FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY bname
            INTO CORRESPONDING FIELDS OF TABLE @lt_usr02.
        ENDIF.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

    IF only_valid = abap_true.
      DELETE lt_usr02 WHERE ( gltgv IS NOT INITIAL AND gltgv > sy-datum )
                         OR ( gltgb IS NOT INITIAL AND gltgb < sy-datum ).
    ENDIF.
    IF max_rows > 0 AND lines( lt_usr02 ) > max_rows.
      DATA(lv_first_out) = max_rows + 1.
      DELETE lt_usr02 FROM lv_first_out.
    ENDIF.

    " the full names in one SELECT per 50 users - a user without an address
    " keeps an empty name
    TRY.
        DATA(lv_tab_addr) = `USER_ADDR`.
        DATA(lv_in) = ``.
        DATA(lv_count) = 0.
        LOOP AT lt_usr02 INTO DATA(ls_usr02).
          lv_in = COND #( WHEN lv_in IS INITIAL THEN filter_sql_quote( ls_usr02-bname )
                          ELSE |{ lv_in },{ filter_sql_quote( ls_usr02-bname ) }| ).
          lv_count = lv_count + 1.
          IF lv_count = 50 OR sy-tabix = lines( lt_usr02 ).
            DATA(lv_where_addr) = |BNAME IN ({ lv_in })|.
            CLEAR lt_part.
            SELECT bname, name_textc
              FROM (lv_tab_addr)
              WHERE (lv_where_addr)
              ORDER BY bname
              INTO CORRESPONDING FIELDS OF TABLE @lt_part.
            INSERT LINES OF lt_part INTO TABLE lt_addr.
            CLEAR lv_in.
            lv_count = 0.
          ENDIF.
        ENDLOOP.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    FIELD-SYMBOLS <addr> LIKE LINE OF lt_addr.
    LOOP AT lt_usr02 INTO ls_usr02.
      DATA(ls_user) = VALUE ty_s_user( name = c_trim( CONV string( ls_usr02-bname ) ) ).
      UNASSIGN <addr>.
      ASSIGN lt_addr[ bname = ls_usr02-bname ] TO <addr>.
      IF <addr> IS ASSIGNED.
        ls_user-full_name = c_trim( CONV string( <addr>-name_textc ) ).
      ENDIF.
      INSERT ls_user INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD job_event_raise.

    DATA lv_eventid   TYPE c LENGTH 32.
    DATA lv_eventparm TYPE c LENGTH 64.
    DATA lv_fm        TYPE string.

    x_raise_on_cloud( `job_event_raise` ).

    lv_eventid   = c_trim_upper( eventid ).
    lv_eventparm = param.
    IF lv_eventid IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `job_event_raise: no event`.
    ENDIF.

    TRY.
        lv_fm = `BP_EVENT_RAISE`.
        CALL FUNCTION lv_fm
          EXPORTING
            eventid                = lv_eventid
            eventparm              = lv_eventparm
          EXCEPTIONS
            bad_eventid            = 1
            eventid_does_not_exist = 2
            eventid_missing        = 3
            raise_failed           = 4
            error_message          = 5
            OTHERS                 = 6.
        DATA(lv_subrc) = sy-subrc.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.
    IF lv_subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |job_event_raise: { lv_eventid } could not be raised (sy-subrc { lv_subrc })|.
    ENDIF.

  ENDMETHOD.

  METHOD job_steps.

    TYPES:
      BEGIN OF ty_s_job_key,
        jobname  TYPE c LENGTH 32,
        jobcount TYPE c LENGTH 8,
      END OF ty_s_job_key.
    DATA lt_keys TYPE SORTED TABLE OF ty_s_job_key WITH UNIQUE KEY jobname jobcount.

    LOOP AT jobs INTO DATA(ls_job).
      IF ls_job-jobname IS NOT INITIAL AND ls_job-jobcount IS NOT INITIAL
        AND strlen( ls_job-jobname ) <= 32 AND strlen( ls_job-jobcount ) <= 8.
        INSERT VALUE #( jobname = ls_job-jobname jobcount = ls_job-jobcount ) INTO TABLE lt_keys.
      ENDIF.
    ENDLOOP.
    IF lt_keys IS INITIAL.
      RETURN.
    ENDIF.

    x_raise_on_cloud( `job_steps` ).
    TRY.
        DATA(lv_tab) = `TBTCP`.
        SELECT jobname, jobcount, stepcount, progname, variant
          FROM (lv_tab)
          FOR ALL ENTRIES IN @lt_keys
          WHERE jobname = @lt_keys-jobname AND jobcount = @lt_keys-jobcount
          INTO CORRESPONDING FIELDS OF TABLE @result.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD variant_read.

    DATA lv_report  TYPE c LENGTH 40.
    DATA lv_variant TYPE c LENGTH 14.
    DATA lr_values  TYPE REF TO data.
    FIELD-SYMBOLS <values> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <value>  TYPE any.
    FIELD-SYMBOLS <field>  TYPE any.

    x_raise_on_cloud( `variant_read` ).

    lv_report  = c_trim_upper( report ).
    lv_variant = c_trim_upper( variant ).

    TRY.
        CREATE DATA lr_values TYPE STANDARD TABLE OF (`RSPARAMS`).
        ASSIGN lr_values->* TO <values>.

        DATA(lv_fm) = `RS_VARIANT_CONTENTS`.
        CALL FUNCTION lv_fm
          EXPORTING
            report               = lv_report
            variant              = lv_variant
          TABLES
            valutab              = <values>
          EXCEPTIONS
            variant_non_existent = 1
            variant_obsolete     = 2
            error_message        = 3
            OTHERS               = 3.
        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |variant_read: variant { lv_variant } of { lv_report } { COND string( WHEN sy-subrc = 1 THEN `does not exist`
                                                                                          WHEN sy-subrc = 2 THEN `is obsolete`
                                                                                          ELSE `could not be read` ) }|.
        ENDIF.

        LOOP AT <values> ASSIGNING <value>.
          DATA(ls_result) = VALUE ty_s_variant_value( ).
          ASSIGN COMPONENT `SELNAME` OF STRUCTURE <value> TO <field>.
          ls_result-selname = c_trim( CONV string( <field> ) ).
          ASSIGN COMPONENT `KIND` OF STRUCTURE <value> TO <field>.
          ls_result-kind = <field>.
          ASSIGN COMPONENT `SIGN` OF STRUCTURE <value> TO <field>.
          ls_result-sign = <field>.
          ASSIGN COMPONENT `OPTION` OF STRUCTURE <value> TO <field>.
          ls_result-option = c_trim( CONV string( <field> ) ).
          ASSIGN COMPONENT `LOW` OF STRUCTURE <value> TO <field>.
          ls_result-low = c_trim( CONV string( <field> ) ).
          ASSIGN COMPONENT `HIGH` OF STRUCTURE <value> TO <field>.
          ls_result-high = c_trim( CONV string( <field> ) ).
          INSERT ls_result INTO TABLE result.
        ENDLOOP.

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
        RAISE EXCEPTION lx.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD job_search.

    TYPES:
      BEGIN OF ty_s_tbtco,
        jobname   TYPE c LENGTH 32,
        jobcount  TYPE c LENGTH 8,
        status    TYPE c LENGTH 1,
        sdluname  TYPE c LENGTH 12,
        sdlstrtdt TYPE d,
        sdlstrttm TYPE t,
        strtdate  TYPE d,
        strttime  TYPE t,
        enddate   TYPE d,
        endtime   TYPE t,
      END OF ty_s_tbtco.
    DATA lt_tbtco  TYPE STANDARD TABLE OF ty_s_tbtco WITH EMPTY KEY.
    DATA lt_filter TYPE ty_t_filter_multi.

    x_raise_on_cloud( `job_search` ).

    INSERT VALUE #( name    = `JOBNAME`
                    t_range = t_name ) INTO TABLE lt_filter.
    INSERT VALUE #( name    = `SDLUNAME`
                    t_range = t_user ) INTO TABLE lt_filter.
    INSERT VALUE #( name    = `STATUS`
                    t_range = t_status ) INTO TABLE lt_filter.
    DATA(lv_where) = filter_get_sql_where( lt_filter ).
    " the date a job started, or for one not started the date it is due -
    " compared on the scheduled date, which every job has
    IF date_from IS NOT INITIAL.
      DATA(lv_from) = |SDLSTRTDT >= { filter_sql_quote( CONV string( date_from ) ) }|.
      lv_where = COND #( WHEN lv_where IS INITIAL THEN lv_from ELSE |( { lv_where } ) AND { lv_from }| ).
    ENDIF.
    IF date_to IS NOT INITIAL.
      DATA(lv_to) = |SDLSTRTDT <= { filter_sql_quote( CONV string( date_to ) ) }|.
      lv_where = COND #( WHEN lv_where IS INITIAL THEN lv_to ELSE |( { lv_where } ) AND { lv_to }| ).
    ENDIF.

    TRY.
        DATA(lv_tab) = `TBTCO`.
        IF max_rows > 0.
          SELECT jobname, jobcount, status, sdluname, sdlstrtdt, sdlstrttm, strtdate, strttime, enddate, endtime
            FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY sdlstrtdt DESCENDING, sdlstrttm DESCENDING, jobname, jobcount
            INTO CORRESPONDING FIELDS OF TABLE @lt_tbtco
            UP TO @max_rows ROWS.
        ELSE.
          SELECT jobname, jobcount, status, sdluname, sdlstrtdt, sdlstrttm, strtdate, strttime, enddate, endtime
            FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY sdlstrtdt DESCENDING, sdlstrttm DESCENDING, jobname, jobcount
            INTO CORRESPONDING FIELDS OF TABLE @lt_tbtco.
        ENDIF.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

    LOOP AT lt_tbtco INTO DATA(ls_tbtco).
      " a job that has not started shows the time it is due
      INSERT VALUE #( jobname    = c_trim( CONV string( ls_tbtco-jobname ) )
                      jobcount   = c_trim( CONV string( ls_tbtco-jobcount ) )
                      status     = ls_tbtco-status
                      user       = c_trim( CONV string( ls_tbtco-sdluname ) )
                      start_date = COND #( WHEN ls_tbtco-strtdate IS NOT INITIAL THEN ls_tbtco-strtdate
                                           ELSE ls_tbtco-sdlstrtdt )
                      start_time = COND #( WHEN ls_tbtco-strtdate IS NOT INITIAL THEN ls_tbtco-strttime
                                           ELSE ls_tbtco-sdlstrttm )
                      end_date   = ls_tbtco-enddate
                      end_time   = ls_tbtco-endtime ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD numrange_get_intervals.

    TYPES:
      BEGIN OF ty_s_nriv,
        object     TYPE c LENGTH 10,
        subobject  TYPE c LENGTH 6,
        nrrangenr  TYPE c LENGTH 2,
        toyear     TYPE n LENGTH 4,
        fromnumber TYPE c LENGTH 20,
        tonumber   TYPE c LENGTH 20,
        nrlevel    TYPE c LENGTH 20,
        externind  TYPE c LENGTH 1,
      END OF ty_s_nriv.
    DATA lt_nriv   TYPE STANDARD TABLE OF ty_s_nriv WITH EMPTY KEY.
    DATA lt_filter TYPE ty_t_filter_multi.

    x_raise_on_cloud( `numrange_get_intervals` ).

    INSERT VALUE #( name    = `OBJECT`
                    t_range = t_object ) INTO TABLE lt_filter.
    DATA(lv_where) = filter_get_sql_where( lt_filter ).

    TRY.
        DATA(lv_tab) = `NRIV`.
        IF max_rows > 0.
          SELECT object, subobject, nrrangenr, toyear, fromnumber, tonumber, nrlevel, externind
            FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY object, subobject, nrrangenr, toyear
            INTO CORRESPONDING FIELDS OF TABLE @lt_nriv
            UP TO @max_rows ROWS.
        ELSE.
          SELECT object, subobject, nrrangenr, toyear, fromnumber, tonumber, nrlevel, externind
            FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY object, subobject, nrrangenr, toyear
            INTO CORRESPONDING FIELDS OF TABLE @lt_nriv.
        ENDIF.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

    LOOP AT lt_nriv INTO DATA(ls_nriv).
      INSERT VALUE #( object      = c_trim( CONV string( ls_nriv-object ) )
                      subobject   = c_trim( CONV string( ls_nriv-subobject ) )
                      interval    = c_trim( CONV string( ls_nriv-nrrangenr ) )
                      toyear      = COND #( WHEN ls_nriv-toyear IS NOT INITIAL THEN CONV string( ls_nriv-toyear ) )
                      from_number = c_trim( CONV string( ls_nriv-fromnumber ) )
                      to_number   = c_trim( CONV string( ls_nriv-tonumber ) )
                      current     = c_trim( CONV string( ls_nriv-nrlevel ) )
                      external    = xsdbool( ls_nriv-externind IS NOT INITIAL ) ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD print_get_printers.

    TYPES:
      BEGIN OF ty_s_tsp03d,
        padest     TYPE c LENGTH 4,
        name       TYPE c LENGTH 30,
        patype     TYPE c LENGTH 8,
        pastandort TYPE c LENGTH 60,
        pamsg      TYPE c LENGTH 60,
      END OF ty_s_tsp03d.
    DATA lt_tsp03d TYPE STANDARD TABLE OF ty_s_tsp03d WITH EMPTY KEY.
    DATA lt_filter TYPE ty_t_filter_multi.

    x_raise_on_cloud( `print_get_printers` ).

    INSERT VALUE #( name    = `NAME`
                    t_range = t_name ) INTO TABLE lt_filter.
    DATA(lv_where) = filter_get_sql_where( lt_filter ).
    " locked devices (SPAD, "Lock printer in system") are not offered
    lv_where = COND #( WHEN lv_where IS INITIAL THEN `PADISABLED = ' '`
                       ELSE |( { lv_where } ) AND PADISABLED = ' '| ).

    TRY.
        DATA(lv_tab) = `TSP03D`.
        IF max_rows > 0.
          SELECT padest, name, patype, pastandort, pamsg
            FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY name
            INTO CORRESPONDING FIELDS OF TABLE @lt_tsp03d
            UP TO @max_rows ROWS.
        ELSE.
          SELECT padest, name, patype, pastandort, pamsg
            FROM (lv_tab)
            WHERE (lv_where)
            ORDER BY name
            INTO CORRESPONDING FIELDS OF TABLE @lt_tsp03d.
        ENDIF.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

    LOOP AT lt_tsp03d INTO DATA(ls_tsp03d).
      INSERT VALUE #( short_name  = c_trim( CONV string( ls_tsp03d-padest ) )
                      name        = c_trim( CONV string( ls_tsp03d-name ) )
                      device_type = c_trim( CONV string( ls_tsp03d-patype ) )
                      location    = c_trim( CONV string( ls_tsp03d-pastandort ) )
                      message     = c_trim( CONV string( ls_tsp03d-pamsg ) ) ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD print_get_default_printer.

    DATA lv_spld TYPE c LENGTH 4.
    DATA lv_name TYPE c LENGTH 30.

    x_raise_on_cloud( `print_get_default_printer` ).

    DATA(lv_user) = to_upper( c_trim( user ) ).
    TRY.
        DATA(lv_tab) = `USR01`.
        SELECT SINGLE spld FROM (lv_tab) WHERE bname = @lv_user INTO @lv_spld.
        IF lv_spld IS INITIAL.
          RETURN.
        ENDIF.
        " USR01 keeps the short name, the user knows the long one
        lv_tab = `TSP03D`.
        SELECT SINGLE name FROM (lv_tab) WHERE padest = @lv_spld INTO @lv_name.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

    IF lv_name IS INITIAL.
      result = c_trim( CONV string( lv_spld ) ).
    ELSE.
      result = c_trim( CONV string( lv_name ) ).
    ENDIF.

  ENDMETHOD.

  METHOD db_get_table_name.

    DATA lo_type TYPE REF TO cl_abap_typedescr.

    DATA(lv_name) = to_upper( condense( val ) ).
    " letters, digits, underscore and the namespace slash only - no blank,
    " so nothing after the name reaches the statement
    IF lv_name IS INITIAL OR lv_name CN `ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_/`.
      RETURN.
    ENDIF.

    " type_not_found is a classic exception
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = lv_name
                                         RECEIVING  p_descr_ref    = lo_type
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF lo_type->kind <> cl_abap_typedescr=>kind_struct OR lo_type->is_ddic_type( ) = abap_false.
      RETURN.
    ENDIF.

    result = lv_name.

  ENDMETHOD.

  METHOD xml_srtti_check_classes.

    " asXML names the class of an object by the element that holds it, in an
    " ABAP class namespace (http://www.sap.com/abapxml/classes/global, or
    " .../class-pool/<pool> for a local class). Every such element must name
    " an S-RTTI class. Read in upper case and stricter than XML where unsure
    " - a refused document is a lost entry, an accepted one would create
    " objects of the writer's choice
    CONSTANTS lc_class_ns TYPE string VALUE `HTTP://WWW.SAP.COM/ABAPXML/CLASSES/`.
    DATA lt_prefix TYPE string_table.
    DATA lt_decl   TYPE ty_t_regex_match.
    DATA lo_srtti  TYPE REF TO z2ui5_cl_utk_srt_type.

    DATA(lv_xml) = to_upper( val ).
    DATA(lv_len) = strlen( lv_xml ).

    " a DTD can declare namespaces and entities the scan below does not see
    IF lv_xml CS `<!DOCTYPE` OR lv_xml CS `<!ENTITY`.
      RETURN.
    ENDIF.

    " the class name prefixes S-RTTI writes: the copy in this repository -
    " taken by type, so a rename carries it, and its name without TYPE is
    " the prefix - and the original project (xml_srtti_descr uses it where
    " it is installed)
    DATA(lo_srtti_ref) = CAST cl_abap_refdescr( cl_abap_typedescr=>describe_by_data( lo_srtti ) ).
    DATA(lv_own_class) = lo_srtti_ref->get_referenced_type( )->get_relative_name( ).
    DATA(lt_allowed) = VALUE string_table(
        ( substring( val = lv_own_class len = strlen( lv_own_class ) - strlen( `TYPE` ) ) )
        ( `ZCL_SRTTI_` ) ).

    " every namespace declaration, xmlns="..." or xmlns:p="..."
    TRY.
        lt_decl = regex_get_matches( val   = lv_xml
                                     regex = `XMLNS(:[^\s=/>]*)?\s*=\s*("[^"]*"|'[^']*')` ).
      CATCH z2ui5_cx_utk_util_error.
        RETURN.
    ENDTRY.

    LOOP AT lt_decl INTO DATA(ls_decl).
      " XMLNS[:P] = "value" - the part before the first = holds no =
      DATA(lv_decl) = substring( val = lv_xml off = ls_decl-off len = ls_decl-len ).
      SPLIT lv_decl AT `=` INTO DATA(lv_name) DATA(lv_quoted).
      lv_name = condense( lv_name ).
      lv_quoted = condense( lv_quoted ).
      DATA(lv_value) = condense( substring( val = lv_quoted off = 1 len = strlen( lv_quoted ) - 2 ) ).
      " a character reference could spell a class namespace unseen
      IF lv_value CS `&`.
        RETURN.
      ENDIF.
      IF find( val = lv_value sub = lc_class_ns ) <> 0.
        CONTINUE.
      ENDIF.
      " S-RTTI never makes a class namespace the default one
      IF strlen( lv_name ) <= strlen( `XMLNS:` ).
        RETURN.
      ENDIF.
      INSERT substring( val = lv_name off = strlen( `XMLNS:` ) ) INTO TABLE lt_prefix.
    ENDLOOP.

    " every element in one of those namespaces names an S-RTTI class
    LOOP AT lt_prefix INTO DATA(lv_prefix).
      DATA(lv_tag) = |<{ lv_prefix }:|.
      DATA(lv_at) = find( val = lv_xml sub = lv_tag ).
      WHILE lv_at >= 0.
        DATA(lv_offset) = lv_at + strlen( lv_tag ).
        DATA(lv_ok) = abap_false.
        LOOP AT lt_allowed INTO DATA(lv_allowed).
          IF lv_offset + strlen( lv_allowed ) <= lv_len
              AND substring( val = lv_xml off = lv_offset len = strlen( lv_allowed ) ) = lv_allowed.
            lv_ok = abap_true.
            EXIT.
          ENDIF.
        ENDLOOP.
        IF lv_ok = abap_false.
          RETURN.
        ENDIF.
        lv_at = COND #( WHEN lv_offset < lv_len
                        THEN find( val = lv_xml sub = lv_tag off = lv_offset )
                        ELSE -1 ).
      ENDWHILE.
    ENDLOOP.

    result = abap_true.

  ENDMETHOD.

  METHOD attri_name_by_ref.

    DATA lr_val   TYPE REF TO data.
    DATA lr_attri TYPE REF TO data.
    DATA lo_descr TYPE REF TO cl_abap_typedescr.
    FIELD-SYMBOLS <attri> TYPE any.

    IF app IS NOT BOUND.
      RETURN.
    ENDIF.

    lr_val = REF #( val ).
    " REFERENCE_IS_INITIAL - see rtti_get_t_attri_by_oref
    cl_abap_typedescr=>describe_by_object_ref( EXPORTING  p_object_ref         = app
                                               RECEIVING  p_descr_ref          = lo_descr
                                               EXCEPTIONS reference_is_initial = 1
                                                          OTHERS               = 2 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    DATA(lo_class) = CAST cl_abap_classdescr( lo_descr ).

    LOOP AT lo_class->attributes REFERENCE INTO DATA(lr_attri_descr)
         WHERE visibility = cl_abap_classdescr=>public
           AND is_constant = abap_false.

      UNASSIGN <attri>.
      ASSIGN app->(lr_attri_descr->name) TO <attri>.
      IF <attri> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      lr_attri = REF #( <attri> ).
      IF lr_attri = lr_val.
        result = lr_attri_descr->name.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_get_label.

    result = rtti_get_label_by_descr( cl_abap_typedescr=>describe_by_data( val ) ).

  ENDMETHOD.

  METHOD rtti_check_boolean.

    result = rtti_check_boolean_descr( cl_abap_typedescr=>describe_by_data( val ) ).

  ENDMETHOD.

  METHOD rtti_get_search_help.

    DATA lv_name  TYPE c LENGTH 30.
    DATA lv_shlp  TYPE c LENGTH 30.
    DATA lv_field TYPE c LENGTH 30.

    IF descr IS NOT BOUND OR descr->kind <> cl_abap_typedescr=>kind_elem.
      RETURN.
    ENDIF.

    TRY.
        IF descr->is_ddic_type( ) = abap_false.
          RETURN.
        ENDIF.
        lv_name = descr->get_relative_name( ).
        " DD04L is not released on ABAP Cloud - there the select raises and
        " the field has no search help
        DATA(lv_dd04l) = `DD04L`.
        SELECT SINGLE shlpname, shlpfield FROM (lv_dd04l)
          WHERE rollname = @lv_name AND as4local = 'A'
          INTO (@lv_shlp, @lv_field).
        IF sy-subrc = 0 AND lv_shlp IS NOT INITIAL AND lv_field IS NOT INITIAL.
          result-name  = lv_shlp.
          result-field = lv_field.
        ENDIF.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD search_help_select.

    " F4IF_GET_SHLP_DESCR, F4IF_EXPAND_SEARCHHELP and F4IF_SELECT_VALUES and
    " their types are named as strings: on ABAP Cloud they do not exist,
    " the select ends in the CATCH and the field keeps its other F4. The
    " types by rtti_describe_by_name - the TYPE_NOT_FOUND of a functional
    " describe_by_name is a classic exception, which no CATCH sees
    DATA lv_function TYPE c LENGTH 30.
    DATA lr_shlp   TYPE REF TO data.
    DATA lr_shlps  TYPE REF TO data.
    DATA lr_return TYPE REF TO data.
    DATA lt_comp   TYPE cl_abap_structdescr=>component_table.
    DATA lt_field  TYPE string_table.
    DATA lr_row    TYPE REF TO data.
    DATA lv_pos    TYPE i.
    DATA lv_last   TYPE i.
    DATA lo_type   TYPE REF TO cl_abap_datadescr.
    FIELD-SYMBOLS <shlp>   TYPE any.
    FIELD-SYMBOLS <shlps>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <return> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <props>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <descrs> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <comp>   TYPE any.
    FIELD-SYMBOLS <tab>    TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>    TYPE any.
    FIELD-SYMBOLS <cell>   TYPE any.

    IF help-name IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        DATA(lo_shlp) = CAST cl_abap_datadescr( rtti_describe_by_name( `SHLP_DESCR` ) ).
        CREATE DATA lr_shlp TYPE HANDLE lo_shlp.
        ASSIGN lr_shlp->* TO <shlp>.
        DATA(lo_shlps) = CAST cl_abap_datadescr( rtti_describe_by_name( `SHLP_DESCT` ) ).
        CREATE DATA lr_shlps TYPE HANDLE lo_shlps.
        ASSIGN lr_shlps->* TO <shlps>.
        DATA(lo_return) = cl_abap_tabledescr=>create(
            CAST cl_abap_datadescr( rtti_describe_by_name( `DDSHRETVAL` ) ) ).
        CREATE DATA lr_return TYPE HANDLE lo_return.
        ASSIGN lr_return->* TO <return>.

        DATA(lv_name) = CONV char30( help-name ).
        " ERROR_MESSAGE on each of the three modules: a MESSAGE TYPE E - a
        " search help exit sends one - ends the request where no CATCH
        " reaches it; with it the select ends without a result
        lv_function = `F4IF_GET_SHLP_DESCR`.
        " a MESSAGE of the module or of a search help exit is an error like
        " any other: without error_message it ended the request
        CALL FUNCTION lv_function
          EXPORTING
            shlpname      = lv_name
          IMPORTING
            shlp          = <shlp>
          EXCEPTIONS
            error_message = 1
            OTHERS        = 2.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.

        " a collective search help: its first elementary one
        ASSIGN COMPONENT `SHLPTYPE` OF STRUCTURE <shlp> TO <comp>.
        IF sy-subrc = 0 AND <comp> = 'SC'.
          lv_function = `F4IF_EXPAND_SEARCHHELP`.
          CALL FUNCTION lv_function
            EXPORTING
              shlp_top      = <shlp>
            IMPORTING
              shlp_tab      = <shlps>
            EXCEPTIONS
              error_message = 1
              OTHERS        = 2.
          IF sy-subrc <> 0 OR <shlps> IS INITIAL.
            RETURN.
          ENDIF.
          ASSIGN <shlps>[ 1 ] TO FIELD-SYMBOL(<first>).
          <shlp> = <first>.
        ENDIF.

        " every list field - and the field the value is taken from - is an
        " output field, so that the hit list returns it
        ASSIGN COMPONENT `FIELDPROP` OF STRUCTURE <shlp> TO <props>.
        ASSIGN COMPONENT `FIELDDESCR` OF STRUCTURE <shlp> TO <descrs>.
        LOOP AT <props> ASSIGNING FIELD-SYMBOL(<prop>).
          ASSIGN COMPONENT `FIELDNAME` OF STRUCTURE <prop> TO <comp>.
          DATA(lv_field) = CONV string( <comp> ).
          ASSIGN COMPONENT `SHLPLISPOS` OF STRUCTURE <prop> TO <comp>.
          lv_pos = <comp>.
          IF lv_pos = 0 AND lv_field <> help-field.
            CONTINUE.
          ENDIF.
          ASSIGN COMPONENT `SHLPOUTPUT` OF STRUCTURE <prop> TO <comp>.
          <comp> = abap_true.
          IF lv_field = help-field.
            INSERT lv_field INTO lt_field INDEX 1.
          ELSE.
            INSERT lv_field INTO TABLE lt_field.
          ENDIF.
        ENDLOOP.
        IF lt_field IS INITIAL.
          RETURN.
        ENDIF.

        lv_function = `F4IF_SELECT_VALUES`.
        CALL FUNCTION lv_function
          EXPORTING
            shlp           = <shlp>
            maxrows        = max
            sort           = abap_true
            call_shlp_exit = abap_true
          TABLES
            return_tab     = <return>
          EXCEPTIONS
            error_message  = 1
            OTHERS         = 2.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.

        " the columns typed by the data elements of the search help
        LOOP AT lt_field INTO lv_field.
          CLEAR lo_type.
          LOOP AT <descrs> ASSIGNING FIELD-SYMBOL(<fd>).
            ASSIGN COMPONENT `FIELDNAME` OF STRUCTURE <fd> TO <comp>.
            IF <comp> <> lv_field.
              CONTINUE.
            ENDIF.
            ASSIGN COMPONENT `ROLLNAME` OF STRUCTURE <fd> TO <comp>.
            TRY.
                lo_type ?= rtti_describe_by_name( <comp> ).
                IF lo_type->kind <> cl_abap_typedescr=>kind_elem.
                  CLEAR lo_type.
                ENDIF.
              CATCH cx_root.
                CLEAR lo_type.
            ENDTRY.
            EXIT.
          ENDLOOP.
          IF lo_type IS NOT BOUND.
            lo_type = cl_abap_elemdescr=>get_string( ).
          ENDIF.
          INSERT VALUE #( name = lv_field
                          type = lo_type ) INTO TABLE lt_comp.
        ENDLOOP.

        DATA(lo_tab) = cl_abap_tabledescr=>create( cl_abap_structdescr=>create( lt_comp ) ).
        CREATE DATA result TYPE HANDLE lo_tab.
        ASSIGN result->* TO <tab>.

        " one line of DDSHRETVAL per field and hit, the hit is RECORDPOS
        LOOP AT <return> ASSIGNING FIELD-SYMBOL(<ret>).
          ASSIGN COMPONENT `RECORDPOS` OF STRUCTURE <ret> TO <comp>.
          lv_pos = <comp>.
          IF lv_pos <> lv_last.
            IF <row> IS ASSIGNED.
              INSERT <row> INTO TABLE <tab>.
            ENDIF.
            CREATE DATA lr_row LIKE LINE OF <tab>.
            ASSIGN lr_row->* TO <row>.
            lv_last = lv_pos.
          ENDIF.
          ASSIGN COMPONENT `FIELDNAME` OF STRUCTURE <ret> TO <comp>.
          ASSIGN COMPONENT <comp> OF STRUCTURE <row> TO <cell>.
          IF sy-subrc = 0.
            ASSIGN COMPONENT `FIELDVAL` OF STRUCTURE <ret> TO <comp>.
            TRY.
                <cell> = <comp>.
              CATCH cx_root ##NO_HANDLER.
            ENDTRY.
          ENDIF.
        ENDLOOP.
        IF <row> IS ASSIGNED.
          INSERT <row> INTO TABLE <tab>.
        ENDIF.

      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD entity_select.

    DATA lv_entity TYPE c LENGTH 30.
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.

    IF entity IS INITIAL.
      RETURN.
    ENDIF.
    lv_entity = to_upper( entity ).
    " an unknown name is a classic exception, no class-based one
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = lv_entity
                                         RECEIVING  p_descr_ref    = DATA(lo_type)
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0 OR lo_type->kind <> cl_abap_typedescr=>kind_struct.
      RETURN.
    ENDIF.
    TRY.
        DATA(lo_struct) = CAST cl_abap_structdescr( lo_type ).
        DATA(lo_table) = cl_abap_tabledescr=>create( lo_struct ).
        CREATE DATA result TYPE HANDLE lo_table.
        ASSIGN result->* TO <tab>.
        " the first rows of the sort order, not any - and those the user
        " asked for with a pattern
        DATA(lv_order) = to_upper( column ).
        IF lv_order IS INITIAL.
          lv_order = VALUE #( lo_struct->components[ 1 ]-name OPTIONAL ).
        ENDIF.
        DATA(lv_where) = sql_like( column  = lv_order
                                   pattern = pattern ).
        SELECT * FROM (lv_entity) WHERE (lv_where) ORDER BY (lv_order) INTO TABLE @<tab> UP TO @max ROWS.
      CATCH cx_root.
        " no such entity, no structure, or no read access
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD value_table_select.

    TYPES:
      BEGIN OF ty_s_text,
        key  TYPE string,
        text TYPE string,
      END OF ty_s_text.
    DATA lt_comp       TYPE cl_abap_structdescr=>component_table.
    DATA lt_text_comp  TYPE cl_abap_structdescr=>component_table.
    DATA lt_join       TYPE string_table.
    DATA lt_in         TYPE string_table.
    DATA lt_text_by_key TYPE HASHED TABLE OF ty_s_text WITH UNIQUE KEY key.
    DATA lr_text       TYPE REF TO data.
    DATA lr_tcomp      TYPE REF TO abap_componentdescr.
    DATA lo_text       TYPE REF TO cl_abap_structdescr.
    DATA lv_text_table TYPE c LENGTH 30.
    DATA lv_lang_field TYPE string.
    DATA lv_key_field  TYPE string.
    DATA lv_text_field TYPE string.
    DATA lv_where      TYPE string.
    FIELD-SYMBOLS <tab>   TYPE STANDARD TABLE.
    FIELD-SYMBOLS <texts> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>   TYPE any.
    FIELD-SYMBOLS <key>   TYPE any.
    FIELD-SYMBOLS <cell>  TYPE any.
    FIELD-SYMBOLS <ttext> TYPE any.

    IF table-table IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        " a table that is not there is a read that fails - a functional
        " describe_by_name ended the program for it (TYPE_NOT_FOUND)
        DATA(lo_struct) = CAST cl_abap_structdescr( rtti_describe_by_name( table-table ) ).
        LOOP AT lo_struct->get_components( ) REFERENCE INTO DATA(lr_comp).
          IF line_exists( table-fields[ table_line = lr_comp->name ] ).
            INSERT lr_comp->* INTO TABLE lt_comp.
          ENDIF.
        ENDLOOP.

        " the text table: DD08L knows it as the table with a TEXT foreign
        " key to the value table - not released on ABAP Cloud
        TRY.
            DATA(lv_dd08l) = `DD08L`.
            DATA(lv_check) = CONV char30( table-table ).
            SELECT SINGLE tabname FROM (lv_dd08l)
              WHERE checktable = @lv_check AND frkart = 'TEXT' AND as4local = 'A'
              INTO @lv_text_table.
            IF sy-subrc = 0.
              lo_text = CAST cl_abap_structdescr( rtti_describe_by_name( lv_text_table ) ).
              LOOP AT lo_text->get_components( ) REFERENCE INTO lr_tcomp.
                DATA(lo_tcomp) = lr_tcomp->type.
                IF lo_tcomp->type_kind = cl_abap_typedescr=>typekind_char
                    AND CAST cl_abap_elemdescr( lo_tcomp )->get_relative_name( ) = `SPRAS`.
                  lv_lang_field = lr_tcomp->name.
                ELSEIF lr_tcomp->name = table-field.
                  lv_key_field = lr_tcomp->name.
                ELSEIF lv_text_field IS INITIAL AND lv_lang_field IS NOT INITIAL AND lv_key_field IS NOT INITIAL
                    AND lo_tcomp->type_kind = cl_abap_typedescr=>typekind_char
                    AND CAST cl_abap_elemdescr( lo_tcomp )->output_length >= 10
                    AND NOT line_exists( lt_comp[ name = lr_tcomp->name ] ).
                  lv_text_field = lr_tcomp->name.
                  INSERT VALUE #( name = lr_tcomp->name
                                  type = lr_tcomp->type ) INTO TABLE lt_comp.
                ENDIF.
              ENDLOOP.
            ENDIF.
          CATCH cx_root.
            CLEAR: lv_text_field, lv_lang_field, lv_key_field.
        ENDTRY.

        DATA(lo_tab) = cl_abap_tabledescr=>create( cl_abap_structdescr=>create( lt_comp ) ).
        CREATE DATA result TYPE HANDLE lo_tab.
        ASSIGN result->* TO <tab>.
        " the first rows by the key, not any - and those the user asked
        " for with a pattern
        lv_where = sql_like( column  = table-field
                             pattern = pattern ).
        SELECT (table-fields) FROM (table-table) WHERE (lv_where) ORDER BY (table-field)
          INTO CORRESPONDING FIELDS OF TABLE @<tab> UP TO @max ROWS.

      CATCH cx_root.
        CLEAR result.
        RETURN.
    ENDTRY.

    IF lv_text_field IS INITIAL OR <tab> IS INITIAL.
      RETURN.
    ENDIF.

    " the texts of the values read - not the whole text table - matched on
    " every field the text table shares with the value table: a region's
    " text belongs to its country too. Without them the values stay
    TRY.
        LOOP AT lo_text->get_components( ) REFERENCE INTO lr_tcomp.
          IF lr_tcomp->name <> lv_lang_field AND lr_tcomp->name <> lv_text_field
              AND line_exists( lt_comp[ name = lr_tcomp->name ] ).
            INSERT CONV string( lr_tcomp->name ) INTO TABLE lt_join.
            INSERT VALUE #( name = lr_tcomp->name
                            type = CAST #( lr_tcomp->type ) ) INTO TABLE lt_text_comp.
          ENDIF.
        ENDLOOP.
        IF NOT line_exists( lt_join[ table_line = lv_key_field ] ).
          RETURN.
        ENDIF.
        " COMPONENT_NOT_FOUND is a classic exception as well
        DATA lo_text_type TYPE REF TO cl_abap_datadescr.
        lo_text->get_component_type( EXPORTING  p_name              = lv_text_field
                                     RECEIVING  p_descr_ref         = lo_text_type
                                     EXCEPTIONS component_not_found = 1
                                                OTHERS              = 2 ).
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        INSERT VALUE #( name = lv_text_field
                        type = lo_text_type ) INTO TABLE lt_text_comp.
        DATA(lo_text_tab) = cl_abap_tabledescr=>create( cl_abap_structdescr=>create( lt_text_comp ) ).
        CREATE DATA lr_text TYPE HANDLE lo_text_tab.
        ASSIGN lr_text->* TO <texts>.
        DATA(lt_fields) = lt_join.
        INSERT lv_text_field INTO TABLE lt_fields.

        " the key values as literals - a dynamic condition naming a host
        " variable is written differently on 7.02 and in strict mode
        LOOP AT <tab> ASSIGNING <row>.
          ASSIGN COMPONENT table-field OF STRUCTURE <row> TO <key>.
          DATA(lv_literal) = |'{ replace( val = |{ <key> }| sub = `'` with = `''` occ = 0 ) }'|.
          IF NOT line_exists( lt_in[ table_line = lv_literal ] ).
            INSERT lv_literal INTO TABLE lt_in.
          ENDIF.
        ENDLOOP.
        lv_where = |{ lv_lang_field } = '{ sy-langu }' AND { lv_key_field } IN ( { concat_lines_of( table = lt_in sep = `, ` ) } )|.

        SELECT (lt_fields) FROM (lv_text_table) WHERE (lv_where) ORDER BY (lv_key_field) INTO CORRESPONDING FIELDS OF TABLE @<texts>.

        LOOP AT <texts> ASSIGNING FIELD-SYMBOL(<text>).
          ASSIGN COMPONENT lv_text_field OF STRUCTURE <text> TO <ttext>.
          INSERT VALUE #( key  = row_key( row    = <text>
                                          fields = lt_join )
                          text = <ttext> ) INTO TABLE lt_text_by_key.
        ENDLOOP.
        FIELD-SYMBOLS <row_text> LIKE LINE OF lt_text_by_key.
        LOOP AT <tab> ASSIGNING <row>.
          ASSIGN COMPONENT lv_text_field OF STRUCTURE <row> TO <cell>.
          DATA(lv_row_key) = row_key( row    = <row>
                                      fields = lt_join ).
          UNASSIGN <row_text>.
          ASSIGN lt_text_by_key[ key = lv_row_key ] TO <row_text>.
          IF <row_text> IS ASSIGNED.
            <cell> = <row_text>-text.
          ENDIF.
        ENDLOOP.
      CATCH cx_root ##NO_HANDLER.
        " no texts - the values all the same
    ENDTRY.

  ENDMETHOD.

  METHOD sql_like.

    " the blanks around the pattern only: condense( ) alone also made one
    " blank of two inside it, and the value with two was not found
    DATA(lv_pattern) = shift_left( shift_right( CONV string( pattern ) ) ).
    IF lv_pattern NA `*+` OR column IS INITIAL.
      RETURN.
    ENDIF.
    " the escape character first, then what LIKE reads as wildcards, then
    " the wildcards of SAP GUI
    lv_pattern = replace( val = lv_pattern sub = `#` with = `##` occ = 0 ).
    lv_pattern = replace( val = lv_pattern sub = `%` with = `#%` occ = 0 ).
    lv_pattern = replace( val = lv_pattern sub = `_` with = `#_` occ = 0 ).
    lv_pattern = replace( val = lv_pattern sub = `'` with = `''` occ = 0 ).
    lv_pattern = replace( val = lv_pattern sub = `*` with = `%` occ = 0 ).
    lv_pattern = replace( val = lv_pattern sub = `+` with = `_` occ = 0 ).
    result = |{ to_upper( column ) } LIKE '{ lv_pattern }' ESCAPE '#'|.

  ENDMETHOD.

  METHOD rtti_check_boolean_descr.

    IF descr IS NOT BOUND OR descr->kind <> cl_abap_typedescr=>kind_elem.
      RETURN.
    ENDIF.

    CASE descr->absolute_name.
      WHEN `\TYPE-POOL=ABAP\TYPE=ABAP_BOOL`
          OR `\TYPE=ABAP_BOOL`
          OR `\TYPE=ABAP_BOOLEAN`
          OR `\TYPE=XSDBOOLEAN`
          OR `\TYPE=BOOLEAN`
          OR `\TYPE=BOOLE_D`.
        result = abap_true.
    ENDCASE.

  ENDMETHOD.

  METHOD conv_alpha_in_by_type.

    FIELD-SYMBOLS <char>  TYPE c.
    FIELD-SYMBOLS <field> TYPE any.
    FIELD-SYMBOLS <exit>  TYPE any.
    DATA lr_field TYPE REF TO data.

    TRY.
        DATA(lo_elem) = CAST cl_abap_elemdescr( cl_abap_typedescr=>describe_by_data( val ) ).
        IF lo_elem->type_kind <> cl_abap_typedescr=>typekind_char OR lo_elem->is_ddic_type( ) = abap_false.
          RETURN.
        ENDIF.
        " the DDIC field by name: ABAP Cloud releases neither DFIES nor
        " GET_DDIC_FIELD - there the CREATE DATA raises and nothing converts
        CREATE DATA lr_field TYPE (`DFIES`).
        ASSIGN lr_field->* TO <field>.
        CALL METHOD lo_elem->(`GET_DDIC_FIELD`)
          RECEIVING
            p_flddescr = <field>.
        ASSIGN COMPONENT `CONVEXIT` OF STRUCTURE <field> TO <exit>.
        IF sy-subrc <> 0 OR <exit> <> `ALPHA`.
          RETURN.
        ENDIF.
        ASSIGN val TO <char>.
        <char> = |{ <char> ALPHA = IN }|.
      CATCH cx_root ##NO_HANDLER.
        " no DDIC (ABAP Cloud, a type of the program) - no conversion
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_t_comp.

    DATA lo_struct TYPE REF TO cl_abap_structdescr.
    DATA lo_comp   TYPE REF TO cl_abap_datadescr.

    DATA(lo_table) = CAST cl_abap_tabledescr( cl_abap_typedescr=>describe_by_data( val ) ).
    DATA(lo_line) = lo_table->get_table_line_type( ).
    IF lo_line->kind <> cl_abap_typedescr=>kind_struct.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `ALV_TABLE_LINE_NO_STRUCTURE - use a table of structures`.
    ENDIF.
    lo_struct ?= lo_line.

    LOOP AT lo_struct->components REFERENCE INTO DATA(lr_comp).
      DATA(lv_name) = CONV string( lr_comp->name ).
      " COMPONENT_NOT_FOUND is a classic exception: called functionally it
      " ends the program - a component without a type is left out instead
      CLEAR lo_comp.
      lo_struct->get_component_type( EXPORTING  p_name              = lv_name
                                     RECEIVING  p_descr_ref         = lo_comp
                                     EXCEPTIONS component_not_found = 1
                                                OTHERS              = 2 ).
      IF sy-subrc <> 0 OR lo_comp IS NOT BOUND.
        CONTINUE.
      ENDIF.
      IF lo_comp->kind <> cl_abap_typedescr=>kind_elem.
        CONTINUE.
      ENDIF.

      DATA(lv_label) = rtti_get_label_by_descr( lo_comp ).
      IF lv_label IS INITIAL.
        lv_label = lv_name.
      ENDIF.

      DATA(lo_elem) = CAST cl_abap_elemdescr( lo_comp ).
      INSERT VALUE #( name      = lv_name
                      label     = lv_label
                      type_kind = lr_comp->type_kind
                      decimals  = lo_elem->decimals
                      length    = lo_elem->output_length
                      boolean   = rtti_check_boolean_descr( lo_comp ) ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD conv_to_text.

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

  METHOD range_to_text.

    FIELD-SYMBOLS <line> TYPE any.
    DATA lv_count TYPE i.

    LOOP AT val ASSIGNING <line>.
      lv_count = lv_count + 1.
      IF lv_count > 3.
        CONTINUE.
      ENDIF.
      IF result IS NOT INITIAL.
        result = |{ result }; |.
      ENDIF.
      result = result && range_line_to_text( <line> ).
    ENDLOOP.

    IF lv_count > 3.
      result = |{ result } (+{ lv_count - 3 })|.
    ENDIF.

  ENDMETHOD.

  METHOD range_check.

    FIELD-SYMBOLS <line>   TYPE any.
    FIELD-SYMBOLS <sign>   TYPE any.
    FIELD-SYMBOLS <option> TYPE any.
    FIELD-SYMBOLS <low>    TYPE any.
    FIELD-SYMBOLS <high>   TYPE any.
    DATA lv_has_include TYPE abap_bool.
    DATA lv_included    TYPE abap_bool.
    DATA lv_match       TYPE abap_bool.

    LOOP AT range ASSIGNING <line>.
      UNASSIGN: <sign>, <option>, <low>, <high>.
      ASSIGN COMPONENT `SIGN` OF STRUCTURE <line> TO <sign>.
      ASSIGN COMPONENT `OPTION` OF STRUCTURE <line> TO <option>.
      ASSIGN COMPONENT `LOW` OF STRUCTURE <line> TO <low>.
      ASSIGN COMPONENT `HIGH` OF STRUCTURE <line> TO <high>.
      IF <sign> IS NOT ASSIGNED OR <option> IS NOT ASSIGNED
          OR <low> IS NOT ASSIGNED OR <high> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      lv_match = range_line_check( val    = val
                                   option = <option>
                                   low    = <low>
                                   high   = <high> ).
      " `e` as the token list and the WHERE clause read it: an excluding row
      IF to_upper( CONV string( <sign> ) ) = `E`.
        IF lv_match = abap_true.
          RETURN.
        ENDIF.
      ELSE.
        lv_has_include = abap_true.
        IF lv_match = abap_true.
          lv_included = abap_true.
        ENDIF.
      ENDIF.
    ENDLOOP.

    " no include line at all selects everything the excludes left over
    result = xsdbool( lv_has_include = abap_false OR lv_included = abap_true ).

  ENDMETHOD.

  METHOD rtti_get_label_by_descr.

    IF descr->kind <> cl_abap_typedescr=>kind_elem.
      RETURN.
    ENDIF.
    IF descr->is_ddic_type( ) = abap_false.
      RETURN.
    ENDIF.
    IF descr->absolute_name CS `\TYPE-POOL=`.
      RETURN.
    ENDIF.

    DATA(lv_name) = substring_after( val = descr->absolute_name
                                     sub = `\TYPE=` ).
    IF lv_name IS INITIAL.
      RETURN.
    ENDIF.

    DATA(ls_texts) = rtti_get_data_element_texts( lv_name ).
    result = ls_texts-medium.
    IF result IS INITIAL.
      result = ls_texts-long.
    ENDIF.
    IF result = lv_name.
      CLEAR result.
    ENDIF.

  ENDMETHOD.

  METHOD rtti_get_value_descr.

    DATA lo_line TYPE REF TO cl_abap_structdescr.
    DATA lo_low  TYPE REF TO cl_abap_datadescr.

    TRY.
        result = cl_abap_typedescr=>describe_by_data( val ).
        IF result->kind <> cl_abap_typedescr=>kind_table.
          RETURN.
        ENDIF.
        lo_line ?= CAST cl_abap_tabledescr( result )->get_table_line_type( ).
        " COMPONENT_NOT_FOUND is a classic exception: called functionally, a
        " table of rows without LOW ends the program - no CATCH sees it
        CLEAR result.
        lo_line->get_component_type( EXPORTING  p_name              = `LOW`
                                     RECEIVING  p_descr_ref         = lo_low
                                     EXCEPTIONS component_not_found = 1
                                                OTHERS              = 2 ).
        IF sy-subrc = 0.
          result = lo_low.
        ENDIF.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_fixed_values.

    " DDFIXVALUE, declared here: the structure is not released on ABAP Cloud,
    " the method is - so it is called dynamically, as abap2UI5 itself does
    TYPES:
      BEGIN OF ty_s_fixvalue,
        low        TYPE c LENGTH 10,
        high       TYPE c LENGTH 10,
        option     TYPE c LENGTH 2,
        ddlanguage TYPE c LENGTH 1,
        ddtext     TYPE c LENGTH 60,
      END OF ty_s_fixvalue.
    TYPES ty_t_fixvalue TYPE STANDARD TABLE OF ty_s_fixvalue WITH DEFAULT KEY.
    DATA lt_values TYPE ty_t_fixvalue.
    DATA lo_elem   TYPE REF TO cl_abap_elemdescr.
    DATA lv_langu  TYPE c LENGTH 1.

    IF descr IS NOT BOUND OR descr->kind <> cl_abap_typedescr=>kind_elem.
      RETURN.
    ENDIF.

    TRY.
        IF descr->is_ddic_type( ) = abap_false.
          RETURN.
        ENDIF.
        lo_elem ?= descr.
        lv_langu = sy-langu.

        CALL METHOD lo_elem->(`GET_DDIC_FIXED_VALUES`)
          EXPORTING
            p_langu        = lv_langu
          RECEIVING
            p_fixed_values = lt_values
          EXCEPTIONS
            not_found      = 1
            no_ddic_type   = 2
            OTHERS         = 3.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
      CATCH cx_root.
        RETURN.
    ENDTRY.

    LOOP AT lt_values REFERENCE INTO DATA(lr_value).
      INSERT VALUE #( low  = lr_value->low
                      high = lr_value->high
                      text = lr_value->ddtext ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_get_value_table.

    DATA lr_dfies  TYPE REF TO data.
    DATA lr_fields TYPE REF TO data.
    DATA lo_type   TYPE REF TO cl_abap_datadescr.
    DATA lo_table  TYPE REF TO cl_abap_structdescr.
    DATA lv_table  TYPE string.
    DATA lv_domain TYPE string.
    FIELD-SYMBOLS <dfies>  TYPE any.
    FIELD-SYMBOLS <fields> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <field>  TYPE any.
    FIELD-SYMBOLS <comp>   TYPE any.
    FIELD-SYMBOLS <key>    TYPE any.
    FIELD-SYMBOLS <dom>    TYPE any.
    FIELD-SYMBOLS <type>   TYPE any.

    IF descr IS NOT BOUND OR descr->kind <> cl_abap_typedescr=>kind_elem.
      RETURN.
    ENDIF.

    TRY.
        IF descr->is_ddic_type( ) = abap_false.
          RETURN.
        ENDIF.

        " DFIES and DDFIELDS are not released on ABAP Cloud - there the
        " lookup raises and the field has no value table
        lo_type ?= rtti_describe_by_name( `DFIES` ).
        CREATE DATA lr_dfies TYPE HANDLE lo_type.
        ASSIGN lr_dfies->* TO <dfies>.

        CALL METHOD descr->(`GET_DDIC_FIELD`)
          RECEIVING
            p_flddescr   = <dfies>
          EXCEPTIONS
            not_found    = 1
            no_ddic_type = 2
            OTHERS       = 3.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.

        ASSIGN COMPONENT `ENTITYTAB` OF STRUCTURE <dfies> TO <comp>.
        IF <comp> IS NOT ASSIGNED.
          RETURN.
        ENDIF.
        lv_table = <comp>.
        UNASSIGN <comp>.
        ASSIGN COMPONENT `DOMNAME` OF STRUCTURE <dfies> TO <comp>.
        IF lv_table IS INITIAL OR <comp> IS NOT ASSIGNED.
          RETURN.
        ENDIF.
        lv_domain = <comp>.

        " a value table the domain names and the system does not have is
        " no value table - describe_by_name ended the program for it
        lo_table ?= rtti_describe_by_name( lv_table ).
        lo_type ?= rtti_describe_by_name( `DDFIELDS` ).
        CREATE DATA lr_fields TYPE HANDLE lo_type.
        ASSIGN lr_fields->* TO <fields>.

        CALL METHOD lo_table->(`GET_DDIC_FIELD_LIST`)
          RECEIVING
            p_field_list = <fields>
          EXCEPTIONS
            not_found    = 1
            no_ddic_type = 2
            OTHERS       = 3.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.

        LOOP AT <fields> ASSIGNING <field>.
          UNASSIGN: <comp>, <key>, <dom>, <type>.
          ASSIGN COMPONENT `FIELDNAME` OF STRUCTURE <field> TO <comp>.
          ASSIGN COMPONENT `KEYFLAG` OF STRUCTURE <field> TO <key>.
          ASSIGN COMPONENT `DOMNAME` OF STRUCTURE <field> TO <dom>.
          ASSIGN COMPONENT `DATATYPE` OF STRUCTURE <field> TO <type>.
          IF <comp> IS NOT ASSIGNED OR <key> IS NOT ASSIGNED OR <dom> IS NOT ASSIGNED OR <type> IS NOT ASSIGNED.
            RETURN.
          ENDIF.
          IF <type> = `CLNT`.
            CONTINUE.
          ENDIF.
          INSERT CONV string( <comp> ) INTO TABLE result-fields.
          IF result-field IS INITIAL AND <key> = abap_true AND <dom> = lv_domain.
            result-field = <comp>.
          ENDIF.
        ENDLOOP.

        IF result-field IS INITIAL.
          CLEAR result.
          RETURN.
        ENDIF.
        result-table = lv_table.

      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_check_value_help.

    IF rtti_get_fixed_values( descr ) IS NOT INITIAL.
      result = abap_true.
      RETURN.
    ENDIF.

    IF rtti_get_search_help( descr )-name IS NOT INITIAL.
      result = abap_true.
      RETURN.
    ENDIF.

    result = xsdbool( rtti_get_value_table( descr )-table IS NOT INITIAL ).

  ENDMETHOD.

  METHOD rtti_get_dtel_name.

    DATA(lo_descr) = rtti_get_value_descr( val ).
    IF lo_descr IS NOT BOUND OR lo_descr->kind <> cl_abap_typedescr=>kind_elem
        OR lo_descr->is_ddic_type( ) = abap_false OR lo_descr->absolute_name CS `\TYPE-POOL=`.
      RETURN.
    ENDIF.
    result = substring_after( val = lo_descr->absolute_name
                              sub = `\TYPE=` ).

  ENDMETHOD.

  METHOD dtel_docu_check.

    DATA lv_object TYPE c LENGTH 60.
    DATA lv_found  TYPE c LENGTH 60.

    IF name IS INITIAL.
      RETURN.
    ENDIF.
    lv_object = to_upper( name ).
    TRY.
        DATA(lv_table) = `DOKIL`.
        SELECT SINGLE object FROM (lv_table)
          WHERE id = 'DE' AND object = @lv_object AND typ = 'E'
          INTO @lv_found.
        result = xsdbool( sy-subrc = 0 ).

      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD dtel_docu_read.

    TYPES:
      BEGIN OF ty_s_line,
        tdformat TYPE c LENGTH 2,
        tdline   TYPE c LENGTH 132,
      END OF ty_s_line.
    DATA lt_line   TYPE STANDARD TABLE OF ty_s_line WITH EMPTY KEY.
    DATA lv_object TYPE c LENGTH 60.
    DATA lv_text   TYPE string.

    IF name IS INITIAL.
      RETURN.
    ENDIF.
    lv_object = to_upper( name ).

    DATA(lv_function) = `DOCU_GET`.
    DO 2 TIMES.
      DATA(lv_langu) = COND sy-langu( WHEN sy-index = 1 THEN sy-langu ELSE 'E' ).
      CLEAR lt_line.
      TRY.
          CALL FUNCTION lv_function
            EXPORTING
              id     = 'DE'
              langu  = lv_langu
              object = lv_object
            TABLES
              line          = lt_line
            EXCEPTIONS
              error_message = 2
              OTHERS        = 1.
          IF sy-subrc = 0 AND lt_line IS NOT INITIAL.
            EXIT.
          ENDIF.
          " the lines of a call that failed are no documentation
          CLEAR lt_line.
        CATCH cx_root.
          RETURN.
      ENDTRY.
    ENDDO.

    " a paragraph format (anything but the continuation '=' or ' ') starts
    " a new paragraph; tags <..>, symbols &..& and the headings of the
    " standard template go
    LOOP AT lt_line INTO DATA(ls_line).
      DATA(lv_part) = docu_strip( CONV string( ls_line-tdline ) ).
      lv_part = replace( val = lv_part sub = `,,` with = ` ` occ = 0 ).
      IF ls_line-tdformat <> `=` AND ls_line-tdformat <> ` ` AND ls_line-tdformat <> `/=` AND lv_text IS NOT INITIAL.
        INSERT condense( lv_text ) INTO TABLE result.
        CLEAR lv_text.
      ENDIF.
      IF ls_line-tdformat = `/:` OR ls_line-tdformat = `/*`.
        CONTINUE.
      ENDIF.
      lv_text = |{ lv_text } { lv_part }|.
    ENDLOOP.
    lv_text = condense( lv_text ).
    IF lv_text <> ``.
      INSERT lv_text INTO TABLE result.
    ENDIF.
    DELETE result WHERE table_line IS INITIAL.

  ENDMETHOD.

  METHOD value_check.

    DATA lv_where TYPE string.
    DATA lr_found TYPE REF TO data.
    FIELD-SYMBOLS <found> TYPE any.

    result = abap_true.
    IF val IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lo_descr) = rtti_get_value_descr( val ).

    DATA(lt_fix) = rtti_get_fixed_values( lo_descr ).
    IF lt_fix IS NOT INITIAL.
      DATA(lv_value) = |{ val }|.
      result = abap_false.
      LOOP AT lt_fix INTO DATA(ls_fix).
        IF ( ls_fix-high IS INITIAL AND lv_value = ls_fix-low )
            OR ( ls_fix-high IS NOT INITIAL AND lv_value >= ls_fix-low AND lv_value <= ls_fix-high ).
          result = abap_true.
          RETURN.
        ENDIF.
      ENDLOOP.
      RETURN.
    ENDIF.

    DATA(ls_table) = rtti_get_value_table( lo_descr ).
    IF ls_table-table IS INITIAL OR ls_table-field IS INITIAL.
      RETURN.
    ENDIF.
    TRY.
        " the value as a literal - a dynamic WHERE names no variable the
        " same way on every release
        lv_where = |{ ls_table-field } = '{ replace( val = |{ val }| sub = `'` with = `''` occ = 0 ) }'|.
        CREATE DATA lr_found LIKE val.
        ASSIGN lr_found->* TO <found>.
        SELECT SINGLE (ls_table-field) FROM (ls_table-table) WHERE (lv_where) INTO @<found>.
        result = xsdbool( sy-subrc = 0 ).
      CATCH cx_root.
        result = abap_true.
    ENDTRY.

  ENDMETHOD.

  METHOD url_unescape_x.

    DATA lv_byte TYPE x LENGTH 1.
    DATA lv_text TYPE string.
    " the bytes as hex text, converted once at the end (see
    " conv_decode_x_base64_abap)
    DATA lv_out  TYPE string.

    DATA(lv_len) = strlen( val ).
    DATA(lv_off) = 0.
    WHILE lv_off < lv_len.
      DATA(lv_char) = substring( val = val off = lv_off len = 1 ).
      " only two hex digits make an escape - %ZZ stays as it is
      DATA(lv_hex) = ``.
      IF lv_char = `%` AND lv_off + 2 < lv_len.
        lv_hex = to_upper( substring( val = val off = lv_off + 1 len = 2 ) ).
      ENDIF.
      IF lv_hex IS NOT INITIAL AND lv_hex CO `0123456789ABCDEF`.
        " the characters before it as UTF-8, then the byte
        IF lv_text IS NOT INITIAL.
          lv_out = lv_out && CONV string( conv_get_xstring_by_string( lv_text ) ).
          CLEAR lv_text.
        ENDIF.
        lv_byte = lv_hex.
        lv_out = lv_out && CONV string( lv_byte ).
        lv_off = lv_off + 3.
        CONTINUE.
      ENDIF.
      lv_text = lv_text && lv_char.
      lv_off = lv_off + 1.
    ENDWHILE.
    IF lv_text IS NOT INITIAL.
      lv_out = lv_out && CONV string( conv_get_xstring_by_string( lv_text ) ).
    ENDIF.
    result = lv_out.

  ENDMETHOD.

  METHOD text_align.

    DATA(lv_fill) = width - strlen( val ).
    IF lv_fill <= 0.
      result = val.
      RETURN.
    ENDIF.
    CASE align.
      WHEN `RIGHT`.
        result = repeat( val = ` `
                         occ = lv_fill ) && val.
      WHEN `CENTER`.
        DATA(lv_left) = lv_fill DIV 2.
        result = repeat( val = ` `
                         occ = lv_left ) && val && repeat( val = ` `
                                                           occ = lv_fill - lv_left ).
      WHEN OTHERS.
        result = val && repeat( val = ` `
                                occ = lv_fill ).
    ENDCASE.

  ENDMETHOD.

  METHOD url_escape.

    " the printable ASCII characters from 32 on, the byte is the position
    CONSTANTS lc_ascii TYPE string
      VALUE ` !"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\]^_``abcdefghijklmnopqrstuvwxyz{|}~`.
    CONSTANTS lc_keep  TYPE string VALUE `ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~`.
    DATA lt_part  TYPE string_table.
    DATA lv_byte  TYPE x LENGTH 1.
    DATA lv_hex   TYPE c LENGTH 2.
    DATA lv_value TYPE i.
    DATA lv_off   TYPE i.
    DATA lv_char  TYPE string.

    DATA(lv_utf8) = conv_get_xstring_by_string( val ).
    DATA(lv_len) = xstrlen( lv_utf8 ).
    WHILE lv_off < lv_len.
      lv_byte = lv_utf8+lv_off(1).
      lv_value = lv_byte.
      lv_off = lv_off + 1.
      IF lv_value >= 32 AND lv_value < 127.
        lv_char = substring( val = lc_ascii off = lv_value - 32 len = 1 ).
        IF lv_char CO lc_keep.
          INSERT lv_char INTO TABLE lt_part.
          CONTINUE.
        ENDIF.
      ENDIF.
      lv_hex = lv_byte.
      INSERT |%{ lv_hex }| INTO TABLE lt_part.
    ENDWHILE.
    result = concat_lines_of( lt_part ).

  ENDMETHOD.

  METHOD row_key.

    DATA lt_value TYPE string_table.
    FIELD-SYMBOLS <value> TYPE any.

    LOOP AT fields INTO DATA(lv_field).
      ASSIGN COMPONENT lv_field OF STRUCTURE row TO <value>.
      IF sy-subrc = 0.
        INSERT |{ <value> }| INTO TABLE lt_value.
      ENDIF.
    ENDLOOP.
    result = concat_lines_of( table = lt_value sep = cl_abap_char_utilities=>horizontal_tab ).

  ENDMETHOD.

  METHOD conv_decode_x_base64_abap.

    CONSTANTS lc_alphabet TYPE string VALUE `ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/`.
    DATA lv_byte  TYPE x LENGTH 1.
    DATA lv_bits  TYPE i.
    DATA lv_count TYPE i.
    DATA lv_power TYPE i.
    DATA lv_char  TYPE string.
    " the bytes as hex text, converted once at the end - an xstring has no
    " append operator but CONCATENATE ... IN BYTE MODE
    DATA lv_hex   TYPE string.

    DATA(lv_len) = strlen( val ).
    DATA(lv_off) = 0.
    WHILE lv_off < lv_len.
      lv_char = substring( val = val off = lv_off len = 1 ).
      lv_off = lv_off + 1.
      IF lv_char = `=`.
        EXIT.
      ENDIF.
      DATA(lv_value) = find( val = lc_alphabet sub = lv_char ).
      IF lv_value < 0.
        " a line break of a wrapped encoding is no character of it
        IF lv_char = |\n| OR lv_char = |\r| OR lv_char = ` `.
          CONTINUE.
        ENDIF.
        EXIT.
      ENDIF.
      lv_bits = lv_bits * 64 + lv_value.
      lv_count = lv_count + 6.
      IF lv_count >= 8.
        lv_count = lv_count - 8.
        lv_power = 1.
        DO lv_count TIMES.
          lv_power = lv_power * 2.
        ENDDO.
        lv_byte = lv_bits DIV lv_power.
        lv_bits = lv_bits MOD lv_power.
        lv_hex = lv_hex && CONV string( lv_byte ).
      ENDIF.
    ENDWHILE.
    result = lv_hex.

  ENDMETHOD.

  METHOD conv_encode_x_base64_abap.

    CONSTANTS lc_alphabet TYPE string VALUE `ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/`.
    DATA lt_part   TYPE string_table.
    DATA lv_byte   TYPE x LENGTH 1.
    DATA lv_off    TYPE i.
    DATA lv_rest   TYPE i.
    DATA lv_value  TYPE i.
    DATA lv_triple TYPE i.
    DATA lv_part   TYPE string.

    DATA(lv_len) = xstrlen( val ).
    WHILE lv_off < lv_len.
      lv_rest = lv_len - lv_off.
      lv_triple = 0.
      DO 3 TIMES.
        lv_triple = lv_triple * 256.
        IF sy-index <= lv_rest.
          lv_byte = val+lv_off(1).
          lv_value = lv_byte.
          lv_triple = lv_triple + lv_value.
          lv_off = lv_off + 1.
        ENDIF.
      ENDDO.
      lv_part = substring( val = lc_alphabet off = lv_triple DIV 262144 len = 1 )
             && substring( val = lc_alphabet off = ( lv_triple DIV 4096 ) MOD 64 len = 1 ).
      IF lv_rest > 1.
        lv_part = lv_part && substring( val = lc_alphabet off = ( lv_triple DIV 64 ) MOD 64 len = 1 ).
      ELSE.
        lv_part = lv_part && `=`.
      ENDIF.
      IF lv_rest > 2.
        lv_part = lv_part && substring( val = lc_alphabet off = lv_triple MOD 64 len = 1 ).
      ELSE.
        lv_part = lv_part && `=`.
      ENDIF.
      INSERT lv_part INTO TABLE lt_part.
    ENDWHILE.
    result = concat_lines_of( lt_part ).

  ENDMETHOD.

  METHOD docu_strip.

    DATA lt_part TYPE string_table.
    DATA lv_off  TYPE i.

    DATA(lv_len) = strlen( val ).
    WHILE lv_off < lv_len.
      DATA(lv_char) = substring( val = val off = lv_off len = 1 ).
      IF lv_char = `<` OR lv_char = `&`.
        DATA(lv_rest) = substring( val = val off = lv_off + 1 ).
        DATA(lv_close) = COND string( WHEN lv_char = `<` THEN `>` ELSE `&` ).
        DATA(lv_end) = find( val = lv_rest sub = lv_close ).
        IF lv_end >= 0.
          DATA(lv_inner) = substring( val = lv_rest len = lv_end ).
          " a tag is anything up to >, a symbol a name of A-Z, 0-9 and _
          IF lv_char = `<` OR ( lv_end > 0 AND lv_inner CO `ABCDEFGHIJKLMNOPQRSTUVWXYZ_0123456789` ).
            lv_off = lv_off + lv_end + 2.
            CONTINUE.
          ENDIF.
        ENDIF.
      ENDIF.
      INSERT lv_char INTO TABLE lt_part.
      lv_off = lv_off + 1.
    ENDWHILE.
    result = concat_lines_of( lt_part ).

  ENDMETHOD.

  METHOD range_line_to_text.

    FIELD-SYMBOLS <sign>   TYPE any.
    FIELD-SYMBOLS <option> TYPE any.
    FIELD-SYMBOLS <low>    TYPE any.
    FIELD-SYMBOLS <high>   TYPE any.

    ASSIGN COMPONENT `SIGN` OF STRUCTURE val TO <sign>.
    ASSIGN COMPONENT `OPTION` OF STRUCTURE val TO <option>.
    ASSIGN COMPONENT `LOW` OF STRUCTURE val TO <low>.
    ASSIGN COMPONENT `HIGH` OF STRUCTURE val TO <high>.
    IF <sign> IS NOT ASSIGNED OR <option> IS NOT ASSIGNED
        OR <low> IS NOT ASSIGNED OR <high> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    DATA(lv_low) = conv_to_text( <low> ).
    DATA(lv_high) = conv_to_text( <high> ).
    " sign and option in any case, as range_check( ) and
    " filter_get_sql_where( ) read them
    DATA(lv_option) = to_upper( CONV string( <option> ) ).

    CASE lv_option.
      WHEN `EQ` OR ``.
        result = lv_low.
      WHEN `BT`.
        result = |{ lv_low }...{ lv_high }|.
      WHEN `NB`.
        result = |!({ lv_low }...{ lv_high })|.
      WHEN `CP`.
        result = lv_low.
      WHEN OTHERS.
        result = |{ lv_option } { lv_low }|.
    ENDCASE.

    IF to_upper( CONV string( <sign> ) ) = `E`.
      result = |!{ result }|.
    ENDIF.

  ENDMETHOD.

  METHOD range_line_check.

    " `eq` is EQ, as the token list and the WHERE clause read it
    CASE to_upper( CONV string( option ) ).
      WHEN `EQ` OR ``.
        result = xsdbool( val = low ).
      WHEN `NE`.
        result = xsdbool( val <> low ).
      WHEN `GT`.
        result = xsdbool( val > low ).
      WHEN `GE`.
        result = xsdbool( val >= low ).
      WHEN `LT`.
        result = xsdbool( val < low ).
      WHEN `LE`.
        result = xsdbool( val <= low ).
      WHEN `BT`.
        result = xsdbool( val >= low AND val <= high ).
      WHEN `NB`.
        result = xsdbool( val < low OR val > high ).
      WHEN `CP`.
        result = xsdbool( val CP low ).
      WHEN `NP`.
        result = xsdbool( val NP low ).
    ENDCASE.

  ENDMETHOD.

  METHOD bal_std_refresh.

    DATA lv_fm TYPE string.
    FIELD-SYMBOLS <handle> TYPE any.

    lv_fm = `BAL_LOG_REFRESH`.
    LOOP AT handles ASSIGNING <handle>.
      " a log that is not in memory any more is what this asks for
      CALL FUNCTION lv_fm
        EXPORTING
          i_log_handle  = <handle>
        EXCEPTIONS
          log_not_found = 1
          error_message = 2
          OTHERS        = 3.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD currency_iso_decimals.

    CASE currency.
      WHEN `BIF` OR `CLP` OR `DJF` OR `GNF` OR `ISK` OR `JPY` OR `KMF` OR `KRW` OR `PYG`
          OR `RWF` OR `UGX` OR `UYI` OR `VND` OR `VUV` OR `XAF` OR `XOF` OR `XPF`.
        result = 0.
      WHEN `BHD` OR `IQD` OR `JOD` OR `KWD` OR `LYD` OR `OMR` OR `TND`.
        result = 3.
      WHEN OTHERS.
        result = 2.
    ENDCASE.

  ENDMETHOD.

  METHOD itab_sort_by_order.

    DATA lt_index  TYPE ty_t_index.
    DATA lv_number TYPE i.
    DATA lr_copy   TYPE REF TO data.
    FIELD-SYMBOLS <copy> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>  TYPE any.

    DATA(lv_lines) = lines( tab ).
    IF order IS INITIAL OR lv_lines < 2.
      RETURN.
    ENDIF.
    DO lv_lines TIMES.
      lv_number = sy-index.
      INSERT lv_number INTO TABLE lt_index.
    ENDDO.
    itab_sort_index( EXPORTING tab   = tab
                               order = order
                     CHANGING  index = lt_index ).

    " the rows anew in that order
    CREATE DATA lr_copy LIKE tab.
    ASSIGN lr_copy->* TO <copy>.
    <copy> = tab.
    CLEAR tab.
    LOOP AT lt_index INTO lv_number.
      UNASSIGN <row>.
      ASSIGN <copy>[ lv_number ] TO <row>.
      IF <row> IS ASSIGNED.
        INSERT <row> INTO TABLE tab.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD itab_sort_index.

    " a merge sort of the row numbers, bottom up
    DATA lt_merged TYPE ty_t_index.
    DATA lv_right  TYPE abap_bool.
    DATA lv_a      TYPE i.
    DATA lv_b      TYPE i.
    DATA lv_number TYPE i.

    DATA(lv_lines) = lines( index ).
    IF order IS INITIAL OR lv_lines < 2.
      RETURN.
    ENDIF.

    DATA(lv_width) = 1.
    WHILE lv_width < lv_lines.
      CLEAR lt_merged.
      DATA(lv_left) = 1.
      WHILE lv_left <= lv_lines.
        " the runs [left, mid) and [mid, end) into one
        DATA(lv_mid) = nmin( val1 = lv_left + lv_width
                             val2 = lv_lines + 1 ).
        DATA(lv_end) = nmin( val1 = lv_left + 2 * lv_width
                             val2 = lv_lines + 1 ).
        DATA(lv_i) = lv_left.
        DATA(lv_j) = lv_mid.
        WHILE lv_i < lv_mid OR lv_j < lv_end.
          IF lv_j >= lv_end.
            lv_right = abap_false.
          ELSEIF lv_i >= lv_mid.
            lv_right = abap_true.
          ELSE.
            " the right one only when it is really before - stable
            lv_a = index[ lv_j ].
            lv_b = index[ lv_i ].
            lv_right = itab_sort_rows_less( tab   = tab
                                            order = order
                                            a     = lv_a
                                            b     = lv_b ).
          ENDIF.
          IF lv_right = abap_true.
            lv_number = index[ lv_j ].
            lv_j = lv_j + 1.
          ELSE.
            lv_number = index[ lv_i ].
            lv_i = lv_i + 1.
          ENDIF.
          INSERT lv_number INTO TABLE lt_merged.
        ENDWHILE.
        lv_left = lv_end.
      ENDWHILE.
      index = lt_merged.
      lv_width = lv_width * 2.
    ENDWHILE.

  ENDMETHOD.

  METHOD itab_sort_rows_less.

    FIELD-SYMBOLS <row_a> TYPE any.
    FIELD-SYMBOLS <row_b> TYPE any.
    FIELD-SYMBOLS <val_a> TYPE any.
    FIELD-SYMBOLS <val_b> TYPE any.

    ASSIGN tab[ a ] TO <row_a>.
    IF <row_a> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    ASSIGN tab[ b ] TO <row_b>.
    IF <row_b> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    LOOP AT order INTO DATA(ls_order).
      DATA(lv_name) = to_upper( condense( ls_order-name ) ).
      UNASSIGN: <val_a>, <val_b>.
      ASSIGN COMPONENT lv_name OF STRUCTURE <row_a> TO <val_a>.
      ASSIGN COMPONENT lv_name OF STRUCTURE <row_b> TO <val_b>.
      IF <val_a> IS NOT ASSIGNED OR <val_b> IS NOT ASSIGNED OR <val_a> = <val_b>.
        CONTINUE.
      ENDIF.
      IF ls_order-descending = abap_true.
        result = xsdbool( <val_a> > <val_b> ).
      ELSE.
        result = xsdbool( <val_a> < <val_b> ).
      ENDIF.
      RETURN.
    ENDLOOP.

  ENDMETHOD.

  METHOD c_html_to_text.

    DATA(lv_html) = CONV string( val ).
    DATA(lv_len) = strlen( lv_html ).
    DATA(lv_at) = 0.
    WHILE lv_at < lv_len.
      DATA(lv_open) = find( val = lv_html
                            sub = `<`
                            off = lv_at ).
      IF lv_open < 0.
        result = result && substring( val = lv_html
                                      off = lv_at ).
        EXIT.
      ENDIF.
      result = result && substring( val = lv_html
                                    off = lv_at
                                    len = lv_open - lv_at ).
      DATA(lv_close) = find( val = lv_html
                             sub = `>`
                             off = lv_open ).
      IF lv_close < 0.
        EXIT.
      ENDIF.
      DATA(lv_tag) = to_lower( substring( val = lv_html
                                          off = lv_open + 1
                                          len = lv_close - lv_open - 1 ) ).
      SPLIT lv_tag AT ` ` INTO lv_tag DATA(lv_rest) ##NEEDED.
      CASE lv_tag.
        WHEN `br` OR `br/` OR `/p` OR `/div` OR `/tr` OR `/li`
            OR `/h1` OR `/h2` OR `/h3` OR `/h4` OR `/h5` OR `/h6`.
          result = result && |\n|.
        WHEN OTHERS.
          result = result && ` `.
      ENDCASE.
      lv_at = lv_close + 1.
    ENDWHILE.
    result = replace( val  = result
                      sub  = `&nbsp;`
                      with = ` `
                      occ  = 0 ).

  ENDMETHOD.

  METHOD text_edit_mask.

    DATA lt_char TYPE string_table.
    DATA lv_pos  TYPE i.

    DATA(lv_value) = |{ val }|.
    DATA(lv_mask) = |{ mask }|.

    IF strlen( lv_mask ) > 2 AND substring( val = lv_mask
                                            len = 2 ) = `==`.
      IF to_upper( substring( val = lv_mask
                              off = 2 ) ) = `ALPHA`.
        " the blanks ALPHA leaves behind a shortened value go
        result = shift_right( val = |{ lv_value ALPHA = OUT }|
                              sub = ` ` ).
      ELSE.
        result = lv_value.
      ENDIF.
      RETURN.
    ENDIF.

    DATA(lv_right) = abap_false.
    IF strlen( lv_mask ) >= 2.
      DATA(lv_prefix) = to_upper( substring( val = lv_mask
                                             len = 2 ) ).
      IF lv_prefix = `LL` OR lv_prefix = `RR`.
        lv_right = xsdbool( lv_prefix = `RR` ).
        lv_mask = substring( val = lv_mask
                             off = 2 ).
      ENDIF.
    ENDIF.

    DATA(lv_mask_len) = strlen( lv_mask ).
    DATA(lv_value_len) = strlen( lv_value ).
    IF lv_right = abap_false.
      lv_pos = 0.
      DO lv_mask_len TIMES.
        DATA(lv_index) = sy-index - 1.
        DATA(lv_char) = substring( val = lv_mask
                                   off = lv_index
                                   len = 1 ).
        IF lv_char = `_`.
          IF lv_pos < lv_value_len.
            lv_char = substring( val = lv_value
                                 off = lv_pos
                                 len = 1 ).
          ELSE.
            lv_char = ` `.
          ENDIF.
          lv_pos = lv_pos + 1.
        ENDIF.
        INSERT lv_char INTO TABLE lt_char.
      ENDDO.
    ELSE.
      lv_pos = lv_value_len.
      DO lv_mask_len TIMES.
        lv_index = lv_mask_len - sy-index.
        lv_char = substring( val = lv_mask
                             off = lv_index
                             len = 1 ).
        IF lv_char = `_`.
          lv_pos = lv_pos - 1.
          IF lv_pos >= 0.
            lv_char = substring( val = lv_value
                                 off = lv_pos
                                 len = 1 ).
          ELSE.
            lv_char = ` `.
          ENDIF.
        ENDIF.
        INSERT lv_char INTO lt_char INDEX 1.
      ENDDO.
    ENDIF.
    result = shift_right( val = shift_left( val = concat_lines_of( lt_char )
                                            sub = ` ` )
                          sub = ` ` ).

  ENDMETHOD.

  METHOD conv_string_to_time.

    DATA lv_hour      TYPE i.
    DATA lv_minute    TYPE i.
    DATA lv_second    TYPE i.
    DATA lv_group     TYPE string.
    DATA lv_n2_hour   TYPE n LENGTH 2.
    DATA lv_n2_minute TYPE n LENGTH 2.
    DATA lv_n2_second TYPE n LENGTH 2.

    DATA(lv_text) = CONV string( val ).
    DATA(lt_group) = c_digit_groups( lv_text ).
    DATA(lv_count) = lines( lt_group ).
    IF lv_count = 0.
      RETURN.
    ENDIF.
    lv_group = lt_group[ 1 ].
    IF lv_count = 1 AND strlen( lv_group ) = 6.
      lv_hour = substring( val = lv_group
                           len = 2 ).
      lv_minute = substring( val = lv_group
                             off = 2
                             len = 2 ).
      lv_second = substring( val = lv_group
                             off = 4
                             len = 2 ).
    ELSEIF lv_count = 2 OR lv_count = 3.
      LOOP AT lt_group INTO lv_group.
        IF strlen( lv_group ) > 2.
          RETURN.
        ENDIF.
        CASE sy-tabix.
          WHEN 1.
            lv_hour = lv_group.
          WHEN 2.
            lv_minute = lv_group.
          WHEN 3.
            lv_second = lv_group.
        ENDCASE.
      ENDLOOP.
      " a 12-hour format, also written `p.m.` - with its dots the PM went
      " unseen and the time was twelve hours off
      DATA(lv_upper) = replace( val  = to_upper( lv_text )
                                sub  = `.`
                                with = ``
                                occ  = 0 ).
      IF lv_upper CS `PM` AND lv_hour < 12.
        lv_hour = lv_hour + 12.
      ELSEIF lv_upper CS `AM` AND lv_hour = 12.
        lv_hour = 0.
      ENDIF.
    ELSE.
      RETURN.
    ENDIF.

    IF lv_hour > 23 OR lv_minute > 59 OR lv_second > 59.
      RETURN.
    ENDIF.
    " NUMC pads - PAD of a string template is ignored in the transpiled runtime
    lv_n2_hour = lv_hour.
    lv_n2_minute = lv_minute.
    lv_n2_second = lv_second.
    result = |{ lv_n2_hour }{ lv_n2_minute }{ lv_n2_second }|.

  ENDMETHOD.

  METHOD c_digit_groups.

    DATA lv_group TYPE string.

    DATA(lv_len) = strlen( val ).
    DO lv_len TIMES.
      DATA(lv_char) = substring( val = val
                                 off = sy-index - 1
                                 len = 1 ).
      IF lv_char CO `0123456789`.
        lv_group = lv_group && lv_char.
      ELSEIF lv_group IS NOT INITIAL.
        INSERT lv_group INTO TABLE result.
        CLEAR lv_group.
      ENDIF.
    ENDDO.
    IF lv_group IS NOT INITIAL.
      INSERT lv_group INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD c_escape_json.
    " U+0000 included - RFC 8259 asks for every character below U+0020, and
    " a raw NUL out of a binary-to-text conversion made JSON.parse refuse
    " the whole document
    CONSTANTS lc_ctrl_hex TYPE string VALUE `0001020304050607080B0C0E0F101112131415161718191A1B1C1D1E1F`.

    IF gv_json_specials IS INITIAL.
      TRY.
          gv_json_ctrl = conv_get_string_by_xstring( CONV xstring( lc_ctrl_hex ) ).
        CATCH z2ui5_cx_utk_util_error.
          " no codepage API here: the control characters pass as they did
          " before, the five common characters are escaped all the same -
          " an escape must not fail where it used to work
          CLEAR gv_json_ctrl.
      ENDTRY.
      gv_json_specials = |"\\\t\n\r| && gv_json_ctrl.
    ENDIF.

    " the backslash first: escaping it afterwards would double the ones the
    " replacements below have just written. The common value carries none
    " of these characters - one scan, and the copies are skipped
    result = val.
    IF result NA gv_json_specials.
      RETURN.
    ENDIF.
    result = replace( val  = result
                      sub  = `\`
                      with = `\\`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = |\n|
                      with = `\n`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = |\r|
                      with = `\r`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = |\t|
                      with = `\t`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `"`
                      with = `\"`
                      occ  = 0 ).

    " every other control character has to be escaped too - a raw form feed
    " or 0x01 (legacy long texts carry them) makes the JSON unparseable
    IF gv_json_ctrl IS INITIAL OR result NA gv_json_ctrl.
      RETURN.
    ENDIF.
    DATA(lv_i) = 0.
    WHILE lv_i < strlen( gv_json_ctrl ).
      DATA(lv_code) = substring( val = lc_ctrl_hex
                                 off = lv_i * 2
                                 len = 2 ).
      DATA(lv_escape) = SWITCH string( lv_code
                                       WHEN `08` THEN `\b`
                                       WHEN `0C` THEN `\f`
                                       ELSE `\u00` && lv_code ).
      result = replace( val  = result
                        sub  = substring( val = gv_json_ctrl
                                          off = lv_i
                                          len = 1 )
                        with = lv_escape
                        occ  = 0 ).
      lv_i = lv_i + 1.
    ENDWHILE.
  ENDMETHOD.

  METHOD url_decode.

    DATA(lv_val) = CONV string( val ).
    DATA(lv_len) = strlen( lv_val ).
    DATA lv_i TYPE i.
    " the pending bytes as hex digits - a byte string has no expression
    " that appends to it, the hex text converts back in one step
    DATA lv_xbuf TYPE string.
    " the same escapes as written - what comes out when they are no UTF-8
    DATA lv_raw TYPE string.

    WHILE lv_i < lv_len.

      DATA(lv_char) = substring( val = lv_val
                                 off = lv_i
                                 len = 1 ).

      " only two hex digits make an escape - `%ZZ` stays as it is instead
      " of becoming a NUL byte
      DATA(lv_hex) = ``.
      IF lv_char = `%` AND lv_i + 2 < lv_len.
        lv_hex = to_upper( substring( val = lv_val
                                      off = lv_i + 1
                                      len = 2 ) ).
      ENDIF.
      IF lv_hex IS NOT INITIAL AND lv_hex CO `0123456789ABCDEF`.
        DATA lv_x TYPE x LENGTH 1.
        lv_x = lv_hex.
        lv_xbuf = |{ lv_xbuf }{ lv_x }|.
        lv_raw = lv_raw && substring( val = lv_val
                                      off = lv_i
                                      len = 3 ).
        lv_i = lv_i + 3.
        CONTINUE.
      ENDIF.

      IF lv_xbuf IS NOT INITIAL.
        result = result && url_decode_bytes( hex = lv_xbuf
                                             raw = lv_raw ).
        CLEAR lv_xbuf.
        CLEAR lv_raw.
      ENDIF.

      IF lv_char = `+`.
        result = result && ` `.
      ELSE.
        result = result && lv_char.
      ENDIF.

      lv_i = lv_i + 1.
    ENDWHILE.

    IF lv_xbuf IS NOT INITIAL.
      result = result && url_decode_bytes( hex = lv_xbuf
                                           raw = lv_raw ).
    ENDIF.

  ENDMETHOD.

  METHOD url_decode_bytes.

    DATA lv_invalid TYPE abap_bool.

    " `%E9` (a Latin-1 client), `%FF` or a cut `%C3` raised INVALID_UTF8
    " out of user-controlled input - such a run stays as it was written,
    " like `%ZZ` does
    conv_get_string_by_xstring_cp( EXPORTING val      = CONV xstring( hex )
                                             codepage = `UTF-8`
                                             encoding = `UTF-8`
                                   IMPORTING result   = result
                                             invalid  = lv_invalid ).
    IF lv_invalid = abap_true.
      result = raw.
    ENDIF.

  ENDMETHOD.

  METHOD job_cloud_request.

    result-template = c_trim_upper( template ).
    IF result-template IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `job_submit: a report cannot be submitted on ABAP Cloud - pass the job template in parameter template`.
    ENDIF.
    IF strlen( result-template ) > 40.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |job_submit: template { result-template } is longer than 40 characters|.
    ENDIF.

    result-job_text = c_trim( job_text ).
    IF result-job_text IS INITIAL.
      result-job_text = result-template.
    ENDIF.
    IF strlen( result-job_text ) > 120.
      result-job_text = result-job_text(120).
    ENDIF.

    IF start_date IS NOT INITIAL OR start_time IS NOT INITIAL.
      DATA(lv_date) = COND d( WHEN start_date IS NOT INITIAL THEN start_date ELSE today ).
      result-start-timestamp = time_stampl_from_tz( date = lv_date
                                                    time = start_time
                                                    tz   = tz ).
    ELSEIF start_immediate = abap_true.
      result-start-start_immediately = abap_true.
      lv_date = today.
    ELSE.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `job_submit: an application job needs a start - start_immediate, or start_date / start_time`.
    ENDIF.

    IF period_minutes > 0 OR period_hours > 0 OR period_months > 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `job_submit: on ABAP Cloud a job repeats in days or weeks only - not in minutes, hours or months`.
    ENDIF.
    IF period_days > 0 AND period_weeks > 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `job_submit: on ABAP Cloud a period has one unit - days or weeks`.
    ENDIF.
    IF period_days > 999 OR period_weeks > 999.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `job_submit: a period has 999 days or weeks at most`.
    ENDIF.

    IF period_days > 0.
      result-periodic = abap_true.
      result-scheduling-periodic_granularity = `D`.
      result-scheduling-periodic_value       = period_days.
    ELSEIF period_weeks > 0.
      result-periodic = abap_true.
      result-scheduling-periodic_granularity = `W`.
      result-scheduling-periodic_value       = period_weeks.
      " every n weeks on the weekday the job starts on
      CASE cal_get_weekday( lv_date ).
        WHEN 1.
          result-scheduling-weekday_info-on_monday = abap_true.
        WHEN 2.
          result-scheduling-weekday_info-on_tuesday = abap_true.
        WHEN 3.
          result-scheduling-weekday_info-on_wednesday = abap_true.
        WHEN 4.
          result-scheduling-weekday_info-on_thursday = abap_true.
        WHEN 5.
          result-scheduling-weekday_info-on_friday = abap_true.
        WHEN 6.
          result-scheduling-weekday_info-on_saturday = abap_true.
        WHEN OTHERS.
          result-scheduling-weekday_info-on_sunday = abap_true.
      ENDCASE.
    ENDIF.
    IF result-periodic = abap_true.
      result-scheduling-timezone = tz.
    ENDIF.

    result-t_param = job_cloud_params( t_param ).

  ENDMETHOD.

  METHOD job_cloud_params.

    LOOP AT val INTO DATA(ls_param).
      ls_param-name = c_trim_upper( ls_param-name ).
      IF ls_param-name IS INITIAL.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = `job_submit: a row of t_param has no name`.
      ENDIF.
      LOOP AT ls_param-t_range ASSIGNING FIELD-SYMBOL(<ls_range>).
        IF <ls_range>-sign IS INITIAL.
          <ls_range>-sign = `I`.
        ENDIF.
        IF <ls_range>-option IS INITIAL.
          <ls_range>-option = `EQ`.
        ENDIF.
        IF strlen( <ls_range>-low ) > 255 OR strlen( <ls_range>-high ) > 255.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |job_submit: a value of parameter { ls_param-name } is longer than 255 characters|.
        ENDIF.
      ENDLOOP.
      INSERT ls_param INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD job_cloud_schedule.

    DATA lt_call  TYPE abap_parmbind_tab.
    DATA lr_line  TYPE REF TO data.
    DATA lr_range TYPE REF TO data.
    FIELD-SYMBOLS <lt_values> TYPE ANY TABLE.
    FIELD-SYMBOLS <ls_value>  TYPE any.
    FIELD-SYMBOLS <lt_range>  TYPE ANY TABLE.
    FIELD-SYMBOLS <ls_range>  TYPE any.
    FIELD-SYMBOLS <field>     TYPE any.

    DATA(lv_class) = `CL_APJ_RT_API`.
    DATA(lv_method) = `SCHEDULE_JOB`.
    DATA(ls_request) = request.

    TRY.
        INSERT VALUE #( name  = `IV_JOB_TEMPLATE_NAME`
                        kind  = cl_abap_objectdescr=>exporting
                        value = REF #( ls_request-template ) ) INTO TABLE lt_call.
        INSERT VALUE #( name  = `IV_JOB_TEXT`
                        kind  = cl_abap_objectdescr=>exporting
                        value = REF #( ls_request-job_text ) ) INTO TABLE lt_call.
        INSERT VALUE #( name  = `IS_START_INFO`
                        kind  = cl_abap_objectdescr=>exporting
                        value = REF #( ls_request-start ) ) INTO TABLE lt_call.
        IF ls_request-periodic = abap_true.
          INSERT VALUE #( name  = `IS_SCHEDULING_INFO`
                          kind  = cl_abap_objectdescr=>exporting
                          value = REF #( ls_request-scheduling ) ) INTO TABLE lt_call.
        ENDIF.

        IF ls_request-t_param IS NOT INITIAL.
          " the table of the API, filled row by row in its own types - a
          " select-option row of strings does not convert to one of CHAR 255
          DATA(lr_values) = sys_method_param( type_name = lv_class
                                              method    = lv_method
                                              parameter = `IT_JOB_PARAMETER_VALUE` ).
          ASSIGN lr_values->* TO <lt_values>.
          DATA(lo_line) = CAST cl_abap_tabledescr( cl_abap_typedescr=>describe_by_data( <lt_values> )
                              )->get_table_line_type( ).
          LOOP AT ls_request-t_param INTO DATA(ls_param).
            CREATE DATA lr_line TYPE HANDLE lo_line.
            ASSIGN lr_line->* TO <ls_value>.
            ASSIGN COMPONENT `NAME` OF STRUCTURE <ls_value> TO <field>.
            IF sy-subrc <> 0.
              RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
                EXPORTING
                  val = |{ lv_class }: a parameter value has no component NAME|.
            ENDIF.
            <field> = ls_param-name.
            ASSIGN COMPONENT `T_VALUE` OF STRUCTURE <ls_value> TO <lt_range>.
            IF sy-subrc <> 0.
              RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
                EXPORTING
                  val = |{ lv_class }: a parameter value has no component T_VALUE|.
            ENDIF.
            DATA(lo_range) = CAST cl_abap_tabledescr( cl_abap_typedescr=>describe_by_data( <lt_range> )
                                 )->get_table_line_type( ).
            LOOP AT ls_param-t_range INTO DATA(ls_range).
              CREATE DATA lr_range TYPE HANDLE lo_range.
              ASSIGN lr_range->* TO <ls_range>.
              MOVE-CORRESPONDING ls_range TO <ls_range>.
              INSERT <ls_range> INTO TABLE <lt_range>.
            ENDLOOP.
            INSERT <ls_value> INTO TABLE <lt_values>.
          ENDLOOP.
          INSERT VALUE #( name  = `IT_JOB_PARAMETER_VALUE`
                          kind  = cl_abap_objectdescr=>exporting
                          value = lr_values ) INTO TABLE lt_call.
        ENDIF.

        DATA(lr_name) = sys_method_param( type_name = lv_class
                                          method    = lv_method
                                          parameter = `EV_JOBNAME` ).
        DATA(lr_count) = sys_method_param( type_name = lv_class
                                           method    = lv_method
                                           parameter = `EV_JOBCOUNT` ).
        INSERT VALUE #( name  = `EV_JOBNAME`
                        kind  = cl_abap_objectdescr=>importing
                        value = lr_name ) INTO TABLE lt_call.
        INSERT VALUE #( name  = `EV_JOBCOUNT`
                        kind  = cl_abap_objectdescr=>importing
                        value = lr_count ) INTO TABLE lt_call.

        dyn_call( class_name = lv_class
                  name       = lv_method
                  t_param    = lt_call ).

        ASSIGN lr_name->* TO <field>.
        result-jobname = c_trim( CONV string( <field> ) ).
        ASSIGN lr_count->* TO <field>.
        result-jobcount = c_trim( CONV string( <field> ) ).

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
        RAISE EXCEPTION lx.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD job_status_is_final.

    DATA(lv_status) = c_trim( status ).
    IF lv_status IS INITIAL.
      RETURN.
    ENDIF.
    " case-sensitive: the application job framework has lower-case letters
    result = xsdbool( lv_status <> `P` AND lv_status <> `S` AND lv_status <> `Y`
                      AND lv_status <> `Z` AND lv_status <> `R` ).

  ENDMETHOD.

  METHOD job_cancel_action.

    CASE c_trim( status ).
      WHEN `R`.
        result = `ABORT`.
      WHEN `P` OR `S` OR `Y`.
        result = `DELETE`.
    ENDCASE.

  ENDMETHOD.

  METHOD job_cancel.

    DATA lv_jobname  TYPE c LENGTH 32.
    DATA lv_jobcount TYPE c LENGTH 8.
    DATA lv_fm       TYPE string.
    DATA lt_call     TYPE abap_parmbind_tab.

    lv_jobname  = c_trim( jobname ).
    lv_jobcount = c_trim( jobcount ).
    IF lv_jobname IS INITIAL OR lv_jobcount IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `job_cancel: no job name or no job count`.
    ENDIF.

    IF check_abap_cloud( ).
      TRY.
          INSERT VALUE #( name  = `IV_JOBNAME`
                          kind  = cl_abap_objectdescr=>exporting
                          value = REF #( lv_jobname ) ) INTO TABLE lt_call.
          INSERT VALUE #( name  = `IV_JOBCOUNT`
                          kind  = cl_abap_objectdescr=>exporting
                          value = REF #( lv_jobcount ) ) INTO TABLE lt_call.
          dyn_call( class_name = `CL_APJ_RT_API`
                    name       = `CANCEL_JOB`
                    t_param    = lt_call ).
        CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
          RAISE EXCEPTION lx.
        CATCH cx_root INTO DATA(x).
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = x.
      ENDTRY.
      RETURN.
    ENDIF.

    lv_jobname = to_upper( lv_jobname ).
    DATA(lv_status) = job_get_status( jobname  = lv_jobname
                                      jobcount = lv_jobcount ).
    IF lv_status IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |job_cancel: no job { lv_jobname } { lv_jobcount }|.
    ENDIF.
    CASE job_cancel_action( lv_status ).
      WHEN `ABORT`.
        lv_fm = `BP_JOB_ABORT`.
      WHEN `DELETE`.
        lv_fm = `BP_JOB_DELETE`.
      WHEN OTHERS.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |job_cancel: job { lv_jobname } { lv_jobcount } has status { lv_status } - nothing to cancel|.
    ENDCASE.

    TRY.
        CALL FUNCTION lv_fm
          EXPORTING
            jobcount      = lv_jobcount
            jobname       = lv_jobname
          EXCEPTIONS
            error_message = 1
            OTHERS        = 2.
        DATA(lv_subrc) = sy-subrc.
      CATCH cx_root INTO DATA(x_fm).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x_fm.
    ENDTRY.
    sys_fm_raise_subrc( function    = lv_fm
                        subrc       = lv_subrc
                        t_exception = VALUE #( ( name = `ERROR_MESSAGE` value = 1 )
                                               ( name = `OTHERS`        value = 2 ) ) ).

  ENDMETHOD.

  METHOD job_get_runtime_info.

    DATA lv_jobname  TYPE c LENGTH 32.
    DATA lv_jobcount TYPE c LENGTH 8.
    DATA lt_call     TYPE abap_parmbind_tab.
    FIELD-SYMBOLS <batch> TYPE any.
    FIELD-SYMBOLS <field> TYPE any.

    IF check_abap_cloud( ).
      TRY.
          DATA(lv_class) = `CL_APJ_RT_API`.
          DATA(lv_method) = `GET_JOB_RUNTIME_INFO`.
          DATA(lr_catalog) = sys_method_param( type_name = lv_class
                                               method    = lv_method
                                               parameter = `EV_CATALOG_NAME` ).
          DATA(lr_template) = sys_method_param( type_name = lv_class
                                                method    = lv_method
                                                parameter = `EV_TEMPLATE_NAME` ).
          DATA(lr_name) = sys_method_param( type_name = lv_class
                                            method    = lv_method
                                            parameter = `EV_JOBNAME` ).
          DATA(lr_count) = sys_method_param( type_name = lv_class
                                             method    = lv_method
                                             parameter = `EV_JOBCOUNT` ).
          INSERT VALUE #( name  = `EV_CATALOG_NAME`
                          kind  = cl_abap_objectdescr=>importing
                          value = lr_catalog ) INTO TABLE lt_call.
          INSERT VALUE #( name  = `EV_TEMPLATE_NAME`
                          kind  = cl_abap_objectdescr=>importing
                          value = lr_template ) INTO TABLE lt_call.
          INSERT VALUE #( name  = `EV_JOBNAME`
                          kind  = cl_abap_objectdescr=>importing
                          value = lr_name ) INTO TABLE lt_call.
          INSERT VALUE #( name  = `EV_JOBCOUNT`
                          kind  = cl_abap_objectdescr=>importing
                          value = lr_count ) INTO TABLE lt_call.
          dyn_call( class_name = lv_class
                    name       = lv_method
                    t_param    = lt_call ).
          ASSIGN lr_name->* TO <field>.
          result-jobname = c_trim( CONV string( <field> ) ).
          ASSIGN lr_count->* TO <field>.
          result-jobcount = c_trim( CONV string( <field> ) ).
          ASSIGN lr_catalog->* TO <field>.
          result-catalog = c_trim( CONV string( <field> ) ).
          ASSIGN lr_template->* TO <field>.
          result-template = c_trim( CONV string( <field> ) ).
        CATCH cx_root.
          " not in a job: the API raises
          CLEAR result.
      ENDTRY.
      RETURN.
    ENDIF.

    ASSIGN (`SY-BATCH`) TO <batch>.
    IF <batch> IS NOT ASSIGNED OR <batch> IS INITIAL.
      RETURN.
    ENDIF.
    TRY.
        DATA(lv_fm) = `GET_JOB_RUNTIME_INFO`.
        CALL FUNCTION lv_fm
          IMPORTING
            jobcount      = lv_jobcount
            jobname       = lv_jobname
          EXCEPTIONS
            error_message = 1
            OTHERS        = 2.
        IF sy-subrc = 0.
          result-jobname  = c_trim( CONV string( lv_jobname ) ).
          result-jobcount = c_trim( CONV string( lv_jobcount ) ).
        ENDIF.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD row_get_text.

    FIELD-SYMBOLS <field> TYPE any.

    DATA(lv_name) = to_upper( name ).
    ASSIGN COMPONENT lv_name OF STRUCTURE row TO <field>.
    IF sy-subrc = 0.
      result = c_trim( CONV string( <field> ) ).
    ENDIF.

  ENDMETHOD.

  METHOD db_select_ordered.

    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.

    DATA(lv_tab) = to_upper( c_trim( tabname ) ).
    DATA(lv_where) = CONV string( where ).
    DATA(lv_order) = CONV string( order_by ).

    result = rtti_create_tab_by_name( lv_tab ).
    ASSIGN result->* TO <tab>.
    IF <tab> IS NOT ASSIGNED.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |DB_TABLE_NOT_FOUND - no table or view { lv_tab }|.
    ENDIF.

    TRY.
        IF max_rows > 0.
          SELECT * FROM (lv_tab) WHERE (lv_where) ORDER BY (lv_order) INTO TABLE @<tab> UP TO @max_rows ROWS.
        ELSE.
          SELECT * FROM (lv_tab) WHERE (lv_where) ORDER BY (lv_order) INTO TABLE @<tab>.
        ENDIF.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD filter_sql_add_dates.

    result = where.
    IF date_from IS NOT INITIAL.
      DATA(lv_from) = |{ column } >= { filter_sql_quote( CONV string( date_from ) ) }|.
      result = COND #( WHEN result IS INITIAL THEN lv_from ELSE |( { result } ) AND { lv_from }| ).
    ENDIF.
    IF date_to IS NOT INITIAL.
      DATA(lv_to) = |{ column } <= { filter_sql_quote( CONV string( date_to ) ) }|.
      result = COND #( WHEN result IS INITIAL THEN lv_to ELSE |( { result } ) AND { lv_to }| ).
    ENDIF.

  ENDMETHOD.

  METHOD qrfc_map_queue.

    result-client  = row_get_text( row  = row
                                   name = `MANDT` ).
    result-qname   = row_get_text( row  = row
                                   name = `QNAME` ).
    result-dest    = row_get_text( row  = row
                                   name = `DEST` ).
    result-qstate  = row_get_text( row  = row
                                   name = `QSTATE` ).
    DATA(lv_qdeep) = row_get_text( row  = row
                                   name = `QDEEP` ).
    IF lv_qdeep IS NOT INITIAL AND lv_qdeep CO `0123456789`.
      result-qdeep = lv_qdeep.
    ENDIF.
    result-errmess = row_get_text( row  = row
                                   name = `ERRMESS` ).

  ENDMETHOD.

  METHOD qrfc_get_overview.

    FIELD-SYMBOLS <qview> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>   TYPE any.

    DATA(lv_qname) = c_trim( CONV string( qname ) ).
    IF lv_qname IS INITIAL.
      lv_qname = `*`.
    ENDIF.
    DATA(lv_client) = c_trim( CONV string( client ) ).
    DATA(lv_dest) = c_trim( CONV string( dest ) ).

    TRY.
        DATA(lv_function) = CONV string( function ).
        DATA(lt_interface) = sys_fm_get_interface( lv_function ).
        DATA(lt_param) = VALUE abap_func_parmbind_tab( ).

        sys_fm_param_set( EXPORTING function    = lv_function
                                    t_interface = lt_interface
                                    name        = `QNAME`
                                    value       = lv_qname
                          CHANGING  t_param     = lt_param ).
        IF lv_client IS NOT INITIAL.
          sys_fm_param_set( EXPORTING function    = lv_function
                                      t_interface = lt_interface
                                      name        = `CLIENT`
                                      value       = lv_client
                            CHANGING  t_param     = lt_param ).
        ENDIF.
        " the module selects by destination where it has the parameter;
        " the rows are compared below in any case
        IF lv_dest IS NOT INITIAL AND line_exists( lt_interface[ parameter = `DEST` ] ).
          sys_fm_param_set( EXPORTING function    = lv_function
                                      t_interface = lt_interface
                                      name        = `DEST`
                                      value       = lv_dest
                            CHANGING  t_param     = lt_param ).
        ENDIF.

        DATA(lr_qview) = sys_fm_param_ref( t_interface = lt_interface
                                           name        = `QVIEW` ).
        IF lr_qview IS NOT BOUND.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |{ lv_function }: no parameter QVIEW|.
        ENDIF.
        INSERT VALUE #( name  = `QVIEW`
                        kind  = abap_func_tables
                        value = lr_qview ) INTO TABLE lt_param.

        DATA(lt_exception) = VALUE abap_func_excpbind_tab( ( name = `ERROR_MESSAGE` value = 1 )
                                                            ( name = `OTHERS`        value = 2 ) ).
        sys_fm_raise_subrc( function    = lv_function
                            subrc       = sys_fm_call( function    = lv_function
                                                       t_param     = lt_param
                                                       t_exception = lt_exception )
                            t_exception = lt_exception ).

        " the row is read by name - a field a release does not have stays initial
        ASSIGN lr_qview->* TO <qview>.
        LOOP AT <qview> ASSIGNING <row>.
          DATA(ls_queue) = qrfc_map_queue( <row> ).
          IF lv_dest IS NOT INITIAL AND ls_queue-dest NP lv_dest.
            CONTINUE.
          ENDIF.
          INSERT ls_queue INTO TABLE result.
        ENDLOOP.

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
        RAISE EXCEPTION lx.
      CATCH cx_root INTO DATA(x).
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD qrfc_in_get_overview.

    x_raise_on_cloud( `qrfc_in_get_overview` ).

    result = qrfc_get_overview( function = `TRFC_QIN_OVERVIEW`
                                qname    = qname
                                client   = client ).

  ENDMETHOD.

  METHOD qrfc_out_get_overview.

    x_raise_on_cloud( `qrfc_out_get_overview` ).

    result = qrfc_get_overview( function = `TRFC_QOUT_OVERVIEW`
                                qname    = qname
                                dest     = dest
                                client   = client ).

  ENDMETHOD.

  METHOD trfc_map_row.

    result-tid        = |{ row_get_text( row  = row
                                         name = `ARFCIPID` ) }{ row_get_text( row  = row
                                                                               name = `ARFCPID` ) }{
                          row_get_text( row  = row
                                        name = `ARFCTIME` ) }{ row_get_text( row  = row
                                                                              name = `ARFCTIDCNT` ) }|.
    result-luw_count  = row_get_text( row  = row
                                      name = `ARFCLUWCNT` ).
    result-dest       = row_get_text( row  = row
                                      name = `ARFCDEST` ).
    result-function   = row_get_text( row  = row
                                      name = `ARFCFNAM` ).
    result-status     = row_get_text( row  = row
                                      name = `ARFCSTATE` ).
    result-error_text = row_get_text( row  = row
                                      name = `ARFCMSG` ).
    result-user       = row_get_text( row  = row
                                      name = `ARFCUSER` ).
    result-date       = row_get_text( row  = row
                                      name = `ARFCDATUM` ).
    result-time       = row_get_text( row  = row
                                      name = `ARFCUZEIT` ).
    DATA(lv_retries) = row_get_text( row  = row
                                     name = `ARFCRETRYS` ).
    IF lv_retries IS NOT INITIAL AND lv_retries CO `0123456789`.
      result-retries = lv_retries.
    ENDIF.
    result-tcode      = row_get_text( row  = row
                                      name = `ARFCTCODE` ).
    result-host       = row_get_text( row  = row
                                      name = `ARFCRHOST` ).

  ENDMETHOD.

  METHOD trfc_search.

    DATA lt_filter TYPE ty_t_filter_multi.
    FIELD-SYMBOLS <rows> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>  TYPE any.

    x_raise_on_cloud( `trfc_search` ).

    INSERT VALUE #( name    = `ARFCDEST`
                    t_range = t_dest ) INTO TABLE lt_filter.
    INSERT VALUE #( name    = `ARFCFNAM`
                    t_range = t_function ) INTO TABLE lt_filter.
    INSERT VALUE #( name    = `ARFCSTATE`
                    t_range = t_status ) INTO TABLE lt_filter.
    INSERT VALUE #( name    = `ARFCUSER`
                    t_range = t_user ) INTO TABLE lt_filter.
    DATA(lv_where) = filter_sql_add_dates( where     = filter_get_sql_where( lt_filter )
                                           column    = `ARFCDATUM`
                                           date_from = date_from
                                           date_to   = date_to ).

    DATA(lr_rows) = db_select_ordered(
        tabname  = `ARFCSSTATE`
        where    = lv_where
        order_by = `ARFCDATUM DESCENDING, ARFCUZEIT DESCENDING, ARFCIPID, ARFCPID, ARFCTIME, ARFCTIDCNT, ARFCDEST, ARFCLUWCNT`
        max_rows = max_rows ).
    ASSIGN lr_rows->* TO <rows>.
    LOOP AT <rows> ASSIGNING <row>.
      INSERT trfc_map_row( <row> ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD idoc_docnum_in.

    result = c_trim( val ).
    IF result IS NOT INITIAL AND result CO `0123456789` AND strlen( result ) < 16.
      result = |{ repeat( val = `0`
                          occ = 16 - strlen( result ) ) }{ result }|.
    ENDIF.

  ENDMETHOD.

  METHOD idoc_status_text.

    result = c_trim( text ).
    IF result IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lt_value) = VALUE string_table( ( c_trim( v1 ) ) ( c_trim( v2 ) ) ( c_trim( v3 ) ) ( c_trim( v4 ) ) ).
    " by number first, so that a value holding `&` is not read again
    DATA(lv_out) = ``.
    DATA(lv_next) = 1.
    DATA(lv_length) = strlen( result ).
    DATA(lv_offset) = 0.
    WHILE lv_offset < lv_length.
      DATA(lv_char) = result+lv_offset(1).
      lv_offset = lv_offset + 1.
      IF lv_char <> `&`.
        lv_out = lv_out && lv_char.
        CONTINUE.
      ENDIF.
      DATA(lv_index) = lv_next.
      IF lv_offset < lv_length.
        DATA(lv_digit) = result+lv_offset(1).
        IF lv_digit CO `1234`.
          lv_index = lv_digit.
          lv_offset = lv_offset + 1.
        ELSE.
          lv_next = lv_next + 1.
        ENDIF.
      ELSE.
        lv_next = lv_next + 1.
      ENDIF.
      IF lv_index <= 4.
        lv_out = lv_out && lt_value[ lv_index ].
      ENDIF.
    ENDWHILE.
    result = c_trim( lv_out ).

  ENDMETHOD.

  METHOD idoc_map_row.

    result-docnum           = row_get_text( row  = row
                                            name = `DOCNUM` ).
    result-status           = row_get_text( row  = row
                                            name = `STATUS` ).
    result-direction        = row_get_text( row  = row
                                            name = `DIRECT` ).
    result-message_type     = row_get_text( row  = row
                                            name = `MESTYP` ).
    result-basic_type       = row_get_text( row  = row
                                            name = `IDOCTP` ).
    result-extension        = row_get_text( row  = row
                                            name = `CIMTYP` ).
    result-sender_port      = row_get_text( row  = row
                                            name = `SNDPOR` ).
    result-sender_type      = row_get_text( row  = row
                                            name = `SNDPRT` ).
    result-sender_partner   = row_get_text( row  = row
                                            name = `SNDPRN` ).
    result-receiver_port    = row_get_text( row  = row
                                            name = `RCVPOR` ).
    result-receiver_type    = row_get_text( row  = row
                                            name = `RCVPRT` ).
    result-receiver_partner = row_get_text( row  = row
                                            name = `RCVPRN` ).
    result-created_date     = row_get_text( row  = row
                                            name = `CREDAT` ).
    result-created_time     = row_get_text( row  = row
                                            name = `CRETIM` ).
    result-changed_date     = row_get_text( row  = row
                                            name = `UPDDAT` ).
    result-changed_time     = row_get_text( row  = row
                                            name = `UPDTIM` ).

  ENDMETHOD.

  METHOD idoc_search.

    DATA lt_filter TYPE ty_t_filter_multi.
    FIELD-SYMBOLS <rows> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>  TYPE any.

    x_raise_on_cloud( `idoc_search` ).

    " DOCNUM is NUMC 16: a number is compared with its leading zeros
    DATA(lt_docnum) = t_docnum.
    LOOP AT lt_docnum ASSIGNING FIELD-SYMBOL(<ls_docnum>).
      <ls_docnum>-low  = idoc_docnum_in( <ls_docnum>-low ).
      <ls_docnum>-high = idoc_docnum_in( <ls_docnum>-high ).
    ENDLOOP.

    INSERT VALUE #( name    = `DOCNUM`
                    t_range = lt_docnum ) INTO TABLE lt_filter.
    INSERT VALUE #( name    = `STATUS`
                    t_range = t_status ) INTO TABLE lt_filter.
    INSERT VALUE #( name    = `DIRECT`
                    t_range = t_direction ) INTO TABLE lt_filter.
    INSERT VALUE #( name    = `MESTYP`
                    t_range = t_message_type ) INTO TABLE lt_filter.
    INSERT VALUE #( name    = `IDOCTP`
                    t_range = t_basic_type ) INTO TABLE lt_filter.
    DATA(lv_where) = filter_get_sql_where( lt_filter ).

    " the partner on either side
    IF t_partner IS NOT INITIAL.
      DATA(lv_sender) = filter_get_sql_where( VALUE #( ( name    = `SNDPRN`
                                                         t_range = t_partner ) ) ).
      DATA(lv_receiver) = filter_get_sql_where( VALUE #( ( name    = `RCVPRN`
                                                           t_range = t_partner ) ) ).
      IF lv_sender IS NOT INITIAL AND lv_receiver IS NOT INITIAL.
        DATA(lv_partner) = |( ( { lv_sender } ) OR ( { lv_receiver } ) )|.
        lv_where = COND #( WHEN lv_where IS INITIAL THEN lv_partner ELSE |( { lv_where } ) AND { lv_partner }| ).
      ENDIF.
    ENDIF.

    lv_where = filter_sql_add_dates( where     = lv_where
                                     column    = `CREDAT`
                                     date_from = date_from
                                     date_to   = date_to ).

    DATA(lr_rows) = db_select_ordered( tabname  = `EDIDC`
                                       where    = lv_where
                                       order_by = `CREDAT DESCENDING, CRETIM DESCENDING, DOCNUM DESCENDING`
                                       max_rows = max_rows ).
    ASSIGN lr_rows->* TO <rows>.
    LOOP AT <rows> ASSIGNING <row>.
      INSERT idoc_map_row( <row> ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD idoc_map_status.

    result-counter = row_get_text( row  = row
                                   name = `COUNTR` ).
    result-date    = row_get_text( row  = row
                                   name = `LOGDAT` ).
    result-time    = row_get_text( row  = row
                                   name = `LOGTIM` ).
    result-status  = row_get_text( row  = row
                                   name = `STATUS` ).
    result-msgtype = row_get_text( row  = row
                                   name = `STATYP` ).
    result-msgid   = row_get_text( row  = row
                                   name = `STAMID` ).
    result-msgno   = row_get_text( row  = row
                                   name = `STAMNO` ).
    result-user    = row_get_text( row  = row
                                   name = `UNAME` ).
    result-program = row_get_text( row  = row
                                   name = `REPID` ).
    result-segment = row_get_text( row  = row
                                   name = `SEGNUM` ).
    result-field   = row_get_text( row  = row
                                   name = `SEGFLD` ).
    " the text of a record without a message id; idoc_get_status puts the
    " T100 message in its place where there is one
    result-text    = idoc_status_text( text = row_get_text( row  = row
                                                            name = `STATXT` )
                                       v1   = row_get_text( row  = row
                                                            name = `STAPA1` )
                                       v2   = row_get_text( row  = row
                                                            name = `STAPA2` )
                                       v3   = row_get_text( row  = row
                                                            name = `STAPA3` )
                                       v4   = row_get_text( row  = row
                                                            name = `STAPA4` ) ).

  ENDMETHOD.

  METHOD idoc_get_status.

    TYPES:
      BEGIN OF ty_s_teds2,
        status TYPE c LENGTH 2,
        descrp TYPE c LENGTH 70,
      END OF ty_s_teds2.
    DATA lt_teds2 TYPE STANDARD TABLE OF ty_s_teds2 WITH EMPTY KEY.
    FIELD-SYMBOLS <rows> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>  TYPE any.

    x_raise_on_cloud( `idoc_get_status` ).

    DATA(lv_docnum) = idoc_docnum_in( docnum ).
    IF lv_docnum IS INITIAL.
      RETURN.
    ENDIF.

    DATA(lr_rows) = db_select_ordered( tabname  = `EDIDS`
                                       where    = |DOCNUM = { filter_sql_quote( lv_docnum ) }|
                                       order_by = `LOGDAT, LOGTIM, COUNTR`
                                       max_rows = 0 ).
    ASSIGN lr_rows->* TO <rows>.
    IF <rows> IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        DATA(lv_tab) = `TEDS2`.
        DATA(lv_langu) = context_get_sy( )-langu.
        SELECT status, descrp FROM (lv_tab) WHERE langua = @lv_langu
          ORDER BY status
          INTO CORRESPONDING FIELDS OF TABLE @lt_teds2.
      CATCH cx_root.
        CLEAR lt_teds2.
    ENDTRY.

    FIELD-SYMBOLS <ls_teds2> LIKE LINE OF lt_teds2.
    LOOP AT <rows> ASSIGNING <row>.
      DATA(ls_status) = idoc_map_status( <row> ).
      UNASSIGN <ls_teds2>.
      ASSIGN lt_teds2[ status = ls_status-status ] TO <ls_teds2>.
      IF <ls_teds2> IS ASSIGNED.
        ls_status-status_text = c_trim( CONV string( <ls_teds2>-descrp ) ).
      ENDIF.
      IF ls_status-msgid IS NOT INITIAL.
        TRY.
            DATA(lv_text) = text_get( msgid = ls_status-msgid
                                      msgno = ls_status-msgno
                                      v1    = row_get_text( row  = <row>
                                                            name = `STAPA1` )
                                      v2    = row_get_text( row  = <row>
                                                            name = `STAPA2` )
                                      v3    = row_get_text( row  = <row>
                                                            name = `STAPA3` )
                                      v4    = row_get_text( row  = <row>
                                                            name = `STAPA4` ) ).
            IF lv_text IS NOT INITIAL.
              ls_status-text = lv_text.
            ENDIF.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
      ENDIF.
      INSERT ls_status INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD dump_parse_flist.

    DATA(lv_list) = CONV string( val ).
    DATA(lv_length) = strlen( lv_list ).
    DATA(lv_offset) = 0.

    WHILE lv_offset + 5 <= lv_length.
      DATA(lv_id) = lv_list+lv_offset(2).
      lv_offset = lv_offset + 2.
      DATA(lv_digits) = lv_list+lv_offset(3).
      lv_offset = lv_offset + 3.
      IF lv_id CO ` ` OR lv_digits CN `0123456789`.
        EXIT.
      ENDIF.
      DATA(lv_count) = CONV i( lv_digits ).
      IF lv_offset + lv_count > lv_length.
        " the last value: trailing blanks are not stored
        lv_count = lv_length - lv_offset.
      ENDIF.
      INSERT VALUE #( n = lv_id
                      v = c_trim( substring( val = lv_list
                                             off = lv_offset
                                             len = lv_count ) ) ) INTO TABLE result.
      lv_offset = lv_offset + lv_count.
    ENDWHILE.

  ENDMETHOD.

  METHOD dump_map_row.

    result-date   = row_get_text( row  = row
                                  name = `DATUM` ).
    result-time   = row_get_text( row  = row
                                  name = `UZEIT` ).
    result-host   = row_get_text( row  = row
                                  name = `AHOST` ).
    result-user   = row_get_text( row  = row
                                  name = `UNAME` ).
    result-client = row_get_text( row  = row
                                  name = `MANDT` ).
    result-modno  = row_get_text( row  = row
                                  name = `MODNO` ).

    FIELD-SYMBOLS <flist> TYPE any.
    ASSIGN COMPONENT `FLIST` OF STRUCTURE row TO <flist>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    LOOP AT dump_parse_flist( <flist> ) INTO DATA(ls_field).
      CASE ls_field-n.
        WHEN `FC`.
          result-runtime_error = ls_field-v.
        WHEN `AP`.
          result-program = ls_field-v.
      ENDCASE.
    ENDLOOP.

  ENDMETHOD.

  METHOD dump_search.

    DATA lt_filter TYPE ty_t_filter_multi.
    FIELD-SYMBOLS <rows> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <row>  TYPE any.

    x_raise_on_cloud( `dump_search` ).

    DATA(lv_from) = date_from.
    DATA(lv_to) = date_to.
    IF lv_from IS INITIAL AND lv_to IS INITIAL.
      lv_from = context_get_sy( )-datum.
      lv_to = lv_from.
    ENDIF.

    INSERT VALUE #( name    = `UNAME`
                    t_range = t_user ) INTO TABLE lt_filter.
    DATA(lv_where) = filter_get_sql_where( lt_filter ).
    " the first row of a dump carries the fields of the list
    DATA(lv_first) = |SEQNO = '000'|.
    lv_where = COND #( WHEN lv_where IS INITIAL THEN lv_first ELSE |( { lv_where } ) AND { lv_first }| ).
    lv_where = filter_sql_add_dates( where     = lv_where
                                     column    = `DATUM`
                                     date_from = lv_from
                                     date_to   = lv_to ).

    DATA(lr_rows) = db_select_ordered( tabname  = `SNAP`
                                       where    = lv_where
                                       order_by = `DATUM DESCENDING, UZEIT DESCENDING, AHOST, UNAME, MANDT, MODNO`
                                       max_rows = max_rows ).
    ASSIGN lr_rows->* TO <rows>.
    LOOP AT <rows> ASSIGNING <row>.
      INSERT dump_map_row( <row> ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD wf_workitem_id.

    result = c_trim( val ).
    IF result IS INITIAL OR result CN `0123456789` OR strlen( result ) > 12.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ method }: { result } is no work item id|.
    ENDIF.
    IF strlen( result ) < 12.
      result = |{ repeat( val = `0`
                          occ = 12 - strlen( result ) ) }{ result }|.
    ENDIF.
    IF result CO `0`.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ method }: { result } is no work item id|.
    ENDIF.

  ENDMETHOD.

  METHOD wf_message_text.

    DATA(lv_all) = ``.
    LOOP AT t_lines ASSIGNING FIELD-SYMBOL(<row>).
      DATA(lv_line) = row_get_text( row  = <row>
                                    name = `LINE` ).
      IF lv_line IS INITIAL.
        CONTINUE.
      ENDIF.
      lv_all = COND #( WHEN lv_all IS INITIAL THEN lv_line ELSE |{ lv_all }; { lv_line }| ).
      DATA(lv_type) = row_get_text( row  = <row>
                                    name = `MSG_TYPE` ).
      IF lv_type = `E` OR lv_type = `A` OR lv_type = `X`.
        result = COND #( WHEN result IS INITIAL THEN lv_line ELSE |{ result }; { lv_line }| ).
      ENDIF.
    ENDLOOP.
    IF result IS INITIAL.
      result = lv_all.
    ENDIF.

  ENDMETHOD.

  METHOD wf_commit_param.

    INSERT VALUE #( n = `DO_COMMIT`
                    v = COND #( WHEN with_commit = abap_true THEN `X` ELSE ` ` ) ) INTO TABLE result.

  ENDMETHOD.

  METHOD wf_call.

    DATA lr_line TYPE REF TO data.
    FIELD-SYMBOLS <container> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>      TYPE any.
    FIELD-SYMBOLS <field>     TYPE any.
    FIELD-SYMBOLS <lines>     TYPE ANY TABLE.

    TRY.
        DATA(lv_function) = CONV string( function ).
        DATA(lt_interface) = sys_fm_get_interface( lv_function ).
        DATA(lt_param) = VALUE abap_func_parmbind_tab( ).

        IF workitem_id IS NOT INITIAL.
          sys_fm_param_set( EXPORTING function    = lv_function
                                      t_interface = lt_interface
                                      name        = `WORKITEM_ID`
                                      value       = workitem_id
                            CHANGING  t_param     = lt_param ).
        ENDIF.
        LOOP AT t_value INTO DATA(ls_value).
          sys_fm_param_set( EXPORTING function    = lv_function
                                      t_interface = lt_interface
                                      name        = ls_value-n
                                      value       = ls_value-v
                            CHANGING  t_param     = lt_param ).
        ENDLOOP.
        LOOP AT t_optional INTO ls_value.
          IF line_exists( lt_interface[ parameter = ls_value-n ] ).
            sys_fm_param_set( EXPORTING function    = lv_function
                                        t_interface = lt_interface
                                        name        = ls_value-n
                                        value       = ls_value-v
                              CHANGING  t_param     = lt_param ).
          ENDIF.
        ENDLOOP.

        IF t_container IS NOT INITIAL.
          DATA(lr_container) = sys_fm_param_ref( t_interface = lt_interface
                                                 name        = `SIMPLE_CONTAINER` ).
          IF lr_container IS NOT BOUND.
            RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
              EXPORTING
                val = |{ lv_function }: no parameter SIMPLE_CONTAINER|.
          ENDIF.
          ASSIGN lr_container->* TO <container>.
          LOOP AT t_container INTO DATA(ls_element).
            CREATE DATA lr_line LIKE LINE OF <container>.
            ASSIGN lr_line->* TO <line>.
            ASSIGN COMPONENT `ELEMENT` OF STRUCTURE <line> TO <field>.
            IF sy-subrc <> 0.
              RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
                EXPORTING
                  val = |{ lv_function }: SIMPLE_CONTAINER has no component ELEMENT|.
            ENDIF.
            <field> = c_trim_upper( ls_element-n ).
            ASSIGN COMPONENT `VALUE` OF STRUCTURE <line> TO <field>.
            IF sy-subrc <> 0.
              RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
                EXPORTING
                  val = |{ lv_function }: SIMPLE_CONTAINER has no component VALUE|.
            ENDIF.
            <field> = ls_element-v.
            INSERT <line> INTO TABLE <container>.
          ENDLOOP.
          INSERT VALUE #( name  = `SIMPLE_CONTAINER`
                          kind  = abap_func_tables
                          value = lr_container ) INTO TABLE lt_param.
        ENDIF.

        " what comes back: the return code, the messages and what the
        " caller asks for
        DATA(lt_out) = t_out.
        INSERT `RETURN_CODE` INTO TABLE lt_out.
        INSERT `MESSAGE_LINES` INTO TABLE lt_out.
        LOOP AT lt_out INTO DATA(lv_out).
          IF line_exists( lt_param[ name = lv_out ] ).
            CONTINUE.
          ENDIF.
          LOOP AT lt_interface INTO DATA(ls_interface) WHERE parameter = lv_out AND paramclass <> `X`.
            INSERT VALUE #( name  = lv_out
                            kind  = COND #( WHEN ls_interface-paramclass = `T` THEN abap_func_tables
                                            ELSE abap_func_importing )
                            value = sys_fm_create_param( ls_interface ) ) INTO TABLE lt_param.
            EXIT.
          ENDLOOP.
        ENDLOOP.

        DATA(lt_exception) = VALUE abap_func_excpbind_tab( ( name = `ERROR_MESSAGE` value = 1 )
                                                            ( name = `OTHERS`        value = 2 ) ).
        sys_fm_raise_subrc( function    = lv_function
                            subrc       = sys_fm_call( function    = lv_function
                                                       t_param     = lt_param
                                                       t_exception = lt_exception )
                            t_exception = lt_exception ).

        DATA(lv_return_code) = 0.
        ASSIGN lt_param[ name = `RETURN_CODE` ] TO FIELD-SYMBOL(<ls_code>).
        IF <ls_code> IS ASSIGNED.
          ASSIGN <ls_code>-value->* TO <field>.
          lv_return_code = <field>.
        ENDIF.
        IF lv_return_code <> 0.
          IF no_raise = abap_true.
            RETURN.
          ENDIF.
          DATA(lv_text) = ``.
          ASSIGN lt_param[ name = `MESSAGE_LINES` ] TO FIELD-SYMBOL(<ls_lines>).
          IF <ls_lines> IS ASSIGNED.
            ASSIGN <ls_lines>-value->* TO <lines>.
            lv_text = wf_message_text( <lines> ).
          ENDIF.
          IF lv_text IS INITIAL.
            lv_text = |return code { lv_return_code }|.
          ENDIF.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = |{ lv_function }: { lv_text }|.
        ENDIF.

        result = lt_param.

      CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
        IF no_raise = abap_true.
          CLEAR result.
          RETURN.
        ENDIF.
        RAISE EXCEPTION lx.
      CATCH cx_root INTO DATA(x).
        IF no_raise = abap_true.
          CLEAR result.
          RETURN.
        ENDIF.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD wf_map_item.

    result-workitem_id  = row_get_text( row  = row
                                        name = `WI_ID` ).
    result-task_id      = row_get_text( row  = row
                                        name = `WI_RH_TASK` ).
    result-text         = row_get_text( row  = row
                                        name = `WI_TEXT` ).
    result-status       = row_get_text( row  = row
                                        name = `WI_STAT` ).
    result-priority     = row_get_text( row  = row
                                        name = `WI_PRIO` ).
    result-created_date = row_get_text( row  = row
                                        name = `WI_CD` ).
    result-created_time = row_get_text( row  = row
                                        name = `WI_CT` ).
    result-due_date     = row_get_text( row  = row
                                        name = `WI_LED` ).
    result-due_time     = row_get_text( row  = row
                                        name = `WI_LET` ).
    result-creator      = row_get_text( row  = row
                                        name = `WI_CREATOR` ).
    result-forwarded_by = row_get_text( row  = row
                                        name = `WI_FORW_BY` ).
    result-is_decision  = xsdbool( result-task_id = `TS00008267` ).

  ENDMETHOD.

  METHOD wf_get_worklist.

    FIELD-SYMBOLS <worklist> TYPE ANY TABLE.
    FIELD-SYMBOLS <row>      TYPE any.

    x_raise_on_cloud( `wf_get_worklist` ).

    DATA(lv_user) = c_trim_upper( user ).
    DATA(lt_optional) = VALUE ty_t_name_value( ).
    IF lv_user IS NOT INITIAL.
      INSERT VALUE #( n = `USER`
                      v = lv_user ) INTO TABLE lt_optional.
    ENDIF.

    DATA(lt_param) = wf_call( function   = `SAP_WAPI_CREATE_WORKLIST`
                              t_value    = lt_optional
                              t_out      = VALUE #( ( `WORKLIST` ) ) ).
    ASSIGN lt_param[ name = `WORKLIST` ] TO FIELD-SYMBOL(<ls_worklist>).
    IF <ls_worklist> IS NOT ASSIGNED.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `SAP_WAPI_CREATE_WORKLIST: no parameter WORKLIST`.
    ENDIF.
    ASSIGN <ls_worklist>-value->* TO <worklist>.

    LOOP AT <worklist> ASSIGNING <row>.
      DATA(ls_item) = wf_map_item( <row> ).
      IF only_open = abap_true AND ls_item-status <> `READY` AND ls_item-status <> `SELECTED`
          AND ls_item-status <> `STARTED`.
        CONTINUE.
      ENDIF.
      IF t_task IS NOT INITIAL AND ls_item-task_id NOT IN t_task.
        CONTINUE.
      ENDIF.
      INSERT ls_item INTO TABLE result.
    ENDLOOP.

    SORT result BY created_date DESCENDING created_time DESCENDING workitem_id DESCENDING.
    IF max_rows > 0 AND lines( result ) > max_rows.
      DELETE result FROM max_rows + 1.
    ENDIF.

  ENDMETHOD.

  METHOD wf_get_detail.

    FIELD-SYMBOLS <rows>  TYPE ANY TABLE.
    FIELD-SYMBOLS <row>   TYPE any.
    FIELD-SYMBOLS <field> TYPE any.

    x_raise_on_cloud( `wf_get_detail` ).

    DATA(lv_id) = wf_workitem_id( val    = workitem_id
                                  method = `wf_get_detail` ).
    result-workitem_id = lv_id.

    " the description
    DATA(lt_param) = wf_call( function    = `SAP_WAPI_WORKITEM_DESCRIPTION`
                              workitem_id = lv_id
                              t_out       = VALUE #( ( `TEXT_LINES` ) )
                              no_raise    = abap_true ).
    ASSIGN lt_param[ name = `TEXT_LINES` ] TO FIELD-SYMBOL(<ls_param>).
    IF <ls_param> IS ASSIGNED.
      ASSIGN <ls_param>-value->* TO <rows>.
      DATA(lv_first) = abap_true.
      LOOP AT <rows> ASSIGNING <row>.
        DATA(lv_line) = row_get_text( row  = <row>
                                      name = `TEXTLINE` ).
        IF lv_first = abap_true.
          result-description = lv_line.
          lv_first = abap_false.
        ELSE.
          result-description = |{ result-description }\n{ lv_line }|.
        ENDIF.
      ENDLOOP.
    ENDIF.

    " the container
    lt_param = wf_call( function    = `SAP_WAPI_READ_CONTAINER`
                        workitem_id = lv_id
                        t_out       = VALUE #( ( `SIMPLE_CONTAINER` ) )
                        no_raise    = abap_true ).
    UNASSIGN <ls_param>.
    ASSIGN lt_param[ name = `SIMPLE_CONTAINER` ] TO <ls_param>.
    IF <ls_param> IS ASSIGNED.
      ASSIGN <ls_param>-value->* TO <rows>.
      LOOP AT <rows> ASSIGNING <row>.
        INSERT VALUE #( n = row_get_text( row  = <row>
                                          name = `ELEMENT` )
                        v = row_get_text( row  = <row>
                                          name = `VALUE` ) ) INTO TABLE result-t_container.
      ENDLOOP.
    ENDIF.

    " the attached objects: by category, type and key where the module
    " hands them out that way
    lt_param = wf_call( function    = `SAP_WAPI_GET_OBJECTS`
                        workitem_id = lv_id
                        t_out       = VALUE #( ( `OBJECTS_2` ) ( `OBJECTS` ) )
                        no_raise    = abap_true ).
    UNASSIGN <ls_param>.
    ASSIGN lt_param[ name = `OBJECTS_2` ] TO <ls_param>.
    IF <ls_param> IS ASSIGNED.
      ASSIGN <ls_param>-value->* TO <rows>.
      LOOP AT <rows> ASSIGNING <row>.
        INSERT VALUE #( category = row_get_text( row  = <row>
                                                 name = `CATID` )
                        type     = row_get_text( row  = <row>
                                                 name = `TYPEID` )
                        key      = row_get_text( row  = <row>
                                                 name = `INSTID` ) ) INTO TABLE result-t_object.
      ENDLOOP.
    ELSE.
      UNASSIGN <ls_param>.
      ASSIGN lt_param[ name = `OBJECTS` ] TO <ls_param>.
      IF <ls_param> IS ASSIGNED.
        ASSIGN <ls_param>-value->* TO <rows>.
        LOOP AT <rows> ASSIGNING <row>.
          INSERT VALUE #( category = `BO`
                          key      = row_get_text( row  = <row>
                                                   name = `OBJECT_ID` ) ) INTO TABLE result-t_object.
        ENDLOOP.
      ENDIF.
    ENDIF.

    " a user decision: its title and alternatives
    lt_param = wf_call( function    = `SAP_WAPI_DECISION_READ`
                        workitem_id = lv_id
                        t_out       = VALUE #( ( `DECISION_TITLE` ) ( `ALTERNATIVES` ) )
                        no_raise    = abap_true ).
    UNASSIGN <ls_param>.
    ASSIGN lt_param[ name = `ALTERNATIVES` ] TO <ls_param>.
    IF <ls_param> IS ASSIGNED.
      ASSIGN <ls_param>-value->* TO <rows>.
      LOOP AT <rows> ASSIGNING <row>.
        INSERT VALUE #( key  = row_get_text( row  = <row>
                                             name = `ALTKEY` )
                        text = row_get_text( row  = <row>
                                             name = `ALTTEXT` ) ) INTO TABLE result-t_alternative.
      ENDLOOP.
    ENDIF.
    result-is_decision = xsdbool( result-t_alternative IS NOT INITIAL ).
    UNASSIGN <ls_param>.
    ASSIGN lt_param[ name = `DECISION_TITLE` ] TO <ls_param>.
    IF <ls_param> IS ASSIGNED AND result-is_decision = abap_true.
      ASSIGN <ls_param>-value->* TO <field>.
      result-decision_title = c_trim( CONV string( <field> ) ).
    ENDIF.

  ENDMETHOD.

  METHOD wf_decide.

    FIELD-SYMBOLS <header> TYPE any.
    FIELD-SYMBOLS <field>  TYPE any.

    x_raise_on_cloud( `wf_decide` ).

    DATA(lv_id) = wf_workitem_id( val    = workitem_id
                                  method = `wf_decide` ).
    DATA(lv_key) = c_trim( decision_key ).
    IF lv_key IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `wf_decide: no decision key`.
    ENDIF.

    DATA(lv_note) = CONV string( note ).
    IF c_trim( lv_note ) IS NOT INITIAL.
      " the note as a text attachment of the work item
      TRY.
          DATA(lv_function) = `SAP_WAPI_ATTACHMENT_ADD`.
          DATA(lt_interface) = sys_fm_get_interface( lv_function ).
          DATA(lt_param) = VALUE abap_func_parmbind_tab( ).
          sys_fm_param_set( EXPORTING function    = lv_function
                                      t_interface = lt_interface
                                      name        = `WORKITEM_ID`
                                      value       = lv_id
                            CHANGING  t_param     = lt_param ).
          sys_fm_param_set( EXPORTING function    = lv_function
                                      t_interface = lt_interface
                                      name        = `DO_COMMIT`
                                      value       = COND string( WHEN with_commit = abap_true THEN `X` ELSE ` ` )
                            CHANGING  t_param     = lt_param ).
          DATA(lr_header) = sys_fm_param_ref( t_interface = lt_interface
                                              name        = `ATT_HEADER` ).
          DATA(lr_text) = sys_fm_param_ref( t_interface = lt_interface
                                            name        = `ATT_TXT` ).
          IF lr_header IS NOT BOUND OR lr_text IS NOT BOUND.
            RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
              EXPORTING
                val = |{ lv_function }: no parameter ATT_HEADER or ATT_TXT|.
          ENDIF.
          ASSIGN lr_header->* TO <header>.
          ASSIGN COMPONENT `FILE_TYPE` OF STRUCTURE <header> TO <field>.
          IF sy-subrc = 0.
            <field> = `T`.
          ENDIF.
          ASSIGN COMPONENT `FILE_NAME` OF STRUCTURE <header> TO <field>.
          IF sy-subrc = 0.
            <field> = `Note`.
          ENDIF.
          ASSIGN COMPONENT `FILE_EXTENSION` OF STRUCTURE <header> TO <field>.
          IF sy-subrc = 0.
            <field> = `TXT`.
          ENDIF.
          ASSIGN COMPONENT `LANGUAGE` OF STRUCTURE <header> TO <field>.
          IF sy-subrc = 0.
            <field> = context_get_sy( )-langu.
          ENDIF.
          ASSIGN lr_text->* TO <field>.
          <field> = lv_note.
          INSERT VALUE #( name  = `ATT_HEADER`
                          kind  = abap_func_exporting
                          value = lr_header ) INTO TABLE lt_param.
          INSERT VALUE #( name  = `ATT_TXT`
                          kind  = abap_func_exporting
                          value = lr_text ) INTO TABLE lt_param.
          DATA(lr_code) = sys_fm_param_ref( t_interface = lt_interface
                                            name        = `RETURN_CODE` ).
          IF lr_code IS BOUND.
            INSERT VALUE #( name  = `RETURN_CODE`
                            kind  = abap_func_importing
                            value = lr_code ) INTO TABLE lt_param.
          ENDIF.
          DATA(lt_exception) = VALUE abap_func_excpbind_tab( ( name = `ERROR_MESSAGE` value = 1 )
                                                              ( name = `OTHERS`        value = 2 ) ).
          sys_fm_raise_subrc( function    = lv_function
                              subrc       = sys_fm_call( function    = lv_function
                                                         t_param     = lt_param
                                                         t_exception = lt_exception )
                              t_exception = lt_exception ).
          IF lr_code IS BOUND.
            ASSIGN lr_code->* TO <field>.
            IF <field> <> 0.
              RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
                EXPORTING
                  val = |{ lv_function }: the note could not be attached (return code { <field> })|.
            ENDIF.
          ENDIF.
        CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
          RAISE EXCEPTION lx.
        CATCH cx_root INTO DATA(x).
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = x.
      ENDTRY.
    ENDIF.

    wf_call( function    = `SAP_WAPI_DECISION_COMPLETE`
             workitem_id = lv_id
             t_value     = VALUE #( ( n = `DECISION_KEY` v = lv_key ) )
             t_optional  = wf_commit_param( with_commit ) ).

  ENDMETHOD.

  METHOD wf_complete.

    x_raise_on_cloud( `wf_complete` ).

    wf_call( function    = `SAP_WAPI_WORKITEM_COMPLETE`
             workitem_id = wf_workitem_id( val    = workitem_id
                                           method = `wf_complete` )
             t_optional  = wf_commit_param( with_commit )
             t_container = t_container ).

  ENDMETHOD.

  METHOD wf_reserve.

    x_raise_on_cloud( `wf_reserve` ).

    wf_call( function    = `SAP_WAPI_RESERVE_WORKITEM`
             workitem_id = wf_workitem_id( val    = workitem_id
                                           method = `wf_reserve` )
             t_optional  = wf_commit_param( with_commit ) ).

  ENDMETHOD.

  METHOD wf_release.

    x_raise_on_cloud( `wf_release` ).

    wf_call( function    = `SAP_WAPI_PUT_BACK_WORKITEM`
             workitem_id = wf_workitem_id( val    = workitem_id
                                           method = `wf_release` )
             t_optional  = wf_commit_param( with_commit ) ).

  ENDMETHOD.

  METHOD wf_forward.

    x_raise_on_cloud( `wf_forward` ).

    DATA(lv_id) = wf_workitem_id( val    = workitem_id
                                  method = `wf_forward` ).
    DATA(lv_user) = c_trim_upper( user ).
    IF lv_user IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `wf_forward: no user`.
    ENDIF.

    wf_call( function    = `SAP_WAPI_FORWARD_WORKITEM`
             workitem_id = lv_id
             t_value     = VALUE #( ( n = `USER_ID` v = lv_user ) )
             t_optional  = wf_commit_param( with_commit ) ).

  ENDMETHOD.

  METHOD time_get_zone_local.

    " SY-ZONLO where the system has it; on ABAP Cloud it is no released
    " field - the user's time zone of the context API
    result = context_get_sy( )-zonlo.
    IF result IS INITIAL AND check_abap_cloud( ) = abap_true.
      result = time_get_user_timezone( ).
    ENDIF.

  ENDMETHOD.

  METHOD time_get_user_now.

    DATA(lv_stamp) = time_get_timestampl( ).
    DATA(lv_tz) = COND string( WHEN tz IS NOT INITIAL THEN tz ELSE time_get_user_timezone( ) ).
    IF lv_tz IS INITIAL.
      lv_tz = `UTC`.
    ENDIF.
    time_stampl_to_tz( EXPORTING val  = lv_stamp
                                 tz   = lv_tz
                       IMPORTING date = result-date
                                 time = result-time ).
    result-time_zone = lv_tz.
    result-timestampl = lv_stamp.

  ENDMETHOD.

  METHOD time_stampl_from_tz.

    DATA lv_tz TYPE c LENGTH 6.

    lv_tz = time_check_zone( tz ).

    " 8: the zone is not in TTZZ, 12: date or time is no valid one
    CONVERT DATE date TIME time INTO TIME STAMP result TIME ZONE lv_tz.
    IF sy-subrc >= 8.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |TIME_STAMPL_FROM_TZ: { date } { time } cannot be converted from time zone { lv_tz } (sy-subrc { sy-subrc })|.
    ENDIF.

  ENDMETHOD.

  METHOD cal_get_weekday.

    " 1900-01-01 was a Monday, so the day distance modulo 7 yields the weekday
    DATA(lv_days) = date - CONV d( `19000101` ).
    result = lv_days MOD 7 + 1.

  ENDMETHOD.

  METHOD sys_fm_raise_subrc.

    IF subrc = 0.
      RETURN.
    ENDIF.

    DATA(lv_exception) = `OTHERS`.
    LOOP AT t_exception INTO DATA(ls_exception) WHERE value = subrc.
      lv_exception = ls_exception-name.
    ENDLOOP.
    DATA(lv_msg) = ``.
    IF sy-msgid IS NOT INITIAL.
      lv_msg = |: { text_get( msgid = sy-msgid
                              msgno = sy-msgno
                              v1    = sy-msgv1
                              v2    = sy-msgv2
                              v3    = sy-msgv3
                              v4    = sy-msgv4 ) }|.
    ENDIF.
    RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
      EXPORTING
        val = |{ function } raised { lv_exception }{ lv_msg }|.

  ENDMETHOD.

  METHOD sys_fm_param_set.

    DATA lv_length TYPE i.
    FIELD-SYMBOLS <value> TYPE any.

    DATA(lv_name) = c_trim_upper( name ).
    DATA(lr_value) = sys_fm_param_ref( t_interface = t_interface
                                       name        = lv_name ).
    IF lr_value IS NOT BOUND.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ function }: no parameter { lv_name }|.
    ENDIF.
    ASSIGN lr_value->* TO <value>.

    DATA(lv_value) = CONV string( value ).
    IF rtti_get_type_kind( <value> ) = cl_abap_datadescr=>typekind_char.
      lv_length = cl_abap_typedescr=>describe_by_data( <value> )->length / cv_char_util_charsize.
      IF strlen( lv_value ) > lv_length.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |{ function }: { lv_value } is longer than { lv_name } ({ lv_length })|.
      ENDIF.
    ENDIF.
    <value> = lv_value.

    INSERT VALUE #( name  = lv_name
                    kind  = abap_func_exporting
                    value = lr_value ) INTO TABLE t_param.

  ENDMETHOD.

  METHOD sys_fm_param_ref.

    DATA(lv_name) = c_trim_upper( name ).
    LOOP AT t_interface INTO DATA(ls_interface) WHERE parameter = lv_name AND paramclass <> `X`.
      result = sys_fm_create_param( ls_interface ).
      RETURN.
    ENDLOOP.

  ENDMETHOD.

  METHOD time_get_user_timezone.

    FIELD-SYMBOLS <zonlo> TYPE any.

    TRY.
        " by dyn_call - the name of the returning parameter is not ours to
        " assume
        result = context_info_call( `GET_USER_TIME_ZONE` ).
      CATCH cx_root.
        ASSIGN (`SY-ZONLO`) TO <zonlo>.
        IF <zonlo> IS ASSIGNED.
          result = <zonlo>.
        ENDIF.
    ENDTRY.

  ENDMETHOD.

  METHOD context_info_call.

    DATA lt_param TYPE abap_parmbind_tab.
    FIELD-SYMBOLS <method> TYPE abap_methdescr.
    FIELD-SYMBOLS <value>  TYPE any.

    DATA(lv_class) = `CL_ABAP_CONTEXT_INFO`.
    DATA(lv_user) = CONV string( uname ).
    IF lv_user IS NOT INITIAL.
      DATA(lo_class) = CAST cl_abap_classdescr( rtti_describe_by_name( lv_class ) ).
      ASSIGN lo_class->methods[ name = to_upper( method ) ] TO <method>.
      IF <method> IS ASSIGNED.
        LOOP AT <method>-parameters INTO DATA(ls_param)
             WHERE parm_kind = cl_abap_objectdescr=>importing.
          INSERT VALUE #( name  = ls_param-name
                          kind  = cl_abap_objectdescr=>exporting
                          value = REF #( lv_user ) ) INTO TABLE lt_param.
          EXIT.
        ENDLOOP.
      ENDIF.
      IF lt_param IS INITIAL.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |{ lv_class }=>{ method } answers for the current user only|.
      ENDIF.
    ENDIF.
    DATA(lr_value) = dyn_call( class_name = lv_class
                               name       = method
                               t_param    = lt_param ).
    IF lr_value IS BOUND.
      ASSIGN lr_value->* TO <value>.
      result = condense( CONV string( <value> ) ).
    ENDIF.

  ENDMETHOD.

  METHOD conv_string_to_date.

    DATA lt_val_groups TYPE string_table.
    DATA lt_fmt_groups TYPE string_table.
    DATA lv_group      TYPE string.
    DATA lv_index      TYPE i.

    DATA(lv_val) = CONV string( val ).
    DATA(lv_fmt) = CONV string( format ).

    " the digits of the value, all of them and in their runs
    DATA(lv_clean) = ``.
    DATA(lv_i) = 0.
    WHILE lv_i < strlen( lv_val ).
      DATA(lv_c) = lv_val+lv_i(1).
      IF lv_c >= `0` AND lv_c <= `9`.
        lv_clean = lv_clean && lv_c.
        lv_group = lv_group && lv_c.
      ELSEIF lv_group IS NOT INITIAL.
        INSERT lv_group INTO TABLE lt_val_groups.
        CLEAR lv_group.
      ENDIF.
      lv_i = lv_i + 1.
    ENDWHILE.
    IF lv_group IS NOT INITIAL.
      INSERT lv_group INTO TABLE lt_val_groups.
      CLEAR lv_group.
    ENDIF.

    " the letters of the format, all of them and in runs of one letter
    DATA(lv_fmt_clean) = ``.
    lv_i = 0.
    WHILE lv_i < strlen( lv_fmt ).
      lv_c = lv_fmt+lv_i(1).
      IF lv_c = `Y` OR lv_c = `M` OR lv_c = `D`.
        lv_fmt_clean = lv_fmt_clean && lv_c.
        IF lv_group IS NOT INITIAL AND lv_group(1) <> lv_c.
          INSERT lv_group INTO TABLE lt_fmt_groups.
          CLEAR lv_group.
        ENDIF.
        lv_group = lv_group && lv_c.
      ELSEIF lv_group IS NOT INITIAL.
        INSERT lv_group INTO TABLE lt_fmt_groups.
        CLEAR lv_group.
      ENDIF.
      lv_i = lv_i + 1.
    ENDWHILE.
    IF lv_group IS NOT INITIAL.
      INSERT lv_group INTO TABLE lt_fmt_groups.
    ENDIF.

    DATA(lv_year)  = ``.
    DATA(lv_month) = ``.
    DATA(lv_day)   = ``.

    " a value written with separators is read by its parts, in the order
    " the format names them: `5.3.2024` is the 5th of March, and a time
    " behind the date (`5.3.2024 10:30`) is left out. Read digit by digit,
    " the first value came out as an initial date and the second as the
    " year 2410. A day or a month may have one digit, a year its full
    " length; a part longer than the format allows is no date
    IF lines( lt_val_groups ) > 1 AND lines( lt_val_groups ) >= lines( lt_fmt_groups ).
      LOOP AT lt_fmt_groups REFERENCE INTO DATA(lr_fmt).
        lv_index = lv_index + 1.
        lv_group = lt_val_groups[ lv_index ].
        DATA(lv_len) = strlen( lr_fmt->* ).
        " one letter for the day or the month (`D.M.YYYY`, `M/D/YYYY`) is
        " the format without leading zeros: its part has one or two digits,
        " else the 15th and the months from October on were no date
        DATA(lv_len_max) = lv_len.
        IF lr_fmt->*(1) <> `Y` AND lv_len_max < 2.
          lv_len_max = 2.
        ENDIF.
        IF strlen( lv_group ) > lv_len_max OR ( lr_fmt->*(1) = `Y` AND strlen( lv_group ) < lv_len ).
          RETURN.
        ENDIF.
        WHILE strlen( lv_group ) < lv_len.
          lv_group = `0` && lv_group.
        ENDWHILE.
        " a letter the format names twice (`DD.MM.YYYY HH:MM`) counts once
        CASE lr_fmt->*(1).
          WHEN `Y`.
            IF lv_year IS INITIAL.
              lv_year = lv_group.
            ENDIF.
          WHEN `M`.
            IF lv_month IS INITIAL.
              lv_month = lv_group.
            ENDIF.
          WHEN `D`.
            IF lv_day IS INITIAL.
              lv_day = lv_group.
            ENDIF.
        ENDCASE.
      ENDLOOP.
    ELSE.

      " fewer digits than the format asks for: no date, instead of reading
      " behind the end of the value
      IF strlen( lv_clean ) < strlen( lv_fmt_clean ).
        RETURN.
      ENDIF.

      DATA(lv_pos) = 0.
      lv_i = 0.
      WHILE lv_i < strlen( lv_fmt_clean ).
        lv_c = lv_fmt_clean+lv_i(1).
        CASE lv_c.
          WHEN `Y`.
            lv_year = lv_year && lv_clean+lv_pos(1).
          WHEN `M`.
            lv_month = lv_month && lv_clean+lv_pos(1).
          WHEN `D`.
            lv_day = lv_day && lv_clean+lv_pos(1).
        ENDCASE.
        lv_pos = lv_pos + 1.
        lv_i = lv_i + 1.
      ENDWHILE.

    ENDIF.

    " the date field is year, month and day at fixed places: a month or a
    " day of one digit (format `D.M.YYYY`) gets its zero, and a format
    " without all three, or with a year of two digits, gives no date -
    " joined as read, `5.3.2024` came out as the field `202435  `
    IF strlen( lv_month ) = 1.
      lv_month = `0` && lv_month.
    ENDIF.
    IF strlen( lv_day ) = 1.
      lv_day = `0` && lv_day.
    ENDIF.
    IF strlen( lv_year ) <> 4 OR strlen( lv_month ) <> 2 OR strlen( lv_day ) <> 2.
      RETURN.
    ENDIF.

    result = lv_year && lv_month && lv_day.

  ENDMETHOD.

  METHOD rtti_check_table_standard.

    DATA lo_type TYPE REF TO cl_abap_typedescr.

    " REFERENCE_IS_INITIAL is a classic exception, the CATCH below cannot see it
    cl_abap_typedescr=>describe_by_data_ref( EXPORTING  p_data_ref           = val
                                             RECEIVING p_descr_ref           = lo_type
                                             EXCEPTIONS reference_is_initial = 1
                                                        OTHERS               = 2 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    TRY.
        IF lo_type->kind <> cl_abap_typedescr=>kind_table.
          RETURN.
        ENDIF.
        result = xsdbool( CAST cl_abap_tabledescr( lo_type )->table_kind = cl_abap_tabledescr=>tablekind_std ).
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD check_is_date_valid.
    DATA lv_date  TYPE d.
    DATA lv_str   TYPE string.
    DATA lv_year  TYPE i.
    DATA lv_month TYPE i.
    DATA lv_day   TYPE i.
    DATA lv_max   TYPE i.
    DATA lv_fmt   TYPE string.

    " digits written in one run are the date and nothing else: one digit
    " more than the format has letters (`202403151` for YYYYMMDD) is no
    " date. conv_string_to_date reads the first eight and drops the rest,
    " as it does with a time behind a date
    lv_str = condense( CONV string( val ) ).
    IF lv_str IS NOT INITIAL AND lv_str CO `0123456789`.
      lv_fmt = format.
      lv_max = count( val = lv_fmt
                      sub = `Y` )
             + count( val = lv_fmt
                      sub = `M` )
             + count( val = lv_fmt
                      sub = `D` ).
      IF strlen( lv_str ) > lv_max.
        RETURN.
      ENDIF.
    ENDIF.

    TRY.
        lv_date = conv_string_to_date( val    = val
                                       format = format ).
      CATCH cx_root.
        RETURN.
    ENDTRY.

    " a date field takes any eight characters - `20240230` is as welcome as
    " `20240229`, nothing checks the calendar on assignment. So the month
    " and the day are checked here
    lv_str = lv_date.
    IF strlen( lv_str ) <> 8 OR lv_str CN `0123456789`.
      RETURN.
    ENDIF.
    lv_year  = lv_str(4).
    lv_month = lv_str+4(2).
    lv_day   = lv_str+6(2).
    IF lv_year < 1 OR lv_month < 1 OR lv_month > 12 OR lv_day < 1.
      RETURN.
    ENDIF.

    CASE lv_month.
      WHEN 4 OR 6 OR 9 OR 11.
        lv_max = 30.
      WHEN 2.
        IF ( lv_year MOD 4 = 0 AND lv_year MOD 100 <> 0 ) OR lv_year MOD 400 = 0.
          lv_max = 29.
        ELSE.
          lv_max = 28.
        ENDIF.
      WHEN OTHERS.
        lv_max = 31.
    ENDCASE.

    result = xsdbool( lv_day <= lv_max ).
  ENDMETHOD.

  METHOD bus_search_help_field_type.

    DATA lv_length TYPE i.

    IF val-rollname IS NOT INITIAL.
      result ?= rtti_describe_by_name( val-rollname ).
      RETURN.
    ENDIF.

    " no data element (a field typed directly): an empty name is no type,
    " and the lookup raised "Type not found" for the whole value help
    lv_length = val-outputlen.
    IF lv_length > 0.
      result = cl_abap_elemdescr=>get_c( lv_length ).
    ELSE.
      result = cl_abap_elemdescr=>get_string( ).
    ENDIF.

  ENDMETHOD.

  METHOD lang_iso_to_sap.

    " ISO 639-1 codes are case-insensitive, the SAP key comes back as T002
    " or the map has it
    DATA(lv_iso) = to_lower( c_trim( val ) ).

    SPLIT cv_lang_map AT `;` INTO TABLE DATA(lt_pairs).
    LOOP AT lt_pairs INTO DATA(lv_pair).
      SPLIT lv_pair AT `:` INTO DATA(lv_key) DATA(lv_map_iso).
      IF lv_map_iso = lv_iso.
        result = lv_key.
        RETURN.
      ENDIF.
    ENDLOOP.

    TRY.
        DATA(lv_laiso) = to_upper( lv_iso ).
        " the released view on ABAP Cloud, where T002 cannot be read
        IF check_abap_cloud( ) = abap_true.
          DATA(lv_view) = `I_LANGUAGE`.
          SELECT SINGLE language FROM (lv_view) WHERE languageisocode = @lv_laiso INTO @result.
        ELSE.
          DATA(lv_tab) = `T002`.
          SELECT SINGLE spras FROM (lv_tab) WHERE laiso = @lv_laiso INTO @result.
        ENDIF.
        IF sy-subrc <> 0.
          CLEAR result.
        ENDIF.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD sys_langu.

    " a two-letter ISO code (EN, DE) becomes the one-letter SAP key
    DATA(lv_val) = c_trim( CONV string( val ) ).
    IF strlen( lv_val ) = 2.
      result = lang_iso_to_sap( lv_val ).
    ELSE.
      result = lv_val.
    ENDIF.

  ENDMETHOD.

  METHOD json_get_mapping.

    CASE c_trim_upper( name_case ).
      WHEN ``.
      WHEN `CAMEL`.
        result = z2ui5_cl_utk_ajs_map=>create_camel_case( iv_first_json_upper = abap_false ).
      WHEN `PASCAL`.
        result = z2ui5_cl_utk_ajs_map=>create_camel_case( iv_first_json_upper = abap_true ).
      WHEN OTHERS.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |JSON: name_case { name_case } is none of CAMEL and PASCAL|.
    ENDCASE.

  ENDMETHOD.

  METHOD regex_create_matcher.

    DATA lo_regex TYPE REF TO object.
    DATA lv_class TYPE string.
    DATA lx_error TYPE REF TO cx_root.

    " PCRE first, by name: CREATE_PCRE exists from 7.55 on and on ABAP
    " Cloud. On-premise used to take POSIX even where PCRE was there, so a
    " pattern (\d, lazy quantifiers, lookaheads) behaved differently on the
    " two targets. An invalid pattern is raised, not retried as POSIX
    TRY.
        lv_class = `CL_ABAP_REGEX`.
        CALL METHOD (lv_class)=>create_pcre
          EXPORTING
            pattern = regex
          RECEIVING
            regex   = lo_regex.

        CALL METHOD lo_regex->(`CREATE_MATCHER`)
          EXPORTING
            text    = val
          RECEIVING
            matcher = result.
        RETURN.

      CATCH cx_sy_dyn_call_illegal_method cx_sy_dyn_call_illegal_class.
        IF check_abap_cloud( ) = abap_true.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = `REGEX_PCRE_NOT_AVAILABLE`.
        ENDIF.
      CATCH cx_root INTO lx_error.
        " an invalid pattern (CX_SY_REGEX): this method declares nothing,
        " so it left as CX_SY_NO_HANDLER - nothing a caller catches
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |Regular expression { regex }: { lx_error->get_text( ) }|
            previous = lx_error.
    ENDTRY.

    " below 7.55: POSIX
    TRY.
        lv_class = `CL_ABAP_MATCHER`.
        CALL METHOD (lv_class)=>create
          EXPORTING
            pattern = regex
            text    = val
          RECEIVING
            matcher = result.
      CATCH cx_root INTO lx_error.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |Regular expression { regex }: { lx_error->get_text( ) }|
            previous = lx_error.
    ENDTRY.

  ENDMETHOD.

  METHOD regex_get_matches.

    DATA lv_success   TYPE abap_bool.
    DATA lv_empty_off TYPE i VALUE -1.
    DATA lv_off       TYPE i.
    DATA lv_len       TYPE i.

    DATA(lo_matcher) = regex_create_matcher( val   = val
                                             regex = regex ).

    DO.
      " as regex_match: a valid pattern can fail while it is matched
      " (CX_SY_REGEX_TOO_COMPLEX) - raised as the error of the pattern
      TRY.
          CALL METHOD lo_matcher->(`FIND_NEXT`)
            RECEIVING
              success = lv_success.
          IF lv_success = abap_false.
            EXIT.
          ENDIF.

          CALL METHOD lo_matcher->(`GET_OFFSET`)
            RECEIVING
              offset = lv_off.
          CALL METHOD lo_matcher->(`GET_LENGTH`)
            RECEIVING
              length = lv_len.
        CATCH cx_root INTO DATA(lx_error).
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val      = |Regular expression { regex }: { lx_error->get_text( ) }|
              previous = lx_error.
      ENDTRY.

      " a match of length zero is skipped, not the end: `a*` on `baaa`
      " matches nothing at offset 0 and `aaa` after it. Two empty matches
      " at the same offset mean the matcher does not move on - stop then
      IF lv_len = 0.
        IF lv_off = lv_empty_off.
          EXIT.
        ENDIF.
        lv_empty_off = lv_off.
        CONTINUE.
      ENDIF.

      INSERT VALUE #( off = lv_off
                      len = lv_len ) INTO TABLE result.
    ENDDO.

  ENDMETHOD.

ENDCLASS.
