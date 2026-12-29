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
using Microsoft.QualityManagement.Document;
using Microsoft.QualityManagement.Setup;
using Origo.Bifrost;
using Origo.Bifrost.QualityManagement;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>Issue 12: real standard journal creation, validation, rollback and permission refusals through the dispatcher.</summary>
codeunit 97250 "Quality Move Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        PriorSetup: Record "Qlty. Management Setup";
        Assert: Codeunit "Library Assert";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        FixtureCode: Code[10];
        HadSetup: Boolean;

    /// <summary>FailedQuantity PreparesStandardLine.</summary>
    [Test]
    procedure Scenario_AC03_FailedQuantity_PreparesStandardLine()
    begin
        // Story #12, AC03 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('failed', 1033);
    end;

    /// <summary>PassedQuantity PreparesStandardLine.</summary>
    [Test]
    procedure Scenario_AC03_PassedQuantity_PreparesStandardLine()
    begin
        // Story #12, AC03 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('passed', 1033);
    end;

    /// <summary>Icelandic PreparesStandardLine.</summary>
    [Test]
    procedure Scenario_AC03_Icelandic_PreparesStandardLine()
    begin
        // Story #12, AC03 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('failed', 1039);
    end;

    /// <summary>MissingKey RefusesWithoutWrite.</summary>
    [Test]
    procedure Scenario_AC02_MissingKey_RefusesWithoutWrite()
    begin
        // Story #12, AC02 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('missing', 1033);
    end;

    /// <summary>UnknownKey RefusesWithoutWrite.</summary>
    [Test]
    procedure Scenario_AC02_UnknownKey_RefusesWithoutWrite()
    begin
        // Story #12, AC02 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('unknown', 1033);
    end;

    /// <summary>InvalidBoolean RefusesWithoutWrite.</summary>
    [Test]
    procedure Scenario_AC02_InvalidBoolean_RefusesWithoutWrite()
    begin
        // Story #12, AC02 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('boolean', 1033);
    end;

    /// <summary>MissingConfirm RefusesWithoutWrite.</summary>
    [Test]
    procedure Scenario_AC02_MissingConfirm_RefusesWithoutWrite()
    begin
        // Story #12, AC02 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('confirm', 1033);
    end;

    /// <summary>BlockedItem RefusesWithoutWrite.</summary>
    [Test]
    procedure Scenario_AC04_BlockedItem_RefusesWithoutWrite()
    begin
        // Story #12, AC04 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('blocked', 1033);
    end;

    /// <summary>ZeroQuantity RefusesWithoutWrite.</summary>
    [Test]
    procedure Scenario_AC04_ZeroQuantity_RefusesWithoutWrite()
    begin
        // Story #12, AC04 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('zero', 1033);
    end;

    /// <summary>LateFailure RollsBackCreatedLine.</summary>
    [Test]
    procedure Scenario_AC04_LateFailure_RollsBackCreatedLine()
    begin
        // Story #12, AC04 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('late', 1033);
    end;

    /// <summary>PostFailure RollsBackPreparedLine.</summary>
    [Test]
    procedure Scenario_AC04_PostFailure_RollsBackPreparedLine()
    begin
        // Story #12, AC04 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('postFailure', 1033);
    end;

    /// <summary>NoAppRole RefusesWithoutWrite.</summary>
    [Test]
    procedure Scenario_AC05_NoAppRole_RefusesWithoutWrite()
    begin
        // Story #12, AC05 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('permission', 1033);
    end;

    /// <summary>IcelandicRefusal IsTranslated.</summary>
    [Test]
    procedure Scenario_AC06_IcelandicRefusal_IsTranslated()
    begin
        // Story #12, AC06 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('missing', 1039);
    end;

    /// <summary>LongCode RefusesWithoutWrite.</summary>
    [Test]
    procedure Scenario_AC02_LongCode_RefusesWithoutWrite()
    begin
        // Story #12, AC02 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('long', 1033);
    end;

    /// <summary>FilterCode RefusesWithoutWrite.</summary>
    [Test]
    procedure Scenario_AC02_FilterCode_RefusesWithoutWrite()
    begin
        // Story #12, AC02 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('filter', 1033);
    end;

    /// <summary>WorksheetPost RefusesWithoutWrite.</summary>
    [Test]
    procedure Scenario_AC02_WorksheetPost_RefusesWithoutWrite()
    begin
        // Story #12, AC02 | Time: standard journal uses WorkDate; no Today dependency | Risk: owned Q12 fixtures only
        VerifyScenario('worksheetPost', 1033);
    end;

    /// <summary>A stale expected count refuses before any movement.</summary>
    [Test]
    procedure Scenario_AC02_ExpectedCountMismatch_RefusesWithoutWrite()
    begin
        // Story #12, AC02 | Time: WorkDate | Risk: owned Q12 fixtures only
        VerifyScenario('count', 1033);
    end;

    /// <summary>Posts a standard reclassification against self-seeded inventory and verifies ledger quantities.</summary>
    [Test]
    procedure Scenario_AC03_ImmediatePost_MovesInventory()
    begin
        // Story #12, AC03/AC04 | Time: standard posting uses WorkDate | Risk: owned zero-cost test inventory only
        VerifyScenario('postSuccess', 1033);
    end;

    /// <summary>A failure after standard posting restores both original stock and the journal.</summary>
    [Test]
    procedure Scenario_AC04_LatePostFailure_RollsBackInventory()
    begin
        // Story #12, AC04 | Time: WorkDate | Risk: owned zero-cost inventory only
        VerifyScenario('latePost', 1033);
    end;

    /// <summary>Discovers the type and verifies its effect and help chapters through Foundation.</summary>
    [Test]
    procedure Scenario_AC01_Discovery_DeclaresAtomicEffect()
    var
        ContractMgt: Codeunit "Msg Contract Mgt ori";
        Contract: JsonObject;
        Effect: JsonObject;
        Token: JsonToken;
    begin
        // Story #12, AC01/AC07 | Time: none | Risk: read only
        Initialize();
        Assert.IsTrue(ContractMgt.GetContract(Enum::"Message Type ori"::"Quality.Disposition.MoveInventory", Contract), 'Registered type must have a contract.');
        Contract.Get('effect', Token);
        Effect := Token.AsObject();
        Assert.AreEqual('irreversible', ReadText(Effect, 'effect'), 'Optional posting must be conservatively classified.');
        Effect.Get('idempotent', Token);
        Assert.IsFalse(Token.AsValue().AsBoolean(), 'Repeated preparation can create another line.');
        Assert.AreEqual('BIFROST QM Full ori', ReadText(Effect, 'permissionSet'), 'Contract must name the app role.');
        Assert.IsTrue(Contract.Contains('overview'), 'The help chapter is required.');
    end;

    /// <summary>The irreversible effect names what expectedCount counts, and the preview is side-effect free only while confirmation is required (#36).</summary>
    [Test]
    procedure Scenario_Issue36_CountUnit_NamedInEffectParameterAndHelp()
    var
        Impl: Interface "Msg Contract ori";
        Overview: Text;
        PreviousLanguage: Integer;
    begin
        // Story #36, AC01-AC03 | Time: none | Risk: read only; session language restored
        Initialize();
        PreviousLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        VerifyCountUnitChapters(Overview);
        Assert.IsTrue(Overview.Contains('expectedCount counts the one quality inspection'), 'The en-US help must name the count unit.');
        Assert.IsTrue(Overview.Contains('Require Confirmation for Irreversible Messages is enabled'), 'The en-US help must name the setup that makes omission a preview.');
        Assert.IsTrue(Overview.Contains('When that setup is disabled, omitting expectedCount can execute the movement'), 'The en-US help must say omission can execute when confirmation is disabled.');
        Assert.IsFalse(Overview.Contains('nothing is changed'), 'The en-US help must not promise that omitting expectedCount is always side-effect free.');
        // Foundation renders contract chapters in English at every language (#1239); the translated help sentence is read from the type's own overview.
        GlobalLanguage(1039);
        Impl := Enum::"Message Type ori"::"Quality.Disposition.MoveInventory";
        Assert.IsTrue(Impl.GetOverview(Overview), 'The type must publish an overview.');
        GlobalLanguage(PreviousLanguage);
        Assert.IsTrue(Overview.Contains('expectedCount telur eina gæðaskoðun'), 'The is-IS help must name the count unit.');
        Assert.IsTrue(Overview.Contains('Krefjast staðfestingar fyrir óafturkræf skilaboð'), 'The is-IS help must name the setup that makes omission a preview.');
        Assert.IsTrue(Overview.Contains('getur það að sleppa expectedCount keyrt flutninginn'), 'The is-IS help must say omission can execute when confirmation is disabled.');
        Assert.IsFalse(Overview.Contains('engu er breytt'), 'The is-IS help must not promise that omitting expectedCount is always side-effect free.');
    end;

    local procedure VerifyCountUnitChapters(var Overview: Text)
    var
        ContractMgt: Codeunit "Msg Contract Mgt ori";
        Contract: JsonObject;
        Effect: JsonObject;
        Parameter: JsonObject;
        Token: JsonToken;
        Entry: JsonToken;
        Found: Boolean;
    begin
        Assert.IsTrue(ContractMgt.GetContract(Enum::"Message Type ori"::"Quality.Disposition.MoveInventory", Contract), 'Registered type must have a contract.');
        Contract.Get('effect', Token);
        Effect := Token.AsObject();
        Assert.AreEqual('irreversible', ReadText(Effect, 'effect'), 'The type posts inventory and stays irreversible.');
        Assert.IsTrue(ReadText(Effect, 'changes').Contains('The expectedCount unit is the one quality inspection named by inspectionSystemId (1 per call), not the movement lines'), 'effect.changes must name the count unit.');
        Contract.Get('parameters', Token);
        foreach Entry in Token.AsArray() do begin
            Parameter := Entry.AsObject();
            if ReadText(Parameter, 'name') = 'expectedCount' then begin
                Found := true;
                Assert.IsTrue(ReadText(Parameter, 'description').Contains('expectedCount counts the one quality inspection'), 'The expectedCount parameter must name the count unit.');
                Assert.IsTrue(ReadText(Parameter, 'description').Contains('Require Confirmation for Irreversible Messages is enabled'), 'The expectedCount parameter must name the setup that makes omission a preview.');
                Assert.IsTrue(ReadText(Parameter, 'description').Contains('omitting expectedCount can execute the movement'), 'The expectedCount parameter must say omission can execute when confirmation is disabled.');
                Assert.IsFalse(ReadText(Parameter, 'description').Contains('nothing is changed'), 'The expectedCount parameter must not promise that omission is always side-effect free.');
            end;
        end;
        Assert.IsTrue(Found, 'expectedCount must be declared once.');
        Contract.Get('overview', Token);
        Overview := Token.AsValue().AsText();
    end;

    /// <summary>Invalid inspection identifiers return the typed refusal without creating a movement.</summary>
    [Test]
    procedure Scenario_AC02_missingId_ReturnsMissingParameter()
    begin
        // Story #12, AC02 | Time: WorkDate | Risk: owned Q12 fixtures only
        VerifyScenario('missingId', 1033);
        VerifyScenario('missingId', 1039);
    end;

    /// <summary>Invalid inspection identifiers return the typed refusal without creating a movement.</summary>
    [Test]
    procedure Scenario_AC02_emptyId_ReturnsMissingParameter()
    begin
        // Story #12, AC02 | Time: WorkDate | Risk: owned Q12 fixtures only
        VerifyScenario('emptyId', 1033);
        VerifyScenario('emptyId', 1039);
    end;

    /// <summary>Invalid inspection identifiers return the typed refusal without creating a movement.</summary>
    [Test]
    procedure Scenario_AC02_malformedId_ReturnsMissingParameter()
    begin
        // Story #12, AC02 | Time: WorkDate | Risk: owned Q12 fixtures only
        VerifyScenario('malformedId', 1033);
        VerifyScenario('malformedId', 1039);
    end;

    /// <summary>Invalid inspection identifiers return the typed refusal without creating a movement.</summary>
    [Test]
    procedure Scenario_AC02_nullId_ReturnsMissingParameter()
    begin
        // Story #12, AC02 | Time: WorkDate | Risk: owned Q12 fixtures only
        VerifyScenario('nullId', 1033);
        VerifyScenario('nullId', 1039);
    end;

    /// <summary>Invalid inspection identifiers return the typed refusal without creating a movement.</summary>
    [Test]
    procedure Scenario_AC02_nonTextId_ReturnsMissingParameter()
    begin
        // Story #12, AC02 | Time: WorkDate | Risk: owned Q12 fixtures only
        VerifyScenario('nonTextId', 1033);
        VerifyScenario('nonTextId', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_ZeroBasis_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('zero', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_ZeroBasis_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('zero', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_Stock_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('postFailure', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_Stock_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('postFailure', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_MissingMethod_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('missingMethod', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_MissingMethod_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('missingMethod', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_EmptyBasis_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('emptyBasis', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_EmptyBasis_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('emptyBasis', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_NumberMethod_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('numberMethod', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_NumberMethod_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('numberMethod', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_BadMethod_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('badMethod', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_BadMethod_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('badMethod', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_MissingConfirm_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('confirm', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_MissingConfirm_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('confirm', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_FalseConfirm_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('falseConfirm', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_FalseConfirm_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('falseConfirm', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_TextConfirm_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('textConfirm', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_TextConfirm_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('textConfirm', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_UnknownKey_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('unknown', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_UnknownKey_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('unknown', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_Boolean_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('boolean', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_Boolean_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('boolean', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_Length_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('long', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_Length_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('long', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_Filter_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('filter', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_Filter_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('filter', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_WorksheetPost_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('worksheetPost', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_WorksheetPost_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('worksheetPost', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_NoDestination_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('noDestination', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_NoDestination_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('noDestination', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_NotFound_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('notFound', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_NotFound_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('notFound', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_NoRole_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('permission', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_NoRole_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('permission', 1039);
    end;

    [Test]
    procedure Scenario_Issue83_Unrelated_Coded()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('late', 1033);
    end;

    [Test]
    procedure Scenario_Issue83_Unrelated_Coded1039()
    begin
        // Issue #83 | Time: no date-dependent inputs | Risk: owned fixtures only
        VerifyScenario('late', 1039);
    end;

    /// <summary>Rejects numberBasis without writing in 1033.</summary>
    [Test]
    procedure Scenario_Issue83_NumberBasis()
    begin
        VerifyScenario('numberBasis', 1033);
    end;

    /// <summary>Rejects numberBasis without writing in 1039.</summary>
    [Test]
    procedure Scenario_Issue83_NumberBasis1039()
    begin
        VerifyScenario('numberBasis', 1039);
    end;

    /// <summary>Rejects missing without writing in 1033.</summary>
    [Test]
    procedure Scenario_Issue83_MissingBasis()
    begin
        VerifyScenario('missing', 1033);
    end;

    /// <summary>Rejects missing without writing in 1039.</summary>
    [Test]
    procedure Scenario_Issue83_MissingBasis1039()
    begin
        VerifyScenario('missing', 1039);
    end;

    /// <summary>Preserves the native late refusal and recovery guidance in Icelandic.</summary>
    [Test]
    procedure Scenario_Issue83_LatePosting1039()
    begin
        VerifyScenario('latePost', 1039);
    end;

    /// <summary>The same posted move sent again is refused and writes no further entry, in en-US.</summary>
    [Test]
    procedure Scenario_Issue90_RepeatedPost_IsRefused()
    begin
        // Story #90 | Time: WorkDate | Risk: owned zero-cost test inventory only
        VerifyRepeatedPost(1033);
    end;

    /// <summary>The same posted move sent again is refused and writes no further entry, in is-IS.</summary>
    [Test]
    procedure Scenario_Issue90_RepeatedPostIcelandic_IsRefused()
    begin
        // Story #90 | Time: WorkDate | Risk: owned zero-cost test inventory only
        VerifyRepeatedPost(1039);
    end;

    /// <summary>A posted call with another quantity or another source and destination is a new disposition.</summary>
    [Test]
    procedure Scenario_Issue90_OtherQuantityOrSource_IsPosted()
    var
        Inspection: Record "Qlty. Inspection Header";
        Request: JsonObject;
    begin
        // Story #90 | Time: WorkDate | Risk: owned zero-cost test inventory only
        CreatePostedRequest(Inspection, Request);
        AssertPosted(Dispatch(Request, 1033));
        Inspection."Fail Quantity" := 2;
        Inspection.Modify(false);
        AssertPosted(Dispatch(Request, 1033));
        Assert.AreEqual(5, LocationQuantity('D' + CopyStr(FixtureCode, 2)), 'Another quantity must be posted.');
        // A second move from the quarantine location: Microsoft looks for stock at the inspection's location.
        Inspection."Fail Quantity" := 3;
        Inspection."Location Code" := 'D' + CopyStr(FixtureCode, 2);
        Inspection.Modify(false);
        Request.Replace('sourceLocationCode', 'D' + CopyStr(FixtureCode, 2));
        Request.Replace('destinationLocationCode', FixtureCode);
        AssertPosted(Dispatch(Request, 1033));
        Assert.AreEqual(3, LocationQuantity(FixtureCode), 'A move back from the destination must be posted.');
    end;

    /// <summary>A posting that fails leaves no record, so the same call can be sent again.</summary>
    [Test]
    procedure Scenario_Issue90_FailedPosting_CanBeSentAgain()
    var
        Inspection: Record "Qlty. Inspection Header";
        DispositionLog: Record "Quality Dispo Log ori";
        Fault: Codeunit "Quality Move Fault ori";
        Request: JsonObject;
        Response: JsonObject;
    begin
        // Story #90 | Time: WorkDate | Risk: owned zero-cost test inventory only
        CreatePostedRequest(Inspection, Request);
        Fault.SetPostingFault();
        BindSubscription(Fault);
        Response := Dispatch(Request, 1033);
        UnbindSubscription(Fault);
        Assert.AreEqual('Error', ReadText(Response, 'status'), 'The faulted posting must fail.');
        DispositionLog.SetRange("Inspection SystemId", Inspection.SystemId);
        Assert.IsTrue(DispositionLog.IsEmpty(), 'A rolled back posting must leave no record.');
        AssertPosted(Dispatch(Request, 1033));
        Assert.AreEqual(1, DispositionLog.Count(), 'The successful posting must be recorded once.');
        Assert.AreEqual(3, LocationQuantity('D' + CopyStr(FixtureCode, 2)), 'The retried call must post.');
    end;

    /// <summary>A call that only prepares lines is not recorded and can be repeated as before.</summary>
    [Test]
    procedure Scenario_Issue90_PrepareTwice_AddsLines()
    var
        Inspection: Record "Qlty. Inspection Header";
        DispositionLog: Record "Quality Dispo Log ori";
        Request: JsonObject;
        Response: JsonObject;
    begin
        // Story #90 | Time: WorkDate | Risk: owned zero-cost test inventory only
        CreatePostedRequest(Inspection, Request);
        Request.Remove('postImmediately');
        Response := Dispatch(Request, 1033);
        Assert.AreEqual('Success', ReadText(Response, 'status'), 'The first preparation must succeed.');
        Response := Dispatch(Request, 1033);
        Assert.AreEqual('Success', ReadText(Response, 'status'), 'A repeated preparation must succeed.');
        DispositionLog.SetRange("Inspection SystemId", Inspection.SystemId);
        Assert.IsTrue(DispositionLog.IsEmpty(), 'Preparation posts nothing and records nothing.');
    end;

    /// <summary>The full quality role posts once and is refused the second time without super permissions.</summary>
    [Test]
    procedure Scenario_Issue90_FullRole_RepeatedPostIsRefused()
    var
        Inspection: Record "Qlty. Inspection Header";
        Request: JsonObject;
        Response: JsonObject;
    begin
        // Story #90 | Time: WorkDate | Risk: owned zero-cost test inventory only
        CreatePostedRequest(Inspection, Request);
        LowerPermissions.SetExactPermissionSet('BIFROST API ori');
        LowerPermissions.AddPermissionSet('QM Move Test ori');
        LowerPermissions.AddPermissionSet('BIFROST QM Full ori');
        LowerPermissions.AddPermissionSet('D365 BUS FULL ACCESS');
        AssertPosted(Dispatch(Request, 1033));
        Response := Dispatch(Request, 1033);
        LowerPermissions.SetOutsideO365Scope();
        Assert.AreEqual('PreconditionFailed', ReadText(Response, 'code'), 'The restricted role must get the repeat refusal.');
    end;

    /// <summary>The record of posted dispositions is closed for generic writes.</summary>
    [Test]
    procedure Scenario_Issue90_DispositionLog_ClosedForGenericWrites()
    var
        TempArgument: Record "Message Argument ori";
    begin
        // Story #90 | Time: none | Risk: read only
        Initialize();
        Assert.IsTrue(TempArgument.IsTableWriteRestrictedForDataRecords(Database::"Quality Dispo Log ori", false), 'Data.Records.Set must not write the record of posted dispositions.');
        Assert.IsTrue(TempArgument.IsTableWriteRestrictedForDataRecords(Database::"Quality Dispo Log ori", true), 'force must not open the record of posted dispositions.');
    end;

    local procedure VerifyRepeatedPost(LanguageId: Integer)
    var
        Inspection: Record "Qlty. Inspection Header";
        DispositionLog: Record "Quality Dispo Log ori";
        Ledger: Record "Item Ledger Entry";
        Request: JsonObject;
        Response: JsonObject;
        EntriesAfterFirst: Integer;
        PostedAt: Text;
        PriorLanguage: Integer;
    begin
        CreatePostedRequest(Inspection, Request);
        AssertPosted(Dispatch(Request, LanguageId));
        Ledger.SetRange("Item No.", FixtureCode);
        EntriesAfterFirst := Ledger.Count();
        Response := Dispatch(Request, LanguageId);
        Assert.AreEqual('Error', ReadText(Response, 'status'), 'The repeated posted call must be refused.');
        Assert.AreEqual('PreconditionFailed', ReadText(Response, 'code'), 'The refusal must be coded.');
        Assert.AreEqual('inspectionSystemId', ReadText(Response, 'parameter'), 'Name the inspection parameter.');
        DispositionLog.SetRange("Inspection SystemId", Inspection.SystemId);
        DispositionLog.FindFirst();
        PriorLanguage := GlobalLanguage();
        GlobalLanguage(LanguageId);
        PostedAt := Format(DispositionLog."Posted At");
        GlobalLanguage(PriorLanguage);
        Assert.IsTrue(ReadText(Response, 'error').Contains(PostedAt), 'The refusal must say when it was posted: ' + ReadText(Response, 'error'));
        Assert.IsTrue(ReadText(Response, 'nextStep').Contains(FixtureCode), 'The next step must name the item.');
        if LanguageId = 1039 then begin
            Assert.IsTrue(ReadText(Response, 'error').Contains('þegar bókuð'), 'The refusal must be Icelandic.');
            Assert.IsTrue(ReadText(Response, 'nextStep').Contains('endurflokkunarbókinni'), 'The next step must be Icelandic.');
        end;
        // #84: the check runs before the confirmation question, so a wrong or missing count gets the same refusal.
        Request.Replace('expectedCount', 5);
        Assert.AreEqual('PreconditionFailed', ReadText(Dispatch(Request, LanguageId), 'code'), 'A repeat with a wrong count must be refused as already posted.');
        Request.Remove('expectedCount');
        Assert.AreEqual('PreconditionFailed', ReadText(Dispatch(Request, LanguageId), 'code'), 'A repeat without a count must be refused, not asked to confirm.');
        Assert.AreEqual(EntriesAfterFirst, Ledger.Count(), 'The repeat must write no entry.');
        VerifyPostedInventory();
    end;

    local procedure CreatePostedRequest(var Inspection: Record "Qlty. Inspection Header"; var Request: JsonObject)
    begin
        Initialize();
        CreateFixture(Inspection);
        SeedStock(Inspection);
        Request.Add('inspectionSystemId', Format(Inspection.SystemId, 0, 4));
        Request.Add('quantityBasis', 'failed');
        Request.Add('method', 'itemReclassification');
        Request.Add('sourceLocationCode', FixtureCode);
        Request.Add('destinationLocationCode', 'D' + CopyStr(FixtureCode, 2));
        Request.Add('postImmediately', true);
        Request.Add('confirm', true);
        Request.Add('expectedCount', 1);
        Commit();
    end;

    local procedure AssertPosted(Response: JsonObject)
    begin
        if ReadText(Response, 'status') <> 'Success' then
            Assert.Fail(ReadText(Response, 'error'));
    end;

    local procedure LocationQuantity(LocationCode: Code[10]): Decimal
    var
        Ledger: Record "Item Ledger Entry";
    begin
        Ledger.SetRange("Item No.", FixtureCode);
        Ledger.SetRange("Location Code", LocationCode);
        Ledger.CalcSums(Quantity);
        exit(Ledger.Quantity);
    end;

    local procedure VerifyScenario(Scenario: Text; LanguageId: Integer)
    var
        Inspection: Record "Qlty. Inspection Header";
        Item: Record Item;
        JournalLine: Record "Item Journal Line";
        Fault: Codeunit "Quality Move Fault ori";
        Request: JsonObject;
        Response: JsonObject;
        ExpectSuccess: Boolean;
    begin
        // [GIVEN] All business fixture records are created for this test, including both locations and the journal batch.
        Initialize();
        CreateFixture(Inspection);
        if Scenario in ['postSuccess', 'latePost'] then
            SeedStock(Inspection);
        Request.Add('inspectionSystemId', Format(Inspection.SystemId, 0, 4));
        Request.Add('quantityBasis', 'failed');
        Request.Add('method', 'itemReclassification');
        Request.Add('sourceLocationCode', FixtureCode);
        Request.Add('destinationLocationCode', 'D' + CopyStr(FixtureCode, 2));
        Request.Add('confirm', true);
        Request.Add('expectedCount', 1);
        ExpectSuccess := Scenario in ['failed', 'passed', 'postSuccess'];
        case Scenario of
            'passed': Request.Replace('quantityBasis', 'passed');
            'count': Request.Replace('expectedCount', 0);
            'missingMethod': Request.Remove('method');
            'emptyBasis': Request.Replace('quantityBasis', '');
            'numberMethod': Request.Replace('method', 1);
            'numberBasis': Request.Replace('quantityBasis', 1);
            'badMethod': Request.Replace('method', 'teleport');
            'falseConfirm': Request.Replace('confirm', false);
            'textConfirm': Request.Replace('confirm', 'true');
            'noDestination': Request.Remove('destinationLocationCode');
            'notFound': Request.Replace('inspectionSystemId', Format(CreateGuid(), 0, 4));
            'missing': Request.Remove('quantityBasis');
            'missingId': Request.Remove('inspectionSystemId');
            'emptyId': Request.Replace('inspectionSystemId', '');
            'malformedId': Request.Replace('inspectionSystemId', 'not-a-guid');
            'nullId': Request.Replace('inspectionSystemId', '00000000-0000-0000-0000-000000000000');
            'nonTextId': Request.Replace('inspectionSystemId', 42);
            'unknown': Request.Add('unexpected', true);
            'boolean': Request.Add('postImmediately', 'true');
            'confirm': Request.Remove('confirm');
            'long': Request.Replace('destinationLocationCode', PadStr('x', 11, 'x'));
            'filter': Request.Replace('sourceLocationCode', '*');
            'blocked': begin
                Item.Get(FixtureCode);
                Item.Blocked := true;
                Item.Modify(false);
            end;
            'zero': begin
                Inspection."Fail Quantity" := 0;
                Inspection.Modify(false);
            end;
            'postFailure', 'postSuccess', 'latePost': Request.Add('postImmediately', true);
            'worksheetPost': begin
                Request.Replace('method', 'movementWorksheet');
                Request.Add('postImmediately', true);
            end;
        end;
        Commit();
        if Scenario = 'permission' then begin
            LowerPermissions.SetExactPermissionSet('BIFROST API ori');
            LowerPermissions.AddPermissionSet('QltyMgmt - Inspector');
            LowerPermissions.AddPermissionSet('QM Move Test ori');
        end;
        if Scenario = 'latePost' then
            Fault.SetPostingFault();
        if Scenario in ['late', 'latePost'] then
            BindSubscription(Fault);
        // [WHEN] The real dispatcher executes the standard disposition.
        Response := Dispatch(Request, LanguageId);
        if Scenario in ['late', 'latePost'] then
            UnbindSubscription(Fault);
        LowerPermissions.SetOutsideO365Scope();
        JournalLine.SetRange("Journal Template Name", FixtureCode);
        JournalLine.SetRange("Journal Batch Name", FixtureCode);
        // [THEN] Standard journal fields match the request, or every created line is rolled back.
        if ExpectSuccess then begin
            if ReadText(Response, 'status') <> 'Success' then
                Assert.Fail(ReadText(Response, 'error'));
            if Scenario = 'postSuccess' then begin
                VerifyPostedInventory();
                // Real ledger entries remain consistent until the test runner rolls back this isolated codeunit.
                // A separate MCP read after the full suite verifies that no Q12 fixture remains.
                exit;
            end;
            Assert.AreEqual(1, JournalLine.Count(), 'Standard disposition must create exactly one owned line.');
            JournalLine.FindFirst();
            Assert.AreEqual(JournalLine."Entry Type"::Transfer, JournalLine."Entry Type", 'A reclassification must use the standard transfer entry type.');
            Assert.AreEqual(FixtureCode, JournalLine."Item No.", 'Only the inspection item may move.');
            Assert.AreEqual(FixtureCode, JournalLine."Location Code", 'Source location must be retained.');
            Assert.AreEqual('D' + CopyStr(FixtureCode, 2), JournalLine."New Location Code", 'Destination must be validated by standard code.');
            if Scenario = 'passed' then
                Assert.AreEqual(2, JournalLine.Quantity, 'Pass quantity must come from the selected inspection.')
            else
                Assert.AreEqual(3, JournalLine.Quantity, 'Fail quantity must come from the selected inspection.');
        end else begin
            Assert.AreEqual('Error', ReadText(Response, 'status'), 'The operation must return a refusal.');
            Assert.AreEqual(0, JournalLine.Count(), 'A refusal must leave no prepared lines.');
            if Scenario in ['missingId', 'emptyId', 'malformedId', 'nullId', 'nonTextId'] then
                VerifyTypedIdRefusal(Response, LanguageId);
            case Scenario of
                'zero', 'postFailure': AssertNative(Response, 'PreconditionFailed', 'quantityBasis', LanguageId);
                'missingMethod': AssertTyped(Response, 'MissingParameter', 'method', LanguageId);
                'numberBasis': AssertTyped(Response, 'InvalidParameter', 'quantityBasis', LanguageId);
                'missing', 'emptyBasis': AssertTyped(Response, 'MissingParameter', 'quantityBasis', LanguageId);
                'numberMethod', 'badMethod': AssertTyped(Response, 'InvalidParameter', 'method', LanguageId);
                'confirm': AssertTyped(Response, 'MissingParameter', 'confirm', LanguageId);
                'falseConfirm', 'textConfirm': AssertTyped(Response, 'InvalidParameter', 'confirm', LanguageId);
                'unknown': AssertTyped(Response, 'UnknownParameter', 'unexpected', LanguageId);
                'boolean', 'worksheetPost': AssertTyped(Response, 'InvalidParameter', 'postImmediately', LanguageId);
                'long': AssertTyped(Response, 'InvalidParameter', 'destinationLocationCode', LanguageId);
                'filter': AssertTyped(Response, 'InvalidParameter', 'sourceLocationCode', LanguageId);
                'noDestination': AssertTyped(Response, 'MissingParameter', 'destinationLocationCode', LanguageId);
                'notFound': AssertTyped(Response, 'RecordNotFound', 'inspectionSystemId', LanguageId);
                'permission': AssertTyped(Response, 'PermissionDenied', 'permissionSet', LanguageId);
                'late', 'latePost': AssertNative(Response, 'BusinessCentralError', '', LanguageId);
            end;
            if Scenario = 'zero' then
                Assert.IsTrue(ReadText(Response, 'error').Contains('No samples meet the condition specified.'), 'The locked Microsoft error stays English in both locales.');
            if Scenario = 'postFailure' then begin
                Assert.IsTrue(ReadText(Response, 'error').Contains(FixtureCode), 'Retain the native insufficient-stock item identifier.');
                Assert.AreEqual('at most 0', ReadText(Response, 'expected').Replace('að hámarki', 'at most'), 'Name the stock at the source.');
            end;
            if Scenario = 'latePost' then
                Assert.IsTrue(ReadText(Response, 'error').Contains('Q12 late posting failure'), 'The refusal must occur after real standard posting.');
            if Scenario = 'late' then
                Assert.IsTrue(ReadText(Response, 'error').Contains('Q12 late failure'), 'The fault must occur after real line creation.');
            if (Scenario = 'missing') and (LanguageId = 1039) then
                Assert.IsTrue(ReadText(Response, 'error').Contains('færibreytu'), 'The refusal must be Icelandic.');
        end;
        if Scenario = 'latePost' then begin
            VerifyPostedRefusalInventory();
            exit; // The isolated test runner rolls back the self-seeded stock and setup.
        end;
        Cleanup(Inspection);
    end;

    local procedure VerifyTypedIdRefusal(Response: JsonObject; LanguageId: Integer)
    begin
        Assert.AreEqual('MissingParameter', ReadText(Response, 'code'), 'The inspection identifier refusal must retain its typed code.');
        Assert.AreEqual('inspectionSystemId', ReadText(Response, 'parameter'), 'Identify the invalid parameter.');
        Assert.IsTrue(ReadText(Response, 'expected') <> '', 'Describe the required inspection identifier.');
        Assert.IsTrue(ReadText(Response, 'nextStep').Contains('Data.Records.Get'), 'Provide an actionable inspection lookup.');
        if LanguageId = 1039 then
            Assert.IsTrue(ReadText(Response, 'nextStep').Contains('Lestu'), 'Recovery guidance must be Icelandic.');
    end;

    local procedure AssertNative(Response: JsonObject; Code: Text; Parameter: Text; LanguageId: Integer)
    begin
        Assert.AreEqual(Code, ReadText(Response, 'code'), Format(Response));
        if Parameter <> '' then begin
            Assert.AreEqual(Parameter, ReadText(Response, 'parameter'), Format(Response));
            Assert.IsTrue(ReadText(Response, 'expected') <> '', 'Describe what was expected.');
        end else
            Assert.IsFalse(Response.Contains('parameter'), 'An unknown condition names no parameter.');
        if LanguageId = 1039 then
            Assert.IsTrue(ReadText(Response, 'nextStep').Contains('Engu var breytt'), 'The next step must be Icelandic.')
        else
            Assert.IsTrue(ReadText(Response, 'nextStep').Contains('Nothing was changed'), 'The next step must be English.');
    end;

    local procedure AssertTyped(Response: JsonObject; Code: Text; Parameter: Text; LanguageId: Integer)
    begin
        Assert.AreEqual(Code, ReadText(Response, 'code'), Format(Response));
        Assert.AreEqual(Parameter, ReadText(Response, 'parameter'), Format(Response));
        Assert.IsTrue(ReadText(Response, 'expected') <> '', 'Describe what was expected.');
        case Parameter of
            'method':
                Assert.IsTrue(ReadText(Response, 'expected').Contains('itemReclassification'), 'Expected must name the accepted methods.');
            'quantityBasis':
                Assert.AreEqual('failed or passed', ReadText(Response, 'expected').Replace(' eða ', ' or '), 'Expected must name the accepted quantity bases.');
        end;
        Assert.IsTrue(ReadText(Response, 'nextStep') <> '', 'Explain the recovery.');
        // Foundation refuses an unknown key before the handler, with its own next step.
        if (LanguageId = 1039) and (Code = 'UnknownParameter') then
            Assert.IsTrue(ReadText(Response, 'nextStep').Contains('lykil'), 'The next step must be Icelandic.');
        if (LanguageId = 1039) and not (Code in ['PermissionDenied', 'UnknownParameter']) and (Parameter <> 'inspectionSystemId') then
            Assert.IsTrue(ReadText(Response, 'nextStep').Contains('Engu var breytt'), 'The next step must be Icelandic.');
    end;

    local procedure Initialize()
    begin
        LowerPermissions.SetOutsideO365Scope();
    end;

    local procedure CreateFixture(var Inspection: Record "Qlty. Inspection Header")
    var
        Item: Record Item;
        Unit: Record "Unit of Measure";
        ItemUnit: Record "Item Unit of Measure";
        Location: Record Location;
        JournalTemplate: Record "Item Journal Template";
        JournalBatch: Record "Item Journal Batch";
        Setup: Record "Qlty. Management Setup";
    begin
        FixtureCode := CopyStr('Q12-' + DelChr(Format(CreateGuid(), 0, 4), '=', '-'), 1, 10);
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
        JournalTemplate.Name := FixtureCode;
        JournalTemplate.Type := JournalTemplate.Type::Transfer;
        JournalTemplate."Page ID" := Page::"Item Reclass. Journal";
        JournalTemplate.Insert(false);
        JournalBatch."Journal Template Name" := FixtureCode;
        JournalBatch.Name := FixtureCode;
        JournalBatch.Insert(false);
        HadSetup := Setup.Get();
        if HadSetup then
            PriorSetup := Setup
        else
            Setup.Insert(false);
        Setup."Item Reclass. Batch Name" := FixtureCode;
        Setup.Modify(false);
        Inspection."No." := FixtureCode;
        Inspection."Source Item No." := FixtureCode;
        Inspection."Location Code" := FixtureCode;
        Inspection."Source Quantity (Base)" := 5;
        Inspection."Fail Quantity" := 3;
        Inspection."Pass Quantity" := 2;
        Inspection.Insert(false);
    end;

    local procedure SeedStock(Inspection: Record "Qlty. Inspection Header")
    var
        Item: Record Item;
        InventoryPostingGroup: Record "Inventory Posting Group";
        GenProductPostingGroup: Record "Gen. Product Posting Group";
        InventoryPostingSetup: Record "Inventory Posting Setup";
        GeneralPostingSetup: Record "General Posting Setup";
        GLAccount: Record "G/L Account";
        SourceCode: Record "Source Code";
        JournalTemplate: Record "Item Journal Template";
        JournalLine: Record "Item Journal Line";
        ItemJnlPostLine: Codeunit "Item Jnl.-Post Line";
        LocationCode: Code[10];
        LocationIndex: Integer;
    begin
        // All posting groups, their account, and both location setups belong to this fixture.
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
        for LocationIndex := 1 to 2 do begin
            if LocationIndex = 1 then
                LocationCode := FixtureCode
            else
                LocationCode := 'D' + CopyStr(FixtureCode, 2);
            InventoryPostingSetup.Init();
            InventoryPostingSetup."Location Code" := LocationCode;
            InventoryPostingSetup."Invt. Posting Group Code" := FixtureCode;
            InventoryPostingSetup."Inventory Account" := FixtureCode;
            InventoryPostingSetup.Insert(false);
        end;
        Item.Get(FixtureCode);
        Item."Inventory Posting Group" := FixtureCode;
        Item."Gen. Prod. Posting Group" := FixtureCode;
        Item.Modify(false);
        JournalTemplate.Get(FixtureCode);
        JournalTemplate."Source Code" := FixtureCode;
        JournalTemplate.Modify(false);
        JournalLine."Journal Template Name" := FixtureCode;
        JournalLine."Journal Batch Name" := FixtureCode;
        JournalLine."Line No." := 1000;
        JournalLine."Entry Type" := JournalLine."Entry Type"::"Positive Adjmt.";
        JournalLine.Validate("Posting Date", WorkDate());
        JournalLine."Document No." := Inspection."No.";
        JournalLine.Validate("Item No.", FixtureCode);
        JournalLine.Validate("Location Code", FixtureCode);
        JournalLine.Validate(Quantity, 5);
        JournalLine."Source Code" := FixtureCode;
        ItemJnlPostLine.RunWithCheck(JournalLine);
    end;

    local procedure VerifyPostedInventory()
    var
        Ledger: Record "Item Ledger Entry";
        JournalLine: Record "Item Journal Line";
    begin
        Ledger.SetRange("Item No.", FixtureCode);
        Ledger.SetRange("Location Code", 'D' + CopyStr(FixtureCode, 2));
        Ledger.CalcSums(Quantity);
        Assert.AreEqual(3, Ledger.Quantity, 'Immediate posting must move the failed quantity into the destination ledger.');
        Ledger.SetRange("Location Code", FixtureCode);
        Ledger.CalcSums(Quantity);
        Assert.AreEqual(2, Ledger.Quantity, 'The source ledger must retain the passed quantity.');
        JournalLine.SetRange("Journal Template Name", FixtureCode);
        // Standard non-recurring posting retains one blank starter line when the batch has no number series.
        JournalLine.SetFilter("Item No.", '<>%1', '');
        Assert.IsTrue(JournalLine.IsEmpty(), 'No movement line may remain after posting.');
        JournalLine.SetRange("Item No.");
        if JournalLine.FindFirst() then begin
            Assert.AreEqual('', JournalLine."Item No.", 'Only a blank standard starter line may remain.');
            Assert.AreEqual(0, JournalLine.Quantity, 'The starter line must carry no movement quantity.');
        end;
    end;

    local procedure VerifyPostedRefusalInventory()
    var
        Ledger: Record "Item Ledger Entry";
    begin
        Ledger.SetRange("Item No.", FixtureCode);
        Ledger.SetRange("Location Code", 'D' + CopyStr(FixtureCode, 2));
        Ledger.CalcSums(Quantity);
        Assert.AreEqual(0, Ledger.Quantity, 'A late refusal must roll back every destination ledger entry.');
        Ledger.SetRange("Location Code", FixtureCode);
        Ledger.CalcSums(Quantity);
        Assert.AreEqual(5, Ledger.Quantity, 'A late refusal must preserve the original self-seeded stock.');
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
        Dispatcher.EnqueueAndProcess(Enum::"Message Type ori"::"Quality.Disposition.MoveInventory", Enum::"Message Version ori"::"1.0", '', 'quality12-tests', 'application/json', RequestContent, TaskId, LanguageId, MessageId, ResponseContent, ResponseContentType, ResponseTime);
        ResponseContent.GetSubText(ResponseText, 1);
        Response.ReadFrom(ResponseText);
    end;

    local procedure ReadText(Response: JsonObject; PropertyName: Text): Text
    var
        Token: JsonToken;
    begin
        Assert.IsTrue(Response.Get(PropertyName, Token), 'Response property missing: ' + PropertyName);
        exit(Token.AsValue().AsText());
    end;

    local procedure Cleanup(Inspection: Record "Qlty. Inspection Header")
    var
        Item: Record Item;
        Unit: Record "Unit of Measure";
        ItemUnit: Record "Item Unit of Measure";
        Location: Record Location;
        JournalLine: Record "Item Journal Line";
        JournalTemplate: Record "Item Journal Template";
        JournalBatch: Record "Item Journal Batch";
        Setup: Record "Qlty. Management Setup";
    begin
        if CopyStr(FixtureCode, 1, 4) <> 'Q12-' then
            Error('Only owned Q12 fixtures may be removed.');
        JournalLine.SetRange("Journal Template Name", FixtureCode);
        JournalLine.DeleteAll(false);
        JournalBatch.SetRange("Journal Template Name", FixtureCode);
        JournalBatch.DeleteAll(false);
        JournalTemplate.Get(FixtureCode);
        JournalTemplate.Delete(false);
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
        if HadSetup then begin
            Setup.Get();
            Setup."Item Reclass. Batch Name" := PriorSetup."Item Reclass. Batch Name";
            Setup.Modify(false);
        end else
            if Setup.Get() then
                Setup.Delete(false);
    end;
}
