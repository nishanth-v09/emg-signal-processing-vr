% 1. Load Raw Data & Compute MATLAB Baseline Pipeline
raw_data = readtable('Nishant_data.csv');
fs = 1000;

% Isolate Channel 1 Raw Signal
raw_sig = raw_data.scaled_value_x1000_assumed_mV(raw_data.channel == 1);
time = raw_data.elapsed_time_s(raw_data.channel == 1);

% MATLAB Processing
centered_matlab = raw_sig - mean(raw_sig);
[b_bp, a_bp] = butter(4, [20 450]/(fs/2), 'bandpass');
bandpassed_matlab = filtfilt(b_bp, a_bp, centered_matlab);

% 50 Hz Notch (Using transfer function logic)
f0 = 50; Q = 30;
w0 = 2 * pi * f0 / fs; bw = w0 / Q;
beta = tan(bw / 2); gain = 1 / (1 + beta);
b_notch = gain * [1, -2*cos(w0), 1];
a_notch = [1, -2*gain*cos(w0), (2*gain - 1)];
filtered_matlab = filtfilt(b_notch, a_notch, bandpassed_matlab);

% 2. Load Python Exported Processed Data
py_data = readtable('Nishant_data_processed_export.csv', 'VariableNamingRule', 'preserve');

% Isolate Channel 1 using the channel column from the original raw data
py_ch1 = py_data(raw_data.channel == 1, :);

% Pull the specific columns using their true, full names
filtered_python = py_ch1.filtered_signal_mV;
rms_python = py_ch1.batch_rms_scaled_units;

% 3. Calculate Error Statistics
signal_diff = max(abs(filtered_matlab - filtered_python));
fprintf('Maximum absolute difference between MATLAB & Python filtered signal: %.6e mV\n', signal_diff);

% 4. Visualization & Cross-Validation Overlay
figure('Name', 'Cross-Validation: MATLAB vs Python Processing', 'Position', [100, 100, 1000, 700]);

% Top Subplot: Cleaned Signals Overlay
subplot(2, 1, 1);
plot(time, filtered_matlab, 'b-', 'LineWidth', 1.5, 'DisplayName', 'MATLAB Pipeline');
hold on;
plot(time, filtered_python, 'r--', 'LineWidth', 1.0, 'DisplayName', 'Python Export');
title('Filtered Signal Cross-Validation (20-450Hz BP + 50Hz Notch)', 'FontWeight', 'bold');
ylabel('Amplitude (mV)');
legend;
grid on;

% Bottom Subplot: Python Trailing RMS & Trigger Verification
subplot(2, 1, 2);
plot(time, rms_python, 'Color', '#8e44ad', 'LineWidth', 1.5, 'DisplayName', 'Python 150ms Trailing RMS');
hold on;
yline(0.5, 'k--', 'Throw Trigger Threshold (0.5 mV)', 'LineWidth', 1.2);
title('Python Real-Time RMS Envelope & Trigger Verification', 'FontWeight', 'bold');
xlabel('Time (Seconds)');
ylabel('Amplitude (mV)');
legend;
grid on;