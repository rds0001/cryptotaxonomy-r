library(cryptotaxonomy)
invalid <- function(x) inherits(try(force(x), silent = TRUE), "try-error")
stopifnot(
  compare_resource_vectors(list(cpu_ops = 1e9), list(logical_gates = 1e6)) == "INCOMPARABLE",
  check_budget(list(units = 10, bytes = 8), list(units = 10, bytes = 9)) == "FEASIBLE",
  check_budget(list(units = c(9, 11)), list(units = 10)) == "UNKNOWN",
  check_budget(list(units = c(9, 11)), list(units = 8)) == "INFEASIBLE",
  check_budget(list(bytes = NULL, seconds = 2), list(seconds = 2)) == "UNKNOWN",
  check_budget(list(bytes = NULL, seconds = 3), list(seconds = 2)) == "INFEASIBLE",
  invalid(convert_compatible_units(1, "logical_qubits", "physical_qubits")),
  estimate_query_search(128)$quantum_log2 == 64
)
xs <- list(list(id = "1", factors = c("A", "B")), list(id = "2", factors = "A"))
stopifnot(
  factor_exposure(xs)$shares$B == .5, invalid(concentration_index(xs)),
  portfolio_stress(xs, "B")$fraction == .5,
  identical(reverse_portfolio_stress(xs, c("A", "B"), 1)$sets, list("A"))
)
xs[[1]] <- list(id = "1", factors = "B", weight = 6)
xs[[2]]$weight <- 4
stopifnot(abs(concentration_index(xs)$hhi - .52) < 1e-12)
contract <- list(components = c("A", "B"), property = "IND-CCA", adversary = "test", proof = "toy", scope = "local", policy = "robust", guards = list(authentication = TRUE, kdf = TRUE, shared = TRUE))
state <- list(A = "broken", B = "retained")
stopifnot(assess_hybrid_kem(contract, state) == "CONDITIONAL_RETENTION")
contract$guards$kdf <- FALSE
stopifnot(
  assess_hybrid_kem(contract, state) == "UNKNOWN",
  assess_tls("TLS1.3", "signature", TRUE)$archive == "NO_DIRECT_IMPLICATION",
  assess_tls("TLS1.3", "ECDLP", TRUE)$archive == "CONDITIONAL_EXPOSURE",
  assess_tls("TLS1.2", "ECDLP", TRUE)$archive == "NO_DIRECT_IMPLICATION",
  invalid(get_protocol_profile("TLS1.4"))
)
a <- list("bom-ref" = "a", name = "ML-KEM-768", type = "cryptographic-asset", cryptoProperties = list(assetType = "algorithm"))
b <- a
b[["bom-ref"]] <- "b"
b$name <- "unknown"
data <- list(bomFormat = "CycloneDX", specVersion = "1.6", components = list(a, b), dependencies = list(list(ref = "a", dependsOn = "b")))
stopifnot(
  inventory_coverage(normalize_cbom(data))$known == 1,
  invalid(validate_cbom(within(data, specVersion <- "1.7"))),
  invalid(validate_cbom(within(data, components <- list(a, a)))),
  invalid(load_cbom("https://example.invalid")),
  assess_mosca(10, 3, 13) == "BOUNDARY", assess_mosca(10, 3, 12) == "TRIGGER",
  assess_mosca(10, 3, 14) == "BELOW", assess_hndl(10, NULL, TRUE) == "UNKNOWN",
  assess_authenticity_horizon(20, 5, 10)$signature == "TRIGGER",
  identical(migration_dependency_plan(list(a = "c", b = "c", c = character())), list("c", c("a", "b"))),
  invalid(migration_dependency_plan(list(a = "b", b = "a")))
)
xs <- make_synthetic_inventory()
before <- report_governance(xs, "RSA")
after <- assess_residual_risk(xs, "RSA", lapply(stats::setNames(before$stress$affected, before$stress$affected), function(x) "replacement"))
stopifnot(after$fraction == 0, identical(before$stress$unknown, after$unknown))
path <- tempfile(fileext = ".json")
out <- tempfile(fileext = ".json")
writeLines('{"model":"toy","source":"fixture","parameter":"small","dimensions":{"seconds":[2,4]},"success":0.8}', path)
model <- import_estimator_result(path)
stopifnot(
  validate_resource_model(model),
  identical(resource_sensitivity(model, 2)[[1]]$dimensions$seconds, c(4, 8)),
  compare_cost_bounds(c(1, 4), c(4, 7)) == "OVERLAP",
  compare_cost_bounds(3, 4) == "LESS", compare_cost_bounds(3, NULL) == "UNKNOWN",
  convert_compatible_units(2, "KiB", "bytes") == 2048,
  invalid(compare_cost_bounds(c(3, 2), 1)),
  check_budget(list(seconds = 8), list(seconds = 8), success = .7, target = .8) == "INFEASIBLE",
  check_budget(list(seconds = 8), list(seconds = 8), target = .8) == "UNKNOWN"
)
xs <- list(list(bytes = 2, seconds = 3), list(bytes = 3, seconds = 2), list(seconds = 4, bytes = 4))
stopifnot(identical(select_nondominated_models(xs), xs[1:2]))
assets <- list(list(id = "a", factors = c("A", "both")), list(id = "b", factors = c("B", "both")))
stopifnot(
  identical(common_risk_factors(assets), list(both = c("a", "b"))),
  compare_diversification(assets, assets[1])$delta$A == .5,
  identical(reverse_portfolio_stress(assets, c("A", "B", "both"), 1)$sets, list("both", c("A", "B"))),
  !reverse_portfolio_stress(assets, c("A", "B"), 1, max_size = 1)$complete,
  !reverse_portfolio_stress(assets, c("A", "B"), 1, limit = 1)$complete,
  invalid(portfolio_stress(c(assets, assets), "both")),
  invalid(factor_exposure(list(list(id = "x", weight = 0)))),
  length(list_protocol_profiles()) == 7,
  map_protocol_dependencies("TLS1.3", list())[[1]]$status == "UNKNOWN",
  assess_pki(FALSE, TRUE)$trust == "CONDITIONAL_EXPOSURE",
  assess_forward_secrecy("TLS1.2", "RSA-transport") == "UNKNOWN",
  assess_software_signing(FALSE, 12, 10)$verification == "TRIGGER",
  assess_ssh_vpn("IKEv2", c("authentication", "bogus"))$unmapped == "bogus",
  invalid(assess_ssh_vpn("TLS1.3", character())),
  assess_bitcoin_profile(FALSE, TRUE, FALSE)$signature == "UNKNOWN"
)
contract$property <- "EUF-CMA"
contract$guards <- list(shared = TRUE, binding = TRUE, verifier = TRUE, downgrade = TRUE)
contract$policy <- "both"
stopifnot(assess_hybrid_signature(contract, state) == "CONDITIONAL_RETENTION")
contract$policy <- "either"
stopifnot(assess_hybrid_signature(contract, state) == "CONDITIONAL_EXPOSURE")
writeLines('{"schema_version":"1.0","assets":[{"id":"a","algorithm":"ML-KEM","parameter":"768","property":"IND-CCA","criticality":2},{"id":"b","algorithm":"ML-KEM"}]}', path)
xs <- import_inventory(path)
stopifnot(
  xs[[1]]$mapping$property_status == "MATCH",
  xs[[1]]$mapping$parameter == "ML-KEM-768",
  resolve_inventory_asset(list(algorithm = "ML-KEM-768", parameter = "512"))$status == "unknown",
  identical(report_unmapped_assets(xs), xs[2])
)
export_normalized_inventory(xs, out)
options_demo <- list(list(id = "change", cost = 3, duration = 2, replacements = list(a = "new")))
stopifnot(
  inventory_coverage(import_inventory(out))$known == 1,
  prioritize_migration(xs, list(criticality = 2))[[1]]$score == 4,
  map_business_exposure(xs, "ML-KEM-768", "IND-CCA")[[1]]$state == "CONDITIONAL_EXPOSURE",
  compare_migration_options(xs, "ML-KEM-768", options_demo)[[1]]$residual$fraction == 0,
  invalid(assess_residual_risk(xs, character(), list(missing = character())))
)
writeLines('{"schema_version":"1.0","assets":[],"password":"synthetic"}', path)
stopifnot(invalid(import_inventory(path)))
writeLines('{"schema_version":"1.0","assets":[],"assets":[]}', path)
stopifnot(invalid(import_inventory(path)))
unlink(c(path, out))
stopifnot(resolve_inventory_asset(list(algorithm = "secp256r1"))$status == "unknown")
for (scheme in c("ECDSA", "ECDH")) {
  stopifnot(resolve_inventory_asset(list(algorithm = scheme, parameter = "P-256"))$scheme == scheme)
}
