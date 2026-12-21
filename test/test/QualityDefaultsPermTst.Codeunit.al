namespace Origo.Bifrost.QualityManagement.Test;

using Microsoft.QualityManagement.Configuration;
using Microsoft.QualityManagement.Setup;
using Origo.Bifrost;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>Issue 21, AC05: role matrix for Quality.Setup.EnsureDefaults with the restricted permission sets.</summary>
codeunit 97298 "Quality Defaults Perm Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        LowerPermissions: Codeunit "Library - Lower Permissions";

    /// <summary>The read role and the base role cannot execute the action; the Full roles can.</summary>
    [Test]
    procedure Scenario_AC05_RoleMatrix_IsEnabled()
    begin
        // Story #21, AC05 | Time: no date-dependent inputs | Risk: permissions restored
        Assert.IsFalse(IsEnabledFor('BIFROST QM Read ori'), 'The read role must not authorize the action.');
        Assert.IsFalse(IsEnabledFor('BIFROST Quality ori'), 'The base role must not authorize the action.');
        Assert.IsTrue(IsEnabledFor('BIFROST QM Full ori'), 'The app Full role must authorize the action.');
        Assert.IsTrue(IsEnabledFor('BIFROST Full ori'), 'Foundation Full must include the app grant.');
    end;

    /// <summary>A read caller is refused with PermissionDenied and nothing changes.</summary>
    [Test]
    procedure Scenario_AC05_ReadCaller_Refused()
    var
        Response: JsonObject;
    begin
        // Story #21, AC05 | Time: no date-dependent inputs | Risk: permissions restored
        Response := InvokeAs('BIFROST QM Read ori', '');
        Assert.AreEqual('PermissionDenied', Response.GetText('code'), Format(Response));
    end;

    /// <summary>The app Full role without number series write access is refused before any change and names the extra role.</summary>
    [Test]
    procedure Scenario_AC05_FullWithoutSeries_Refused()
    var
        QualitySetup: Record "Qlty. Management Setup";
        Response: JsonObject;
        SetupExisted: Boolean;
    begin
        // Story #21, AC05 (ruling 3) | Time: no date-dependent inputs | Risk: permissions restored
        LowerPermissions.SetOutsideO365Scope();
        SetupExisted := QualitySetup.Get();
        Response := InvokeAs('BIFROST QM Full ori', '');
        Assert.AreEqual('PermissionDenied', Response.GetText('code'), Format(Response));
        Assert.IsTrue(Format(Response).Contains('D365 BUS FULL ACCESS'), Format(Response));
        Assert.AreEqual(SetupExisted, QualitySetup.Get(), 'A refusal must change nothing.');
    end;

    /// <summary>The app Full role plus a base role with number series access runs; QltyMgmt - Admin comes from BIFROST QM Full ori.</summary>
    [Test]
    procedure Scenario_AC05_FullWithSeries_Succeeds()
    var
        AutoConfigure: Codeunit "Qlty. Auto Configure";
        Response: JsonObject;
    begin
        // Story #21, AC05 (ruling 3) | Time: no date-dependent inputs | Risk: permissions restored, nothing missing so nothing created
        LowerPermissions.SetOutsideO365Scope();
        AutoConfigure.EnsureBasicSetupExists(false);
        Response := InvokeAs('BIFROST QM Full ori', 'D365 BUS FULL ACCESS');
        Assert.AreEqual('Success', Response.GetText('status'), Format(Response));
    end;

    local procedure IsEnabledFor(RoleId: Code[20]) Enabled: Boolean
    var
        Impl: Interface "Msg Interface ori";
    begin
        Impl := Enum::"Message Type ori"::"Quality.Setup.EnsureDefaults";
        LowerPermissions.SetExactPermissionSet(RoleId);
        Enabled := Impl.IsEnabled();
        LowerPermissions.SetOutsideO365Scope();
    end;

    local procedure InvokeAs(RoleId: Code[20]; ExtraRoleId: Code[20]) Response: JsonObject
    var
        Setup: Record "Setup ori";
        Dispatcher: Codeunit "Dispatcher ori";
        Request: BigText;
        ResponseContent: BigText;
        ResponseType: Text[100];
        ResponseText: Text;
    begin
        LowerPermissions.SetOutsideO365Scope();
        Setup.InsertIfNotExists();
        LowerPermissions.SetExactPermissionSet('BIFROST API ori');
        LowerPermissions.AddPermissionSet(RoleId);
        if ExtraRoleId <> '' then
            LowerPermissions.AddPermissionSet(ExtraRoleId);
        Request.AddText('{"expectedCount":0}');
        Dispatcher.Execute(Enum::"Message Type ori"::"Quality.Setup.EnsureDefaults", Enum::"Message Version ori"::"1.0", '', 'issue21-permissions', 'application/json', Request, ResponseContent, ResponseType, true);
        ResponseContent.GetSubText(ResponseText, 1);
        LowerPermissions.SetOutsideO365Scope();
        Response.ReadFrom(ResponseText);
    end;
}
