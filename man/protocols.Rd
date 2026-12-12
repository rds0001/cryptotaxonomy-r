\name{ct_protocols}
\alias{list_protocol_profiles}
\alias{get_protocol_profile}
\alias{map_protocol_dependencies}
\alias{assess_forward_secrecy}
\alias{assess_pki}
\alias{assess_tls}
\alias{assess_ssh_vpn}
\alias{assess_software_signing}
\alias{assess_bitcoin_profile}
\title{Protocol roles and exposure}
\description{
Offline functions for protocol roles and exposure. Inputs use exact identifiers from the installed snapshot.
}
\usage{
list_protocol_profiles()
get_protocol_profile(profile)
map_protocol_dependencies(profile, bindings)
assess_forward_secrecy(profile, events, archived = NULL)
assess_pki(signature, anchor)
assess_tls(profile, events, archived = NULL)
assess_ssh_vpn(profile, events)
assess_software_signing(signature, lifetime, capability)
assess_bitcoin_profile(public_key, signature, hash_event)
}
\arguments{
\item{profile}{Versioned protocol identifier.}
\item{bindings}{Named role to parameter assignments.}
\item{events}{Explicit event or factor labels.}
\item{archived}{Logical archival assumption or NULL for unknown.}
\item{signature}{Logical signature compromise event.}
\item{anchor}{Logical trust anchor event or verification horizon as applicable.}
\item{lifetime}{Required lifetime in the chosen time unit.}
\item{capability}{Hypothetical capability horizon.}
\item{public_key}{Logical public key visibility.}
\item{hash_event}{Logical event affecting the hash property.}
}
\details{
\describe{
\item{\code{list_protocol_profiles}}{Enumerate versioned protocol and application profiles.}
\item{\code{get_protocol_profile}}{Retrieve roles, conditions and reference sources.}
\item{\code{map_protocol_dependencies}}{Map protocol roles to parameterized security properties.}
\item{\code{assess_forward_secrecy}}{Assess scoped compromise and archival assumptions.}
\item{\code{assess_pki}}{Separate signature trust from confidentiality.}
\item{\code{assess_tls}}{Evaluate negotiated mode and authentication dependencies.}
\item{\code{assess_ssh_vpn}}{Evaluate explicit profile without scanning.}
\item{\code{assess_software_signing}}{Model signature and verification lifetime.}
\item{\code{assess_bitcoin_profile}}{Model abstract public-key exposure and signature/hash properties.}
}
Unknown information remains explicit. Conditional results apply only within the given assumptions.
}
\value{
Role records and conditional consequence labels.
Validation returns TRUE on success and signals invalid input. File exports return the path invisibly.
}
\examples{
assess_tls("TLS1.3", "signature", TRUE)
}
