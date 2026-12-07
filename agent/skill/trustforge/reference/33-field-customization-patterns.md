# Field customization patterns (learned from delivered bank customizations)

Learned from about 30 customization units that bank and partner developers wrote and released by hand on FCUBS 14.7,
OBPM 14.7 and OBBRN 14.7: new screens, extensions of Oracle screens, batches, integrations, OBX components, advices,
reports and web services. It records **how real customizations are packaged and wired**, and the mistakes that
kept appearing. Use it with reference 28 (extending a kernel function), 30 (OBPM), 32 (OBX / OBBRN) and the
lessons file. Keep the output generic: no bank, host, schema-instance or user names.

## 1. What a release looks like
One folder per unit (a requirement), versioned `..._v01`. Inside it:

| Folder | Holds |
|---|---|
| `DDL/` | new tables, always `<PREFIX>_<NAME>_CUSTOM` (`STTM_..._CUSTOM`, `GCTM_..._CUSTOM`), plus synonyms where another schema reads them |
| `INC/` | ODT-generated INCs (`CSTB_FID_*`, `CSTB_*LABELS*`, `CSTB_LOV_INFO`, `CSTB_SUMMARY_INFO`, `GWTM/GWTB_AMEND_*`, `GWTM_OPERATIONS_MASTER(_FG)`, `SMTB_MENU`, `SMTB_FUNCTION_DESCRIPTION`, `SMTB_ROLE_DETAIL`, `SMTB_FCC_FCJ_MAPPING`, `STTB_AUDIT_PK_COLS`) and hand-written data (`CSTB_PARAM`, `ERTB_MSGS`, `CSTB_LABELS`, mapping tables) |
| `SPC/`, `SQL/` | package specs and bodies: the `_CUSTOM` hook package **and** the RAD-regenerated `_MAIN` package (they are released together) |
| `RADXML/`, `UIXML/ENG/`, `JS/` | `<FID>_RAD.xml`, screen XML, `<FID>_SYS.js` (generated) and `<FID>_CUSTOM.js` (hand-written) |
| `PROCEDURE/`, `TRG/`, `JOB/` | standalone procedures, triggers, scheduler jobs |
| `WAR/`, Java folders | service wars, OBPM / OBBRN class files laid out by package path |
| `Schema/<schema>/` | for multi-schema products (OBBRN): one folder per schema owner, so each script is run as its owner |

Release document sections (each unit): **Release summary**, **Units released** (type, name, new / modified),
**Impact**, **Installation steps** (in order, with the schema), **Testing conditions**, **Rollback**. Every unit also
has an FSD and an IUT (unit-test) workbook.

Installation habits worth copying:
- back up every object that will be replaced first (`*_bkp` copies of packages and of changed rows);
- count invalid objects before and after (`select count(*) from user_objects where status = 'INVALID'`) and compare;
- run all INCs of a folder with a generated runner: a `.bat` lists `*.inc` / `*.sql` in date order and writes one
  `@"file"` line per file (with a `PROMPT` per file) into `EXECUTE_inc.txt`, then `COMMIT`;
- rollback = recompile the backups, delete the new rows, drop the new DDL.

TrustForge production packages already follow this shape (`output/production/<FID>_PROD_<date>`); keep the
invalid-object count and the runner in them.

## 2. Extending an Oracle screen (CUSTOM layer)
- The hook package is `<MOD>PKS_<FID>_CUSTOM` with the standard stubs (`Fn_Pre/Post_Check_Mandatory`,
  `Fn_Pre/Post_Default_And_Validate`, `Fn_Pre/Post_Upload_Db`, `Fn_Pre/Post_Query`, ...), a local `Dbg` that calls
  `Debug.Pr_Debug('<MOD>', ...)` only when `Debug.Pkg_Debug_On <> 2`, and a `Pr_Log_Error` that calls
  `Cspks_Req_Utils.Pr_Log_Error(p_Source, p_Function_Id, p_Err_Code, p_Err_Params)`.
- Extra data lives in a 1:1 `_CUSTOM` table added as a data source in ODT (reference 28); the screen's `_MAIN` is
  regenerated and must be released with the change.
- Messages are rows in `ERTB_MSGS`: type `E` error (stops), `O` override with `CONFIRMATION_REQD = 'Y'` (user
  accepts), `D` deferred override (shown to the authorizer), `I` information. For an override the hook logs the code
  and still returns TRUE.
- Values that change per bank or environment are rows in `CSTB_PARAM` (`PARAM_NAME`, `PARAM_VAL`), read at run
  time: switches (`<FEATURE>SCREENING = Y`), URLs, thresholds.
- Never `COMMIT` inside a screen hook (`check_plsql_body.py` rule `commit`, lesson L26). If something must survive a
  rollback (an outside call's request / response log), write it in a separate `PRAGMA AUTONOMOUS_TRANSACTION`
  procedure that does only that.

## 3. Module-level hooks (not tied to a screen)
Oracle ships module packages with `_CUSTOM` partners that run inside processing, for example on loans (CL):
`Clpks_Schedules_Custom` (`Fn_Pre/Post_Gen_Create_Schedule`, `Fn_Post_Add_a_Schedule`), `Clpks_Batch_Custom`
(`Fn_Process_For_a_Day` for an extra daily step), `Clpks_Liqd_Custom`, `Clpks_Dml_Custom`. Errors are added with
`Ovpkss.Pr_Appendtbl(<code>, <params>)` and the function returns FALSE. Before writing new code, look for an existing
`<module>_CUSTOM` package in the bank's schema: if the bank already customized it, **merge** into it, never
replace it.

## 4. Custom end-of-day batch
1. Procedure `WRP_BATCH_CUSTOM.PR_AEOD<CODE>(p_Errcode IN OUT, p_Branch, p_User, p_Funcid)`. The framework calls it
   dynamically (`'Begin wrp_batch_custom.pr_aeod' || <batch> || '(:1,:2,:3,:4); End;'`), so the name must match the
   batch code exactly.
2. `SMTB_MENU` row: `FUNCTION_ID` = batch code, `TYPE_STRING = 'B'`, `EXECUTABLE_TYPE = 'F'`, `AEOD_AWARE = 1`,
   `FUNCTION_ORIGIN` / `PARENT_ORIGIN = 'CUSTOM'`; `SMTB_FUNCTION_DESCRIPTION` row.
3. `EITM_MODULES_INSTALLED` row **per open branch**: `EOC_GROUP` (stage, e.g. `B`), `MODULE`, `FREQUENCY = 'D'`,
   `HOLIDAY_RULE`, `ERROR_HANDLING`, `EXECUTION_LAYER = 'DB'`, `EOC_GROUP_STAGE`. A new branch needs the row too.
4. On failure set `p_Errcode` and raise or return the error: a handler that only logs and returns makes EOD report
   success with nothing done (lesson L26).
5. Parameters (GLs, dates, switches) in `CSTB_PARAM`, not in the code.

## 5. Calling an outside service from the database
Seen for screening / risk scoring, document management and notifications.
- Network ACL for the schema (`DBMS_NETWORK_ACL_ADMIN`, host and port), an Oracle wallet for HTTPS
  (`UTL_HTTP.SET_WALLET`), URL and credentials in `CSTB_PARAM`, `UTL_HTTP.SET_TRANSFER_TIMEOUT`.
- Request and response logged in a `_CUSTOM` table from an autonomous-transaction procedure.
- Decide and write down what happens when the service is down: block the save (return an error) or let it through
  and flag the record. Do not leave it to a `WHEN OTHERS` that hides the outage.
- The ACL host, the wallet path and the directory paths are environment values: they go in the installer script or
  `CSTB_PARAM` (`check_plsql_body.py` rule `envhard`).

## 6. Event to file hand-off (instruments, cheque books)
Trigger on the Oracle table (`AFTER INSERT OR UPDATE ... FOR EACH ROW`, filtered on the authorized state) inserts a
pending row into an `_CUSTOM` outbox table (`status`, `retry_count`, `created_date`); a `DBMS_SCHEDULER` job runs a
`_CUSTOM` package that builds the file (XML) and writes it with `UTL_FILE` into a DBA directory (one per branch),
then marks the row done or increments the retry count. Keep the trigger minimal and let its errors surface; the job
does the work. The directories are created by the DBA from an environment script.

## 7. Custom SOAP service over a screen
To expose a screen (e.g. a query of signatures) to another system: generate the service in ODT (service XML with
`SERVICE_ORIGIN = CUSTOM`, `TYPE_SYSTEM`, the function and its operations such as `Query<FID>`), release
`GWTM_SERVICES_MASTER` (service name), `GWTM_OPERATIONS_MASTER`, `GWTM_FCJ_FUNCTIONS`, `GWTM_GATEWAY_FUNCTIONS`,
`CSTB_FID_XSDS` and `GWTM_EXT_SYS_FUNCTIONS` (which external system may call which function and action), and deploy
the generated `<Service>.war`. See reference 21.

## 8. Release JavaScript
- How the framework calls the hooks (order, `return true`, swallowed errors, event names): reference 34 section 3,
  lesson L28, `check_release_js.py`.
- `fnPreLoad_CVS_<CALLFORM>_CUSTOM(screenArgs)` / `fnPostLoad_CVS_<CALLFORM>_CUSTOM` pass values into a call form.
- Browser calls to outside systems (document management) from `<FID>_CUSTOM.js` were common. Problem seen: a
  `fetch` started in `fnPreSave_CUSTOM` that returns `true` at once, so the record is saved whether or not the
  outside delete worked, and the save can fail after the outside change was made. Do outside side effects on the
  server after a successful save, or wait for the call and return false on failure. Read the URL from configuration,
  never hardcode it or an application id in the JS.

## 9. OBPM (payments) Java extensions
- Processing hooks are classes registered in `PMTM_EXTENSION_CLASSES (KEY, CLASS_NAME)`; keys seen in the field
  besides `BO_VALIDATION` / `POP_QUEUE_ACTION`: `DERIVE_PAYMENT_TXN_TYPE`, `DERIVE_NW_CODE`, `DERIVE_PAYMENT_TYPE`
  (classes such as `com.ofss.pmts.common.DeriveNetworkCodeCustom`). Reference 30 section 4.
- Extra data on an Oracle payment screen: a `_CUSTOM` table with its own DTO and assembler (`...CustomDto`,
  `...CustomAssembler`) in the PM DTO / kernel DAO jars, plus the screen's `_CUSTOM.js`.
- Template / payment web services are generated JAX-WS classes (`...Service`, `...ServiceImpl`, `...ServiceSEI`,
  request / response types) deployed in the PM web module.

## 10. OBBRN (branch) extensions
- **Advices:** the transaction's `FC<code>` class (reference 32 section 10) overrides
  `populateadvice(AdviceCallModel, HeaderDTO)`: it calls `StepImpl.processAdviceReq` for Oracle's advice data, then
  adds fields (for example values from the electronic journal) before `AdviceClient.adviceCall`. The layout is an
  XSL-FO template (`CashDeposit.xsl` ...); images go in the report server's template metadata folder. Take time zone
  and formats from the branch, never hardcode them.
- **Changing a base data segment's behaviour:** an OBX `-extended` component subscribes to the base component's
  payload observables (for example the amount) and adjusts the value (rounding), with a guard against re-triggering
  itself. Register it in the UI config schema: `PRODUCT_EXTENDED_LEDGER (ID, CCA_NAME = '<base>-extended',
  CCA_TYPE 'ds' | 'vp', PARENT_CCA_NAME = '<base>', PRODUCT_NAME 'OBX')`. `PARENT_CCA_NAME` is the **base**
  component, never the extended one. A **new** component (it extends nothing) is registered as the OBX generator
  writes it in `<component>\db\ui-config\config_extended.sql`: `PARENT_CCA_NAME` NULL, `PRODUCT_NAME
  'EXTENDED_COMPONENTS'`. A row that names itself as parent is wrong in both cases (`check_obbrn_clone.py` rule
  `ledger`, lesson L27).
- **New back-end service:** its own war, registered in `PRODUCT_SERVICES_LEDGER (ID, PRODUCT_NAME, ENDPOINT_KEY,
  ENDPOINT_VALUE, REQUEST_TYPE, SERVICE_NAME)` (+ `PRODUCT_SERVICES_EXT_LEDGER`). The UI finds URLs by
  `<PRODUCT>.<ENDPOINT_KEY>`: read the existing keys there before deriving a URL (e.g. the account check and customer
  lookup already have keys).
- **Adding a data segment to many screens:** one `CMC_TM_SCREEN_DS_MAPPING` row per screen class (IDs are new GUIDs,
  `SEQUENCE` after the existing segments).
- **All custom components share one war** (`extended-components`): merge into the server's copy, never deploy a war
  that holds only the new component (lesson L27).
- **Reading FCUBS data from OBBRN:** through a synonym over the database link, created by the installer; never
  `table@link.domain` in the procedure (`envhard`).
- **IDs in ledger tables:** take the next ID with a sequence or `MAX(ID) + 1` in the same script, and do not prefix
  the table with a schema-instance name (the UI schema name differs per environment); run the script as the owner.

## 11. Mistakes seen repeatedly (and what catches them)
| Mistake | Effect | Caught by |
|---|---|---|
| `WHEN OTHERS` that only logs (`DBMS_OUTPUT`, `Dbg`) and returns | EOD / screen reports success, nothing done; trigger loses the row | `check_plsql_body.py` `swallow` (warning) |
| `COMMIT` in a screen hook | half a request kept when a later step fails | `check_plsql_body.py` `commit` (error) |
| DB link, wallet path, URL, directory path in code | code differs per environment; breaks on refresh / DR | `check_plsql_body.py` `envhard` (warning) |
| Extended component registered as its own parent | the extension never loads | `check_obbrn_clone.py` `ledger` (error) |
| Fire-and-forget `fetch` in `fnPreSave_CUSTOM` | outside system and FCUBS disagree | review (section 8) |
| Hardcoded time zone in advice code | wrong time on advices for other branches / DST | review (section 10) |
| Deploying a war with only the new component | removes every other customization on the server | review, DEPLOY steps (lesson L27) |
