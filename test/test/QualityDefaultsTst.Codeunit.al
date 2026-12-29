namespace Origo.Bifrost.QualityManagement.Test;

using Microsoft.Foundation.NoSeries;
using Microsoft.Inventory.Item;
using Microsoft.QualityManagement.Configuration;
using Microsoft.QualityManagement.Configuration.Result;
using Microsoft.QualityManagement.Configuration.SourceConfiguration;
using Microsoft.QualityManagement.Configuration.Template;
using Microsoft.QualityManagement.Configuration.Template.Test;
using Microsoft.QualityManagement.Document;
using Microsoft.QualityManagement.Setup;
using Origo.Bifrost;
using Origo.Bifrost.QualityManagement;
using System.TestLibraries.Utilities;

/// <summary>
/// Issue 21: Quality.Setup.EnsureDefaults through the public dispatcher in omit-commit mode.
/// Each test empties or completes the company defaults itself; nothing is committed and the codeunit-isolated runner restores the company.
/// </summary>
codeunit 97297 "Quality Defaults Tst ori"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        DefaultSeriesTok: Label 'QLTYDEFAULT', Locked = true;
        WrongSeriesTok: Label 'QltyDEFAULT', Locked = true;

    /// <summary>The enum value ordinal is the published contract.</summary>
    [Test]
    procedure Scenario_AC01_OrdinalPinned()
    begin
        // Story #21, AC01 | Time: no date-dependent inputs | Risk: none
        Assert.AreEqual(10035286, Enum::"Message Type ori"::"Quality.Setup.EnsureDefaults".AsInteger(), 'The ordinal of Quality.Setup.EnsureDefaults must not change.');
    end;

    /// <summary>Discovery lists the type as an idempotent write; catalogue text is translated and help stays English.</summary>
    [Test]
    procedure Scenario_AC01_Contract_IsWrite()
    var
        Contract: Interface "Msg Contract ori";
        Discovery: Interface "Msg Interface ori";
        Effect: JsonObject;
        Parameters: JsonArray;
        Errors: JsonArray;
        Overview: Text;
        Notes: Text;
        PreviousLanguage: Integer;
    begin
        // Story #21, AC01/AC06 | Time: no date-dependent inputs | Risk: session language restored
        Contract := Enum::"Message Type ori"::"Quality.Setup.EnsureDefaults";
        Discovery := Enum::"Message Type ori"::"Quality.Setup.EnsureDefaults";
        Assert.IsTrue(Contract.GetEffect(Effect), 'The effect chapter must exist.');
        Assert.AreEqual('write', Effect.GetText('effect'), 'The effect must be a write.');
        Assert.IsTrue(Effect.GetBoolean('idempotent'), 'A second call creates nothing.');
        Assert.AreEqual('BIFROST QM Full ori', Effect.GetText('permissionSet'), 'The contract must name the app permission set.');
        Assert.IsTrue(Contract.GetParameters(Parameters), 'The parameter chapter must exist.');
        Assert.AreEqual(1, Parameters.Count(), 'Only expectedCount is declared.');
        Assert.IsTrue(Contract.GetErrors(Errors), 'The error chapter must exist.');
        PreviousLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        Assert.IsTrue(Contract.GetOverview(Overview), 'The overview must exist.');
        Assert.IsTrue(Contract.GetNotes(Notes), 'The notes must exist.');
        Assert.IsTrue(Notes.Contains('only missing'), Notes);
        Assert.IsTrue(Discovery.GetDescription().Contains('Only creates missing'), 'English description.');
        GlobalLanguage(1039);
        Contract.GetNotes(Notes);
        Assert.IsTrue(Notes.Contains('only missing'), 'Help notes stay English: ' + Notes);
        Assert.IsTrue(Discovery.GetDescription().Contains('Stofnar aðeins'), 'Icelandic description.');
        GlobalLanguage(PreviousLanguage);
    end;

    /// <summary>In a company with no Quality Management setup one call creates everything, and Quality.Inspection.Create then works.</summary>
    [Test]
    [HandlerFunctions('InspectionPageHandler')]
    procedure Scenario_AC02_EmptyCompany_CreatesAll()
    var
        QualitySetup: Record "Qlty. Management Setup";
        InspectionResult: Record "Qlty. Inspection Result";
        Inspection: Record "Qlty. Inspection Header";
        Item: Record Item;
        Response: JsonObject;
        CreateRequest: JsonObject;
        ShippedCode: Text;
        InspectionId: Guid;
    begin
        // Story #21, AC02 | Time: WorkDate selects the native number series date | Risk: no commit, codeunit isolation restores defaults
        EmptyDefaults(false);
        Response := Invoke('{"expectedCount":28}');
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Assert.AreEqual(28, Response.GetInteger('createdCount'), Serialize(Response));
        Assert.IsTrue(QualitySetup.Get(), 'The setup record must exist.');
        Assert.AreEqual(DefaultSeriesTok, QualitySetup."Quality Inspection Nos.", 'The default number series must be assigned.');
        Assert.AreEqual(3, InspectionResult.Count(), 'Three default results must exist.');
        foreach ShippedCode in PinnedCodes() do
            AssertConfigExists(ShippedCode);
        // [THEN] Quality.Inspection.Create creates an inspection with the new setup and number series.
        SeedSource(Item);
        CreateRequest.Add('sourceTableId', Database::Item);
        CreateRequest.Add('sourceSystemId', Format(Item.SystemId, 0, 4));
        CreateRequest.Add('templateCode', Item."No.");
        Response := InvokeType(Enum::"Message Type ori"::"Quality.Inspection.Create", Serialize(CreateRequest));
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Evaluate(InspectionId, Response.GetText('inspectionSystemId'));
        Assert.IsTrue(Inspection.GetBySystemId(InspectionId), 'The created inspection must exist.');
    end;

    /// <summary>Drift guard: in an emptied company Microsoft creates exactly the pinned 29.0 set of shipped configurations.</summary>
    [Test]
    procedure Scenario_AC02_DriftGuard_ShippedSetMatchesPin()
    var
        SourceConfig: Record "Qlty. Inspect. Source Config.";
        FieldConfig: Record "Qlty. Inspect. Src. Fld. Conf.";
        AutoConfigure: Codeunit "Qlty. Auto Configure";
        Impl: Codeunit "Quality Defaults Impl ori";
        Missing: List of [Text];
        SeriesAssigned: Boolean;
        ResultsExist: Boolean;
        ShippedCode: Text;
        Pair: Text;
    begin
        // Story #21, AC02 (ruling 2 drift guard) | Time: no date-dependent inputs | Risk: no commit, codeunit isolation restores defaults
        EmptyDefaults(true);
        Impl.CollectMissing(Missing, SeriesAssigned, ResultsExist);
        Assert.AreEqual(28, Missing.Count(), 'Preview count in an emptied company.');
        AutoConfigure.EnsureBasicSetupExists(false);
        Assert.AreEqual(23, SourceConfig.Count(), 'Microsoft must create exactly the 23 pinned shipped configurations.');
        foreach ShippedCode in PinnedCodes() do
            AssertConfigExists(ShippedCode);
        foreach Pair in Impl.GetShippedMappingCounts() do begin
            FieldConfig.SetRange(Code, Pair.Split(':').Get(1));
            Assert.AreEqual(Pair.Split(':').Get(2), Format(FieldConfig.Count()), 'Pinned mapping line count for ' + Pair.Split(':').Get(1));
        end;
        Assert.IsFalse(Impl.HasMissingMappings(), 'No mapping line is missing after Microsoft ran.');
        Impl.CollectMissing(Missing, SeriesAssigned, ResultsExist);
        Assert.AreEqual(0, Missing.Count(), 'Nothing is missing after Microsoft ran.');
    end;

    /// <summary>A fully set up company: nothing is created, edits are kept, results that exist suppress the defaults.</summary>
    [Test]
    procedure Scenario_AC03_FullCompany_CreatesNothing_KeepsEdits()
    var
        SourceConfig: Record "Qlty. Inspect. Source Config.";
        InspectionResult: Record "Qlty. Inspection Result";
        Response: JsonObject;
        ConfigCode: Code[20];
        Previous: Boolean;
    begin
        // Story #21, AC03 | Time: no date-dependent inputs | Risk: no commit, codeunit isolation restores defaults
        EnsureFull();
        ConfigCode := 'PURCHTOINSPECT';
        SourceConfig.Get(ConfigCode);
        SourceConfig.Description := 'XQ21 edited description';
        SourceConfig.Modify(false);
        InspectionResult.Get('FAIL');
        InspectionResult.Rename('XQ21FAIL');
        InspectionResult.Description := 'XQ21 renamed result';
        InspectionResult.Modify(false);
        Response := Invoke('{"expectedCount":0}');
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Assert.AreEqual(0, Response.GetInteger('createdCount'), Serialize(Response));
        Assert.AreEqual('[]', SerializeArray(Response, 'created'), 'The created list must be empty.');
        Assert.IsTrue(SerializeArray(Response, 'skipped').Contains('results exist'), Serialize(Response));
        SourceConfig.Get(ConfigCode);
        Assert.AreEqual('XQ21 edited description', SourceConfig.Description, 'An edited configuration must stay as it is.');
        Assert.IsTrue(InspectionResult.Get('XQ21FAIL'), 'The renamed result must stay.');
        Assert.AreEqual('XQ21 renamed result', InspectionResult.Description, 'The renamed result description must stay.');
        Assert.IsFalse(InspectionResult.Get('FAIL'), 'No default result is re-created while results exist.');
        // [THEN] A repeat without expectedCount and with confirmation required still creates nothing and succeeds.
        Previous := SetRequireConfirm(true);
        Response := Invoke('{}');
        SetRequireConfirm(Previous);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Assert.AreEqual('[]', SerializeArray(Response, 'created'), 'Idempotent: nothing created on repeat.');
    end;

    /// <summary>A deleted shipped configuration counts as missing: the preview lists it, the call re-creates it with its mappings.</summary>
    [Test]
    procedure Scenario_AC03_DeletedConfig_PreviewThenRecreate()
    var
        SourceConfig: Record "Qlty. Inspect. Source Config.";
        FieldConfig: Record "Qlty. Inspect. Src. Fld. Conf.";
        Response: JsonObject;
        Previous: Boolean;
    begin
        // Story #21, AC03/AC04 | Time: no date-dependent inputs | Risk: setting restored, no commit
        EnsureFull();
        SourceConfig.Get('WJNLTOSALES');
        SourceConfig.Delete(false);
        FieldConfig.SetRange(Code, 'WJNLTOSALES');
        FieldConfig.DeleteAll(false);
        Previous := SetRequireConfirm(true);
        Response := Invoke('{}');
        SetRequireConfirm(Previous);
        Assert.AreEqual('Error', Response.GetText('status'), Serialize(Response));
        Assert.AreEqual('ConfirmationRequired', Response.GetText('code'), Serialize(Response));
        Assert.IsTrue(Serialize(Response).Contains('WJNLTOSALES'), 'The preview must list the missing item: ' + Serialize(Response));
        Assert.IsFalse(SourceConfig.Get('WJNLTOSALES'), 'The preview must change nothing.');
        Response := Invoke('{"expectedCount":1}');
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Assert.IsTrue(SerializeArray(Response, 'created').Contains('WJNLTOSALES'), Serialize(Response));
        Assert.IsTrue(Response.GetInteger('mappingLinesAdded') > 0, 'Mapping lines are re-added and reported.');
        Assert.IsTrue(SourceConfig.Get('WJNLTOSALES'), 'The configuration must be re-created.');
    end;

    /// <summary>A wrong expectedCount is refused before any change.</summary>
    [Test]
    procedure Scenario_AC04_WrongCount_Refused()
    var
        QualitySetup: Record "Qlty. Management Setup";
        Response: JsonObject;
    begin
        // Story #21, AC04 | Time: no date-dependent inputs | Risk: no commit
        EmptyDefaults(false);
        Response := Invoke('{"expectedCount":5}');
        Assert.AreEqual('ConfirmationMismatch', Response.GetText('code'), Serialize(Response));
        Assert.IsFalse(QualitySetup.Get(), 'A mismatch must change nothing.');
        EnsureFull();
        Response := Invoke('{"expectedCount":1}');
        Assert.AreEqual('ConfirmationMismatch', Response.GetText('code'), 'Boundary: count 1 when nothing is missing: ' + Serialize(Response));
    end;

    /// <summary>With confirmation disabled, a call without expectedCount executes.</summary>
    [Test]
    procedure Scenario_AC04_ConfirmationOff_Executes()
    var
        QualitySetup: Record "Qlty. Management Setup";
        Response: JsonObject;
        Previous: Boolean;
    begin
        // Story #21, AC04 | Time: no date-dependent inputs | Risk: setting restored, no commit
        EmptyDefaults(false);
        Previous := SetRequireConfirm(false);
        Response := Invoke('{}');
        SetRequireConfirm(Previous);
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Assert.IsTrue(QualitySetup.Get(), 'The setup must be created.');
    end;

    /// <summary>A preview with only uncounted changes left (blank series field, deleted mapping lines) writes nothing.</summary>
    [Test]
    procedure Scenario_AC04_ZeroCountPreview_WritesNothing()
    var
        QualitySetup: Record "Qlty. Management Setup";
        FieldConfig: Record "Qlty. Inspect. Src. Fld. Conf.";
        Response: JsonObject;
        Previous: Boolean;
        MappingsBefore: Integer;
    begin
        // Story #21, AC04 | Time: no date-dependent inputs | Risk: setting restored, no commit
        EnsureFull();
        QualitySetup.Get();
        QualitySetup."Quality Inspection Nos." := '';
        QualitySetup.Modify(false);
        Previous := SetRequireConfirm(true);
        Response := Invoke('{}');
        Assert.AreEqual('ConfirmationRequired', Response.GetText('code'), Serialize(Response));
        QualitySetup.Get();
        Assert.AreEqual('', QualitySetup."Quality Inspection Nos.", 'The preview must not assign the series.');
        Response := Invoke('{"expectedCount":0}');
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        QualitySetup.Get();
        Assert.AreNotEqual('', QualitySetup."Quality Inspection Nos.", 'The confirmed call assigns the series.');
        FieldConfig.SetRange(Code, 'WJNLTOSALES');
        FieldConfig.DeleteAll(false);
        FieldConfig.Reset();
        MappingsBefore := FieldConfig.Count();
        Response := Invoke('{}');
        SetRequireConfirm(Previous);
        Assert.AreEqual('ConfirmationRequired', Response.GetText('code'), Serialize(Response));
        Assert.AreEqual(MappingsBefore, FieldConfig.Count(), 'The preview must not re-add mapping lines.');
    end;

    /// <summary>One missing mapping line among remaining ones is still an uncounted write: the preview must not re-add it.</summary>
    [Test]
    procedure Scenario_AC04_PartialMappingPreview_WritesNothing()
    var
        FieldConfig: Record "Qlty. Inspect. Src. Fld. Conf.";
        Response: JsonObject;
        Previous: Boolean;
        MappingsBefore: Integer;
    begin
        // Story #21, AC04 | Time: no date-dependent inputs | Risk: setting restored, no commit
        EnsureFull();
        FieldConfig.SetRange(Code, 'WJNLTOSALES');
        FieldConfig.FindFirst();
        FieldConfig.Delete(false);
        FieldConfig.Reset();
        MappingsBefore := FieldConfig.Count();
        Previous := SetRequireConfirm(true);
        Response := Invoke('{}');
        SetRequireConfirm(Previous);
        Assert.AreEqual('ConfirmationRequired', Response.GetText('code'), Serialize(Response));
        Assert.AreEqual(MappingsBefore, FieldConfig.Count(), 'The preview must not re-add the single missing mapping line.');
    end;

    /// <summary>A custom line that keeps the count equal must not hide a missing shipped line: the preview still gates and writes nothing.</summary>
    [Test]
    procedure Scenario_AC04_CustomMappingMasksMissing_PreviewWritesNothing()
    var
        FieldConfig: Record "Qlty. Inspect. Src. Fld. Conf.";
        Response: JsonObject;
        Previous: Boolean;
        MappingsBefore: Integer;
    begin
        // Story #21, AC04 | Time: no date-dependent inputs | Risk: setting restored, no commit
        EnsureFull();
        FieldConfig.SetRange(Code, 'WJNLTOSALES');
        FieldConfig.SetRange("From Table No.", 7311);
        FieldConfig.SetRange("From Field No.", 11);
        FieldConfig.SetRange("To Table No.", 20405);
        FieldConfig.SetRange("To Field No.", 11);
        FieldConfig.FindFirst();
        FieldConfig.Delete(false);
        FieldConfig.Reset();
        FieldConfig.SetRange(Code, 'WJNLTOSALES');
        FieldConfig.FindLast();
        FieldConfig.Init();
        FieldConfig."Line No." += 10000;
        FieldConfig."From Table No." := 7311;
        FieldConfig."From Field No." := 11;
        FieldConfig."To Table No." := 37;
        FieldConfig."To Field No." := 11;
        FieldConfig.Insert(false);
        FieldConfig.Reset();
        MappingsBefore := FieldConfig.Count();
        Previous := SetRequireConfirm(true);
        Response := Invoke('{}');
        SetRequireConfirm(Previous);
        Assert.AreEqual('ConfirmationRequired', Response.GetText('code'), Serialize(Response));
        Assert.AreEqual(MappingsBefore, FieldConfig.Count(), 'The preview must not re-add the shipped line hidden by a custom one.');
    end;

    /// <summary>Unknown keys and invalid counts are refused; the refusal is translated in is-IS.</summary>
    [Test]
    procedure Scenario_AC04_InvalidInput_Refused()
    var
        QualitySetup: Record "Qlty. Management Setup";
        Response: JsonObject;
        PreviousLanguage: Integer;
    begin
        // Story #21, AC04/AC06 | Time: no date-dependent inputs | Risk: session language restored, no commit
        EmptyDefaults(false);
        Response := Invoke('{"expectedCount":28,"reset":true}');
        Assert.AreEqual('UnknownParameter', Response.GetText('code'), Serialize(Response));
        Response := Invoke('{"expectedCount":"abc"}');
        Assert.AreEqual('InvalidParameter', Response.GetText('code'), Serialize(Response));
        Response := Invoke('{"expectedCount":-1}');
        Assert.AreEqual('InvalidParameter', Response.GetText('code'), Serialize(Response));
        Response := Invoke('{"expectedCount":2.5}');
        Assert.AreEqual('InvalidParameter', Response.GetText('code'), Serialize(Response));
        Response := Invoke('{"expectedCount":null}');
        Assert.AreEqual('InvalidParameter', Response.GetText('code'), Serialize(Response));
        PreviousLanguage := GlobalLanguage();
        GlobalLanguage(1039);
        Response := Invoke('{"skip":1}');
        GlobalLanguage(PreviousLanguage);
        Assert.AreEqual('UnknownParameter', Response.GetText('code'), 'The refusal code is the same in is-IS: ' + Serialize(Response));
        Assert.IsFalse(QualitySetup.Get(), 'Refusals must change nothing.');
    end;

    /// <summary>
    /// A failure after Microsoft's Commit point rolls back the whole transaction: a sentinel inserted before the call
    /// disappears together with everything the call created, which is only possible when Microsoft's Commit was ignored.
    /// </summary>
    [Test]
    procedure Scenario_AC04_LateFailure_RollsBack()
    var
        QualitySetup: Record "Qlty. Management Setup";
        SourceConfig: Record "Qlty. Inspect. Source Config.";
        Fault: Codeunit "Quality Defaults Fault ori";
        SetupExisted: Boolean;
    begin
        // Story #21, AC04 (ruling 3 Commit ignored) | Time: no date-dependent inputs | Risk: subscription unbound, no commit
        SetupExisted := QualitySetup.Get();
        SourceConfig.Code := 'XQ21SENTINEL';
        SourceConfig.Insert(false);
        EmptyDefaults(false);
        BindSubscription(Fault);
        asserterror Invoke('{"expectedCount":28}');
        UnbindSubscription(Fault);
        Assert.ExpectedError('Injected late');
        Assert.IsFalse(SourceConfig.Get('XQ21SENTINEL'), 'A Commit inside the call would have kept the sentinel; the whole transaction must roll back.');
        Assert.AreEqual(SetupExisted, QualitySetup.Get(), 'The setup must be back in its state before the transaction.');
    end;

    /// <summary>The two published examples run as written in a company without any Quality Management setup.</summary>
    [Test]
    procedure Scenario_Issue85_AC01_PublishedExamplesRunAsWritten()
    var
        Contract: JsonObject;
        Examples: JsonArray;
        PreviewAnswer: JsonObject;
        PreviewResponse: JsonObject;
        CreateAnswer: JsonObject;
        CreateResponse: JsonObject;
        Previous: Boolean;
    begin
        // Issue #85, AC1 | Time: no date-dependent inputs | Risk: setting restored, no commit, codeunit isolation restores defaults
        // [GIVEN] A company without Quality Management setup, confirmation required, and the published examples.
        EmptyDefaults(false);
        ReadContract(Contract);
        Examples := Contract.GetArray('examples');
        Assert.AreEqual(2, Examples.Count(), 'The help must publish the preview and the create example.');
        PreviewAnswer := Examples.GetObject(0).GetObject('response');
        CreateAnswer := Examples.GetObject(1).GetObject('response');

        // [WHEN] Both example requests are sent unchanged, in the published order.
        Previous := SetRequireConfirm(true);
        PreviewResponse := Invoke(ExampleData(Examples.GetObject(0)));
        CreateResponse := Invoke(ExampleData(Examples.GetObject(1)));
        SetRequireConfirm(Previous);

        // [THEN] The preview answers as published.
        Assert.AreEqual('Error', PreviewResponse.GetText('status'), Serialize(PreviewResponse));
        Assert.AreEqual(PreviewAnswer.GetText('code'), PreviewResponse.GetText('code'), Serialize(PreviewResponse));
        Assert.AreEqual(PreviewAnswer.GetText('parameter'), PreviewResponse.GetText('parameter'), Serialize(PreviewResponse));
        Assert.AreEqual(PreviewAnswer.GetText('expected'), PreviewResponse.GetText('expected'), Serialize(PreviewResponse));

        // [THEN] The second call creates the published number of items and the published series code.
        Assert.AreEqual('Success', CreateResponse.GetText('status'), Serialize(CreateResponse));
        Assert.AreEqual(CreateAnswer.GetInteger('noOfRecords'), CreateResponse.GetInteger('noOfRecords'), Serialize(CreateResponse));
        Assert.AreEqual(CreateAnswer.GetInteger('createdCount'), CreateResponse.GetInteger('createdCount'), Serialize(CreateResponse));
        Assert.AreEqual(CreatedSeriesCode(CreateAnswer), CreatedSeriesCode(CreateResponse), Serialize(CreateResponse));
        Assert.AreEqual(DefaultSeriesTok, CreatedSeriesCode(CreateResponse), Serialize(CreateResponse));
    end;

    /// <summary>The help and the countUnit answer write the number series as it is stored; the comparison is case-sensitive.</summary>
    [Test]
    procedure Scenario_Issue85_AC02_SeriesCodeAsStored()
    var
        Contract: JsonObject;
        Response: JsonObject;
        ContractText: Text;
    begin
        // Issue #85, AC2 | Time: no date-dependent inputs | Risk: no commit, codeunit isolation restores defaults
        EnsureFull();
        ReadContract(Contract);
        ContractText := Serialize(Contract);
        Assert.IsTrue(ContractText.Contains(DefaultSeriesTok), 'The help must name the default number series.');
        Assert.IsFalse(ContractText.Contains(WrongSeriesTok), 'The help must write the number series as it is stored.');
        Response := Invoke('{"expectedCount":0}');
        Assert.AreEqual('Success', Response.GetText('status'), Serialize(Response));
        Assert.IsTrue(Response.GetText('countUnit').Contains(DefaultSeriesTok), Serialize(Response));
        Assert.IsFalse(Response.GetText('countUnit').Contains(WrongSeriesTok), Serialize(Response));
    end;

    /// <summary>Removes the counted defaults. AllConfigs also removes user configurations so the drift guard sees only what Microsoft creates.</summary>
    local procedure EmptyDefaults(AllConfigs: Boolean)
    var
        QualitySetup: Record "Qlty. Management Setup";
        InspectionResult: Record "Qlty. Inspection Result";
        SourceConfig: Record "Qlty. Inspect. Source Config.";
        FieldConfig: Record "Qlty. Inspect. Src. Fld. Conf.";
        NoSeries: Record "No. Series";
        NoSeriesLine: Record "No. Series Line";
    begin
        QualitySetup.DeleteAll(false);
        InspectionResult.DeleteAll(false);
        if not AllConfigs then begin
            SourceConfig.SetFilter(Code, PinnedFilter());
            FieldConfig.SetFilter(Code, PinnedFilter());
        end;
        SourceConfig.DeleteAll(false);
        FieldConfig.DeleteAll(false);
        NoSeriesLine.SetRange("Series Code", DefaultSeriesTok);
        NoSeriesLine.DeleteAll(false);
        if NoSeries.Get(DefaultSeriesTok) then
            NoSeries.Delete(false);
    end;

    local procedure ReadContract(var Contract: JsonObject)
    var
        ContractMgt: Codeunit "Msg Contract Mgt ori";
    begin
        Assert.IsTrue(ContractMgt.GetContract(Enum::"Message Type ori"::"Quality.Setup.EnsureDefaults", Contract), 'The registered type must publish its contract.');
    end;

    local procedure ExampleData(Example: JsonObject): Text
    begin
        exit(Serialize(Example.GetObject('request').GetObject('data')));
    end;

    local procedure CreatedSeriesCode(Answer: JsonObject): Text
    var
        Created: JsonArray;
        Position: Integer;
    begin
        Created := Answer.GetArray('created');
        for Position := 0 to Created.Count() - 1 do
            if Created.GetObject(Position).GetText('kind') = 'numberSeries' then
                exit(Created.GetObject(Position).GetText('code'));
    end;

    local procedure EnsureFull()
    var
        AutoConfigure: Codeunit "Qlty. Auto Configure";
    begin
        AutoConfigure.EnsureBasicSetupExists(false);
    end;

    local procedure PinnedCodes(): List of [Text]
    var
        Impl: Codeunit "Quality Defaults Impl ori";
    begin
        exit(Impl.GetShippedConfigCodes());
    end;

    local procedure PinnedFilter() Result: Text
    var
        ShippedCode: Text;
    begin
        foreach ShippedCode in PinnedCodes() do
            if Result = '' then
                Result := ShippedCode
            else
                Result += '|' + ShippedCode;
    end;

    local procedure AssertConfigExists(ShippedCode: Text)
    var
        SourceConfig: Record "Qlty. Inspect. Source Config.";
    begin
        Assert.IsTrue(SourceConfig.Get(CopyStr(ShippedCode, 1, 20)), 'Shipped configuration missing: ' + ShippedCode);
    end;

    /// <summary>Creates an owned item, a template with one line and an item-to-inspection source configuration.</summary>
    local procedure SeedSource(var Item: Record Item)
    var
        InspectionTemplate: Record "Qlty. Inspection Template Hdr.";
        InspectionTemplateLine: Record "Qlty. Inspection Template Line";
        QualityTest: Record "Qlty. Test";
        SourceConfig: Record "Qlty. Inspect. Source Config.";
        FieldConfig: Record "Qlty. Inspect. Src. Fld. Conf.";
        Inspection: Record "Qlty. Inspection Header";
        FixtureCode: Code[20];
    begin
        FixtureCode := CopyStr('XQ21' + DelChr(Format(CreateGuid(), 0, 4), '=', '-'), 1, 20);
        Item."No." := FixtureCode;
        Item.Description := 'XQ21 owned source';
        Item.Insert(false);
        QualityTest.Code := FixtureCode;
        QualityTest.Description := 'XQ21 owned measurement';
        QualityTest."Test Value Type" := QualityTest."Test Value Type"::"Value Type Text";
        QualityTest.Insert(false);
        InspectionTemplate.Code := FixtureCode;
        InspectionTemplate.Insert(false);
        InspectionTemplateLine."Template Code" := FixtureCode;
        InspectionTemplateLine."Line No." := 10000;
        InspectionTemplateLine."Test Code" := FixtureCode;
        InspectionTemplateLine.Description := QualityTest.Description;
        InspectionTemplateLine.Insert(false);
        SourceConfig.Code := FixtureCode;
        SourceConfig.Enabled := true;
        SourceConfig."From Table No." := Database::Item;
        Item.SetRecFilter();
        SourceConfig."From Table Filter" := CopyStr(Item.GetView(false), 1, MaxStrLen(SourceConfig."From Table Filter"));
        SourceConfig."To Table No." := Database::"Qlty. Inspection Header";
        SourceConfig."To Type" := SourceConfig."To Type"::Inspection;
        SourceConfig.Insert(false);
        FieldConfig.Code := FixtureCode;
        FieldConfig."From Table No." := Database::Item;
        FieldConfig."To Table No." := Database::"Qlty. Inspection Header";
        FieldConfig."Line No." := 10000;
        FieldConfig."From Field No." := Item.FieldNo("No.");
        FieldConfig."To Field No." := Inspection.FieldNo("Source Item No.");
        FieldConfig."To Type" := FieldConfig."To Type"::Inspection;
        FieldConfig.Insert(false);
    end;

    local procedure SetRequireConfirm(NewValue: Boolean) Previous: Boolean
    var
        BifrostSetup: Record "Setup ori";
        SetupRef: RecordRef;
        RequireField: FieldRef;
    begin
        BifrostSetup.InsertIfNotExists();
        SetupRef.Open(Database::"Setup ori");
        SetupRef.FindFirst();
        RequireField := SetupRef.Field(36);
        Previous := RequireField.Value();
        RequireField.Value(NewValue);
        SetupRef.Modify(false);
    end;

    local procedure Invoke(RequestText: Text): JsonObject
    begin
        exit(InvokeType(Enum::"Message Type ori"::"Quality.Setup.EnsureDefaults", RequestText));
    end;

    local procedure InvokeType(MessageType: Enum "Message Type ori"; RequestText: Text) Response: JsonObject
    var
        Dispatcher: Codeunit "Dispatcher ori";
        RequestContent: BigText;
        ResponseContent: BigText;
        ResponseContentType: Text[100];
        ResponseText: Text;
    begin
        RequestContent.AddText(RequestText);
        Dispatcher.Execute(MessageType, Enum::"Message Version ori"::"1.0", '', 'issue21-tests', 'application/json', RequestContent, ResponseContent, ResponseContentType, true);
        ResponseContent.GetSubText(ResponseText, 1);
        Response.ReadFrom(ResponseText);
    end;

    local procedure Serialize(Value: JsonObject) Result: Text
    begin
        Value.WriteTo(Result);
    end;

    local procedure SerializeArray(Value: JsonObject; Name: Text) Result: Text
    var
        Token: JsonToken;
    begin
        if Value.Get(Name, Token) then
            Token.WriteTo(Result);
    end;

    /// <summary>Closes the inspection page that native creation may open in an interactive test session.</summary>
    /// <param name="InspectionPage">The inspection page.</param>
    [PageHandler]
    procedure InspectionPageHandler(var InspectionPage: TestPage "Qlty. Inspection")
    begin
        InspectionPage.Close();
    end;
}
