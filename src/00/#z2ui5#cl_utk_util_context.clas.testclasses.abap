CLASS ltcl_filter_where DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS includes_or            FOR TESTING RAISING cx_static_check.
    METHODS excludes_and           FOR TESTING RAISING cx_static_check.
    METHODS include_and_exclude    FOR TESTING RAISING cx_static_check.
    METHODS fields_and             FOR TESTING RAISING cx_static_check.
    METHODS quote_doubled          FOR TESTING RAISING cx_static_check.
    METHODS pattern_escaped        FOR TESTING RAISING cx_static_check.
    METHODS name_not_a_field       FOR TESTING RAISING cx_static_check.
ENDCLASS.


CLASS ltcl_filter_where IMPLEMENTATION.

  METHOD includes_or.

    DATA temp1 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp4 LIKE LINE OF temp3.
    DATA lv_where TYPE string.
    CLEAR temp1.

    temp2-name = `F`.

    CLEAR temp3.

    temp4-sign = `I`.
    temp4-option = `EQ`.
    temp4-low = `A`.
    INSERT temp4 INTO TABLE temp3.
    temp4-sign = `I`.
    temp4-option = `EQ`.
    temp4-low = `B`.
    INSERT temp4 INTO TABLE temp3.
    temp2-t_range = temp3.
    INSERT temp2 INTO TABLE temp1.

    lv_where = /z2ui5/cl_utk_util_context=>filter_get_sql_where( temp1 ).

    cl_abap_unit_assert=>assert_equals( exp = `( F = 'A' OR F = 'B' )`
                                        act = lv_where ).

  ENDMETHOD.

  METHOD excludes_and.

    " a row is kept only if it misses every excluded value
    DATA temp3 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp5 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp6 LIKE LINE OF temp5.
    DATA lv_where TYPE string.
    CLEAR temp3.

    temp4-name = `F`.

    CLEAR temp5.

    temp6-sign = `E`.
    temp6-option = `EQ`.
    temp6-low = `X`.
    INSERT temp6 INTO TABLE temp5.
    temp6-sign = `E`.
    temp6-option = `EQ`.
    temp6-low = `Y`.
    INSERT temp6 INTO TABLE temp5.
    temp4-t_range = temp5.
    INSERT temp4 INTO TABLE temp3.

    lv_where = /z2ui5/cl_utk_util_context=>filter_get_sql_where( temp3 ).

    cl_abap_unit_assert=>assert_equals( exp = `( F <> 'X' AND F <> 'Y' )`
                                        act = lv_where ).

  ENDMETHOD.

  METHOD include_and_exclude.

    DATA temp5 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp7 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp8 LIKE LINE OF temp7.
    DATA lv_where TYPE string.
    CLEAR temp5.

    temp6-name = `F`.

    CLEAR temp7.

    temp8-sign = `I`.
    temp8-option = `CP`.
    temp8-low = `A*`.
    INSERT temp8 INTO TABLE temp7.
    temp8-sign = `E`.
    temp8-option = `EQ`.
    temp8-low = `AB`.
    INSERT temp8 INTO TABLE temp7.
    temp6-t_range = temp7.
    INSERT temp6 INTO TABLE temp5.

    lv_where = /z2ui5/cl_utk_util_context=>filter_get_sql_where( temp5 ).

    cl_abap_unit_assert=>assert_equals( exp = `( ( F LIKE 'A%' ESCAPE '#' ) AND F <> 'AB' )`
                                        act = lv_where ).

  ENDMETHOD.

  METHOD fields_and.

    DATA temp7 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp9 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp10 LIKE LINE OF temp9.
    DATA temp11 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp12 LIKE LINE OF temp11.
    DATA lv_where TYPE string.
    CLEAR temp7.

    CLEAR temp8.
    temp8-name = `F`.

    CLEAR temp9.

    temp10-sign = `I`.
    temp10-option = `EQ`.
    temp10-low = `A`.
    INSERT temp10 INTO TABLE temp9.
    temp8-t_range = temp9.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-name = `G`.

    CLEAR temp11.

    temp12-sign = `E`.
    temp12-option = `EQ`.
    temp12-low = `B`.
    INSERT temp12 INTO TABLE temp11.
    temp8-t_range = temp11.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-name = `H`.
    INSERT temp8 INTO TABLE temp7.

    lv_where = /z2ui5/cl_utk_util_context=>filter_get_sql_where( temp7 ).

    cl_abap_unit_assert=>assert_equals( exp = `( F = 'A' ) AND ( G <> 'B' )`
                                        act = lv_where ).

  ENDMETHOD.

  METHOD quote_doubled.

    DATA temp9 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp10 LIKE LINE OF temp9.
    DATA temp13 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp14 LIKE LINE OF temp13.
    DATA lv_where TYPE string.
    CLEAR temp9.

    temp10-name = `F`.

    CLEAR temp13.

    temp14-sign = `I`.
    temp14-option = `EQ`.
    temp14-low = `O'Neil`.
    INSERT temp14 INTO TABLE temp13.
    temp10-t_range = temp13.
    INSERT temp10 INTO TABLE temp9.

    lv_where = /z2ui5/cl_utk_util_context=>filter_get_sql_where( temp9 ).

    cl_abap_unit_assert=>assert_equals( exp = `( F = 'O''Neil' )`
                                        act = lv_where ).

  ENDMETHOD.

  METHOD pattern_escaped.

    " * and + are the wildcards - a typed _ or % only matches itself, and
    " # makes the next character a plain one (#* is a star), as in an IN range
    DATA temp11 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp12 LIKE LINE OF temp11.
    DATA temp15 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp16 LIKE LINE OF temp15.
    DATA lv_where TYPE string.
    CLEAR temp11.

    temp12-name = `F`.

    CLEAR temp15.

    temp16-sign = `I`.
    temp16-option = `CP`.
    temp16-low = `Z_T%*#*+`.
    INSERT temp16 INTO TABLE temp15.
    temp12-t_range = temp15.
    INSERT temp12 INTO TABLE temp11.

    lv_where = /z2ui5/cl_utk_util_context=>filter_get_sql_where( temp11 ).

    cl_abap_unit_assert=>assert_equals( exp = `( F LIKE 'Z#_T#%%*_' ESCAPE '#' )`
                                        act = lv_where ).

  ENDMETHOD.

  METHOD name_not_a_field.

    " a name that is no plain field name never reaches the WHERE clause
    DATA temp13 TYPE /z2ui5/cl_utk_util_context=>ty_t_filter_multi.
    DATA temp14 LIKE LINE OF temp13.
    DATA temp17 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp18 LIKE LINE OF temp17.
    DATA temp19 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    DATA temp20 LIKE LINE OF temp19.
    DATA lv_where TYPE string.
    CLEAR temp13.

    temp14-name = `F = 'A' OR EXISTS ( SELECT bname FROM usr02 ) OR F`.

    CLEAR temp17.

    temp18-sign = `I`.
    temp18-option = `EQ`.
    temp18-low = `A`.
    INSERT temp18 INTO TABLE temp17.
    temp14-t_range = temp17.
    INSERT temp14 INTO TABLE temp13.
    temp14-name = `G`.

    CLEAR temp19.

    temp20-sign = `I`.
    temp20-option = `EQ`.
    temp20-low = `B`.
    INSERT temp20 INTO TABLE temp19.
    temp14-t_range = temp19.
    INSERT temp14 INTO TABLE temp13.

    lv_where = /z2ui5/cl_utk_util_context=>filter_get_sql_where( temp13 ).

    cl_abap_unit_assert=>assert_equals( exp = `( G = 'B' )`
                                        act = lv_where ).

  ENDMETHOD.

ENDCLASS.

"! ================================================================
"! ZIP, the XML reader and the type kinds - the tests came along from abap-cloud-gui (2026-11)
"! ================================================================
CLASS ltcl_xml_reader DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS read
      IMPORTING
        xml           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS nodes_in_order                 FOR TESTING.
    METHODS attributes                     FOR TESTING.
    METHODS entities_and_blanks            FOR TESTING.
    METHODS namespace_prefix               FOR TESTING.
    METHODS broken_document                FOR TESTING.

ENDCLASS.

CLASS ltcl_xml_reader IMPLEMENTATION.

  METHOD read.
    " every node as one token: +name[attr=value] for an opening, =value for
    " a text, -name for an end
    DATA lv_kind  TYPE string.
    DATA lv_name  TYPE string.
    DATA lv_value TYPE string.
    DATA lt_attr  TYPE /z2ui5/cl_utk_util_context=>ty_t_xml_attribute.

    DATA lo_reader TYPE REF TO object.
          DATA ls_attr LIKE LINE OF lt_attr.
    lo_reader = /z2ui5/cl_utk_util_context=>xml_reader_create(
                          /z2ui5/cl_utk_util_context=>conv_get_xstring_by_string( xml ) ).
    DO.
      /z2ui5/cl_utk_util_context=>xml_reader_next( EXPORTING reader      = lo_reader
                                                  IMPORTING kind        = lv_kind
                                                            name        = lv_name
                                                            value       = lv_value
                                                            t_attribute = lt_attr ).
      CASE lv_kind.
        WHEN /z2ui5/cl_utk_util_context=>cs_xml_node-open.
          result = |{ result }+{ lv_name }|.

          LOOP AT lt_attr INTO ls_attr.
            result = |{ result }[{ ls_attr-name }={ ls_attr-value }]|.
          ENDLOOP.
        WHEN /z2ui5/cl_utk_util_context=>cs_xml_node-value.
          result = |{ result }={ lv_value }|.
        WHEN /z2ui5/cl_utk_util_context=>cs_xml_node-close.
          result = |{ result }-{ lv_name }|.
        WHEN OTHERS.
          EXIT.
      ENDCASE.
    ENDDO.
  ENDMETHOD.

  METHOD nodes_in_order.
    cl_abap_unit_assert=>assert_equals( exp = `+a+b=1-b+c-c-a`
                                        act = read( `<a><b>1</b><c/></a>` ) ).
  ENDMETHOD.

  METHOD attributes.
    cl_abap_unit_assert=>assert_equals(
        exp = `+row[r=2][spans=1:3]+c[r=A2][t=s]-c-row`
        act = read( `<?xml version="1.0" encoding="UTF-8"?><row r="2" spans="1:3"><c r="A2" t="s"/></row>` ) ).
  ENDMETHOD.

  METHOD entities_and_blanks.
    " an entity arrives decoded, and a text of blanks only is kept
    cl_abap_unit_assert=>assert_equals( exp = `+a+t=a&b<c-t+t=  -t-a`
                                        act = read( `<a><t>a&amp;b&lt;c</t><t>  </t></a>` ) ).
  ENDMETHOD.

  METHOD namespace_prefix.
    " the name without its prefix, on an element and on an attribute
    DATA lv_act TYPE string.
    DATA temp1 TYPE xsdboolean.
    lv_act = read( `<x:a xmlns:x="urn:x" xmlns:r="urn:r"><x:b r:id="rId1"/></x:a>` ).

    temp1 = boolc( lv_act CS `+b[id=rId1]-b-a` ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    cl_abap_unit_assert=>assert_equals( exp = `+a`
                                        act = substring( val = lv_act
                                                         len = 2 ) ).
  ENDMETHOD.

  METHOD broken_document.
    TRY.
        read( `<a><b></a>` ).
        cl_abap_unit_assert=>fail( `a document that is not well-formed has to raise` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_tab_by_names DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS string_columns                 FOR TESTING.
    METHODS type_kinds                     FOR TESTING.

ENDCLASS.

CLASS ltcl_tab_by_names IMPLEMENTATION.

  METHOD string_columns.
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.

    DATA temp1 TYPE string_table.
    DATA lr_tab TYPE REF TO data.
    FIELD-SYMBOLS <row> TYPE any.
    FIELD-SYMBOLS <text> TYPE any.
    CLEAR temp1.
    INSERT `ORDER_ID` INTO TABLE temp1.
    INSERT `TEXT` INTO TABLE temp1.

    lr_tab = /z2ui5/cl_utk_util_context=>rtti_create_tab_by_names(
                       temp1 ).
    ASSIGN lr_tab->* TO <tab>.
    cl_abap_unit_assert=>assert_initial( <tab> ).


    INSERT INITIAL LINE INTO TABLE <tab> ASSIGNING <row>.

    ASSIGN COMPONENT `TEXT` OF STRUCTURE <row> TO <text>.
    cl_abap_unit_assert=>assert_subrc( ).
    " a string: nothing of a long value is cut off
    <text> = repeat( val = `x`
                     occ = 500 ).
    cl_abap_unit_assert=>assert_equals( exp = 500
                                        act = strlen( <text> ) ).
    " two names, two components
    ASSIGN COMPONENT 3 OF STRUCTURE <row> TO <text>.
    cl_abap_unit_assert=>assert_subrc( exp = 4 ).
  ENDMETHOD.

  METHOD type_kinds.
    DATA lv_char   TYPE c LENGTH 3.
    DATA lv_numc   TYPE n LENGTH 3.
    DATA lv_string TYPE string.
    DATA lv_hex    TYPE x LENGTH 2.
    DATA lv_bytes  TYPE xstring.
    DATA lv_packed TYPE p LENGTH 8 DECIMALS 2.

    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_util_context=>cv_typedescr_typekind_char
                                        act = /z2ui5/cl_utk_util_context=>rtti_get_type_kind( lv_char ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_util_context=>cv_typedescr_typekind_num
                                        act = /z2ui5/cl_utk_util_context=>rtti_get_type_kind( lv_numc ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_util_context=>cv_typedescr_typekind_string
                                        act = /z2ui5/cl_utk_util_context=>rtti_get_type_kind( lv_string ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_util_context=>cv_typedescr_typekind_hex
                                        act = /z2ui5/cl_utk_util_context=>rtti_get_type_kind( lv_hex ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_util_context=>cv_typedescr_typekind_xstring
                                        act = /z2ui5/cl_utk_util_context=>rtti_get_type_kind( lv_bytes ) ).

    " a number by its type kind - a NUMC and a text are none
    cl_abap_unit_assert=>assert_true( /z2ui5/cl_utk_util_context=>rtti_check_typekind_number(
                                          /z2ui5/cl_utk_util_context=>rtti_get_type_kind( lv_packed ) ) ).
    cl_abap_unit_assert=>assert_false( /z2ui5/cl_utk_util_context=>rtti_check_typekind_number(
                                           /z2ui5/cl_utk_util_context=>rtti_get_type_kind( lv_numc ) ) ).
    cl_abap_unit_assert=>assert_false( /z2ui5/cl_utk_util_context=>rtti_check_typekind_number(
                                           /z2ui5/cl_utk_util_context=>rtti_get_type_kind( lv_string ) ) ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_zip DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS roundtrip                      FOR TESTING.
    METHODS unpack_no_archive              FOR TESTING.

ENDCLASS.

CLASS ltcl_zip IMPLEMENTATION.

  METHOD roundtrip.
    DATA temp3 TYPE /z2ui5/cl_utk_util_context=>ty_t_zip_file.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp1 TYPE xstring.
    DATA temp2 TYPE xstring.
    DATA lt_in LIKE temp3.
    DATA lt_out TYPE /z2ui5/cl_utk_util_context=>ty_t_zip_file.
    CLEAR temp3.

    temp4-name = `a.txt`.

    temp1 = `414141`.
    temp4-content = temp1.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `b/c.txt`.

    temp2 = `424242`.
    temp4-content = temp2.
    INSERT temp4 INTO TABLE temp3.

    lt_in = temp3.


    lt_out = /z2ui5/cl_utk_util_context=>zip_unpack( /z2ui5/cl_utk_util_context=>zip_pack( lt_in ) ).
    cl_abap_unit_assert=>assert_equals( exp = lt_in
                                        act = lt_out ).
  ENDMETHOD.

  METHOD unpack_no_archive.
        DATA temp5 TYPE xstring.
    " bytes that are no archive raise the exception of this addon - the ZIP
    " class reports them with a classic exception, which ends in a dump
    TRY.

        temp5 = `48656C6C6F2C20776F726C6421`.
        /z2ui5/cl_utk_util_context=>zip_unpack( temp5 ).
        cl_abap_unit_assert=>fail( `data that is no archive has to raise` ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.


"! ================================================================
"! DICTIONARY, CLIENT, LOG HEADER AND TRANSPORT KEY READS
"! ================================================================
CLASS ltcl_system_reads DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS ddic_name_no_ddic    FOR TESTING RAISING cx_static_check.
    METHODS table_info_no_name   FOR TESTING RAISING cx_static_check.
    METHODS table_info_name      FOR TESTING RAISING cx_static_check.
    METHODS find_tables_empty    FOR TESTING RAISING cx_static_check.
    METHODS client_no_client     FOR TESTING RAISING cx_static_check.
    METHODS client_current       FOR TESTING RAISING cx_static_check.
    METHODS bal_headers_empty    FOR TESTING RAISING cx_static_check.
    METHODS bal_headers_unknown  FOR TESTING RAISING cx_static_check.
    METHODS bal_refresh_answers  FOR TESTING RAISING cx_static_check.
    METHODS tr_keys_empty        FOR TESTING RAISING cx_static_check.
    METHODS lock_owner_empty     FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_system_reads IMPLEMENTATION.

  METHOD ddic_name_no_ddic.
    DATA lo_none TYPE REF TO cl_abap_typedescr.
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_util_context=>rtti_get_ddic_name( lo_none ) ).
    " a type of the language is no dictionary type
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_util_context=>rtti_get_ddic_name(
                                             cl_abap_typedescr=>describe_by_data( `text` ) ) ).
  ENDMETHOD.

  METHOD table_info_no_name.
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_util_context=>ddic_get_table_info( `` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_util_context=>ddic_get_table_info(
                                             `ZABAPUTIL_A_NAME_LONGER_THAN_THIRTY` ) ).
  ENDMETHOD.

  METHOD table_info_name.
    " never raises: the name comes back, the fields where the dictionary
    " of the runtime answers - and nothing is read without a row
    DATA ls_info TYPE /z2ui5/cl_utk_util_context=>ty_s_ddic_table_info.
    ls_info = /z2ui5/cl_utk_util_context=>ddic_get_table_info( ` zabaputil_none ` ).
    cl_abap_unit_assert=>assert_equals( exp = `ZABAPUTIL_NONE`
                                        act = ls_info-tabname ).
    cl_abap_unit_assert=>assert_false( ls_info-found ).
    cl_abap_unit_assert=>assert_initial( ls_info-tabclass ).
    cl_abap_unit_assert=>assert_initial( ls_info-contflag ).
    cl_abap_unit_assert=>assert_false( ls_info-clidep ).
    cl_abap_unit_assert=>assert_initial( ls_info-auth_group ).
    cl_abap_unit_assert=>assert_initial( ls_info-srcsystem ).
  ENDMETHOD.

  METHOD find_tables_empty.
        DATA temp1 TYPE /z2ui5/cl_utk_util_context=>ty_t_range.
    " an empty selection finds nothing, it does not read every table
    TRY.
        CLEAR temp1.
        cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_util_context=>ddic_find_tables( temp1 ) ).
        cl_abap_unit_assert=>assert_false( /z2ui5/cl_utk_util_context=>check_abap_cloud( ) ).
      CATCH /z2ui5/cx_utk_util_error.
        cl_abap_unit_assert=>assert_true( /z2ui5/cl_utk_util_context=>check_abap_cloud( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD client_no_client.
    " the client goes into a condition: anything but three digits reads nothing
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_util_context=>sys_get_client_settings( `` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_util_context=>sys_get_client_settings( `1234` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_util_context=>sys_get_client_settings( `0' ` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_util_context=>sys_get_client_settings( `A00` ) ).
  ENDMETHOD.

  METHOD client_current.
      DATA temp2 TYPE string.
    " never raises - T000 may not be there
    cl_abap_unit_assert=>assert_equals( exp = `999`
                                        act = /z2ui5/cl_utk_util_context=>sys_get_client_settings( `999` )-client ).
    IF sy-mandt IS NOT INITIAL.
      temp2 = sy-mandt.
      cl_abap_unit_assert=>assert_equals( exp = temp2
                                          act = /z2ui5/cl_utk_util_context=>sys_get_client_settings( )-client ).
    ENDIF.
  ENDMETHOD.

  METHOD bal_headers_empty.
        DATA temp3 TYPE string_table.
    " no handle reads nothing - FOR ALL ENTRIES of an empty table would read all
    TRY.
        CLEAR temp3.
        cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_util_context=>bal_get_headers( temp3 ) ).
        cl_abap_unit_assert=>assert_false( /z2ui5/cl_utk_util_context=>check_abap_cloud( ) ).
      CATCH /z2ui5/cx_utk_util_error.
        cl_abap_unit_assert=>assert_true( /z2ui5/cl_utk_util_context=>check_abap_cloud( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD bal_headers_unknown.
        DATA temp4 TYPE string_table.
    TRY.
        CLEAR temp4.
        INSERT `ZABAPUTILNOSUCHHANDLE0` INTO TABLE temp4.
        cl_abap_unit_assert=>assert_initial( /z2ui5/cl_utk_util_context=>bal_get_headers(
                                                 temp4 ) ).
      CATCH /z2ui5/cx_utk_util_error ##NO_HANDLER.
        " ABAP Cloud, or a runtime without the table
    ENDTRY.
  ENDMETHOD.

  METHOD bal_refresh_answers.
    " never raises: no handle, and a log that is not in memory
    DATA temp6 TYPE string_table.
    DATA temp7 TYPE string_table.
    CLEAR temp6.
    /z2ui5/cl_utk_util_context=>bal_refresh( temp6 ).
    CLEAR temp7.
    INSERT `ZABAPUTILNOSUCHHANDLE0` INTO TABLE temp7.
    /z2ui5/cl_utk_util_context=>bal_refresh( temp7 ).
  ENDMETHOD.

  METHOD tr_keys_empty.
        DATA temp9 TYPE /z2ui5/cl_utk_util_context=>ty_t_tr_table_key.
    " no row records nothing, whatever the task
    TRY.
        CLEAR temp9.
        /z2ui5/cl_utk_util_context=>tr_add_table_keys( task  = `ZZZK900000`
                                                           t_key = temp9 ).
        cl_abap_unit_assert=>assert_false( /z2ui5/cl_utk_util_context=>check_abap_cloud( ) ).
      CATCH /z2ui5/cx_utk_util_error.
        cl_abap_unit_assert=>assert_true( /z2ui5/cl_utk_util_context=>check_abap_cloud( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD lock_owner_empty.
    " the owner is the user holding a foreign lock - no lock, no owner
    DATA lv_owner TYPE string.
    DATA lv_result TYPE abap_bool.
    lv_owner = `before`.
    /z2ui5/cl_utk_util_context=>lock_call_function( EXPORTING val    = `ENQUEUE_EZABAPUTIL0`
                                                        IMPORTING result = lv_result
                                                                  owner  = lv_owner ).
    cl_abap_unit_assert=>assert_false( lv_result ).
    cl_abap_unit_assert=>assert_initial( lv_owner ).
  ENDMETHOD.

ENDCLASS.
