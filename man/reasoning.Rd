\name{ct_reasoning}
\alias{validate_rule}
\alias{validate_reduction}
\alias{apply_reduction}
\alias{derive_hardness}
\alias{assess_assurance}
\alias{infer}
\alias{check_consistency}
\alias{explain_fact}
\alias{explain_non_derivation}
\alias{query_assertion_state}
\alias{find_alternative_proofs}
\alias{validate_scenario_overlay}
\title{Conditional inference and explanations}
\description{
Offline functions for conditional inference and explanations. Inputs use exact identifiers from the installed snapshot.
}
\usage{
validate_rule(rule)
validate_reduction(reduction)
apply_reduction(reduction, solver, context)
derive_hardness(reduction, hard, context)
assess_assurance(paths, events)
infer(events, rules = NULL)
check_consistency(result)
explain_fact(result, fact)
explain_non_derivation(result, fact)
query_assertion_state(result, fact)
find_alternative_proofs(result, fact)
validate_scenario_overlay(scenario)
}
\arguments{
\item{rule}{Ground rule with premises, conclusion, id and source.}
\item{reduction}{Directed reduction contract with model and loss information.}
\item{solver}{Problem identifier for the available solver.}
\item{context}{Named list of transfer guards.}
\item{hard}{Problem asserted hard.}
\item{paths}{List of alternative conjunctions of assumptions.}
\item{events}{Explicit event or factor labels.}
\item{rules}{Additional hypothetical ground rules.}
\item{result}{Evaluated scenario with trace and fingerprint.}
\item{fact}{Signed literal to query.}
\item{scenario}{Scenario overlay returned by create_scenario().}
}
\details{
\describe{
\item{\code{validate_rule}}{Check typed DSL, scope and references.}
\item{\code{validate_reduction}}{Check direction, model and resource loss metadata.}
\item{\code{apply_reduction}}{Derive solver implications in permitted direction.}
\item{\code{derive_hardness}}{Propagate hardness only in supported reduction direction.}
\item{\code{assess_assurance}}{Distinguish invalidated proof from demonstrated break.}
\item{\code{infer}}{Compute deterministic bounded fact closure.}
\item{\code{check_consistency}}{Identify contradictory literals and conflict paths.}
\item{\code{explain_fact}}{Return minimal or explicit derivation proof path.}
\item{\code{explain_non_derivation}}{List missing guards or absent rules, not a safety proof.}
\item{\code{query_assertion_state}}{Return supported, refuted, unknown or conflict.}
\item{\code{find_alternative_proofs}}{Retain independent derivations.}
\item{\code{validate_scenario_overlay}}{Verify hypothetical assertions without baseline mutation.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Closure and proof records, assertion state, conditions or lists of missing premises.
Validation returns TRUE on success and signals invalid input. File exports return the path invisibly.
}
\examples{
query_assertion_state(infer("eq:P:BQP"), "eq:P:BPP")
}
