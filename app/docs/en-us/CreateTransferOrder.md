# Quality.Disposition.CreateTransferOrder

Creates transfer order(s) for the failed or passed stock of one inspection through Microsoft's standard Quality disposition interface (`Create Transfer Order`), for example to send failed stock to a quarantine location. The transfer order is created and left open: nothing is shipped, received or posted. The response lists `transferOrderNos`.

Identify the exact inspection, including its re-inspection, with `inspectionSystemId`. Send `quantityBasis` (`failed` or `passed`), the required `destinationLocationCode` and `confirm=true`. Optional: `quantity` (a specific base quantity greater than zero), exact `sourceLocationCode` (10 characters) and `sourceBinCode` (20), `destinationBinCode` (20, see below) and `inTransitLocationCode` (10). Filter syntax in location or bin codes is refused. Without an in-transit location, Microsoft uses the transfer route between the locations, otherwise the transfer is direct.

```json
{"type":"Quality.Disposition.CreateTransferOrder","data":{"inspectionSystemId":"<inspection-SystemId>","quantityBasis":"failed","destinationLocationCode":"QUARANTINE","confirm":true,"expectedCount":1}}
```

**Destination bin.** `destinationBinCode` is set as `Transfer-To Bin Code` on every transfer line the call creates. It is the planned bin on the order: with a warehouse receipt, the bin on the receipt header comes first. Omitted or blank, Business Central sets the item's default bin at the destination, or leaves it blank. The destination location must have mandatory bins and must not use directed put-away and pick (`PreconditionFailed`, checked first), and the bin must exist at that location (`RecordNotFound`). Both refusals have `parameter` = `destinationBinCode`, and nothing is created.

**Quantity limit.** `quantityBasis` does not limit an explicit `quantity`, but it cannot be larger than the inspected quantity (`Source Quantity (Base)` of the inspection, when it is not zero). A larger quantity is refused with `PreconditionFailed` and `parameter` = `quantity`; `expected` names the highest accepted quantity. When the stock is in several bins, Business Central also refuses a quantity larger than those bins hold when the order is created. Otherwise this type does not compare the quantity with the stock.

The caller needs `BIFROST QM Full ori` and the native Microsoft transfer order permissions; the Read and base roles are refused. A refusal from Microsoft (setup, locations, bins) or a late failure rolls back everything the call did. With `Omit Commit` the calling extension owns the transaction.

This is **not idempotent**. A repeated successful request can create another transfer order. Do not retry a successful request automatically. No delete or cancel message type exists; remove an unwanted transfer order in Business Central.

Foundation applies its standard irreversible-operation preview: send `expectedCount=1` for the single inspection (not the number of transfer orders). A count other than 1 is refused before any change; omitting it reads the count and changes nothing while Require Confirmation for Irreversible Messages is enabled.

The request is checked before this question. A wrong request gets the same refusal with and without `expectedCount`, also when the count is wrong. `ConfirmationRequired` therefore means that the checks passed, and its text names the inspection number (and the re-inspection number, if any). It does not guarantee that the call will succeed: Business Central applies its own checks of setup, permissions and stock when the call runs, and can still refuse it.

Refusals are typed (`code`, `parameter`, `expected`, `nextStep`): `MissingParameter` for a missing or malformed `inspectionSystemId` or missing `destinationLocationCode`, `InvalidParameter` for `confirm`, filter syntax, quantity or basis, `UnknownParameter`, `RecordNotFound` for an unknown inspection and `PreconditionFailed` when the inspection quantity is zero or an explicit quantity is larger than the inspected quantity, and, with `parameter` = `destinationBinCode`, `PreconditionFailed` for a destination location that cannot take a bin and `RecordNotFound` for a bin that does not exist there.
