namespace Origo.Bifrost.QualityManagement.Test;

using Origo.Bifrost;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>
/// Issue 85: every entry in the errors chapter of every Quality message type carries a code that exists.
/// Foundation refuses an unknown code but accepts an entry without one, so this app checks its own types.
/// The types are read from the enum, so a new Quality type is covered without a change here.
/// </summary>
codeunit 97219 "Quality Error Codes Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        TypePrefixTok: Label 'Quality.', Locked = true;

    /// <summary>The published contract of each type, read by a caller with the read role.</summary>
    [Test]
    procedure Scenario_Issue85_AC03_PublishedErrorsHaveCodes()
    var
        ContractMgt: Codeunit "Msg Contract Mgt ori";
        Contract: JsonObject;
        Problems: TextBuilder;
        TypeName: Text;
        TypeNames: List of [Text];
    begin
        // Issue #85, AC3 | Time: no date-dependent inputs | Risk: read-only, permissions restored
        TypeNames := QualityTypeNames();
        LowerPermissions.SetExactPermissionSet('BIFROST API ori');
        LowerPermissions.AddPermissionSet('BIFROST QM Read ori');
        foreach TypeName in TypeNames do begin
            Clear(Contract);
            if ContractMgt.GetContract(TypeByName(TypeName), Contract) and Contract.Contains('errors') then
                CheckErrors(TypeName, Contract.GetArray('errors'), Problems)
            else
                Problems.AppendLine(TypeName + ': no errors chapter');
        end;
        LowerPermissions.SetOutsideO365Scope();
        AssertAllCoded(TypeNames, Problems);
    end;

    /// <summary>The errors chapter each type writes itself in an English session.</summary>
    [Test]
    procedure Scenario_Issue85_AC03_OwnErrorsHaveCodesEnglish()
    begin
        // Issue #85, AC3 | Time: no date-dependent inputs | Risk: session language restored
        VerifyOwnErrors(1033);
    end;

    /// <summary>The errors chapter each type writes itself in an Icelandic session.</summary>
    [Test]
    procedure Scenario_Issue85_AC03_OwnErrorsHaveCodesIcelandic()
    begin
        // Issue #85, AC3 | Time: no date-dependent inputs | Risk: session language restored
        VerifyOwnErrors(1039);
    end;

    /// <summary>The check itself reports an empty chapter and a missing, empty, non-text or unknown code.</summary>
    [Test]
    procedure Scenario_Issue85_AC03_CheckRefusesUncodedEntries()
    begin
        // Issue #85, AC3 | Time: no date-dependent inputs | Risk: none
        Assert.AreNotEqual('', ProblemsIn('[]'), 'An empty chapter must be reported.');
        Assert.AreNotEqual('', ProblemsIn('[{"error":"Business Central refusal","when":"x","fix":"y"}]'), 'An entry without a code must be reported.');
        Assert.AreNotEqual('', ProblemsIn('[{"code":"","when":"x","fix":"y"}]'), 'An empty code must be reported.');
        Assert.AreNotEqual('', ProblemsIn('[{"code":1,"when":"x","fix":"y"}]'), 'A code that is not text must be reported.');
        Assert.AreNotEqual('', ProblemsIn('[{"code":"NoSuchCode85","when":"x","fix":"y"}]'), 'An unknown code must be reported.');
        Assert.AreEqual('', ProblemsIn('[{"code":"BusinessCentralError","when":"x","fix":"y"}]'), 'A known code must be accepted.');
    end;

    local procedure VerifyOwnErrors(LanguageId: Integer)
    var
        TypeContract: Interface "Msg Contract ori";
        Errors: JsonArray;
        Problems: TextBuilder;
        PreviousLanguage: Integer;
        TypeName: Text;
        TypeNames: List of [Text];
    begin
        TypeNames := QualityTypeNames();
        PreviousLanguage := GlobalLanguage();
        GlobalLanguage(LanguageId);
        foreach TypeName in TypeNames do begin
            Clear(Errors);
            TypeContract := TypeByName(TypeName);
            if TypeContract.GetErrors(Errors) then
                CheckErrors(TypeName, Errors, Problems)
            else
                Problems.AppendLine(TypeName + ': no errors chapter');
        end;
        GlobalLanguage(PreviousLanguage);
        AssertAllCoded(TypeNames, Problems);
    end;

    local procedure AssertAllCoded(TypeNames: List of [Text]; var Problems: TextBuilder)
    begin
        Assert.IsTrue(TypeNames.Count() >= 17, 'At least the 17 types of 29.0.2 must be found; found ' + Format(TypeNames.Count(), 0, 9) + '.');
        Assert.AreEqual('', Problems.ToText(), 'Every errors entry needs a known code.');
    end;

    local procedure QualityTypeNames() TypeNames: List of [Text]
    var
        TypeName: Text;
    begin
        foreach TypeName in Enum::"Message Type ori".Names() do
            if TypeName.StartsWith(TypePrefixTok) then
                TypeNames.Add(TypeName);
    end;

    local procedure TypeByName(TypeName: Text): Enum "Message Type ori"
    begin
        exit(Enum::"Message Type ori".FromInteger(Enum::"Message Type ori".Ordinals().Get(Enum::"Message Type ori".Names().IndexOf(TypeName))));
    end;

    local procedure ProblemsIn(ErrorsText: Text): Text
    var
        Errors: JsonArray;
        Problems: TextBuilder;
    begin
        Errors.ReadFrom(ErrorsText);
        CheckErrors('Check', Errors, Problems);
        exit(Problems.ToText());
    end;

    local procedure CheckErrors(TypeName: Text; Errors: JsonArray; var Problems: TextBuilder)
    var
        EntryToken: JsonToken;
        EntryNo: Integer;
    begin
        if Errors.Count() = 0 then
            Problems.AppendLine(TypeName + ': empty errors chapter');
        foreach EntryToken in Errors do begin
            EntryNo += 1;
            if not HasKnownCode(EntryToken) then
                Problems.AppendLine(TypeName + ', entry ' + Format(EntryNo, 0, 9));
        end;
    end;

    local procedure HasKnownCode(EntryToken: JsonToken): Boolean
    var
        CodeToken: JsonToken;
        CodeText: Text;
    begin
        if not EntryToken.IsObject() then
            exit(false);
        if not EntryToken.AsObject().Get('code', CodeToken) then
            exit(false);
        if not CodeToken.IsValue() then
            exit(false);
        if CodeToken.AsValue().IsNull() then
            exit(false);
        // AsText() also turns a number into text, so the JSON text must start with a quote.
        CodeToken.WriteTo(CodeText);
        if not CodeText.StartsWith('"') then
            exit(false);
        CodeText := CodeToken.AsValue().AsText();
        exit((CodeText <> '') and Enum::"Bifrost Error Code ori".Names().Contains(CodeText));
    end;
}
