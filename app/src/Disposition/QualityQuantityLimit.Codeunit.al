namespace Origo.Bifrost.QualityManagement;

using Microsoft.Inventory.Item;
using Microsoft.Inventory.Ledger;
using Microsoft.Inventory.Location;
using Microsoft.Inventory.Tracking;
using Microsoft.QualityManagement.Dispositions;
using Microsoft.QualityManagement.Document;
using Microsoft.QualityManagement.Integration.Inventory;
using Microsoft.Warehouse.Structure;
using Origo.Bifrost;

/// <summary>
/// Refuses a disposition quantity above the inspected quantity or the stock on hand, before any line is created (#82).
/// CheckRequest runs before the disposition and writes nothing. While the codeunit is bound, the subscriber also compares
/// the quantity Microsoft allocated to each location and bin with the stock there.
/// </summary>
codeunit 10035305 "Quality Quantity Limit ori"
{
    Access = Internal;
    EventSubscriberInstance = Manual;

    var
        RequestedQuantity: Decimal;
        StockErr: Label 'The quantity %1 is larger than the stock on hand, %2.', Comment = '%1 = requested base quantity, %2 = stock on hand|is-IS=Magnið %1 er meira en birgðirnar, %2.';
        InspectedErr: Label 'The quantity %1 is larger than the inspected quantity, %2.', Comment = '%1 = requested base quantity, %2 = inspected base quantity|is-IS=Magnið %1 er meira en skoðað magn, %2.';
        AtMostLbl: Label 'at most %1', Comment = '%1 = highest accepted base quantity|is-IS=að hámarki %1';
        StockNextStepLbl: Label 'Check the stock of the item, variant and tracking number at the location and bin. Send a quantity within the limit, or bring the goods into stock first. Nothing was changed.', Comment = 'is-IS=Athugaðu birgðir vörunnar, afbrigðisins og rakningarnúmersins á staðsetningunni og í hólfinu. Sendu magn innan markanna eða komdu vörunum fyrst í birgðir. Engu var breytt.';
        InspectedNextStepLbl: Label 'Send a quantity no larger than the inspected quantity, or omit quantity to use the inspection quantity. Nothing was changed.', Comment = 'is-IS=Sendu magn sem er ekki meira en skoðað magn eða slepptu quantity til að nota magn skoðunar. Engu var breytt.';

    /// <summary>Checks the request before the disposition is called. Reads only, so it can also run before a confirmation preview.</summary>
    /// <param name="Inspection">The inspection that names the item, variant, tracking and inspected quantity.</param>
    /// <param name="TempInstruction">The disposition instruction built from the request.</param>
    /// <param name="LimitToInspected">Refuse an explicit quantity above the inspected quantity.</param>
    /// <param name="LimitToStock">Refuse a quantity above the stock on hand.</param>
    procedure CheckRequest(Inspection: Record "Qlty. Inspection Header"; var TempInstruction: Record "Qlty. Disposition Buffer" temporary; LimitToInspected: Boolean; LimitToStock: Boolean)
    var
        InspectedQuantity: Decimal;
        StockLimit: Decimal;
    begin
        RequestedQuantity := GetRequestedQuantity(Inspection, TempInstruction);
        if RequestedQuantity <= 0 then
            exit;
        InspectedQuantity := Inspection."Source Quantity (Base)";
        if LimitToInspected and (TempInstruction."Quantity Behavior" = TempInstruction."Quantity Behavior"::"Specific Quantity") then
            if (InspectedQuantity > 0) and (RequestedQuantity > InspectedQuantity) then begin
                // Both limits can be exceeded; the refusal names the lower one.
                if LimitToStock then
                    if FindStockAtSource(Inspection, TempInstruction, StockLimit) then
                        if StockLimit < InspectedQuantity then
                            RefuseStock(StockLimit);
                RefuseInspected(InspectedQuantity);
            end;
        // Microsoft raises its own uncoded error when several bins together hold too little, before the event below.
        if LimitToStock then
            if SumEligibleBins(Inspection, TempInstruction, StockLimit) > 1 then
                if RequestedQuantity > StockLimit then
                    RefuseStock(StockLimit);
    end;

    /// <summary>Reads the stock a movement can take from. Changes nothing.</summary>
    /// <returns>False when no location is known and no stock is found.</returns>
    procedure FindStock(Inspection: Record "Qlty. Inspection Header"; var TempInstruction: Record "Qlty. Disposition Buffer" temporary; var StockLimit: Decimal; var BinCount: Integer): Boolean
    begin
        BinCount := SumEligibleBins(Inspection, TempInstruction, StockLimit);
        if BinCount > 0 then
            exit(true);
        exit(FindStockAtSource(Inspection, TempInstruction, StockLimit));
    end;

    /// <summary>The "at most" wording of a quantity, in the number format of the stock refusals.</summary>
    procedure AtMost(Quantity: Decimal): Text
    begin
        if Quantity < 0 then
            Quantity := 0;
        exit(StrSubstNo(AtMostLbl, FormatQuantity(Quantity)));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Qlty. Inventory Availability", OnAfterPopulateBinContentBuffer, '', false, false)]
    local procedure CheckStockOnAfterPopulateBinContentBuffer(var QltyInspectionHeader: Record "Qlty. Inspection Header"; var TempInstructionQltyDispositionBuffer: Record "Qlty. Disposition Buffer" temporary; var TempQuantityQltyDispositionBuffer: Record "Qlty. Disposition Buffer" temporary)
    var
        TempAllocation: Record "Qlty. Disposition Buffer" temporary;
        LocationCode: Code[10];
        BinCode: Code[20];
        AvailableQuantity: Decimal;
        EarlierQuantity: Decimal;
        GroupQuantity: Decimal;
    begin
        // A shared copy keeps the position and filters of Microsoft's buffer.
        TempAllocation.Copy(TempQuantityQltyDispositionBuffer, true);
        TempAllocation.Reset();
        if not TempAllocation.FindSet() then begin
            CheckNothingAllocated(QltyInspectionHeader, TempInstructionQltyDispositionBuffer);
            exit;
        end;
        LocationCode := CopyStr(TempAllocation."Location Filter", 1, MaxStrLen(LocationCode));
        BinCode := CopyStr(TempAllocation."Bin Filter", 1, MaxStrLen(BinCode));
        AvailableQuantity := GetStock(QltyInspectionHeader, LocationCode, BinCode);
        EarlierQuantity := 0;
        GroupQuantity := 0;
        repeat
            if (TempAllocation."Location Filter" <> LocationCode) or (TempAllocation."Bin Filter" <> BinCode) then begin
                LocationCode := CopyStr(TempAllocation."Location Filter", 1, MaxStrLen(LocationCode));
                BinCode := CopyStr(TempAllocation."Bin Filter", 1, MaxStrLen(BinCode));
                AvailableQuantity := GetStock(QltyInspectionHeader, LocationCode, BinCode);
                EarlierQuantity += GroupQuantity;
                GroupQuantity := 0;
            end;
            GroupQuantity += TempAllocation."Qty. To Handle (Base)";
            if GroupQuantity > AvailableQuantity then
                RefuseStock(EarlierQuantity + AvailableQuantity);
        until TempAllocation.Next() = 0;
    end;

    local procedure CheckNothingAllocated(Inspection: Record "Qlty. Inspection Header"; var TempInstruction: Record "Qlty. Disposition Buffer" temporary)
    var
        AvailableQuantity: Decimal;
    begin
        // Microsoft allocates nothing when the requested location or bin does not hold the inspected goods.
        if (TempInstruction."Location Filter" = '') and (TempInstruction."Bin Filter" = '') then
            exit;
        AvailableQuantity := GetStock(Inspection, GetSourceLocation(Inspection, TempInstruction), GetSourceBin(TempInstruction));
        if RequestedQuantity > AvailableQuantity then
            RefuseStock(AvailableQuantity);
    end;

    local procedure GetRequestedQuantity(Inspection: Record "Qlty. Inspection Header"; var TempInstruction: Record "Qlty. Disposition Buffer" temporary): Decimal
    begin
        case TempInstruction."Quantity Behavior" of
            TempInstruction."Quantity Behavior"::"Specific Quantity":
                exit(TempInstruction."Qty. To Handle (Base)");
            TempInstruction."Quantity Behavior"::"Failed Quantity":
                exit(Inspection."Fail Quantity");
            TempInstruction."Quantity Behavior"::"Passed Quantity":
                exit(Inspection."Pass Quantity");
        end;
    end;

    local procedure GetSourceLocation(Inspection: Record "Qlty. Inspection Header"; var TempInstruction: Record "Qlty. Disposition Buffer" temporary): Code[10]
    begin
        if TempInstruction."Location Filter" <> '' then
            exit(CopyStr(TempInstruction."Location Filter", 1, 10));
        exit(Inspection."Location Code");
    end;

    local procedure GetSourceBin(var TempInstruction: Record "Qlty. Disposition Buffer" temporary): Code[20]
    begin
        exit(CopyStr(TempInstruction."Bin Filter", 1, 20));
    end;

    local procedure FindStockAtSource(Inspection: Record "Qlty. Inspection Header"; var TempInstruction: Record "Qlty. Disposition Buffer" temporary; var StockLimit: Decimal): Boolean
    var
        LocationCode: Code[10];
    begin
        if SumEligibleBins(Inspection, TempInstruction, StockLimit) > 0 then
            exit(true);
        LocationCode := GetSourceLocation(Inspection, TempInstruction);
        StockLimit := GetStock(Inspection, LocationCode, GetSourceBin(TempInstruction));
        // Without a location Microsoft may take it from the source document, so no stock here does not mean no stock there.
        exit((LocationCode <> '') or (StockLimit > 0));
    end;

    /// <summary>Counts and sums the bins Microsoft allocates over: positive content, no receive bin and no adjustment bin.</summary>
    local procedure SumEligibleBins(Inspection: Record "Qlty. Inspection Header"; var TempInstruction: Record "Qlty. Disposition Buffer" temporary; var StockLimit: Decimal) BinCount: Integer
    var
        Location: Record Location;
        BinContent: Record "Bin Content";
        LocationCode: Code[10];
        BinCode: Code[20];
    begin
        StockLimit := 0;
        LocationCode := GetSourceLocation(Inspection, TempInstruction);
        if (Inspection."Source Item No." = '') or not HasMandatoryBins(LocationCode, Location) then
            exit(0);
        BinCode := GetSourceBin(TempInstruction);
        if (BinCode <> '') and (BinCode = Location."Adjustment Bin Code") then
            exit(0);
        // The same tracking filters as Microsoft's own bin selection, which decides whether several bins are used.
        FilterBinContent(BinContent, Inspection, LocationCode, true, true, true);
        if BinCode <> '' then
            BinContent.SetRange("Bin Code", BinCode)
        else
            if Location."Adjustment Bin Code" <> '' then
                BinContent.SetFilter("Bin Code", '<>%1', Location."Adjustment Bin Code");
        BinContent.SetFilter("Quantity (Base)", '>%1', 0);
        if not BinContent.FindSet() then
            exit(0);
        repeat
            if not IsReceiveBin(BinContent."Location Code", BinContent."Bin Code") then begin
                BinCount += 1;
                StockLimit += BinContent."Quantity (Base)";
            end;
        until BinContent.Next() = 0;
        if BinCount > 0 then
            StockLimit := LimitToTrackedLedger(StockLimit, Inspection, LocationCode);
    end;

    local procedure GetStock(Inspection: Record "Qlty. Inspection Header"; LocationCode: Code[10]; BinCode: Code[20]) Stock: Decimal
    var
        Location: Record Location;
        BinContent: Record "Bin Content";
        LotInBins: Boolean;
        SerialInBins: Boolean;
        PackageInBins: Boolean;
    begin
        if (BinCode = '') or not HasMandatoryBins(LocationCode, Location) then
            exit(GetLedgerQuantity(Inspection, LocationCode));
        ReadWarehouseTracking(Inspection, LotInBins, SerialInBins, PackageInBins);
        FilterBinContent(BinContent, Inspection, LocationCode, LotInBins, SerialInBins, PackageInBins);
        BinContent.SetRange("Bin Code", BinCode);
        if BinContent.FindSet() then
            repeat
                Stock += BinContent."Quantity (Base)";
            until BinContent.Next() = 0;
        Stock := LimitToTrackedLedger(Stock, Inspection, LocationCode);
    end;

    local procedure FilterBinContent(var BinContent: Record "Bin Content"; Inspection: Record "Qlty. Inspection Header"; LocationCode: Code[10]; FilterLot: Boolean; FilterSerial: Boolean; FilterPackage: Boolean)
    begin
        BinContent.SetAutoCalcFields("Quantity (Base)");
        BinContent.SetRange("Location Code", LocationCode);
        BinContent.SetRange("Item No.", Inspection."Source Item No.");
        BinContent.SetRange("Variant Code", Inspection."Source Variant Code");
        if FilterLot and (Inspection."Source Lot No." <> '') then
            BinContent.SetRange("Lot No. Filter", Inspection."Source Lot No.");
        if FilterSerial and (Inspection."Source Serial No." <> '') then
            BinContent.SetRange("Serial No. Filter", Inspection."Source Serial No.");
        if FilterPackage and (Inspection."Source Package No." <> '') then
            BinContent.SetRange("Package No. Filter", Inspection."Source Package No.");
    end;

    /// <summary>Without warehouse tracking the bins do not know the tracking number, so the item ledger limits the bin content.</summary>
    local procedure LimitToTrackedLedger(Quantity: Decimal; Inspection: Record "Qlty. Inspection Header"; LocationCode: Code[10]): Decimal
    var
        LedgerQuantity: Decimal;
        LotInBins: Boolean;
        SerialInBins: Boolean;
        PackageInBins: Boolean;
    begin
        ReadWarehouseTracking(Inspection, LotInBins, SerialInBins, PackageInBins);
        if (LotInBins or (Inspection."Source Lot No." = '')) and (SerialInBins or (Inspection."Source Serial No." = '')) and (PackageInBins or (Inspection."Source Package No." = '')) then
            exit(Quantity);
        LedgerQuantity := GetLedgerQuantity(Inspection, LocationCode);
        if LedgerQuantity < Quantity then
            exit(LedgerQuantity);
        exit(Quantity);
    end;

    local procedure ReadWarehouseTracking(Inspection: Record "Qlty. Inspection Header"; var LotInBins: Boolean; var SerialInBins: Boolean; var PackageInBins: Boolean)
    var
        Item: Record Item;
        ItemTrackingCode: Record "Item Tracking Code";
    begin
        if (Inspection."Source Lot No." = '') and (Inspection."Source Serial No." = '') and (Inspection."Source Package No." = '') then
            exit;
        Item.SetLoadFields("Item Tracking Code");
        if not Item.Get(Inspection."Source Item No.") then
            exit;
        ItemTrackingCode.SetLoadFields("Lot Warehouse Tracking", "SN Warehouse Tracking", "Package Warehouse Tracking");
        if not ItemTrackingCode.Get(Item."Item Tracking Code") then
            exit;
        LotInBins := ItemTrackingCode."Lot Warehouse Tracking";
        SerialInBins := ItemTrackingCode."SN Warehouse Tracking";
        PackageInBins := ItemTrackingCode."Package Warehouse Tracking";
    end;

    local procedure GetLedgerQuantity(Inspection: Record "Qlty. Inspection Header"; LocationCode: Code[10]): Decimal
    var
        ItemLedgerEntry: Record "Item Ledger Entry";
    begin
        ItemLedgerEntry.SetRange("Item No.", Inspection."Source Item No.");
        ItemLedgerEntry.SetRange("Variant Code", Inspection."Source Variant Code");
        ItemLedgerEntry.SetRange("Location Code", LocationCode);
        if Inspection."Source Lot No." <> '' then
            ItemLedgerEntry.SetRange("Lot No.", Inspection."Source Lot No.");
        if Inspection."Source Serial No." <> '' then
            ItemLedgerEntry.SetRange("Serial No.", Inspection."Source Serial No.");
        if Inspection."Source Package No." <> '' then
            ItemLedgerEntry.SetRange("Package No.", Inspection."Source Package No.");
        ItemLedgerEntry.CalcSums(Quantity);
        exit(ItemLedgerEntry.Quantity);
    end;

    local procedure HasMandatoryBins(LocationCode: Code[10]; var Location: Record Location): Boolean
    begin
        if LocationCode = '' then
            exit(false);
        Location.SetLoadFields("Bin Mandatory", "Adjustment Bin Code");
        if not Location.Get(LocationCode) then
            exit(false);
        exit(Location."Bin Mandatory");
    end;

    local procedure IsReceiveBin(LocationCode: Code[10]; BinCode: Code[20]): Boolean
    var
        Bin: Record Bin;
        BinType: Record "Bin Type";
    begin
        Bin.SetLoadFields("Bin Type Code");
        if not Bin.Get(LocationCode, BinCode) then
            exit(false);
        BinType.SetLoadFields(Receive);
        if not BinType.Get(Bin."Bin Type Code") then
            exit(false);
        exit(BinType.Receive);
    end;

    local procedure RefuseStock(StockLimit: Decimal)
    begin
        if StockLimit < 0 then
            StockLimit := 0;
        Refuse(StrSubstNo(StockErr, FormatQuantity(RequestedQuantity), FormatQuantity(StockLimit)), StockLimit, StockNextStepLbl);
    end;

    local procedure RefuseInspected(InspectedQuantity: Decimal)
    begin
        Refuse(StrSubstNo(InspectedErr, FormatQuantity(RequestedQuantity), FormatQuantity(InspectedQuantity)), InspectedQuantity, InspectedNextStepLbl);
    end;

    local procedure Refuse(Message: Text; Limit: Decimal; NextStep: Text)
    var
        TempArgument: Record "Message Argument ori" temporary;
    begin
        // Foundation hands a collection raised on a helper's own argument over to the caller, also across the rollback.
        TempArgument.AddError("Bifrost Error Code ori"::PreconditionFailed, Message, 'quantity', FormatQuantity(RequestedQuantity), StrSubstNo(AtMostLbl, FormatQuantity(Limit)), NextStep);
        TempArgument.RaiseCollectedErrors("Bifrost Error Code ori"::PreconditionFailed, Message);
    end;

    local procedure FormatQuantity(Quantity: Decimal): Text
    begin
        // The same number in every language: decimal point, no thousands separator, up to 5 decimals.
        exit(Format(Round(Quantity, 0.00001), 0, 9));
    end;
}
