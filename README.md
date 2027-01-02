# Bifröst Quality Management

`Quality.Inspection.AddPicture` replaces an open inspection's most recent JPEG, PNG or BMP picture from base64 or an owned Foundation staged upload (maximum 1 MiB). See [English](app/docs/en-us/AddPicture.md) / [íslenska](app/docs/is-is/AddPicture.md).

**App name:** Bifrost Quality Management
**Publisher:** Origo — **Version:** 28.0.0.0 — **Target:** Cloud (BC 28.5, runtime 17.0)
**App ID:** `d3ca6790-e2c1-44c1-a026-fd75a3f5b52d` — **Test app ID:** `9193f6a2-0926-49bb-9fec-3c36a60c8b0e`
**Object ID range:** 10035235–10035334 (tests 97200–97299) — **Namespace:** `Origo.Bifrost.QualityManagement`

Bifrost Quality Management makes Microsoft's **Quality Management** app callable from outside Business Central through
Bifröst message types, so an agent can operate it end to end. It is built on the same basis as
[Bifrost Subscription Billing](https://github.com/businesscentralal/bc-origo-bifrost-subscription-billing).

**Microsoft source:** <https://github.com/microsoft/BCApps/tree/main/src/Apps/W1/Quality%20Management>

**Message types:** `Quality.Inspection.FindForRecord` reads inspections for a source record, item or tracking number through Microsoft matching rules; see [FindForRecord](app/docs/en-us/FindForRecord.md) ([íslenska](app/docs/is-is/FindForRecord.md)). `Quality.Inspection.Create` creates or resolves an inspection using Microsoft generation rules, optionally selecting a template; `Quality.Inspection.CreateReinspection` creates the next inspection revision through the native action; `Quality.Report.Print` renders the Certificate of Analysis, Non-Conformance or general inspection report as a PDF and returns it through Foundation staging (see the [guide](app/docs/en-us/PrintReport.md), [íslenska](app/docs/is-is/PrintReport.md)); `Quality.Inspection.Reopen` reopens an inspection through the native Microsoft action; `Quality.Template.Copy` copies an inspection template with its lines to a new template code through the standard Copy Template report; `Quality.Inspection.SetTestValue` validates a named test value and recalculates the open inspection result; `Quality.Disposition.CreatePurchaseReturn` creates a purchase return through the native disposition workflow; `Quality.Disposition.MoveInventory` uses Microsoft's standard disposition interface with explicit confirmation and optional atomic reclassification posting; it is not idempotent: a repeated preparation adds lines, and the same posted call sent again is refused; `Quality.Disposition.CreateTransferOrder` creates unposted transfer orders for the inspected stock (for example to a quarantine location) through the standard disposition, also not idempotent; `Quality.Disposition.CreateNegativeAdjustment` writes off the failed or passed quantity with a negative inventory adjustment, left in the journal or posted now; posting reduces stock, so it is irreversible and not idempotent; a repeated preparation adds lines, and the same posted call sent again is refused; `Quality.Disposition.ChangeItemTracking` changes the lot, serial or package number or the expiration date of the inspected stock with a reclassification journal, prepared or posted; posting changes stock identity, so it is irreversible and not idempotent; the same posted call sent again is refused. See the contract guides for [inspection creation](app/docs/en-us/CreateInspection.md) ([íslenska](app/docs/is-is/CreateInspection.md)), [test values](app/docs/en-us/SetTestValue.md) ([íslenska](app/docs/is-is/SetTestValue.md)) [inventory movement](app/docs/en-us/MoveInventory.md) ([íslenska](app/docs/is-is/MoveInventory.md)) [transfer orders](app/docs/en-us/CreateTransferOrder.md) ([íslenska](app/docs/is-is/CreateTransferOrder.md)), [negative adjustment](app/docs/en-us/CreateNegativeAdjustment.md) ([íslenska](app/docs/is-is/CreateNegativeAdjustment.md)) and [item tracking change](app/docs/en-us/ChangeItemTracking.md) ([íslenska](app/docs/is-is/ChangeItemTracking.md)), or read the live contract with `Help.Implementation.Get`.

Foundation discovers this app on **Bifrost Setup** through its application registry. All setup notifications stay on that Foundation page. Quality Management has no setup page of its own.

Assign `BIFROST Quality ori`, `BIFROST QM Full ori` or `BIFROST QM Read ori` alongside the appropriate Foundation role. Foundation Full and Read already include the matching Quality Management set. The Full role grants inspection creation, template copy, reopen, test-value, purchase-return, re-inspection and inventory disposition execution and includes Microsoft `QltyMgmt - Admin` and `QltyMgmt - Inspector` permissions. Microsoft `ReopenInspection` still requires the Quality Admin & Supervisor role, or SUPER, to be assigned to the user. Callers also need native source-record permissions and, for purchase returns and inventory movements, the native purchase-document or inventory permissions for the documents they touch. The base and Read roles grant registration and permission-safe Reopen discovery; the Reopen capability marker is read-only, so the action remains disabled. Dedicated empty capability tables enforce the app Full grant even when a Foundation API role grants wildcard codeunit execution. Neither role grants these write operations.

The app manifest exposes the `quality-management` documentation entry in English and Icelandic. The complete object allocation is recorded in [.claude/CLAUDE.md](.claude/CLAUDE.md).

---

## Object ranges

| Object | Range |
| --- | --- |
| App (`app/`) | 10035235-10035334 |
| Test app (`test/`) | 97200-97299 |

---

## Message types

| Type | Effect | Retry behavior | Help |
| --- | --- | --- | --- |
| `Quality.GenerationRule.Schedule` | Creates one scheduled-inspection job, on hold unless activated | Duplicate group jobs refused; expectedCount counts one job | [English](app/docs/en-us/ScheduleGenerationRule.md) · [Íslenska](app/docs/is-is/ScheduleGenerationRule.md) |
| `Quality.Inspection.Reopen` | Reopens an inspection through Microsoft `ReopenInspection` | Idempotent; an already open inspection stays open | [English](app/docs/en-us/Reopen.md), [íslenska](app/docs/is-is/Reopen.md) |
| `Quality.Setup.EnsureDefaults` | Creates the missing default setup, number series, results and shipped source configurations through Microsoft `Qlty. Auto Configure.EnsureBasicSetupExists` | Idempotent; only creates missing items, a second call creates nothing | [English](app/docs/en-us/EnsureDefaults.md), [íslenska](app/docs/is-is/EnsureDefaults.md) |
| `Quality.Template.Copy` | Copies a template with all lines and result conditions to a new code through report `Qlty. Inspection Copy Template` | Not idempotent; a retry with the same target is refused because it exists | [English](app/docs/en-us/CopyTemplate.md), [íslenska](app/docs/is-is/CopyTemplate.md) |
| `Quality.Disposition.CreatePurchaseReturn` | Creates an unposted purchase return for the failed quantity | Not idempotent; a retry can create another return | [English](app/docs/en-us/CreatePurchaseReturn.md), [íslenska](app/docs/is-is/CreatePurchaseReturn.md) |
| `Quality.Report.Print` | Renders an inspection report as a PDF and stages it; changes no business data | Read; each call stages a new PDF | [English](app/docs/en-us/PrintReport.md), [íslenska](app/docs/is-is/PrintReport.md) |
| `Quality.Disposition.ChangeItemTracking` | Changes lot, serial, package number or expiration date of the inspected stock through a reclassification journal, prepared or posted | Not idempotent; posted changes are irreversible, and the same posted call sent again is refused | [English](app/docs/en-us/ChangeItemTracking.md), [íslenska](app/docs/is-is/ChangeItemTracking.md) |
| `Quality.Inspection.CreateReinspection` | Creates the next revision of a quality inspection | Not idempotent | [English](docs/en-us/quality-inspection-create-reinspection.md), [íslenska](docs/is-is/quality-inspection-create-reinspection.md) |

## Documentation

- Re-inspection request, effects and retry behavior: [English](docs/en-us/quality-inspection-create-reinspection.md) / [Íslenska](docs/is-is/quality-inspection-create-reinspection.md).
- The live contract is available through `Help.Implementation.Get` for `Quality.Inspection.CreateReinspection`.

All public documentation lives in the [businesscentralal/bifrost](https://github.com/businesscentralal/bifrost)
site repository and is published at <https://docs.bifrost.origo.is>.

| What | Where |
| --- | --- |
| Product documentation | <https://docs.bifrost.origo.is/en-us/quality-management/> |
| Bifröst documentation home | <https://docs.bifrost.origo.is> |
| Release notes | [CHANGELOG.md](CHANGELOG.md) |

---

## Dependencies

| App | ID | Publisher | Version |
| --- | --- | --- | --- |
| Bifrost Foundation | `7505e808-6e52-4b96-a328-82573391297a` | Origo | 28.0.5.590 |
| Quality Management | `bc7b3891-f61b-4883-bbb3-384cdef88bec` | Microsoft | 28.5.0.0 |

---

## Repository layout

| Folder | Content |
| --- | --- |
| `app/` | The AppSource app (`Bifrost Quality Management`), registration, disposition and permissions |
| `test/` | Test app (`Bifrost Quality Management - Tests`) |
| `tools/` | Pipeline guard scripts |
| `.AL-Go/`, `.github/`, `.alpaca/` | AL-Go for GitHub / COSMO Alpaca pipeline configuration |

`Quality.Inspection.SetTestValue` returns typed input, access, not-found and status refusals with `parameter`, `expected`, `nextStep` and the received value when available. Recovery guidance is available in English and Icelandic. Native Microsoft validation and transaction rollback are preserved.

- [`Quality.Disposition.CreatePutAway`](app/docs/en-us/CreatePutAway.md) — create an internal or warehouse put-away without registration; [íslenska](app/docs/is-is/CreatePutAway.md).
