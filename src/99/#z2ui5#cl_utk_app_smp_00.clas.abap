"! Sample: the start page of the samples - every popup, layout and
"! selection variant sample of the toolkit, one click away. Opens the
"! sample app of the chosen entry.
CLASS /z2ui5/cl_utk_app_smp_00 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_sample,
        key  TYPE string,
        text TYPE string,
        info TYPE string,
      END OF ty_s_sample.
    TYPES ty_t_sample TYPE STANDARD TABLE OF ty_s_sample WITH DEFAULT KEY.

    DATA mt_sample TYPE ty_t_sample.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_00 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mt_sample = VALUE #(
                         ( key = `01` text = `Value Help` info = `pop_val_help` )
                         ( key = `02` text = `Search Help` info = `pop_shlp` )
                         ( key = `03` text = `Image Edit` info = `pop_img_edit, its options` )
                         ( key = `04` text = `HTML` info = `pop_html` )
                         ( key = `05` text = `To Confirm` info = `pop_confirm` )
                         ( key = `06` text = `To Inform` info = `pop_inform` )
                         ( key = `07` text = `To Select` info = `pop_select, pop_table` )
                         ( key = `08` text = `Messages` info = `pop_error, pop_messages` )
                         ( key = `09` text = `Textedit` info = `pop_textedit` )
                         ( key = `10` text = `Input Value` info = `pop_input` )
                         ( key = `11` text = `File Upload` info = `pop_file_ul` )
                         ( key = `12` text = `PDF` info = `pop_pdf` )
                         ( key = `13` text = `PDF Multi Page` info = `pop_pdf` )
                         ( key = `14` text = `Popups embedded in a page` info = `pop_log, pop_chat, pop_attach, pop_dtelsrch, pop_msg_srch: mo_parent_view` )
                         ( key = `15` text = `Table` info = `pop_table` )
                         ( key = `16` text = `File Download` info = `pop_file_dl` )
                         ( key = `17` text = `To Select With Event` info = `pop_select, pop_table` )
                         ( key = `18` text = `Demo Output` info = `pop_demo_out: popup, stretched popup, page` )
                         ( key = `19` text = `Attachments in a store of the app` info = `pop_attach, if_utk_pop_store` )
                         ( key = `20` text = `Search help by name with prefilled fields` info = `pop_shlp` )
                         ( key = `21` text = `Popup options` info = `factory parameters of pop_confirm, _decide, _file_ul, _table, _select, _values, _textedit, _range, _mail, _print, _msg_srch, _file_dl` )
                         ( key = `22` text = `Calculator` info = `pop_calc` )
                         ( key = `23` text = `Data Element Search` info = `pop_dtelsrch` )
                         ( key = `24` text = `Message Search` info = `pop_msg_srch` )
                         ( key = `25` text = `Message popover` info = `pop_popover` )
                         ( key = `26` text = `Attachments` info = `pop_attach` )
                         ( key = `27` text = `Chat` info = `pop_chat` )
                         ( key = `28` text = `Show Data` info = `pop_data` )
                         ( key = `29` text = `To Decide` info = `pop_decide` )
                         ( key = `30` text = `Execute in Background` info = `pop_job: report and variant, job template and parameters` )
                         ( key = `31` text = `Application Log` info = `pop_log: factory, factory_by_msg, factory_by_handle` )
                         ( key = `32` text = `Send as Mail` info = `pop_mail` )
                         ( key = `33` text = `Choose a Month` info = `pop_month` )
                         ( key = `34` text = `Print Parameters` info = `pop_print` )
                         ( key = `35` text = `Select-Options` info = `pop_range, its row and text helpers` )
                         ( key = `36` text = `Transport Request` info = `pop_show_tr, add_data_to_transport` )
                         ( key = `37` text = `Get Values` info = `pop_values` )
                         ( key = `38` text = `Import a Spreadsheet` info = `pop_import: fields, check, date order, preview rows` )
                         ( key = `39` text = `Export to Excel` info = `pop_export, columns_by_tab, xlsx_by_columns` )
                         ( key = `41` text = `Layout - Table with cell controls and the table options` info = `layo_manager, layo_builder=>xml_build_table, layo_pop, utk_s_*` )
                         ( key = `42` text = `Layout - Simple form` info = `layo_manager, layo_pop` )
                         ( key = `43` text = `Layout - Table from a database table, its layouts by code` info = `layo_pop=>factory tabs, layo_manager=>choose_layout, factory_by_guid, copy_layouts` )
                         ( key = `44` text = `Layout - Form from a database record` info = `layo_manager, layo_pop` )
                         ( key = `45` text = `Layout - Table and form on one page` info = `layo_manager, layo_pop` )
                         ( key = `46` text = `Layout - Any view (generic mode)` info = `layo_manager=>factory_generic, register, register_by_xml, layo_builder` )
                         ( key = `47` text = `Popup to Select with Layout, several rows or one` info = `layo_pop_sel` )
                         ( key = `48` text = `Layout store of a list` info = `layo_store: save, load, delete, transport` )
                         ( key = `49` text = `Layout authorization hook` info = `if_utk_layo_auth, layo_auth, layo_manager=>select_layouts_by_range` )
                         ( key = `51` text = `Select-Options inline` info = `var_filter, var_pop_read, var_pop_save` )
                         ( key = `52` text = `Filter popup` info = `pop_filter` )
                         ( key = `53` text = `Variant editor and selection by key` info = `var_pop_edit, var_sel` )
                         ( key = `54` text = `Variants of the app's own fields` info = `var_store` )
                         ( key = `55` text = `Select-Options and variants of the app` info = `var_filter=>factory_by_filter, var_pop_read, var_pop_save, pop_filter=>factory` )
                         ( key = `56` text = `Variants and selection keys by code` info = `var_store=>dynamic_value, resolve, filter_of_values, transport, var_sel=>keys, delete, transport` )
                         ( key = `57` text = `Search fields of a list` info = `var_filter=>factory_by_fields: labels, language, variants of the app` )
                         ( key = `62` text = `Customer directory` info = `crud_db: create, edit and delete personal records` )
                         ( key = `61` text = `Message strip` info = `msg_strip: set, set_by_msg, clear, set_output` ) ).
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.


  METHOD on_event.

    DATA lt_arg TYPE string_table.
    DATA lo_app TYPE REF TO /z2ui5/if_app.

    IF client->check_on_event( `OPEN` ) IS INITIAL.
      RETURN.
    ENDIF.

    lt_arg = client->get( )-t_event_arg.
    IF lt_arg IS INITIAL.
      RETURN.
    ENDIF.

    " the key comes from the browser - only a sample of the list is started
    CASE lt_arg[ 1 ].
      WHEN `01`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_01.
      WHEN `02`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_02.
      WHEN `03`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_03.
      WHEN `04`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_04.
      WHEN `05`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_05.
      WHEN `06`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_06.
      WHEN `07`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_07.
      WHEN `08`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_08.
      WHEN `09`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_09.
      WHEN `10`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_10.
      WHEN `11`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_11.
      WHEN `12`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_12.
      WHEN `13`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_13.
      WHEN `14`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_14.
      WHEN `15`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_15.
      WHEN `16`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_16.
      WHEN `17`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_17.
      WHEN `18`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_18.
      WHEN `19`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_19.
      WHEN `20`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_20.
      WHEN `21`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_21.
      WHEN `22`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_22.
      WHEN `23`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_23.
      WHEN `24`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_24.
      WHEN `25`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_25.
      WHEN `26`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_26.
      WHEN `27`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_27.
      WHEN `28`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_28.
      WHEN `29`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_29.
      WHEN `30`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_30.
      WHEN `31`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_31.
      WHEN `32`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_32.
      WHEN `33`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_33.
      WHEN `34`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_34.
      WHEN `35`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_35.
      WHEN `36`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_36.
      WHEN `37`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_37.
      WHEN `38`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_38.
      WHEN `39`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_39.
      WHEN `41`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_41.
      WHEN `42`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_42.
      WHEN `43`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_43.
      WHEN `44`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_44.
      WHEN `45`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_45.
      WHEN `46`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_46.
      WHEN `47`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_47.
      WHEN `48`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_48.
      WHEN `49`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_49.
      WHEN `51`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_51.
      WHEN `52`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_52.
      WHEN `53`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_53.
      WHEN `54`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_54.
      WHEN `55`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_55.
      WHEN `56`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_56.
      WHEN `57`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_57.
      WHEN `62`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_62.
      WHEN `61`.
        CREATE OBJECT lo_app TYPE /z2ui5/cl_utk_app_smp_61.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
    client->nav_app_call( lo_app ).

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.

    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - ui-toolkit Samples`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->ele( `List`
                )->a( n = `headerText` v = `Choose a sample`
                )->a( n = `items`      v = client->_bind( mt_sample )
                )->tag( `StandardListItem`
                    )->a( n = `title`       v = `{TEXT}`
                    )->a( n = `description` v = `{INFO}`
                    )->a( n = `info`        v = `{KEY}`
                    )->a( n = `type`        v = `Navigation`
                    )->a( n = `press`       v = client->_event( val = `OPEN`
                                                                arg = `${KEY}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
