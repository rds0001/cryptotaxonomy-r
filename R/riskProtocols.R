.risk_profiles <- list(
  "TLS1.3" = list("RFC8446", "full handshake, erased ephemeral keys, no PSK or early data", list(exchange = "ECDHE", authentication = "RSA-PSS", certificate = "X.509", cipher = "AEAD", kdf = "HKDF")),
  "TLS1.2" = list("RFC5246", "historical static RSA key transport", list(exchange = "RSA", authentication = "RSA", certificate = "X.509", cipher = "negotiated", kdf = "PRF")),
  "PKI-v3" = list("RFC5280", "configured anchor and validation policy", list(authentication = "certificate signature", trust = "trust anchor")),
  "SSH2" = list("RFC4253", "authenticated host key", list(exchange = "negotiated", authentication = "host key", cipher = "negotiated")),
  "IKEv2" = list("RFC7296", "initial authenticated exchange", list(exchange = "DH", authentication = "IKE_AUTH", kdf = "PRF")),
  "Firmware-v1" = list("RFC9124", "manifest signature required", list(authentication = "manifest signature", integrity = "payload digest")),
  "Bitcoin-P2PKH-v1" = list("Bitcoin developer guide, P2PKH Script Validation", "single P2PKH output", list(authentication = "ECDSA", commitment = "HASH160"))
)
list_protocol_profiles <- function() lapply(names(.risk_profiles), get_protocol_profile)
get_protocol_profile <- function(profile) {
  x <- .risk_profiles[[.risk_string(profile)]]
  if (is.null(x)) stop("unsupported profile")
  list(id = profile, source = if (profile == "Bitcoin-P2PKH-v1") "RISK-BTC" else paste0("RISK-", x[[1]]), conditions = x[[2]], roles = x[[3]])
}
map_protocol_dependencies <- function(profile, bindings) {
  roles <- get_protocol_profile(profile)$roles
  if (!all(names(bindings) %in% names(roles))) stop("unsupported role")
  lapply(names(roles), function(role) {
    b <- bindings[[role]]
    status <- if (!is.null(b[["parameter"]]) && !is.null(b[["property"]])) "DECLARED" else "UNKNOWN"
    list(profile = profile, role = role, algorithm = roles[[role]], parameter = b[["parameter"]], property = b[["property"]], status = status)
  })
}
assess_forward_secrecy <- function(profile, events, archived = NULL) {
  if (!.risk_string(profile) %in% c("TLS1.2", "TLS1.3")) stop("unknown TLS profile")
  .risk_flag(archived)
  needed <- if (profile == "TLS1.3") "ECDLP" else "RSA-transport"
  if (!needed %in% .risk_labels(events)) {
    return("NO_DIRECT_IMPLICATION")
  }
  if (is.null(archived)) {
    return("UNKNOWN")
  }
  if (archived) "CONDITIONAL_EXPOSURE" else "NO_ARCHIVE_ASSUMED"
}
.risk_impact <- function(flag) {
  if (is.null(flag)) {
    return("UNKNOWN")
  }
  if (.risk_flag(flag)) "CONDITIONAL_EXPOSURE" else "NO_DIRECT_IMPLICATION"
}
assess_pki <- function(signature, anchor) {
  list(profile = "PKI-v3", certificate = .risk_impact(signature), trust = .risk_impact(anchor), confidentiality = "NO_DIRECT_IMPLICATION")
}
assess_tls <- function(profile, events, archived = NULL) {
  events <- .risk_labels(events)
  archive <- assess_forward_secrecy(profile, events, archived)
  auth <- if (profile == "TLS1.3") "signature" else "RSA-transport"
  list(profile = profile, archive = archive, authentication = .risk_impact(auth %in% events), certificate = .risk_impact("certificate" %in% events), cipher = .risk_impact("cipher" %in% events), kdf = .risk_impact("kdf" %in% events))
}
assess_ssh_vpn <- function(profile, events) {
  if (!.risk_string(profile) %in% c("SSH2", "IKEv2")) stop("unsupported profile")
  events <- .risk_labels(events)
  roles <- names(get_protocol_profile(profile)$roles)
  impacts <- lapply(roles, function(k) .risk_impact(k %in% events))
  names(impacts) <- roles
  list(profile = profile, impacts = impacts, unmapped = setdiff(events, roles))
}
assess_software_signing <- function(signature, lifetime, capability) {
  list(profile = "Firmware-v1", authentication = .risk_impact(signature), verification = assess_mosca(lifetime, 0, capability))
}
assess_bitcoin_profile <- function(public_key, signature, hash_event) {
  .risk_flag(public_key)
  list(profile = "Bitcoin-P2PKH-v1", public_key = public_key, signature = if (isTRUE(public_key)) .risk_impact(signature) else "UNKNOWN", commitment = .risk_impact(hash_event))
}
