CLASS /z2ui5/cl_utk_pop_data DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.
    " check_confirmed( ) - always abap_true, the popup only shows data;
    " value( ) - the data shown (mr_data); value_string( ) - empty
    "! abap_true when the user confirmed the popup - OK, Save, a chosen row,
    "! an option, a transport; abap_false when cancelled or closed without a
    "! choice. A popup that only shows something returns abap_true
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! a reference to the popup's own attribute that holds its value, typed
    "! as said above - unbound for a popup without a value
    METHODS value
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! the value as text, for a popup with a single value - else empty
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS factory
      IMPORTING
        val             TYPE any
        title           TYPE clike OPTIONAL
      RETURNING
        VALUE(r_result) TYPE REF TO /z2ui5/cl_utk_pop_data.

    DATA mr_data TYPE REF TO data.

  PROTECTED SECTION.
    DATA title  TYPE string VALUE `Table View`.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_pop_data IMPLEMENTATION.

  METHOD display.

    FIELD-SYMBOLS <data> TYPE any.
      DATA lt_result TYPE /z2ui5/cl_utk_util_context=>ty_t_name_value.

    ASSIGN mr_data->* TO <data>.

    IF /z2ui5/cl_utk_util_context=>rtti_check_table( <data> ) IS NOT INITIAL.

      client->nav_app_call( /z2ui5/cl_utk_pop_table=>factory( i_tab   = <data>
                                                         i_title = title ) ).

    ELSEIF /z2ui5/cl_utk_util_context=>rtti_check_structure( <data> ) IS NOT INITIAL.


      lt_result = /z2ui5/cl_utk_util_context=>itab_get_by_struc( <data> ).
      client->nav_app_call( /z2ui5/cl_utk_pop_table=>factory( i_tab   = lt_result
                                                         i_title = title ) ).

    ENDIF.

  ENDMETHOD.

  METHOD factory.

    FIELD-SYMBOLS <data> TYPE any.

    CREATE OBJECT r_result.
    IF title IS NOT INITIAL.
      r_result->title = title.
    ENDIF.
    CREATE DATA r_result->mr_data LIKE val.

    ASSIGN r_result->mr_data->* TO <data>.
    <data> = val.

  ENDMETHOD.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.
      display( ).
      RETURN.
    ENDIF.
    client->nav_app_leave( ).

  ENDMETHOD.

  METHOD check_confirmed.

    " shows something only - nothing to decline
    result = abap_true.

  ENDMETHOD.

  METHOD value.

    result = mr_data.

  ENDMETHOD.

  METHOD value_string.

    " no single value - empty
    CLEAR result.

  ENDMETHOD.

ENDCLASS.
