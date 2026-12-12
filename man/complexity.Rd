\name{ct_complexity}
\alias{list_classes}
\alias{class_relation}
\alias{derive_class_closure}
\alias{classify_runtime}
\alias{compare_runtime}
\alias{query_complexity_hypothesis}
\alias{search_decision_relation}
\alias{query_sampling_scope}
\title{Complexity classes and symbolic growth}
\description{
Offline functions for complexity classes and symbolic growth. Inputs use exact identifiers from the installed snapshot.
}
\usage{
list_classes(kind = NULL)
class_relation(left, right, relation = "subset", assumptions = character())
derive_class_closure(assumptions = character())
classify_runtime(expression, variable = "n", n = 2)
compare_runtime(left, right, n, variable = "n")
query_complexity_hypothesis(name, assumption = NULL)
search_decision_relation(problem)
query_sampling_scope(assumption)
}
\arguments{
\item{kind}{Class kind, for example decision or search.}
\item{left}{Left identifier, expression or comparison record.}
\item{right}{Right identifier, expression or comparison record.}
\item{relation}{Requested relation, for example subset or equal.}
\item{assumptions}{Character vector of hypothetical relations such as P=BQP.}
\item{expression}{Symbolic runtime in the supported grammar.}
\item{variable}{Size variable.}
\item{n}{Positive input size for the finite comparison.}
\item{name}{Exact catalog identifier or recognized alias.}
\item{assumption}{Hardness assumption identifier.}
\item{problem}{Problem variant identifier.}
}
\details{
\describe{
\item{\code{list_classes}}{List decision and search classes with typed definitions.}
\item{\code{class_relation}}{Query inclusion/equality/separation without guessing unknowns.}
\item{\code{derive_class_closure}}{Transitive closure of supported inclusions and equalities.}
\item{\code{classify_runtime}}{Classify symbolic growth with explicit size variable and overlap.}
\item{\code{compare_runtime}}{Compare asymptotic and finite toy-model runtimes separately.}
\item{\code{query_complexity_hypothesis}}{Query ETH/SETH and open questions with snapshot status.}
\item{\code{search_decision_relation}}{Inspect explicitly proved search-to-decision connections.}
\item{\code{query_sampling_scope}}{Distinguish decision and sampling claims.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Class records, relation states or runtime comparisons with explicit size assumptions.
Validation returns TRUE on success and signals invalid input. File exports return the path invisibly.
}
\examples{
class_relation("NP", "BQP")
}
