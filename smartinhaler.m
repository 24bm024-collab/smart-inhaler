clc;
clear;
close all;

%% Simulation Parameters
fs = 100;                  % Sampling frequency (Hz)
T = 20;                    % Total simulation time (seconds)
t = 0:1/fs:T;              % Time vector

%% Simulate Airflow Signal (L/min)
% Create 3 inhalation events
airflow = zeros(size(t));

inhalation_times = [2 8 14];   % Start times of inhalations
duration = 2;                  % Duration of inhalation (seconds)

for k = 1:length(inhalation_times)
    idx = (t >= inhalation_times(k)) & (t <= inhalation_times(k)+duration);
    airflow(idx) = 40 * sin(pi*(t(idx)-inhalation_times(k))/duration);
end

%% Add Sensor Noise
noise = 5 * randn(size(t));
noisy_signal = airflow + noise;

%% Filter Signal (Low-pass Butterworth Filter)
fc = 5;  % Cutoff frequency (Hz)
[b,a] = butter(4, fc/(fs/2), 'low');
filtered_signal = filtfilt(b,a,noisy_signal);

%% Detect Inhalation Events (Threshold Based)
threshold = 10;  % L/min
inhalation_detected = filtered_signal > threshold;

%% Feature Extraction
inhalation_events = bwlabel(inhalation_detected);
num_events = max(inhalation_events);

fprintf('Detected Inhalation Events: %d\n\n', num_events);

for i = 1:num_events
    idx = inhalation_events == i;
    peak_flow = max(filtered_signal(idx));
    duration_event = sum(idx)/fs;
    volume = trapz(t(idx), filtered_signal(idx)) / 60; % Convert to Liters
    
    fprintf('Event %d:\n', i);
    fprintf('Peak Flow: %.2f L/min\n', peak_flow);
    fprintf('Duration: %.2f s\n', duration_event);
    fprintf('Inhaled Volume: %.2f L\n', volume);
    
    % Simple Classification Rule
    if peak_flow > 30 && duration_event > 1.5
        fprintf('Quality: GOOD Inhalation\n\n');
    else
        fprintf('Quality: POOR Inhalation\n\n');
    end
end

%% Plot Results
figure;
subplot(3,1,1);
plot(t, airflow, 'LineWidth', 1.5);
title('Original Airflow Signal');
ylabel('Flow (L/min)');
grid on;

subplot(3,1,2);
plot(t, noisy_signal);
title('Noisy Sensor Signal');
ylabel('Flow (L/min)');
grid on;

subplot(3,1,3);
plot(t, filtered_signal, 'LineWidth', 1.5);
hold on;
yline(threshold, 'r--', 'Threshold');
title('Filtered Signal & Detected Inhalation');
xlabel('Time (s)');
ylabel('Flow (L/min)');
grid on;
