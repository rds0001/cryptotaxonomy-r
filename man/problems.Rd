\name{ct_problems}
\alias{list_problems}
\alias{get_problem_variant}
\alias{list_assumptions}
\alias{get_assumption}
\alias{query_problem_relations}
\alias{compare_problem_variants}
\alias{assumption_dependencies}
\alias{problem_solver_scope}
\title{Problem variants and hardness assumptions}
\description{
Offline functions for problem variants and hardness assumptions. Inputs use exact identifiers from the installed snapshot.
}
\usage{
list_problems(family = NULL, model = NULL, distribution = NULL)
get_problem_variant(problem)
list_assumptions(family = NULL, adversary = "classical")
get_assumption(problem, adversary = "classical")
query_problem_relations(problem, direction = "left")
compare_problem_variants(left, right)
assumption_dependencies(problem)
problem_solver_scope(problem, parameters = NULL)
}
\arguments{
\item{family}{Mathematical family filter.}
\item{model}{Task model filter or resource model record with dimensions and source.}
\item{distribution}{Input distribution filter.}
\item{problem}{Problem variant identifier.}
\item{adversary}{Execution model of the adversary.}
\item{direction}{Direction filter for a relation.}
\item{left}{Left identifier, expression or comparison record.}
\item{right}{Right identifier, expression or comparison record.}
\item{parameters}{Exact parameter scope.}
}
\details{
\describe{
\item{\code{list_problems}}{Filter problem variants by family, model and distribution.}
\item{\code{get_problem_variant}}{Describe parameters, exact/approximate and input distribution.}
\item{\code{list_assumptions}}{List typed hardness assumptions and evidence status.}
\item{\code{get_assumption}}{Return scope and supporting references.}
\item{\code{query_problem_relations}}{Find applicable directed reductions.}
\item{\code{compare_problem_variants}}{Explain scope compatibility or difference.}
\item{\code{assumption_dependencies}}{Find necessary and alternative assumptions without inversion.}
\item{\code{problem_solver_scope}}{Map explicit solver claims to supported problem instances.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Problem records, scoped assumptions or directed relations.
Validation returns TRUE on success and signals invalid input. File exports return the path invisibly.
}
\examples{
get_problem_variant("SVP")
}
