---
name: trustforge
description: Oracle FLEXCUBE UBS and Oracle Banking Payments 14.6/14.7 ODT (RAD Tool / Development Workbench) customization, and Oracle Banking Branch (OBBRN) 14.7 customization (new teller screens cloned from an existing function code, OBX extensions) - new screens and radxml, CUSTOM-layer changes to Oracle KERNEL functions, radxml review against ODT load/save rules, CUSTOM hook packages and release JS, static data and DDL, Silent ODT configs, and ODT questions answered from Oracle's ODT guides. Use for any FLEXCUBE / OBPM / OBBRN / ODT / radxml / RAD / OBX task.
---

# TrustForge: FLEXCUBE ODT and Oracle Banking Branch customization

This skill folder holds everything needed for FLEXCUBE ODT work and Oracle Banking Branch (OBBRN) customization. Paths below are relative to this folder.

**FSD or BRD uploaded** (`.docx` / `.pdf` in `/mnt/session/uploads/`): read it first, for every job type, with
`python3 -I skills/odt-customize/scripts/read_doc.py <file> --out /workspace/input/text/`, then follow
`skills/odt-customize/GUIDE.md` step 1 (requirements numbered with their FSD section, one message with only the open
points and the objects to upload). Old `.doc` / `.rtf`: ask for `.docx` or PDF. Screenshots inside it are not read:
ask for their content as text when it matters.

## Pick the guide for the job
| Job | Read first |
|---|---|
| Customize an existing function, or create a new screen (end to end) | `skills/odt-customize/GUIDE.md` (it calls the others) |
| Design, edit or review a radxml | `skills/odt-radxml/GUIDE.md` |
| CUSTOM hook package (`<MOD>PKS_<FID>_CUSTOM`) or release JS (`<FID>_CUSTOM.js`) | `skills/odt-hook-code/GUIDE.md` |
| Labels, DDL, launch-form nodes, upload tables, error messages | `skills/odt-static-data/GUIDE.md` |
| Silent ODT (bulk generation, refresh, SOAP/REST) | `skills/odt-silent/GUIDE.md` |
| Oracle Banking Branch (OBBRN / OBREMO): new teller screen cloned from a function code, OBBRN errors (RM-AD-RH-01 ...), OBX extensions | `skills/obbrn-customize/GUIDE.md` |
| OBX UI component (new data segment / virtual page, `-extended` component), OBX service or `FC<code>` logic, OBX review | `skills/obbrn-customize/GUIDE.md` section B, with `reference/32-obx-user-manual.md` and `reference/33-field-customization-patterns.md` section 10 |
| OBX / OBBRN question | `reference/31-*.md`, `32-*.md`, `33-*.md` section 10, lessons L21-L25 and L27 |
| How the application works inside (request path, JS hook calls, OBPM extension keys and their interfaces) | `reference/34-application-ear-internals.md`, `reference/35-obpm-extension-keys.md` |
| A question about ODT | `reference/INDEX.md`, then `reference/00-cheat-sheet.md`, then only the files INDEX.md points to |

Knowledge base: `reference/` (condensed from Oracle's ODT 14.7 guides; `27-radxml-format.md` and
`28-extending-kernel-function.md` are verified against real ODT saves on FCUBS 14.7.0.6.0).

## Scripts (Python 3, standard library only)
Run from this folder with `python3 -I`:
- `skills/odt-radxml/scripts/check_radxml.py <file>` - check a radxml against ODT load/save rules (merges layers like ODT)
- `skills/odt-radxml/scripts/radxml_merge.py <file>` - merge KERNEL/CLUSTER/CUSTOM like ODT; proves a CUSTOM delta changes no kernel value
- `skills/odt-radxml/scripts/gen_radxml.py <spec.json> <out.xml> [--release CODE]` - generate a NEW function's radxml from a JSON spec
- `skills/odt-radxml/scripts/make_skeleton.py` - rebuild the tag skeleton from other ODT saves
- `skills/odt-customize/scripts/check_odt_zip.py <FID>_RAD.ZIP [--custom-body <body.sql>]` - check an ODT-generated zip
  before deploy (missing amendable/label/LOV/menu INCs, data sources, ODT's empty CUSTOM body stub)
- `skills/obbrn-customize/scripts/check_obbrn_clone.py <folder>` - check OBBRN clone scripts before the user runs them
  (every required table incl. Routing Hub routes, URL path rewrite, PLS-00231, `PRODUCT_EXTENDED_LEDGER` rows); templates in `skills/obbrn-customize/templates/clone/`
- `skills/obbrn-customize/scripts/check_obx_component.py <component folder>` - check a generated OBX UI component
  (generated-code bugs, harness links, JET form-layout patterns)
- `skills/odt-hook-code/scripts/check_release_js.py <FID>_CUSTOM.js [--kernel <FID>_KERNEL.js]` - run on every release
  JS before delivering it (hooks without `return true`, functions defined twice, event names the framework never
  calls, CUSTOM hooks a kernel hook blocks; lesson L28)
- `skills/odt-customize/scripts/ear_lookup.py <ear|jar|war> --class X | --string X | --key KEY` - look up classes,
  interfaces (with `javap`) and extension keys in an uploaded application EAR / jar
- `skills/odt-hook-code/scripts/check_plsql_body.py <body.sql>` - run on every package body before delivering it
  (declarations after a procedure = PLS-00103, IF/LOOP/parenthesis balance, END names, COMMIT in a screen hook;
  warnings for swallowed errors and environment values in code); not a compiler

## Known problems first
`reference/29-lessons-learned.md` lists problems already met in real deployments. Read it before delivering, and
search it first whenever the user reports an error (an error code such as `ST-AMND-002`, a log, a failed compile).

## Hosted-workspace conventions (these override the guides' file locations)
- The user's files are mounted read-only under `/mnt/session/uploads/`.
- Work in `/workspace/odt-work/<FID>/` (copy inputs to `input/`, build into `output/`).
- Every deliverable the user should download goes to `/mnt/session/outputs/` (keep the guides' output layout under it:
  `DESIGN.md`, `CHANGES.md`, `odt-steps.md`, `radxml/`, `db/`, `js/`, `silent/`).
- Use the release code (patch version) the user typed for every element you tag; never invent one.
- 14.7.0.6.0 is verified; for 14.6 or other 14.7 patches, say the output is a draft to confirm in ODT.
- OBBRN jobs: work in `/workspace/odt-work/OBBRN<new code>/`; deliver the clone folder (templates with `params.sql` set,
  plus any extra scripts) to `/mnt/session/outputs/clone/`. The user runs the scripts and uploads the logs; read them
  before writing the next step. Never put the bank's IPs, users or schema data into lessons.
- When the user uploads an ODT-generated zip (`*_RAD.ZIP`), run `check_odt_zip.py` on it (with `--custom-body` pointing at
  the hand-written body you delivered, if any) before giving deploy steps, and report its errors and warnings.
- New lessons: you cannot change this skill. When you confirm a root cause that `reference/29-lessons-learned.md` does not
  cover, write it to `/mnt/session/outputs/LESSON.md` in that file's lesson format (generic ODT behaviour only: no bank
  names, data values, environment names or credentials). TrustRoute reviews these and adds them to TrustForge.
