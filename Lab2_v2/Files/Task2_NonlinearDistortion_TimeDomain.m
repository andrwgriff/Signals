%% ========================================================================
%  ELECTENG 331: Signals and Systems Laboratory
%  Distortion in Nonlinear Systems
%
%  TASK 2 - Nonlinearly distorted signals (time domain)
%
%  Input:   x(t)  = A*cos(2*pi*f0*t),  A = 0.8,  f0 = 50 Hz
%  Outputs: yC(t) = min(max(x,-0.3),0.3)   hard clipping
%           yS(t) = tanh(2*x)              soft clipping
%           yP(t) = x + 1.5*x.^3           cubic polynomial distortion
%
%  All three are MEMORYLESS: the output at time t depends only on the input
%  at that same instant, y(t) = g(x(t)).  There is no filtering, no delay.
%
%  This script is self-contained: just press Run.
%  Author: <your name>            Date: <date>
% =========================================================================

clear; close all; clc;

%% ------------------------- Parameters -----------------------------------
A  = 0.8;           % input amplitude                  [-]
f0 = 50;            % fundamental frequency            [Hz]
T  = 1/f0;          % fundamental period (20 ms)       [s]
N  = 32;            % number of samples in ONE period  [-]

SHOW_EXTRAS = true; % set false for the main figure only

% ---- Plot styling -------------------------------------------------------
FSlab  = 18;        % font size for titles and axis labels
FStick = 16;        % font size for tick labels
FSleg  = 14;        % font size for legend text
LW     = 1.4;       % line width
MS     = 5;         % marker size

% Colour scheme reused in Tasks 3 and 4 so the figures match
cIn   = [0     0     0    ];    % black   - input reference
cHard = [0     0.447 0.741];    % blue    - hard clipping
cSoft = [0.850 0.325 0.098];    % orange  - soft clipping
cPoly = [0.929 0.694 0.125];    % gold    - polynomial

%% ==== Part 1: N = 32 samples of one period of the input sinusoid ========
%  Same sampling convention as Task 1: include t = 0, exclude t = T.

n = 0:N-1;                      % sample index
t = n*(T/N);                    % sample instants over 0 <= t < T
x = A*cos(2*pi*f0*t);           % the undistorted input

%% ==== Parts 2-4: apply the three memoryless nonlinearities ==============
yc = min(max(x,-0.3),0.3);      % Part 2: HARD clipping at +/- 0.3
ys = tanh(2*x);                 % Part 3: SOFT clipping (tanh)
yp = x + 1.5*x.^3;              % Part 4: cubic polynomial distortion

%% ==== Part 5: plot x, yC, yS and yP on the SAME axes ====================
%  The 32 samples are joined by straight lines, with a marker on each
%  sample so the sampling grid stays visible.
%
%  NOTE on the corners: the hard-clipped signal leaves the +0.3 rail at
%  t = 3.776 ms, but the samples sit 0.625 ms apart, so no sample lands
%  exactly on the corner and the straight-line interpolation cuts it
%  slightly.  That is a PLOTTING artefact of the 32-point grid, not a
%  property of yC(t) - the true waveform has a sharp corner there, which
%  is exactly why it generates such strong high-order harmonics in Task 3.

figure('Name','Task 2 - Nonlinear distortion of a cosine','Color','w');
hold on;
plot(t*1e3, x,  '-d', 'LineWidth', LW, 'Color', cIn,   'MarkerSize', MS, 'MarkerFaceColor','none');
plot(t*1e3, yc, '-o', 'LineWidth', LW, 'Color', cHard, 'MarkerSize', MS, 'MarkerFaceColor','none');
plot(t*1e3, ys, '-s', 'LineWidth', LW, 'Color', cSoft, 'MarkerSize', MS, 'MarkerFaceColor','none');
plot(t*1e3, yp, '-^', 'LineWidth', LW, 'Color', cPoly, 'MarkerSize', MS, 'MarkerFaceColor','none');
hold off;

title('Nonlinear Distortion of a Cosine', ...
      'FontSize', FSlab, 'FontWeight', 'bold');
xlabel('Time [ms]', 'FontSize', FSlab);
ylabel('Amplitude [unitless]', 'FontSize', FSlab);
legend({'Input (x)','Clipped (y_C)','tanh (y_S)','Cubic (y_P)'}, ...
       'FontSize', FSleg, 'Location', 'northeast');
xlim([0 T*1e3]);  ylim([-1.8 1.8]);
set(gca, 'FontSize', FStick, 'LineWidth', 1.0, ...
         'XTick', 0:2:20, 'YTick', -1.5:0.5:1.5);
grid on; box on;

%% ---- Supplementary: transfer characteristics y = g(x) ------------------
%  Not required by the lab sheet, but this is the clearest way to explain
%  WHY harmonics appear: a straight line through the origin is
%  distortionless, so any curvature or flat region creates new frequencies.
if SHOW_EXTRAS
    xs = linspace(-1.2, 1.2, 1001);
    figure('Name','Task 2 - Transfer characteristics','Color','w');
    hold on;
    plot(xs, xs,                    '--', 'LineWidth', 1.4, 'Color', [0.5 0.5 0.5]);
    plot(xs, min(max(xs,-0.3),0.3), '-',  'LineWidth', 2.0, 'Color', cHard);
    plot(xs, tanh(2*xs),            '-',  'LineWidth', 2.0, 'Color', cSoft);
    plot(xs, xs + 1.5*xs.^3,        '-',  'LineWidth', 2.0, 'Color', cPoly);
    plot([-A -A], [-2 2], 'k:', 'LineWidth', 1.0, 'HandleVisibility','off');
    plot([ A  A], [-2 2], 'k:', 'LineWidth', 1.0, 'HandleVisibility','off');
    hold off;

    title('Memoryless Transfer Characteristics y = g(x)', ...
          'FontSize', FSlab, 'FontWeight', 'bold');
    xlabel('Input, x [unitless]', 'FontSize', FSlab);
    ylabel('Output, y = g(x) [unitless]', 'FontSize', FSlab);
    legend({'Ideal linear y = x','Hard clip','Soft clip tanh(2x)','Cubic x+1.5x^3'}, ...
           'FontSize', FSleg, 'Location','northwest');
    xlim([-1.2 1.2]);  ylim([-2 2]);
    set(gca, 'FontSize', FStick, 'LineWidth', 1.0);
    grid on; box on;
end

%% ---- Numerical observations for the report -----------------------------
tCorner = acos(0.3/A)/(2*pi*f0);        % instant the hard clip leaves the rail

fprintf('=============================================================\n');
fprintf(' TASK 2 - Time-domain observations (A = %.2f, N = %d)\n', A, N);
fprintf('=============================================================\n');
fprintf(' Signal            Peak value   Peak-to-peak   Symmetry\n');
fprintf(' -----------------------------------------------------------\n');
fprintf(' x  (input)        %8.4f     %8.4f      odd\n', max(x),  max(x)-min(x));
fprintf(' yC (hard clip)    %8.4f     %8.4f      odd\n', max(yc), max(yc)-min(yc));
fprintf(' yS (soft clip)    %8.4f     %8.4f      odd\n', max(ys), max(ys)-min(ys));
fprintf(' yP (polynomial)   %8.4f     %8.4f      odd\n', max(yp), max(yp)-min(yp));
fprintf(' -----------------------------------------------------------\n');
fprintf(' Hard clip leaves the +0.3 rail at t = %.3f ms;\n', tCorner*1e3);
fprintf(' the sample spacing is %.4f ms, so no sample lands on the\n', (T/N)*1e3);
fprintf(' corner and the plotted line cuts it slightly.\n\n');
fprintf(' The tanh COMPRESSES the peaks (%.4f < %.4f) while the cubic\n', max(ys), A);
fprintf(' EXPANDS them (%.4f > %.4f). The cubic peak splits into a\n', max(yp), A);
fprintf(' fundamental of %.4f plus a third harmonic of %.4f, which is\n', ...
        A+1.125*A^3, 0.375*A^3);
fprintf(' what Task 3 will report as 2|c_1| and 2|c_3|.\n\n');
fprintf(' All three nonlinearities are ODD functions, g(-x) = -g(x).\n');
fprintf(' The output therefore has half-wave symmetry and only ODD\n');
fprintf(' harmonics (n = +/-1, +/-3, +/-5, ...) can appear.  There is\n');
fprintf(' no DC term and no even harmonics.  Confirm this in Task 3.\n');
fprintf('=============================================================\n\n');

% Save the signals so Tasks 3 and 4 can be cross-checked if desired
save('Task2_signals.mat','t','x','yc','ys','yp','A','f0','T','N');
fprintf('Signals saved to Task2_signals.mat (optional, for cross-checking).\n\n');