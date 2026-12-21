namespace Origo.Bifrost.QualityManagement;

/// <summary>
/// Grants Quality Management registration and capability discovery without write access or Microsoft business data.
/// </summary>
permissionset 10035236 "BIFROST Quality ori"
{
    Assignable = true;
    Access = Public;
    Caption = 'Bifrost Quality Management', MaxLength = 30, Comment = 'is-IS=Bifröst - gæðastjórnun';
    Permissions = codeunit "Quality Schedule Impl ori" = X,
        codeunit "Quality Schedule Contract ori" = X,
        table "Quality Schedule Access ori" = X,
        tabledata "Quality Schedule Access ori" = R,
        codeunit "Quality Picture Impl ori" = X,
        codeunit "Quality Picture Proc ori" = X,
        table "Quality Picture Access ori" = X,
        tabledata "Quality Picture Access ori" = R,
        codeunit "Quality Registration ori" = X,
        codeunit "Quality Defaults Impl ori" = X,
        table "Quality Defaults Access ori" = X,
        tabledata "Quality Defaults Access ori" = R,
        table "Quality Reinspect Access ori" = X,
        tabledata "Quality Reinspect Access ori" = R,
        codeunit "Quality Reinspect Impl ori" = X,
        codeunit "Quality Reinspect Proc ori" = X,
        codeunit "Quality Reopen Impl ori" = X,
        table "Quality Reopen Access ori" = X,
        tabledata "Quality Reopen Access ori" = R,
        codeunit "Quality Copy Impl ori" = X,
        table "Quality Copy Access ori" = X,
        tabledata "Quality Copy Access ori" = R,
        codeunit "Quality Report Impl ori" = X,
        codeunit "Quality Report Proc ori" = X;
}
