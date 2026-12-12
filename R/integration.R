list_capabilities <- function() load_snapshot()$api
validate_data_contracts <- function(entity,data) {
  schema <- load_snapshot()$contracts[[entity]]
  stopifnot(!is.null(schema),is.list(data),!anyDuplicated(names(data)))
  if(identical(schema$additionalProperties,FALSE)) stopifnot(setequal(names(data),unlist(schema$required)))
  for(key in names(schema$properties)) {
    v <- data[[key]]
    spec <- schema$properties[[key]]
    ok <- switch(spec$type,string=is.character(v) && length(v)==1 && !is.na(v) && nzchar(v),
      number=is.numeric(v) && length(v)==1 && is.finite(v) && v>=0,
      array=(is.list(v) || is.character(v)) && is.null(names(v)),
      object=is.list(v) && (length(v)==0 || !is.null(names(v))))
    if(!ok || (!is.null(spec$const) && !identical(v,spec$const)) ||
       (!is.null(spec$enum) && !v %in% unlist(spec$enum))) stop("Invalid field ",key)
    if(!is.null(spec$items)) for(item in v) stopifnot(is.character(item),length(item)==1,!is.na(item),nzchar(item))
  }
  .ct_sort(data)
  switch(entity,Rule=validate_rule(data),Reduction=validate_reduction(data),
    Scenario=validate_scenario_overlay(data),Snapshot=validate_snapshot(data),
    CombinerContract=validate_combiner_contract(data),ResourceVector=validate_resource_model(data),
    AnalysisResult=replay_scenario(data))
  TRUE
}
check_resource_integrity <- function() validate_snapshot(.ct_load())
package_diagnostics <- function() list(package="cryptotaxonomy",
  version=as.character(utils::packageVersion("cryptotaxonomy")),runtime=R.version.string,
  snapshot_id=.pin,integrity=check_resource_integrity(),external_runtime_dependencies=c("jsonlite","digest"))
verify_reproducibility <- function(left,right) {
  for(x in list(left,right)) if(is.list(x) && !is.null(x$fingerprint) && !is.null(x$scenario)) replay_scenario(x)
  identical(.ct_sort(left),.ct_sort(right))
}
build_report <- function(result,queries=NULL) {
  replay_scenario(result)
  events <- result$scenario$events
  lines <- c("CryptoTaxonomy | conditional analysis",paste("Snapshot",result$snapshot_id),
    paste("Analysis",result$fingerprint),paste("Assumptions",if(length(events)) paste(events,collapse=", ") else "(baseline)"))
  if(length(result$conflicts)) lines <- c(lines,paste("CONFLICT | rejected",paste(result$conflicts,collapse=", ")))
  if(is.null(queries)) queries <- setdiff(result$facts,infer(character())$facts)
  refs <- character()
  for (fact in queries) {
    state <- query_assertion_state(result,fact)
    path <- explain_fact(result,if(state=="REFUTED") .rs_neg(fact) else fact)
    lines <- c(lines,paste(fact,state,sep=" | "))
    for(target in names(path)) {
      r <- path[[target]]
      lines <- c(lines,sprintf("  %s [%s] %s -> %s",r$id,r$source,paste(r$premises,collapse=", "),target))
      refs <- union(refs,r$source)
    }
    if(state=="UNKNOWN") lines <- c(lines,paste("  Missing",.ct_json(explain_non_derivation(result,fact)$missing)))
  }
  sources <- list_sources()
  for(i in sort(intersect(refs,names(sources)))) lines <- c(lines,paste(i,sources[[i]]$url,sources[[i]]$locator))
  paste(c(lines,"Unknowns remain unresolved. No certification or forecast."),collapse="\n")
}
run_reference_recipe <- function(recipe="E14") {
  p <- load_snapshot()$profiles
  stopifnot(is.character(recipe),length(recipe)==1)
  out <- switch(recipe,
    E01=list(chain=class_relation("P","PSPACE"),open=class_relation("NP","BQP")),
    E02=list("eq:P:BQP"=explain_fact(infer("eq:P:BQP"),"eq:P:BPP"),
             "eq:P:NP"=explain_fact(infer("eq:P:NP"),"search:SAT:P"),
             "theory:Shor"=explain_fact(infer("theory:Shor"),"asymptotic:quantum:factoring")),
    E03=assess_assurance(list("A"),"!A"),
    E04=attack_matrix(list(rsa=infer("practical:factoring:RSA-2048"),ec=infer("practical:ECDLP:P-256")),
        c("break:RSA-2048:key-recovery","break:RSA-4096:key-recovery","break:P-256:key-recovery")),
    E05=attack_matrix(list(hypothesis=infer("break:ML-KEM-768:key-recovery")),
        c("break:ML-KEM-768:key-recovery","break:ML-DSA-65:key-recovery","break:ML-KEM-512:key-recovery")),
    E06=lapply(list("8"=8,"10"=10,"11"=11),function(n) check_budget(list(units=c(9,11)),list(units=n))),
    E07={
      states <- list(A="broken",B="retained")
      p$kem$components <- unlist(p$kem$components)
      p$signature$components <- unlist(p$signature$components)
      z <- list(kem=assess_hybrid_kem(p$kem,states),both=assess_hybrid_signature(p$signature,states))
      p$kem$guards$shared <- FALSE
      p$signature$policy <- "either"
      z$shared_failure <- assess_hybrid_kem(p$kem,states)
      z$either <- assess_hybrid_signature(p$signature,states)
      z
    },
    E08=reverse_stress("T",c("A","B","C"),p$toy_rules),
    E09=list(tls=assess_tls("TLS1.3","signature",TRUE),bitcoin=assess_bitcoin_profile(FALSE,TRUE,FALSE)),
    E10=inventory_coverage(normalize_cbom(p$cbom)),
    E11={
      assets <- make_synthetic_inventory()
      list(before=report_governance(assets,"RSA"),after=assess_residual_risk(assets,"RSA",list(gateway="alternative")),
        hndl=assess_hndl(10,8,TRUE),shares=factor_exposure(assets))
    },
    E12=compare_snapshots(query_as_of("2023-09-01"),query_as_of("2024-08-13")),
    E13={
      r <- infer("eq:P:BQP")
      list(edges=explanation_graph(r,"eq:P:BPP"),report=build_report(r,c("eq:P:BPP","eq:P:NP")))
    },
    E14={
      r <- infer("eq:P:BQP")
      list(integrity=check_resource_integrity(),state=query_assertion_state(r,"eq:P:BPP"),
        replay=verify_reproducibility(r,replay_scenario(r)))
    },stop("Expected E01 through E14"))
  list(recipe=recipe,snapshot_id=.pin,value=out,fingerprint=.ct_sha(.ct_json(.ct_sort(out))))
}
