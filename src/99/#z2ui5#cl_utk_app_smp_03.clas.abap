"! Sample: z2ui5_cl_utk_pop_img_edit - the image editor (SAPUI5 only,
"! sap.suite.ui.commons). Open Popup shows the editor as it comes; Open with
"! Options passes what the page chose to the factory: the mode it starts
"! in and the modes it offers (iv_mode, iv_enabledbuttons), the aspect
"! ratios and the crop area (iv_keepcropaspectratio,
"! iv_keepresizeaspectratio, iv_scalecroparea), a shape to crop by
"! (iv_customshapesrc, iv_customshapesrctype) and its texts.
CLASS /z2ui5/cl_utk_app_smp_03 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA mv_image TYPE string.

    " the options of the editor - what Open with Options hands to the factory
    DATA mv_mode        TYPE string.
    DATA mv_buttons     TYPE string.
    DATA mv_keep_crop   TYPE abap_bool.
    DATA mv_keep_resize TYPE abap_bool.
    DATA mv_scale_crop  TYPE abap_bool.
    DATA mv_shape       TYPE string.
    DATA mv_shape_type  TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS on_navigation.

    "! an ABAP flag as the text the editor's property takes
    METHODS flag
      IMPORTING
        val           TYPE abap_bool
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_utk_app_smp_03 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mv_image       = `https://raw.githubusercontent.com/abap2UI5/abap2UI5/main/docs/images/logo.png`.
      mv_mode        = `Crop`.
      mv_buttons     = `Crop,Transform`.
      mv_keep_crop   = abap_true.
      mv_keep_resize = abap_true.
      view_display( ).
    ELSEIF client->check_on_nav_back( ) IS NOT INITIAL.
      " the way back from the popup - before check_on_navigated( ), which is
      " true then too
      view_display( ).
      on_navigation( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " a restore, where get_app_prev( ) is no popup
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get_event( ).

      WHEN `POPUP`.
        client->nav_app_call( /z2ui5/cl_utk_pop_img_edit=>factory( mv_image ) ).

      WHEN `POPUP_OPTIONS`.
        " the options are properties of sap.suite.ui.commons.imageeditor:
        " mode and enabledButtons of the ImageEditorContainer (Transform,
        " Crop, Filter), the others of the ImageEditor - an empty one is
        " left to the default of the control
        client->nav_app_call( /z2ui5/cl_utk_pop_img_edit=>factory(
            iv_image                 = mv_image
            iv_title                 = `Crop the Logo`
            iv_save_text             = `Take over`
            iv_cancel_text           = `Discard`
            iv_mode                  = mv_mode
            iv_enabledbuttons        = mv_buttons
            iv_keepcropaspectratio   = flag( mv_keep_crop )
            iv_keepresizeaspectratio = flag( mv_keep_resize )
            iv_scalecroparea         = flag( mv_scale_crop )
            iv_customshapesrc        = mv_shape
            iv_customshapesrctype    = mv_shape_type ) ).

    ENDCASE.

  ENDMETHOD.

  METHOD flag.

    DATA temp1 TYPE string.
    IF val = abap_true.
      temp1 = `true`.
    ELSE.
      temp1 = `false`.
    ENDIF.
    result = temp1.

  ENDMETHOD.

  METHOD on_navigation.
        DATA temp2 TYPE REF TO /z2ui5/cl_utk_pop_img_edit.
        DATA lo_popup LIKE temp2.

    " the popup hands its result over through check_confirmed( ), value( )
    " and value_string( ) - the edited image as a data URL
    TRY.
        temp2 ?= client->get_app_prev( ).
        lo_popup = temp2.
      CATCH cx_sy_move_cast_error.
        RETURN.
    ENDTRY.
    IF lo_popup->check_confirmed( ) = abap_true AND lo_popup->value_string( ) IS NOT INITIAL.
      mv_image = lo_popup->value_string( ).
      client->message_toast_display( `image saved` ).
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:core`   v = `sap.ui.core`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Popup Image Editor`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    box = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    box->tag( `Title`
            )->a( n = `text` v = `The editor as it comes`
        )->tag( `Button`
            )->a( n = `text`  v = `Open Popup...`
            )->a( n = `press` v = client->_event( `POPUP` )
        )->tag( `Image`
            )->a( n = `src`   v = client->_bind( mv_image )
            )->a( n = `width` v = `20rem` ).

    box->tag( `Title`
            )->a( n = `text`  v = `The options of the factory`
            )->a( n = `class` v = `sapUiMediumMarginTop`
        )->tag( `Label`
            )->a( n = `text`     v = `Mode the editor starts in (iv_mode)`
            )->a( n = `labelFor` v = `selMode` ).

    box->ele( `Select`
        )->a( n = `id`          v = `selMode`
        )->a( n = `selectedKey` v = client->_bind( mv_mode )
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `Transform`
            )->a( n = `text` v = `Transform`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `Crop`
            )->a( n = `text` v = `Crop`
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `Filter`
            )->a( n = `text` v = `Filter` ).

    box->tag( `Label`
            )->a( n = `text`     v = `Modes offered, separated by commas (iv_enabledbuttons)`
            )->a( n = `labelFor` v = `inpButtons`
        )->tag( `Input`
            )->a( n = `id`          v = `inpButtons`
            )->a( n = `value`       v = client->_bind( mv_buttons )
            )->a( n = `placeholder` v = `Transform,Crop,Filter`
            )->a( n = `width`       v = `20rem`
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Cropping keeps the aspect ratio (iv_keepcropaspectratio)`
            )->a( n = `selected` v = client->_bind( mv_keep_crop )
        )->tag( `CheckBox`
            )->a( n = `text`     v = `Resizing keeps the aspect ratio (iv_keepresizeaspectratio)`
            )->a( n = `selected` v = client->_bind( mv_keep_resize )
        )->tag( `CheckBox`
            )->a( n = `text`     v = `The crop area scales with the zoom (iv_scalecroparea)`
            )->a( n = `selected` v = client->_bind( mv_scale_crop )
        )->tag( `Label`
            )->a( n = `text`     v = `URL of a shape to crop by (iv_customshapesrc)`
            )->a( n = `labelFor` v = `inpShape`
        )->tag( `Input`
            )->a( n = `id`    v = `inpShape`
            )->a( n = `value` v = client->_bind( mv_shape )
            )->a( n = `width` v = `20rem`
        )->tag( `Label`
            )->a( n = `text`     v = `Type of the shape, a value of the editor's customShapeSrcType (iv_customshapesrctype)`
            )->a( n = `labelFor` v = `inpShapeType`
        )->tag( `Input`
            )->a( n = `id`    v = `inpShapeType`
            )->a( n = `value` v = client->_bind( mv_shape_type )
            )->a( n = `width` v = `20rem`
        )->tag( `Button`
            )->a( n = `text`  v = `Open with Options...`
            )->a( n = `type`  v = `Emphasized`
            )->a( n = `press` v = client->_event( `POPUP_OPTIONS` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
