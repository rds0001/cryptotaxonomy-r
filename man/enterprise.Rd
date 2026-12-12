\name{ct_enterprise}
\alias{map_business_exposure}
\alias{assess_hndl}
\alias{assess_mosca}
\alias{assess_authenticity_horizon}
\alias{prioritize_migration}
\alias{migration_dependency_plan}
\alias{compare_migration_options}
\alias{assess_residual_risk}
\alias{report_governance}
\alias{make_synthetic_inventory}
\title{Business exposure and migration planning}
\description{
Offline functions for business exposure and migration planning. Inputs use exact identifiers from the installed snapshot.
}
\usage{
map_business_exposure(assets, events, property = NULL)
assess_hndl(lifetime, capability, archived)
assess_mosca(x, y, z)
assess_authenticity_horizon(signature, anchor, capability)
prioritize_migration(assets, weights)
migration_dependency_plan(dependencies)
compare_migration_options(assets, events, options)
assess_residual_risk(assets, events, replacements)
report_governance(assets, events)
make_synthetic_inventory()
}
\arguments{
\item{assets}{List of inventory records with unique IDs.}
\item{events}{Explicit event or factor labels.}
\item{property}{Exact security goal filter.}
\item{lifetime}{Required lifetime in the chosen time unit.}
\item{capability}{Hypothetical capability horizon.}
\item{archived}{Logical archival assumption or NULL for unknown.}
\item{x}{Required confidentiality duration.}
\item{y}{Migration duration in the same unit.}
\item{z}{Assumed capability horizon in the same unit.}
\item{signature}{Logical signature compromise event.}
\item{anchor}{Logical trust anchor event or verification horizon as applicable.}
\item{weights}{Named policy weights.}
\item{dependencies}{Named list of prerequisite IDs by change.}
\item{options}{List of hypothetical changes with duration, cost and replacements.}
\item{replacements}{Named list of replacement factors by asset ID.}
}
\details{
\describe{
\item{\code{map_business_exposure}}{Trace property-specific impact to local assets and business roles.}
\item{\code{assess_hndl}}{Evaluate archival and future capability assumptions.}
\item{\code{assess_mosca}}{Evaluate X+Y>Z using explicit horizons and unknown handling.}
\item{\code{assess_authenticity_horizon}}{Evaluate signature and trust-anchor lifetime separately.}
\item{\code{prioritize_migration}}{Rank options with explicit policy and user weights.}
\item{\code{migration_dependency_plan}}{Compute local dependency-constrained plan, no execution.}
\item{\code{compare_migration_options}}{Compare residual exposure and resource tradeoffs.}
\item{\code{assess_residual_risk}}{Assess remaining exposures after hypothetical migration.}
\item{\code{report_governance}}{Generate local evidence-linked report.}
\item{\code{make_synthetic_inventory}}{Generate deterministic fictitious profiles.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Conditional status, exposure records, rankings, ordered waves or a governance report.
Validation returns TRUE on success and signals invalid input. File exports return the path invisibly.
}
\examples{
assess_mosca(10, 3, 13)
}
