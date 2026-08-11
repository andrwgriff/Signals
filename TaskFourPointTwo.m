%% Task 4.2: Convergence study
% Square-wave Fourier partial sums for increasing N, plotted in a subplot grid.

fs = 20000;          % sampling frequency [Hz]
f0 = 50;             % fundamental frequency [Hz]
T  = 1/f0;           % period [s]
t  = 0:1/fs:2*T;     % two periods

Nvals = [3 5 11 21 51];   % highest odd harmonic in each partial sum

figure;
for k = 1:numel(Nvals)
    Nmax = Nvals(k);
    N = 1:2:Nmax;         % odd harmonics only: 1, 3, 5, ...

    x = zeros(size(t));
    for n = N
        x = x + sin(2*pi*n*f0*t)/n;
    end
    x = x * 4/pi;

    subplot(3, 2, k);     % 3x2 grid (5 plots + 1 empty)
    plot(t, x);
    title(sprintf('N = %d', Nmax));
    xlabel('Time [s]');
    ylabel('Amplitude');
    ylim([-1.5 1.5]);     % fixed y-axis so overshoot is comparable across plots
    grid on;
end

sgtitle('Fourier Series Partial Sums (Square Wave) — Convergence Study');