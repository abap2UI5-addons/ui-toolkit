"! Where the chat popup z2ui5_cl_utk_pop_chat and the assistance of
"! z2ui5_cl_utk_pop_textedit get their answers. Without a class of their
"! own they ask a language model through z2ui5_cl_utk_util_ai with the
"! configuration the caller hands over. A class that implements this
"! interface answers instead: it decides what goes to a model - a system
"! text, the data of the document on the screen - or answers without one.
"! Pass its name to the factory (i_answer_class); the popup creates it anew
"! in every roundtrip, with the parameterless constructor.
"!
"! Raise z2ui5_cx_utk_util_error for a failure: the popup shows its text.
INTERFACE /z2ui5/if_utk_pop_chat PUBLIC.

  "! The next answer to the conversation so far - its last message is the
  "! user's. The answer is shown as text, escaped; it is never run.
  METHODS answer
    IMPORTING
      messages      TYPE /z2ui5/cl_utk_util_ai=>ty_t_message
    RETURNING
      VALUE(result) TYPE string.

ENDINTERFACE.
