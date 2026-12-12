.risk_units <- c("units", "cpu_ops", "logical_gates", "logical_qubits", "physical_qubits", "cycles", "queries", "quantum_queries", "depth", "workers", "bytes", "KiB", "MiB", "seconds", "minutes", "hours", "joules")
.risk_number <- function(x) {
  if (!is.numeric(x) || length(x) != 1L || !is.finite(x) || x < 0) stop("expected finite nonnegative number")
  as.numeric(x)
}
.risk_string <- function(x) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(trimws(x))) stop("expected nonempty label")
  x
}
.risk_flag <- function(x) {
  if (!is.null(x) && (!is.logical(x) || length(x) != 1L || is.na(x))) stop("expected logical or NULL")
  x
}
.risk_bounds <- function(x) {
  if (is.null(x)) {
    return(NULL)
  }
  if (length(x) == 1L) {
    return(rep(.risk_number(x), 2L))
  }
  if (length(x) != 2L || .risk_number(x[[1]]) > .risk_number(x[[2]])) stop("invalid interval")
  as.numeric(unlist(x, use.names = FALSE))
}
.risk_named <- function(x) {
  if (!is.list(x) || !length(x) || is.null(names(x)) || anyNA(names(x)) || anyDuplicated(names(x)) || any(names(x) == "")) stop("expected nonempty named list")
  x
}
.risk_vector <- function(v) {
  .risk_named(v)
  if (!all(names(v) %in% .risk_units)) stop("invalid dimensions")
  lapply(v, .risk_bounds)
}
validate_resource_model <- function(model) {
  for (k in c("source", "model", "parameter")) .risk_string(model[[k]])
  if (!is.null(model[["success"]]) && .risk_number(model[["success"]]) > 1) stop("success")
  .risk_vector(model[["dimensions"]])
  if ("physical_qubits" %in% names(model$dimensions)) .risk_string(model[["architecture"]])
  TRUE
}
estimate_resource_vector <- function(model, scale = 1, dimensions = NULL) {
  validate_resource_model(model)
  .risk_number(scale)
  if (is.null(dimensions)) dimensions <- names(model$dimensions)
  if (!all(dimensions %in% names(model$dimensions)) || anyDuplicated(dimensions)) stop("invalid dimensions")
  for (k in dimensions) {
    x <- model$dimensions[[k]]
    if (!is.null(x)) model$dimensions[[k]] <- unlist(x, use.names = FALSE) * scale
  }
  model$scale <- scale
  validate_resource_model(model)
  model
}
compare_cost_bounds <- function(left, right) {
  a <- .risk_bounds(left)
  b <- .risk_bounds(right)
  if (is.null(a) || is.null(b)) {
    return("UNKNOWN")
  }
  if (a[2] < b[1]) {
    return("LESS")
  }
  if (a[1] > b[2]) {
    return("GREATER")
  }
  if (length(unique(c(a, b))) == 1L) "EQUAL" else "OVERLAP"
}
compare_resource_vectors <- function(left, right) {
  a <- .risk_vector(left)
  b <- .risk_vector(right)
  if (!setequal(names(a), names(b))) {
    return("INCOMPARABLE")
  }
  if (any(vapply(c(a, b), is.null, logical(1)))) {
    return("UNKNOWN")
  }
  a <- do.call(rbind, a)
  b <- do.call(rbind, b[rownames(a)])
  if (all(a[, 2] == b[, 1]) && all(b[, 2] == a[, 1])) {
    return("EQUAL")
  }
  if (all(a[, 2] <= b[, 1]) && any(a[, 2] < b[, 1])) {
    return("LESS")
  }
  if (all(b[, 2] <= a[, 1]) && any(b[, 2] < a[, 1])) {
    return("GREATER")
  }
  "INCOMPARABLE"
}
check_budget <- function(required, budget, guards = TRUE, success = NULL, target = NULL) {
  a <- .risk_vector(required)
  b <- .risk_vector(budget)
  .risk_flag(guards)
  for (x in list(success, target)) if (!is.null(x) && .risk_number(x) > 1) stop("probability")
  if (identical(guards, FALSE) || (!is.null(target) && !is.null(success) && success < target)) {
    return("INFEASIBLE")
  }
  unknown <- is.null(guards) || (!is.null(target) && is.null(success))
  for (k in names(a)) {
    x <- a[[k]]
    y <- b[[k]]
    if (is.null(x) || is.null(y)) unknown <- TRUE else if (x[1] > y[2]) {
      return("INFEASIBLE")
    } else if (x[2] > y[1]) unknown <- TRUE
  }
  if (unknown) "UNKNOWN" else "FEASIBLE"
}
convert_compatible_units <- function(value, source, target) {
  .risk_number(value)
  .risk_string(source)
  .risk_string(target)
  if (source == target && source %in% .risk_units) {
    return(value)
  }
  for (tab in list(c(seconds = 1, minutes = 60, hours = 3600), c(bytes = 1, KiB = 1024, MiB = 1048576))) {
    if (all(c(source, target) %in% names(tab))) {
      return(.risk_number(value * tab[[source]] / tab[[target]]))
    }
  }
  stop("incompatible dimensions or missing architecture model")
}
estimate_query_search <- function(bits) {
  if (.risk_number(bits) < 1 || bits != floor(bits)) stop("positive integral bits")
  list(classical_log2 = bits, quantum_log2 = bits / 2, unit = "log2 query order", source = "RISK-GROVER")
}
resource_sensitivity <- function(model, scales, dimensions = NULL) {
  lapply(scales, function(s) estimate_resource_vector(model, s, dimensions))
}
select_nondominated_models <- function(vectors) {
  Filter(function(x) !any(vapply(vectors, function(y) compare_resource_vectors(y, x) == "LESS", logical(1))), vectors)
}
import_estimator_result <- function(path) {
  model <- .risk_read(path)$data
  validate_resource_model(model)
  model
}
