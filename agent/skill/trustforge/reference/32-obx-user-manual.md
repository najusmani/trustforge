# 32 Oracle Banking Extensibility Workbench (OBX) 14.7 - user manual (generating and deploying extensions)

Condensed from Oracle's **OBX 14.7.0.0.0 User Manual** (docs.oracle.com/cd/F82829_01/PDF/User_Guide/
UserManual_OBX_14.7.0.0.0.pdf, 109 pages). Installation: file 31. OBX is for **Oracle Banking Microservices
Architecture (OBMA)** products, the "plato" stack: Common Core (CMC), Branch / Retail Mid Office (OBREMO, OBBRN),
SMS, app-shell (Oracle JET web components). It is not for FCUBS or OBPM host screens (ODT, files 01-30). Many
manual steps are screenshots; where this file says "prompted", the exact questions are only in those screenshots.

## 1. What OBX generates
- **Service extensions** (Spring Boot microservice wars, built with Gradle):
  - simple sub-domain service;
  - maintenance sub-domain service (work table plus main table, maker-checker, audit fields);
  - data / resource segment service (RSOV1, discontinued; **RSOV2**; workflow DS);
  - publisher / subscriber event service;
  - batch service;
  - custom validation service.
- **UI extensions** (OJET web components): simple standalone, virtual page, maintenance detail plus summary, data
  segment, dashboard widget.
- **Modification of a base web component:** add fields, hide, default, disable, or make a non-mandatory field
  mandatory.

## 2. First-time setup (extends file 31 section 4)
- **`extension_home\component-server`:** from the base product's `app-shell.war`, copy the folders `common` and
  `components` into it.
- **`extension_home\lib`:** all jars from `WEB-INF\lib` of a base service war (example
  `cmc-datasegment-services-5.1.0.war`).
- **`extension_home\runtime`:** `extra_jars` from the OBX zip's `gradle\lib`.
- **Database checks before generating:**
  - **plato-ui-config schema:** table `PRODUCT_EXTENDED_LEDGER (ID PK, CCA_NAME unique, CCA_TYPE, PARENT_CCA_NAME,
    PRODUCT_NAME)` must exist. The manual gives the DDL.
  - **SMS schema:** maintain product `OBX` in `SMS_TM_APPLICATION`, and give the user application access through
    `SMS_TM_USER_APPLICATION` (or the UI).

## 3. Designing the model: XDL (OBX Domain Language)
- From `extension_home`, run `obx xdl-gen`. It opens the OBX UI at **http://localhost:8080**; free that port first.
- **Blocks:**
  - Entity Details: the entity name;
  - Field Details;
  - Child Entity Details;
  - Relationship Details: One to Many, or One to Many to Many.
- **Field types:**
  - `String` (varchar / String / text);
  - `Integer` and `Float` (number);
  - `LOV` (ID, Title, service Endpoint);
  - `Date`;
  - `Amount` (with currency);
  - Combo box, Checkbox, Toggle, Text Area (from the OJET cookbook).
- Save XDL into `extension_home`, named after the main entity. In the console, you can go straight on to generate,
  or use the generator commands below; both give the same result.

## 4. Service extensions: commands
Run each from `extension_home` and answer the prompts (product family, service name, release, XDL path, and so on).

| Type | Command | Notes |
|---|---|---|
| Simple sub-domain | `obx service new -c` | Asks whether to create a UI component |
| Maintenance | `obx service mn -c` | Work table plus main table, audit. Asks whether to create maintenance and summary components. Generates SMS scripts |
| Data segment RSOV1 | `obx service ds -c` | Master type (new screen class) or child type (attach to an existing base flow). **Discontinued; use RSOV2** |
| Data segment RSOV2 | `obx service rsov2 -c` | Master: a core component (utility) plus a master component. Child: one component. Copy the folders into the product's `core-services` |
| Workflow data segment | `obx service wfds -c` | Master or child, as for RSOV1 |
| Pub / sub event | `obx event -c` | |
| Batch | `obx batch -c` | Asks for product family, service name and release. Produces `<family>-batch-<name>-extended-services`. Templates: Spring Batch `jobName()` (ItemReader / Writer / Processor) and plato batch `batchProcessJob()` (`EReader`, `TWriter`, `ETProcessor`; you write the entity classes) |
| Custom validation | `obx validation -c` | Produces `obx-validation-service`. Can **only validate, never change the payload** |

- **Build:** `gradle clean build` inside the service folder; the war is in `build/libs`.
- **Database scripts** are in `<service>\src\main\resources\db`, with sub-folders:
  - **Entity script:** run in a schema created for extensions only;
  - **`sms\`:** run in the SMS schema. It creates functional activities only; assign them to roles as the base
    product describes;
  - **`cmc\`** (data segment services): run in the CMC schema. Screen class and data segment are then maintained
    in the Common Core UI.
- **Review generated scripts before running them:** `CONFIG_SCRIPT.sql` (adjust to the environment) and
  `PLATO_TABLE_SCRIPT.sql` (may contain dummy values).
- **Deploy extension services in their own domain**, never co-deployed with product services.
- **Multi-entity adoption** in an existing service:
  - dependencies `plato-microservice-dependencies`, `plato-eventhub-dependencies` and `plato-feed-core` (release
    `release.obma.plato.21_0_0.services`, version 6.0.0);
  - a `MappedInterceptor` bean using `PlatoInterceptor` on `/**`;
  - add `%X{entityId}` to the logback `LOG_PATTERN`;
  - feed folders `/parent/<entityId>/file`;
  - cache keys that include `PlatoHolder.getCurrentEntityId()`;
  - `spring.application.appID` (or `appId`) in `application.yml`.

## 5. Service extensibility: overriding a base service method
- **Units:** `<service>-extn.jar` (your code) and the base `<service>.war`, which loads the jar at runtime.
- **Steps:**
  1. **Base classes:** `obx create-jar`, then give the location of the base war (press Enter twice). It produces a
     jar of the war's classes for compiling against. In the extension's `build.gradle`, add
     `compileOnly files("classes")`.
  2. **Optional packages:** in the base war's manifest (in its `build.gradle` `war { manifest { attributes(...) } }`),
     set `Extension-List: <service>-extn` and `<service>-extn-Extension-Name: <service>-extn`.
  3. **Override:** in the jar, write a class that extends the base service implementation, annotated
     `@Primary @Service` (example `CustomerServiceImplExt extends CustomerServiceImpl`). Its methods win; without the
     jar, the base runs.
  4. **Package names:** classes in the jar use the base war's base package, plus `.service`, `.controller` or
     `.model`.
- **Deploy:**
  - **WebLogic:** deploy the extension jar first, then the war, on the same server;
  - **Tomcat:** add `PreResources` (`DirResourceSet` pointing at the jar folder, `webAppMount="/WEB-INF/lib"`) to
    the context in `server.xml`.

## 6. UI extensions (web components)
- **Types:**
  - standalone: building block, no SMS;
  - virtual page: changes the app URL;
  - container: opens in a wizard, no router state;
  - data / resource segment: part of a process flow;
  - dashboard widget.

  All except standalone have SMS applied: assign their functional activity to a role, or they do not appear in the
  app shell. Unit and functional test frameworks are included.
- **Component server** (`http://localhost:8002`): serves the base components. To reuse one, copy it into
  `module.exports = [ ]` in the new component's `metadata.js`. OBX waits ("Please modify the Metadata.js file
  before proceeding... press 'y'"), then generates the source and starts the component.
- **Commands** (from `extension_home`):
  - `obx ui --sd`: standalone;
  - `obx ui --vp`: virtual page;
  - `obx ui --mnsm`: maintenance detail plus summary (two components, started manually);
  - `obx ui --ds`: data segment;
  - `obx ui --wd`: dashboard widget;
  - `obx ui --mb`: modify a base component (section 7);
  - `obx ui --af`: additional fields for an in-scope data segment.
- **Re-run later:** in the component folder, run `node startCS.js` (component server) in one tab and `npm start` in
  another; the component opens at `http://localhost:8001`.
- **Build for deployment:**
  1. In each component, run `sh buildExtendedComponent.sh`. It runs the unit tests; the component must pass them.
     Output goes to `extension_home\extended-components`.
  2. In `extension_home`, run `obx build-cca` to produce **`extended-component.war`**.
  3. Deploy it **in the same domain as the app shell**.
- **Each component's `db\` folder:**
  - `sms\`: service and functional activities;
  - `ui-config\`: run in the ui-config schema. It registers the component in the ledger the app shell reads, so
    without it the component and its menu do not appear.

  Generated scripts use `HEADER_APPID` `PXDSSRV001` by default; change it.
- **Running a generated component locally (verified on OBX 14.7, lesson L24):** do not run `npm install` (the
  generated `package.json` needs the Oracle-internal `eslint-config-plato`). Link OBX's bundled packages from
  `node-v18.12.1-win-x64
ode_modules` into the component's `node_modules` (directory junctions); `sass` is bundled
  flattened, so link `node_modules\sass\sass` and set `NODE_PATH` to include `node_modules\sass`. If
  `component-server\components` is missing, link it to `component-server\js\components` (what `startCS.js` serves).
  Then `node startCS.js` (8002) and `gulp build` + serve `web` (8001), or `gulp start`.
- **Generated code to fix before use:** a hyphenated component name can produce an invalid JS identifier in
  `model/*-model.js`; generated `parseBeforeSave` / `parseForEditable` call the plain `payload` object as a function;
  `obx ui --ds` ignores the XDL child entity. Check with `skills/obbrn-customize/scripts/check_obx_component.py`.
- **JET patterns to avoid when hand-building a component (lesson L25):** no `oj-bind-if` / `oj-bind-for-each` directly
  inside `oj-form-layout` (give the conditional group its own form layout inside the `oj-bind-if`); a button whose text
  changes takes `label="[[...]]"`, not an `oj-bind-text` child. For a batch of lines, Oracle's teller screens (Multi BC
  Issuance) use an Entry Details form with Add Entry and a table of the added entries, not an inline editable grid.
- **XDL syntax** (from the generator's grammar): `entity Name {` fields `name String|int|long|float [required]
  size(n) default()` optionally followed by ` amount`, ` date`, ` text-area`, ` switch`, ` clob`,
  ` dropdown [{CODE:Label}{CODE:Label}]`, ` lov {id(f) title(t) endpoint(svc.method)}` `}`, then
  `relationship OneToMany {` `Parent to Child` `}`.

## 7. Modifying a base web component
- `obx ui --mb` asks for the base component name and creates `<base>-extended` with boilerplate and `db` scripts.
- **Rules:**
  - put added fields after the existing ones, or the responsive CSS can break;
  - prefer data segments for new fields;
  - before hiding or disabling a mandatory field, give it a value, or service calls fail.
- **Base component hooks,** needed so the extension loads:
  - HTML: `<!-- ko if: ifExtension --><name-extended data="{{base}}">`;
  - JS: `self.base = this`, and an `ifExtension` observable set to true when `requirejs` has the path
    `components/<name>-extended`, which then loads `components/<name>-extended/loader`. The extension's
    `bindingsApplied` places its fields after a base field id; `self.connected` calls `self.loadExtendedComponent`;
  - base JSON: `isExtensible`, `authMode`; extended JSON exposes `data` and `base`.
- **Pre / post methods:** for example `prenext` / `postnext` around the base `self.next`. Write them in the extended
  JS and expose them in its JSON. The hooks must exist in the app shell's common infrastructure.
- **In-scope data segment** (fields at any position): add the hooks in the base JS and HTML, run `obx ui --af`, add
  the field to `self.data` (`ko.observable`), subscribe it to the change handler, and place it with jQuery next to a
  base element id. The data is stored in a separate custom schema.
- **New column in a base table grid:** in the extended `bindingsApplied`, splice a column into
  `properties.data.columnArray` and refresh. For data in the table, write a custom projection service.
- **Task grids:**
  - **Extra columns:** clone the Free / My / Hold task components, define `self.additionalColumns` (`dataIndex`,
    `dataType`, `displayType`, `width`, `sortable`, `resizable`, `accessTo` states), and pass
    `additional-columns='{{additionalColumns}}'` to `fsgbu-ob-cmn-fd-work-list`.
  - **Extra buttons:** `self.extraButtons` (`label`, `icons`, `display`, `accessTo`) plus a method named after the
    label in lower case, `additional-buttons=...` in the HTML, and the method exposed in the JSON.
- **Process extensions** (`configJSON.js`): create `extended-components\js\components\common-extended\js\util\
  configJSON.js`, which `define`s on `cmn-util/configJSON` and adds `applicationObject.entityIdByProcessCode[...]`.
  Register it in `PRODUCT_EXTENDED_LEDGER` (type `config`, product `EXTENDED_COMPONENTS`).
- **Label changes:** create `<component>-util-extended\resources\<component>\nls\bundle.js`. It loads the base
  bundle through `ojL10n!`, overrides labels and returns `{ root: baseLabels }`. Register it in
  `PRODUCT_EXTENDED_LEDGER` (type `util`).
- **Customising an LOV result:** use service extensibility (section 5) to override the base method, or a custom
  projection service plus events for custom fields.
- **Endpoint override:** `PRODUCT_SERVICE_EXT_LEDGER` (new) makes an extension orchestrator endpoint take
  precedence over the product's. Product name and endpoint key must match the endpoint being extended, and the
  extension service needs a `PRODUCT_SERVICE_CTX_LEDGER` entry. Product flyway updates do not touch this table.

## 8. Lifecycle commands
- `obx service-update`: run in a service folder, give the release. It rewrites `build.gradle` to the new
  dependencies.
- `obx ui-update`: run in a component folder. It replaces the libraries and keeps the source. Then run
  `sh npm-link.sh`, `node startCS.js` (second tab) and `npm start`.
- `obx release`: lists the features of the installed OBX.
- **Process Workbench** (app UI):
  - list, create or modify a process and its stages, with drag and drop;
  - upload or export the JSON workflow DSL;
  - preview the flow diagram.

  A modified process gets version +1.

## 9. Additional fields on product data segments (Common Core, no code)
- **Screen:** Core Maintenance > **Additional Fields Maintenance**.
  - **Component name:** default `fsgbu-ob-cmn-ds-additional-fields`; the UI key is `<DataSegment>@<ProductCode>`.
  - **Product code:** the function code.
  - **Field metadata:** id, label, category, type, edit, mandatory.
  - **Validation metadata:** name, template (for example `compareFromToDates`), message, arguments.
- **Tables:**
  - `CMC_TW_ADDT_ATTR_MASTER`: work table; after approval (a different user), master;
  - `CMC_TM_SCREEN_DS_MAPPING`: maps the data segment to the function code;
  - `CMC_TB_ADDT_ATTR_DATA`: the values. In the payload they travel as `cmcAddlFields[]`.
- **Endpoints:** `CORE.GET_CMC_ADDITIONAL_ATTRIBUTES` (definition, `?uiKey=`) and `CORE.GET_ADDITIONAL_ATTRIBUTES`
  (saved values, `?uiKey=&dataReferenceKey=`).
- A screen whose data segments include the additional-fields component needs a definition for its own function code;
  a cloned screen does not inherit the source's (lesson L23).

## 10. Branch servicing (OBBRN / OBREMO) configuration tables
- **Action URL:**
  - `BRANCHCOMMON.SRV_TB_BC_ACTIONS_URL` holds the endpoint per function code and action (OPENCHECK, CREATE,
    OVERRIDE, REVERSAL, PENDING_APPROVAL, AUTHORIZE).
  - If one is missing, the error is `RM-BC-UR-01` (in `ERTB_MSGS`).
- **Static tags:**
  - `TRANSACTION.SRV_TB_TX_STATIC_TAGS` holds `TILL_TAGS`, `DRCR_TAGS` and `ACCOUNTING_TAGS` (JSON) per function code.
  - If they are missing, the transaction fails.
- **New transaction screen as a clone** (for example 1499 from 1401):
  - copy the rows in **SMS**: `SMS_TM_MENU`, `SMS_TM_MENU_DESCRIPTION`, `SMS_TM_SERVICE_ACTIVITY`,
    `SMS_TM_FUNCTIONAL_ACTIVITY`, `SMS_TM_FUNC_ACTIVITY_DETAIL`, `SMS_TM_ROLE_ACTIVITY`, `SMS_TM_UI_ACTIVITY`;
  - copy the rows in **Common Core**: `CMC_TM_SCREEN_CLASS`, `CMC_TM_SCREEN_DS_MAPPING`;
  - copy the rows in **Branch Common**: `SRV_TM_BC_FUNCTION_INDICATOR`, `SRV_TM_BC_FUNCTION_CODE`,
    `SRV_TM_BC_FUNCTION_PREF`, `SRV_TM_BC_FUNCTION_PREF_DTLS`, `SRV_TM_BC_BRANCH_ACCOUNTING`,
    `SRV_TM_MENU_CONFIG`, `SRV_TB_BC_ACTIONS_URL`;
  - copy the rows in **Transaction**: `SRV_TB_TX_STATIC_TAGS`;
  - **also (not in the OBX guide, lesson L21)** in **Branch Common**: `SRV_TM_BC_FUNCTION_INDICATOR_ROUTE_DTLS` (the
    Routing Hub route per function code and service sub-type, consumer `OBREMO_TELLER`; needed when
    `IS_ROUTING_ENABLED = Y`, otherwise `RM-AD-RH-01 Routing hub details are not maintained`),
    `SRV_TM_BC_EXT_API_SYS`, `SRV_TM_BC_ACC_ENT_RESTRICTION_DTLS`, `SRV_TM_BRANCH_STATIC_ACCOUNTING` (`FUNCTION_ID`).
  - **also (lesson L23)** in **Common Core**: the Additional Details definition when the source maps
    `...-add-additional-dtls`: `CMC_TM_ADDT_ATTR_MASTER` and `CMC_TW_ADDT_ATTR_MASTER` rows with
    `UI_KEY = fsgbu-ob-cmn-ds-additional-fields@<code>` (otherwise Save fails with GCS-COM-016). Search every schema for
    text values ending in `@<code>` as well: keys like this are invisible to a function-code column scan. Never copy
    `CMC_TB_ADDT_ATTR_DATA` (saved transaction values).
  - **How to find every row** (the list above can still be incomplete for another release or function):
    1. per schema, search the guide's tables for the source code, then follow the SMS chain that does not contain
       it: menu -> service activity -> UI activity (`CCA_NAME ...teller-transaction:<code>`), functional activity
       detail -> functional activity -> role grants;
    2. as a user that reads all schemas, count rows for the source and the new code in every function-code style
       column (`%FUNC%`, `FID`, `SCREEN_CLASS_CODE`); every "source has rows, new has none" in a setup table
       (`*_TM_*`, not logs `*_LOG*`, work tables `SRV_TW_*`, backups) must be cloned;
    3. check the new code first: the OBX example code (1499) can be pre-seeded with incomplete rows (lesson L22).
  - **Copy rules:** copy every column from the source rows with INSERT ... SELECT; rename IDs that contain the code,
    give GUID IDs new GUIDs (`SYS_GUID` formatted 8-4-4-4-12, written inline in SQL: a function declared in the
    PL/SQL block cannot be called from SQL, PLS-00231); rewrite the function code in action-URL paths
    (`/open/<code>`); keep advice / input-slip templates, accounting codes and roles as the source. Not copied: logs,
    `SRV_TW_*`, and child rows that belong to another function (for example `SRV_TB_TX_TLR_SESS_FNIDS`, where 1403
    has parent 1401).
  - **After the clone:** restart SMS, Common Core, Branch Common and the adapter service
    (`obremo-srv-adp-adapter-services` caches routing lookups), then log in again.
  - Check the scripts with `skills/obbrn-customize/scripts/check_obbrn_clone.py <folder>`.
- **Different logic per function code:**
  - the common teller code is the jar `obremo-srv-cmn-common-txn-<ver>.jar` **inside**
    `obremo-srv-cmn-transaction-services-<ver>.war` (`WEB-INF/lib`), not a separate deployment; the war's
    `weblogic.xml` has one `library-ref`: the shared library **`obremo-srv-ext-common-txn`** (verified on OBBRN
    14.7.0.8.0, war 8.22.48, jar 8.23.0);
  - that shared library supplies per-function-code classes `oracle.fsgbu.obremo.services.srv.transaction.service.
    FC<code>` implementing `IStep`: `StepImpl.getOperation(code)` / `getFinalOperation(code)` look up the Spring bean
    `"FC" + code` and, when it exists, run its steps (`onCashSubmitTillAcc`, `onFinalSubmit...`, reversal, approval)
    instead of the common ones; use this for charging, accounting or till handling. The shipped jar holds
    pass-through samples (for example `FC1401.onCashSubmitTillAcc` logs "custom Here ..." and calls the standard
    `CashService.onCashSubmitTillAcc`); a function code without an FC class uses the common steps. To add one, add the
    class to this jar and redeploy the shared library (then restart the transaction service).
  - **Writing an FC class (verified by compiling against OBBRN 14.7.0.8.0, 2026-11-30):** the sample classes are
    `@Component` + `@Scope(value = "request", proxyMode = ScopedProxyMode.TARGET_CLASS)`, implement `IStep` and
    `InitializingBean`, and take their collaborators by `@Autowired` field (`MainModel`, `HeaderDTO`, `Common`,
    `Utils`, `BranchCommon`, `SMS`, `TillManager`, `AccountingImpl`, `EJLogService`, `ErrorUtils`; `entityManager` is
    protected). Extending a sample (for example `FCxxxx extends FC1401`) keeps every step and lets you override only
    what changes (`onCashSubmitTillAcc()`, `onCashReversalTillAcc(AuthorizeTransactionModel)`).
  - The standard submit order (`CashService.onCashSubmitTillAcc`): `utils.setResponseModel`,
    `branchCommon.moveWorkDsToMainDs(mainModel, FALSE)`, `setTxnType("T")`, `common.ejId()`, `enrichment`,
    `validateRole`, balance / function / charge checks, `common.processing()` (errors, warnings, authorisation),
    `tillManager.tillVaultUpdate(mainModel, "N")`, `AccountingImpl.buildAccounting(...)`, `common.ejTxnLogging`,
    `utils.buildResponse`.
  - `buildAccounting` builds ONE Dr / Cr pair from the function's static tags. For several entries in one posting,
    build `HandOffModel` legs yourself (`module RT`, `amountTag DR_AMT` / `CR_AMT`, `drcrInd D` / `C`, account or GL,
    ccy, amount, trn code, dates, narration; `fcyAmount` / `exchRate` / `lcyAmount` for FX) in one
    `AccountingMasterModel` and call the public `accounting.setGLOrAccHandoffLeg(amm)` then
    `accounting.accountingCall(branchCommon, amm, common.buildHeadersNew())`: one hand-off, all or nothing.
  - Errors with their own text: `errorUtils.appendErrorWithTypeDesc(code, "E", text)` then
    `throw new BranchException()` (no message-table row needed).
  - **Compile with JDK 11 or later (`javac --release 11`)**: the product jars inside the war are class version 55
    (Java 11) although the sample FC classes are 52; a Java 8 `javac` fails with "class file has wrong version 55.0".
    Classpath: the extension jar, the war's `WEB-INF/lib/*` (with `obremo-srv-cmn-common-txn` and
    `obremo-srv-cmn-utility`) and `WEB-INF/classes`. Package by adding the class to a copy of the deployed extension
    jar.
- **New data segment in an existing screen** (example: a fourth segment in 1401):
  1. Run `obx xdl-gen` and generate a UI component (product family Oracle Banking Retail Mid Office; prefix
     `obx-vp` or `obx-ds`). Bind HTML to `self.payload`, use `oj-validation-group`, and save through
     `cmn-ct-datasegment` (no REST calls in the model). Expose `data` and `datatransferPayload` in the JSON.
  2. Generate the service (prefix `obremo_`); its script creates the data table.
  3. Register the segment: `PRODUCT_EXTENDED_LEDGER` (component script), a new row in `CMC_TM_SCREEN_DS_MAPPING`
     with `DS_CODE` = component name, and the endpoint in `PRODUCT_SERVICES_LEDGER` if the service is separate.
     Add `PRODUCT_SERVICES_CTX_LEDGER` for a new schema.
  4. Restart the plato servers, then deploy `extended-component.war` and the service.
- **New field in an existing base data segment** (example: `fsgbu-ob-remo-srv-ds-cash-deposit`):
  1. Run `obx ui --mb`, and add the HTML, JS and JSON hooks in the base and the extended component.
  2. Add a CLOB column `ADDITIONAL_FIELDS` to the service's work and main tables, an `additionalFields` String with
     `@Column` in the entities and the model, and a `PRODUCT_EXTENDED_LEDGER` row.
  3. Redeploy the service, the extended war and the app shell.
