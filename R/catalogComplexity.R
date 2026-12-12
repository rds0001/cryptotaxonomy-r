.cat_group <- function(group) load_snapshot()$catalog[[group]]
.cat_get <- function(group,key) {
  stopifnot(is.character(key),length(key)==1L,!is.na(key))
  entry <- .cat_group(group)[[key]]
  if(is.null(entry)) stop("Unknown record in ",group,": ",key)
  entry
}
.cat_select <- function(group,...) {
  filters <- list(...)
  rows <- .cat_group(group)
  for(f in names(filters)) if(!is.null(filters[[f]])) {
    rows <- Filter(function(r) identical(r[[f]],filters[[f]]),rows)
  }
  unname(rows)
}
list_classes <- function(kind=NULL) .cat_select("classes",kind=kind)
.cat_decision <- function(name) {
  if(.cat_get("classes",name)$kind!="decision") stop("Expected decision class")
}
.cat_parse <- function(expr) {
  stopifnot(is.character(expr),length(expr)==1L,!is.na(expr))
  expr <- trimws(gsub("\u2286","<=",gsub("\u2260","!=",expr,fixed=TRUE),fixed=TRUE))
  parts <- regmatches(expr,regexec("^([a-zA-Z]+)\\s*(<=|=|!=)\\s*([a-zA-Z]+)$",expr,perl=TRUE))[[1]]
  if(length(parts)!=4L) stop("Expected A<=B, A=B or A!=B")
  .cat_decision(parts[2])
  .cat_decision(parts[4])
  parts[2:4]
}
derive_class_closure <- function(assumptions=character()) {
  classes <- vapply(list_classes("decision"),"[[",character(1),"id")
  key <- function(a,b) paste0(a,"<=",b)
  paths <- list()
  for(a in classes) paths[[key(a,a)]] <- character()
  for(edge in .cat_group("inclusions")) {
    k <- key(edge[[1]],edge[[2]])
    paths[[k]] <- paste0(k,"@",edge[[3]])
  }
  distinct <- list(c("EXP","P"))
  exprs <- lapply(assumptions,.cat_parse)
  if(length(exprs)) exprs <- exprs[order(vapply(exprs,paste,character(1),collapse=" "),method="radix")]
  for(e in exprs) {
    a <- e[1]
    b <- e[3]
    if(e[2]=="!=") {
      distinct <- unique(c(distinct,list(sort(c(a,b),method="radix"))))
    } else {
      if(is.null(paths[[key(a,b)]])) paths[[key(a,b)]] <- paste0(e,collapse="")
      if(e[2]=="=" && is.null(paths[[key(b,a)]])) paths[[key(b,a)]] <- paste0(e,collapse="")
    }
  }
  has <- function(a,b) !is.null(paths[[key(a,b)]])
  for(m in classes) for(a in classes) if(has(a,m)) for(b in classes) if(has(m,b)) {
    candidate <- c(paths[[key(a,m)]],paths[[key(m,b)]])
    if(!has(a,b) || length(candidate)<length(paths[[key(a,b)]])) paths[[key(a,b)]] <- candidate
  }
  conflicts <- character()
  for(x in distinct) if(has(x[1],x[2]) && has(x[2],x[1])) conflicts <- c(conflicts,paste(x,collapse="!="))
  inclusions <- strsplit(names(paths),"<=",fixed=TRUE)
  equalities <- Filter(function(x) match(x[1],classes)<match(x[2],classes) && has(x[2],x[1]),inclusions)
  list(inclusions=inclusions,equalities=equalities,conflicts=conflicts,paths=paths,distinct=distinct,separation_sources=list("EXP!=P"="R-HIER"))
}
class_relation <- function(left,right,relation="subset",assumptions=character()) {
  .cat_decision(left)
  .cat_decision(right)
  stopifnot(relation %in% c("subset","equal","distinct"))
  result <- derive_class_closure(assumptions)
  if(length(result$conflicts)) return("CONFLICT")
  f <- !is.null(result$paths[[paste0(left,"<=",right)]])
  b <- !is.null(result$paths[[paste0(right,"<=",left)]])
  distinct <- any(vapply(result$distinct,identical,logical(1),sort(c(left,right),method="radix")))
  state <- switch(relation,subset=c(f,distinct && b),equal=c(f && b,distinct),distinct=c(distinct,f && b))
  if(state[1]) "SUPPORTED" else if(state[2]) "REFUTED" else "UNKNOWN"
}
classify_runtime <- function(expression,variable="n",n=2) {
  stopifnot(is.character(variable),length(variable)==1L,grepl("^[a-zA-Z]+$",variable),
            is.numeric(n),length(n)==1L,is.finite(n),n>=2,n<=1e300,n==floor(n),
            is.character(expression),length(expression)==1L)
  x <- gsub(" ","",expression,fixed=TRUE)
  d <- "([0-9]+(?:[.][0-9]+)?)"
  parse_model <- function(...) {
    pattern <- paste0("^",...,"$")
    regmatches(x,regexec(pattern,x,perl=TRUE))[[1]]
  }
  poly <- parse_model(variable,"(?:\\^",d,")?(?:\\*2\\^",d,")?")
  quasi <- parse_model("2\\^\\(log2\\(",variable,"\\)\\^",d,"\\)")
  subexp <- parse_model("2\\^\\(",variable,"\\^",d,"\\)")
  expform <- parse_model("2\\^\\(",d,"\\*",variable,"\\)")
  if(length(poly)) {
    rank <- 1
    scale <- if(nzchar(poly[2])) as.numeric(poly[2]) else 1
    cost <- scale*log2(n) + if(nzchar(poly[3])) as.numeric(poly[3]) else 0
  } else if(length(quasi)) {
    rank <- 2
    scale <- as.numeric(quasi[2])
    stopifnot(scale>1,scale<=100)
    cost <- log2(n)^scale
  } else if(length(subexp)) {
    rank <- 3
    scale <- as.numeric(subexp[2])
    stopifnot(scale<1)
    cost <- n^scale
  } else if(x==paste0("2^",variable) || length(expform)) {
    rank <- 4
    scale <- if(length(expform)) as.numeric(expform[2]) else 1
    cost <- n*scale
  } else stop("Unsupported runtime expression")
  stopifnot(is.finite(cost),scale>0)
  classes <- if(rank==4) "exponential" else c("polynomial","quasipolynomial","subexponential")[rank:3]
  list(expression=expression,variable=variable,n=n,log2_cost=cost,classes=classes,growth=c(rank,scale))
}
compare_runtime <- function(left,right,n,variable="n") {
  a <- classify_runtime(left,variable,n)
  b <- classify_runtime(right,variable,n)
  winner <- function(key) {
    delta <- a[[key]]-b[[key]]
    if(all(delta==0)) "tie" else if(delta[which(delta!=0)[1]]<0) "left" else "right"
  }
  list(left=a,right=b,finite_faster=winner("log2_cost"),asymptotic_faster=winner("growth"))
}
query_complexity_hypothesis <- function(name,assumption=NULL) {
  if(!is.null(assumption)) {
    stopifnot(identical(assumption,"subexponential-3SAT-variables"))
    claim <- query_complexity_hypothesis(name)
    claim$assumption <- assumption
    claim$scenario_state <- if(name=="ETH") "REFUTED" else "UNKNOWN"
    claim$scope <- "Deterministic worst case in variable count, direct consequences only"
    return(claim)
  }
  if(name %in% names(.cat_group("hypotheses"))) return(.cat_get("hypotheses",name))
  parts <- .cat_parse(name)
  relation <- switch(parts[2],"="="equal","!="="distinct","<="="subset")
  list(id=name,status=class_relation(parts[1],parts[3],relation),source=if(setequal(parts[c(1,3)],c("P","EXP"))) "R-HIER" else "CAT-W")
}
search_decision_relation <- function(problem) {
  if(!problem %in% c("SAT","FNP")) return(list(status="UNKNOWN",verification=FALSE))
  list(status="CONDITIONAL",source="CAT-A",verification=TRUE,
       guard="Polynomial witness bound m, polynomial verifier and prefix-extension decision oracle",
       queries="O(m) adaptive queries",error="Amplify to <= delta/(m+1) per query for total error <= delta",
       output="Verified witness if one exists")
}
query_sampling_scope <- function(assumption) {
  .cat_parse(assumption)
  list(assumption=assumption,sampling="UNKNOWN",source="CAT-SAM",
       requires="A separate simulation or search theorem for the target distribution")
}
