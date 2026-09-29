%% EXERCISE 1, Question 2 - Sampling theorem
% 20 Hz sinusoid sampled at fs = 500, 50 and 25 Hz using sin(2*pi*n*f/fs).
clear; clc; close all;

% Larger text for all figures (axes, labels, titles, legends, colorbars)
set(groot, 'DefaultAxesFontSize', 16, 'DefaultTextFontSize', 16, ...
           'DefaultLegendFontSize', 14, 'DefaultColorbarFontSize', 14);

f  = 20;                 % signal frequency (Hz)
fs_list = [500 50 25];   % sampling frequencies (Hz)

% NOTE: 4 periods of a 20 Hz sinusoid = 4/20 = 0.2 s, but part (b) of the
% lab sheet says 0.1 s (= 2 periods). Change T to 0.1 if you want to match
% part (b) exactly.
T = 4/f;                 % duration to plot (s)

figure('Name', 'Ex1 Q2 - Sampling theorem', 'Position', [100 100 900 900]);
for k = 1:numel(fs_list)
    fs = fs_list(k);
    n  = 0:floor(T*fs);            % integer sample index (starts at 0)
    t  = n/fs;                     % convert samples -> seconds
    x  = sin(2*pi*n*f/fs);

    subplot(3,1,k);
    stem(t, x, 'filled', 'LineWidth', 1.5, 'MarkerSize', 7);   % samples only
    grid on;
    xlim([0 T]); ylim([-1.2 1.2]);
    xlabel('Time (s)');
    ylabel('Amplitude');
    title(sprintf('20 Hz sinusoid sampled at f_s = %d Hz (%.1f samples/period)', ...
                  fs, fs/f));
end

%% Notes for part (b)
% fs = 500 Hz : 25 samples/period -> joined samples look like a smooth 20 Hz sinusoid.
% fs =  50 Hz : 2.5 samples/period -> above Nyquist (fs/2 = 25 Hz > 20 Hz), so 20 Hz
%               is still uniquely represented, but the joined line is a jagged,
%               distorted shape (needs proper reconstruction / interpolation).
% fs =  25 Hz : fs/2 = 12.5 Hz < 20 Hz -> violates the sampling theorem. The samples
%               are identical to those of a 20 - 25 = -5 Hz (i.e. 5 Hz) sinusoid,
%               so the joined line looks like a slower 5 Hz wave: ALIASING.
fprintf('Aliased frequency at fs = 25 Hz: %d Hz\n', abs(f - round(f/25)*25));