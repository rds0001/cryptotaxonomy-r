\name{ct_schemes}
\alias{list_primitives}
\alias{list_schemes}
\alias{get_scheme}
\alias{list_parameter_sets}
\alias{get_parameter_set}
\alias{resolve_alias}
\alias{list_security_properties}
\alias{scheme_assumptions}
\alias{compare_security_categories}
\alias{standard_status}
\alias{query_information_theoretic}
\alias{compare_scheme_families}
\title{Cryptographic schemes and parameter sets}
\description{
Offline functions for cryptographic schemes and parameter sets. Inputs use exact identifiers from the installed snapshot.
}
\usage{
list_primitives(functionality = NULL)
list_schemes(family = NULL, primitive = NULL)
get_scheme(scheme)
list_parameter_sets(scheme = NULL)
get_parameter_set(parameter)
resolve_alias(name)
list_security_properties()
scheme_assumptions(scheme, goal)
compare_security_categories(left, right)
standard_status(scheme, as_of = NULL)
query_information_theoretic(scheme)
compare_scheme_families(left, right)
}
\arguments{
\item{functionality}{Primitive functionality filter.}
\item{family}{Mathematical family filter.}
\item{primitive}{Primitive type filter.}
\item{scheme}{Catalog scheme identifier.}
\item{parameter}{Parameter set identifier.}
\item{name}{Exact catalog identifier or recognized alias.}
\item{goal}{Security goal identifier.}
\item{left}{Left identifier, expression or comparison record.}
\item{right}{Right identifier, expression or comparison record.}
\item{as_of}{ISO date YYYY-MM-DD.}
}
\details{
\describe{
\item{\code{list_primitives}}{Enumerate primitives by functionality.}
\item{\code{list_schemes}}{List schemes by mathematical family and security purpose.}
\item{\code{get_scheme}}{Retrieve versioned scheme metadata.}
\item{\code{list_parameter_sets}}{List sourced parameter variants and statuses.}
\item{\code{get_parameter_set}}{Resolve exact parameters and units.}
\item{\code{resolve_alias}}{Resolve historical names without collapsing distinct versions.}
\item{\code{list_security_properties}}{List security notions with models and plain-language definitions.}
\item{\code{scheme_assumptions}}{Retrieve proof and heuristic assumptions per property.}
\item{\code{compare_security_categories}}{Compare sourced nominal strength categories without false equivalence.}
\item{\code{standard_status}}{Query standards versus draft, candidate, withdrawn or historical.}
\item{\code{query_information_theoretic}}{Describe OTP or QKD security and required assumptions.}
\item{\code{compare_scheme_families}}{Compare families with explicit non-equivalence.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Scheme records, parameters, status labels or conditional assumptions.
Validation returns TRUE on success and signals invalid input. File exports return the path invisibly.
}
\examples{
get_parameter_set("ML-KEM-768")
}
