%% EXERCISE 1, Question 1 - Properties of the discrete sinusoid (stem only)
% Plots sin(0.06*pi*n), sin(2.06*pi*n), sin(4.06*pi*n), sin(-1.94*pi*n)
% using the stem function only (no continuous overlay).
clear; clc; close all;

% Larger text for all figures (axes, labels, titles, legends, colorbars)
set(groot, 'DefaultAxesFontSize', 16, 'DefaultTextFontSize', 16, ...
           'DefaultLegendFontSize', 14, 'DefaultColorbarFontSize', 14);

n = 1:100;                          % integer sample index
omega = [0.06, 2.06, 4.06, -1.94];  % frequencies in multiples of pi (rad/sample)

x = zeros(numel(omega), numel(n));  % store the discrete signals for comparison

figure('Name', 'Ex1 Q1 - Four discrete sinusoids', 'Position', [100 100 1000 700]);
for k = 1:numel(omega)
    x(k,:) = sin(omega(k)*pi*n);

    subplot(2,2,k);
    stem(n, x(k,:), 'filled', 'MarkerSize', 3);
    grid on;
    xlabel('Time (in samples)');
    ylabel('Amplitude');
    title(sprintf('sin(%.2f\\pin)', omega(k)));
end
sgtitle('Discrete sinusoids: sin(\omega n) for four values of \omega', 'FontSize', 20);

%% (a) Are the 4 plots different?  Check numerically.
fprintf('Maximum absolute difference between each signal and sin(0.06*pi*n):\n');
for k = 2:numel(omega)
    fprintf('  sin(%.2f*pi*n): %.3e\n', omega(k), max(abs(x(k,:) - x(1,:))));
end
% Differences are ~1e-14 or smaller (floating-point rounding), i.e. the
% four discrete signals are identical.

%% (b) Mathematical explanation (for your write-up)
% For integer n, sin(theta + 2*pi*m*n) = sin(theta) for any integer m.
%   2.06*pi  = 0.06*pi + 2*pi*(1)   -> sin(2.06*pi*n)   = sin(0.06*pi*n)
%   4.06*pi  = 0.06*pi + 2*pi*(2)   -> sin(4.06*pi*n)   = sin(0.06*pi*n)
%  -1.94*pi  = 0.06*pi + 2*pi*(-1)  -> sin(-1.94*pi*n)  = sin(0.06*pi*n)
% Discrete-time frequencies that differ by an integer multiple of 2*pi
% are indistinguishable (aliases of each other).