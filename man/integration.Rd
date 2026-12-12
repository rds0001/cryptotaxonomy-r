\name{ct_integration}
\alias{list_capabilities}
\alias{validate_data_contracts}
\alias{run_reference_recipe}
\alias{verify_reproducibility}
\alias{check_resource_integrity}
\alias{build_report}
\alias{package_diagnostics}
\title{Offline reference workflows and integrity}
\description{
Offline functions for offline reference workflows and integrity. Inputs use exact identifiers from the installed snapshot.
}
\usage{
list_capabilities()
validate_data_contracts(entity, data)
run_reference_recipe(recipe = "E14")
verify_reproducibility(left, right)
check_resource_integrity()
build_report(result, queries = NULL)
package_diagnostics()
}
\arguments{
\item{entity}{Schema name such as Scenario.}
\item{data}{Named input record or JSON-compatible value.}
\item{recipe}{Reference workflow ID from E01 through E14.}
\item{left}{Left identifier, expression or comparison record.}
\item{right}{Right identifier, expression or comparison record.}
\item{result}{Evaluated scenario with trace and fingerprint.}
\item{queries}{Signed literals to report.}
}
\details{
\describe{
\item{\code{list_capabilities}}{Expose supported documented capability inventory.}
\item{\code{validate_data_contracts}}{Check local data/schema versions and safe boundaries.}
\item{\code{run_reference_recipe}}{Execute local reference analysis with explicit fixture.}
\item{\code{verify_reproducibility}}{Check canonical snapshot and analysis fingerprints.}
\item{\code{check_resource_integrity}}{Verify packaged immutable resource manifest.}
\item{\code{build_report}}{Generate readable local report with references and caveats.}
\item{\code{package_diagnostics}}{Report versions and optional dependency availability offline.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Capability records, diagnostics, recipe value with fingerprint, logical check result or report text.
Validation returns TRUE on success and signals invalid input. File exports return the path invisibly.
}
\examples{
run_reference_recipe("E14")
}
