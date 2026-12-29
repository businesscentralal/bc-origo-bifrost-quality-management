namespace Origo.Bifrost.QualityManagement;

using Microsoft.QualityManagement.Permissions;

/// <summary>
/// Grants inspection creation, finish, reopen, template copy, test-value, purchase-return, inventory and item tracking disposition execution, app write capabilities and Microsoft Quality Admin and Inspector permissions; other Microsoft business-data permissions remain required.
/// Microsoft ReopenInspection still requires the Quality Admin role, or SUPER, to be assigned to the user.
/// With Quality Admin write access, Microsoft offers to assign a modified inspection to the user in interactive sessions,
/// which reads the user's own My Notifications setting; the read grant lets finish run under this role alone.
/// </summary>
permissionset 10035237 "BIFROST QM Full ori"
{
    Assignable = true;
    Access = Public;
    Caption = 'Bifrost Quality Full', MaxLength = 30, Comment = 'is-IS=Bifröst - gæði fullur aðgangur';
    IncludedPermissionSets = "BIFROST Quality ori", "BIFROST QM Read ori", "QltyMgmt - Admin", "QltyMgmt - Inspector", "BIFROST QM Notify ori", "BIFROST QM Schedule ori";
    Permissions = tabledata "Quality Schedule Access ori" = RIMD,
        codeunit "Quality Picture Impl ori" = X,
        codeunit "Quality Picture Proc ori" = X,
        table "Quality Picture Access ori" = X,
        tabledata "Quality Picture Access ori" = RIMD,
        codeunit "Quality Create Impl ori" = X,
        codeunit "Quality Create Context ori" = X,
        codeunit "Quality Set Value Impl ori" = X,
        table "Quality Write Access ori" = X,
        tabledata "Quality Write Access ori" = RIMD,
        codeunit "Quality Reopen Impl ori" = X,
        table "Quality Reopen Access ori" = X,
        tabledata "Quality Reopen Access ori" = RIMD,
        codeunit "Quality Purch Return Impl ori" = X,
        codeunit "Quality Return Receipt ori" = X,
        table "Quality Return Access ori" = X,
        tabledata "Quality Return Access ori" = RIMD,
        table "Qlty Finish Access ori" = X,
        tabledata "Qlty Finish Access ori" = RIMD,
        codeunit "Qlty Insp Finish Ctr ori" = X,
        codeunit "Qlty Insp Finish Impl ori" = X,
        codeunit "Qlty Insp Finish Proc ori" = X,
        codeunit "Quality PutAway Impl ori" = X,
        codeunit "Quality PutAway Receipt ori" = X,
        table "Quality PutAway Access ori" = X,
        tabledata "Quality PutAway Access ori" = RIMD,
        codeunit "Quality Move Impl ori" = X,
        codeunit "Quality Move Posting ori" = X,
        codeunit "Quality Dispo Log Mgt ori" = X,
        table "Quality Dispo Log ori" = X,
        tabledata "Quality Dispo Log ori" = RI,
        table "Quality Move Access ori" = X,
        tabledata "Quality Move Access ori" = RIMD,
        codeunit "Quality Neg Adj Impl ori" = X,
        codeunit "Quality Quantity Limit ori" = X,
        codeunit "Quality Dispo Confirm ori" = X,
        codeunit "Quality Native Refusal ori" = X,
        table "Quality Neg Adj Access ori" = X,
        tabledata "Quality Neg Adj Access ori" = RIMD,
        codeunit "Quality Track Impl ori" = X,
        table "Quality Track Access ori" = X,
        tabledata "Quality Track Access ori" = RIMD,
        codeunit "Quality Transfer Impl ori" = X,
        codeunit "Quality Transfer Capture ori" = X,
        table "Quality Transfer Access ori" = X,
        tabledata "Quality Transfer Access ori" = RIMD,
        table "Quality Reinspect Access ori" = X,
        tabledata "Quality Reinspect Access ori" = RIMD,
        codeunit "Quality Copy Impl ori" = X,
        table "Quality Copy Access ori" = X,
        tabledata "Quality Copy Access ori" = RIMD,
        codeunit "Quality Defaults Impl ori" = X,
        table "Quality Defaults Access ori" = X,
        tabledata "Quality Defaults Access ori" = RIMD;
}
