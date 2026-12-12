\name{ct_knowledge}
\alias{load_snapshot}
\alias{validate_snapshot}
\alias{list_sources}
\alias{get_evidence}
\alias{query_as_of}
\alias{compare_snapshots}
\alias{trace_provenance}
\alias{export_snapshot}
\alias{resolve_claim_conflict}
\alias{list_source_gaps}
\title{Knowledge snapshots and provenance}
\description{
Offline functions for knowledge snapshots and provenance. Inputs use exact identifiers from the installed snapshot.
}
\usage{
load_snapshot()
validate_snapshot(snapshot)
list_sources()
get_evidence(claim)
query_as_of(known, valid = known, records = NULL)
compare_snapshots(left, right)
trace_provenance(claim)
export_snapshot(path)
resolve_claim_conflict(polarities)
list_source_gaps()
}
\arguments{
\item{snapshot}{Knowledge snapshot returned by load_snapshot().}
\item{claim}{Claim, rule or catalog identifier.}
\item{known}{Knowledge cut-off as an ISO date.}
\item{valid}{Validity date in ISO format.}
\item{records}{Optional local list of dated statement records.}
\item{left}{Left identifier, expression or comparison record.}
\item{right}{Right identifier, expression or comparison record.}
\item{path}{Local file path. Exports require a new file.}
\item{polarities}{Logical vector of explicit evidence polarities.}
}
\details{
\describe{
\item{\code{load_snapshot}}{Load immutable local versioned knowledge and verify manifest.}
\item{\code{validate_snapshot}}{Validate schema, references and semantic constraints.}
\item{\code{list_sources}}{List source metadata and exact locators.}
\item{\code{get_evidence}}{Retrieve assertion-linked evidence and review status.}
\item{\code{query_as_of}}{Select historical knowledge snapshot and standard validity.}
\item{\code{compare_snapshots}}{Compute semantic diff including retracted assertions.}
\item{\code{trace_provenance}}{Trace facts to evidence and source refs.}
\item{\code{export_snapshot}}{Write canonical local data snapshot.}
\item{\code{resolve_claim_conflict}}{Represent conflicting evidence without silent overwrite.}
\item{\code{list_source_gaps}}{Expose missing sources and affected claims.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Snapshot, evidence records, historical changes or a four-state label.
Validation returns TRUE on success and signals invalid input. File exports return the path invisibly.
}
\examples{
query_as_of("2024-08-13")
}
