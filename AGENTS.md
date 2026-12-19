# AGENTS.md — AI Assistant Guide for abap2UI5 ui-toolkit

> This file follows the cross-tool AGENTS.md convention and is the single
> agent instruction file of this repository — `CLAUDE.md` only points here.

## Project Overview

The building blocks most [abap2UI5](https://github.com/abap2UI5/abap2UI5)
apps need: popups, tables and forms users lay out themselves with layout
variants, and select-options with selection variants. ui-toolkit is the
successor of the addons layout-management, popups and range-filter
(2026-11), which stay as they are: every object here has a name of its own,
so both install side by side and an app switches when it is ready.

**Language:** English — all code, comments, commit messages, PRs, issues and
documentation must be in English.

## Naming

Every object is `z2ui5_<type>_utk_<area>_<name>` (utk - ui-toolkit), the area the package it
lives in:

| Area | Package | Objects |
|---|---|---|
| `pop` | `src/01/` | the popups (`z2ui5_cl_utk_pop_*`) - every one with `check_confirmed( )`, `value( )` and `value_string( )` of its own, no result interface; three hooks an app implements: `z2ui5_if_utk_pop_store` (where `pop_attach` keeps files, default `z2ui5_cl_utk_pop_att_gos`), `z2ui5_if_utk_pop_chat` (where `pop_chat` and the assistance of `pop_textedit` get answers) and `z2ui5_if_utk_pop_import` (the app's check of a row `pop_import` reads from a file). `pop_import` keeps reading, mapping and conversion in static methods without a client and without the database (`file_read( )`, `map_columns( )`, `rows_convert( )`, `cell_to_field( )`) - they are what its unit tests run. `pop_job` schedules a report on Standard ABAP and an application job of a job template on ABAP Cloud (`job_submit`), and keeps the jobs it scheduled per user in `z2ui5_cl_utk_util_db` under one handle, one row per job with the job name and count in HANDLE2 / HANDLE3 (`history_read( )`, `history_drop( )`; never one list per user - a read-modify-write of it lost an entry when two jobs were scheduled at the same time; `history_migrate( )` turns a list of the first version into rows) - ABAP Cloud has no API that lists jobs. Embeddable popups (`pop_attach`, `pop_log`, `pop_chat`, `pop_msg_srch`, `pop_dtelsrch`) take `mo_parent_view` / `mv_view_display` |
| `layo` | `src/02/` | the layouts (`z2ui5_cl_utk_layo_*`), the authorization hook `z2ui5_if_utk_layo_auth`, the store of list layouts `z2ui5_cl_utk_layo_store` (CONTROL `ALV`), the one table of layouts and selection variants `z2ui5_utk1` and its only access `z2ui5_cl_utk_layo_db` (with the types of a layout column `ty_s_position` and of a selection variant `ty_s_variant`), the cell-control types `z2ui5_cl_utk_layo_builder=>ty_s_cell_*` |
| `var` | `src/03/` | the select-options (`z2ui5_cl_utk_var_filter`; `factory_by_fields( )` the search fields of a list - fields with labels, language, the selection variants under the name of the app), the selection variants (`z2ui5_cl_utk_var_pop_read`, `_save`, `_db`), the store of a selection screen's variants `z2ui5_cl_utk_var_store` (HANDLE04 `SELSCREEN`) - with `values_of_object( )` / `values_to_object( )`, the values of a variant read from and written into the public attributes of an app (its parameters and select-options), and `values_of_range( )`; a variant is a row of `z2ui5_utk1` with CONTROL `VARIANT`, `z2ui5_cl_utk_var_db=>ty_s_db` its head as `var_db` and the popups take it; the selection framework: data sources `z2ui5_if_utk_var_source`, selection keys and their run `z2ui5_cl_utk_var_sel` (rows with CONTROL `SELECTION`), the variant editor `z2ui5_cl_utk_var_pop_edit`, the maintenance of the keys `z2ui5_cl_utk_var_pop_keys` |
| `msg` | `src/04/` | the messages in the page of an app: the message strip `z2ui5_cl_utk_msg_strip`, kept by the app as a public attribute (`if_serializable_object`, it stays in the draft), filled by `set( )` or from messages in any format of `msg_get_t( )` (`set_by_msg( )`, `text_of_msg( )`) and rendered with `set_output( )` - the messages as a popup or popover are in `pop` |
| `util` | `src/00/` | the vendored abap-util copies `z2ui5_cl_utk_util_context`, `_xlsx`, `_db` (table `z2ui5_utk4`), `z2ui5_cx_utk_util_error`, ajson (`src/00/01`, `z2ui5_*_utk_ajs*`) and S-RTTI (`src/00/02`, `z2ui5_c*_utk_srt*`) - see "Utility Access". The PDF classes are not here: [abap-util/abap-pdf](https://github.com/abap-util/abap-pdf), which app-pdf-forms installs next to it |
| samples | `src/99/` | `z2ui5_cl_utk_app_smp_<nn>` - samples are apps, two digits: `00` the start page listing every sample, `01`-`39` popups, `41`-`49` layouts, `51`-`59` select-options and variants, `61`-`69` messages in the page. Every public building block has a sample; a new one, or a factory parameter that changes what the user sees, gets one too or extends the fitting sample (`21` collects such parameters of the popups, `14` the embedded mode). `41`-`49` are all taken (2026-12): a layout feature extends one of them. `56` shows the variant and selection-key methods an app calls without a screen. `z2ui5_cl_utk_var_db` has no sample of its own: it is the persistence behind `var_pop_read`, `var_pop_save` and `var_filter`, which are what an app calls (`read_default( )`) - only its type `ty_s_db` appears in an app (`51`). A platform-only feature still has its sample, which shows the error text where the platform lacks it. No sample implements `z2ui5_if_utk_layo_auth` as a global class - the layouts would find it and it would decide for the system (`49` uses a local class and `set_instance( )`) |

- **An app has `_app_` in its name, a popup `_pop_`** - in its area:
  `z2ui5_cl_utk_layo_pop_sel`, `z2ui5_cl_utk_var_pop_read`; the popups of
  the `pop` area carry it as their area.
- **25 characters at most** (the namespace rename adds up to five): with
  `z2ui5_cl_utk_pop_` 8 are left for the name - that is why the popups have
  short names (`confirm`, `val_help`, `dtelsrch`). A transparent table has 11
  (`z2ui5_utk1`).
- **No DDIC structures** - the types of the addon are class types; the
  only DDIC objects are the tables `z2ui5_utk1` and `z2ui5_utk4`. The tables
  and their fields keep their names once released - saved layouts and
  variants live in them.
- **Cell controls of the layouts** are found by the end of the type name
  in `z2ui5_cl_utk_layo_builder`: `*_CELL_ICON`, ... (its types
  `ty_s_cell_*`) and `*_UTK_S_ICON`, ... (the former DDIC structures - a
  saved layout keeps that rollname, so the pattern stays) - a pattern, so a
  renamed installation and an app's own types match too.
- **abap-cloud-gui builds on the popups and stores**: its report runtime
  opens `pop_decide`, `_confirm`, `_values`, `_inform`, `_select`, `_range`,
  `_file_ul` and `_show_tr` and keeps its variants and ALV layouts in
  `z2ui5_cl_utk_var_store` and `z2ui5_cl_utk_layo_store` - it pins this
  repository by commit and lints these objects one by one. A change of their
  public API breaks it: move the pin there with the change. Rows of these
  stores are told from the others by CONTROL `VARIANT` with HANDLE04
  `SELSCREEN` and by CONTROL `ALV` - `var_db` reads only variants with
  HANDLE04 empty.
- **The select-options write one row per field, not a row template**
  (`z2ui5_cl_utk_var_filter->set_output( )`, 2026-12): the label of a field
  (`mt_component-label` - the text of its data element or the caller's
  `t_label` / `set_labels( )`) is not part of `ms_result-t_filter`, which
  variants store and consumers read under the technical names - so that
  table's type stays as it is, and the tokens of a row are bound to its cell
  (`_bind( val = ... tab = ... tab_index = ... )`). A host that adds or
  removes fields calls `set_output( )` again.
- **One table, one access** (2026-11-29): layouts and selection variants are
  rows of `z2ui5_utk1` - the head as columns, what a row holds serialized in
  DATA (the columns of a layout, the values of a variant). Nothing but
  `z2ui5_cl_utk_layo_db` reads or writes it (samples 43-45 only show its rows
  as sample data): the rules every kind shares - one
  default per scope (`demote_defaults`), who may save over or delete another
  user's row (`check_change`) - are there once. `z2ui5_utk2` and `z2ui5_utk3`
  were deleted; their structures live on as the class types
  `z2ui5_cl_utk_layo_db=>ty_s_position` and `ty_s_variant`.
- The old names, for the README's table:
  layout-management `z2ui5_cl_layo_*` / `z2ui5_t_11`, `_12`; popups
  `z2ui5_cl_popup_*`; range-filter `z2ui5_cl_sel_*` / `z2ui5_t_13`.

## main is 7.50 code, `702` is built from it

`main` is written in v750 syntax with ABAP SQL in strict mode (the `@` of the
host variables, `UP TO n ROWS` behind `INTO`), so the same code serves ABAP
Cloud, S/4HANA and NetWeaver 7.50 on. `abaplint.jsonc` lints it as v750; its
`downport` rule keeps it downportable to 7.02, and
`.github/abaplint/abap_cloud.jsonc` checks it against the released APIs of
ABAP Cloud (`npm run check:cloud`).

The branch `702` (NetWeaver 7.02 - 7.40) is generated: `npm run check:702`
(`.github/scripts/check-702.sh`) downports a scratch copy of `src/` in
`build/702` with `abaplint --fix` and checks it with
`.github/abaplint/abap_702.jsonc`; `ci-702` publishes that copy on every push
to `main` (`npm run auto_downport`). Never commit to `702` by hand. 2026-11-29:
the former 7.02 `standard` became `main` with its SQL rewritten once, the
branch `cloud` is gone.

**ABAP SQL: commas in every list, `INTO` last.** A statement with `@` is
checked in strict mode by the system, and abaplint (2.120.125) accepts what
the system refuses - the SQL rewritten on 2026-11-29 passed every gate here
and did not activate on the first pull (2026-11-30):

```abap
SELECT arbgb, msgnr, COUNT( * ) AS cnt
  FROM (lv_tabname)
  WHERE arbgb IN @lt_r_arbgb
  GROUP BY arbgb, msgnr
  ORDER BY arbgb, msgnr
  INTO CORRESPONDING FIELDS OF TABLE @lt_count UP TO @lv_rows ROWS.
```

- the fields of the SELECT, of `GROUP BY` and of `ORDER BY` are separated by
  commas - without them: *The elements in the "SELECT LIST" list must be
  separated using commas* / *"MSGNR" is not allowed here*;
- `INTO` is the last clause, `UP TO n ROWS` behind it. With a dynamic `FROM`
  or `WHERE` an `INTO` in the middle is the warning *Possible runtime error:
  INTO/APPENDING clause should be at the end of the SELECT*. The 702
  downport writes the classic order from this form (`FROM ... UP TO n ROWS
  INTO ... WHERE ...`);
- `INTO TABLE @itab` takes a table of the line type of the database table -
  a row type with a column of its own behind it (`SELKZ`) needs `INTO
  CORRESPONDING FIELDS OF TABLE`; the same holds for a table assigned from a
  method result: two tables whose rows differ do not convert into each
  other where a row has a string in it, copy them row by row
  (`MOVE-CORRESPONDING`).

**No CX_NO_CHECK exception in a RAISING clause.** `z2ui5_cx_utk_util_error`
is a CX_NO_CHECK: it propagates out of any method without being declared,
and 7.50 and below refuse a RAISING clause that names it - the class does not
activate (*... was not derived from either CX_STATIC_CHECK or
CX_DYNAMIC_CHECK*, ui-toolkit#57, 2026-12). 7.55 and ABAP Cloud accept it,
and abaplint up to 2.120.137 did not check it, so 38 such clauses passed every
gate here. `check_syntax` reports it from abaplint/abaplint#4985 on (below
7.55, with open-abap-core resolving CX_NO_CHECK), so the v750 lint of
`abaplint.jsonc` is the gate; the stopgap `npm run check:raising` went with
the move to @abaplint/cli 2.120.144.
Say it in the ABAP Doc as prose (`"! Raises z2ui5_cx_utk_util_error: ...`),
not with `@raising`, which names a declared exception. A test method lists
nothing, or `RAISING cx_static_check`.

**No RFC with a parameter table.** `CALL FUNCTION ... DESTINATION` with
`PARAMETER-TABLE` / `EXCEPTION-TABLE` does not compile below 7.57 (*Use of
PARAMETER-TABLE and EXCEPTION-TABLE is not allowed in RFC and bgRFC*, seen
on 7.40 and 7.50, ui-toolkit#73, 2026-12; the ABAP keyword documentation
lists the two additions for sRFC from 7.57 on) and no gate here sees it. `sys_fm_call`
calls in this session only; a remote call writes its parameter list out, as
`sys_fm_get_interface` does.

The abap2UI5-linter rules `boolc-instead-of-xsdbool` and `lifecycle-is-initial`
are off (`abap2ui5lint.jsonc`): the code still carries `boolc( )` and
`IF client->check_on_init( ) IS NOT INITIAL` from its 7.02 days; new code may
write either form.

The abap-util copies and the mirrors are refreshed from the master as they
are; `sync-check` compares them with it.

## Utility Access

`src/00` holds **renamed copies** from the
[abap-util](https://github.com/abap-util/technical-api) master catalog. abapGit
has no dependency management, so utilities are vendored, not referenced -
and ui-toolkit vendors them **for the addons built on it as well**:
app-basis-tools, sql-console and abap-cloud-gui call `z2ui5_cl_utk_util_*` instead of
keeping copies of their own. So the copy holds what ui-toolkit **and its
consumers** use, nothing more:

| Object | Copy of | Used by |
|---|---|---|
| `z2ui5_cl_utk_util_context` | `zabaputil_cl_util_util_context`, trimmed to the methods reached plus their helpers - with the jobs on both platforms (`job_submit` with a job template on ABAP Cloud, `job_get_status`, `job_status_is_final`, `job_cancel`, `job_get_runtime_info`), the interface monitoring (`qrfc_in_get_overview`, `qrfc_out_get_overview`, `trfc_search`, `idoc_search`, `idoc_get_status`, `dump_search`) and the workflow inbox (`wf_get_worklist`, `wf_get_detail`, `wf_decide`, `wf_complete`, `wf_reserve`, `wf_release`, `wf_forward`) and the dictionary, client, log and transport reads (`ddic_get_table_info`, `ddic_find_tables`, `sys_get_client_settings`, `bal_get_headers`, `bal_refresh`, `tr_add_table_keys`, `rtti_get_ddic_name`, `rtti_get_ref_type_name`, the `owner` of `lock_call_function`) app-basis-tools calls - it makes no SAP call of its own -, and the report runtime helpers of abap-cloud-gui (field catalog, select-options as text and as a check, value helps, F1 texts, the sort over several fields `itab_sort_index( )`, `text_edit_mask( )`, `conv_string_to_time( )`, `c_html_to_text( )`, `url_decode( )`, `c_escape_json( )`, `csv_escape_cell( )`), which it keeps no copy of | all |
| `z2ui5_cl_utk_util_xlsx` | `zabaputil_cl_util_util_xlsx`, as-is | app-table-cockpit, sql-console (export, import), abap-cloud-gui (ALV export) |
| `z2ui5_cl_utk_util_db` / `z2ui5_utk4` | `zabaputil_cl_util_util_db` / `zabaputil_t_91`; `load_by_id` left out (it read any user's row) | sql-console (history) |
| `z2ui5_cx_utk_util_error` | `zabaputil_cx_util_util_error`, as-is | all |
| `z2ui5_cl_utk_util_http` | `zabaputil_cl_util_util_http`, as-is | `z2ui5_cl_utk_util_ai` |
| `z2ui5_cl_utk_util_ai` | `zabaputil_cl_util_util_ai`, as-is | the chat popup and the assistance of `pop_textedit` |
| `src/00/01` | abap-util `src/00/01`, ajson (`.github/vendor-mirror.json`) | `json_parse( )` / `json_stringify( )` |
| `src/00/02` | abap-util `src/00/02`, S-RTTI (`.github/vendor-mirror.json`) | `xml_srtti_*( )` |

**Every copy is named by one prefix swap**: abap-util's `zabaputil_<type>_util_`
becomes `z2ui5_<type>_utk_` (`zabaputil_cl_util_util_context` ->
`z2ui5_cl_utk_util_context`, `zabaputil_cl_util_ajs` -> `z2ui5_cl_utk_ajs`);
only the table has a
name of its own. `utk` is this repository's segment in abap-util's list.

A method a consumer needs and the copy has not is taken from the master
with its helpers, here - not in the consumer. The filter methods
(`filter_get_sql_where( )`, `filter_itab( )`, ...) are public API that the
README documents. `.github/scripts/vendor-mirror.mjs` refreshes ajson and
S-RTTI from abap-util (monthly, `vendor-mirror.yaml`); abaplint reports nothing
for them, and the style rules skip the abap-util copies (`abaplint.jsonc`,
`definitions_top` excludes `src/00/z2ui5_c[lx]_utk_util_*`):
they stay as abap-util ships
them - in v750, refreshed by a script that takes the methods reached and
their helpers from the master and renames them.

1. **Never the legacy `z2ui5_cl_util*` / `z2ui5_cx_util_error`.** They left
   the core with its `src/99/01` for
   [abap2UI5-ext](https://github.com/abap2UI5/abap2UI5-ext); this addon used
   them until 2026-11 and needed abap2UI5-ext installed for it. Every utility
   call goes through `z2ui5_cl_utk_util_context`, and nothing of abap2UI5-ext is
   declared in the abaplint configs or cloned by `npm run unit`.
2. **New methods are added locally** to `z2ui5_cl_utk_util_context`; if abap-util
   already has the method, copy it from there with its private helpers. Keep
   what goes there generic - layout logic stays in the layout classes.
3. **Periodic AI sync-back** merges what was added or fixed here into
   abap-util. The differences to the master today are named in
   `.github/abap-util.json` (`settled`, `own`): `xml_srtti_parse_pair( )`
   calls the S-RTTI class allow-list `xml_srtti_check_classes( )` before it
   deserializes - the master has the check, but keeps it opt-in there
   (its AGENTS.md, decided 2026-12). `xml_srtti_check_classes( )` and the
   table name check `db_get_table_name( )` went up in 2026-12.

`.github/abap-util.json` names the copies and their masters for abap-util's
`sync-check`: with abap-util checked out next to this repository,
`node ../technical-api/.github/scripts/sync-check.mjs --consumer . --report`
lists every method whose body or declaration differs from the master and
every method only this copy has. `commit` is the abap-util commit the copies
match: run the script without `--report` at that commit and it fails on any
difference that is not named under `settled` or `own`. After a refresh, set
`commit` to the commit the copies were taken from.

**The rule, both ways: a fix never lives in one place only.** A fix or a method
made in a copy here goes up into abap-util (with its tests there), and the
copies here take abap-util's current state - for ui-toolkit and for every addon
built on it. The job `sync` of `ci` fails on a change in a copy that was not
synced back; abap-util's workflow `consumers` fails while the copies are behind
its `main`.

## Dependencies

Installed alongside via abapGit; declared in the abaplint configs:

* [abap2UI5](https://github.com/abap2UI5/abap2UI5) — nothing else; the
  utilities are vendored, see "Utility Access". **Pinned to a release tag**
  (the `"branch"` key of the core dependency, abap2UI5 CONVENTIONS §9): users
  install a release next to this addon, so the checks run against that
  release and not against the framework's `main`. The abaplint configs
  (`abaplint.jsonc`, `.github/abaplint/abap_cloud.jsonc` and the downported
  `<tag>-702` form in `.github/abaplint/abap_702.jsonc`; the namespace rename
  clones the core at the pin of `abaplint.jsonc`) and the unit runner
  (`.github/scripts/unit.mjs`) carry the pin; read and move it only with
  `scripts/core-pin.mjs` (`get` fails when they disagree). `bump-deps.yaml`
  moves it monthly to `core-pin.mjs next`, in its one pull request whose
  checks run against it (`bump-core.yaml` does it alone, by hand), and the
  scheduled run of `ci` checks once against the core's `main` as the canary
  (`core-pin.mjs set main`). Do not drop the key: abaplint
  then clones `main` silently. **The pin is `main` for now, then at least
  1.152.0:** the client double in
  `z2ui5_cl_utk_pop_range.clas.testclasses.abap` implements every method of
  `z2ui5_if_client` (no PARTIALLY IMPLEMENTED), so it follows the interface
  of the pinned core exactly; the core's `main` removed `_event_client`,
  1.151.0 still has it. So the pin is `main` (committed, `702` in the 7.02
  config) until 1.152.0 is released: `core-pin.mjs next`, which
  `bump-deps.yaml` and `bump-core.yaml` use, answers `main` while the newest
  release is older than its `MIN_RELEASE`, and that release once it exists.

## Coding Style

Follows the abap2UI5 core conventions (see its
[AGENTS.md](https://github.com/abap2UI5/abap2UI5/blob/main/AGENTS.md)): Clean
ABAP with Hungarian prefixes, backtick string literals, v750 syntax on `main`, kept downportable to 7.02 (the `downport` rule). After a
functional method call, do not read `sy-subrc` (it is undefined) — check the
returned value instead.

## Validation

Run `npm run check` before considering changes complete: it runs the same
abaplint, abap2UI5-linter and rename steps as CI, and all of them must pass.
CI comes from the shared CI template of abap2UI5-addons (reusable workflows in
[rap-runtime](https://github.com/abap2UI5-addons/rap-runtime/blob/main/.github/ci/README.md),
pinned by commit in the `uses:` lines and moved by `bump-deps`):

* `ci` - one job per check: abaplint v750 (`abaplint.jsonc`) and ABAP Cloud
  (`.github/abaplint/abap_cloud.jsonc`),
  `abap2ui5lint` (the app classes and their views, `abap2ui5lint.jsonc`),
  `unit` - the ABAP Unit tests on abap2UI5's transpiled Node runtime, the
  way abap2UI5 tests itself: `npm run unit` (`.github/scripts/unit.mjs`)
  copies the packages into a checkout of abap2UI5 at the release pin (`main`
  in the weekly canary), downports, transpiles and runs the tests of this
  repository's classes - `rename`, the namespace-rename check (`npm run
  rename`, `.github/scripts/rename.mjs`), and `npm run check:702`, the 7.02
  gate: `.github/scripts/check-702.sh` downports a scratch copy of `src/` in
  `build/702` and lints it with `.github/abaplint/abap_702.jsonc`
* `ci-702` — writes the branch `702` on every push to `main` (`npm run
  auto_downport`, template `addon-702.yaml`) and force-pushes it. Never
  commit to `702` by hand
* `build-rename`, `bump-deps` — calls of the template
* `bump-core` — moves the abap2UI5 release pin, see Dependencies

Several addons pin this repository by commit in their `.github/deps.json`;
their monthly `bump-deps` moves the pin, and their weekly `ci` run checks
this repository's `main` tip.

All `.abap`/`.xml`/config files are LF-only (`.gitattributes` enforces it).

## Namespace rename

`npm run rename` (CI: the `rename` job of `ci`) and the manual `build-rename` workflow
are abap2UI5's namespace rename for this addon - `.github/scripts/rename.mjs`,
the same file in every addon that has one. Every `z2ui5_` object becomes
`<name>_...`, for a customer name such as `ZMYUI5` or a registered namespace
such as `/CA2UI5/` (at most 10 characters), and so does every reference to
abap2UI5 and to the addons this one builds on: the branch `rename_<name>` runs
on an abap2UI5 renamed with the same name by its own `build-rename`. What
follows from it:

- Every object name has at most 25 characters (a transparent table
  11, an ICF node 10) - 30 minus what the longest new name adds.
- No literal names a `z2ui5_` object: the rename rewrites references, never a
  literal. Derive the name - from a typed reference, or behind the prefix of
  the class's own name.
- A change that spans several repositories: `RENAME_DEPS_FROM=<dir> npm run
  rename` takes the dependencies from the clones in `<dir>`.
