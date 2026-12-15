%centering - removing the DC offset

data = readtable('Nishant_data.csv');
raw_sig = data.scaled_value_x1000_assumed_mV(data.channel == 1);
time = data.elapsed_time_s(data.channel == 1);

offset_value = mean(raw_sig);
centered_sig = raw_sig - offset_value;

fprintf('The baseline was shifted by: %.3f mV. Subtracting this to center at 0\n',offset_value);

figure('Name','Step 1: Centering the signal waveform','Position',[100, 100, 1000, 600]);

% top plot: raw data
ax1 = subplot(2,1,1);
plot(time,raw_sig,'Color',[0.6 0.6 0.6]);
yline(0, 'r--', 'LineWidth', 1.5);
title('Raw Signal','FontWeight','bold');
ylabel('Amplitude (mV)');
grid on;

%centered_data
ax2 = subplot(2, 1, 2);
plot(time, centered_sig, 'Color', '#2980b9');
yline(0, 'r--', 'LineWidth', 1.5); % Draw a red dashed line at true 0
title('Centered Signal (Shifted perfectly onto the 0-line)', 'FontWeight', 'bold');
xlabel('Time (Seconds)');
ylabel('Amplitude (mV)');
grid on;

%linking axes to zoom in and compare the waveshapes
linkaxes([ax1, ax2], 'xy');