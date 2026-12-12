\name{ct_estimation}
\alias{validate_resource_model}
\alias{estimate_resource_vector}
\alias{compare_resource_vectors}
\alias{check_budget}
\alias{convert_compatible_units}
\alias{estimate_query_search}
\alias{compare_cost_bounds}
\alias{resource_sensitivity}
\alias{select_nondominated_models}
\alias{import_estimator_result}
\title{Resource models and budget intervals}
\description{
Offline functions for resource models and budget intervals. Inputs use exact identifiers from the installed snapshot.
}
\usage{
validate_resource_model(model)
estimate_resource_vector(model, scale = 1, dimensions = NULL)
compare_resource_vectors(left, right)
check_budget(required, budget, guards = TRUE, success = NULL, target = NULL)
convert_compatible_units(value, source, target)
estimate_query_search(bits)
compare_cost_bounds(left, right)
resource_sensitivity(model, scales, dimensions = NULL)
select_nondominated_models(vectors)
import_estimator_result(path)
}
\arguments{
\item{model}{Task model filter or resource model record with dimensions and source.}
\item{scale}{Nonnegative linear scale factor.}
\item{dimensions}{Resource dimensions to vary.}
\item{left}{Left identifier, expression or comparison record.}
\item{right}{Right identifier, expression or comparison record.}
\item{required}{Named resource requirements, scalar or lower and upper bounds.}
\item{budget}{Named available quantities in matching units.}
\item{guards}{Required logical conditions.}
\item{success}{Success probability assumption.}
\item{target}{Required success probability for a budget check or destination unit for a conversion.}
\item{value}{Quantity to convert.}
\item{source}{Source unit.}
\item{bits}{Bit length of the ideal search domain.}
\item{scales}{Vector of scale factors.}
\item{vectors}{List of named resource vectors.}
\item{path}{Local file path. Exports require a new file.}
}
\details{
\describe{
\item{\code{validate_resource_model}}{Validate dimension units, provenance and parameter applicability.}
\item{\code{estimate_resource_vector}}{Compute explicit model-based resource estimates, no execution.}
\item{\code{compare_resource_vectors}}{Compare compatible resources or report incomparable.}
\item{\code{check_budget}}{Evaluate feasibility against all required budget dimensions.}
\item{\code{convert_compatible_units}}{Convert like dimensions with known conversion.}
\item{\code{estimate_query_search}}{Compute idealized classical and quantum query counts for toy models.}
\item{\code{compare_cost_bounds}}{Handle intervals and uncertain bounds.}
\item{\code{resource_sensitivity}}{Vary model inputs and report interval and units.}
\item{\code{select_nondominated_models}}{Pareto analysis without combining incompatible units.}
\item{\code{import_estimator_result}}{Normalize locally provided externally estimated values.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Named resource vectors, a comparable quantity or a feasibility or comparison label.
Validation returns TRUE on success and signals invalid input.
}
\examples{
check_budget(list(bytes = c(9,11)), list(bytes = 10))
}
