# Conditional inference, scenario replay and reverse stress

Use these functions to ask which consequences follow from a stated hypothesis, to inspect why they follow and to find smaller sets of hypotheses sufficient for a target. Every event is hypothetical. The engine has no capability to test a real key, system, attack or budget.

## A decision-class example

```python
from cryptotaxonomy import reasoning as r, scenarios as s

base = s.create_scenario(["eq:P:BQP"])
extended = s.create_scenario(["eq:P:BQP", "in:NP:BQP"])
comparison = s.compare_scenarios(base, extended)
assert "eq:P:NP" in comparison["added"]
result = s.evaluate_scenario(extended)
trace = r.explain_fact(result, "eq:P:NP")
assert {"eq:P:BQP", "in:NP:BQP"} <= trace.keys()
assert s.replay_scenario(result) == result
```

```r
library(cryptotaxonomy)
base <- create_scenario("eq:P:BQP")
extended <- create_scenario(c("eq:P:BQP", "in:NP:BQP"))
comparison <- compare_scenarios(base, extended)
stopifnot("eq:P:NP" %in% comparison$added)
result <- evaluate_scenario(extended)
trace <- explain_fact(result, "eq:P:NP")
stopifnot(all(c("eq:P:BQP", "in:NP:BQP") %in% names(trace)))
stopifnot(identical(replay_scenario(result), result))
```

The first overlay supplies BQP ⊆ P. The second additionally supplies NP ⊆ BQP. Together they imply NP ⊆ P. The baseline already contains P ⊆ NP. The resulting equality is conditional on both inputs. Neither overlay states a sampling result or a concrete attack capability.

### Input contract

Use lists or tuples of strings in Python and character vectors or unnamed lists of strings in R. The empty event list is `[]` or `character()`. A literal contains an optional leading `!` and one or more identifiers separated by colons. Each identifier begins with an ASCII letter or digit and may contain further letters, digits, periods, underscores and hyphens. The maximum identifier length is 63 and the maximum literal length is 200. No wildcards, substitutions, shell commands or expressions are executed. Inputs are case sensitive. Preserve spelling when constructing questions.

| Literal | Meaning and scope |
|---|---|
| `in:A:B` | Inclusion of decision classes A ⊆ B. |
| `eq:A:B` | Equality of decision classes. Arguments normalize to the order P, NP, coNP, BPP, BQP, PSPACE, EXP. |
| `!eq:P:NP` | Explicit separation hypothesis. It provides no positive hardness guarantee for any cryptosystem. |
| `theory:Shor` | Include randomized polynomial quantum factoring and prime-field discrete logarithms as asymptotic consequences. |
| `practical:factoring:RSA-2048` | Suppose an all-input capability for matching valid RSA moduli, including sufficient overall resources. |
| `practical:ECDLP:P-256` | Suppose a capability for the matching valid points and generator subgroup, including sufficient overall resources. |
| `break:RSA-2048:key-recovery` | A property-specific consequence. There is no automatic transfer to other sizes or to every protocol role. |
| `!hard:A`, `invalidated:proof1` | Explicit refutation of an assumption or explicit withdrawal of a proof. |
| `asset:demo:leak`, `A` | User-defined ground atoms. They have no automatic links to other facts. |

Additional predicates such as `search`, `asymptotic` or `decision` have exactly the meanings given by the premises and scope in the registered rule records. Custom literals are opaque. The engine validates the form of a parameter or asset identifier without certifying that it exists. An explicit `break:ML-KEM-768:key-recovery` event makes only that scoped claim. A hash collision event gives no preimage consequence without a separate clause.

### Inference and evidence

1. `validate_scenario_overlay` checks the four fields of schema version `"1"`. Up to 256 events and 64 resource quantities are accepted. Discovery can be `human`, `AI-assisted`, `AI-generated` or `mixed`. Resource names should identify the quantity and unit, e.g. `memory_bytes`. Values are integers from zero through 2⁵³−1. Use a Python mapping or an R named list. Resource declarations are provenance. Evaluate feasibility separately with `check_budget` before asserting a practical event.
2. `create_scenario` returns a normalized overlay. Python uses immutable mappings and tuples. R has value semantics. Both implementations copy inputs into detached results. `infer(events, rules)` evaluates a human-discovered overlay with no resource declarations. `evaluate_scenario(scenario, rules)` accepts the full overlay.
3. `validate_rule` checks the exact identity of catalogued rules or the four-field hypothetical grammar below. Each ground clause fires at most once. A wave examines only facts known at the preceding wave. Rules with identical conclusions contribute alternative derivations. The fixed point is finite even with cycles because every new fact belongs to the initial or conclusion vocabulary. Each rule execution retains its identifier, premises and source. Registered conditionals also carry scope, version and review metadata.
4. `check_consistency` identifies atoms with both polarities. At the first contradictory wave the result rejects the entire overlay, returns no accepted facts and retains both proof paths for each contradiction detected in that wave. This conservative policy does not enumerate every possible contradiction. `query_assertion_state` reports CONFLICT for those atoms, UNKNOWN for other atoms of a rejected overlay. In accepted results it reports SUPPORTED for the queried literal, REFUTED for support of its opposite, and UNKNOWN if neither is supported.
5. `explain_fact` returns a map from each literal in one acyclic trace to its proof step. The first step follows earliest derivation depth then rule ID, with explicit inputs preferred. Query the opposite literal to explain a refutation. `explain_scenario` gives one step per recorded fact. `find_alternative_proofs` removes the queried literal, recomputes which premises still have grounded support and returns every viable final step. `explain_non_derivation` shows absent premises per candidate rule. An empty map for an unknown fact indicates absent direct rules, never evidence of safety.

The decision-class rules implement reflexivity, transitivity, equality by mutual inclusion, symmetric equality normalization and the separation implied by a refuted inclusion. When distinctness is known and one inclusion holds, the reverse inclusion is refuted. Baseline P ≠ EXP follows from the [deterministic time hierarchy, slides 13–16](https://users.cms.caltech.edu/~umans/cs21/lec18.pdf). The [subset and equality tests](https://math.libretexts.org/Bookshelves/Combinatorics_and_Discrete_Mathematics/Elementary_Foundations%3A_An_Introduction_to_Topics_in_Discrete_Mathematics_%28Sylvestre%29/09%3A_Sets/9.03%3A_Subsets_and_equality_of_sets) apply to sets of decision languages. These rules are a finite calculus with no claim of complete mathematical deduction.

The SAT witness consequence uses [Arora and Barak, §2.4](https://theory.cs.princeton.edu/complexity/bookWebNov06.pdf). For a hypothetical bounded-error quantum SAT decision algorithm use independent [error amplification](https://www.cs.cornell.edu/courses/cs6810/2026sp/lec14.pdf) on every prefix query. For n variables there are at most n+1 such queries. Bounding each conditional failure by 1/(3(n+1)) gives total failure probability at most 1/3 by the union bound. The proof does not supply practical resource estimates. Likewise [Shor's asymptotic result](https://arxiv.org/abs/quant-ph/9508027v2) is independent of practical hardware. The separate conditional rules for valid keys use [RFC 8017 §§3.1–3.2](https://www.rfc-editor.org/rfc/rfc8017#section-3) and [RFC 6090 §§3.3–4](https://www.rfc-editor.org/rfc/rfc6090#section-3.3).

## Directed reductions and assurance

Use `validate_reduction` on an unchanged record from `query_problem_relations`. Supply a context containing exactly the applicable `scope`, `model`, `loss` and `error` values. Alternatively define a hypothetical contract with the fields below.

```python
guards = dict(model="classical", distribution="worst", parameter="x",
              loss="polynomial", error="zero", goal="decision")
contract = dict(id="ab", left="A", right="B", source="hypothesis", **guards)
assert r.apply_reduction(contract, "B", guards)["derived"] == "solver:A"
assert r.derive_hardness(contract, "A", guards)["derived"] == "hard:B"
assert r.apply_reduction(contract, "A", guards)["derived"] is None
```

```r
guards <- list(model="classical", distribution="worst", parameter="x",
               loss="polynomial", error="zero", goal="decision")
contract <- c(list(id="ab", left="A", right="B", source="hypothesis"), guards)
stopifnot(apply_reduction(contract, "B", guards)$derived == "solver:A")
stopifnot(derive_hardness(contract, "A", guards)$derived == "hard:B")
stopifnot(is.null(apply_reduction(contract, "A", guards)$derived))
```

For A ≤ B, an applicable B solver yields an A solver. Corresponding hardness of A supports hardness of B when the transformation and loss preserve the stated bound. See [Sutner, Weak Reductions, slide 44](https://www.cs.cmu.edu/~15455/pdf/060-polynomial.pdf) for the polynomial many-one case. Each hypothetical field is an identifier for the user's specified model. Use distinct identifiers for distinct variants. The transfer routines check exact agreement and record any missing or mismatched fields. The user must justify the supplied hypothesis and bounds. These routines neither prove arbitrary reduction contracts nor reinterpret average-case statements as worst-case ones.

`assess_assurance` takes a list of alternative proof paths and a vector of supported signed literals. Each path is a conjunction. An explicitly refuted premise invalidates its path. Every premise must be supported for a path to hold. A surviving supported path and a lost path produce PARTIAL. If no path survives and some remain unresolved the overall state is UNKNOWN. A contradiction in the supplied events takes precedence. Proof assessment alone never derives an attack.

## Conditional alternatives and reverse stress

```python
rules = [
    dict(id="ab", premises=["A", "B"], conclusion="T", source="hypothesis"),
    dict(id="c", premises=["C"], conclusion="T", source="hypothesis"),
]
stress = s.reverse_stress("T", ["A", "B", "C", "D"], rules)
assert stress["complete"] and stress["minimal_sets"] == [["C"], ["A", "B"]]
```

```r
rules <- list(
  list(id="ab", premises=c("A","B"), conclusion="T", source="hypothesis"),
  list(id="c", premises="C", conclusion="T", source="hypothesis")
)
stress <- reverse_stress("T", LETTERS[1:4], rules)
stopifnot(stress$complete, identical(stress$minimal_sets, list("C", c("A","B"))))
```

There can be at most 256 extra clauses, each with 1 to 32 premises. IDs must be unique across the base and overlay. The prefix `SYS-` is reserved. The only permitted source for extra clauses is `hypothesis`. A clause requires every premise. Use distinct clauses for alternatives.

`reverse_stress` scans subsets of at most 32 candidate events in ascending cardinality then ASCII order, starting with the empty set. Each accepted subset supporting the target excludes all supersets from the minimal solutions. The default `limit` is 10,000 candidates, with a maximum of 100,000. The `tested` count includes pruned candidates. The `rejected` count includes only conflicting closures actually evaluated. The search uses lazy combination generation. Exhaustive work can still grow exponentially. Restrict `max_size` or `limit` to control it. A result is complete only when all cardinalities and candidates were visited or pruned in the specified universe. An empty incomplete result cannot establish impossibility.

## Comparing and reproducing overlays

- `compare_scenarios` returns added and removed literals for two overlays with the same snapshot and rule set. If either conflicts, the differences remain empty and the conflict list takes precedence.
- `combine_scenarios` evaluates their union. It rejects different values for a shared budget key. Different discovery labels combine as `mixed`.
- `scenario_sensitivity` toggles one event at a time. `list_affected_schemes` filters explicit property breaks. `list_invalidated_assumptions` filters refuted hardness literals and explicit invalidations. Use `explain_fact` with each returned literal for its path. `list_remaining_unknowns` restricts the open set to user-supplied questions.
- `replay_scenario` re-evaluates the native result and requires exact agreement including the pinned snapshot identifier and proof records. Keep the matching package and original inputs for durable replay. Recreate the overlay from inputs after crossing languages. R vectors and Python lists may serialize differently.
- The portable semantic fingerprint is SHA-256 of ASCII lines joined by LF without a final newline. The first three lines contain `v1`, the snapshot ID and the discovery label. The remaining records are events (`E literal`), budgets (`B name integer`), custom clauses (`R id conclusion premise...`), accepted facts (`F literal`) and conflicts (`C atom`). Each group is sorted by literal, budget name or clause ID in byte order. Premises are sorted and duplicates removed. The fingerprint covers semantic inputs and accepted consequences. A digest alone establishes neither scientific validity nor origin.
