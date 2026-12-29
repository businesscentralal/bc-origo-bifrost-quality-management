# Quality.Disposition.MoveInventory

Moves the failed or passed quantity of one inspection through Microsoft's standard Quality disposition interface. It creates item or warehouse reclassification lines, internal movements or movement worksheet lines. `postImmediately=true` posts reclassification immediately. Worksheet and internal movement methods prepare only.

Identify the exact inspection, including its re-inspection, with `inspectionSystemId`. Send `quantityBasis` (`failed` or `passed`), `method` (`automatic`, `itemReclassification`, `warehouseReclassification`, `movementWorksheet`, `internalMovement`), a destination location and/or bin, and `confirm=true`. Optional exact `sourceLocationCode` (10 characters) and `sourceBinCode` (20) constrain the standard source selection; filter syntax is refused. Destination limits are 10 and 20 characters. Unknown keys, malformed values and missing required keys are refused before any movement. `postImmediately` defaults to false.

```json
{"type":"Quality.Disposition.MoveInventory","data":{"inspectionSystemId":"<inspection-SystemId>","quantityBasis":"failed","method":"itemReclassification","destinationLocationCode":"QUARANTINE","confirm":true,"expectedCount":1}}
```

The caller needs `BIFROST QM Full ori` and the standard Microsoft permissions for the selected inventory operation. The Full role includes Microsoft's `QltyMgmt - Inspector` permissions; no other inventory permissions are elevated. Microsoft validates inventory, locations, bins and movement setup. The inspection's Pass Quantity or Fail Quantity must be positive. Use the help contract for the exact response fields.

This is **not idempotent**. A repeated request that only prepares lines adds another movement. Posted entries affect inventory and cannot be undone by the call.

**A posted call is not posted twice.** With `postImmediately: true` the app records the posting. The same call for the same inspection (same quantity basis and quantity, method, source and destination) is refused with `PreconditionFailed` on `inspectionSystemId`; the message says when it was posted and nothing changes, so a caller who lost the answer can send the call again. `confirm` and `expectedCount` do not count. A call with another source, destination, quantity or method is posted. To move the same quantity the same way once more, post it in the item reclassification journal in Business Central. Postings made before this version are not recorded.

Microsoft's ordinary quality posting commits before individual lines. The wrapper binds standard item/warehouse posting with commit suppression and prohibits explicit commits during the disposition. A business refusal rolls back line creation and posting together. Normal success commits once through the isolated wrapper. With `Omit Commit`, the calling extension owns the transaction and rollback. No trial, licence, consent or external-provider state is changed.

Foundation also applies its standard irreversible-operation preview: send `expectedCount=1` for the single inspection. A stale count is refused before movement. This does not replace `confirm=true`.

The request is checked before this question. A wrong request gets the same refusal with and without `expectedCount`, also when the count is wrong. `ConfirmationRequired` therefore means that the checks passed, and its text names the inspection number (and the re-inspection number, if any). It does not guarantee that the call will succeed: Business Central applies its own checks of setup, permissions and stock when the call runs, and can still refuse it.

A missing, empty, non-text, malformed or zero `inspectionSystemId` returns `MissingParameter`, with `parameter=inspectionSystemId` and a translated `nextStep` explaining how to read the inspection SystemId. No movement is created.

Refusals carry `code`, `parameter`, `expected` and `nextStep`. A missing value is `MissingParameter` and a wrong one `InvalidParameter`, with the request key in `parameter` (`confirm: false` is `InvalidParameter`; neither destination sent is `MissingParameter` on `destinationLocationCode`). A missing `BIFROST QM Full ori` is `PermissionDenied`, an unknown inspection `RecordNotFound`. A zero failed or passed quantity, or too little stock when the movement is posted or taken from several bins, is `PreconditionFailed` on `quantityBasis`; `expected` names the stock. Nothing moved is `PreconditionFailed` on `inspectionSystemId`. The Business Central text stays in `error`. A refusal that matches no known condition keeps `BusinessCentralError` and has a `nextStep`.
