%% Task 4.3: Phase study
% Square-wave partial sum with random phase added to each harmonic.
% Sweep the 'scale' parameter to see how phase scrambling affects the waveform.

fs = 20000;          % sampling frequency [Hz]
f0 = 50;             % fundamental frequency [Hz]
T  = 1/f0;           % period [s]
t  = 0:1/fs:2*T;     % two periods

N = 1:2:15;          % odd harmonics, fixed N = 15 for this study

scales = [0 0.1 0.3 1.0];   % phase-scramble amounts to compare

figure;
for k = 1:numel(scales)
    scale = scales(k);

    phi = rand(size(N)) * 2*pi * scale;   % random phase per harmonic

    x = zeros(size(t));
    idx = 1;
    for n = N
        x = x + sin(2*pi*n*f0*t + phi(idx))/n;
        idx = idx + 1;
    end
    x = x * 4/pi;

    subplot(2, 2, k);
    plot(t, x);
    title(sprintf('scale = %.1f', scale));
    xlabel('Time [s]');
    ylabel('Amplitude');
    ylim([-1.8 1.8]);
    grid on;
end

sgtitle('Effect of Random Harmonic Phase on Square Wave (N = 15)');