---
title: Quality.Setup.EnsureDefaults
audience: developer, admin
keywords: quality, setup, defaults, number series, results, source configuration
locale: en-us
---

```json
{"type":"Quality.Setup.EnsureDefaults","data":{"expectedCount":28}}
```

Creates the default Quality Management setup that is missing in the current company. It calls Microsoft's public `Qlty. Auto Configure.EnsureBasicSetupExists(false)`, the routine Microsoft runs when the app is installed. Use it in a company that was created after Quality Management was installed.

It only creates missing items. Existing records and field values are never changed, reset or deleted.

| Optional key | Value |
| --- | --- |
| `expectedCount` | Number of missing top-level items the call will create |

**Count unit.** One for each missing item: the setup record (1), the `QLTYDEFAULT` number series only when setup `Quality Inspection Nos.` is blank and the series is missing (1), the default results `INPROGRESS`, `FAIL` and `PASS` only when no result exists (3), and each missing shipped source configuration (1 each; Business Central 29.0 ships 23). An empty company therefore counts 28. The number comes from your own preview: call without `expectedCount` in the same company and send the number it asks for, because another company or a later Business Central version can give another number. Re-added field-mapping lines (`mappingLinesAdded`) and the assignment of an existing `QLTYDEFAULT` series to a blank setup field (`numberSeriesAssigned`) are reported but not counted.

**Preview.** With Require Confirmation for Irreversible Messages enabled, a call without `expectedCount` is refused with `ConfirmationRequired`; the message lists the missing items and nothing changes. Send the listed count to run. A different count is refused with `ConfirmationMismatch` before any change. With that setting disabled, a call without `expectedCount` runs. When nothing is missing at all, a call without `expectedCount` runs and returns an empty `created` list. When only uncounted changes remain (an existing `QLTYDEFAULT` series to assign, or any missing mapping line to re-add), the call is still refused with `ConfirmationRequired` and nothing changes; send `expectedCount: 0` to run.

**Response.** `created` lists the items created by the call, `existing` the items that were already there, and `skipped` lists `result` with the reason `results exist` when any result exists (then no default result is created). A deleted shipped source configuration counts as missing and is created again.

**Transaction.** Microsoft commits inside the routine; that Commit is ignored, so a failure rolls back everything the call created. After the call the type compares what was created with the preview and rolls back with `BusinessCentralError` if they differ. Unknown keys are refused with `UnknownParameter`.

**Permissions.** Assign `BIFROST QM Full ori` (it includes Microsoft `QltyMgmt - Admin`) with a Foundation processing role. The user also needs write access to `No. Series` and `No. Series Line`, which `QltyMgmt - Admin` does not grant; a base role such as `D365 BUS FULL ACCESS` does. The Read and base sets cannot run this type.

**Not available.** Resetting a shipped source configuration: Microsoft's reset, delete and "is shipped" procedures are internal in Business Central 29.0.
