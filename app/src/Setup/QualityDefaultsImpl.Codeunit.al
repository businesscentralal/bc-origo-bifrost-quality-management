namespace Origo.Bifrost.QualityManagement;

using Microsoft.Foundation.NoSeries;
using Microsoft.QualityManagement.Configuration;
using Microsoft.QualityManagement.Configuration.Result;
using Microsoft.QualityManagement.Configuration.SourceConfiguration;
using Microsoft.QualityManagement.Setup;
using Origo.Bifrost;

/// <summary>
/// Creates the missing default Quality Management setup of the current company through the public
/// Qlty. Auto Configure.EnsureBasicSetupExists. Detection is read-only; nothing is reset, overwritten or deleted.
/// </summary>
codeunit 10035287 "Quality Defaults Impl ori" implements "Msg Interface ori", "Msg Discovery ori", "Msg Contract ori"
{
    Access = Internal;
    TableNo = "Message Argument ori";

    trigger OnRun()
    begin
        PerformEnsure(Rec);
    end;

    var
        PreviewItems: List of [Text];
        ShippedMappings1Tok: Label 'ASMOUTPUTTOINSPECT=910:2>20405:55;910:20>20405:35;910:41>20405:11;910:10>20405:61;910:3>20405:6;910:12>20405:62|ITEMLDGROPENINSPECT=32:6>20405:55;32:2>20405:61;32:13>20405:11;32:5402>20405:62;32:6501>20405:66;32:6500>20405:65;32:6515>20405:67;32:7>20405:6;32:8>20405:35|ITEMLDGROUTINSPECT=32:91>20405:55;32:92>20405:56;32:2>20405:61;32:12>20405:11;32:5402>20405:62;32:6501>20405:66;32:6500>20405:65;32:6515>20405:67;32:7>20405:6;32:8>20405:35|PRODJNLTOINSPECT=83:91>20405:55;83:92>20405:56;83:5838>20405:58;83:3>20405:61;83:5413>20405:11;83:5402>20405:62;83:6501>20405:66;83:6500>20405:65;83:6515>20405:67;83:8>20405:6;83:9>20405:35|PRODLINETOITEMJNL=5406:2>83:91;5406:3>83:92;5406:11>83:3;5406:12>32:5402;5406:1>20405:53;5406:1>20405:90|PRODLINETOITEMLEDGER=5406:2>32:91;5406:3>32:92;5406:11>32:2;5406:12>32:5402;5406:1>20405:53;5406:1>20405:90|PRODLINETOROUTING=5406:1>5409:74;5406:2>5409:75;5406:61>5409:1;5406:63>5409:3;5406:11>20405:61;5406:81>20405:11;5406:12>20405:62;5406:3>20405:56;5406:20>20405:35|PURCHTOINSPECT=39:3>20405:55;39:4>20405:56;39:6>20405:61;39:5418>20405:11;39:5402>20405:62;39:7>20405:35;39:11>20405:6', Locked = true;
        ShippedMappings2Tok: Label 'ROUTINGLINETOITEMJNL=5409:75>83:91;5409:1>83:5882;5409:3>83:5883;5409:4>83:5838;5409:74>20405:53;5409:74>20405:90|ROUTINGTOINSPECT=5409:75>20405:55;5409:74>20405:53;5409:74>20405:90;5409:4>20405:58;5409:11>20405:6;5409:101>20405:35|SALESRETURNTOINSPECT=37:3>20405:55;37:4>20405:56;37:6>20405:61;37:5804>20405:11;37:5402>20405:62;37:11>20405:6;37:7>20405:35|SALESTOINSPECT=37:3>20405:55;37:4>20405:56;37:6>20405:61;37:5418>20405:11;37:5402>20405:62;37:11>20405:6;37:7>20405:35|TRACKINGSPEC=336:2>20405:61;336:4>20405:11;336:5401>20405:62;336:5400>20405:66;336:24>20405:65;336:6515>20405:67;336:3>20405:35|TRACKINGTOPROD=336:11>5406:1;336:12>5406:2;336:14>5406:3;336:2>20405:61;336:4>20405:11;336:5401>20405:62;336:5400>20405:66;336:24>20405:65;336:6515>20405:67;336:3>20405:35|TRACKINGTOPURCH=336:11>39:1;336:12>39:3;336:15>39:4;336:2>20405:61;336:4>20405:11;336:5401>20405:62;336:5400>20405:66;336:24>20405:65;336:6515>20405:67;336:3>20405:35|TRACKINGTOSALES=336:11>37:1;336:12>37:3;336:15>37:4;336:2>20405:61;336:4>20405:11;336:5401>20405:62;336:5400>20405:66;336:24>20405:65;336:6515>20405:67;336:3>20405:35', Locked = true;
        ShippedMappings3Tok: Label 'TRANSRECPTINSPECT=5741:1>20405:55;5741:2>20405:56;5741:3>20405:61;5741:20>20405:11;5741:30>20405:62;5741:37>20405:35;5741:13>20405:6|WHSEENTRYTOINSPECT=7312:50>20405:55;7312:22>20405:55;7312:9>20405:61;7312:10>20405:11;7312:5402>20405:62;7312:5>20405:35;7312:6501>20405:66;7312:6500>20405:65;7312:6515>20405:67;7312:8>20405:6|WHSEJNLTOINSPECT=7311:50>20405:55;7311:3>20405:56;7311:9>20405:61;7311:13>20405:11;7311:5402>20405:62;7311:5>20405:35;7311:6501>20405:66;7311:6500>20405:65;7311:6515>20405:67;7311:8>20405:6|WJNLTOPURCH=7311:21>39:1;7311:22>39:3;7311:23>39:4;7311:9>20405:61;7311:11>20405:11;7311:5402>20405:62;7311:6501>20405:66;7311:6500>20405:65;7311:6515>20405:67;7311:5>20405:35|WJNLTOSALES=7311:21>37:1;7311:22>37:3;7311:23>37:4;7311:9>20405:61;7311:11>20405:11;7311:5402>20405:62;7311:6501>20405:66;7311:6500>20405:65;7311:6515>20405:67;7311:5>20405:35|WRTOPURCH=7317:4>39:1;7317:6>39:3;7317:7>39:4|WRTOSALESRET=7317:4>37:1;7317:6>37:3;7317:7>37:4', Locked = true;
        ExpectedCountKeyTok: Label 'expectedCount', Locked = true;
        DefaultSeriesTok: Label 'QLTYDEFAULT', Locked = true;
        SetupKindTok: Label 'setup', Locked = true;
        SeriesKindTok: Label 'numberSeries', Locked = true;
        ResultKindTok: Label 'result', Locked = true;
        ConfigKindTok: Label 'sourceConfiguration', Locked = true;
        DefaultResultCodesTok: Label 'INPROGRESS,FAIL,PASS', Locked = true;
        // Pinned from microsoft/BCApps releases/29.0, Qlty. Auto Configure.GetShippedDefaultSourceConfigurationCodes (local). The drift-guard test fails when Microsoft changes the set.
        ShippedConfigCodesTok: Label 'TRACKINGSPEC,WHSEENTRYTOINSPECT,WHSEJNLTOINSPECT,TRACKINGTOSALES,WRTOPURCH,TRACKINGTOPROD,TRACKINGTOPURCH,WRTOSALESRET,WJNLTOPURCH,WJNLTOSALES,PURCHTOINSPECT,SALESTOINSPECT,SALESRETURNTOINSPECT,PRODJNLTOINSPECT,ITEMLDGROUTINSPECT,ROUTINGLINETOITEMJNL,PRODLINETOITEMJNL,PRODLINETOROUTING,TRANSRECPTINSPECT,PRODLINETOITEMLEDGER,ROUTINGTOINSPECT,ASMOUTPUTTOINSPECT,ITEMLDGROPENINSPECT', Locked = true;
        CountUnitTxt: Label 'One per missing item: the setup record, the QLTYDEFAULT number series (only when setup Quality Inspection Nos. is blank and the series is missing), each default result (3, only when no result exists) and each missing shipped source configuration. Re-added field-mapping lines and the assignment of an existing QLTYDEFAULT series are reported but not counted.', Locked = true;
        DescriptionLbl: Label 'Creates the missing default Quality Management setup in the current company: setup record, inspection number series, default results and shipped source configurations. Only creates missing items; never changes or deletes.', MaxLength = 250, Comment = 'is-IS=Stofnar sjálfgefna uppsetningu gæðastjórnunar sem vantar í núverandi fyrirtæki: uppsetningarfærslu, númeraröð skoðana, sjálfgefnar niðurstöður og afhentar upprunastillingar. Stofnar aðeins það sem vantar; breytir aldrei né eyðir.';
        KeywordsLbl: Label 'quality setup, default setup, ensure defaults, number series, default results, source configuration, new company', Comment = 'is-IS=uppsetning gæða, sjálfgefin uppsetning, tryggja sjálfgefin gildi, númeraröð, sjálfgefnar niðurstöður, upprunastilling, nýtt fyrirtæki';
        PermissionErr: Label 'You need BIFROST QM Full ori to create the default Quality Management setup.', Comment = 'is-IS=Þú þarft BIFROST QM Full ori til að stofna sjálfgefna uppsetningu gæðastjórnunar.';
        PermissionNextTxt: Label 'Ask an administrator for the Bifrost Quality Full role.', Comment = 'is-IS=Biddu stjórnanda um hlutverkið Bifrost Quality Full.';
        NativePermissionErr: Label 'You need permission to insert the Quality Management setup, results and source configurations. Nothing was changed.', Comment = 'is-IS=Þú þarft heimild til að stofna uppsetningu gæðastjórnunar, niðurstöður og upprunastillingar. Engu var breytt.';
        NativePermissionNextTxt: Label 'Ask an administrator for the QltyMgmt - Admin permission set.', Comment = 'is-IS=Biddu stjórnanda um heimildasafnið QltyMgmt - Admin.';
        SeriesPermissionErr: Label 'You need permission to insert number series and number series lines. Nothing was changed.', Comment = 'is-IS=Þú þarft heimild til að stofna númeraraðir og línur númeraraða. Engu var breytt.';
        SeriesPermissionNextTxt: Label 'Ask an administrator for QltyMgmt - Admin together with a base role that can insert number series, for example D365 BUS FULL ACCESS.', Comment = 'is-IS=Biddu stjórnanda um QltyMgmt - Admin ásamt grunnhlutverki sem getur stofnað númeraraðir, til dæmis D365 BUS FULL ACCESS.';
        UnknownKeyErr: Label 'Unknown parameter %1. Nothing was changed.', Comment = '%1 = parameter name, is-IS=Óþekkt færibreyta %1. Engu var breytt.';
        InvalidCountErr: Label 'expectedCount must be a whole number of 0 or more. Nothing was changed.', Comment = 'is-IS=expectedCount verður að vera heil tala, 0 eða hærri. Engu var breytt.';
        CountExpectedTxt: Label 'a whole number of 0 or more', Comment = 'is-IS=heil tala, 0 eða hærri';
        AllowedKeysTxt: Label 'expectedCount', Comment = 'is-IS=expectedCount';
        FixParameterTxt: Label 'Send only expectedCount, or no data, and try again.', Comment = 'is-IS=Sendu aðeins expectedCount, eða engin gögn, og reyndu aftur.';
        ConfirmSummaryTxt: Label '%1 missing default Quality Management items will be created: %2', Comment = '%1 = count, %2 = comma-separated items, is-IS=%1 sjálfgefin atriði gæðastjórnunar sem vantar verða stofnuð: %2';
        NothingMissingTxt: Label 'nothing', Comment = 'is-IS=ekkert';
        DriftErr: Label 'Business Central created a different set of default items than the preview (%1). Everything this call created was rolled back.', Comment = '%1 = differing items, is-IS=Business Central stofnaði önnur sjálfgefin atriði en forskoðunin sýndi (%1). Allt sem þetta kall stofnaði var bakfært.';
        NotCreatedErr: Label 'Business Central did not create these default items: %1. Everything this call created was rolled back.', Comment = '%1 = missing items, is-IS=Business Central stofnaði ekki þessi sjálfgefnu atriði: %1. Allt sem þetta kall stofnaði var bakfært.';
        ResultsExistTxt: Label 'results exist', Locked = true;
        OverviewLbl: Label 'Creates the default Quality Management setup that is missing in the current company: the setup record, the QLTYDEFAULT inspection number series, the default results INPROGRESS, FAIL and PASS, and the shipped source configurations with their field mappings. It calls the public Microsoft procedure Qlty. Auto Configure.EnsureBasicSetupExists, the same routine Microsoft runs when the app is installed. It only creates missing items; existing records and field values are never changed or deleted. Use it in a company created after Quality Management was installed.', Locked = true;
        NotesLbl: Label 'Effect: creates only missing default items; never resets, overwrites or deletes. Idempotent: a second call finds nothing missing, creates nothing and returns an empty created list. expectedCount counts top-level items: the setup record (1), the QLTYDEFAULT number series only when setup Quality Inspection Nos. is blank and the series is missing (1), the default results only when no result exists (3), and each missing shipped source configuration (1 each). Re-added field-mapping lines (mappingLinesAdded) and the assignment of an existing QLTYDEFAULT series to a blank setup field (numberSeriesAssigned) are reported but not counted. When any result exists, no default result is created (skipped: results exist). A deleted shipped source configuration counts as missing and is re-created. With Require Confirmation for Irreversible Messages enabled, a call without expectedCount lists the missing items and changes nothing; with it disabled, the call executes. A wrong expectedCount is refused before any change. Microsoft Commit calls inside the routine are ignored, so a failure rolls back everything the call created. In omit-commit mode the caller owns rollback. Permissions: BIFROST QM Full ori plus write access to the Quality Management setup, result and source configuration tables (QltyMgmt - Admin) and to No. Series and No. Series Line; a base role such as D365 BUS FULL ACCESS grants the number series access when QltyMgmt - Admin does not. Resetting a shipped source configuration is not available: the reset procedures are internal in Business Central 29.0.', Locked = true;

    /// <summary>Offers this action only to callers who can write the app permission marker.</summary>
    /// <returns>True when the caller has the app write grant.</returns>
    procedure IsEnabled(): Boolean
    var
        AccessMarker: Record "Quality Defaults Access ori";
    begin
        exit(AccessMarker.WritePermission());
    end;

    /// <summary>Identifies the setup table this action creates.</summary>
    /// <returns>The Quality Management setup table number.</returns>
    procedure GetFilterTableNo(): Integer
    begin
        exit(Database::"Qlty. Management Setup");
    end;

    /// <summary>Describes the action.</summary>
    /// <returns>A short description of the action.</returns>
    procedure GetDescription(): Text[250]
    begin
        exit(DescriptionLbl);
    end;

    /// <summary>Provides translated discovery terms.</summary>
    /// <returns>Comma-separated search terms.</returns>
    procedure GetKeywords(): Text
    begin
        exit(KeywordsLbl);
    end;

    /// <summary>Explains when to select the action.</summary>
    /// <returns>The same text as the description.</returns>
    procedure GetSelectionDescription(): Text
    begin
        exit(GetDescription());
    end;

    /// <summary>Declares the inbound action direction.</summary>
    /// <returns>Inbound.</returns>
    procedure GetMessageDirection(): Enum "Msg Direction ori"
    begin
        exit(Enum::"Msg Direction ori"::Inbound);
    end;

    /// <summary>Checks the request, permissions and count, then creates the missing defaults in its own transaction.</summary>
    /// <param name="Argument">Foundation request and response.</param>
    procedure ExecuteBifrostTask(var Argument: Record "Message Argument ori")
    var
        ConfirmGate: Codeunit "Confirm Gate ori";
        Runner: Codeunit "Quality Defaults Impl ori";
        Missing: List of [Text];
        HasExpectedCount: Boolean;
        ExpectedCount: Integer;
        SeriesAssigned: Boolean;
        ResultsExist: Boolean;
    begin
        Argument.AssertIsLicensed();
        Argument.AssertVersion1();
        if not IsEnabled() then begin
            Argument.RespondWithError("Bifrost Error Code ori"::PermissionDenied, PermissionErr, '', '', 'BIFROST QM Full ori', PermissionNextTxt);
            exit;
        end;
        if not ReadRequest(Argument, HasExpectedCount, ExpectedCount) then
            exit;
        if not HasNativePermissions() then begin
            Argument.RespondWithError("Bifrost Error Code ori"::PermissionDenied, NativePermissionErr, '', '', 'QltyMgmt - Admin', NativePermissionNextTxt);
            exit;
        end;
        if not HasSeriesPermissions() then begin
            Argument.RespondWithError("Bifrost Error Code ori"::PermissionDenied, SeriesPermissionErr, '', '', 'QltyMgmt - Admin', SeriesPermissionNextTxt);
            exit;
        end;
        CollectMissing(Missing, SeriesAssigned, ResultsExist);
        // Nothing would change at all: run without a gate unless the caller sent a count, so a retry stays idempotent.
        // Uncounted writes (an existing series assigned, deleted mapping lines re-added) are writes too: they need the preview gate.
        if (Missing.Count() > 0) or HasExpectedCount or SeriesAssigned or HasMissingMappings() then
            if not ConfirmGate.Confirm(Argument, Missing.Count(), StrSubstNo(ConfirmSummaryTxt, Missing.Count(), JoinItems(Missing))) then
                exit;
        Runner.SetPreview(Missing);
        if Argument."Omit Commit" then
            Runner.Run(Argument)
        else
            if not Runner.Run(Argument) then
                Argument.RespondWithLastError();
    end;

    /// <summary>Stores the read-only preview that the run must match.</summary>
    /// <param name="Items">The missing items found before the run.</param>
    procedure SetPreview(Items: List of [Text])
    begin
        PreviewItems := Items;
    end;

    /// <summary>
    /// Lists the counted default items that are missing, read-only. Item format: kind or kind:code.
    /// </summary>
    /// <param name="Missing">Receives the missing items.</param>
    /// <param name="SeriesAssigned">True when an existing QLTYDEFAULT series will be assigned to a blank setup field.</param>
    /// <param name="ResultsExist">True when results exist, so no default result is created.</param>
    procedure CollectMissing(var Missing: List of [Text]; var SeriesAssigned: Boolean; var ResultsExist: Boolean)
    var
        QualitySetup: Record "Qlty. Management Setup";
        NoSeries: Record "No. Series";
        InspectionResult: Record "Qlty. Inspection Result";
        SourceConfig: Record "Qlty. Inspect. Source Config.";
        SeriesCode: Code[20];
        ItemCode: Text;
    begin
        Clear(Missing);
        SeriesAssigned := false;
        if QualitySetup.Get() then
            SeriesCode := QualitySetup."Quality Inspection Nos."
        else
            Missing.Add(SetupKindTok);
        if SeriesCode = '' then
            if NoSeries.Get(DefaultSeriesTok) then
                SeriesAssigned := true
            else
                Missing.Add(SeriesKindTok + ':' + DefaultSeriesTok);
        ResultsExist := not InspectionResult.IsEmpty();
        if not ResultsExist then
            foreach ItemCode in DefaultResultCodesTok.Split(',') do
                Missing.Add(ResultKindTok + ':' + ItemCode);
        foreach ItemCode in GetShippedConfigCodes() do
            if not SourceConfig.Get(CopyStr(ItemCode, 1, MaxStrLen(SourceConfig.Code))) then
                Missing.Add(ConfigKindTok + ':' + ItemCode);
    end;

    /// <summary>
    /// True when a pinned shipped mapping line (source table, source field, target table, target field) is absent from its
    /// shipped source configuration, so Microsoft would re-add it. Compared per line, not per count, so a custom line cannot
    /// hide a missing shipped one. Read-only.
    /// </summary>
    /// <returns>True when at least one mapping line would be re-added.</returns>
    procedure HasMissingMappings(): Boolean
    var
        FieldConfig: Record "Qlty. Inspect. Src. Fld. Conf.";
        Entry: Text;
        Line: Text;
        Parts: List of [Text];
        Ends: List of [Text];
        Source: List of [Text];
        Target: List of [Text];
    begin
        foreach Entry in GetShippedMappingEntries() do begin
            Parts := Entry.Split('=');
            foreach Line in Parts.Get(2).Split(';') do begin
                Ends := Line.Split('>');
                Source := Ends.Get(1).Split(':');
                Target := Ends.Get(2).Split(':');
                FieldConfig.SetRange(Code, CopyStr(Parts.Get(1), 1, MaxStrLen(FieldConfig.Code)));
                FieldConfig.SetRange("From Table No.", EvaluateInt(Source.Get(1)));
                FieldConfig.SetRange("From Field No.", EvaluateInt(Source.Get(2)));
                FieldConfig.SetRange("To Table No.", EvaluateInt(Target.Get(1)));
                FieldConfig.SetRange("To Field No.", EvaluateInt(Target.Get(2)));
                if FieldConfig.IsEmpty() then
                    exit(true);
            end;
        end;
        exit(false);
    end;

    local procedure EvaluateInt(Value: Text): Integer
    var
        Result: Integer;
    begin
        Evaluate(Result, Value);
        exit(Result);
    end;

    local procedure GetShippedMappingEntries() Entries: List of [Text]
    var
        Entry: Text;
        All: Text;
    begin
        All := ShippedMappings1Tok + '|' + ShippedMappings2Tok + '|' + ShippedMappings3Tok;
        foreach Entry in All.Split('|') do
            Entries.Add(Entry);
    end;

    /// <summary>Returns the pinned count of mapping lines per shipped source configuration, as CODE:COUNT items.</summary>
    /// <returns>The 23 CODE:COUNT items.</returns>
    procedure GetShippedMappingCounts() Counts: List of [Text]
    var
        Entry: Text;
        Parts: List of [Text];
    begin
        foreach Entry in GetShippedMappingEntries() do begin
            Parts := Entry.Split('=');
            Counts.Add(Parts.Get(1) + ':' + Format(Parts.Get(2).Split(';').Count()));
        end;
    end;

    /// <summary>Returns the shipped source configuration codes pinned from Business Central 29.0.</summary>
    /// <returns>The 23 shipped codes.</returns>
    procedure GetShippedConfigCodes(): List of [Text]
    begin
        exit(ShippedConfigCodesTok.Split(','));
    end;

    local procedure PerformEnsure(var Argument: Record "Message Argument ori")
    var
        FieldConfig: Record "Qlty. Inspect. Src. Fld. Conf.";
        SourceConfig: Record "Qlty. Inspect. Source Config.";
        Before: List of [Text];
        After: List of [Text];
        Created: List of [Text];
        Differences: List of [Text];
        ItemText: Text;
        SeriesAssigned: Boolean;
        SeriesAssignedAfter: Boolean;
        ResultsExist: Boolean;
        ResultsExistAfter: Boolean;
        MappingsBefore: Integer;
        ConfigsBefore: Integer;
    begin
        CollectMissing(Before, SeriesAssigned, ResultsExist);
        MappingsBefore := FieldConfig.Count();
        ConfigsBefore := SourceConfig.Count();
        RunMicrosoft();
        CollectMissing(After, SeriesAssignedAfter, ResultsExistAfter);
        if After.Count() > 0 then
            Error(ErrorInfo.Create(StrSubstNo(NotCreatedErr, JoinItems(After))));
        Created := Before;
        foreach ItemText in PreviewItems do
            if not Created.Contains(ItemText) then
                Differences.Add(ItemText);
        foreach ItemText in Created do
            if not PreviewItems.Contains(ItemText) then
                Differences.Add(ItemText);
        if SourceConfig.Count() - ConfigsBefore <> CountKind(Created, ConfigKindTok) then
            Differences.Add(ConfigKindTok);
        if Differences.Count() > 0 then
            Error(ErrorInfo.Create(StrSubstNo(DriftErr, JoinItems(Differences))));
        WriteResponse(Argument, Created, SeriesAssigned, ResultsExist, FieldConfig.Count() - MappingsBefore);
    end;

    /// <summary>
    /// Calls the public Microsoft routine. Microsoft commits after inserting the setup record; that Commit is ignored
    /// so a later failure rolls back everything this call created.
    /// </summary>
    [CommitBehavior(CommitBehavior::Ignore)]
    local procedure RunMicrosoft()
    var
        AutoConfigure: Codeunit "Qlty. Auto Configure";
    begin
        AutoConfigure.EnsureBasicSetupExists(false);
    end;

    local procedure WriteResponse(var Argument: Record "Message Argument ori"; Created: List of [Text]; SeriesAssigned: Boolean; ResultsExist: Boolean; MappingsAdded: Integer)
    var
        QualitySetup: Record "Qlty. Management Setup";
        Response: JsonObject;
        CreatedArray: JsonArray;
        ExistingArray: JsonArray;
        SkippedArray: JsonArray;
        Skipped: JsonObject;
        ItemText: Text;
    begin
        foreach ItemText in Created do
            CreatedArray.Add(ItemJson(ItemText));
        if not Created.Contains(SetupKindTok) then
            ExistingArray.Add(ItemJson(SetupKindTok));
        QualitySetup.Get();
        if (not Created.Contains(SeriesKindTok + ':' + DefaultSeriesTok)) and (QualitySetup."Quality Inspection Nos." <> '') then
            ExistingArray.Add(ItemJson(SeriesKindTok + ':' + QualitySetup."Quality Inspection Nos."));
        if ResultsExist then begin
            Skipped.Add('kind', ResultKindTok);
            Skipped.Add('reason', ResultsExistTxt);
            SkippedArray.Add(Skipped);
        end;
        foreach ItemText in GetShippedConfigCodes() do
            if not Created.Contains(ConfigKindTok + ':' + ItemText) then
                ExistingArray.Add(ItemJson(ConfigKindTok + ':' + ItemText));
        Response.Add('status', 'Success');
        Response.Add('noOfRecords', Created.Count());
        Response.Add('createdCount', Created.Count());
        Response.Add('created', CreatedArray);
        Response.Add('existing', ExistingArray);
        Response.Add('skipped', SkippedArray);
        Response.Add('mappingLinesAdded', MappingsAdded);
        Response.Add('numberSeriesAssigned', SeriesAssigned);
        Response.Add('countUnit', CountUnitTxt);
        Argument.SetResponseJson(Response);
        Argument."Content Type" := Argument.GetContentTypeJson();
    end;

    local procedure ItemJson(ItemText: Text) Item: JsonObject
    var
        Parts: List of [Text];
    begin
        Parts := ItemText.Split(':');
        Item.Add('kind', Parts.Get(1));
        if Parts.Count() > 1 then
            Item.Add('code', Parts.Get(2));
    end;

    local procedure CountKind(Items: List of [Text]; Kind: Text) Result: Integer
    var
        ItemText: Text;
    begin
        foreach ItemText in Items do
            if ItemText.StartsWith(Kind + ':') then
                Result += 1;
    end;

    local procedure JoinItems(Items: List of [Text]) Result: Text
    var
        ItemText: Text;
    begin
        foreach ItemText in Items do
            if Result = '' then
                Result := ItemText
            else
                Result += ', ' + ItemText;
        if Result = '' then
            Result := NothingMissingTxt;
    end;

    local procedure HasNativePermissions(): Boolean
    var
        QualitySetup: Record "Qlty. Management Setup";
        InspectionResult: Record "Qlty. Inspection Result";
        SourceConfig: Record "Qlty. Inspect. Source Config.";
        FieldConfig: Record "Qlty. Inspect. Src. Fld. Conf.";
    begin
        exit(QualitySetup.WritePermission() and InspectionResult.WritePermission() and SourceConfig.WritePermission() and FieldConfig.WritePermission());
    end;

    local procedure HasSeriesPermissions(): Boolean
    var
        NoSeries: Record "No. Series";
        NoSeriesLine: Record "No. Series Line";
    begin
        exit(NoSeries.WritePermission() and NoSeriesLine.WritePermission());
    end;

    local procedure ReadRequest(var Argument: Record "Message Argument ori"; var HasExpectedCount: Boolean; var ExpectedCount: Integer): Boolean
    var
        Request: JsonObject;
        ValueToken: JsonToken;
        KeyName: Text;
    begin
        Request := Argument.GetRequestJson();
        foreach KeyName in Request.Keys() do
            if KeyName <> ExpectedCountKeyTok then begin
                Argument.RespondWithError("Bifrost Error Code ori"::UnknownParameter, StrSubstNo(UnknownKeyErr, KeyName), KeyName, '', AllowedKeysTxt, FixParameterTxt);
                exit(false);
            end;
        HasExpectedCount := Request.Get('expectedCount', ValueToken);
        if not HasExpectedCount then
            exit(true);
        if ValueToken.IsValue() then
            if not (ValueToken.AsValue().IsNull() or ValueToken.AsValue().IsUndefined()) then
                if Evaluate(ExpectedCount, ValueToken.AsValue().AsText()) then
                    if (ExpectedCount >= 0) and (Format(ExpectedCount, 0, 9) = DelChr(ValueToken.AsValue().AsText(), '<>', ' ')) then
                        exit(true);
        Argument.RespondWithError("Bifrost Error Code ori"::InvalidParameter, InvalidCountErr, ExpectedCountKeyTok, '', CountExpectedTxt, FixParameterTxt);
        exit(false);
    end;

    /// <summary>Declares the request envelope.</summary>
    /// <param name="Envelope">Envelope chapter.</param>
    /// <returns>True when the chapter is written.</returns>
    procedure GetEnvelope(var Envelope: JsonObject): Boolean
    var
        Subject: JsonObject;
    begin
        Subject.Add('use', 'notUsed');
        Subject.Add('description', 'The call acts on the company of the request.');
        Envelope.Add('subject', Subject);
        Envelope.Add('dataRequired', false);
        Envelope.Add('version', '1.0');
        Envelope.Add('contentType', 'application/json');
        exit(true);
    end;

    /// <summary>Documents the company-level target.</summary>
    /// <param name="Target">Target chapter.</param>
    /// <returns>True when the chapter is written.</returns>
    procedure GetTarget(var Target: JsonArray): Boolean
    var
        Contract: Codeunit "Msg Contract Mgt ori";
    begin
        Target.Add(Contract.TargetEntry('company', 'current company', 'The Quality Management setup of the company the request runs in. No record identity is sent.'));
        exit(true);
    end;

    /// <summary>Lists every accepted request key.</summary>
    /// <param name="Parameters">Parameter chapter.</param>
    /// <returns>True when the chapter is written.</returns>
    procedure GetParameters(var Parameters: JsonArray): Boolean
    var
        Contract: Codeunit "Msg Contract Mgt ori";
    begin
        Parameters.Add(Contract.Parameter('expectedCount', 'integer', false, 'Number of missing top-level default items the call will create: setup record, QLTYDEFAULT number series, each default result, each shipped source configuration. A different value is refused before any change. With Require Confirmation for Irreversible Messages enabled, omit it to list the missing items without a change. Send the number from your own preview in the same company, as an integer. The examples show 28, the number for a company without any Quality Management setup on Business Central 29.0; another company or version can give another number. Unknown keys are refused before execution.'));
        exit(true);
    end;

    /// <summary>Describes the success payload.</summary>
    /// <param name="Response">Response chapter.</param>
    /// <returns>True when the chapter is written.</returns>
    procedure GetResponse(var Response: JsonObject): Boolean
    var
        Contract: Codeunit "Msg Contract Mgt ori";
        Fields: JsonArray;
    begin
        Fields.Add(Contract.ResponseField('status', 'string', 'Success'));
        Fields.Add(Contract.ResponseField('noOfRecords', 'integer', 'Number of counted items created; 0 when nothing was missing.'));
        Fields.Add(Contract.ResponseField('createdCount', 'integer', 'Same as noOfRecords, in the expectedCount unit.'));
        Fields.Add(Contract.ResponseField('created', 'array', 'Items created by this call, each {kind, code}. kind is setup, numberSeries, result or sourceConfiguration. Empty when nothing was missing.'));
        Fields.Add(Contract.ResponseField('existing', 'array', 'Items that already existed and were left unchanged, each {kind, code}.'));
        Fields.Add(Contract.ResponseField('skipped', 'array', 'Items not created on purpose, each {kind, reason}; result with reason "results exist" when any result exists.'));
        Fields.Add(Contract.ResponseField('mappingLinesAdded', 'integer', 'Field-mapping lines of shipped source configurations that were re-added. Not counted in expectedCount.'));
        Fields.Add(Contract.ResponseField('numberSeriesAssigned', 'boolean', 'True when an existing QLTYDEFAULT series was assigned to a blank setup Quality Inspection Nos. field. Not counted in expectedCount.'));
        Fields.Add(Contract.ResponseField('countUnit', 'string', 'The counting unit of expectedCount.'));
        Response.Add('contentType', 'application/json');
        Response.Add('fields', Fields);
        exit(true);
    end;

    /// <summary>Documents validation, access, count and native refusals.</summary>
    /// <param name="Errors">Error chapter.</param>
    /// <returns>True when the chapter is written.</returns>
    procedure GetErrors(var Errors: JsonArray): Boolean
    var
        Contract: Codeunit "Msg Contract Mgt ori";
    begin
        Errors.Add(Contract.ErrorEntry("Bifrost Error Code ori"::UnknownParameter, 'An undeclared data key was supplied.', 'Send only expectedCount.'));
        Errors.Add(Contract.ErrorEntry("Bifrost Error Code ori"::InvalidParameter, 'expectedCount is not a whole number of 0 or more.', 'Send a whole number.'));
        Errors.Add(Contract.ErrorEntry("Bifrost Error Code ori"::ConfirmationRequired, 'Require Confirmation for Irreversible Messages is enabled and expectedCount was omitted. The response lists the missing items; nothing was changed.', 'Send the listed count as expectedCount.'));
        Errors.Add(Contract.ErrorEntry("Bifrost Error Code ori"::ConfirmationMismatch, 'expectedCount differs from the number of missing items. Nothing was changed.', 'Preview again and send the listed count.'));
        Errors.Add(Contract.ErrorEntry("Bifrost Error Code ori"::PermissionDenied, 'The app action permission, the QltyMgmt - Admin write access or number series write access is missing. Nothing was changed.', 'Ask an administrator for BIFROST QM Full ori, QltyMgmt - Admin and a base role that can insert number series.'));
        Errors.Add(Contract.ErrorEntry("Bifrost Error Code ori"::BusinessCentralError, 'Business Central did not create an expected item, or created a different set than the preview. Everything the call created was rolled back.', 'Report the returned message; the shipped set may have changed in a newer Business Central version.'));
        exit(true);
    end;

    /// <summary>Documents what the call creates and what it never changes.</summary>
    /// <param name="Effect">Effect chapter.</param>
    /// <returns>True when the chapter is written.</returns>
    procedure GetEffect(var Effect: JsonObject): Boolean
    var
        Preconditions: JsonArray;
    begin
        Preconditions.Add('The caller has BIFROST QM Full ori.');
        Preconditions.Add('The caller can insert Qlty. Management Setup, Qlty. Inspection Result, Qlty. Inspect. Source Config. and Qlty. Inspect. Src. Fld. Conf. (QltyMgmt - Admin), and No. Series and No. Series Line.');
        Effect.Add('effect', 'write');
        Effect.Add('changes', 'Calls the public Qlty. Auto Configure.EnsureBasicSetupExists(false). Creates only missing items: the setup record, the QLTYDEFAULT number series, the default results INPROGRESS, FAIL and PASS (only when no result exists), and missing shipped source configurations with their field mappings. Count unit for expectedCount: ' + CountUnitTxt + ' Existing records and field values are never changed or deleted. Microsoft Commit calls are ignored; a failure rolls back everything.');
        Effect.Add('idempotent', true);
        Effect.Add('permissionSet', 'BIFROST QM Full ori');
        Effect.Add('preconditions', Preconditions);
        exit(true);
    end;

    /// <summary>No additional app metering.</summary>
    /// <param name="Metering">Unused metering chapter.</param>
    /// <returns>False. This type adds no metering chapter.</returns>
    procedure GetMetering(var Metering: JsonObject): Boolean
    begin
        Clear(Metering);
        exit(false);
    end;

    /// <summary>No related operation is required.</summary>
    /// <param name="Related">Unused related chapter.</param>
    /// <returns>False. This type adds no related chapter.</returns>
    procedure GetRelated(var Related: JsonArray): Boolean
    begin
        Clear(Related);
        exit(false);
    end;

    /// <summary>No extra workflow chapter.</summary>
    /// <param name="Workflow">Unused workflow chapter.</param>
    /// <returns>False. This type adds no workflow chapter.</returns>
    procedure GetWorkflow(var Workflow: JsonObject): Boolean
    begin
        Clear(Workflow);
        exit(false);
    end;

    /// <summary>Provides preview and execute request shapes.</summary>
    /// <param name="Examples">Example chapter.</param>
    /// <returns>True when the chapter is written.</returns>
    procedure GetExamples(var Examples: JsonArray): Boolean
    var
        Contract: Codeunit "Msg Contract Mgt ori";
    begin
        Examples.Add(Contract.Example('Preview the missing defaults in a company without any Quality Management setup (28 on Business Central 29.0)', '{"type":"Quality.Setup.EnsureDefaults","data":{}}', '{"status":"Error","code":"ConfirmationRequired","parameter":"expectedCount","expected":"28"}'));
        Examples.Add(Contract.Example('Create the missing defaults: send the number from your own preview in the same company, as an integer (the created list is shortened)', '{"type":"Quality.Setup.EnsureDefaults","data":{"expectedCount":28}}', '{"status":"Success","noOfRecords":28,"createdCount":28,"created":[{"kind":"setup"},{"kind":"numberSeries","code":"QLTYDEFAULT"},{"kind":"result","code":"INPROGRESS"}],"existing":[],"skipped":[],"mappingLinesAdded":0,"numberSeriesAssigned":false}'));
        exit(true);
    end;

    /// <summary>Provides the help overview.</summary>
    /// <param name="Overview">Overview text.</param>
    /// <returns>True when the chapter is written.</returns>
    procedure GetOverview(var Overview: Text): Boolean
    begin
        Overview := OverviewLbl;
        exit(true);
    end;

    /// <summary>Explains effect, count unit, idempotency and transaction behaviour.</summary>
    /// <param name="Notes">Notes text.</param>
    /// <returns>True when the chapter is written.</returns>
    procedure GetNotes(var Notes: Text): Boolean
    begin
        Notes := NotesLbl;
        exit(true);
    end;
}
