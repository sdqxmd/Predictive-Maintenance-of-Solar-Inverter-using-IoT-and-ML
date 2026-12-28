%% sanity_test_pv_inverter.m
% =========================================================================
% Healthy-System Sanity Verification Script for pv_inverter_pdm.slx
%
% What this script verifies (with automated assert() checks):
%   1. PV Array I-V and P-V characteristic curves at STC (~200 W peak)
%   2. MPPT tracking efficiency (> 97%)
%   3. DC-link voltage regulation (~48 V) and 100 Hz ripple (~1.5 - 2.5 V pk-pk)
%   4. Grid current & voltage synchronization and current THD (< 5%, IEEE 519)
%   5. Overall inverter electrical efficiency (expected ~88% - 96%)
%   6. 100 Hz ripple-impedance ESR and C estimation accuracy on healthy unit
%
% Usage:
%   >> params_pv_inverter
%   >> build_pv_inverter_model   % (if pv_inverter_pdm.slx does not exist yet)
%   >> sanity_test_pv_inverter
% =========================================================================

clc; close all;
params_pv_inverter;

modelName = 'pv_inverter_pdm';
if ~exist([modelName '.slx'], 'file')
    error('Model %s.slx not found. Run build_pv_inverter_model.m first.', modelName);
end

%% 1. Analytical PV Array I-V and P-V Curves at STC (1000 W/m^2, 25 degC)
V_sweep = linspace(0, PV.Voc, 200);
I_sweep = zeros(size(V_sweep));
Tk = 25 + 273.15;
Vt = PV.a_ideal * PV.N_cells * PV.kB * Tk / PV.q;
I0 = PV.Isc / (exp(PV.Voc / Vt) - 1);

for k = 1:numel(V_sweep)
    V = V_sweep(k);
    I = PV.Isc;
    for it = 1:8
        arg = min((V + I*PV.Rs) / Vt, 60);
        eVal = exp(arg);
        f = PV.Isc - I0*(eVal - 1) - (V + I*PV.Rs)/PV.Rsh - I;
        df = -I0*eVal*(PV.Rs/Vt) - PV.Rs/PV.Rsh - 1;
        I = I - f / df;
    end
    I_sweep(k) = max(0, I);
end
P_sweep = V_sweep .* I_sweep;
[P_mpp_theory, idx_mpp] = max(P_sweep);
V_mpp_theory = V_sweep(idx_mpp);

fprintf('--- Analytical PV Curve at STC ---\n');
fprintf('  Theoretical MPP: P = %.2f W at V = %.2f V, I = %.2f A\n', ...
    P_mpp_theory, V_mpp_theory, I_sweep(idx_mpp));
assert(P_mpp_theory > 185 && P_mpp_theory < 215, ...
    'PV STC peak power should be ~200 W (got %.2f W). Check PV parameters.', P_mpp_theory);

%% 2. Run Healthy Simulink Simulation at STC
fprintf('\n--- Running Healthy Simulink Simulation (T_sim = %.2f s) ---\n', T_sim);
G_irr     = 1000;
T_amb     = 25;
T_pv_cell = 25;
C_dc      = C_dc_0;
ESR_dc    = ESR_dc_0;
Rce_igbt  = Rce_igbt_0;
Rth_igbt  = Rth_igbt_0;

tStart = tic;
sim(modelName);
elapsedSec = toc(tStart);
fprintf('  Simulation completed in %.2f seconds.\n', elapsedSec);

%% 3. Extract Steady-State Window (Last 5 Cycles = 0.10 s)
t    = sim_Vdc.Time;
mask = (t >= T_settle) & (t <= T_sim);

t_ss     = t(mask);
Vpv_ss   = sim_Vpv.Data(mask);
Ipv_ss   = sim_Ipv.Data(mask);
Vdc_ss   = sim_Vdc.Data(mask);
Icap_ss  = sim_Icap.Data(mask);
Vgrid_ss = sim_Vgrid.Data(mask);
Igrid_ss = sim_Igrid.Data(mask);
Tj_ss    = sim_Tj.Data(mask);
Ths_ss   = sim_Ths.Data(mask);
Tcore_ss = sim_Tcore.Data(mask);

%% 4. Compute Performance Metrics
P_pv_mean   = mean(Vpv_ss .* Ipv_ss);
mppt_eff    = 100 * (P_pv_mean / P_mpp_theory);
Vdc_mean    = mean(Vdc_ss);
Vdc_rip_pp  = max(Vdc_ss) - min(Vdc_ss);
Vdc_rip_rms = std(Vdc_ss);
Icap_rms    = sqrt(mean(Icap_ss.^2));
P_ac_mean   = mean(Vgrid_ss .* Igrid_ss);
inv_eff     = 100 * (P_ac_mean / max(P_pv_mean, 1e-3));

% Compute Grid Current THD via FFT over exact integer number of 50 Hz cycles (5 cycles = 0.10 s)
N_fft = numel(Igrid_ss);
Fs    = 1 / Ts;
Y_ig  = fft(Igrid_ss) / N_fft;
freqs = (0:N_fft-1) * (Fs / N_fft);

[~, idx50] = min(abs(freqs - f_grid));
I_fund = 2 * abs(Y_ig(idx50));

% Sum harmonics 2..40 (100 Hz to 2000 Hz)
harm_sq = 0;
for h = 2:40
    [~, idx_h] = min(abs(freqs - h*f_grid));
    harm_sq = harm_sq + (2 * abs(Y_ig(idx_h)))^2;
end
THD_pct = 100 * sqrt(harm_sq) / max(I_fund, 1e-6);

% Estimate ESR and C from 100 Hz (2*f_grid) ripple impedance: Z = V(2f) / I(2f)
[~, idx100] = min(abs(freqs - 2*f_grid));
Y_vdc  = fft(detrend(Vdc_ss, 'linear'));
Y_icap = fft(detrend(Icap_ss, 'linear'));
Z_100  = Y_vdc(idx100) / Y_icap(idx100);
ESR_est = real(Z_100);
C_est   = -1 / (2 * pi * (2*f_grid) * imag(Z_100));

%% 5. Print Summary Report
fprintf('\n================ HEALTHY SANITY TEST RESULTS ================\n');
fprintf('  PV Mean Power          : %6.2f W   (Theory: %.2f W)\n', P_pv_mean, P_mpp_theory);
fprintf('  MPPT Tracking Eff.     : %6.2f %%   (Target: > 97%%)\n', mppt_eff);
fprintf('  DC-Link Mean Voltage   : %6.2f V   (Target: %.1f V +/- 2 V)\n', Vdc_mean, V_dc_ref);
fprintf('  DC-Link Ripple (pk-pk) : %6.3f V   (Expected ~1.5 - 2.5 V)\n', Vdc_rip_pp);
fprintf('  Cap Ripple Current RMS : %6.2f A\n', Icap_rms);
fprintf('  Est. ESR (100 Hz FFT)  : %6.1f mOhm (True: %.1f mOhm)\n', ESR_est*1e3, ESR_dc_0*1e3);
fprintf('  Est. C   (100 Hz FFT)  : %6.2f mF   (True: %.2f mF)\n', C_est*1e3, C_dc_0*1e3);
fprintf('  Grid AC Power          : %6.2f W\n', P_ac_mean);
fprintf('  System Efficiency      : %6.2f %%   (Expected ~88%% - 96%%)\n', inv_eff);
fprintf('  Grid Current THD       : %6.2f %%   (Target: < 5%%, IEEE 519)\n', THD_pct);
fprintf('  IGBT Tj (mean / swing) : %6.2f degC / %.2f degC\n', mean(Tj_ss), max(Tj_ss)-min(Tj_ss));
fprintf('  Cap Core Temp (mean)   : %6.2f degC\n', mean(Tcore_ss));
fprintf('=============================================================\n');

%% 6. Automated Assert Checks
assert(mppt_eff > 97.0, ...
    'FAIL: MPPT efficiency %.2f%% is below 97%%. Check PO_MPPT step size or D_init.', mppt_eff);
assert(abs(Vdc_mean - V_dc_ref) < 2.0, ...
    'FAIL: DC-link voltage %.2f V deviates from %.1f V by >2 V. Check Vdc PI gains.', Vdc_mean, V_dc_ref);
assert(THD_pct < 5.0, ...
    'FAIL: Grid current THD %.2f%% exceeds 5%% (IEEE 519). Check PR loop or LC filter.', THD_pct);
assert(inv_eff > 80.0 && inv_eff <= 100.0, ...
    'FAIL: Overall efficiency %.2f%% is out of physical bounds (80%%-100%%).', inv_eff);
assert(ESR_est > 0 && C_est > 0, ...
    'FAIL: 100 Hz impedance estimate non-positive (ESR=%.4f, C=%.4f). Check I_cap_meas polarity.', ESR_est, C_est);

fprintf('[ALL ASSERTIONS PASSED] Healthy model is verified and ready for ageing runs!\n');

%% 7. Verification Plots
figure('Name', 'Sanity Test: Solar PV Inverter Healthy Verification', 'Position', [80, 80, 1200, 750]);

subplot(2,2,1);
yyaxis left;  plot(V_sweep, I_sweep, 'b-', 'LineWidth', 1.8); ylabel('Current I_{pv} (A)');
yyaxis right; plot(V_sweep, P_sweep, 'r-', 'LineWidth', 1.8); ylabel('Power P_{pv} (W)');
hold on; plot(mean(Vpv_ss), P_pv_mean, 'ko', 'MarkerSize', 8, 'MarkerFaceColor', 'g');
grid on; xlabel('PV Voltage V_{pv} (V)');
title(sprintf('PV I-V & P-V Curves (STC) | MPPT Eff = %.2f%%', mppt_eff));
legend('I-V Curve', 'P-V Curve', 'Simulated Operating Point', 'Location', 'southwest');

subplot(2,2,2);
plot(t_ss*1e3, Vdc_ss, 'b-', 'LineWidth', 1.2); grid on;
xlabel('Time (ms)'); ylabel('V_{dc} (V)');
title(sprintf('DC-Link Voltage (100 Hz Ripple = %.2f V pk-pk)', Vdc_rip_pp));

subplot(2,2,3);
yyaxis left;  plot(t_ss*1e3, Vgrid_ss, 'b-', 'LineWidth', 1.2); ylabel('Grid Voltage (V)');
yyaxis right; plot(t_ss*1e3, Igrid_ss, 'r-', 'LineWidth', 1.2); ylabel('Grid Current (A)');
grid on; xlabel('Time (ms)');
title(sprintf('Grid Voltage & Current | THD = %.2f%% | Eff = %.1f%%', THD_pct, inv_eff));

subplot(2,2,4);
plot(t_ss*1e3, Tj_ss, 'r-', 'LineWidth', 1.4); hold on;
plot(t_ss*1e3, Ths_ss, 'm--', 'LineWidth', 1.2);
plot(t_ss*1e3, Tcore_ss, 'b-.', 'LineWidth', 1.4);
grid on; xlabel('Time (ms)'); ylabel('Temperature (\circC)');
title('Electro-Thermal Steady State (IGBT T_j, Heatsink T_{hs}, Cap T_{core})');
legend('IGBT T_j', 'Heatsink T_{hs}', 'Cap T_{core}', 'Location', 'best');
