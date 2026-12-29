namespace Origo.Bifrost.QualityManagement;

using Microsoft.QualityManagement.Document;
using Origo.Bifrost;

/// <summary>
/// Gives an uncoded Business Central refusal a code, a parameter and a next step. Business Central refuses first and
/// its transaction is rolled back; the handler then reads the known condition and rewrites the finished response.
/// The Business Central text stays in "error". Typed and retryable refusals are never changed.
/// Bound by Quality.Inspection.Create outside the isolated transaction to see whether an inspection was ever started.
/// </summary>
codeunit 10035324 "Quality Native Refusal ori"
{
    Access = Internal;
    EventSubscriberInstance = Manual;
    InherentEntitlements = X;
    InherentPermissions = X;

    var
        InspectionRequested: Boolean;
        HeaderInsertStarted: Boolean;
        GeneralNextStepLbl: Label 'Correct the Business Central condition named in error, then send the request again. Nothing was changed.', Comment = 'is-IS=Leiðréttu Business Central skilyrðið sem er nefnt í error og sendu beiðnina aftur. Engu var breytt.';

    /// <summary>True when the response is the uncoded Business Central refusal.</summary>
    procedure IsUncoded(var Argument: Record "Message Argument ori"): Boolean
    var
        Token: JsonToken;
    begin
        if not Argument.GetResponseJson().Get('code', Token) then
            exit(false);
        exit(Token.AsValue().AsText() = CodeName("Bifrost Error Code ori"::BusinessCentralError));
    end;

    /// <summary>Replaces the code of the refusal and names the parameter. The error text is not touched.</summary>
    procedure Reclassify(var Argument: Record "Message Argument ori"; ErrorCode: Enum "Bifrost Error Code ori"; Parameter: Text; Received: Text; Expected: Text; NextStep: Text)
    var
        Response: JsonObject;
        Result: JsonObject;
        Token: JsonToken;
        PropertyKey: Text;
    begin
        Response := Argument.GetResponseJson();
        Result.Add('status', 'Error');
        Result.Add('code', CodeName(ErrorCode));
        if Response.Get('error', Token) then
            Result.Add('error', Token.AsValue().AsText());
        Result.Add('parameter', Parameter);
        if Received <> '' then
            Result.Add('received', CopyStr(Received, 1, 250));
        Result.Add('expected', Expected);
        Result.Add('nextStep', NextStep);
        foreach PropertyKey in Response.Keys() do
            if not (PropertyKey in ['status', 'code', 'error', 'parameter', 'received', 'expected', 'nextStep']) then begin
                Response.Get(PropertyKey, Token);
                Result.Add(PropertyKey, Token);
            end;
        Argument.SetResponseJson(Result);
    end;

    /// <summary>Keeps BusinessCentralError and adds a general next step where there is none.</summary>
    procedure AddGeneralNextStep(var Argument: Record "Message Argument ori")
    var
        Response: JsonObject;
    begin
        Response := Argument.GetResponseJson();
        if Response.Contains('nextStep') then
            exit;
        Response.Add('nextStep', GeneralNextStepLbl);
        Argument.SetResponseJson(Response);
    end;

    /// <summary>True when Business Central looked for a template or rule and never started an inspection.</summary>
    procedure NoInspectionStarted(): Boolean
    begin
        exit(InspectionRequested and not HeaderInsertStarted);
    end;

    local procedure CodeName(ErrorCode: Enum "Bifrost Error Code ori") Name: Text
    begin
        ErrorCode.Names().Get(ErrorCode.Ordinals().IndexOf(ErrorCode.AsInteger()), Name);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Qlty. Inspection - Create", 'OnBeforeCreateInspection', '', false, false)]
    local procedure NoteInspectionRequested()
    begin
        InspectionRequested := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Qlty. Inspection Header", OnBeforeInsertEvent, '', false, false)]
    local procedure NoteHeaderInsert()
    begin
        HeaderInsertStarted := true;
    end;
}
