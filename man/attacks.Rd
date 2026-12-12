\name{ct_attacks}
\alias{list_attack_models}
\alias{get_attack_model}
\alias{list_event_types}
\alias{classify_discovery}
\alias{classify_execution}
\alias{attack_targets}
\alias{attack_prerequisites}
\alias{attack_maturity}
\alias{query_shor_scope}
\alias{query_grover_scope}
\title{Descriptive attack models}
\description{
Offline functions for descriptive attack models. Inputs use exact identifiers from the installed snapshot.
}
\usage{
list_attack_models(execution = NULL)
get_attack_model(model)
list_event_types()
classify_discovery(discovery)
classify_execution(execution)
attack_targets(model)
attack_prerequisites(model)
attack_maturity(model)
query_shor_scope(target)
query_grover_scope(bits)
}
\arguments{
\item{execution}{Execution platform label.}
\item{model}{Task model filter or resource model record with dimensions and source.}
\item{discovery}{Discovery provenance, for example human.}
\item{target}{Target identifier or signed literal.}
\item{bits}{Bit length of the ideal search domain.}
}
\details{
\describe{
\item{\code{list_attack_models}}{Catalog descriptive attacks, no execution.}
\item{\code{get_attack_model}}{Return execution platform and target scope.}
\item{\code{list_event_types}}{Classify resource, algorithmic, implementation and operational shocks.}
\item{\code{classify_discovery}}{Separate human and AI-assisted/generated discovery from execution.}
\item{\code{classify_execution}}{Classify classical quantum and hybrid execution.}
\item{\code{attack_targets}}{Retrieve scoped targets and security properties.}
\item{\code{attack_prerequisites}}{Retrieve required model conditions and resources.}
\item{\code{attack_maturity}}{Represent proof, demo, cost and practical maturity independently.}
\item{\code{query_shor_scope}}{Explain problem-specific theoretical and practical implications.}
\item{\code{query_grover_scope}}{Explain query complexity and scope limitations.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Descriptive records or scope labels. No operation is performed.
Validation returns TRUE on success and signals invalid input. File exports return the path invisibly.
}
\examples{
query_grover_scope(128)
}
