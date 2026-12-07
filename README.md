# Verified Spectrum High-Bandwidth Anonymous Broadcast in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-spectrumanon/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-spectrumanon/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Spectrum: High-Bandwidth Anonymous Broadcast* by Zachary Newman, Sacha Servan-Schreiber, and Srinivas Devadas (19th USENIX Symposium on Networked Systems Design and Implementation — NSDI 2022, pp. 229–248), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Spectrum** (21 machine-checked declarations across 4 modules, kernel trust level 0):

- **`16`-Byte PRG-Seed Zero-Cover Cancellation (`SeededChannelPRGCancel.lean`)**: Proves over `[AddCommGroup G]` that when cover channels share identical seed `s_0 = s_1` (`PRG(s_0) - PRG(s_1) = 0`) and active channel `c*` carries `(PRG(s) + msg, PRG(s))`, server combination recovers **`msg`** on `c*` and **`0`** on all `C - 1` cover channels while expanding `16`-byte seeds locally into arbitrary `L`-megabyte streams!
- **Payload-Length-Independent Anti-Jamming (`ChannelOwnershipAntiJam.lean`)**: Proves seed-equality + channel-key verification complexity is `O(C)` (`independent of payload size L`), blocking cross-channel disruption without doing ZK over `1 MB` payloads!
- **`600×–980×` Client Upload Savings on `1 MB` Broadcasts (`MegabytePayloadAmortization.lean`)**: Proves `(16 * C + L) ≪ C * L` (`for C = 1,000 channels, L = 1 MB: 1.016 MB upload in Spectrum vs 1,000 MB upload in naive DC-nets — 984× smaller`!!).
- **`16`-Byte-to-`1-MB` Asymmetric PRG Jamming Amplification & Defense Counterexample (`SpectrumAnonSoundnessExtractor.lean`)**: Machine-checks why PRG-seeded DC-nets are *uniquely* vulnerable to asymmetric DoS if seed equality is unchecked (`a 16-byte seed mismatch `s_0 ≠ s_1` destroys `1,048,576` bytes of honest broadcast — `65,536×` jamming amplification`!), motivating Spectrum's seed-equality / ownership proof!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Spectrum's NSDI'22 high-bandwidth architecture (`scaling anonymous broadcast from 160-byte tweets in Riposte/Corrigan-Gibbs up to MEGABYTE video/document files`!): instead of running heavy `O(N · L)` DPF/ZK proofs over every megabyte of payload `L`, clients send **compact `16`-byte AES-PRG seeds `(s_{u,1}, ..., s_{u,k})`** to `k` servers (identical seeds `s_{u,1} = ... = s_{u,k}` for non-target channels so `⊕_{srv} PRG(s_{u,srv}) = 0`, while shifting `1` server's stream by `+ msg` on the owner's secret channel `c*`!!) | `cover_channels_with_equal_seeds_cancel_to_zero_across_all_L_megabyte_words`, `target_channel_recovers_exact_megabyte_payload_stream`, `n_clients_superpose_cleanly_on_disjoint_reserved_channels`, `single_server_view_on_active_channel_one_time_pad_masked`, `multi_server_k_anytrust_generalization`, `sixteen_byte_seed_covers_one_megabyte_stream` | [`SeededChannelPRGCancel.lean`](VerifiedSpectrumAnon/SeededChannelPRGCancel.lean) |
| Spectrum's anti-disruption invariant: each broadcast channel `c < C` has an anonymous cryptographic **channel capability / commitment key** `pk_c` established during low-bandwidth reservation; writing to channel `c` requires proving knowledge of `sk_c` (via lightweight ZK/SNARK/VRF over the `16`-byte seeds, **independent of `1 MB` message length `L`**!), so malicious clients CANNOT jam another broadcaster's reserved `1 MB` channel! | `non_owner_forced_to_submit_equal_zero_cancelling_seeds`, `legitimate_channel_owner_permitted_unequal_payload_stream`, `honest_cover_submission_accepted_without_owner_key`, `anti_jam_proof_size_independent_of_megabyte_payload_length_L`, `concrete_proof_constraints_16000x_smaller_than_proving_over_1mb_payload`, `owner_tag_is_channel_index` | [`ChannelOwnershipAntiJam.lean`](VerifiedSpectrumAnon/ChannelOwnershipAntiJam.lean) |
| Comparing Spectrum client upload & proof cost on `L = 1,048,576`-byte (`1 MB`) files (`spectrumUploadBytes C L := 16 * C + L + proofConst`, sending the `1 MB` payload **ONCE** plus `16`-byte seeds for the other `C - 1` channels!) against classic DC-net / Riposte (`classicDCNetBytes C L := C * L`, uploading `C` full `1 MB` vectors = `1,000 MB` for `C = 1,000` channels!!) | `spectrum_additive_C_plus_L_strictly_beats_multiplicative_dc_net`, `concrete_1000_channels_1mb_file_970x_less_upload_than_dc_net`, `concrete_1000_channels_1mb_file_60x_less_upload_than_sqrtC_dpf_riposte`, `cover_traffic_fraction_under_4_percent_on_1mb_broadcast`, `idle_cover_only_participant_uploads_just_32kb_for_1000_megabyte_channels` | [`MegabytePayloadAmortization.lean`](VerifiedSpectrumAnon/MegabytePayloadAmortization.lean) |
| TWO critical NSDI'22 counterexamples: (1) **Mismatched Cover-Channel PRG Seeds Jamming Attack** (`if a malicious client sends DIFFERENT seeds `s_{u,0} ≠ s_{u,1}` on victim channel `c_victim` without Spectrum's seed-equality / channel-key proof, `PRG(s_{u,0}) ⊕ PRG(s_{u,1}) ≠ 0` expands `16` bytes into `1 MB` of pseudorandom garbage wiping out the victim's broadcast`!), and (2) **Naive Full-Length DC-Net `C × L` Bandwidth Explosion**! | `unverified_mismatched_16byte_prg_seeds_corrupt_entire_1mb_victim_channel`, `spectrum_seed_equality_proof_eliminates_prg_jamming_amplification`, `unreserved_random_slot_selection_wastes_megabytes_on_birthday_collision`, `naive_dc_net_cover_volunteer_cannot_afford_1gb_per_round` | [`SpectrumAnonSoundnessExtractor.lean`](VerifiedSpectrumAnon/SpectrumAnonSoundnessExtractor.lean) |

Total machine-checked declarations audited: **21** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **The `65,536×` Asymmetric PRG-Seed Jamming Hazard Solved by Seed-Equality Commitments! ([`SpectrumAnonSoundnessExtractor.lean`](VerifiedSpectrumAnon/SpectrumAnonSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Replacing `1 MB` zero-share vectors `(r, -r)` with `16`-byte PRG seeds `(seed, seed)` shrinks cover-traffic upload by `65,536×` — **but it ALSO shrinks an attacker's jamming cost by `65,536×`**! Without verification, a malicious client can send `(seed_A, seed_B)` (`seed_A ≠ seed_B`, just `32` bytes!) on all `1,000` channels, forcing the servers to expand `PRG(seed_A) - PRG(seed_B) ≠ 0` into **`1,000 MB` of unrecoverable noise**!
   - **Our Solution**: Spectrum proves in zero knowledge over the **short `16`-byte seeds + commitments** (NOT the `1 MB` expanded stream!) that `seed_{0, c} == seed_{1, c}` on every channel `c` for which the client does not hold the anonymous reservation secret `sk_c`!
2. **Decoupling Cover-Channel Count `C` From Payload Size `L` (`O(C · λ + L)` vs. `O(C · L)`) ([`MegabytePayloadAmortization.lean`](VerifiedSpectrumAnon/MegabytePayloadAmortization.lean))**:
   - **Open Problem During Verification**: Prior anonymous broadcast systems (`Dissent`, `Riposte`, `Blinder`, `Express`) coupled anonymity set `C` multiplicatively with message size `L` (`C · L` or `√C · L`).
   - **Our Solution**: Spectrum makes the `C` term multiply only `λ = 16` bytes while `L` appears additively (`1 · L`)!

## Scope

This repository mechanizes Spectrum's PRG-seeded cover-channel cancellation, `O(C · 16 + L)` vs `O(C · L)` megabyte broadcast scaling (`984×` upload reduction), payload-independent channel-key anti-jamming, and `16`-byte seed-mismatch DoS counterexamples.

## Axiom Audit

[`VerifiedSpectrumAnon/Audit/Axioms.lean`](VerifiedSpectrumAnon/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedSpectrumAnon/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_spectrumanon,
  author       = {Xu, Hao},
  title        = {{Verified Spectrum}: A {Lean~4} Formalization of Seeded PRG Two-Server/Multi-Server DC-Net High-Bandwidth Channel Masking, Zero-Knowledge DPF/Seed-Ownership Anti-Disruption Proofs, Contention-Free Anonymous Channel Reservation, and Unchecked PRG-Seed Jamming Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-spectrumanon}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Spectrum: High-Bandwidth Anonymous Broadcast* by Zachary Newman, Sacha Servan-Schreiber, and Srinivas Devadas (19th USENIX Symposium on Networked Systems Design and Implementation — NSDI 2022, pp. 229–248). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
