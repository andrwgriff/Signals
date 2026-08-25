f0 = 50;                  % fundamental frequency [Hz]
N  = 32;                  % number of samples
T  = 1/f0;                % period [s]
t  = 0:T/N:T-T/N;         % exactly N samples, 0 <= t < T

A = 0.8;
x = A * cos(2*pi*f0*t);

yc = min(max(x, -0.3), 0.3);   % hard clipping
ys = tanh(2*x);                % soft saturation
yp = x + 1.5*x.^3;             % cubic (expansive) distortion

figure;
plot(t*1000, yc, '-o', 'LineWidth', 1.5); hold on;
plot(t*1000, ys, '-s', 'LineWidth', 1.5);
plot(t*1000, yp, '-^', 'LineWidth', 1.5);
hold off;

title('Nonlinear Distortion of a Cosine', 'FontSize', 16);
xlabel('Time [ms]', 'FontSize', 16);
ylabel('Amplitude', 'FontSize', 16);
ylim([-1.8 1.8]);
legend('Clipped (y_c)', 'tanh (y_s)', 'Cubic (y_p)', 'FontSize', 14);
grid on;
set(gca, 'FontSize', 16);



%%%%%%%%%%%%%%%%%% FFT %%%%%%%%%%%%%%%%%%%%%
Yc = fft(yc);
Ys = fft(ys);
Yp = fft(yp);

% ----- Part 1.4: Fourier coefficients via FFT -----
k = -N/2 : N/2-1;                 % centred harmonic indices: -16..15

Y      = {Yc, Ys, Yp};
titles = {'Clipped (y_c)', 'tanh (y_s)', 'Cubic (y_p)'};

figure
for i = 1:3
    subplot(2, 2, i)
    stem(k, abs(fftshift(Y{i}))/N, 'filled', 'LineWidth', 1.5)
    xlim([-6 6])
    ylim([0 1])
    grid on
    title(titles{i}, 'FontSize', 14)
    xlabel('Harmonic index n', 'FontSize', 14)
    ylabel('|c_n|', 'FontSize', 14)
    set(gca, 'FontSize', 12)
end
sgtitle('Two-Sided Magnitude Spectra (centred)', 'FontSize', 16)