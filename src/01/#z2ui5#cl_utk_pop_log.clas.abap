"! The messages of an application log - what BAL_DSP_LOG_DISPLAY shows in
"! SAP GUI: the log of an object, subobject and external number, its
"! messages filtered by type.
"!   client->nav_app_call( z2ui5_cl_utk_pop_log=>factory( i_object    = `ZMY_APP`
"!                                                       i_subobject = `IMPORT`
"!                                                       i_id        = lv_run ) ).
"! factory_by_handle( ) shows exactly one log, by the handle bal_search
"! returned; factory_by_msg( ) shows messages the caller has already. Embedded
"! (mo_parent_view set) it is the message list inside a host page - the
"! application log tool of app-basis-tools shows it that way.
CLASS /z2ui5/cl_utk_pop_log DEFINITION PUBLIC.

  PUBLIC SECTION.
    " abap2ui5lint-disable unbound-public-attribute -- a popup's attributes are its interface to the app that called it, which reads them once the popup returns
    INTERFACES /z2ui5/if_app.
    " check_confirmed( ) - always (it only shows); value( ) - REF TO
    " z2ui5_cl_utk_util_context=>ty_t_msg, the messages of the log;
    " value_string( ) - empty
    "! abap_true - the popup only shows something
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.
    "! a reference to the messages, z2ui5_cl_utk_util_context=>ty_t_msg
    METHODS value
      RETURNING
        VALUE(result) TYPE REF TO data.
    "! empty - the popup has no single value
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.

    CONSTANTS:
      BEGIN OF cs_event,
        filter TYPE string VALUE `LOG_FILTER`,
        close  TYPE string VALUE `LOG_CLOSE`,
      END OF cs_event.

    TYPES:
      BEGIN OF ty_s_row,
        type  TYPE string,
        "! the type as a word, and the ValueState that colours it
        kind  TYPE string,
        state TYPE string,
        text  TYPE string,
        "! message class and number
        msgno TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    "! the log of an object, subobject and external number (bal_read)
    CLASS-METHODS factory
      IMPORTING
        i_object        TYPE clike
        i_subobject     TYPE clike OPTIONAL
        i_id            TYPE clike OPTIONAL
        i_title         TYPE string DEFAULT `Application Log`
      RETURNING
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_pop_log.

    "! one log, by the handle bal_search returned (bal_read_by_handle) -
    "! factory( ) shows every log of the object, subobject and number
    CLASS-METHODS factory_by_handle
      IMPORTING
        i_log_handle    TYPE clike
        i_title         TYPE string DEFAULT `Application Log`
      RETURNING
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_pop_log.

    "! messages the caller already has
    CLASS-METHODS factory_by_msg
      IMPORTING
        i_messages      TYPE /z2ui5/cl_utk_util_context=>ty_t_msg
        i_title         TYPE string DEFAULT `Messages`
      RETURNING
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_pop_log.

    "! the kind of message the list shows, the key of the filter button:
    "! empty all, Error (types E, A and X), Warning, Information, Success
    DATA mv_filter TYPE string.
    "! the rows shown
    DATA mt_row    TYPE ty_t_row.
    "! the counts in the filter buttons
    DATA mv_count_all     TYPE i.
    DATA mv_count_error   TYPE i.
    DATA mv_count_warning TYPE i.
    DATA mv_count_info    TYPE i.
    DATA mv_count_success TYPE i.
    "! a message above the list where the log could not be read
    DATA mv_info  TYPE string.

    " embedded mode: with mo_parent_view set by the host, the list renders
    " into the host's page - no popup, no Close, no nav_app_leave( )
    "! embedded mode: set by the host before main( ) - the node the app appends
    "! its content to; unbound, the app is a popup
    DATA mo_parent_view  TYPE REF TO /z2ui5/cl_ui5_view_builder. " abap2ui5lint-disable-line nonserializable-attribute -- the host sets it before every main( )
    "! set by the app: the host must display its view again - the host
    "! clears it after reading it
    DATA mv_view_display TYPE abap_bool.

    "! the row of a message: type as word and value state
    CLASS-METHODS row_by_msg
      IMPORTING
        is_msg        TYPE /z2ui5/cl_utk_util_context=>ty_s_msg
      RETURNING
        VALUE(result) TYPE ty_s_row.

  PROTECTED SECTION.
    DATA client      TYPE REF TO /z2ui5/if_client.
    DATA title       TYPE string.
    DATA object      TYPE string.
    DATA subobject   TYPE string.
    DATA id          TYPE string.
    DATA log_handle  TYPE string.
    DATA mt_msg      TYPE /z2ui5/cl_utk_util_context=>ty_t_msg.
    DATA mv_by_msg   TYPE abap_bool.
    DATA embed_initialized TYPE abap_bool.

    METHODS on_init.
    METHODS rows_build.
    METHODS display.
    METHODS render_content
      IMPORTING
        io_parent TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_pop_log IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT r_result.
    r_result->title     = i_title.
    r_result->object    = i_object.
    r_result->subobject = i_subobject.
    r_result->id        = i_id.

  ENDMETHOD.

  METHOD factory_by_handle.

    CREATE OBJECT r_result.
    r_result->title      = i_title.
    r_result->log_handle = i_log_handle.

  ENDMETHOD.

  METHOD factory_by_msg.

    CREATE OBJECT r_result.
    r_result->title     = i_title.
    r_result->mt_msg    = i_messages.
    r_result->mv_by_msg = abap_true.

  ENDMETHOD.

  METHOD row_by_msg.

    result-type  = to_upper( is_msg-type ).
    result-text  = is_msg-text.
    IF is_msg-id IS NOT INITIAL.
      result-msgno = |{ is_msg-id } { is_msg-no }|.
    ENDIF.
    CASE result-type.
      WHEN `E` OR `A` OR `X`.
        result-kind  = `Error`.
        result-state = `Error`.
      WHEN `W`.
        result-kind  = `Warning`.
        result-state = `Warning`.
      WHEN `S`.
        result-kind  = `Success`.
        result-state = `Success`.
      WHEN OTHERS.
        result-kind  = `Information`.
        result-state = `Information`.
    ENDCASE.

  ENDMETHOD.

  METHOD on_init.

    DATA lx_error TYPE REF TO cx_root.

    IF mv_by_msg = abap_false AND log_handle IS NOT INITIAL.
      TRY.
          mt_msg = /z2ui5/cl_utk_util_context=>bal_read_by_handle( log_handle ).
          IF mt_msg IS INITIAL.
            mv_info = `The log has no messages`.
          ENDIF.
        CATCH cx_root INTO lx_error.
          mv_info = lx_error->get_text( ).
      ENDTRY.
    ELSEIF mv_by_msg = abap_false.
      TRY.
          mt_msg = /z2ui5/cl_utk_util_context=>bal_read( object    = object
                                                        subobject = subobject
                                                        id        = id ).
          IF mt_msg IS INITIAL.
            mv_info = |No log of { object } { subobject } { id }|.
          ENDIF.
        CATCH cx_root INTO lx_error.
          mv_info = lx_error->get_text( ).
      ENDTRY.
    ENDIF.
    rows_build( ).

  ENDMETHOD.

  METHOD rows_build.

    DATA ls_msg TYPE /z2ui5/cl_utk_util_context=>ty_s_msg.
    DATA ls_row TYPE ty_s_row.

    CLEAR: mt_row, mv_count_all, mv_count_error, mv_count_warning, mv_count_info, mv_count_success.
    LOOP AT mt_msg INTO ls_msg.
      ls_row = row_by_msg( ls_msg ).
      mv_count_all = mv_count_all + 1.
      CASE ls_row-kind.
        WHEN `Error`.
          mv_count_error = mv_count_error + 1.
        WHEN `Warning`.
          mv_count_warning = mv_count_warning + 1.
        WHEN `Success`.
          mv_count_success = mv_count_success + 1.
        WHEN OTHERS.
          mv_count_info = mv_count_info + 1.
      ENDCASE.
      IF mv_filter IS NOT INITIAL AND ls_row-kind <> mv_filter.
        CONTINUE.
      ENDIF.
      INSERT ls_row INTO TABLE mt_row.
    ENDLOOP.

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF mo_parent_view IS BOUND.
      IF embed_initialized = abap_false.
        embed_initialized = abap_true.
        on_init( ).
        mv_view_display = abap_true.
      ELSEIF client->get_event( ) = cs_event-filter.
        rows_build( ).
        mv_view_display = abap_true.
      ENDIF.
      display( ).
      RETURN.
    ENDIF.

    IF client->check_on_init( ) IS NOT INITIAL.
      on_init( ).
      display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      display( ).
      RETURN.
    ENDIF.

    CASE client->get_event( ).
      WHEN cs_event-filter.
        rows_build( ).
        display( ).
      WHEN cs_event-close.
        client->popup_destroy( ).
        client->nav_app_leave( ).
    ENDCASE.

  ENDMETHOD.

  METHOD display.

    DATA popup  TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA dialog TYPE REF TO /z2ui5/cl_ui5_view_builder.

    IF mo_parent_view IS BOUND.
      render_content( mo_parent_view ).
      RETURN.
    ENDIF.

    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core` ).

    dialog = popup->ele( `Dialog`
        )->a( n = `title`         t = title
        )->a( n = `contentWidth`  v = `60rem`
        )->a( n = `contentHeight` v = `70%`
        )->a( n = `afterClose`    v = client->_event( cs_event-close ) ).

    render_content( dialog->ele( `content` ) ).

    dialog->ele( `buttons`
        )->tag( `Button`
            )->a( n = `text`  v = `Close`
            )->a( n = `press` v = client->_event( cs_event-close ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD render_content.

    DATA content TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA table   TYPE REF TO /z2ui5/cl_ui5_view_builder.

    content = io_parent->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_info IS NOT INITIAL.
      content->tag( `MessageStrip`
          )->a( n = `text`     t = mv_info
          )->a( n = `type`     v = `Information`
          )->a( n = `showIcon` v = `true`
          )->a( n = `class`    v = `sapUiSmallMarginBottom` ).
    ENDIF.

    content->ele( `SegmentedButton`
        )->a( n = `selectedKey`     v = client->_bind( mv_filter )
        )->a( n = `selectionChange` v = client->_event( cs_event-filter )
        )->ele( `items`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`  v = ``
                )->a( n = `text` t = |All ({ mv_count_all })|
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`  v = `Error`
                )->a( n = `icon` v = `sap-icon://message-error`
                )->a( n = `text` t = |{ mv_count_error }|
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`  v = `Warning`
                )->a( n = `icon` v = `sap-icon://message-warning`
                )->a( n = `text` t = |{ mv_count_warning }|
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`  v = `Information`
                )->a( n = `icon` v = `sap-icon://message-information`
                )->a( n = `text` t = |{ mv_count_info }|
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`  v = `Success`
                )->a( n = `icon` v = `sap-icon://message-success`
                )->a( n = `text` t = |{ mv_count_success }| ).

    table = content->ele( `Table`
        )->a( n = `noDataText` v = `No messages`
        )->a( n = `items`      v = client->_bind( mt_row ) ).

    table->ele( `columns`
        )->ele( `Column`
            )->a( n = `width` v = `8rem`
            )->tag( `Text`
                )->a( n = `text` v = `Type`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Message`
        )->end(
        )->ele( `Column`
            )->a( n = `width`          v = `10rem`
            )->a( n = `minScreenWidth` v = `Tablet`
            )->a( n = `demandPopin`    v = `true`
            )->tag( `Text`
                )->a( n = `text` v = `Message Class / Number` ).

    table->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells`
                )->tag( `ObjectStatus`
                    )->a( n = `text`  v = `{KIND}`
                    )->a( n = `state` v = `{STATE}`
                )->tag( `Text`
                    )->a( n = `text` v = `{TEXT}`
                )->tag( `Text`
                    )->a( n = `text` v = `{MSGNO}` ).

  ENDMETHOD.

  METHOD check_confirmed.

    result = abap_true.

  ENDMETHOD.

  METHOD value.

    GET REFERENCE OF mt_msg INTO result.

  ENDMETHOD.

  METHOD value_string.

    CLEAR result.

  ENDMETHOD.

ENDCLASS.
