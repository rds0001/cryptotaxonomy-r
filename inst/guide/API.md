# CryptoTaxonomy R API reference

Use each signature with the module or package loaded. See [Guide](Guide.md) for workflow, failure states and data contracts. All identifiers refer to the installed snapshot.

## Complexity

Load with `library(cryptotaxonomy)`. Use `?list_classes` for argument help.

### D01-F01 · list_classes

`list_classes(kind = NULL)`

Filter decision, search and function records by kind.

### D01-F02 · class_relation

`class_relation(left, right, relation = "subset", assumptions = character())`

Query subset, equal or distinct under optional class assumptions.

### D01-F03 · derive_class_closure

`derive_class_closure(assumptions = character())`

Close decision inclusions under transitivity and flag inconsistent equalities.

Paths retain explicit premises, including both directions of assumed equality.
Non-equality adds no inclusion. Ignore all conclusions of a conflicted overlay.

### D01-F04 · classify_runtime

`classify_runtime(expression, variable = "n", n = 2)`

Evaluate log2 cost and inclusive growth classes for a restricted symbolic grammar.

### D01-F05 · compare_runtime

`compare_runtime(left, right, n, variable = "n")`

Rank the toy expressions at n and separately by growth up to constant factors.

### D01-F06 · query_complexity_hypothesis

`query_complexity_hypothesis(name, assumption = NULL)`

Return a named hypothesis or the baseline status of a decision-class expression.

### D01-F07 · search_decision_relation

`search_decision_relation(problem)`

Report only the explicit prefix-extension reduction for SAT or NP witnesses.

### D01-F08 · query_sampling_scope

`query_sampling_scope(assumption)`

Prevent promotion of decision hypotheses to a general sampling statement.

## Problems

Load with `library(cryptotaxonomy)`. Use `?list_problems` for argument help.

### D02-F01 · list_problems

`list_problems(family = NULL, model = NULL, distribution = NULL)`

Filter problem templates by family, task type and input regime.

### D02-F02 · get_problem_variant

`get_problem_variant(problem)`

Retrieve a template with the parameters needed for an instance claim.

### D02-F03 · list_assumptions

`list_assumptions(family = NULL, adversary = "classical")`

Build scoped candidate hardness assumptions for a family.

### D02-F04 · get_assumption

`get_assumption(problem, adversary = "classical")`

Construct a hypothetical hardness premise for a specified adversary.

This is a scenario template, never a baseline endorsement.

### D02-F05 · query_problem_relations

`query_problem_relations(problem, direction = "left")`

Return direct left <= right reductions on the requested side.

### D02-F06 · compare_problem_variants

`compare_problem_variants(left, right)`

Expose differences without inferring an equivalence or strength order.

### D02-F07 · assumption_dependencies

`assumption_dependencies(problem)`

Show necessary hardness conditions and sufficient alternative premises separately.

### D02-F08 · problem_solver_scope

`problem_solver_scope(problem, parameters = NULL)`

Close exact, all-input solver consequences at a single unchanged parameter scope.

## Schemes

Load with `library(cryptotaxonomy)`. Use `?list_primitives` for argument help.

### D03-F01 · list_primitives

`list_primitives(functionality = NULL)`

Group catalogue entries by cryptographic function.

### D03-F02 · list_schemes

`list_schemes(family = NULL, primitive = NULL)`

Filter schemes by mathematical family and primitive.

### D03-F03 · get_scheme

`get_scheme(scheme)`

Retrieve a scheme by exact catalogue ID.

### D03-F04 · list_parameter_sets

`list_parameter_sets(scheme = NULL)`

Return parameter records with units in the field names.

### D03-F05 · get_parameter_set

`get_parameter_set(parameter)`

Resolve a parameter ID without selecting defaults.

### D03-F06 · resolve_alias

`resolve_alias(name)`

Resolve only listed aliases and case variants, preserving historical versions.

### D03-F07 · list_security_properties

`list_security_properties()`

List property identifiers with their game or goal descriptions.

### D03-F08 · scheme_assumptions

`scheme_assumptions(scheme, goal)`

List indicative risk factors for a goal without asserting a proof reduction.

### D03-F09 · compare_security_categories

`compare_security_categories(left, right)`

Compare only within a common nominal scale, with no transfer of practical claims.

### D03-F10 · standard_status

`standard_status(scheme, as_of = NULL)`

Read the recorded milestone if available by the specified ISO date.

### D03-F11 · query_information_theoretic

`query_information_theoretic(scheme)`

Report separate OTP and QKD model conditions and exclusions.

### D03-F12 · compare_scheme_families

`compare_scheme_families(left, right)`

Compare family, function and shared factors without generalizing breaches.

## Attacks

Load with `library(cryptotaxonomy)`. Use `?list_attack_models` for argument help.

### D04-F01 · list_attack_models

`list_attack_models(execution = NULL)`

Filter descriptive models by execution platform.

### D04-F02 · get_attack_model

`get_attack_model(model)`

Retrieve a model with targets, prerequisites and evidence dimensions.

### D04-F03 · list_event_types

`list_event_types()`

Return the abstract event taxonomy.

### D04-F04 · classify_discovery

`classify_discovery(discovery)`

Validate how a model was discovered independently of execution.

### D04-F05 · classify_execution

`classify_execution(execution)`

Validate the execution model independently of who discovered it.

### D04-F06 · attack_targets

`attack_targets(model)`

Return scoped mathematical or security targets.

### D04-F07 · attack_prerequisites

`attack_prerequisites(model)`

Retrieve necessary abstract conditions, excluding any implementation steps.

### D04-F08 · attack_maturity

`attack_maturity(model)`

Separate theory, demonstration, cost, practicality and scaling evidence.

### D04-F09 · query_shor_scope

`query_shor_scope(target)`

Check problem-family scope with no claim about hardware feasibility.

### D04-F10 · query_grover_scope

`query_grover_scope(bits)`

Return ideal single-target search order in oracle queries for 2**bits entries.

## Knowledge

Load with `library(cryptotaxonomy)`. Use `?load_snapshot` for argument help.

### D05-F01 · load_snapshot

`load_snapshot()`

Read and freeze the pinned snapshot on first use.

### D05-F02 · validate_snapshot

`validate_snapshot(snapshot)`

Validate schema, source links, class edges, rule identity and chronology.

### D05-F03 · list_sources

`list_sources()`

Return source metadata by identifier, independent of evidence maturity.

### D05-F04 · get_evidence

`get_evidence(claim)`

Find source records for a claim, rule or catalog identifier.

### D05-F05 · query_as_of

`query_as_of(known, valid = known, records = NULL)`

Reconstruct selected FIPS milestones with independent knowledge and validity dates.

### D05-F06 · compare_snapshots

`compare_snapshots(left, right)`

Compare active statements by stable ID, including withdrawals.

### D05-F07 · trace_provenance

`trace_provenance(claim)`

Trace an ID to a statement, evidence and pinned snapshot.

### D05-F08 · export_snapshot

`export_snapshot(path)`

Export a new local copy of the complete snapshot.

### D05-F09 · resolve_claim_conflict

`resolve_claim_conflict(polarities)`

Aggregate explicit positive and negative evidence without voting.

### D05-F10 · list_source_gaps

`list_source_gaps()`

Enumerate documented limitations of this knowledge version.

## Reasoning

Load with `library(cryptotaxonomy)`. Use `?validate_rule` for argument help.

### D06-F01 · validate_rule

`validate_rule(rule)`

Accept an exact registered rule or an explicitly hypothetical ground clause.

### D06-F02 · validate_reduction

`validate_reduction(reduction)`

Require an exact registered relation or a fully scoped hypothetical contract.

### D06-F03 · apply_reduction

`apply_reduction(reduction, solver, context)`

For A <= B require a B solver and every transfer guard to conclude solver A.

### D06-F04 · derive_hardness

`derive_hardness(reduction, hard, context)`

Transfer hardness of A to B only under explicitly matched bounds and scope.

### D06-F05 · assess_assurance

`assess_assurance(paths, events)`

Evaluate alternative conjunctions of assumptions independently of attacks.

### D06-F06 · infer

`infer(events, rules = NULL)`

Compute bounded deterministic closure. Reject the entire overlay on conflict.

### D06-F07 · check_consistency

`check_consistency(result)`

Return atoms whose two polarities occur in the attempted closure.

### D06-F08 · explain_fact

`explain_fact(result, fact)`

Walk one deterministic proof including every premise, or return an empty map.

### D06-F09 · explain_non_derivation

`explain_non_derivation(result, fact)`

List unmet premises by clause. An empty map can indicate no applicable rule.

### D06-F10 · query_assertion_state

`query_assertion_state(result, fact)`

Return SUPPORTED, REFUTED, UNKNOWN or CONFLICT for a signed literal.

### D06-F11 · find_alternative_proofs

`find_alternative_proofs(result, fact)`

Return distinct last steps admitting an acyclic justification of each premise.

### D06-F12 · validate_scenario_overlay

`validate_scenario_overlay(scenario)`

Check a versioned scenario. Resources are integer quantities keyed by unit.

## Scenarios

Load with `library(cryptotaxonomy)`. Use `?create_scenario` for argument help.

### D07-F01 · create_scenario

`create_scenario(events, discovery = "human", resources = NULL)`

Create an immutable overlay of hypothetical events and declared resources.

### D07-F02 · evaluate_scenario

`evaluate_scenario(scenario, rules = NULL)`

Evaluate an overlay without modifying the pinned baseline.

### D07-F03 · compare_scenarios

`compare_scenarios(left, right, rules = NULL)`

Compare two overlays on the same snapshot with the same extra clauses.

### D07-F04 · combine_scenarios

`combine_scenarios(left, right, rules = NULL)`

Evaluate the union, rejecting incompatible budgets and flagging conflicts.

### D07-F05 · list_affected_schemes

`list_affected_schemes(result)`

List explicit break:parameter:property consequences.

### D07-F06 · list_invalidated_assumptions

`list_invalidated_assumptions(result)`

List explicit invalidations and refuted hardness literals.

### D07-F07 · list_remaining_unknowns

`list_remaining_unknowns(result, queries)`

Restrict the unknown set to explicit questions of interest.

### D07-F08 · reverse_stress

`reverse_stress(target, universe, rules = NULL, max_size = NULL, limit = 10000)`

Enumerate inclusion-minimal sufficient sets, smallest cardinalities first.

### D07-F09 · scenario_sensitivity

`scenario_sensitivity(scenario, events, rules = NULL)`

Toggle one event per evaluation, keeping resources and provenance fixed.

### D07-F10 · explain_scenario

`explain_scenario(result)`

Return one proof step per literal, restricted to conflict traces on rejection.

### D07-F11 · replay_scenario

`replay_scenario(result)`

Require the same snapshot, fingerprint, inputs, conclusions and proof records.

## Visualization

Load with `library(cryptotaxonomy)`. Use `?dependency_graph` for argument help.

### D08-F01 · dependency_graph

`dependency_graph()`

Use a separate node per conjunction to preserve AND semantics.

### D08-F02 · inclusion_graph

`inclusion_graph()`

Only direct baseline inclusions. No scenario assumptions.

### D08-F03 · attack_matrix

`attack_matrix(results, facts)`

Return one row per named result and literal, including unknowns.

### D08-F04 · explanation_graph

`explanation_graph(result, fact)`

Extract edges in one proof for a requested literal.

### D08-F05 · export_json

`export_json(data, path)`

Write compact sorted UTF-8 JSON. Reject non-finite numbers.

### D08-F06 · export_csv

`export_csv(rows, path)`

Export a flat table and neutralize spreadsheet formulas including headers.

### D08-F07 · export_dot

`export_dot(graph, path)`

Write quoted Graphviz DOT without invoking a renderer.

### D08-F08 · export_svg

`export_svg(graph, path)`

Render a static edge diagram in source, relationship and destination lanes.

### D08-F09 · get_glossary

`get_glossary(term = NULL)`

Look up class definitions and domain terminology.

## Estimation

Load with `library(cryptotaxonomy)`. Use `?validate_resource_model` for argument help.

### D09-F01 · validate_resource_model

`validate_resource_model(model)`

Check declared parameter, dimensions, provenance and probability.

### D09-F02 · estimate_resource_vector

`estimate_resource_vector(model, scale = 1, dimensions = NULL)`

Apply a declared linear sensitivity multiplier to selected dimensions.

### D09-F03 · compare_resource_vectors

`compare_resource_vectors(left, right)`

Compare same-basis dimensions using conservative Pareto dominance.

### D09-F04 · check_budget

`check_budget(required, budget, guards = TRUE, success = NULL, target = NULL)`

Check necessary dimensions plus optional success and prerequisite gates.

### D09-F05 · convert_compatible_units

`convert_compatible_units(value, source, target)`

Convert time or binary storage units on the same basis.

### D09-F06 · estimate_query_search

`estimate_query_search(bits)`

Idealized one-marked-item query order for a domain of size 2**bits.

### D09-F07 · compare_cost_bounds

`compare_cost_bounds(left, right)`

Compare two scalar costs or closed intervals in one unit.

### D09-F08 · resource_sensitivity

`resource_sensitivity(model, scales, dimensions = NULL)`

Evaluate explicit linear sensitivities without hardware conversion.

### D09-F09 · select_nondominated_models

`select_nondominated_models(vectors)`

Keep incomparable and uncertain costs alongside nondominated points.

### D09-F10 · import_estimator_result

`import_estimator_result(path)`

Read one locally supplied JSON model with provenance.

## Risk

Load with `library(cryptotaxonomy)`. Use `?validate_combiner_contract` for argument help.

### D10-F01 · validate_combiner_contract

`validate_combiner_contract(contract)`

Require a scoped proof reference, adversary and dependency conditions.

### D10-F02 · assess_hybrid_kem

`assess_hybrid_kem(contract, states)`

Apply an explicitly supplied robust-combiner premise.

### D10-F03 · assess_hybrid_signature

`assess_hybrid_signature(contract, states)`

Evaluate the bound dual-signature verification policy.

### D10-F04 · common_risk_factors

`common_risk_factors(assets)`

Find factors shared by at least two asset IDs.

### D10-F05 · factor_exposure

`factor_exposure(assets)`

Compute non-additive factor shares using total portfolio weight.

### D10-F06 · concentration_index

`concentration_index(assets)`

Compute HHI only from explicit complete allocations.

### D10-F07 · compare_diversification

`compare_diversification(before, after)`

Report separate denominators and per-factor change.

### D10-F08 · portfolio_stress

`portfolio_stress(assets, events)`

Count each asset once across explicitly matched exposures.

### D10-F09 · reverse_portfolio_stress

`reverse_portfolio_stress(assets, events, target, max_size = 4, limit = 10000)`

Enumerate inclusion-minimal event sets within two explicit bounds.

## Protocols

Load with `library(cryptotaxonomy)`. Use `?list_protocol_profiles` for argument help.

### D11-F01 · list_protocol_profiles

`list_protocol_profiles()`

List profile IDs, scoped conditions and cryptographic roles.

### D11-F02 · get_protocol_profile

`get_protocol_profile(profile)`

Resolve an exact versioned profile.

### D11-F03 · map_protocol_dependencies

`map_protocol_dependencies(profile, bindings)`

Attach declared parameter and property pairs to each role.

### D11-F04 · assess_forward_secrecy

`assess_forward_secrecy(profile, events, archived = NULL)`

Distinguish late signature exposure from matching exchange shocks.

### D11-F05 · assess_pki

`assess_pki(signature, anchor)`

Separate certificate and trust anchor events from decryption.

### D11-F06 · assess_tls

`assess_tls(profile, events, archived = NULL)`

Report scoped authentication, cipher and transcript exposure.

### D11-F07 · assess_ssh_vpn

`assess_ssh_vpn(profile, events)`

Project role-level shocks onto SSH or IKE without discovery.

### D11-F08 · assess_software_signing

`assess_software_signing(signature, lifetime, capability)`

Assess signed-manifest authentication over a verification lifetime.

### D11-F09 · assess_bitcoin_profile

`assess_bitcoin_profile(public_key, signature, hash_event)`

Report only a key-dependent signature scenario for a P2PKH output.

## Cbom

Load with `library(cryptotaxonomy)`. Use `?load_cbom` for argument help.

### D12-F01 · load_cbom

`load_cbom(path)`

Read validated metadata without resolving external references.

### D12-F02 · validate_cbom

`validate_cbom(data)`

Validate the documented subset, including local dependency references.

### D12-F03 · normalize_cbom

`normalize_cbom(data)`

Map flat components while retaining unrecognized component fields.

### D12-F04 · import_inventory

`import_inventory(path)`

Import a local version 1.0 generic metadata inventory.

### D12-F05 · resolve_inventory_asset

`resolve_inventory_asset(asset)`

Resolve exact parameter aliases without choosing missing parameters.

### D12-F06 · report_unmapped_assets

`report_unmapped_assets(assets)`

Retain unresolved entries and mapping reasons.

### D12-F07 · inventory_coverage

`inventory_coverage(assets)`

Count parameter mappings, including unclassified entries.

### D12-F08 · export_normalized_inventory

`export_normalized_inventory(assets, path)`

Export a versioned normalized local file including source lineage.

## Enterprise

Load with `library(cryptotaxonomy)`. Use `?map_business_exposure` for argument help.

### D13-F01 · map_business_exposure

`map_business_exposure(assets, events, property = NULL)`

Link declared factors to business roles and scoped objectives.

### D13-F02 · assess_hndl

`assess_hndl(lifetime, capability, archived)`

Evaluate an explicitly archived ciphertext scenario.

### D13-F03 · assess_mosca

`assess_mosca(x, y, z)`

Compare secrecy plus migration to capability time in the same unit.

### D13-F04 · assess_authenticity_horizon

`assess_authenticity_horizon(signature, anchor, capability)`

Compare separate verification and trust lifetimes with one scenario.

### D13-F05 · prioritize_migration

`prioritize_migration(assets, weights)`

Rank complete user-scored records by a nonnegative weighted sum.

### D13-F06 · migration_dependency_plan

`migration_dependency_plan(dependencies)`

Topologically group independent changes into waves.

### D13-F07 · compare_migration_options

`compare_migration_options(assets, events, options)`

Present residual fractions alongside declared costs and durations.

### D13-F08 · assess_residual_risk

`assess_residual_risk(assets, events, replacements)`

Recalculate stress after hypothetical factor replacement.

### D13-F09 · report_governance

`report_governance(assets, events)`

Report conditional exposure, source lineage and open approvals.

### D13-F10 · make_synthetic_inventory

`make_synthetic_inventory()`

Fictitious policy labels under mixed protocol and unknown exposures.

## Integration

Load with `library(cryptotaxonomy)`. Use `?list_capabilities` for argument help.

### D14-F01 · list_capabilities

`list_capabilities()`

Enumerate stable IDs, import paths and contracts.

### D14-F02 · validate_data_contracts

`validate_data_contracts(entity, data)`

Check a record against a named v1 structural profile and selected semantic guards.

### D14-F03 · run_reference_recipe

`run_reference_recipe(recipe = "E14")`

Execute one of fourteen deterministic analytical or synthetic examples.

### D14-F04 · verify_reproducibility

`verify_reproducibility(left, right)`

Compare sorted JSON and replay scenario fingerprints where present.

### D14-F05 · check_resource_integrity

`check_resource_integrity()`

Re-read disk and check every SHA-256 even with a warm cache.

### D14-F06 · build_report

`build_report(result, queries = NULL)`

Render a concise text report including sources and unmet premises.

### D14-F07 · package_diagnostics

`package_diagnostics()`

Report runtime, snapshot, optional dependency requirements and verification.
