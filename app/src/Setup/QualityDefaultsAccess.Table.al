namespace Origo.Bifrost.QualityManagement;

/// <summary>Permission marker for creating the missing Quality Management defaults. The table stores no business rows.</summary>
table 10035288 "Quality Defaults Access ori"
{
    Access = Internal;
    Caption = 'Quality defaults access', Comment = 'is-IS=Aðgangur að sjálfgefinni uppsetningu gæðastjórnunar';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary key', Comment = 'is-IS=Aðallykill';
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}
