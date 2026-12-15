% Use filtered_sig and rms_env directly from Workspace
fs = 1000;

% 1. Dynamic Threshold Logic
noise_floor = prctile(rms_env, 20);
dyn_threshold = 3 * noise_floor;
is_throw = rms_env >= dyn_threshold;

% State Separation
throw_samples = filtered_sig(is_throw);
hold_samples = filtered_sig(~is_throw);

% Event Detection & Timing
throw_starts = find(diff([0; is_throw]) == 1);
throw_ends = find(diff([is_throw; 0]) == -1);
num_throws = length(throw_starts);
burst_durations = (throw_ends - throw_starts) / fs;
median_burst_dur = median(burst_durations);
total_duration_min = length(filtered_sig) / (fs * 60);
throw_rate = num_throws / total_duration_min;

% Time-Domain Feature Extraction
throw_rms = rms(throw_samples);       hold_rms = rms(hold_samples);
throw_mav = mean(abs(throw_samples)); hold_mav = mean(abs(hold_samples));
throw_wl = sum(abs(diff(throw_samples))) / (length(throw_samples)/fs);
hold_wl = sum(abs(diff(hold_samples))) / (length(hold_samples)/fs);
throw_zc = sum(abs(diff(throw_samples > 0))) / (length(throw_samples)/fs);
hold_zc = sum(abs(diff(hold_samples > 0))) / (length(hold_samples)/fs);

% Print Results
fprintf('\n==================================================\n');
fprintf('     DYNAMIC THRESHOLD & HOLD VS THROW METRICS    \n');
fprintf('==================================================\n');
fprintf('Throws Detected:             %d\n', num_throws);
fprintf('Throw Rate:                  %.1f throws/min\n', throw_rate);
fprintf('Median Burst Duration:       %.2f s\n', median_burst_dur);
fprintf('Dynamic Noise Floor (20%%):   %.3f mV\n', noise_floor);
fprintf('Dynamic Threshold (3x Floor):%.3f mV\n', dyn_threshold);
fprintf('--------------------------------------------------\n');
fprintf('Feature             HOLD       THROW     RATIO\n');
fprintf('Triceps RMS (mV)    %.3f      %.3f     %.2fx\n', hold_rms, throw_rms, throw_rms/hold_rms);
fprintf('Triceps MAV (mV)    %.3f      %.3f     %.2fx\n', hold_mav, throw_mav, throw_mav/hold_mav);
fprintf('Triceps WL (mV/s)   %.1f       %.1f      %.2fx\n', hold_wl, throw_wl, throw_wl/hold_wl);
fprintf('Triceps ZC (/s)     %.0f        %.0f       %.2fx\n', hold_zc, throw_zc, throw_zc/hold_zc);
fprintf('==================================================\n\n');