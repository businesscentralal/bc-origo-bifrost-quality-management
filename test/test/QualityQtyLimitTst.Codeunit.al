namespace Origo.Bifrost.QualityManagement.Test;

using Microsoft.Finance.GeneralLedger.Account;
using Microsoft.Finance.GeneralLedger.Setup;
using Microsoft.Foundation.AuditCodes;
using Microsoft.Foundation.UOM;
using Microsoft.Inventory.Item;
using Microsoft.Inventory.Journal;
using Microsoft.Inventory.Ledger;
using Microsoft.Inventory.Location;
using Microsoft.Inventory.Posting;
using Microsoft.Inventory.Setup;
using Microsoft.Inventory.Tracking;
using Microsoft.Inventory.Transfer;
using Microsoft.QualityManagement.Document;
using Microsoft.QualityManagement.Setup;
using Microsoft.Warehouse.Journal;
using Microsoft.Warehouse.Ledger;
using Microsoft.Warehouse.Structure;
using Origo.Bifrost;
using System.Security.User;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>Issue 82: quantity limits of the write-off, item tracking and transfer dispositions, with Prevent Negative Inventory set to No.</summary>
codeunit 97217 "Quality Qty Limit Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        PriorSetup: Record "Qlty. Management Setup";
        PriorGeneralLedgerSetup: Record "General Ledger Setup";
        PriorUserSetup: Record "User Setup";
        Assert: Codeunit "Library Assert";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        FixtureCode: Code[10];
        ItemTemplateCode: Code[10];
        PriorWorkDate: Date;
        HadSetup: Boolean;
        HadUserSetup: Boolean;
        NextDocument: Integer;
        LotTxt: Label 'LOT-A', Locked = true;
        OtherLotTxt: Label 'LOT-B', Locked = true;
        NegativeAdjustmentTok: Label 'Quality.Disposition.CreateNegativeAdjustment', Locked = true;
        ChangeTrackingTok: Label 'Quality.Disposition.ChangeItemTracking', Locked = true;
        TransferOrderTok: Label 'Quality.Disposition.CreateTransferOrder', Locked = true;

    /// <summary>A write-off above the stock is refused, prepared and posted, in both languages.</summary>
    [Test]
    procedure Scenario_AC01_AboveStock_Refused()
    var
        Inspection: Record "Qlty. Inspection Header";
    begin
        // Story #82, AC01/AC03/AC05 | Time: WorkDate | Risk: owned Q82 fixtures only
        // [GIVEN] Inspected quantity 5 and stock 3.
        CreateFixture(Inspection, false, false, false);
        AddStock(Inspection, 3, '', '', '');
        // [WHEN] Quantity 4 is requested. [THEN] The refusal names 3 and nothing is written.
        VerifyRefusedInAllModes(Inspection, NegativeAdjustmentTok, 4, '', '3', true);
        // [THEN] When both limits are exceeded the lower one is named.
        VerifyRefused(Inspection, NegativeAdjustmentTok, 99999, '', false, 1033, '3', true);
        Cleanup(Inspection);
    end;

    /// <summary>A write-off above the content of the requested bin is refused, prepared and posted, in both languages.</summary>
    [Test]
    procedure Scenario_AC01_AboveBinStock_Refused()
    var
        Inspection: Record "Qlty. Inspection Header";
    begin
        // Story #82, AC01/AC03/AC05 | Time: WorkDate | Risk: owned Q82 fixtures only
        // [GIVEN] 2.5 in bin A and 9 in bin B.
        CreateFixture(Inspection, true, false, false);
        AddStock(Inspection, 9, 'B', '', '');
        AddStock(Inspection, 2.5, 'A', '', '');
        // [WHEN] 4 is requested from bin A. [THEN] The refusal names the content of A with a decimal point in both languages.
        VerifyRefusedInAllModes(Inspection, NegativeAdjustmentTok, 4, 'A', '2.5', true);
        Cleanup(Inspection);
    end;

    /// <summary>A write-off of exactly the stock is posted.</summary>
    [Test]
    procedure Scenario_AC01_ExactlyStock_Posted()
    var
        Inspection: Record "Qlty. Inspection Header";
    begin
        // Story #82, AC01 | Time: WorkDate | Risk: owned zero-cost inventory only
        CreateFixture(Inspection, false, false, false);
        AddStock(Inspection, 4, '', '', '');
        VerifyAccepted(Inspection, NegativeAdjustmentTok, 4, '', true, 4);
        Assert.AreEqual(0, LedgerQuantity(), 'The whole stock must be written off.');
        Cleanup(Inspection);
    end;

    /// <summary>The stock limit also applies when quantity is omitted.</summary>
    [Test]
    procedure Scenario_AC01_OmittedQuantity_Refused()
    var
        Inspection: Record "Qlty. Inspection Header";
    begin
        // Story #82, AC01 | Time: WorkDate | Risk: owned Q82 fixtures only
        // [GIVEN] Failed quantity 3 and stock 2.
        CreateFixture(Inspection, false, false, false);
        AddStock(Inspection, 2, '', '', '');
        VerifyRefused(Inspection, NegativeAdjustmentTok, 0, '', false, 1033, '2', true);
        VerifyRefused(Inspection, NegativeAdjustmentTok, 0, '', true, 1033, '2', true);
        Cleanup(Inspection);
    end;

    /// <summary>Only the stock of the inspected lot and variant counts.</summary>
    [Test]
    procedure Scenario_AC01_LotAndVariant_CountExactly()
    var
        Inspection: Record "Qlty. Inspection Header";
    begin
        // Story #82, AC01 | Time: WorkDate | Risk: owned Q82 fixtures only
        // [GIVEN] Lot A has 3, lot B has 9.
        CreateFixture(Inspection, false, true, true);
        AddStock(Inspection, 9, '', OtherLotTxt, '');
        AddStock(Inspection, 3, '', LotTxt, '');
        VerifyRefused(Inspection, NegativeAdjustmentTok, 4, '', false, 1033, '3', true);
        VerifyRefused(Inspection, NegativeAdjustmentTok, 4, '', true, 1033, '3', true);
        VerifyAccepted(Inspection, NegativeAdjustmentTok, 3, '', false, 3);
        Cleanup(Inspection);
        // [GIVEN] Stock of a variant, and an inspection without a variant.
        CreateFixture(Inspection, false, false, false);
        AddStock(Inspection, 9, '', '', 'V');
        VerifyRefused(Inspection, NegativeAdjustmentTok, 4, '', false, 1033, '0', true);
        Cleanup(Inspection);
    end;

    /// <summary>With stock in two bins the limit is their sum, and the refusal is coded.</summary>
    [Test]
    procedure Scenario_AC01_TwoBins_SumIsTheLimit()
    var
        Inspection: Record "Qlty. Inspection Header";
    begin
        // Story #82, AC01 | Time: WorkDate | Risk: owned Q82 fixtures only
        // [GIVEN] 2 in bin A, 3 in bin B, 4 in the receive bin and inspected quantity 10.
        CreateFixture(Inspection, true, false, false);
        SetInspected(Inspection, 10, 3);
        AddStock(Inspection, 4, 'R', '', '');
        AddStock(Inspection, 2, 'A', '', '');
        AddStock(Inspection, 3, 'B', '', '');
        VerifyRefused(Inspection, NegativeAdjustmentTok, 6, '', false, 1033, '5', true);
        VerifyRefused(Inspection, NegativeAdjustmentTok, 6, '', true, 1033, '5', true);
        VerifyAccepted(Inspection, NegativeAdjustmentTok, 5, '', false, 5);
        Cleanup(Inspection);
    end;

    /// <summary>Goods that are still only in the receive bin can be written off up to the content of that bin.</summary>
    [Test]
    procedure Scenario_AC01_ReceiveBinOnly_ContentIsTheLimit()
    var
        Inspection: Record "Qlty. Inspection Header";
    begin
        // Story #82, AC01 | Time: WorkDate | Risk: owned Q82 fixtures only
        CreateFixture(Inspection, true, false, false);
        AddStock(Inspection, 3, 'R', '', '');
        VerifyRefused(Inspection, NegativeAdjustmentTok, 4, '', false, 1033, '3', true);
        VerifyAccepted(Inspection, NegativeAdjustmentTok, 3, '', false, 3);
        Cleanup(Inspection);
    end;

    /// <summary>Without lot warehouse tracking the item ledger limits the lot at a location with bins.</summary>
    [Test]
    procedure Scenario_AC01_LotNotTrackedInBins_LedgerIsTheLimit()
    var
        Inspection: Record "Qlty. Inspection Header";
    begin
        // Story #82, AC01 | Time: WorkDate | Risk: owned Q82 fixtures only
        // [GIVEN] Bin A holds 3 of lot A and 9 of lot B, and its warehouse entries carry no lot.
        CreateFixture(Inspection, true, true, false);
        AddStock(Inspection, 9, 'A', OtherLotTxt, '');
        AddStock(Inspection, 3, 'A', LotTxt, '');
        VerifyRefused(Inspection, NegativeAdjustmentTok, 4, '', false, 1033, '3', true);
        VerifyRefused(Inspection, NegativeAdjustmentTok, 4, 'A', false, 1033, '3', true);
        VerifyAccepted(Inspection, NegativeAdjustmentTok, 3, '', false, 3);
        Cleanup(Inspection);
    end;

    /// <summary>With lot warehouse tracking the bin content of the lot is the limit.</summary>
    [Test]
    procedure Scenario_AC01_LotTrackedInBins_BinContentIsTheLimit()
    var
        Inspection: Record "Qlty. Inspection Header";
    begin
        // Story #82, AC01 | Time: WorkDate | Risk: owned Q82 fixtures only
        CreateFixture(Inspection, true, true, true);
        AddStock(Inspection, 9, 'A', OtherLotTxt, '');
        AddStock(Inspection, 3, 'A', LotTxt, '');
        VerifyRefused(Inspection, NegativeAdjustmentTok, 4, '', false, 1033, '3', true);
        VerifyAccepted(Inspection, NegativeAdjustmentTok, 3, '', false, 3);
        Cleanup(Inspection);
    end;

    /// <summary>A write-off above the inspected quantity but within the stock is refused, prepared and posted, in both languages.</summary>
    [Test]
    procedure Scenario_AC02_AboveInspected_Refused()
    var
        Inspection: Record "Qlty. Inspection Header";
    begin
        // Story #82, AC02/AC03/AC05 | Time: WorkDate | Risk: owned Q82 fixtures only
        // [GIVEN] Inspected quantity 5 and stock 20.
        CreateFixture(Inspection, false, false, false);
        AddStock(Inspection, 20, '', '', '');
        VerifyRefusedInAllModes(Inspection, NegativeAdjustmentTok, 6, '', '5', false);
        Cleanup(Inspection);
    end;

    /// <summary>A sampled lot can be written off above the failed sample quantity, up to the inspected quantity.</summary>
    [Test]
    procedure Scenario_AC02_SampledLot_AboveFailedAccepted()
    var
        Inspection: Record "Qlty. Inspection Header";
    begin
        // Story #82, AC02 | Time: WorkDate | Risk: owned zero-cost inventory only
        // [GIVEN] A lot of 100 where the failed quantity is the sample size 5, and stock 150.
        CreateFixture(Inspection, false, false, false);
        SetInspected(Inspection, 100, 5);
        Inspection."Sample Size" := 5;
        Inspection.Modify(false);
        AddStock(Inspection, 150, '', '', '');
        VerifyRefused(Inspection, NegativeAdjustmentTok, 101, '', true, 1033, '100', false);
        VerifyAccepted(Inspection, NegativeAdjustmentTok, 100, '', true, 100);
        Cleanup(Inspection);
    end;

    /// <summary>Without an inspected quantity only the stock limits the write-off.</summary>
    [Test]
    procedure Scenario_AC02_NoInspectedQuantity_StockIsTheLimit()
    var
        Inspection: Record "Qlty. Inspection Header";
    begin
        // Story #82, AC02 | Time: WorkDate | Risk: owned Q82 fixtures only
        CreateFixture(Inspection, false, false, false);
        SetInspected(Inspection, 0, 3);
        AddStock(Inspection, 8, '', '', '');
        VerifyRefused(Inspection, NegativeAdjustmentTok, 9, '', false, 1033, '8', true);
        VerifyAccepted(Inspection, NegativeAdjustmentTok, 8, '', false, 8);
        Cleanup(Inspection);
    end;

    /// <summary>An item tracking change is limited by the stock of the lot, not by the inspected quantity.</summary>
    [Test]
    procedure Scenario_AC04_ChangeItemTracking_StockIsTheLimit()
    var
        Inspection: Record "Qlty. Inspection Header";
    begin
        // Story #82, AC04/AC05 | Time: WorkDate | Risk: owned Q82 fixtures only
        // [GIVEN] Lot A has 7, lot B has 9 and the inspected quantity is 5.
        CreateFixture(Inspection, false, true, true);
        AddStock(Inspection, 9, '', OtherLotTxt, '');
        AddStock(Inspection, 7, '', LotTxt, '');
        VerifyRefusedInAllModes(Inspection, ChangeTrackingTok, 8, '', '7', true);
        // [THEN] More than the inspected quantity is accepted within the stock.
        VerifyAccepted(Inspection, ChangeTrackingTok, 7, '', false, 7);
        Cleanup(Inspection);
    end;

    /// <summary>A transfer order is limited by the inspected quantity, not by the stock.</summary>
    [Test]
    procedure Scenario_AC04_CreateTransferOrder_InspectedIsTheLimit()
    var
        Inspection: Record "Qlty. Inspection Header";
        TransferLine: Record "Transfer Line";
    begin
        // Story #82, AC04/AC05 | Time: WorkDate | Risk: owned Q82 fixtures only
        // [GIVEN] Inspected quantity 5, failed quantity 3 and no stock.
        CreateFixture(Inspection, false, false, false);
        VerifyRefused(Inspection, TransferOrderTok, 6, '', false, 1033, '5', false);
        VerifyRefused(Inspection, TransferOrderTok, 6, '', false, 1039, '5', false);
        // [THEN] More than the failed quantity is accepted.
        Assert.AreEqual('Success', ReadText(Dispatch(BuildRequest(Inspection, TransferOrderTok, 5, '', false), TransferOrderTok, 1033), 'status'), 'The inspected quantity must be accepted.');
        TransferLine.SetRange("Item No.", FixtureCode);
        TransferLine.SetRange("Derived From Line No.", 0);
        TransferLine.CalcSums("Quantity (Base)");
        Assert.AreEqual(5, TransferLine."Quantity (Base)", 'The order must carry the requested quantity.');
        Cleanup(Inspection);
    end;

    /// <summary>The limits work with the app role and ordinary Microsoft permissions, without elevation.</summary>
    [Test]
    procedure Scenario_AC01_FullRole_SameLimits()
    var
        Inspection: Record "Qlty. Inspection Header";
        Refused: JsonObject;
        Accepted: JsonObject;
        AcceptedText: Text;
    begin
        // Story #82, AC01 | Time: WorkDate | Risk: permissions restored
        // [GIVEN] A lot in a bin, so every table the limits read is used.
        CreateFixture(Inspection, true, true, true);
        AddStock(Inspection, 3, 'A', LotTxt, '');
        Commit();
        LowerPermissions.SetExactPermissionSet('BIFROST API ori');
        LowerPermissions.AddPermissionSet('BIFROST QM Full ori');
        LowerPermissions.AddPermissionSet('D365 BUS FULL ACCESS');
        LowerPermissions.AddPermissionSet('QM Move Test ori');
        // [WHEN] The restricted caller writes off too much, and then exactly the stock.
        Refused := Dispatch(BuildRequest(Inspection, NegativeAdjustmentTok, 4, '', false), NegativeAdjustmentTok, 1033);
        Accepted := Dispatch(BuildRequest(Inspection, NegativeAdjustmentTok, 3, '', false), NegativeAdjustmentTok, 1033);
        LowerPermissions.SetOutsideO365Scope();
        // [THEN] The limits answer as for any other caller.
        Accepted.WriteTo(AcceptedText);
        Assert.AreEqual('at most 3', ReadText(Refused, 'expected'), 'The restricted caller must get the stock limit.');
        Assert.AreEqual('Success', ReadText(Accepted, 'status'), 'The restricted caller must be able to write off the stock: ' + AcceptedText);
        Cleanup(Inspection);
    end;

    local procedure VerifyRefusedInAllModes(Inspection: Record "Qlty. Inspection Header"; MessageType: Text; Quantity: Decimal; BinCode: Code[20]; Limit: Text; StockLimit: Boolean)
    begin
        VerifyRefused(Inspection, MessageType, Quantity, BinCode, false, 1033, Limit, StockLimit);
        VerifyRefused(Inspection, MessageType, Quantity, BinCode, true, 1033, Limit, StockLimit);
        VerifyRefused(Inspection, MessageType, Quantity, BinCode, false, 1039, Limit, StockLimit);
        VerifyRefused(Inspection, MessageType, Quantity, BinCode, true, 1039, Limit, StockLimit);
    end;

    local procedure VerifyRefused(Inspection: Record "Qlty. Inspection Header"; MessageType: Text; Quantity: Decimal; BinCode: Code[20]; PostNow: Boolean; LanguageId: Integer; Limit: Text; StockLimit: Boolean)
    var
        Response: JsonObject;
        Before: Text;
        ResponseText: Text;
        ExpectedLimit: Text;
        ExpectedStep: Text;
    begin
        Before := Snapshot();
        Response := Dispatch(BuildRequest(Inspection, MessageType, Quantity, BinCode, PostNow), MessageType, LanguageId);
        Response.WriteTo(ResponseText);
        Assert.AreEqual('Error', ReadText(Response, 'status'), 'The quantity must be refused: ' + ResponseText);
        Assert.AreEqual('PreconditionFailed', ReadText(Response, 'code'), 'The refusal must be coded: ' + ResponseText);
        Assert.AreEqual('quantity', ReadText(Response, 'parameter'), 'Identify the quantity: ' + ResponseText);
        if LanguageId = 1039 then begin
            ExpectedLimit := 'að hámarki ' + Limit;
            ExpectedStep := 'Sendu magn';
        end else begin
            ExpectedLimit := 'at most ' + Limit;
            ExpectedStep := 'Send a quantity';
        end;
        Assert.AreEqual(ExpectedLimit, ReadText(Response, 'expected'), 'Name the highest accepted quantity in the language of the call.');
        Assert.IsTrue(ReadText(Response, 'nextStep').Contains(ExpectedStep), 'Give the next step in the language of the call: ' + ResponseText);
        if LanguageId = 1033 then
            Assert.AreEqual(StockLimit, ReadText(Response, 'error').Contains('stock on hand'), 'Name the limit that was exceeded: ' + ResponseText);
        Assert.AreEqual(Before, Snapshot(), 'A refusal must leave ledger, warehouse, journals, tracking and transfers unchanged.');
    end;

    local procedure VerifyAccepted(Inspection: Record "Qlty. Inspection Header"; MessageType: Text; Quantity: Decimal; BinCode: Code[20]; PostNow: Boolean; ExpectedQuantity: Decimal)
    var
        JournalLine: Record "Item Journal Line";
        Response: JsonObject;
        ResponseText: Text;
        StockBefore: Decimal;
    begin
        StockBefore := LedgerQuantity();
        Response := Dispatch(BuildRequest(Inspection, MessageType, Quantity, BinCode, PostNow), MessageType, 1033);
        Response.WriteTo(ResponseText);
        Assert.AreEqual('Success', ReadText(Response, 'status'), 'The quantity must be accepted: ' + ResponseText);
        JournalLine.SetRange("Item No.", FixtureCode);
        JournalLine.CalcSums("Quantity (Base)");
        if PostNow then begin
            Assert.AreEqual(ExpectedQuantity, StockBefore - LedgerQuantity(), 'Posting must reduce the stock by the quantity.');
            Assert.IsTrue(JournalLine.IsEmpty(), 'Posting must leave no journal line.');
        end else begin
            Assert.AreEqual(ExpectedQuantity, JournalLine."Quantity (Base)", 'The journal lines must carry the quantity.');
            Assert.AreEqual(StockBefore, LedgerQuantity(), 'Preparing must leave the stock unchanged.');
        end;
    end;

    local procedure BuildRequest(Inspection: Record "Qlty. Inspection Header"; MessageType: Text; Quantity: Decimal; BinCode: Code[20]; PostNow: Boolean) Request: JsonObject
    begin
        Request.Add('inspectionSystemId', Format(Inspection.SystemId, 0, 4));
        Request.Add('quantityBasis', 'failed');
        if Quantity <> 0 then
            Request.Add('quantity', Quantity);
        if BinCode <> '' then begin
            Request.Add('sourceLocationCode', FixtureCode);
            Request.Add('sourceBinCode', BinCode);
        end;
        case MessageType of
            ChangeTrackingTok:
                Request.Add('newLotNo', 'LOT-NEW');
            TransferOrderTok:
                Request.Add('destinationLocationCode', DestinationCode());
        end;
        if PostNow then
            Request.Add('postImmediately', true);
        Request.Add('confirm', true);
        Request.Add('expectedCount', 1);
    end;

    local procedure Snapshot(): Text
    var
        ItemLedgerEntry: Record "Item Ledger Entry";
        WarehouseEntry: Record "Warehouse Entry";
        JournalLine: Record "Item Journal Line";
        WarehouseJournalLine: Record "Warehouse Journal Line";
        ReservationEntry: Record "Reservation Entry";
        TransferLine: Record "Transfer Line";
    begin
        ItemLedgerEntry.SetRange("Item No.", FixtureCode);
        WarehouseEntry.SetRange("Item No.", FixtureCode);
        JournalLine.SetRange("Item No.", FixtureCode);
        WarehouseJournalLine.SetRange("Item No.", FixtureCode);
        ReservationEntry.SetRange("Item No.", FixtureCode);
        TransferLine.SetRange("Item No.", FixtureCode);
        exit(StrSubstNo('%1/%2/%3/%4/%5/%6/%7', LedgerQuantity(), ItemLedgerEntry.Count(), WarehouseEntry.Count(), JournalLine.Count(), WarehouseJournalLine.Count(), ReservationEntry.Count(), TransferLine.Count()));
    end;

    local procedure LedgerQuantity(): Decimal
    var
        ItemLedgerEntry: Record "Item Ledger Entry";
    begin
        ItemLedgerEntry.SetRange("Item No.", FixtureCode);
        ItemLedgerEntry.CalcSums(Quantity);
        exit(ItemLedgerEntry.Quantity);
    end;

    local procedure SetInspected(var Inspection: Record "Qlty. Inspection Header"; InspectedQuantity: Decimal; FailedQuantity: Decimal)
    begin
        Inspection."Source Quantity (Base)" := InspectedQuantity;
        Inspection."Fail Quantity" := FailedQuantity;
        Inspection.Modify(false);
    end;

    local procedure CreateFixture(var Inspection: Record "Qlty. Inspection Header"; WithBins: Boolean; WithLots: Boolean; LotsInBins: Boolean)
    var
        Item: Record Item;
        Unit: Record "Unit of Measure";
        ItemUnit: Record "Item Unit of Measure";
        ItemVariant: Record "Item Variant";
        ItemTrackingCode: Record "Item Tracking Code";
        JournalTemplate: Record "Item Journal Template";
        JournalBatch: Record "Item Journal Batch";
        Setup: Record "Qlty. Management Setup";
    begin
        LowerPermissions.SetOutsideO365Scope();
        FixtureCode := CopyStr('Q82-' + DelChr(Format(CreateGuid(), 0, 4), '=', '-'), 1, 10);
        NextDocument := 0;
        OpenPostingPeriod();
        Unit.Code := FixtureCode;
        Unit.Insert(false);
        ItemTrackingCode.Code := FixtureCode;
        ItemTrackingCode."Lot Specific Tracking" := WithLots;
        ItemTrackingCode."Lot Warehouse Tracking" := LotsInBins;
        ItemTrackingCode.Insert(false);
        Item."No." := FixtureCode;
        Item.Description := FixtureCode;
        Item."Base Unit of Measure" := FixtureCode;
        // The Business Central default: nothing but the message type stops a write-off below zero.
        Item."Prevent Negative Inventory" := Item."Prevent Negative Inventory"::No;
        Item."Inventory Posting Group" := FixtureCode;
        Item."Gen. Prod. Posting Group" := FixtureCode;
        if WithLots then
            Item."Item Tracking Code" := FixtureCode;
        Item.Insert(false);
        ItemUnit."Item No." := FixtureCode;
        ItemUnit.Code := FixtureCode;
        ItemUnit."Qty. per Unit of Measure" := 1;
        ItemUnit.Insert(false);
        ItemVariant."Item No." := FixtureCode;
        ItemVariant.Code := 'V';
        ItemVariant.Insert(false);
        CreateLocations(WithBins);
        CreatePostingSetup();
        JournalTemplate.SetRange(Type, JournalTemplate.Type::Item);
        JournalTemplate.SetRange("Page ID", Page::"Item Journal");
        JournalTemplate.SetRange(Recurring, false);
        JournalTemplate.FindFirst();
        ItemTemplateCode := JournalTemplate.Name;
        JournalBatch."Journal Template Name" := ItemTemplateCode;
        JournalBatch.Name := FixtureCode;
        JournalBatch.Insert(false);
        Clear(JournalTemplate);
        JournalTemplate.Name := FixtureCode;
        JournalTemplate.Type := JournalTemplate.Type::Transfer;
        JournalTemplate."Page ID" := Page::"Item Reclass. Journal";
        JournalTemplate.Insert(false);
        JournalBatch."Journal Template Name" := FixtureCode;
        JournalBatch.Insert(false);
        HadSetup := Setup.Get();
        if HadSetup then
            PriorSetup := Setup
        else
            Setup.Insert(false);
        Setup."Item Journal Batch Name" := FixtureCode;
        Setup."Item Reclass. Batch Name" := FixtureCode;
        Setup.Modify(false);
        Clear(Inspection);
        Inspection."No." := FixtureCode;
        Inspection."Source Item No." := FixtureCode;
        Inspection."Location Code" := FixtureCode;
        if WithLots then
            Inspection."Source Lot No." := LotTxt;
        Inspection."Source Quantity (Base)" := 5;
        Inspection."Fail Quantity" := 3;
        Inspection."Pass Quantity" := 2;
        Inspection.Insert(false);
        Commit();
    end;

    local procedure OpenPostingPeriod()
    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        UserSetup: Record "User Setup";
        InventoryPeriod: Record "Inventory Period";
    begin
        GeneralLedgerSetup.Get();
        PriorGeneralLedgerSetup := GeneralLedgerSetup;
        GeneralLedgerSetup."Allow Posting From" := 0D;
        GeneralLedgerSetup."Allow Posting To" := 0D;
        GeneralLedgerSetup.Modify(false);
        HadUserSetup := UserSetup.Get(UserId());
        if HadUserSetup then begin
            PriorUserSetup := UserSetup;
            UserSetup."Allow Posting From" := 0D;
            UserSetup."Allow Posting To" := 0D;
            UserSetup.Modify(false);
        end;
        PriorWorkDate := WorkDate();
        InventoryPeriod.SetRange(Closed, true);
        if InventoryPeriod.FindLast() then
            if WorkDate() <= InventoryPeriod."Ending Date" then
                WorkDate(InventoryPeriod."Ending Date" + 1);
    end;

    local procedure CreateLocations(WithBins: Boolean)
    var
        Location: Record Location;
        BinType: Record "Bin Type";
        Bin: Record Bin;
        BinCode: Text;
    begin
        Location.Code := FixtureCode;
        Location."Bin Mandatory" := WithBins;
        Location.Insert(false);
        Clear(Location);
        Location.Code := DestinationCode();
        Location.Insert(false);
        if not WithBins then
            exit;
        BinType.Code := FixtureCode;
        BinType.Receive := true;
        BinType.Insert(false);
        foreach BinCode in 'A,B,R'.Split(',') do begin
            Clear(Bin);
            Bin."Location Code" := FixtureCode;
            Bin.Code := CopyStr(BinCode, 1, MaxStrLen(Bin.Code));
            if BinCode = 'R' then
                Bin."Bin Type Code" := FixtureCode;
            Bin.Insert(false);
        end;
    end;

    local procedure CreatePostingSetup()
    var
        InventoryPostingGroup: Record "Inventory Posting Group";
        GenProductPostingGroup: Record "Gen. Product Posting Group";
        InventoryPostingSetup: Record "Inventory Posting Setup";
        GeneralPostingSetup: Record "General Posting Setup";
        GLAccount: Record "G/L Account";
        SourceCode: Record "Source Code";
    begin
        GLAccount."No." := FixtureCode;
        GLAccount.Name := FixtureCode;
        GLAccount."Direct Posting" := true;
        GLAccount.Insert(false);
        SourceCode.Code := FixtureCode;
        SourceCode.Insert(false);
        InventoryPostingGroup.Code := FixtureCode;
        InventoryPostingGroup.Insert(false);
        GenProductPostingGroup.Code := FixtureCode;
        GenProductPostingGroup.Insert(false);
        GeneralPostingSetup."Gen. Prod. Posting Group" := FixtureCode;
        GeneralPostingSetup."Inventory Adjmt. Account" := FixtureCode;
        GeneralPostingSetup."Direct Cost Applied Account" := FixtureCode;
        GeneralPostingSetup."COGS Account" := FixtureCode;
        GeneralPostingSetup.Insert(false);
        InventoryPostingSetup."Location Code" := FixtureCode;
        InventoryPostingSetup."Invt. Posting Group Code" := FixtureCode;
        InventoryPostingSetup."Inventory Account" := FixtureCode;
        InventoryPostingSetup.Insert(false);
    end;

    /// <summary>Posts stock at the fixture location and makes its item ledger entry the source of the inspection.</summary>
    local procedure AddStock(var Inspection: Record "Qlty. Inspection Header"; Quantity: Decimal; BinCode: Code[20]; LotNo: Code[50]; VariantCode: Code[10])
    var
        JournalLine: Record "Item Journal Line";
        Tracking: Record "Reservation Entry";
        ItemLedgerEntry: Record "Item Ledger Entry";
        ItemJnlPostLine: Codeunit "Item Jnl.-Post Line";
    begin
        NextDocument += 1;
        JournalLine."Journal Template Name" := ItemTemplateCode;
        JournalLine."Journal Batch Name" := FixtureCode;
        JournalLine."Line No." := 1000;
        JournalLine."Entry Type" := JournalLine."Entry Type"::"Positive Adjmt.";
        JournalLine.Validate("Posting Date", WorkDate());
        JournalLine."Document No." := CopyStr(FixtureCode + Format(NextDocument), 1, MaxStrLen(JournalLine."Document No."));
        JournalLine.Validate("Item No.", FixtureCode);
        JournalLine.Validate("Variant Code", VariantCode);
        JournalLine.Validate("Location Code", FixtureCode);
        JournalLine."Bin Code" := BinCode;
        JournalLine.Validate(Quantity, Quantity);
        JournalLine."Source Code" := FixtureCode;
        if LotNo <> '' then begin
            // Standard posting reads tracking from the line's reservation entry, as the Item Tracking Lines page creates it.
            if Tracking.FindLast() then;
            Tracking.Init();
            Tracking."Entry No." += 1;
            Tracking.Positive := true;
            Tracking."Item No." := FixtureCode;
            Tracking."Location Code" := FixtureCode;
            Tracking."Reservation Status" := Tracking."Reservation Status"::Prospect;
            Tracking."Source Type" := Database::"Item Journal Line";
            Tracking."Source Subtype" := JournalLine."Entry Type"::"Positive Adjmt.".AsInteger();
            Tracking."Source ID" := ItemTemplateCode;
            Tracking."Source Batch Name" := FixtureCode;
            Tracking."Source Ref. No." := JournalLine."Line No.";
            Tracking."Qty. per Unit of Measure" := 1;
            Tracking.Quantity := Quantity;
            Tracking."Quantity (Base)" := Quantity;
            Tracking."Qty. to Handle (Base)" := Quantity;
            Tracking."Qty. to Invoice (Base)" := Quantity;
            Tracking."Creation Date" := WorkDate();
            Tracking."Lot No." := LotNo;
            Tracking.UpdateItemTracking();
            Tracking.Insert(false);
        end;
        ItemJnlPostLine.RunWithCheck(JournalLine);
        Tracking.Reset();
        Tracking.SetRange("Item No.", FixtureCode);
        Tracking.SetRange("Source Type", Database::"Item Journal Line");
        Tracking.DeleteAll(false);
        if BinCode <> '' then
            AddBinContent(JournalLine, LotNo);
        ItemLedgerEntry.SetRange("Item No.", FixtureCode);
        ItemLedgerEntry.FindLast();
        Inspection."Source RecordId" := ItemLedgerEntry.RecordId();
        Inspection.Modify(false);
        Commit();
    end;

    local procedure AddBinContent(JournalLine: Record "Item Journal Line"; LotNo: Code[50])
    var
        BinContent: Record "Bin Content";
        WarehouseEntry: Record "Warehouse Entry";
        ItemTrackingCode: Record "Item Tracking Code";
        LastEntryNo: Integer;
    begin
        BinContent."Location Code" := FixtureCode;
        BinContent."Bin Code" := JournalLine."Bin Code";
        BinContent."Item No." := FixtureCode;
        BinContent."Unit of Measure Code" := FixtureCode;
        BinContent."Qty. per Unit of Measure" := 1;
        if BinContent.Insert(false) then;
        if WarehouseEntry.FindLast() then
            LastEntryNo := WarehouseEntry."Entry No.";
        Clear(WarehouseEntry);
        WarehouseEntry."Entry No." := LastEntryNo + 1;
        WarehouseEntry."Entry Type" := WarehouseEntry."Entry Type"::"Positive Adjmt.";
        WarehouseEntry."Location Code" := FixtureCode;
        WarehouseEntry."Bin Code" := JournalLine."Bin Code";
        WarehouseEntry."Item No." := FixtureCode;
        WarehouseEntry."Unit of Measure Code" := FixtureCode;
        WarehouseEntry."Qty. per Unit of Measure" := 1;
        WarehouseEntry.Quantity := JournalLine.Quantity;
        WarehouseEntry."Qty. (Base)" := JournalLine.Quantity;
        WarehouseEntry."Source No." := JournalLine."Document No.";
        WarehouseEntry."Registering Date" := JournalLine."Posting Date";
        ItemTrackingCode.Get(FixtureCode);
        if ItemTrackingCode."Lot Warehouse Tracking" then
            WarehouseEntry."Lot No." := LotNo;
        WarehouseEntry.Insert(false);
    end;

    local procedure DestinationCode(): Code[10]
    begin
        exit(CopyStr('D' + CopyStr(FixtureCode, 2), 1, 10));
    end;

    local procedure Dispatch(Request: JsonObject; MessageType: Text; LanguageId: Integer) Response: JsonObject
    var
        Dispatcher: Codeunit "Dispatcher ori";
        RequestContent: BigText;
        ResponseContent: BigText;
        RequestText: Text;
        ResponseText: Text;
        ResponseContentType: Text[100];
        MessageId: Guid;
        TaskId: Guid;
        ResponseTime: Duration;
        Type: Enum "Message Type ori";
    begin
        Type := Enum::"Message Type ori".FromInteger(Enum::"Message Type ori".Ordinals().Get(Enum::"Message Type ori".Names().IndexOf(MessageType)));
        Request.WriteTo(RequestText);
        RequestContent.AddText(RequestText);
        Dispatcher.EnqueueAndProcess(Type, Enum::"Message Version ori"::"1.0", '', 'quality82-tests', 'application/json', RequestContent, TaskId, LanguageId, MessageId, ResponseContent, ResponseContentType, ResponseTime);
        ResponseContent.GetSubText(ResponseText, 1);
        Response.ReadFrom(ResponseText);
    end;

    local procedure ReadText(Response: JsonObject; PropertyName: Text): Text
    var
        Token: JsonToken;
        ResponseText: Text;
    begin
        Response.WriteTo(ResponseText);
        Assert.IsTrue(Response.Get(PropertyName, Token), 'Response property missing: ' + PropertyName + ' in ' + ResponseText);
        exit(Token.AsValue().AsText());
    end;

    /// <summary>Removes the owned records and restores the setup; posted entries of the owned item go with the test isolation.</summary>
    local procedure Cleanup(Inspection: Record "Qlty. Inspection Header")
    var
        Item: Record Item;
        Unit: Record "Unit of Measure";
        ItemUnit: Record "Item Unit of Measure";
        ItemVariant: Record "Item Variant";
        ItemTrackingCode: Record "Item Tracking Code";
        Location: Record Location;
        Bin: Record Bin;
        BinType: Record "Bin Type";
        BinContent: Record "Bin Content";
        JournalLine: Record "Item Journal Line";
        JournalTemplate: Record "Item Journal Template";
        JournalBatch: Record "Item Journal Batch";
        ReservationEntry: Record "Reservation Entry";
        TransferHeader: Record "Transfer Header";
        Setup: Record "Qlty. Management Setup";
        GeneralLedgerSetup: Record "General Ledger Setup";
        UserSetup: Record "User Setup";
    begin
        if CopyStr(FixtureCode, 1, 4) <> 'Q82-' then
            Error('Only owned Q82 fixtures may be removed.');
        JournalLine.SetRange("Item No.", FixtureCode);
        JournalLine.DeleteAll(false);
        ReservationEntry.SetRange("Item No.", FixtureCode);
        ReservationEntry.DeleteAll(false);
        TransferHeader.SetRange("Qlty. Inspection No.", FixtureCode);
        TransferHeader.DeleteAll(true);
        JournalBatch.SetRange(Name, FixtureCode);
        JournalBatch.DeleteAll(false);
        JournalTemplate.Get(FixtureCode);
        JournalTemplate.Delete(false);
        Inspection.Get(FixtureCode, 0);
        Inspection.Delete(false);
        BinContent.SetRange("Location Code", FixtureCode);
        BinContent.DeleteAll(false);
        Bin.SetRange("Location Code", FixtureCode);
        Bin.DeleteAll(false);
        BinType.SetRange(Code, FixtureCode);
        BinType.DeleteAll(false);
        ItemUnit.SetRange("Item No.", FixtureCode);
        ItemUnit.DeleteAll(false);
        ItemVariant.SetRange("Item No.", FixtureCode);
        ItemVariant.DeleteAll(false);
        Item.Get(FixtureCode);
        Item.Delete(false);
        ItemTrackingCode.Get(FixtureCode);
        ItemTrackingCode.Delete(false);
        Unit.Get(FixtureCode);
        Unit.Delete(false);
        Location.SetFilter(Code, '%1|%2', FixtureCode, DestinationCode());
        Location.DeleteAll(false);
        GeneralLedgerSetup.Get();
        GeneralLedgerSetup."Allow Posting From" := PriorGeneralLedgerSetup."Allow Posting From";
        GeneralLedgerSetup."Allow Posting To" := PriorGeneralLedgerSetup."Allow Posting To";
        GeneralLedgerSetup.Modify(false);
        if HadUserSetup then begin
            UserSetup.Get(UserId());
            UserSetup."Allow Posting From" := PriorUserSetup."Allow Posting From";
            UserSetup."Allow Posting To" := PriorUserSetup."Allow Posting To";
            UserSetup.Modify(false);
        end;
        WorkDate(PriorWorkDate);
        Setup.Get();
        if HadSetup then begin
            Setup."Item Journal Batch Name" := PriorSetup."Item Journal Batch Name";
            Setup."Item Reclass. Batch Name" := PriorSetup."Item Reclass. Batch Name";
            Setup.Modify(false);
        end else
            Setup.Delete(false);
        Commit();
    end;
}
