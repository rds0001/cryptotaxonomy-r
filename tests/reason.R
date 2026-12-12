library(cryptotaxonomy)
rule <- function(i,p,q) list(id=i,premises=p,conclusion=q,source="hypothesis")
toy <- list(rule("ab",c("A","B"),"T"),rule("c","C","T"))
ctx <- list(model="classical",distribution="worst",parameter="x",loss="polynomial",error="zero",goal="decision")
red <- c(list(id="ab",left="A",right="B",source="hypothesis"),ctx)
stopifnot(validate_reduction(red),apply_reduction(red,"B",ctx)$derived=="solver:A",
          is.null(apply_reduction(red,"A",ctx)$derived),
          derive_hardness(red,"A",ctx)$derived=="hard:B",
          is.null(derive_hardness(red,"B",ctx)$derived),
          "parameter" %in% apply_reduction(red,"B",list())$missing,
          assess_assurance(list("A"),"!A")$state=="INVALIDATED",
          assess_assurance(list("A","B"),c("!A","B"))$state=="PARTIAL")
a <- infer(character())
b <- infer("eq:P:BQP")
z <- infer(c("eq:P:BQP","in:NP:BQP"))
stopifnot("in:P:PSPACE" %in% a$facts,query_assertion_state(a,"in:NP:BQP")=="UNKNOWN",
          "eq:P:BPP" %in% b$facts,!"eq:P:NP" %in% b$facts,
          all(c("eq:P:BQP","in:NP:BQP") %in% names(explain_fact(z,"eq:P:NP"))),
          all(c("search:SAT:P","search:SAT:quantum") %in% z$facts),
          identical(a,infer(character())),
          query_assertion_state(infer("!eq:P:NP"),"eq:P:NP")=="REFUTED")
bad <- infer(c("eq:NP:P","!eq:P:NP"))
stopifnot(!length(bad$facts),check_consistency(bad)=="eq:P:NP",
          query_assertion_state(bad,"eq:P:NP")=="CONFLICT",
          query_assertion_state(bad,"T")=="UNKNOWN")
cyc <- list(rule("a","A","B"),rule("b","B","A"))
stopifnot(validate_rule(toy[[1]]),
          inherits(try(validate_rule(rule("a","A","! !")),silent=TRUE),"try-error"),
          identical(infer(c("A","Z"),cyc),infer(c("Z","A"),rev(cyc))),
          length(find_alternative_proofs(infer(c("A","B","C"),toy),"T"))==2,
          explain_non_derivation(infer("A",toy),"T")$missing$ab=="B")
u <- LETTERS[1:4]
stress <- reverse_stress("T",u,toy)
stopifnot(stress$complete,identical(stress$minimal_sets,list("C",c("A","B"))),
          !reverse_stress("T",u,toy,max_size=1)$complete,
          !reverse_stress("T",u,toy,limit=1)$complete)
a <- create_scenario(c("practical:factoring:RSA-2048","theory:Shor","invalidated:toy"))
b <- create_scenario(a$events,discovery="AI-assisted")
z <- evaluate_scenario(a)
stopifnot(validate_scenario_overlay(a),
          inherits(try(create_scenario("A",resources=list(bytes=-1)),silent=TRUE),"try-error"),
          list_affected_schemes(z)=="break:RSA-2048:key-recovery",
          list_invalidated_assumptions(z)=="invalidated:toy",
          list_remaining_unknowns(z,c("break:RSA-4096:key-recovery","theory:Shor"))=="break:RSA-4096:key-recovery",
          identical(replay_scenario(z),z),
          evaluate_scenario(b)$fingerprint!=z$fingerprint,
          !length(compare_scenarios(a,b)$added),
          combine_scenarios(create_scenario("A"),create_scenario("!A"))$conflicts=="A",
          "break:P-256:key-recovery" %in% scenario_sensitivity(a,"practical:ECDLP:P-256")[[1]]$added,
          explain_scenario(z)[["break:RSA-2048:key-recovery"]]$source=="R-RSA")
reg <- query_problem_relations("RSA-INVERSION")[[1]]
guards <- reg[c("scope","model","loss","error")]
stopifnot(query_assertion_state(infer(character()),"eq:P:EXP")=="REFUTED",
          length(infer("eq:P:EXP")$conflicts)>0L,
          query_assertion_state(infer("!eq:P:NP"),"in:NP:P")=="REFUTED",
          validate_reduction(reg),
          apply_reduction(reg,"FACTORING",guards)$derived=="solver:RSA-INVERSION",
          derive_hardness(reg,"RSA-INVERSION",guards)$derived=="hard:FACTORING")
guards$scope <- "other"
stopifnot(apply_reduction(reg,"FACTORING",guards)$missing=="scope")
reg$left <- "DLP"
stopifnot(inherits(try(validate_reduction(reg),silent=TRUE),"try-error"))
standalone <- infer("decision:SAT:amplified")
stopifnot(!"search:SAT:quantum" %in% standalone$facts,
          explain_non_derivation(standalone,"search:SAT:quantum")$missing[["SAT-QUANTUM"]]=="in:NP:BQP")
