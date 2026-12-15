data = readtable('Nishant_data.csv');
fs = 1000;

raw_sig = data.scaled_value_x1000_assumed_mV(data.channel == 1);
time = data.elapsed_time_s(data.channel == 1);

centered_sig = raw_sig - mean(raw_sig);

%20-450 Hz 4th-Order Butterworth Bandpass Filter
% High-pass at 20 Hz removes motion artifacts/drift
% Low-pass at 450 Hz removes high-frequency electrical noise
[b, a] = butter(4, [20 450]/(fs/2), 'bandpass');
bandpassed_sig = filtfilt(b, a, centered_sig);

figure('Name','Bandpass butterworth filter implementation');

ax1 = subplot(2,1,1);
plot(time, centered_sig, 'Color','#2980b9');
yline(0, 'r--', 'LineWidth', 1.5);
title('Step 1 Output: Centered Signal (Notice the low-frequency rolling drift)', 'FontWeight', 'bold');
ylabel('Amplitude (mV)');
grid on;

ax2 = subplot(2, 1, 2);
plot(time, bandpassed_sig, 'Color', '#27ae60');
yline(0, 'r--', 'LineWidth', 1.5);
title('Step 2 Output: Bandpass Filtered (20-450 Hz: Motion artifacts removed)', 'FontWeight', 'bold');
xlabel('Time (Seconds)');
ylabel('Amplitude (mV)');
grid on;

linkaxes([ax1, ax2], 'xy');

%The waveform is centered at 0 mV, 
% but slowly rolls up and down over tens of seconds due to skin movement and cable swaying.

%Bottom Plot (Bandpassed): Frequencies below 20 Hz are eliminated. The rolling waves disappear, locking the resting signal tightly to the red 0 mV line 
% while keeping the sharp muscle bursts intact.