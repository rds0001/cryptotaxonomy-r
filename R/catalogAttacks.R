list_attack_models <- function(execution=NULL) .cat_select("attacks",execution=execution)
get_attack_model <- function(model) .cat_get("attacks",model)
list_event_types <- function() .cat_group("events")
classify_discovery <- function(discovery) {
  stopifnot(is.character(discovery),length(discovery)==1L,
            discovery %in% c("human","AI-assisted","AI-generated","unknown"))
  discovery
}
classify_execution <- function(execution) {
  stopifnot(is.character(execution),length(execution)==1L,
            execution %in% c("classical","quantum","hybrid","unknown"))
  execution
}
attack_targets <- function(model) unlist(get_attack_model(model)$targets)
attack_prerequisites <- function(model) unlist(get_attack_model(model)$prerequisites)
attack_maturity <- function(model) get_attack_model(model)$maturity
query_shor_scope <- function(target) {
  key <- resolve_alias(target)
  if(is.null(key)) key <- target
  problem <- if(key %in% c("RSA","RSA-2048","RSA-3072","RSA-4096","RSA-7680","RSA-15360")) "FACTORING"
             else if(key %in% c("P-256","P-384","P-521")) "ECDLP" else key
  model <- get_attack_model("Shor")
  list(target=target,problem=problem,asymptotic=if(problem %in% model$targets) "POLYNOMIAL" else "UNKNOWN",
       practical="UNKNOWN",requires=model$prerequisites,sources=model$sources)
}
query_grover_scope <- function(bits) {
  stopifnot(is.numeric(bits),length(bits)==1L,is.finite(bits),bits==floor(bits),bits>=1,bits<=2^31-1)
  list(log2_query_order=bits/2,unit="oracle queries",guard="One marked element and coherent oracle",
       operational_strength="UNKNOWN",source="CAT-GR")
}
