f0 = 50;                  % fundamental frequency [Hz]

% ----- Part 1.2: Generate N samples of one period -----
% x(t) = 3 + 2cos(2*pi*f0*t) + cos(2*pi*5*f0*t)
N = 32;                   % number of samples
T = 1/f0;                 % period [s]
t = 0:T/N:T-T/N;          % exactly N samples, 0 <= t < T (x(T) excluded)

x = 3 + 2*cos(2*pi*f0*t) + cos(2*pi*5*f0*t);

figure
plot(t, x, '-o', 'LineWidth', 1.5)
grid on
title('Time-Domain Signal', 'FontSize', 16)
xlabel('Time [s]', 'FontSize', 16)
ylabel('x(t)', 'FontSize', 16)
set(gca, 'FontSize', 16)

% ----- Part 1.3: Fourier coefficients via FFT -----
X = fft(x);

figure
stem((0:N-1), abs(X), 'filled', 'LineWidth', 1.5)   % /N recovers |c_n|
xlim([0 N-1])
ylim([0 100])
grid on
title('FFT of x(t)', 'FontSize', 16)
xlabel('Harmonic index n', 'FontSize', 16)
ylabel('|c_n|', 'FontSize', 16)
set(gca, 'FontSize', 16)


% ----- Part 1.4: Fourier coefficients via FFT -----
X = fft(x);
k = -N/2 : N/2-1;                 % centred harmonic indices: -16..15

figure
stem(k, abs(fftshift(X)), 'filled', 'LineWidth', 1.5)
xlim([-6 6])
ylim([0 100])
grid on
title('Two-Sided Magnitude Spectrum (centred)', 'FontSize', 16)
xlabel('Harmonic index n', 'FontSize', 16)
ylabel('|c_n|', 'FontSize', 16)
set(gca, 'FontSize', 16)