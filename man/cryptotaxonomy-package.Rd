\name{cryptotaxonomy-package}
\alias{cryptotaxonomy-package}
\alias{cryptotaxonomy}
\docType{package}
\title{Cryptographic Taxonomy and Post-Quantum Risk Scenarios}
\description{
Inspect cryptographic dependencies and compare conditional scenarios
using an offline reference catalog. No cryptographic operations or
network scans are performed.
}
\details{
Start with \code{\link{list_schemes}} and \code{\link{get_parameter_set}}.
Use \code{\link{infer}} for a hypothetical event and
\code{\link{explain_fact}} to inspect its premises. An unknown result
leaves the question open. A conflict rejects the scenario.

Use \code{\link{normalize_cbom}} to map a local inventory and
\code{\link{portfolio_stress}} to count shared exposure once per asset.
Scenario literals only match inventory factors with identical labels.
The user chooses the mapping and weights.

The installed guide is available at
\code{system.file("guide", "Guide.md", package = "cryptotaxonomy")}.
}
\examples{
case <- infer("eq:P:BQP")
query_assertion_state(case, "eq:P:BPP")
query_assertion_state(case, "eq:P:NP")
file <- system.file("examples", "cbom.json", package = "cryptotaxonomy")
inventory_coverage(normalize_cbom(load_cbom(file)))
}
\keyword{package}
