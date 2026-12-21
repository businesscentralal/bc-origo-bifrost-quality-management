namespace Origo.Bifrost.QualityManagement.Test;

using Microsoft.QualityManagement.Configuration.SourceConfiguration;

/// <summary>Issue 21: injects a failure after Microsoft inserted the setup record, results and most shipped configurations.</summary>
codeunit 97299 "Quality Defaults Fault ori"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"Qlty. Inspect. Source Config.", OnAfterInsertEvent, '', false, false)]
    local procedure FailOnLastShippedConfig(var Rec: Record "Qlty. Inspect. Source Config."; RunTrigger: Boolean)
    begin
        if Rec.IsTemporary() then
            exit;
        if Rec.Code = 'ITEMLDGROPENINSPECT' then
            Error('Injected late failure after the shipped configurations were inserted.');
    end;
}
