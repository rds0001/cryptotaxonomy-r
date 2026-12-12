# The grammar has no variables. All substitutions are fixed at compilation.
.rs_classes <- c("P","NP","coNP","BPP","BQP","PSPACE","EXP")
.rs_context <- c("model","distribution","parameter","loss","error","goal")
.rs_sorted <- function(x) sort(unique(as.character(x)),method="radix")
.rs_scalar <- function(x) is.character(x) && length(x)==1L && !is.na(x)
.rs_object <- function(x,keys) {
  is.list(x) && !anyDuplicated(names(x)) && length(x)==length(keys) && setequal(names(x),keys)
}
.rs_token <- function(x) {
  if(!.rs_scalar(x) || !grepl("^[A-Za-z0-9][A-Za-z0-9_.-]{0,62}$",x,useBytes=TRUE))
    stop("Expected an ASCII identifier")
  x
}
.rs_literal <- function(x) {
  if(!.rs_scalar(x) || nchar(x)>200 || endsWith(x,":")) stop("Invalid signed literal")
  parts <- strsplit(sub("^!","",x),":",fixed=TRUE)[[1L]]
  if (!length(parts)) stop("Missing predicate")
  for (p in parts) .rs_token(p)
  if (parts[1L] %in% c("in","eq")) {
    if (length(parts)!=3L || !all(parts[2:3] %in% .rs_classes)) stop("Expected two decision classes")
    if (parts[1L]=="eq" && match(parts[2],.rs_classes)>match(parts[3],.rs_classes))
      parts[2:3] <- parts[3:2]
  } else if (parts[1L] %in% c("break","practical") && length(parts)!=3L) stop("Missing scope")
  paste0(if(startsWith(x,"!")) "!" else "",paste(parts,collapse=":"))
}
.rs_literals <- function(xs,cap=256L) {
  if ((!is.list(xs) && !is.character(xs)) || length(xs)>cap || !is.null(names(xs)))
    stop("Expected an unnamed sequence of up to ",cap," literals")
  .rs_sorted(vapply(xs,.rs_literal,"",USE.NAMES=FALSE))
}
validate_scenario_overlay <- function(scenario) {
  stopifnot(.rs_object(scenario,c("events","resources","discovery","schema_version")),
            identical(scenario$schema_version,"1"),.rs_scalar(scenario$discovery),
            scenario$discovery %in% c("human","AI-assisted","AI-generated","mixed"))
  .rs_literals(scenario$events)
  resources <- scenario$resources
  stopifnot(is.list(resources),length(resources)<=64L,length(names(resources))==length(resources),
            !anyDuplicated(names(resources)))
  for (k in names(resources)) {
    .rs_token(k)
    x <- resources[[k]]
    stopifnot(is.numeric(x),length(x)==1L,is.finite(x),x>=0,x<=2^53-1,x==floor(x))
  }
  TRUE
}
validate_rule <- function(rule) {
  stopifnot(is.list(rule),all(c("id","premises","conclusion","source") %in% names(rule)),
            !anyDuplicated(names(rule)),length(.rs_literals(rule$premises,32L))>0L)
  .rs_token(rule$id)
  .rs_literal(rule$conclusion)
  if (identical(rule$source,"hypothesis") && length(rule)==4L) return(TRUE)
  if(!any(vapply(load_snapshot()$rules$rules,identical,logical(1),y=rule)))
    stop("Missing evidence or unregistered rule")
  TRUE
}
validate_reduction <- function(reduction) {
  if(is.list(reduction) && !identical(reduction[["source"]],"hypothesis")) {
    if(any(vapply(load_snapshot()$catalog$relations,identical,logical(1),y=reduction))) return(TRUE)
    stop("Unregistered reduction")
  }
  stopifnot(.rs_object(reduction,c("id","left","right","source",.rs_context)),
            identical(reduction$source,"hypothesis"))
  for (value in reduction) .rs_token(value)
  TRUE
}
.rs_transfer <- function(r,problem,context,hard) {
  validate_reduction(r)
  .rs_token(problem)
  guards <- if (r$source=="hypothesis") .rs_context else c("scope","model","loss","error")
  stopifnot(is.list(context),length(names(context))==length(context),!anyDuplicated(names(context)),
            all(names(context) %in% guards))
  start <- if (hard) "left" else "right"
  end <- if (hard) "right" else "left"
  prefix <- if (hard) "hard:" else "solver:"
  mismatch <- vapply(guards,function(k) !identical(context[[k]],r[[k]]),logical(1))
  missing <- .rs_sorted(guards[mismatch])
  if (r[[start]]!=problem) missing <- c(missing,start)
  list(derived=if(!length(missing)) paste0(prefix,r[[end]]) else NULL, missing=missing,
       premise=paste0(prefix,problem),contract=r)
}
apply_reduction <- function(reduction,solver,context) .rs_transfer(reduction,solver,context,FALSE)
derive_hardness <- function(reduction,hard,context) .rs_transfer(reduction,hard,context,TRUE)
.rs_neg <- function(x) ifelse(startsWith(x,"!"),substring(x,2),paste0("!",x))
assess_assurance <- function(paths,events) {
  facts <- .rs_literals(events)
  stopifnot(is.list(paths),length(paths)>0L,length(paths)<=256L)
  states <- vapply(paths,function(path) {
    guards <- .rs_literals(path)
    if (!length(guards)) stop("Empty proof path")
    if (any(.rs_neg(guards) %in% facts)) "INVALIDATED" else if(all(guards %in% facts)) "SUPPORTED" else "UNKNOWN"
  },"",USE.NAMES=FALSE)
  state <- if (any(.rs_neg(facts) %in% facts)) "CONFLICT" else
    if (all(c("SUPPORTED","INVALIDATED") %in% states)) "PARTIAL" else
    if ("SUPPORTED" %in% states) "SUPPORTED" else if (all(states=="INVALIDATED")) "INVALIDATED" else "UNKNOWN"
  list(paths=states,state=state,attack="NOT_DERIVED")
}
# The finite class algebra is cached. User clauses never enter the cache.
.rs_base <- local({
  cached <- NULL
  function() {
    if (!is.null(cached)) return(cached)
    snap <- load_snapshot()
    clauses <- lapply(snap$rules$rules,function(r) {
      r$premises <- unlist(r$premises,use.names=FALSE)
      r
    })
    add <- function(i,p,q,source="R-SET") {
      clauses[[length(clauses)+1L]] <<- list(id=paste0("SYS-",i),premises=p,conclusion=q,source=source)
    }
    for(edge in snap$catalog$inclusions) {
      a <- edge[[1]]
      b <- edge[[2]]
      add(paste("BASE",a,b,sep="-"),character(),.rs_literal(paste("in",a,b,sep=":")),edge[[3]])
    }
    add("HIER",character(),"!eq:P:EXP","R-HIER")
    for (a in .rs_classes) {
      for (kind in c("in","eq"))
        add(paste("SELF",kind,a,sep="-"),character(),paste(kind,a,a,sep=":"))
      for (b in setdiff(.rs_classes,a)) {
        eq <- .rs_literal(paste("eq",a,b,sep=":"))
        ab <- paste("in",a,b,sep=":")
        add(paste("SUB",a,b,sep="-"),eq,ab)
        add(paste("SEP",a,b,sep="-"),c(paste0("!",eq),ab),paste("!in",b,a,sep=":"))
        add(paste("DIFF",a,b,sep="-"),paste0("!",ab),paste0("!",eq))
        if(eq==paste("eq",a,b,sep=":"))
          add(paste("EQ",a,b,sep="-"),c(ab,paste("in",b,a,sep=":")),eq)
        for (d in setdiff(.rs_classes,c(a,b)))
          add(paste("TRANS",a,b,d,sep="-"),c(ab,paste("in",b,d,sep=":")),paste("in",a,d,sep=":"))
      }
    }
    cached <<- clauses
    cached
  }
})
.rs_compile <- function(rules) {
  if (is.null(rules)) rules <- list()
  stopifnot(is.list(rules),length(rules)<=256L,is.null(names(rules)))
  extra <- lapply(rules,function(rule) {
    validate_rule(rule)
    stopifnot(rule$source=="hypothesis",!startsWith(rule$id,"SYS-"))
    list(id=rule$id,premises=.rs_literals(rule$premises),
         conclusion=.rs_literal(rule$conclusion),source="hypothesis")
  })
  order_id <- function(rows) {
    ids <- vapply(rows,"[[","","id")
    if (anyDuplicated(ids)) stop("Duplicate rule ID")
    rows[order(ids,method="radix")]
  }
  extra <- order_id(extra)
  clauses <- order_id(c(.rs_base(),extra))
  pre <- lapply(clauses,"[[","premises")
  list(pin=load_snapshot()$id,extra=extra,clauses=clauses,pre=unlist(pre,use.names=FALSE),
       owners=rep(seq_along(pre),lengths(pre)))
}
.rs_conflicts <- function(proofs) {
  p <- as.character(names(proofs))
  .rs_sorted(p[!startsWith(p,"!") & paste0("!",p) %in% p])
}
.rs_close <- function(events,compiled) {
  proofs <- lapply(seq_along(events),function(i) list(list(id=paste0("SYS-EVENT-",i),premises=character(),source="hypothesis")))
  if(length(events)) names(proofs) <- events
  clauses <- compiled$clauses
  pending <- rep(TRUE,length(clauses))
  repeat {
    if (length(.rs_conflicts(proofs))) break
    old <- length(proofs)
    unmet <- !compiled$pre %in% names(proofs)
    ready <- which(pending & tabulate(compiled$owners[unmet],length(clauses))==0L)
    for (i in ready) {
      r <- clauses[[i]]
      q <- r$conclusion
      r$conclusion <- NULL
      proofs[[q]] <- c(proofs[[q]],list(r))
    }
    if (length(proofs)==old) break
    pending[ready] <- FALSE
  }
  list(proofs=proofs,conflicts=.rs_conflicts(proofs))
}
.rs_fingerprint <- function(scenario,compiled,facts,conflicts) {
  lines <- c("v1",compiled$pin,scenario$discovery)
  if(length(scenario$events)) lines <- c(lines,paste("E",scenario$events))
  for(k in .rs_sorted(names(scenario$resources))) lines <- c(lines,sprintf("B %s %.0f",k,scenario$resources[[k]]+0))
  for(r in compiled$extra) lines <- c(lines,paste(c("R",r$id,r$conclusion,r$premises),collapse=" "))
  if(length(facts)) lines <- c(lines,paste("F",facts))
  if(length(conflicts)) lines <- c(lines,paste("C",conflicts))
  digest::digest(paste(lines,collapse="\n"),algo="sha256",serialize=FALSE)
}
.rs_eval <- function(scenario,rules) {
  validate_scenario_overlay(scenario)
  scenario$events <- .rs_literals(scenario$events)
  compiled <- .rs_compile(rules)
  result <- .rs_close(scenario$events,compiled)
  conflicts <- result$conflicts
  proofs <- result$proofs
  facts <- if(length(conflicts)) character() else .rs_sorted(names(proofs))
  if(length(conflicts)) {
    pending <- c(conflicts,paste0("!",conflicts))
    paths <- list()
    while(length(pending)) {
      p <- pending[[length(pending)]]
      pending <- pending[-length(pending)]
      if(is.null(paths[[p]])) {
        paths[[p]] <- proofs[[p]][1L]
        pending <- c(pending,paths[[p]][[1L]]$premises)
      }
    }
    proofs <- paths
  }
  list(facts=facts,proofs=proofs,conflicts=conflicts,scenario=scenario,snapshot_id=compiled$pin,
       rules=compiled$extra,fingerprint=.rs_fingerprint(scenario,compiled,facts,conflicts))
}
infer <- function(events,rules=NULL) .rs_eval(create_scenario(events),rules)
check_consistency <- function(result) .rs_conflicts(result$proofs)
query_assertion_state <- function(result,fact) {
  p <- .rs_literal(fact)
  if(sub("^!","",p) %in% result$conflicts) "CONFLICT" else
    if (p %in% result$facts) "SUPPORTED" else if (.rs_neg(p) %in% result$facts) "REFUTED" else "UNKNOWN"
}
explain_fact <- function(result,fact) {
  path <- list()
  pending <- .rs_literal(fact)
  while(length(pending)) {
    p <- pending[[length(pending)]]
    pending <- pending[-length(pending)]
    if (is.null(path[[p]]) && length(result$proofs[[p]])) {
      path[[p]] <- result$proofs[[p]][[1]]
      pending <- c(pending,path[[p]]$premises)
    }
  }
  path
}
explain_non_derivation <- function(result,fact) {
  p <- .rs_literal(fact)
  missing <- list()
  for (r in .rs_compile(result$rules)$clauses)
    if (r$conclusion==p) missing[[r$id]] <- .rs_sorted(setdiff(r$premises,result$facts))
  list(state=query_assertion_state(result,p),missing=missing,rejected=length(result$conflicts)>0L)
}
find_alternative_proofs <- function(result,fact) {
  p <- .rs_literal(fact)
  rows <- result$proofs[[p]]
  if (!length(rows)) return(list())
  grounded <- character()
  independent <- function(step) all(step$premises %in% grounded)
  repeat {
    old <- length(grounded)
    for (key in setdiff(names(result$proofs),c(p,grounded)))
      if (any(vapply(result$proofs[[key]],independent,logical(1)))) grounded <- c(grounded,key)
    if(length(grounded)==old) break
  }
  Filter(independent,rows)
}
