list_primitives <- function(functionality=NULL) {
  groups <- list()
  for(entry in list_schemes(primitive=functionality)) {
    k <- entry$primitive
    groups[[k]] <- c(groups[[k]],entry$id)
  }
  lapply(names(groups),function(k) list(id=k,schemes=groups[[k]]))
}
list_schemes <- function(family=NULL,primitive=NULL) .cat_select("schemes",family=family,primitive=primitive)
get_scheme <- function(scheme) .cat_get("schemes",scheme)
list_parameter_sets <- function(scheme=NULL) .cat_select("parameters",scheme=scheme)
get_parameter_set <- function(parameter) .cat_get("parameters",parameter)
resolve_alias <- function(name) {
  if(!is.character(name) || length(name)!=1L || is.na(name)) return(NULL)
  ids <- c(names(.cat_group("schemes")),names(.cat_group("parameters")))
  aliases <- .cat_group("aliases")
  keys <- c(ids,names(aliases))
  pos <- match(tolower(trimws(name)),tolower(keys))
  if(is.na(pos)) return(NULL)
  unname(c(ids,unlist(aliases))[pos])
}
list_security_properties <- function() .cat_select("properties")
scheme_assumptions <- function(scheme,goal) {
  entry <- get_scheme(scheme)
  factors <- if(goal %in% entry$goals) entry$factors else list()
  list(scheme=scheme,goal=goal,factors=factors,status=if(length(factors)) "DEPENDENCIES_ONLY" else "UNKNOWN",
       source=entry$source)
}
compare_security_categories <- function(left,right) {
  a <- get_parameter_set(left)
  b <- get_parameter_set(right)
  for(scale in c("strength_bits","category")) {
    x <- a[[scale]]
    y <- b[[scale]]
    if(!is.null(x) && !is.null(y)) {
      comparison <- if(x<y) "LOWER" else if(x>y) "HIGHER" else "SAME_NOMINAL_LABEL"
      return(list(left=a,right=b,scale=scale,comparison=comparison))
    }
  }
  list(left=a,right=b,comparison="INCOMPARABLE")
}
standard_status <- function(scheme,as_of=NULL) {
  entry <- get_scheme(scheme)
  if(!is.null(as_of)) {
    stopifnot(is.character(as_of),length(as_of)==1L,as.character(as.Date(as_of))==as_of)
    if(scheme=="ML-KEM") for(claim in query_as_of(as_of)$claims) {
      if(claim$subject=="FIPS-203") return(claim$status)
    }
    if(is.null(entry$recorded) || entry$recorded>as_of) return("UNKNOWN")
  }
  entry$status
}
query_information_theoretic <- function(scheme) .cat_get("conditions",scheme)
compare_scheme_families <- function(left,right) {
  a <- get_scheme(left)
  b <- get_scheme(right)
  list(left=a,right=b,same_family=a$family==b$family,same_primitive=a$primitive==b$primitive,
       shared_factors=sort(intersect(unlist(a$factors),unlist(b$factors)),method="radix"),transfer="UNKNOWN")
}
