%% ========================================================================
%  ELECTENG 331: Signals and Systems Laboratory
%  Distortion in Nonlinear Systems
%
%  TASK 3 - Spectra of the distorted signals
%
%  Uses the Task 1 result  c_n = fftshift(fft(x))/N  to plot |c_n| vs n
%  with n = 0 in the centre, for each of the three distorted waveforms
%  generated in Task 2.  The harmonic amplitudes are then tabulated.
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

% ---- Plot styling -------------------------------------------------------
FSlab  = 16;
FStick = 14;
LW     = 1.6;
MS     = 7;

cIn   = [0     0.447 0.741];
cHard = [0.850 0.325 0.098];
cSoft = [0.466 0.674 0.188];
cPoly = [0.494 0.184 0.556];

%% ---- Regenerate the Task 2 signals (script kept self-contained) --------
n = 0:N-1;
t = n*(T/N);
x  = A*cos(2*pi*f0*t);
yc = min(max(x,-0.3),0.3);
ys = tanh(2*x);
yp = x + 1.5*x.^3;

sigs   = {x, yc, ys, yp};
names  = {'Input x(t)', 'Hard clip y_C(t)', 'Soft clip y_S(t)', 'Polynomial y_P(t)'};
tags   = {'x', 'yC', 'yS', 'yP'};
cols   = {cIn, cHard, cSoft, cPoly};
nSig   = numel(sigs);

%% ==== Part 1: compute and plot the magnitude spectra ====================
nAxis = -N/2 : N/2-1;               % correct signed harmonic indices
C     = zeros(nSig, N);             % row k holds the shifted coefficients

for k = 1:nSig
    C(k,:) = fftshift(fft(sigs{k}))/N;    % c_n, correctly scaled and ordered
end

% ---- Combined 2x2 figure, linear magnitude ------------------------------
figure('Name','Task 3 - Magnitude spectra (linear)','Color','w');
yTop = 1.05*max(abs(C(:)));

for k = 1:nSig
    subplot(2,2,k);
    stem(nAxis, abs(C(k,:)), 'filled', 'LineWidth', LW, 'MarkerSize', MS, ...
         'Color', cols{k});
    title(['Spectrum of ' names{k}], 'FontSize', FSlab, 'FontWeight', 'bold');
    xlabel('Harmonic index, n', 'FontSize', FSlab);
    ylabel('|c_n|', 'FontSize', FSlab);
    xlim([-N/2-0.5, N/2-0.5]);  ylim([0 yTop]);
    set(gca, 'FontSize', FStick, 'LineWidth', 1.0, 'XTick', -16:4:16);
    grid on; box on;
end

% ---- Combined 2x2 figure, decibel magnitude ----------------------------
%  A log scale is essential: the higher harmonics of the soft-clipped
%  signal are three or four orders of magnitude below the fundamental and
%  are completely invisible on a linear axis.
figure('Name','Task 3 - Magnitude spectra (dB)','Color','w');
floorDB = -140;                     % display floor, hides numerical noise

for k = 1:nSig
    mag_dB = 20*log10(max(abs(C(k,:)), 10^(floorDB/20)));
    subplot(2,2,k);
    stem(nAxis, mag_dB, 'filled', 'LineWidth', LW, 'MarkerSize', MS, ...
         'Color', cols{k}, 'BaseValue', floorDB);
    title(['Spectrum of ' names{k} ' (dB)'], 'FontSize', FSlab, 'FontWeight', 'bold');
    xlabel('Harmonic index, n', 'FontSize', FSlab);
    ylabel('20log_{10}|c_n|  (dB)', 'FontSize', FSlab);
    xlim([-N/2-0.5, N/2-0.5]);  ylim([floorDB 10]);
    set(gca, 'FontSize', FStick, 'LineWidth', 1.0, 'XTick', -16:4:16);
    grid on; box on;
end

% ---- One clean, full-size figure per distorted signal ------------------
%  These are the figures to paste into the report.
for k = 2:nSig
    figure('Name',['Task 3 - Spectrum of ' tags{k}],'Color','w');
    stem(nAxis, abs(C(k,:)), 'filled', 'LineWidth', LW, 'MarkerSize', MS+1, ...
         'Color', cols{k});
    title(['Task 3: Fourier Magnitude Spectrum of ' names{k}], ...
          'FontSize', FSlab, 'FontWeight', 'bold');
    xlabel('Harmonic index, n', 'FontSize', FSlab);
    ylabel('|c_n|', 'FontSize', FSlab);
    xlim([-N/2-0.5, N/2-0.5]);  ylim([0 1.05*max(abs(C(k,:)))]);
    set(gca, 'FontSize', FStick, 'LineWidth', 1.0, 'XTick', -16:4:16);
    grid on; box on;

    % Annotate the significant harmonics with their amplitudes
    sigIdx = find(abs(C(k,:)) > 0.01*max(abs(C(k,:))) & nAxis > 0);
    for ii = sigIdx
        text(nAxis(ii), abs(C(k,ii)), sprintf('  %.4f', abs(C(k,ii))), ...
             'FontSize', 12, 'VerticalAlignment','bottom');
    end
end

%% ==== Part 2: identify the harmonics and record their amplitudes ========
thresh = 1e-6;                      % ignore numerical noise below this

fprintf('==================================================================\n');
fprintf(' TASK 3 - Harmonic amplitudes  (A = %.2f, f0 = %d Hz, N = %d)\n', A, f0, N);
fprintf('==================================================================\n');

for k = 1:nSig
    fprintf('\n %s\n', names{k});
    fprintf(' ----------------------------------------------------------------\n');
    fprintf('    n     freq (Hz)     |c_n|      single-sided 2|c_n|    dBc\n');
    fprintf(' ----------------------------------------------------------------\n');
    c1mag = abs(C(k, nAxis == 1));                 % fundamental, for dBc
    for ii = 1:N
        if abs(C(k,ii)) > thresh && nAxis(ii) >= 0
            dbc = 20*log10(abs(C(k,ii))/c1mag);
            fprintf('  %3d    %7.1f     %8.5f        %8.5f        %7.2f\n', ...
                    nAxis(ii), nAxis(ii)*f0, abs(C(k,ii)), 2*abs(C(k,ii)), dbc);
        end
    end
    fprintf(' ----------------------------------------------------------------\n');
    fprintf(' (Spectrum is even-symmetric: |c_-n| = |c_n|, so only n >= 0 shown.)\n');
end

%% ==== EXPORT: harmonic magnitudes in spreadsheet form ==================
%  Produces three things:
%    (a) a tab-delimited block in the Command Window - select it, copy, and
%        paste straight into Excel; the tabs split it into columns for you
%    (b) Task3_harmonic_magnitudes.csv   (N = 32, the measured values)
%    (c) Task3_alias_free_reference.csv  (N = 4096, the true values)
%  Columns per signal: |c_n|, the single-sided amplitude 2|c_n|, and the
%  level in dB relative to that signal's own fundamental (dBc).

nMax  = 15;                 % export harmonics n = 0 ... 15
TINY  = 1e-12;              % anything smaller is numerical noise -> exactly 0
Nref  = 4096;               % resolution for the alias-free reference file

hdr = {'n','f_Hz', ...
       'x_cn','x_amp','x_dBc', ...
       'yC_cn','yC_amp','yC_dBc', ...
       'yS_cn','yS_amp','yS_dBc', ...
       'yP_cn','yP_amp','yP_dBc'};

resList  = [N, Nref];
fileList = {'Task3_harmonic_magnitudes.csv','Task3_alias_free_reference.csv'};
labList  = {sprintf('MEASURED (N = %d)',N), sprintf('ALIAS-FREE REFERENCE (N = %d)',Nref)};

for r = 1:2
    Nr = resList(r);
    tr = (0:Nr-1)*(T/Nr);
    xr = A*cos(2*pi*f0*tr);
    sr = {xr, min(max(xr,-0.3),0.3), tanh(2*xr), xr + 1.5*xr.^3};
    nr = -Nr/2 : Nr/2-1;

    % ---- assemble the numeric table --------------------------------------
    M = nan(nMax+1, numel(hdr));
    M(:,1) = (0:nMax)';                 % harmonic index
    M(:,2) = (0:nMax)'*f0;              % frequency in Hz

    for k = 1:4
        cr  = fftshift(fft(sr{k}))/Nr;
        ref = abs(cr(nr == 1));                     % that signal's fundamental
        col = 3 + 3*(k-1);                          % first column for this signal
        for ii = 0:nMax
            v = abs(cr(nr == ii));
            if v < TINY, v = 0; end
            M(ii+1, col)   = v;                     % |c_n|
            M(ii+1, col+1) = 2*v;                   % single-sided amplitude
            if v > 0
                M(ii+1, col+2) = 20*log10(v/ref);   % dBc
            else
                M(ii+1, col+2) = NaN;               % undefined -> blank cell
            end
        end
    end

    % ---- (a) tab-delimited block for copy-paste --------------------------
    fprintf('\n\n================ COPY THE BLOCK BELOW INTO EXCEL ================\n');
    fprintf('%s\n', labList{r});
    fprintf('-----------------------------------------------------------------\n');
    fprintf('%s\t', hdr{1:end-1}); fprintf('%s\n', hdr{end});
    for ii = 1:size(M,1)
        for jj = 1:size(M,2)
            if jj > 1, fprintf('\t'); end
            if isnan(M(ii,jj))
                % leave the cell empty
            elseif jj <= 2
                fprintf('%d', M(ii,jj));
            elseif mod(jj,3) == 2
                fprintf('%.2f', M(ii,jj));          % dBc column
            else
                fprintf('%.6g', M(ii,jj));
            end
        end
        fprintf('\n');
    end
    fprintf('=================================================================\n');

    % ---- (b)/(c) write the CSV file --------------------------------------
    fid = fopen(fileList{r},'w');
    if fid == -1
        warning('Could not open %s for writing.', fileList{r});
    else
        fprintf(fid,'%s,', hdr{1:end-1}); fprintf(fid,'%s\n', hdr{end});
        for ii = 1:size(M,1)
            for jj = 1:size(M,2)
                if jj > 1, fprintf(fid,','); end
                if isnan(M(ii,jj))
                    % empty cell
                elseif jj <= 2
                    fprintf(fid,'%d', M(ii,jj));
                elseif mod(jj,3) == 2
                    fprintf(fid,'%.2f', M(ii,jj));
                else
                    fprintf(fid,'%.6g', M(ii,jj));
                end
            end
            fprintf(fid,'\n');
        end
        fclose(fid);
        fprintf('Written: %s\n', fullfile(pwd, fileList{r}));
    end

    % ---- optional .xlsx, if writetable is available -----------------------
    try
        Tbl = array2table(M, 'VariableNames', hdr);
        xlsName = strrep(fileList{r}, '.csv', '.xlsx');
        writetable(Tbl, xlsName);
        fprintf('Written: %s\n', fullfile(pwd, xlsName));
    catch
        fprintf('(.xlsx export unavailable - use the .csv or the copy-paste block.)\n');
    end
end

%% ---- Analytic cross-check for the polynomial nonlinearity --------------
%  x + 1.5x^3 with x = A cos(theta).  Using cos^3 = (3cos + cos3)/4 :
%     y = [A + 1.5*(3/4)A^3] cos(theta) + [1.5*(1/4)A^3] cos(3 theta)
%  so ONLY the 1st and 3rd harmonics exist - the cubic term cannot create
%  anything above the 3rd harmonic.
a1_theory = A + 1.125*A^3;          % fundamental amplitude
a3_theory = 0.375*A^3;              % third-harmonic amplitude

fprintf('\n------------------------------------------------------------------\n');
fprintf(' Analytic check on the polynomial distortion y_P = x + 1.5x^3 :\n');
fprintf('   theory  : a1 = %.5f  -> |c_1| = %.5f\n', a1_theory, a1_theory/2);
fprintf('             a3 = %.5f  -> |c_3| = %.5f\n', a3_theory, a3_theory/2);
fprintf('   measured: |c_1| = %.5f , |c_3| = %.5f\n', ...
        abs(C(4, nAxis==1)), abs(C(4, nAxis==3)));
fprintf('------------------------------------------------------------------\n');

%% ---- Aliasing check: is N = 32 samples per period enough? --------------
%  Hard clipping and tanh generate an INFINITE series of odd harmonics.
%  With N = 32 samples per period, harmonics above n = 16 fold back
%  (alias) onto lower harmonics and corrupt the measured amplitudes.
%  Repeat the calculation with a much larger N to quantify the error.

Nbig  = 4096;
tb    = (0:Nbig-1)*(T/Nbig);
xb    = A*cos(2*pi*f0*tb);
sigsB = {xb, min(max(xb,-0.3),0.3), tanh(2*xb), xb + 1.5*xb.^3};
nAxisB = -Nbig/2 : Nbig/2-1;

fprintf('\n==================================================================\n');
fprintf(' ALIASING CHECK: N = 32 versus N = %d samples per period\n', Nbig);
fprintf('==================================================================\n');
fprintf(' Signal              max |c_n| error (|n| <= 15)   worst n\n');
fprintf(' ------------------------------------------------------------------\n');

for k = 1:nSig
    Cb = fftshift(fft(sigsB{k}))/Nbig;
    err = zeros(1,N);
    for ii = 1:N
        nn = nAxis(ii);
        if abs(nn) <= 15
            err(ii) = abs(abs(C(k,ii)) - abs(Cb(nAxisB == nn)));
        end
    end
    [maxerr, iworst] = max(err);
    fprintf(' %-18s      %10.3e             %4d\n', names{k}, maxerr, nAxis(iworst));
end
fprintf(' ------------------------------------------------------------------\n');
fprintf(' The hard-clipped signal shows the largest error: its harmonics\n');
fprintf(' decay only as 1/n^2 because of the sharp corners in the waveform,\n');
fprintf(' so significant energy still exists above n = 16 and folds back.\n');
fprintf(' The tanh output decays far faster (smooth waveform) and the cubic\n');
fprintf(' polynomial is band-limited to n = 3, so neither of them aliases.\n');
fprintf('==================================================================\n\n');

% ---- Show the true, alias-free spectra for comparison ------------------
figure('Name','Task 3 - Alias-free spectra (large N)','Color','w');
for k = 2:nSig
    Cb = fftshift(fft(sigsB{k}))/Nbig;
    keep = abs(nAxisB) <= 31;
    subplot(3,1,k-1);
    stem(nAxisB(keep), 20*log10(max(abs(Cb(keep)),1e-14)), 'filled', ...
         'LineWidth', 1.3, 'MarkerSize', 5, 'Color', cols{k}, 'BaseValue', -160);
    title(['True (Alias-Free) Spectrum of ' names{k} ', N = ' num2str(Nbig)], ...
          'FontSize', FSlab, 'FontWeight', 'bold');
    xlabel('Harmonic index, n', 'FontSize', FSlab);
    ylabel('|c_n| (dB)', 'FontSize', FSlab);
    xlim([-31.5 31.5]);  ylim([-160 10]);
    set(gca, 'FontSize', FStick, 'LineWidth', 1.0, 'XTick', -30:6:30);
    grid on; box on;
end
