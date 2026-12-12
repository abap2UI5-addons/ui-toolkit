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
    TYPES ty_t_option TYPE STANDARD TABLE OF ty_s_option WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_city,
        name       TYPE string,
        country    TYPE string,
        population TYPE i,
      END OF ty_s_city.
    TYPES ty_t_city TYPE STANDARD TABLE OF ty_s_city WITH EMPTY KEY.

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

    me->client = client.

    IF client->check_on_init( ).
      mt_option = VALUE #(
          ( key = cs_option-data_loss text = `Unsaved changes`              info = `pop_confirm=>factory_data_loss( )` )
          ( key = cs_option-decide    text = `Decide without Cancel`        info = `pop_decide: i_cancel = abap_false` )
          ( key = cs_option-upload    text = `Several files, chosen types`  info = `pop_file_ul: i_multiple, i_filter` )
          ( key = cs_option-table     text = `Table that grows`             info = `pop_table: i_growing, i_growingthreshold` )
          ( key = cs_option-select    text = `Sorted list to select from`   info = `pop_select: i_sort_field, i_descending, i_contentwidth, i_t_column` )
          ( key = cs_option-values    text = `List boxes, checkbox, read-only field` info = `pop_values: i_listbox, i_text, kinds of fields` )
          ( key = cs_option-textedit  text = `Editable text with assistance` info = `pop_textedit: i_check_editable, i_answer_class` )
          ( key = cs_option-range     text = `Dates, single values only`    info = `pop_range: setting-control, -no_intervals, -title` )
          ( key = cs_option-mail      text = `HTML mail with an attachment` info = `pop_mail: i_html, i_attachments, i_to` )
          ( key = cs_option-print     text = `Printers of the app's choice` info = `pop_print: i_printers, i_copies, i_immediately` )
          ( key = cs_option-msg_srch  text = `Message class 00 in two languages` info = `pop_msg_srch: i_msgid, i_langu, i_langu2` )
          ( key = cs_option-download  text = `Download with a name and a type` info = `pop_file_dl: i_name, i_type` ) ).
      mv_result = `Choose an entry - the result of its popup is shown here.`.
      view_display( ).
    ELSEIF client->check_on_nav_back( ).
      " the way back from the popup - before check_on_navigated( ), which is
      " true then too
      view_display( ).
      on_navigation( ).
    ELSEIF client->check_on_navigated( ).
      " the first start is the arm above; this is a restore, where
      " get_app_prev( ) is no popup
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get_event( ).
      WHEN `OPEN`.
        " the key comes from the browser - only an option of the list opens a popup
        DATA(lo_popup) = popup_of_option( client->get_event_arg( ) ).
        IF lo_popup IS BOUND.
          mv_open = client->get_event_arg( ).
          client->nav_app_call( lo_popup ).
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD popup_of_option.

    DATA lt_big TYPE ty_t_city.

    CASE option.

      WHEN cs_option-data_loss.
        result = /z2ui5/cl_utk_pop_confirm=>factory_data_loss( ).

      WHEN cs_option-decide.
        " no Cancel: the user has to take one of the options
        result = /z2ui5/cl_utk_pop_decide=>factory(
            i_question_text = `The document exists already.`
            i_options       = VALUE #( ( `Overwrite` ) ( `Keep both` ) )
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
        result = /z2ui5/cl_utk_pop_select=>factory( i_tab          = cities( )
                                                   i_title        = `Cities by population`
                                                   i_sort_field   = `POPULATION`
                                                   i_descending   = abap_true
                                                   i_contentwidth = `30rem`
                                                   i_t_column     = VALUE #( ( name = `NAME`       label = `City` )
                                                                             ( name = `POPULATION` label = `Inhabitants` ) ) ).

      WHEN cs_option-values.
        result = /z2ui5/cl_utk_pop_values=>factory(
            i_title   = `Book a Flight`
            i_text    = `The airline is fixed - choose the rest.`
            i_fields  = VALUE #(
                ( name = `CARRID`  text = `Airline`     value = `LH` read_only = abap_true )
                ( name = `CLASS`   text = `Class`       kind = /z2ui5/cl_utk_pop_values=>cs_kind-listbox value = `Y` required = abap_true )
                ( name = `MEALS`   text = `Meals`       kind = /z2ui5/cl_utk_pop_values=>cs_kind-multi )
                ( name = `WINDOW`  text = `Window seat` kind = /z2ui5/cl_utk_pop_values=>cs_kind-checkbox flag = abap_true ) )
            i_listbox = VALUE #( ( name = `CLASS` key = `F`  text = `First` )
                                 ( name = `CLASS` key = `C`  text = `Business` )
                                 ( name = `CLASS` key = `Y`  text = `Economy` )
                                 ( name = `MEALS` key = `VG` text = `Vegetarian` )
                                 ( name = `MEALS` key = `KS` text = `Kosher` )
                                 ( name = `MEALS` key = `GF` text = `Gluten free` ) ) ).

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
        result = /z2ui5/cl_utk_pop_range=>factory(
            t_range = mt_date
            setting = VALUE #( title        = `Flight Dates`
                               control      = /z2ui5/cl_utk_pop_range=>cs_control-date
                               no_intervals = abap_true ) ).

      WHEN cs_option-mail.
        " the popup sends through the mail system of the platform and shows
        " its error text where none is set up
        result = /z2ui5/cl_utk_pop_mail=>factory(
            i_to          = `jane.doe@example.com`
            i_subject     = `Invoice 4711`
            i_body        = `<p>Please find the invoice <b>attached</b>.</p>`
            i_html        = abap_true
            i_attachments = VALUE #( ( name    = `invoice.txt`
                                       content = /z2ui5/cl_utk_util_context=>conv_get_xstring_by_string( `Invoice 4711: 100.00 EUR` ) ) ) ).

      WHEN cs_option-print.
        " the devices of the app instead of all of the system's - so the
        " popup offers them on a system without output devices too
        result = /z2ui5/cl_utk_pop_print=>factory(
            i_printers    = VALUE #( ( key = `LP01` text = `Office printer` info = `2nd floor` )
                                     ( key = `LBL1` text = `Label printer`  info = `Warehouse` ) )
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

    DATA(lo_prev) = client->get_app_prev( ).

    " every popup has check_confirmed( ), value( ) and value_string( ) of
    " its own - the popup is cast to its class
    TRY.
        CASE mv_open.

          WHEN cs_option-data_loss.
            mv_result = COND #( WHEN CAST /z2ui5/cl_utk_pop_confirm( lo_prev )->check_confirmed( ) = abap_true
                                THEN `Unsaved changes: the user continues, the changes are lost`
                                ELSE `Unsaved changes: the user stays` ).

          WHEN cs_option-decide.
            mv_result = |Decided: { CAST /z2ui5/cl_utk_pop_decide( lo_prev )->value_string( ) }|.

          WHEN cs_option-upload.
            DATA(ls_upload) = CAST /z2ui5/cl_utk_pop_file_ul( lo_prev )->result( ).
            mv_result = |Upload: confirmed { ls_upload-check_confirmed }, { lines( ls_upload-files ) } file(s)|.
            LOOP AT ls_upload-files INTO DATA(ls_file).
              mv_result = |{ mv_result }, { ls_file-name } ({ xstrlen( ls_file-content ) } bytes)|.
            ENDLOOP.

          WHEN cs_option-table.
            mv_result = `Table: closed`.

          WHEN cs_option-select.
            mv_result = |Selected: { CAST /z2ui5/cl_utk_pop_select( lo_prev )->value_string( ) }|.

          WHEN cs_option-values.
            DATA(lo_values) = CAST /z2ui5/cl_utk_pop_values( lo_prev ).
            IF lo_values->check_confirmed( ) = abap_true.
              " result_value( ) for a value or a flag, the keys of a multi
              " list box in the field itself
              DATA(lt_field) = lo_values->result( )-fields.
              READ TABLE lt_field INTO DATA(ls_meals) WITH KEY name = `MEALS`.
              mv_result = |Values: class { lo_values->result_value( `CLASS` ) }, window seat |
                       && |"{ lo_values->result_value( `WINDOW` ) }", { lines( ls_meals-keys ) } meal(s)|.
            ELSE.
              mv_result = `Values: cancelled`.
            ENDIF.

          WHEN cs_option-textedit.
            DATA(ls_text) = CAST /z2ui5/cl_utk_pop_textedit( lo_prev )->result( ).
            mv_result = |Text: confirmed { ls_text-check_confirmed } - { ls_text-text }|.

          WHEN cs_option-range.
            DATA(ls_range) = CAST /z2ui5/cl_utk_pop_range( lo_prev )->result( ).
            IF ls_range-check_confirmed = abap_true.
              mt_date = ls_range-t_range.
            ENDIF.
            mv_result = |Dates: confirmed { ls_range-check_confirmed }, { lines( mt_date ) } line(s)|.

          WHEN cs_option-mail.
            DATA(lo_mail) = CAST /z2ui5/cl_utk_pop_mail( lo_prev ).
            mv_result = COND #( WHEN lo_mail->check_confirmed( ) = abap_true
                                THEN |Mail: sent to { lo_mail->value_string( ) }|
                                ELSE `Mail: not sent` ).

          WHEN cs_option-print.
            DATA(lo_print) = CAST /z2ui5/cl_utk_pop_print( lo_prev ).
            mv_result = COND #( WHEN lo_print->check_confirmed( ) = abap_true
                                THEN |Print: device { lo_print->value_string( ) }|
                                ELSE `Print: cancelled` ).

          WHEN cs_option-msg_srch.
            mv_result = |Message: { CAST /z2ui5/cl_utk_pop_msg_srch( lo_prev )->value_string( ) }|.

          WHEN cs_option-download.
            mv_result = |Download: confirmed { CAST /z2ui5/cl_utk_pop_file_dl( lo_prev )->check_confirmed( ) }|.

        ENDCASE.
      CATCH cx_sy_move_cast_error.
        " not the popup of the option: a popup the popup opened itself
        RETURN.
    ENDTRY.
    CLEAR mv_open.

  ENDMETHOD.

  METHOD cities.

    result = VALUE #( ( name = `Lisbon`   country = `PT` population = 545000 )
                      ( name = `Vienna`   country = `AT` population = 1975000 )
                      ( name = `Helsinki` country = `FI` population = 665000 )
                      ( name = `Hamburg`  country = `DE` population = 1900000 )
                      ( name = `Porto`    country = `PT` population = 232000 )
                      ( name = `Graz`     country = `AT` population = 292000 ) ).

  ENDMETHOD.

  METHOD /z2ui5/if_utk_pop_chat~answer.

    " the assistance sends its instruction (system) and then the text (user);
    " a model would rewrite the text - this sample only marks it
    DATA(lv_count) = lines( messages ).
    IF lv_count > 0.
      result = |[answered by the sample] { messages[ lv_count ]-content }|.
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA(view) = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    DATA(page) = view->ele( `Shell`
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
