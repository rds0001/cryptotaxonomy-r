.risk_labels <- function(xs) {
  if (is.list(xs)) xs <- vapply(xs, .risk_string, character(1), USE.NAMES = FALSE)
  if (is.null(xs)) {
    return(character())
  }
  if (!is.character(xs) || anyNA(xs) || any(!nzchar(trimws(xs)))) stop("expected labels")
  sort(unique(xs), method = "radix")
}
validate_combiner_contract <- function(contract) {
  for (k in c("scope", "proof", "adversary", "property", "policy")) .risk_string(contract[[k]])
  components <- .risk_labels(contract[["components"]])
  if (length(components) < 2L || length(contract$components) != length(components)) stop("distinct components required")
  if (contract$policy == "robust") {
    if (contract$property != "IND-CCA") stop("expected IND-CCA")
    needed <- c("shared", "authentication", "kdf")
  } else if (contract$policy %in% c("both", "either")) {
    if (contract$property != "EUF-CMA") stop("expected EUF-CMA")
    needed <- c("shared", "binding", "verifier", "downgrade")
  } else {
    stop("invalid policy")
  }
  guards <- .risk_named(contract[["guards"]])
  if (!all(needed %in% names(guards))) stop("missing guards")
  lapply(guards, .risk_flag)
  TRUE
}
.risk_hybrid <- function(contract, states, kem) {
  validate_combiner_contract(contract)
  .risk_named(states)
  if (kem != (contract$policy == "robust") || !setequal(names(states), .risk_labels(contract$components))) stop("policy or component mismatch")
  values <- .risk_labels(states)
  if (!all(values %in% c("retained", "broken", "unknown"))) stop("component status")
  if (tolower(trimws(contract$proof)) == "unknown" || !all(vapply(contract$guards, isTRUE, logical(1)))) {
    return("UNKNOWN")
  }
  if (contract$policy == "either") {
    if ("broken" %in% values) {
      return("CONDITIONAL_EXPOSURE")
    }
    if (all(values == "retained")) {
      return("CONDITIONAL_RETENTION")
    }
    return("UNKNOWN")
  }
  if ("retained" %in% values) {
    return("CONDITIONAL_RETENTION")
  }
  if (!kem && all(values == "broken")) "CONDITIONAL_EXPOSURE" else "UNKNOWN"
}
assess_hybrid_kem <- function(contract, states) .risk_hybrid(contract, states, TRUE)
assess_hybrid_signature <- function(contract, states) .risk_hybrid(contract, states, FALSE)

.risk_weight <- function(a) if ("weight" %in% names(a)) .risk_number(a[["weight"]]) else 1
.risk_ids <- function(assets) vapply(assets, function(a) .risk_string(a[["id"]]), character(1), USE.NAMES = FALSE)
.risk_factors <- function(a) .risk_labels(a[["factors"]])
.risk_portfolio <- function(assets) {
  if (!length(assets) || anyDuplicated(.risk_ids(assets))) stop("unique asset IDs required")
  lapply(assets, .risk_factors)
  total <- sum(vapply(assets, .risk_weight, numeric(1)))
  if (.risk_number(total) == 0) stop("zero denominator")
  total
}
common_risk_factors <- function(assets) {
  .risk_portfolio(assets)
  groups <- list()
  for (a in assets) for (f in .risk_factors(a)) groups[[f]] <- c(groups[[f]], a$id)
  Filter(function(x) length(x) > 1L, groups)
}
.risk_zero <- function(x) if (is.null(x)) 0 else x
factor_exposure <- function(assets) {
  total <- .risk_portfolio(assets)
  shares <- list()
  unknown <- 0
  for (a in assets) {
    w <- .risk_weight(a) / total
    factors <- .risk_factors(a)
    if (!length(factors)) unknown <- unknown + w
    for (f in factors) shares[[f]] <- .risk_zero(shares[[f]]) + w
  }
  list(shares = shares, unknown = unknown, denominator = total)
}
concentration_index <- function(assets) {
  total <- .risk_portfolio(assets)
  shares <- list()
  for (a in assets) {
    factors <- .risk_factors(a)
    alloc <- a[["allocation"]]
    if (is.null(alloc)) {
      if (length(factors) != 1L) stop("explicit allocation required")
      alloc <- list(1)
      names(alloc) <- factors
    }
    .risk_named(alloc)
    if (!setequal(names(alloc), factors) || abs(sum(vapply(alloc, .risk_number, numeric(1))) - 1) > 1e-12) stop("allocation must sum to one per asset")
    for (f in factors) shares[[f]] <- .risk_zero(shares[[f]]) + .risk_weight(a) / total * alloc[[f]]
  }
  list(shares = shares, hhi = sum(unlist(shares)^2), denominator = total)
}
compare_diversification <- function(before, after) {
  a <- factor_exposure(before)
  b <- factor_exposure(after)
  delta <- list()
  for (f in .risk_labels(c(names(a$shares), names(b$shares)))) delta[[f]] <- .risk_zero(b$shares[[f]]) - .risk_zero(a$shares[[f]])
  list(before = a, after = b, delta = delta)
}
portfolio_stress <- function(assets, events) {
  total <- .risk_portfolio(assets)
  events <- .risk_labels(events)
  paths <- lapply(assets, function(a) intersect(.risk_factors(a), events))
  names(paths) <- .risk_ids(assets)
  affected <- lengths(paths) > 0
  weight <- sum(vapply(assets[affected], .risk_weight, numeric(1)))
  list(affected = names(paths)[affected], paths = paths, fraction = weight / total, denominator = total, unknown = names(paths)[lengths(lapply(assets, .risk_factors)) == 0])
}
reverse_portfolio_stress <- function(assets, events, target, max_size = 4, limit = 10000) {
  .risk_portfolio(assets)
  events <- .risk_labels(events)
  if (.risk_number(target) <= 0 || target > 1 || .risk_number(limit) < 1 || limit != floor(limit) || .risk_number(max_size) != floor(max_size)) stop("invalid search bounds")
  found <- list()
  n <- 0
  size <- length(events)
  for (k in seq_len(min(max_size, size))) {
    index <- seq_len(k)
    repeat {
      if (n == limit) {
        return(list(sets = found, complete = FALSE, checked = n))
      }
      n <- n + 1
      subset <- events[index]
      if (!any(vapply(found, function(x) all(x %in% subset), logical(1))) && portfolio_stress(assets, subset)$fraction >= target) found[[length(found) + 1L]] <- subset
      j <- k
      while (j > 0L && index[j] == size - k + j) j <- j - 1L
      if (j == 0L) break
      index[j:k] <- index[j] + seq_len(k - j + 1L)
    }
  }
  list(sets = found, complete = max_size >= size, checked = n)
}
