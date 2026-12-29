namespace Origo.Bifrost.QualityManagement;

using Microsoft.QualityManagement.Document;
using Origo.Bifrost;

/// <summary>
/// Checks a disposition request before Foundation asks for confirmation. A request that fails these checks gets its own
/// refusal instead of the question. The count is always the one inspection the request names.
/// </summary>
codeunit 10035326 "Quality Dispo Confirm ori"
{
    Access = Internal;
    TableNo = "Message Argument ori";
    InherentEntitlements = X;
    InherentPermissions = X;

    var
        CheckedInspection: Record "Qlty. Inspection Header";
        RequestCheck: Interface "Quality Request Check ori";

    trigger OnRun()
    begin
        RequestCheck.CheckRequest(Rec, CheckedInspection);
    end;

    /// <summary>Counts the inspection of a request that passes the pre-execution checks.</summary>
    /// <param name="NewRequestCheck">The checks of the message type.</param>
    /// <param name="Argument">The caller's request; receives the refusal.</param>
    /// <param name="Count">Receives 1.</param>
    /// <param name="Summary">Receives the inspection number in the caller's language.</param>
    /// <returns>True for a request that passes; false after a refusal.</returns>
    procedure GetConfirmCount(NewRequestCheck: Interface "Quality Request Check ori"; var Argument: Record "Message Argument ori"; var Count: Integer; var Summary: Text): Boolean
    var
        InspectionLbl: Label 'quality inspection %1', Comment = '%1 = inspection number|is-IS=gæðaskoðun %1';
        ReinspectionLbl: Label 'quality inspection %1, re-inspection %2', Comment = '%1 = inspection number, %2 = re-inspection number|is-IS=gæðaskoðun %1, endurskoðun %2';
    begin
        RequestCheck := NewRequestCheck;
        Argument.AssertVersion1();
        Argument.AssertIsLicensed();
        // Isolated as in the execution, so the same error gives the same answer. The execution repeats the checks under its own lock.
        if Argument."Omit Commit" then
            RequestCheck.CheckRequest(Argument, CheckedInspection)
        else
            if not this.Run(Argument) then begin
                RequestCheck.AnswerRefusal(Argument);
                exit(false);
            end;
        Count := 1;
        if CheckedInspection."Re-inspection No." = 0 then
            Summary := StrSubstNo(InspectionLbl, CheckedInspection."No.")
        else
            Summary := StrSubstNo(ReinspectionLbl, CheckedInspection."No.", CheckedInspection."Re-inspection No.");
        exit(true);
    end;

    /// <summary>The help sentence about what the confirmation question promises. Help is English only.</summary>
    procedure HelpText(): Text
    var
        PreviewHelpLbl: Label 'The request is checked before the confirmation question, so a wrong request gets the same refusal with and without expectedCount. ConfirmationRequired means that these checks passed; its error text names the inspection number. It does not guarantee that the call will succeed: Business Central applies its own checks of setup, permissions and stock when the call runs, and can still refuse it.', Locked = true;
    begin
        exit(PreviewHelpLbl);
    end;
}
