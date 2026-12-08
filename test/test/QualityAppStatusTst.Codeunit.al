namespace Origo.Bifrost.QualityManagement.Test;

using Microsoft.QualityManagement.Configuration.GenerationRule;
using Microsoft.QualityManagement.Configuration.Template;
using Microsoft.QualityManagement.Setup;
using Origo.Bifrost;
using System.TestLibraries.Utilities;

/// <summary>Issue 57: Quality Management reports its own setup state to Help.Apps.Get through OnGetAppStatus.</summary>
codeunit 97296 "Quality App Status Tst ori"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        AppNameTok: Label 'Bifrost Quality Management', Locked = true;
        FoundationNameTok: Label 'Bifrost Foundation', Locked = true;
        TemplateCodeTok: Label 'APPST57', Locked = true;

    [Test]
    procedure Scenario_AC06_NotSetUp_ReportsNotReadyWithNextStep()
    var
        Entry: JsonObject;
    begin
        // [GIVEN] no Quality Management setup record and no template
        Initialize(false, false, false);
        // [WHEN] Help.Apps.Get reads this app
        Entry := ResultOf(Dispatch(AppNameTok, 1033));
        // [THEN] the app answered, is not ready and names the setup page as next step
        Assert.AreEqual('app', TextOf(Entry, 'statusSource'), 'The app answers for itself.');
        Assert.IsFalse(BoolOf(Entry, 'ready'), 'No setup means not ready.');
        Assert.AreNotEqual('', TextOf(Entry, 'nextStep'), 'A next step is given.');
        Assert.AreNotEqual('', TextOf(Entry, 'nextPageUrl'), 'The setup page is linked.');
    end;

    [Test]
    procedure Scenario_AC06_SetupWithoutTemplate_NextStepIsTemplate()
    var
        Entry: JsonObject;
    begin
        // [GIVEN] a setup record but no inspection template
        Initialize(true, false, false);
        // [WHEN] / [THEN] not ready, the template is the next step
        Entry := ResultOf(Dispatch(AppNameTok, 1033));
        Assert.IsFalse(BoolOf(Entry, 'ready'), 'No template means not ready.');
        Assert.IsTrue(TextOf(Entry, 'nextStep').Contains('template'), 'The next step names the template.');
    end;

    [Test]
    procedure Scenario_AC06_FullySetUp_IsReadyWithReadType()
    var
        Entry: JsonObject;
    begin
        // [GIVEN] a setup record and a template
        Initialize(true, true, false);
        // [WHEN] / [THEN] ready, next message type is the read type
        Entry := ResultOf(Dispatch(AppNameTok, 1033));
        Assert.AreEqual('app', TextOf(Entry, 'statusSource'), 'The app answers for itself.');
        Assert.IsTrue(BoolOf(Entry, 'ready'), 'Setup and template mean ready.');
        Assert.AreEqual('Quality.Inspection.FindForRecord', TextOf(Entry, 'nextMessageType'), 'A read type is suggested.');
    end;

    [Test]
    procedure Scenario_AC06_Detail_ReturnsStepsAndNotes_1033()
    var
        Entry: JsonObject;
    begin
        // [GIVEN] setup and template, no generation rule
        Initialize(true, true, false);
        // [WHEN] the detail is read
        Entry := ResultOf(Dispatch(AppNameTok, 1033));
        // [THEN] three steps in order with completed from data, and a note
        Assert.AreEqual(3, ArrayCount(Entry, 'setupSteps'), 'Three setup steps.');
        Assert.AreEqual('SETUP', StepText(Entry, 0, 'code'), 'Step 1.');
        Assert.AreEqual('TEMPLATE', StepText(Entry, 1, 'code'), 'Step 2.');
        Assert.AreEqual('RULE', StepText(Entry, 2, 'code'), 'Step 3.');
        Assert.IsTrue(StepDone(Entry, 0), 'Setup done.');
        Assert.IsTrue(StepDone(Entry, 1), 'Template done.');
        Assert.IsFalse(StepDone(Entry, 2), 'No rule yet.');
        Assert.AreEqual('Quality.Template.Copy', StepText(Entry, 1, 'messageType'), 'Template step names a registered type.');
        Assert.AreEqual(1, ArrayCount(Entry, 'notes'), 'One note.');
    end;

    [Test]
    procedure Scenario_AC06_Detail_RuleCompleted_1039()
    var
        Entry: JsonObject;
    begin
        // [GIVEN] setup, template and a generation rule
        Initialize(true, true, true);
        // [WHEN] the detail is read in Icelandic
        Entry := ResultOf(Dispatch(AppNameTok, 1039));
        // [THEN] the rule step is completed and the texts are Icelandic
        Assert.IsTrue(StepDone(Entry, 2), 'Rule done.');
        Assert.AreEqual('Uppsetning gæðastjórnunar', StepText(Entry, 0, 'name'), 'Icelandic step name.');
    end;

    [Test]
    procedure Scenario_AC06_NotSetUp_1039()
    var
        Entry: JsonObject;
    begin
        // [GIVEN] nothing set up, [WHEN] read in Icelandic
        Initialize(false, false, false);
        Entry := ResultOf(Dispatch(AppNameTok, 1039));
        // [THEN] Icelandic next step
        Assert.IsTrue(TextOf(Entry, 'nextStep').Contains('uppsetningu'), 'Icelandic next step.');
        Assert.IsFalse(StepDone(Entry, 0), 'Setup step open.');
    end;

    [Test]
    procedure Scenario_AC06_OtherAppIsIgnored()
    var
        Entry: JsonObject;
    begin
        // [GIVEN] nothing set up for Quality Management
        Initialize(false, false, false);
        // [WHEN] Foundation's own entry is read
        Entry := ResultOf(Dispatch(FoundationNameTok, 1033));
        // [THEN] this app's answer does not reach it
        Assert.IsFalse(TextOf(Entry, 'nextStep').Contains('Quality Management'), 'Another app is not answered.');
        Assert.IsFalse(Entry.Contains('setupSteps'), 'No Quality step on Foundation.');
    end;

    local procedure Initialize(WithSetup: Boolean; WithTemplate: Boolean; WithRule: Boolean)
    var
        Setup: Record "Qlty. Management Setup";
        InspectionTemplate: Record "Qlty. Inspection Template Hdr.";
        GenRule: Record "Qlty. Inspection Gen. Rule";
    begin
        GlobalLanguage(1033);
        Setup.DeleteAll();
        InspectionTemplate.DeleteAll();
        GenRule.DeleteAll();
        if WithSetup then begin
            Setup.Init();
            Setup.Insert();
        end;
        if WithTemplate then begin
            InspectionTemplate.Init();
            InspectionTemplate.Code := TemplateCodeTok;
            InspectionTemplate.Insert();
        end;
        if WithRule then begin
            GenRule.Init();
            GenRule."Entry No." := 0;
            GenRule."Template Code" := TemplateCodeTok;
            GenRule.Insert();
        end;
    end;

    local procedure Dispatch(Subject: Text; LanguageId: Integer) Response: JsonObject
    var
        Dispatcher: Codeunit "Dispatcher ori";
        RequestContent: BigText;
        ResponseContent: BigText;
        ResponseContentType: Text[100];
        ResponseText: Text;
        TaskId: Guid;
        MessageId: Guid;
        ResponseTime: Duration;
    begin
        Dispatcher.EnqueueAndProcess(Enum::"Message Type ori"::"Help.Apps.Get", Enum::"Message Version ori"::"1.0", CopyStr(Subject, 1, 250), 'issue57-tests', 'application/json', RequestContent, TaskId, LanguageId, MessageId, ResponseContent, ResponseContentType, ResponseTime);
        ResponseContent.GetSubText(ResponseText, 1);
        Response.ReadFrom(ResponseText);
    end;

    local procedure ResultOf(Response: JsonObject): JsonObject
    var
        Token: JsonToken;
    begin
        if not Response.Get('result', Token) then
            Error(Format(Response));
        exit(Token.AsObject());
    end;

    local procedure StepObject(Entry: JsonObject; Index: Integer): JsonObject
    var
        Token: JsonToken;
        Steps: JsonToken;
    begin
        Entry.Get('setupSteps', Steps);
        Steps.AsArray().Get(Index, Token);
        exit(Token.AsObject());
    end;

    local procedure StepText(Entry: JsonObject; Index: Integer; Name: Text): Text
    begin
        exit(TextOf(StepObject(Entry, Index), Name));
    end;

    local procedure StepDone(Entry: JsonObject; Index: Integer): Boolean
    begin
        exit(BoolOf(StepObject(Entry, Index), 'completed'));
    end;

    local procedure ArrayCount(Entry: JsonObject; Name: Text): Integer
    var
        Token: JsonToken;
    begin
        if Entry.Get(Name, Token) then
            exit(Token.AsArray().Count());
    end;

    local procedure TextOf(Object: JsonObject; Name: Text): Text
    var
        Token: JsonToken;
    begin
        if Object.Get(Name, Token) then
            exit(Token.AsValue().AsText());
    end;

    local procedure BoolOf(Object: JsonObject; Name: Text): Boolean
    var
        Token: JsonToken;
    begin
        if Object.Get(Name, Token) then
            exit(Token.AsValue().AsBoolean());
    end;
}
