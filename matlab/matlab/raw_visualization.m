data = readtable('Nishant_data.csv');

figure('Name','Raw EMG data','Position',[100, 100, 1000, 600]);

subplot(2,1,1);
plot(data.elapsed_time_s(data.channel == 1),data.scaled_value_x1000_assumed_mV(data.channel == 1), 'Color', [0.3 0.3 0.3]);

title('Channel 1 - Raw unfiltered signal','FontWeight','bold');
xlabel('Time (seconds)');
ylabel('Amplitude (mV)');
grid on;

subplot(2,1,2);
plot(data.elapsed_time_s(data.channel == 2), data.scaled_value_x1000_assumed_mV(data.channel == 2), 'Color', [0.3 0.3 0.3]);
title('Channel 2 - Raw Unfiltered Signal', 'FontWeight', 'bold');
xlabel('Time (Seconds)');
ylabel('Amplitude (mV)');
grid on;
