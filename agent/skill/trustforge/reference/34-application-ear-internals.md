# 34 - Inside the FLEXCUBE / OBPM 14.7 application EAR

Read from a real 14.7 application EAR (`FCUBS.ear`, 156 archives, 41,000 Oracle classes) on 2026-12-07: deployment
descriptors, class constants and bytecode (`javap`), and the web framework's JavaScript. Use it to decide where a new
requirement goes and to write code that matches what the product really calls. Facts marked *(by name)* come from
class and string names only, not from tracing the code. Every EAR differs by patch set: confirm on the user's own EAR
with `skills/odt-customize/scripts/ear_lookup.py` (section 6). Never copy Oracle source into deliverables; cite class
and method names only.

## 1. What is in the EAR
- **FCUBS core business logic is not here.** It is PL/SQL in the database (`<MOD>PKS_<FID>_MAIN` and the module
  packages). The EAR holds the web framework (FCJ), the gateways and schedulers, and the Java products that run on
  it: Oracle Banking Payments (OBPM, `PM*`), ELCM (limits and collateral, `ELCM*`), security management (`SM*`),
  and OBCL/common pieces (`CO*`, `PI*`).

| Area | Archives (context root) | Holds |
|---|---|---|
| FCUBS screens | `FCJNeoWeb.war` (`/FCJNeoWeb`) | Launcher JSPs, the JS framework (`Script/ExtJS`, `Script/JS`), UIXML of framework screens, servlets |
| Screen requests | `FCJGeneralEJB.jar` | `FCJEJBMainBean`: the bridge from the servlet to the database (section 2) |
| Services and gateway | `FCServiceEJB.jar`, `FCServiceRouter.jar`, `FCJPlatoReST.war` (`/FCUBS-PlatoReST`) | Gateway / service calls into PL/SQL, Plato REST |
| Batch and EOD | `FCJScheduler.jar`, `FCJBatch.jar` (quartz) | EOD runner, module batch DAOs (section 5) |
| OBPM | `PMApps`, `PMKernel`, `PMKernelDao`, `PMCommon`, `PMDto`, `PMEntities`, `PMUtility`, `PMWeb.war`, `PMReST.war`, `PMPlatoReST.war`, one EJB jar per network (`PMNeftOut`, `PMImpsIn`, `PMGenericWiresOut`, `PMAchCreditIn`, `PMFastPayOut`, `PMUpi*`, `PMCnaps*` ...) | Payment processing; extension keys (section 4) |
| ELCM | `ELCMEJB`, `ELCMGateway`, `ELCMWeb.war` (`/FCUBS-ELCMWeb`), `ELCMRest.war` | Limits and collateral |
| Security | `SMKernel`, `SMWeb.war`, `FCJSMS.jar` | Users, roles, sign-on |

- **Empty slots for bank code:** `PMAppsCustom.jar`, `PMDtoCluster.jar`, `PMEntitiesCluster.jar`,
  `PMKernelDaoCluster.jar`, `PMAchCreditOutCluster.jar` ship empty (under 1 KB). Put OBPM custom classes in the
  `*Custom` / `*Cluster` jar of the right layer rather than in Oracle's jars, so a patch does not overwrite them.
- **Shared libraries** (`weblogic-application.xml` library-refs): `ExtAdapter`, `OBCLExtAdapter`, `OBTFExtAdapter`,
  `ELCMExtPricing`, `FCJExtPricing`, `OBTFExtPricing`. They are deployed separately on WebLogic: an external-system
  adapter or pricing extension goes there, not into the EAR.
- An EAR rebuilt with changed jars is usually larger than the original: Oracle's jars are stored almost uncompressed
  and the outer EAR compresses them.

## 2. How a screen request reaches PL/SQL (FCUBS)
1. **Browser:** the launcher loads `<FID>_SYS.js`, then the release JS (`<FID>_KERNEL.js`, `_CLUSTER.js`,
   `_CUSTOM.js` when the SYS file lists them). The framework builds the request XML (`ExtBuildXML.js`) and posts it to
   the servlet `/FCClientHandler` (`com.ofss.infra.web.FCClientHandler`). LOVs go to `/ExtLovFetchData`, uploads to
   `/fileuploadservlet`, reports to `/FCReportClientHandler`.
2. **EJB:** `FCJEJBMainBean.processMsgOnline` / `processRoutingCall` gets a pooled connection and, for every request:
   - calls `{call GWPKS_RESET_PKG.PR_RESET_PKG()}` *(by name: resets package state)*. **Do not rely on package
     variables surviving from one request to the next**; pass values through the screen or a table;
   - sets the MFA flag (`global.pr_set_mfa_flag`);
   - calls `GWPKSS_SERVICE_ROUTER.PR_PROCESS_REQ_MSG` (or `_NEW`) with 30 bind values: the header (`SOURCE`,
     `USERID`, `BRANCH`, `FUNCTIONID`, `ACTION`, `MODULEID`, `SERVICE`, `OPERATION`, `MSGID`, `PKVALS`, `SQNO`,
     `UBSCOMP`, `DEPT`, `LOC`, maker / checker remarks, `DEBUG_MODE`, `MULTITRIPID` ...) and the message as a CLOB
     (`GWPKSS_CLOB_UTIL.PR_CREATE_CLOB`);
   - the router runs the function's `_MAIN` package, which calls the KERNEL / CLUSTER / CUSTOM hook packages
     (reference 28 section 7). The EJB rolls back on failure.
3. **Gateway and service calls** (`FCServiceEJB`, `FCMainProcEJBBean`): `cspks_req_global_wrapper.Pr_Process_RequestJ`,
   `Pr_Process_Maint_Call`, `Pr_Process_Request_Bpel`, `pr_udf_pickup`; retail teller
   `GWPKS_RETAILTELLERSERVICE.PR_SERVICE_HANDLER_JAVA`. External-adapter "pre calls" repeat at most 10 times, then the
   transaction is rolled back.
4. **Consequences for custom code:**
   - the hook packages run inside the EJB's transaction: never `COMMIT` in a screen hook (lesson L26);
   - each request starts from clean package state;
   - the function id, action and branch are in `CSPKS_REQ_GLOBAL` for the whole request.

## 3. Release JS: how the framework calls your hooks
Read from `Script/ExtJS/ExtensibleUtil.js` (`fnEventsHandler*`) and `ExtFuncs.js` (FCJNeoWeb 14.7).

- **Order and stop rule.** For event `E` the framework runs `E_KERNEL(arg)`, then `E_CLUSTER(arg)`, then
  `E_CUSTOM(arg)`. If one returns anything that is not truthy, the handler returns false at once: the later layers do
  not run and the calling step stops (Save, New, row add, tab change ...), with **no message**. A CUSTOM function does
  **not** replace the KERNEL one; all three run.
- **Errors are swallowed.** Each call is `try { new Function("return E_CUSTOM(arg)") ... } catch (e) {}`. A misspelt
  function name, or a hook that throws (undefined variable, null field), is skipped silently and the step
  **continues** as if it passed. A validation written in a hook that throws therefore never blocks anything. Wrap
  risky code in your own `try/catch` that shows the error (`showErrorAlerts` / `alert`) and returns false.
- **Always end a hook with `return true;`** (or `return false;` to stop on purpose). A hook with no return gives
  `undefined`, which stops the step. Oracle's own kernel JS has hooks without a return (for example
  `SVDCOIMG_KERNEL.js`: `fnPostExecuteQuery_KERNEL`, `fnInTab_<tab>_KERNEL`); for those events your `_CUSTOM` hook
  never runs. Check the kernel JS before choosing the event.
- **Child functions** (child and screen child): the framework also calls `E_Child_KERNEL`, `E_Child_CLUSTER`,
  `E_Child_CUSTOM` when the function has a parent.
- **Events called by name** (append `_KERNEL` / `_CLUSTER` / `_CUSTOM`, and `_Child_...` for children):
  - screen: `fnPreLoad`, `fnPostLoad`, `fnPostFocus`, `fnPreNew`, `fnPostNew`, `fnPreUnlock`, `fnPostUnlock`,
    `fnPreSave`, `fnPostSave`, `fnPostSaveFailure`, `fnPreDelete`, `fnPostDelete`, `fnPreClose`, `fnPostClose`,
    `fnPreCopy`, `fnPostCopy`, `fnPreAuthorize`, `fnPostAuthorize`, `fnPreOnlineAuthorize`, `fnPostOnlineAuthorize`,
    `fnPreReOpen`, `fnPostReOpen`, `fnPreHold`, `fnPostHold`, `fnPreReverse`, `fnPostReverse`, `fnPreRollover`,
    `fnPostRollover`, `fnPreLiquidate`, `fnPostLiquidate`, `fnPreConfirm`, `fnPostConfirm`, `fnPreExit`;
  - query and summary: `fnPreEnterQuery`, `fnPostEnterQuery`, `fnPreExecuteQuery`, `fnPostExecuteQuery`,
    `fnPreExecuteQuery_sum`, `fnPostExecuteQuery_sum`, `fnPreLoad_Sum`, `fnPostLoad_Sum`, `fnPreShowDetail_Sum`,
    `fnPostShowDetail_Sum`, `fnPreRefreshSummary`, `fnPostRefreshSummary`, `fnPreShowDetailScreen`;
  - processing: `fnPreProductPickup`, `fnPostProductPickup`, `fnPreEnrichDetails`, `fnPostEnrichDetails`,
    `fnPreProcessFields`, `fnPostProcessFields`, `fnPreProcessRequest`, `fnPostProcessRequest`, `fnPostResetIndex`.
- **Events with a suffix** (the suffix is the block id, LOV id, screen name, tab id or function id, exactly as in the
  radxml):
  - multi-entry blocks: `fnPreAddRow_<BLK>`, `fnPostAddRow_<BLK>`, `fnPostAddNewRow_<BLK>`, `fnPreDeleteRow_<BLK>`,
    `fnPostDeleteRow_<BLK>`, `fnPreDelRow_<BLK>`, `fnPostDelRow_<BLK>`, `fnPostRow_onClick_<BLK>`,
    `fnPreMoveNext_<BLK>` / `fnPostMoveNext_<BLK>`, `fnPreMovePrev_<BLK>` / `fnPostMovePrev_<BLK>`,
    `fnPreShowDescendants_<BLK>`, `fnPostShowDescendants_<BLK>`, `fnPreNavigate_<BLK>`, `fnPostNavigate_<BLK>`;
  - LOVs: `fnPreDispLov_<LOV>` (change bind values before the LOV opens), `fnPostDispLov_<LOV>`,
    `fnPostReturnValToParent_<LOV>` (after a value is picked);
  - screens and tabs: `fnPreSave_<SCREEN>`, `fnPreExit_<SCREEN>`, `fnInTab_<TAB>`, `fnOutTab_<TAB>`,
    `fnPostSection_<action>`;
  - sub-screens, call forms and launch forms (suffix = screen name, for example `CVS_MAIN`): `fnPreLoad_<SCR>`,
    `fnPostLoad_<SCR>`, `fnPreLaunchForm_<SCR>`, `fnPostLaunchForm_<SCR>`, `fnPostClose_<SCR>`,
    `fnPrePickUpSubSystem_<SCR>`, `fnPostPickUpSubSystem_<SCR>`, `fnPreDependentSubSys_<SCR>`,
    `fnPostDependentSubSys_<SCR>`, `fnPreClassDefault_<SCR>`, `fnPostClassDefault_<SCR>`,
    `fnPreProcessAuthOnLoad_<SCR>`, `fnPostProcessAuthOnLoad_<SCR>`; here the layer suffix comes after the screen
    name: `fnPreLoad_CVS_MAIN_CUSTOM`;
  - others: `fnCallDetail_<FID>`, `fnPreShowDashboardCol_<FID>`, `fnPaintCustomSignView`, `fnSetHotKeyBranch`.
- Functions without a layer suffix (button and field event handlers named in the radxml) are called directly by the
  UIXML event, without this wrapper: an error there shows in the browser console.
- **Check:** `skills/odt-hook-code/scripts/check_release_js.py <FID>_CUSTOM.js [--kernel <FID>_KERNEL.js]` (lesson L28).

## 4. OBPM Java extension points
- **Lookup:** processing code calls `ExternalSystemService.lookupHandler(key)` (or `deriveClass(key)`), which reads
  `PMTM_EXTENSION_CLASSES` through `ExtvalMaintDao.lookupHandler`. With a class name, the class is created and cast
  to the key's interface; without one, `null` comes back and Oracle's default code runs (debug: `LOOKUP_KEY -- <KEY>`,
  `KEY is defined but Class Name not found return NULL`; lesson L15).
- **499 keys** are looked up in the 14.7 EAR, each with its interface: **reference 35** (generated from the bytecode).
  Reference 30 section 5 lists only the workbook's 28.
- **Most interfaces use inner `Request` / `Response` classes** (`IAuthLimitValidation$Request` has debit and credit
  customer, accounts, amount, currency, host, source, network, branch, transaction reference ...). Read them with
  `ear_lookup.py --class <Interface>` before designing: they say which data the hook gets in each flow.
- **One key, many flows.** `BO_VALIDATION` is called from 13 processors in this EAR: book transfer, ACH, instrument
  issue, cross-border in and out, generic wires in and out, fast payments out, HK FPS in and out, IMPS out, NEFT out,
  NEFT/RTGS out. Reference 30 section 5.1 describes which fields each one fills; check the others before relying on a
  field.
- **Pick the most specific key.** For example customer or account amount limits: `AUTH_LIMIT_VALIDATION`
  (`IAuthLimitValidation.doAuthLimitValidation`) is called by 21 processors and gets the amount and both customers;
  `BO_VALIDATION` moves the payment to the business-override queue.
- **Deploy:** compile against the user's jars for Java 8 (JDK 8, or `--release 8` on a newer JDK), put the class in
  `PMAppsCustom.jar` (or the right `*Cluster` jar), rebuild the EAR, set `CLASS_NAME`, restart. Log with
  `com.ofss.pmts.logger.Logger` (reference 30 section 5.1).

## 5. Batch and Java-to-PL/SQL calls
- EOD runs through `FCJScheduler` (`SchedulerEJBBean`: `AEPKS_EOC_BATCH.pr_decide_run` / `Pr_batch_run`; reports
  `AEPKS_EOC_REPORTS.*`). A custom EOD batch is PL/SQL registered in the batch tables (reference 33 section 4); no
  Java is needed.
- Oracle's batch DAOs set the session context before calling a module package:
  `BEGIN GLOBAL.pr_init(?, ?); END;` (branch, user), `BEGIN GLOBAL.set_func_type('B'); END;`,
  `BEGIN cspks_req_global.g_Header('FUNCTIONID') := '<FID>'; END;`, `BEGIN DEBUG.pr_set_async_ref(?); END;`.
- They read a PL/SQL BOOLEAN result through a CASE wrapper, because JDBC cannot bind BOOLEAN:
  `BEGIN ? := CASE WHEN (pkg.fn_x(?,?,?)) THEN 'S' ELSE 'F' END; END;` (or `sys.diutil.bool_to_int`). Use the same
  pattern in custom Java that calls a PL/SQL function.
- Incoming messages go through `IFPKS_MSG_INCOMING.PR_PROCESS_INMSG`; notifications call back through
  `GWPKS_NOTIFICATION_FCJ.PR_NOTIF_CALLBACK`.

## 6. Using this for a new requirement
| Requirement | Where it goes | Read |
|---|---|---|
| Screen field, validation, default on an FCUBS screen | radxml + CUSTOM hook package + `<FID>_CUSTOM.js` | odt-customize; section 3 for the JS event |
| Something on every request (audit, context) | PL/SQL hook package; not JS (JS errors are swallowed) | section 2 |
| OBPM payment rule (stop, route, derive, enrich, charge) | Java class on a `PMTM_EXTENSION_CLASSES` key | reference 35 for the key, `ear_lookup.py --class` for its interface |
| New OBPM maintenance screen | ODT Java generation + Custom class | reference 30 section 4 |
| Batch at EOD | PL/SQL batch, `WRP_BATCH_CUSTOM` | reference 33 section 4 |
| External system call | PL/SQL (`UTL_HTTP`, reference 33 section 5) or the ExtAdapter library | section 1 |

**`ear_lookup.py`** (`skills/odt-customize/scripts/`) reads the user's EAR, jar or war without unpacking it:
- `--class <text>`: matching classes, with members and inner classes through `javap` when 6 or fewer match;
- `--string <text>`: classes whose constants contain the text (error code, package name, log text);
- `--key <KEY>`: every class that uses an extension key;
- `--jars`: the archives inside.
