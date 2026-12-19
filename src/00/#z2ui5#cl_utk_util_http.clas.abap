CLASS /z2ui5/cl_utk_util_http DEFINITION PUBLIC.

  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_s_http_req,
        method   TYPE string,
        body     TYPE string,
        path     TYPE string,
        t_params TYPE /z2ui5/cl_utk_util_context=>ty_t_name_value,
        " the raw query string t_params was parsed from, see get_query
        query    TYPE string,
      END OF ty_s_http_req.

    TYPES:
      BEGIN OF ty_s_http_res,
        body          TYPE string,
        status_code   TYPE i,
        status_reason TYPE string,
      END OF ty_s_http_res.

    "! Creates an HTTP client for a destination or a URL - if_http_client of CL_HTTP_CLIENT.
    "! Raises with HTTP_CLIENT_CREATE_ERROR and the name of the cause
    "! (DESTINATION_NOT_FOUND, DESTINATION_NO_AUTHORITY,
    "! PLUGIN_NOT_ACTIVE, ...) when the client cannot be created.
    "! @parameter destination | the SM59 destination, at most 32 characters; empty or NONE: the url is used
    "! @parameter url         | the full URL; used only without a destination
    "! @parameter result      | the client of CL_HTTP_CLIENT (if_http_client) with the logon popup switched off; never initial
    CLASS-METHODS client_create
      IMPORTING
        !destination  TYPE clike OPTIONAL
        url           TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO object.

    "! Sends one HTTP request to a destination or a URL and returns status and body.
    "! Raises when the client cannot be created or the request cannot be
    "! sent or gets no response (HTTP_COMMUNICATION_ERROR in the text).
    "! Header fields and a timeout are not possible here - client_request
    "! takes both.
    "! @parameter method      | the HTTP method, upper or lower case, for example GET or POST
    "! @parameter body        | the request body as text; initial sends an empty body
    "! @parameter destination | the SM59 destination; on ABAP Cloud SCENARIO/SERVICE_ID[/COMM_SYSTEM] or a BTP destination name; empty or NONE: the url is used
    "! @parameter url         | the full URL; ignored when a destination is given
    "! @parameter query       | the query string, with or without the leading ?; sent as it is, not encoded - appended to the url or to the path of the destination
    "! @parameter result      | body, status_code and status_reason; an error status like 404 or 500 is returned, not raised
    CLASS-METHODS client_call
      IMPORTING
        !method       TYPE clike
        body          TYPE clike OPTIONAL
        !destination  TYPE clike OPTIONAL
        url           TYPE clike OPTIONAL
        !query        TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_http_res.

    " One outbound HTTP request with header fields and a timeout - the general
    " form of client_call, which builds this structure and calls it. url is
    " the full URL, or with destination the path below it; t_header carries
    " the request header fields (content-type among them); timeout in
    " seconds, 0 for the client's default. The platform decides the client
    " (z2ui5_cl_utk_util_context=>check_abap_cloud): CL_HTTP_CLIENT with an
    " SM59 destination or a URL on Standard, CL_WEB_HTTP_CLIENT_MANAGER on
    " ABAP Cloud with a URL, a communication arrangement
    " (SCENARIO/SERVICE_ID[/COMM_SYSTEM]) or a destination of the BTP
    " destination service (any other name). Both named dynamically, so the
    " class activates on every release
    TYPES:
      BEGIN OF ty_s_client_req,
        method      TYPE string,
        url         TYPE string,
        destination TYPE string,
        query       TYPE string,
        body        TYPE string,
        t_header    TYPE /z2ui5/cl_utk_util_context=>ty_t_name_value,
        timeout     TYPE i,
      END OF ty_s_client_req.

    "! Sends the HTTP request described by a structure and returns status and body.
    "! Raises when the client cannot be created or the request cannot be
    "! sent or gets no response (HTTP_COMMUNICATION_ERROR in the text),
    "! on ABAP Cloud also for a method the client does not know. A
    "! timeout of 0 keeps the default of the client.
    "! @parameter is_req | method, url (with a destination: the path below it), destination, query, body, t_header (n name, v value), timeout in seconds
    "! @parameter result | body, status_code and status_reason; an error status like 404 or 500 is returned, not raised
    CLASS-METHODS client_request
      IMPORTING
        is_req        TYPE ty_s_client_req
      RETURNING
        VALUE(result) TYPE ty_s_http_res.

    "! Wraps the server object of an ICF handler (if_http_server).
    "! Never raises: a server object without the attribute REQUEST or
    "! RESPONSE raises at the first read or write.
    "! @parameter server | the server object the handler got; its REQUEST and RESPONSE attributes are read by name at the first access
    "! @parameter result | a new instance for this request; the server object is not checked here
    CLASS-METHODS factory
      IMPORTING
        server        TYPE REF TO object
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_util_http.

    "! Wraps request and response of a cloud HTTP service (if_web_http_request / _response).
    "! Cookies and the stateful session do not exist on this instance:
    "! get_response_cookie answers empty, delete_response_cookie and
    "! set_session_stateful do nothing.
    "! @parameter req    | the request object of the service, read through if_web_http_request
    "! @parameter res    | the response object of the service, written through if_web_http_response
    "! @parameter result | a new instance for this request; the two objects are not checked here
    CLASS-METHODS factory_cloud
      IMPORTING
        req           TYPE REF TO object
        res           TYPE REF TO object
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_utk_util_http.

    "! Body, method, path and query of the request in one structure.
    "! Raises when the server object given to factory has no REQUEST
    "! attribute.
    "! @parameter result | method, body, path (the header ~path), query (raw, after the first ?) and t_params parsed from it - both empty without a query
    METHODS get_req_info
      RETURNING
        VALUE(result) TYPE ty_s_http_req.

    "! Reads a header field of the request.
    "! Raises when the server object given to factory has no REQUEST
    "! attribute.
    "! @parameter val    | the name of the header field, for example content-type; the pseudo fields ~request_uri and ~path are read the same way
    "! @parameter result | the value as the request object answers it, not changed here
    METHODS get_header_field
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! Reads the body of the request as text.
    "! Raises when the server object given to factory has no REQUEST
    "! attribute.
    "! @parameter result | the body as the request object decodes it, not changed here
    METHODS get_cdata
      RETURNING
        VALUE(result) TYPE string.

    "! Reads the HTTP method of the request.
    "! Raises when the server object given to factory has no REQUEST
    "! attribute.
    "! @parameter result | the method as the request object names it; no case conversion here
    METHODS get_method
      RETURNING
        VALUE(result) TYPE string.

    "! Sets the body of the response.
    "! Raises when the server object given to factory has no RESPONSE
    "! attribute.
    "! @parameter val | the body as text; any character-like value, converted to a string
    METHODS set_cdata
      IMPORTING
        val TYPE clike.

    "! Sets status code and reason of the response.
    "! Raises when the server object given to factory has no RESPONSE
    "! attribute.
    "! @parameter code   | the HTTP status code, for example 200 or 404
    "! @parameter reason | the reason text that goes with the code; any character-like value, converted to a string
    METHODS set_status
      IMPORTING
        !code  TYPE i
        reason TYPE clike.

    "! Switches the session between stateful and stateless.
    "! Does nothing on an instance of factory_cloud.
    "! @parameter val | 1 makes the session stateful, 0 stateless again (IF_HTTP_SERVER CO_ENABLED, CO_DISABLED); passed unchanged as STATEFUL to SET_SESSION_STATEFUL of the server object
    METHODS set_session_stateful
      IMPORTING
        val TYPE i.

    "! Reads a cookie of the response.
    "! Raises when the server object given to factory has no RESPONSE
    "! attribute.
    "! @parameter val    | the name of the cookie
    "! @parameter result | the value of the cookie; always empty on an instance of factory_cloud
    METHODS get_response_cookie
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! Deletes a cookie of the response.
    "! Does nothing on an instance of factory_cloud. Raises when the
    "! server object given to factory has no RESPONSE attribute.
    "! @parameter val | the name of the cookie
    METHODS delete_response_cookie
      IMPORTING
        val TYPE clike.

    "! Sets a header field of the response.
    "! Raises when the server object given to factory has no RESPONSE
    "! attribute.
    "! @parameter n | the name of the header field; CR and LF are removed
    "! @parameter v | the value; CR and LF are removed, so it cannot start a second header line
    METHODS set_header_field
      IMPORTING
        !n TYPE clike
        v  TYPE clike.

    DATA mo_server_onprem  TYPE REF TO object.
    DATA mo_request_cloud  TYPE REF TO object.
    DATA mo_response_cloud TYPE REF TO object.

    " the query string of the request, raw - everything after the FIRST `?`
    " of its URI, not decoded. What a proxy forwards: parsing it into
    " t_params and encoding it again is not guaranteed to give the same
    " string back (sap-startup-params, see url_param_get_tab)
    "! Reads the query string of the request.
    "! Raises when the server object given to factory has no REQUEST
    "! attribute.
    "! @parameter result | everything after the first ? of the request URI, not decoded; empty when the URI has no ?
    METHODS get_query
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_client_target,
        url         TYPE string,
        request_uri TYPE string,
      END OF ty_s_client_target.

    " the shape of IF_WEB_HTTP_RESPONSE=>HTTP_STATUS, declared here because
    " the interface is not on every release - a dynamic RECEIVING needs a
    " structurally identical target
    TYPES:
      BEGIN OF ty_s_http_status_cloud,
        code   TYPE i,
        reason TYPE string,
      END OF ty_s_http_status_cloud.

    " the name of the classic exception a create_by_* raised: sy-subrc n is
    " the n-th of names (blank-separated, in the order of the EXCEPTIONS)
    CLASS-METHODS client_create_error
      IMPORTING
        subrc         TYPE i
        names         TYPE string
      RETURNING
        VALUE(result) TYPE string.

    " no logon popup on the client (see client_create)
    CLASS-METHODS client_disable_popup
      IMPORTING
        client TYPE REF TO object.

    CLASS-METHODS client_request_std
      IMPORTING
        is_req        TYPE ty_s_client_req
      RETURNING
        VALUE(result) TYPE ty_s_http_res.

    CLASS-METHODS client_send_std
      IMPORTING
        io_client   TYPE REF TO object
        is_req      TYPE ty_s_client_req
        request_uri TYPE string.

    CLASS-METHODS client_request_cloud
      IMPORTING
        is_req        TYPE ty_s_client_req
      RETURNING
        VALUE(result) TYPE ty_s_http_res.

    CLASS-METHODS client_execute_cloud
      IMPORTING
        io_client     TYPE REF TO object
        method        TYPE any
        timeout       TYPE i
      RETURNING
        VALUE(result) TYPE REF TO object.

    CLASS-METHODS client_destination_cloud
      IMPORTING
        is_req        TYPE ty_s_client_req
      RETURNING
        VALUE(result) TYPE REF TO object.

    DATA mo_request_onprem  TYPE REF TO object.
    DATA mo_response_onprem TYPE REF TO object.

    METHODS get_request_onprem
      RETURNING
        VALUE(result) TYPE REF TO object.

    METHODS get_response_onprem
      RETURNING
        VALUE(result) TYPE REF TO object.

    " where client_call puts its query - see the method
    CLASS-METHODS client_target
      IMPORTING
        !destination  TYPE clike
        url           TYPE clike
        !query        TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_client_target.

ENDCLASS.


CLASS /z2ui5/cl_utk_util_http IMPLEMENTATION.

  METHOD client_create.

    DATA lv_classname TYPE c LENGTH 14.
    DATA lv_ifname TYPE c LENGTH 14.
    DATA lr_client TYPE REF TO data.
    FIELD-SYMBOLS <lo_client> TYPE any.
    DATA lv_destination TYPE c LENGTH 32.
    DATA temp18 TYPE string.
    DATA lv_url LIKE temp18.
    DATA lv_error TYPE string.
        DATA x TYPE REF TO cx_root.
    lv_classname = `CL_HTTP_CLIENT`.

    " Pass-by-reference EXPORTING client TYPE REF TO if_http_client requires
    " an actual parameter typed REF TO if_http_client on dynamic CALL METHOD;
    " created dynamically so this class keeps no static on-premise reference.
    lv_ifname = `IF_HTTP_CLIENT`.

    lv_destination = destination.
    temp18 = url.
    lv_url = temp18.
    " the classic exception by name - each one has another fix

    TRY.

        CREATE DATA lr_client TYPE REF TO (lv_ifname).
        ASSIGN lr_client->* TO <lo_client>.

        IF lv_destination IS NOT INITIAL AND lv_destination <> `NONE`.

          CALL METHOD (lv_classname)=>create_by_destination
            EXPORTING
              destination              = lv_destination
            IMPORTING
              client                   = <lo_client>
            EXCEPTIONS
              argument_not_found       = 1
              destination_not_found    = 2
              destination_no_authority = 3
              plugin_not_active        = 4
              internal_error           = 5
              OTHERS                   = 6.
          lv_error = client_create_error(
              subrc = sy-subrc
              names = `ARGUMENT_NOT_FOUND DESTINATION_NOT_FOUND DESTINATION_NO_AUTHORITY PLUGIN_NOT_ACTIVE INTERNAL_ERROR` ).
          IF lv_error IS NOT INITIAL.
            lv_error = |{ lv_error } ({ condense( lv_destination ) })|.
          ENDIF.

        ELSE.

          CALL METHOD (lv_classname)=>create_by_url
            EXPORTING
              url                = lv_url
            IMPORTING
              client             = <lo_client>
            EXCEPTIONS
              argument_not_found = 1
              plugin_not_active  = 2
              internal_error     = 3
              OTHERS             = 4.
          " the url itself stays out of the text - its query may carry a key
          lv_error = client_create_error( subrc = sy-subrc
                                          names = `ARGUMENT_NOT_FOUND PLUGIN_NOT_ACTIVE INTERNAL_ERROR` ).

        ENDIF.

        IF lv_error IS INITIAL.
          result = <lo_client>.
        ELSE.
          CLEAR result.
        ENDIF.

      CATCH cx_root INTO x.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING val = x.
    ENDTRY.

    " destination_no_authority, destination_not_found and plugin_not_active
    " (HTTPS not set up) need different fixes - the text names which one
    IF result IS NOT BOUND.
      IF lv_error IS INITIAL.
        lv_error = `check the destination/url configuration`.
      ENDIF.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING val = |HTTP_CLIENT_CREATE_ERROR - { lv_error }|.
    ENDIF.

    client_disable_popup( result ).

  ENDMETHOD.

  METHOD client_call.

    DATA ls_req TYPE ty_s_client_req.

    ls_req-method      = method.
    ls_req-body        = body.
    ls_req-destination = destination.
    ls_req-query       = query.
    " client_call has always ignored the url next to a destination, where
    " client_request reads it as the path below it - kept as it was
    IF ls_req-destination IS INITIAL OR ls_req-destination = `NONE`.
      ls_req-url = url.
    ENDIF.

    result = client_request( ls_req ).

  ENDMETHOD.

  METHOD client_request.

    IF /z2ui5/cl_utk_util_context=>check_abap_cloud( ) = abap_true.
      result = client_request_cloud( is_req ).
    ELSE.
      result = client_request_std( is_req ).
    ENDIF.

  ENDMETHOD.

  METHOD client_create_error.
    DATA lt_name TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA temp19 TYPE string.
    DATA temp20 TYPE string.

    IF subrc = 0.
      RETURN.
    ENDIF.
    SPLIT names AT ` ` INTO TABLE lt_name.
    CLEAR temp19.
    READ TABLE lt_name INTO temp20 INDEX subrc.
    IF sy-subrc = 0.
      temp19 = temp20.
    ELSE.
      temp19 = `OTHERS`.
    ENDIF.
    result = temp19.

  ENDMETHOD.

  METHOD client_disable_popup.

    " No logon popup: the client runs inside an ICF request, a work process
    " without a dialog, and with the popup left enabled (the default of
    " create_by_url) a 401 of the remote made RECEIVE fail as a
    " communication error - the caller saw "could not be reached" instead of
    " the 401 and the service's own message. 0 is IF_HTTP_CLIENT=>CO_DISABLED,
    " named by value because this class names no on-premise type statically.
    " The attribute is reached by its alias on CL_HTTP_CLIENT and by its
    " interface name otherwise; a stack that has neither keeps its default
    FIELD-SYMBOLS <popup> TYPE any.
    TRY.
        ASSIGN client->(`PROPERTYTYPE_LOGON_POPUP`) TO <popup>.
        IF <popup> IS NOT ASSIGNED.
          ASSIGN client->(`IF_HTTP_CLIENT~PROPERTYTYPE_LOGON_POPUP`) TO <popup>.
        ENDIF.
        IF <popup> IS ASSIGNED.
          <popup> = 0.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD client_request_std.

    DATA lo_response TYPE REF TO object.
    FIELD-SYMBOLS <any> TYPE any.

    DATA ls_target TYPE /z2ui5/cl_utk_util_http=>ty_s_client_target.
    DATA lo_client TYPE REF TO object.
        DATA lv_content_type TYPE string.
          DATA lv_bytes TYPE xstring.
        DATA x TYPE REF TO cx_root.
    ls_target = client_target( destination = is_req-destination
                                     url         = is_req-url
                                     query       = is_req-query ).

    lo_client = client_create( destination = is_req-destination
                                     url         = ls_target-url ).

    TRY.

        client_send_std( io_client   = lo_client
                         is_req      = is_req
                         request_uri = ls_target-request_uri ).

        " IS ASSIGNED, not sy-subrc, and a RAISE rather than an ASSERT - see
        " get_response_onprem for both halves. Here the RAISE also buys the
        " CLOSE below: the CATCH that closes the ICM connection on the failure
        " path cannot see an ASSERTION_FAILED
        UNASSIGN <any>.
        ASSIGN lo_client->(`RESPONSE`) TO <any>.
        IF <any> IS NOT ASSIGNED.
          RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
            EXPORTING val = `HTTP_CLIENT_RESPONSE_NOT_FOUND - the http client has no RESPONSE attribute`.
        ENDIF.
        lo_response = <any>.

        " the status first - it is what the caller needs most, also when
        " the body below cannot be read as text
        CALL METHOD lo_response->(`GET_STATUS`)
          IMPORTING
            code   = result-status_code
            reason = result-status_reason.

        " The body as text. GET_CDATA decodes by the charset the response
        " names - and without one in Content-Type (an `application/json`
        " answer of most APIs, the language model providers' among them) the
        " ICF falls back to ISO-8859-1, and every UTF-8 multibyte sequence
        " came back as two or three Latin-1 characters. JSON is
        " UTF-8 unless it says otherwise (RFC 8259), so a body without a
        " charset is read as bytes and decoded as UTF-8; one that names its
        " charset is left to the ICF
        CALL METHOD lo_response->(`GET_HEADER_FIELD`)
          EXPORTING
            name  = `content-type`
          RECEIVING
            value = lv_content_type.
        IF to_lower( lv_content_type ) CS `charset=`.
          CALL METHOD lo_response->(`GET_CDATA`)
            RECEIVING
              data = result-body.
        ELSE.
          CALL METHOD lo_response->(`GET_DATA`)
            RECEIVING
              data = lv_bytes.
          TRY.
              result-body = /z2ui5/cl_utk_util_context=>conv_get_string_by_xstring( lv_bytes ).
            CATCH /z2ui5/cx_utk_util_error.
              " no UTF-8 after all - a Latin-1 error page without a charset,
              " an image, a PDF. That raised, and the caller lost the 404 or
              " the 500 with it; the ICF's own reading never fails
              CALL METHOD lo_response->(`GET_CDATA`)
                RECEIVING
                  data = result-body.
          ENDTRY.
        ENDIF.

        " a failed CLOSE changes nothing for the caller, the response is read
        CALL METHOD lo_client->(`CLOSE`)
          EXCEPTIONS
            OTHERS = 0.

      CATCH cx_root INTO x.
        " CLOSE on the failure path too: every throw between client_create
        " and the success-path CLOSE above (a failing dynamic GET_CDATA /
        " GET_STATUS, the RESPONSE assign, a failed SEND) used to leave the
        " ICM connection open for the lifetime of the work process
        IF lo_client IS BOUND.
          TRY.
              CALL METHOD lo_client->(`CLOSE`)
                EXCEPTIONS
                  OTHERS = 0.
            CATCH cx_root ##NO_HANDLER.
          ENDTRY.
        ENDIF.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD client_send_std.

    DATA lo_request TYPE REF TO object.
    DATA lv_message TYPE string.
    FIELD-SYMBOLS <any> TYPE any.
    DATA ls_header LIKE LINE OF is_req-t_header.
    DATA lv_method TYPE string.
    DATA lv_body LIKE is_req-body.
      DATA lv_timeout LIKE is_req-timeout.

    " IS ASSIGNED, not sy-subrc, and a RAISE rather than an ASSERT - see
    " get_response_onprem for both halves. An HTTP client whose REQUEST
    " could not be reached leaked its connection before the caller's CATCH
    " closed it
    UNASSIGN <any>.
    ASSIGN io_client->(`REQUEST`) TO <any>.
    IF <any> IS NOT ASSIGNED.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING val = `HTTP_CLIENT_REQUEST_NOT_FOUND - the http client has no REQUEST attribute`.
    ENDIF.
    lo_request = <any>.

    IF request_uri IS NOT INITIAL.
      CALL METHOD lo_request->(`SET_HEADER_FIELD`)
        EXPORTING
          name  = `~request_uri`
          value = request_uri.
    ENDIF.

    " every header field as it came - name and value are strings already,
    " which is what the dynamic call needs (see set_cdata on the CONV)
    LOOP AT is_req-t_header INTO ls_header.
      CALL METHOD lo_request->(`SET_HEADER_FIELD`)
        EXPORTING
          name  = ls_header-n
          value = ls_header-v.
    ENDLOOP.

    " upper case as on ABAP Cloud - the method token is case-sensitive, and
    " `post` went out as it was and came back as a 400 or 405
    lv_method = to_upper( is_req-method ).
    CALL METHOD lo_request->(`SET_METHOD`)
      EXPORTING
        method = lv_method.

    lv_body = is_req-body.
    CALL METHOD lo_request->(`SET_CDATA`)
      EXPORTING
        data = lv_body.

    IF is_req-timeout > 0.
      lv_timeout = is_req-timeout.
      CALL METHOD io_client->(`SEND`)
        EXPORTING
          timeout                    = lv_timeout
        EXCEPTIONS
          http_communication_failure = 1
          http_invalid_state         = 2
          http_processing_failed     = 3
          http_invalid_timeout       = 4
          OTHERS                     = 5.
    ELSE.
      CALL METHOD io_client->(`SEND`)
        EXCEPTIONS
          http_communication_failure = 1
          http_invalid_state         = 2
          http_processing_failed     = 3
          http_invalid_timeout       = 4
          OTHERS                     = 5.
    ENDIF.

    IF sy-subrc = 0.
      CALL METHOD io_client->(`RECEIVE`)
        EXCEPTIONS
          http_communication_failure = 1
          http_invalid_state         = 2
          http_processing_failed     = 3
          OTHERS                     = 4.
    ENDIF.

    IF sy-subrc <> 0.
      CALL METHOD io_client->(`GET_LAST_ERROR`)
        IMPORTING
          message = lv_message.
      RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
        EXPORTING val = |HTTP_COMMUNICATION_ERROR - { lv_message }|.
    ENDIF.

  ENDMETHOD.

  METHOD client_destination_cloud.

    " CL_HTTP_DESTINATION_PROVIDER, by name: the class is not on Standard
    " releases and a static reference would leave this class inactive
    " there. Three ways to a destination: a URL; a communication
    " arrangement SCENARIO/SERVICE_ID[/COMM_SYSTEM] (the slash tells it
    " apart); any other name is a destination of the BTP destination
    " service, used as the system itself (service_specific), not as the
    " user in front of the screen - an API key belongs to the system
    DATA lv_provider TYPE c LENGTH 28.
    DATA lv_service TYPE c LENGTH 17.
    DATA lv_scenario TYPE c LENGTH 30.
    DATA lv_service_id TYPE c LENGTH 40.
    DATA lv_system_id TYPE c LENGTH 60.
    DATA lt_part TYPE string_table.
    FIELD-SYMBOLS <authn> TYPE any.
      DATA lv_url LIKE is_req-url.
      DATA temp21 LIKE lv_scenario.
      DATA temp22 TYPE string.
      DATA temp23 LIKE lv_service_id.
      DATA temp24 TYPE string.
      DATA temp25 LIKE lv_system_id.
      DATA temp26 TYPE string.
      DATA lv_name LIKE is_req-destination.

    lv_provider = `CL_HTTP_DESTINATION_PROVIDER`.
    lv_service  = `IF_A4C_CP_SERVICE`.

    IF is_req-destination IS INITIAL OR is_req-destination = `NONE`.
      lv_url = is_req-url.
      CALL METHOD (lv_provider)=>create_by_url
        EXPORTING
          i_url              = lv_url
        RECEIVING
          r_http_destination = result.
    ELSEIF is_req-destination CS `/`.
      SPLIT is_req-destination AT `/` INTO TABLE lt_part.
      CLEAR temp21.
      READ TABLE lt_part INTO temp22 INDEX 1.
      IF sy-subrc = 0.
        temp21 = temp22.
      ENDIF.
      lv_scenario   = temp21.
      CLEAR temp23.
      READ TABLE lt_part INTO temp24 INDEX 2.
      IF sy-subrc = 0.
        temp23 = temp24.
      ENDIF.
      lv_service_id = temp23.
      CLEAR temp25.
      READ TABLE lt_part INTO temp26 INDEX 3.
      IF sy-subrc = 0.
        temp25 = temp26.
      ENDIF.
      lv_system_id  = temp25.
      CALL METHOD (lv_provider)=>create_by_comm_arrangement
        EXPORTING
          comm_scenario      = lv_scenario
          service_id         = lv_service_id
          comm_system_id     = lv_system_id
        RECEIVING
          r_http_destination = result.
    ELSE.
      lv_name = is_req-destination.
      ASSIGN (lv_service)=>(`SERVICE_SPECIFIC`) TO <authn>.
      IF <authn> IS NOT ASSIGNED.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING val = `HTTP_CLIENT_CREATE_ERROR - IF_A4C_CP_SERVICE=>SERVICE_SPECIFIC not found`.
      ENDIF.
      CALL METHOD (lv_provider)=>create_by_cloud_destination
        EXPORTING
          i_name             = lv_name
          i_authn_mode       = <authn>
        RECEIVING
          r_http_destination = result.
    ENDIF.

  ENDMETHOD.

  METHOD client_request_cloud.

    " CL_WEB_HTTP_CLIENT_MANAGER, by name, for the same reason as the
    " destination provider above. The request method is the constant
    " IF_WEB_HTTP_CLIENT=>POST (GET, ...), read dynamically - its type cannot
    " be named on a release that does not have the interface
    DATA lv_manager TYPE c LENGTH 26.
    DATA lv_client_intf TYPE c LENGTH 18.
    DATA lo_client TYPE REF TO object.
    DATA lo_request TYPE REF TO object.
    DATA lo_response TYPE REF TO object.
    DATA ls_status TYPE ty_s_http_status_cloud.
    FIELD-SYMBOLS <method> TYPE any.
    DATA ls_target TYPE /z2ui5/cl_utk_util_http=>ty_s_client_target.
    DATA ls_req LIKE is_req.
        DATA lo_destination TYPE REF TO object.
          DATA lv_path LIKE ls_target-request_uri.
        DATA ls_header LIKE LINE OF is_req-t_header.
        DATA lv_body LIKE is_req-body.
        DATA lv_method TYPE string.
        DATA x TYPE REF TO cx_root.

    lv_manager     = `CL_WEB_HTTP_CLIENT_MANAGER`.
    lv_client_intf = `IF_WEB_HTTP_CLIENT`.

    " the query goes where it goes on Standard - into the URL, or after the
    " path below a destination
    ls_target = client_target( destination = is_req-destination
                                     url         = is_req-url
                                     query       = is_req-query ).
    ls_req = is_req.
    ls_req-url = ls_target-url.

    TRY.
        lo_destination = client_destination_cloud( ls_req ).

        " every call on the client, request and response objects names its
        " interface: the objects are typed REF TO object, and a bare
        " GET_HTTP_REQUEST resolves only where the implementing class
        " happens to declare an alias - the server branch of this class
        " qualifies its IF_WEB_HTTP_REQUEST~ calls the same way
        CALL METHOD (lv_manager)=>create_by_http_destination
          EXPORTING
            i_destination = lo_destination
          RECEIVING
            r_client      = lo_client.

        CALL METHOD lo_client->(`IF_WEB_HTTP_CLIENT~GET_HTTP_REQUEST`)
          RECEIVING
            r_http_request = lo_request.

        " with a destination the url is the path below it, with a URL the
        " path is already part of it
        IF ls_target-request_uri IS NOT INITIAL.
          lv_path = ls_target-request_uri.
          CALL METHOD lo_request->(`IF_WEB_HTTP_REQUEST~SET_URI_PATH`)
            EXPORTING
              i_uri_path = lv_path.
        ENDIF.

        LOOP AT is_req-t_header INTO ls_header.
          CALL METHOD lo_request->(`IF_WEB_HTTP_REQUEST~SET_HEADER_FIELD`)
            EXPORTING
              i_name  = ls_header-n
              i_value = ls_header-v.
        ENDLOOP.

        lv_body = is_req-body.
        CALL METHOD lo_request->(`IF_WEB_HTTP_REQUEST~SET_TEXT`)
          EXPORTING
            i_text = lv_body.

        lv_method = to_upper( is_req-method ).
        ASSIGN (lv_client_intf)=>(lv_method) TO <method>.
        IF <method> IS NOT ASSIGNED.
          RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
            EXPORTING val = |HTTP_CLIENT_METHOD_NOT_FOUND - { is_req-method } is no IF_WEB_HTTP_CLIENT method|.
        ENDIF.

        lo_response = client_execute_cloud( io_client = lo_client
                                            method    = <method>
                                            timeout   = is_req-timeout ).

        CALL METHOD lo_response->(`IF_WEB_HTTP_RESPONSE~GET_STATUS`)
          RECEIVING
            r_value = ls_status.
        result-status_code   = ls_status-code.
        result-status_reason = ls_status-reason.

        CALL METHOD lo_response->(`IF_WEB_HTTP_RESPONSE~GET_TEXT`)
          RECEIVING
            r_value = result-body.

        CALL METHOD lo_client->(`IF_WEB_HTTP_CLIENT~CLOSE`).

      CATCH cx_root INTO x.
        IF lo_client IS BOUND.
          TRY.
              CALL METHOD lo_client->(`IF_WEB_HTTP_CLIENT~CLOSE`).
            CATCH cx_root ##NO_HANDLER.
          ENDTRY.
        ENDIF.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD client_execute_cloud.
          DATA lv_timeout LIKE timeout.
        DATA x TYPE REF TO cx_root.

    " the timeout only when one is asked for - the parameter's own default is
    " the client's. A failed EXECUTE (no connection, TLS, timeout) is the
    " Cloud twin of a failed SEND/RECEIVE in client_send_std and carries the
    " same HTTP_COMMUNICATION_ERROR text, the marker callers read to tell a
    " transient failure from a missing configuration (a retry decision,
    " for one). The caller closes the client on the way out
    TRY.
        IF timeout > 0.
          lv_timeout = timeout.
          CALL METHOD io_client->(`IF_WEB_HTTP_CLIENT~EXECUTE`)
            EXPORTING
              i_method   = method
              i_timeout  = lv_timeout
            RECEIVING
              r_response = result.
        ELSE.
          CALL METHOD io_client->(`IF_WEB_HTTP_CLIENT~EXECUTE`)
            EXPORTING
              i_method   = method
            RECEIVING
              r_response = result.
        ENDIF.
      CATCH cx_root INTO x.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING
            val      = `HTTP_COMMUNICATION_ERROR - the request could not be sent or no response came back`
            previous = x.
    ENDTRY.

  ENDMETHOD.


  METHOD delete_response_cookie.

    DATA temp27 TYPE string.
    DATA lv_val LIKE temp27.
      DATA object TYPE REF TO object.
    temp27 = val.
    lv_val = temp27.

    IF mo_server_onprem IS BOUND.

      object = get_response_onprem( ).

      CALL METHOD object->(`DELETE_COOKIE`)
        EXPORTING
          name = lv_val.

    ENDIF.

  ENDMETHOD.

  METHOD get_response_cookie.

    DATA temp28 TYPE string.
    DATA lv_val LIKE temp28.
      DATA object TYPE REF TO object.
    temp28 = val.
    lv_val = temp28.

    IF mo_server_onprem IS BOUND.

      object = get_response_onprem( ).

      CALL METHOD object->(`GET_COOKIE`)
        EXPORTING
          name  = lv_val
        IMPORTING
          value = result.

      " reading a response cookie has no released counterpart in ABAP
      " Cloud - there is nothing to answer with there
    ENDIF.

  ENDMETHOD.

  METHOD get_header_field.

    DATA temp29 TYPE string.
    DATA lv_val LIKE temp29.
      DATA object TYPE REF TO object.
    temp29 = val.
    lv_val = temp29.

    IF mo_server_onprem IS BOUND.

      object = get_request_onprem( ).

      CALL METHOD object->(`GET_HEADER_FIELD`)
        EXPORTING
          name  = lv_val
        RECEIVING
          value = result.

    ELSE.

      CALL METHOD mo_request_cloud->(`IF_WEB_HTTP_REQUEST~GET_HEADER_FIELD`)
        EXPORTING
          i_name  = lv_val
        RECEIVING
          r_value = result.

    ENDIF.

  ENDMETHOD.

  METHOD set_header_field.

    DATA temp30 TYPE string.
    DATA lv_n LIKE temp30.
    DATA temp31 TYPE string.
    DATA lv_v LIKE temp31.
      DATA temp32 TYPE string.
      DATA lv_cr LIKE temp32.
      DATA temp33 TYPE string.
      DATA lv_lf LIKE temp33.
      DATA object TYPE REF TO object.
    temp30 = n.
    lv_n = temp30.
    temp31 = v.
    lv_v = temp31.

    " strip CR/LF from both halves before they reach the stack: a header
    " name or value that carries a line break splits the response into two
    " (response splitting), and the halves of a header are routinely
    " derived from request data by the caller. The stack may reject
    " embedded CRLF itself, but nothing here should depend on it
    IF lv_n CA /z2ui5/cl_utk_util_context=>cv_char_util_cr_lf
        OR lv_v CA /z2ui5/cl_utk_util_context=>cv_char_util_cr_lf.
      temp32 = /z2ui5/cl_utk_util_context=>cv_char_util_cr_lf(1).
      lv_cr = temp32.
      temp33 = /z2ui5/cl_utk_util_context=>cv_char_util_cr_lf+1(1).
      lv_lf = temp33.
      lv_n = replace( val = lv_n sub = lv_cr with = `` occ = 0 ).
      lv_n = replace( val = lv_n sub = lv_lf with = `` occ = 0 ).
      lv_v = replace( val = lv_v sub = lv_cr with = `` occ = 0 ).
      lv_v = replace( val = lv_v sub = lv_lf with = `` occ = 0 ).
    ENDIF.

    IF mo_server_onprem IS BOUND.

      object = get_response_onprem( ).

      CALL METHOD object->(`SET_HEADER_FIELD`)
        EXPORTING
          name  = lv_n
          value = lv_v.

    ELSE.

      CALL METHOD mo_response_cloud->(`IF_WEB_HTTP_RESPONSE~SET_HEADER_FIELD`)
        EXPORTING
          i_name  = lv_n
          i_value = lv_v.

    ENDIF.

  ENDMETHOD.

  METHOD factory.

    CREATE OBJECT result.
    result->mo_server_onprem = server.

  ENDMETHOD.

  METHOD factory_cloud.

    CREATE OBJECT result.
    result->mo_request_cloud  = req.
    result->mo_response_cloud = res.

  ENDMETHOD.

  METHOD get_cdata.
      DATA object TYPE REF TO object.

    IF mo_server_onprem IS BOUND.

      object = get_request_onprem( ).

      CALL METHOD object->(`GET_CDATA`)
        RECEIVING
          data = result.

    ELSE.

      CALL METHOD mo_request_cloud->(`IF_WEB_HTTP_REQUEST~GET_TEXT`)
        RECEIVING
          r_value = result.

    ENDIF.

  ENDMETHOD.

  METHOD get_method.
      DATA object TYPE REF TO object.

    IF mo_server_onprem IS BOUND.

      object = get_request_onprem( ).

      CALL METHOD object->(`IF_HTTP_REQUEST~GET_METHOD`)
        RECEIVING
          method = result.

    ELSE.

      CALL METHOD mo_request_cloud->(`IF_WEB_HTTP_REQUEST~GET_METHOD`)
        RECEIVING
          r_value = result.

    ENDIF.

  ENDMETHOD.

  METHOD set_cdata.

    " a string, whatever clike the caller passed: IF_HTTP_RESPONSE~SET_CDATA
    " and IF_WEB_HTTP_RESPONSE~SET_TEXT both take a STRING, and a dynamic
    " call with a C actual for it is CX_SY_DYN_CALL_ILLEGAL_TYPE - the typed
    " call would have converted. Converted ONCE, above the branch: the cloud
    " half used to pass the generic value through, so a CHAR caller worked
    " on-prem and failed on cloud only
    DATA temp34 TYPE string.
    DATA lv_data LIKE temp34.
      DATA object TYPE REF TO object.
    temp34 = val.
    lv_data = temp34.

    IF mo_server_onprem IS BOUND.

      object = get_response_onprem( ).

      CALL METHOD object->(`SET_CDATA`)
        EXPORTING
          data = lv_data.

    ELSE.

      CALL METHOD mo_response_cloud->(`IF_WEB_HTTP_RESPONSE~SET_TEXT`)
        EXPORTING
          i_text = lv_data.

    ENDIF.

  ENDMETHOD.

  METHOD set_status.

    DATA temp35 TYPE string.
    DATA lv_reason LIKE temp35.
      DATA object TYPE REF TO object.
    temp35 = reason.
    lv_reason = temp35.

    IF mo_server_onprem IS BOUND.

      object = get_response_onprem( ).

      CALL METHOD object->(`IF_HTTP_RESPONSE~SET_STATUS`)
        EXPORTING
          code   = code
          reason = lv_reason.

    ELSE.

      CALL METHOD mo_response_cloud->(`IF_WEB_HTTP_RESPONSE~SET_STATUS`)
        EXPORTING
          i_code   = code
          i_reason = lv_reason.

    ENDIF.

  ENDMETHOD.

  METHOD set_session_stateful.

    IF mo_server_onprem IS BOUND.

      CALL METHOD mo_server_onprem->(`SET_SESSION_STATEFUL`)
        EXPORTING
          stateful = val.

      " stateful sessions are not released in ABAP Cloud - no-op there
    ENDIF.

  ENDMETHOD.

  METHOD get_req_info.

    " ~request_uri is read ONCE for the two fields taken from it: every
    " header read is a dynamic call into the request object, and this
    " method runs on every request. get_query( ) reads the header itself
    " and stays for a caller that wants the query alone
    DATA lv_uri TYPE string.
    lv_uri = get_header_field( `~request_uri` ).

    result-body     = get_cdata( ).
    result-method   = get_method( ).
    result-path     = get_header_field( `~path` ).
    IF lv_uri CS `?`.
      result-query = substring_after( val = lv_uri
                                      sub = `?` ).
      " the parameters of the query only: a URI without `?` is all path,
      " and url_param_get_tab read `/sap/bc/z2ui5` as a parameter of that
      " name. The `?` goes back in front, so a later one inside a value
      " (`title=why?`) is not taken for the start of the query
      result-t_params = /z2ui5/cl_utk_util_context=>url_param_get_tab( |?{ result-query }| ).
    ENDIF.

  ENDMETHOD.

  METHOD get_request_onprem.
      FIELD-SYMBOLS <any> TYPE any.

    IF mo_request_onprem IS NOT BOUND.
      " IS ASSIGNED, not sy-subrc, and a RAISE rather than an ASSERT - see
      " the note at get_response_onprem below, which both share
      ASSIGN mo_server_onprem->(`REQUEST`) TO <any>.
      IF <any> IS NOT ASSIGNED.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING val = `HTTP_SERVER_REQUEST_NOT_FOUND - the server object has no REQUEST attribute`.
      ENDIF.
      mo_request_onprem = <any>.
    ENDIF.

    result = mo_request_onprem.

  ENDMETHOD.

  METHOD get_response_onprem.
      FIELD-SYMBOLS <any> TYPE any.

    IF mo_response_onprem IS NOT BOUND.
      " Both halves of this guard changed together, and both matter on the
      " path every single request takes (set_cdata / set_status /
      " set_header_field come through here, get_cdata / get_method /
      " get_header_field through get_request_onprem, which shares it):
      "
      " IS ASSIGNED, not sy-subrc - a successful dynamic ASSIGN does not
      " reset sy-subrc on every release (#1937,
      " z2ui5_cl_utk_util_context=>unassign_data), so a stale 4 left by an
      " earlier statement read as "the server has no RESPONSE" on the one
      " statement of the handler that cannot fail.
      "
      " ...and a RAISE rather than an ASSERT, because of what the failure
      " then costs: ASSERTION_FAILED is a short dump no TRY can take, so it
      " bypassed the outer TRY of the consumer's HTTP handler and the
      " request was answered with no body, no status code and none of the
      " security headers - the exact state that TRY was added to prevent.
      " The framework exception travels into it and comes back as a 500
      " naming the cause
      ASSIGN mo_server_onprem->(`RESPONSE`) TO <any>.
      IF <any> IS NOT ASSIGNED.
        RAISE EXCEPTION TYPE /z2ui5/cx_utk_util_error
          EXPORTING val = `HTTP_SERVER_RESPONSE_NOT_FOUND - the server object has no RESPONSE attribute`.
      ENDIF.
      mo_response_onprem = <any>.
    ENDIF.

    result = mo_response_onprem.

  ENDMETHOD.

  METHOD client_target.

    " The query travels as it came, never parsed and encoded again (see
    " get_query). By URL it becomes part of the URL. By destination it is the
    " request URI, which the ICF client appends to the destination's path
    " prefix - so the path stays the one maintained in SM59. The destination
    " test is client_create's, which decides between the two
    DATA lv_destination TYPE c LENGTH 32.
    DATA temp36 TYPE string.
    DATA lv_query LIKE temp36.
    lv_destination = destination.

    result-url = url.
    temp36 = query.
    lv_query = temp36.
    lv_query = shift_left( val = lv_query
                           sub = `?` ).

    " by destination the url is the path below it (client_request; client_call
    " passes none), and the query follows that path
    IF lv_destination IS NOT INITIAL AND lv_destination <> `NONE`.
      result-request_uri = url.
      IF lv_query IS INITIAL.
        RETURN.
      ELSEIF result-request_uri CS `?`.
        " a path that holds a query already takes the next one with an
        " ampersand, as a URL does below
        result-request_uri = |{ result-request_uri }&{ lv_query }|.
      ELSE.
        result-request_uri = |{ result-request_uri }?{ lv_query }|.
      ENDIF.
      RETURN.
    ENDIF.

    IF lv_query IS INITIAL.
      RETURN.
    ELSEIF result-url CS `?`.
      result-url = |{ result-url }&{ lv_query }|.
    ELSE.
      result-url = |{ result-url }?{ lv_query }|.
    ENDIF.

  ENDMETHOD.

  METHOD get_query.

    DATA lv_uri TYPE string.
    lv_uri = get_header_field( `~request_uri` ).
    IF lv_uri CS `?`.
      result = substring_after( val = lv_uri
                                sub = `?` ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
