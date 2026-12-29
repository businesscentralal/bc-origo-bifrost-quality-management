namespace Origo.Bifrost.QualityManagement.Test;

using Microsoft.Inventory.Item;
using Microsoft.Inventory.Ledger;
using Microsoft.Inventory.Location;
using Microsoft.Inventory.Transfer;
using Microsoft.Foundation.UOM;
using Microsoft.Inventory.Tracking;
using Microsoft.QualityManagement.Document;
using Microsoft.Warehouse.Ledger;
using Microsoft.Warehouse.Structure;
using Origo.Bifrost;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>Issue 14: real standard transfer order creation, refusals, rollback and permissions through the dispatcher.</summary>
codeunit 97268 "Quality Transfer Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        FixtureCode: Code[10];

    /// <summary>The new message type keeps its published ordinal.</summary>
    [Test]
    procedure Scenario_AC01_Ordinal_IsPinned()
    begin
        // Story #14, AC01 | Time: No date dependency | Risk: none
        Assert.AreEqual(10035298, Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder".AsInteger(), 'The published ordinal must never change.');
    end;

    /// <summary>The contract declares the write effect, the not-idempotent warning and an Icelandic overview.</summary>
    [Test]
    procedure Scenario_AC01_Discovery_DeclaresNotIdempotentWrite()
    var
        Contract: Interface "Msg Contract ori";
        Effect: JsonObject;
        Token: JsonToken;
        Overview: Text;
        Notes: Text;
        PriorLanguage: Integer;
        NotesFound: Boolean;
        OverviewFound: Boolean;
    begin
        // Story #14, AC01 | Time: No date dependency | Risk: none
        Contract := Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder";
        Assert.IsTrue(Contract.GetEffect(Effect), 'The effect chapter must exist.');
        Effect.Get('effect', Token);
        Assert.AreEqual('irreversible', Token.AsValue().AsText(), 'The type must be classified as irreversible.');
        Effect.Get('idempotent', Token);
        Assert.IsFalse(Token.AsValue().AsBoolean(), 'The type is not idempotent.');
        PriorLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        NotesFound := Contract.GetNotes(Notes);
        OverviewFound := Contract.GetOverview(Overview);
        GlobalLanguage(PriorLanguage);
        Assert.IsTrue(NotesFound, 'Notes must exist.');
        Assert.IsTrue(Notes.Contains('Not idempotent'), 'The notes must warn about repeats.');
        Assert.IsTrue(OverviewFound, 'Overview must exist.');
        Assert.IsTrue(Overview.Contains('expectedCount counts the one quality inspection'), 'The count unit must be named.');
        GlobalLanguage(1039);
        Contract.GetNotes(Notes);
        Contract.GetOverview(Overview);
        GlobalLanguage(PriorLanguage);
        Assert.IsTrue(Notes.Contains('Not idempotent'), 'The notes are English only and must carry the warning.');
        Assert.IsTrue(Overview.Contains('millilagerfærslur'), 'The Icelandic overview must exist.');
    end;

    /// <summary>A failed quantity becomes one unposted direct transfer order.</summary>
    [Test]
    procedure Scenario_AC02_Direct_CreatesUnpostedTransferOrder()
    begin
        // Story #14, AC02 | Time: WorkDate | Risk: owned Q14 fixtures only
        VerifyScenario('direct', 1033);
        VerifyScenario('direct', 1039);
    end;

    /// <summary>An in-transit location produces an in-transit transfer order.</summary>
    [Test]
    procedure Scenario_AC02_InTransit_CreatesInTransitTransferOrder()
    begin
        // Story #14, AC02 | Time: WorkDate | Risk: owned Q14 fixtures only
        VerifyScenario('inTransit', 1033);
        VerifyScenario('inTransit', 1039);
    end;

    /// <summary>The passed basis and an explicit quantity select the transferred quantity.</summary>
    [Test]
    procedure Scenario_AC02_PassedAndSpecificQuantity_SelectQuantity()
    begin
        // Story #14, AC02 | Time: WorkDate | Risk: owned Q14 fixtures only
        VerifyScenario('passed', 1033);
        VerifyScenario('specific', 1033);
    end;

    /// <summary>Each malformed identifier is refused with the typed MissingParameter error.</summary>
    [Test]
    procedure Scenario_AC03_InspectionId_RefusedTyped()
    begin
        // Story #14, AC03 | Time: No date dependency | Risk: owned Q14 fixtures only
        VerifyScenario('missingId', 1033);
        VerifyScenario('emptyId', 1033);
        VerifyScenario('malformedId', 1033);
        VerifyScenario('nullId', 1039);
        VerifyScenario('nonTextId', 1033);
    end;

    /// <summary>A missing destination is refused before any change.</summary>
    [Test]
    procedure Scenario_AC03_MissingDestination_RefusedTyped()
    begin
        // Story #14, AC03 | Time: No date dependency | Risk: owned Q14 fixtures only
        VerifyScenario('noDestination', 1033);
        VerifyScenario('noDestination', 1039);
    end;

    /// <summary>Confirmation, unknown keys, filter syntax and zero quantities are refused typed.</summary>
    [Test]
    procedure Scenario_AC03_InvalidInput_RefusedTyped()
    begin
        // Story #14, AC03 | Time: No date dependency | Risk: owned Q14 fixtures only
        VerifyScenario('noConfirm', 1033);
        VerifyScenario('falseConfirm', 1033);
        VerifyScenario('unknown', 1033);
        VerifyScenario('filterLocation', 1033);
        VerifyScenario('filterBin', 1033);
        VerifyScenario('unknownInspection', 1033);
        VerifyScenario('zeroInspection', 1033);
        VerifyScenario('zeroQuantity', 1033);
        VerifyScenario('badBasis', 1033);
    end;

    /// <summary>A Microsoft refusal and a late failure leave no transfer order behind.</summary>
    [Test]
    procedure Scenario_AC03_MicrosoftRefusalAndLateFailure_RollBack()
    begin
        // Story #14, AC03 | Time: No date dependency | Risk: owned Q14 fixtures only
        VerifyScenario('unknownDestination', 1033);
        VerifyScenario('late', 1033);
    end;

    /// <summary>A count other than one is refused before any change; an omitted count only previews.</summary>
    [Test]
    procedure Scenario_AC04_ExpectedCount_IsEnforced()
    begin
        // Story #14, AC04 | Time: No date dependency | Risk: owned Q14 fixtures only
        VerifyScenario('count0', 1033);
        VerifyScenario('count2', 1033);
        VerifyScenario('omittedCount', 1033);
    end;

    /// <summary>Roles without the transfer capability are refused; the full role succeeds.</summary>
    [Test]
    procedure Scenario_AC05_RoleMatrix()
    begin
        // Story #14, AC05 | Time: WorkDate | Risk: permissions restored
        VerifyScenario('noRole', 1033);
        VerifyScenario('readRole', 1033);
        VerifyScenario('fullRole', 1033);
    end;

    /// <summary>The requested bin is on the saved line, although the item has another default bin at the destination.</summary>
    [Test]
    procedure Scenario_87_AC01_RequestedBin_IsOnTheLine()
    begin
        // Story #87, AC01 | Time: WorkDate | Risk: owned Q14 fixtures only
        VerifyBinAccepted(1033, 'B2', 'B2');
        VerifyBinAccepted(1039, 'B2', 'B2');
    end;

    /// <summary>An omitted or blank bin leaves the item's default bin, as before.</summary>
    [Test]
    procedure Scenario_87_AC01_OmittedOrBlankBin_KeepsDefaultBin()
    begin
        // Story #87, AC01 | Time: WorkDate | Risk: owned Q14 fixtures only
        VerifyBinAccepted(1033, '<omit>', 'B1');
        VerifyBinAccepted(1033, '', 'B1');
    end;

    /// <summary>A bin that is not at the destination is refused, also when another location has it.</summary>
    [Test]
    procedure Scenario_87_AC02_UnknownBin_Refused()
    begin
        // Story #87, AC02 | Time: No date dependency | Risk: owned Q14 fixtures only
        VerifyBinRefused('unknownBin', 1033, 'B9', 'RecordNotFound');
        VerifyBinRefused('unknownBin', 1039, 'B9', 'RecordNotFound');
        VerifyBinRefused('otherLocationBin', 1033, 'X1', 'RecordNotFound');
        VerifyBinRefused('otherLocationBin', 1039, 'X1', 'RecordNotFound');
    end;

    /// <summary>A destination without mandatory bins, or with directed put-away and pick, cannot take a bin.</summary>
    [Test]
    procedure Scenario_87_AC02_LocationCannotTakeABin_Refused()
    begin
        // Story #87, AC02 | Time: No date dependency | Risk: owned Q14 fixtures only
        VerifyBinRefused('noBins', 1033, 'B2', 'PreconditionFailed');
        VerifyBinRefused('noBins', 1039, 'B2', 'PreconditionFailed');
        VerifyBinRefused('directed', 1033, 'B2', 'PreconditionFailed');
        VerifyBinRefused('directed', 1039, 'B2', 'PreconditionFailed');
        // The location setup is checked before the bin.
        VerifyBinRefused('noBins', 1033, 'B9', 'PreconditionFailed');
    end;

    /// <summary>A malformed bin is refused as input; an unknown inspection or destination is not reported as a bin problem.</summary>
    [Test]
    procedure Scenario_87_AC02_InvalidAndCombinedInput_Refused()
    begin
        // Story #87, AC02 | Time: No date dependency | Risk: owned Q14 fixtures only
        VerifyBinRefused('malformed', 1033, 'B*', 'InvalidParameter');
        VerifyBinRefused('malformed', 1033, PadStr('', 21, 'B'), 'InvalidParameter');
        VerifyBinRefused('unknownInspection', 1033, 'B9', 'RecordNotFound');
        VerifyBinRefused('unknownDestination', 1033, 'B9', '');
    end;

    /// <summary>Stock in two source bins gives two orders, and each line carries the requested bin.</summary>
    [Test]
    procedure Scenario_87_AC01_TwoSourceBins_EveryLineGetsTheBin()
    var
        Inspection: Record "Qlty. Inspection Header";
        Request: JsonObject;
        Response: JsonObject;
        Numbers: JsonArray;
        Token: JsonToken;
        Number: JsonToken;
        ResponseText: Text;
    begin
        // Story #87, AC01 | Time: WorkDate | Risk: owned Q14 fixtures only
        // [GIVEN] Two source bins with two each, and three failed.
        LowerPermissions.SetOutsideO365Scope();
        CreateBinFixture(Inspection);
        AddSourceBins(Inspection);
        Request := BinRequest(Inspection, 'B2');
        Commit();
        // [WHEN] The failed quantity is transferred.
        Response := Dispatch(Request, 1033);
        // [THEN] Both orders carry the requested bin.
        Response.WriteTo(ResponseText);
        Assert.AreEqual('Success', ReadText(Response, 'status'), ResponseText);
        Response.Get('transferOrderNos', Token);
        Numbers := Token.AsArray();
        Assert.AreEqual(2, Numbers.Count(), 'One order per source bin: ' + ResponseText);
        foreach Number in Numbers do
            VerifyLineBin(Number.AsValue().AsText(), 'B2');
        Cleanup(Inspection);
    end;

    /// <summary>Setting the bin leaves the tracking entries of a lot-tracked item as they are without a bin.</summary>
    [Test]
    procedure Scenario_87_AC01_LotTracked_TrackingUnchanged()
    var
        Inspection: Record "Qlty. Inspection Header";
        WithoutBin: Text;
        WithBin: Text;
    begin
        // Story #87, AC01 | Time: WorkDate | Risk: owned Q14 fixtures only
        // [GIVEN] A lot-tracked item and an inspection of one lot.
        LowerPermissions.SetOutsideO365Scope();
        CreateBinFixture(Inspection);
        AddLotTracking(Inspection);
        Commit();
        // [WHEN] The same call runs without and with a bin.
        WithoutBin := TransferAndReadTracking(Inspection, '<omit>', 'B1');
        WithBin := TransferAndReadTracking(Inspection, 'B2', 'B2');
        // [THEN] Every entry of the item, outbound (subtype 0) and inbound (subtype 1), is the same.
        // Microsoft's disposition writes only the outbound entry; an inbound entry appearing with a bin would differ.
        Assert.IsTrue(WithoutBin.Contains('|0:'), 'Outbound tracking is expected: ' + WithoutBin);
        Assert.AreEqual(WithoutBin, WithBin, 'The bin must not change the item tracking.');
        Cleanup(Inspection);
    end;

    /// <summary>The app role with ordinary Microsoft permissions can set the bin.</summary>
    [Test]
    procedure Scenario_87_AC01_FullRole_SetsBin()
    var
        Inspection: Record "Qlty. Inspection Header";
        Request: JsonObject;
        Response: JsonObject;
        Numbers: JsonToken;
        Number: JsonToken;
        ResponseText: Text;
    begin
        // Story #87, AC01 | Time: WorkDate | Risk: permissions restored
        LowerPermissions.SetOutsideO365Scope();
        CreateBinFixture(Inspection);
        Request := BinRequest(Inspection, 'B2');
        Commit();
        LowerPermissions.SetExactPermissionSet('BIFROST API ori');
        LowerPermissions.AddPermissionSet('BIFROST QM Full ori');
        LowerPermissions.AddPermissionSet('D365 BUS FULL ACCESS');
        LowerPermissions.AddPermissionSet('QM Transfer Test ori');
        Response := Dispatch(Request, 1033);
        LowerPermissions.SetOutsideO365Scope();
        Response.WriteTo(ResponseText);
        Assert.AreEqual('Success', ReadText(Response, 'status'), ResponseText);
        Response.Get('transferOrderNos', Numbers);
        Numbers.AsArray().Get(0, Number);
        VerifyLineBin(Number.AsValue().AsText(), 'B2');
        Cleanup(Inspection);
    end;

    local procedure VerifyBinAccepted(LanguageId: Integer; SentBin: Text; ExpectedBin: Code[20])
    var
        Inspection: Record "Qlty. Inspection Header";
        Response: JsonObject;
        Numbers: JsonToken;
        Number: JsonToken;
        Request: JsonObject;
        ResponseText: Text;
    begin
        LowerPermissions.SetOutsideO365Scope();
        CreateBinFixture(Inspection);
        Request := BinRequest(Inspection, SentBin);
        Commit();
        Response := Dispatch(Request, LanguageId);
        Response.WriteTo(ResponseText);
        Assert.AreEqual('Success', ReadText(Response, 'status'), ResponseText);
        Response.Get('transferOrderNos', Numbers);
        Assert.AreEqual(1, Numbers.AsArray().Count(), 'One order is expected.');
        Numbers.AsArray().Get(0, Number);
        VerifyLineBin(Number.AsValue().AsText(), ExpectedBin);
        Cleanup(Inspection);
    end;

    local procedure VerifyBinRefused(Scenario: Text; LanguageId: Integer; SentBin: Text; ExpectedCode: Text)
    var
        Inspection: Record "Qlty. Inspection Header";
        Location: Record Location;
        TransferHeader: Record "Transfer Header";
        Request: JsonObject;
        Response: JsonObject;
        NextStep: Text;
        ResponseText: Text;
    begin
        LowerPermissions.SetOutsideO365Scope();
        CreateBinFixture(Inspection);
        Request := BinRequest(Inspection, SentBin);
        Location.Get('D' + CopyStr(FixtureCode, 2));
        case Scenario of
            'noBins':
                begin
                    Location."Bin Mandatory" := false;
                    Location.Modify(false);
                end;
            'directed':
                begin
                    Location."Directed Put-away and Pick" := true;
                    Location.Modify(false);
                end;
            'unknownInspection':
                Request.Replace('inspectionSystemId', Format(CreateGuid(), 0, 4));
            'unknownDestination':
                Request.Replace('destinationLocationCode', 'NOSUCH');
        end;
        Commit();
        Response := Dispatch(Request, LanguageId);
        Response.WriteTo(ResponseText);
        Assert.AreEqual('Error', ReadText(Response, 'status'), ResponseText);
        TransferHeader.SetRange("Qlty. Inspection No.", FixtureCode);
        Assert.IsTrue(TransferHeader.IsEmpty(), 'A refusal must leave no transfer order.');
        case Scenario of
            'unknownDestination':
                Assert.AreNotEqual('destinationBinCode', ReadText(Response, 'parameter'), 'The refusal is about the location: ' + ResponseText);
            'unknownInspection':
                VerifyTyped(Response, ExpectedCode, 'inspectionSystemId', LanguageId);
            else begin
                VerifyTyped(Response, ExpectedCode, 'destinationBinCode', LanguageId);
                if Scenario <> 'malformed' then begin
                    NextStep := ReadText(Response, 'nextStep');
                    if LanguageId = 1039 then
                        Assert.IsTrue(NextStep.Contains('destinationBinCode') and (NextStep.Contains('Slepptu') or NextStep.Contains('Sendu')), 'Icelandic next step: ' + NextStep)
                    else
                        Assert.IsTrue(NextStep.Contains('destinationBinCode') and NextStep.Contains('othing was changed'), 'English next step: ' + NextStep);
                    Assert.AreEqual(Scenario = 'directed', NextStep.Contains('put-away') or NextStep.Contains('frágang'), 'Only the directed refusal names put-away: ' + NextStep);
                end;
            end;
        end;
        Cleanup(Inspection);
    end;

    local procedure VerifyLineBin(OrderNo: Text; ExpectedBin: Code[20])
    var
        TransferLine: Record "Transfer Line";
    begin
        TransferLine.SetRange("Document No.", OrderNo);
        TransferLine.SetRange("Derived From Line No.", 0);
        Assert.AreEqual(1, TransferLine.Count(), 'One line per order is expected.');
        TransferLine.FindFirst();
        Assert.AreEqual(ExpectedBin, TransferLine."Transfer-To Bin Code", 'The destination bin on the line.');
    end;

    local procedure BinRequest(Inspection: Record "Qlty. Inspection Header"; SentBin: Text) Request: JsonObject
    begin
        Request.Add('inspectionSystemId', Format(Inspection.SystemId, 0, 4));
        Request.Add('quantityBasis', 'failed');
        Request.Add('sourceLocationCode', FixtureCode);
        Request.Add('destinationLocationCode', 'D' + CopyStr(FixtureCode, 2));
        Request.Add('confirm', true);
        Request.Add('expectedCount', 1);
        if SentBin <> '<omit>' then
            Request.Add('destinationBinCode', SentBin);
    end;

    /// <summary>The destination requires bins B1 and B2, B1 being the item's default bin; another location has bin X1.</summary>
    local procedure CreateBinFixture(var Inspection: Record "Qlty. Inspection Header")
    var
        Setup: Record "Setup ori";
        Location: Record Location;
        BinContent: Record "Bin Content";
    begin
        CreateFixture(Inspection);
        Setup.InsertIfNotExists();
        Location.Get('D' + CopyStr(FixtureCode, 2));
        Location."Bin Mandatory" := true;
        Location.Modify(false);
        Location.Init();
        Location.Code := 'E' + CopyStr(FixtureCode, 2);
        Location."Bin Mandatory" := true;
        Location.Insert(false);
        CreateBin('D' + CopyStr(FixtureCode, 2), 'B1');
        CreateBin('D' + CopyStr(FixtureCode, 2), 'B2');
        CreateBin('E' + CopyStr(FixtureCode, 2), 'X1');
        BinContent."Location Code" := 'D' + CopyStr(FixtureCode, 2);
        BinContent."Bin Code" := 'B1';
        BinContent."Item No." := FixtureCode;
        BinContent."Unit of Measure Code" := FixtureCode;
        BinContent."Qty. per Unit of Measure" := 1;
        BinContent.Fixed := true;
        BinContent.Default := true;
        BinContent.Insert(false);
    end;

    local procedure CreateBin(LocationCode: Code[10]; BinCode: Code[20])
    var
        Bin: Record Bin;
    begin
        Bin."Location Code" := LocationCode;
        Bin.Code := BinCode;
        Bin.Insert(false);
    end;

    /// <summary>Puts two of the item in each of two source bins; the records are inserted, nothing is posted.</summary>
    local procedure AddSourceBins(var Inspection: Record "Qlty. Inspection Header")
    var
        Item: Record Item;
        Location: Record Location;
        BinContent: Record "Bin Content";
        WarehouseEntry: Record "Warehouse Entry";
        BinCode: Text;
        EntryNo: Integer;
    begin
        Location.Get(FixtureCode);
        Location."Bin Mandatory" := true;
        Location.Modify(false);
        if WarehouseEntry.FindLast() then
            EntryNo := WarehouseEntry."Entry No.";
        foreach BinCode in 'S1,S2'.Split(',') do begin
            CreateBin(FixtureCode, CopyStr(BinCode, 1, 20));
            BinContent.Init();
            BinContent."Location Code" := FixtureCode;
            BinContent."Bin Code" := CopyStr(BinCode, 1, 20);
            BinContent."Item No." := FixtureCode;
            BinContent."Unit of Measure Code" := FixtureCode;
            BinContent."Qty. per Unit of Measure" := 1;
            BinContent.Insert(false);
            EntryNo += 1;
            WarehouseEntry.Init();
            WarehouseEntry."Entry No." := EntryNo;
            WarehouseEntry."Entry Type" := WarehouseEntry."Entry Type"::"Positive Adjmt.";
            WarehouseEntry."Location Code" := FixtureCode;
            WarehouseEntry."Bin Code" := BinContent."Bin Code";
            WarehouseEntry."Item No." := FixtureCode;
            WarehouseEntry."Unit of Measure Code" := FixtureCode;
            WarehouseEntry."Qty. per Unit of Measure" := 1;
            WarehouseEntry.Quantity := 2;
            WarehouseEntry."Qty. (Base)" := 2;
            WarehouseEntry.Insert(false);
        end;
        Item.Get(FixtureCode);
        Inspection."Source RecordId" := Item.RecordId();
        Inspection.Modify(false);
    end;

    local procedure AddLotTracking(var Inspection: Record "Qlty. Inspection Header")
    var
        Item: Record Item;
        ItemTrackingCode: Record "Item Tracking Code";
    begin
        ItemTrackingCode.Code := FixtureCode;
        ItemTrackingCode."Lot Specific Tracking" := true;
        ItemTrackingCode.Insert(false);
        Item.Get(FixtureCode);
        Item."Item Tracking Code" := FixtureCode;
        Item.Modify(false);
        Inspection."Source Lot No." := 'LOT87';
        Inspection.Modify(false);
    end;

    local procedure TransferAndReadTracking(Inspection: Record "Qlty. Inspection Header"; SentBin: Text; ExpectedBin: Code[20]) Tracking: Text
    var
        Reservation: Record "Reservation Entry";
        TransferHeader: Record "Transfer Header";
        Response: JsonObject;
        ResponseText: Text;
    begin
        Response := Dispatch(BinRequest(Inspection, SentBin), 1033);
        Response.WriteTo(ResponseText);
        Assert.AreEqual('Success', ReadText(Response, 'status'), ResponseText);
        TransferHeader.SetRange("Qlty. Inspection No.", FixtureCode);
        TransferHeader.FindFirst();
        VerifyLineBin(TransferHeader."No.", ExpectedBin);
        Reservation.SetCurrentKey("Entry No.", Positive);
        Reservation.SetRange("Item No.", FixtureCode);
        if Reservation.FindSet() then
            repeat
                Tracking += StrSubstNo('|%1:%2:%3:%4:%5:%6', Reservation."Source Subtype", Reservation."Location Code", Reservation."Quantity (Base)", Reservation."Lot No.", Reservation."Reservation Status", Reservation."Source Ref. No.");
            until Reservation.Next() = 0;
        // Tracking is removed first, so deleting the order does not ask about reservations.
        Reservation.DeleteAll(false);
        TransferHeader.DeleteAll(true);
        Commit();
    end;

    local procedure VerifyScenario(Scenario: Text; LanguageId: Integer)
    var
        Inspection: Record "Qlty. Inspection Header";
        Setup: Record "Setup ori";
        Fault: Codeunit "Quality Transfer Fault ori";
        Request: JsonObject;
        Response: JsonObject;
        PriorConfirm: Boolean;
        ExpectSuccess: Boolean;
    begin
        // [GIVEN] All business fixture records are created for this test, including the locations.
        LowerPermissions.SetOutsideO365Scope();
        CreateFixture(Inspection);
        Request.Add('inspectionSystemId', Format(Inspection.SystemId, 0, 4));
        Request.Add('quantityBasis', 'failed');
        Request.Add('sourceLocationCode', FixtureCode);
        Request.Add('destinationLocationCode', 'D' + CopyStr(FixtureCode, 2));
        Request.Add('confirm', true);
        Request.Add('expectedCount', 1);
        ExpectSuccess := Scenario in ['direct', 'inTransit', 'passed', 'specific', 'fullRole'];
        case Scenario of
            'inTransit':
                Request.Add('inTransitLocationCode', 'T' + CopyStr(FixtureCode, 2));
            'passed':
                Request.Replace('quantityBasis', 'passed');
            'specific':
                Request.Add('quantity', 1);
            'missingId':
                Request.Remove('inspectionSystemId');
            'emptyId':
                Request.Replace('inspectionSystemId', '');
            'malformedId':
                Request.Replace('inspectionSystemId', 'not-a-guid');
            'nullId':
                Request.Replace('inspectionSystemId', '00000000-0000-0000-0000-000000000000');
            'nonTextId':
                Request.Replace('inspectionSystemId', 42);
            'unknownInspection':
                Request.Replace('inspectionSystemId', Format(CreateGuid(), 0, 4));
            'noDestination':
                Request.Remove('destinationLocationCode');
            'noConfirm':
                Request.Remove('confirm');
            'falseConfirm':
                Request.Replace('confirm', false);
            'unknown':
                Request.Add('unexpected', true);
            'filterLocation':
                Request.Replace('sourceLocationCode', '*');
            'filterBin':
                Request.Add('sourceBinCode', 'A|B');
            'zeroInspection':
                begin
                    Inspection."Fail Quantity" := 0;
                    Inspection.Modify(false);
                end;
            'zeroQuantity':
                Request.Add('quantity', 0);
            'badBasis':
                Request.Replace('quantityBasis', 'sample');
            'unknownDestination':
                Request.Replace('destinationLocationCode', 'NOSUCH');
            'count0':
                Request.Replace('expectedCount', 0);
            'count2':
                Request.Replace('expectedCount', 2);
            'omittedCount':
                Request.Remove('expectedCount');
        end;
        Setup.InsertIfNotExists();
        if Scenario = 'omittedCount' then
            PriorConfirm := SetIrreversibleConfirm(true);
        Commit();
        case Scenario of
            'noRole':
                begin
                    LowerPermissions.SetExactPermissionSet('BIFROST API ori');
                    LowerPermissions.AddPermissionSet('QltyMgmt - Inspector');
                    LowerPermissions.AddPermissionSet('QM Transfer Test ori');
                end;
            'readRole':
                begin
                    LowerPermissions.SetExactPermissionSet('BIFROST API ori');
                    LowerPermissions.AddPermissionSet('BIFROST QM Read ori');
                    LowerPermissions.AddPermissionSet('QM Transfer Test ori');
                end;
            'fullRole':
                begin
                    LowerPermissions.SetExactPermissionSet('BIFROST API ori');
                    LowerPermissions.AddPermissionSet('BIFROST QM Full ori');
                    LowerPermissions.AddPermissionSet('D365 BUS FULL ACCESS');
                    LowerPermissions.AddPermissionSet('QM Transfer Test ori');
                end;
        end;
        if Scenario = 'late' then
            BindSubscription(Fault);
        // [WHEN] The real dispatcher executes the standard disposition.
        Response := Dispatch(Request, LanguageId);
        if Scenario = 'late' then
            UnbindSubscription(Fault);
        LowerPermissions.SetOutsideO365Scope();
        // [THEN] The transfer orders match the request, or nothing was created.
        if ExpectSuccess then
            VerifySuccess(Response, Scenario)
        else
            VerifyRefusal(Response, Scenario, LanguageId);
        if Scenario = 'omittedCount' then
            SetIrreversibleConfirm(PriorConfirm);
        Cleanup(Inspection);
    end;

    local procedure SetIrreversibleConfirm(NewValue: Boolean) Prior: Boolean
    var
        Setup: Record "Setup ori";
        SetupRef: RecordRef;
        ConfirmField: FieldRef;
        FieldIndex: Integer;
    begin
        // The field is protected; the reference lets the test restore the prior setting exactly.
        Setup.Get();
        SetupRef.GetTable(Setup);
        for FieldIndex := 1 to SetupRef.FieldCount() do
            if SetupRef.FieldIndex(FieldIndex).Name() = 'Require Irreversible Confirm' then
                ConfirmField := SetupRef.FieldIndex(FieldIndex);
        Prior := ConfirmField.Value();
        ConfirmField.Value(NewValue);
        SetupRef.Modify(false);
        Commit();
    end;

    local procedure VerifySuccess(Response: JsonObject; Scenario: Text)
    var
        TransferHeader: Record "Transfer Header";
        TransferLine: Record "Transfer Line";
        ItemLedger: Record "Item Ledger Entry";
        Numbers: JsonArray;
        Token: JsonToken;
        ExpectedQuantity: Decimal;
    begin
        if ReadText(Response, 'status') <> 'Success' then
            Assert.Fail(ReadText(Response, 'error'));
        Response.Get('transferOrderNos', Token);
        Numbers := Token.AsArray();
        Assert.AreEqual(1, Numbers.Count(), 'One transfer order must be reported.');
        Numbers.Get(0, Token);
        TransferHeader.Get(Token.AsValue().AsText());
        Assert.AreEqual(FixtureCode, TransferHeader."Transfer-from Code", 'Source location must be the stock location.');
        Assert.AreEqual('D' + CopyStr(FixtureCode, 2), TransferHeader."Transfer-to Code", 'The destination must be validated by standard code.');
        Assert.AreEqual(FixtureCode, TransferHeader."Qlty. Inspection No.", 'The order must reference the inspection.');
        if Scenario = 'inTransit' then begin
            Assert.AreEqual('T' + CopyStr(FixtureCode, 2), TransferHeader."In-Transit Code", 'The in-transit location must be used.');
            Assert.IsFalse(TransferHeader."Direct Transfer", 'An in-transit transfer is not direct.');
        end else
            Assert.IsTrue(TransferHeader."Direct Transfer", 'Without an in-transit location the transfer is direct.');
        Assert.AreEqual(TransferHeader.Status::Open, TransferHeader.Status, 'The order must stay open.');
        TransferLine.SetRange("Document No.", TransferHeader."No.");
        Assert.AreEqual(1, TransferLine.Count(), 'One standard line is expected.');
        TransferLine.FindFirst();
        Assert.AreEqual(FixtureCode, TransferLine."Item No.", 'Only the inspection item may move.');
        case Scenario of
            'passed':
                ExpectedQuantity := 2;
            'specific':
                ExpectedQuantity := 1;
            else
                ExpectedQuantity := 3;
        end;
        Assert.AreEqual(ExpectedQuantity, TransferLine.Quantity, 'The quantity must come from the selected basis.');
        Assert.AreEqual(0, TransferLine."Quantity Shipped", 'Nothing may be shipped.');
        ItemLedger.SetRange("Item No.", FixtureCode);
        Assert.IsTrue(ItemLedger.IsEmpty(), 'Nothing may be posted.');
    end;

    local procedure VerifyRefusal(Response: JsonObject; Scenario: Text; LanguageId: Integer)
    var
        TransferHeader: Record "Transfer Header";
    begin
        Assert.AreEqual('Error', ReadText(Response, 'status'), 'The operation must return a refusal.');
        TransferHeader.SetRange("Qlty. Inspection No.", FixtureCode);
        Assert.IsTrue(TransferHeader.IsEmpty(), 'A refusal must leave no transfer order.');
        case Scenario of
            'missingId', 'emptyId', 'malformedId', 'nullId', 'nonTextId':
                VerifyTyped(Response, 'MissingParameter', 'inspectionSystemId', LanguageId);
            'noDestination':
                VerifyTyped(Response, 'MissingParameter', 'destinationLocationCode', LanguageId);
            'noConfirm', 'falseConfirm':
                VerifyTyped(Response, 'InvalidParameter', 'confirm', LanguageId);
            'unknown':
                VerifyTyped(Response, 'UnknownParameter', 'unexpected', LanguageId);
            'filterLocation':
                VerifyTyped(Response, 'InvalidParameter', 'sourceLocationCode', LanguageId);
            'filterBin':
                VerifyTyped(Response, 'InvalidParameter', 'sourceBinCode', LanguageId);
            'unknownInspection':
                VerifyTyped(Response, 'RecordNotFound', 'inspectionSystemId', LanguageId);
            'zeroInspection':
                VerifyTyped(Response, 'PreconditionFailed', 'quantityBasis', LanguageId);
            'zeroQuantity':
                VerifyTyped(Response, 'InvalidParameter', 'quantity', LanguageId);
            'badBasis':
                VerifyTyped(Response, 'InvalidParameter', 'quantityBasis', LanguageId);
            'noRole', 'readRole':
                Assert.IsTrue(ReadText(Response, 'error') <> '', 'The refusal must carry a message.');
            'late':
                Assert.IsTrue(ReadText(Response, 'error').Contains('Q14 late failure'), 'The fault must occur after real line creation.');
        end;
    end;

    local procedure VerifyTyped(Response: JsonObject; Code: Text; Parameter: Text; LanguageId: Integer)
    begin
        Assert.AreEqual(Code, ReadText(Response, 'code'), 'The refusal must retain its typed code.');
        Assert.AreEqual(Parameter, ReadText(Response, 'parameter'), 'Identify the invalid parameter.');
        Assert.IsTrue(ReadText(Response, 'expected') <> '', 'Describe what is expected.');
        Assert.IsTrue(ReadText(Response, 'nextStep') <> '', 'Provide a next step.');
        if LanguageId = 1039 then
            Assert.IsTrue(ReadText(Response, 'nextStep') <> ReadText(Response, 'expected'), 'Recovery guidance must be translated.');
    end;

    local procedure CreateFixture(var Inspection: Record "Qlty. Inspection Header")
    var
        Item: Record Item;
        Unit: Record "Unit of Measure";
        ItemUnit: Record "Item Unit of Measure";
        Location: Record Location;
    begin
        FixtureCode := CopyStr('Q14-' + DelChr(Format(CreateGuid(), 0, 4), '=', '-'), 1, 10);
        Unit.Code := FixtureCode;
        Unit.Insert(false);
        Item."No." := FixtureCode;
        Item.Description := FixtureCode;
        Item."Base Unit of Measure" := FixtureCode;
        Item.Insert(false);
        ItemUnit."Item No." := FixtureCode;
        ItemUnit.Code := FixtureCode;
        ItemUnit."Qty. per Unit of Measure" := 1;
        ItemUnit.Insert(false);
        Location.Code := FixtureCode;
        Location.Insert(false);
        Location.Code := 'D' + CopyStr(FixtureCode, 2);
        Location.Insert(false);
        Location.Code := 'T' + CopyStr(FixtureCode, 2);
        Location."Use As In-Transit" := true;
        Location.Insert(false);
        Inspection."No." := FixtureCode;
        Inspection."Source Item No." := FixtureCode;
        Inspection."Location Code" := FixtureCode;
        Inspection."Source Quantity (Base)" := 5;
        Inspection."Fail Quantity" := 3;
        Inspection."Pass Quantity" := 2;
        Inspection.Insert(false);
    end;

    local procedure Dispatch(Request: JsonObject; LanguageId: Integer) Response: JsonObject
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
    begin
        Request.WriteTo(RequestText);
        RequestContent.AddText(RequestText);
        Dispatcher.EnqueueAndProcess(Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder", Enum::"Message Version ori"::"1.0", '', 'quality14-tests', 'application/json', RequestContent, TaskId, LanguageId, MessageId, ResponseContent, ResponseContentType, ResponseTime);
        ResponseContent.GetSubText(ResponseText, 1);
        Response.ReadFrom(ResponseText);
    end;

    local procedure ReadText(Response: JsonObject; PropertyName: Text): Text
    var
        Token: JsonToken;
    begin
        if not Response.Get(PropertyName, Token) then
            exit('');
        exit(Token.AsValue().AsText());
    end;

    local procedure RemoveBinFixture()
    var
        Location: Record Location;
        Bin: Record Bin;
        BinContent: Record "Bin Content";
        WarehouseEntry: Record "Warehouse Entry";
        ReservationEntry: Record "Reservation Entry";
        ItemTrackingCode: Record "Item Tracking Code";
        LocationFilter: Text;
    begin
        LocationFilter := StrSubstNo('%1|D%2|E%2', FixtureCode, CopyStr(FixtureCode, 2));
        BinContent.SetFilter("Location Code", LocationFilter);
        BinContent.DeleteAll(false);
        Bin.SetFilter("Location Code", LocationFilter);
        Bin.DeleteAll(false);
        WarehouseEntry.SetRange("Item No.", FixtureCode);
        WarehouseEntry.DeleteAll(false);
        ReservationEntry.SetRange("Item No.", FixtureCode);
        ReservationEntry.DeleteAll(false);
        if ItemTrackingCode.Get(FixtureCode) then
            ItemTrackingCode.Delete(false);
        if Location.Get('E' + CopyStr(FixtureCode, 2)) then
            Location.Delete(false);
    end;

    local procedure Cleanup(Inspection: Record "Qlty. Inspection Header")
    var
        Item: Record Item;
        Unit: Record "Unit of Measure";
        ItemUnit: Record "Item Unit of Measure";
        Location: Record Location;
        TransferHeader: Record "Transfer Header";
    begin
        if CopyStr(FixtureCode, 1, 4) <> 'Q14-' then
            Error('Only owned Q14 fixtures may be removed.');
        TransferHeader.SetRange("Qlty. Inspection No.", FixtureCode);
        TransferHeader.DeleteAll(true);
        RemoveBinFixture();
        Inspection.Delete(false);
        ItemUnit.SetRange("Item No.", FixtureCode);
        ItemUnit.DeleteAll(false);
        Item.Get(FixtureCode);
        Item.Delete(false);
        Unit.Get(FixtureCode);
        Unit.Delete(false);
        Location.Get(FixtureCode);
        Location.Delete(false);
        Location.Get('D' + CopyStr(FixtureCode, 2));
        Location.Delete(false);
        Location.Get('T' + CopyStr(FixtureCode, 2));
        Location.Delete(false);
    end;
}
