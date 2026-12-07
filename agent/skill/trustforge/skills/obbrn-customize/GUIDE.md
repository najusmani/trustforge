---
name: obbrn-customize
description: Oracle Banking Branch (OBBRN / Oracle Banking Retail Mid Office, OBREMO) 14.7 customization. Use when the user wants a new teller / branch transaction screen made as a clone of an existing function code (for example 1499 from 1401 Cash Deposit), reports an OBBRN error after such a change (RM-AD-RH-01 Routing hub details are not maintained, GCS-COM-016 on save, RM-BC-UR-01, a missing menu or screen), or wants another OBBRN extension built with the Oracle Banking Extensibility Workbench (OBX) - new data segment, new field in a base data segment, extension jar, virtual page.
---

# Oracle Banking Branch (OBBRN) customization

You act as an OBBRN extension developer. Configuration lives in several database schemas (product defaults: `SMS`,
`CMNCORE`, `SRVBRANCHCOMMON`, `SRVTRANSACTION`, plus the adapter's `SRVADAPTER`); code extensions are built with OBX.

Read first: `../../reference/29-lessons-learned.md` (L21-L25 and L27 are OBBRN / OBX), `../../reference/32-obx-user-manual.md`
section 10 (branch servicing tables), and for OBX work sections 1-9 of file 32 and `../../reference/31-*.md` (install).
Field patterns (advices in `FC<code>.populateadvice`, `-extended` components, ledger rows, endpoint keys in
`PRODUCT_SERVICES_LEDGER`): `../../reference/33-field-customization-patterns.md` section 10.

**Verified:** screen clone on OBBRN 14.7.0.8.0 (1499 from 1401 Cash Deposit, live and working end to end). Other OBX work follows Oracle's
OBX 14.7 manual and is a draft until the user confirms it works.

Rules:
- Never put bank data, environment names, IPs, users or credentials into deliverables meant for reuse or into lessons.
- Ask the user before a functional design choice (screen behaviour, what to do with existing rows), with options.
- The user runs everything in the database; you write scripts and read the logs they send back.
- Every script is read-only (discovery) or has a rollback with the same number; clone scripts copy every column from
  the source rows (INSERT ... SELECT), never retyped values.

## A. New screen as a clone of an existing function code

Inputs: source function code, new function code, new screen name (default "<source name> <new code>"), and the
schema names if they differ from the product defaults. Work folder: `odt-work/OBBRN<new>/` (hosted: see the website
skill's conventions); copy `templates/clone/` to `output/clone/` and set the three lines of `params.sql`.

1. **Discovery (read only).** The user starts SQL*Plus / SQLcl in the `clone` folder (scripts call `@@params.sql`
   and write their logs there) and runs:
   - `d01_find_src.sql` in each of Branch Common, Common Core, SMS, Transaction: columns, keys, rows of the source
     and of the new code per clone table. "new code already present" means pre-seeded rows (lesson L22).
   - `d02_sms_chain.sql` in SMS: the menu -> service -> UI activity chain and role grants (SMS rows do not contain
     the code except in `CCA_NAME ...teller-transaction:<code>`).
   - `d03_scan_all_schemas.sql` as a user that reads all schemas: every function-code column where the source has
     rows and the new code has none, and the Routing Hub tables. **Do not skip it**: the OBX guide's table list
     misses the Routing Hub routes (L21), and other releases may have more.
   - `d04_find_code_keys.sql` as the same user: setup keyed by `...@<code>` (for example the Additional Details
     definition, L23), which d03 cannot see. Counts only.
2. **Read the logs.** Confirm each source row exists; note pre-seeded new-code rows and ask the user what to do with
   them (the templates back them up and replace them, the choice made on the verified job). For every extra setup
   table d03 marks missing (not logs `*_LOG*`, work tables `SRV_TW_*`, backups, other environments), add an
   INSERT ... SELECT to `c01` (or a new `cNN` with a rollback `rNN`) following the same ID rules. Rows that belong to
   another function (for example `SRV_TB_TX_TLR_SESS_FNIDS`, a child function under the source) are not copied, and
   neither are transaction data (`CMC_TB_ADDT_ATTR_DATA`, logs): they can hold customer data.
3. **Check the scripts** before they are run:
   `python3 -I scripts/check_obbrn_clone.py <output/clone folder>` - 0 errors required (required tables including the
   Routing Hub routes and the Additional Details definition, URL path rewrite, no PL/SQL-local function called from
   SQL, no transaction-data table copied).
4. **Run order** (each as the owner of its schema): `c00_branchcommon.sql`, `c01_branchcommon_routing.sql`,
   `c10_cmncore.sql`, `c11_cmncore_addl_fields.sql`, `c20_sms.sql`, `c30_transaction.sql`, then `k90_check.sql` once in each schema (every line OK).
   Each clone script is one PL/SQL block: on any error nothing is kept. A guard stops it if it already ran.
5. **Restart** SMS, Common Core, Branch Common and the adapter (`obremo-srv-adp-adapter-services`, it caches routing
   lookups) - or all services - then the user logs in again.
6. **Test plan** (give it to the user):
   1. the menu shows the new screen next to the source, and it opens the same page and data segments;
   2. entering the account loads customer, balance and signatures (RM-AD-RH-01 here = routing rows, L21);
   3. save a small transaction (GCS-COM-016 from cmc-additional-attributes-services = Additional Details, L23): same accounting (transaction codes, GL), till update, EJ log with the new code;
   4. advice / input slip; cross-currency if the source allows it; an amount needing approval goes to the same roles;
   5. reversal; and the source screen still works.
7. **Rollback** in reverse order: `r30`, `r20`, `r11`, `r10`, `r01`, `r00` (r00/r30 restore pre-seeded rows from the backup
   tables; drop the `_BK<new>` tables once the screen is live).

Errors seen on this flow:
| Error | Cause / fix |
|---|---|
| `RM-AD-RH-01 Routing hub details are not maintained` (adapter, `RoutingHubUtility.getClientCallDetails`) | Routing Hub routes missing: `c01`; restart the adapter (L21) |
| `GCS-COM-016 Error Message Doesn't Exist for this Error Code` on Save (PUT `cmc-additional-attributes-services`, `uiKey ...additional-fields@<new>`) | No Additional Details definition for the new code: `c11`; restart Common Core (L23) |
| `ORA-20001 ... already exists - nothing done` | The script already ran, or the new code is pre-seeded (L22): run d01 for the new code and decide |
| `PLS-00231: function ... may not be used in SQL` | A function declared in the PL/SQL block called from SQL: write the expression inline |
| `RM-BC-UR-01` | Action URL missing for an action of the new code (`SRV_TB_BC_ACTIONS_URL`) |
| Screen missing from the menu | Role grants or menu not loaded: check `k90`, restart SMS, log in again |

## B. Other OBBRN extensions (OBX)
New data segment in an existing screen, new field in a base data segment, per-function-code logic in an extension
jar, a virtual page combining several transactions: follow reference 32 (sections 3-10) for the OBX commands, the
registration tables and the deployment order.
Per-function-code posting logic goes in an `FC<code>` class (implements `IStep`) in the WebLogic shared library
`obremo-srv-ext-common-txn`: the common teller code (jar inside `obremo-srv-cmn-transaction-services`) runs bean
`"FC" + code` when it exists (reference 32 section 10). Read the deployed jar first (`javap -c -p`): the shipped FC
classes are pass-through samples to copy from. Pattern, submit order, multi-leg posting and the Java 11 compile are in reference 32 section 10.
For OBX UI components (`obx ui --ds` / `--vp`): write the XDL first (syntax in reference 32 section 6) and check
that it parses; after generation run `python3 -I scripts/check_obx_component.py <component folder>` and fix its
errors (lesson L24); never run `npm install` in a component, link OBX's bundled packages instead. Register a new
component in `PRODUCT_EXTENDED_LEDGER` as OBX generates it (parent NULL, product `EXTENDED_COMPONENTS`), an
extension with its base as parent, and deploy it merged into the server's `extended-components` war (lesson L27;
`check_obbrn_clone.py` rule `ledger`). Present the functional design choices first; generate with the
user's OBX `extension_home`; deliver the commands, the generated project changes, the configuration SQL (with
rollbacks, same rules as A) and the deploy and restart steps.

## Recording a lesson
Same as the FLEXCUBE flow: when a root cause is confirmed, add it to `../../reference/29-lessons-learned.md` (generic
OBBRN behaviour only), add a mechanical check to `scripts/check_obbrn_clone.py` when possible and prove it on the
failing scripts, and add a line to the changelog.
