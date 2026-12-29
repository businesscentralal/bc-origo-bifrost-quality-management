# Quality.Disposition.CreateNegativeAdjustment

Writes off the failed or passed quantity of one inspection with a negative inventory adjustment through Microsoft's standard Quality disposition interface (`Dispose with Negative Inventory Adjustment`). The adjustment lines are created in the item journal batch named in Quality Management Setup. They stay there unless `postImmediately=true`, which posts them and reduces stock.

Identify the exact inspection, including its re-inspection, with `inspectionSystemId`. Send `quantityBasis` (`failed` or `passed`) and `confirm=true`. Optional: `quantity` (a base quantity greater than zero, written off instead of the whole basis quantity; see Quantity limits), exact `sourceLocationCode` (10 characters) and `sourceBinCode` (20) with no filter syntax, `reasonCode` (10 characters) and `postImmediately` (default `false`, prepare only).

```json
{"type":"Quality.Disposition.CreateNegativeAdjustment","data":{"inspectionSystemId":"<inspection-SystemId>","quantityBasis":"failed","reasonCode":"SCRAP","postImmediately":false,"confirm":true,"expectedCount":1}}
```

The response states whether the lines were posted (`posted`), lists the journal lines left in the journal (`journalLines`) and the item ledger entries written (`ledgerEntries`).

Journal lines use the standard positive quantity with the Negative Adjmt. entry type. Posted item ledger entries carry the negative inventory quantity.

**Quantity limits.** A quantity above a limit is refused with `PreconditionFailed` and `parameter` = `quantity`; `expected` names the highest accepted quantity. Nothing is written.

- The quantity, sent or taken from `quantityBasis`, cannot be larger than the stock on hand.
- `quantityBasis` does not limit an explicit `quantity`: a sampled lot can be written off above its failed quantity. An explicit `quantity` cannot be larger than the inspected quantity (`Source Quantity (Base)` of the inspection). When that is zero, only the stock limit applies. When both limits are exceeded, `expected` names the lower one.
- Stock on hand is the base quantity of the item, variant and lot, serial or package number at the location and bin. Reservations, picks and waiting journal lines are not subtracted. When the stock is in several bins, the limit is their sum without receive bins and the adjustment bin.
- The rule is the same with `postImmediately` true and false. A line can no longer be prepared before the goods are in stock. This type does not check again when a prepared line is posted later, and several prepared lines together can exceed the stock.
- When neither the request nor the inspection has a location and the stock is in several bins, Business Central can refuse with its own message instead. Nothing is written then either.

The caller needs `BIFROST QM Full ori` and the standard Microsoft item journal and posting permissions. The Read role and base roles are refused.

This is **not idempotent**. Posted entries change inventory and a repeated request can write off more stock. Prepared lines are duplicated by a repeat as well. There is no delete type and no "reverse adjustment" type. Do not retry a successful request automatically.

Microsoft's standard posting runs with commits suppressed and explicit commits prohibited. A refusal, such as a missing journal batch, a journal template that forces a posting report or any late failure, rolls back lines and posting together. Locations with directed put-away and pick use the warehouse journal; only preparing is supported there. With `Omit Commit`, the calling extension owns the transaction.

Foundation also applies its standard irreversible-operation preview: send `expectedCount=1` for the single inspection. A count other than 1 is refused before any change. This does not replace `confirm=true`.

The request is checked before this question. A wrong request gets the same refusal with and without `expectedCount`, also when the count is wrong. `ConfirmationRequired` therefore means that the checks passed, and its text names the inspection number (and the re-inspection number, if any). It does not guarantee that the call will succeed: Business Central applies its own checks of setup, permissions and stock when the call runs, and can still refuse it.

Every refusal before a line is created by the standard disposition is typed with `parameter`, `expected` and `nextStep`: missing or malformed `inspectionSystemId`, `confirm` not true, unknown keys, filter syntax, unknown inspection, zero quantity, a quantity above a limit and a reason code longer than 10 characters.

When `quantity` is not sent and the failed or passed quantity named by `quantityBasis` is zero or less, the answer is `PreconditionFailed` with `parameter` = `quantityBasis`. The Business Central text stays in `error`. A refusal that matches no known condition keeps `BusinessCentralError` and has a `nextStep`.
