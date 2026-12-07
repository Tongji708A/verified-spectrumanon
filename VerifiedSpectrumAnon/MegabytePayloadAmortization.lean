import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Linarith

namespace VerifiedSpectrumAnon.MegabytePayloadAmortization

/-- Spectrum client upload: a 16-byte seed to each of two servers on every
channel, plus one payload of length `L`. -/
def spectrumClientBytes (C L : ℕ) : ℕ := 32 * C + L

/-- Classic DC-net upload: one full `L`-byte payload on every channel. -/
def dcNetClientBytes (C L : ℕ) : ℕ := C * L

/-- Two-server `√C`-DPF Riposte upload: two DPF keys, each of length `√C * L`. -/
def riposteUploadBytes (sqrtC L : ℕ) : ℕ := 2 * sqrtC * L

/-- For `C ≥ 2` channels and payloads of at least 65 bytes, additive Spectrum
upload is strictly smaller than multiplicative DC-net upload. -/
theorem spectrum_additive_C_plus_L_strictly_beats_multiplicative_dc_net
    (C L : ℕ) (hC : 2 ≤ C) (hL : 65 ≤ L) :
    spectrumClientBytes C L < dcNetClientBytes C L := by
  unfold spectrumClientBytes dcNetClientBytes
  have : (C - 1) * (L - 33) ≥ 1 * 32 := Nat.mul_le_mul (by omega) (by omega)
  nlinarith

/-- At `C = 1000` and a 1,048,576-byte file, Spectrum upload is more than
970 times smaller than classic DC-net upload. -/
theorem concrete_1000_channels_1mb_file_970x_less_upload_than_dc_net :
    spectrumClientBytes 1000 1048576 * 970 < dcNetClientBytes 1000 1048576 := by
  unfold spectrumClientBytes dcNetClientBytes
  decide

/-- At `C = 1024` (`√C = 32`) and a 1,048,576-byte file, Spectrum upload is
more than 62 times smaller than two-server DPF Riposte. -/
theorem concrete_1000_channels_1mb_file_60x_less_upload_than_sqrtC_dpf_riposte :
    spectrumClientBytes 1024 1048576 * 62 < riposteUploadBytes 32 1048576 := by
  unfold spectrumClientBytes riposteUploadBytes
  decide

/-- On a 1,048,576-byte broadcast over 1000 channels, cover metadata is under
4 percent of the payload length. -/
theorem cover_traffic_fraction_under_4_percent_on_1mb_broadcast :
    (32 * 1000) * 30 < 1048576 := by
  decide

/-- An idle cover-only participant on 1000 megabyte channels uploads 32,000
bytes, which is less than 1/32 of a 1,048,576-byte payload. -/
theorem idle_cover_only_participant_uploads_just_32kb_for_1000_megabyte_channels :
    32 * 1000 = 32000 ∧ 32000 * 32 < 1048576 := by
  decide

end VerifiedSpectrumAnon.MegabytePayloadAmortization
