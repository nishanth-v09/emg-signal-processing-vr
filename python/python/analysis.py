import numpy as np
import pandas as pd
from scipy.signal import butter, iirnotch, lfilter, sosfilt, sosfiltfilt

# 1. Load Raw BioRadio Data (2 differential channels @ 1000 Hz)
df = pd.read_csv("Nishant_data.csv")
fs = 1000.0

# 2. Design Digital Filters (20-450 Hz 4th-Order Butterworth BP + 50 Hz Q=30 Notch)
sos_bp = butter(4, [20.0, 450.0], btype="bandpass", fs=fs, output="sos")
b_notch, a_notch = iirnotch(w0=50.0, Q=30.0, fs=fs)
window_samples = int(0.150 * fs)  # 150 ms causal trailing RMS window


def apply_debounce(mask: np.ndarray, min_burst_ms: int = 100, merge_gap_ms: int = 150) -> np.ndarray:
    """Merge short mid-throw dips (<150 ms) and reject isolated noise spikes (<100 ms)."""
    m = mask.astype(int).copy()
    ones = np.where(m == 1)[0]
    if len(ones) > 0:
        for idx in np.where(np.diff(ones) > 1)[0]:
            gap_start, gap_end = ones[idx] + 1, ones[idx + 1]
            if (gap_end - gap_start) < merge_gap_ms:
                m[gap_start:gap_end] = 1

    padded = np.concatenate([[0], m, [0]])
    diffs = np.diff(padded)
    starts, ends = np.where(diffs == 1)[0], np.where(diffs == -1)[0]
    clean = np.zeros_like(m)
    for s, e in zip(starts, ends):
        if (e - s) >= min_burst_ms:
            clean[s:e] = 1
    return clean.astype(bool)


def process_emg(group: pd.DataFrame) -> pd.DataFrame:
    group = group.copy()
    raw_sig = group["scaled_value_x1000_assumed_mV"].values

    # Step 1: Continuous DC Offset Removal
    centered = raw_sig - np.mean(raw_sig)

    # Step 2: Real-Time Causal Filtering (SOS Butterworth BP + 50 Hz IIR Notch)
    bp_causal = sosfilt(sos_bp, centered)
    filtered_causal = lfilter(b_notch, a_notch, bp_causal)

    # Offline Zero-Phase Reference (for latency & waveform cross-validation)
    bp_zerophase = sosfiltfilt(sos_bp, centered)
    filtered_zerophase = filtfilt(b_notch, a_notch, bp_zerophase)

    # 150 ms Causal Trailing RMS Envelope
    squared_sig = filtered_causal ** 2
    kernel = np.ones(window_samples) / window_samples
    moving_avg = np.convolve(squared_sig, kernel, mode="valid")
    moving_avg_padded = np.pad(moving_avg, (window_samples - 1, 0), mode="constant", constant_values=0.0)
    rms_env = np.sqrt(moving_avg_padded)

    #adaptive thresholding (3x 20th-Percentile Noise Floor) + debouncing the high frequency noise
    noise_floor = np.percentile(rms_env, 20)
    dyn_threshold = 3.0 * noise_floor
    is_throw = apply_debounce(rms_env >= dyn_threshold, min_burst_ms=100, merge_gap_ms=150)

    group["filtered_signal_mV"] = filtered_causal
    group["filtered_zerophase_mV"] = filtered_zerophase
    group["rms_envelope_150ms_mV"] = rms_env
    group["dynamic_threshold_mV"] = dyn_threshold
    group["muscle_activity"] = np.where(is_throw, "Active", "Rest")
    group["vr_game_state"] = np.where(is_throw, "Throw", "Idle")
    return group

#processing each of the channels independently and exporting
df_processed = df.groupby("channel", group_keys=False).apply(process_emg)
df_processed.to_csv("Nishant_data_processed_export.csv", index=False)
print("Processing complete. Saved 'Nishant_data_processed_export.csv'.")