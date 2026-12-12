"! The default store of the attachment popup: GOS attachments of a business
"! object, as the Services for Object menu of SAP GUI shows them - object_type
"! `BUS2012` with a purchase order number. Standard ABAP only: on ABAP Cloud
"! every method raises z2ui5_cx_utk_util_error (GOS is not released there).
"!
"! It checks no authorization: SAPoffice lets every user read every
"! attachment. Inherit from it, check in your methods who may see or change
"! the business object, call super - and pass the name of your class to
"! z2ui5_cl_utk_pop_attach=>factory( ).
CLASS /z2ui5/cl_utk_pop_att_gos DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_utk_pop_store.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_pop_att_gos IMPLEMENTATION.

  METHOD /z2ui5/if_utk_pop_store~list.

    result = /z2ui5/cl_utk_util_context=>gos_list( object_type = object_type
                                                  object_key  = object_key ).

  ENDMETHOD.

  METHOD /z2ui5/if_utk_pop_store~read.

    " gos_read( ) reads any SAPoffice document: only one of this object
    DATA lt_file TYPE /z2ui5/cl_utk_util_context=>ty_t_gos.

    lt_file = /z2ui5/cl_utk_util_context=>gos_list( object_type = object_type
                                                   object_key  = object_key ).
    READ TABLE lt_file WITH KEY doc_id = doc_id TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0 OR doc_id IS INITIAL.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING
          val = |The document is not attached to { object_type } { object_key }|.
    ENDIF.
    result = /z2ui5/cl_utk_util_context=>gos_read( doc_id ).

  ENDMETHOD.

  METHOD /z2ui5/if_utk_pop_store~add.

    /z2ui5/cl_utk_util_context=>gos_attach( object_type = object_type
                                           object_key  = object_key
                                           file_name   = file_name
                                           content     = content ).

  ENDMETHOD.

  METHOD /z2ui5/if_utk_pop_store~delete.

    /z2ui5/cl_utk_util_context=>gos_delete( object_type = object_type
                                           object_key  = object_key
                                           doc_id      = doc_id ).

  ENDMETHOD.

ENDCLASS.
