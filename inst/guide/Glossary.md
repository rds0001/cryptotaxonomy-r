# Glossary

## Complexity and risk

**ASSURANCE** — A justification for a property under stated assumptions.

**BPP** — Classical randomized polynomial time with error at most 1/3 on each input.

**BQP** — Uniform polynomial-size quantum circuits with error at most 1/3 on each input.

**CBOM** — Cryptography bill of materials listing cryptographic assets and dependencies.

**EXP** — Deterministic time bounded by two raised to a polynomial in input length.

**FNP** — Find a witness for a polynomially balanced, polynomial-time checkable relation when one exists.

**FP** — Functions computed in deterministic polynomial time.

**HHI** — Herfindahl-Hirschman index. Sum of squared shares in an allocated portfolio.

**HNDL** — Harvest now, decrypt later. Data collected today might be readable in a future scenario.

**KEM** — Key encapsulation mechanism for establishing a shared secret.

**NP** — A positive instance has a polynomial-length certificate checked in deterministic polynomial time.

**P** — Deterministic polynomial time.

**PQC** — Post-quantum cryptography designed to resist quantum adversaries.

**PSPACE** — Deterministic polynomial workspace.

**UNKNOWN** — Available evidence supports neither polarity.

**coNP** — The complement belongs to NP.

## Security goals

**COLLISION** — Resistance to finding any colliding pair

**EUF-CMA** — Prevent a valid signature or tag on a new message after chosen message queries

**IND-CCA** — Indistinguishability under restricted adaptive decryption or decapsulation access

**IND-CPA** — Indistinguishability under chosen plaintext access

**INTEGRITY** — Reject unauthorized changes under the specified verification policy

**KEY-AGREEMENT** — Establish shared key material subject to protocol authentication

**KEY-RECOVERY** — Recover the secret key for a particular instance

**OWF** — Resistance to inversion on sampled inputs

**PREIMAGE** — Resistance to finding an input to a given output

**PRF** — Distinguish keyed outputs from an independent random function

**PRP** — Distinguish a keyed permutation from an independent random permutation

**SECOND-PREIMAGE** — Resistance to matching a fixed input with a distinct input

**SECRECY** — Ciphertext gives no information about the message under ideal conditions

## Problem identifiers

**BDD** — decode a target within a promised radius. Scope depends on basis, norm and radius. See CAT-L.

**CDH** — compute the shared group element. Scope depends on cyclic subgroup and exponents. See CAT-BS.

**CO-CDH** — transfer a hidden scalar across source groups. Scope depends on paired groups and available images. See CAT-BS5.

**COLLISION** — find any distinct inputs with equal digest. Scope depends on function and domain. See CAT-HASH.

**CVP** — find a closest vector to a target. Scope depends on basis, target and norm. See CAT-LV.

**DDH** — distinguish DH tuples from random tuples. Scope depends on cyclic subgroup and tuple distribution. See CAT-BS.

**DECODING** — recover a low-weight error. Scope depends on code ensemble, length, rate and weight. See CAT-D.

**DLP** — recover a discrete logarithm. Scope depends on cyclic subgroup and generator. See CAT-H.

**ECDDH** — distinguish elliptic DH tuples. Scope depends on curve and subgroup. See CAT-BS.

**ECDH** — compute the shared point. Scope depends on curve and subgroup. See CAT-RFC7748.

**ECDLP** — recover a scalar from a point. Scope depends on curve and subgroup. See CAT-EC.

**FACTORING** — factor a composite. Scope depends on bit length and factor distribution. See CAT-H.

**GapSVP** — distinguish promised shortest-length ranges. Scope depends on norm, threshold and gap. See CAT-L.

**ISOGENY** — find an isogeny between given curves. Scope depends on degree, field and auxiliary information. See CAT-R4.

**LPN** — recover parity with noise. Scope depends on noise rate, samples and dimension. See CAT-D.

**LWE** — recover a secret from noisy linear samples. Scope depends on dimension, modulus, noise and sample count. See CAT-L.

**MLWE** — distinguish noisy module samples. Scope depends on ring, rank, modulus and error law. See CAT-F204.

**MQ** — solve simultaneous quadratic equations. Scope depends on field, equation count and variables. See CAT-R3.

**MSIS** — find a short nonzero module relation. Scope depends on ring, rank, modulus and norm. See CAT-F204.

**NTRU-SEARCH** — recover a short polynomial relation. Scope depends on ring, modulus and key distribution. See CAT-R3.

**OWF** — invert a function on a randomly generated image. Scope depends on input sampler and security parameter. See CAT-BS.

**PREIMAGE** — find an input for a given digest. Scope depends on function and target distribution. See CAT-HASH.

**PRF** — distinguish a keyed function from a random function. Scope depends on key and oracle access. See CAT-BS.

**PRP** — distinguish a keyed permutation from a random permutation. Scope depends on key, domain and oracle access. See CAT-BS.

**RLWE** — distinguish noisy ring samples. Scope depends on ring, modulus and error law. See CAT-R3.

**RSA-INVERSION** — invert the RSA permutation. Scope depends on Modulus with two distinct odd primes, valid public exponent and image distribution. See CAT-H.

**SECOND-PREIMAGE** — find a different input with the same digest. Scope depends on function and input distribution. See CAT-HASH.

**SIS** — find a short nonzero modular kernel vector. Scope depends on norm, dimensions, modulus and bound. See CAT-F204.

**SIVP** — find short linearly independent vectors of full rank. Scope depends on dimension, norm and approximation factor. See CAT-L.

**SVP** — find a shortest nonzero vector. Scope depends on basis and norm. See CAT-LV.

**SelfTargetMSIS** — satisfy a hash-dependent short relation. Scope depends on ML-DSA parameters and oracle model. See CAT-F204.
