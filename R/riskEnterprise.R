map_business_exposure <- function(assets, events, property = NULL) {
  paths <- portfolio_stress(assets, events)$paths
  if (!is.null(property)) assets <- Filter(function(a) identical(a[["property"]], property), assets)
  lapply(assets, function(a) {
    matched <- paths[[a$id]]
    state <- if (length(matched)) "CONDITIONAL_EXPOSURE" else if (length(.risk_factors(a))) "NO_DIRECT_IMPLICATION" else "UNKNOWN"
    list(id = a$id, role = a[["role"]], property = a[["property"]], protocol = a[["protocol"]], paths = matched, state = state)
  })
}
assess_mosca <- function(x, y, z) {
  values <- list(x, y, z)
  for (v in values) if (!is.null(v)) .risk_number(v)
  if (any(vapply(values, is.null, logical(1)))) {
    return("UNKNOWN")
  }
  d <- as.numeric(x) + y - z
  if (d == 0) "BOUNDARY" else if (d > 0) "TRIGGER" else "BELOW"
}
assess_hndl <- function(lifetime, capability, archived) {
  horizon <- assess_mosca(lifetime, 0, capability)
  if (is.null(archived)) {
    return("UNKNOWN")
  }
  if (!.risk_flag(archived)) {
    return("NO_ARCHIVE_ASSUMED")
  }
  if (horizon == "TRIGGER") "CONDITIONAL_EXPOSURE" else horizon
}
assess_authenticity_horizon <- function(signature, anchor, capability) {
  list(signature = assess_mosca(signature, 0, capability), anchor = assess_mosca(anchor, 0, capability))
}
prioritize_migration <- function(assets, weights) {
  .risk_portfolio(assets)
  .risk_named(weights)
  if (sum(vapply(weights, .risk_number, numeric(1))) == 0) stop("positive policy weight required")
  result <- lapply(assets, function(a) {
    terms <- list()
    for (k in names(weights)) if (!is.null(a[[k]])) terms[[k]] <- weights[[k]] * .risk_number(a[[k]])
    list(id = a$id, terms = terms, score = if (length(terms) == length(weights)) sum(unlist(terms)) else NULL)
  })
  scores <- vapply(result, function(r) if (is.null(r$score)) -Inf else r$score, numeric(1))
  result[order(-scores, .risk_ids(assets), method = "radix")]
}
migration_dependency_plan <- function(dependencies) {
  if (!length(dependencies)) {
    return(list())
  }
  .risk_named(dependencies)
  .risk_labels(names(dependencies))
  pending <- lapply(dependencies, .risk_labels)
  if (!all(unlist(pending) %in% names(pending))) stop("unknown dependency")
  waves <- list()
  while (length(pending)) {
    ready <- sort(names(pending)[lengths(pending) == 0], method = "radix")
    if (!length(ready)) stop("cycle blocks ", paste(names(pending), collapse = ", "))
    waves[[length(waves) + 1L]] <- ready
    pending <- lapply(pending[setdiff(names(pending), ready)], setdiff, y = ready)
  }
  waves
}
assess_residual_risk <- function(assets, events, replacements) {
  if (length(replacements)) .risk_named(replacements)
  if (!all(names(replacements) %in% .risk_ids(assets))) stop("unknown asset")
  changed <- lapply(assets, function(a) {
    if (a$id %in% names(replacements)) a$factors <- replacements[[a$id]]
    a
  })
  c(portfolio_stress(changed, events), list(coverage = inventory_coverage(assets)))
}
compare_migration_options <- function(assets, events, options) {
  lapply(options, function(o) list(id = .risk_string(o[["id"]]), duration = .risk_number(o[["duration"]]), cost = .risk_number(o[["cost"]]), residual = assess_residual_risk(assets, events, o[["replacements"]])))
}
report_governance <- function(assets, events) {
  list(snapshot_id = load_snapshot()$id, model = "factor intersection v1", events = .risk_labels(events), coverage = inventory_coverage(assets), stress = portfolio_stress(assets, events), trace = map_business_exposure(assets, events), sources = lapply(assets, function(a) a[["source"]]), approval = "REVIEW_REQUIRED")
}
make_synthetic_inventory <- function() {
  asset <- function(role, p, g, f) {
    mapping <- if (length(f) == 1L) resolve_inventory_asset(list(algorithm = f[1], property = g)) else list(status = "unknown")
    list(id = role, role = role, protocol = p, property = g, factors = f, weight = 1, source = "synthetic-v1", mapping = mapping)
  }
  list(
    asset("gateway", "TLS1.3", "authentication", "RSA"),
    asset("anchor", "PKI-v3", "authentication", c("RSA", "CA")),
    asset("tunnel", "IKEv2", "confidentiality", "DH"),
    asset("admin", "SSH2", "authentication", "host-key"),
    asset("firmware", "Firmware-v1", "authentication", "ML-DSA-65"),
    asset("archive", "document", "confidentiality", "ML-KEM-768"),
    asset("dual", "hybrid", "confidentiality", c("ECDH", "ML-KEM-768", "KDF")),
    asset("ledger", "Bitcoin-P2PKH-v1", "authentication", "ECDSA"),
    asset("unclassified", NULL, NULL, character())
  )
}
