# Quality.Disposition.ChangeItemTracking

Changes the lot, serial or package number, or the expiration date, of the failed or passed quantity of one inspection through Microsoft's standard Quality disposition (`Change Item Tracking`, codeunit `Qlty. Disp. Change Tracking`). It creates an item reclassification line, or a warehouse reclassification line at a location with directed put-away and pick, in the batch named in Quality Management Setup. `postImmediately=true` posts it in the same call.

Identify the exact inspection, including its re-inspection, with `inspectionSystemId`. The inspection must name a lot, serial or package number; this type does not add tracking to untracked stock. Send at least one of `newLotNo`, `newSerialNo`, `newPackageNo` (each up to 50 characters) or `newExpirationDate` (`YYYY-MM-DD`), plus `quantityBasis` (`failed` or `passed`) and `confirm=true`. Optional `quantity` (a positive base quantity) replaces the basis quantity; see Quantity limit. Optional exact `sourceLocationCode` (10 characters) and `sourceBinCode` (20) constrain the standard source selection; filter syntax is refused. `postImmediately` defaults to false (prepare only).

```json
{"type":"Quality.Disposition.ChangeItemTracking","data":{"inspectionSystemId":"<inspection-SystemId>","quantityBasis":"failed","newLotNo":"LOT-QA-01","confirm":true,"expectedCount":1}}
```

The response states `posted` and lists what this call created: `journalLines` (with the current and new lot, serial, package number and new expiration date), `warehouseJournalLines`, and after posting `ledgerEntries` (the outbound and inbound transfer entries) and `warehouseEntries`.

**Quantity limit.** A quantity above a limit is refused with `PreconditionFailed` and `parameter` = `quantity`; `expected` names the highest accepted quantity. Nothing is written.

- The quantity, sent or taken from `quantityBasis`, cannot be larger than the stock on hand.
- The inspected quantity is not a limit: Microsoft changes the expiration date of a lot only for its whole remaining quantity, which can be more than was inspected.
- Stock on hand is the base quantity of the item, variant and lot, serial or package number at the location and bin. Reservations, picks and waiting journal lines are not subtracted. When the stock is in several bins, the limit is their sum without receive bins and the adjustment bin.
- The rule is the same with `postImmediately` true and false. A line can no longer be prepared before the goods are in stock. This type does not check again when a prepared line is posted later, and several prepared lines together can exceed the stock.
- When neither the request nor the inspection has a location and the stock is in several bins, Business Central can refuse with its own message instead. Nothing is written then either.

Refusals before any change return typed errors with `parameter`, `expected` and `nextStep`: no new value, a value over 50 characters, a malformed date, a missing or malformed `inspectionSystemId`, `confirm` not true, unknown keys, filter syntax, an unknown inspection, an untracked inspection, a zero quantity and a quantity above the stock. Microsoft refusals (missing reclassification batch, or a new expiration date for only part of a lot: Microsoft changes the date of a lot only for its whole remaining quantity) and any late failure leave neither lines nor entries.

The caller needs `BIFROST QM Full ori` and the standard Microsoft item journal, item tracking and posting permissions; no Microsoft permission is elevated. The Read and base roles are refused.

This is **not idempotent**. A repeated request that only prepares lines adds lines again. Posted entries change the identity of stock and cannot be undone by the call. There is no delete type and no undo type.

**A posted call is not posted twice.** With `postImmediately: true` the app records the posting. The same call for the same inspection (same quantity basis and quantity, source, new lot, serial and package number and new expiration date) is refused with `PreconditionFailed` on `inspectionSystemId`; the message says when it was posted and nothing changes, so a caller who lost the answer can send the call again. `confirm` and `expectedCount` do not count. A call with another source, quantity or new number is posted. To make the same change once more, post it in the item reclassification journal in Business Central. Postings made before this version are not recorded.

Microsoft's ordinary quality posting commits before individual lines. The wrapper binds standard posting with commit suppression and prohibits explicit commits, so a refusal rolls back line creation and posting together. With `Omit Commit`, the calling extension owns the transaction. No trial, licence, consent or external-provider state is changed.

Foundation applies its irreversible-operation preview: `expectedCount` counts the one inspection (send `1`). Any other value is refused before any change. With Require Confirmation for Irreversible Messages enabled in Bifrost Setup (on by default), omitting `expectedCount` reads the count and changes nothing. This does not replace `confirm=true`.

The request is checked before this question. A wrong request gets the same refusal with and without `expectedCount`, also when the count is wrong. `ConfirmationRequired` therefore means that the checks passed, and its text names the inspection number (and the re-inspection number, if any). It does not guarantee that the call will succeed: Business Central applies its own checks of setup, permissions and stock when the call runs, and can still refuse it.
