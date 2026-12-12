CLASS ltcl_test DEFINITION DEFERRED.
CLASS ltcl_cloud DEFINITION DEFERRED.
CLASS ltcl_history DEFINITION DEFERRED.
CLASS /z2ui5/cl_utk_pop_job DEFINITION LOCAL FRIENDS ltcl_test ltcl_cloud ltcl_history.
CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS roundtrip
      IMPORTING
        io_app   TYPE REF TO /z2ui5/if_app
        iv_event TYPE string.

    METHODS defaults          FOR TESTING RAISING cx_static_check.
    METHODS no_job_name       FOR TESTING RAISING cx_static_check.
    METHODS at_without_date   FOR TESTING RAISING cx_static_check.
    METHODS schedule_fails    FOR TESTING RAISING cx_static_check.
    METHODS cancel            FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD roundtrip.

    DATA lo_handler TYPE REF TO /z2ui5/cl_ui5_handler.
    DATA lo_client  TYPE REF TO /z2ui5/cl_ui5_client.
    DATA lo_action  TYPE REF TO /z2ui5/cl_ui5_action.

    CREATE OBJECT lo_handler
      EXPORTING
        val = ``.
    CREATE OBJECT lo_action
      EXPORTING
        val = lo_handler.
    lo_action->mo_app->mo_app = io_app.
    lo_action->mo_app->mv_check_initialized = abap_true.
    lo_action->ms_actual-event = iv_event.

    CREATE OBJECT lo_client
      EXPORTING
        action = lo_action.
    io_app->main( lo_client ).

  ENDMETHOD.

  METHOD defaults.

    " the report is the job name, the start is now, once
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_job.
    lo_pop = /z2ui5/cl_utk_pop_job=>factory( `zmy_report` ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMY_REPORT`
                                        act = lo_pop->mv_job_name ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_pop_job=>cs_start-now
                                        act = lo_pop->mv_start ).
    cl_abap_unit_assert=>assert_initial( lo_pop->mv_period ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

  METHOD no_job_name.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_job.
    lo_pop = /z2ui5/cl_utk_pop_job=>factory( `ZMY_REPORT` ).
    CLEAR lo_pop->mv_job_name.
    lo_pop->mv_cloud = abap_false.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_job=>cs_event-schedule ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Warning`
                                        act = lo_pop->mv_info_type ).

  ENDMETHOD.

  METHOD at_without_date.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_job.
    lo_pop = /z2ui5/cl_utk_pop_job=>factory( `ZMY_REPORT` ).
    lo_pop->mv_cloud = abap_false.
    lo_pop->mv_start = /z2ui5/cl_utk_pop_job=>cs_start-at.
    CLEAR lo_pop->mv_date.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_job=>cs_event-schedule ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_char_cp( act = lo_pop->mv_info
                                         exp = `*date*` ).

  ENDMETHOD.

  METHOD schedule_fails.

    " where the job functions are not there the popup shows why - no dump
    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_job.
    lo_pop = /z2ui5/cl_utk_pop_job=>factory( `ZUTK_NO_SUCH_REPORT` ).
    lo_pop->mv_cloud = abap_false.
    lo_pop->mv_period = /z2ui5/cl_utk_pop_job=>cs_period-daily.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_job=>cs_event-schedule ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Error`
                                        act = lo_pop->mv_info_type ).

  ENDMETHOD.

  METHOD cancel.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_job.
    lo_pop = /z2ui5/cl_utk_pop_job=>factory( `ZMY_REPORT` ).
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_job=>cs_event-cancel ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_cloud DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA mo_action TYPE REF TO /z2ui5/cl_ui5_action.

    METHODS roundtrip
      IMPORTING
        io_app   TYPE REF TO /z2ui5/if_app
        iv_event TYPE string.

    METHODS popup_xml
      RETURNING
        VALUE(result) TYPE string.

    METHODS periods_by_platform FOR TESTING RAISING cx_static_check.
    METHODS factory_template    FOR TESTING RAISING cx_static_check.
    METHODS view_of_template    FOR TESTING RAISING cx_static_check.
    METHODS view_of_report      FOR TESTING RAISING cx_static_check.
    METHODS without_template    FOR TESTING RAISING cx_static_check.
    METHODS without_report      FOR TESTING RAISING cx_static_check.
    METHODS period_not_offered  FOR TESTING RAISING cx_static_check.
    METHODS schedule_fails      FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_cloud IMPLEMENTATION.

  METHOD roundtrip.

    DATA lo_handler TYPE REF TO /z2ui5/cl_ui5_handler.
    DATA lo_client  TYPE REF TO /z2ui5/cl_ui5_client.

    CREATE OBJECT lo_handler
      EXPORTING
        val = ``.
    CREATE OBJECT mo_action
      EXPORTING
        val = lo_handler.
    mo_action->mo_app->mo_app = io_app.
    mo_action->mo_app->mv_check_initialized = abap_true.
    mo_action->ms_actual-event = iv_event.

    CREATE OBJECT lo_client
      EXPORTING
        action = mo_action.
    io_app->main( lo_client ).

  ENDMETHOD.

  METHOD popup_xml.

    DATA ls_action LIKE LINE OF mo_action->ms_next-t_action_front.

    LOOP AT mo_action->ms_next-t_action_front INTO ls_action
         WHERE slot = /z2ui5/if_client=>cs_view-popup AND method = `display`.
      result = ls_action-xml.
    ENDLOOP.

  ENDMETHOD.

  METHOD periods_by_platform.

    DATA lt_period TYPE /z2ui5/cl_utk_pop_job=>ty_t_item.

    " an application job repeats in days or weeks only
    lt_period = /z2ui5/cl_utk_pop_job=>periods( abap_true ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_period ) ).
    READ TABLE lt_period WITH KEY key = /z2ui5/cl_utk_pop_job=>cs_period-hourly TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( exp = 4 ).
    READ TABLE lt_period WITH KEY key = /z2ui5/cl_utk_pop_job=>cs_period-monthly TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( exp = 4 ).
    READ TABLE lt_period WITH KEY key = /z2ui5/cl_utk_pop_job=>cs_period-weekly TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( ).
    READ TABLE lt_period WITH KEY key = /z2ui5/cl_utk_pop_job=>cs_period-none TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( ).

    lt_period = /z2ui5/cl_utk_pop_job=>periods( abap_false ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( lt_period ) ).

  ENDMETHOD.

  METHOD factory_template.

    DATA lo_pop   TYPE REF TO /z2ui5/cl_utk_pop_job.
    DATA lt_param TYPE /z2ui5/cl_utk_util_context=>ty_t_job_param.
    DATA ls_param TYPE /z2ui5/cl_utk_util_context=>ty_s_job_param.

    ls_param-name = `P_PLANT`.
    INSERT ls_param INTO TABLE lt_param.
    lo_pop = /z2ui5/cl_utk_pop_job=>factory( i_template = `zmy_template`
                                            i_params   = lt_param ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMY_TEMPLATE`
                                        act = lo_pop->template ).
    " the template is the description proposed
    cl_abap_unit_assert=>assert_equals( exp = `ZMY_TEMPLATE`
                                        act = lo_pop->mv_job_text ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lo_pop->mt_param ) ).

    lo_pop = /z2ui5/cl_utk_pop_job=>factory( i_template = `ZMY_TEMPLATE`
                                            i_job_text = `Recalculate` ).
    cl_abap_unit_assert=>assert_equals( exp = `Recalculate`
                                        act = lo_pop->mv_job_text ).

  ENDMETHOD.

  METHOD view_of_template.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_job.
    DATA lv_xml TYPE string.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    DATA temp5 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.

    lo_pop = /z2ui5/cl_utk_pop_job=>factory( i_report   = `ZMY_REPORT`
                                            i_template = `ZMY_TEMPLATE` ).
    lo_pop->mv_cloud = abap_true.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_job=>cs_event-change ).
    lv_xml = popup_xml( ).
    temp1 = boolc( lv_xml CS `Job template` ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    temp2 = boolc( lv_xml CS `ZMY_TEMPLATE` ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    temp3 = boolc( lv_xml CS `Every week` ).
    cl_abap_unit_assert=>assert_true( temp3 ).
    temp4 = boolc( lv_xml CS `Every hour` ).
    cl_abap_unit_assert=>assert_false( temp4 ).
    temp5 = boolc( lv_xml CS `Every month` ).
    cl_abap_unit_assert=>assert_false( temp5 ).
    temp6 = boolc( lv_xml CS `ZMY_REPORT` ).
    cl_abap_unit_assert=>assert_false( temp6 ).

  ENDMETHOD.

  METHOD view_of_report.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_job.
    DATA lv_xml TYPE string.
    DATA temp7 TYPE xsdboolean.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.

    lo_pop = /z2ui5/cl_utk_pop_job=>factory( i_report   = `ZMY_REPORT`
                                            i_template = `ZMY_TEMPLATE` ).
    lo_pop->mv_cloud = abap_false.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_job=>cs_event-change ).
    lv_xml = popup_xml( ).
    temp7 = boolc( lv_xml CS `ZMY_REPORT` ).
    cl_abap_unit_assert=>assert_true( temp7 ).
    temp8 = boolc( lv_xml CS `Every hour` ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    temp9 = boolc( lv_xml CS `Every month` ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    temp10 = boolc( lv_xml CS `Job template` ).
    cl_abap_unit_assert=>assert_false( temp10 ).

  ENDMETHOD.

  METHOD without_template.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_job.
    DATA temp11 TYPE xsdboolean.

    " a report alone schedules nothing on ABAP Cloud - the popup says so
    lo_pop = /z2ui5/cl_utk_pop_job=>factory( `ZMY_REPORT` ).
    lo_pop->mv_cloud = abap_true.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_job=>cs_event-schedule ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_char_cp( act = lo_pop->mv_info
                                         exp = `*job template*` ).
    temp11 = boolc( popup_xml( ) CS `MessageStrip` ).
    cl_abap_unit_assert=>assert_true( temp11 ).

  ENDMETHOD.

  METHOD without_report.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_job.

    lo_pop = /z2ui5/cl_utk_pop_job=>factory( i_template = `ZMY_TEMPLATE` ).
    lo_pop->mv_cloud = abap_false.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_job=>cs_event-schedule ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_char_cp( act = lo_pop->mv_info
                                         exp = `*report*` ).

  ENDMETHOD.

  METHOD period_not_offered.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_job.

    " a crafted request asks for what an application job cannot do
    lo_pop = /z2ui5/cl_utk_pop_job=>factory( i_template = `ZMY_TEMPLATE` ).
    lo_pop->mv_cloud  = abap_true.
    lo_pop->mv_period = /z2ui5/cl_utk_pop_job=>cs_period-hourly.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_job=>cs_event-schedule ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Warning`
                                        act = lo_pop->mv_info_type ).

    lo_pop->mv_period = `NEVER`.
    lo_pop->mv_cloud  = abap_false.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_job=>cs_event-schedule ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).

  ENDMETHOD.

  METHOD schedule_fails.

    DATA lo_pop TYPE REF TO /z2ui5/cl_utk_pop_job.

    " where the system refuses, the popup shows its text - no dump, and
    " nothing is remembered
    lo_pop = /z2ui5/cl_utk_pop_job=>factory( i_template = `ZUTK_NO_SUCH_TEMPLATE` ).
    lo_pop->mv_cloud  = abap_true.
    lo_pop->mv_period = /z2ui5/cl_utk_pop_job=>cs_period-weekly.
    roundtrip( io_app   = lo_pop
               iv_event = /z2ui5/cl_utk_pop_job=>cs_event-schedule ).
    cl_abap_unit_assert=>assert_false( lo_pop->check_confirmed( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Error`
                                        act = lo_pop->mv_info_type ).
    cl_abap_unit_assert=>assert_not_initial( lo_pop->mv_info ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_history DEFINITION FINAL
  FOR TESTING RISK LEVEL DANGEROUS DURATION SHORT.

  PRIVATE SECTION.
    METHODS entry
      IMPORTING
        iv_count      TYPE string
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.

    METHODS insert_newest_first FOR TESTING RAISING cx_static_check.
    METHODS insert_replaces     FOR TESTING RAISING cx_static_check.
    METHODS insert_caps         FOR TESTING RAISING cx_static_check.
    METHODS remove_one          FOR TESTING RAISING cx_static_check.
    METHODS key_of_a_job        FOR TESTING RAISING cx_static_check.
    METHODS arrange_newest      FOR TESTING RAISING cx_static_check.
    METHODS arrange_one_per_job FOR TESTING RAISING cx_static_check.
    METHODS arrange_overflow    FOR TESTING RAISING cx_static_check.
    METHODS store_roundtrip     FOR TESTING RAISING cx_static_check.
    METHODS store_row_per_job   FOR TESTING RAISING cx_static_check.
    METHODS migrate_old_list    FOR TESTING RAISING cx_static_check.
    METHODS save_of_a_job       FOR TESTING RAISING cx_static_check.

    "! forgets the jobs these tests remember
    METHODS teardown.

ENDCLASS.


CLASS ltcl_history IMPLEMENTATION.

  METHOD entry.

    result-jobname  = `ZUTK_TEST_JOB`.
    result-jobcount = iv_count.
    result-template = `ZMY_TEMPLATE`.
    result-job_text = |Job { iv_count }|.

  ENDMETHOD.

  METHOD insert_newest_first.

    DATA lt_history TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA ls_entry   TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.

    /z2ui5/cl_utk_pop_job=>history_insert( EXPORTING entry   = entry( `1` )
                                          CHANGING  history = lt_history ).
    /z2ui5/cl_utk_pop_job=>history_insert( EXPORTING entry   = entry( `2` )
                                          CHANGING  history = lt_history ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_history ) ).
    READ TABLE lt_history INTO ls_entry INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = ls_entry-jobcount ).

  ENDMETHOD.

  METHOD insert_replaces.

    DATA lt_history TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA ls_entry   TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.

    /z2ui5/cl_utk_pop_job=>history_insert( EXPORTING entry   = entry( `1` )
                                          CHANGING  history = lt_history ).
    /z2ui5/cl_utk_pop_job=>history_insert( EXPORTING entry   = entry( `2` )
                                          CHANGING  history = lt_history ).
    ls_entry = entry( `1` ).
    ls_entry-job_text = `Again`.
    /z2ui5/cl_utk_pop_job=>history_insert( EXPORTING entry   = ls_entry
                                          CHANGING  history = lt_history ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_history ) ).
    READ TABLE lt_history INTO ls_entry INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `Again`
                                        act = ls_entry-job_text ).

  ENDMETHOD.

  METHOD insert_caps.

    DATA lt_history TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA ls_entry   TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.
    DATA lv_count   TYPE string.

    DO 5 TIMES.
      lv_count = |{ sy-index }|.
      /z2ui5/cl_utk_pop_job=>history_insert( EXPORTING entry   = entry( lv_count )
                                                      max     = 3
                                            CHANGING  history = lt_history ).
    ENDDO.
    " the newest three
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_history ) ).
    READ TABLE lt_history INTO ls_entry INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `5`
                                        act = ls_entry-jobcount ).
    READ TABLE lt_history INTO ls_entry INDEX 3.
    cl_abap_unit_assert=>assert_equals( exp = `3`
                                        act = ls_entry-jobcount ).
    cl_abap_unit_assert=>assert_equals( exp = 200
                                        act = /z2ui5/cl_utk_pop_job=>cv_history_max ).

  ENDMETHOD.

  METHOD remove_one.

    DATA lt_history TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA ls_entry   TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.

    INSERT entry( `1` ) INTO TABLE lt_history.
    INSERT entry( `2` ) INTO TABLE lt_history.
    " the count alone is no key
    /z2ui5/cl_utk_pop_job=>history_remove( EXPORTING jobname  = `ANOTHER_JOB`
                                                    jobcount = `1`
                                          CHANGING  history  = lt_history ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_history ) ).
    /z2ui5/cl_utk_pop_job=>history_remove( EXPORTING jobname  = `ZUTK_TEST_JOB`
                                                    jobcount = `1`
                                          CHANGING  history  = lt_history ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_history ) ).
    READ TABLE lt_history INTO ls_entry INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = ls_entry-jobcount ).

  ENDMETHOD.

  METHOD teardown.

    DATA lt_history TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA ls_entry   TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.

    lt_history = /z2ui5/cl_utk_pop_job=>history_read( ).
    LOOP AT lt_history INTO ls_entry WHERE jobname CP `ZUTK_TEST*`.
      /z2ui5/cl_utk_pop_job=>history_drop( jobname  = ls_entry-jobname
                                          jobcount = ls_entry-jobcount ).
    ENDLOOP.

  ENDMETHOD.

  METHOD key_of_a_job.

    DATA ls_key   TYPE /z2ui5/cl_utk_pop_job=>ty_s_history_key.
    DATA ls_other TYPE /z2ui5/cl_utk_pop_job=>ty_s_history_key.

    " a job name and a count fit into the handles as they are
    ls_key = /z2ui5/cl_utk_pop_job=>history_key( jobname  = `ZUTK_TEST_JOB`
                                                jobcount = `10301500` ).
    cl_abap_unit_assert=>assert_equals( exp = `ZUTK_TEST_JOB`
                                        act = ls_key-handle2 ).
    cl_abap_unit_assert=>assert_equals( exp = `10301500`
                                        act = ls_key-handle3 ).
    ls_key = /z2ui5/cl_utk_pop_job=>history_key( jobname  = `ABCDEFGHIJKLMNOPQRSTUVWXYZ012345`
                                                jobcount = `` ).
    cl_abap_unit_assert=>assert_equals( exp = `ABCDEFGHIJKLMNOPQRSTUVWXYZ012345`
                                        act = ls_key-handle2 ).
    cl_abap_unit_assert=>assert_initial( ls_key-handle3 ).

    " the same job, the same key - the row a second save overwrites
    ls_other = /z2ui5/cl_utk_pop_job=>history_key( jobname  = `ABCDEFGHIJKLMNOPQRSTUVWXYZ012345`
                                                  jobcount = `` ).
    cl_abap_unit_assert=>assert_equals( exp = ls_key
                                        act = ls_other ).

    " longer than a handle: 32 characters still, and the same for the same name
    ls_key = /z2ui5/cl_utk_pop_job=>history_key( jobname  = `ABCDEFGHIJKLMNOPQRSTUVWXYZ012345_ONE`
                                                jobcount = `1` ).
    cl_abap_unit_assert=>assert_equals( exp = 32
                                        act = strlen( ls_key-handle2 ) ).
    ls_other = /z2ui5/cl_utk_pop_job=>history_key( jobname  = `ABCDEFGHIJKLMNOPQRSTUVWXYZ012345_ONE`
                                                  jobcount = `1` ).
    cl_abap_unit_assert=>assert_equals( exp = ls_key
                                        act = ls_other ).

  ENDMETHOD.

  METHOD arrange_newest.

    DATA lt_history TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA ls_entry   TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.

    ls_entry = entry( `1` ).
    ls_entry-scheduled_at = '20261202100000'.
    INSERT ls_entry INTO TABLE lt_history.
    ls_entry = entry( `3` ).
    ls_entry-scheduled_at = '20261202120000'.
    INSERT ls_entry INTO TABLE lt_history.
    ls_entry = entry( `2` ).
    ls_entry-scheduled_at = '20261202110000'.
    INSERT ls_entry INTO TABLE lt_history.
    " two of the same second: by the count, the higher one first
    ls_entry = entry( `4` ).
    ls_entry-scheduled_at = '20261202120000'.
    INSERT ls_entry INTO TABLE lt_history.

    /z2ui5/cl_utk_pop_job=>history_arrange( CHANGING history = lt_history ).

    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( lt_history ) ).
    READ TABLE lt_history INTO ls_entry INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `4`
                                        act = ls_entry-jobcount ).
    READ TABLE lt_history INTO ls_entry INDEX 2.
    cl_abap_unit_assert=>assert_equals( exp = `3`
                                        act = ls_entry-jobcount ).
    READ TABLE lt_history INTO ls_entry INDEX 3.
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = ls_entry-jobcount ).
    READ TABLE lt_history INTO ls_entry INDEX 4.
    cl_abap_unit_assert=>assert_equals( exp = `1`
                                        act = ls_entry-jobcount ).

    " nothing to arrange
    CLEAR lt_history.
    /z2ui5/cl_utk_pop_job=>history_arrange( CHANGING history = lt_history ).
    cl_abap_unit_assert=>assert_initial( lt_history ).

  ENDMETHOD.

  METHOD arrange_one_per_job.

    DATA lt_history TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA ls_entry   TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.

    " a job the old list and a row of its own both have: the newer entry
    ls_entry = entry( `1` ).
    ls_entry-scheduled_at = '20261202100000'.
    ls_entry-job_text     = `Old`.
    INSERT ls_entry INTO TABLE lt_history.
    ls_entry = entry( `2` ).
    ls_entry-scheduled_at = '20261202110000'.
    INSERT ls_entry INTO TABLE lt_history.
    ls_entry = entry( `1` ).
    ls_entry-scheduled_at = '20261202120000'.
    ls_entry-job_text     = `New`.
    INSERT ls_entry INTO TABLE lt_history.
    " the count alone is no key
    ls_entry = entry( `1` ).
    ls_entry-jobname      = `ZUTK_TEST_OTHER`.
    ls_entry-scheduled_at = '20261202090000'.
    INSERT ls_entry INTO TABLE lt_history.

    /z2ui5/cl_utk_pop_job=>history_arrange( CHANGING history = lt_history ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_history ) ).
    READ TABLE lt_history INTO ls_entry INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `New`
                                        act = ls_entry-job_text ).
    READ TABLE lt_history INTO ls_entry INDEX 3.
    cl_abap_unit_assert=>assert_equals( exp = `ZUTK_TEST_OTHER`
                                        act = ls_entry-jobname ).

  ENDMETHOD.

  METHOD arrange_overflow.

    DATA lt_history  TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA lt_overflow TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA ls_entry    TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.
    DATA lv_count    TYPE string.

    DO 5 TIMES.
      lv_count = |{ sy-index }|.
      ls_entry = entry( lv_count ).
      ls_entry-scheduled_at = 20261202100000 + sy-index.
      INSERT ls_entry INTO TABLE lt_history.
    ENDDO.

    /z2ui5/cl_utk_pop_job=>history_arrange( EXPORTING max      = 3
                                           IMPORTING overflow = lt_overflow
                                           CHANGING  history  = lt_history ).
    " the newest three stay, the two oldest are the rows to delete
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_history ) ).
    READ TABLE lt_history INTO ls_entry INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `5`
                                        act = ls_entry-jobcount ).
    READ TABLE lt_history INTO ls_entry INDEX 3.
    cl_abap_unit_assert=>assert_equals( exp = `3`
                                        act = ls_entry-jobcount ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_overflow ) ).
    READ TABLE lt_overflow INTO ls_entry INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = ls_entry-jobcount ).
    READ TABLE lt_overflow INTO ls_entry INDEX 2.
    cl_abap_unit_assert=>assert_equals( exp = `1`
                                        act = ls_entry-jobcount ).

    " as many as max: nothing goes, and an overflow of before is cleared
    /z2ui5/cl_utk_pop_job=>history_arrange( EXPORTING max      = 3
                                           IMPORTING overflow = lt_overflow
                                           CHANGING  history  = lt_history ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_history ) ).
    cl_abap_unit_assert=>assert_initial( lt_overflow ).

    " no limit
    /z2ui5/cl_utk_pop_job=>history_arrange( EXPORTING max      = 0
                                           IMPORTING overflow = lt_overflow
                                           CHANGING  history  = lt_history ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_history ) ).

  ENDMETHOD.

  METHOD store_roundtrip.

    DATA lt_read  TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA ls_entry TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.
    DATA ls_read  TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.
    DATA lv_lines TYPE i.

    lv_lines = lines( /z2ui5/cl_utk_pop_job=>history_read( ) ).

    ls_entry = entry( `1` ).
    ls_entry-scheduled_at = '20261202103000'.
    /z2ui5/cl_utk_pop_job=>history_store( ls_entry ).
    ls_entry = entry( `2` ).
    ls_entry-scheduled_at = '20261202103100'.
    /z2ui5/cl_utk_pop_job=>history_store( ls_entry ).

    lt_read = /z2ui5/cl_utk_pop_job=>history_read( ).
    cl_abap_unit_assert=>assert_equals( exp = lv_lines + 2
                                        act = lines( lt_read ) ).
    READ TABLE lt_read INTO ls_read WITH KEY jobname  = `ZUTK_TEST_JOB`
                                             jobcount = `2`.
    cl_abap_unit_assert=>assert_equals( exp = ls_entry
                                        act = ls_read ).

    /z2ui5/cl_utk_pop_job=>history_drop( jobname  = `ZUTK_TEST_JOB`
                                        jobcount = `1` ).
    lt_read = /z2ui5/cl_utk_pop_job=>history_read( ).
    cl_abap_unit_assert=>assert_equals( exp = lv_lines + 1
                                        act = lines( lt_read ) ).
    READ TABLE lt_read WITH KEY jobname  = `ZUTK_TEST_JOB`
                                jobcount = `1` TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( exp = 4 ).
    READ TABLE lt_read WITH KEY jobname  = `ZUTK_TEST_JOB`
                                jobcount = `2` TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).

    " a job the list has not: nothing happens
    /z2ui5/cl_utk_pop_job=>history_drop( jobname  = `ZUTK_TEST_JOB`
                                        jobcount = `9` ).
    /z2ui5/cl_utk_pop_job=>history_drop( jobname  = ``
                                        jobcount = `` ).
    cl_abap_unit_assert=>assert_equals( exp = lv_lines + 1
                                        act = lines( /z2ui5/cl_utk_pop_job=>history_read( ) ) ).

  ENDMETHOD.

  METHOD store_row_per_job.

    DATA lt_db    TYPE /z2ui5/cl_utk_util_db=>ty_t_db.
    DATA lt_read  TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA ls_entry TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.
    DATA ls_read  TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.

    " what makes two saves at the same time safe: a save writes the row of
    " its job and reads no list - the row of another job is not touched
    ls_entry = entry( `1` ).
    ls_entry-scheduled_at = '20261202103000'.
    /z2ui5/cl_utk_pop_job=>history_store( ls_entry ).
    ls_entry = entry( `2` ).
    ls_entry-scheduled_at = '20261202103000'.
    /z2ui5/cl_utk_pop_job=>history_store( ls_entry ).

    lt_db = /z2ui5/cl_utk_util_db=>load_multi_by_handle( uname   = sy-uname
                                                        handle  = /z2ui5/cl_utk_pop_job=>cv_history_handle
                                                        handle2 = `ZUTK_TEST_JOB` ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_db ) ).

    " the same job again is the same row
    ls_entry = entry( `1` ).
    ls_entry-scheduled_at = '20261202103000'.
    ls_entry-job_text     = `Again`.
    /z2ui5/cl_utk_pop_job=>history_store( ls_entry ).
    lt_db = /z2ui5/cl_utk_util_db=>load_multi_by_handle( uname   = sy-uname
                                                        handle  = /z2ui5/cl_utk_pop_job=>cv_history_handle
                                                        handle2 = `ZUTK_TEST_JOB` ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_db ) ).
    lt_read = /z2ui5/cl_utk_pop_job=>history_read( ).
    READ TABLE lt_read INTO ls_read WITH KEY jobname  = `ZUTK_TEST_JOB`
                                             jobcount = `1`.
    cl_abap_unit_assert=>assert_equals( exp = `Again`
                                        act = ls_read-job_text ).

    " an entry without a job is no row
    CLEAR ls_entry.
    ls_entry-job_text = `No job`.
    /z2ui5/cl_utk_pop_job=>history_store( ls_entry ).
    lt_db = /z2ui5/cl_utk_util_db=>load_multi_by_handle( uname   = sy-uname
                                                        handle  = /z2ui5/cl_utk_pop_job=>cv_history_handle
                                                        handle2 = ``
                                                        handle3 = `` ).
    cl_abap_unit_assert=>assert_initial( lt_db ).

  ENDMETHOD.

  METHOD migrate_old_list.

    DATA lt_list  TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA lt_read  TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA lt_db    TYPE /z2ui5/cl_utk_util_db=>ty_t_db.
    DATA ls_entry TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.
    DATA lv_lines TYPE i.

    " a list the user really has becomes rows first
    /z2ui5/cl_utk_pop_job=>history_migrate( ).
    lv_lines = lines( /z2ui5/cl_utk_pop_job=>history_read( ) ).

    " the list of the first version: all jobs in one row
    ls_entry = entry( `1` ).
    ls_entry-scheduled_at = '20261201100000'.
    ls_entry-job_text     = `Listed`.
    INSERT ls_entry INTO TABLE lt_list.
    ls_entry = entry( `2` ).
    ls_entry-scheduled_at = '20261201110000'.
    INSERT ls_entry INTO TABLE lt_list.
    /z2ui5/cl_utk_util_db=>save( uname  = sy-uname
                                handle = /z2ui5/cl_utk_pop_job=>cv_history_handle
                                data   = lt_list ).
    " and job 1 scheduled again since, in a row of its own
    ls_entry = entry( `1` ).
    ls_entry-scheduled_at = '20261202100000'.
    ls_entry-job_text     = `Own row`.
    /z2ui5/cl_utk_pop_job=>history_store( ls_entry ).

    " read: both, a job once - the newer entry
    lt_read = /z2ui5/cl_utk_pop_job=>history_read( ).
    cl_abap_unit_assert=>assert_equals( exp = lv_lines + 2
                                        act = lines( lt_read ) ).
    READ TABLE lt_read INTO ls_entry WITH KEY jobname  = `ZUTK_TEST_JOB`
                                              jobcount = `1`.
    cl_abap_unit_assert=>assert_equals( exp = `Own row`
                                        act = ls_entry-job_text ).

    " a drop migrates first - the job does not come back from the list
    /z2ui5/cl_utk_pop_job=>history_drop( jobname  = `ZUTK_TEST_JOB`
                                        jobcount = `2` ).
    lt_db = /z2ui5/cl_utk_util_db=>load_multi_by_handle( uname   = sy-uname
                                                        handle  = /z2ui5/cl_utk_pop_job=>cv_history_handle
                                                        handle2 = ``
                                                        handle3 = `` ).
    cl_abap_unit_assert=>assert_initial( lt_db ).
    lt_read = /z2ui5/cl_utk_pop_job=>history_read( ).
    cl_abap_unit_assert=>assert_equals( exp = lv_lines + 1
                                        act = lines( lt_read ) ).
    READ TABLE lt_read INTO ls_entry WITH KEY jobname  = `ZUTK_TEST_JOB`
                                              jobcount = `1`.
    cl_abap_unit_assert=>assert_equals( exp = `Own row`
                                        act = ls_entry-job_text ).

    " nothing to migrate: nothing happens
    /z2ui5/cl_utk_pop_job=>history_migrate( ).
    cl_abap_unit_assert=>assert_equals( exp = lv_lines + 1
                                        act = lines( /z2ui5/cl_utk_pop_job=>history_read( ) ) ).

  ENDMETHOD.

  METHOD save_of_a_job.

    DATA lt_before TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA lo_pop    TYPE REF TO /z2ui5/cl_utk_pop_job.
    DATA lt_read   TYPE /z2ui5/cl_utk_pop_job=>ty_t_history.
    DATA ls_entry  TYPE /z2ui5/cl_utk_pop_job=>ty_s_history.

    lt_before = /z2ui5/cl_utk_pop_job=>history_read( ).

    " what the popup remembers of an application job it scheduled
    lo_pop = /z2ui5/cl_utk_pop_job=>factory( i_report   = `ZMY_REPORT`
                                            i_template = `ZMY_TEMPLATE`
                                            i_job_text = `Recalculate` ).
    lo_pop->mv_cloud        = abap_true.
    lo_pop->mv_period       = /z2ui5/cl_utk_pop_job=>cs_period-daily.
    lo_pop->ms_job-jobname  = `ZUTK_TEST_SAVED`.
    lo_pop->ms_job-jobcount = `4711`.
    lo_pop->history_save( ).

    " a second popup, another job: both are remembered
    lo_pop = /z2ui5/cl_utk_pop_job=>factory( `ZMY_REPORT` ).
    lo_pop->ms_job-jobname  = `ZUTK_TEST_SAVED`.
    lo_pop->ms_job-jobcount = `4712`.
    lo_pop->history_save( ).

    lt_read = /z2ui5/cl_utk_pop_job=>history_read( ).
    cl_abap_unit_assert=>assert_equals( exp = lines( lt_before ) + 2
                                        act = lines( lt_read ) ).
    READ TABLE lt_read INTO ls_entry WITH KEY jobname  = `ZUTK_TEST_SAVED`
                                              jobcount = `4711`.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMY_TEMPLATE`
                                        act = ls_entry-template ).
    cl_abap_unit_assert=>assert_initial( ls_entry-report ).
    cl_abap_unit_assert=>assert_equals( exp = `Recalculate`
                                        act = ls_entry-job_text ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_utk_pop_job=>cs_period-daily
                                        act = ls_entry-period ).
    cl_abap_unit_assert=>assert_not_initial( ls_entry-scheduled_at ).
    READ TABLE lt_read INTO ls_entry WITH KEY jobname  = `ZUTK_TEST_SAVED`
                                              jobcount = `4712`.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    cl_abap_unit_assert=>assert_equals( exp = `ZMY_REPORT`
                                        act = ls_entry-report ).
    cl_abap_unit_assert=>assert_initial( ls_entry-template ).

  ENDMETHOD.

ENDCLASS.
