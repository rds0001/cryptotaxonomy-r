.risk_metadata <- function(value) {
  if (is.list(value)) {
    labels <- gsub("[^a-z]", "", tolower(names(value)))
    if (anyDuplicated(names(value)) || any(labels %in% c("privatekey", "secret", "password", "secretkey", "keymaterial", "passphrase", "token", "apikey", "relatedcryptomaterialproperties"))) stop("duplicate or sensitive fields outside metadata profile")
    for (item in value) .risk_metadata(item)
  } else if (is.character(value) && any(grepl("-----BEGIN [^-]*PRIVATE KEY-----", value))) stop("private key material outside profile")
  invisible(TRUE)
}
.risk_read <- function(path) {
  .risk_string(path)
  if (grepl(":", sub("^[A-Za-z]:/", "", chartr(intToUtf8(92), "/", path)), fixed = TRUE) || startsWith(path, "//") || startsWith(path, intToUtf8(92)) || ".." %in% strsplit(chartr(intToUtf8(92), "/", path), "/", fixed = TRUE)[[1]] || !utils::file_test("-f", path) || isTRUE(nzchar(Sys.readlink(path), keepNA = TRUE))) stop("expected regular local file")
  parent <- dirname(path)
  while (dirname(parent) != parent) {
    if (isTRUE(nzchar(Sys.readlink(parent), keepNA = TRUE))) stop("symlinked directory")
    parent <- dirname(parent)
  }
  raw <- readBin(path, "raw", n = file.size(path))
  data <- jsonlite::parse_json(rawToChar(raw), simplifyVector = FALSE)
  if (!is.list(data) || is.null(names(data))) stop("expected JSON object")
  .risk_metadata(data)
  list(data = data, source = list(path = path, sha256 = digest::digest(raw, algo = "sha256", serialize = FALSE)))
}
.risk_unique <- function(labels) {
  if (length(.risk_labels(labels)) != length(labels)) stop("duplicate ID or reference")
}
.risk_array <- function(xs) {
  if (!is.list(xs) || !is.null(names(xs)) || !all(vapply(xs, is.list, logical(1)))) stop("expected array of objects")
  xs
}
validate_cbom <- function(data) {
  .risk_metadata(data)
  if (!identical(data[["bomFormat"]], "CycloneDX") || !identical(data[["specVersion"]], "1.6")) stop("expected CycloneDX 1.6")
  if ("version" %in% names(data) && (.risk_number(data[["version"]]) < 1 || data$version != floor(data$version))) stop("invalid version")
  components <- .risk_array(data[["components"]])
  deps <- if ("dependencies" %in% names(data)) .risk_array(data[["dependencies"]]) else list()
  ids <- vapply(components, function(x) .risk_string(x[["bom-ref"]]), character(1))
  .risk_unique(ids)
  for (x in components) {
    .risk_string(x[["name"]])
    if ("components" %in% names(x)) stop("flat components required")
    if (.risk_string(x[["type"]]) == "cryptographic-asset") {
      prop <- x[["cryptoProperties"]]
      if (!.risk_string(prop[["assetType"]]) %in% c("algorithm", "certificate", "protocol")) stop("unsupported cryptographic asset type or key material")
      if ("algorithmProperties" %in% names(prop)) {
        alg <- prop[["algorithmProperties"]]
        if (!is.list(alg) || is.null(names(alg))) stop("invalid algorithm metadata")
        if ("parameterSetIdentifier" %in% names(alg)) .risk_string(alg[["parameterSetIdentifier"]])
      }
    }
  }
  .risk_unique(vapply(deps, function(d) .risk_string(d[["ref"]]), character(1)))
  for (d in deps) {
    links <- d[["dependsOn"]]
    if (!is.null(names(links))) stop("invalid dependencies")
    .risk_unique(links)
    if (!all(c(d$ref, .risk_labels(links)) %in% ids)) stop("dangling dependency")
  }
  TRUE
}
load_cbom <- function(path) {
  obj <- .risk_read(path)
  data <- obj$data
  validate_cbom(data)
  if ("_lineage" %in% names(data)) stop("reserved field")
  data[["_lineage"]] <- obj$source
  data
}
resolve_inventory_asset <- function(asset) {
  name <- asset[["algorithm"]]
  if (is.null(name)) {
    return(list(status = "unsupported", reason = "outside algorithm profile"))
  }
  label <- resolve_alias(.risk_string(name))
  if (!is.null(label) && label %in% c("P-256", "P-384", "P-521")) {
    return(list(status = "unknown", reason = "curve does not identify a scheme", alias = label))
  }
  param <- asset[["parameter"]]
  if (!is.null(param)) .risk_string(param)
  matches <- Filter(function(p) {
    if (is.null(param)) {
      return(identical(label, p$id))
    }
    prefix <- paste0(p$scheme, "-")
    suffix <- if (startsWith(p$id, prefix)) substring(p$id, nchar(prefix) + 1L) else p$id
    !is.null(label) && label %in% c(p$id, p$scheme) && param %in% c(p$id, suffix)
  }, list_parameter_sets())
  if (length(matches) == 1L) {
    p <- matches[[1]]
    scheme <- get_scheme(p$scheme)
    goal <- asset[["property"]]
    status <- if (!is.null(goal) && goal %in% unlist(scheme$goals)) "MATCH" else "UNKNOWN"
    return(list(goals = scheme$goals, property_status = status, source = scheme$source, status = "known", parameter = p$id, scheme = p$scheme, property = asset[["property"]], reason = "exact parameter"))
  }
  list(status = "unknown", reason = "unresolved or conflicting parameter", alias = label)
}
.risk_normalize <- function(asset, raw, source) {
  mapping <- resolve_inventory_asset(asset)
  factors <- asset[["factors"]]
  if (!"factors" %in% names(asset) && mapping$status == "known") factors <- mapping$parameter
  asset$factors <- .risk_labels(factors)
  asset$raw <- raw
  asset$mapping <- mapping
  asset$source <- source
  asset
}
normalize_cbom <- function(data) {
  validate_cbom(data)
  links <- list()
  for (d in data[["dependencies"]]) links[[d$ref]] <- unlist(d[["dependsOn"]], use.names = FALSE)
  source <- c(list(profile = "CycloneDX-1.6"), data[["_lineage"]])
  lapply(data$components, function(x) {
    id <- x[["bom-ref"]]
    asset <- list(id = id, dependencies = links[[id]])
    prop <- x[["cryptoProperties"]]
    if (x$type == "cryptographic-asset" && prop$assetType == "algorithm") {
      asset$algorithm <- x$name
      asset$parameter <- prop[["algorithmProperties"]][["parameterSetIdentifier"]]
    }
    .risk_normalize(asset, x, source)
  })
}
import_inventory <- function(path) {
  obj <- .risk_read(path)
  if (!identical(obj$data[["schema_version"]], "1.0")) stop("expected 1.0 assets")
  assets <- .risk_array(obj$data[["assets"]])
  .risk_unique(.risk_ids(assets))
  lapply(assets, function(a) .risk_normalize(a, a, c(list(profile = "inventory-1.0"), obj$source)))
}
report_unmapped_assets <- function(assets) {
  Filter(function(a) !identical(a[["mapping"]][["status"]], "known"), assets)
}
inventory_coverage <- function(assets) {
  counts <- list(known = 0, unknown = 0, unsupported = 0)
  for (a in assets) {
    status <- a[["mapping"]][["status"]]
    if (is.null(status)) status <- "unknown"
    if (!status %in% names(counts)) stop("invalid mapping")
    counts[[status]] <- counts[[status]] + 1
  }
  counts
}
export_normalized_inventory <- function(assets, path) {
  .risk_metadata(assets)
  assets <- lapply(assets, function(a) {
    a$factors <- as.list(.risk_factors(a))
    if ("dependencies" %in% names(a)) a$dependencies <- as.list(a[["dependencies"]])
    a
  })
  export_json(list(schema_version = "1.0", assets = assets), path)
}
