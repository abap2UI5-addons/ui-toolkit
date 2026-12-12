"! Sample: the embedded mode of the popups - z2ui5_cl_utk_pop_log,
"! z2ui5_cl_utk_pop_chat, z2ui5_cl_utk_pop_attach, z2ui5_cl_utk_pop_dtelsrch
"! and z2ui5_cl_utk_pop_msg_srch as a part of this page instead of a popup.
"! The host keeps the instance in a public attribute, sets mo_parent_view
"! to the node the block renders into before every main( ), calls main( )
"! in every roundtrip and displays its view again when the block sets
"! mv_view_display. One block at a time: the two searches share the event
"! SEARCH. The chat is answered by this class (z2ui5_if_utk_pop_chat), the
"! attachments are kept by the store of sample 19 - no model, no GOS.
CLASS /z2ui5/cl_utk_app_smp_14 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.
    INTERFACES /z2ui5/if_utk_pop_chat.

    CONSTANTS:
      BEGIN OF cs_block,
        log    TYPE string VALUE `LOG`,
        chat   TYPE string VALUE `CHAT`,
        attach TYPE string VALUE `ATTACH`,
        dtel   TYPE string VALUE `DTEL`,
        msg    TYPE string VALUE `MSG`,
      END OF cs_block.

    "! the block shown, one of cs_block
    DATA mv_block  TYPE string.

    " the embedded blocks - public, so that their bindings reach them
    DATA mo_log    TYPE REF TO /z2ui5/cl_utk_pop_log.
    DATA mo_chat   TYPE REF TO /z2ui5/cl_utk_pop_chat.
    DATA mo_attach TYPE REF TO /z2ui5/cl_utk_pop_attach.
    DATA mo_dtel   TYPE REF TO /z2ui5/cl_utk_pop_dtelsrch.
    DATA mo_msg    TYPE REF TO /z2ui5/cl_utk_pop_msg_srch.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    "! the instance of the block chosen - the others go
    METHODS block_create.

    "! the block rendered into parent - abap_true when it asks for its view
    METHODS block_render
      IMPORTING
        parent        TYPE REF TO /z2ui5/cl_ui5_view_builder
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! @parameter display | the host itself has to display: the first view, a
    "!                      return, another block
    METHODS view_display
      IMPORTING
        display TYPE abap_bool.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_14 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mv_block = cs_block-log.
      block_create( ).
      view_display( abap_true ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( abap_true ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      IF client->get_event( ) = `BLOCK`.
        block_create( ).
        view_display( abap_true ).
      ELSE.
        " every other event belongs to the block: it gets its main( ) and
        " says whether the view has to be displayed again
        view_display( abap_false ).
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD block_create.
        DATA temp1 TYPE /z2ui5/cl_utk_util_context=>ty_t_msg.
        DATA temp2 LIKE LINE OF temp1.
        DATA temp3 TYPE REF TO /z2ui5/cl_utk_app_smp_19.

    CLEAR: mo_log, mo_chat, mo_attach, mo_dtel, mo_msg.

    " the key comes from the browser - only a block of the list is created
    CASE mv_block.
      WHEN cs_block-log.
        CLEAR temp1.
        temp2-type = `E`.
        temp2-text = `Material 4711 is locked by user MILLER`.
        INSERT temp2 INTO TABLE temp1.
        temp2-type = `W`.
        temp2-text = `Price is older than 30 days`.
        INSERT temp2 INTO TABLE temp1.
        temp2-type = `S`.
        temp2-text = `12 items checked`.
        INSERT temp2 INTO TABLE temp1.
        temp2-type = `I`.
        temp2-text = `Delivery date moved to next Monday`.
        INSERT temp2 INTO TABLE temp1.
        mo_log = /z2ui5/cl_utk_pop_log=>factory_by_msg( temp1 ).
      WHEN cs_block-chat.
        mo_chat = /z2ui5/cl_utk_pop_chat=>factory(
            i_answer_class = /z2ui5/cl_utk_util_context=>rtti_get_classname_by_ref( me )
            i_greeting     = `Hello - I repeat what you write.` ).
      WHEN cs_block-attach.
        " the store of sample 19: the key/value store instead of GOS
        CREATE OBJECT temp3 TYPE /z2ui5/cl_utk_app_smp_19.
        mo_attach = /z2ui5/cl_utk_pop_attach=>factory(
            i_object_type = `UTK_SAMPLE`
            i_object_key  = `4711`
            i_max_size    = 1048576
            i_store_class = /z2ui5/cl_utk_util_context=>rtti_get_classname_by_ref( temp3 ) ).
      WHEN cs_block-dtel.
        mo_dtel = /z2ui5/cl_utk_pop_dtelsrch=>factory( ).
      WHEN cs_block-msg.
        mo_msg = /z2ui5/cl_utk_pop_msg_srch=>factory( ).
    ENDCASE.

  ENDMETHOD.

  METHOD block_render.

    " the same three steps for every block: the node, main( ), the flag.
    " mo_parent_view is cleared again - a view builder does not go into the draft
    IF mo_log IS BOUND.
      mo_log->mo_parent_view = parent.
      mo_log->/z2ui5/if_app~main( client ).
      result = mo_log->mv_view_display.
      CLEAR: mo_log->mv_view_display, mo_log->mo_parent_view.
    ELSEIF mo_chat IS BOUND.
      mo_chat->mo_parent_view = parent.
      mo_chat->/z2ui5/if_app~main( client ).
      result = mo_chat->mv_view_display.
      CLEAR: mo_chat->mv_view_display, mo_chat->mo_parent_view.
    ELSEIF mo_attach IS BOUND.
      mo_attach->mo_parent_view = parent.
      mo_attach->/z2ui5/if_app~main( client ).
      result = mo_attach->mv_view_display.
      CLEAR: mo_attach->mv_view_display, mo_attach->mo_parent_view.
    ELSEIF mo_dtel IS BOUND.
      mo_dtel->mo_parent_view = parent.
      mo_dtel->/z2ui5/if_app~main( client ).
      result = mo_dtel->mv_view_display.
      CLEAR: mo_dtel->mv_view_display, mo_dtel->mo_parent_view.
    ELSEIF mo_msg IS BOUND.
      mo_msg->mo_parent_view = parent.
      mo_msg->/z2ui5/if_app~main( client ).
      result = mo_msg->mv_view_display.
      CLEAR: mo_msg->mv_view_display, mo_msg->mo_parent_view.
    ENDIF.

  ENDMETHOD.

  METHOD /z2ui5/if_utk_pop_chat~answer.

    " the last message is the user's
    DATA lv_count TYPE i.
      FIELD-SYMBOLS <temp4> LIKE LINE OF messages.
      DATA temp5 LIKE sy-tabix.
    lv_count = lines( messages ).
    IF lv_count > 0.
      temp5 = sy-tabix.
      READ TABLE messages INDEX lv_count ASSIGNING <temp4>.
      sy-tabix = temp5.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result = |You wrote: { <temp4>-content }|.
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            " abap2ui5lint-disable unused-namespace-declaration -- the embedded blocks write controls with these prefixes into this view
            )->a( n = `xmlns:core`   v = `sap.ui.core`
            )->a( n = `xmlns:z2ui5`  v = `z2ui5.cc`
            " abap2ui5lint-enable unused-namespace-declaration
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Popups embedded in a Page`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    " the host's own content first
    page->ele( `subHeader`
        )->ele( `Toolbar`
            )->ele( `SegmentedButton`
                )->a( n = `selectedKey`     v = client->_bind( mv_block )
                )->a( n = `selectionChange` v = client->_event( `BLOCK` )
                )->ele( `items`
                    )->tag( `SegmentedButtonItem`
                        )->a( n = `key`  v = cs_block-log
                        )->a( n = `text` v = `Log`
                    )->tag( `SegmentedButtonItem`
                        )->a( n = `key`  v = cs_block-chat
                        )->a( n = `text` v = `Chat`
                    )->tag( `SegmentedButtonItem`
                        )->a( n = `key`  v = cs_block-attach
                        )->a( n = `text` v = `Attachments`
                    )->tag( `SegmentedButtonItem`
                        )->a( n = `key`  v = cs_block-dtel
                        )->a( n = `text` v = `Data Elements`
                    )->tag( `SegmentedButtonItem`
                        )->a( n = `key`  v = cs_block-msg
                        )->a( n = `text` v = `Messages` ).

    " then the block: it appends its content to the page
    IF block_render( page ) = abap_true OR display = abap_true.
      client->view_display( view->stringify( ) ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
