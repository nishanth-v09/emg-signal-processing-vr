data = readtable('Nishant_data.csv');
fs = 1000; % 1000 Hz sampling rate
raw_sig = data.scaled_value_x1000_assumed_mV(data.channel == 1);
time = data.elapsed_time_s(data.channel == 1);

centered_sig = raw_sig - mean(raw_sig);

[b,a] = butter(4,[20 450]/(fs/2),'bandpass');
bandpassed_sig = filtfilt(b,a,centered_sig);

%50 Hz IIR Notch Filter (Mains powerline interference removal)
f0 = 50;          % Center frequency (50 Hz powerline hum)
q = 30;           % Quality factor
w0 = f0 / (fs/2); % Normalized center frequency (relative to Nyquist)
bw = w0 / q;      % 3-dB bandwidth
[b_notch, a_notch] = iirnotch(w0, bw);
filtered_sig = filtfilt(b_notch, a_notch, bandpassed_sig);

%RMS Envelope Detection (200 ms window = 200 samples at 1000 Hz)
% Implements NLTI System: Squaring -> 200-pt Moving Average LPF -> Square Root
window_samples = round(0.200 * fs); 
rms_env = sqrt(movmean(filtered_sig.^2, window_samples));

figure('Name', 'Step 3: Complete Filtered Signal & RMS Envelope', 'Position', [100, 100, 1000, 700]);

% Top Subplot: Cleaned Filtered EMG Signal
ax1 = subplot(2, 1, 1);
plot(time, filtered_sig, 'Color', '#27ae60');
yline(0, 'k--', 'LineWidth', 1);
title('Fully Filtered Signal (Centered + Bandpassed 20-450Hz + 50Hz Notched)', 'FontWeight', 'bold');
ylabel('Amplitude (mV)');
grid on;

% Bottom Subplot: RMS Power Envelope & Activation Triggers
ax2 = subplot(2, 1, 2);
plot(time, filtered_sig, 'Color', [0.8 0.8 0.8]); % Faded raw background
hold on;
plot(time, rms_env, 'r-', 'LineWidth', 2); % Red RMS Envelope

% Suggested activation threshold line (adjust value based on plot inspection)
suggested_threshold = 0.5; % 0.5 mV default threshold
yline(suggested_threshold, 'b--', 'Throw Trigger Threshold', 'LineWidth', 1.5, 'LabelVerticalAlignment', 'bottom');

title('Step 3 Output: 200ms RMS Envelope (Smooth Muscle Force Curve)', 'FontWeight', 'bold');
xlabel('Time (Seconds)');
ylabel('Amplitude (mV)');
legend('Filtered Signal', 'RMS Envelope', 'Activation Threshold');
grid on;

linkaxes([ax1, ax2], 'x');

%(top subplot)
% cleaned bipolar signal
% The baseline rest periods are flat line segments tightly bound to 0 mV.
% High-amplitude voltage bursts represent triceps flexing during basketball
% throws.
% Bottom Subplot (RMS Envelope in Red):
