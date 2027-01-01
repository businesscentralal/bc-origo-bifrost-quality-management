namespace Origo.Bifrost.QualityManagement.Test;

using Microsoft.QualityManagement.Configuration.Result;
using Microsoft.QualityManagement.Configuration.Template;
using Origo.Bifrost.QualityManagement;

/// <summary>Issue 96: a template copy caller who may insert but not modify template headers.</summary>
permissionset 97286 "QM Copy Insert ori"
{
    Assignable = true;
    Caption = 'Copy insert-only test', Locked = true;
    IncludedPermissionSets = "BIFROST Quality ori";
    Permissions = codeunit "Quality Copy Impl ori" = X,
        table "Quality Copy Access ori" = X,
        tabledata "Quality Copy Access ori" = RIMD,
        tabledata "Qlty. Inspection Template Hdr." = RI,
        tabledata "Qlty. Inspection Template Line" = RIMD,
        tabledata "Qlty. I. Result Condit. Conf." = RIMD;
}
