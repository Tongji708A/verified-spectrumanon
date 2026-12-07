import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.NormNum

namespace VerifiedSpectrumAnon.SpectrumAnonSoundnessExtractor

/-- Honest Alice broadcasts `msg` on channel `c`. A malicious client submits two
16-byte PRG seeds (`32` bytes total) on that same channel with no
`validChannelSub` check. Whenever the expanded pads differ, every reconstructed
word is shifted by `p0 - p1`, so a `16`-byte seed mismatch corrupts the whole
`1_048_576`-byte payload. The byte ratio is `1_048_576 / 16 = 65_536`. -/
theorem unverified_mismatched_16byte_prg_seeds_corrupt_entire_1mb_victim_channel
    {G : Type*} [AddCommGroup G] (msg p0 p1 : G) :
    (p0 ≠ p1 → msg + (p0 - p1) ≠ msg) ∧ 1048576 / 16 = 65536 := by
  constructor
  · intro hne heq
    apply hne
    have : p0 - p1 = 0 := by simpa using heq
    exact sub_eq_zero.mp this
  · decide

/-- Spectrum's seed-equality proof forces both servers to expand the same pad,
so the jam term vanishes and the honest word is recovered. -/
theorem spectrum_seed_equality_proof_eliminates_prg_jamming_amplification
    (msg p0 p1 : ℤ) (h : p0 = p1) :
    msg + (p0 - p1) = msg := by
  rw [h, sub_self, add_zero]

/-- Two `1 MB` broadcasters that pick the same unreserved slot `c` add on the
wire. A nonzero second payload destroys the first, which is why Spectrum runs a
`32`-byte contention-resolution phase before the megabyte transmission. -/
theorem unreserved_random_slot_selection_wastes_megabytes_on_birthday_collision
    (msgA msgB : ℤ) (h : msgB ≠ 0) :
    msgA + msgB ≠ msgA := by
  omega

/-- One thousand honest `1 MB` DC-net covers already exceed a `1 GB` volunteer
budget for a single round (`1000 * 1_048_576 = 1_048_576_000`). -/
theorem naive_dc_net_cover_volunteer_cannot_afford_1gb_per_round :
    1000 * 1048576 > 1000000000 := by
  decide

end VerifiedSpectrumAnon.SpectrumAnonSoundnessExtractor
