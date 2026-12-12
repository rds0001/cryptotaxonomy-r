# Resource estimates, protocol profiles and inventory risk

## Evidence register

Consulted on 2026-12-12. These notes identify the specific passages used. The snapshot contains our interpretations and explicit toy contracts. No third-party texts are distributed. Full-text archival hashes and independent expert review remain open.

| Reference | Scope used |
|---|---|
| [Grover, 1998](https://arxiv.org/abs/quant-ph/9809029), abstract and [Arunachalam and de Wolf](https://arxiv.org/abs/1512.07550), abstract | Single marked item, square-root query order and separate gate counts |
| [DOJ, Herfindahl-Hirschman Index](https://www.justice.gov/atr/herfindahl-hirschman-index), definition | Sum of squared shares, rescaled here to unit fractions without market thresholds |
| [Mosca, Prosperity and Resilience in the Quantum Era](https://tec.gov.in/pdf/QC/Prof.%20Michele%20Mosca_1_3.pdf#page=11), equation and [BSI market survey](https://www.bsi.bund.de/SharedDocs/Downloads/EN/BSI/Crypto/Marktumfrage_EN_Kryptografie_Quantencomputing.pdf#page=17), p. 17 | Confidentiality window, migration time and hypothetical capability horizon |
| [RFC 9794](https://www.rfc-editor.org/rfc/rfc9794.html), hybrid security terminology and [RFC 9955](https://www.rfc-editor.org/rfc/rfc9955.html), introduction | Dependency on combiner and adversary. No generic proof assumed |
| [RFC 8446](https://www.rfc-editor.org/rfc/rfc8446.html), sections 1.2, 2 and E.1, [RFC 5246](https://www.rfc-editor.org/rfc/rfc5246.html), F.1.1 | Certificate-authenticated ephemeral TLS 1.3 without early data, historical TLS 1.2 RSA key transport |
| [RFC 5280](https://www.rfc-editor.org/rfc/rfc5280.html), section 6 | Trust anchor and certificate path |
| [RFC 4253](https://www.rfc-editor.org/rfc/rfc4253.html), section 7.1 and [RFC 7296](https://www.rfc-editor.org/rfc/rfc7296.html), section 1.2 | SSH host authentication and key exchange, IKEv2 initialization and authentication |
| [RFC 9124](https://www.rfc-editor.org/rfc/rfc9124.html), section 3.15 | Signed firmware manifest |
| [Bitcoin developer guide](https://developer.bitcoin.org/devguide/transactions.html), P2PKH Script Validation | Key hash in an output and key disclosure at spend |
| [CycloneDX 1.6](https://cyclonedx.org/docs/1.6/json/), components, cryptoProperties.algorithmProperties.parameterSetIdentifier and dependencies | Restricted local metadata profile |

## Independent numerical examples

Two equally weighted assets tagged A+B and A have full exposure to A and half to B. Their exposure shares add to 1.5. An exclusive portfolio with weights 6 and 4 has normalized HHI 0.6² + 0.4² = 0.52. Requiring [9,11] bytes under a budget of 10 leaves feasibility unresolved. Eight bytes are insufficient. With ten years of secrecy and three years of transition the boundary occurs at thirteen years. A twelve-year horizon crosses it. These are fictitious analytical cases.

## From inventory to stress and review

The native Python and R implementations use the same function names. In Python import the relevant modules. In R load `cryptotaxonomy` and use named lists for objects, unnamed lists for arrays of records, character vectors for event and factor labels, and `NULL` for explicitly missing values.

```python
from cryptotaxonomy import cbom, enterprise, estimation, protocols, risk

assets = enterprise.make_synthetic_inventory()
report = enterprise.report_governance(assets, ["RSA"])
assert report["stress"]["affected"] == ["gateway", "anchor"]
assert report["stress"]["denominator"] == 9
assert report["stress"]["unknown"] == ["unclassified"]
replacement = {"gateway": ["different-signature"]}
after = enterprise.assess_residual_risk(assets, ["RSA"], replacement)
assert after["fraction"] == 1 / 9
assert estimation.check_budget({"bytes": [9, 11]}, {"bytes": 10}) == "UNKNOWN"
assert protocols.assess_tls("TLS1.3", ["signature"], True)["archive"] == "NO_DIRECT_IMPLICATION"
```

```r
library(cryptotaxonomy)
assets <- make_synthetic_inventory()
report <- report_governance(assets, "RSA")
stopifnot(identical(report$stress$affected, c("gateway", "anchor")))
after <- assess_residual_risk(assets, "RSA", list(gateway = "different-signature"))
stopifnot(after$fraction == 1/9, after$unknown == "unclassified")
stopifnot(check_budget(list(bytes = c(9, 11)), list(bytes = 10)) == "UNKNOWN")
stopifnot(assess_tls("TLS1.3", "signature", TRUE)$archive == "NO_DIRECT_IMPLICATION")
```

The example assigns equal weight to all nine records. The governance report links the scenario labels, matching paths and source lineage to a pinned knowledge snapshot. The replacement changes only an assumed factor. It demonstrates how to recalculate conditional exposure without altering the input inventory. Parameter mapping coverage remains a separate count of original records. An asset may have known business dependencies even if its exact algorithm parameter is unresolved.

### Local input contracts

Use only synthetic or sanitized, non-sensitive JSON metadata. Both readers reject many obvious sensitive field names and private-key markers. These checks cannot identify all secrets. Inspect input and export contents, including paths and retained metadata, before sharing them. No URL or reference inside a record is resolved. Input paths must identify existing regular local files without parent traversal or symbolic links. Output paths must be new.

* `load_cbom(path)` reads a restricted CycloneDX 1.6 JSON profile and records the path and SHA-256 of the supplied bytes. `validate_cbom(data)` checks the format, exact spec version, positive integer BOM version if supplied, a flat components array with unique nonempty `bom-ref`, type and name, and unique local dependency references with existing targets. This structural profile does not validate the full upstream schema or enumerate every component type. Each cryptographic asset needs `cryptoProperties.assetType` equal to algorithm, certificate or protocol. Related cryptographic material lies outside this profile.
* `normalize_cbom(data)` retains raw component objects and outgoing `dependsOn` links. Keep the loaded document for top-level extensions. Only algorithm records receive parameter matching. Other components stay visible as unsupported. Use a catalogued parameter ID in the component name, or a scheme alias and the string `cryptoProperties.algorithmProperties.parameterSetIdentifier` containing the full ID or suffix. For example, ML-KEM with 768 resolves to ML-KEM-768. A missing or contradictory parameter remains unknown. Mapping status applies to parameter identity. Property status requires a separately declared matching goal.
* `import_inventory(path)` expects generic version 1.0 JSON like the following. IDs must be unique. When the factors field is absent, exact parameter matches contribute their parameter ID. An explicit empty list represents missing factor information. A label such as RSA is a declared business dependency. It does not imply a practical event for every RSA parameter. Use specific labels such as `break:ML-KEM-768:key-recovery` on both sides when joining scenario facts to an inventory.
* `report_unmapped_assets` returns the unresolved records. `inventory_coverage` separates known, unknown and unsupported. `export_normalized_inventory` writes a versioned generic file that retains the raw objects and lineage. Reimport treats this file as a new source.

```json
{
  "schema_version": "1.0",
  "assets": [
    {"id":"a","algorithm":"ML-KEM","parameter":"768","property":"IND-CCA","weight":2,"role":"archive","factors":["KDF","ML-KEM-768"]},
    {"id":"b","algorithm":"unresolved","weight":1}
  ]
}
```

### Quantitative assumptions

A vector is a mapping of unit names to nonnegative finite scalars, closed two-element intervals or explicit missing values. Use the same input size, success basis, architecture and parameter scope when comparing vectors. Available dimensions are `units` for synthetic examples, `cpu_ops`, `cycles`, `logical_gates`, `logical_qubits`, `physical_qubits`, `queries`, `quantum_queries`, `depth`, `workers`, `bytes`, `KiB`, `MiB`, `seconds`, `minutes`, `hours` and `joules`. Conversion only supports time and binary storage families or identity. Declare every required dimension, including unknown costs. Missing budget entries cannot establish feasibility. Definite failure of a guard, a requested success threshold or a necessary resource takes precedence over missing information. Positive results assume all unmentioned guards hold.

A resource model adds nonempty `model`, `source` and `parameter` strings around a `dimensions` object, optional `success` in [0,1] and mandatory architecture metadata for physical qubits. `import_estimator_result` reads this JSON format. Linear scaling in `estimate_resource_vector` and `resource_sensitivity` multiplies all or selected coordinates, including both interval endpoints. Only choose dimensions for which linear scaling is a reasonable explicit assumption. No performance calibration is supplied. Strict dominance requires every left upper bound to be no higher than its right lower bound, with at least one strict improvement. `select_nondominated_models` preserves unresolved comparisons. Query search returns log-base-two orders for a single marked item. Constants, oracle construction, parallelism and implementation overhead remain outside that toy model.

### Hybrid and protocol assumptions

Supply a contract with distinct component IDs, a precise `scope`, `adversary`, `proof` reference, `policy`, `property` and named Boolean `guards`. A proof reference is a user premise. The library cannot verify the proof. Set it to `unknown` when unavailable. False or unresolved guards block a positive conclusion. Each component must have exactly one state, drawn from retained, broken and unknown, for the same property and context.

* For a robust IND-CCA KEM contract require shared, authentication and kdf guards. One retained component suffices only under the asserted proof. Without a retained component the answer stays unknown.
* For EUF-CMA signatures require shared, binding, verifier and downgrade guards. The both policy requires an adversary to satisfy all verifiers for the same message and context. The either policy accepts one component. Here broken means that the exact acceptance condition is achievable and simultaneous when required. An invalidated assurance argument alone does not qualify.
* `list_protocol_profiles` identifies exact versions and assumptions. Bind role names explicitly to parameter and property pairs with `map_protocol_dependencies`. A declared binding is caller input. TLS1.3 models a full ECDHE handshake with erased ephemeral keys. Its signature event concerns authentication. ECDLP denotes an assumed practical capability for the exact exchange group and captured data. TLS1.2 models historical RSA-transport. The archive axis requires a matching exchange event and a complete archived transcript with ciphertext. Cipher, certificate and KDF shocks have their own axes. SSH2 and IKEv2 accept role names. PKI, firmware manifests and Bitcoin P2PKH have separate trust, lifetime and public-key availability assumptions.

### Exposure and migration models

Use unique asset IDs and nonnegative weights with a positive total. Weight defaults to one. Each factor share divides matching weight by total portfolio weight. For HHI each asset needs either one exclusive factor or a named fractional allocation across all its factors summing to one. Missing allocations for unresolved assets preclude an HHI. Stress counts the union of matching assets. Missing factors remain in the denominator and in the unknown list. Reverse stress enumerates combinations in increasing size, retaining inclusion-minimal sets reaching the requested fraction. With a size or candidate cutoff, `complete = false` means unexamined sets may exist.

Enter all times in one unit measured from a common origin, preferably integer periods. `assess_mosca(x,y,z)` compares confidentiality duration plus migration time to a caller-supplied capability horizon. Equality is a boundary. `assess_hndl` additionally requires assumed archival. Signature and trust-anchor horizons use separate lifetime comparisons. No function supplies a date forecast.

`prioritize_migration` sums each user weight times the asset's matching nonnegative numeric field. Missing inputs leave the score unknown and sort last. Use comparable, normalized fields. `migration_dependency_plan` accepts an ID-to-prerequisites mapping including empty lists for independent work. Unknown dependencies and cycles produce errors. Each option in `compare_migration_options` supplies id, duration, cost and a replacements mapping from asset IDs to hypothetical factor lists. Keep units consistent across options. The resulting comparisons and governance records require human review.
