create_scenario <- function(events,discovery="human",resources=NULL) {
  if(is.null(resources)) resources <- list()
  data <- list(schema_version="1",events=.rs_literals(events),discovery=discovery,resources=resources)
  validate_scenario_overlay(data)
  if(length(resources)) data$resources <- resources[.rs_sorted(names(resources))]
  data
}
evaluate_scenario <- function(scenario,rules=NULL) .rs_eval(scenario,rules)
compare_scenarios <- function(left,right,rules=NULL) {
  a <- .rs_eval(left,rules)
  b <- .rs_eval(right,rules)
  conflicts <- .rs_sorted(c(a$conflicts,b$conflicts))
  list(added=if(length(conflicts)) character() else setdiff(b$facts,a$facts),
       removed=if(length(conflicts)) character() else setdiff(a$facts,b$facts),
       left=a$scenario,right=b$scenario,snapshot_id=a$snapshot_id,conflicts=conflicts)
}
combine_scenarios <- function(left,right,rules=NULL) {
  validate_scenario_overlay(left)
  validate_scenario_overlay(right)
  budget <- left$resources
  for (k in names(right$resources)) {
    if(k %in% names(budget) && budget[[k]]!=right$resources[[k]]) stop("Incompatible resource budgets")
    budget[[k]] <- right$resources[[k]]
  }
  mode <- if(left$discovery==right$discovery) left$discovery else "mixed"
  events <- union(.rs_literals(left$events),.rs_literals(right$events))
  .rs_eval(create_scenario(events,mode,budget),rules)
}
list_affected_schemes <- function(result) grep("^break:",result$facts,value=TRUE)
list_invalidated_assumptions <- function(result) grep("^(invalidated|!hard):",result$facts,value=TRUE)
list_remaining_unknowns <- function(result,queries) {
  queries <- .rs_literals(queries)
  queries[vapply(queries,function(p) query_assertion_state(result,p)=="UNKNOWN",logical(1))]
}
reverse_stress <- function(target,universe,rules=NULL,max_size=NULL,limit=10000) {
  goal <- .rs_literal(target)
  candidates <- .rs_literals(universe,32L)
  n <- length(candidates)
  if(is.null(max_size)) max_size <- n
  stopifnot(is.numeric(max_size),length(max_size)==1L,max_size>=0,max_size<=n,max_size==floor(max_size),
            is.numeric(limit),length(limit)==1L,limit>=1,limit<=100000,limit==floor(limit))
  compiled <- .rs_compile(rules)
  result <- list(minimal_sets=list(),complete=FALSE,tested=0L,max_size=max_size,limit=limit,
                 target=goal,universe=candidates,snapshot_id=compiled$pin,rejected=0L)
  for (k in 0:max_size) {
    # Advance combinations lazily, so even a small limit bounds allocation.
    indices <- seq_len(k)
    repeat {
      if(result$tested>=limit) return(result)
      result$tested <- result$tested+1L
      subset <- candidates[indices]
      if (!any(vapply(result$minimal_sets,function(found) all(found %in% subset),logical(1)))) {
        z <- .rs_close(subset,compiled)
        if(length(z$conflicts)) result$rejected <- result$rejected+1L else
          if(goal %in% names(z$proofs)) result$minimal_sets <- c(result$minimal_sets,list(subset))
      }
      i <- k
      while(i>0L && indices[i]==n-k+i) i <- i-1L
      if(!i) break
      indices[i:k] <- indices[i]+seq_len(k-i+1L)
    }
  }
  result$complete <- max_size==n
  result
}
scenario_sensitivity <- function(scenario,events,rules=NULL) {
  validate_scenario_overlay(scenario)
  original <- .rs_literals(scenario$events)
  lapply(.rs_literals(events),function(p) {
    changed <- scenario
    changed$events <- if(p %in% original) setdiff(original,p) else .rs_sorted(c(original,p))
    c(list(event=p),compare_scenarios(scenario,changed,rules))
  })
}
explain_scenario <- function(result) {
  lapply(result$proofs[.rs_sorted(names(result$proofs))],"[[",1L)
}
replay_scenario <- function(result) {
  fresh <- .rs_eval(result$scenario,result$rules)
  if (!identical(fresh,result)) stop("Scenario replay mismatch")
  fresh
}
