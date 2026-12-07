namespace Origo.Bifrost.QualityManagement;

using Microsoft.QualityManagement.Configuration.GenerationRule;
using Microsoft.QualityManagement.Configuration.Template;
using Microsoft.QualityManagement.Setup;
using Origo.Bifrost;

/// <summary>
/// Answers Foundation's Help.Apps.Get status event for this app only. The minimum setup is Microsoft's
/// Quality Management Setup record and at least one inspection template; generation rules are optional.
/// Read-only, one IsEmpty or Get per step, no writes, no external calls.
/// </summary>
codeunit 10035333 "Quality App Status ori"
{
    Access = Internal;
    InherentPermissions = X;
    InherentEntitlements = X;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Help Apps Events ori", OnGetAppStatus, '', false, false)]
    local procedure OnGetAppStatus(AppId: Guid; Detail: Boolean; var AppStatus: Codeunit "Help App Status ori")
    var
        Setup: Record "Qlty. Management Setup";
        InspectionTemplate: Record "Qlty. Inspection Template Hdr.";
        GenRule: Record "Qlty. Inspection Gen. Rule";
        Info: ModuleInfo;
        HasSetup: Boolean;
        HasTemplate: Boolean;
        HasRule: Boolean;
        SetupLbl: Label 'Quality Management setup', Comment = 'is-IS=Uppsetning gæðastjórnunar';
        TemplateLbl: Label 'Inspection template', Comment = 'is-IS=Skoðunarsniðmát';
        RuleLbl: Label 'Inspection generation rule', Comment = 'is-IS=Skoðunarstofnreglur';
        OpenSetupLbl: Label 'Open Quality Management Setup and finish the setup guide.', Comment = 'is-IS=Opnaðu uppsetningu gæðastjórnunar og kláraðu uppsetningarleiðarvísinn.';
        OpenTemplateLbl: Label 'Create an inspection template, or copy one with Quality.Template.Copy.', Comment = 'is-IS=Stofnaðu skoðunarsniðmát eða afritaðu eitt með Quality.Template.Copy.';
        OpenRuleLbl: Label 'Optional: add a generation rule so inspections are created automatically.', Comment = 'is-IS=Valfrjálst: bættu við stofnreglu svo skoðanir stofnist sjálfkrafa.';
        FindNextLbl: Label 'Quality Management is ready. Find the inspections of a record with Quality.Inspection.FindForRecord.', Comment = 'is-IS=Gæðastjórnun er tilbúin. Finndu skoðanir færslu með Quality.Inspection.FindForRecord.';
        BatchNoteLbl: Label 'Disposition types such as negative adjustment and item tracking change use the journal batches named in Quality Management Setup.', Comment = 'is-IS=Ráðstöfunargerðir, svo sem neikvæð leiðrétting og breyting á rakningu, nota færslubókarbunka sem uppsetning gæðastjórnunar tilgreinir.';
    begin
        NavApp.GetCurrentModuleInfo(Info);
        if AppId <> Info.Id() then
            exit;
        if not (Setup.ReadPermission() and InspectionTemplate.ReadPermission()) then
            exit; // cannot read the setup: leave the Assisted Setup answer

        HasSetup := Setup.Get();
        InspectionTemplate.SetLoadFields(Code);
        HasTemplate := not InspectionTemplate.IsEmpty();
        AppStatus.SetReady(HasSetup and HasTemplate);

        if not HasSetup then
            AppStatus.SetNextStep(OpenSetupLbl, '', Page::"Qlty. Management Setup")
        else
            if not HasTemplate then
                AppStatus.SetNextStep(OpenTemplateLbl, '', Page::"Qlty. Inspection Template List")
            else
                AppStatus.SetNextStep(FindNextLbl, 'Quality.Inspection.FindForRecord', 0);

        if not Detail then
            exit;

        HasRule := GenRule.ReadPermission() and not GenRule.IsEmpty();
        AppStatus.AddStep('SETUP', SetupLbl, HasSetup);
        AppStatus.SetStepAction('SETUP', '', Page::"Qlty. Management Setup", OpenSetupLbl);
        AppStatus.AddStep('TEMPLATE', TemplateLbl, HasTemplate);
        AppStatus.SetStepAction('TEMPLATE', 'Quality.Template.Copy', Page::"Qlty. Inspection Template List", OpenTemplateLbl);
        AppStatus.AddStep('RULE', RuleLbl, HasRule);
        AppStatus.SetStepAction('RULE', '', Page::"Qlty. Inspection Gen. Rules", OpenRuleLbl);
        AppStatus.AddNote(BatchNoteLbl);
    end;
}
