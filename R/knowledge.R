.ct_json <- function(x) as.character(jsonlite::toJSON(x,auto_unbox=TRUE,null="null",na="null",digits=NA,force=TRUE))
.ct_sha <- function(x) digest::digest(enc2utf8(x),algo="sha256",serialize=FALSE)
.ct_read <- function(name,expected) {
  path <- system.file("extdata",name,package="cryptotaxonomy",mustWork=TRUE)
  bytes <- readBin(path,"raw",file.info(path)$size)
  if (digest::digest(bytes,algo="sha256",serialize=FALSE)!=expected) stop("Resource checksum mismatch for ",name)
  jsonlite::parse_json(rawToChar(bytes),simplifyVector=FALSE)
}
.ct_sources <- function(s) {
  refs <- list()
  for (group in s) if(is.list(group)) for (id in names(group[["sources"]])) {
    row <- group[["sources"]][[id]]
    if (!is.null(refs[[id]]) && !identical(row,refs[[id]])) stop("Ambiguous source")
    refs[[id]] <- row
  }
  refs
}
validate_snapshot <- function(snapshot) {
  s <- snapshot
  stopifnot(identical(s$id,.pin),identical(s$schema_version,"1"),!is.na(as.Date(s$knowledge_as_of)),
            length(s$catalog$classes)>0,length(s$rules$rules)>0,length(s$history$claims)>0)
  refs <- .ct_sources(s)
  for (r in refs) stopifnot(isTRUE(nzchar(r$url)),isTRUE(nzchar(r$locator)))
  for (edge in s$catalog$inclusions) stopifnot(length(edge)==3,edge[[1]] %in% names(s$catalog$classes),
    edge[[2]] %in% names(s$catalog$classes),edge[[3]] %in% names(refs))
  catalog <- s$catalog
  for(group in c("classes","problems","schemes","parameters","attacks","properties","hypotheses")) {
    for(key in names(catalog[[group]])) {
      record <- catalog[[group]][[key]]
      links <- unlist(c(record[["source"]],record[["sources"]]))
      stopifnot(identical(record$id,key),length(links)>0,all(links %in% names(refs)))
    }
  }
  for(row in catalog$schemes) stopifnot(all(unlist(row$goals) %in% names(catalog$properties)),
    all(unlist(row$factors) %in% names(catalog$problems)))
  for(row in catalog$parameters) stopifnot(row$scheme %in% names(catalog$schemes))
  for(row in catalog$relations) stopifnot(row$left %in% names(catalog$problems),
    row$right %in% names(catalog$problems),row$source %in% names(refs))
  seen <- character()
  for (r in c(s$history$claims,s$rules$rules)) {
    stopifnot(!r$id %in% seen,r$source %in% names(refs))
    seen <- c(seen,r$id)
    if (!is.null(r$known)) stopifnot(!is.na(as.Date(r$valid_from)),as.Date(r$known)<=as.Date(s$knowledge_as_of))
    else stopifnot(length(r$premises)>0,nzchar(r$scope),nzchar(r$conclusion),nzchar(r$version))
  }
  TRUE
}
.ct_load <- function() {
  s <- .ct_read("manifest.json",.pin)
  for (nm in names(s$files)) s[[sub("[.]json$","",nm)]] <- .ct_read(nm,s$files[[nm]])
  s$files <- NULL
  s$id <- .pin
  validate_snapshot(s)
  s
}
load_snapshot <- local({
  cached <- NULL
  function() {
    if(is.null(cached)) cached <<- .ct_load()
    cached
  }
})
list_sources <- function() .ct_sources(load_snapshot())
.ct_find <- function(claim) {
  s <- load_snapshot()
  for (r in c(s$history$claims,s$rules$rules)) if (identical(r$id,claim)) return(r)
  for (g in s$catalog) if (is.list(g) && claim %in% names(g) && is.list(g[[claim]])) return(g[[claim]])
  stop("Unknown claim")
}
get_evidence <- function(claim) {
  r <- .ct_find(claim)
  ids <- unique(unlist(c(r[["source"]],r[["sources"]],r[["source_ids"]])))
  refs <- list_sources()
  lapply(intersect(ids,names(refs)), function(i) {z <- refs[[i]]; z$id <- i; z})
}
trace_provenance <- function(claim) list(snapshot_id=.pin,statement=.ct_find(claim),evidence=get_evidence(claim))
query_as_of <- function(known,valid=known,records=NULL) {
  for (x in list(known,valid)) stopifnot(is.character(x),length(x)==1,as.character(as.Date(x))==x)
  s <- load_snapshot()
  history <- if(is.null(records)) s$history$claims else records
  seen <- list()
  for(row in history) {
    for(key in c("id","source","known","valid_from","subject","status")) stopifnot(.rs_scalar(row[[key]]),nzchar(row[[key]]))
    for(key in intersect(c("known","valid_from","published"),names(row))) stopifnot(as.character(as.Date(row[[key]]))==row[[key]])
    stopifnot(is.null(seen[[row$id]]))
    seen[[row$id]] <- row
  }
  for(row in history) if(!is.null(row$supersedes)) {
    prior <- seen[[row$supersedes]]
    stopifnot(!is.null(prior),prior$subject==row$subject,prior$known<row$known)
  }
  active <- Filter(function(r) r$known<=min(known,s$knowledge_as_of) && r$valid_from<=valid,history)
  superseded <- unlist(lapply(active,"[[","supersedes"))
  claims <- Filter(function(r) !r$id %in% superseded,active)
  list(origin=if(is.null(records)) "snapshot" else "local",known=known,valid=valid,claims=claims,id=.ct_sha(.ct_json(.ct_sort(claims))),snapshot_id=.pin)
}
compare_snapshots <- function(left,right) {
  rows <- function(s) {
    x <- s$claims
    full <- is.null(x)
    if(full) x <- c(s$history$claims,s$rules$rules)
    names(x) <- vapply(x,"[[","", "id")
    if(full) c(x,s$catalog) else x
  }
  a <- rows(left)
  b <- rows(right)
  list(removed=sort(setdiff(names(a),names(b))),added=sort(setdiff(names(b),names(a))),
       changed=sort(Filter(function(i) !identical(.ct_sort(a[[i]]),.ct_sort(b[[i]])),intersect(names(a),names(b)))))
}
export_snapshot <- function(path) export_json(load_snapshot(),path)
resolve_claim_conflict <- function(polarities) {
  stopifnot(is.logical(polarities),!anyNA(polarities))
  if (!length(polarities)) "UNKNOWN" else if(all(polarities)) "SUPPORTED" else if(any(polarities)) "CONFLICT" else "REFUTED"
}
list_source_gaps <- function() load_snapshot()$history$gaps
