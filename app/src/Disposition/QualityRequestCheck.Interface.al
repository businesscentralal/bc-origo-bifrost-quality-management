namespace Origo.Bifrost.QualityManagement;

using Microsoft.QualityManagement.Document;
using Origo.Bifrost;

/// <summary>
/// The checks a disposition runs on a request before it changes anything. The confirmation question and the
/// execution use the same procedures, so both give the same refusal.
/// </summary>
interface "Quality Request Check ori"
{
    Access = Internal;

    /// <summary>Raises the refusal of the first check that fails. Reads only; never runs the disposition.</summary>
    /// <param name="Argument">The caller's request; carries the coded refusal.</param>
    /// <param name="Inspection">Receives the inspection the request names.</param>
    procedure CheckRequest(var Argument: Record "Message Argument ori"; var Inspection: Record "Qlty. Inspection Header")

    /// <summary>Answers the last error of an isolated run, after its rollback.</summary>
    /// <param name="Argument">Receives the finished refusal.</param>
    procedure AnswerRefusal(var Argument: Record "Message Argument ori")
}
