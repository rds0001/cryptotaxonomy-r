# CryptoTaxonomy for R · Cryptographic inventory and post-quantum risk analysis

[![R CI](https://github.com/rds0001/cryptotaxonomy-r/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/rds0001/cryptotaxonomy-r/actions/workflows/ci.yml)

**How much of a portfolio depends on the same cryptographic assumption?** CryptoTaxonomy is a native R package for cryptographic taxonomy, explainable scenario analysis, CycloneDX cryptography bills of materials (CBOMs) and crypto-agility planning. Trace mathematical dependencies, quantify overlapping exposures and compare migration options while keeping unknown assets visible.

The package runs offline on R 4.1+ with `jsonlite` and `digest`. It shares a versioned knowledge snapshot and scenario vocabulary with the Python package. All calculations run directly in R.

## Install the local source package

With the two dependencies available, run this command from the package directory.

```sh
R CMD INSTALL .
```

## Measure concentration without double counting

Two equally weighted services depend on the same key derivation function. Only one uses the specified encapsulation parameter. What fraction of the portfolio would a simultaneous shock touch?

```r
library(cryptotaxonomy)
assets <- list(
  list(id = "archive", factors = c("KDF", "ML-KEM-768")),
  list(id = "gateway", factors = "KDF")
)
factor_exposure(assets)$shares
stress <- portfolio_stress(assets, c("KDF", "ML-KEM-768"))
stopifnot(stress$fraction == 1)
assess_residual_risk(assets, "KDF", list(gateway = "alternative"))$fraction
# 0.5
```

The factor shares are **100% and 50%**. The combined stress affects both services exactly once. Replacing the gateway dependency in a hypothetical migration halves exposure to the original KDF label. Whether either service loses a security property requires separate evidence on the protocol and its implementation.

## Explain a conditional conclusion

```r
case <- infer("eq:P:BQP")
query_assertion_state(case, "eq:P:BPP")  # SUPPORTED
query_assertion_state(case, "eq:P:NP")   # UNKNOWN
proof <- explain_fact(case, "eq:P:BPP")
names(proof)
stopifnot(identical(case, replay_scenario(case)))
```

The known inclusions P ⊆ BPP ⊆ BQP and the stated equality close the first chain. The second equality would require additional evidence. Each proof records rule identifiers, premises and source references.

## Import a cryptography bill of materials

```r
path <- system.file("examples", "cbom.json", package = "cryptotaxonomy")
inventory <- normalize_cbom(load_cbom(path))
inventory_coverage(inventory)
stopifnot(length(report_unmapped_assets(inventory)) == 3)
```

One parameter set resolves exactly. Two entries remain unknown and one application lies outside the algorithm profile. The [input guide](inst/guide/Risk.md) describes the flat CycloneDX 1.6 subset and the generic JSON alternative. Use sanitized metadata only.

## Find the right analysis

| Task | R functions |
| --- | --- |
| Compare complexity, assumptions and post-quantum parameters | `class_relation()`, `compare_problem_variants()`, `get_parameter_set()` |
| Stress a property or find minimal sufficient events | `evaluate_scenario()`, `reverse_stress()`, `reverse_portfolio_stress()` |
| Compare uncertain resource requirements | `check_budget()`, `resource_sensitivity()` |
| Assess hybrid key encapsulation or dual signatures | `assess_hybrid_kem()`, `assess_hybrid_signature()` |
| Separate authentication from historical confidentiality | `assess_tls()`, `assess_pki()`, `assess_hndl()` |
| Prioritize migration and report residual exposure | `assess_mosca()`, `migration_dependency_plan()`, `report_governance()` |

Try `run_reference_recipe("E11")` for a synthetic nine-asset portfolio, `?infer` for function help and `package_diagnostics()` for the installed snapshot. The [user guide](inst/guide/Guide.md), [14 reference workflows](inst/guide/Recipes.md), [catalog](inst/guide/Catalog.md), [reasoning guide](inst/guide/Reasoning.md), [API reference](inst/guide/API.md), [glossary](inst/guide/Glossary.md) and [sources](inst/guide/Sources.md) are also installed. [Deutsche Übersicht](inst/guide/Deutsch.md).

The [machine-readable API index](inst/extdata/api.json) covers 133 functions. The selected catalog includes 34 schemes, 79 parameter records and 31 problem templates. Historical milestones and conditional scenarios provide no certification or forecast. Independent cryptographic review remains open. The package performs no encryption, scans or attacks.

Copyright © 2026 RiskDataScience GmbH · [GPL-3.0-or-later](inst/COPYING) · Maintainer [Dr. Dimitrios Geromichalos](mailto:riskdatascience@web.de)
