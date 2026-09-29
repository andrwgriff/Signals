%% EXERCISE 2, Question 1 - Generate a sum of two sinusoids and save as WAV
% 1 second, fs = 16000 Hz: 400 Hz sinusoid + 0.25 * 2000 Hz sinusoid.
clear; clc; close all;

% Larger text for all figures (axes, labels, titles, legends, colorbars)
set(groot, 'DefaultAxesFontSize', 16, 'DefaultTextFontSize', 16, ...
           'DefaultLegendFontSize', 14, 'DefaultColorbarFontSize', 14);

k  = 1:16000;
fs = 16000;
wave = sin(2*400*pi*k/fs) + 0.25*sin(2*2000*pi*k/fs);

% Peak amplitude of 'wave' is at most 1.25, so 0.8*wave stays within [-1, 1]
% (no clipping when written as a 16-bit PCM file).
audiowrite("waveout.wav", 0.8*wave, fs);

fprintf('Saved waveout.wav in: %s\n', pwd);
fprintf('Peak amplitude written: %.3f (must be <= 1)\n', max(abs(0.8*wave)));

% Quick look at the first 10 ms so you can sanity-check before WaveSurfer
figure('Name', 'Ex2 Q1 - Generated waveform');
t = (k-1)/fs;
idx = t <= 0.010;
plot(t(idx), 0.8*wave(idx)); grid on;
xlabel('Time (s)'); ylabel('Amplitude');
title('waveout.wav: 400 Hz + 0.25 \times 2000 Hz (first 10 ms)');

% Optional: listen to it (if you have headphones)
% sound(0.8*wave, fs);