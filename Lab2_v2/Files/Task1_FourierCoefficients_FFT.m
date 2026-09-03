%% ========================================================================
%  ELECTENG 331: Signals and Systems Laboratory
%  Distortion in Nonlinear Systems
%
%  TASK 1 - Numerically computing Fourier coefficients with the FFT
%
%  Test signal:  x(t) = 3 + 2*cos(2*pi*f0*t) + cos(2*pi*5*f0*t),  f0 = 50 Hz
%
%  This script is self-contained: just press Run.
%  Author: <your name>            Date: <date>
% =========================================================================

clear; close all; clc;

%% ------------------------- Parameters -----------------------------------
f0 = 50;            % fundamental frequency            [Hz]
T  = 1/f0;          % fundamental period (20 ms)       [s]
N  = 32;            % number of samples in ONE period  [-]

% ---- Plot styling (used consistently in every figure) -------------------
FSlab  = 18;        % font size for titles and axis labels
FStick = 18;        % font size for tick labels
LW     = 1.6;       % line width
MS     = 7;         % marker size

%% ==== Part 1: Analytic Fourier magnitude spectrum |c_n| vs n ============
%  Using Euler's identity, cos(a) = ( e^{ja} + e^{-ja} ) / 2 :
%
%     x(t) = 3
%          + 1.0*e^{ j2*pi*f0*t} + 1.0*e^{-j2*pi*f0*t}
%          + 0.5*e^{ j2*pi*5*f0*t} + 0.5*e^{-j2*pi*5*f0*t}
%
%  Therefore:  c_0 = 3,  c_{+/-1} = 1,  c_{+/-5} = 0.5, all other c_n = 0.
%  NOTE: a cosine of amplitude A splits into TWO coefficients of size A/2.

nTheory = -N/2 : N/2-1;                       % harmonic index n
cTheory = zeros(size(nTheory));               % all coefficients zero ...
cTheory(nTheory == 0)      = 3;               % ... except DC,
cTheory(abs(nTheory) == 1) = 1;               % ... the fundamental,
cTheory(abs(nTheory) == 5) = 0.5;             % ... and the 5th harmonic.

figure('Name','Task 1 - Analytic spectrum','Color','w');
stem(nTheory, abs(cTheory), 'filled', 'LineWidth', LW, 'MarkerSize', MS);
title('Task 1: Analytic Fourier Magnitude Spectrum of x(t)', ...
      'FontSize', FSlab, 'FontWeight', 'bold');
xlabel('Harmonic index, n', 'FontSize', FSlab);
ylabel('|c_n|', 'FontSize', FSlab);
xlim([-N/2-0.5, N/2-0.5]);  ylim([0 3.4]);
set(gca, 'FontSize', FStick, 'LineWidth', 1.0, 'XTick', -16:4:16);
grid on; box on;

%% ==== Part 2: Generate N = 32 samples of ONE period =====================
%  IMPORTANT: the sample interval is 0 <= t < T.  We include t = 0 but we
%  must EXCLUDE t = T, because x(T) = x(0) already belongs to the next
%  period.  Including both would give a duplicated sample and would corrupt
%  the FFT.  Hence t = n*(T/N) for n = 0,1,...,N-1  (equivalently, use
%  linspace(0,T,N+1) and then discard the last point).

n = 0:N-1;                  % sample index
t = n*(T/N);                % sample instants: t = 0, T/N, ..., (N-1)T/N
Ts = T/N;                   % sampling interval  (625 us)
fs = 1/Ts;                  % sampling rate      (1600 Hz)

x = 3 + 2*cos(2*pi*f0*t) + cos(2*pi*5*f0*t);    % the sampled signal

figure('Name','Task 1 - Time samples','Color','w');
plot(t*1e3, x, '-', 'LineWidth', LW, 'Color', [0 0.447 0.741]); hold on;
plot(t*1e3, x, 'o', 'MarkerSize', MS, 'MarkerFaceColor', [0 0.447 0.741], ...
     'MarkerEdgeColor', 'k');
hold off;
title('Task 1: One Period of x(t) Sampled at N = 32 Points', ...
      'FontSize', FSlab, 'FontWeight', 'bold');
xlabel('Time, t (ms)', 'FontSize', FSlab);
ylabel('Amplitude, x(t)', 'FontSize', FSlab);
xlim([0 T*1e3]);
legend({'Linear interpolation','Samples x[n]'}, 'FontSize', FStick, ...
       'Location', 'best');
set(gca, 'FontSize', FStick, 'LineWidth', 1.0);
grid on; box on;

%% ==== Part 3: Compute the FFT and plot the RAW magnitude spectrum =======
X = fft(x);                 % X(k), k = 1..N in MATLAB  <->  k = 0..N-1 in maths

figure('Name','Task 1 - Raw FFT magnitude','Color','w');
stem((0:N-1), abs(X), 'filled', 'LineWidth', LW, 'MarkerSize', MS);
title('Task 1: Raw FFT Output |X[k]| (Unscaled, Unshifted)', ...
      'FontSize', FSlab, 'FontWeight', 'bold');
xlabel('FFT bin index, k', 'FontSize', FSlab);
ylabel('|X[k]|', 'FontSize', FSlab);
xlim([-0.5 N-0.5]);
set(gca, 'FontSize', FStick, 'LineWidth', 1.0, 'XTick', 0:4:N);
grid on; box on;

%  Observation: peaks appear at k = 0, 1, 5, 27 and 31.  Since 27 = 32-5 and
%  31 = 32-1, the upper half of the FFT holds the NEGATIVE harmonics.

%% ==== Part 4: Relate X[k] to the Fourier coefficients c_n ===============
%  The DFT is  X[k] = sum_{n=0}^{N-1} x[n] e^{-j2*pi*k*n/N}
%  which is simply the Fourier-series integral approximated by a rectangular
%  sum, without the 1/T normalisation.  Hence
%
%                       c_n = X[n] / N
%
%  with the index wrap-around  c_{-n} = X[N-n]/N  (MATLAB: X(N-n+1)/N).

cFFT = X/N;                                  % <-- THE KEY RELATIONSHIP

% ---- MATLAB expressions confirming the idea ----------------------------
c0    = cFFT(1);            % n =  0   -> MATLAB index 1
c1    = cFFT(2);            % n = +1   -> MATLAB index 2
c5    = cFFT(6);            % n = +5   -> MATLAB index 6
cm1   = cFFT(N-1+1);        % n = -1   -> MATLAB index N
cm5   = cFFT(N-5+1);        % n = -5   -> MATLAB index N-4

fprintf('=============================================================\n');
fprintf(' TASK 1 - Fourier coefficients extracted from the FFT\n');
fprintf('=============================================================\n');
fprintf('   n      c_n (from FFT)        |c_n|     expected |c_n|\n');
fprintf(' ------------------------------------------------------------\n');
fprintf('   0   %8.4f %+8.4fj   %8.4f      %8.4f\n', real(c0), imag(c0), abs(c0), 3.0);
fprintf('  +1   %8.4f %+8.4fj   %8.4f      %8.4f\n', real(c1), imag(c1), abs(c1), 1.0);
fprintf('  -1   %8.4f %+8.4fj   %8.4f      %8.4f\n', real(cm1),imag(cm1),abs(cm1),1.0);
fprintf('  +5   %8.4f %+8.4fj   %8.4f      %8.4f\n', real(c5), imag(c5), abs(c5), 0.5);
fprintf('  -5   %8.4f %+8.4fj   %8.4f      %8.4f\n', real(cm5),imag(cm5),abs(cm5),0.5);
fprintf(' ------------------------------------------------------------\n');

% ---- Quantitative confirmation against the analytic answer -------------
cMeasShift = fftshift(cFFT);                 % ordered as n = -N/2 ... N/2-1
maxErr = max(abs(cMeasShift - cTheory));
fprintf(' Max |c_n(FFT) - c_n(theory)| over all n : %.3e\n', maxErr);
if maxErr < 1e-12
    fprintf(' ==> CONFIRMED:  c_n = fft(x)/N  (to machine precision).\n');
end

% ---- Second confirmation: rebuild x(t) from the coefficients ------------
xRebuilt = zeros(1,N);
for k = 1:N
    nk = nTheory(k);                                   % signed harmonic index
    xRebuilt = xRebuilt + cMeasShift(k)*exp(1j*2*pi*nk*f0*t);
end
fprintf(' Max reconstruction error |x - sum(c_n e^{j2*pi*n*f0*t})| : %.3e\n', ...
        max(abs(x - xRebuilt)));
fprintf('=============================================================\n\n');

%% ==== Part 5: What does fftshift() do? ==================================
%  fftshift() rotates the vector so that the k = 0 (DC) bin moves from the
%  FIRST element to the CENTRE.  The bins k = N/2 ... N-1, which really
%  represent the negative harmonics n = -N/2 ... -1, are moved to the left
%  of DC.  The result is the familiar two-sided spectrum.
%
%  (The lab sheet prints "abs(fftshift(x))" - that is a typo: fftshift must
%   be applied to the TRANSFORM X, not to the time samples x.)

%  The figure below shows the raw transform and the finished spectrum.
%  The two corrections are INDEPENDENT and fix different axes:
%     fftshift    -> fixes the HORIZONTAL axis (bin order)
%     divide by N -> fixes the VERTICAL axis (amplitude)

nAxis = -N/2 : N/2-1;           % correct signed harmonic indices for even N

figure('Name','Task 1 - Raw FFT to Fourier coefficients','Color','w');

% ---- Top: raw fft output, unshifted and unscaled -----------------------
subplot(2,1,1);
stem((0:N-1), abs(X), 'filled', 'LineWidth', LW, 'MarkerSize', MS, ...
     'Color', [0 0.447 0.741]);
title('Raw FFT Output |X[k]| - Unshifted, Unscaled', ...
      'FontSize', FSlab, 'FontWeight', 'bold');
xlabel('FFT bin index, k', 'FontSize', FSlab);
ylabel('|X[k]|', 'FontSize', FSlab);
xlim([-0.5 N-0.5]);  ylim([0 1.15*max(abs(X))]);
set(gca, 'FontSize', FStick, 'LineWidth', 1.0, 'XTick', 0:4:N);
grid on; box on;
text(0.5,  abs(X(1)),  '  k=0 (DC), height N\times3',    'FontSize', 16, 'VerticalAlignment','top');

% ---- Bottom: after fftshift AND dividing by N --------------------------
subplot(2,1,2);
stem(nAxis, abs(fftshift(X))/N, 'filled', 'LineWidth', LW, 'MarkerSize', MS, ...
     'Color', [0.850 0.325 0.098]);
title('After fftshift and Scaling by 1/N - the Fourier Coefficients |c_n|', ...
      'FontSize', FSlab, 'FontWeight', 'bold');
xlabel('Harmonic index, n', 'FontSize', FSlab);
ylabel('|c_n|', 'FontSize', FSlab);
xlim([-N/2-0.5, N/2-0.5]);  ylim([0 3.4]);
set(gca, 'FontSize', FStick, 'LineWidth', 1.0, 'XTick', -16:4:16);
grid on; box on;
text(0,  3.0, '  c_0 = 3',   'FontSize', 16, 'VerticalAlignment','top');
text(1,  1.0, '  c_1 = 1',   'FontSize', 16, 'VerticalAlignment','bottom');
text(5,  0.5, '  c_5 = 0.5', 'FontSize', 16, 'VerticalAlignment','bottom');

%% ==== Part 6: Correct the stem() call so the indices are right ==========
%  For even N the shifted spectrum spans n = -N/2, ..., -1, 0, 1, ..., N/2-1.
%  So build that index vector explicitly and use it as the x-data.

%  nAxis = -N/2 : N/2-1  was defined above; reused here.
cn    = fftshift(fft(x))/N;            % correctly ordered, correctly scaled

figure('Name','Task 1 - Correct two-sided spectrum','Color','w');
stem(nAxis, abs(cn), 'filled', 'LineWidth', LW, 'MarkerSize', MS, ...
     'Color', [0.85 0.325 0.098]);
title('Task 1: Measured Fourier Magnitude Spectrum |c_n| (Correct Indexing)', ...
      'FontSize', FSlab, 'FontWeight', 'bold');
xlabel('Harmonic index, n', 'FontSize', FSlab);
ylabel('|c_n|', 'FontSize', FSlab);
xlim([-N/2-0.5, N/2-0.5]);  ylim([0 3.4]);
set(gca, 'FontSize', FStick, 'LineWidth', 1.0, 'XTick', -16:4:16);
grid on; box on;

% Optional: the same plot against real frequency in Hz (n*f0)
figure('Name','Task 1 - Spectrum vs frequency','Color','w');
stem(nAxis*f0, abs(cn), 'filled', 'LineWidth', LW, 'MarkerSize', MS, ...
     'Color', [0.466 0.674 0.188]);
title('Task 1: Magnitude Spectrum Plotted Against Frequency', ...
      'FontSize', FSlab, 'FontWeight', 'bold');
xlabel('Frequency, n f_0 (Hz)', 'FontSize', FSlab);
ylabel('|c_n|', 'FontSize', FSlab);
xlim([-fs/2 fs/2]);  ylim([0 3.4]);
set(gca, 'FontSize', FStick, 'LineWidth', 1.0);
grid on; box on;

%% ------------------------- Summary for the report -----------------------
fprintf('ADVICE FOR USING THE FFT TO ESTIMATE FOURIER COEFFICIENTS:\n');
fprintf('  1. Sample EXACTLY one period, excluding the end point t = T.\n');
fprintf('  2. Divide the FFT output by N:   c_n = fft(x)/N.\n');
fprintf('  3. Use fftshift() to move DC to the centre of the vector.\n');
fprintf('  4. Plot against n = -N/2 : N/2-1, not 0 : N-1.\n');
fprintf('  5. A cosine of amplitude A appears as TWO lines of height A/2.\n');
fprintf('  6. N must exceed twice the highest harmonic number present,\n');
fprintf('     otherwise higher harmonics alias back into the spectrum.\n\n');
