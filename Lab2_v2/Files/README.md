# ELECTENG 331 — Distortion in Nonlinear Systems: MATLAB Scripts

Four standalone scripts, one per lab task. Each regenerates its own signals, so
you can run them in any order or on their own. Drop all four in the same folder
and press **Run**.

| File | Task |
|---|---|
| `Task1_FourierCoefficients_FFT.m` | Relating the FFT output to the Fourier coefficients |
| `Task2_NonlinearDistortion_TimeDomain.m` | Hard clip, soft clip and polynomial distortion |
| `Task3_DistortionSpectra.m` | Magnitude spectra and harmonic amplitudes |
| `Task4_TotalHarmonicDistortion.m` | THD calculation and interpretation |

All figures use bolded 16-point titles, 16-point axis labels, 14-point ticks,
gridlines, and a consistent colour scheme across tasks (blue = input,
orange = hard clip, green = soft clip, purple = polynomial).

## Expected results

Task 1 — the key relationship is `c_n = fftshift(fft(x))/N`, plotted against
`n = -N/2 : N/2-1`. For `x(t) = 3 + 2cos(2πf₀t) + cos(2π5f₀t)`:
`c₀ = 3`, `c₍±₁₎ = 1`, `c₍±₅₎ = 0.5`. The script verifies this to machine
precision and also reconstructs `x(t)` from the coefficients as a second check.

Task 3 — harmonic magnitudes `|c_n|` at `N = 32`, `A = 0.8`:

| n | Hard clip | Soft clip | Polynomial |
|---|---|---|---|
| 1 | 0.18686 | 0.51901 | 0.68800 |
| 3 | 0.05182 | 0.06809 | 0.09600 |
| 5 | 0.02012 | 0.01166 | 0 |
| 7 | 0.00520 | 0.00204 | 0 |

Only odd harmonics appear, because all three transfer characteristics are odd
functions. Double these for single-sided amplitudes.

Task 4 — THD:

| Nonlinearity | THD (N = 32) | THD (alias-free) |
|---|---|---|
| Hard clip | 30.12 % | 29.30 % |
| Soft clip `tanh(2x)` | 13.32 % | 13.32 % |
| Polynomial `x + 1.5x³` | 13.95 % | 13.95 % |

The polynomial result is exactly `a₃/a₁ = (3/8)A³ / (A + (9/8)A³) = 13.953 %`,
which is a clean analytic check on the whole pipeline.

## The one trap worth knowing about

`N = 32` samples per period only resolves harmonics up to `n = 16`. Hard
clipping creates a waveform with slope discontinuities, so its harmonics decay
only as roughly `1/n²` and there is still real energy above the 16th harmonic.
That energy folds back (aliases) onto lower harmonics — which is why the
hard-clip amplitudes at `n = 11` and `n = 13` look anomalously large, and why
its THD reads about 0.8 percentage points high. Tasks 3 and 4 quantify this
against an `N = 4096` reference. The `tanh` and cubic cases are unaffected: one
decays near-exponentially, the other stops dead at `n = 3`.

## Report angles the scripts support

- **Time domain** — the transfer-characteristic figure in Task 2 shows *why*
  harmonics appear: flat regions and curvature, versus a straight line through
  the origin.
- **Frequency domain** — sharper corners in time mean slower spectral roll-off.
  Use the dB-scale spectra in Task 3; on a linear axis the higher `tanh`
  harmonics are invisible.
- **THD** — the THD-versus-amplitude sweep in Task 4 shows that a memoryless
  nonlinearity is effectively distortionless at low drive and only becomes
  harsh once the signal reaches the nonlinear region.
- **Perceived sound** — hard clipping and the cubic term have roughly similar
  THD here (30 % vs 14 %), but the cubic puts *everything* into the 3rd
  harmonic while clipping spreads energy up to high orders. That difference in
  spectral *distribution*, not the single THD number, is what makes one sound
  warm and the other harsh.
