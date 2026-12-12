library(cryptotaxonomy)
stopifnot(
  length(list_classes("search")) == 1,
  class_relation("P","PSPACE") == "SUPPORTED",
  class_relation("NP","BQP") == "UNKNOWN",
  class_relation("BQP","NP") == "UNKNOWN",
  class_relation("P","BPP","equal","P=BQP") == "SUPPORTED",
  class_relation("P","NP","equal","P=BQP") == "UNKNOWN",
  class_relation("P","NP","equal",c("P=BQP","NP<=BQP")) == "SUPPORTED",
  class_relation("P","NP","equal","P!=NP") == "REFUTED",
  class_relation("P","NP","equal",c("P!=NP","P=NP")) == "CONFLICT",
  class_relation("NP","BQP",assumptions="P=NP")=="SUPPORTED",
  class_relation("P","BQP","equal","BPP=BQP")=="UNKNOWN",
  query_sampling_scope("P=BQP")$sampling=="UNKNOWN",
  search_decision_relation("SAT")$verification,
  search_decision_relation("ECDLP")$status=="UNKNOWN",
  query_complexity_hypothesis("SETH")$status=="CONJECTURED"
)
pair <- compare_runtime("n^3*2^1000","2^(0.05*n)",1000)
stopifnot(
  abs(pair$left$log2_cost-1029.897)<0.001, pair$right$log2_cost==50,
  pair$finite_faster=="right", pair$asymptotic_faster=="left",
  "subexponential" %in% classify_runtime("2^(log2(n)^2)")$classes,
  inherits(try(classify_runtime("evil()"),silent=TRUE),"try-error"),
  length(list_problems("lattice","search","worst-case"))>0,
  get_problem_variant("SVP")$variant=="exact",
  compare_problem_variants("LWE","RLWE")$equivalence=="UNKNOWN",
  query_problem_relations("RSA-INVERSION")[[1]]$right=="FACTORING",
  !"FACTORING" %in% problem_solver_scope("RSA-INVERSION")$solves,
  length(problem_solver_scope("ECDLP","P-256")$solves)==3,
  length(list_assumptions())>0, get_assumption("MLWE")$status=="CONJECTURED",
  length(assumption_dependencies("MLWE")$requires)==0,
  length(list_primitives("signature"))>0,
  length(list_schemes("lattice","KEM"))>0, get_scheme("ML-KEM")$primitive=="KEM",
  get_parameter_set("ML-KEM-768")$ciphertext_bytes==1088,
  get_parameter_set("ML-DSA-65")$signature_bytes==3309,
  length(list_parameter_sets("SLH-DSA"))==12,
  resolve_alias("Kyber768")!="ML-KEM-768", resolve_alias("ml-kem-768")=="ML-KEM-768",
  is.null(resolve_alias("unknown")),
  standard_status("ML-KEM","2023-01-01")=="UNKNOWN",
  standard_status("ML-KEM","2024-08-13")=="FINAL",
  standard_status("SIKE")=="BROKEN_HISTORICAL",
  scheme_assumptions("ML-KEM","IND-CCA")$factors[[1]]=="MLWE",
  scheme_assumptions("ML-KEM","EUF-CMA")$status=="UNKNOWN",
  length(list_security_properties())>=10,
  compare_security_categories("RSA-2048","AES-256")$left$strength_bits==112,
  compare_security_categories("ML-KEM-768","AES-256")$comparison=="INCOMPARABLE",
  length(query_information_theoretic("OTP")$conditions)>0,
  compare_scheme_families("ML-KEM","ML-DSA")$same_family,
  length(list_attack_models("classical"))>0, get_attack_model("Shor")$execution=="quantum",
  length(list_event_types())>0, classify_discovery("AI-assisted")=="AI-assisted",
  classify_execution("hybrid")=="hybrid",
  inherits(try(classify_execution("AI-assisted"),silent=TRUE),"try-error"),
  "ECDLP" %in% attack_targets("Shor"), length(attack_prerequisites("Grover"))>0,
  attack_maturity("Shor")$practical=="UNKNOWN", query_shor_scope("RSA-2048")$practical=="UNKNOWN",
  query_shor_scope("ML-KEM-768")$asymptotic=="UNKNOWN", query_grover_scope(128)$log2_query_order==64
)
stopifnot(
  class_relation("P","EXP","distinct")=="SUPPORTED",
  class_relation("P","EXP","equal","P=EXP")=="CONFLICT",
  get_parameter_set("HQC-128")$ciphertext_bytes==4497,
  get_parameter_set("Dilithium3")$signature_bytes==3293,
  startsWith(get_assumption("ECDH","quantum")$status,"ASYMPTOTIC_COUNTEREXAMPLE")
)
stopifnot(
  query_complexity_hypothesis("ETH","subexponential-3SAT-variables")$scenario_state=="REFUTED",
  query_complexity_hypothesis("P=NP","subexponential-3SAT-variables")$scenario_state=="UNKNOWN",
  standard_status("ML-KEM","2023-08-24")=="DRAFT"
)
for (classes in c("P!=NP","P!=BQP","NP<=BQP")) {
  stopifnot(class_relation("NP","P",assumptions=classes)!="SUPPORTED",
            query_sampling_scope(classes)$sampling=="UNKNOWN")
}
for (bad in c("P<FNP","bad()","P==NP")) {
  stopifnot(inherits(try(derive_class_closure(bad),silent=TRUE),"try-error"))
}
stopifnot(
  inherits(try(compare_runtime("n","2^n",1),silent=TRUE),"try-error"),
  classify_runtime("2^(d^0.5)","d",64)$log2_cost==8,
  !length(list_problems("missing")), !length(list_assumptions("missing")),
  !length(query_problem_relations("SVP")),
  !"ISOGENY" %in% problem_solver_scope("ECDLP")$solves,
  compare_problem_variants("SVP","MLWE")$equivalence=="UNKNOWN",
  !length(list_primitives("missing")), !length(list_schemes("missing")),
  !length(list_parameter_sets("missing")),
  !compare_scheme_families("ML-KEM","HQC")$same_family,
  !any(vapply(list_security_properties(),function(x) x$id=="SAFE",logical(1))),
  !length(list_attack_models("AI-generated")),
  !"discovery" %in% names(list_event_types()),
  inherits(try(classify_discovery("quantum"),silent=TRUE),"try-error"),
  inherits(try(query_grover_scope(0),silent=TRUE),"try-error")
)
for(lookup in list(attack_maturity,attack_prerequisites,attack_targets,get_attack_model,
                   get_problem_variant,assumption_dependencies,get_scheme,query_information_theoretic)) {
  stopifnot(inherits(try(lookup("missing"),silent=TRUE),"try-error"))
}
