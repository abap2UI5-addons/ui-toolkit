# ui-toolkit

[![abap2UI5-addons](https://img.shields.io/badge/abap2UI5--addons-addon-1873b4)](https://github.com/abap2UI5-addons)
[![ABAP](https://img.shields.io/badge/ABAP-7.02%2B%20%7C%20Cloud-blue)](#installation)
[![abap2UI5](https://img.shields.io/badge/requires-abap2UI5-blue)](https://github.com/abap2UI5/abap2UI5)
[![License](https://img.shields.io/github/license/abap2UI5-addons/ui-toolkit)](LICENSE)
<br>
[![CI](https://img.shields.io/github/actions/workflow/status/abap2UI5-addons/ui-toolkit/ci.yaml?branch=main&label=CI)](https://github.com/abap2UI5-addons/ui-toolkit/actions/workflows/ci.yaml)
[![702](https://img.shields.io/github/actions/workflow/status/abap2UI5-addons/ui-toolkit/ci-702.yaml?branch=main&label=7.02)](https://github.com/abap2UI5-addons/ui-toolkit/actions/workflows/ci-702.yaml)

**The building blocks most abap2UI5 apps need - in one addon.** Popups for
confirming, choosing, entering and uploading; tables and forms users lay out
themselves and save as layout variants; select-options for every field of a
table with saved selection variants. For developers of abap2UI5 apps, on ABAP
Cloud as well as on every Standard ABAP release from 7.02 on.

> Part of [abap2UI5-addons](https://github.com/abap2UI5-addons) - addons and apps for [abap2UI5](https://github.com/abap2UI5/abap2UI5), installed with [abapGit](https://abapgit.org).

ui-toolkit is the successor of
[layout-management](https://github.com/abap2UI5-addons/layout-management),
[popups](https://github.com/abap2UI5-addons/popups) and
[range-filter](https://github.com/abap2UI5-addons/range-filter). Those stay as
they are; every object here has a name of its own (`z2ui5_*_utk_*`), so ui-toolkit
installs next to them and an app switches when it is ready - see
[Switching from layout-management, popups or range-filter](#switching-from-layout-management-popups-or-range-filter).

## Browser demo and customer directory

[Run the demo locally](web/README.md) or start `?app_start=z2ui5_cl_utk_app_smp_62`
in SAP. Create a customer, select its row, edit the name and save. Select the row
again to delete it. The sample uses `z2ui5_cl_utk_crud_db` with scope `UTK_SAMPLE_62`.
Rows in `Z2UI5_UTK5` belong to the current client, user and scope. IDs are
limited to 32 characters. The database checks the change token on every
update and delete. Select the row again after a conflict. The caller owns
the commit. In the browser demo the database is temporary and resets when
the page reloads. Use synthetic data only.

`z2ui5_cl_utk_crud` in package 05 manages keyed text records. Call `add`,
`list` and `get`, then pass the returned row with its revision to `change` or
`remove`. A stale revision or duplicate ID raises `z2ui5_cx_utk_util_error`.
The revision protects this instance only. Enforce authorisations, locks and
persistence in the application before saving business data.

## What is inside

| Package | Prefix | What |
|---|---|---|
| `src/01` | `z2ui5_cl_utk_pop_*` | Popups: confirm, decide, inform, select, input, get values, file upload and download, import of a spreadsheet into an internal table, table, data, text editor, HTML, PDF, messages, error, value help, search help, transport request, calculator, data element and message search, range and filter popups. Every popup has `check_confirmed( )`, `value( )` and `value_string( )` |
| `src/02` | `z2ui5_cl_utk_layo_*` | Tables and forms users lay out themselves, saved as layout variants in `z2ui5_utk1` - the one table of layouts and selection variants, `z2ui5_cl_utk_layo_db`; the popup to select rows with a layout; the authorization hook `z2ui5_if_utk_layo_auth`; the store of the layouts of a list (an ALV grid: hidden, position, sort and its rank, total, subtotal) `z2ui5_cl_utk_layo_store` |
| `src/03` | `z2ui5_cl_utk_var_*` | Select-options for every field of a table or your data, with selection variants (`z2ui5_utk1`, CONTROL `VARIANT`); the store of the selection variants of an app's selection screen `z2ui5_cl_utk_var_store` |
| `src/04` | `z2ui5_cl_utk_msg_*` | A message strip in your page, set by a text or by messages in any format (BAPIRET2, sy, an exception, texts) |
| `src/00` | `z2ui5_cl_utk_util_*` | The abap-util classes the addons on ui-toolkit use - context, xlsx, key/value store (`z2ui5_utk4`), exception - with ajson and S-RTTI. An addon on ui-toolkit calls these instead of vendoring its own copies |
| `src/99` | `z2ui5_cl_utk_app_smp_*` | A sample for every popup, layout and select-option feature |

## Installation

**Requirements**

- ABAP Cloud (S/4 Public Cloud, BTP ABAP Environment, ABAP for Cloud
  Development), S/4HANA and NetWeaver 7.50 or higher: the branch `main`
- NetWeaver 7.02 - 7.40: the branch `702`, downported from `main` with
  abaplint on every push
- [abap2UI5](https://github.com/abap2UI5/abap2UI5) - nothing else; the
  checks target release 1.153.0 (1.153.0-702 on older systems).
  The client double in the range popup tests requires at least 1.152.0.

**Steps** - with [abapGit](https://abapgit.org): abap2UI5, then this
repository - branch `main`, or `702` below 7.50.

**Switched (2026-11-29).** The branches `standard` and `cloud` are no more:
`main` serves ABAP Cloud and 7.50 on, `702` the releases before. A system on
`cloud` switches its abapGit repository to `main`, one on `standard` to
`main` (7.50 on) or `702`.

**Start** - run a sample like any abap2UI5 app, e.g.
`?app_start=z2ui5_cl_utk_app_smp_05` (confirm) or
`?app_start=z2ui5_cl_utk_app_smp_41` (a table with a layout).

### Switching from layout-management, popups or range-filter

The old addons stay unchanged and can stay installed: ui-toolkit has names of
its own for every object, its tables included. Switch an app by replacing
the class names - the methods, parameters and results are the same:

1. Install ui-toolkit next to the old addons.
2. Replace the names in your apps with the table below. Saved layouts and
   selection variants of the old addons are not taken over.
3. Uninstall the old addons once nothing uses them.

Differences beyond the names:

- **One utility class.** `z2ui5_cl_layo_context` and `z2ui5_cl_popup_context`
  are both `z2ui5_cl_utk_util_context`, the exceptions both
  `z2ui5_cx_utk_util_error`.
- **No result interface.** Every popup has `check_confirmed( )`,
  `value( )` and `value_string( )` of its own; the interfaces
  `z2ui5_if_popup_result` and `z2ui5_if_popup_embed` of popups have no
  successor - read the result from the popup's class.
- **Cell controls of the layouts** are recognized by the end of the type
  name: the class types `z2ui5_cl_utk_layo_builder=>ty_s_cell_icon`,
  `ty_s_cell_button`, ... (`*_CELL_<kind>`; was the DDIC structures
  `*_XML_S_*`). The name pattern `*_UTK_S_<kind>` is still recognized - for
  an app's own structure and for layouts saved before. A structure of your
  own named like the old ones has to be renamed.
- **Default event names** of the confirm, decide and get-values popups
  follow the class: `z2ui5_cl_utk_pop_confirm_confirmed`, ... - an app that
  compares with the literal instead of the popup's constant has to change.

| Before | ui-toolkit |
|---|---|
| `z2ui5_cl_sel_multisel` (range-filter) | `z2ui5_cl_utk_var_filter` |
| `z2ui5_cl_sel_multisel_pop` (range-filter) | `z2ui5_cl_utk_pop_filter` |
| `z2ui5_cl_sel_range_pop` (range-filter) | `z2ui5_cl_utk_pop_range` |
| `z2ui5_cl_sel_var_pop_read` (range-filter) | `z2ui5_cl_utk_var_pop_read` |
| `z2ui5_cl_sel_var_pop_save` (range-filter) | `z2ui5_cl_utk_var_pop_save` |
| `z2ui5_cl_sel_var_db` (range-filter) | `z2ui5_cl_utk_var_db` |
| `z2ui5_cl_sel_context` (range-filter) | `z2ui5_cl_utk_util_context` |
| `z2ui5_cx_sel_error` (range-filter) | `z2ui5_cx_utk_util_error` |
| `z2ui5_cl_sel_sample_01` (range-filter) | `z2ui5_cl_utk_app_smp_51` |
| `z2ui5_cl_sel_sample_02` (range-filter) | `z2ui5_cl_utk_app_smp_52` |
| `z2ui5_t_13` (range-filter) | `z2ui5_utk1` (CONTROL `VARIANT`) |
| `z2ui5_cl_popup_get_range` (popups) | `z2ui5_cl_utk_pop_range` |
| `z2ui5_cl_popup_get_ranges` (popups) | `z2ui5_cl_utk_pop_filter` |
| `z2ui5_cl_layo_auth` | `z2ui5_cl_utk_layo_auth` |
| `z2ui5_cl_layo_xml_builder` | `z2ui5_cl_utk_layo_builder` |
| `z2ui5_cl_layo_manager` | `z2ui5_cl_utk_layo_manager` |
| `z2ui5_cl_layo_pop` | `z2ui5_cl_utk_layo_pop` |
| `z2ui5_cl_layo_pop_w_sel` | `z2ui5_cl_utk_layo_pop_sel` |
| `z2ui5_cl_layo_sample_01` | `z2ui5_cl_utk_app_smp_41` |
| `z2ui5_cl_layo_sample_02` | `z2ui5_cl_utk_app_smp_42` |
| `z2ui5_cl_layo_sample_03` | `z2ui5_cl_utk_app_smp_43` |
| `z2ui5_cl_layo_sample_04` | `z2ui5_cl_utk_app_smp_44` |
| `z2ui5_cl_layo_sample_05` | `z2ui5_cl_utk_app_smp_45` |
| `z2ui5_cl_layo_sample_06` | `z2ui5_cl_utk_app_smp_46` |
| `z2ui5_cl_layo_sample_07` | `z2ui5_cl_utk_app_smp_47` |
| `z2ui5_cl_layo_xml_tree` | `z2ui5_cl_utk_layo_tree` |
| `z2ui5_cl_popup_calculator` | `z2ui5_cl_utk_pop_calc` |
| `z2ui5_cl_popup_to_confirm` | `z2ui5_cl_utk_pop_confirm` |
| `z2ui5_cl_popup_data` | `z2ui5_cl_utk_pop_data` |
| `z2ui5_cl_popup_to_decide` | `z2ui5_cl_utk_pop_decide` |
| `z2ui5_cl_popup_demo_out` | `z2ui5_cl_utk_pop_demo_out` |
| `z2ui5_cl_popup_dtel_srch` | `z2ui5_cl_utk_pop_dtelsrch` |
| `z2ui5_cl_popup_error` | `z2ui5_cl_utk_pop_error` |
| `z2ui5_cl_popup_file_dl` | `z2ui5_cl_utk_pop_file_dl` |
| `z2ui5_cl_popup_file_ul` | `z2ui5_cl_utk_pop_file_ul` |
| `z2ui5_cl_popup_html` | `z2ui5_cl_utk_pop_html` |
| `z2ui5_cl_popup_image_edit` | `z2ui5_cl_utk_pop_img_edit` |
| `z2ui5_cl_popup_to_inform` | `z2ui5_cl_utk_pop_inform` |
| `z2ui5_cl_popup_input_val` | `z2ui5_cl_utk_pop_input` |
| `z2ui5_cl_popup_js_loader` | - (removed: abap2UI5 has no path for raw JavaScript - ship frontend code as a custom control) |
| `z2ui5_cl_popup_messages` | `z2ui5_cl_utk_pop_messages` |
| `z2ui5_cl_popup_msg_search` | `z2ui5_cl_utk_pop_msg_srch` |
| `z2ui5_cl_popup_pdf` | `z2ui5_cl_utk_pop_pdf` |
| `z2ui5_cl_popup_msgpopover` | `z2ui5_cl_utk_pop_popover` |
| `z2ui5_cl_popup_to_select` | `z2ui5_cl_utk_pop_select` |
| `z2ui5_cl_popup_shlp` | `z2ui5_cl_utk_pop_shlp` |
| `z2ui5_cl_popup_show_tr` | `z2ui5_cl_utk_pop_show_tr` |
| `z2ui5_cl_popup_sample_01` | `z2ui5_cl_utk_app_smp_01` |
| `z2ui5_cl_popup_sample_02` | `z2ui5_cl_utk_app_smp_02` |
| `z2ui5_cl_popup_sample_03` | `z2ui5_cl_utk_app_smp_03` |
| `z2ui5_cl_popup_sample_04` | `z2ui5_cl_utk_app_smp_04` |
| `z2ui5_cl_popup_sample_05` | `z2ui5_cl_utk_app_smp_05` |
| `z2ui5_cl_popup_sample_06` | `z2ui5_cl_utk_app_smp_06` |
| `z2ui5_cl_popup_sample_07` | `z2ui5_cl_utk_app_smp_07` |
| `z2ui5_cl_popup_sample_08` | `z2ui5_cl_utk_app_smp_08` |
| `z2ui5_cl_popup_sample_09` | `z2ui5_cl_utk_app_smp_09` |
| `z2ui5_cl_popup_sample_10` | `z2ui5_cl_utk_app_smp_10` |
| `z2ui5_cl_popup_sample_11` | `z2ui5_cl_utk_app_smp_11` |
| `z2ui5_cl_popup_sample_12` | `z2ui5_cl_utk_app_smp_12` |
| `z2ui5_cl_popup_sample_13` | `z2ui5_cl_utk_app_smp_13` |
| `z2ui5_cl_popup_sample_15` | `z2ui5_cl_utk_app_smp_15` |
| `z2ui5_cl_popup_sample_16` | `z2ui5_cl_utk_app_smp_16` |
| `z2ui5_cl_popup_sample_17` | `z2ui5_cl_utk_app_smp_17` |
| `z2ui5_cl_popup_sample_18` | `z2ui5_cl_utk_app_smp_18` |
| `z2ui5_cl_utk_app_smp_19` | Attachments in a store of the app - the hook `z2ui5_if_utk_pop_store`, here the key/value store, so it runs on ABAP Cloud too (`z2ui5_cl_utk_pop_attach`, `i_store_class`, `i_file_type`) |
| `z2ui5_cl_popup_sample_20` | `z2ui5_cl_utk_app_smp_20` |
| `z2ui5_cl_utk_app_smp_21` | The factory parameters that change what a popup shows: `factory_data_loss( )`, a decision without Cancel, several files of chosen types, a growing table, a sorted list, list boxes and a read-only field, an editable text with its assistance (`z2ui5_if_utk_pop_chat`), dates without intervals, an HTML mail with an attachment, printers of the app's choice, the message search preset, a download with a name and a type |
| `z2ui5_cl_popup_sample_21` | - (no successor) |
| `z2ui5_cl_popup_sample_22` | `z2ui5_cl_utk_app_smp_22` |
| `z2ui5_cl_popup_sample_23` | `z2ui5_cl_utk_app_smp_23` |
| `z2ui5_cl_popup_sample_24` | `z2ui5_cl_utk_app_smp_24` |
| `z2ui5_cl_popup_sample_25` | `z2ui5_cl_utk_app_smp_25` |
| `z2ui5_cl_popup_table` | `z2ui5_cl_utk_pop_table` |
| `z2ui5_cl_popup_textedit` | `z2ui5_cl_utk_pop_textedit` |
| `z2ui5_cl_popup_value_help` | `z2ui5_cl_utk_pop_val_help` |
| `z2ui5_cl_popup_get_values` | `z2ui5_cl_utk_pop_values` |
| `z2ui5_cl_layo_context` | `z2ui5_cl_utk_util_context` |
| `z2ui5_cl_popup_context` | `z2ui5_cl_utk_util_context` |
| `z2ui5_cx_layo_error` | `z2ui5_cx_utk_util_error` |
| `z2ui5_cx_popup_error` | `z2ui5_cx_utk_util_error` |
| `z2ui5_if_layo_auth` | `z2ui5_if_utk_layo_auth` |
| `z2ui5_if_popup_embed` | - (the attributes `mo_parent_view`, `mv_view_display` of the two searches) |
| `z2ui5_if_popup_result` | - (`check_confirmed( )`, `value( )`, `value_string( )` of every popup) |
| `z2ui5_t_11` | `z2ui5_utk1` |
| `z2ui5_t_12` | `z2ui5_utk1-data` (the columns of a layout, lines of `z2ui5_cl_utk_layo_db=>ty_s_position`) |
| `z2ui5_xml_s_button` | `z2ui5_cl_utk_layo_builder=>ty_s_cell_button` |
| `z2ui5_xml_s_generictag` | `z2ui5_cl_utk_layo_builder=>ty_s_cell_generictag` |
| `z2ui5_xml_s_icon` | `z2ui5_cl_utk_layo_builder=>ty_s_cell_icon` |
| `z2ui5_xml_s_input` | `z2ui5_cl_utk_layo_builder=>ty_s_cell_input` |
| `z2ui5_xml_s_progressind` | `z2ui5_cl_utk_layo_builder=>ty_s_cell_progressind` |
| `z2ui5_xml_s_radialchart` | `z2ui5_cl_utk_layo_builder=>ty_s_cell_radialchart` |
| `z2ui5_xml_s_statusind` | `z2ui5_cl_utk_layo_builder=>ty_s_cell_statusind` |
| `z2ui5_xml_s_switch` | `z2ui5_cl_utk_layo_builder=>ty_s_cell_switch` |

### Parallel installation (namespace rename)

To run a second copy next to the original in the same system, rename it the
way abap2UI5 itself is renamed: run the workflow **build-rename** (Actions →
build-rename → Run workflow) with the name your abap2UI5 installation was
renamed to - e.g. `ZMYUI5` or `/CA2UI5/`. It pushes the branch
`rename_<name>`, in which every object and every reference to abap2UI5
carries that name; pull it with abapGit.

## Popups

Call a popup with `nav_app_call( )` and react to the event it raises when it
closes:

```abap
METHOD z2ui5_if_app~main.

  IF client->check_on_event( `DELETE` ).
    client->nav_app_call( z2ui5_cl_utk_pop_confirm=>factory(
        i_question_text = `Delete the entry?`
        i_event_confirm = `DELETE_CONFIRMED`
        i_event_cancel  = `DELETE_CANCELED` ) ).

  ELSEIF client->check_on_event( `DELETE_CONFIRMED` ).
    client->message_box_display( `Entry deleted` ).

  ELSEIF client->check_on_event( `DELETE_CANCELED` ).
    client->message_box_display( `Nothing changed` ).

  ENDIF.

ENDMETHOD.
```

### Reading the result

Every popup has the same three methods, `check_confirmed( )`, `value( )`
and `value_string( )`, so the result is read the same way whichever popup
you called - cast to its class. When control comes back to your app:

```abap
" open
client->nav_app_call( z2ui5_cl_utk_pop_input=>factory( `Enter a name` ) ).

" back in your app - check_on_nav_back( ) is true only on the roundtrip on
" which the popup has left, so get_app_prev( ) is the popup there
IF client->check_on_nav_back( ).
  DATA(popup) = CAST z2ui5_cl_utk_pop_input( client->get_app_prev( ) ).
  IF popup->check_confirmed( ) = abap_true.
    DATA(name) = popup->value_string( ).
    " a table or structure: CAST to the type the popup documents
    " DATA(range) = CAST z2ui5_cl_utk_util_context=>ty_t_range( popup->value( ) ).
    " LOOP AT range->* INTO DATA(row). ...
  ENDIF.
ENDIF.

IF client->check_on_navigated( ).
  " show the view - on the first start, on a restore and after the popup
ENDIF.
```

An app that opens several popups tells their returns apart by a tag:
``client->nav_app_call( app = <popup> tag = `PICK_UNIT` )``, and back in the
app `CASE client->get_nav_tag( ).` (samples 01, 07 and 20).

- `check_confirmed( )` - `abap_true` when the user confirmed (OK, Save, a
  chosen row, an option, a transport), `abap_false` when the popup was
  cancelled or closed without a choice. A popup that only shows something
  has nothing to decline and always returns `abap_true`.
- `value( )` - a reference to the popup's value (`REF TO data`); unbound for
  a popup without one. CAST it to the type the popup documents into a
  variable and dereference that: `DATA(r) = CAST <type>( popup->value( ) ).`
  then `r->*` (`->*` directly behind a call is refused below 7.56).
- `value_string( )` - the value as text for a popup with a single value;
  empty when the value is a table or a structure.

| Popup | `check_confirmed( )` is `abap_true` when | `value( )` references | `value_string( )` |
|---|---|---|---|
| `z2ui5_cl_utk_pop_confirm` (also `factory_data_loss( )`: the warning before unsaved changes are dropped) | OK / Discard | - (unbound) | empty |
| `z2ui5_cl_utk_pop_decide` | an option was pressed (not Cancel) | `string`, the number of the option | the number, `1` for the first |
| `z2ui5_cl_utk_pop_inform` | always (only informs) | - | empty |
| `z2ui5_cl_utk_pop_select` (the first 100 hits, the search on the server) | Confirm | the chosen row (`LIKE LINE OF` your table); with `i_multiselect` the chosen rows (`LIKE` your table) | single select: the line of a table of elementary lines, else the first component of the row; empty with `i_multiselect` |
| `z2ui5_cl_utk_pop_input` | OK or Enter | `string`, the value entered | the value |
| `z2ui5_cl_utk_pop_textedit` (with `i_ai_config` or `i_answer_class`: Improve, Shorten, Translate, Undo) | OK | `string`, the text | the text |
| `z2ui5_cl_utk_pop_values` | OK | `z2ui5_cl_utk_pop_values=>ty_t_field`, the fields with their values | empty (`result_value( )` reads one field) |
| `z2ui5_cl_utk_pop_val_help` | a row was chosen | `string`, the value of field `i_fname` of the row | the value |
| `z2ui5_cl_utk_pop_shlp` | a row was chosen | `string`, the value of search-help parameter `i_fname` of the row | the value |
| `z2ui5_cl_utk_pop_show_tr` (`i_rows`, `i_title`, the events, every text) | a transport request was selected, or No Transport | `z2ui5_cl_utk_util_context=>ty_s_transport` (`locl` = `abap_true` for No Transport) | the transport request, empty for No Transport |
| `z2ui5_cl_utk_pop_calc` | OK | `decfloat34`, the number | the number |
| `z2ui5_cl_utk_pop_dtelsrch` | a data element was chosen | `z2ui5_cl_utk_pop_dtelsrch=>ty_s_result`, the data element and its texts | the data element |
| `z2ui5_cl_utk_pop_msg_srch` | a message was chosen | `z2ui5_cl_utk_pop_msg_srch=>ty_s_result`, message class, number and text | empty |
| `z2ui5_cl_utk_pop_file_ul` (`i_filter` takes a SAP GUI file filter, the events) | OK with a file | `z2ui5_cl_utk_pop_file_ul=>ty_s_result`, the files with name and bytes | the last file as UTF-8 text |
| `z2ui5_cl_utk_pop_import` (`messages( )` has the messages, `result( )` the counts) | Import with at least one row taken | the rows imported, a standard table of the line type of your table | empty |
| `z2ui5_cl_utk_pop_export` (`result( )` has the rows and the columns) | Export, the file was handed to the browser | - | the name of the file |
| `z2ui5_cl_utk_pop_file_dl` | the file was downloaded | - | empty |
| `z2ui5_cl_utk_pop_attach` | a file was uploaded or deleted | `z2ui5_cl_utk_util_context=>ty_t_gos`, the attachments as last read | empty |
| `z2ui5_cl_utk_pop_log` | always (only shows) | `z2ui5_cl_utk_util_context=>ty_t_msg`, the messages of the log | empty |
| `z2ui5_cl_utk_pop_mail` | the mail was handed over to the mail system | `z2ui5_cl_utk_pop_mail=>ty_s_mail`, what was sent | the recipients |
| `z2ui5_cl_utk_pop_job` (on ABAP Cloud an application job of `i_template`; `history_read( )` lists the jobs it scheduled) | the job was scheduled | `z2ui5_cl_utk_util_context=>ty_s_job`, its name and count | the job name |
| `z2ui5_cl_utk_pop_month` | OK with a month | `string`, the month as YYYYMM | the month as YYYYMM |
| `z2ui5_cl_utk_pop_print` | Print with a device of the list | `z2ui5_cl_utk_pop_print=>ty_s_result`, device, copies, immediately, delete after output, spool title | the device's short name |
| `z2ui5_cl_utk_pop_chat` | at least one answer came | `z2ui5_cl_utk_util_ai=>ty_t_message`, the conversation | the last answer |
| `z2ui5_cl_utk_pop_img_edit` | Save | `string`, the image as data URL | the data URL |
| `z2ui5_cl_utk_pop_pdf` | OK | - | empty |
| `z2ui5_cl_utk_pop_table` | OK | the row reference of `result( )` | empty |
| `z2ui5_cl_utk_pop_data` | always (only shows) | the data shown | empty |
| `z2ui5_cl_utk_pop_demo_out`, `_html`, `_error` | always (only shows) | - | empty |
| `z2ui5_cl_utk_pop_messages`, `_popover` | always (only shows) | the messages shown (`ty_t_msg` of the class) | empty |

`value( )` references the popup's own attribute, not a copy. Copy the value
(`DATA(r) = CAST <type>( popup->value( ) ).` then `my_field = r->*.`); do not
keep the reference in an attribute of your app - a `REF TO data` attribute
that is not PUBLIC fails to serialize into the draft on a system
(CX_REFERENCE_NOT_SERIALIZABLE), although the transpiled tests pass. The class of
each popup repeats its line of the table above its `check_confirmed( )`. The older ways to read a result -
`result( )`, `ms_result`, `mv_return_value`, `ms_transport` - keep working.

### Import a spreadsheet

`z2ui5_cl_utk_pop_import` brings the rows of an .xlsx or .csv file into an
internal table of yours: the user picks the file (and the sheet of a workbook
with several), the popup maps the columns to the fields by the header row,
converts every cell to the type of its field, shows the rows with their state
and their messages, and hands back the good ones.

```abap
" mt_order - any standard table of a flat structure; only its line type is taken
IF client->check_on_event( `IMPORT` ).
  client->nav_app_call( z2ui5_cl_utk_pop_import=>factory(
      i_tab    = mt_order
      i_fields = VALUE #( ( name = `ID`       label = `Order`         mandatory = abap_true )
                          ( name = `DELIVERY` label = `Delivery date` )
                          ( name = `PRICE` ) ) ) ).

ELSEIF client->check_on_nav_back( ).
  DATA(import) = CAST z2ui5_cl_utk_pop_import( client->get_app_prev( ) ).
  IF import->check_confirmed( ) = abap_true.
    DATA(rows) = import->value( ).
    FIELD-SYMBOLS <rows> LIKE mt_order.
    ASSIGN rows->* TO <rows>.
    INSERT LINES OF <rows> INTO TABLE mt_order.
    DATA(messages) = import->messages( ).   " also of the rows left out
  ENDIF.
ENDIF.
```

* **The target** is `i_tab`. Without `i_fields` every elementary component
  is imported; with it only the fields named, each with a `label`, a
  `mandatory` flag and `aliases` (more header texts that name it).
* **The mapping** goes by the header row, the first row that holds a value:
  a column whose header is the name of a field is that field, then a column
  whose header is its label, one of its aliases or a text of its data
  element. Upper and lower case, blanks and punctuation make no difference
  (`Order-Id` is `ORDER_ID`). The popup shows the mapping and the user
  changes it; a column no field takes is ignored, a mandatory field without
  a column is an error and nothing can be imported.
* **The conversion** never cuts, rounds or guesses silently - a cell that
  does not fit is an error of its row and field:
  dates as `20240315`, `2024-03-15`, `15.03.2024`, `15/03/2024` (or
  `3/15/2024` with `i_date_order` set to MDY), checked against the calendar;
  times as `103000`, `10:30:00`, `10:30`, `9:30 PM`; numbers with a point or
  a comma as the decimal separator, thousands separators and the sign in
  front or behind (`1.234,56`, `1,234.56`, `12-`); flags as `X`, `TRUE`,
  `YES`, `1` or empty, `FALSE`, `NO`, `0`; a character field through the
  conversion exit of its domain (`ALPHA`, `CUNIT`, ...). One separator alone
  is the decimal one, so the text `1,234` of a CSV file is 1.234 - a number
  cell of a workbook has no such question. A mandatory field needs a value
  in every row.
* **Your own check** of a row is a class that implements
  `z2ui5_if_utk_pop_import` - one method, the converted row in, messages out.
  Pass its name as `i_check_class`; a message of type `E` makes the row a bad
  one, a `W` is shown and the row stays good:

  ```abap
  METHOD z2ui5_if_utk_pop_import~check_row.
    DATA order TYPE ty_s_order.
    order = row.
    IF order-quantity <= 0.
      INSERT VALUE #( field = `QUANTITY` text = `The quantity has to be more than 0` ) INTO TABLE result.
    ENDIF.
  ENDMETHOD.
  ```

* **Import** takes the good rows and leaves the bad ones out; with
  `i_all_or_nothing = abap_true` it is offered only while no row has an
  error. The file is read again when Import is pressed, so what comes back
  is what the file and the mapping give, not what the browser showed.
  `result( )` has the counts (`rows_total`, `rows_good`, `rows_bad`) and the
  file name.

The popup neither writes to the database nor checks an authorization - what
is done with the rows is the app's. A CSV file is read as UTF-8, its
separator the one of `;`, `,` and the tab its first line has most of; the
header of a CSV column is shown as the file has it (`Order date`), as that
of a workbook (`z2ui5_cl_utk_util_context=>csv_get_cells( )` reads the
cells) - a column without a header text is none.

Without the popup, for a file the app already has, the same steps are static
methods without a client and without the database:

```abap
DATA(grid) = z2ui5_cl_utk_pop_import=>file_read( content = lv_xstring format = `XLSX` ).
DATA(map)  = z2ui5_cl_utk_pop_import=>map_columns(
                 t_column = grid-t_column
                 t_field  = z2ui5_cl_utk_pop_import=>fields_by_tab( lt_order ) ).
z2ui5_cl_utk_pop_import=>rows_convert( EXPORTING grid      = grid
                                                 t_map     = map
                                       IMPORTING t_message = DATA(messages)
                                                 t_status  = DATA(status)
                                       CHANGING  rows      = lt_order ).
```

### Export to Excel

`z2ui5_cl_utk_pop_export` writes an internal table into an Excel workbook
(.xlsx) and the browser downloads it: the popup shows the columns of the
table, the user picks the ones the file gets, changes their headers, names
the file and the sheet, and chooses a fixed header row and a filter in it.

```abap
IF client->check_on_event( `EXPORT` ).
  client->nav_app_call( z2ui5_cl_utk_pop_export=>factory(
      i_tab        = mt_order
      i_fields     = VALUE #( ( name = `ID`       label = `Order` )
                              ( name = `DELIVERY` label = `Delivery date` )
                              ( name = `PRICE` ) )
      i_file_name  = `orders.xlsx`
      i_sheet_name = `Orders` ) ).

ELSEIF client->check_on_nav_back( ).
  DATA(export) = CAST z2ui5_cl_utk_pop_export( client->get_app_prev( ) ).
  IF export->check_confirmed( ) = abap_true.
    client->message_toast_display( |{ export->result( )-rows } rows exported to { export->value_string( ) }| ).
  ENDIF.
ENDIF.
```

* **The columns** are the elementary components of the line, or the ones
  `i_fields` names, in that order; a column is headed by its `label`, the
  medium text of its data element or its name.
* **The file** is written in the backend with `z2ui5_cl_utk_util_xlsx` -
  no library of the frontend, so it runs on every UI5, OpenUI5 included. A
  number is a number cell, a date a date, a flag a boolean. `.xlsx` is
  added to the file name, and what a file name cannot hold is left out.

Without the popup the same file comes from two static methods:

```abap
DATA(xlsx) = z2ui5_cl_utk_pop_export=>xlsx_by_columns(
                 tab      = mt_order
                 t_column = z2ui5_cl_utk_pop_export=>columns_by_tab( mt_order )
                 sheet    = `Orders` ).
```

### Execute in background

`z2ui5_cl_utk_pop_job` schedules a background job as the current user - at
once or at a date and time, once or repeated. What a job is depends on the
platform, so the popup takes both and uses what the system can run:

```abap
client->nav_app_call( z2ui5_cl_utk_pop_job=>factory(
    i_report   = `ZMY_REPORT`            " Standard ABAP: the report ...
    i_variant  = `DEFAULT`               " ... and its variant
    i_template = `ZMY_JOB_TEMPLATE`      " ABAP Cloud: the job template of an application job
    i_job_text = `Recalculate the stock` " ABAP Cloud: its description
    i_params   = VALUE #( ( name = `P_PLANT` t_range = VALUE #( ( low = `1000` ) ) ) ) ) ).
```

* **Standard ABAP** - the report with its variant (`JOB_OPEN`, `JOB_SUBMIT`,
  `JOB_CLOSE`), once or every hour, day, week or month. `i_template`,
  `i_job_text` and `i_params` are not used.
* **ABAP Cloud** - an application job of the job template
  (`CL_APJ_RT_API`), with the parameter values of `i_params`, once or every
  day or week; the popup does not offer hours and months there, because an
  application job cannot repeat in them. `i_report` and `i_variant` are not
  used, the framework names the job. Without `i_template` the popup says
  that nothing can be scheduled.
* A job the system refuses - a template that does not exist, a missing
  authorization - is shown with the text of the system, and the popup stays.

All of it goes through `z2ui5_cl_utk_util_context=>job_submit`; the result is
`z2ui5_cl_utk_util_context=>ty_s_job`, the job name and count that
`job_get_status`, `job_status_is_final`, `job_cancel` and
`job_get_runtime_info` take.

ABAP Cloud has no API that lists jobs. The popup therefore remembers every
job it schedules, per user and on either platform, in the key/value store
(`z2ui5_utk4`) - the newest `cv_history_max` (200). Every job is a row of
its own (the job name and count in HANDLE2 / HANDLE3 under the handle
`UTK_POP_JOB_HISTORY`), so two jobs a user schedules at the same time are
both remembered; a list an earlier version kept in one row becomes rows
with the next job scheduled or dropped:

```abap
LOOP AT z2ui5_cl_utk_pop_job=>history_read( ) INTO DATA(job).   " the current user's, newest first
  DATA(status) = z2ui5_cl_utk_util_context=>job_get_status( jobname  = job-jobname
                                                             jobcount = job-jobcount ).
ENDLOOP.

" cancel the job, then forget it - history_drop( ) alone leaves the job as it is
z2ui5_cl_utk_util_context=>job_cancel( jobname = job-jobname jobcount = job-jobcount ).
z2ui5_cl_utk_pop_job=>history_drop( jobname = job-jobname jobcount = job-jobcount ).
```

An entry holds `jobname`, `jobcount`, `template` or `report`, `job_text`,
`uname`, `scheduled_at` (UTC) and `period`. A job stays in the list when it
has finished; a job scheduled another way - the Application Jobs app, SM36 -
is not in it. Remembering a job commits (`COMMIT WORK`), which an application
job needs anyway to start.

### Message popover

`z2ui5_cl_utk_pop_popover` shows messages in a `sap.m.MessagePopover` next to
a control of your view - with a filter and a count per message type. It takes
what `z2ui5_cl_utk_pop_messages` takes: BAPIRET2 tables, `sy`, exceptions, T100,
string tables. Pass the id of the control it opens by; closing it (a click
outside, Esc) returns to your app, with `i_event_close` when given:

```abap
" a Button with id="btnMessages" in your view raises SHOW_MESSAGES
IF client->check_on_event( `SHOW_MESSAGES` ).
  client->nav_app_call( z2ui5_cl_utk_pop_popover=>factory( i_messages    = lt_bapiret
                                                            i_open_by_id  = `btnMessages`
                                                            i_event_close = `MESSAGES_CLOSED` ) ).
ENDIF.
```

To keep the popover in your own view instead - toggled from a message button
in the footer, say - use the parts: `msg_get_t( )` turns the messages into
the item table you bind (`ty_t_msg`), `count_get( )` gives the count per type
and the worst type with its icon for the button, and `popover_xml( )` builds
the popover over your binding:

```abap
mt_msg = z2ui5_cl_utk_pop_popover=>msg_get_t( lt_bapiret ).
DATA(count) = z2ui5_cl_utk_pop_popover=>count_get( mt_msg ).   " count-error, count-icon, ...

client->popover_display( xml   = z2ui5_cl_utk_pop_popover=>popover_xml(
                                     i_items       = client->_bind( mt_msg )
                                     i_event_close = client->_event( `MESSAGES_CLOSED` ) )
                         by_id = `btnMessages` ).
```

### Embedded mode

The text searches `z2ui5_cl_utk_pop_dtelsrch` and `z2ui5_cl_utk_pop_msg_srch`
also run as a page inside another app - a tab of a view cluster, say -
instead of as a popup, through two public attributes of theirs:

* the host sets `mo_parent_view` - the node its content goes into, normally
  the `sap.m.Page` of its view - before **every** `main( )` and calls `main( )`
  with its own client in every roundtrip (it builds its page anew each time);
* the app appends its content there - search field, language selects, result
  table - and sets `mv_view_display` when the host has to display its view
  again (the first call); the host clears it after reading it;
* embedded, there is no `popup_display( )`, no OK/Cancel, no
  `nav_app_leave( )`, and the rows cannot be selected - there is nothing to
  take them. The search runs on Enter and on a language change (event
  `SEARCH`; a host should not use that event name itself);
* the app handles its first call itself - `check_on_init( )` belongs to the
  host.

```abap
" once: the tab's app
mo_search = z2ui5_cl_utk_pop_dtelsrch=>factory( ).

" in every roundtrip
DATA(page) = view->ele( `Page` ).     " the host's own content first
DATA(embed) = CAST z2ui5_cl_utk_pop_dtelsrch( mo_search ).
embed->mo_parent_view = page.
embed->z2ui5_if_app~main( client ).
IF embed->mv_view_display = abap_true.
  CLEAR embed->mv_view_display.
  client->view_display( view->stringify( ) ).
ENDIF.
```

Without `mo_parent_view` both are the popups they always were - the same view,
byte for byte. The instance must be reachable from the host's attributes
(public, e.g. `DATA mo_search TYPE REF TO object`), so that the bindings of
the search reach it.

## Layouts

Create a layout manager for your data, let `z2ui5_cl_utk_layo_builder` render
it into your view and pass the events on to `z2ui5_cl_utk_layo_pop` - it opens the
layout popup when the user presses the settings button:

```abap
" DATA mt_table  TYPE ty_t_table.                    " your rows
" DATA mo_layout TYPE REF TO z2ui5_cl_utk_layo_manager.

METHOD z2ui5_if_app~main.

  IF client->check_on_init( ).
    mo_layout = z2ui5_cl_utk_layo_manager=>factory( control  = z2ui5_cl_utk_layo_manager=>m_table
                                                data     = REF #( mt_table )
                                                handle01 = `ZCL_MY_APP` ).
    render( client ).

  ELSEIF client->check_on_navigated( ).
    " back from the layout popup - take over the chosen layout (on any other
    " navigation, e.g. a restored draft, take_over( ) does nothing)
    z2ui5_cl_utk_layo_pop=>take_over( client = client layout = mo_layout ).
    render( client ).

  ELSE.
    z2ui5_cl_utk_layo_pop=>on_event_layout( client = client
                                        layout = mo_layout ).
  ENDIF.

ENDMETHOD.

METHOD render.
  " view = z2ui5_cl_ui5_view_builder=>factory( ) ... page = view->...->ele( `Page` )
  z2ui5_cl_utk_layo_builder=>xml_build_table( i_data   = REF #( mt_table )
                                              i_xml    = page
                                              i_client = client
                                              i_layout = mo_layout ).
  client->view_display( view->stringify( ) ).
ENDMETHOD.
```

- `control` is `z2ui5_cl_utk_layo_manager=>m_table` for a table; for a form, use
  `z2ui5_cl_utk_layo_manager=>ui_simpleform`, pass a structure and render it with
  `z2ui5_cl_utk_layo_builder=>xml_build_simple_form( )`.
- `handle01` to `handle04` are the keys the variants are saved under - e.g.
  the app class and the table name.
- `z2ui5_cl_utk_layo_pop=>take_over( )` copies the layout back from the popup
  when it is the layout passed (same control and handles), so an app with a
  form and a table layout calls it for both. It returns `abap_true` when the
  view has to be rendered again: the popup changed what the view is built
  from (subcolumns), or the roundtrip is no return from the popup at all (a
  restored draft); otherwise the changed model alone shows the change
  (samples 42 to 45).

The samples below are complete apps, `z2ui5_cl_utk_app_smp_43` is the table
above with the namespaces of the view.

### The table after a roundtrip

The layout keeps a data reference to your table (`factory( data = REF #( mt_table ) )`).
Between two roundtrips abap2UI5 serializes the app into its draft, and a data
reference comes back pointing at a **copy** of the table, not at your
attribute. Hand the table over again in every roundtrip before the layout
works on it - pass it to `sort( )`, `set_selkz( )` and `data_conversion( )`,
or call `set_data( )` once:

```abap
mo_layout->sort( data = REF #( mt_table ) ).
```

### Conversion exits

`data_conversion( output = abap_true )` runs the conversion exits of the
columns over the data for the screen, `data_conversion( output = abap_false )`
back - two calls of a function module per cell and roundtrip. Two of them the
browser does itself: `z2ui5_cl_utk_layo_builder` binds a column with the
conversion exit ALPHA on a CHAR type, and a NUMC column with ALPHA, with the
UI5 type `sap.ui.model.odata.type.String` and `isDigitSequence` -
`000000004711` is shown as `4711`, a value with letters as it is. The data
stays internal:

- NUMC columns are never converted in ABAP - there is no conversion routine
  for them, the view formats them.
- ALPHA columns of CHAR type are still converted by `data_conversion( )`,
  unless the app says that its view formats them - set it once after
  `factory( )`:

  ```abap
  mo_layout->mv_alpha_in_browser = abap_true.
  ```

  Not for an editable ALPHA column: the type refuses a letter in an input,
  so such a column needs the conversion in ABAP.
- Every other exit (`CUNIT`, `MATN1`, ...) is converted by
  `data_conversion( )` as before, and a column whose conversion the user
  switched off in the layout popup is shown as it is.

A view of its own gets the same with `z2ui5_cl_utk_layo_manager=>digit_type( )`
(is the column one of them), `digit_type_binding( )` (its binding) and
`digit_type_require( )` (the `core:require` of the type on the control or a
parent - on UI5 1.71 a type named in a binding is resolved only when its
module is loaded already).

### Table options - header sort, row colour, cell controls

`xml_build_table( )` takes a few optional parameters on top of the ones
above. Each one is off by default: a call without them renders the table
exactly as before.

```abap
z2ui5_cl_utk_layo_builder=>xml_build_table(
    i_data             = REF #( mt_table )
    i_xml              = page
    i_client           = client
    i_layout           = mo_layout
    i_col_sort         = abap_true                " sort by a click on a column header
    i_row_color        = `CELL_COLOR-COLOR`       " data-color on every row
    i_sub_col_controls = abap_true                " controls as subcolumns, stacked in a VBox
    i_t_cell_control   = VALUE #(                 " rollnames of the app -> cell control
        ( rollname = `ZMY_S_TRAFFIC_LIGHT` control = z2ui5_cl_utk_layo_builder=>cs_cell_control-icon )
        ( rollname = `ZMY_*_TOGGLE`        control = z2ui5_cl_utk_layo_builder=>cs_cell_control-switch ) ) ).
```

- **Sorting by the column header** - `i_col_sort = abap_true` makes the
  header of every column a link. A click sorts the table by that column
  through the layout - none, ascending, descending, none again; the column
  clicked last is the only sorted one - and the column shows the order with
  the standard sort icon of `sap.m.Column` (`sortIndicator`, UI5 1.61),
  bound to the layout, so no new view is needed. The event is
  `z2ui5_cl_utk_layo_builder=>cv_event_column_sort`; `on_event_layout( )`
  handles it when it gets the table:

  ```abap
  z2ui5_cl_utk_layo_pop=>on_event_layout( client = client
                                      layout = mo_layout
                                      data   = REF #( mt_table ) ).
  ```

  or, next to other handling, `z2ui5_cl_utk_layo_builder=>on_event_column_sort( )`
  with the same parameters (`abap_true` when it was the event). The sort
  order is saved with the layout like one chosen in the popup. The links
  look like links; `i_col_sort_class` puts a style class of the app on them
  for an app that styles them itself. No CSS comes with the table.
- **Buttons of the app in the toolbar** - `i_t_toolbar_button` puts buttons
  of the app into the header toolbar, before the settings button: each field
  of `ty_s_toolbar_button` (`text`, `icon`, `tooltip`, `type`, `enabled`,
  `visible`, `press`) is the value of that property of `sap.m.Button`, a
  binding as well; `press` is `client->_event( )` of the app.
- **Press on a row** - `i_col_type = `Navigation`` (or `Active`) makes the
  rows pressable; the press raises `ROW_SELECT` with the field
  `i_col_bind_to` of the row as its argument, and the fields of
  `i_t_col_bind_to` as the second, third, ... argument - for a row that one
  field does not name (a document and its year). The app handles
  `ROW_SELECT` before it hands the other events to
  `z2ui5_cl_utk_layo_pop=>on_event_layout( )`.
- **Columns that pop in** - `min_screen_width` in an entry of the app's
  `t_column` (`Phone`, `Tablet`, `Desktop` or a CSS size) moves the column
  into the row below that screen width (`minScreenWidth` with
  `demandPopin` of `sap.m.Column`) instead of squeezing the table. It is
  the app's in every layout, a saved one as well - the user does not choose
  it and a layout does not save it.
- **Fixed columns** - `fixed = abap_true` in an entry of the app's
  `t_column` keeps the column visible and in its place: the layout popup
  shows its switch and its sequence disabled and puts it back where it was
  when the user moves the other columns around it. Like `min_screen_width`
  it is the app's in every layout and is not saved with one.

### The layout popup

The popup offers more than its standard on request - each option is off by
default, so the popup looks as before until the app switches it on, once
after `factory( )`:

```abap
mo_layout->ms_popup-move  = abap_true.   " move columns by buttons and drag and drop
mo_layout->ms_popup-reset = abap_true.   " a button Reset on the Edit tab
mo_layout->ms_popup-texts = z2ui5_cl_utk_layo_pop=>texts_by_language( sy-langu ).
```

- **Moving columns** - `move` puts two buttons beside the sequence of every
  column on the Edit tab, up and down, and lets the user drag a row to its
  place (`DragDropInfo` of `sap.ui.core.dnd`, UI5 1.56, no JavaScript of
  its own). A moved column changes the sequence of every column into its
  place; typing a sequence works as before. A fixed column is neither moved
  nor passed.
- **Reset to the default** - `reset` adds a button Reset to the Edit tab.
  After a question it deletes the user's own layout - the one shown when it
  is his, and his default layouts of the screen format, never a shared one
  or another user's; `z2ui5_if_utk_layo_auth` decides as for a delete on the
  Delete tab - and loads the default layout:
  `z2ui5_cl_utk_layo_manager->default_layout( )`, the shared default (or the
  first shared layout) of the control and handles, or without one the
  columns as the app defines them in `factory( )`.
- **Texts** - every text of the popup (titles, columns, buttons, messages)
  is a field of `texts` (`z2ui5_cl_utk_layo_manager=>ty_s_pop_texts`).
  `z2ui5_cl_utk_layo_pop=>default_texts( )` has the English ones the popup
  always showed, `texts_by_language( )` the German ones for `D` / `DE`; an
  app sets its own, and a text it leaves empty is the English one. A popup
  opened by the app itself takes them in `z2ui5_cl_utk_layo_pop=>factory(
  texts = ... )` as well.
- **Widths** - the width of a column takes `rem`, `em`, `px` or `%` as typed
  (`120px`, `25%`); a bare number is `rem` as before.
- **Without toolbar** - `i_toolbar = abap_false` leaves the header toolbar
  out: no layout settings button, no search field (`i_search_value` is
  ignored), and `i_headertext` becomes the `headerText` of the table instead
  of a title in the toolbar. For a table whose layout the user does not
  change, or whose settings button sits somewhere else (e.g. a
  `z2ui5_cl_utk_layo_pop=>render_layout_function( )` of the app's own toolbar).
- **Row colour** - `i_row_color` names the field of the row that carries a
  colour key, relative to the row (`COLOR`, or `CELL_COLOR-COLOR` for a
  component of a structured column). Every row gets it as custom data written
  to the DOM - `<tr data-color="red_1">` - and the app's CSS gives the key
  its colour, e.g. `tr[data-color="red_1"] > td { background-color: #FFEAF4; }`.
  The field has to be a string (`writeToDom` writes nothing else).
- **Cell controls** - a column whose rollname (its data element, or for a
  structured column the name of its type) ends like one of the types
  `z2ui5_cl_utk_layo_builder=>ty_s_cell_*` below is drawn as that control
  instead of text. The cells bind the components of the row; a component
  the type does not have is left out, so an app's own type may carry fewer
  of them:

  | Type | Control | Components |
  |---|---|---|
  | `ty_s_cell_icon` | `sap.ui.core.Icon` | `SRC`, `ICON_SIZE` (or `SIZE`), and `COLOR`, `PRESS`, `PRESS_VALUE` when the type has them |
  | `ty_s_cell_generictag` | `sap.m.GenericTag` | `TEXT`, `DESIGN`, `STATUS` |
  | `ty_s_cell_progressind` | `sap.m.ProgressIndicator` | `PERCENTVALUE`, `DISPLAYVALUE`, `SHOWVALUE`, `STATE` |
  | `ty_s_cell_radialchart` | `sap.suite.ui.microchart.RadialMicroChart` | `RADIALMICROCHART_SIZE` (or `SIZE`), `PERCENTAGE`, `VALUECOLOR`, `HIDEONNODATA` |
  | `ty_s_cell_statusind` | `sap.suite.ui.commons.statusindicator.StatusIndicator` | `CLASS`, `STATUSINDICATOR_SIZE` (or `SIZE`), `VALUE`, `FILLCOLOR_GOOD` / `_CRITICAL` / `_ERROR`, `SHAPEID` |
  | `ty_s_cell_switch` | `sap.m.Switch` | `STATE`, `CUSTOMTEXTON`, `CUSTOMTEXTOFF`, `ENABLED`, `TYPE`, `CHANGE` / `CHANGE_VALUE` |
  | `ty_s_cell_input` | `sap.m.Input` | `VALUE`, `PLACEHOLDER`, `ENABLED`, `EDITABLE`, `VISIBLE` |
  | `ty_s_cell_button` | `sap.m.Button` | `TEXT`, `ICON`, `TYPE`, `PRESS` / `PRESS_VALUE`, and `ENABLED`, `VISIBLE` when an app's own type has them (a button per row that only some rows show) |
  | an app's own `*_CELL_BUTTONS` | several `sap.m.Button` in an `HBox` | one button per component that is a structure of the button components above, in their order, each with its own `PRESS` / `PRESS_VALUE` - several actions in one cell; the `HBox` follows the `halign` of the column (`End`, `Center`), and the column has no sort link |

  `PRESS` / `CHANGE` hold the **name of the event** of the row and
  `PRESS_VALUE` / `CHANGE_VALUE` its argument - the click sends
  `get_event( ) = <PRESS>` and `get_event_arg( ) = <PRESS_VALUE>`. A
  button `TYPE` such as `Critical` or `Success` needs UI5 1.73; on 1.71 the
  value is rejected and the view fails to render. An empty `TYPE` renders
  `Default`. An `Input` cell is bound to the row, so what
  the user types travels back with the table.
- **Cell controls of the app** - the controls are found by the rollname
  pattern `*_CELL_ICON`, `*_CELL_SWITCH`, ... - so an app's own type
  `ty_s_my_cell_icon` matches too - and by the pattern of the former DDIC
  structures `*_UTK_S_ICON`, ... (any namespace; layouts saved with them
  still hold that rollname). An app with
  types of other names maps them in `i_t_cell_control`: `rollname` is a
  pattern (`CP`), `control` one of `z2ui5_cl_utk_layo_builder=>cs_cell_control`
  (`cs_cell_control-text` draws a matching column as text). The app's
  entries are checked first.
- **Several controls in one cell** - `i_sub_col_controls = abap_true`: a
  subcolumn (chosen in the layout popup) that is a cell control is drawn as
  that control below the value of the column, and a control column shows its
  text subcolumns below the control; a cell with more than one control
  stacks them in a `VBox`. Without it a control column shows the control
  only, and every subcolumn is text.
- `i_sel_event` - the event of `selectionChange`, `SELECTION_CHANGE` when it
  is empty.

### Any view - the generic mode

For a view that is neither a table nor a form, the generic mode personalizes
the controls of the view itself: the user hides them, moves them inside the
aggregation they sit in (the buttons of a toolbar, the inputs of a box) and
renames them. Register the controls by their `id`, build the view as usual
and pass the finished XML through `xml_apply_layout( )`:

```abap
" in check_on_init( ) - once
mo_layout = z2ui5_cl_utk_layo_manager=>factory_generic( handle01 = `ZCL_MY_APP`
                                                    handle02 = `MAIN_VIEW` ).
mo_layout->register( id = `inpName` label = `Name` ).
mo_layout->register( id = `btnSave` label = `Save` ).
mo_layout->register( id = `lstNotes` label = `Notes` label_attr = `headerText` ).

" in the view - the settings button, then the layout applied to the XML
z2ui5_cl_utk_layo_pop=>render_layout_function( xml    = header
                                           client = client
                                           layout = mo_layout ).
...
client->view_display( z2ui5_cl_utk_layo_builder=>xml_apply_layout( i_xml    = view->stringify( )
                                                                     i_layout = mo_layout ) ).
```

- A hidden control gets `visible="false"`; a `Label` directly in front of it
  whose `labelFor` names it is hidden, moved and renamed with it.
- Reordering stays inside the parent aggregation: the registered controls
  swap the places they occupy there, every other child keeps its position,
  nothing moves into another container.
- A renamed control gets its text written into `text`, `title`, `header`,
  `headerText`, `label` or `placeholder` - whichever it has - or into the
  attribute named with `label_attr`.
- `register_by_xml( xml = ... prefix = ... )` registers every control of a
  view whose id starts with the prefix, with the label the view carries.
- Navigation back from the popup, events and variants work as for a table
  (`z2ui5_cl_utk_app_smp_46`). The tables and forms of the other modes are
  unchanged and can sit in the same view.

The XML handling is `z2ui5_cl_utk_layo_tree` - no dependency on the framework
or the database, covered by ABAP Unit tests.

### Popup to select rows

`z2ui5_cl_utk_layo_pop_sel` shows any table in a popup to pick rows from, with
the settings button of a layout table: the user chooses, orders and sizes the
columns, sets a sorting and saves the layout - it is offered again the next
time. Single select confirms with the first click, `i_multiselect = abap_true`
shows check boxes and an OK button; a search keeps what was selected before.

```abap
" in an event handler
client->nav_app_call( z2ui5_cl_utk_layo_pop_sel=>factory( i_tab         = mt_tab
                                                        i_title       = `Select Products`
                                                        i_multiselect = abap_true ) ).

" back in check_on_navigated( ) - catch only the cast: on a restored draft
" get_app_prev( ) is the app itself
TRY.
    DATA(result) = CAST z2ui5_cl_utk_layo_pop_sel( client->get_app_prev( ) )->result( ).
    IF result-check_confirmed = abap_true.
      ASSIGN result-table->* TO <selected>.   " a table of the type of mt_tab
    ENDIF.
  CATCH cx_sy_move_cast_error.
ENDTRY.
```

- `result-table` holds the selected rows in the order of `i_tab`,
  `result-row` the first of them; `nav_app_leave( )` hands the same table to
  the calling app as `r_data`, with the event `i_event_confirmed` (or
  `i_event_canceled` on cancel) when given.
- Without `i_handle01` to `i_handle04` the layouts are saved under the name of
  the popup class and the type name of the line of `i_tab`; pass handles to
  keep them apart per app.
- `i_tab` may also be a table of an elementary type (`string_table`), its
  column is `TAB_LINE`.

### Copy layouts

Hand saved layouts on to other handles - for example from one app and
handle to another - with `copy_layouts( )` instead of writing the layout
tables yourself:

```abap
DATA(heads) = z2ui5_cl_utk_layo_manager=>copy_layouts( VALUE #(
    ( guid = ls_head-guid  handle01 = ls_head-handle01  handle02 = ls_head-handle02
      handle03 = `NEW_APP` handle04 = `0002` ) ) ).
```

Every copy gets new guids for head and positions and keeps name, control,
screen format, user and default flag; a copied default demotes the defaults of
its new scope. The copies are checked with `z2ui5_if_utk_layo_auth` like a save in
the popup (`check_auth = abap_false` for an admin tool that checks itself), one
LUW, committed - unless `iv_commit = abap_false`, then the caller commits (see
[Commits](#commits)); `z2ui5_cx_utk_util_error` and nothing written when an
original is missing, a copy is not authorized or the database refuses it.

### Select layouts by ranges

`select_layouts( )` reads the layouts of one exact set of handles, as the
layout popup offers them. A tool that copies or migrates layouts reads them by
ranges with `select_layouts_by_range( )` instead - every parameter is an
optional range (`guid`, `layout`, `control`, `handle01` to `handle04`,
`format`, `uname`), an empty one selects everything:

```abap
DATA handle03 TYPE z2ui5_cl_utk_layo_manager=>ty_r_handle.
DATA handle04 TYPE z2ui5_cl_utk_layo_manager=>ty_r_handle.
handle03 = VALUE #( ( sign = `I` option = `CP` low = `MY_APP*` ) ).
handle04 = VALUE #( ( sign = `I` option = `EQ` low = `LH` ) ).

DATA(heads) = z2ui5_cl_utk_layo_manager=>select_layouts_by_range( handle03   = handle03
                                                              handle04   = handle04
                                                              all_users  = abap_true
                                                              check_auth = abap_false ).

z2ui5_cl_utk_layo_manager=>copy_layouts( t_copy     = VALUE #( FOR h IN heads
                                                           ( guid     = h-guid
                                                             handle01 = h-handle01
                                                             handle02 = h-handle02
                                                             handle03 = `MY_NEW_APP`
                                                             handle04 = `0002` ) )
                                     check_auth = abap_false ).
```

- Without `all_users` it returns the user's own and the shared layouts, as
  the popup does. With `all_users = abap_true` other users' personal layouts
  come too - each of them only when `z2ui5_if_utk_layo_auth` allows the action
  `READ_OTHERS`, which the shipped default does not; `check_auth = abap_false`
  skips the check, for an admin tool that checks itself.
- The heads come as saved, ordered by guid - without the screen format
  fallback and the default demotion of `select_layouts( )`.

## Select-options and selection variants

Select-options for every field of a database table, inline in your page
(condensed from `z2ui5_cl_utk_app_smp_51`):

```abap
" DATA mo_multiselect TYPE REF TO z2ui5_cl_utk_var_filter.

METHOD z2ui5_if_app~main.

  IF client->check_on_init( ).
    mo_multiselect = z2ui5_cl_utk_var_filter=>factory_by_name( val       = `T100`
                                                               s_variant = VALUE #( handle01 = `ZMY_APP` ) ).
    view_display( ).    " calls mo_multiselect->set_output( client = client view = lo_panel )
    RETURN.
  ENDIF.

  " range popups, Clear, Load and Save variant are handled here
  IF mo_multiselect->main( client ).
    RETURN.
  ENDIF.

  " a restored draft or a return from another app: show the view again
  IF client->check_on_navigated( ).
    view_display( ).
    RETURN.
  ENDIF.

  IF client->check_on_event( `GO` ).
    read_data( ).
  ENDIF.

ENDMETHOD.

METHOD read_data.

  " only a field of the table goes into the WHERE clause
  DATA lt_filter LIKE mo_multiselect->ms_result-t_filter.
  DATA(lt_comp) = z2ui5_cl_utk_util_context=>rtti_get_t_attri_by_table_name( `T100` ).
  LOOP AT mo_multiselect->ms_result-t_filter INTO DATA(ls_filter).
    IF line_exists( lt_comp[ name = ls_filter-name ] ).
      INSERT ls_filter INTO TABLE lt_filter.
    ENDIF.
  ENDLOOP.

  DATA(lv_where) = z2ui5_cl_utk_util_context=>filter_get_sql_where( lt_filter ).
  SELECT FROM t100 FIELDS * WHERE (lv_where) INTO TABLE @mt_t100 UP TO 100 ROWS.

ENDMETHOD.
```

The Name column shows a label for each field and the technical name under
it: the text of the field's data element (`factory_by_name`,
`factory_by_data`), or what the app passes - `t_label` of the three factories
(and of `z2ui5_cl_utk_pop_filter`), or `set_labels( )` later; a passed label
replaces the text of the data element, a field without either shows its
technical name. The labels are not part of `ms_result-t_filter`: variants,
the range dialog and the `WHERE` clause keep the technical names
(`z2ui5_cl_utk_app_smp_55` passes labels for a table of its own):

```abap
mo_filter = z2ui5_cl_utk_var_filter=>factory_by_data(
                val     = ls_sel    " jobname TYPE string, user TYPE string
                t_label = VALUE #( ( name = `JOBNAME` label = `Job Name` )
                                   ( name = `USER`    label = `User` ) ) ).
```

`set_output( )` writes one row per field of `ms_result-t_filter` into the
view (the values stay bound to that table). An app that adds or removes
fields of the selection itself calls `set_output( )` - its `view_display( )` -
again. Below the width of a tablet the values move under their row, so a
phone shows the name, Select and Clear in one line.

The select-options are bound to the view, so `ms_result-t_filter` - field
names included - comes back from the browser. Keep only the names that are
fields of your table before they go into the dynamic `WHERE`, as above and as
`z2ui5_cl_utk_app_smp_51` does. `filter_get_sql_where` itself already drops
every name that is not a plain identifier, so a forged name cannot add a
condition or a subquery; but a name that is no column of your table makes the
`SELECT` raise a `CX_SY_DYNAMIC_OSQL_*` exception - a short dump unless you
catch it - and any other column of the table could be filtered on, not only
the ones you offer.

As a filter popup over an internal table (condensed from
`z2ui5_cl_utk_app_smp_52`):

```abap
" on init
mo_variant = z2ui5_cl_utk_pop_filter=>factory_by_data( data        = mt_table
                                                         var_handle1 = `ZMY_APP` ).
" on the Filter button
client->nav_app_call( mo_variant ).

" back in your app - check_on_nav_back( ) is true only on the return from
" the popup; on a restored draft (check_on_navigated( ) alone) show the view
IF client->check_on_nav_back( ).
  DATA(lo_filter) = CAST z2ui5_cl_utk_pop_filter( client->get_app_prev( ) ).
  IF lo_filter->result( )-check_confirmed = abap_true.
    z2ui5_cl_utk_util_context=>filter_itab( EXPORTING filter = lo_filter->result( )-t_filter
                                        CHANGING  val    = mt_table ).
  ENDIF.
ENDIF.
```

| Class | Purpose |
|---|---|
| `z2ui5_cl_utk_var_filter` | select-options for a table name (`factory_by_name`), for data (`factory_by_data`), for a filter (`factory_by_filter`) or for the search fields of a list (`factory_by_fields`: the fields with their labels, the texts in a language, the selection variants under the name of the app); renders into your view with `set_output( )`, handles its events in `main( )`; the Name column shows a label per field (`t_label`, `set_labels( )`, `labels_by_data( )`, `label( )`), the range popup takes it as its title; `factory_by_filter( )` takes the texts of the select-options (`texts`, `default_texts( )`) and of the range popup (`range_texts`); German or English texts by language (`texts_by_language( )` here and in `z2ui5_cl_utk_pop_range`, `set_language( )`); the values of a field read and set by code (`range( )`, `set_value( )`, `is_empty( )`) |
| `z2ui5_cl_utk_pop_filter` | the same as a popup app; returns the filter with `result( )` |
| `z2ui5_cl_utk_pop_range` | the multiple selection of one field - the lines of a range, F4 on a line (`setting-value_help`, the popup leaves with `result( )-f4`), values pasted from the clipboard, a date or time picker, NO INTERVALS, a check of every value against the range; `rows_to_range( )` and its other helpers are public (opened by the two above as well) |
| `z2ui5_cl_utk_var_pop_read`, `z2ui5_cl_utk_var_pop_save` | popups to load (and delete) and save a variant |
| `z2ui5_cl_utk_var_db` | variant persistence in table `z2ui5_utk1` (CONTROL `VARIANT`) |
| `z2ui5_cl_utk_var_store` | the selection variants of an app's selection screen (values by name, dynamic dates, protected and hidden fields) in table `z2ui5_utk1` (CONTROL `VARIANT`, HANDLE04 `SELSCREEN`): shared, protected, one owner each; abap-cloud-gui's report runtime keeps its variants there |
| `z2ui5_cl_utk_util_context` | the helpers: `filter_get_sql_where( )`, `filter_itab( )`, RTTI |

### Selection by key - data sources and their variants

The selection framework selects data by a key alone: a **selection key**
names a **data source** and one of its variants, and what is selected
changes with the variant, not with code - a list, a tile or a job only
knows the key.

- A data source is a class of `z2ui5_if_utk_var_source`: `fields( )` names
  the fields a variant may restrict, `read( )` gets the main filter of the
  variant, its further blocks and `count_only`, and answers with a head
  table, an optional position table and the count.
- Its variants are those of `z2ui5_cl_utk_var_store` under the name of the
  source's class; `z2ui5_cl_utk_var_pop_edit` maintains them - lines of field,
  block, sign, option, low, high or a dynamic date, shared and protected,
  saved, deleted and transported.
- `z2ui5_cl_utk_var_sel` keeps the keys (rows of `z2ui5_utk1`, CONTROL
  `SELECTION`) and runs them: `run( key )` creates the source by the name of
  its class, reads the variant with its dynamic dates resolved and asks the
  source; `run_variant( )` does the same for a source at hand. A caller
  adds a filter at run time (`filter`, a further restriction such as the
  organisational unit - an entry of its own after the variant's, both apply) and
  limits the rows (`max_rows`, handed to the source in its selection).
- `z2ui5_cl_utk_var_pop_keys` maintains the keys: add, change, delete,
  test (the number of rows each key selects), open the variants of a key's
  source, transport a key together with its variant. The variant editor
  also tests the lines as they are.

```abap
" once - a key for a source and its variant (also transportable)
z2ui5_cl_utk_var_sel=>save( VALUE #( key     = `OPEN_ITEMS`
                                    source  = `ZCL_MY_SOURCE`
                                    variant = `DEFAULT` ) ).

" anywhere - the data, or only its number for a tile
DATA(data)  = z2ui5_cl_utk_var_sel=>run( `OPEN_ITEMS` ).
DATA(count) = z2ui5_cl_utk_var_sel=>run( key        = `OPEN_ITEMS`
                                         count_only = abap_true )-count.
" the same key, restricted further at run time and limited
DATA(mine)  = z2ui5_cl_utk_var_sel=>run(
    key      = `OPEN_ITEMS`
    filter   = VALUE #( ( name    = `CARRID`
                          t_range = VALUE #( ( sign = `I` option = `EQ` low = `LH` ) ) ) )
    max_rows = 500 ).

" the keys - maintain, test, transport
client->nav_app_call( z2ui5_cl_utk_var_pop_keys=>factory( ) ).

" the variants of a source - an app opens the editor
client->nav_app_call( z2ui5_cl_utk_var_pop_edit=>factory( source = NEW zcl_my_source( ) ) ).
```

A variant also selects data without a screen - a central variant, maintained
once and read by its name:

```abap
DATA(store)   = z2ui5_cl_utk_var_store=>factory( ).
" the dynamic dates resolved: TODAY-7, MONTH_START, PREV_MONTH_END, YEAR-1, ...
DATA(variant) = store->read( app  = `ZMY_APP`
                             name = `OPEN_ITEMS` ).
" one filter per field - block 0, or a further filter block of the variant
DATA(filter)  = z2ui5_cl_utk_var_store=>filter_of_values( variant-values ).
DATA(where)   = z2ui5_cl_utk_util_context=>filter_get_sql_where( filter ).

" a central variant moved with the customizing
store->transport( app       = `ZMY_APP`
                  name      = `OPEN_ITEMS`
                  transport = transport ).
```

`dynamic_value( )` gives a single dynamic date (`cs_dynamic`), `resolve( )`
fills low and high of a variant's values. A list layout of
`z2ui5_cl_utk_layo_store` keeps the filter of the list next to its columns
(`ty_s_saved-filter`) and is transported the same way (`transport( )`).

The select-options are a building block for an app you build yourself. For
an app that works like a classic report - a selection screen with
`PARAMETERS`, `SELECT-OPTIONS`, radio buttons and event blocks, then a list
or an ALV - use
[abap2UI5-addons/abap-cloud-gui](https://github.com/abap2UI5-addons/abap-cloud-gui);
[Select-options or abap-cloud-gui?](docs/which.md)
compares the two.

## Messages in the page

`z2ui5_cl_utk_msg_strip` is a `sap.m.MessageStrip` the app keeps as a public
attribute, sets in its events and renders into its own view, as with the
select-options:

```abap
" DATA mo_strip TYPE REF TO z2ui5_cl_utk_msg_strip.
IF client->check_on_init( ) IS NOT INITIAL.
  mo_strip = z2ui5_cl_utk_msg_strip=>factory( ).
ENDIF.

" in an event: the texts of all messages, the type of the worst one
mo_strip->set_by_msg( lt_bapiret ).
" or a text and a type
mo_strip->set( val  = `Saved`
               type = z2ui5_cl_utk_msg_strip=>cs_type-success ).
mo_strip->clear( ).

" in the view
mo_strip->set_output( client = client
                      view   = box ).
```

| Class | Purpose |
|---|---|
| `z2ui5_cl_utk_msg_strip` | a message strip: `set( )` with a text and a type of `cs_type`, `set_by_msg( )` with messages in any format `msg_get_t( )` takes (texts joined, the worst type), `clear( )`, `is_error( )`, `set_output( )` renders it bound to the instance (`style_class` its margin, default `sapUiSmallMarginBottom`); `text_of_msg( )` gives text and type without an instance |

## Features

### Popups

* Confirm, Inform & Select popups (`z2ui5_cl_utk_pop_confirm`, `z2ui5_cl_utk_pop_inform`, `z2ui5_cl_utk_pop_select`)
* Decide and Get Values - the classic POPUP_TO_DECIDE (a button per option) and POPUP_GET_VALUES (inputs, dates, checkboxes, listboxes, required fields) (`z2ui5_cl_utk_pop_decide`, `z2ui5_cl_utk_pop_values`)
* File Download & Upload (`z2ui5_cl_utk_pop_file_dl`, `z2ui5_cl_utk_pop_file_ul` - the upload hands over the file's name and bytes, binary files too, several files with `i_multiple` and limited to types with `i_file_type`)
* Import a spreadsheet into an internal table - an .xlsx or .csv file, the columns mapped to the fields by the header row and corrected by the user, every cell converted to the type of its field, a preview with the state and the messages of every row, your own check of a row through `z2ui5_if_utk_pop_import`, the good rows handed back (`z2ui5_cl_utk_pop_import`)
* Export an internal table to Excel - the columns, their headers, the file and the sheet chosen by the user, the .xlsx written in the backend and downloaded (`z2ui5_cl_utk_pop_export`)
* Table, Data & Demo Output (`z2ui5_cl_utk_pop_table`, `z2ui5_cl_utk_pop_data`, `z2ui5_cl_utk_pop_demo_out`)
* Text Editor, HTML & PDF display (`z2ui5_cl_utk_pop_textedit`, `z2ui5_cl_utk_pop_html`, `z2ui5_cl_utk_pop_pdf`)
* Messages, Error & Input Validation (`z2ui5_cl_utk_pop_messages`, `z2ui5_cl_utk_pop_error`, `z2ui5_cl_utk_pop_input`)
* Message popover - a MessagePopover with a count per type, opened by a control of your view (`z2ui5_cl_utk_pop_popover`)
* Range Selection - one field (`z2ui5_cl_utk_pop_range`) or several fields, optionally with selection variants (`z2ui5_cl_utk_pop_filter`)
* Image Editor (`z2ui5_cl_utk_pop_img_edit`)
* Value-Help & Search-Help - a search help opened by field or by name, with prefilled fields (`z2ui5_cl_utk_pop_val_help`, `z2ui5_cl_utk_pop_shlp`)
* Calculator built with CSS grid (`z2ui5_cl_utk_pop_calc`)
* Developer text search - data elements (DD04T) and messages (T100) in two languages (`z2ui5_cl_utk_pop_dtelsrch`, `z2ui5_cl_utk_pop_msg_srch`)
* Transport Requests (`z2ui5_cl_utk_pop_show_tr`)
* Attachments of a business object - list, upload, download, delete with a confirmation (`z2ui5_cl_utk_pop_attach`). By default the GOS attachments SAP GUI shows under Services for Object - Standard ABAP only, and without an authorization check: `i_store_class` names your own `z2ui5_if_utk_pop_store` for another store or for your checks; `i_read_only`, `i_file_type` and `i_max_size` limit what a user may do. Embeds into a page (`mo_parent_view`).
* Application log - the messages of a log (`bal_read`), of one log by its handle (`factory_by_handle`, `bal_read_by_handle`) or of messages you have, filtered by type, as BAL_DSP_LOG_DISPLAY shows them; embeds into a page (`z2ui5_cl_utk_pop_log`)
* Send as Mail - recipient, copy, subject, text and your attachments, sent with `mail_send` (`z2ui5_cl_utk_pop_mail`)
* Execute in Background - a report as a job at once or at a date and time, once or every hour, day, week or month; on ABAP Cloud the application job of a job template, once, daily or weekly. The popup remembers the jobs it scheduled per user, which is what lists them where the platform has no job list (`z2ui5_cl_utk_pop_job`)
* Choose a month - month and year as YYYYMM (`z2ui5_cl_utk_pop_month`)
* Print parameters - output device from the system's list (the user's SU3 default first), copies, print immediately, delete after output, spool title; Standard ABAP only (`z2ui5_cl_utk_pop_print`)
* Chat with a language model - as a popup or embedded beside your data (`z2ui5_cl_utk_pop_chat`). The answers come from `z2ui5_cl_utk_util_ai` (Claude, an OpenAI-compatible endpoint such as the Generative AI Hub, or the ABAP AI SDK) with the configuration you pass, or from your own class (`z2ui5_if_utk_pop_chat`) that decides what goes to a model. One answer per roundtrip, no streaming. What the user types leaves the system - offer it only where that is allowed; an answer is shown as text, never run.
* A sample for every popup (`src/99/`), all one click away from `z2ui5_cl_utk_app_smp_00`
* Selecting rows with layout variants (search, column layouts, multi select) is `z2ui5_cl_utk_layo_pop_sel` in this addon

### Layouts and select-options

* **Generic Output** - Universal table and form rendering
* **Selection Popup** - Pick one or several rows of any table in a popup with a layout
* **Layout Customization** - Flexible customization of table and form outputs
* **Any View** - Hide, reorder within the parent aggregation and relabel the controls of any view built with the view builder (generic mode)
* **Conversion in the Browser** - ALPHA and NUMC columns are formatted by UI5, the data stays internal
* **Table Options** - Sort by a click on the column header, a colour key on every row, switches, inputs and buttons in cells, several controls in one cell, cell controls of the app's own structures
* **Variant Persistence** - Save layout variants to database
* **Auto-Loading** - Load default layouts automatically at startup
* **Select and Copy** - Read layouts by ranges, also of every user, and copy them under other handles
* **Authorization Hook** - Shared layouts and deletions can be restricted with `z2ui5_if_utk_layo_auth`; by default every user may save and delete shared layouts
* **Select-Options** - For every field of a database table or an internal table, with the ranges entered in a popup - inline in your page or as a filter popup
* **Message Strip** - A message strip in your page, filled from a text or from messages in any format
* **Selection Variants** - Saved, loaded and deleted per app, optionally per user, with a default; saving over an existing variant asks first, and only the user's own variants can be deleted

## Samples

Every sample starts like any abap2UI5 app, `?app_start=<class>`.

| Sample | Shows |
|---|---|
| `z2ui5_cl_utk_app_smp_00` | Start page: every sample in one list |
| `z2ui5_cl_utk_app_smp_01` | Value-Help (`z2ui5_cl_utk_pop_val_help`) |
| `z2ui5_cl_utk_app_smp_02` | Search-Help (`z2ui5_cl_utk_pop_shlp`) |
| `z2ui5_cl_utk_app_smp_03` | Image editor (`z2ui5_cl_utk_pop_img_edit`), as it comes and with its options: the mode it starts in and the modes offered (`iv_mode`, `iv_enabledbuttons`), aspect ratios and crop area (`iv_keepcropaspectratio`, `iv_keepresizeaspectratio`, `iv_scalecroparea`), a shape to crop by (`iv_customshapesrc`, `iv_customshapesrctype`), its texts |
| `z2ui5_cl_utk_app_smp_04` | HTML (`z2ui5_cl_utk_pop_html`) |
| `z2ui5_cl_utk_app_smp_05` | Confirm (`z2ui5_cl_utk_pop_confirm`) |
| `z2ui5_cl_utk_app_smp_06` | Inform (`z2ui5_cl_utk_pop_inform`) |
| `z2ui5_cl_utk_app_smp_07`, `_17` | Select from a list (`z2ui5_cl_utk_pop_select`) |
| `z2ui5_cl_utk_app_smp_08` | Messages and errors (`z2ui5_cl_utk_pop_messages`, `z2ui5_cl_utk_pop_error`) |
| `z2ui5_cl_utk_app_smp_09` | Text editor (`z2ui5_cl_utk_pop_textedit`) |
| `z2ui5_cl_utk_app_smp_10` | Input value (`z2ui5_cl_utk_pop_input`) |
| `z2ui5_cl_utk_app_smp_11` | File upload (`z2ui5_cl_utk_pop_file_ul`) |
| `z2ui5_cl_utk_app_smp_12`, `_13` | PDF (`z2ui5_cl_utk_pop_pdf`) |
| `z2ui5_cl_utk_app_smp_14` | The embedded mode: log, chat, attachments, data element search and message search as a part of a page instead of a popup (`mo_parent_view`, `mv_view_display`) |
| `z2ui5_cl_utk_app_smp_15` | Table (`z2ui5_cl_utk_pop_table`) |
| `z2ui5_cl_utk_app_smp_16` | File download (`z2ui5_cl_utk_pop_file_dl`) |
| `z2ui5_cl_utk_app_smp_18` | `CL_DEMO_OUTPUT` (`z2ui5_cl_utk_pop_demo_out`) in a popup, in a popup that fills the screen (`i_stretch`) and as a page (`i_as_page`); the error text where the class is missing |
| `z2ui5_cl_utk_app_smp_20` | Search-Help by name, prefilled (`z2ui5_cl_utk_pop_shlp`) |
| `z2ui5_cl_utk_app_smp_22` | Calculator (`z2ui5_cl_utk_pop_calc`) |
| `z2ui5_cl_utk_app_smp_23` | Data element search (`z2ui5_cl_utk_pop_dtelsrch`) |
| `z2ui5_cl_utk_app_smp_24` | Message search (`z2ui5_cl_utk_pop_msg_srch`) |
| `z2ui5_cl_utk_app_smp_25` | Message popover by a button, and in the app's own view (`z2ui5_cl_utk_pop_popover`) |
| `z2ui5_cl_utk_app_smp_26` | Attachments of a business object (`z2ui5_cl_utk_pop_attach`) |
| `z2ui5_cl_utk_app_smp_27` | Chat, answered by the sample itself - no model needed (`z2ui5_cl_utk_pop_chat`) |
| `z2ui5_cl_utk_app_smp_28` | Show data (`z2ui5_cl_utk_pop_data`) |
| `z2ui5_cl_utk_app_smp_29` | Decide between options (`z2ui5_cl_utk_pop_decide`) |
| `z2ui5_cl_utk_app_smp_30` | Execute a report with its variant (`i_variant`) or, on ABAP Cloud, a job template with the values of its parameters (`i_params`) in background, and the list of the jobs scheduled with their status (`z2ui5_cl_utk_pop_job`) |
| `z2ui5_cl_utk_app_smp_31` | Application log (`z2ui5_cl_utk_pop_log`): every log of an object (`factory( )`), the app's messages (`factory_by_msg( )`), and one log by its handle out of the list `bal_search( )` finds (`factory_by_handle( )`) |
| `z2ui5_cl_utk_app_smp_32` | Send as mail (`z2ui5_cl_utk_pop_mail`) |
| `z2ui5_cl_utk_app_smp_33` | Choose a month (`z2ui5_cl_utk_pop_month`) |
| `z2ui5_cl_utk_app_smp_34` | Print parameters (`z2ui5_cl_utk_pop_print`) |
| `z2ui5_cl_utk_app_smp_35` | Select-options for one field (`z2ui5_cl_utk_pop_range`), and its helpers called without the popup: `rows_from_text( )`, `rows_add_values( )`, `row_set_value( )`, `rows_to_range( )`, `rows_from_range( )`, `line_append( )` |
| `z2ui5_cl_utk_app_smp_36` | Transport request (`z2ui5_cl_utk_pop_show_tr`), and table rows recorded on the request chosen - the layouts the samples saved - with `add_data_to_transport( )`, after a question |
| `z2ui5_cl_utk_app_smp_37` | Get values (`z2ui5_cl_utk_pop_values`) |
| `z2ui5_cl_utk_app_smp_38` | Import a spreadsheet into a table, with a sample file and a check of the rows (`z2ui5_cl_utk_pop_import`); the order of day and month (`i_date_order`) and the rows of the preview (`i_preview_rows`) chosen on the page |
| `z2ui5_cl_utk_app_smp_39` | Export a table to Excel with the popup, and the same file without it (`z2ui5_cl_utk_pop_export`, `columns_by_tab( )`, `xlsx_by_columns( )`) |
| `z2ui5_cl_utk_app_smp_41` | Table with every cell control - icons, tags, progress indicators, radial charts and status indicators, and an input, a switch and a button per row with their events - sorted by a click on a column header. Check boxes switch the other options of `xml_build_table( )`: a selection bound to the rows (`i_sel_mode`, `i_sel_bind_to`), a colour per row (`i_row_color`), subcolumns in the cell of a control (`i_sub_col_controls`), no toolbar (`i_toolbar`); a press on a row with two of its fields (`i_col_type`, `i_col_bind_to`, `i_t_col_bind_to`); a search field (`i_search_value`), a structure of the app drawn as an icon (`i_t_cell_control`), a button of the app's own type that only some rows show (`VISIBLE`), two buttons in one cell (`*_CELL_BUTTONS`, `ENABLED` per row) and a column that pops into the row on a narrow screen (`min_screen_width` of `t_column`) |
| `z2ui5_cl_utk_app_smp_42` | Simple form with the same field types |
| `z2ui5_cl_utk_app_smp_43` | Table from a database table, and its layouts handled by code: the layout popup on its Select or Delete tab (`z2ui5_cl_utk_layo_pop=>factory( )` with `open_layout` / `delete_layout`), a saved layout chosen from a list and loaded by its guid (`choose_layout( )`, `factory_by_guid( )`), the user's layouts copied to other handles after a question (`copy_layouts( )`) |
| `z2ui5_cl_utk_app_smp_44` | Simple form from a database record |
| `z2ui5_cl_utk_app_smp_45` | Table and form with two layouts on one page |
| `z2ui5_cl_utk_app_smp_46` | Generic mode: a page with a panel of inputs, two toolbars and a list, personalized by control id - registered one by one (`register( )`) and by the prefix of their ids from the XML of the view (`register_by_xml( )`) |
| `z2ui5_cl_utk_app_smp_47` | Popup to select rows of a table, with a layout the user arranges and saves (`z2ui5_cl_utk_layo_pop_sel`): several rows, and one row with handles of the app (`i_handle01`, `i_handle02`, `result( )-row`) |
| `z2ui5_cl_utk_app_smp_48` | The layouts of a list kept by the app with `z2ui5_cl_utk_layo_store` - its own column editor, saved, loaded, deleted, the default applied on the start, a saved layout recorded on a transport request (`transport( )`) |
| `z2ui5_cl_utk_app_smp_49` | The authorization hook `z2ui5_if_utk_layo_auth`: what `z2ui5_cl_utk_layo_auth=>check( )` decides for the user, with the shipped default and with a hook of the sample (`set_instance( )`), and the layouts `select_layouts_by_range( all_users = abap_true )` reads with it |
| `z2ui5_cl_utk_app_smp_51` | Select-options for table `T100` inline in the page, result read with a dynamic `WHERE` - the error text where the table is missing (ABAP Cloud) |
| `z2ui5_cl_utk_app_smp_52` | Filter popup over an internal table |
| `z2ui5_cl_utk_app_smp_53` | The selection framework: the app is a data source, its variants maintained in the editor, run by variant and by selection key |
| `z2ui5_cl_utk_app_smp_54` | Variants of the app's own fields with `z2ui5_cl_utk_var_store`: `values_of_object( )` / `values_to_object( )`, `values_of_range( )` and a dynamic date |
| `z2ui5_cl_utk_app_smp_55` | Select-options for a filter the app keeps (`z2ui5_cl_utk_var_filter=>factory_by_filter( )`), the variant popups called by the app (`z2ui5_cl_utk_var_pop_save`, `z2ui5_cl_utk_var_pop_read`, `read_default( )`) and the same filter as a popup (`z2ui5_cl_utk_pop_filter=>factory( )`); labels for the Name column (`t_label`); German texts (`set_language( )`), a value set by code (`set_value( )`), `is_empty( )` and `range( )` |
| `z2ui5_cl_utk_app_smp_56` | Variants and selection keys by code: the dynamic dates and their values today (`z2ui5_cl_utk_var_store=>dynamic_value( )`), a variant resolved and as a filter per block (`resolve( )`, `filter_of_values( )`), the selection keys of the system (`z2ui5_cl_utk_var_sel=>keys( )`) and the key of the sample deleted and recorded on a transport request with its variant, after a question (`delete( )`, `transport( )` of both classes) |
| `z2ui5_cl_utk_app_smp_57` | The search fields of a list (`z2ui5_cl_utk_var_filter=>factory_by_fields( )`): fields with labels, German or English texts, the selection variants of the select-options under the name of the app, and a message strip with the count |
| `z2ui5_cl_utk_app_smp_61` | A message strip in the page (`z2ui5_cl_utk_msg_strip`): a text and a type, messages of a table (the worst type wins), an exception, a table of texts, cleared again |

## Demo

### Popups

#### Search-Help
<img width="600" alt="image" src="https://github.com/user-attachments/assets/e7662e27-d16d-4949-87dc-bb8f13246719" />

#### Value-Help
<img width="600" alt="image" src="https://github.com/user-attachments/assets/68d1c41a-52d0-4d98-b1dd-e3b869c5500d" />

#### Transport Requests
<img width="600" alt="image" src="https://github.com/user-attachments/assets/5614466c-0b92-45f3-945d-0cdb5e3acb4c" />

### Layouts and select-options

#### Tables
<img width="700" alt="Table output with layout customization popup" src="https://github.com/user-attachments/assets/5e5f9291-3817-4a66-a886-cd0ac0c6e175">
<img width="700" height="241" alt="Table output rendered with a customized layout" src="https://github.com/user-attachments/assets/fb2347d8-3ef9-4c33-aaf0-4af419f993b7" />

#### Forms
<img width="700" height="203" alt="Simple form output rendered with a customized layout" src="https://github.com/user-attachments/assets/ec161092-7a99-4b99-be36-41866d1a3735" />
<img width="700" height="441" alt="Form layout customization popup with label and value spans" src="https://github.com/user-attachments/assets/ec24438e-110c-4061-b7b1-49ab61c98760" />

#### Charts & Indicators
<img width="700" height="167" alt="Table with chart and indicator columns" src="https://github.com/user-attachments/assets/023d07da-bf62-44e4-8b6f-e05608150bf8" />
<img width="700" height="227" alt="Form with progress indicator, radial chart and status indicator" src="https://github.com/user-attachments/assets/75eedb06-6c24-48c3-b0ab-f0a66dbd625e" />

#### Persistence
<img width="700" alt="Popup for saving and selecting persisted layout variants" src="https://github.com/user-attachments/assets/d7f39663-d864-4737-89e4-8e925e54bc2d">

#### Select-options
<img width="600" alt="Select-options of a database table inline in the page" src="https://github.com/user-attachments/assets/47eb179e-c563-402d-907f-58ac77b43941" />
<img width="600" alt="Filter popup with the select-options of an internal table" src="https://github.com/user-attachments/assets/f5c76993-9ad4-46a0-81df-2586ec2c21cf" />
<img width="600" alt="Range popup of one select-option" src="https://github.com/user-attachments/assets/84c4fa61-a95a-4232-b7c1-0f9d3105e20d" />

## Commits

The abap2UI5 addons (ui-toolkit, table-maintenance and the others) share one
commit model:

- **The addon commits only in its own apps.** A popup or app of the addon
  that saves on a button of its own runs in a roundtrip of its own and ends
  its own LUW - `COMMIT WORK AND WAIT`, or `ROLLBACK WORK` on failure.
- **A library method commits only with `iv_commit = abap_true`.** Every
  public method that writes on behalf of its caller takes
  `iv_commit TYPE abap_bool DEFAULT abap_true`. The default keeps the old
  behaviour: the method ends with `COMMIT WORK AND WAIT` - and so commits
  whatever the caller has open at that moment as well. With
  `iv_commit = abap_false` it neither commits nor rolls back: its writes join
  the caller's LUW, and the caller commits them once, together with its own
  changes.
- **On failure the method raises its exception.** With
  `iv_commit = abap_false` it never runs `ROLLBACK WORK` - whatever it wrote
  before the failure is still in the caller's LUW, and the caller decides,
  normally with `ROLLBACK WORK`. With `iv_commit = abap_true` it fails as it
  always did (the table below).
- **The caller must commit.** abap2UI5 runs `ROLLBACK WORK` before and after
  `main( )` of a stateless app, so what an app writes - itself, or through a
  method called with `iv_commit = abap_false` - is lost unless the app commits
  it in the same roundtrip.

In this addon:

| Where | Commits | On failure with `iv_commit = abap_true` |
|---|---|---|
| `z2ui5_cl_utk_layo_manager=>copy_layouts( )` - library | with `iv_commit = abap_true` (default) | `ROLLBACK WORK`, then `z2ui5_cx_utk_util_error` |
| Layout popup `z2ui5_cl_utk_layo_pop` - Save and Delete | always, its own app | `ROLLBACK WORK` and a message toast |

A missing original or a copy `z2ui5_if_utk_layo_auth` refuses is found before the
first write: `copy_layouts( )` raises with nothing written, in both modes. A
tool that copies layouts as part of a larger change commits once:

```abap
TRY.
    " ... the tool's own database changes
    z2ui5_cl_utk_layo_manager=>copy_layouts( t_copy     = lt_copy
                                         check_auth = abap_false
                                         iv_commit  = abap_false ).
    COMMIT WORK AND WAIT.
  CATCH z2ui5_cx_utk_util_error INTO DATA(lx).
    ROLLBACK WORK.
    client->message_box_display( text = lx->get_text( ) type = `error` ).
ENDTRY.
```

## Security

### Popups

The value-help and search-help popups read the DDIC check table the user selects, without an authorization check of their own. Before using them beyond a development system, add your own authorization checks and restrict which tables may be browsed.

### Layouts and selection variants

This library persists layout variants to its own database tables. Who may
write what is decided in one place, the interface `z2ui5_if_utk_layo_auth`.

Ownership of the variants:

* A layout saved with **User specific** belongs to the user who saved it; one saved without it is **shared** and is offered to every user.
* The layout popup lists the user's own layouts and the shared ones - never another user's personal layout.
* Saving never takes a layout away from anybody: saving another user's layout, or saving a shared layout as user specific, stores a new layout of the user's own under the same name and leaves the original as it was. A shared layout saved again as shared is updated for everybody.

### Authorization concept

Before every write the popup asks `z2ui5_cl_utk_layo_auth=>check( action = ... head = ... )`
with one of the actions of `z2ui5_if_utk_layo_auth=>cs_action`:

| Action | Asked when | Shipped default |
|---|---|---|
| `SAVE_OWN` | a user specific layout is saved (`head-uname` = the user) | allowed |
| `SAVE_SHARED` | a shared layout is saved, new or updated (`head-uname` empty) | allowed |
| `DELETE` | a layout is deleted - `head` is read from the database, `uname` is its owner | allowed for the owner and for shared layouts, never another user's personal layout |
| `READ_OTHERS` | `select_layouts_by_range( all_users = abap_true )` reads another user's personal layout - `uname` is its owner; a refused one is left out | refused - the popup never shows another user's personal layout |

The decision goes to, in this order:

1. an instance set with `z2ui5_cl_utk_layo_auth=>set_instance( )` - for tests, or
   for an installation that wants to choose the class itself;
2. the one class in the system that implements `z2ui5_if_utk_layo_auth` - found
   by its interface, the way abap2UI5 finds its user exit (the first by name
   if there are several, so keep it to one);
3. `z2ui5_cl_utk_layo_auth` itself, the default above.

Without an implementation of its own the system behaves as before the hook
existed: every user may save and delete his own and the shared layouts. A
denial of an implementation ends in a message toast and nothing is written;
when a shared save is denied, the save popup starts on **User specific**.

The addon ships no authorization object on purpose: an `AUTHORITY-CHECK`
against an object that does not exist in the customer system is always
refused, and the right object differs per installation. To restrict shared
layouts to key users, implement the interface with your own object:

```abap
CLASS zcl_my_layo_auth DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES z2ui5_if_utk_layo_auth.
ENDCLASS.

CLASS zcl_my_layo_auth IMPLEMENTATION.
  METHOD z2ui5_if_utk_layo_auth~check_authorized.
    CASE action.
      WHEN z2ui5_if_utk_layo_auth=>cs_action-save_own.
        result = xsdbool( head-uname = sy-uname ).
      WHEN z2ui5_if_utk_layo_auth=>cs_action-save_shared
        OR z2ui5_if_utk_layo_auth=>cs_action-delete.
        " head-handle01 .. 04 say which app and table the layout belongs to
        AUTHORITY-CHECK OBJECT 'Z_LAYOUT' ID 'ACTVT' FIELD '02'.
        result = xsdbool( sy-subrc = 0 OR ( action = z2ui5_if_utk_layo_auth=>cs_action-delete
                                            AND head-uname = sy-uname ) ).
    ENDCASE.
  ENDMETHOD.
ENDCLASS.
```

Shared layouts written before an implementation existed, or by another tool,
stay in table `z2ui5_utk1`, the columns in its field DATA.

The selection variants (`z2ui5_utk1`, CONTROL `VARIANT`) are not covered by
`z2ui5_if_utk_layo_auth`. Every user may save a variant, user specific or
shared; a user deletes only variants of their own, and a shared one cannot be
deleted in the popup at all.

## Limitations

* Transports currently only work in On-Premise
* Search-Help not yet running on Cloud Stack

## Development

```bash
npm ci
npm run check           # all gates below, as in CI
npm run lint            # abaplint, v750 as written
npm run check:cloud     # abaplint ABAP Cloud (released APIs)
npm run check:702       # a downported copy in build/702, abaplint 7.02 (the branch 702)
npm run check:abap2ui5  # abap2UI5-linter over apps and views
npm run rename          # namespace rename check
npm run unit            # ABAP Unit tests on abap2UI5's transpiled Node runtime
```

## Contributing

Issues and pull requests are welcome - whether you're fixing bugs, adding new
functionality, or improving documentation. Read
[CONTRIBUTING.md](CONTRIBUTING.md) first.

## License

MIT - see [LICENSE](LICENSE). The work of others that is in the classes - copied in and
renamed - is listed with its notice and its licence in
[LICENSES-THIRD-PARTY.txt](LICENSES-THIRD-PARTY.txt).
