library(cryptotaxonomy)
stopifnot(length(list_capabilities())==133,validate_snapshot(load_snapshot()),
          resolve_claim_conflict(c(TRUE,FALSE))=="CONFLICT",
          resolve_claim_conflict(logical())=="UNKNOWN")
old <- query_as_of("2023-09-01")
new <- query_as_of("2024-08-13")
stopifnot(old$claims[[1]]$status=="DRAFT",new$claims[[1]]$status=="FINAL",
          compare_snapshots(old,new)$removed=="203-ipd",
          identical(query_as_of("2025-12-01","2023-10-01")$claims,old$claims))
p <- tempfile()
export_csv(list(list(label=" =42")),p)
stopifnot(any(grepl("' =42",readLines(p))), inherits(try(export_json(list(),p),silent=TRUE),"try-error"))
unlink(p)
stopifnot(get_parameter_set("RSA-1024")$strength_upper_bound_bits==80,
          get_parameter_set("XMSS-SHA2_10_256")$tree_height==10)
events <- list(list(id="first",subject="demo",status="FINAL",valid_from="2020-03-01",known="2020-05-01",source="fixture"),
               list(id="second",subject="demo",status="WITHDRAWN",valid_from="2021-01-01",known="2021-02-01",source="fixture",supersedes="first"))
stopifnot(!length(query_as_of("2020-04-01","2020-04-01",events)$claims),
          identical(query_as_of("2021-02-01","2021-01-01",events)$claims,events[2]))
for(i in 1:14) {
  result <- run_reference_recipe(sprintf("E%02d", i))
  stopifnot(nchar(result$fingerprint)==64)
}
stopifnot(run_reference_recipe("E10")$value$unknown==2, run_reference_recipe("E14")$value$replay,
    validate_data_contracts("Scenario",create_scenario("A")),
    validate_data_contracts("AnalysisResult",infer("A")),
    validate_data_contracts("Snapshot",load_snapshot()),
    validate_data_contracts("Reduction",query_problem_relations("RSA-INVERSION")[[1]]))
bad <- load_snapshot()
bad$catalog$parameters[[1]]$scheme <- "unknown"
stopifnot(inherits(try(validate_snapshot(bad),silent=TRUE),"try-error"),validate_snapshot(load_snapshot()))
p <- tempfile()
export_json(create_scenario("A"),p)
stopifnot(grepl('"events":["A"]',readLines(p),fixed=TRUE),
          grepl('"resources":{}',readLines(p),fixed=TRUE))
unlink(p)
stopifnot(any(vapply(dependency_graph(), function(e) e$type=="REDUCES_TO",logical(1))))
stopifnot(length(list_sources())>20,length(list_source_gaps())>0,
          get_evidence("ML-KEM-768")[[1]]$id=="CAT-F203",
          trace_provenance("203-final")$statement$status=="FINAL",
          length(inclusion_graph())>=4,nzchar(get_glossary("CBOM")),
          verify_reproducibility(list(a=1,b=2),list(b=2,a=1)),
          check_resource_integrity(),package_diagnostics()$integrity)
r <- infer("theory:Shor")
goal <- "asymptotic:quantum:factoring"
m <- attack_matrix(list(theory=r),c(goal,"break:RSA-2048:key-recovery"))
stopifnot(m[[1]]$state=="SUPPORTED",m[[2]]$state=="UNKNOWN",
          grepl("R-Q",build_report(r,goal),fixed=TRUE))
g <- explanation_graph(r,goal)
p <- tempfile()
export_dot(g,p)
stopifnot(any(grepl("R-Q",readLines(p),fixed=TRUE)))
unlink(p)
export_svg(g,p)
stopifnot(any(grepl("R-Q",readLines(p),fixed=TRUE)))
unlink(p)
export_snapshot(p)
stopifnot(jsonlite::read_json(p)$id==load_snapshot()$id)
unlink(p)
model <- list(model="toy",source="fixture",parameter="sample",dimensions=list(bytes=4))
stopifnot(estimate_resource_vector(model,2)$dimensions$bytes==8,
          validate_combiner_contract(load_snapshot()$profiles$kem))
