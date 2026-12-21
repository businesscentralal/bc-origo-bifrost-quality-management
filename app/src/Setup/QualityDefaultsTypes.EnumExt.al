namespace Origo.Bifrost.QualityManagement;

using Origo.Bifrost;

/// <summary>Registers Quality.Setup.EnsureDefaults with Foundation.</summary>
enumextension 10035286 "Quality Defaults Types ori" extends "Message Type ori"
{
    value(10035286; "Quality.Setup.EnsureDefaults")
    {
        Caption = 'Quality.Setup.EnsureDefaults', Locked = true;
        Implementation = "Msg Interface ori" = "Quality Defaults Impl ori",
                          "Msg Discovery ori" = "Quality Defaults Impl ori",
                          "Msg Contract ori" = "Quality Defaults Impl ori";
    }
}
