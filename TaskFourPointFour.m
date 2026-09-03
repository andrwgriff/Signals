%Gibbs overshoot investigation

fs = 20000;              % sampling frequency
f0 = 50;                 % fundamental frequency
T = 1/f0;                % period
t = 0:1/fs:2*T;          % two periods
t1 = 5*10^-3;
t2 = 15*10^-3;
Nvals = [15, 101];

x = zeros(size(t));

for k = 1:numel(Nvals)
    Nmax = Nvals(k);
    N = 1:2:Nmax;        % odd harmonics only: 1, 3, 5, ...
    x = zeros(size(t));
    for n = N
        x = x + sin(2*pi*n*f0*t)/n;
    end
    x = x * 4/pi;

    subplot(1, 2, k);    % 1x2 grid
    plot(t, x, 'LineWidth', 1.2);
    xlim([t1, t2]);
    ylim([-1.5 1.5]);    % fixed y-axis so overshoot is comparable across plots
    grid on;

    title(sprintf('N = %d', Nmax), 'FontSize', 16);
    xlabel('Time [s]', 'FontSize', 16);
    ylabel('Amplitude', 'FontSize', 16);
    set(gca, 'FontSize', 16);   % tick-label (axis number) size
end

sgtitle('Gibbs Overshoot near the Discontinuity for N = 15 and N = 101', ...
        'FontSize', 18, 'FontWeight', 'bold');