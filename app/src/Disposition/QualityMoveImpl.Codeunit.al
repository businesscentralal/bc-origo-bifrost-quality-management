namespace Origo.Bifrost.QualityManagement;

using Microsoft.QualityManagement.Dispositions;
using Microsoft.Inventory.Ledger;
using Microsoft.QualityManagement.Document;
using Microsoft.Warehouse.Structure;
using Origo.Bifrost;

/// <summary>Moves inspection inventory through Microsoft's disposition interface in one rollback transaction.</summary>
codeunit 10035270 "Quality Move Impl ori" implements "Msg Interface ori", "Msg Discovery ori", "Msg Contract ori", "Msg Confirm ori", "Quality Request Check ori"
{
    Access = Internal;
    TableNo = "Message Argument ori";

    var
        DescriptionLbl: Label 'Moves failed or passed inspection inventory using standard quality disposition and optional posting.', MaxLength = 250, Comment = 'is-IS=Flytur birgðir sem standast eða falla í gæðaskoðun með staðlaðri ráðstöfun og valfrjálsri bókun.';
        MissingKeyErr: Label 'The required parameter %1 is missing or invalid.', Comment = '%1 = parameter name|is-IS=Nauðsynlega færibreytu %1 vantar eða hún er ógild.';
        ExpectedIdLbl: Label 'a non-empty quality inspection SystemId GUID', Comment = 'is-IS=SystemId GUID gæðaskoðunar sem er ekki tómt';
        FindInspectionLbl: Label 'Read the inspection SystemId using Data.Records.Get and supply inspectionSystemId.', Comment = 'is-IS=Lestu SystemId skoðunar með Data.Records.Get og sendu inspectionSystemId.';
        UnknownKeyErr: Label 'Unknown parameter %1.', Comment = '%1 = parameter name|is-IS=Óþekkt færibreyta %1.';
        TooLongErr: Label 'Parameter %1 exceeds %2 characters.', Comment = '%1 = parameter name, %2 = limit|is-IS=Færibreytan %1 er lengri en %2 stafir.';
        PermissionErr: Label 'The BIFROST QM Full ori permission set is required.', Comment = 'is-IS=Heimildasafnið BIFROST QM Full ori er nauðsynlegt.';
        NotFoundErr: Label 'The quality inspection was not found.', Comment = 'is-IS=Gæðaskoðunin fannst ekki.';
        ConfirmErr: Label 'Set confirm to true to authorize this inventory movement.', Comment = 'is-IS=Stilltu confirm á true til að heimila þennan birgðaflutning.';
        NothingMovedErr: Label 'Business Central did not create or post an inventory movement. Check the inspection quantity and movement setup.', Comment = 'is-IS=Business Central stofnaði ekki eða bókaði birgðaflutning. Athugaðu magn skoðunar og uppsetningu flutnings.';
        DestinationErr: Label 'Specify destinationLocationCode or destinationBinCode.', Comment = 'is-IS=Tilgreindu destinationLocationCode eða destinationBinCode.';
        WorksheetPostErr: Label 'The movement worksheet and internal movement methods prepare movements; they cannot post immediately.', Comment = 'is-IS=Vinnublað flutnings og innri flutningur undirbúa flutninga; ekki er hægt að bóka þá strax.';

        FixParameterLbl: Label 'Correct the named request parameter and send the request again. Nothing was changed.', Comment = 'is-IS=Leiðréttu tilgreinda færibreytu beiðninnar og sendu beiðnina aftur. Engu var breytt.';
        ExpectedKeysLbl: Label 'only declared parameters', Comment = 'is-IS=aðeins tilgreindar færibreytur';
        KeysNextLbl: Label 'Remove the parameter; only the declared parameters are accepted. Nothing was changed.', Comment = 'is-IS=Fjarlægðu færibreytuna; aðeins tilgreindar færibreytur eru samþykktar. Engu var breytt.';
        PermissionNextLbl: Label 'Ask an administrator for BIFROST QM Full ori.', Comment = 'is-IS=Biddu stjórnanda um BIFROST QM Full ori.';
        ConfirmNextLbl: Label 'Send confirm=true after the user has approved the movement. Nothing was changed.', Comment = 'is-IS=Sendu confirm=true eftir að notandinn hefur samþykkt flutninginn. Engu var breytt.';
        ExpectedMethodLbl: Label 'automatic, itemReclassification, warehouseReclassification, movementWorksheet or internalMovement', Comment = 'is-IS=automatic, itemReclassification, warehouseReclassification, movementWorksheet eða internalMovement';
        ExpectedBasisLbl: Label 'failed or passed', Comment = 'is-IS=failed eða passed';
        ExpectedTextLbl: Label 'a text value', Comment = 'is-IS=textagildi';
        ExpectedBooleanLbl: Label 'true or false', Comment = 'is-IS=true eða false';
        ExpectedCodeLbl: Label 'an exact code without filter syntax', Comment = 'is-IS=nákvæmur kóði án síusetningar';
        ExpectedLengthLbl: Label 'a value within the stated maximum length', Comment = 'is-IS=gildi innan tilgreindrar hámarkslengdar';
        ExpectedDestinationLbl: Label 'destinationLocationCode or destinationBinCode', Comment = 'is-IS=destinationLocationCode eða destinationBinCode';
        ExpectedMovementLbl: Label 'a created or posted inventory movement', Comment = 'is-IS=stofnaður eða bókaður birgðaflutningur';
        NothingMovedNextLbl: Label 'Check the inspection quantity and the movement setup. Nothing was changed.', Comment = 'is-IS=Athugaðu magn skoðunar og uppsetningu flutnings. Engu var breytt.';
        PositiveExpectedLbl: Label 'a quantity greater than zero for the chosen quantityBasis', Comment = 'is-IS=magn hærra en núll fyrir valið quantityBasis';
        ZeroQuantityNextLbl: Label 'Choose the quantityBasis that has a quantity. Nothing was changed.', Comment = 'is-IS=Veldu það quantityBasis sem hefur magn. Engu var breytt.';
        StockNextLbl: Label 'Choose a source with enough stock in sourceLocationCode or sourceBinCode, or correct the stock. Nothing was changed.', Comment = 'is-IS=Veldu uppruna með nægum birgðum í sourceLocationCode eða sourceBinCode eða leiðréttu birgðirnar. Engu var breytt.';

    trigger OnRun()
    begin
        PerformMove(Rec);
    end;

    /// <summary>Runs the disposition in an isolated transaction; standard business errors become refusals.</summary>
    procedure ExecuteBifrostTask(var Argument: Record "Message Argument ori")
    begin
        Argument.AssertVersion1();
        Argument.AssertIsLicensed();
        if Argument."Omit Commit" then begin
            PerformMove(Argument);
            exit;
        end;
        if not Codeunit.Run(Codeunit::"Quality Move Impl ori", Argument) then
            AnswerRefusal(Argument);
    end;

    // Read-only. Runs after the rollback, only for a request that passed CheckBeforeExecution.
    local procedure ExplainNativeRefusal(var Argument: Record "Message Argument ori"; var NativeRefusal: Codeunit "Quality Native Refusal ori")
    var
        Inspection: Record "Qlty. Inspection Header";
        ItemLedgerEntry: Record "Item Ledger Entry";
        BinContent: Record "Bin Content";
        TempInstruction: Record "Qlty. Disposition Buffer" temporary;
        QuantityLimit: Codeunit "Quality Quantity Limit ori";
        Request: JsonObject;
        Token: JsonToken;
        InspectionId: Guid;
        Basis: Text;
        Quantity: Decimal;
        Stock: Decimal;
        BinCount: Integer;
        PostImmediately: Boolean;
    begin
        Request := Argument.GetRequestJson();
        Basis := Request.GetText('quantityBasis');
        Evaluate(InspectionId, Request.GetText('inspectionSystemId'));
        if Request.Get('postImmediately', Token) then
            PostImmediately := Token.AsValue().AsBoolean();
        if Request.Get('sourceLocationCode', Token) then
            TempInstruction."Location Filter" := CopyStr(Token.AsValue().AsText(), 1, MaxStrLen(TempInstruction."Location Filter"));
        if Request.Get('sourceBinCode', Token) then
            TempInstruction."Bin Filter" := CopyStr(Token.AsValue().AsText(), 1, MaxStrLen(TempInstruction."Bin Filter"));
        if Inspection.ReadPermission() then
            if Inspection.GetBySystemId(InspectionId) then begin
                if Basis = 'failed' then
                    Quantity := Inspection."Fail Quantity"
                else
                    Quantity := Inspection."Pass Quantity";
                if Quantity <= 0 then begin
                    NativeRefusal.Reclassify(Argument, "Bifrost Error Code ori"::PreconditionFailed, 'quantityBasis', Basis, PositiveExpectedLbl, ZeroQuantityNextLbl);
                    exit;
                end;
                // A prepared line from a single bin is not refused for stock, so stock is then not the reason.
                if ItemLedgerEntry.ReadPermission() and BinContent.ReadPermission() then
                    if QuantityLimit.FindStock(Inspection, TempInstruction, Stock, BinCount) then
                        if (Quantity > Stock) and (PostImmediately or (BinCount > 1)) then begin
                            NativeRefusal.Reclassify(Argument, "Bifrost Error Code ori"::PreconditionFailed, 'quantityBasis', Basis, QuantityLimit.AtMost(Stock), StockNextLbl);
                            exit;
                        end;
            end;
        NativeRefusal.AddGeneralNextStep(Argument);
    end;

    /// <summary>Counts the inspection for the confirmation question after the pre-execution checks.</summary>
    procedure GetConfirmCount(var Argument: Record "Message Argument ori"; var Count: Integer; var Summary: Text): Boolean
    var
        DispositionConfirm: Codeunit "Quality Dispo Confirm ori";
    begin
        exit(DispositionConfirm.GetConfirmCount(this, Argument, Count, Summary));
    end;

    /// <summary>Runs the pre-execution checks without the disposition.</summary>
    procedure CheckRequest(var Argument: Record "Message Argument ori"; var Inspection: Record "Qlty. Inspection Header")
    var
        TempInstruction: Record "Qlty. Disposition Buffer" temporary;
        DispositionLog: Record "Quality Dispo Log ori";
        Method: Text;
        Basis: Text;
        PostImmediately: Boolean;
    begin
        CheckBeforeExecution(Argument, Inspection, TempInstruction, DispositionLog, Method, Basis, PostImmediately);
    end;

    /// <summary>Answers the last error of the isolated run and explains an uncoded Business Central refusal.</summary>
    procedure AnswerRefusal(var Argument: Record "Message Argument ori")
    var
        NativeRefusal: Codeunit "Quality Native Refusal ori";
    begin
        Argument.RespondWithLastError();
        if NativeRefusal.IsUncoded(Argument) then
            ExplainNativeRefusal(Argument, NativeRefusal);
    end;

    // The pre-execution checks of the request, in their fixed order. Reads only. The confirmation question and the execution both use them.
    local procedure CheckBeforeExecution(var Argument: Record "Message Argument ori"; var Inspection: Record "Qlty. Inspection Header"; var TempInstruction: Record "Qlty. Disposition Buffer" temporary; var DispositionLog: Record "Quality Dispo Log ori"; var Method: Text; var Basis: Text; var PostImmediately: Boolean)
    var
        AccessCapability: Record "Quality Move Access ori";
        DispositionLogMgt: Codeunit "Quality Dispo Log Mgt ori";
        Request: JsonObject;
        InspectionId: Guid;
        ParameterName: Text;
    begin
        if not AccessCapability.WritePermission() then
            Refuse(Argument, "Bifrost Error Code ori"::PermissionDenied, PermissionErr, 'permissionSet', '', 'BIFROST QM Full ori', PermissionNextLbl);
        Request := Argument.GetRequestJson();
        foreach ParameterName in Request.Keys() do
            if not (ParameterName in ['inspectionSystemId', 'quantityBasis', 'method', 'sourceLocationCode', 'sourceBinCode', 'destinationLocationCode', 'destinationBinCode', 'postImmediately', 'confirm', 'expectedCount']) then
                Refuse(Argument, "Bifrost Error Code ori"::UnknownParameter, StrSubstNo(UnknownKeyErr, ParameterName), ParameterName, '', ExpectedKeysLbl, KeysNextLbl);
        InspectionId := ReadInspectionId(Request, Argument);
        if not Request.Contains('confirm') then
            Refuse(Argument, "Bifrost Error Code ori"::MissingParameter, ConfirmErr, 'confirm', '', 'true', ConfirmNextLbl);
        if not ReadBoolean(Request, 'confirm', Argument) then
            Refuse(Argument, "Bifrost Error Code ori"::InvalidParameter, ConfirmErr, 'confirm', 'false', 'true', ConfirmNextLbl);
        PostImmediately := ReadBoolean(Request, 'postImmediately', Argument);
        Method := ReadText(Request, 'method', true, 30, Argument);
        case Method of
            'automatic': TempInstruction."Disposition Action" := TempInstruction."Disposition Action"::"Move with automatic choice";
            'itemReclassification': TempInstruction."Disposition Action" := TempInstruction."Disposition Action"::"Move with Item Reclassification";
            'warehouseReclassification': TempInstruction."Disposition Action" := TempInstruction."Disposition Action"::"Move with Warehouse Reclassification";
            'movementWorksheet': TempInstruction."Disposition Action" := TempInstruction."Disposition Action"::"Move with Movement Worksheet";
            'internalMovement': TempInstruction."Disposition Action" := TempInstruction."Disposition Action"::"Move with Internal Movement";
            else
                Refuse(Argument, "Bifrost Error Code ori"::InvalidParameter, StrSubstNo(MissingKeyErr, 'method'), 'method', Method, ExpectedMethodLbl, FixParameterLbl);
        end;
        if PostImmediately and (Method in ['movementWorksheet', 'internalMovement']) then
            Refuse(Argument, "Bifrost Error Code ori"::InvalidParameter, WorksheetPostErr, 'postImmediately', 'true', 'false', FixParameterLbl);
        Basis := ReadText(Request, 'quantityBasis', true, 10, Argument);
        case Basis of
            'failed': TempInstruction."Quantity Behavior" := TempInstruction."Quantity Behavior"::"Failed Quantity";
            'passed': TempInstruction."Quantity Behavior" := TempInstruction."Quantity Behavior"::"Passed Quantity";
            else
                Refuse(Argument, "Bifrost Error Code ori"::InvalidParameter, StrSubstNo(MissingKeyErr, 'quantityBasis'), 'quantityBasis', Basis, ExpectedBasisLbl, FixParameterLbl);
        end;
        TempInstruction."Location Filter" := CopyStr(ReadText(Request, 'sourceLocationCode', false, 10, Argument), 1, MaxStrLen(TempInstruction."Location Filter"));
        TempInstruction."Bin Filter" := CopyStr(ReadText(Request, 'sourceBinCode', false, 20, Argument), 1, MaxStrLen(TempInstruction."Bin Filter"));
        ValidateSourceCode(TempInstruction."Location Filter", 'sourceLocationCode', Argument);
        ValidateSourceCode(TempInstruction."Bin Filter", 'sourceBinCode', Argument);
        TempInstruction."New Location Code" := CopyStr(ReadText(Request, 'destinationLocationCode', false, 10, Argument), 1, MaxStrLen(TempInstruction."New Location Code"));
        TempInstruction."New Bin Code" := CopyStr(ReadText(Request, 'destinationBinCode', false, 20, Argument), 1, MaxStrLen(TempInstruction."New Bin Code"));
        if (TempInstruction."New Location Code" = '') and (TempInstruction."New Bin Code" = '') then
            Refuse(Argument, "Bifrost Error Code ori"::MissingParameter, DestinationErr, 'destinationLocationCode', '', ExpectedDestinationLbl, FixParameterLbl);
        if PostImmediately then
            TempInstruction."Entry Behavior" := TempInstruction."Entry Behavior"::Post;
        Inspection.ReadIsolation := IsolationLevel::UpdLock;
        if not Inspection.GetBySystemId(InspectionId) then
            Refuse(Argument, "Bifrost Error Code ori"::RecordNotFound, NotFoundErr, 'inspectionSystemId', Format(InspectionId, 0, 4), ExpectedIdLbl, FindInspectionLbl);
        if PostImmediately then begin
            DispositionLogMgt.Describe(DispositionLog, Inspection, TempInstruction, Basis, Method);
            DispositionLog."Message Type" := DispositionLog."Message Type"::"Quality.Disposition.MoveInventory";
            DispositionLogMgt.AssertNotPosted(Argument, Inspection, DispositionLog);
        end;
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure PerformMove(var Argument: Record "Message Argument ori")
    var
        Inspection: Record "Qlty. Inspection Header";
        TempInstruction: Record "Qlty. Disposition Buffer" temporary;
        DispositionLog: Record "Quality Dispo Log ori";
        AtomicPosting: Codeunit "Quality Move Posting ori";
        DispositionLogMgt: Codeunit "Quality Dispo Log Mgt ori";
        Disposition: Interface "Qlty. Disposition";
        Response: JsonObject;
        Method: Text;
        Basis: Text;
        PostImmediately: Boolean;
    begin
        CheckBeforeExecution(Argument, Inspection, TempInstruction, DispositionLog, Method, Basis, PostImmediately);
        Disposition := TempInstruction."Disposition Action";
        BindSubscription(AtomicPosting);
        if not Disposition.PerformDisposition(Inspection, TempInstruction) then
            Refuse(Argument, "Bifrost Error Code ori"::PreconditionFailed, NothingMovedErr, 'inspectionSystemId', Format(Inspection.SystemId, 0, 4), ExpectedMovementLbl, NothingMovedNextLbl);
        UnbindSubscription(AtomicPosting);
        if PostImmediately then
            DispositionLogMgt.RecordPosted(DispositionLog);
        Response.Add('status', 'Success');
        Response.Add('inspectionSystemId', Format(Inspection.SystemId, 0, 4));
        Response.Add('inspectionNo', Inspection."No.");
        Response.Add('reinspectionNo', Inspection."Re-inspection No.");
        Response.Add('method', Method);
        Response.Add('quantityBasis', Basis);
        Response.Add('posted', PostImmediately);
        Argument.SetResponseJson(Response);
        Argument."Content Type" := Argument.GetContentTypeJson();
    end;

    local procedure ReadInspectionId(Request: JsonObject; var Argument: Record "Message Argument ori") InspectionId: Guid
    var
        Token: JsonToken;
        Serialized: Text;
    begin
        if not Request.Get('inspectionSystemId', Token) then
            RefuseInspectionId(Argument);
        Token.WriteTo(Serialized);
        if CopyStr(Serialized, 1, 1) <> '"' then
            RefuseInspectionId(Argument);
        if not Evaluate(InspectionId, Token.AsValue().AsText()) then
            RefuseInspectionId(Argument);
        if IsNullGuid(InspectionId) then
            RefuseInspectionId(Argument);
    end;

    local procedure RefuseInspectionId(var Argument: Record "Message Argument ori")
    var
        Message: Text;
    begin
        Message := StrSubstNo(MissingKeyErr, 'inspectionSystemId');
        // Preserve the typed refusal across the isolated Codeunit.Run rollback.
        Argument.AddError("Bifrost Error Code ori"::MissingParameter, Message, 'inspectionSystemId', '', ExpectedIdLbl, FindInspectionLbl);
        Argument.RaiseCollectedErrors("Bifrost Error Code ori"::MissingParameter, Message);
    end;

    local procedure Refuse(var Argument: Record "Message Argument ori"; ErrorCode: Enum "Bifrost Error Code ori"; Message: Text; Parameter: Text; Received: Text; Expected: Text; NextStep: Text)
    begin
        // Foundation preserves this collection across the Codeunit.Run rollback.
        Argument.AddError(ErrorCode, Message, Parameter, Received, Expected, NextStep);
        Argument.RaiseCollectedErrors(ErrorCode, Message);
    end;

    local procedure RefuseValue(var Argument: Record "Message Argument ori"; ParameterName: Text; Received: Text; Expected: Text)
    begin
        Refuse(Argument, "Bifrost Error Code ori"::InvalidParameter, StrSubstNo(MissingKeyErr, ParameterName), ParameterName, Received, Expected, FixParameterLbl);
    end;

    local procedure ValidateSourceCode(Value: Text; ParameterName: Text; var Argument: Record "Message Argument ori")
    var
        Position: Integer;
    begin
        // The standard buffer stores filters, but this API promises literal codes.
        for Position := 1 to StrLen(Value) do
            if StrPos('|&*?@<>=()''', CopyStr(Value, Position, 1)) > 0 then
                RefuseValue(Argument, ParameterName, Value, ExpectedCodeLbl);
        if StrPos(Value, '..') > 0 then
            RefuseValue(Argument, ParameterName, Value, ExpectedCodeLbl);
    end;

    local procedure ExpectedText(ParameterName: Text): Text
    begin
        case ParameterName of
            'method':
                exit(ExpectedMethodLbl);
            'quantityBasis':
                exit(ExpectedBasisLbl);
            else
                exit(ExpectedTextLbl);
        end;
    end;

    local procedure ReadText(Request: JsonObject; ParameterName: Text; Required: Boolean; MaximumLength: Integer; var Argument: Record "Message Argument ori") Value: Text
    var
        Token: JsonToken;
        Serialized: Text;
    begin
        if not Request.Get(ParameterName, Token) then begin
            if Required then
                Refuse(Argument, "Bifrost Error Code ori"::MissingParameter, StrSubstNo(MissingKeyErr, ParameterName), ParameterName, '', ExpectedText(ParameterName), FixParameterLbl);
            exit('');
        end;
        Token.WriteTo(Serialized);
        if CopyStr(Serialized, 1, 1) <> '"' then
            RefuseValue(Argument, ParameterName, Serialized, ExpectedText(ParameterName));
        Value := Token.AsValue().AsText();
        if Required and (Value = '') then
            Refuse(Argument, "Bifrost Error Code ori"::MissingParameter, StrSubstNo(MissingKeyErr, ParameterName), ParameterName, '', ExpectedText(ParameterName), FixParameterLbl);
        if StrLen(Value) > MaximumLength then
            Refuse(Argument, "Bifrost Error Code ori"::InvalidParameter, StrSubstNo(TooLongErr, ParameterName, MaximumLength), ParameterName, Value, ExpectedLengthLbl, FixParameterLbl);
    end;

    local procedure ReadBoolean(Request: JsonObject; ParameterName: Text; var Argument: Record "Message Argument ori"): Boolean
    var
        Token: JsonToken;
        Serialized: Text;
    begin
        if not Request.Get(ParameterName, Token) then
            exit(false);
        Token.WriteTo(Serialized);
        if not (Serialized in ['true', 'false']) then
            RefuseValue(Argument, ParameterName, Serialized, ExpectedBooleanLbl);
        exit(Token.AsValue().AsBoolean());
    end;

    /// <summary>Returns whether the caller has the inventory disposition capability.</summary>
    procedure IsEnabled(): Boolean
    var
        AccessCapability: Record "Quality Move Access ori";
    begin
        exit(AccessCapability.WritePermission());
    end;

    /// <summary>Returns the standard inspection table.</summary>
    procedure GetFilterTableNo(): Integer
    begin
        exit(Database::"Qlty. Inspection Header");
    end;

    /// <summary>Describes the movement.</summary>
    procedure GetDescription(): Text[250]
    begin
        exit(DescriptionLbl);
    end;

    /// <summary>The operation accepts inbound messages.</summary>
    procedure GetMessageDirection(): Enum "Msg Direction ori"
    begin
        exit(Enum::"Msg Direction ori"::Inbound);
    end;

    /// <summary>Returns translated search terms.</summary>
    procedure GetKeywords(): Text
    var
        KeywordsLbl: Label 'quality, disposition, move inventory, quarantine, failed quantity, passed quantity, reclassification', Comment = 'is-IS=gæði, ráðstöfun, flytja birgðir, sóttkví, fallið magn, staðist magn, endurflokkun';
    begin
        exit(KeywordsLbl);
    end;

    /// <summary>Distinguishes this operation in discovery.</summary>
    procedure GetSelectionDescription(): Text
    begin
        exit(DescriptionLbl);
    end;

    /// <summary>Returns the envelope contract chapter.</summary>
    procedure GetEnvelope(var Envelope: JsonObject): Boolean
    begin
        Envelope.ReadFrom('{"subject":{"use":"notUsed"},"dataRequired":true,"version":"1.0","contentType":"application/json"}');
        exit(true);
    end;

    /// <summary>Returns the target contract chapter.</summary>
    procedure GetTarget(var Target: JsonArray): Boolean
    begin
        Target.ReadFrom('[{"source":"data.inspectionSystemId","form":"GUID","description":"SystemId of exactly one inspection, including its re-inspection."}]');
        exit(true);
    end;

    /// <summary>Returns the parameters contract chapter.</summary>
    procedure GetParameters(var Parameters: JsonArray): Boolean
    var
        ContractMgt: Codeunit "Msg Contract Mgt ori";
        DispositionConfirm: Codeunit "Quality Dispo Confirm ori";
        Parameter: JsonObject;
        AllowedValues: JsonArray;
    begin
        Clear(Parameters);
        Parameter := ContractMgt.Parameter('inspectionSystemId', 'string', true, 'SystemId of the exact inspection.');
        Parameters.Add(Parameter);
        Parameter := ContractMgt.Parameter('quantityBasis', 'string', true, 'Use Microsoft inspection Fail Quantity or Pass Quantity; must be positive.');
        AllowedValues.ReadFrom('["failed","passed"]');
        Parameter.Add('allowed', AllowedValues);
        Parameters.Add(Parameter);
        Parameter := ContractMgt.Parameter('method', 'string', true, 'Standard Microsoft disposition. automatic chooses item or warehouse reclassification.');
        AllowedValues.ReadFrom('["automatic","itemReclassification","warehouseReclassification","movementWorksheet","internalMovement"]');
        Parameter.Add('allowed', AllowedValues);
        Parameters.Add(Parameter);
        Parameter := ContractMgt.Parameter('sourceLocationCode', 'string', false, 'Exact source location, up to 10 characters. No filter syntax. Omitted: Microsoft selects available inventory.');
        Parameters.Add(Parameter);
        Parameter := ContractMgt.Parameter('sourceBinCode', 'string', false, 'Exact source bin, up to 20 characters. No filter syntax. Omitted: Microsoft selects available bins.');
        Parameters.Add(Parameter);
        Parameter := ContractMgt.Parameter('destinationLocationCode', 'string', false, 'Target location, up to 10 characters. Supply at least this or destinationBinCode.');
        Parameters.Add(Parameter);
        Parameter := ContractMgt.Parameter('destinationBinCode', 'string', false, 'Target bin, up to 20 characters. Standard location/bin validation applies.');
        Parameters.Add(Parameter);
        Parameter := ContractMgt.Parameter('postImmediately', 'boolean', false, 'Post item or warehouse reclassification in the same atomic transaction. Worksheet and internal movement only prepare movements.');
        Parameter.Add('default', false);
        Parameters.Add(Parameter);
        Parameter := ContractMgt.Parameter('confirm', 'boolean', true, 'Must be true to authorize creation or posting of inventory movements.');
        Parameters.Add(Parameter);
        Parameter := ContractMgt.Parameter('expectedCount', 'integer', false, 'expectedCount counts the one quality inspection named by inspectionSystemId (1 per call), not the movement lines, movement documents or inventory entries the call creates. Omitting expectedCount reads that count and changes nothing only when Require Confirmation for Irreversible Messages is enabled in Bifrost Setup (on by default). When that setup is disabled, omitting expectedCount can execute the movement.' + ' ' + DispositionConfirm.HelpText());
        Parameters.Add(Parameter);
        exit(true);
    end;

    /// <summary>Returns the response contract chapter.</summary>
    procedure GetResponse(var Response: JsonObject): Boolean
    begin
        Response.ReadFrom('{"contentType":"application/json","fields":[{"name":"status","type":"string","description":"Success."},{"name":"inspectionSystemId","type":"string","description":"Selected inspection SystemId."},{"name":"inspectionNo","type":"string","description":"Inspection number."},{"name":"reinspectionNo","type":"integer","description":"Re-inspection number."},{"name":"method","type":"string","description":"Requested standard movement method."},{"name":"quantityBasis","type":"string","description":"failed or passed."},{"name":"posted","type":"boolean","description":"True only when immediate posting was requested and completed."}]}');
        exit(true);
    end;

    /// <summary>Returns the errors contract chapter.</summary>
    procedure GetErrors(var Errors: JsonArray): Boolean
    var
        DispositionLogMgt: Codeunit "Quality Dispo Log Mgt ori";
    begin
        Errors.ReadFrom('[{"code":"UnknownParameter","when":"An unknown data key is sent.","fix":"Use only declared parameters."},{"code":"MissingParameter","when":"inspectionSystemId is missing or invalid, confirm, method or quantityBasis is missing or empty, or neither destination is sent.","fix":"Send the parameter named in the answer."},{"code":"InvalidParameter","when":"A value has the wrong type, is not allowed, is too long or is a filter, confirm is false, or postImmediately is true for a worksheet or internal movement.","fix":"Correct the parameter named in the answer."},{"code":"PermissionDenied","when":"BIFROST QM Full ori is missing.","fix":"Ask an administrator for BIFROST QM Full ori."},{"code":"RecordNotFound","when":"The inspection does not exist.","fix":"Read the inspection SystemId with Data.Records.Get."},{"code":"PreconditionFailed","when":"Nothing was moved (parameter inspectionSystemId), the failed or passed quantity is zero or less, or the stock is too small when the movement is posted or taken from several bins (parameter quantityBasis; expected names the stock).","fix":"Correct the quantity, the source or the stock."},{"code":"BusinessCentralError","when":"Another Business Central check refuses the movement or its posting.","fix":"Correct the condition named in error. No movement from the failed call remains."}]');
        DispositionLogMgt.AddRepeatError(Errors);
        exit(true);
    end;

    /// <summary>Returns the effect contract chapter.</summary>
    procedure GetEffect(var Effect: JsonObject): Boolean
    begin
        Effect.ReadFrom('{"effect":"irreversible","changes":"Creates item reclassification lines, warehouse reclassification lines, internal movement documents or movement worksheet lines through the standard Qlty. Disposition implementation. Optional immediate posting creates inventory or warehouse entries. A repeated posted call is refused and changes nothing. Standard Quality Management posting normally commits before each line; this wrapper binds standard posting with SetSuppressCommit(true), runs without a Boolean return and prohibits explicit commits for atomic rollback. Success commits once through the isolated wrapper. Omit Commit leaves the transaction to the caller. The expectedCount unit is the one quality inspection named by inspectionSystemId (1 per call), not the movement lines, movement documents or inventory entries the call creates. Foundation appends how to read it without a side effect.","idempotent":false,"permissionSet":"BIFROST QM Full ori","preconditions":["confirm=true.","Caller has Microsoft movement and inventory posting permissions.","Positive inspection Pass Quantity or Fail Quantity and sufficient visible inventory.","Microsoft movement journal batches, locations and bins are configured."]}');
        exit(true);
    end;

    /// <summary>Returns the examples contract chapter.</summary>
    procedure GetExamples(var Examples: JsonArray): Boolean
    begin
        Examples.ReadFrom('[{"title":"Prepare a failed-quantity item reclassification","request":{"type":"Quality.Disposition.MoveInventory","data":{"inspectionSystemId":"00000000-0000-0000-0000-000000000001","quantityBasis":"failed","method":"itemReclassification","destinationLocationCode":"QUARANTINE","confirm":true,"expectedCount":1}},"response":{"status":"Success","inspectionSystemId":"00000000-0000-0000-0000-000000000001","inspectionNo":"QI00001","reinspectionNo":0,"method":"itemReclassification","quantityBasis":"failed","posted":false}}]');
        exit(true);
    end;

    /// <summary>No additional metering chapter is declared.</summary>
    procedure GetMetering(var Metering: JsonObject): Boolean
    begin
        exit(false);
    end;

    /// <summary>No additional related chapter is declared.</summary>
    procedure GetRelated(var Related: JsonArray): Boolean
    begin
        exit(false);
    end;

    /// <summary>No additional workflow chapter is declared.</summary>
    procedure GetWorkflow(var Workflow: JsonObject): Boolean
    begin
        exit(false);
    end;

    /// <summary>Returns the translated overview help chapter.</summary>
    procedure GetOverview(var Overview: Text): Boolean
    var
        HelpLbl: Label 'Moves the failed or passed quantity of one quality inspection through standard Microsoft disposition. Choose item or warehouse reclassification, movement worksheet, internal movement or automatic reclassification. confirm=true is required. expectedCount counts the one quality inspection named by inspectionSystemId (1 per call), not the movement lines, movement documents or inventory entries the call creates. Omitting expectedCount reads that count and changes nothing only when Require Confirmation for Irreversible Messages is enabled in Bifrost Setup (on by default). When that setup is disabled, omitting expectedCount can execute the movement.', Comment = 'is-IS=Flytur fallið eða staðist magn einnar gæðaskoðunar með staðlaðri ráðstöfun Microsoft. Veldu endurflokkun vöru eða vöruhúss, vinnublað flutnings, innri flutning eða sjálfvirka endurflokkun. confirm=true er nauðsynlegt. expectedCount telur eina gæðaskoðun sem inspectionSystemId nefnir (1 fyrir hvert kall), ekki flutningslínurnar, flutningsskjölin eða birgðafærslurnar sem kallið stofnar. Að sleppa expectedCount les þann fjölda og breytir engu aðeins þegar Krefjast staðfestingar fyrir óafturkræf skilaboð er virkt í Uppsetningu Bifröst (virkt sjálfgefið). Þegar sú uppsetning er óvirk getur það að sleppa expectedCount keyrt flutninginn.';
    begin
        Overview := HelpLbl;
        exit(true);
    end;

    /// <summary>Returns the translated notes help chapter.</summary>
    procedure GetNotes(var Notes: Text): Boolean
    var
        DispositionConfirm: Codeunit "Quality Dispo Confirm ori";
        HelpLbl: Label 'Not idempotent: repeating a successful call that only prepares lines adds lines again. A posted call (postImmediately true) is recorded, and the same call sent again is refused with PreconditionFailed and changes nothing; a call with another source, destination, quantity basis, quantity or method is posted. Postings made before this version are not recorded, so a repeat of one of them is not refused. No direct business-field writes bypass Microsoft validation. Immediate posting is atomic across all selected lines; a refusal rolls back journal creation and posting. Internal movement and worksheet prepare only. Normal success commits the isolated transaction; with Omit Commit the caller owns the transaction.', Locked = true;
    begin
        Notes := HelpLbl + ' ' + DispositionConfirm.HelpText();
        exit(true);
    end;
}
