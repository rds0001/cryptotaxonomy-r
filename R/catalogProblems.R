list_problems <- function(family=NULL,model=NULL,distribution=NULL) {
  .cat_select("problems",family=family,model=model,distribution=distribution)
}
get_problem_variant <- function(problem) .cat_get("problems",problem)
get_assumption <- function(problem,adversary="classical") {
  stopifnot(adversary %in% c("classical","quantum","hybrid"))
  r <- get_problem_variant(problem)
  r$status <- "CONJECTURED"
  if(adversary %in% c("hybrid","quantum") && problem %in% c("FACTORING","RSA-INVERSION","DLP","CDH","DDH","ECDLP","ECDH","ECDDH"))
    r$status <- "ASYMPTOTIC_COUNTEREXAMPLE_IN_SUPPORTED_GROUPS"
  r$adversary <- adversary
  r$scope <- "Hypothetical hardness against polynomial time for a specified instance family"
  r
}
list_assumptions <- function(family=NULL,adversary="classical") {
  lapply(list_problems(family),function(x) get_assumption(x$id,adversary))
}
query_problem_relations <- function(problem,direction="left") {
  stopifnot(direction %in% c("left","right"))
  get_problem_variant(problem)
  Filter(function(r) r[[direction]]==problem,.cat_group("relations"))
}
compare_problem_variants <- function(left,right) {
  a <- get_problem_variant(left)
  b <- get_problem_variant(right)
  list(left=a,right=b,differences=Filter(function(k) !identical(a[[k]],b[[k]]),names(a)),
       equivalence=if(left==right) "IDENTICAL_TEMPLATE" else "UNKNOWN")
}
assumption_dependencies <- function(problem) {
  list(requires=lapply(query_problem_relations(problem),"[[","right"),
       alternatives=lapply(query_problem_relations(problem,"right"),"[[","left"),
       scope="Exact polynomial-time reductions with all listed guards")
}
problem_solver_scope <- function(problem,parameters=NULL) {
  get_problem_variant(problem)
  solves <- problem
  path <- list()
  i <- 1
  while(i<=length(solves)) {
    for(r in query_problem_relations(solves[i],"right")) if(!r$left %in% solves) {
      solves <- c(solves,r$left)
      path <- c(path,list(r))
    }
    i <- i+1
  }
  list(solves=solves,parameters=parameters,path=path,practical="UNKNOWN",
       guard="Exact solver for every valid input at this scope")
}
