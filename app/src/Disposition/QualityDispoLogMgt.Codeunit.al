namespace Origo.Bifrost.QualityManagement;

using Microsoft.QualityManagement.Dispositions;
using Microsoft.QualityManagement.Document;
using Origo.Bifrost;

/// <summary>
/// Refuses a posted disposition that was posted before (#90, #99). The item ledger cannot answer that: its document number can
/// come from the journal batch number series, so the app keeps its own record.
/// </summary>
codeunit 10035327 "Quality Dispo Log Mgt ori"
{
    Access = Internal;
    InherentPermissions = X;
    InherentEntitlements = X;

    var
        AlreadyPostedErr: Label 'This disposition was already posted on %1. Nothing is posted.', Comment = '%1 = date and time of the first posting|is-IS=Þessi ráðstöfun var þegar bókuð %1. Ekkert er bókað.';
        ExpectedNewLbl: Label 'a disposition that has not been posted', Comment = 'is-IS=ráðstöfun sem hefur ekki verið bókuð';
        NextStepLbl: Label 'Read the item ledger entries of item %1. If the same quantity must really be moved or changed once more, post it in the reclassification journal in Business Central.', Comment = '%1 = item number|is-IS=Lestu birgðafærslur vörunnar %1. Ef færa eða breyta þarf sama magni einu sinni enn skaltu bóka það í endurflokkunarbókinni í Business Central.';
        ContractNextStepLbl: Label 'Read the item ledger entries of the item. If the same quantity must really be moved or changed once more, post it in the reclassification journal in Business Central.', Comment = 'is-IS=Lestu birgðafærslur vörunnar. Ef færa eða breyta þarf sama magni einu sinni enn skaltu bóka það í endurflokkunarbókinni í Business Central.';
        WriteOffNextStepLbl: Label 'Read the item ledger entries of item %1. If the same quantity must really be written off once more, post a negative adjustment in the item journal in Business Central.', Comment = '%1 = item number|is-IS=Lestu birgðafærslur vörunnar %1. Ef afskrifa þarf sama magn einu sinni enn skaltu bóka neikvæða leiðréttingu í birgðabókinni í Business Central.';

    /// <summary>Raises a typed refusal when the same posted disposition of the inspection is already recorded. The caller holds UpdLock on the inspection.</summary>
    procedure AssertNotPosted(var Argument: Record "Message Argument ori"; Inspection: Record "Qlty. Inspection Header"; Disposition: Record "Quality Dispo Log ori")
    var
        Posted: Record "Quality Dispo Log ori";
        Message: Text;
    begin
        Posted.SetCurrentKey("Inspection SystemId", "Message Type");
        Posted.SetRange("Inspection SystemId", Disposition."Inspection SystemId");
        Posted.SetRange("Message Type", Disposition."Message Type");
        Posted.SetRange("Quantity Basis", Disposition."Quantity Basis");
        Posted.SetRange(Quantity, Disposition.Quantity);
        Posted.SetRange("Method", Disposition."Method");
        Posted.SetRange("Source Location Code", Disposition."Source Location Code");
        Posted.SetRange("Source Bin Code", Disposition."Source Bin Code");
        Posted.SetRange("Destination Location Code", Disposition."Destination Location Code");
        Posted.SetRange("Destination Bin Code", Disposition."Destination Bin Code");
        Posted.SetRange("New Lot No.", Disposition."New Lot No.");
        Posted.SetRange("New Serial No.", Disposition."New Serial No.");
        Posted.SetRange("New Package No.", Disposition."New Package No.");
        Posted.SetRange("New Expiration Date", Disposition."New Expiration Date");
        Posted.SetRange("Reason Code", Disposition."Reason Code");
        if not Posted.FindFirst() then
            exit;
        Message := StrSubstNo(AlreadyPostedErr, Posted."Posted At");
        // Foundation preserves this collection across the Codeunit.Run rollback.
        Argument.AddError("Bifrost Error Code ori"::PreconditionFailed, Message, 'inspectionSystemId', Inspection."No.", ExpectedNewLbl, NextStep(Disposition, Inspection."Source Item No."));
        Argument.RaiseCollectedErrors("Bifrost Error Code ori"::PreconditionFailed, Message);
    end;

    // A write-off is repeated in the item journal, the other dispositions in the reclassification journal.
    local procedure NextStep(Disposition: Record "Quality Dispo Log ori"; ItemNo: Code[20]): Text
    begin
        if Disposition."Message Type" = Disposition."Message Type"::"Quality.Disposition.CreateNegativeAdjustment" then
            exit(StrSubstNo(WriteOffNextStepLbl, ItemNo));
        exit(StrSubstNo(NextStepLbl, ItemNo));
    end;

    /// <summary>Records a posted disposition in the posting transaction.</summary>
    procedure RecordPosted(var Disposition: Record "Quality Dispo Log ori")
    begin
        Disposition."Entry No." := 0;
        Disposition."Posted At" := CurrentDateTime();
        Disposition.Insert(false);
    end;

    /// <summary>Returns the record of the requested disposition: every value that makes two posted calls the same.</summary>
    procedure Describe(var Disposition: Record "Quality Dispo Log ori"; Inspection: Record "Qlty. Inspection Header"; TempInstruction: Record "Qlty. Disposition Buffer" temporary; QuantityBasis: Text; Method: Text)
    begin
        Disposition.Init();
        Disposition."Inspection SystemId" := Inspection.SystemId;
        Disposition."Quantity Basis" := CopyStr(QuantityBasis, 1, MaxStrLen(Disposition."Quantity Basis"));
        case TempInstruction."Quantity Behavior" of
            TempInstruction."Quantity Behavior"::"Specific Quantity":
                Disposition.Quantity := TempInstruction."Qty. To Handle (Base)";
            TempInstruction."Quantity Behavior"::"Passed Quantity":
                Disposition.Quantity := Inspection."Pass Quantity";
            else
                Disposition.Quantity := Inspection."Fail Quantity";
        end;
        Disposition."Method" := CopyStr(Method, 1, MaxStrLen(Disposition."Method"));
        Disposition."Source Location Code" := CopyStr(TempInstruction."Location Filter", 1, MaxStrLen(Disposition."Source Location Code"));
        Disposition."Source Bin Code" := CopyStr(TempInstruction."Bin Filter", 1, MaxStrLen(Disposition."Source Bin Code"));
        Disposition."Destination Location Code" := TempInstruction."New Location Code";
        Disposition."Destination Bin Code" := TempInstruction."New Bin Code";
        Disposition."New Lot No." := TempInstruction."New Lot No.";
        Disposition."New Serial No." := TempInstruction."New Serial No.";
        Disposition."New Package No." := TempInstruction."New Package No.";
        Disposition."New Expiration Date" := TempInstruction."New Expiration Date";
        Disposition."Reason Code" := TempInstruction."Reason Code";
    end;

    /// <summary>Adds the refusal of a repeated posted call to the errors chapter.</summary>
    procedure AddRepeatError(var Errors: JsonArray)
    var
        Contract: Codeunit "Msg Contract Mgt ori";
    begin
        Errors.Add(Contract.ErrorEntry("Bifrost Error Code ori"::PreconditionFailed, StrSubstNo(AlreadyPostedErr, '{postedAt}'), ContractNextStepLbl));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Message Argument ori", OnAfterIsTableWriteRestrictedForDataRecords, '', false, false)]
    local procedure CloseForGenericWrites(TableNo: Integer; var IsRestricted: Boolean)
    begin
        if TableNo = Database::"Quality Dispo Log ori" then
            IsRestricted := true;
    end;
}
