% Use raw_sig directly from Workspace
fs = 1000;

% 1. DC Offset & Drift
dc_offset = mean(raw_sig);
ch1_demean = raw_sig - dc_offset;
s_mean = movmean(ch1_demean, fs);
drift_range = max(s_mean) - min(s_mean);
pk_pk = max(raw_sig) - min(raw_sig);

% 2. Power Spectrum Breakdown (Welch PSD)
[pxx, f] = pwelch(ch1_demean, [], [], [], fs);
total_power = sum(pxx);

% Power below 10 Hz
power_below_10 = sum(pxx(f < 10)) / total_power * 100;

% 50 Hz & Harmonics
harmonics = 50:50:450;
hum_mask = false(size(f));
for h = harmonics
    hum_mask = hum_mask | (f >= (h-2) & f <= (h+2));
end
power_50hz = sum(pxx(hum_mask)) / total_power * 100;

% EMG Band Power (20-450 Hz excluding hum)
emg_mask = (f >= 20 & f <= 450) & ~hum_mask;
power_emg = sum(pxx(emg_mask)) / total_power * 100;

% Print Results
fprintf('\n=========================================\n');
fprintf('   RAW SIGNAL SPECTRAL BREAKDOWN (Ch1)   \n');
fprintf('=========================================\n');
fprintf('DC Offset:                   %.2f mV\n', dc_offset);
fprintf('Drift Range (1s Mean):       %.2f mV\n', drift_range);
fprintf('Peak-to-Peak Amplitude:      %.2f mV\n', pk_pk);
fprintf('Power Below 10 Hz:           %.1f%%\n', power_below_10);
fprintf('Power at 50 Hz & Harmonics:  %.1f%%\n', power_50hz);
fprintf('Power in EMG Band (20-450Hz):%.1f%%\n', power_emg);
fprintf('=========================================\n\n');