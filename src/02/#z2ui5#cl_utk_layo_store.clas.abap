"! Layouts of a list on the server - kept in table Z2UI5_UTK1 through
"! z2ui5_cl_utk_layo_db (CONTROL cv_control, HANDLE01 the app, HANDLE02 the
"! list; the columns in DATA: VISIBLE, SEQUENCE, SORTING, SORT_SEQ, TOTAL,
"! SUBTOTAL). A layout belongs to the user who saved it first;
"! shared every user sees it, protected only its owner changes or deletes
"! it, private nobody else touches it; the default is the owner's - every
"! user has one of his own. The texts of its refusals are set with
"! factory( texts ). Another store - another table, a RAP business object -
"! inherits from this class and redefines load( ), save( ), delete( ) and
"! check_sharing( ).
CLASS /z2ui5/cl_utk_layo_store DEFINITION PUBLIC CREATE PUBLIC.

  PUBLIC SECTION.
    " travels in the draft of the app that keeps it
    INTERFACES if_serializable_object.

    CONSTANTS:
      BEGIN OF cs_sort,
        ascending  TYPE string VALUE `ASC`,
        descending TYPE string VALUE `DESC`,
      END OF cs_sort.

    TYPES:
      "! a column of a layout: position from 1, sort cs_sort and sort_seq its
      "! rank among the sorted columns; text and numeric describe the column
      "! of the list and are not kept
      BEGIN OF ty_s_column,
        name     TYPE string,
        text     TYPE string,
        hidden   TYPE abap_bool,
        position TYPE i,
        sort     TYPE string,
        sort_seq TYPE i,
        sum      TYPE abap_bool,
        subtotal TYPE abap_bool,
        numeric  TYPE abap_bool,
      END OF ty_s_column.
    TYPES ty_t_column TYPE STANDARD TABLE OF ty_s_column WITH DEFAULT KEY.

    TYPES:
      "! a saved layout - is_default: the user's default layout
      BEGIN OF ty_s_saved,
        name       TYPE string,
        is_default TYPE abap_bool,
        layout     TYPE ty_t_column,
        shared     TYPE abap_bool,
        protected  TYPE abap_bool,
        owner      TYPE string,
        " the filter criteria of the list - one entry per column with its
        " range, as an ALV variant keeps them next to the columns
        filter     TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi,
      END OF ty_s_saved.
    TYPES ty_t_saved TYPE STANDARD TABLE OF ty_s_saved WITH DEFAULT KEY.

    "! the layouts of list handle of app the current user sees - the own
    "! ones first, then the shared ones of the other users
    METHODS load
      IMPORTING
        app           TYPE clike
        handle        TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_saved.

    "! save layout - refused when another user owns it and protected it or
    "! kept it private. A default layout takes the flag from the other
    "! layouts of the user
    METHODS save
      IMPORTING
        app    TYPE clike
        handle TYPE clike
        layout TYPE ty_s_saved.

    "! delete the layout name - refused when another user owns it and
    "! protected it; another user's private layout is left alone
    METHODS delete
      IMPORTING
        app    TYPE clike
        handle TYPE clike
        name   TYPE clike.

    "! the layout name of list handle of app into the transport request - a
    "! central layout moved with the customizing
    METHODS transport
      IMPORTING
        app       TYPE clike
        handle    TYPE clike
        name      TYPE clike
        transport TYPE /z2ui5/cl_utk_util_context=>ty_s_transport
        iv_commit TYPE abap_bool DEFAULT abap_true.

    "! does the store keep shared and protected layouts
    METHODS check_sharing
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the layouts of this store among the rows of Z2UI5_UTK1 (CONTROL)
    CONSTANTS cv_control TYPE string VALUE `ALV`.

    TYPES:
      "! the refusals - &1 the layout, &2 its owner
      BEGIN OF ty_s_texts,
        private   TYPE string,
        protected TYPE string,
      END OF ty_s_texts.

    "! the columns of a layout as z2ui5_cl_utk_layo_db keeps them
    TYPES ty_t_position TYPE /z2ui5/cl_utk_layo_db=>ty_t_position.

    CLASS-METHODS factory
      IMPORTING
        texts         TYPE ty_s_texts OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_layo_store.

    "! the positions of the columns of a layout - guid the layout
    CLASS-METHODS positions_of_columns
      IMPORTING
        guid          TYPE clike
        columns       TYPE /z2ui5/cl_utk_layo_store=>ty_t_column
      RETURNING
        VALUE(result) TYPE ty_t_position.

    "! the columns of a layout from its positions
    CLASS-METHODS columns_of_positions
      IMPORTING
        positions     TYPE ty_t_position
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_store=>ty_t_column.

  PROTECTED SECTION.
    DATA ms_texts TYPE ty_s_texts.

    CLASS-METHODS user
      RETURNING
        VALUE(result) TYPE string.

    "! the head of layout name of list handle of app - initial when none
    CLASS-METHODS head_read
      IMPORTING
        app           TYPE clike
        handle        TYPE clike
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE /z2ui5/utk1.

    METHODS refusal
      IMPORTING
        text          TYPE string
        name          TYPE clike
        owner         TYPE clike
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_layo_store IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT result.
    result->ms_texts = texts.
    IF result->ms_texts-private IS INITIAL.
      result->ms_texts-private = `Layout &1 is a private layout of user &2`.
    ENDIF.
    IF result->ms_texts-protected IS INITIAL.
      result->ms_texts-protected = `Layout &1 is protected by user &2`.
    ENDIF.

  ENDMETHOD.

  METHOD user.

    " sy-uname - as abap2UI5 keeps the owner of a draft; on ABAP Cloud the
    " technical name of the user
    result = sy-uname.

  ENDMETHOD.

  METHOD refusal.

    result = replace( val  = replace( val  = text
                                      sub  = `&1`
                                      with = name )
                      sub  = `&2`
                      with = owner ).

  ENDMETHOD.

  METHOD positions_of_columns.

    DATA ls_position TYPE /z2ui5/cl_utk_layo_db=>ty_s_position.

    DATA ls_column LIKE LINE OF columns.
      DATA temp1 TYPE xsdboolean.
    LOOP AT columns INTO ls_column.
      CLEAR ls_position.
      ls_position-guid     = guid.
      ls_position-pos_guid = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
      ls_position-fname    = to_upper( ls_column-name ).

      temp1 = boolc( ls_column-hidden = abap_false ).
      ls_position-visible  = temp1.
      ls_position-sequence = ls_column-position.
      ls_position-sort_seq = ls_column-sort_seq.
      ls_position-total    = ls_column-sum.
      ls_position-subtotal = ls_column-subtotal.
      CASE ls_column-sort.
        WHEN /z2ui5/cl_utk_layo_store=>cs_sort-ascending.
          ls_position-sorting = `ASCENDING`.
        WHEN /z2ui5/cl_utk_layo_store=>cs_sort-descending.
          ls_position-sorting = `DESCENDING`.
      ENDCASE.
      INSERT ls_position INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD columns_of_positions.

    DATA ls_column TYPE /z2ui5/cl_utk_layo_store=>ty_s_column.

    DATA ls_position LIKE LINE OF positions.
      DATA temp2 TYPE xsdboolean.
    LOOP AT positions INTO ls_position.
      CLEAR ls_column.
      ls_column-name     = ls_position-fname.

      temp2 = boolc( ls_position-visible = abap_false ).
      ls_column-hidden   = temp2.
      ls_column-position = ls_position-sequence.
      ls_column-sort_seq = ls_position-sort_seq.
      ls_column-sum      = ls_position-total.
      ls_column-subtotal = ls_position-subtotal.
      CASE ls_position-sorting.
        WHEN `ASCENDING`.
          ls_column-sort = /z2ui5/cl_utk_layo_store=>cs_sort-ascending.
        WHEN `DESCENDING`.
          ls_column-sort = /z2ui5/cl_utk_layo_store=>cs_sort-descending.
      ENDCASE.
      INSERT ls_column INTO TABLE result.
    ENDLOOP.
    SORT result BY position.

  ENDMETHOD.

  METHOD head_read.

    DATA lt_head TYPE /z2ui5/cl_utk_layo_db=>ty_t_head.

    DATA temp3 TYPE /z2ui5/cl_utk_layo_db=>ty_r_control.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp1 TYPE /z2ui5/cl_utk_layo_db=>ty_r_handle.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp5 TYPE /z2ui5/cl_utk_layo_db=>ty_r_handle.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp7 TYPE /z2ui5/cl_utk_layo_db=>ty_r_layout.
    DATA temp8 LIKE LINE OF temp7.
    CLEAR temp3.
    temp4-sign = `I`.
    temp4-option = `EQ`.
    temp4-low = cv_control.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp1.
    temp2-sign = `I`.
    temp2-option = `EQ`.
    temp2-low = to_upper( app ).
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp5.
    temp6-sign = `I`.
    temp6-option = `EQ`.
    temp6-low = to_upper( handle ).
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp7.
    temp8-sign = `I`.
    temp8-option = `EQ`.
    temp8-low = name.
    INSERT temp8 INTO TABLE temp7.
    lt_head = /z2ui5/cl_utk_layo_db=>select(
        control  = temp3
        handle01 = temp1
        handle02 = temp5
        layout   = temp7 ).
    READ TABLE lt_head INTO result INDEX 1.

  ENDMETHOD.

  METHOD check_sharing.

    result = abap_true.

  ENDMETHOD.

  METHOD load.

    DATA ls_saved TYPE /z2ui5/cl_utk_layo_store=>ty_s_saved.
    DATA lt_other TYPE /z2ui5/cl_utk_layo_store=>ty_t_saved.
    DATA lt_head  TYPE /z2ui5/cl_utk_layo_db=>ty_t_head.
    DATA ls_head  LIKE LINE OF lt_head.
    DATA lv_user  TYPE string.
    DATA temp5 TYPE /z2ui5/cl_utk_layo_db=>ty_r_control.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp3 TYPE /z2ui5/cl_utk_layo_db=>ty_r_handle.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp7 TYPE /z2ui5/cl_utk_layo_db=>ty_r_handle.
    DATA temp8 LIKE LINE OF temp7.

    lv_user = user( ).

    CLEAR temp5.
    temp6-sign = `I`.
    temp6-option = `EQ`.
    temp6-low = cv_control.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp3.
    temp4-sign = `I`.
    temp4-option = `EQ`.
    temp4-low = to_upper( app ).
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp7.
    temp8-sign = `I`.
    temp8-option = `EQ`.
    temp8-low = to_upper( handle ).
    INSERT temp8 INTO TABLE temp7.
    lt_head = /z2ui5/cl_utk_layo_db=>select(
        control  = temp5
        handle01 = temp3
        handle02 = temp7 ).
    SORT lt_head BY layout.

    " the own layouts first, then the shared ones of the other users
    LOOP AT lt_head INTO ls_head WHERE owner = lv_user OR uname IS INITIAL.
      CLEAR ls_saved.
      ls_saved-name      = ls_head-layout.
      ls_saved-owner     = ls_head-owner.
      ls_saved-shared    = boolc( ls_head-uname IS INITIAL ).
      ls_saved-protected = ls_head-protected.
      ls_saved-layout    = columns_of_positions( /z2ui5/cl_utk_layo_db=>positions( ls_head ) ).
      ls_saved-filter    = /z2ui5/cl_utk_layo_db=>filter( ls_head ).
      IF ls_head-owner = lv_user.
        ls_saved-is_default = ls_head-def.
        INSERT ls_saved INTO TABLE result.
      ELSE.
        INSERT ls_saved INTO TABLE lt_other.
      ENDIF.
    ENDLOOP.
    INSERT LINES OF lt_other INTO TABLE result.

  ENDMETHOD.

  METHOD save.

    DATA ls_head   TYPE /z2ui5/utk1.
    DATA lv_shared TYPE abap_bool.
    DATA lv_user   TYPE string.
    DATA ls_old    TYPE /z2ui5/utk1.

    lv_user = user( ).

    ls_old = head_read( app    = app
                        handle = handle
                        name   = layout-name ).
    IF ls_old IS NOT INITIAL.
      CASE /z2ui5/cl_utk_layo_db=>check_change( old  = ls_old
                                               user = lv_user ).
        WHEN /z2ui5/cl_utk_layo_db=>cs_refusal-private.
          RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
            EXPORTING
              val = refusal( text  = ms_texts-private
                             name  = layout-name
                             owner = ls_old-owner ).
        WHEN /z2ui5/cl_utk_layo_db=>cs_refusal-protected.
          RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
            EXPORTING
              val = refusal( text  = ms_texts-protected
                             name  = layout-name
                             owner = ls_old-owner ).
      ENDCASE.
      ls_head = ls_old.
    ELSE.
      ls_head-guid     = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
      ls_head-control  = cv_control.
      ls_head-handle01 = to_upper( app ).
      ls_head-handle02 = to_upper( handle ).
      ls_head-layout   = layout-name.
      ls_head-owner    = lv_user.
    ENDIF.

    " sharing, protection and default belong to the owner - another user
    " keeps them: a shared layout saved over stays in everyone's list
    IF ls_head-owner = lv_user.
      lv_shared         = layout-shared.
      ls_head-protected = layout-protected.
      ls_head-def       = layout-is_default.
    ELSE.
      lv_shared = boolc( ls_old-uname IS INITIAL ).
    ENDIF.
    IF lv_shared = abap_true.
      CLEAR ls_head-uname.
    ELSE.
      ls_head-uname = ls_head-owner.
    ENDIF.
    GET TIME STAMP FIELD ls_head-changed_at.
    ls_head-data = /z2ui5/cl_utk_layo_db=>data_of_positions(
                       positions = positions_of_columns( guid    = ls_head-guid
                                                         columns = layout-layout )
                       filter    = layout-filter ).

    " one default layout per user
    IF ls_head-owner = lv_user.
      /z2ui5/cl_utk_layo_db=>demote_defaults( head     = ls_head
                                             by_owner = abap_true ).
    ENDIF.

    /z2ui5/cl_utk_layo_db=>save( ls_head ).
    " abap2UI5 rolls back what an app leaves open after its main( )
    COMMIT WORK.

  ENDMETHOD.

  METHOD delete.

    DATA ls_old TYPE /z2ui5/utk1.

    ls_old = head_read( app    = app
                        handle = handle
                        name   = name ).
    IF ls_old IS INITIAL.
      RETURN.
    ENDIF.

    CASE /z2ui5/cl_utk_layo_db=>check_change( old  = ls_old
                                             user = user( ) ).
      WHEN /z2ui5/cl_utk_layo_db=>cs_refusal-private.
        " another user's private layout is none of this user's business
        RETURN.
      WHEN /z2ui5/cl_utk_layo_db=>cs_refusal-protected.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val = refusal( text  = ms_texts-protected
                           name  = name
                           owner = ls_old-owner ).
    ENDCASE.

    /z2ui5/cl_utk_layo_db=>delete( ls_old-guid ).
    COMMIT WORK.

  ENDMETHOD.

  METHOD transport.

    DATA ls_old TYPE /z2ui5/utk1.

    ls_old = head_read( app    = app
                        handle = handle
                        name   = name ).
    IF ls_old IS INITIAL.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING
          val = |Layout { name } not found|.
    ENDIF.
    /z2ui5/cl_utk_layo_db=>add_to_transport( guid      = ls_old-guid
                                            transport = transport
                                            iv_commit = iv_commit ).

  ENDMETHOD.

ENDCLASS.
