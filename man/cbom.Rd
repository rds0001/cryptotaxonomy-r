\name{ct_cbom}
\alias{load_cbom}
\alias{validate_cbom}
\alias{normalize_cbom}
\alias{import_inventory}
\alias{resolve_inventory_asset}
\alias{report_unmapped_assets}
\alias{inventory_coverage}
\alias{export_normalized_inventory}
\title{Local cryptographic inventories}
\description{
Offline functions for local cryptographic inventories. Inputs use exact identifiers from the installed snapshot.
}
\usage{
load_cbom(path)
validate_cbom(data)
normalize_cbom(data)
import_inventory(path)
resolve_inventory_asset(asset)
report_unmapped_assets(assets)
inventory_coverage(assets)
export_normalized_inventory(assets, path)
}
\arguments{
\item{path}{Local file path. Exports require a new file.}
\item{data}{Named input record or JSON-compatible value.}
\item{asset}{One inventory record.}
\item{assets}{List of inventory records with unique IDs.}
}
\details{
\describe{
\item{\code{load_cbom}}{Load local versioned CycloneDX CBOM profile.}
\item{\code{validate_cbom}}{Validate schema version, IDs and required fields.}
\item{\code{normalize_cbom}}{Map aliases, parameters and asset relationships with provenance.}
\item{\code{import_inventory}}{Load local generic JSON inventory.}
\item{\code{resolve_inventory_asset}}{Resolve exact asset to parameter and property or unknown.}
\item{\code{report_unmapped_assets}}{Return missing and ambiguous mappings.}
\item{\code{inventory_coverage}}{Report known, unknown and unsupported coverage.}
\item{\code{export_normalized_inventory}}{Export canonical inventory retaining source lineage.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Local input records, normalized assets, mappings or coverage counts.
Validation returns TRUE on success and signals invalid input. File exports return the path invisibly.
}
\examples{
resolve_inventory_asset(list(algorithm = "ML-KEM-768"))
}
