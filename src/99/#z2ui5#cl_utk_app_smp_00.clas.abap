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
      DATA temp1 TYPE /z2ui5/cl_utk_app_smp_00=>ty_t_sample.
      DATA temp2 LIKE LINE OF temp1.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      CLEAR temp1.
      temp2-key = `01`.
      temp2-text = `Value Help`.
      temp2-info = `pop_val_help`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `02`.
      temp2-text = `Search Help`.
      temp2-info = `pop_shlp`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `03`.
      temp2-text = `Image Edit`.
      temp2-info = `pop_img_edit, its options`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `04`.
      temp2-text = `HTML`.
      temp2-info = `pop_html`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `05`.
      temp2-text = `To Confirm`.
      temp2-info = `pop_confirm`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `06`.
      temp2-text = `To Inform`.
      temp2-info = `pop_inform`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `07`.
      temp2-text = `To Select`.
      temp2-info = `pop_select, pop_table`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `08`.
      temp2-text = `Messages`.
      temp2-info = `pop_error, pop_messages`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `09`.
      temp2-text = `Textedit`.
      temp2-info = `pop_textedit`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `10`.
      temp2-text = `Input Value`.
      temp2-info = `pop_input`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `11`.
      temp2-text = `File Upload`.
      temp2-info = `pop_file_ul`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `12`.
      temp2-text = `PDF`.
      temp2-info = `pop_pdf`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `13`.
      temp2-text = `PDF Multi Page`.
      temp2-info = `pop_pdf`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `14`.
      temp2-text = `Popups embedded in a page`.
      temp2-info = `pop_log, pop_chat, pop_attach, pop_dtelsrch, pop_msg_srch: mo_parent_view`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `15`.
      temp2-text = `Table`.
      temp2-info = `pop_table`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `16`.
      temp2-text = `File Download`.
      temp2-info = `pop_file_dl`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `17`.
      temp2-text = `To Select With Event`.
      temp2-info = `pop_select, pop_table`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `18`.
      temp2-text = `Demo Output`.
      temp2-info = `pop_demo_out: popup, stretched popup, page`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `19`.
      temp2-text = `Attachments in a store of the app`.
      temp2-info = `pop_attach, if_utk_pop_store`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `20`.
      temp2-text = `Search help by name with prefilled fields`.
      temp2-info = `pop_shlp`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `21`.
      temp2-text = `Popup options`.
      temp2-info = `factory parameters of pop_confirm, _decide, _file_ul, _table, _select, _values, _textedit, _range, _mail, _print, _msg_srch, _file_dl`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `22`.
      temp2-text = `Calculator`.
      temp2-info = `pop_calc`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `23`.
      temp2-text = `Data Element Search`.
      temp2-info = `pop_dtelsrch`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `24`.
      temp2-text = `Message Search`.
      temp2-info = `pop_msg_srch`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `25`.
      temp2-text = `Message popover`.
      temp2-info = `pop_popover`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `26`.
      temp2-text = `Attachments`.
      temp2-info = `pop_attach`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `27`.
      temp2-text = `Chat`.
      temp2-info = `pop_chat`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `28`.
      temp2-text = `Show Data`.
      temp2-info = `pop_data`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `29`.
      temp2-text = `To Decide`.
      temp2-info = `pop_decide`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `30`.
      temp2-text = `Execute in Background`.
      temp2-info = `pop_job: report and variant, job template and parameters`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `31`.
      temp2-text = `Application Log`.
      temp2-info = `pop_log: factory, factory_by_msg, factory_by_handle`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `32`.
      temp2-text = `Send as Mail`.
      temp2-info = `pop_mail`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `33`.
      temp2-text = `Choose a Month`.
      temp2-info = `pop_month`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `34`.
      temp2-text = `Print Parameters`.
      temp2-info = `pop_print`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `35`.
      temp2-text = `Select-Options`.
      temp2-info = `pop_range, its row and text helpers`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `36`.
      temp2-text = `Transport Request`.
      temp2-info = `pop_show_tr, add_data_to_transport`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `37`.
      temp2-text = `Get Values`.
      temp2-info = `pop_values`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `38`.
      temp2-text = `Import a Spreadsheet`.
      temp2-info = `pop_import: fields, check, date order, preview rows`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `39`.
      temp2-text = `Export to Excel`.
      temp2-info = `pop_export, columns_by_tab, xlsx_by_columns`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `41`.
      temp2-text = `Layout - Table with cell controls and the table options`.
      temp2-info = `layo_manager, layo_builder=>xml_build_table, layo_pop, utk_s_*`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `42`.
      temp2-text = `Layout - Simple form`.
      temp2-info = `layo_manager, layo_pop`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `43`.
      temp2-text = `Layout - Table from a database table, its layouts by code`.
      temp2-info = `layo_pop=>factory tabs, layo_manager=>choose_layout, factory_by_guid, copy_layouts`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `44`.
      temp2-text = `Layout - Form from a database record`.
      temp2-info = `layo_manager, layo_pop`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `45`.
      temp2-text = `Layout - Table and form on one page`.
      temp2-info = `layo_manager, layo_pop`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `46`.
      temp2-text = `Layout - Any view (generic mode)`.
      temp2-info = `layo_manager=>factory_generic, register, register_by_xml, layo_builder`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `47`.
      temp2-text = `Popup to Select with Layout, several rows or one`.
      temp2-info = `layo_pop_sel`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `48`.
      temp2-text = `Layout store of a list`.
      temp2-info = `layo_store: save, load, delete, transport`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `49`.
      temp2-text = `Layout authorization hook`.
      temp2-info = `if_utk_layo_auth, layo_auth, layo_manager=>select_layouts_by_range`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `51`.
      temp2-text = `Select-Options inline`.
      temp2-info = `var_filter, var_pop_read, var_pop_save`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `52`.
      temp2-text = `Filter popup`.
      temp2-info = `pop_filter`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `53`.
      temp2-text = `Variant editor and selection by key`.
      temp2-info = `var_pop_edit, var_sel`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `54`.
      temp2-text = `Variants of the app's own fields`.
      temp2-info = `var_store`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `55`.
      temp2-text = `Select-Options and variants of the app`.
      temp2-info = `var_filter=>factory_by_filter, var_pop_read, var_pop_save, pop_filter=>factory`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `56`.
      temp2-text = `Variants and selection keys by code`.
      temp2-info = `var_store=>dynamic_value, resolve, filter_of_values, transport, var_sel=>keys, delete, transport`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `57`.
      temp2-text = `Search fields of a list`.
      temp2-info = `var_filter=>factory_by_fields: labels, language, variants of the app`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `62`.
      temp2-text = `Customer directory`.
      temp2-info = `crud_db: create, edit and delete personal records`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `61`.
      temp2-text = `Message strip`.
      temp2-info = `msg_strip: set, set_by_msg, clear, set_output`.
      INSERT temp2 INTO TABLE temp1.
      mt_sample = temp1.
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
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_arg.
    DATA temp4 LIKE sy-tabix.

    IF client->check_on_event( `OPEN` ) IS INITIAL.
      RETURN.
    ENDIF.

    lt_arg = client->get( )-t_event_arg.
    IF lt_arg IS INITIAL.
      RETURN.
    ENDIF.

    " the key comes from the browser - only a sample of the list is started
    temp4 = sy-tabix.
    READ TABLE lt_arg INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CASE <temp3>.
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
