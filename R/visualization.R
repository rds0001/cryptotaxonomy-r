.ct_sort <- function(x) {
  if(is.list(x)) {
    if(!is.null(names(x))) {
      if(anyDuplicated(names(x))) stop("Duplicate names")
      x <- x[order(enc2utf8(names(x)),method="radix")]
    }
    return(lapply(x,.ct_sort))
  }
  if(is.numeric(x) && any(!is.finite(x))) stop("Expected finite values")
  x
}
.ct_write <- function(path,text) {
  stopifnot(is.character(path),length(path)==1,nzchar(path),!startsWith(path,intToUtf8(92)),!grepl("://|^//|^\\|",path),
            !any(strsplit(chartr("\\","/",path),"/",fixed=TRUE)[[1]]==".."))
  parent <- dirname(path)
  repeat {
    if (isTRUE(nzchar(Sys.readlink(parent),keepNA=TRUE))) stop("No linked directory allowed")
    if(dirname(parent)==parent) break
    parent <- dirname(parent)
  }
  if(file.exists(path)) stop("File already exists")
  con <- file(path,open="wx",encoding="UTF-8")
  on.exit(close(con))
  writeLines(text,con)
  invisible(path)
}
export_json <- function(data,path) {
  if(is.list(data) && identical(data[["schema_version"]],"1") && "events" %in% names(data)) {
    validate_scenario_overlay(data)
    data$events <- as.list(data$events)
    if(!length(data$resources)) names(data$resources) <- character()
  }
  .ct_write(path,.ct_json(.ct_sort(data)))
}
.ct_cell <- function(x) {
  if (is.null(x)) x <- ""
  stopifnot(!is.list(x),length(x)==1,!is.na(x))
  if (is.character(x) && grepl("^[[:space:]]*[-=+@]|^[\t\r\n]",x)) x <- paste0("'",x)
  paste0('"',gsub('"','""',as.character(x),fixed=TRUE),'"')
}
export_csv <- function(rows,path) {
  keys <- sort(unique(unlist(lapply(rows,names))),method="radix")
  stopifnot(length(keys)>0)
  line <- function(x) paste(vapply(x,.ct_cell,""),collapse=",")
  .ct_write(path,c(line(keys),vapply(rows,function(r) line(r[keys]),"")))
}
.ct_edge <- function(a,b,type,source) list(from=a,to=b,type=type,source=source)
inclusion_graph <- function() lapply(load_snapshot()$catalog$inclusions,
  function(e) .ct_edge(e[[1]],e[[2]],"SUBSET",e[[3]]))
.ct_edges <- function(target,r) {
  node <- paste0("rule/",r$id)
  c(lapply(r$premises,function(a) .ct_edge(a,node,"REQUIRES",r$source)),
    list(.ct_edge(node,target,"IMPLIES",r$source)))
}
dependency_graph <- function() {
  edges <- inclusion_graph()
  catalog <- load_snapshot()$catalog
  for(r in catalog$parameters) edges[[length(edges)+1L]] <- .ct_edge(paste0("parameter/",r$id),paste0("scheme/",r$scheme),"INSTANCE_OF",r$source)
  for(r in catalog$schemes) {
    for(f in r$factors) edges[[length(edges)+1L]] <- .ct_edge(paste0("scheme/",r$id),paste0("problem/",f),"RELIES_ON",r$source)
    for(g in r$goals) edges[[length(edges)+1L]] <- .ct_edge(paste0("scheme/",r$id),paste0("property/",g),"SECURITY_GOAL",r$source)
  }
  for(r in catalog$relations) edges[[length(edges)+1L]] <- .ct_edge(paste0("problem/",r$left),paste0("problem/",r$right),"REDUCES_TO",r$source)
  for (r in load_snapshot()$rules$rules) edges <- c(edges,.ct_edges(r$conclusion,r))
  edges
}
explanation_graph <- function(result,fact) {
  proof <- explain_fact(result,fact)
  edges <- list()
  for (target in names(proof)) edges <- c(edges,.ct_edges(target,proof[[target]]))
  edges
}
attack_matrix <- function(results,facts) {
  out <- list()
  stopifnot(!is.null(names(results)))
  for(n in sort(names(results),method="radix")) for(f in sort(unique(facts),method="radix")) {
    r <- results[[n]]
    refs <- vapply(r$proofs[[f]],"[[","","source")
    out[[length(out)+1]] <- list(scenario=n,axis=sub(":.*","",f),target=f,
        state=query_assertion_state(r,f),sources=paste(sort(unique(refs)),collapse=","))
  }
  out
}
export_dot <- function(graph,path) {
  lines <- vapply(graph,function(e) sprintf("  %s -> %s [label=%s];",.ct_json(e$from),
    .ct_json(e$to),.ct_json(paste(e$type,e$source,sep=" / "))),"")
  .ct_write(path,c("digraph dependencies {",lines,"}"))
}
.ct_xml <- function(s) {
  if (grepl("[[:cntrl:]]",s)) stop("Control character in graph label")
  gsub(">","&gt;",gsub("<","&lt;",gsub("&","&amp;",s,fixed=TRUE),fixed=TRUE),fixed=TRUE)
}
export_svg <- function(graph,path) {
  rows <- c(list(c("PREMISE","RELATION / EVIDENCE","CONSEQUENCE")),
    lapply(graph,function(e) c(e$from,paste(e$type,e$source,sep=" / "),e$to)))
  w <- max(280,24+10*max(nchar(unlist(rows))))
  colors <- c("#163354","#096657","#254371")
  lines <- sprintf('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" font-family="monospace" font-size="14">',w*3,length(rows)*60)
  for(i in seq_along(rows)) for(j in 1:3) {
    x <- (j-1)*w+6
    y <- (i-1)*60+5
    lines <- c(lines,sprintf('<rect x="%d" y="%d" width="%d" height="40" rx="6" fill="%s"/><text x="%d" y="%d" fill="white">%s</text>',
      x,y,w-12,colors[j],x+10,y+25,.ct_xml(rows[[i]][j])))
  }
  .ct_write(path,c(lines,"</svg>"))
}
get_glossary <- function(term=NULL) {
  g <- c(lapply(load_snapshot()$catalog$classes,"[[","definition"),
    list(CBOM="Cryptography bill of materials listing cryptographic assets and dependencies.",
      PQC="Post-quantum cryptography designed to resist quantum adversaries.",
      HNDL="Harvest now, decrypt later. Data collected today might be readable in a future scenario.",
      HHI="Herfindahl-Hirschman index. Sum of squared shares in an allocated portfolio.",
      UNKNOWN="Available evidence supports neither polarity.",
      KEM="Key encapsulation mechanism for establishing a shared secret.",
      ASSURANCE="A justification for a property under stated assumptions."))
  if(is.null(term)) return(g)
  if(!term %in% names(g)) stop("Unknown glossary term")
  g[[term]]
}
