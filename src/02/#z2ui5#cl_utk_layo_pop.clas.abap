CLASS /z2ui5/cl_utk_layo_pop DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " abap2ui5lint-disable-next-line unbound-public-attribute -- the calling apps read it after nav_app_leave( ) to decide whether to re-render
    DATA mv_rerender    TYPE abap_bool.

    TYPES:
      BEGIN OF ty_s_sorting,
        sorting TYPE string,
        descr   TYPE string,
      END OF ty_s_sorting.
    TYPES ty_t_sorting TYPE STANDARD TABLE OF ty_s_sorting WITH DEFAULT KEY.

    TYPES BEGIN OF ty_s_layo.
            INCLUDE TYPE /z2ui5/utk1.
    TYPES   selkz  TYPE abap_bool.
    TYPES   active TYPE c LENGTH 1.
    TYPES END OF ty_s_layo.
    TYPES ty_t_layo TYPE STANDARD TABLE OF ty_s_layo WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_s_col,
             col TYPE c LENGTH 2,
           END OF ty_s_col.

    TYPES temp1_bad50ed8a2 TYPE STANDARD TABLE OF ty_s_col WITH DEFAULT KEY.
DATA t_col          TYPE temp1_bad50ed8a2.

    DATA mo_layout      TYPE REF TO /z2ui5/cl_utk_layo_manager.
    DATA mt_layout      TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    DATA mt_head        TYPE ty_t_layo.
    DATA mv_descr       TYPE string.
    DATA mv_layout      TYPE string.
    DATA mv_def         TYPE abap_bool.
    DATA mv_usr         TYPE abap_bool.
    DATA mv_format      TYPE string.
    DATA mt_sorting     TYPE ty_t_sorting.
    DATA mv_tab         TYPE string.

    DATA mv_xl_label    TYPE i.
    DATA mv_xl_value    TYPE i.
    DATA mv_l_label     TYPE i.
    DATA mv_l_value     TYPE i.
    DATA mv_m_label     TYPE i.
    DATA mv_m_value     TYPE i.
    DATA mv_s_label     TYPE i.
    DATA mv_s_value     TYPE i.

    "! The events of a layout: the settings button opens the layout popup,
    "! a click on a column header (z2ui5_cl_utk_layo_builder=&gt;xml_build_table( )
    "! with i_col_sort) sorts the table.
    "! @parameter data | the table, for the column sort - see
    "!   z2ui5_cl_utk_layo_manager=&gt;set_data( )
    CLASS-METHODS on_event_layout
      IMPORTING
        !client TYPE REF TO /z2ui5/if_client
        !layout TYPE REF TO /z2ui5/cl_utk_layo_manager
        !data   TYPE REF TO data OPTIONAL.

    "! Back in the app from the layout popup: takes over into layout the
    "! layout the user arranged or chose there, when it is that layout - the
    "! same control and handles (z2ui5_cl_utk_layo_manager=&gt;is_same_layout( )).
    "! Call it for every layout of the app on the roundtrip on which
    "! check_on_navigated( ) is true:
    "!
    "!     ELSEIF client-&gt;check_on_navigated( ).
    "!       IF z2ui5_cl_utk_layo_pop=&gt;take_over( client = client layout = mo_layout ) = abap_true.
    "!         render_main( ).
    "!       ENDIF.
    "!
    "! result: abap_true when the app has to render its view again - the
    "! roundtrip is no return from the layout popup (a first start, a
    "! restored draft, a return from another app), or the popup changed
    "! what the view is built from (subcolumns, ...); abap_false on the
    "! return from the layout popup when the changed model alone shows the
    "! change, or when the popup was opened for another layout of the app.
    "! Always abap_false when check_on_navigated( ) is not true
    CLASS-METHODS take_over
      IMPORTING
        !client       TYPE REF TO /z2ui5/if_client
        !layout       TYPE REF TO /z2ui5/cl_utk_layo_manager
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS render_layout_function
      IMPORTING
        !xml          TYPE REF TO /z2ui5/cl_ui5_view_builder
        !client       TYPE REF TO /z2ui5/if_client
        !layout       TYPE REF TO /z2ui5/cl_utk_layo_manager
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

    "! the texts of the popup - see z2ui5_cl_utk_layo_manager=&gt;ty_s_pop_texts
    TYPES ty_s_texts TYPE /z2ui5/cl_utk_layo_manager=>ty_s_pop_texts.

    "! @parameter open_layout | abap_true: the popup starts on the Select tab
    "! @parameter delete_layout | abap_true: the popup starts on the Delete
    "!   tab; without either it starts on Edit
    "! @parameter texts | the texts of the popup - empty: the texts of the
    "!   layout (ms_popup-texts of z2ui5_cl_utk_layo_manager); an empty text
    "!   of either is the English one
    CLASS-METHODS factory
      IMPORTING
        !layout       TYPE REF TO /z2ui5/cl_utk_layo_manager
        open_layout   TYPE abap_bool  OPTIONAL
        delete_layout TYPE abap_bool  OPTIONAL
        texts         TYPE ty_s_texts OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_layo_pop.

    "! the English texts of the popup
    CLASS-METHODS default_texts
      RETURNING
        VALUE(result) TYPE ty_s_texts.

    "! the texts of the popup in a language - German for `D` and `DE` (case
    "! does not matter), English for any other
    "! @parameter langu | the language, sy-langu (`D`) or its ISO code (`DE`)
    CLASS-METHODS texts_by_language
      IMPORTING
        langu         TYPE clike DEFAULT sy-langu
      RETURNING
        VALUE(result) TYPE ty_s_texts.

    "! the texts given, an empty one the English one
    CLASS-METHODS texts_or_default
      IMPORTING
        texts         TYPE ty_s_texts
      RETURNING
        VALUE(result) TYPE ty_s_texts.

  PROTECTED SECTION.
    "! the texts the popup shows - texts_or_default( ) of factory( )
    DATA ms_texts       TYPE ty_s_texts.
    DATA mt_controls    TYPE /z2ui5/cl_utk_layo_manager=>ty_t_controls.
    DATA mv_open        TYPE abap_bool.
    DATA mv_delete      TYPE abap_bool.
    DATA mv_active_line TYPE string.

    DATA client  TYPE REF TO /z2ui5/if_client.

    METHODS render_edit.
    METHODS on_event.
    METHODS render_save.
    METHODS save_layout
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS get_layouts.
    METHODS init_edit.
    METHODS render_delete.
    METHODS render_tabstrip
      IMPORTING
        !dialog       TYPE REF TO /z2ui5/cl_ui5_view_builder
        active        TYPE string
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.
    METHODS render_add_subcolumn.
    METHODS on_event_subcolumns.
    METHODS check_rerender_necessary.

    METHODS on_init.

    METHODS render_open.

    "! the layout selected in mt_head - read again from the layouts the list
    "! offers (select_layouts( ) for this layout's control, handles and
    "! screen format), since mt_head is bound to the browser and a GUID in
    "! it is only what the browser sent; initial when nothing is selected or
    "! the selected layout is not offered (any more)
    METHODS get_selected_layout
      RETURNING
        VALUE(result) TYPE ty_s_layo.

    "! the layouts the Select and Delete tabs offer - the user's own and the
    "! shared ones of this layout's control, handles and screen format
    METHODS select_offered_layouts
      RETURNING
        VALUE(result) TYPE ty_t_layo.

    METHODS delete_selected_layout
      IMPORTING
        head          TYPE ty_s_layo
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! result: abap_false when the layout was deleted meanwhile - the
    "! current one stays
    METHODS set_selected_layout
      IMPORTING
        head          TYPE ty_s_layo
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the width as a CSS size: the number at its start - up to four
    "! digits and one decimal - with the unit typed behind it when it is
    "! rem, em, px or % (case does not matter, blanks between number and
    "! unit dropped), rem for a bare number or any other unit; empty when
    "! the width has no number (`auto`)
    CLASS-METHODS check_width_unit
      IMPORTING
        !width        TYPE /z2ui5/cl_utk_layo_db=>ty_s_position-width
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_db=>ty_s_position-width.

    "! the columns with the fixed columns of the app (ty_s_positions-fixed
    "! in before) put back as they were when the popup was opened: visible,
    "! and at their place in before - the others in the order of their
    "! sequence around them, and the sequence of every column its place.
    "! layout as it is when before has no fixed column
    "! @parameter layout | the columns as the user left them
    "! @parameter before | the columns when the popup was opened, in their order
    CLASS-METHODS keep_fixed
      IMPORTING
        !layout       TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions
        before        TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    "! the column fname moved before the column target, behind it with
    "! after - the sequence of every column then is its place. A fixed
    "! column (ty_s_positions-fixed) is not moved, and no other column
    "! is moved past one.
    "! result: layout as it is when nothing was moved
    CLASS-METHODS move_column
      IMPORTING
        fname         TYPE clike
        target        TYPE clike
        after         TYPE abap_bool DEFAULT abap_false
        !layout       TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.

    "! the row of the edit table the binding path of a row names - the
    "! path the drop event sends (`/MT_LAYOUT/3`, 0-based); initial when
    "! it names none
    METHODS row_of_path
      IMPORTING
        path          TYPE clike
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_utk_layo_manager=>ty_s_positions.

    "! the events of moving a column: the buttons up and down, and a drop
    METHODS on_event_move.

    "! the user's own layouts the button Reset deletes: the layout shown
    "! when it is his own, and his default layouts of its screen format -
    "! never a shared layout or another user's
    "! @parameter head    | the layouts offered - select_offered_layouts( )
    "! @parameter current | the layout shown
    CLASS-METHODS own_layouts_to_reset
      IMPORTING
        head          TYPE ty_t_layo
        current       TYPE /z2ui5/cl_utk_layo_manager=>ty_s_head
      RETURNING
        VALUE(result) TYPE ty_t_layo.

    "! asks before the button Reset deletes the user's own layout
    METHODS render_reset.

    "! deletes the user's own layouts (own_layouts_to_reset( )) and loads
    "! the default layout (z2ui5_cl_utk_layo_manager=&gt;default_layout( ))
    "! result: abap_false when no layout was loaded - the user may not
    "! delete his layout (nothing was deleted then), or there is nothing to
    "! load in its place
    METHODS reset_layout
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS on_event_gridlayout.
    METHODS render_add_gridlayout.
    METHODS update_values.

  PRIVATE SECTION.
    METHODS check_grid_sum
      IMPORTING
        !value        TYPE int4
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS edit_okay.
    METHODS search.

    "! one span of the grid layout popup: a combo box of 1 to 12 bound to
    "! bind, after a label when one is given
    METHODS render_grid_span
      IMPORTING
        !form TYPE REF TO /z2ui5/cl_ui5_view_builder
        label TYPE string OPTIONAL
        bind  TYPE string
        !text TYPE string.

ENDCLASS.


CLASS /z2ui5/cl_utk_layo_pop IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      on_init( ).
      init_edit( ).
      IF mv_open = abap_true.
        get_layouts( ).
        render_open( ).
      ELSEIF mv_delete = abap_true.
        get_layouts( ).
        render_delete( ).
      ELSE.
        render_edit( ).
      ENDIF.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " a restored draft - nothing of the popup is on screen any more
      init_edit( ).
      render_edit( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      update_values( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_init.
      DATA temp1 TYPE /z2ui5/cl_utk_layo_pop=>ty_t_sorting.
      DATA temp2 LIKE LINE OF temp1.

    IF mt_controls IS INITIAL.
      mt_controls = /z2ui5/cl_utk_layo_manager=>get_controls( ).


      CLEAR temp1.

      temp2-sorting = 'ASCENDING'.
      temp2-descr = ms_texts-ascending.
      INSERT temp2 INTO TABLE temp1.
      temp2-sorting = 'DESCENDING'.
      temp2-descr = ms_texts-descending.
      INSERT temp2 INTO TABLE temp1.
      temp2-sorting = ``.
      temp2-descr = ``.
      INSERT temp2 INTO TABLE temp1.
      mt_sorting = temp1.

    ENDIF.

  ENDMETHOD.

  METHOD render_edit.

    DATA popup TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA dialog TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA content TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA tab TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA list TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA cells TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA buttons TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA t_layout LIKE mo_layout->ms_layout-t_layout.
    DATA lt_comp TYPE abap_component_tab.
    DATA temp4 LIKE LINE OF mt_controls.
    DATA control LIKE REF TO temp4.
      DATA temp5 LIKE sy-subrc.
      DATA comp LIKE LINE OF lt_comp.
      FIELD-SYMBOLS <temp1> LIKE LINE OF lt_comp.
      DATA temp2 LIKE sy-tabix.
          DATA col TYPE REF TO /z2ui5/cl_ui5_view_builder.
      DATA temp6 LIKE sy-subrc.
      FIELD-SYMBOLS <temp7> LIKE LINE OF lt_comp.
      DATA temp8 LIKE sy-tabix.
    DATA temp1 TYPE /z2ui5/if_client=>ty_s_event_control.
      DATA temp3 TYPE string_table.
    popup = /z2ui5/cl_ui5_view_builder=>factory(
                      )->ele( n = `FragmentDefinition` ns = `core`
                      )->a( n = `xmlns` v = `sap.m`
                      )->a( n = `xmlns:core` v = `sap.ui.core` ).
    IF mo_layout->ms_popup-move = abap_true.
      popup->a( n = `xmlns:dnd` v = `sap.ui.core.dnd` ).
    ENDIF.


    dialog = popup->ele( `Dialog`
                       )->a( n = `title` t = ms_texts-title_edit
                       )->a( n = `contentWidth` v = `80%`
                       )->a( n = `contentHeight` v = `80%`
                       )->a( n = `afterClose` v = client->_event( 'CLOSE' ) ).


    content = render_tabstrip( dialog = dialog
                                     active = 'EDIT' ).


    tab = content->ele( `Table`
                    )->a( n = `growing` b = abap_true
                    )->a( n = `growingThreshold` v = `80`
                    )->a( n = `sticky` v = `ColumnHeaders`
                    )->a( n = `items` v = client->_bind( mt_layout ) ).


    " the search runs on every keystroke: the last firing is kept (a
    " roundtrip in flight drops the events behind it), without the busy
    " overlay
    CLEAR temp1.
    temp1-check_queue_last = abap_true.
    temp1-check_no_busy = abap_true.
    tab->ele( `headerToolbar`
        )->ele( `OverflowToolbar`
        )->tag( `ToolbarSpacer`
        )->tag( `SearchField`
        )->a( n = `width` v = `17.5rem`
        )->a( n = `placeholder` t = |{ /z2ui5/cl_utk_util_context=>rtti_get_data_element_texts( 'ROLLNAME' )-long
                                       }/{
                                         /z2ui5/cl_utk_util_context=>rtti_get_data_element_texts( 'NAME_FELD' )-long }|
        )->a( n = `liveChange` v = client->_event( val    = 'BUTTON_SEARCH'
                                                      arg    = `${$source>/value}`
                                                      s_ctrl = temp1 ) ).


    " the rows dragged to their place - the drop names the dragged row and
    " the row it was dropped on by their binding paths
    IF mo_layout->ms_popup-move = abap_true.
      CLEAR temp3.
      INSERT `${$parameters>/draggedControl}.getBindingContext().getPath()` INTO TABLE temp3.
      INSERT `${$parameters>/droppedControl}.getBindingContext().getPath()` INTO TABLE temp3.
      INSERT `${$parameters>/dropPosition}` INTO TABLE temp3.
      tab->ele( `dragDropConfig`
          )->ele( n = `DragDropInfo` ns = `dnd`
          )->a( n = `sourceAggregation` v = `items`
          )->a( n = `targetAggregation` v = `items`
          )->a( n = `dropPosition` v = `Between`
          )->a( n = `drop` v = client->_event(
                                   val   = 'COLUMN_DROP'
                                   t_arg = temp3 ) ).
    ENDIF.

    list = tab->ele( `ColumnListItem` ).


    cells = list->ele( `cells` ).


    columns = tab->ele( `columns` ).


    t_layout = mo_layout->ms_layout-t_layout.

    SORT t_layout BY visible DESCENDING
                     fname ASCENDING.


    lt_comp = /z2ui5/cl_utk_util_context=>rtti_get_t_attri_by_any( t_layout ).



    LOOP AT mt_controls REFERENCE INTO control WHERE control = mo_layout->ms_layout-s_head-control.


      READ TABLE lt_comp WITH KEY name = control->attribute TRANSPORTING NO FIELDS.
      temp5 = sy-subrc.
      IF NOT temp5 = 0.
        CONTINUE.
      ENDIF.



      temp2 = sy-tabix.
      READ TABLE lt_comp WITH KEY name = control->attribute ASSIGNING <temp1>.
      sy-tabix = temp2.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      comp = <temp1>.

      CASE control->attribute.
        WHEN 'TLABEL'.

          col = columns->ele( `Column`
                          )->a( n = `width` v = `15%`
                          )->ele( `header` ).
          col->tag( `Text`
              )->a( n = `text` t = ms_texts-col_row ).
        WHEN 'VISIBLE'.
          col = columns->ele( `Column`
                    )->a( n = `width` v = `10%`
                    )->ele( `header` ).
          col->tag( `Text`
              )->a( n = `text` t = ms_texts-col_visible ).
        WHEN 'MERGE'.
          col = columns->ele( `Column`
                    )->a( n = `width` v = `10%`
                    )->ele( `header` ).
          col->tag( `Text`
              )->a( n = `text` t = ms_texts-col_merge ).
        WHEN 'WIDTH'.
          col = columns->ele( `Column`
                    )->a( n = `width` v = `10%`
                    )->ele( `header` ).
          col->tag( `Text`
              )->a( n = `text` t = ms_texts-col_width ).
        WHEN 'SEQUENCE'.
          col = columns->ele( `Column`
                    )->a( n = `width` v = `10%`
                    )->ele( `header` ).
          col->tag( `Text`
              )->a( n = `text` t = ms_texts-col_sequence ).
        WHEN 'ALTERNATIVE_TEXT'.
          col = columns->ele( `Column`
                    )->a( n = `width` v = `10%`
                    )->ele( `header` ).
          col->tag( `Text`
              )->a( n = `text` t = ms_texts-col_alt_text ).
        WHEN 'REFERENCE_FIELD'.
          col = columns->ele( `Column`
                    )->a( n = `width` v = `10%`
                    )->ele( `header` ).
          col->tag( `Text`
              )->a( n = `text` t = ms_texts-col_ref_field ).
        WHEN 'SUBCOLUMN'.
          col = columns->ele( `Column`
                    )->a( n = `width` v = `15%`
                    )->ele( `header` ).
          col->tag( `Text`
              )->a( n = `text` t = ms_texts-col_subcolumn ).
        WHEN 'GRID_LAYOUT'.
          col = columns->ele( `Column`
                    )->a( n = `width` v = `5%`
                    )->ele( `header` ).
          col->tag( `Text`
              )->a( n = `text` t = ms_texts-col_grid ).
        WHEN 'NO_CONVEXIT'.
          col = columns->ele( `Column`
                    )->a( n = `width` v = `10%`
                    )->ele( `header` ).
          col->tag( `Text`
              )->a( n = `text` t = ms_texts-col_no_convexit ).
        WHEN 'SORTING'.
          col = columns->ele( `Column`
                    )->a( n = `width` v = `10%`
                    )->ele( `header` ).
          col->tag( `Text`
              )->a( n = `text` t = ms_texts-col_sorting ).
      ENDCASE.

    ENDLOOP.

    LOOP AT mt_controls REFERENCE INTO control WHERE control = mo_layout->ms_layout-s_head-control.


      READ TABLE lt_comp WITH KEY name = control->attribute TRANSPORTING NO FIELDS.
      temp6 = sy-subrc.
      IF NOT temp6 = 0.
        CONTINUE.
      ENDIF.


      temp8 = sy-tabix.
      READ TABLE lt_comp WITH KEY name = control->attribute ASSIGNING <temp7>.
      sy-tabix = temp8.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      comp = <temp7>.

      CASE comp-name.
        WHEN 'TLABEL'.

          cells->tag( `Text`
              )->a( n = `text` v = |\{FNAME\} { cl_abap_char_utilities=>cr_lf } \{TLABEL\} | ).

        WHEN 'VISIBLE'.

          " a fixed column of the app cannot be hidden
          cells->tag( `Switch`
              )->a( n = `type` v = `AcceptReject`
              )->a( n = `state` v = |\{{ /z2ui5/cl_ui5_view_builder=>component_path( comp-name ) }\}|
              )->a( n = `enabled` v = `{= !${FIXED} }` ).

        WHEN 'MERGE'.

          cells->tag( `Switch`
              )->a( n = `type` v = `AcceptReject`
              )->a( n = `state` v = |\{{ /z2ui5/cl_ui5_view_builder=>component_path( comp-name ) }\}| ).

        WHEN 'NO_CONVEXIT'.

          cells->ele( `VBox`
              )->a( n = `visible` v = |\{SHOW_CONVEXIT\}|
              )->tag( `Switch`
              )->a( n = `customTextOn` v = |\{CONVEXIT\}|
              )->a( n = `customTextOff` v = |\{CONVEXIT\}|
              )->a( n = `state` v = |\{{ /z2ui5/cl_ui5_view_builder=>component_path( comp-name ) }\}| ).

        WHEN 'WIDTH'.

          cells->tag( `Input`
              )->a( n = `value` v = |\{{ /z2ui5/cl_ui5_view_builder=>component_path( comp-name ) }\}|
              )->a( n = `maxLength` v = `10`
              )->a( n = `width` v = `5rem` ).

        WHEN 'SEQUENCE'.

          IF mo_layout->ms_popup-move = abap_false.
            cells->tag( `Input`
                )->a( n = `value` v = |\{{ /z2ui5/cl_ui5_view_builder=>component_path( comp-name ) }\}|
                )->a( n = `maxLength` v = `3`
                )->a( n = `width` v = `3rem`
                )->a( n = `type` v = `Number`
                )->a( n = `enabled` v = `{= !${FIXED} }` ).
          ELSE.
            " the sequence and the buttons that move the column - one cell
            cells->ele( `HBox`
                )->a( n = `alignItems` v = `Center`
                )->tag( `Input`
                )->a( n = `value` v = |\{{ /z2ui5/cl_ui5_view_builder=>component_path( comp-name ) }\}|
                )->a( n = `maxLength` v = `3`
                )->a( n = `width` v = `3rem`
                )->a( n = `type` v = `Number`
                )->a( n = `enabled` v = `{= !${FIXED} }`
                )->tag( `Button`
                )->a( n = `icon` v = `sap-icon://navigation-up-arrow`
                )->a( n = `tooltip` t = ms_texts-move_up
                )->a( n = `type` v = `Transparent`
                )->a( n = `enabled` v = `{= !${FIXED} }`
                )->a( n = `press` v = client->_event( val = 'COLUMN_UP'
                                                      arg = `${FNAME}` )
                )->tag( `Button`
                )->a( n = `icon` v = `sap-icon://navigation-down-arrow`
                )->a( n = `tooltip` t = ms_texts-move_down
                )->a( n = `type` v = `Transparent`
                )->a( n = `enabled` v = `{= !${FIXED} }`
                )->a( n = `press` v = client->_event( val = 'COLUMN_DOWN'
                                                      arg = `${FNAME}` ) ).
          ENDIF.

        WHEN 'ALTERNATIVE_TEXT'.

          cells->tag( `Input`
              )->a( n = `value` v = |\{{ /z2ui5/cl_ui5_view_builder=>component_path( comp-name ) }\}| ).

        WHEN 'SUBCOLUMN'.

          cells->tag( `Button`
              )->a( n = `text` v = |\{{ /z2ui5/cl_ui5_view_builder=>component_path( comp-name ) }\}|
              )->a( n = `icon` v = `sap-icon://add`
              )->a( n = `width` v = `100%`
              )->a( n = `press` v = client->_event( val = 'CALL_SUBCOLUMN'
                                                 arg = `${FNAME}` ) ).

        WHEN 'SORTING'.

          cells->ele( `ComboBox`
              )->a( n = `selectedKey` v = |\{{ /z2ui5/cl_ui5_view_builder=>component_path( comp-name ) }\}|
              )->a( n = `items` v = client->_bind( mt_sorting )
              )->a( n = `width` v = `5rem`
              )->tag( n = `Item` ns = `core`
              )->a( n = `key` v = `{SORTING}`
              )->a( n = `text` v = `{DESCR}` ).

        WHEN 'REFERENCE_FIELD'.

          cells->ele( `ComboBox`
              )->a( n = `selectedKey` v = |\{{ /z2ui5/cl_ui5_view_builder=>component_path( comp-name ) }\}|
              )->a( n = `items` v = client->_bind( mo_layout->ms_layout-t_layout )
              )->a( n = `width` v = `10rem`
              )->tag( n = `Item` ns = `core`
              )->a( n = `key` v = `{FNAME}`
              )->a( n = `text` v = `{FNAME} - {TLABEL}` ).

        WHEN 'GRID_LAYOUT'.

          cells->tag( `Button`
              )->a( n = `text` v = |\{{ /z2ui5/cl_ui5_view_builder=>component_path( comp-name ) }\}|
              )->a( n = `icon` v = `sap-icon://grid`
              )->a( n = `width` v = `5rem`
              )->a( n = `press` v = client->_event( val = 'CALL_GRIDLAYOUT'
                                                 arg = `${FNAME}` ) ).

      ENDCASE.

    ENDLOOP.

    buttons = dialog->ele( `buttons` ).
    IF mo_layout->ms_popup-reset = abap_true.
      buttons->tag( `Button`
          )->a( n = `text` t = ms_texts-reset
          )->a( n = `icon` v = `sap-icon://reset`
          )->a( n = `tooltip` t = ms_texts-reset_tooltip
          )->a( n = `press` v = client->_event( 'EDIT_RESET' ) ).
    ENDIF.
    buttons->tag( `Button`
        )->a( n = `text` t = ms_texts-close
        )->a( n = `icon` v = `sap-icon://sys-cancel-2`
        )->a( n = `press` v = client->_event( 'CLOSE' )
        )->tag( `Button`
        )->a( n = `text` t = ms_texts-ok
        )->a( n = `icon` v = `sap-icon://accept`
        )->a( n = `press` v = client->_event( 'EDIT_OKAY' )
        )->tag( `Button`
        )->a( n = `text` t = ms_texts-save
        )->a( n = `press` v = client->_event( 'EDIT_SAVE' )
        )->a( n = `icon` v = `sap-icon://save`
        )->a( n = `type` v = `Emphasized` ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD on_event.
        DATA selected TYPE /z2ui5/cl_utk_layo_pop=>ty_s_layo.
          DATA temp9 LIKE sy-subrc.

    CASE client->get_event( ).

      WHEN 'TAB_SELECT'.

        " mv_tab is two-way bound to the IconTabBar selectedKey and already
        " carries the newly selected tab here.
        CASE mv_tab.
          WHEN 'SELECT'.
            get_layouts( ).
            render_open( ).
          WHEN 'DELETE'.
            get_layouts( ).
            render_delete( ).
          WHEN OTHERS.
            init_edit( ).
            render_edit( ).
        ENDCASE.

      WHEN 'EDIT_OKAY'.

        edit_okay( ).

      WHEN 'BUTTON_SEARCH'.

        search( ).

      WHEN 'CLOSE'.

        mo_layout->ms_layout = mo_layout->ms_layout_tmp.

        client->popup_destroy( ).

        client->nav_app_leave( ).

      WHEN 'EDIT_SAVE'.

        render_save( ).

      WHEN 'SAVE_CLOSE'.

        client->popup_destroy( ).

        render_edit( ).

      WHEN 'SAVE_SAVE'.

        " Only leave the save dialog when the layout was really persisted,
        " so a failed save (e.g. missing name) keeps the dialog open.
        IF save_layout( ) = abap_true.
          edit_okay( ).
        ENDIF.

      WHEN 'OPEN_SELECT'.

        " nothing selected (or no layout at all): loading guid '' gave a
        " layout without head - no control, no handles, nothing to save to

        selected = get_selected_layout( ).
        IF selected-guid IS INITIAL.

          READ TABLE mt_head WITH KEY selkz = abap_true TRANSPORTING NO FIELDS.
          temp9 = sy-subrc.
          IF temp9 = 0.
            " a row is selected, but the list does not offer it (any more):
            " deleted meanwhile in another session - or a GUID the browser
            " made up. The list again, as it is now
            client->message_toast_display( ms_texts-msg_not_found ).
            get_layouts( ).
            render_open( ).
          ELSE.
            client->message_toast_display( ms_texts-msg_none_selected ).
          ENDIF.
          RETURN.
        ENDIF.

        IF set_selected_layout( selected ) = abap_false.
          get_layouts( ).
          render_open( ).
          RETURN.
        ENDIF.

        mv_rerender = abap_true.

        client->popup_destroy( ).

        client->nav_app_leave( keep_messages = abap_true ).

      WHEN 'DELETE_SELECT'.

        " Only remove the row from the list when the delete was committed,
        " otherwise the layout would reappear on the next selection.
        IF delete_selected_layout( get_selected_layout( ) ) = abap_true.
          DELETE mt_head WHERE selkz = abap_true.
        ENDIF.


      WHEN 'EDIT_RESET'.

        render_reset( ).

      WHEN 'RESET_CANCEL'.

        client->popup_destroy( ).
        render_edit( ).

      WHEN 'RESET_CONFIRM'.

        IF reset_layout( ) = abap_false.
          client->popup_destroy( ).
          render_edit( ).
          RETURN.
        ENDIF.

        mv_rerender = abap_true.

        client->popup_destroy( ).

        client->nav_app_leave( keep_messages = abap_true ).

      WHEN 'COLUMN_UP' OR 'COLUMN_DOWN' OR 'COLUMN_DROP'.

        on_event_move( ).

      WHEN OTHERS.

        on_event_subcolumns( ).

        on_event_gridlayout( ).

    ENDCASE.

  ENDMETHOD.

  METHOD search.
    DATA temp10 TYPE string_table.

    mt_layout = mo_layout->ms_layout-t_layout.


    CLEAR temp10.
    INSERT `FNAME` INTO TABLE temp10.
    INSERT `ROLLNAME` INTO TABLE temp10.
    INSERT `TLABEL` INTO TABLE temp10.
    /z2ui5/cl_utk_util_context=>itab_filter_by_val(
      EXPORTING
        val         = client->get_event_arg( )
        fields      = temp10
        " field names and data elements are upper case - "weight" finds CONF_WEIGHT
        ignore_case = abap_true
      CHANGING
        tab    = mt_layout ).


  ENDMETHOD.

  METHOD edit_okay.

    DATA temp12 LIKE LINE OF mo_layout->ms_layout-t_layout.
    DATA layout LIKE REF TO temp12.
    LOOP AT mo_layout->ms_layout-t_layout REFERENCE INTO layout.
      " the alternative text is a data element name for a table or form, a
      " label as typed in the generic mode
      IF mo_layout->ms_layout-s_head-control <> /z2ui5/cl_utk_layo_manager=>generic.
        layout->alternative_text = to_upper( layout->alternative_text ).
        layout->width            = check_width_unit( layout->width ).
      ENDIF.
      layout->tlabel = mo_layout->text_of( layout->* ).
    ENDLOOP.

    mo_layout->ms_layout-t_layout = /z2ui5/cl_utk_layo_manager=>sort_by_sequence( mo_layout->ms_layout-t_layout ).
    mo_layout->ms_layout-t_layout = keep_fixed( layout = mo_layout->ms_layout-t_layout
                                                before = mo_layout->ms_layout_tmp-t_layout ).

    check_rerender_necessary( ).

    client->popup_destroy( ).

    " keep_messages: the toast of save_layout( ) - `Data saved.` - is shown
    " in the app; without it the leave drops everything this app queued
    client->nav_app_leave( keep_messages = abap_true ).

  ENDMETHOD.

  METHOD factory.

    CREATE OBJECT result.

    result->mo_layout = layout.

    result->mt_layout = layout->ms_layout-t_layout.

    result->mv_open   = open_layout.
    result->mv_delete = delete_layout.

    result->mo_layout->ms_layout_tmp = result->mo_layout->ms_layout.

    IF texts IS NOT INITIAL.
      result->ms_texts = texts_or_default( texts ).
    ELSE.
      result->ms_texts = texts_or_default( layout->ms_popup-texts ).
    ENDIF.

  ENDMETHOD.

  METHOD default_texts.

    result-title_edit           = `Edit Layout`.
    result-title_select         = `Select Layout`.
    result-title_delete         = `Delete Layout`.
    result-title_subcolumns     = `Define Subcolumns`.
    result-title_grid           = `Grid Layout`.
    result-title_reset          = `Reset Layout`.
    result-tab_edit             = `Edit`.
    result-tab_select           = `Select`.
    result-tab_delete           = `Delete`.
    result-col_row              = `Row`.
    result-col_visible          = `Visible`.
    result-col_merge            = `Merge`.
    result-col_width            = `Width in rem, px or %`.
    result-col_sequence         = `Sequence`.
    result-col_alt_text         = `Alternative Text`.
    result-col_ref_field        = `Reference Field`.
    result-col_subcolumn        = `Subcolumn`.
    result-col_grid             = `Layout`.
    result-col_no_convexit      = `No Conversion Exit`.
    result-col_sorting          = `Sorting`.
    result-ascending            = `Ascending`.
    result-descending           = `Descending`.
    result-layout               = `Layout`.
    result-description          = `Description`.
    result-active               = `Active`.
    result-screen_format        = `Screen Format`.
    result-is_default           = `Default`.
    result-save_options         = `Save Options`.
    result-default_layout       = `Default Layout`.
    result-user_specific        = `User specific`.
    result-screen_size          = `Screen Size`.
    result-format_l             = `Large  - Terminal`.
    result-format_s             = `Small - Handheld`.
    result-close                = `Close`.
    result-ok                   = `OK`.
    result-save                 = `Save`.
    result-back                 = `Back`.
    result-delete               = `Delete`.
    result-cancel               = `Cancel`.
    result-reset                = `Reset`.
    result-reset_tooltip        = `Delete your own layout and load the default layout`.
    result-reset_question       = `Your own layout is deleted and the default layout is loaded.`.
    result-move_up              = `Move up`.
    result-move_down            = `Move down`.
    result-no_subcolumns        = `No subcolumns defined`.
    result-delete_all           = `Delete All`.
    result-add_item             = `Add Item`.
    result-grid_form            = `Define Label and Value Span`.
    result-label_span           = `Label Span`.
    result-value_span           = `Value Span`.
    result-msg_not_found        = `Layout no longer exists.`.
    result-msg_none_selected    = `No layout selected.`.
    result-msg_name_missing     = `Layout name missing.`.
    result-msg_no_auth_shared   = `You are not authorized to save a layout for all users - save it as user specific.`.
    result-msg_no_auth_save     = `You are not authorized to save this layout.`.
    result-msg_not_saved        = `Layout could not be saved.`.
    result-msg_saved            = `Data saved.`.
    result-msg_not_deleted      = `Layout could not be deleted.`.
    result-msg_shared_no_delete = `A shared layout is used by every user and cannot be deleted here.`.
    result-msg_other_user       = `Only the user who saved this layout can delete it.`.
    result-msg_no_auth_delete   = `You are not authorized to delete this layout.`.
    result-msg_deleted          = `Layout deleted.`.
    result-msg_default_loaded   = `Default layout loaded.`.
    result-msg_fixed            = `A fixed column keeps its place.`.
    result-msg_grid_max         = `Maximum number of columns (12) exceeded`.

  ENDMETHOD.

  METHOD texts_by_language.

    DATA lv_langu TYPE string.

    lv_langu = to_upper( condense( langu ) ).
    IF lv_langu <> `D` AND lv_langu <> `DE`.
      result = default_texts( ).
      RETURN.
    ENDIF.

    result-title_edit           = `Layout bearbeiten`.
    result-title_select         = `Layout auswählen`.
    result-title_delete         = `Layout löschen`.
    result-title_subcolumns     = `Unterspalten festlegen`.
    result-title_grid           = `Rasterlayout`.
    result-title_reset          = `Layout zurücksetzen`.
    result-tab_edit             = `Bearbeiten`.
    result-tab_select           = `Auswählen`.
    result-tab_delete           = `Löschen`.
    result-col_row              = `Zeile`.
    result-col_visible          = `Sichtbar`.
    result-col_merge            = `Zusammenfassen`.
    result-col_width            = `Breite in rem, px oder %`.
    result-col_sequence         = `Reihenfolge`.
    result-col_alt_text         = `Alternativer Text`.
    result-col_ref_field        = `Referenzfeld`.
    result-col_subcolumn        = `Unterspalte`.
    result-col_grid             = `Layout`.
    result-col_no_convexit      = `Ohne Konvertierungsexit`.
    result-col_sorting          = `Sortierung`.
    result-ascending            = `Aufsteigend`.
    result-descending           = `Absteigend`.
    result-layout               = `Layout`.
    result-description          = `Beschreibung`.
    result-active               = `Aktiv`.
    result-screen_format        = `Bildschirmformat`.
    result-is_default           = `Standard`.
    result-save_options         = `Sicherungsoptionen`.
    result-default_layout       = `Standardlayout`.
    result-user_specific        = `Benutzerspezifisch`.
    result-screen_size          = `Bildschirmgröße`.
    result-format_l             = `Groß - Terminal`.
    result-format_s             = `Klein - Handgerät`.
    result-close                = `Schließen`.
    result-ok                   = `OK`.
    result-save                 = `Sichern`.
    result-back                 = `Zurück`.
    result-delete               = `Löschen`.
    result-cancel               = `Abbrechen`.
    result-reset                = `Zurücksetzen`.
    result-reset_tooltip        = `Eigenes Layout löschen und das Standardlayout laden`.
    result-reset_question       = `Ihr eigenes Layout wird gelöscht und das Standardlayout geladen.`.
    result-move_up              = `Nach oben`.
    result-move_down            = `Nach unten`.
    result-no_subcolumns        = `Keine Unterspalten festgelegt`.
    result-delete_all           = `Alle löschen`.
    result-add_item             = `Hinzufügen`.
    result-grid_form            = `Spannen von Bezeichnung und Wert festlegen`.
    result-label_span           = `Spanne Bezeichnung`.
    result-value_span           = `Spanne Wert`.
    result-msg_not_found        = `Das Layout existiert nicht mehr.`.
    result-msg_none_selected    = `Kein Layout ausgewählt.`.
    result-msg_name_missing     = `Der Name des Layouts fehlt.`.
    result-msg_no_auth_shared   = `Sie dürfen kein Layout für alle Benutzer sichern - sichern Sie es benutzerspezifisch.`.
    result-msg_no_auth_save     = `Sie dürfen dieses Layout nicht sichern.`.
    result-msg_not_saved        = `Das Layout konnte nicht gesichert werden.`.
    result-msg_saved            = `Daten gesichert.`.
    result-msg_not_deleted      = `Das Layout konnte nicht gelöscht werden.`.
    result-msg_shared_no_delete = `Ein gemeinsames Layout nutzen alle Benutzer, es kann hier nicht gelöscht werden.`.
    result-msg_other_user       = `Nur der Benutzer, der dieses Layout gesichert hat, kann es löschen.`.
    result-msg_no_auth_delete   = `Sie dürfen dieses Layout nicht löschen.`.
    result-msg_deleted          = `Layout gelöscht.`.
    result-msg_default_loaded   = `Standardlayout geladen.`.
    result-msg_fixed            = `Eine feste Spalte bleibt an ihrem Platz.`.
    result-msg_grid_max         = `Höchstzahl der Spalten (12) überschritten`.

  ENDMETHOD.

  METHOD texts_or_default.

    FIELD-SYMBOLS <text>    TYPE any.
    FIELD-SYMBOLS <default> TYPE any.
    DATA ls_default TYPE ty_s_texts.

    result = texts.
    ls_default = default_texts( ).
    DO.
      ASSIGN COMPONENT sy-index OF STRUCTURE result TO <text>.
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      ASSIGN COMPONENT sy-index OF STRUCTURE ls_default TO <default>.
      IF <text> IS INITIAL.
        <text> = <default>.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD render_layout_function.

    result = xml.

    " the generic mode loads its default variant on the first use - before
    " the button takes the guid, or it would fire the guid of a layout that
    " the default has replaced by then
    layout->prepare( ).

    result->tag( `Button`
        )->a( n = `icon` v = `sap-icon://action-settings`
        )->a( n = `press` v = client->_event( layout->ms_layout-s_head-guid ) ).

  ENDMETHOD.

  METHOD render_save.

    DATA popup TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA dialog TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA form TYPE REF TO /z2ui5/cl_ui5_view_builder.
    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core`
            )->a( n = `xmlns:form` v = `sap.ui.layout.form` ).


    dialog = popup->ele( `Dialog`
        )->a( n = `title`        t = ms_texts-save
        )->a( n = `contentWidth` v = `80%`
        )->a( n = `afterClose`   v = client->_event( 'SAVE_CLOSE' ) ).


    form = dialog->ele( `content`
        )->ele( n = `SimpleForm` ns = `form`
            )->a( n = `title`                   t = ms_texts-layout
            )->a( n = `emptySpanL`              v = `0`
            )->a( n = `emptySpanM`              v = `0`
            )->a( n = `emptySpanS`              v = `0`
            )->a( n = `emptySpanXL`             v = `0`
            )->a( n = `labelSpanL`              v = `4`
            )->a( n = `labelSpanM`              v = `4`
            )->a( n = `labelSpanS`              v = `4`
            )->a( n = `labelSpanXL`             v = `4`
            )->a( n = `singleContainerFullSize` b = abap_true
            )->a( n = `columnsXL`               v = `2`
            )->a( n = `columnsL`                v = `2`
            )->a( n = `columnsM`                v = `2`
            )->a( n = `editable`                b = abap_true ).

    " ONE content aggregation: a second form:content tag replaces the first,
    " and a Toolbar beside it lands in content anyway. In content, each
    " Toolbar opens a new form container - the two sections of the form
    form->ele( n = `content` ns = `form`
        )->ele( `Toolbar`
            )->tag( `Title`
                )->a( n = `text` t = ms_texts-layout

        )->end(
        )->tag( `Label`
            )->a( n = `text` t = ms_texts-layout
        )->tag( `Input`
            )->a( n = `maxLength` v = `40`
            )->a( n = `value`     v = client->_bind( mv_layout )
        )->tag( `Label`
            )->a( n = `text` t = ms_texts-description
        )->tag( `Input`
            )->a( n = `value` v = client->_bind( mv_descr )
        )->ele( `Toolbar`
            )->tag( `Title`
                )->a( n = `text` t = ms_texts-save_options

        )->end(
        )->tag( `Label`
            )->a( n = `text` t = ms_texts-default_layout
        )->tag( `Switch`
            )->a( n = `type`  v = `AcceptReject`
            )->a( n = `state` v = client->_bind( mv_def )
        )->tag( `Label`
            )->a( n = `text` t = ms_texts-user_specific
        )->tag( `Switch`
            )->a( n = `type`  v = `AcceptReject`
            )->a( n = `state` v = client->_bind( mv_usr )
        )->tag( `Label`
            )->a( n = `text` t = ms_texts-screen_size
        )->ele( `ComboBox`
            )->a( n = `selectedKey` v = client->_bind( mv_format )

            )->tag( n = `Item` ns = `core`
                )->a( n = `key`  v = /z2ui5/cl_utk_layo_manager=>screen_format_l
                )->a( n = `text` t = ms_texts-format_l
            )->tag( n = `Item` ns = `core`
                )->a( n = `key`  v = /z2ui5/cl_utk_layo_manager=>screen_format_s
                )->a( n = `text` t = ms_texts-format_s ).

    dialog->ele( `buttons`

        )->tag( `Button`
            )->a( n = `press` v = client->_event( 'SAVE_CLOSE' )
            )->a( n = `text`  t = ms_texts-back
            )->a( n = `icon`  v = `sap-icon://nav-back`
        )->tag( `Button`
            )->a( n = `press` v = client->_event( 'SAVE_SAVE' )
            )->a( n = `text`  t = ms_texts-save
            )->a( n = `icon`  v = `sap-icon://save`
            )->a( n = `type`  v = `Accept` ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD save_layout.

    DATA position  TYPE /z2ui5/cl_utk_layo_db=>ty_s_position.
    DATA positions TYPE /z2ui5/cl_utk_layo_db=>ty_t_position.
    DATA saved     TYPE /z2ui5/cl_utk_layo_db=>ty_s_head.
      DATA user LIKE sy-uname.
    DATA temp13 TYPE /z2ui5/utk1.
    DATA head LIKE temp13.
    DATA temp14 TYPE string.
    DATA action LIKE temp14.
DATA BEGIN OF head_db.
DATA guid TYPE /z2ui5/utk1-guid.
DATA layout TYPE /z2ui5/utk1-layout.
DATA control TYPE /z2ui5/utk1-control.
DATA handle01 TYPE /z2ui5/utk1-handle01.
DATA handle02 TYPE /z2ui5/utk1-handle02.
DATA handle03 TYPE /z2ui5/utk1-handle03.
DATA handle04 TYPE /z2ui5/utk1-handle04.
DATA uname TYPE /z2ui5/utk1-uname.
DATA END OF head_db.
    DATA temp15 LIKE LINE OF mo_layout->ms_layout-t_layout.
    DATA r_layout LIKE REF TO temp15.
      DATA temp16 LIKE sy-subrc.
      DATA temp17 LIKE sy-subrc.
      DATA layout LIKE LINE OF mo_layout->ms_layout-t_layout.
        DATA temp18 LIKE sy-subrc.
        DATA temp19 LIKE sy-subrc.

    IF mv_layout IS INITIAL.
      client->message_toast_display( ms_texts-msg_name_missing ).
      RETURN.
    ENDIF.

    IF mv_usr = abap_true.

      user = sy-uname.
    ENDIF.

    " a layout opened without a screen format is read as L
    " (z2ui5_cl_utk_layo_manager=>select_layouts) - it is saved as one
    IF mv_format IS INITIAL.
      mv_format = /z2ui5/cl_utk_layo_manager=>screen_format_l.
    ENDIF.


    CLEAR temp13.
    temp13-guid = mo_layout->ms_layout-s_head-guid.
    temp13-layout = mv_layout.
    temp13-control = mo_layout->ms_layout-s_head-control.
    temp13-handle01 = mo_layout->ms_layout-s_head-handle01.
    temp13-handle02 = mo_layout->ms_layout-s_head-handle02.
    temp13-handle03 = mo_layout->ms_layout-s_head-handle03.
    temp13-handle04 = mo_layout->ms_layout-s_head-handle04.
    temp13-screen_format = mv_format.
    temp13-descr = mv_descr.
    temp13-def = mv_def.
    temp13-uname = user.

    head = temp13.

    " A shared layout (no user) is offered to, and loaded as default by,
    " every user of the app: whether a user may save one is
    " z2ui5_if_utk_layo_auth's decision. The shipped default allows it, as
    " before the hook existed; a system that wants to restrict shared
    " layouts implements the interface with its own authorization object

    IF head-uname IS INITIAL.
      temp14 = /z2ui5/if_utk_layo_auth=>cs_action-save_shared.
    ELSE.
      temp14 = /z2ui5/if_utk_layo_auth=>cs_action-save_own.
    ENDIF.

    action = temp14.
    IF /z2ui5/cl_utk_layo_auth=>check( action = action
                                  head   = head ) = abap_false.
      IF head-uname IS INITIAL.
        client->message_toast_display( ms_texts-msg_no_auth_shared ).
      ELSE.
        client->message_toast_display( ms_texts-msg_no_auth_save ).
      ENDIF.
      RETURN.
    ENDIF.


    saved = /z2ui5/cl_utk_layo_db=>read( head-guid ).
    MOVE-CORRESPONDING saved TO head_db.

    " found entry - the same keys save the changes, other keys a new layout.
    " A layout never changes hands: another user's personal layout, or a
    " shared layout saved as user specific, is saved as a new layout of
    " its own (a copy under the same name) and the original stays as it is
    IF head_db-guid IS NOT INITIAL
        AND (    NOT (     head_db-layout   = head-layout
                       AND head_db-control  = head-control
                       AND head_db-handle01 = head-handle01
                       AND head_db-handle02 = head-handle02
                       AND head_db-handle03 = head-handle03
                       AND head_db-handle04 = head-handle04 )
              OR ( head_db-uname IS NOT INITIAL AND head_db-uname <> sy-uname )
              OR ( head_db-uname IS INITIAL AND head-uname IS NOT INITIAL ) ).

      " Save New Layout - new Guid
      TRY.
          head-guid = cl_system_uuid=>create_uuid_c32_static( ).
        CATCH cx_root ##NO_HANDLER.
      ENDTRY.

    ENDIF.



    " the fixed columns of the app are saved visible and at their place
    mo_layout->ms_layout-t_layout = keep_fixed( layout = mo_layout->ms_layout-t_layout
                                                before = mo_layout->ms_layout_tmp-t_layout ).

    LOOP AT mo_layout->ms_layout-t_layout REFERENCE INTO r_layout.
      r_layout->guid = head-guid.

      MOVE-CORRESPONDING r_layout->* TO position.
      " the generic mode keeps the width as typed (a CSS size), like edit_okay( )
      IF mo_layout->ms_layout-s_head-control <> /z2ui5/cl_utk_layo_manager=>generic.
        position-width = check_width_unit( position-width ).
      ENDIF.

      " only visible/ref_fields/SubCols should be saved - in the generic
      " mode every position is: a control missing from a saved layout is one
      " registered since, and is shown
      IF r_layout->visible = abap_true
          OR mo_layout->ms_layout-s_head-control = /z2ui5/cl_utk_layo_manager=>generic.
        INSERT position INTO TABLE positions.
        CONTINUE.
      ENDIF.



      temp17 = sy-subrc.
      READ TABLE mo_layout->ms_layout-t_layout WITH KEY reference_field = r_layout->fname TRANSPORTING NO FIELDS.
      temp16 = sy-subrc.
      sy-subrc = temp17.
      IF temp16 = 0.
        INSERT position INTO TABLE positions.
        CONTINUE.
      ENDIF.


      LOOP AT mo_layout->ms_layout-t_layout INTO layout WHERE t_sub_col IS NOT INITIAL.


        temp19 = sy-subrc.
        READ TABLE layout-t_sub_col WITH KEY fname = r_layout->fname TRANSPORTING NO FIELDS.
        temp18 = sy-subrc.
        sy-subrc = temp19.
        IF temp18 = 0.
          INSERT position INTO TABLE positions.
          EXIT.
        ENDIF.
      ENDLOOP.

    ENDLOOP.

    " the owner and the protection stay with a layout saved over; a new
    " layout belongs to the user who saves it
    IF saved-guid IS NOT INITIAL AND saved-guid = head-guid.
      head-owner     = saved-owner.
      head-protected = saved-protected.
    ELSE.
      head-owner = sy-uname.
    ENDIF.
    GET TIME STAMP FIELD head-changed_at.
    head-data = /z2ui5/cl_utk_layo_db=>data_of_positions( positions ).

    " Only when this layout is the default, demote the other defaults of the
    " same scope. Saving a non-default layout must not touch the current
    " default - otherwise auto-loading silently stops working.
    TRY.
        /z2ui5/cl_utk_layo_db=>save( head ).
        /z2ui5/cl_utk_layo_db=>demote_defaults( head ).
      CATCH /z2ui5/cx_utk_util_error.
        ROLLBACK WORK.
        client->message_toast_display( ms_texts-msg_not_saved ).
        RETURN.
    ENDTRY.

    COMMIT WORK AND WAIT.

    " Keep the in-memory head in sync with what was persisted, so a second
    " save in the same session compares against the right identity.
    mo_layout->ms_layout-s_head-guid          = head-guid.
    mo_layout->ms_layout-s_head-layout        = head-layout.
    mo_layout->ms_layout-s_head-descr         = head-descr.
    mo_layout->ms_layout-s_head-def           = head-def.
    mo_layout->ms_layout-s_head-screen_format = head-screen_format.
    mo_layout->ms_layout-s_head-uname         = head-uname.

    result = abap_true.

    client->message_toast_display( ms_texts-msg_saved ).

  ENDMETHOD.

  METHOD render_tabstrip.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.

    " Remember the active tab - it is two-way bound to the IconTabBar
    " selectedKey, so a tab click sends the new key back in mv_tab.
    mv_tab = active.


    bar = dialog->ele( `IconTabBar`
                    )->a( n = `selectedKey` v = client->_bind( mv_tab )
                    )->a( n = `select` v = client->_event( 'TAB_SELECT' )
                    )->a( n = `stretchContentHeight` b = abap_true
                    )->a( n = `expandable` b = abap_false ).

    bar->ele( `items`
        )->ele( `IconTabFilter`
        )->a( n = `key` v = `EDIT`
        )->a( n = `text` t = ms_texts-tab_edit
        )->a( n = `icon` v = `sap-icon://edit`
        )->end(
        )->ele( `IconTabFilter`
        )->a( n = `key` v = `SELECT`
        )->a( n = `text` t = ms_texts-tab_select
        )->a( n = `icon` v = `sap-icon://open-folder`
        )->end(
        )->ele( `IconTabFilter`
        )->a( n = `key` v = `DELETE`
        )->a( n = `text` t = ms_texts-tab_delete
        )->a( n = `icon` v = `sap-icon://delete` ).

    " The screen content lives in the bar-level content aggregation and is
    " swapped by the server when a different tab is selected.
    result = bar->ele( `content` ).

  ENDMETHOD.

  METHOD render_delete.

    DATA popup TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA dialog TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA content TYPE REF TO /z2ui5/cl_ui5_view_builder.
    popup = /z2ui5/cl_ui5_view_builder=>factory(
                      )->ele( n = `FragmentDefinition` ns = `core`
                      )->a( n = `xmlns` v = `sap.m`
                      )->a( n = `xmlns:core` v = `sap.ui.core` ).


    dialog = popup->ele( `Dialog`
                       )->a( n = `title` t = ms_texts-title_delete
                       )->a( n = `contentWidth` v = `80%`
                       )->a( n = `contentHeight` v = `80%`
                       )->a( n = `afterClose` v = client->_event( 'CLOSE' ) ).


    content = render_tabstrip( dialog = dialog
                                     active = 'DELETE' ).

    content->ele( `Table`
        )->a( n = `mode` v = `SingleSelectLeft`
        )->a( n = `items` v = client->_bind( mt_head )
        )->ele( `columns`
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` t = ms_texts-layout
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` t = ms_texts-description
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` t = ms_texts-active
        )->end(
        )->end(
        )->ele( `items`
        )->ele( `ColumnListItem`
        )->a( n = `selected` v = `{SELKZ}`
        )->ele( `cells`
        )->tag( `Text`
        )->a( n = `text` v = `{LAYOUT}`
        )->tag( `Text`
        )->a( n = `text` v = `{DESCR}`
        )->tag( `Text`
        )->a( n = `text` v = `{ACTIVE}` ).

    dialog->ele( `buttons`
        )->tag( `Button`
        )->a( n = `text` t = ms_texts-close
        )->a( n = `icon` v = `sap-icon://sys-cancel-2`
        )->a( n = `press` v = client->_event( 'CLOSE' )
        )->tag( `Button`
        )->a( n = `text` t = ms_texts-delete
        )->a( n = `icon` v = `sap-icon://delete`
        )->a( n = `press` v = client->_event( 'DELETE_SELECT' )
        )->a( n = `type` v = `Reject` ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD render_open.

    DATA popup TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA dialog TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA content TYPE REF TO /z2ui5/cl_ui5_view_builder.
    popup = /z2ui5/cl_ui5_view_builder=>factory(
                      )->ele( n = `FragmentDefinition` ns = `core`
                      )->a( n = `xmlns` v = `sap.m`
                      )->a( n = `xmlns:core` v = `sap.ui.core` ).


    dialog = popup->ele( `Dialog`
                       )->a( n = `title` t = ms_texts-title_select
                       )->a( n = `contentWidth` v = `80%`
                       )->a( n = `contentHeight` v = `80%`
                       )->a( n = `afterClose` v = client->_event( 'CLOSE' ) ).


    content = render_tabstrip( dialog = dialog
                                     active = 'SELECT' ).

    content->ele( `Table`
        )->a( n = `mode` v = `SingleSelectLeft`
        )->a( n = `items` v = client->_bind( mt_head )
        )->ele( `columns`
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` t = ms_texts-layout
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` t = ms_texts-active
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` t = ms_texts-description
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` t = ms_texts-screen_format
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` t = ms_texts-is_default
        )->end(
        )->end(
        )->ele( `items`
        )->ele( `ColumnListItem`
        )->a( n = `selected` v = `{SELKZ}`
        )->ele( `cells`
        )->tag( `Text`
        )->a( n = `text` v = `{LAYOUT}`
        )->tag( `Text`
        )->a( n = `text` v = `{ACTIVE}`
        )->tag( `Text`
        )->a( n = `text` v = `{DESCR}`
        )->tag( `Text`
        )->a( n = `text` v = `{SCREEN_FORMAT}`
        )->tag( `Text`
        )->a( n = `text` v = `{DEF}` ).

    dialog->ele( `buttons`
        )->tag( `Button`
        )->a( n = `text` t = ms_texts-close
        )->a( n = `icon` v = `sap-icon://sys-cancel-2`
        )->a( n = `press` v = client->_event( 'CLOSE' )
        )->tag( `Button`
        )->a( n = `text` t = ms_texts-ok
        )->a( n = `icon` v = `sap-icon://accept`
        )->a( n = `press` v = client->_event( 'OPEN_SELECT' )
        )->a( n = `type` v = `Emphasized` ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD get_selected_layout.

    FIELD-SYMBOLS <selected> TYPE /z2ui5/cl_utk_layo_pop=>ty_s_layo.
    DATA lt_offered TYPE /z2ui5/cl_utk_layo_pop=>ty_t_layo.
    FIELD-SYMBOLS <offered> TYPE /z2ui5/cl_utk_layo_pop=>ty_s_layo.
    READ TABLE mt_head WITH KEY selkz = abap_true ASSIGNING <selected>.
    IF <selected> IS NOT ASSIGNED OR <selected>-guid IS INITIAL.
      RETURN.
    ENDIF.


    lt_offered = select_offered_layouts( ).

    READ TABLE lt_offered WITH KEY guid = <selected>-guid ASSIGNING <offered>.
    IF <offered> IS ASSIGNED.
      result = <offered>.
      result-selkz = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD select_offered_layouts.

    DATA lt_head TYPE /z2ui5/cl_utk_layo_manager=>ty_t_head.
    DATA ls_head TYPE /z2ui5/cl_utk_layo_manager=>ty_s_head.
    DATA ls_layo TYPE ty_s_layo.

    lt_head = /z2ui5/cl_utk_layo_manager=>select_layouts( control  = mo_layout->ms_layout-s_head-control
                                                         handle01 = mo_layout->ms_layout-s_head-handle01
                                                         handle02 = mo_layout->ms_layout-s_head-handle02
                                                         handle03 = mo_layout->ms_layout-s_head-handle03
                                                         handle04 = mo_layout->ms_layout-s_head-handle04
                                                         format   = mo_layout->ms_layout-s_head-screen_format ).

    " a row of the popup has two columns behind those of a head (SELKZ,
    " ACTIVE) - the tables do not convert into each other, row by row
    LOOP AT lt_head INTO ls_head.
      CLEAR ls_layo.
      MOVE-CORRESPONDING ls_head TO ls_layo.
      INSERT ls_layo INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD set_selected_layout.

    DATA lo_previous LIKE mo_layout.
    lo_previous = mo_layout.

    mo_layout = /z2ui5/cl_utk_layo_manager=>factory_by_guid( layout_guid = head-guid
                                                        t_comps     = lo_previous->ms_layout-t_layout
                                                        t_slots     = lo_previous->mt_slots ).

    " deleted meanwhile (another session): keep the current layout
    IF mo_layout->ms_layout-s_head IS INITIAL.
      mo_layout = lo_previous.
      client->message_toast_display( ms_texts-msg_not_found ).
      RETURN.
    ENDIF.
    result = abap_true.

    " the layout opened is the app's layout from now on - it sorts, converts
    " and selects the same table, which factory_by_guid( ) does not know
    mo_layout->mr_data             = lo_previous->mr_data.
    mo_layout->mv_alpha_in_browser = lo_previous->mv_alpha_in_browser.
    mo_layout->ms_popup            = lo_previous->ms_popup.
    mo_layout->set_selektion_criteria( sel_mode      = lo_previous->mv_sel_mode
                                       sel_field     = lo_previous->mv_sel_field
                                       sel_key_field = lo_previous->mv_sel_key_field ).

  ENDMETHOD.

  METHOD get_layouts.
    FIELD-SYMBOLS <head> TYPE /z2ui5/cl_utk_layo_pop=>ty_s_layo.

    mt_head = select_offered_layouts( ).

    IF mt_head IS INITIAL.
      RETURN.
    ENDIF.

    " ASSIGN, not REF #( ... OPTIONAL ): the 702 downport drops the OPTIONAL

    READ TABLE mt_head WITH KEY guid = mo_layout->ms_layout-s_head-guid ASSIGNING <head>.
    IF <head> IS ASSIGNED.
      <head>-selkz  = abap_true.
      <head>-active = abap_true.
      RETURN.
    ENDIF.

    READ TABLE mt_head INDEX 1 ASSIGNING <head>.
    <head>-selkz = abap_true.

  ENDMETHOD.

  METHOD init_edit.
    DATA temp1 TYPE xsdboolean.
      DATA head LIKE mo_layout->ms_layout-s_head.

    mv_layout = mo_layout->ms_layout-s_head-layout.
    mv_descr  = mo_layout->ms_layout-s_head-descr.
    mv_def    = mo_layout->ms_layout-s_head-def.
    mv_format = mo_layout->ms_layout-s_head-screen_format.


    temp1 = boolc( mo_layout->ms_layout-s_head-uname IS NOT INITIAL ).
    mv_usr    = temp1.

    " without the authorization for a shared layout the switch starts on
    " user specific - otherwise every first save would be refused
    IF mv_usr = abap_false.

      head = mo_layout->ms_layout-s_head.
      CLEAR head-uname.
      IF /z2ui5/cl_utk_layo_auth=>check( action = /z2ui5/if_utk_layo_auth=>cs_action-save_shared
                                    head   = head ) = abap_false.
        mv_usr = abap_true.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD on_event_layout.

    IF layout IS NOT BOUND.
      RETURN.
    ENDIF.

    IF layout->ms_layout IS INITIAL.
      RETURN.
    ENDIF.

    IF /z2ui5/cl_utk_layo_builder=>on_event_column_sort( client = client
                                                        layout = layout
                                                        data   = data ) = abap_true.
      RETURN.
    ENDIF.

    IF client->get_event( ) = layout->ms_layout-s_head-guid.
      client->nav_app_call( factory( layout = layout ) ).
    ENDIF.

  ENDMETHOD.

  METHOD take_over.

    DATA lo_popup TYPE REF TO /z2ui5/cl_utk_layo_pop.

    IF layout IS NOT BOUND OR client->check_on_navigated( ) = abap_false.
      RETURN.
    ENDIF.

    " no return from the layout popup: on a first start or a restored draft
    " get_app_prev( ) is the app itself, after another app that app
    TRY.
        lo_popup ?= client->get_app_prev( ).
      CATCH cx_sy_move_cast_error.
        result = abap_true.
        RETURN.
    ENDTRY.

    " the popup was opened for another layout of the app
    IF layout->is_same_layout( lo_popup->mo_layout ) = abap_false.
      RETURN.
    ENDIF.

    layout->ms_layout = lo_popup->mo_layout->ms_layout.
    result = lo_popup->mv_rerender.

  ENDMETHOD.

  METHOD delete_selected_layout.
    DATA head_db TYPE /z2ui5/utk1.

    " Nothing selected - guid initial would delete unrelated blank-guid rows.
    IF head-guid IS INITIAL.
      client->message_toast_display( ms_texts-msg_none_selected ).
      RETURN.
    ENDIF.

    " The head - owner and handles - comes from the database, not from the
    " bound list the browser sends back. Whether the user may delete it is
    " z2ui5_if_utk_layo_auth's decision: the shipped default allows a user to
    " delete his own layouts and the shared ones, never another user's
    " personal layout; an implementation in the system may restrict the
    " shared ones to an administrator

    head_db = /z2ui5/cl_utk_layo_db=>read( head-guid ).
    IF head_db IS INITIAL OR head_db-control = /z2ui5/cl_utk_layo_db=>cv_control_variant.
      client->message_toast_display( ms_texts-msg_not_deleted ).
      RETURN.
    ENDIF.

    IF /z2ui5/cl_utk_layo_auth=>check( action = /z2ui5/if_utk_layo_auth=>cs_action-delete
                                  head   = head_db ) = abap_false.
      IF head_db-uname IS INITIAL.
        client->message_toast_display( ms_texts-msg_shared_no_delete ).
      ELSEIF head_db-uname <> sy-uname.
        client->message_toast_display( ms_texts-msg_other_user ).
      ELSE.
        client->message_toast_display( ms_texts-msg_no_auth_delete ).
      ENDIF.
      RETURN.
    ENDIF.

    " head and columns are one row - nothing is left half deleted
    /z2ui5/cl_utk_layo_db=>delete( head_db-guid ).

    COMMIT WORK AND WAIT.

    result = abap_true.

    client->message_toast_display( ms_texts-msg_deleted ).

  ENDMETHOD.

  METHOD check_width_unit.

    " the number at the start of the width - up to four digits, optionally
    " a dot and one decimal (`10`, `12.5`) - with its unit: rem, em, px or
    " % as typed, rem for a bare number (as before the other units were
    " taken) or an unknown unit. A loop over the characters instead of FIND
    " REGEX: POSIX regular expressions are deprecated (ATC), and FIND PCRE
    " does not exist before 7.55 or in the 7.02 downport
    DATA lv_pos    TYPE i.
    DATA lv_char   TYPE c LENGTH 1.
    DATA lv_digits TYPE i.
    DATA lv_len TYPE i.
    DATA lv_unit TYPE string.

    IF width IS INITIAL.
      RETURN.
    ENDIF.


    lv_len = strlen( width ).

    " to the first digit
    WHILE lv_pos < lv_len.
      lv_char = substring( val = width
                           off = lv_pos
                           len = 1 ).
      IF lv_char CO '0123456789'.
        EXIT.
      ENDIF.
      lv_pos = lv_pos + 1.
    ENDWHILE.

    " up to four digits
    WHILE lv_pos < lv_len AND lv_digits < 4.
      lv_char = substring( val = width
                           off = lv_pos
                           len = 1 ).
      IF lv_char CN '0123456789'.
        EXIT.
      ENDIF.
      result = result && lv_char.
      lv_digits = lv_digits + 1.
      lv_pos = lv_pos + 1.
    ENDWHILE.

    " no digits in it (auto, %): nothing - a bare `rem` is no width
    IF result IS INITIAL.
      RETURN.
    ENDIF.

    " a dot and one decimal
    IF lv_pos + 1 < lv_len
        AND substring( val = width
                       off = lv_pos
                       len = 1 ) = '.'
        AND substring( val = width
                       off = lv_pos + 1
                       len = 1 ) CO '0123456789'.
      result = |{ result }.{ substring( val = width
                                        off = lv_pos + 1
                                        len = 1 ) }|.
      lv_pos = lv_pos + 2.
    ENDIF.

    " the unit behind the number - further digits or decimals before it
    " are dropped, as before (`12.55px` is `12.5px`)
    WHILE lv_pos < lv_len.
      lv_char = substring( val = width
                           off = lv_pos
                           len = 1 ).
      IF lv_char CN '0123456789. '.
        EXIT.
      ENDIF.
      lv_pos = lv_pos + 1.
    ENDWHILE.
    IF lv_pos < lv_len.
      lv_unit = to_lower( condense( substring( val = width
                                               off = lv_pos ) ) ).
    ENDIF.

    CASE lv_unit.
      WHEN `px` OR `%` OR `em` OR `rem`.
        result = |{ result }{ lv_unit }|.
      WHEN OTHERS.
        result = |{ result }rem|.
    ENDCASE.

  ENDMETHOD.

  METHOD keep_fixed.

    " which columns are fixed says before, the layout as the app had it -
    " not what the browser sent back for the bound rows
    DATA ls_before LIKE LINE OF before.
    DATA ls_row    LIKE LINE OF layout.
    DATA lv_index  TYPE i.
    DATA lr_row    TYPE REF TO /z2ui5/cl_utk_layo_manager=>ty_s_positions.

    READ TABLE before WITH KEY fixed = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      result = layout.
      RETURN.
    ENDIF.

    result = /z2ui5/cl_utk_layo_manager=>sort_by_sequence( layout ).
    LOOP AT before INTO ls_before WHERE fixed = abap_true.
      DELETE result WHERE fname = ls_before-fname.
    ENDLOOP.

    " in the order of before: each one at its place there
    LOOP AT before INTO ls_before WHERE fixed = abap_true.
      lv_index = sy-tabix.
      READ TABLE layout INTO ls_row WITH KEY fname = ls_before-fname.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      ls_row-visible = abap_true.
      ls_row-fixed   = abap_true.
      IF lv_index > lines( result ).
        INSERT ls_row INTO TABLE result.
      ELSE.
        INSERT ls_row INTO result INDEX lv_index.
      ENDIF.
    ENDLOOP.

    LOOP AT result REFERENCE INTO lr_row.
      lr_row->sequence = sy-tabix.
    ENDLOOP.

  ENDMETHOD.

  METHOD own_layouts_to_reset.

    DATA ls_head  LIKE LINE OF head.
    DATA lv_format TYPE string.

    lv_format = current-screen_format.
    IF lv_format IS INITIAL.
      lv_format = /z2ui5/cl_utk_layo_manager=>screen_format_l.
    ENDIF.

    LOOP AT head INTO ls_head WHERE uname = sy-uname.
      IF ls_head-guid = current-guid
          OR ( ls_head-def = abap_true AND ls_head-screen_format = lv_format ).
        INSERT ls_head INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD render_reset.

    DATA popup  TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA dialog TYPE REF TO /z2ui5/cl_ui5_view_builder.

    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core` ).

    dialog = popup->ele( `Dialog`
        )->a( n = `title`      t = ms_texts-title_reset
        )->a( n = `type`       v = `Message`
        )->a( n = `state`      v = `Warning`
        )->a( n = `afterClose` v = client->_event( 'RESET_CANCEL' ) ).

    dialog->ele( `content`
        )->tag( `Text`
            )->a( n = `text` t = ms_texts-reset_question ).

    dialog->ele( `buttons`
        )->tag( `Button`
            )->a( n = `press` v = client->_event( 'RESET_CANCEL' )
            )->a( n = `text`  t = ms_texts-cancel
        )->tag( `Button`
            )->a( n = `press` v = client->_event( 'RESET_CONFIRM' )
            )->a( n = `text`  t = ms_texts-reset
            )->a( n = `icon`  v = `sap-icon://reset`
            )->a( n = `type`  v = `Emphasized` ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD reset_layout.

    DATA lt_own     TYPE ty_t_layo.
    DATA ls_own     TYPE ty_s_layo.
    DATA head_db    TYPE /z2ui5/utk1.
    DATA lo_default TYPE REF TO /z2ui5/cl_utk_layo_manager.

    lt_own = own_layouts_to_reset( head    = select_offered_layouts( )
                                   current = mo_layout->ms_layout-s_head ).

    " every one checked before the first is deleted - nothing half reset
    LOOP AT lt_own INTO ls_own.
      head_db = /z2ui5/cl_utk_layo_db=>read( ls_own-guid ).
      IF /z2ui5/cl_utk_layo_auth=>check( action = /z2ui5/if_utk_layo_auth=>cs_action-delete
                                        head   = head_db ) = abap_false.
        client->message_toast_display( ms_texts-msg_no_auth_delete ).
        RETURN.
      ENDIF.
    ENDLOOP.

    " head and columns are one row each - nothing is left half deleted
    IF lt_own IS NOT INITIAL.
      LOOP AT lt_own INTO ls_own.
        /z2ui5/cl_utk_layo_db=>delete( ls_own-guid ).
      ENDLOOP.
      COMMIT WORK AND WAIT.
    ENDIF.

    lo_default = mo_layout->default_layout( ).
    IF lo_default IS NOT BOUND.
      " deleted, but nothing to load in its place - the layout shown stays
      " until the app starts again
      client->message_toast_display( ms_texts-msg_deleted ).
      RETURN.
    ENDIF.

    mo_layout = lo_default.
    result = abap_true.

    client->message_toast_display( ms_texts-msg_default_loaded ).

  ENDMETHOD.

  METHOD move_column.

    DATA lt_new    TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
    DATA ls_row    LIKE LINE OF layout.
    DATA ls_fixed  LIKE LINE OF layout.
    DATA lv_from   TYPE i.
    DATA lv_to     TYPE i.
    DATA lv_old    TYPE i.
    DATA lr_row    TYPE REF TO /z2ui5/cl_utk_layo_manager=>ty_s_positions.

    result = layout.

    READ TABLE layout INTO ls_row WITH KEY fname = fname.
    IF sy-subrc <> 0 OR ls_row-fixed = abap_true.
      RETURN.
    ENDIF.
    lv_from = sy-tabix.

    READ TABLE layout WITH KEY fname = target TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0 OR lv_from = sy-tabix.
      RETURN.
    ENDIF.

    lt_new = layout.
    DELETE lt_new INDEX lv_from.
    READ TABLE lt_new WITH KEY fname = target TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    lv_to = sy-tabix.
    IF after = abap_true.
      lv_to = lv_to + 1.
    ENDIF.
    IF lv_to > lines( lt_new ).
      INSERT ls_row INTO TABLE lt_new.
    ELSE.
      INSERT ls_row INTO lt_new INDEX lv_to.
    ENDIF.

    " dropped where it was
    IF lt_new = layout.
      RETURN.
    ENDIF.

    " a fixed column keeps its place - no column is moved past one
    LOOP AT layout INTO ls_fixed WHERE fixed = abap_true.
      lv_old = sy-tabix.
      READ TABLE lt_new WITH KEY fname = ls_fixed-fname TRANSPORTING NO FIELDS.
      IF sy-subrc <> 0 OR sy-tabix <> lv_old.
        RETURN.
      ENDIF.
    ENDLOOP.

    LOOP AT lt_new REFERENCE INTO lr_row.
      lr_row->sequence = sy-tabix.
    ENDLOOP.

    result = lt_new.

  ENDMETHOD.

  METHOD row_of_path.

    DATA lv_path  TYPE string.
    DATA lv_index TYPE string.
    DATA lv_row   TYPE i.

    lv_path = path.
    IF lv_path NS `/`.
      RETURN.
    ENDIF.
    lv_index = substring_after( val = lv_path
                                sub = `/`
                                occ = -1 ).
    IF lv_index IS INITIAL OR lv_index CN `0123456789` OR strlen( lv_index ) > 6.
      RETURN.
    ENDIF.
    " the path counts from 0
    lv_row = lv_index.
    lv_row = lv_row + 1.

    READ TABLE mt_layout INTO result INDEX lv_row.

  ENDMETHOD.

  METHOD on_event_move.

    DATA lv_fname  TYPE string.
    DATA lv_target TYPE string.
    DATA lv_after  TYPE abap_bool.
    DATA ls_row    TYPE /z2ui5/cl_utk_layo_manager=>ty_s_positions.
    DATA lv_index  TYPE i.
    DATA lt_free   TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
    DATA lt_moved  TYPE /z2ui5/cl_utk_layo_manager=>ty_t_positions.
    DATA lr_free   TYPE REF TO /z2ui5/cl_utk_layo_manager=>ty_s_positions.

    CASE client->get_event( ).

      WHEN 'COLUMN_UP' OR 'COLUMN_DOWN'.

        " the neighbour in the rows shown - with a search, the row above or
        " below in the list the user sees
        lv_fname = client->get_event_arg( ).
        READ TABLE mt_layout WITH KEY fname = lv_fname TRANSPORTING NO FIELDS.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        lv_index = sy-tabix.
        IF client->get_event( ) = 'COLUMN_UP'.
          lv_index = lv_index - 1.
        ELSE.
          lv_index = lv_index + 1.
          lv_after = abap_true.
        ENDIF.
        IF lv_index < 1.
          RETURN.
        ENDIF.
        READ TABLE mt_layout INTO ls_row INDEX lv_index.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        lv_target = ls_row-fname.

      WHEN 'COLUMN_DROP'.

        lv_fname  = row_of_path( client->get_event_arg( ) )-fname.
        lv_target = row_of_path( client->get_event_arg( 2 ) )-fname.
        IF client->get_event_arg( 3 ) = `After`.
          lv_after = abap_true.
        ENDIF.
        IF lv_fname IS INITIAL OR lv_target IS INITIAL.
          RETURN.
        ENDIF.

    ENDCASE.

    lt_moved = move_column( fname  = lv_fname
                            target = lv_target
                            after  = lv_after
                            layout = mo_layout->ms_layout-t_layout ).
    IF lt_moved = mo_layout->ms_layout-t_layout.
      " refused because of a fixed column - the same move without them works
      lt_free = mo_layout->ms_layout-t_layout.
      LOOP AT lt_free REFERENCE INTO lr_free.
        CLEAR lr_free->fixed.
      ENDLOOP.
      IF move_column( fname  = lv_fname
                      target = lv_target
                      after  = lv_after
                      layout = lt_free ) <> lt_free.
        client->message_toast_display( ms_texts-msg_fixed ).
      ENDIF.
      RETURN.
    ENDIF.

    mo_layout->ms_layout-t_layout = lt_moved.
    mt_layout = lt_moved.

  ENDMETHOD.

  METHOD render_add_subcolumn.

    DATA lo_popup TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA vbox TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA item TYPE REF TO /z2ui5/cl_ui5_view_builder.
    lo_popup = /z2ui5/cl_ui5_view_builder=>factory(
                         )->ele( n = `FragmentDefinition` ns = `core`
                         )->a( n = `xmlns` v = `sap.m`
                         )->a( n = `xmlns:core` v = `sap.ui.core` ).

    lo_popup = lo_popup->ele( `Dialog`
                   )->a( n = `afterClose` v = client->_event( 'SUBCOLUMN_CANCEL' )
                   )->a( n = `contentWidth` v = `50%`
                   )->a( n = `title` t = ms_texts-title_subcolumns ).


    vbox = lo_popup->ele( `VBox`
                     )->a( n = `justifyContent` v = `SpaceBetween` ).


    item = vbox->ele( `List`
                     )->a( n = `noDataText` t = ms_texts-no_subcolumns
                     )->a( n = `items` v = client->_bind( mo_layout->mt_sub_cols )
                     )->a( n = `selectionChange` v = client->_event( 'SELCHANGE' )
                     )->ele( `CustomListItem` ).

    item->ele( `ComboBox`
        )->a( n = `selectedKey` v = `{FNAME}`
        )->a( n = `items` v = client->_bind( mo_layout->mt_comps  )
        )->tag( n = `Item` ns = `core`
        )->a( n = `key` v = `{FNAME}`
        )->a( n = `text` v = `{FNAME} {TLABEL}`
        )->end(
        )->tag( `Button`
        )->a( n = `icon` v = `sap-icon://decline`
        )->a( n = `tooltip` t = ms_texts-delete
        )->a( n = `type` v = `Transparent`
        )->a( n = `press` v = client->_event( val = `SUBCOLUMN_DELETE`
                                                arg = `${KEY}` ) ).

    lo_popup->ele( `buttons`
        )->tag( `Button`
        )->a( n = `text` t = ms_texts-delete_all
        )->a( n = `icon` v = `sap-icon://delete`
        )->a( n = `type` v = `Transparent`
        )->a( n = `press` v = client->_event( val = `SUBCOLUMN_DELETE_ALL` )
        )->tag( `Button`
        )->a( n = `text` t = ms_texts-add_item
        )->a( n = `icon` v = `sap-icon://add`
        )->a( n = `press` v = client->_event( val = `SUBCOLUMN_ADD` )
        )->tag( `Button`
        )->a( n = `text` t = ms_texts-cancel
        )->a( n = `press` v = client->_event( 'SUBCOLUMN_CANCEL' )
        )->tag( `Button`
        )->a( n = `text` t = ms_texts-ok
        )->a( n = `press` v = client->_event( 'SUBCOLUMN_CONFIRM' )
        )->a( n = `type` v = `Emphasized` ).

    client->popup_display( lo_popup->stringify( ) ).

  ENDMETHOD.

  METHOD on_event_subcolumns.
        DATA arg TYPE string_table.
        DATA temp20 TYPE string.
        DATA temp21 TYPE string.
        DATA temp22 LIKE sy-subrc.
        FIELD-SYMBOLS <temp23> TYPE /z2ui5/cl_utk_layo_manager=>ty_s_positions.
DATA layout LIKE REF TO <temp23>.
        DATA temp24 LIKE sy-subrc.
        FIELD-SYMBOLS <temp25> TYPE /z2ui5/cl_utk_layo_manager=>ty_s_positions.
        DATA temp26 LIKE LINE OF mo_layout->mt_sub_cols.
        DATA line LIKE REF TO temp26.
        DATA temp27 TYPE /z2ui5/cl_utk_layo_manager=>ty_s_sub_columns.
        DATA sub_col_key TYPE string.
        DATA temp28 TYPE /z2ui5/cl_utk_layo_manager=>ty_t_sub_columns.

    CASE client->get_event( ).

      WHEN 'CALL_SUBCOLUMN'.


        arg = client->get( )-t_event_arg.

        CLEAR temp20.

        READ TABLE arg INTO temp21 INDEX 1.
        IF sy-subrc = 0.
          temp20 = temp21.
        ENDIF.
        mv_active_line = temp20.


        READ TABLE mt_layout WITH KEY fname = mv_active_line TRANSPORTING NO FIELDS.
        temp22 = sy-subrc.
        IF NOT temp22 = 0.
          RETURN.
        ENDIF.

        READ TABLE mt_layout WITH KEY fname = mv_active_line ASSIGNING <temp23>.
IF sy-subrc <> 0.
  ASSERT 1 = 0.
ENDIF.

GET REFERENCE OF <temp23> INTO layout.

        " Components for DropDownList, defined subcolumns
        mo_layout->mt_comps    = mo_layout->ms_layout-t_layout.
        mo_layout->mt_sub_cols = layout->t_sub_col.

        render_add_subcolumn( ).

      WHEN `SUBCOLUMN_CONFIRM`.


        READ TABLE mt_layout WITH KEY fname = mv_active_line TRANSPORTING NO FIELDS.
        temp24 = sy-subrc.
        IF NOT temp24 = 0.
          RETURN.
        ENDIF.

        READ TABLE mt_layout WITH KEY fname = mv_active_line ASSIGNING <temp25>.
IF sy-subrc <> 0.
  ASSERT 1 = 0.
ENDIF.
GET REFERENCE OF <temp25> INTO layout.

        " rows added but never given a field would save as blanks
        DELETE mo_layout->mt_sub_cols WHERE fname IS INITIAL.

        CLEAR layout->subcolumn.



        LOOP AT mo_layout->mt_sub_cols REFERENCE INTO line.
          layout->subcolumn = |{ layout->subcolumn } { line->fname }|.
        ENDLOOP.
        layout->subcolumn = shift_left( val = layout->subcolumn
                                        sub = ` ` ).

        layout->t_sub_col = mo_layout->mt_sub_cols.

        client->popup_destroy( ).

        update_values( ).
        mt_layout = mo_layout->ms_layout-t_layout.

        init_edit( ).
        render_edit( ).

      WHEN `SUBCOLUMN_CANCEL`.

        update_values( ).
        mt_layout = mo_layout->ms_layout-t_layout.

        init_edit( ).
        render_edit( ).

      WHEN `SUBCOLUMN_ADD`.

        CLEAR temp27.
        temp27-key = /z2ui5/cl_utk_util_context=>uuid_get_c32( ).
        INSERT temp27 INTO TABLE mo_layout->mt_sub_cols.

      WHEN `SUBCOLUMN_DELETE`.
        " get_event_arg( ) is empty without an argument - lt_event[ 1 ] dumped

        sub_col_key = client->get_event_arg( ).
        DELETE mo_layout->mt_sub_cols WHERE key = sub_col_key.

      WHEN `SUBCOLUMN_DELETE_ALL`.

        CLEAR temp28.
        mo_layout->mt_sub_cols = temp28.

    ENDCASE.

  ENDMETHOD.

  METHOD check_rerender_necessary.
    DATA layout LIKE LINE OF mo_layout->ms_layout-t_layout.
      DATA temp29 LIKE sy-subrc.
      DATA layout_tmp TYPE /z2ui5/cl_utk_layo_manager=>ty_s_positions.
      FIELD-SYMBOLS <temp3> LIKE LINE OF mo_layout->ms_layout_tmp-t_layout.
      DATA temp4 LIKE sy-tabix.

    CLEAR mv_rerender.

    " Sequence and SubCols need rerendering. A row is found by its
    " component, not by its guid: saving as a new layout gives every
    " position the guid of the new head, and no row matched any more

    LOOP AT mo_layout->ms_layout-t_layout INTO layout.


      READ TABLE mo_layout->ms_layout_tmp-t_layout WITH KEY fname = layout-fname TRANSPORTING NO FIELDS.
      temp29 = sy-subrc.
      IF NOT temp29 = 0.
        CONTINUE.
      ENDIF.



      temp4 = sy-tabix.
      READ TABLE mo_layout->ms_layout_tmp-t_layout WITH KEY fname = layout-fname ASSIGNING <temp3>.
      sy-tabix = temp4.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      layout_tmp = <temp3>.

      IF layout-alternative_text <> layout_tmp-alternative_text.
        mv_rerender = abap_true.
        RETURN.
      ENDIF.

      " the generic mode binds nothing - every change is written into the view
      IF     mo_layout->ms_layout-s_head-control = /z2ui5/cl_utk_layo_manager=>generic
         AND (    layout-visible <> layout_tmp-visible
               OR layout-width   <> layout_tmp-width ).
        mv_rerender = abap_true.
        RETURN.
      ENDIF.

      IF layout-sequence <> layout_tmp-sequence.
        mv_rerender = abap_true.
        RETURN.
      ENDIF.

      IF layout-t_sub_col <> layout_tmp-t_sub_col.
        mv_rerender = abap_true.
        RETURN.
      ENDIF.

      IF layout-reference_field <> layout_tmp-reference_field.
        mv_rerender = abap_true.
        RETURN.
      ENDIF.

      IF    layout-grid_value_xl <> layout_tmp-grid_value_xl
         OR layout-grid_value_l  <> layout_tmp-grid_value_l
         OR layout-grid_value_m  <> layout_tmp-grid_value_m
         OR layout-grid_value_s  <> layout_tmp-grid_value_s.
        mv_rerender = abap_true.
        RETURN.
      ENDIF.

      IF    layout-grid_label_xl <> layout_tmp-grid_label_xl
         OR layout-grid_label_l  <> layout_tmp-grid_label_l
         OR layout-grid_label_m  <> layout_tmp-grid_label_m
         OR layout-grid_label_s  <> layout_tmp-grid_label_s.
        mv_rerender = abap_true.
        RETURN.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD on_event_gridlayout.
        DATA arg TYPE string_table.
        DATA temp30 TYPE string.
        DATA temp31 TYPE string.
        DATA temp32 LIKE sy-subrc.
        FIELD-SYMBOLS <temp33> TYPE /z2ui5/cl_utk_layo_manager=>ty_s_positions.
DATA layout LIKE REF TO <temp33>.
          DATA temp34 LIKE sy-subrc.
          FIELD-SYMBOLS <temp35> TYPE /z2ui5/cl_utk_layo_manager=>ty_s_positions.

    CASE client->get_event( ).

      WHEN 'CALL_GRIDLAYOUT'.


        arg = client->get( )-t_event_arg.

        CLEAR temp30.

        READ TABLE arg INTO temp31 INDEX 1.
        IF sy-subrc = 0.
          temp30 = temp31.
        ENDIF.
        mv_active_line = temp30.


        READ TABLE mo_layout->ms_layout-t_layout WITH KEY fname = mv_active_line TRANSPORTING NO FIELDS.
        temp32 = sy-subrc.
        IF NOT temp32 = 0.
          RETURN.
        ENDIF.

        READ TABLE mo_layout->ms_layout-t_layout WITH KEY fname = mv_active_line ASSIGNING <temp33>.
IF sy-subrc <> 0.
  ASSERT 1 = 0.
ENDIF.

GET REFERENCE OF <temp33> INTO layout.

        mv_xl_value = layout->grid_value_xl.
        mv_l_value = layout->grid_value_l.
        mv_m_value = layout->grid_value_m.
        mv_s_value = layout->grid_value_s.

        mv_xl_label = layout->grid_label_xl.
        mv_l_label  = layout->grid_label_l.
        mv_m_label  = layout->grid_label_m.
        mv_s_label  = layout->grid_label_s.

        render_add_gridlayout( ).

      WHEN `GRIDLAYOUT_CONFIRM`.

        IF NOT (    check_grid_sum( mv_xl_label + mv_xl_value ) = abap_true
                 OR check_grid_sum( mv_l_label + mv_l_value )  = abap_true
                 OR check_grid_sum( mv_m_label + mv_m_value )  = abap_true
                 OR check_grid_sum( mv_s_label + mv_s_value )  = abap_true ).


          READ TABLE mo_layout->ms_layout-t_layout WITH KEY fname = mv_active_line TRANSPORTING NO FIELDS.
          temp34 = sy-subrc.
          IF NOT temp34 = 0.
            RETURN.
          ENDIF.

          READ TABLE mo_layout->ms_layout-t_layout WITH KEY fname = mv_active_line ASSIGNING <temp35>.
IF sy-subrc <> 0.
  ASSERT 1 = 0.
ENDIF.
GET REFERENCE OF <temp35> INTO layout.

          layout->grid_value_xl = mv_xl_value.
          layout->grid_value_l  = mv_l_value.
          layout->grid_value_m  = mv_m_value.
          layout->grid_value_s  = mv_s_value.

          layout->grid_label_xl = mv_xl_label.
          layout->grid_label_l  = mv_l_label.
          layout->grid_label_m  = mv_m_label.
          layout->grid_label_s  = mv_s_label.

          mt_layout = mo_layout->ms_layout-t_layout.

          init_edit( ).
          render_edit( ).

        ENDIF.

      WHEN `GRIDLAYOUT_CANCEL`.

        init_edit( ).
        render_edit( ).

    ENDCASE.

  ENDMETHOD.

  METHOD check_grid_sum.

    IF value > 12.

      result = abap_true.

      client->message_toast_display( ms_texts-msg_grid_max ).

    ENDIF.

  ENDMETHOD.

  METHOD render_add_gridlayout.

    DATA temp36 LIKE t_col.
    DATA temp37 LIKE LINE OF temp36.
    DATA lo_popup TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA form TYPE REF TO /z2ui5/cl_ui5_view_builder.
    CLEAR temp36.

    temp37-col = 1.
    INSERT temp37 INTO TABLE temp36.
    temp37-col = 2.
    INSERT temp37 INTO TABLE temp36.
    temp37-col = 3.
    INSERT temp37 INTO TABLE temp36.
    temp37-col = 4.
    INSERT temp37 INTO TABLE temp36.
    temp37-col = 5.
    INSERT temp37 INTO TABLE temp36.
    temp37-col = 6.
    INSERT temp37 INTO TABLE temp36.
    temp37-col = 7.
    INSERT temp37 INTO TABLE temp36.
    temp37-col = 8.
    INSERT temp37 INTO TABLE temp36.
    temp37-col = 9.
    INSERT temp37 INTO TABLE temp36.
    temp37-col = 10.
    INSERT temp37 INTO TABLE temp36.
    temp37-col = 11.
    INSERT temp37 INTO TABLE temp36.
    temp37-col = 12.
    INSERT temp37 INTO TABLE temp36.
    t_col = temp36.


    lo_popup = /z2ui5/cl_ui5_view_builder=>factory(
                         )->ele( n = `FragmentDefinition` ns = `core`
                         )->a( n = `xmlns` v = `sap.m`
                         )->a( n = `xmlns:core` v = `sap.ui.core`
                         )->a( n = `xmlns:form` v = `sap.ui.layout.form` ).

    lo_popup = lo_popup->ele( `Dialog`
                   )->a( n = `afterClose` v = client->_event( 'GRIDLAYOUT_CANCEL' )
                   )->a( n = `contentWidth` v = `140px`
                   )->a( n = `title` t = ms_texts-title_grid ).


    form = lo_popup->ele( n = `SimpleForm` ns = `form`
                     )->a( n = `editable` b = abap_true
                     )->a( n = `title` t = ms_texts-grid_form
                     )->ele( n = `content` ns = `form` ).

    render_grid_span( form  = form
                      label = `XL`
                      bind  = client->_bind( mv_xl_label )
                      text  = ms_texts-label_span ).
    render_grid_span( form = form
                      bind = client->_bind( mv_xl_value )
                      text = ms_texts-value_span ).

    render_grid_span( form  = form
                      label = `L`
                      bind  = client->_bind( mv_l_label )
                      text  = ms_texts-label_span ).
    render_grid_span( form = form
                      bind = client->_bind( mv_l_value )
                      text = ms_texts-value_span ).

    render_grid_span( form  = form
                      label = `M`
                      bind  = client->_bind( mv_m_label )
                      text  = ms_texts-label_span ).
    render_grid_span( form = form
                      bind = client->_bind( mv_m_value )
                      text = ms_texts-value_span ).

    render_grid_span( form  = form
                      label = `S`
                      bind  = client->_bind( mv_s_label )
                      text  = ms_texts-label_span ).
    render_grid_span( form = form
                      bind = client->_bind( mv_s_value )
                      text = ms_texts-value_span ).

    lo_popup->ele( `buttons`
        )->tag( `Button`
        )->a( n = `text` t = ms_texts-cancel
        )->a( n = `press` v = client->_event( 'GRIDLAYOUT_CANCEL' )
        )->tag( `Button`
        )->a( n = `text` t = ms_texts-ok
        )->a( n = `press` v = client->_event( 'GRIDLAYOUT_CONFIRM' )
        )->a( n = `type` v = `Emphasized` ).

    client->popup_display( lo_popup->stringify( ) ).

  ENDMETHOD.

  METHOD render_grid_span.

    IF label IS NOT INITIAL.
      form->tag( `Label`
          )->a( n = `text` v = label ).
    ENDIF.

    form->ele( `ComboBox`
        )->a( n = `selectedKey` v = bind
        )->a( n = `width` v = `7rem`
        )->a( n = `items` v = client->_bind( t_col )
        )->tag( n = `Item` ns = `core`
        )->a( n = `key` v = `{COL}`
        )->a( n = `text` v = |\{COL\} { /z2ui5/cl_ui5_view_builder=>escape_literal( text ) }| ).

  ENDMETHOD.

  METHOD update_values.

    DATA temp38 LIKE LINE OF mo_layout->ms_layout-t_layout.
    DATA line LIKE REF TO temp38.
      DATA temp39 TYPE /z2ui5/cl_utk_layo_manager=>ty_s_positions.
      DATA temp40 TYPE /z2ui5/cl_utk_layo_manager=>ty_s_positions.
      DATA layout LIKE temp39.
    LOOP AT mo_layout->ms_layout-t_layout REFERENCE INTO line.


      CLEAR temp39.

      READ TABLE mt_layout INTO temp40 WITH KEY pos_guid = line->pos_guid.
      IF sy-subrc = 0.
        temp39 = temp40.
      ENDIF.

      layout = temp39.
      IF layout IS NOT INITIAL.
        line->* = layout.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
