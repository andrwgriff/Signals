%% ========================================================================
%  ELECTENG 331: Signals and Systems Laboratory
%  Distortion in Nonlinear Systems
%
%  TASK 4 - Total harmonic distortion (THD)
%
%                     sqrt( sum_{n != -1,+1} |d_n|^2 )
%      THD%  =  ----------------------------------------  x 100
%                       sqrt( |d_1|^2 + |d_-1|^2 )
%
%  i.e. the square root of the ratio of the power that has LEAKED into the
%  wrong frequency components to the power remaining at the fundamental.
%
%  This script is self-contained: just press Run.
%  Author: <your name>            Date: <date>
% =========================================================================

clear; close all; clc;

%% ------------------------- Parameters -----------------------------------
A  = 0.8;           % input amplitude                  [-]
f0 = 50;            % fundamental frequency            [Hz]
T  = 1/f0;          % fundamental period (20 ms)       [s]
N  = 32;            % samples per period, as used in Tasks 2 and 3
Nbig = 4096;        % high-resolution reference (alias free)

% ---- Plot styling -------------------------------------------------------
FSlab  = 16;
FStick = 14;
LW     = 1.6;
MS     = 7;

cHard = [0.850 0.325 0.098];
cSoft = [0.466 0.674 0.188];
cPoly = [0.494 0.184 0.556];
cols  = {cHard, cSoft, cPoly};

%% ---- Regenerate the Task 2 signals at both resolutions -----------------
t   = (0:N-1)*(T/N);
x   = A*cos(2*pi*f0*t);
sig32 = { min(max(x,-0.3),0.3), tanh(2*x), x + 1.5*x.^3 };

tb  = (0:Nbig-1)*(T/Nbig);
xb  = A*cos(2*pi*f0*tb);
sigBig = { min(max(xb,-0.3),0.3), tanh(2*xb), xb + 1.5*xb.^3 };

names = {'Hard clip  y_C = min(max(x,-0.3),0.3)', ...
         'Soft clip  y_S = tanh(2x)', ...
         'Polynomial y_P = x + 1.5x^3'};
short = {'Hard clip','Soft clip','Polynomial'};
nSig  = 3;

%% ==== Estimate the THD from the Task 3 spectra (N = 32) =================
nAxis   = -N/2 : N/2-1;
THD32   = zeros(1,nSig);
THDbig  = zeros(1,nSig);
D       = zeros(nSig, N);           % store the coefficients for plotting

for k = 1:nSig
    % ---- N = 32, exactly the spectrum plotted in Task 3 -----------------
    d = fftshift(fft(sig32{k}))/N;              % d_n coefficients
    D(k,:) = d;

    isFund   = (nAxis == 1) | (nAxis == -1);    % the "wanted" components
    Pfund    = sum(abs(d(isFund)).^2);          % |d_1|^2 + |d_-1|^2
    Pdistort = sum(abs(d(~isFund)).^2);         % everything else (incl. DC)
    THD32(k) = 100*sqrt(Pdistort)/sqrt(Pfund);

    % ---- High-resolution reference, free of aliasing --------------------
    nAxisB    = -Nbig/2 : Nbig/2-1;
    db        = fftshift(fft(sigBig{k}))/Nbig;
    isFundB   = (nAxisB == 1) | (nAxisB == -1);
    THDbig(k) = 100*sqrt(sum(abs(db(~isFundB)).^2))/sqrt(sum(abs(db(isFundB)).^2));
end

%% ---- Analytic check for the cubic polynomial ---------------------------
%  y_P = x + 1.5x^3 with x = A cos(theta) gives EXACTLY two harmonics:
%     a1 = A + (9/8)A^3 ,  a3 = (3/8)A^3
%  and, because THD is a ratio of amplitudes, THD = a3/a1.
a1 = A + 1.125*A^3;
a3 = 0.375*A^3;
THD_poly_exact = 100*a3/a1;

%% ---- Results table -----------------------------------------------------
fprintf('==========================================================================\n');
fprintf(' TASK 4 - Total harmonic distortion   (A = %.2f, f0 = %d Hz)\n', A, f0);
fprintf('==========================================================================\n');
fprintf(' Nonlinearity                       THD%% (N=32)   THD%% (N=%d)  error\n', Nbig);
fprintf(' --------------------------------------------------------------------------\n');
for k = 1:nSig
    fprintf(' %-32s  %8.3f      %8.3f     %+6.3f\n', ...
            short{k}, THD32(k), THDbig(k), THD32(k)-THDbig(k));
end
fprintf(' --------------------------------------------------------------------------\n');
fprintf(' Analytic THD for y_P = x + 1.5x^3 : %.3f %%  (a3/a1 = %.5f/%.5f)\n', ...
        THD_poly_exact, a3, a1);
fprintf('==========================================================================\n\n');

%% ---- Where does the distortion power actually sit? ---------------------
fprintf('==========================================================================\n');
fprintf(' Harmonic power budget (N = 32) - fraction of the DISTORTION power\n');
fprintf('==========================================================================\n');
for k = 1:nSig
    d      = D(k,:);
    isFund = (nAxis == 1) | (nAxis == -1);
    Pd     = sum(abs(d(~isFund)).^2);
    fprintf('\n %s\n', short{k});
    fprintf(' ----------------------------------------------------------------------\n');
    fprintf('    n      |d_n|      2|d_n|      dBc      %% of distortion power\n');
    fprintf(' ----------------------------------------------------------------------\n');
    d1 = abs(d(nAxis == 1));
    for ii = 1:N
        if nAxis(ii) >= 0 && abs(d(ii)) > 1e-6
            share = 0;
            if nAxis(ii) == 0
                share = 100*abs(d(ii))^2/Pd;        % DC has no -n partner
            elseif nAxis(ii) ~= 1
                share = 100*2*abs(d(ii))^2/Pd;      % x2 for the -n partner
            end
            fprintf('  %3d   %9.5f  %9.5f  %8.2f        %8.3f\n', ...
                    nAxis(ii), abs(d(ii)), 2*abs(d(ii)), ...
                    20*log10(abs(d(ii))/d1), share);
        end
    end
    fprintf(' ----------------------------------------------------------------------\n');
end
fprintf('\n');

%% ==== EXPORT: worked THD calculation for the appendix ===================
%  Writes Task4_THD_calculation.csv - open it directly in Excel.
%  For each signal it lays out every d_n coefficient, flags which ones are
%  the wanted fundamental, then works through the THD formula one step at a
%  time.  The last column gives the equivalent Excel formula with the real
%  cell references, so a marker can re-derive every number in the sheet.
%
%  Layout of the per-harmonic block:  A=n  B=Re(d_n)  C=Im(d_n)
%                                     D=|d_n|  E=|d_n|^2  F=role
%  Layout of the step block:          A=Step  B=Description  C=Value
%                                     D=Excel formula
%  Note the step block's column C (Value) and the harmonic block's column E
%  are what the formulas reference.

ECHO_TO_CONSOLE = true;         % also print a tab-delimited copy-paste block

csvName = 'Task4_THD_calculation.csv';
fid = fopen(csvName,'w');
if fid == -1
    warning('Could not open %s for writing.', csvName);
else
    rw = 0;     % running CSV row number - keeps the cell references honest

    fprintf(fid,'TOTAL HARMONIC DISTORTION - WORKED CALCULATION\n');           rw=rw+1;
    fprintf(fid,'Input: x(t) = %g cos(2 pi %g t)   A = %g   f0 = %g Hz   N = %d\n', ...
                A, f0, A, f0, N);                                              rw=rw+1;
    fprintf(fid,'Coefficients from d_n = fftshift(fft(y))/N\n');               rw=rw+1;
    fprintf(fid,'THD = sqrt( sum of |d_n|^2 for n not equal to +/-1 ) / sqrt( |d_1|^2 + |d_-1|^2 )\n'); rw=rw+1;

    for k = 1:nSig
        d = fftshift(fft(sig32{k}))/N;
        Ptot = sum(abs(d).^2);
        Pfun = abs(d(nAxis==1))^2 + abs(d(nAxis==-1))^2;
        Pdis = Ptot - Pfun;

        fprintf(fid,'\n');                                                     rw=rw+1;
        fprintf(fid,'SIGNAL: %s\n', short{k});                                 rw=rw+1;
        fprintf(fid,'n,Re(d_n),Im(d_n),|d_n|,|d_n|^2,role\n');                 rw=rw+1;

        dataStart = rw + 1;
        rowM1 = 0; rowP1 = 0;
        for ii = 1:N
            re = real(d(ii));  im = imag(d(ii));
            if abs(re) < 1e-15, re = 0; end
            if abs(im) < 1e-15, im = 0; end
            if nAxis(ii) == 1 || nAxis(ii) == -1
                role = 'fundamental';
            else
                role = 'distortion';
            end
            fprintf(fid,'%d,%.10g,%.10g,%.10g,%.12g,%s\n', ...
                    nAxis(ii), re, im, abs(d(ii)), abs(d(ii))^2, role);
            rw = rw + 1;
            if nAxis(ii) == -1, rowM1 = rw; end
            if nAxis(ii) ==  1, rowP1 = rw; end
        end
        dataEnd = rw;

        fprintf(fid,'\n');                                                     rw=rw+1;
        fprintf(fid,'Step,Description,Value,Excel formula\n');                  rw=rw+1;

        s1 = rw+1;
        fprintf(fid,'1,Total power = sum of all |d_n|^2,%.12g,SUM(E%d:E%d)\n', ...
                Ptot, dataStart, dataEnd);                                      rw=rw+1;
        s2 = rw+1;
        fprintf(fid,'2,Fundamental power = |d_-1|^2 + |d_+1|^2,%.12g,E%d+E%d\n', ...
                Pfun, rowM1, rowP1);                                            rw=rw+1;
        s3 = rw+1;
        fprintf(fid,'3,Distortion power = total minus fundamental,%.12g,C%d-C%d\n', ...
                Pdis, s1, s2);                                                  rw=rw+1;
        s4 = rw+1;
        fprintf(fid,'4,Numerator = sqrt(distortion power),%.12g,SQRT(C%d)\n', ...
                sqrt(Pdis), s3);                                                rw=rw+1;
        s5 = rw+1;
        fprintf(fid,'5,Denominator = sqrt(fundamental power),%.12g,SQRT(C%d)\n', ...
                sqrt(Pfun), s2);                                                rw=rw+1;
        s6 = rw+1;
        fprintf(fid,'6,THD as a ratio,%.12g,C%d/C%d\n', ...
                sqrt(Pdis)/sqrt(Pfun), s4, s5);                                 rw=rw+1;
        fprintf(fid,'7,THD as a percentage,%.6f,C%d*100\n', ...
                100*sqrt(Pdis)/sqrt(Pfun), s6);                                 rw=rw+1;
        fprintf(fid,'Check,Parseval: mean(y^2) should equal step 1,%.12g,\n', ...
                mean(sig32{k}.^2));                                             rw=rw+1;
    end

    fclose(fid);
    fprintf('\nWritten: %s\n', fullfile(pwd, csvName));
    fprintf('Open it directly in Excel - it is already laid out for the appendix.\n');
end

% ---- optional tab-delimited echo for copy-paste -------------------------
if ECHO_TO_CONSOLE
    fprintf('\n\n=========== COPY THE BLOCK BELOW INTO EXCEL ===========\n');
    for k = 1:nSig
        d = fftshift(fft(sig32{k}))/N;
        Ptot = sum(abs(d).^2);
        Pfun = abs(d(nAxis==1))^2 + abs(d(nAxis==-1))^2;
        Pdis = Ptot - Pfun;
        fprintf('\nSIGNAL: %s\n', short{k});
        fprintf('n\tRe(d_n)\tIm(d_n)\t|d_n|\t|d_n|^2\trole\n');
        for ii = 1:N
            re = real(d(ii));  im = imag(d(ii));
            if abs(re) < 1e-15, re = 0; end
            if abs(im) < 1e-15, im = 0; end
            if nAxis(ii) == 1 || nAxis(ii) == -1
                role = 'fundamental';
            else
                role = 'distortion';
            end
            fprintf('%d\t%.10g\t%.10g\t%.10g\t%.12g\t%s\n', ...
                    nAxis(ii), re, im, abs(d(ii)), abs(d(ii))^2, role);
        end
        fprintf('Step\tDescription\tValue\n');
        fprintf('1\tTotal power\t%.12g\n', Ptot);
        fprintf('2\tFundamental power\t%.12g\n', Pfun);
        fprintf('3\tDistortion power\t%.12g\n', Pdis);
        fprintf('4\tsqrt(distortion)\t%.12g\n', sqrt(Pdis));
        fprintf('5\tsqrt(fundamental)\t%.12g\n', sqrt(Pfun));
        fprintf('6\tTHD ratio\t%.12g\n', sqrt(Pdis)/sqrt(Pfun));
        fprintf('7\tTHD percent\t%.6f\n', 100*sqrt(Pdis)/sqrt(Pfun));
    end
    fprintf('======================================================\n');
end

%% ==== Figure 1: bar chart comparing the three THD values ================
figure('Name','Task 4 - THD comparison','Color','w');
b = bar(THD32, 0.55, 'FaceColor','flat', 'EdgeColor','k', 'LineWidth',1.2);
for k = 1:nSig
    b.CData(k,:) = cols{k};
end
hold on;
for k = 1:nSig
    text(k, THD32(k), sprintf('%.2f%%', THD32(k)), ...
         'HorizontalAlignment','center', 'VerticalAlignment','bottom', ...
         'FontSize', FStick, 'FontWeight','bold');
end
hold off;
title('Task 4: Total Harmonic Distortion of Each Nonlinearity', ...
      'FontSize', FSlab, 'FontWeight', 'bold');
xlabel('Nonlinear system', 'FontSize', FSlab);
ylabel('THD (%)', 'FontSize', FSlab);
set(gca, 'FontSize', FStick, 'LineWidth', 1.0, ...
         'XTickLabel', {'Hard clip','Soft clip (tanh)','Polynomial'});
ylim([0 1.25*max(THD32)]);
grid on; box on;

%% ==== Figure 2: spectra annotated with the THD =========================
figure('Name','Task 4 - Spectra with THD annotated','Color','w');
for k = 1:nSig
    subplot(3,1,k);
    stem(nAxis, abs(D(k,:)), 'filled', 'LineWidth', LW, 'MarkerSize', MS, ...
         'Color', cols{k});
    title([names{k} ' :  THD = ' sprintf('%.2f', THD32(k)) '%'], ...
          'FontSize', FSlab, 'FontWeight', 'bold');
    xlabel('Harmonic index, n', 'FontSize', FSlab);
    ylabel('|d_n|', 'FontSize', FSlab);
    xlim([-N/2-0.5, N/2-0.5]);  ylim([0 1.15*max(abs(D(k,:)))]);
    set(gca, 'FontSize', FStick, 'LineWidth', 1.0, 'XTick', -16:4:16);
    grid on; box on;
end

%% ==== Figure 3: how THD grows with drive level =========================
%  Very useful for the report discussion: it shows that a memoryless
%  nonlinearity is essentially distortionless for small signals and only
%  becomes "harsh" once the input is driven into the curved or flat part
%  of its transfer characteristic.
Alevels = linspace(0.02, 2.0, 120);
THDsweep = zeros(nSig, numel(Alevels));
nAxisB   = -Nbig/2 : Nbig/2-1;
isFundB  = (nAxisB == 1) | (nAxisB == -1);

for m = 1:numel(Alevels)
    xa = Alevels(m)*cos(2*pi*f0*tb);
    ys_sweep = { min(max(xa,-0.3),0.3), tanh(2*xa), xa + 1.5*xa.^3 };
    for k = 1:nSig
        dd = fftshift(fft(ys_sweep{k}))/Nbig;
        THDsweep(k,m) = 100*sqrt(sum(abs(dd(~isFundB)).^2)) / ...
                            sqrt(sum(abs(dd(isFundB)).^2));
    end
end

figure('Name','Task 4 - THD versus drive level','Color','w');
hold on;
for k = 1:nSig
    plot(Alevels, THDsweep(k,:), '-', 'LineWidth', 2.0, 'Color', cols{k});
end
plot([A A], [0 100], 'k--', 'LineWidth', 1.2, 'HandleVisibility','off');
text(A, 95, '  A = 0.8 (this lab)', 'FontSize', FStick, 'VerticalAlignment','top');
hold off;
title('Task 4: THD as a Function of Input Amplitude A', ...
      'FontSize', FSlab, 'FontWeight', 'bold');
xlabel('Input amplitude, A', 'FontSize', FSlab);
ylabel('THD (%)', 'FontSize', FSlab);
legend({'Hard clip \pm0.3','Soft clip tanh(2x)','Polynomial x + 1.5x^3'}, ...
       'FontSize', FStick, 'Location','northwest');
xlim([0 2]);  ylim([0 100]);
set(gca, 'FontSize', FStick, 'LineWidth', 1.0);
grid on; box on;

%% ---- Discussion prompts printed to the Command Window ------------------
fprintf('==========================================================================\n');
fprintf(' POINTS FOR THE REPORT DISCUSSION\n');
fprintf('==========================================================================\n');
fprintf(' * All three transfer characteristics are ODD, so the outputs have\n');
fprintf('   half-wave symmetry and contain only ODD harmonics. There is no DC\n');
fprintf('   and no 2nd harmonic. An even nonlinearity (e.g. y = x^2) would do\n');
fprintf('   the opposite and produce DC plus even harmonics.\n\n');
fprintf(' * Sharper corners in the time domain => slower spectral roll-off.\n');
fprintf('   Hard clipping produces a discontinuous slope, so its harmonics fall\n');
fprintf('   off only as ~1/n^2 and it has the highest THD (%.2f%%).\n', THD32(1));
fprintf('   The tanh curve is infinitely smooth, its harmonics decay roughly\n');
fprintf('   exponentially, and its THD is much lower (%.2f%%).\n', THD32(2));
fprintf('   The cubic term is band-limited to n = 3 exactly, giving %.2f%%.\n\n', THD32(3));
fprintf(' * Perceived sound: distortion energy concentrated in the low odd\n');
fprintf('   harmonics (3rd, 5th) is heard as warmth or "overdrive"; energy in\n');
fprintf('   high-order harmonics (9th and above) is heard as harshness or\n');
fprintf('   "fuzz", because closely spaced high-order harmonics fall within\n');
fprintf('   a single critical band of the ear, are not masked by the\n');
fprintf('   fundamental, and are perceived as roughness.\n');
fprintf('   Two systems can share the same THD and sound completely different,\n');
fprintf('   which is why THD alone is an incomplete quality metric.\n\n');
fprintf(' * A memoryless nonlinearity is amplitude-dependent: THD -> 0 as the\n');
fprintf('   drive level falls (see the THD-versus-A figure), because a small\n');
fprintf('   enough signal only ever sees the locally linear part of the curve.\n');
fprintf('==========================================================================\n\n');
