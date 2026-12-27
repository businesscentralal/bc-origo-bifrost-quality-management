namespace Origo.Bifrost.QualityManagement.Test;

using Microsoft.Foundation.NoSeries;
using Microsoft.QualityManagement.Configuration;
using Microsoft.QualityManagement.Configuration.Result;
using Microsoft.QualityManagement.Configuration.SourceConfiguration;
using Microsoft.QualityManagement.Configuration.Template;
using Microsoft.QualityManagement.Configuration.Template.Test;
using Microsoft.QualityManagement.Document;
using Microsoft.QualityManagement.Setup;
using Origo.Bifrost;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>
/// Issue 86: the same valid request is refused with the read role and succeeds with the full role.
/// Both callers have BIFROST API ori and D365 BUS FULL ACCESS, so the app role is the only difference.
/// </summary>
codeunit 97218 "Quality Role Refusal Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        ReadRoleTok: Label 'BIFROST QM Read ori', Locked = true;
        FullRoleTok: Label 'BIFROST QM Full ori', Locked = true;
        ShippedConfigTok: Label 'WJNLTOSALES', Locked = true;

    /// <summary>Re-inspection: read role refused in English, full role creates the revision.</summary>
    [Test]
    [HandlerFunctions('ConfirmYes')]
    procedure Scenario_AC01_CreateReinspection_English()
    begin
        // Story #86, AC01/AC02/AC03 | Time: no date-dependent inputs | Risk: permissions restored, own fixture deleted
        VerifyCreateReinspection(1033, 'You need BIFROST QM Full ori to create a re-inspection.');
    end;

    /// <summary>Re-inspection: read role refused in Icelandic, full role creates the revision.</summary>
    [Test]
    [HandlerFunctions('ConfirmYes')]
    procedure Scenario_AC01_CreateReinspection_Icelandic()
    begin
        // Story #86, AC01/AC02/AC03 | Time: no date-dependent inputs | Risk: permissions restored, own fixture deleted
        VerifyCreateReinspection(1039, 'til að stofna endurskoðun');
    end;

    /// <summary>Reopen: read role refused in English, full role opens the inspection.</summary>
    [Test]
    [HandlerFunctions('ConfirmYes')]
    procedure Scenario_AC01_Reopen_English()
    begin
        // Story #86, AC01/AC02/AC03 | Time: no date-dependent inputs | Risk: permissions restored, own fixture deleted
        VerifyReopen(1033, 'You need BIFROST QM Full ori to reopen an inspection.');
    end;

    /// <summary>Reopen: read role refused in Icelandic, full role opens the inspection.</summary>
    [Test]
    [HandlerFunctions('ConfirmYes')]
    procedure Scenario_AC01_Reopen_Icelandic()
    begin
        // Story #86, AC01/AC02/AC03 | Time: no date-dependent inputs | Risk: permissions restored, own fixture deleted
        VerifyReopen(1039, 'til að enduropna skoðun');
    end;

    /// <summary>Template copy: read role refused in English, full role creates the target.</summary>
    [Test]
    procedure Scenario_AC01_TemplateCopy_English()
    begin
        // Story #86, AC01/AC02/AC03 | Time: no date-dependent inputs | Risk: permissions restored, own fixture deleted
        VerifyTemplateCopy(1033, 'You need BIFROST QM Full ori to copy an inspection template.');
    end;

    /// <summary>Template copy: read role refused in Icelandic, full role creates the target.</summary>
    [Test]
    procedure Scenario_AC01_TemplateCopy_Icelandic()
    begin
        // Story #86, AC01/AC02/AC03 | Time: no date-dependent inputs | Risk: permissions restored, own fixture deleted
        VerifyTemplateCopy(1039, 'til að afrita skoðunarsniðmát');
    end;

    /// <summary>Default setup: read role refused in English, full role creates the missing configuration.</summary>
    [Test]
    procedure Scenario_AC01_EnsureDefaults_English()
    begin
        // Story #86, AC01/AC02/AC03 | Time: no date-dependent inputs | Risk: permissions restored, defaults complete again after the full call
        VerifyEnsureDefaults(1033, 'You need BIFROST QM Full ori to create the default Quality Management setup.');
    end;

    /// <summary>Default setup: read role refused in Icelandic, full role creates the missing configuration.</summary>
    [Test]
    procedure Scenario_AC01_EnsureDefaults_Icelandic()
    begin
        // Story #86, AC01/AC02/AC03 | Time: no date-dependent inputs | Risk: permissions restored, defaults complete again after the full call
        VerifyEnsureDefaults(1039, 'til að stofna sjálfgefna uppsetningu gæðastjórnunar');
    end;

    /// <summary>Confirms the native question that the full-role call raises in the interactive test client.</summary>
    /// <param name="Question">The native question.</param>
    /// <param name="Reply">The answer.</param>
    [ConfirmHandler]
    procedure ConfirmYes(Question: Text[1024]; var Reply: Boolean)
    begin
        Assert.IsTrue(Question <> '', 'The native confirmation must have a question.');
        Reply := true;
    end;

    local procedure VerifyCreateReinspection(LanguageId: Integer; RefusalFragment: Text)
    var
        Source: Record "Qlty. Inspection Header";
        Created: Record "Qlty. Inspection Header";
        Line: Record "Qlty. Inspection Line";
        Response: JsonObject;
        MessageType: Enum "Message Type ori";
        RequestText: Text;
        Before: Text;
        BeforeCount: Integer;
    begin
        // [GIVEN] A finished inspection whose template has one line
        CreateFinishedInspection(Source);
        MessageType := MessageType::"Quality.Inspection.CreateReinspection";
        RequestText := IdRequest(Source.SystemId);
        Before := InspectionState(Source."No.");
        BeforeCount := Source.Count();

        // [WHEN] The read role sends the valid request [THEN] It is refused and the source and its revisions are unchanged
        Response := InvokeAs(ReadRoleTok, MessageType, RequestText, LanguageId);
        AssertRefused(Response, RefusalFragment, Source."No.");
        Assert.AreEqual(Before, InspectionState(Source."No."), 'The refusal must not change the inspection or its revisions.');
        Assert.AreEqual(BeforeCount, Source.Count(), 'The refusal must not create an inspection.');

        // [WHEN] The full role sends the same request [THEN] The revision and its line exist
        Response := InvokeAs(FullRoleTok, MessageType, RequestText, LanguageId);
        AssertSucceeded(Response);
        Assert.IsTrue(Created.Get(Source."No.", 1), 'The full role must create the revision.');
        Assert.AreEqual(Created.Status::Open, Created.Status, 'The new revision must be open.');
        Assert.IsTrue(Line.Get(Source."No.", 1, 10000), 'The revision must have the template line.');
        Source.Get(Source."No.", 0);
        Assert.IsFalse(Source."Most Recent Re-inspection", 'The source must no longer be the latest revision.');
        DeleteInspection(Source."No.");
    end;

    local procedure VerifyReopen(LanguageId: Integer; RefusalFragment: Text)
    var
        Inspection: Record "Qlty. Inspection Header";
        Response: JsonObject;
        MessageType: Enum "Message Type ori";
        RequestText: Text;
        Before: Text;
    begin
        // Microsoft also requires that QltyMgmt - Admin or SUPER is assigned to the user, and it reads the assignment, not the lowered permissions.
        // The test user has SUPER, so this test proves our own role check only. Microsoft's check is not tested here.
        // [GIVEN] A finished inspection with quantities
        CreateFinishedInspection(Inspection);
        MessageType := MessageType::"Quality.Inspection.Reopen";
        RequestText := IdRequest(Inspection.SystemId);
        Before := InspectionState(Inspection."No.");

        // [WHEN] The read role sends the valid request [THEN] It is refused and status and quantities are unchanged
        Response := InvokeAs(ReadRoleTok, MessageType, RequestText, LanguageId);
        AssertRefused(Response, RefusalFragment, Inspection."No.");
        Assert.AreEqual(Before, InspectionState(Inspection."No."), 'The refusal must not change the inspection.');
        Inspection.Get(Inspection."No.", 0);
        Assert.AreEqual(Inspection.Status::Finished, Inspection.Status, 'The refusal must leave the inspection finished.');

        // [WHEN] The full role sends the same request [THEN] The inspection is open and keeps its quantities
        Response := InvokeAs(FullRoleTok, MessageType, RequestText, LanguageId);
        AssertSucceeded(Response);
        Inspection.Get(Inspection."No.", 0);
        Assert.AreEqual(Inspection.Status::Open, Inspection.Status, 'The full role must open the inspection.');
        Assert.AreEqual(4, Inspection."Pass Quantity", 'The pass quantity must be kept.');
        Assert.AreEqual(1, Inspection."Fail Quantity", 'The fail quantity must be kept.');
        DeleteInspection(Inspection."No.");
    end;

    local procedure VerifyTemplateCopy(LanguageId: Integer; RefusalFragment: Text)
    var
        TargetTemplate: Record "Qlty. Inspection Template Hdr.";
        TargetLine: Record "Qlty. Inspection Template Line";
        Condition: Record "Qlty. I. Result Condit. Conf.";
        Response: JsonObject;
        Request: JsonObject;
        MessageType: Enum "Message Type ori";
        SourceCode: Code[20];
        TargetCode: Code[20];
        RequestText: Text;
        Before: Text;
    begin
        // [GIVEN] A source template with a line and a result condition, and a target code that does not exist
        LowerPermissions.SetOutsideO365Scope();
        SourceCode := NewCode('Q86S');
        TargetCode := NewCode('Q86T');
        CreateTemplate(SourceCode);
        PrepareFoundation();
        MessageType := MessageType::"Quality.Template.Copy";
        Request.Add('sourceTemplateCode', SourceCode);
        Request.Add('targetTemplateCode', TargetCode);
        Request.Add('expectedCount', 1);
        RequestText := Serialize(Request);
        Before := TemplateState(SourceCode, TargetCode);

        // [WHEN] The read role sends the valid request [THEN] It is refused and no target template, line or condition exists
        Response := InvokeAs(ReadRoleTok, MessageType, RequestText, LanguageId);
        AssertRefused(Response, RefusalFragment, SourceCode);
        Assert.AreEqual(Before, TemplateState(SourceCode, TargetCode), 'The refusal must not change the source or create the target.');
        Assert.IsFalse(TargetTemplate.Get(TargetCode), 'The refusal must not create the target template.');

        // [WHEN] The full role sends the same request [THEN] The target exists with its line and condition
        Response := InvokeAs(FullRoleTok, MessageType, RequestText, LanguageId);
        AssertSucceeded(Response);
        Assert.IsTrue(TargetTemplate.Get(TargetCode), 'The full role must create the target template.');
        TargetLine.SetRange("Template Code", TargetCode);
        Assert.AreEqual(1, TargetLine.Count(), 'The target must have the source line.');
        Condition.SetRange("Condition Type", Condition."Condition Type"::Template);
        Condition.SetRange("Target Code", TargetCode);
        Assert.AreEqual(1, Condition.Count(), 'The target must have the source condition.');
        DeleteTemplate(SourceCode);
        DeleteTemplate(TargetCode);
    end;

    local procedure VerifyEnsureDefaults(LanguageId: Integer; RefusalFragment: Text)
    var
        SourceConfig: Record "Qlty. Inspect. Source Config.";
        FieldConfig: Record "Qlty. Inspect. Src. Fld. Conf.";
        AutoConfigure: Codeunit "Qlty. Auto Configure";
        Response: JsonObject;
        MessageType: Enum "Message Type ori";
        Before: Text;
    begin
        // [GIVEN] Complete defaults without one shipped source configuration and its mapping lines
        LowerPermissions.SetOutsideO365Scope();
        AutoConfigure.EnsureBasicSetupExists(false);
        SourceConfig.Get(ShippedConfigTok);
        SourceConfig.Delete(false);
        FieldConfig.SetRange(Code, ShippedConfigTok);
        FieldConfig.DeleteAll(false);
        PrepareFoundation();
        MessageType := MessageType::"Quality.Setup.EnsureDefaults";
        Before := DefaultsState();

        // [WHEN] The read role sends the valid request [THEN] It is refused and the configuration is still missing
        Response := InvokeAs(ReadRoleTok, MessageType, '{"expectedCount":1}', LanguageId);
        AssertRefused(Response, RefusalFragment, ShippedConfigTok);
        Assert.AreEqual(Before, DefaultsState(), 'The refusal must not change any default setup record.');
        Assert.IsFalse(SourceConfig.Get(ShippedConfigTok), 'The refusal must not create the configuration.');

        // [WHEN] The full role sends the same request [THEN] The configuration and its mapping lines exist
        Response := InvokeAs(FullRoleTok, MessageType, '{"expectedCount":1}', LanguageId);
        AssertSucceeded(Response);
        Assert.IsTrue(SourceConfig.Get(ShippedConfigTok), 'The full role must create the configuration.');
        Assert.IsFalse(FieldConfig.IsEmpty(), 'The full role must create the mapping lines.');
    end;

    local procedure AssertRefused(Response: JsonObject; RefusalFragment: Text; HiddenValue: Text)
    var
        ResponseText: Text;
    begin
        ResponseText := Serialize(Response);
        Assert.AreEqual('Error', Response.GetText('status'), ResponseText);
        Assert.AreEqual('PermissionDenied', Response.GetText('code'), ResponseText);
        Assert.AreEqual(FullRoleTok, Response.GetText('expected'), ResponseText);
        Assert.IsTrue(ResponseText.Contains(RefusalFragment), 'The refusal must be in the requested language: ' + ResponseText);
        Assert.IsFalse(Response.Contains('result'), 'A refusal must not return a result: ' + ResponseText);
        Assert.IsFalse(Response.Contains('created'), 'A refusal must not list created items: ' + ResponseText);
        Assert.IsFalse(Response.Contains('existing'), 'A refusal must not list existing items: ' + ResponseText);
        Assert.IsFalse(ResponseText.Contains(HiddenValue), 'A refusal must not show data: ' + ResponseText);
    end;

    local procedure AssertSucceeded(Response: JsonObject)
    begin
        Assert.AreEqual('Success', Response.GetText('status'), 'The full role must be accepted: ' + Serialize(Response));
    end;

    /// <summary>Sends the request as a caller with the base roles and one app role.</summary>
    local procedure InvokeAs(AppRoleId: Code[20]; MessageType: Enum "Message Type ori"; RequestText: Text; LanguageId: Integer) Response: JsonObject
    var
        Inspection: Record "Qlty. Inspection Header";
        InspTemplate: Record "Qlty. Inspection Template Hdr.";
        SourceConfig: Record "Qlty. Inspect. Source Config.";
        Dispatcher: Codeunit "Dispatcher ori";
        RequestContent: BigText;
        ResponseContent: BigText;
        ResponseContentType: Text[100];
        ResponseText: Text;
        EmptyTaskId: Guid;
        MessageId: Guid;
        ResponseTime: Duration;
        HasMicrosoftRights: Boolean;
    begin
        RequestContent.AddText(RequestText);
        LowerPermissions.SetExactPermissionSet('BIFROST API ori');
        LowerPermissions.AddPermissionSet('D365 BUS FULL ACCESS');
        LowerPermissions.AddPermissionSet(AppRoleId);
        HasMicrosoftRights := Inspection.WritePermission() and InspTemplate.WritePermission() and SourceConfig.WritePermission();
        Dispatcher.EnqueueAndProcess(MessageType, Enum::"Message Version ori"::"1.0", '', 'issue86-tests', 'application/json', RequestContent, EmptyTaskId, LanguageId, MessageId, ResponseContent, ResponseContentType, ResponseTime);
        LowerPermissions.SetOutsideO365Scope();
        Assert.IsTrue(HasMicrosoftRights, 'Both callers must have the Microsoft write permissions, so that only the app role differs.');
        ResponseContent.GetSubText(ResponseText, 1);
        Response.ReadFrom(ResponseText);
    end;

    local procedure PrepareFoundation()
    var
        BifrostSetup: Record "Setup ori";
    begin
        BifrostSetup.InsertIfNotExists();
        Commit(); // Required before the dispatcher starts a caught native codeunit transaction.
    end;

    local procedure CreateFinishedInspection(var Inspection: Record "Qlty. Inspection Header")
    var
        QualitySetup: Record "Qlty. Management Setup";
    begin
        LowerPermissions.SetOutsideO365Scope();
        if not QualitySetup.Get() then
            QualitySetup.Insert(false);
        Inspection.Init();
        Inspection."No." := NewCode('Q86I');
        Inspection."Re-inspection No." := 0;
        CreateTemplate(Inspection."No.");
        Inspection."Template Code" := Inspection."No.";
        Inspection.Status := Inspection.Status::Finished;
        Inspection."Most Recent Re-inspection" := true;
        Inspection."Pass Quantity" := 4;
        Inspection."Fail Quantity" := 1;
        Inspection.Insert(false);
        PrepareFoundation();
    end;

    /// <summary>Creates a template with one text test line and one result condition; the test has the template's code.</summary>
    local procedure CreateTemplate(TemplateCode: Code[20])
    var
        InspTemplate: Record "Qlty. Inspection Template Hdr.";
        InspTemplateLine: Record "Qlty. Inspection Template Line";
        QualityTest: Record "Qlty. Test";
        Condition: Record "Qlty. I. Result Condit. Conf.";
    begin
        QualityTest.Code := TemplateCode;
        QualityTest."Test Value Type" := QualityTest."Test Value Type"::"Value Type Text";
        QualityTest.Insert(false);
        InspTemplate.Code := TemplateCode;
        InspTemplate.Description := 'Issue 86 template';
        InspTemplate.Insert(false);
        InspTemplateLine."Template Code" := TemplateCode;
        InspTemplateLine."Line No." := 10000;
        InspTemplateLine."Test Code" := QualityTest.Code;
        InspTemplateLine.Insert(false);
        Condition."Condition Type" := Condition."Condition Type"::Template;
        Condition."Target Code" := TemplateCode;
        Condition."Target Line No." := InspTemplateLine."Line No.";
        Condition."Test Code" := QualityTest.Code;
        Condition."Result Code" := 'PASS';
        Condition.Condition := 'OK';
        Condition.Insert(false);
    end;

    local procedure DeleteInspection(InspectionNo: Code[20])
    var
        Inspection: Record "Qlty. Inspection Header";
        Line: Record "Qlty. Inspection Line";
        Condition: Record "Qlty. I. Result Condit. Conf.";
    begin
        Condition.SetRange("Target Code", InspectionNo);
        Condition.DeleteAll(false);
        Line.SetRange("Inspection No.", InspectionNo);
        Line.DeleteAll(false);
        Inspection.SetRange("No.", InspectionNo);
        Inspection.DeleteAll(false);
        DeleteTemplate(InspectionNo);
    end;

    local procedure DeleteTemplate(TemplateCode: Code[20])
    var
        InspTemplate: Record "Qlty. Inspection Template Hdr.";
        InspTemplateLine: Record "Qlty. Inspection Template Line";
        QualityTest: Record "Qlty. Test";
        Condition: Record "Qlty. I. Result Condit. Conf.";
    begin
        Condition.SetRange("Target Code", TemplateCode);
        Condition.DeleteAll(false);
        InspTemplateLine.SetRange("Template Code", TemplateCode);
        InspTemplateLine.DeleteAll(false);
        InspTemplate.SetRange(Code, TemplateCode);
        InspTemplate.DeleteAll(false);
        QualityTest.SetRange(Code, TemplateCode);
        QualityTest.DeleteAll(false);
        Commit();
    end;

    local procedure InspectionState(InspectionNo: Code[20]): Text
    var
        Inspection: Record "Qlty. Inspection Header";
        Line: Record "Qlty. Inspection Line";
    begin
        Inspection.SetRange("No.", InspectionNo);
        Line.SetRange("Inspection No.", InspectionNo);
        exit(TableState(Inspection) + TableState(Line));
    end;

    local procedure TemplateState(SourceCode: Code[20]; TargetCode: Code[20]): Text
    var
        InspTemplate: Record "Qlty. Inspection Template Hdr.";
        InspTemplateLine: Record "Qlty. Inspection Template Line";
        Condition: Record "Qlty. I. Result Condit. Conf.";
    begin
        InspTemplate.SetFilter(Code, '%1|%2', SourceCode, TargetCode);
        InspTemplateLine.SetFilter("Template Code", '%1|%2', SourceCode, TargetCode);
        Condition.SetFilter("Target Code", '%1|%2', SourceCode, TargetCode);
        exit(TableState(InspTemplate) + TableState(InspTemplateLine) + TableState(Condition));
    end;

    local procedure DefaultsState(): Text
    var
        QualitySetup: Record "Qlty. Management Setup";
        NoSeries: Record "No. Series";
        NoSeriesLine: Record "No. Series Line";
        InspectionResult: Record "Qlty. Inspection Result";
        SourceConfig: Record "Qlty. Inspect. Source Config.";
        FieldConfig: Record "Qlty. Inspect. Src. Fld. Conf.";
    begin
        exit(TableState(QualitySetup) + TableState(NoSeries) + TableState(NoSeriesLine) + TableState(InspectionResult) + TableState(SourceConfig) + TableState(FieldConfig));
    end;

    /// <summary>Returns the row count and every stored field value, system fields included, of the filtered rows.</summary>
    local procedure TableState(FilteredRecord: Variant): Text
    var
        RecRef: RecordRef;
        State: TextBuilder;
        FieldIndex: Integer;
    begin
        RecRef.GetTable(FilteredRecord);
        State.AppendLine(RecRef.Name + ' ' + Format(RecRef.Count(), 0, 9));
        if RecRef.FindSet() then
            repeat
                for FieldIndex := 1 to RecRef.FieldCount() do
                    if RecRef.FieldIndex(FieldIndex).Class = FieldClass::Normal then
                        State.Append(Format(RecRef.FieldIndex(FieldIndex).Value(), 0, 9) + '|');
                State.Append(Format(RecRef.Field(RecRef.SystemModifiedAtNo()).Value(), 0, 9));
                State.AppendLine();
            until RecRef.Next() = 0;
        exit(State.ToText());
    end;

    local procedure NewCode(Prefix: Text): Code[20]
    begin
        exit(CopyStr(Prefix + CopyStr(DelChr(Format(CreateGuid(), 0, 4), '=', '-{}'), 1, 12), 1, 20));
    end;

    local procedure IdRequest(InspectionId: Guid): Text
    var
        Request: JsonObject;
    begin
        Request.Add('inspectionSystemId', Format(InspectionId, 0, 4));
        exit(Serialize(Request));
    end;

    local procedure Serialize(Value: JsonObject) Result: Text
    begin
        Value.WriteTo(Result);
    end;
}
