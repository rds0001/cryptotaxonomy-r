\name{ct_risk}
\alias{validate_combiner_contract}
\alias{assess_hybrid_kem}
\alias{assess_hybrid_signature}
\alias{common_risk_factors}
\alias{factor_exposure}
\alias{concentration_index}
\alias{compare_diversification}
\alias{portfolio_stress}
\alias{reverse_portfolio_stress}
\title{Hybrid contracts and portfolio concentration}
\description{
Offline functions for hybrid contracts and portfolio concentration. Inputs use exact identifiers from the installed snapshot.
}
\usage{
validate_combiner_contract(contract)
assess_hybrid_kem(contract, states)
assess_hybrid_signature(contract, states)
common_risk_factors(assets)
factor_exposure(assets)
concentration_index(assets)
compare_diversification(before, after)
portfolio_stress(assets, events)
reverse_portfolio_stress(assets, events, target, max_size = 4, limit = 10000)
}
\arguments{
\item{contract}{Named combiner contract including policy, proof, property and guards.}
\item{states}{Named component states such as retained or broken.}
\item{assets}{List of inventory records with unique IDs.}
\item{before}{Portfolio before the change.}
\item{after}{Portfolio after the change.}
\item{events}{Explicit event or factor labels.}
\item{target}{Target identifier or signed literal.}
\item{max_size}{Maximum subset size.}
\item{limit}{Maximum number of subsets to visit.}
}
\details{
\describe{
\item{\code{validate_combiner_contract}}{Require security notion, proof scope and conditions.}
\item{\code{assess_hybrid_kem}}{Assess explicit KEM combiner under component shocks.}
\item{\code{assess_hybrid_signature}}{Assess explicit AND/OR verification policy and shared dependencies.}
\item{\code{common_risk_factors}}{Find shared assumptions and infrastructure dependencies.}
\item{\code{factor_exposure}}{Compute multi-label exposure per factor with weights.}
\item{\code{concentration_index}}{Compute HHI only under defined exclusive or fractional allocation.}
\item{\code{compare_diversification}}{Compare portfolios with explicit denominators and unknowns.}
\item{\code{portfolio_stress}}{Aggregate scoped impacts without double-counting assets.}
\item{\code{reverse_portfolio_stress}}{Bounded minimal event sets for exposure target.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Conditional status, factor exposures, concentration or exposure by asset.
Validation returns TRUE on success and signals invalid input. File exports return the path invisibly.
}
\examples{
factor_exposure(list(list(id = "a", factors = c("A","B"))))
}
