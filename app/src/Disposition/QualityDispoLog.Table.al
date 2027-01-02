namespace Origo.Bifrost.QualityManagement;

using Origo.Bifrost;

/// <summary>
/// One row per posted movement, item tracking or negative adjustment disposition, so that the same posted request is not posted a second time.
/// Written in the posting transaction and closed for generic writes.
/// </summary>
table 10035325 "Quality Dispo Log ori"
{
    Access = Internal;
    Caption = 'Posted quality disposition', Comment = 'is-IS=Bókuð gæðaráðstöfun';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            AutoIncrement = true;
            Caption = 'Entry No.', Comment = 'is-IS=Færslunúmer';
            DataClassification = SystemMetadata;
        }
        field(2; "Inspection SystemId"; Guid)
        {
            Caption = 'Inspection SystemId', Comment = 'is-IS=SystemId skoðunar';
            DataClassification = SystemMetadata;
        }
        field(3; "Message Type"; Enum "Message Type ori")
        {
            Caption = 'Message type', Comment = 'is-IS=Skeytategund';
            DataClassification = SystemMetadata;
        }
        field(4; "Quantity Basis"; Text[10])
        {
            Caption = 'Quantity basis', Comment = 'is-IS=Magngrunnur';
        }
        field(5; Quantity; Decimal)
        {
            Caption = 'Quantity', Comment = 'is-IS=Magn';
            DecimalPlaces = 0 : 5;
        }
        field(6; "Method"; Text[30])
        {
            Caption = 'Method', Comment = 'is-IS=Aðferð';
        }
        field(7; "Source Location Code"; Code[10])
        {
            Caption = 'Source location code', Comment = 'is-IS=Kóti upprunabirgðageymslu';
        }
        field(8; "Source Bin Code"; Code[20])
        {
            Caption = 'Source bin code', Comment = 'is-IS=Kóti upprunahólfs';
        }
        field(9; "Destination Location Code"; Code[10])
        {
            Caption = 'Destination location code', Comment = 'is-IS=Kóti móttökubirgðageymslu';
        }
        field(10; "Destination Bin Code"; Code[20])
        {
            Caption = 'Destination bin code', Comment = 'is-IS=Kóti móttökuhólfs';
        }
        field(11; "New Lot No."; Code[50])
        {
            Caption = 'New lot no.', Comment = 'is-IS=Nýtt lotunúmer';
        }
        field(12; "New Serial No."; Code[50])
        {
            Caption = 'New serial no.', Comment = 'is-IS=Nýtt raðnúmer';
        }
        field(13; "New Package No."; Code[50])
        {
            Caption = 'New package no.', Comment = 'is-IS=Nýtt pakkanúmer';
        }
        field(14; "New Expiration Date"; Date)
        {
            Caption = 'New expiration date', Comment = 'is-IS=Ný fyrningardagsetning';
        }
        field(15; "Posted At"; DateTime)
        {
            Caption = 'Posted at', Comment = 'is-IS=Bókað';
            DataClassification = SystemMetadata;
        }
        field(16; "Reason Code"; Code[10])
        {
            Caption = 'Reason code', Comment = 'is-IS=Ástæðukóði';
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(Inspection; "Inspection SystemId", "Message Type")
        {
        }
    }
}
