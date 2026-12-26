namespace Origo.Bifrost.QualityManagement;

using Microsoft.Inventory.Transfer;
using Microsoft.QualityManagement.Dispositions;
using Microsoft.QualityManagement.Dispositions.Transfer;
using Microsoft.QualityManagement.Document;

/// <summary>Bound only during one transfer order disposition; puts the requested destination bin on each line and collects the order numbers.</summary>
codeunit 10035301 "Quality Transfer Capture ori"
{
    Access = Internal;
    EventSubscriberInstance = Manual;

    var
        InspectionSystemId: Guid;
        DestinationBinCode: Code[20];
        TransferOrderNos: List of [Code[20]];

    /// <summary>Limits the capture to the requested inspection and names the destination bin, blank when none was sent.</summary>
    procedure Initialize(SystemId: Guid; BinCode: Code[20])
    begin
        InspectionSystemId := SystemId;
        DestinationBinCode := BinCode;
        Clear(TransferOrderNos);
    end;

    /// <summary>Returns the created transfer order numbers in creation order.</summary>
    procedure GetTransferOrderNos(): List of [Code[20]]
    begin
        exit(TransferOrderNos);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Qlty. Disp. Transfer", 'OnAfterCreateTransferLineWithOutboundTracking', '', false, false)]
    local procedure CaptureTransfer(var QltyInspectionHeader: Record "Qlty. Inspection Header"; var TempQuantityToActQltyDispositionBuffer: Record "Qlty. Disposition Buffer" temporary; var TransferHeader: Record "Transfer Header"; var TransferLine: Record "Transfer Line"; var Created: Boolean)
    begin
        if not Created then
            exit;
        if QltyInspectionHeader.SystemId <> InspectionSystemId then
            exit;
        // Microsoft never reads "New Bin Code" and fills the item's default bin instead.
        if DestinationBinCode <> '' then begin
            TransferLine.Validate("Transfer-To Bin Code", DestinationBinCode);
            TransferLine.Modify(true);
        end;
        if not TransferOrderNos.Contains(TransferHeader."No.") then
            TransferOrderNos.Add(TransferHeader."No.");
    end;
}
