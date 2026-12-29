namespace Origo.Bifrost.QualityManagement.Test;

using Microsoft.Inventory.Item;
using Microsoft.Inventory.Journal;
using Microsoft.Inventory.Ledger;
using Microsoft.Inventory.Location;
using Microsoft.Inventory.Tracking;
using Microsoft.Inventory.Transfer;
using Microsoft.QualityManagement.Document;
using Microsoft.Warehouse.Activity;
using Microsoft.Warehouse.InternalDocument;
using Microsoft.Warehouse.Journal;
using Microsoft.Warehouse.Ledger;
using Microsoft.Warehouse.Worksheet;
using Origo.Bifrost;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>Issue 84: the five dispositions check the request before the confirmation question, through the dispatcher.</summary>
codeunit 97222 "Quality Preview Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        FixtureCode: Code[10];
        PriorConfirm: Boolean;
        DestinationTxt: Label 'D%1', Locked = true;

    /// <summary>MoveInventory, English: a wrong request gets its own refusal without a count, with 1 and with a wrong count.</summary>
    [Test]
    procedure Scenario_AC01_Move_WrongRequest_SameRefusal()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyRefusals(Enum::"Message Type ori"::"Quality.Disposition.MoveInventory", 1033);
    end;

    /// <summary>MoveInventory, English: a valid request gets the question with the inspection number; wrong counts are refused.</summary>
    [Test]
    procedure Scenario_AC02_Move_ValidRequest_NamesInspection()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.MoveInventory", 1033, 0, false);
    end;

    /// <summary>MoveInventory, Icelandic: a wrong request gets its own refusal without a count, with 1 and with a wrong count.</summary>
    [Test]
    procedure Scenario_AC01_Move_WrongRequest_SameRefusal1039()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyRefusals(Enum::"Message Type ori"::"Quality.Disposition.MoveInventory", 1039);
    end;

    /// <summary>MoveInventory, Icelandic: a valid request gets the question with the inspection number; wrong counts are refused.</summary>
    [Test]
    procedure Scenario_AC02_Move_ValidRequest_NamesInspection1039()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.MoveInventory", 1039, 0, false);
    end;

    /// <summary>MoveInventory: a re-inspection is named with its number in both languages.</summary>
    [Test]
    procedure Scenario_AC02_Move_Reinspection_IsNamed()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.MoveInventory", 1033, 2, false);
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.MoveInventory", 1039, 2, false);
    end;

    /// <summary>MoveInventory: the full app role is enough to be asked.</summary>
    [Test]
    procedure Scenario_AC02_Move_FullRole_GetsQuestion()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.MoveInventory", 1033, 0, true);
    end;

    /// <summary>MoveInventory: help says in English what the question promises, in both languages.</summary>
    [Test]
    procedure Scenario_AC01_Move_Help_StatesTheLimit()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyHelp(Enum::"Message Type ori"::"Quality.Disposition.MoveInventory", 1033);
        VerifyHelp(Enum::"Message Type ori"::"Quality.Disposition.MoveInventory", 1039);
    end;

    /// <summary>CreateNegativeAdjustment, English: a wrong request gets its own refusal without a count, with 1 and with a wrong count.</summary>
    [Test]
    procedure Scenario_AC01_NegAdj_WrongRequest_SameRefusal()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyRefusals(Enum::"Message Type ori"::"Quality.Disposition.CreateNegativeAdjustment", 1033);
    end;

    /// <summary>CreateNegativeAdjustment, English: a valid request gets the question with the inspection number; wrong counts are refused.</summary>
    [Test]
    procedure Scenario_AC02_NegAdj_ValidRequest_NamesInspection()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreateNegativeAdjustment", 1033, 0, false);
    end;

    /// <summary>CreateNegativeAdjustment, Icelandic: a wrong request gets its own refusal without a count, with 1 and with a wrong count.</summary>
    [Test]
    procedure Scenario_AC01_NegAdj_WrongRequest_SameRefusal1039()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyRefusals(Enum::"Message Type ori"::"Quality.Disposition.CreateNegativeAdjustment", 1039);
    end;

    /// <summary>CreateNegativeAdjustment, Icelandic: a valid request gets the question with the inspection number; wrong counts are refused.</summary>
    [Test]
    procedure Scenario_AC02_NegAdj_ValidRequest_NamesInspection1039()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreateNegativeAdjustment", 1039, 0, false);
    end;

    /// <summary>CreateNegativeAdjustment: a re-inspection is named with its number in both languages.</summary>
    [Test]
    procedure Scenario_AC02_NegAdj_Reinspection_IsNamed()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreateNegativeAdjustment", 1033, 2, false);
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreateNegativeAdjustment", 1039, 2, false);
    end;

    /// <summary>CreateNegativeAdjustment: the full app role is enough to be asked.</summary>
    [Test]
    procedure Scenario_AC02_NegAdj_FullRole_GetsQuestion()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreateNegativeAdjustment", 1033, 0, true);
    end;

    /// <summary>CreateNegativeAdjustment: help says in English what the question promises, in both languages.</summary>
    [Test]
    procedure Scenario_AC01_NegAdj_Help_StatesTheLimit()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyHelp(Enum::"Message Type ori"::"Quality.Disposition.CreateNegativeAdjustment", 1033);
        VerifyHelp(Enum::"Message Type ori"::"Quality.Disposition.CreateNegativeAdjustment", 1039);
    end;

    /// <summary>CreatePutAway, English: a wrong request gets its own refusal without a count, with 1 and with a wrong count.</summary>
    [Test]
    procedure Scenario_AC01_PutAway_WrongRequest_SameRefusal()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyRefusals(Enum::"Message Type ori"::"Quality.Disposition.CreatePutAway", 1033);
    end;

    /// <summary>CreatePutAway, English: a valid request gets the question with the inspection number; wrong counts are refused.</summary>
    [Test]
    procedure Scenario_AC02_PutAway_ValidRequest_NamesInspection()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreatePutAway", 1033, 0, false);
    end;

    /// <summary>CreatePutAway, Icelandic: a wrong request gets its own refusal without a count, with 1 and with a wrong count.</summary>
    [Test]
    procedure Scenario_AC01_PutAway_WrongRequest_SameRefusal1039()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyRefusals(Enum::"Message Type ori"::"Quality.Disposition.CreatePutAway", 1039);
    end;

    /// <summary>CreatePutAway, Icelandic: a valid request gets the question with the inspection number; wrong counts are refused.</summary>
    [Test]
    procedure Scenario_AC02_PutAway_ValidRequest_NamesInspection1039()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreatePutAway", 1039, 0, false);
    end;

    /// <summary>CreatePutAway: a re-inspection is named with its number in both languages.</summary>
    [Test]
    procedure Scenario_AC02_PutAway_Reinspection_IsNamed()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreatePutAway", 1033, 2, false);
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreatePutAway", 1039, 2, false);
    end;

    /// <summary>CreatePutAway: the full app role is enough to be asked.</summary>
    [Test]
    procedure Scenario_AC02_PutAway_FullRole_GetsQuestion()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreatePutAway", 1033, 0, true);
    end;

    /// <summary>CreatePutAway: help says in English what the question promises, in both languages.</summary>
    [Test]
    procedure Scenario_AC01_PutAway_Help_StatesTheLimit()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyHelp(Enum::"Message Type ori"::"Quality.Disposition.CreatePutAway", 1033);
        VerifyHelp(Enum::"Message Type ori"::"Quality.Disposition.CreatePutAway", 1039);
    end;

    /// <summary>ChangeItemTracking, English: a wrong request gets its own refusal without a count, with 1 and with a wrong count.</summary>
    [Test]
    procedure Scenario_AC01_Track_WrongRequest_SameRefusal()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyRefusals(Enum::"Message Type ori"::"Quality.Disposition.ChangeItemTracking", 1033);
    end;

    /// <summary>ChangeItemTracking, English: a valid request gets the question with the inspection number; wrong counts are refused.</summary>
    [Test]
    procedure Scenario_AC02_Track_ValidRequest_NamesInspection()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.ChangeItemTracking", 1033, 0, false);
    end;

    /// <summary>ChangeItemTracking, Icelandic: a wrong request gets its own refusal without a count, with 1 and with a wrong count.</summary>
    [Test]
    procedure Scenario_AC01_Track_WrongRequest_SameRefusal1039()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyRefusals(Enum::"Message Type ori"::"Quality.Disposition.ChangeItemTracking", 1039);
    end;

    /// <summary>ChangeItemTracking, Icelandic: a valid request gets the question with the inspection number; wrong counts are refused.</summary>
    [Test]
    procedure Scenario_AC02_Track_ValidRequest_NamesInspection1039()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.ChangeItemTracking", 1039, 0, false);
    end;

    /// <summary>ChangeItemTracking: a re-inspection is named with its number in both languages.</summary>
    [Test]
    procedure Scenario_AC02_Track_Reinspection_IsNamed()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.ChangeItemTracking", 1033, 2, false);
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.ChangeItemTracking", 1039, 2, false);
    end;

    /// <summary>ChangeItemTracking: the full app role is enough to be asked.</summary>
    [Test]
    procedure Scenario_AC02_Track_FullRole_GetsQuestion()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.ChangeItemTracking", 1033, 0, true);
    end;

    /// <summary>ChangeItemTracking: help says in English what the question promises, in both languages.</summary>
    [Test]
    procedure Scenario_AC01_Track_Help_StatesTheLimit()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyHelp(Enum::"Message Type ori"::"Quality.Disposition.ChangeItemTracking", 1033);
        VerifyHelp(Enum::"Message Type ori"::"Quality.Disposition.ChangeItemTracking", 1039);
    end;

    /// <summary>CreateTransferOrder, English: a wrong request gets its own refusal without a count, with 1 and with a wrong count.</summary>
    [Test]
    procedure Scenario_AC01_Transfer_WrongRequest_SameRefusal()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyRefusals(Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder", 1033);
    end;

    /// <summary>CreateTransferOrder, English: a valid request gets the question with the inspection number; wrong counts are refused.</summary>
    [Test]
    procedure Scenario_AC02_Transfer_ValidRequest_NamesInspection()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder", 1033, 0, false);
    end;

    /// <summary>CreateTransferOrder, Icelandic: a wrong request gets its own refusal without a count, with 1 and with a wrong count.</summary>
    [Test]
    procedure Scenario_AC01_Transfer_WrongRequest_SameRefusal1039()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyRefusals(Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder", 1039);
    end;

    /// <summary>CreateTransferOrder, Icelandic: a valid request gets the question with the inspection number; wrong counts are refused.</summary>
    [Test]
    procedure Scenario_AC02_Transfer_ValidRequest_NamesInspection1039()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder", 1039, 0, false);
    end;

    /// <summary>CreateTransferOrder: a re-inspection is named with its number in both languages.</summary>
    [Test]
    procedure Scenario_AC02_Transfer_Reinspection_IsNamed()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder", 1033, 2, false);
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder", 1039, 2, false);
    end;

    /// <summary>CreateTransferOrder: the full app role is enough to be asked.</summary>
    [Test]
    procedure Scenario_AC02_Transfer_FullRole_GetsQuestion()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyPreview(Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder", 1033, 0, true);
    end;

    /// <summary>CreateTransferOrder: help says in English what the question promises, in both languages.</summary>
    [Test]
    procedure Scenario_AC01_Transfer_Help_StatesTheLimit()
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        VerifyHelp(Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder", 1033);
        VerifyHelp(Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder", 1039);
    end;

    /// <summary>The count from the question runs the same request.</summary>
    [Test]
    procedure Scenario_AC02_PreviewThenConfirmed_Runs()
    var
        Inspection: Record "Qlty. Inspection Header";
        Request: JsonObject;
        Response: JsonObject;
        MessageType: Enum "Message Type ori";
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        // [GIVEN] A valid transfer request without a count, and the setting on.
        MessageType := Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder";
        Initialize(Inspection, 0, true);
        Request := ValidRequest(MessageType, Inspection);
        // [WHEN] The expected count of the question is sent back.
        Response := Dispatch(MessageType, Request, 1033);
        Assert.AreEqual('ConfirmationRequired', ReadText(Response, 'code'), Format(Response));
        Assert.AreEqual(0, OwnedTransferCount(), 'The question must create nothing.');
        Request.Add('expectedCount', 1);
        Response := Dispatch(MessageType, Request, 1033);
        // [THEN] One transfer order exists.
        Assert.AreEqual('Success', ReadText(Response, 'status'), Format(Response));
        Assert.AreEqual(1, OwnedTransferCount(), 'The confirmed call must create one transfer order.');
        Cleanup(Inspection);
    end;

    /// <summary>With the setting off, a valid request without a count runs, and a sent count is still checked.</summary>
    [Test]
    procedure Scenario_AC02_SettingOff_RunsWithoutQuestion()
    var
        Inspection: Record "Qlty. Inspection Header";
        Request: JsonObject;
        BadRequest: JsonObject;
        Response: JsonObject;
        MessageType: Enum "Message Type ori";
    begin
        // Story #84 | Time: none | Risk: owned Q84 fixtures only; the confirmation setting is restored
        // [GIVEN] The setting off.
        MessageType := Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder";
        Initialize(Inspection, 0, false);
        Request := ValidRequest(MessageType, Inspection);
        // [WHEN] [THEN] A wrong count is refused.
        Request.Add('expectedCount', 2);
        Response := Dispatch(MessageType, Request, 1033);
        Assert.AreEqual('ConfirmationMismatch', ReadText(Response, 'code'), Format(Response));
        // [WHEN] [THEN] A wrong request without a count gets its own refusal.
        BadRequest := ValidRequest(MessageType, Inspection);
        BadRequest.Replace('inspectionSystemId', Format(CreateGuid(), 0, 4));
        Response := Dispatch(MessageType, BadRequest, 1033);
        Assert.AreEqual('RecordNotFound', ReadText(Response, 'code'), Format(Response));
        Assert.AreEqual(0, OwnedTransferCount(), 'Refused calls must create nothing.');
        // [WHEN] [THEN] A valid request without a count runs.
        Request.Remove('expectedCount');
        Response := Dispatch(MessageType, Request, 1033);
        Assert.AreEqual('Success', ReadText(Response, 'status'), Format(Response));
        Assert.AreEqual(1, OwnedTransferCount(), 'The call must create one transfer order.');
        Cleanup(Inspection);
    end;

    local procedure VerifyRefusals(MessageType: Enum "Message Type ori"; LanguageId: Integer)
    var
        Inspection: Record "Qlty. Inspection Header";
        ExpectedCodes: Dictionary of [Text, Text];
        Request: JsonObject;
        Omitted: JsonObject;
        Confirmed: JsonObject;
        Scenario: Text;
        Before: Text;
        Parts: List of [Text];
    begin
        // [GIVEN] The setting on and a stored inspection.
        Initialize(Inspection, 0, true);
        ExpectedCodes := ExpectedRefusals(MessageType);
        Before := BusinessData();
        foreach Scenario in ExpectedCodes.Keys() do begin
            Request := WrongRequest(MessageType, Inspection, Scenario);
            // [WHEN] The same wrong request is sent without a count, with 1 and with a wrong count.
            Omitted := Dispatch(MessageType, Request, LanguageId);
            Request.Add('expectedCount', 1);
            Confirmed := Dispatch(MessageType, Request, LanguageId);
            // [THEN] All get the refusal of the type.
            Parts := ExpectedCodes.Get(Scenario).Split('/');
            Assert.AreEqual(Parts.Get(1), ReadText(Omitted, 'code'), Scenario + ': ' + Format(Omitted));
            Assert.AreEqual(Parts.Get(2), ReadText(Omitted, 'parameter'), Scenario + ': ' + Format(Omitted));
            AssertSameRefusal(Omitted, Confirmed, Scenario);
            Request.Replace('expectedCount', 5);
            AssertSameRefusal(Omitted, Dispatch(MessageType, Request, LanguageId), Scenario);
        end;
        Assert.AreEqual(Before, BusinessData(), 'A refusal must change nothing.');
        Cleanup(Inspection);
    end;

    local procedure VerifyPreview(MessageType: Enum "Message Type ori"; LanguageId: Integer; ReinspectionNo: Integer; FullRole: Boolean)
    var
        Inspection: Record "Qlty. Inspection Header";
        Request: JsonObject;
        Response: JsonObject;
        Before: Text;
        Expected: Text;
    begin
        // [GIVEN] The setting on and a valid request.
        Initialize(Inspection, ReinspectionNo, true);
        Request := ValidRequest(MessageType, Inspection);
        Before := BusinessData();
        if FullRole then begin
            LowerPermissions.SetExactPermissionSet('BIFROST API ori');
            LowerPermissions.AddPermissionSet('BIFROST QM Full ori');
            LowerPermissions.AddPermissionSet('D365 BUS FULL ACCESS');
            LowerPermissions.AddPermissionSet('QM Transfer Test ori');
        end;
        // [WHEN] It is sent without a count.
        Response := Dispatch(MessageType, Request, LanguageId);
        LowerPermissions.SetOutsideO365Scope();
        // [THEN] The question names the inspection number, not the SystemId, and the count is 1.
        Assert.AreEqual('ConfirmationRequired', ReadText(Response, 'code'), Format(Response));
        Assert.AreEqual('1', ReadText(Response, 'expected'), 'One inspection is counted.');
        if LanguageId = 1039 then
            Expected := '1 (gæðaskoðun ' + FixtureCode
        else
            Expected := '1 (quality inspection ' + FixtureCode;
        if ReinspectionNo <> 0 then
            if LanguageId = 1039 then
                Expected += ', endurskoðun 2'
            else
                Expected += ', re-inspection 2';
        Assert.IsTrue(ReadText(Response, 'error').Contains(Expected + ')'), Expected + ' not in ' + Format(Response));
        Assert.IsFalse(ReadText(Response, 'error').ToUpper().Contains(DelChr(Format(Inspection.SystemId), '=', '{}').ToUpper()), 'The SystemId is left out.');
        // [WHEN] [THEN] A wrong count and a malformed count are refused by Foundation.
        Request.Add('expectedCount', 2);
        Response := Dispatch(MessageType, Request, LanguageId);
        Assert.AreEqual('ConfirmationMismatch', ReadText(Response, 'code'), Format(Response));
        Assert.IsTrue(ReadText(Response, 'error').Contains(CopyStr(Expected, 4)), 'The refusal must name the inspection: ' + Format(Response));
        Request.Replace('expectedCount', 'one');
        Response := Dispatch(MessageType, Request, LanguageId);
        Assert.AreEqual('Error', ReadText(Response, 'status'), Format(Response));
        Assert.AreEqual('expectedCount', ReadText(Response, 'parameter'), Format(Response));
        Request.Replace('expectedCount', -1);
        Response := Dispatch(MessageType, Request, LanguageId);
        Assert.AreEqual('InvalidParameterFormat', ReadText(Response, 'code'), Format(Response));
        Assert.AreEqual('expectedCount', ReadText(Response, 'parameter'), Format(Response));
        Assert.AreEqual(Before, BusinessData(), 'The question must change nothing.');
        Cleanup(Inspection);
    end;

    local procedure VerifyHelp(MessageType: Enum "Message Type ori"; LanguageId: Integer)
    var
        Contract: Interface "Msg Contract ori";
        Parameters: JsonArray;
        Notes: Text;
        ParameterText: Text;
        PriorLanguage: Integer;
    begin
        PriorLanguage := GlobalLanguage();
        GlobalLanguage(LanguageId);
        Contract := MessageType;
        Contract.GetNotes(Notes);
        Contract.GetParameters(Parameters);
        GlobalLanguage(PriorLanguage);
        Parameters.WriteTo(ParameterText);
        Assert.IsTrue(Notes.StartsWith('Not idempotent'), 'Notes are English only.');
        Assert.IsTrue(Notes.Contains('It does not guarantee that the call will succeed'), 'Notes must state the limit of the question.');
        Assert.IsTrue(ParameterText.Contains('It does not guarantee that the call will succeed'), 'expectedCount must state the limit of the question.');
    end;

    // Scenario -> code/parameter that the confirmed call answers.
    local procedure ExpectedRefusals(MessageType: Enum "Message Type ori") Expected: Dictionary of [Text, Text]
    var
        IsMove: Boolean;
        IsPutAway: Boolean;
    begin
        IsMove := MessageType = Enum::"Message Type ori"::"Quality.Disposition.MoveInventory";
        IsPutAway := MessageType = Enum::"Message Type ori"::"Quality.Disposition.CreatePutAway";
        Expected.Add('unknownKey', 'UnknownParameter/unexpected');
        Expected.Add('falseConfirm', 'InvalidParameter/confirm');
        Expected.Add('badBasis', 'InvalidParameter/quantityBasis');
        if IsMove then
            Expected.Add('noConfirm', 'MissingParameter/confirm')
        else
            Expected.Add('noConfirm', 'InvalidParameter/confirm');
        if IsPutAway then begin
            Expected.Add('unknownInspection', 'InvalidParameter/inspectionSystemId');
            Expected.Add('noBasis', 'InvalidParameter/quantityBasis');
            Expected.Add('noId', 'InvalidParameter/inspectionSystemId');
        end else begin
            Expected.Add('unknownInspection', 'RecordNotFound/inspectionSystemId');
            Expected.Add('noBasis', 'MissingParameter/quantityBasis');
            Expected.Add('noId', 'MissingParameter/inspectionSystemId');
        end;
        // The last check of each type, after the inspection is found.
        case MessageType of
            Enum::"Message Type ori"::"Quality.Disposition.MoveInventory":
                Expected.Add('noDestination', 'MissingParameter/destinationLocationCode');
            Enum::"Message Type ori"::"Quality.Disposition.CreateNegativeAdjustment":
                Expected.Add('tooMuch', 'PreconditionFailed/quantity');
            Enum::"Message Type ori"::"Quality.Disposition.CreatePutAway":
                Expected.Add('tooMuch', 'InvalidParameter/quantity');
            Enum::"Message Type ori"::"Quality.Disposition.ChangeItemTracking":
                Expected.Add('untracked', 'PreconditionFailed/inspectionSystemId');
            Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder":
                begin
                    Expected.Add('tooMuch', 'PreconditionFailed/quantity');
                    Expected.Add('binWithoutBins', 'PreconditionFailed/destinationBinCode');
                end;
        end;
    end;

    local procedure WrongRequest(MessageType: Enum "Message Type ori"; var Inspection: Record "Qlty. Inspection Header"; Scenario: Text) Request: JsonObject
    begin
        Request := ValidRequest(MessageType, Inspection);
        case Scenario of
            'falseConfirm':
                Request.Replace('confirm', false);
            'noConfirm':
                Request.Remove('confirm');
            'badBasis':
                Request.Replace('quantityBasis', 'sample');
            'noBasis':
                Request.Remove('quantityBasis');
            'noId':
                Request.Remove('inspectionSystemId');
            'unknownInspection':
                Request.Replace('inspectionSystemId', Format(CreateGuid(), 0, 4));
            'unknownKey':
                Request.Add('unexpected', true);
            'noDestination':
                Request.Remove('destinationLocationCode');
            'tooMuch':
                Request.Add('quantity', 99);
            'binWithoutBins':
                Request.Add('destinationBinCode', 'NOBIN');
            'untracked':
                Request.Replace('inspectionSystemId', Format(UntrackedInspection(Inspection), 0, 4));
        end;
    end;

    local procedure UntrackedInspection(Inspection: Record "Qlty. Inspection Header"): Guid
    var
        Untracked: Record "Qlty. Inspection Header";
    begin
        Untracked.Get(Inspection."No.", 1);
        exit(Untracked.SystemId);
    end;

    local procedure ValidRequest(MessageType: Enum "Message Type ori"; Inspection: Record "Qlty. Inspection Header") Request: JsonObject
    begin
        Request.Add('inspectionSystemId', Format(Inspection.SystemId, 0, 4));
        Request.Add('quantityBasis', 'failed');
        Request.Add('sourceLocationCode', FixtureCode);
        Request.Add('confirm', true);
        case MessageType of
            Enum::"Message Type ori"::"Quality.Disposition.MoveInventory":
                begin
                    Request.Add('method', 'itemReclassification');
                    Request.Add('destinationLocationCode', DestinationCode());
                end;
            Enum::"Message Type ori"::"Quality.Disposition.CreatePutAway":
                Request.Add('kind', 'internal');
            Enum::"Message Type ori"::"Quality.Disposition.ChangeItemTracking":
                Request.Add('newLotNo', 'Q84-NEW');
            Enum::"Message Type ori"::"Quality.Disposition.CreateTransferOrder":
                Request.Add('destinationLocationCode', DestinationCode());
        end;
    end;

    local procedure AssertSameRefusal(First: JsonObject; Second: JsonObject; Scenario: Text)
    var
        PropertyName: Text;
    begin
        foreach PropertyName in 'status,code,error,parameter,received,expected,nextStep'.Split(',') do begin
            Assert.AreEqual(First.Contains(PropertyName), Second.Contains(PropertyName), Scenario + ', ' + PropertyName);
            Assert.AreEqual(ReadText(First, PropertyName), ReadText(Second, PropertyName), Scenario + ', ' + PropertyName);
        end;
        Assert.AreNotEqual('', ReadText(First, 'error'), 'A refusal must have a text.');
        Assert.AreNotEqual('', ReadText(First, 'nextStep'), 'A refusal must give a next step.');
    end;

    // Every table a disposition writes to, and the inspections, as one comparable text.
    local procedure BusinessData() Snapshot: Text
    var
        Inspection: Record "Qlty. Inspection Header";
        TableRef: RecordRef;
        TableNo: Integer;
        TableNos: List of [Integer];
    begin
        TableNos.Add(Database::"Item Journal Line");
        TableNos.Add(Database::"Item Ledger Entry");
        TableNos.Add(Database::"Reservation Entry");
        TableNos.Add(Database::"Warehouse Journal Line");
        TableNos.Add(Database::"Warehouse Entry");
        TableNos.Add(Database::"Whse. Worksheet Line");
        TableNos.Add(Database::"Internal Movement Header");
        TableNos.Add(Database::"Whse. Internal Put-away Header");
        TableNos.Add(Database::"Warehouse Activity Header");
        TableNos.Add(Database::"Transfer Header");
        TableNos.Add(Database::"Transfer Line");
        TableNos.Add(Database::"Qlty. Inspection Header");
        foreach TableNo in TableNos do begin
            TableRef.Open(TableNo);
            Snapshot += Format(TableNo) + '=' + Format(TableRef.Count()) + ';';
            TableRef.Close();
        end;
        Inspection.SetRange("No.", FixtureCode);
        Inspection.FindSet();
        repeat
            Snapshot += Format(Inspection.SystemModifiedAt, 0, 9) + ';';
        until Inspection.Next() = 0;
    end;

    local procedure Initialize(var Inspection: Record "Qlty. Inspection Header"; ReinspectionNo: Integer; RequireConfirm: Boolean)
    var
        Item: Record Item;
        Location: Record Location;
        Untracked: Record "Qlty. Inspection Header";
        Setup: Record "Setup ori";
    begin
        LowerPermissions.SetOutsideO365Scope();
        Clear(Inspection);
        FixtureCode := CopyStr('Q84-' + DelChr(Format(CreateGuid(), 0, 4), '=', '-'), 1, 10);
        Item."No." := FixtureCode;
        Item.Description := FixtureCode;
        Item.Insert(false);
        Location.Code := FixtureCode;
        Location.Insert(false);
        Location.Code := DestinationCode();
        Location.Insert(false);
        Inspection."No." := FixtureCode;
        Inspection."Re-inspection No." := ReinspectionNo;
        Inspection."Source Item No." := FixtureCode;
        Inspection."Source Lot No." := 'Q84-LOT';
        Inspection."Location Code" := FixtureCode;
        Inspection."Source Quantity (Base)" := 5;
        Inspection."Fail Quantity" := 3;
        Inspection."Pass Quantity" := 2;
        Inspection.Insert(false);
        Untracked := Inspection;
        Untracked."Re-inspection No." := 1;
        Untracked."Source Lot No." := '';
        Untracked.Insert(false);
        Setup.InsertIfNotExists();
        PriorConfirm := SetIrreversibleConfirm(RequireConfirm);
    end;

    local procedure DestinationCode(): Code[10]
    begin
        exit(CopyStr(StrSubstNo(DestinationTxt, CopyStr(FixtureCode, 2)), 1, 10));
    end;

    local procedure SetIrreversibleConfirm(NewValue: Boolean) Prior: Boolean
    var
        SetupRef: RecordRef;
        ConfirmField: FieldRef;
    begin
        // The field is internal to Foundation; the test reaches it by number and restores it.
        SetupRef.Open(Database::"Setup ori");
        SetupRef.FindFirst();
        ConfirmField := SetupRef.Field(36);
        Assert.AreEqual('Require Irreversible Confirm', ConfirmField.Name(), 'Foundation field 36 must be the irreversible confirmation flag.');
        Prior := ConfirmField.Value();
        ConfirmField.Value(NewValue);
        SetupRef.Modify(false);
        SetupRef.Close();
        Commit();
    end;

    local procedure OwnedTransferCount(): Integer
    var
        TransferHeader: Record "Transfer Header";
    begin
        TransferHeader.SetRange("Qlty. Inspection No.", FixtureCode);
        exit(TransferHeader.Count());
    end;

    local procedure Dispatch(MessageType: Enum "Message Type ori"; Request: JsonObject; LanguageId: Integer) Response: JsonObject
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
        Dispatcher.EnqueueAndProcess(MessageType, Enum::"Message Version ori"::"1.0", '', 'quality84-tests', 'application/json', RequestContent, TaskId, LanguageId, MessageId, ResponseContent, ResponseContentType, ResponseTime);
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

    local procedure Cleanup(Inspection: Record "Qlty. Inspection Header")
    var
        Item: Record Item;
        Location: Record Location;
        TransferHeader: Record "Transfer Header";
    begin
        if CopyStr(FixtureCode, 1, 4) <> 'Q84-' then
            Error('Only owned Q84 fixtures may be removed.');
        SetIrreversibleConfirm(PriorConfirm);
        TransferHeader.SetRange("Qlty. Inspection No.", FixtureCode);
        TransferHeader.DeleteAll(true);
        Inspection.SetRange("No.", FixtureCode);
        Inspection.DeleteAll(false);
        Item.Get(FixtureCode);
        Item.Delete(false);
        Location.Get(FixtureCode);
        Location.Delete(false);
        Location.Get(DestinationCode());
        Location.Delete(false);
        Commit();
    end;
}
