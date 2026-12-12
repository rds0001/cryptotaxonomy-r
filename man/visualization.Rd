\name{ct_visualization}
\alias{dependency_graph}
\alias{inclusion_graph}
\alias{attack_matrix}
\alias{explanation_graph}
\alias{export_json}
\alias{export_csv}
\alias{export_dot}
\alias{export_svg}
\alias{get_glossary}
\title{Graphs, glossary and local exports}
\description{
Offline functions for graphs, glossary and local exports. Inputs use exact identifiers from the installed snapshot.
}
\usage{
dependency_graph()
inclusion_graph()
attack_matrix(results, facts)
explanation_graph(result, fact)
export_json(data, path)
export_csv(rows, path)
export_dot(graph, path)
export_svg(graph, path)
get_glossary(term = NULL)
}
\arguments{
\item{results}{Named list of evaluated scenarios.}
\item{facts}{Target literals for the matrix.}
\item{result}{Evaluated scenario with trace and fingerprint.}
\item{fact}{Signed literal to query.}
\item{data}{Named input record or JSON-compatible value.}
\item{path}{Local file path. Exports require a new file.}
\item{rows}{List of flat named records.}
\item{graph}{List of directed edges with source labels.}
\item{term}{Glossary identifier.}
}
\details{
\describe{
\item{\code{dependency_graph}}{Export typed relationship graph.}
\item{\code{inclusion_graph}}{Export proved class inclusions without misleading Venn claims.}
\item{\code{attack_matrix}}{Show scenario by scheme-property consequence axis.}
\item{\code{explanation_graph}}{Visualize proof path with rule and source labels.}
\item{\code{export_json}}{Canonical structured result export.}
\item{\code{export_csv}}{Flatten explicitly and protect spreadsheet formula fields.}
\item{\code{export_dot}}{Deterministic graph source export.}
\item{\code{export_svg}}{Render safe local graph or diagram.}
\item{\code{get_glossary}}{Explain acronym and concept at accessible depth.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Edge lists, flat matrix rows or glossary text.
Validation returns TRUE on success and signals invalid input. File exports return the path invisibly.
}
\examples{
get_glossary("CBOM")
}
