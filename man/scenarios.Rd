\name{ct_scenarios}
\alias{create_scenario}
\alias{evaluate_scenario}
\alias{compare_scenarios}
\alias{combine_scenarios}
\alias{list_affected_schemes}
\alias{list_invalidated_assumptions}
\alias{list_remaining_unknowns}
\alias{reverse_stress}
\alias{scenario_sensitivity}
\alias{explain_scenario}
\alias{replay_scenario}
\title{Scenarios and reverse stress}
\description{
Offline functions for scenarios and reverse stress. Inputs use exact identifiers from the installed snapshot.
}
\usage{
create_scenario(events, discovery = "human", resources = NULL)
evaluate_scenario(scenario, rules = NULL)
compare_scenarios(left, right, rules = NULL)
combine_scenarios(left, right, rules = NULL)
list_affected_schemes(result)
list_invalidated_assumptions(result)
list_remaining_unknowns(result, queries)
reverse_stress(target, universe, rules = NULL, max_size = NULL, limit = 10000)
scenario_sensitivity(scenario, events, rules = NULL)
explain_scenario(result)
replay_scenario(result)
}
\arguments{
\item{events}{Explicit event or factor labels.}
\item{discovery}{Discovery provenance, for example human.}
\item{resources}{Named integer budgets by unit.}
\item{scenario}{Scenario overlay returned by create_scenario().}
\item{rules}{Additional hypothetical ground rules.}
\item{left}{Left identifier, expression or comparison record.}
\item{right}{Right identifier, expression or comparison record.}
\item{result}{Evaluated scenario with trace and fingerprint.}
\item{queries}{Signed literals to report.}
\item{target}{Target identifier or signed literal.}
\item{universe}{Finite vector of candidate events.}
\item{max_size}{Maximum subset size.}
\item{limit}{Maximum number of subsets to visit.}
}
\details{
\describe{
\item{\code{create_scenario}}{Create immutable assumption and resource overlay.}
\item{\code{evaluate_scenario}}{Return scoped independent consequence axes.}
\item{\code{compare_scenarios}}{Compare consequences and assumptions across same or explicit snapshots.}
\item{\code{combine_scenarios}}{Merge overlays with conflict detection.}
\item{\code{list_affected_schemes}}{Report affected properties and parameters by consequence type.}
\item{\code{list_invalidated_assumptions}}{Report assurance loss with proof path.}
\item{\code{list_remaining_unknowns}}{Report unproven consequences and missing conditions.}
\item{\code{reverse_stress}}{Find bounded minimal sufficient event sets with coverage limits.}
\item{\code{scenario_sensitivity}}{Vary explicit event or resource assumptions.}
\item{\code{explain_scenario}}{Provide evidence, hypothesis and scope traces.}
\item{\code{replay_scenario}}{Reproduce result from pinned snapshot and input fingerprint.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Overlay, evaluated result, differences, selected facts or bounded minimal event sets.
Validation returns TRUE on success and signals invalid input. File exports return the path invisibly.
}
\examples{
list_affected_schemes(evaluate_scenario(create_scenario("practical:ECDLP:P-256")))
}
