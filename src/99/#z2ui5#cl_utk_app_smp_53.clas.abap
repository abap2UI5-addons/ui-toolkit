"! Sample: the selection framework. The app is its own data source (made-up
"! flights) - Variants opens the editor of its variants, Run selects with
"! one of them, Run by key registers the selection key UTK_SMP_53 and
"! selects through it, as a list or a tile would by the key alone; Keys
"! opens the maintenance of every selection key.
CLASS /z2ui5/cl_utk_app_smp_53 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.
    INTERFACES /z2ui5/if_utk_var_source.

    TYPES:
      BEGIN OF ty_s_flight,
        carrid TYPE string,
        connid TYPE string,
        fldate TYPE string,
        seats  TYPE i,
      END OF ty_s_flight.
    TYPES ty_t_flight TYPE STANDARD TABLE OF ty_s_flight WITH DEFAULT KEY.

    DATA mv_variant TYPE string.
    DATA mv_count   TYPE i.
    DATA mt_flight  TYPE ty_t_flight.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS on_event.
    METHODS view_display.
    METHODS take
      IMPORTING
        !data TYPE /z2ui5/if_utk_var_source=>ty_s_data.

    "! the made-up flights - around today, so that the dynamic dates find some
    CLASS-METHODS flights
      RETURNING
        VALUE(result) TYPE ty_t_flight.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_53 IMPLEMENTATION.

  METHOD /z2ui5/if_utk_var_source~fields.

    DATA temp1 TYPE /z2ui5/if_utk_var_source=>ty_t_field.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    CLEAR temp2.
    temp2-name = `CARRID`.
    temp2-text = `Airline`.
    temp2-kind = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-name = `CONNID`.
    temp2-text = `Connection`.
    temp2-kind = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-name = `FLDATE`.
    temp2-text = `Flight date`.
    temp2-kind = /z2ui5/cl_utk_var_store=>cs_kind-select_option.
    temp2-is_date = abap_true.
    INSERT temp2 INTO TABLE temp1.
    result = temp1.

  ENDMETHOD.

  METHOD /z2ui5/if_utk_var_source~read.

    DATA lt_flight TYPE ty_t_flight.
    DATA lr_flight TYPE REF TO ty_t_flight.

    lt_flight = flights( ).
    /z2ui5/cl_utk_util_context=>filter_itab( EXPORTING filter = selection-filter
                                            CHANGING  val    = lt_flight ).
    IF selection-max_rows > 0 AND lines( lt_flight ) > selection-max_rows.
      DELETE lt_flight FROM selection-max_rows + 1.
    ENDIF.
    result-count = lines( lt_flight ).
    IF selection-count_only = abap_true.
      RETURN.
    ENDIF.
    CREATE DATA lr_flight.
    lr_flight->* = lt_flight.
    result-head = lr_flight.

  ENDMETHOD.

  METHOD flights.

    DATA lv_day TYPE d.
    DATA lv_i   TYPE i.
      DATA temp3 TYPE /z2ui5/cl_utk_app_smp_53=>ty_s_flight.
      DATA temp1 TYPE /z2ui5/cl_utk_app_smp_53=>ty_s_flight-carrid.

    DO 10 TIMES.
      lv_i = sy-index.
      lv_day = sy-datum - 5 + lv_i.
      CLEAR temp3.
      IF lv_i MOD 2 = 0.
        temp1 = `LH`.
      ELSE.
        temp1 = `AA`.
      ENDIF.
      temp3-carrid = temp1.
      temp3-connid = |{ 400 + lv_i }|.
      temp3-fldate = |{ lv_day }|.
      temp3-seats = 100 + lv_i.
      INSERT temp3 INTO TABLE result.
    ENDDO.

  ENDMETHOD.

  METHOD take.

    FIELD-SYMBOLS <flight> TYPE ty_t_flight.

    mv_count = data-count.
    CLEAR mt_flight.
    IF data-head IS BOUND.
      ASSIGN data-head->* TO <flight>.
      mt_flight = <flight>.
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    DATA lx TYPE REF TO /z2ui5/cx_utk_util_error.
    DATA ls_key TYPE /z2ui5/cl_utk_var_sel=>ty_s_key.

    TRY.
        CASE client->get( )-event.

          WHEN `VARIANTS`.
            client->nav_app_call( /z2ui5/cl_utk_var_pop_edit=>factory( source  = me
                                                                      variant = mv_variant ) ).

          WHEN `RUN`.
            take( /z2ui5/cl_utk_var_sel=>run_variant( source  = me
                                                     variant = mv_variant ) ).
            view_display( ).

          WHEN `RUN_KEY`.
            ls_key-key     = `UTK_SMP_53`.
            ls_key-source  = /z2ui5/cl_utk_var_sel=>app_of_source( me ).
            ls_key-variant = mv_variant.
            ls_key-text    = `Sample 53`.
            /z2ui5/cl_utk_var_sel=>save( ls_key ).
            take( /z2ui5/cl_utk_var_sel=>run( ls_key-key ) ).
            view_display( ).

          WHEN `KEYS`.
            client->nav_app_call( /z2ui5/cl_utk_var_pop_keys=>factory( ) ).

          WHEN `BACK`.
            client->nav_app_leave( ).

        ENDCASE.
      CATCH /z2ui5/cx_utk_util_error INTO lx.
        client->message_box_display( text = lx->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD view_display.

    DATA view    TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page    TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA tab     TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA cells   TYPE REF TO /z2ui5/cl_ui5_view_builder.

    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Selection by Variant and Key`
            )->a( n = `navButtonPress` v = client->_event( `BACK` )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    tab = page->ele( `Table`
        )->a( n = `items` v = client->_bind( mt_flight ) ).

    tab->ele( `headerToolbar`
        )->ele( `OverflowToolbar`
        )->tag( `Label`
        )->a( n = `text` v = `Variant`
        )->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_variant )
        )->a( n = `width` v = `12rem`
        )->tag( `Button`
        )->a( n = `text`  v = `Variants`
        )->a( n = `icon`  v = `sap-icon://edit`
        )->a( n = `press` v = client->_event( `VARIANTS` )
        )->tag( `Button`
        )->a( n = `text`  v = `Run`
        )->a( n = `type`  v = `Emphasized`
        )->a( n = `press` v = client->_event( `RUN` )
        )->tag( `Button`
        )->a( n = `text`  v = `Run by key`
        )->a( n = `press` v = client->_event( `RUN_KEY` )
        )->tag( `Button`
        )->a( n = `text`  v = `Keys`
        )->a( n = `icon`  v = `sap-icon://key`
        )->a( n = `press` v = client->_event( `KEYS` )
        )->tag( `ToolbarSpacer`
        )->tag( `Text`
        )->a( n = `text` v = |{ client->_bind( mv_count ) } flights| ).

    columns = tab->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Airline` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Connection` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Flight date` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Seats` ).

    cells = tab->ele( `items`
        )->ele( `ColumnListItem`
        )->ele( `cells` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{CARRID}`
        )->tag( `Text`
        )->a( n = `text` v = `{CONNID}`
        )->tag( `Text`
        )->a( n = `text` v = `{FLDATE}`
        )->tag( `Text`
        )->a( n = `text` v = `{SEATS}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    DATA lo_edit TYPE REF TO /z2ui5/cl_utk_var_pop_edit.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      TRY.
          take( /z2ui5/cl_utk_var_sel=>run_variant( me ) ).
        CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
          " the sample's own source raises nothing
      ENDTRY.
      view_display( ).
      RETURN.
    ENDIF.

    IF client->check_on_nav_back( ) IS NOT INITIAL.
      " back from the editor: the variant shown last there
      TRY.
          lo_edit ?= client->get_app_prev( ).
          mv_variant = lo_edit->value_string( ).
        CATCH cx_root ##NO_HANDLER.
          " another app - nothing to take over
      ENDTRY.
      view_display( ).
      RETURN.
    ENDIF.

    IF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.

ENDCLASS.
