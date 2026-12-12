"! Selection variants on the server - kept in table Z2UI5_UTK1 through
"! z2ui5_cl_utk_layo_db (CONTROL VARIANT), one namespace per app as in the
"! classic variant maintenance (HANDLE01 the app, HANDLE04 cv_kind). A variant belongs to the user who saved it
"! first; shared it is seen by every user, protected only its owner changes
"! or deletes it, private nobody else touches it. The texts of its refusals
"! are set with factory( texts ). Another store - another table, a RAP
"! business object - inherits from this class and redefines load( ), save( ),
"! delete( ) and check_sharing( ).
CLASS /z2ui5/cl_utk_var_store DEFINITION PUBLIC CREATE PUBLIC.

  PUBLIC SECTION.
    " travels in the draft of the app that keeps it
    INTERFACES if_serializable_object.

    CONSTANTS:
      BEGIN OF cs_kind,
        parameter     TYPE string VALUE `P`,
        select_option TYPE string VALUE `S`,
      END OF cs_kind.

    TYPES:
      "! one value of a variant: a parameter has one line with its value in
      "! low, a select-option one line per range line - and one line without
      "! sign when it is empty, so that loading the variant clears it
      BEGIN OF ty_s_value,
        name         TYPE string,
        kind         TYPE string,
        sign         TYPE string,
        option       TYPE string,
        low          TYPE string,
        high         TYPE string,
        " a dynamic date (cs_dynamic: TODAY, TODAY-3, MONTH_START, YEAR-1,
        " ...) - resolved into low and high whenever the variant is loaded,
        " by the app or by resolve( )
        dynamic      TYPE string,
        dynamic_high TYPE string,
        " a further filter of the variant next to the main one (0) - the
        " filter blocks of a central selection variant; filter_of_values( )
        " reads one block
        block        TYPE i,
      END OF ty_s_value.
    TYPES ty_t_value TYPE STANDARD TABLE OF ty_s_value WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_variant,
        name      TYPE string,
        text      TYPE string,
        values    TYPE ty_t_value,
        " shared: other users see the variant, protected: only the owner
        " changes or deletes it
        shared    TYPE abap_bool,
        protected TYPE abap_bool,
        owner     TYPE string,
        " the attributes of the fields: protect - shown but not ready for
        " input, hide - not shown (the classic variant attributes)
        protect   TYPE string_table,
        hide      TYPE string_table,
      END OF ty_s_variant.
    TYPES ty_t_variant TYPE STANDARD TABLE OF ty_s_variant WITH DEFAULT KEY.

    CONSTANTS:
      "! the dynamic dates of a variant - TODAY also with an offset in days
      "! (TODAY-1, TODAY+7), YEAR the year (YYYY) also with an offset in
      "! years (YEAR-1)
      BEGIN OF cs_dynamic,
        today            TYPE string VALUE `TODAY`,
        month_start      TYPE string VALUE `MONTH_START`,
        month_end        TYPE string VALUE `MONTH_END`,
        prev_month_start TYPE string VALUE `PREV_MONTH_START`,
        prev_month_end   TYPE string VALUE `PREV_MONTH_END`,
        year_start       TYPE string VALUE `YEAR_START`,
        year_end         TYPE string VALUE `YEAR_END`,
        year             TYPE string VALUE `YEAR`,
      END OF cs_dynamic.

    "! the value a dynamic date stands for on today (the system date when
    "! initial): a date YYYYMMDD, for YEAR a year YYYY - initial for one it
    "! does not know
    CLASS-METHODS dynamic_value
      IMPORTING
        dynamic       TYPE clike
        today         TYPE d OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! values with their dynamic dates resolved into low and high
    CLASS-METHODS resolve
      IMPORTING
        !values       TYPE ty_t_value
        today         TYPE d OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_value.

    "! the values of one block of a variant as a filter - one entry per
    "! field with its lines as a range (a parameter one EQ line); a field
    "! without a line (only the line without sign) is left out. With
    "! z2ui5_cl_utk_util_context=>filter_get_sql_where( ) or filter_itab( )
    "! a variant selects data without a selection screen
    CLASS-METHODS filter_of_values
      IMPORTING
        !values       TYPE ty_t_value
        block         TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.

    "! the current values of the attributes names of an object - an app
    "! whose selection fields are its public attributes: an attribute that
    "! is a table is a select-option (see values_of_range( )), any other a
    "! parameter with its value in low. A name the object has no attribute
    "! for is left out
    CLASS-METHODS values_of_object
      IMPORTING
        app           TYPE REF TO object
        names         TYPE string_table
      RETURNING
        VALUE(result) TYPE ty_t_value.

    "! the lines of a range as the values of the select-option name - one
    "! line per range line, and one without sign when the range is empty,
    "! so that values_to_object( ) clears it
    CLASS-METHODS values_of_range
      IMPORTING
        name          TYPE string
        !range        TYPE ANY TABLE
      RETURNING
        VALUE(result) TYPE ty_t_value.

    "! values into the attributes of an object, their dynamic dates resolved
    "! on today (the system date when initial). The attribute decides what a
    "! value is: one that is no table takes low, a table is cleared by the
    "! first line of its name and takes a range line per value with a sign
    "! (a parameter as I EQ). A value whose attribute is gone or that does
    "! not convert into it is left out
    CLASS-METHODS values_to_object
      IMPORTING
        app     TYPE REF TO object
        !values TYPE ty_t_value
        today   TYPE d OPTIONAL.

    "! the variant name of app as the current user sees it, its dynamic
    "! dates resolved - initial when there is none. A central variant read
    "! by name, for a selection that runs without a screen
    METHODS read
      IMPORTING
        app           TYPE clike
        name          TYPE clike
        today         TYPE d OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_variant.

    "! the variant name of app into the transport request - for central
    "! variants maintained in one system and moved with the customizing
    METHODS transport
      IMPORTING
        app       TYPE clike
        name      TYPE clike
        transport TYPE /z2ui5/cl_utk_util_context=>ty_s_transport
        iv_commit TYPE abap_bool DEFAULT abap_true.

    "! the variants of app the current user sees - the own ones and the
    "! shared ones of the other users, by name
    METHODS load
      IMPORTING
        app           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_variant.

    "! save variant - refused when another user owns it and protected it or
    "! kept it private
    METHODS save
      IMPORTING
        app     TYPE clike
        variant TYPE ty_s_variant.

    "! delete the variant name - refused when another user owns it and
    "! protected it; another user's private variant is left alone
    METHODS delete
      IMPORTING
        app  TYPE clike
        name TYPE clike.

    "! does the store keep shared and protected variants
    METHODS check_sharing
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the variants of this store among the variants of Z2UI5_UTK1 (HANDLE04)
    CONSTANTS cv_kind TYPE string VALUE `SELSCREEN`.

    TYPES:
      "! the refusals - &1 the variant, &2 its owner
      BEGIN OF ty_s_texts,
        private   TYPE string,
        protected TYPE string,
      END OF ty_s_texts.

    CLASS-METHODS factory
      IMPORTING
        texts         TYPE ty_s_texts OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_var_store.

    "! the payload of a variant as the store writes it into DATA - XML with
    "! the roots TEXT, VALUES, PROTECT and HIDE
    CLASS-METHODS data_of_variant
      IMPORTING
        variant       TYPE /z2ui5/cl_utk_var_store=>ty_s_variant
      RETURNING
        VALUE(result) TYPE string.

    "! the variant of a payload of data_of_variant( ) - initial for one that
    "! cannot be read
    CLASS-METHODS variant_of_data
      IMPORTING
        data          TYPE string
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.

  PROTECTED SECTION.
    DATA ms_texts TYPE ty_s_texts.

    CLASS-METHODS user
      RETURNING
        VALUE(result) TYPE string.

    "! the row of variant name of app - initial when there is none
    CLASS-METHODS row_read
      IMPORTING
        app           TYPE clike
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_db=>ty_s_variant.

    METHODS refusal
      IMPORTING
        text          TYPE string
        name          TYPE clike
        owner         TYPE clike
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
    "! the offset behind TODAY or YEAR - valid abap_false when val is none
    CLASS-METHODS offset_of
      IMPORTING
        val    TYPE string
      EXPORTING
        offset TYPE i
        valid  TYPE abap_bool.
ENDCLASS.


CLASS /z2ui5/cl_utk_var_store IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT result.
    result->ms_texts = texts.
    IF result->ms_texts-private IS INITIAL.
      result->ms_texts-private = `Variant &1 is a private variant of user &2`.
    ENDIF.
    IF result->ms_texts-protected IS INITIAL.
      result->ms_texts-protected = `Variant &1 is protected by user &2`.
    ENDIF.

  ENDMETHOD.

  METHOD user.

    " sy-uname - as abap2UI5 keeps the owner of a draft; on ABAP Cloud the
    " technical name of the user
    result = sy-uname.

  ENDMETHOD.

  METHOD data_of_variant.

    CALL TRANSFORMATION id SOURCE text    = variant-text
                                  values  = variant-values
                                  protect = variant-protect
                                  hide    = variant-hide
                           RESULT XML result.

  ENDMETHOD.

  METHOD variant_of_data.

    TRY.
        CALL TRANSFORMATION id SOURCE XML data
             RESULT text    = result-text
                    values  = result-values
                    protect = result-protect
                    hide    = result-hide.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD row_read.

    DATA lt_head TYPE /z2ui5/cl_utk_layo_db=>ty_t_head.
    DATA ls_head LIKE LINE OF lt_head.

    DATA temp59 TYPE /z2ui5/cl_utk_layo_db=>ty_r_control.
    DATA temp60 LIKE LINE OF temp59.
    DATA temp1 TYPE /z2ui5/cl_utk_layo_db=>ty_r_handle.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE /z2ui5/cl_utk_layo_db=>ty_r_handle.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp5 TYPE /z2ui5/cl_utk_layo_db=>ty_r_layout.
    DATA temp6 LIKE LINE OF temp5.
    CLEAR temp59.
    temp60-sign = `I`.
    temp60-option = `EQ`.
    temp60-low = /z2ui5/cl_utk_layo_db=>cv_control_variant.
    INSERT temp60 INTO TABLE temp59.
    CLEAR temp1.
    temp2-sign = `I`.
    temp2-option = `EQ`.
    temp2-low = to_upper( app ).
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp3.
    temp4-sign = `I`.
    temp4-option = `EQ`.
    temp4-low = cv_kind.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp5.
    temp6-sign = `I`.
    temp6-option = `EQ`.
    temp6-low = name.
    INSERT temp6 INTO TABLE temp5.
    lt_head = /z2ui5/cl_utk_layo_db=>select(
        control  = temp59
        handle01 = temp1
        handle04 = temp3
        layout   = temp5 ).
    READ TABLE lt_head INTO ls_head INDEX 1.
    IF sy-subrc = 0.
      result = /z2ui5/cl_utk_layo_db=>variant_of_head( ls_head ).
    ENDIF.

  ENDMETHOD.

  METHOD refusal.

    result = replace( val  = replace( val  = text
                                      sub  = `&1`
                                      with = name )
                      sub  = `&2`
                      with = owner ).

  ENDMETHOD.

  METHOD check_sharing.

    result = abap_true.

  ENDMETHOD.

  METHOD load.

    DATA ls_variant TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.
    DATA lt_head    TYPE /z2ui5/cl_utk_layo_db=>ty_t_head.
    DATA ls_head    LIKE LINE OF lt_head.
    DATA lv_user    TYPE string.
    DATA temp61 TYPE /z2ui5/cl_utk_layo_db=>ty_r_control.
    DATA temp62 LIKE LINE OF temp61.
    DATA temp3 TYPE /z2ui5/cl_utk_layo_db=>ty_r_handle.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp5 TYPE /z2ui5/cl_utk_layo_db=>ty_r_handle.
    DATA temp6 LIKE LINE OF temp5.

    lv_user = user( ).

    CLEAR temp61.
    temp62-sign = `I`.
    temp62-option = `EQ`.
    temp62-low = /z2ui5/cl_utk_layo_db=>cv_control_variant.
    INSERT temp62 INTO TABLE temp61.
    CLEAR temp3.
    temp4-sign = `I`.
    temp4-option = `EQ`.
    temp4-low = to_upper( app ).
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp5.
    temp6-sign = `I`.
    temp6-option = `EQ`.
    temp6-low = cv_kind.
    INSERT temp6 INTO TABLE temp5.
    lt_head = /z2ui5/cl_utk_layo_db=>select(
        control  = temp61
        handle01 = temp3
        handle04 = temp5 ).
    SORT lt_head BY layout.

    LOOP AT lt_head INTO ls_head WHERE owner = lv_user OR uname IS INITIAL.
      ls_variant = variant_of_data( ls_head-data ).
      IF ls_variant IS INITIAL AND ls_head-data IS NOT INITIAL.
        CONTINUE.
      ENDIF.
      ls_variant-name      = ls_head-layout.
      ls_variant-owner     = ls_head-owner.
      ls_variant-shared    = boolc( ls_head-uname IS INITIAL ).
      ls_variant-protected = ls_head-protected.
      INSERT ls_variant INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD save.

    DATA ls_head   TYPE /z2ui5/cl_utk_layo_db=>ty_s_head.
    DATA lv_shared TYPE abap_bool.
    DATA lv_user   TYPE string.
    DATA ls_old    TYPE /z2ui5/cl_utk_layo_db=>ty_s_variant.

    lv_user = user( ).

    ls_old = row_read( app  = app
                       name = variant-name ).
    IF ls_old IS NOT INITIAL.
      ls_head = /z2ui5/cl_utk_layo_db=>head_of_variant( ls_old ).
      CASE /z2ui5/cl_utk_layo_db=>check_change( old  = ls_head
                                               user = lv_user ).
        WHEN /z2ui5/cl_utk_layo_db=>cs_refusal-private.
          RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
            EXPORTING
              val = refusal( text  = ms_texts-private
                             name  = variant-name
                             owner = ls_old-owner ).
        WHEN /z2ui5/cl_utk_layo_db=>cs_refusal-protected.
          RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
            EXPORTING
              val = refusal( text  = ms_texts-protected
                             name  = variant-name
                             owner = ls_old-owner ).
      ENDCASE.
    ELSE.
      ls_head-guid     = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
      ls_head-control  = /z2ui5/cl_utk_layo_db=>cv_control_variant.
      ls_head-handle01 = to_upper( app ).
      ls_head-handle04 = cv_kind.
      ls_head-layout   = variant-name.
      ls_head-owner    = lv_user.
    ENDIF.

    " sharing and protection belong to the owner - another user keeps them
    " as they are: a shared variant saved over stays in everyone's list
    IF ls_head-owner = lv_user.
      lv_shared         = variant-shared.
      ls_head-protected = variant-protected.
    ELSE.
      lv_shared = boolc( ls_old-uname IS INITIAL ).
    ENDIF.
    IF lv_shared = abap_true.
      CLEAR ls_head-uname.
    ELSE.
      ls_head-uname = ls_head-owner.
    ENDIF.

    ls_head-descr = variant-text.
    GET TIME STAMP FIELD ls_head-changed_at.
    ls_head-data = data_of_variant( variant ).

    /z2ui5/cl_utk_layo_db=>save( ls_head ).
    " abap2UI5 rolls back what an app leaves open after its main( )
    COMMIT WORK.

  ENDMETHOD.

  METHOD delete.

    DATA ls_old TYPE /z2ui5/cl_utk_layo_db=>ty_s_variant.

    ls_old = row_read( app  = app
                       name = name ).
    IF ls_old IS INITIAL.
      RETURN.
    ENDIF.

    CASE /z2ui5/cl_utk_layo_db=>check_change( old  = /z2ui5/cl_utk_layo_db=>head_of_variant( ls_old )
                                             user = user( ) ).
      WHEN /z2ui5/cl_utk_layo_db=>cs_refusal-private.
        " another user's private variant is none of this user's business
        RETURN.
      WHEN /z2ui5/cl_utk_layo_db=>cs_refusal-protected.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val = refusal( text  = ms_texts-protected
                           name  = name
                           owner = ls_old-owner ).
    ENDCASE.

    /z2ui5/cl_utk_layo_db=>delete( ls_old-uuid ).
    COMMIT WORK.

  ENDMETHOD.

  METHOD dynamic_value.

    DATA lv_today   TYPE d.
    DATA lv_date    TYPE d.
    DATA lv_dynamic TYPE string.
    DATA lv_offset  TYPE i.
    DATA lv_rest    TYPE string.
    DATA lv_year    TYPE i.
    DATA lv_valid   TYPE abap_bool.

    lv_today = today.
    IF lv_today IS INITIAL.
      lv_today = sy-datum.
    ENDIF.
    lv_dynamic = to_upper( condense( val = dynamic del = ` ` ) ).
    IF lv_dynamic IS INITIAL.
      RETURN.
    ENDIF.

    CASE lv_dynamic.
      WHEN cs_dynamic-month_start.
        result = |{ lv_today(6) }01|.
        RETURN.
      WHEN cs_dynamic-month_end.
        lv_date = |{ lv_today(6) }01|.
        lv_date = lv_date + 31.
        lv_date = |{ lv_date(6) }01|.
        lv_date = lv_date - 1.
        result = lv_date.
        RETURN.
      WHEN cs_dynamic-prev_month_start.
        lv_date = |{ lv_today(6) }01|.
        lv_date = lv_date - 1.
        result = |{ lv_date(6) }01|.
        RETURN.
      WHEN cs_dynamic-prev_month_end.
        lv_date = |{ lv_today(6) }01|.
        lv_date = lv_date - 1.
        result = lv_date.
        RETURN.
      WHEN cs_dynamic-year_start.
        result = |{ lv_today(4) }0101|.
        RETURN.
      WHEN cs_dynamic-year_end.
        result = |{ lv_today(4) }1231|.
        RETURN.
    ENDCASE.

    " TODAY and YEAR, also with an offset: TODAY-3, TODAY+7, YEAR-1
    IF strlen( lv_dynamic ) >= strlen( cs_dynamic-today )
        AND substring( val = lv_dynamic len = strlen( cs_dynamic-today ) ) = cs_dynamic-today.
      lv_rest = substring( val = lv_dynamic off = strlen( cs_dynamic-today ) ).
      offset_of( EXPORTING val    = lv_rest
                 IMPORTING offset = lv_offset
                           valid  = lv_valid ).
      IF lv_valid = abap_false.
        RETURN.
      ENDIF.
      lv_date = lv_today + lv_offset.
      result = lv_date.
    ELSEIF strlen( lv_dynamic ) >= strlen( cs_dynamic-year )
        AND substring( val = lv_dynamic len = strlen( cs_dynamic-year ) ) = cs_dynamic-year.
      lv_rest = substring( val = lv_dynamic off = strlen( cs_dynamic-year ) ).
      offset_of( EXPORTING val    = lv_rest
                 IMPORTING offset = lv_offset
                           valid  = lv_valid ).
      IF lv_valid = abap_false.
        RETURN.
      ENDIF.
      lv_year = lv_today(4).
      lv_year = lv_year + lv_offset.
      result = |{ lv_year }|.
    ENDIF.

  ENDMETHOD.

  METHOD offset_of.

    " nothing, or a sign and digits: an offset; anything else is no dynamic
    " date
    CLEAR offset.
    CLEAR valid.
    IF val IS INITIAL.
      valid = abap_true.
      RETURN.
    ENDIF.
    IF strlen( val ) < 2 OR val(1) CN `+-` OR substring( val = val off = 1 ) CN `0123456789`.
      RETURN.
    ENDIF.
    offset = substring( val = val off = 1 ).
    IF val(1) = `-`.
      offset = 0 - offset.
    ENDIF.
    valid = abap_true.

  ENDMETHOD.

  METHOD resolve.

    DATA lr_value TYPE REF TO ty_s_value.

    result = values.
    LOOP AT result REFERENCE INTO lr_value.
      IF lr_value->dynamic IS NOT INITIAL.
        lr_value->low = dynamic_value( dynamic = lr_value->dynamic
                                       today   = today ).
      ENDIF.
      IF lr_value->dynamic_high IS NOT INITIAL.
        lr_value->high = dynamic_value( dynamic = lr_value->dynamic_high
                                        today   = today ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD values_of_object.

    FIELD-SYMBOLS <attri> TYPE any.
    FIELD-SYMBOLS <range> TYPE ANY TABLE.
    DATA lv_name LIKE LINE OF names.
        DATA temp63 TYPE /z2ui5/cl_utk_var_store=>ty_s_value.

    IF app IS NOT BOUND.
      RETURN.
    ENDIF.
    LOOP AT names INTO lv_name.
      UNASSIGN <attri>.
      ASSIGN app->(lv_name) TO <attri>.
      IF <attri> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      IF cl_abap_typedescr=>describe_by_data( <attri> )->kind = cl_abap_typedescr=>kind_table.
        ASSIGN <attri> TO <range>.
        INSERT LINES OF values_of_range( name  = lv_name
                                         range = <range> ) INTO TABLE result.
      ELSE.
        CLEAR temp63.
        temp63-name = lv_name.
        temp63-kind = cs_kind-parameter.
        temp63-low = <attri>.
        INSERT temp63 INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD values_of_range.

    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <comp> TYPE any.
    DATA ls_value TYPE ty_s_value.
      DATA temp64 TYPE /z2ui5/cl_utk_var_store=>ty_s_value.

    LOOP AT range ASSIGNING <line>.
      CLEAR ls_value.
      ls_value-name = name.
      ls_value-kind = cs_kind-select_option.
      UNASSIGN <comp>.
      ASSIGN COMPONENT `SIGN` OF STRUCTURE <line> TO <comp>.
      IF <comp> IS ASSIGNED.
        ls_value-sign = <comp>.
      ENDIF.
      UNASSIGN <comp>.
      ASSIGN COMPONENT `OPTION` OF STRUCTURE <line> TO <comp>.
      IF <comp> IS ASSIGNED.
        ls_value-option = <comp>.
      ENDIF.
      UNASSIGN <comp>.
      ASSIGN COMPONENT `LOW` OF STRUCTURE <line> TO <comp>.
      IF <comp> IS ASSIGNED.
        ls_value-low = <comp>.
      ENDIF.
      UNASSIGN <comp>.
      ASSIGN COMPONENT `HIGH` OF STRUCTURE <line> TO <comp>.
      IF <comp> IS ASSIGNED.
        ls_value-high = <comp>.
      ENDIF.
      UNASSIGN <comp>.
      INSERT ls_value INTO TABLE result.
    ENDLOOP.

    IF result IS INITIAL.
      CLEAR temp64.
      temp64-name = name.
      temp64-kind = cs_kind-select_option.
      INSERT temp64 INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD values_to_object.

    FIELD-SYMBOLS <attri> TYPE any.
    FIELD-SYMBOLS <range> TYPE STANDARD TABLE.
    DATA lv_last  TYPE string.
    DATA ls_value TYPE ty_s_value.
    DATA temp65 TYPE /z2ui5/cl_utk_var_store=>ty_t_value.

    IF app IS NOT BOUND.
      RETURN.
    ENDIF.
    temp65 = resolve( values = values today = today ).
    LOOP AT temp65 INTO ls_value.
      UNASSIGN <attri>.
      ASSIGN app->(ls_value-name) TO <attri>.
      IF <attri> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      TRY.
          " the attribute decides whether the value is a parameter or a
          " range line - a caller names a select-option like a parameter
          " when it does not know the object
          IF cl_abap_typedescr=>describe_by_data( <attri> )->kind <> cl_abap_typedescr=>kind_table.
            IF ls_value-kind = cs_kind-parameter OR ls_value-sign IS NOT INITIAL.
              <attri> = ls_value-low.
            ENDIF.
            CONTINUE.
          ENDIF.

          ASSIGN <attri> TO <range>.
          " the first line of a select-option clears it
          IF ls_value-name <> lv_last.
            CLEAR <range>.
            lv_last = ls_value-name.
          ENDIF.
          IF ls_value-kind = cs_kind-parameter.
            IF ls_value-sign IS INITIAL.
              ls_value-sign = `I`.
            ENDIF.
            IF ls_value-option IS INITIAL.
              ls_value-option = `EQ`.
            ENDIF.
          ENDIF.
          IF ls_value-sign IS INITIAL.
            CONTINUE.
          ENDIF.

          /z2ui5/cl_utk_pop_range=>line_append( EXPORTING sign   = ls_value-sign
                                                         option = ls_value-option
                                                         low    = ls_value-low
                                                         high   = ls_value-high
                                               CHANGING  range  = <range> ).
        CATCH cx_root ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD filter_of_values.

    DATA ls_value  TYPE ty_s_value.
    DATA ls_filter TYPE /z2ui5/cl_utk_util_context=>ty_s_filter_multi.
    DATA ls_range  TYPE /z2ui5/cl_utk_util_context=>ty_s_range.
    DATA lr_filter TYPE REF TO /z2ui5/cl_utk_util_context=>ty_s_filter_multi.

    LOOP AT values INTO ls_value WHERE block = block AND sign IS NOT INITIAL.
      CLEAR ls_range.
      ls_range-sign   = to_upper( ls_value-sign ).
      ls_range-option = to_upper( ls_value-option ).
      IF ls_range-option IS INITIAL.
        ls_range-option = `EQ`.
      ENDIF.
      ls_range-low  = ls_value-low.
      ls_range-high = ls_value-high.

      READ TABLE result REFERENCE INTO lr_filter WITH KEY name = ls_value-name.
      IF sy-subrc <> 0.
        CLEAR ls_filter.
        ls_filter-name = ls_value-name.
        INSERT ls_filter INTO TABLE result REFERENCE INTO lr_filter.
      ENDIF.
      INSERT ls_range INTO TABLE lr_filter->t_range.
    ENDLOOP.

  ENDMETHOD.

  METHOD read.

    DATA lt_variant TYPE ty_t_variant.

    lt_variant = load( app ).
    READ TABLE lt_variant INTO result WITH KEY name = name.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    result-values = resolve( values = result-values
                             today  = today ).

  ENDMETHOD.

  METHOD transport.

    DATA ls_old TYPE /z2ui5/cl_utk_layo_db=>ty_s_variant.

    ls_old = row_read( app  = app
                       name = name ).
    IF ls_old IS INITIAL.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING
          val = |Variant { name } not found|.
    ENDIF.
    /z2ui5/cl_utk_layo_db=>add_to_transport( guid      = ls_old-uuid
                                            transport = transport
                                            iv_commit = iv_commit ).

  ENDMETHOD.

ENDCLASS.
