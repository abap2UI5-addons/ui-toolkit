"! Sample: the factory parameters of the popups that change what the user
"! sees, one entry each - the data-loss question of z2ui5_cl_utk_pop_confirm,
"! z2ui5_cl_utk_pop_decide without Cancel, several files of chosen types in
"! z2ui5_cl_utk_pop_file_ul, a growing z2ui5_cl_utk_pop_table, a sorted
"! z2ui5_cl_utk_pop_select with columns of its choice, list boxes, a checkbox and a read-only field in
"! z2ui5_cl_utk_pop_values, an editable z2ui5_cl_utk_pop_textedit with its
"! assistance (answered by this class, z2ui5_if_utk_pop_chat - no model
"! needed), dates without intervals in z2ui5_cl_utk_pop_range, an HTML mail
"! with an attachment, printers of the app's choice, the message search
"! preset to a message class in two languages and a download with a name
"! and a type. The page shows what every popup hands back.
CLASS /z2ui5/cl_utk_app_smp_21 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.
    INTERFACES /z2ui5/if_utk_pop_chat.

    TYPES:
      BEGIN OF ty_s_option,
        key  TYPE string,
        text TYPE string,
        info TYPE string,
      END OF ty_s_option.
    TYPES ty_t_option TYPE STANDARD TABLE OF ty_s_option WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_city,
        name       TYPE string,
        country    TYPE string,
        population TYPE i,
      END OF ty_s_city.
    TYPES ty_t_city TYPE STANDARD TABLE OF ty_s_city WITH DEFAULT KEY.

    CONSTANTS:
      BEGIN OF cs_option,
        data_loss TYPE string VALUE `DATA_LOSS`,
        decide    TYPE string VALUE `DECIDE`,
        upload    TYPE string VALUE `UPLOAD`,
        table     TYPE string VALUE `TABLE`,
        select    TYPE string VALUE `SELECT`,
        values    TYPE string VALUE `VALUES`,
        textedit  TYPE string VALUE `TEXTEDIT`,
        range     TYPE string VALUE `RANGE`,
        mail      TYPE string VALUE `MAIL`,
        print     TYPE string VALUE `PRINT`,
        msg_srch  TYPE string VALUE `MSG_SRCH`,
        download  TYPE string VALUE `DOWNLOAD`,
      END OF cs_option.

    DATA mt_option TYPE ty_t_option.
    "! what the popup opened last handed back
    DATA mv_result TYPE string.

  PROTECTED SECTION.
    DATA client  TYPE REF TO /z2ui5/if_client.
    "! the option opened, one of cs_option - whose popup comes back
    DATA mv_open TYPE string.
    DATA mt_date TYPE /z2ui5/cl_utk_util_context=>ty_t_range.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

    METHODS cities
      RETURNING
        VALUE(result) TYPE ty_t_city.

    "! the popup of an option - unbound for a key that is none
    METHODS popup_of_option
      IMPORTING
        option        TYPE string
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/if_app.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_21 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE /z2ui5/cl_utk_app_smp_21=>ty_t_option.
      DATA temp2 LIKE LINE OF temp1.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      CLEAR temp1.
      temp2-key = cs_option-data_loss.
      temp2-text = `Unsaved changes`.
      temp2-info = `pop_confirm=>factory_data_loss( )`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = cs_option-decide.
      temp2-text = `Decide without Cancel`.
      temp2-info = `pop_decide: i_cancel = abap_false`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = cs_option-upload.
      temp2-text = `Several files, chosen types`.
      temp2-info = `pop_file_ul: i_multiple, i_filter`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = cs_option-table.
      temp2-text = `Table that grows`.
      temp2-info = `pop_table: i_growing, i_growingthreshold`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = cs_option-select.
      temp2-text = `Sorted list to select from`.
      temp2-info = `pop_select: i_sort_field, i_descending, i_contentwidth, i_t_column`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = cs_option-values.
      temp2-text = `List boxes, checkbox, read-only field`.
      temp2-info = `pop_values: i_listbox, i_text, kinds of fields`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = cs_option-textedit.
      temp2-text = `Editable text with assistance`.
      temp2-info = `pop_textedit: i_check_editable, i_answer_class`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = cs_option-range.
      temp2-text = `Dates, single values only`.
      temp2-info = `pop_range: setting-control, -no_intervals, -title`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = cs_option-mail.
      temp2-text = `HTML mail with an attachment`.
      temp2-info = `pop_mail: i_html, i_attachments, i_to`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = cs_option-print.
      temp2-text = `Printers of the app's choice`.
      temp2-info = `pop_print: i_printers, i_copies, i_immediately`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = cs_option-msg_srch.
      temp2-text = `Message class 00 in two languages`.
      temp2-info = `pop_msg_srch: i_msgid, i_langu, i_langu2`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = cs_option-download.
      temp2-text = `Download with a name and a type`.
      temp2-info = `pop_file_dl: i_name, i_type`.
      INSERT temp2 INTO TABLE temp1.
      mt_option = temp1.
      mv_result = `Choose an entry - the result of its popup is shown here.`.
      view_display( ).
    ELSEIF client->check_on_nav_back( ) IS NOT INITIAL.
      " the way back from the popup - before check_on_navigated( ), which is
      " true then too
      view_display( ).
      on_navigation( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " the first start is the arm above; this is a restore, where
      " get_app_prev( ) is no popup
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA lo_popup TYPE REF TO /z2ui5/if_app.

    CASE client->get_event( ).
      WHEN `OPEN`.
        " the key comes from the browser - only an option of the list opens a popup
        lo_popup = popup_of_option( client->get_event_arg( ) ).
        IF lo_popup IS BOUND.
          mv_open = client->get_event_arg( ).
          client->nav_app_call( lo_popup ).
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD popup_of_option.

    DATA lt_big TYPE ty_t_city.
        DATA temp3 TYPE string_table.
        DATA temp5 TYPE /z2ui5/cl_utk_pop_select=>ty_t_column.
        DATA temp6 LIKE LINE OF temp5.
        DATA temp7 TYPE /z2ui5/cl_utk_pop_values=>ty_t_field.
        DATA temp8 LIKE LINE OF temp7.
        DATA temp1 TYPE /z2ui5/cl_utk_pop_values=>ty_t_listbox.
        DATA temp2 LIKE LINE OF temp1.
        DATA temp9 TYPE /z2ui5/cl_utk_pop_range=>ty_s_setting.
        DATA temp10 TYPE /z2ui5/cl_utk_util_context=>ty_t_mail_attachment.
        DATA temp11 LIKE LINE OF temp10.
        DATA temp12 TYPE /z2ui5/cl_utk_pop_print=>ty_t_printer.
        DATA temp13 LIKE LINE OF temp12.

    CASE option.

      WHEN cs_option-data_loss.
        result = /z2ui5/cl_utk_pop_confirm=>factory_data_loss( ).

      WHEN cs_option-decide.
        " no Cancel: the user has to take one of the options
        CLEAR temp3.
        INSERT `Overwrite` INTO TABLE temp3.
        INSERT `Keep both` INTO TABLE temp3.
        result = /z2ui5/cl_utk_pop_decide=>factory(
            i_question_text = `The document exists already.`
            i_options       = temp3
            i_title         = `Document exists`
            i_icon          = `sap-icon://alert`
            i_cancel        = abap_false ).

      WHEN cs_option-upload.
        " the file filter as SAP GUI writes it - file_types( ) turns it into `txt,csv,tsv`
        result = /z2ui5/cl_utk_pop_file_ul=>factory(
            i_text     = `Choose one or more text files:`
            i_multiple = abap_true
            i_filter   = `Text (*.txt)|*.txt|CSV|*.csv;*.tsv|` ).

      WHEN cs_option-table.
        " 60 rows, 10 at a time
        DO 10 TIMES.
          INSERT LINES OF cities( ) INTO TABLE lt_big.
        ENDDO.
        result = /z2ui5/cl_utk_pop_table=>factory( i_tab              = lt_big
                                                  i_title            = `60 rows, 10 at a time`
                                                  i_growing          = abap_true
                                                  i_growingthreshold = `10` ).

      WHEN cs_option-select.
        CLEAR temp5.
        temp6-name = `NAME`.
        temp6-label = `City`.
        INSERT temp6 INTO TABLE temp5.
        temp6-name = `POPULATION`.
        temp6-label = `Inhabitants`.
        INSERT temp6 INTO TABLE temp5.
        result = /z2ui5/cl_utk_pop_select=>factory( i_tab          = cities( )
                                                   i_title        = `Cities by population`
                                                   i_sort_field   = `POPULATION`
                                                   i_descending   = abap_true
                                                   i_contentwidth = `30rem`
                                                   i_t_column     = temp5 ).

      WHEN cs_option-values.
        CLEAR temp7.
        CLEAR temp8.
        temp8-name = `CARRID`.
        temp8-text = `Airline`.
        temp8-value = `LH`.
        temp8-read_only = abap_true.
        INSERT temp8 INTO TABLE temp7.
        CLEAR temp8.
        temp8-name = `CLASS`.
        temp8-text = `Class`.
        temp8-kind = /z2ui5/cl_utk_pop_values=>cs_kind-listbox.
        temp8-value = `Y`.
        temp8-required = abap_true.
        INSERT temp8 INTO TABLE temp7.
        CLEAR temp8.
        temp8-name = `MEALS`.
        temp8-text = `Meals`.
        temp8-kind = /z2ui5/cl_utk_pop_values=>cs_kind-multi.
        INSERT temp8 INTO TABLE temp7.
        CLEAR temp8.
        temp8-name = `WINDOW`.
        temp8-text = `Window seat`.
        temp8-kind = /z2ui5/cl_utk_pop_values=>cs_kind-checkbox.
        temp8-flag = abap_true.
        INSERT temp8 INTO TABLE temp7.
        CLEAR temp1.
        temp2-name = `CLASS`.
        temp2-key = `F`.
        temp2-text = `First`.
        INSERT temp2 INTO TABLE temp1.
        temp2-name = `CLASS`.
        temp2-key = `C`.
        temp2-text = `Business`.
        INSERT temp2 INTO TABLE temp1.
        temp2-name = `CLASS`.
        temp2-key = `Y`.
        temp2-text = `Economy`.
        INSERT temp2 INTO TABLE temp1.
        temp2-name = `MEALS`.
        temp2-key = `VG`.
        temp2-text = `Vegetarian`.
        INSERT temp2 INTO TABLE temp1.
        temp2-name = `MEALS`.
        temp2-key = `KS`.
        temp2-text = `Kosher`.
        INSERT temp2 INTO TABLE temp1.
        temp2-name = `MEALS`.
        temp2-key = `GF`.
        temp2-text = `Gluten free`.
        INSERT temp2 INTO TABLE temp1.
        result = /z2ui5/cl_utk_pop_values=>factory(
            i_title   = `Book a Flight`
            i_text    = `The airline is fixed - choose the rest.`
            i_fields  = temp7
            i_listbox = temp1 ).

      WHEN cs_option-textedit.
        " editable, and with an answer class the popup offers Improve, Shorten
        " and Translate - this class answers, a model would with i_ai_config
        result = /z2ui5/cl_utk_pop_textedit=>factory(
            i_textarea       = `the delivery is late becuase the truck broke down`
            i_title          = `Note to the Customer`
            i_check_editable = abap_true
            i_stretch_active = abap_false
            i_answer_class   = /z2ui5/cl_utk_util_context=>rtti_get_classname_by_ref( me )
            i_ai_language    = `German` ).

      WHEN cs_option-range.
        CLEAR temp9.
        temp9-title = `Flight Dates`.
        temp9-control = /z2ui5/cl_utk_pop_range=>cs_control-date.
        temp9-no_intervals = abap_true.
        result = /z2ui5/cl_utk_pop_range=>factory(
            t_range = mt_date
            setting = temp9 ).

      WHEN cs_option-mail.
        " the popup sends through the mail system of the platform and shows
        " its error text where none is set up
        CLEAR temp10.
        temp11-name = `invoice.txt`.
        temp11-content = /z2ui5/cl_utk_util_context=>conv_get_xstring_by_string( `Invoice 4711: 100.00 EUR` ).
        INSERT temp11 INTO TABLE temp10.
        result = /z2ui5/cl_utk_pop_mail=>factory(
            i_to          = `jane.doe@example.com`
            i_subject     = `Invoice 4711`
            i_body        = `<p>Please find the invoice <b>attached</b>.</p>`
            i_html        = abap_true
            i_attachments = temp10 ).

      WHEN cs_option-print.
        " the devices of the app instead of all of the system's - so the
        " popup offers them on a system without output devices too
        CLEAR temp12.
        temp13-key = `LP01`.
        temp13-text = `Office printer`.
        temp13-info = `2nd floor`.
        INSERT temp13 INTO TABLE temp12.
        temp13-key = `LBL1`.
        temp13-text = `Label printer`.
        temp13-info = `Warehouse`.
        INSERT temp13 INTO TABLE temp12.
        result = /z2ui5/cl_utk_pop_print=>factory(
            i_printers    = temp12
            i_printer     = `LBL1`
            i_copies      = 2
            i_immediately = abap_false
            i_spool_title = `Labels 4711` ).

      WHEN cs_option-msg_srch.
        " Standard ABAP reads T100; where it cannot be read the popup says so
        result = /z2ui5/cl_utk_pop_msg_srch=>factory( i_msgid  = `00`
                                                     i_langu  = 'E'
                                                     i_langu2 = 'D'
                                                     i_title  = `Messages of class 00` ).

      WHEN cs_option-download.
        result = /z2ui5/cl_utk_pop_file_dl=>factory(
            i_file = `Hello from the ui-toolkit.`
            i_type = `data:text/plain;base64,`
            i_name = `hello.txt`
            i_text = `hello.txt, a text file:` ).

    ENDCASE.

  ENDMETHOD.

  METHOD on_navigation.

    DATA lo_prev TYPE REF TO /z2ui5/if_app.
            DATA temp14 TYPE REF TO /z2ui5/cl_utk_pop_confirm.
            DATA temp3 TYPE string.
            DATA temp15 TYPE REF TO /z2ui5/cl_utk_pop_decide.
            DATA temp16 TYPE REF TO /z2ui5/cl_utk_pop_file_ul.
            DATA ls_upload TYPE /z2ui5/cl_utk_pop_file_ul=>ty_s_result.
            DATA ls_file LIKE LINE OF ls_upload-files.
            DATA temp17 TYPE REF TO /z2ui5/cl_utk_pop_select.
            DATA temp18 TYPE REF TO /z2ui5/cl_utk_pop_values.
            DATA lo_values LIKE temp18.
              DATA lt_field TYPE /z2ui5/cl_utk_pop_values=>ty_t_field.
              DATA ls_meals TYPE /z2ui5/cl_utk_pop_values=>ty_s_field.
            DATA temp19 TYPE REF TO /z2ui5/cl_utk_pop_textedit.
            DATA ls_text TYPE /z2ui5/cl_utk_pop_textedit=>ty_s_result.
            DATA temp20 TYPE REF TO /z2ui5/cl_utk_pop_range.
            DATA ls_range TYPE /z2ui5/cl_utk_pop_range=>ty_s_result.
            DATA temp21 TYPE REF TO /z2ui5/cl_utk_pop_mail.
            DATA lo_mail LIKE temp21.
            DATA temp22 TYPE string.
            DATA temp23 TYPE REF TO /z2ui5/cl_utk_pop_print.
            DATA lo_print LIKE temp23.
            DATA temp24 TYPE string.
            DATA temp25 TYPE REF TO /z2ui5/cl_utk_pop_msg_srch.
            DATA temp26 TYPE REF TO /z2ui5/cl_utk_pop_file_dl.
    lo_prev = client->get_app_prev( ).

    " every popup has check_confirmed( ), value( ) and value_string( ) of
    " its own - the popup is cast to its class
    TRY.
        CASE mv_open.

          WHEN cs_option-data_loss.
            temp14 ?= lo_prev.
            IF temp14->check_confirmed( ) = abap_true.
              temp3 = `Unsaved changes: the user continues, the changes are lost`.
            ELSE.
              temp3 = `Unsaved changes: the user stays`.
            ENDIF.
            mv_result = temp3.

          WHEN cs_option-decide.
            temp15 ?= lo_prev.
            mv_result = |Decided: { temp15->value_string( ) }|.

          WHEN cs_option-upload.
            temp16 ?= lo_prev.
            ls_upload = temp16->result( ).
            mv_result = |Upload: confirmed { ls_upload-check_confirmed }, { lines( ls_upload-files ) } file(s)|.
            LOOP AT ls_upload-files INTO ls_file.
              mv_result = |{ mv_result }, { ls_file-name } ({ xstrlen( ls_file-content ) } bytes)|.
            ENDLOOP.

          WHEN cs_option-table.
            mv_result = `Table: closed`.

          WHEN cs_option-select.
            temp17 ?= lo_prev.
            mv_result = |Selected: { temp17->value_string( ) }|.

          WHEN cs_option-values.
            temp18 ?= lo_prev.
            lo_values = temp18.
            IF lo_values->check_confirmed( ) = abap_true.
              " result_value( ) for a value or a flag, the keys of a multi
              " list box in the field itself
              lt_field = lo_values->result( )-fields.
              READ TABLE lt_field INTO ls_meals WITH KEY name = `MEALS`.
              mv_result = |Values: class { lo_values->result_value( `CLASS` ) }, window seat |
                       && |"{ lo_values->result_value( `WINDOW` ) }", { lines( ls_meals-keys ) } meal(s)|.
            ELSE.
              mv_result = `Values: cancelled`.
            ENDIF.

          WHEN cs_option-textedit.
            temp19 ?= lo_prev.
            ls_text = temp19->result( ).
            mv_result = |Text: confirmed { ls_text-check_confirmed } - { ls_text-text }|.

          WHEN cs_option-range.
            temp20 ?= lo_prev.
            ls_range = temp20->result( ).
            IF ls_range-check_confirmed = abap_true.
              mt_date = ls_range-t_range.
            ENDIF.
            mv_result = |Dates: confirmed { ls_range-check_confirmed }, { lines( mt_date ) } line(s)|.

          WHEN cs_option-mail.
            temp21 ?= lo_prev.
            lo_mail = temp21.
            IF lo_mail->check_confirmed( ) = abap_true.
              temp22 = |Mail: sent to { lo_mail->value_string( ) }|.
            ELSE.
              temp22 = `Mail: not sent`.
            ENDIF.
            mv_result = temp22.

          WHEN cs_option-print.
            temp23 ?= lo_prev.
            lo_print = temp23.
            IF lo_print->check_confirmed( ) = abap_true.
              temp24 = |Print: device { lo_print->value_string( ) }|.
            ELSE.
              temp24 = `Print: cancelled`.
            ENDIF.
            mv_result = temp24.

          WHEN cs_option-msg_srch.
            temp25 ?= lo_prev.
            mv_result = |Message: { temp25->value_string( ) }|.

          WHEN cs_option-download.
            temp26 ?= lo_prev.
            mv_result = |Download: confirmed { temp26->check_confirmed( ) }|.

        ENDCASE.
      CATCH cx_sy_move_cast_error.
        " not the popup of the option: a popup the popup opened itself
        RETURN.
    ENDTRY.
    CLEAR mv_open.

  ENDMETHOD.

  METHOD cities.

    DATA temp27 TYPE /z2ui5/cl_utk_app_smp_21=>ty_t_city.
    DATA temp28 LIKE LINE OF temp27.
    CLEAR temp27.
    temp28-name = `Lisbon`.
    temp28-country = `PT`.
    temp28-population = 545000.
    INSERT temp28 INTO TABLE temp27.
    temp28-name = `Vienna`.
    temp28-country = `AT`.
    temp28-population = 1975000.
    INSERT temp28 INTO TABLE temp27.
    temp28-name = `Helsinki`.
    temp28-country = `FI`.
    temp28-population = 665000.
    INSERT temp28 INTO TABLE temp27.
    temp28-name = `Hamburg`.
    temp28-country = `DE`.
    temp28-population = 1900000.
    INSERT temp28 INTO TABLE temp27.
    temp28-name = `Porto`.
    temp28-country = `PT`.
    temp28-population = 232000.
    INSERT temp28 INTO TABLE temp27.
    temp28-name = `Graz`.
    temp28-country = `AT`.
    temp28-population = 292000.
    INSERT temp28 INTO TABLE temp27.
    result = temp27.

  ENDMETHOD.

  METHOD /z2ui5/if_utk_pop_chat~answer.

    " the assistance sends its instruction (system) and then the text (user);
    " a model would rewrite the text - this sample only marks it
    DATA lv_count TYPE i.
      FIELD-SYMBOLS <temp29> LIKE LINE OF messages.
      DATA temp30 LIKE sy-tabix.
    lv_count = lines( messages ).
    IF lv_count > 0.
      temp30 = sy-tabix.
      READ TABLE messages INDEX lv_count ASSIGNING <temp29>.
      sy-tabix = temp30.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result = |[answered by the sample] { <temp29>-content }|.
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Popup Options`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = client->_bind( mv_result )
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` v = `true`
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    page->ele( `List`
        )->a( n = `headerText` v = `A popup and the parameters that shape it`
        )->a( n = `items`      v = client->_bind( mt_option )
        )->tag( `StandardListItem`
            )->a( n = `title`       v = `{TEXT}`
            )->a( n = `description` v = `{INFO}`
            )->a( n = `type`        v = `Navigation`
            )->a( n = `press`       v = client->_event( val = `OPEN`
                                                        arg = `${KEY}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
