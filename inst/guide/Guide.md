# User guide · From a question to an auditable result

## Choose a starting point

1. **Explore a term.** Call `get_glossary("BQP")` and `class_relation("NP","BQP")`. A class label describes a task and computation model. For the decision, sampling and search distinctions see [Catalog](Catalog.md).
2. **Check a scheme.** Start with `get_scheme("ML-KEM")`, then `get_parameter_set("ML-KEM-768")`. The latter includes byte lengths. The former provides goal and factor identifiers. Use `trace_provenance("ML-KEM-768")` for the precise source. A parameter category is a nominal reference, with no universal conversion to attack cost.
3. **Test a hypothesis.** Use `infer` with explicit event literals. The [reasoning guide](Reasoning.md) specifies their grammar. A practical premise already includes the stated capability and its conditions. Supplying a budget alone activates no practical premise. First assess a declared cost vector with `check_budget`. Decide whether its scope supports your premise.
4. **Inspect consequences.** Read conflicts first. Then check each goal and alternative proof. A derived fact remains conditional on its full proof path. A refuted assumption can remove one proof while another survives. An unknown property is an open review item.
5. **Map business exposure.** Supply exact scenario literals as asset factors for direct matching, or use explicit policy labels and keep a separate record of the mapping. A parameter ID supplied by CBOM normalization is a different label from a scoped property event. They require a documented relationship before joining. Never infer all properties from a family name.
6. **Compare options.** Recalculate matched asset weight after changes. Retain the denominator and unresolved entries. Inspect an option's prerequisites, costs and duration individually. Use [Risk](Risk.md) for units, restrictions and complete model assumptions.

Python imports each function from the module shown in the [API reference](API.md). R exports the corresponding name directly. All examples run locally. Use `package_diagnostics()` to identify a build and `list_source_gaps()` to see review limits.

## Evidence and time

The installed snapshot is a curated selection dated 2026-12-12. Its identifier is SHA-256 over the UTF-8 manifest bytes. The manifest binds each JSON file by its raw byte digest. Python freezes the loaded mapping and offers detached copies. R uses copy-on-modify lists. `check_resource_integrity()` checks disk again. Hashes detect a change relative to the installed pin. They cannot establish publisher identity. Archive the matching package with important analyses.

`query_as_of("2024-08-13","2023-10-01")` asks what the selected history knew on the first date about the second. It returns the initial public draft. The [FIPS 203 draft](https://csrc.nist.gov/pubs/fips/203/ipd) was superseded on the date of the [final publication](https://csrc.nist.gov/pubs/fips/203/final). A potential correction appears as a separate notice. These dates concern recorded milestones. The local retrieval date is separate.

For a local historical comparison pass a third argument containing a sequence of statement records with unique id, subject, status, source, known and valid_from. Use ISO dates. An optional supersedes ID must refer to an earlier known record about the same subject. An optional published date documents a separate publication event. The history query selects rows known by the cutoff and valid by the requested date, then removes superseded rows. It caps knowledge at the installed snapshot date. Local rows stay isolated from the inference baseline. Compare two such views with `compare_snapshots`. Replaying an older rule package requires the corresponding installation. The bundled history reconstructs only selected milestones.

A source record describes a publication and locator. Evidence links a claim to one or more records. Review fields refer to the passages consulted. The [source register](Sources.md) contains bibliographic references. External texts have their own licensing terms. A published result, a formal proof and a reproduced practical capability require different evidence. Model maturity is reported separately. The catalog is selective, especially for historical variants, deployment conditions and estimates. It has had internal checks only.

## Contracts, export and replay

`validate_data_contracts` checks one of 18 version 1 record profiles. Inspect the contracts collection in `load_snapshot()` for required fields and types. These are minimum exchange profiles. Some records store units in field names, use IDs as mapping keys, or link scope through a parent record. Dedicated validators add semantic checks for scenarios, rule identities, reductions, resources, combiners, snapshot references and replay. Use `validate_cbom` for the supported CBOM subset.

The graph contains different kinds of evidence. INSTANCE_OF joins a parameter to a scheme. RELIES_ON is descriptive. REDUCES_TO points from the problem solved to the oracle required. Rule nodes collect every required premise. Only registered logical rules and explicit hypothetical clauses take part in inference. The inclusion graph contains direct baseline edges. The matrix lists each requested literal even when its status is unknown.

```python
from cryptotaxonomy import infer
from cryptotaxonomy.visualization import explanation_graph, export_svg
from tempfile import TemporaryDirectory
from pathlib import Path

with TemporaryDirectory() as output:
    graph = explanation_graph(infer(["eq:P:BQP"]), "eq:P:BPP")
    export_svg(graph, Path(output) / "proof.svg")
```

```r
library(cryptotaxonomy)
output <- tempfile(fileext = ".svg")
export_svg(explanation_graph(infer("eq:P:BQP"), "eq:P:BPP"), output)
stopifnot(file.exists(output))
unlink(output)
```

Exports require a new explicit local file. JSON uses sorted record keys and preserves array order. Python emits compact UTF-8 with finite numbers. R uses jsonlite numeric formatting and native vectors. Cross-language replay uses scenario inputs and the semantic fingerprint detailed in [Reasoning](Reasoning.md). Generic JSON and native recipe hashes can differ. The CSV exporter expects flat rows and protects potentially active formula cells. DOT and static SVG require no external renderer. The derivation labels follow the distinction between entities and derivations in [W3C PROV-DM §5.2.1](https://www.w3.org/TR/2013/REC-prov-dm-20130430/#term-Derivation). JSON producers should supply unique names as in [RFC 8259 §4](https://www.rfc-editor.org/rfc/rfc8259.html#section-4).

## Python command line

Use `python -m cryptotaxonomy` or the installed executable followed by a command. Run from the Python project directory for these relative example paths.

| Command | Purpose |
| --- | --- |
| `list schemes`, `list sources`, `list api`, `list recipes` | Read a catalog group or snapshot collection |
| `show ML-KEM-768` | Follow the source link for one record |
| `validate examples/scenario.json` | Validate the overlay and diagnose contradictions |
| `scenario examples/scenario.json` | Evaluate the complete closure |
| `explain examples/scenario.json eq:P:BPP` | Inspect the supplied and opposite polarities |
| `reverse-stress eq:P:BPP eq:P:BQP eq:P:NP --limit 8` | Search a bounded event universe |
| `compare examples/baseline.json examples/scenario.json` | Report changed facts |
| `cbom-import examples/cbom.json` | Read the local inventory subset |
| `report examples/scenario.json eq:P:BPP eq:P:NP` | Print evidence and missing conditions |
| `recipe E11`, `diagnostics` | Exercise an example or inspect the installation |

Exit codes are 0 for successful evaluation including unknowns, 2 for invalid input or unavailable resources and 3 for contradictory scenarios. Standard output is JSON except for report text and command help. Treat any exported lineage as potentially sensitive metadata. Never provide private keys or personal data.
