"! The hook of this sample: shared layouts are for key users, and this
"! sample knows none - nobody saves or deletes a shared layout; a user's
"! own layouts are his, and a tool may read the personal layouts of the
"! others. A local class on purpose: a global class that implements
"! z2ui5_if_utk_layo_auth is found by the layouts and decides for the whole
"! system.
CLASS lcl_hook DEFINITION FINAL.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_utk_layo_auth.

ENDCLASS.

CLASS lcl_hook IMPLEMENTATION.

  METHOD /z2ui5/if_utk_layo_auth~check_authorized.
        DATA temp1 TYPE xsdboolean.
        DATA temp2 TYPE xsdboolean.

    " a real hook asks an authorization object of the system here
    CASE action.
      WHEN /z2ui5/if_utk_layo_auth=>cs_action-save_own.
        temp1 = boolc( head-uname = sy-uname ).
        result = temp1.
      WHEN /z2ui5/if_utk_layo_auth=>cs_action-save_shared.
        result = abap_false.
      WHEN /z2ui5/if_utk_layo_auth=>cs_action-delete.
        temp2 = boolc( head-uname = sy-uname ).
        result = temp2.
      WHEN /z2ui5/if_utk_layo_auth=>cs_action-read_others.
        result = abap_true.
      WHEN OTHERS.
        result = abap_false.
    ENDCASE.

  ENDMETHOD.

ENDCLASS.
