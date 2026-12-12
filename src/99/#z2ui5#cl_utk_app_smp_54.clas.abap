"! Sample: z2ui5_cl_utk_var_store - the variants of an app's own selection
"! fields. The fields are public attributes of the app: a parameter P_CARRID,
"! a date P_DATE and a select-option S_CONNID. values_of_object( ) reads
"! them into the values of a variant, save( ) keeps it, load( ) lists the
"! variants the user sees and values_to_object( ) writes a variant back into
"! the attributes - its dynamic dates resolved on today. values_of_range( )
"! is how the select-option becomes values; the page shows them.
CLASS /z2ui5/cl_utk_app_smp_54 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_row,
        name   TYPE string,
        text   TYPE string,
        owner  TYPE string,
        shared TYPE abap_bool,
        info   TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    " the selection fields - public, values_of_object( ) and
    " values_to_object( ) reach them by name
    DATA p_carrid TYPE string.
    DATA p_date   TYPE d.
    " abap2ui5lint-disable-next-line unbound-public-attribute -- read and written by name through z2ui5_cl_utk_var_store, which needs it PUBLIC
    DATA s_connid TYPE /z2ui5/cl_utk_util_context=>ty_t_range.

    DATA mv_connid  TYPE string.
    DATA mv_name    TYPE string.
    DATA mv_text    TYPE string.
    DATA mv_today   TYPE abap_bool.
    DATA mv_shared  TYPE abap_bool.
    DATA mv_sharing TYPE abap_bool.
    DATA mt_row     TYPE ty_t_row.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.
    METHODS variants_load.
    METHODS variant_save.
    METHODS variant_apply
      IMPORTING
        name TYPE string.
    METHODS variant_delete
      IMPORTING
        name TYPE string.
    METHODS connid_text.

    "! the key of the variants - the name of this class
    METHODS app_name
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_54 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
      DATA temp2 LIKE LINE OF temp1.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      p_carrid = `LH`.
      p_date   = sy-datum.
      CLEAR temp1.
      temp2-sign = `I`.
      temp2-option = `BT`.
      temp2-low = `0400`.
      temp2-high = `0500`.
      INSERT temp2 INTO TABLE temp1.
      s_connid = temp1.
      mv_sharing = /z2ui5/cl_utk_var_store=>factory( )->check_sharing( ).
      connid_text( ).
      variants_load( ).
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " true only on the way back from the popup - not on the first start
      " or on a restore, where get_app_prev( ) is no popup
      IF client->check_on_nav_back( ) IS NOT INITIAL.
        on_navigation( ).
      ENDIF.
      view_display( ).
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.


  METHOD on_event.

    DATA lt_arg TYPE string_table.
          FIELD-SYMBOLS <temp3> LIKE LINE OF lt_arg.
          DATA temp4 LIKE sy-tabix.
          FIELD-SYMBOLS <temp5> LIKE LINE OF lt_arg.
          DATA temp6 LIKE sy-tabix.

    lt_arg = client->get( )-t_event_arg.

    CASE client->get( )-event.
      WHEN `RANGE`.
        client->nav_app_call( /z2ui5/cl_utk_pop_range=>factory( s_connid ) ).
      WHEN `SAVE`.
        variant_save( ).
      WHEN `LOAD`.
        IF lt_arg IS NOT INITIAL.
          temp4 = sy-tabix.
          READ TABLE lt_arg INDEX 1 ASSIGNING <temp3>.
          sy-tabix = temp4.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          variant_apply( <temp3> ).
        ENDIF.
      WHEN `DELETE`.
        IF lt_arg IS NOT INITIAL.
          temp6 = sy-tabix.
          READ TABLE lt_arg INDEX 1 ASSIGNING <temp5>.
          sy-tabix = temp6.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          variant_delete( <temp5> ).
        ENDIF.
    ENDCASE.

  ENDMETHOD.


  METHOD on_navigation.

    DATA popup TYPE REF TO /z2ui5/cl_utk_pop_range.
    DATA range TYPE REF TO /z2ui5/cl_utk_util_context=>ty_t_range.

    popup ?= client->get_app_prev( ).
    IF popup->check_confirmed( ) = abap_false.
      RETURN.
    ENDIF.
    range ?= popup->value( ).
    s_connid = range->*.
    connid_text( ).

  ENDMETHOD.


  METHOD variants_load.

    DATA ls_variant TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.
    DATA ls_row     TYPE ty_s_row.
    DATA temp7 TYPE /z2ui5/cl_utk_var_store=>ty_t_variant.

    CLEAR mt_row.
    temp7 = /z2ui5/cl_utk_var_store=>factory( )->load( app_name( ) ).
    LOOP AT temp7 INTO ls_variant.
      CLEAR ls_row.
      ls_row-name   = ls_variant-name.
      ls_row-text   = ls_variant-text.
      ls_row-owner  = ls_variant-owner.
      ls_row-shared = ls_variant-shared.
      ls_row-info   = |{ lines( ls_variant-values ) } value(s)|.
      INSERT ls_row INTO TABLE mt_row.
    ENDLOOP.

  ENDMETHOD.


  METHOD variant_save.

    DATA ls_variant TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.
    DATA lx_error   TYPE REF TO /z2ui5/cx_utk_util_error.
    FIELD-SYMBOLS <value> TYPE /z2ui5/cl_utk_var_store=>ty_s_value.
    DATA temp8 TYPE string_table.

    IF mv_name IS INITIAL.
      client->message_toast_display( `Enter a name for the variant` ).
      RETURN.
    ENDIF.

    ls_variant-name   = mv_name.
    ls_variant-text   = mv_text.
    ls_variant-shared = mv_shared.
    " the current values of the selection fields, by their names
    CLEAR temp8.
    INSERT `P_CARRID` INTO TABLE temp8.
    INSERT `P_DATE` INTO TABLE temp8.
    INSERT `S_CONNID` INTO TABLE temp8.
    ls_variant-values = /z2ui5/cl_utk_var_store=>values_of_object(
                            app   = me
                            names = temp8 ).

    " a dynamic date is kept instead of the date of today - loaded
    " tomorrow, the variant brings tomorrow's date
    IF mv_today = abap_true.
      LOOP AT ls_variant-values ASSIGNING <value> WHERE name = `P_DATE`.
        <value>-dynamic = /z2ui5/cl_utk_var_store=>cs_dynamic-today.
      ENDLOOP.
    ENDIF.

    TRY.
        /z2ui5/cl_utk_var_store=>factory( )->save( app     = app_name( )
                                                  variant = ls_variant ).
      CATCH /z2ui5/cx_utk_util_error INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
        RETURN.
    ENDTRY.

    variants_load( ).
    view_display( ).
    client->message_toast_display( |Variant { mv_name } saved| ).

  ENDMETHOD.


  METHOD variant_apply.

    DATA lt_variant TYPE /z2ui5/cl_utk_var_store=>ty_t_variant.
    DATA ls_variant TYPE /z2ui5/cl_utk_var_store=>ty_s_variant.

    lt_variant = /z2ui5/cl_utk_var_store=>factory( )->load( app_name( ) ).
    READ TABLE lt_variant INTO ls_variant WITH KEY name = name.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    " the attribute decides: P_CARRID and P_DATE take low, S_CONNID is
    " cleared and takes a range line per value
    /z2ui5/cl_utk_var_store=>values_to_object( app    = me
                                              values = ls_variant-values ).

    mv_name   = ls_variant-name.
    mv_text   = ls_variant-text.
    mv_shared = ls_variant-shared.
    CLEAR mv_today.
    READ TABLE ls_variant-values TRANSPORTING NO FIELDS WITH KEY name    = `P_DATE`
                                                                 dynamic = /z2ui5/cl_utk_var_store=>cs_dynamic-today.
    IF sy-subrc = 0.
      mv_today = abap_true.
    ENDIF.
    connid_text( ).
    view_display( ).
    client->message_toast_display( |Variant { name } loaded| ).

  ENDMETHOD.


  METHOD variant_delete.

    DATA lx_error TYPE REF TO /z2ui5/cx_utk_util_error.

    TRY.
        /z2ui5/cl_utk_var_store=>factory( )->delete( app  = app_name( )
                                                    name = name ).
      CATCH /z2ui5/cx_utk_util_error INTO lx_error.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
        RETURN.
    ENDTRY.

    variants_load( ).
    view_display( ).
    client->message_toast_display( |Variant { name } deleted| ).

  ENDMETHOD.


  METHOD connid_text.

    DATA ls_value TYPE /z2ui5/cl_utk_var_store=>ty_s_value.
    DATA temp10 TYPE /z2ui5/cl_utk_var_store=>ty_t_value.

    " the select-option as the values a variant keeps of it - an empty one
    " is a single line without sign
    CLEAR mv_connid.
    temp10 = /z2ui5/cl_utk_var_store=>values_of_range( name = `S_CONNID` range = s_connid ).
    LOOP AT temp10 INTO ls_value.
      IF ls_value-sign IS INITIAL.
        mv_connid = `(empty)`.
        CONTINUE.
      ENDIF.
      IF mv_connid IS NOT INITIAL.
        mv_connid = mv_connid && `; `.
      ENDIF.
      mv_connid = |{ mv_connid }{ ls_value-sign } { ls_value-option } { ls_value-low }|.
      IF ls_value-high IS NOT INITIAL.
        mv_connid = |{ mv_connid } - { ls_value-high }|.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.


  METHOD app_name.

    result = cl_abap_classdescr=>get_class_name( me ).
    result = shift_left( val = result
                         sub = `\CLASS=` ).

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA form TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA table TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA columns TYPE REF TO /z2ui5/cl_ui5_view_builder.

    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Variants of the App's Fields`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    form = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    form->tag( `Title`
        )->a( n = `text` v = `Selection`
        )->tag( `Label`
        )->a( n = `text`     v = `Airline (P_CARRID)`
        )->a( n = `labelFor` v = `inpCarrid`
        )->tag( `Input`
        )->a( n = `id`    v = `inpCarrid`
        )->a( n = `value` v = client->_bind( p_carrid )
        )->tag( `Label`
        )->a( n = `text`     v = `Date (P_DATE)`
        )->a( n = `labelFor` v = `dpDate`
        )->tag( `DatePicker`
        )->a( n = `id`          v = `dpDate`
        )->a( n = `value`       v = client->_bind( p_date )
        )->a( n = `valueFormat` v = `yyyyMMdd`
        )->tag( `CheckBox`
        )->a( n = `text`     v = `Save the date as TODAY - a dynamic date`
        )->a( n = `selected` v = client->_bind( mv_today )
        )->tag( `Label`
        )->a( n = `text`     v = `Connection (S_CONNID)`
        )->a( n = `labelFor` v = `inpConnid`
        )->tag( `Input`
        )->a( n = `id`       v = `inpConnid`
        )->a( n = `value`    v = client->_bind( mv_connid )
        )->a( n = `editable` v = `false`
        )->tag( `Button`
        )->a( n = `text`  v = `Select-Options...`
        )->a( n = `press` v = client->_event( `RANGE` ) ).

    form->tag( `Title`
        )->a( n = `text` v = `Save as Variant`
        )->tag( `Label`
        )->a( n = `text`     v = `Name`
        )->a( n = `labelFor` v = `inpName`
        )->tag( `Input`
        )->a( n = `id`    v = `inpName`
        )->a( n = `value` v = client->_bind( mv_name )
        )->tag( `Label`
        )->a( n = `text`     v = `Description`
        )->a( n = `labelFor` v = `inpText`
        )->tag( `Input`
        )->a( n = `id`    v = `inpText`
        )->a( n = `value` v = client->_bind( mv_text )
        )->tag( `CheckBox`
        )->a( n = `text`     v = `Shared - every user sees it`
        )->a( n = `selected` v = client->_bind( mv_shared )
        )->a( n = `enabled`  b = mv_sharing
        )->tag( `Button`
        )->a( n = `text`  v = `Save`
        )->a( n = `type`  v = `Emphasized`
        )->a( n = `press` v = client->_event( `SAVE` ) ).

    table = page->ele( `Table`
        )->a( n = `headerText` v = `Variants`
        )->a( n = `items`      v = client->_bind( mt_row ) ).

    columns = table->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Name` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Description` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Owner` ).
    columns->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Values` ).
    columns->tag( `Column` ).
    columns->tag( `Column` ).

    table->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells`
                )->tag( `Text`
                )->a( n = `text` v = `{NAME}`
                )->tag( `Text`
                )->a( n = `text` v = `{TEXT}`
                )->tag( `Text`
                )->a( n = `text` v = `{OWNER}`
                )->tag( `Text`
                )->a( n = `text` v = `{INFO}`
                )->tag( `Button`
                )->a( n = `text`  v = `Load`
                )->a( n = `press` v = client->_event( val = `LOAD`
                                                      arg = `${NAME}` )
                )->tag( `Button`
                )->a( n = `icon`    v = `sap-icon://delete`
                )->a( n = `tooltip` v = `Delete`
                )->a( n = `press`   v = client->_event( val = `DELETE`
                                                        arg = `${NAME}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
