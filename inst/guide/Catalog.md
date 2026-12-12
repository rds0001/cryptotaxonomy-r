# Cryptographic taxonomy and scope guide

The catalogue answers three different questions. What mathematical statement is being made? Which scheme and precise parameters use the underlying idea? What kind of evidence would support a change to that scheme's risk assessment? Keep these questions separate when joining catalogue data to a portfolio.

Python imports the four modules below. R exposes their functions directly after `library(cryptotaxonomy)`. Identifiers are case-sensitive except in `resolve_alias`. All records come from the installed snapshot. No lookup contacts an external service.

## Follow an assumption through decision classes

```python
from cryptotaxonomy import complexity as c, problems, schemes, attacks

assert c.class_relation("NP", "BQP") == "UNKNOWN"
assert c.class_relation("P", "BPP", "equal", ["P=BQP"]) == "SUPPORTED"
assert c.class_relation("P", "NP", "equal", ["P=BQP"]) == "UNKNOWN"
trace = c.derive_class_closure(["P=BQP", "NP<=BQP"])
assert trace["paths"]["NP<=P"] == ["NP<=BQP", "P=BQP"]
```

```r
library(cryptotaxonomy)
stopifnot(class_relation("NP", "BQP") == "UNKNOWN")
trace <- derive_class_closure(c("P=BQP", "NP<=BQP"))
trace$paths[["NP<=P"]]
```

`list_classes` distinguishes decision, function and search records. Closure operates on languages. Each equality contributes two inclusions. Reflexivity and transitivity give reachability, and mutual reachability gives equality. One shortest chain per ordered pair is stored with assumption text or source IDs. A separation adds a consistency constraint. The deterministic time hierarchy gives the baseline P versus EXP separation. An overlay contradicting a separation returns conflicts. Discard its closure. Only explicitly represented separations are queried, so this procedure is incomplete for arbitrary negative consequences. See [Watrous on quantum complexity](https://cs.uwaterloo.ca/~watrous/Papers/QuantumComputationalComplexity.pdf) and [time hierarchy, slides 13–16](https://users.cms.caltech.edu/~umans/cs21/lec18.pdf).

A decision oracle answers yes or no. `search_decision_relation("SAT")` describes the additional prefix-extension argument. For a witness of at most m bits, use a fixed padded encoding, test existence, choose each next bit by testing extension and verify the completed witness. Amplification with independent runs bounds each adaptive query error conditional on its input. The union bound across m + 1 queries controls total error. `query_sampling_scope("P=BQP")` keeps general quantum sampling unknown. It would need a separate distributional guarantee. See [Arora and Barak, section 2.4](https://theory.cs.princeton.edu/complexity/bookWebNov06.pdf) and [Aaronson on sampling and searching](https://arxiv.org/abs/1009.5104).

## Interpret runtime comparisons

`compare_runtime("n^3*2^1000", "2^(0.05*n)", 1000)` returns log2 costs near 1029.897 and 50. Polynomial growth eventually wins this particular comparison, while the exponential expression is smaller at 1000. Both are toy costs. No timing, hardware or probability calibration is implied.

`classify_runtime` uses a fixed grammar. Replace n with the declared alphabetic size variable and provide an integer size of at least two. Numeric coefficients are decimal literals.

| Expression | Conditions | Leading class |
| --- | --- | --- |
| n, n^p or n^p*2^c | p positive, c nonnegative | polynomial |
| 2^(log2(n)^p) | 1 < p <= 100 | quasipolynomial |
| 2^(n^p) | 0 < p < 1 | subexponential |
| 2^n or 2^(c*n) | c positive | exponential |

The output also lists applicable larger classes through subexponential growth. The asymptotic comparison orders leading terms up to constant factors. A finite comparison uses floating point, so very close values can tie. ETH and SETH use the variable count of bounded-width SAT. A result expressed in formula length or a different computational model requires additional justification. Use `query_complexity_hypothesis("ETH", "subexponential-3SAT-variables")` for the direct contradiction under a hypothetical deterministic worst-case algorithm. The scenario field remains separate from the historical conjecture label. No reduction to other hypotheses is activated. Neither conjecture yields an operational break estimate. See [Impagliazzo and Paturi](https://www.sciencedirect.com/science/article/pii/S0022000000917276).

## Read problem templates and solver implications

`list_problems` filters by family, task model and distribution regime. An ensemble record needs an explicit sampler, parameters, success criterion and instance distribution before any concrete hardness claim. Decision records include distinguishing games. `get_assumption` builds a hypothetical polynomial-time hardness premise. CONJECTURED marks a candidate assumption in the scenario. It does not assert a research consensus or extrapolate worst-case hardness to average inputs.

For each row returned by `query_problem_relations`, left reduces to right under its declared guards. A solver moves from right to left. Hardness moves from left to right with matching losses. `assumption_dependencies` lists only direct conditions. `problem_solver_scope` preserves the supplied parameter label and reports a chain for an exact all-input solver. It cannot certify that arbitrary caller labels meet those guards.

For example, inversion of a valid two-prime RSA permutation reduces to factoring the same modulus. The reverse query yields no such rule. Similarly, a matching elliptic discrete logarithm solver gives a shared-point solver, which permits testing a tuple. The group and representation must remain fixed. No implication connects generic elliptic discrete logarithms to all isogeny problems. See [Handbook of Applied Cryptography, chapter 3, fact 3.30](https://cacr.uwaterloo.ca/hac/about/chap3.pdf).

## Resolve exact scheme versions

```python
assert schemes.resolve_alias("Kyber768") == "Kyber768"
assert schemes.get_parameter_set("ML-KEM-768")["ciphertext_bytes"] == 1088
assert schemes.get_parameter_set("ML-DSA-65")["signature_bytes"] == 3309
assert schemes.compare_security_categories("RSA-2048", "AES-256")["left"]["strength_bits"] == 112
assert attacks.query_grover_scope(128)["log2_query_order"] == 64
```

```r
stopifnot(resolve_alias("Kyber768") == "Kyber768")
get_parameter_set("ML-KEM-768")$ciphertext_bytes
scheme_assumptions("ML-DSA", "EUF-CMA")
query_shor_scope("P-256")
```

The functions `list_primitives`, `list_schemes`, `list_parameter_sets` and `list_security_properties` provide the available filter vocabulary. Empty results indicate limited catalogue coverage. Named curves P-256, P-384 and P-521 denote ECDH profiles here. ECDSA profiles include the ECDSA prefix. Confirm the role explicitly when importing data. Scheme factors describe mathematical dependencies or intended properties. A dependency alone never triggers an inference of compromise. A full proof may involve additional hash, oracle, randomness, authentication or composition assumptions.

Parameter sizes are in bytes or bits as indicated. NIST claimed categories and conventional strength estimates occupy separate scales. Identical nominal labels give no equivalence between attack models. A missing strength remains unknown. Historical candidate rows describe the cited round and can differ from later submissions even when spellings coincide. In particular, a selected proposal has its own record. The original SIKE KEM is marked broken and its historical sizes are descriptive only. Standards milestones with year-only evidence are conservatively dated to year end. This is a finite research snapshot, with no assurance of current approval or complete errata tracking.

Primary references include [FIPS 203, tables 2–3](https://nvlpubs.nist.gov/nistpubs/fips/NIST.FIPS.203.pdf), [FIPS 204, tables 1–2](https://nvlpubs.nist.gov/nistpubs/fips/NIST.FIPS.204.pdf), [FIPS 205, table 2](https://nvlpubs.nist.gov/nistpubs/fips/nist.fips.205.pdf), [SP 800-57 part 1 revision 5, table 2](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-57pt1r5.pdf), [NIST round three](https://nvlpubs.nist.gov/nistpubs/ir/2022/NIST.IR.8413-upd1.pdf) and [NIST round four](https://nvlpubs.nist.gov/nistpubs/ir/2025/NIST.IR.8545.pdf).

## Interpret attack models

`list_attack_models` exposes descriptive records. `classify_discovery` validates human, AI-assisted, AI-generated or unknown provenance independently of `classify_execution` (classical, quantum, hybrid or unknown). Theoretical results, demonstrations, resource estimates, practicality and scaling are independent fields. UNKNOWN signals missing evidence in this snapshot. No automatic maturity progression is assumed.

[Shor's algorithms](https://arxiv.org/abs/quant-ph/9508027) concern asymptotic quantum computation. An ECDLP profile additionally depends on its [group representation and circuit assumptions](https://arxiv.org/abs/1706.06752). [Grover's result](https://arxiv.org/abs/quant-ph/9605043) gives an ideal search query order. Interpreting it requires an explicit predicate, coherent access and target count. The package supplies no attack implementation or physical runtime estimate.

`query_information_theoretic` distinguishes the one-time pad's secrecy requirements from QKD's authenticated channel and device assumptions. Neither record certifies endpoints. The installed source register includes locators and review metadata for the selected passages. Full texts are excluded. External scientific review and complete coverage of proof variants remain open.
