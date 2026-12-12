# Fourteen offline reference analyses

Python users can import `run_reference_recipe` from `cryptotaxonomy.integration` or run `cryptotaxonomy recipe E01`. R users can call `library(cryptotaxonomy)` followed by `run_reference_recipe("E01")`. Replace the identifier with any row below. Read the value field and keep the snapshot ID with the result.

| ID | Input | Result to inspect |
| --- | --- | --- |
| E01 | Baseline class inclusions | P ⊆ PSPACE supported, NP ⊆ BQP unknown |
| E02 | Separate P=BQP, P=NP and theoretical Shor premises | Proofs for P=BPP, classical SAT search and asymptotic quantum factoring |
| E03 | Sole assurance path requires A, explicit negation supplied | Invalidated path, attack remains underived |
| E04 | Separate RSA-2048 factoring and P-256 ECDLP capabilities | Two scoped consequences, RSA-4096 unknown |
| E05 | ML-KEM-768 key recovery supplied as a premise | ML-KEM-512 and ML-DSA-65 remain unknown |
| E06 | Required interval [9,11], budgets 8, 10, 11 | Infeasible, unknown, feasible |
| E07 | Toy robust combiner and two signature policies | Conditional retention under the stated guards, unknown with shared failure and conditional exposure under either-signature acceptance |
| E08 | T requires A and B together or C alone | Two minimal sufficient sets after eight candidates |
| E09 | TLS 1.3 signature event and a separate Bitcoin profile | Conditional authentication exposure, no direct TLS archive implication |
| E10 | Flat four-component CycloneDX 1.6 record | One known, two unknown and one unsupported mapping |
| E11 | Nine equal weights, RSA factor and replacement at gateway | Matched weight falls from 2/9 to 1/9, one missing factor mapping persists |
| E12 | FIPS 203 views in September 2023 and August 2024 | Draft leaves the active view and final enters |
| E13 | P=BQP overlay | Proof graph and comparison of supported and unknown equalities |
| E14 | P=BQP overlay, re-evaluation and file integrity | Supported P=BPP and matching replay |

E07 is a conditional model exercise. E11 stipulates the factor labels as policy inputs. Neither example estimates real-world frequencies.
