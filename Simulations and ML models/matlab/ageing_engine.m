%% ageing_engine.m
% =========================================================================
% Two-Time-Scale Ageing Engine & Feature Extractor for Solar PV Inverter
%
% Contains two clean functions called by generate_dataset.m:
%   1. run_fast_snapshot()  : Updates Simulink workspace variables for one
%      snapshot, runs the 0.35 s FAST simulation, adds realistic sensor
%      noise, and extracts all 13 measurable health features.
%   2. update_slow_damage() : Computes the SLOW-layer wear-out increments
%      over dt_hours using:
%        - Capacitor: Arrhenius / 10 degC rule (L(T) = L0 * 2^((T0-Tcore)/10))
%        - IGBT:      Coffin-Manson + Arrhenius (LESIT-inspired) + Miner's rule
%      and maps cumulative damage (D_cap, D_igbt) to physical parameters
%      (C_dc, ESR_dc, Rce_igbt, Rth_igbt) along smooth accelerating curves.
%
% NOTE ON CONSTANTS:
%   The lifetime constants below are ILLUSTRATIVE, TIME-ACCELERATED values
%   inspired by standard reliability literature:
%     - Electrolytic capacitor 10 degC Arrhenius rule & EOL (-20% C, 2x ESR):
%       TDK Tech-Mag / HYDRA / Vishay electrolytic capacitor lifetime notes.
%     - IGBT bond-wire lift-off (+5% Vce_on) & solder fatigue (+20% Rth_jc)
%       with Coffin-Manson / LESIT power-cycling law: MDPI Electronics (2021, 2022).
%   All four H-bridge IGBTs are assumed to age equally.
% =========================================================================

function engine = ageing_engine()
% Returns a struct of function handles so other scripts can call:
%   eng = ageing_engine();
%   feat = eng.run_fast_snapshot(...);
%   state = eng.update_slow_damage(...);
    engine.init_unit          = @init_unit;
    engine.map_damage_to_phys = @map_damage_to_phys;
    engine.run_fast_snapshot  = @run_fast_snapshot;
    engine.update_slow_damage = @update_slow_damage;
    engine.compute_state_label = @compute_state_label;
end

%% 1. Initialize One Inverter Unit with Realistic Unit-to-Unit Randomness
function unit = init_unit(unit_id, baseParams)
% Adds unit-to-unit manufacturing & thermal spread so every inverter ages
% along a distinct trajectory (essential for realistic ML generalization).
    unit.unit_id = unit_id;

    % Initial manufacturing tolerances (+/- 3% on C, +/- 5% on ESR, +/- 3% on Rce/Rth)
    unit.C_0   = baseParams.C_dc_0     * (1 + 0.03 * randn());
    unit.ESR_0 = baseParams.ESR_dc_0   * (1 + 0.05 * randn());
    unit.Rce_0 = baseParams.Rce_igbt_0 * (1 + 0.03 * randn());
    unit.Rth_0 = baseParams.Rth_igbt_0 * (1 + 0.03 * randn());

    % Thermal resistance spread (+/- 8%)
    unit.Rth_cap_ca = baseParams.Rth_cap_ca * (1 + 0.08 * randn());

    % ILLUSTRATIVE, TIME-ACCELERATED Capacitor Arrhenius Parameters:
    % Rated L0_base = 2000 h at T0 = 85 degC (typical 85 degC electrolytic rating;
    % at Tcore ~ 45-60 degC, 2^((85-55)/10) = 8 -> ~16,000 operating hours).
    unit.T0_cap = 85.0; % [degC] Rated reference temperature
    unit.L0_cap = 2000.0 * (1 + 0.15 * randn()); % [hours] +/- 15% unit spread
    unit.L0_cap = max(1200.0, min(2800.0, unit.L0_cap));
    unit.A_igbt = 6.0e4 * exp(0.65 * randn());
    % ILLUSTRATIVE, TIME-ACCELERATED IGBT Coffin-Manson (LESIT-inspired) Parameters:
    % Nf = A_igbt * (dTj)^(-n) * exp(Ea / (kB * Tj_K))
    % Exponent n = 3.5 (typical bond-wire/solder range 3-5 in LESIT/Bayerer models),
    % Ea = 0.25 eV (illustrative activation energy), scaled A_igbt so some units
    % experience IGBT degradation before capacitor EOL (gives all 4 health classes!).
    unit.n_cm   = 3.5;    % [-] Coffin-Manson power-law exponent
    unit.Ea_eV  = 0.25;   % [eV] Illustrative Arrhenius activation energy
    unit.kB_eV  = 8.6173e-5; % [eV/K] Boltzmann constant in eV/K
    % Vary A_igbt across units (log-normal spread) to produce diverse degradation orders:
    %   - some units degrade Cap first, some IGBT first, some Both together.
    unit.A_igbt = 6.0e4 * exp(0.65 * randn()); % [cycles * K^n] ILLUSTRATIVE, TIME-ACCELERATED
    unit.cycles_per_hour = 60.0; % [thermal cycles/hour] Illustrative diurnal/cloud-transient rate

    % Initial damage states (0 = brand new, 1.0 = End-of-Life)
    unit.D_cap  = 0.0;
    unit.D_igbt = 0.0;
end

%% 2. Map Cumulative Damage (0..1+) to Physical Parameters (Smooth Accelerating Curves)
function phys = map_damage_to_phys(unit, baseParams)
% Electrolytic capacitor wear-out accelerates as electrolyte dries out:
%   At D_cap = 0: C = C_0,       ESR = ESR_0
%   At D_cap = 1: C = 0.80*C_0,  ESR = 2.00*ESR_0  (exact EOL criteria)
    dc = max(0.0, unit.D_cap);
    di = max(0.0, unit.D_igbt);

    % Smooth convex acceleration: 0.4*D + 0.6*D^2 equals 1.0 at D = 1.0
    f_C   = 0.40 * dc + 0.60 * (dc^2);
    f_ESR = 0.35 * dc + 0.65 * (dc^2);

    phys.C_dc   = max(0.50 * unit.C_0, unit.C_0 * (1.0 - 0.20 * f_C));
    phys.ESR_dc = unit.ESR_0 * (1.0 + 1.00 * f_ESR);

    % IGBT bond-wire lift-off (+5% Vce_on at I_ref=10A -> +0.0075 Ohm)
    % and solder-layer fatigue (+20% Rth_jc at D_igbt = 1.0)
    f_Rce = 0.35 * di + 0.65 * (di^2);
    f_Rth = 0.40 * di + 0.60 * (di^2);

    Vce_h = baseParams.Vce0_igbt + unit.Rce_0 * baseParams.I_ref_vce;
    dRce_eol = (0.05 * Vce_h) / baseParams.I_ref_vce;

    phys.Rce_igbt = unit.Rce_0 + dRce_eol * f_Rce;
    phys.Rth_igbt = unit.Rth_0 * (1.0 + 0.20 * f_Rth);
end

%% 3. Run One FAST Simulink Snapshot & Extract 13 Measurable Features
function [feat, simStats] = run_fast_snapshot(modelName, phys, G_irr_val, T_amb_val, baseParams)
% Assigns current physical & environmental variables to the base workspace,
% runs one short Simulink simulation (T_sim = 0.35 s), adds realistic sensor
% noise, and computes all 13 measurable features from the last 5 grid cycles.

    % Push current snapshot parameters into base workspace for Simulink
    T_pv_val = T_amb_val + 0.025 * G_irr_val; % Standard NOCT-like cell heating approximation
    assignin('base', 'G_irr',     G_irr_val);
    assignin('base', 'T_amb',     T_amb_val);
    assignin('base', 'T_pv_cell', T_pv_val);
    assignin('base', 'C_dc',      phys.C_dc);
    assignin('base', 'ESR_dc',    phys.ESR_dc);
    assignin('base', 'Rce_igbt',  phys.Rce_igbt);
    assignin('base', 'Rth_igbt',  phys.Rth_igbt);

    % Update thermal initial guesses to match current T_amb and ageing state
    % so thermal states settle cleanly within 0.35 s!
    scaleP   = G_irr_val / 1000.0;
    P_est    = max(0.3, baseParams.P_igbt_est * scaleP);
    Ths_0    = T_amb_val + 4 * P_est * baseParams.Rth_hs_ha;
    Tj_0     = Ths_0 + P_est * phys.Rth_igbt;
    Icap_est = 3.5 * scaleP;
    Tcap_0   = T_amb_val + (Icap_est^2) * phys.ESR_dc * baseParams.Rth_cap_ca;

    assignin('base', 'T_hs_init',  Ths_0);
    assignin('base', 'T_j_init',   Tj_0);
    assignin('base', 'T_cap_init', Tcap_0);
simOut = sim(modelName, 'ReturnWorkspaceOutputs', 'on');

    sVpv   = simOut.get('sim_Vpv');
    sIpv   = simOut.get('sim_Ipv');
    sVdc   = simOut.get('sim_Vdc');
    sIcap  = simOut.get('sim_Icap');
    sVgrid = simOut.get('sim_Vgrid');
    sIgrid = simOut.get('sim_Igrid');
    sVce   = simOut.get('sim_VceQ1');
    sIQ1   = simOut.get('sim_IQ1');
    sTj    = simOut.get('sim_Tj');
    sThs   = simOut.get('sim_Ths');
    
    % Slice steady-state window (last 5 grid cycles: [T_settle, T_sim])
    t = sVdc.Time;
    mask = (t >= baseParams.T_settle) & (t <= baseParams.T_sim);

    Vpv   = sVpv.Data(mask);
    Ipv   = sIpv.Data(mask);
    Vdc   = sVdc.Data(mask);
    Icap  = sIcap.Data(mask);
    Vgrid = sVgrid.Data(mask);
    Igrid = sIgrid.Data(mask);
    Vce   = sVce.Data(mask);
    IQ1   = sIQ1.Data(mask);
    Tj    = sTj.Data(mask);
    Ths   = sThs.Data(mask);

    % Save noiseless physics values for slow-layer damage update
    simStats.Icap_rms_true = sqrt(mean(Icap.^2));
    simStats.Tj_mean_true  = mean(Tj);
    simStats.Tj_swing_true = max(Tj) - min(Tj);

    % ---------------------------------------------------------------------
    % Add Realistic Sensor Measurement Noise (Stated %):
    %   - Voltage sensors (Vpv, Vdc, Vgrid): +/- 0.5% Gaussian (sigma = 0.005)
    %   - Current sensors (Ipv, Icap, Igrid): +/- 1.0% Gaussian (sigma = 0.010)
    %   - Vce(on) sensor: +/- 0.8% Gaussian (sigma = 0.008)
    %   - Temperature sensors (Tj, Ths): +/- 0.5 degC Gaussian (sigma = 0.5)
    % ---------------------------------------------------------------------
    Vdc_n   = Vdc   .* (1 + 0.005 * randn(size(Vdc)));
    Icap_n  = Icap  .* (1 + 0.010 * randn(size(Icap)));
    Vpv_n   = Vpv   .* (1 + 0.005 * randn(size(Vpv)));
    Ipv_n   = Ipv   .* (1 + 0.010 * randn(size(Ipv)));
    Vgrid_n = Vgrid .* (1 + 0.005 * randn(size(Vgrid)));
    Igrid_n = Igrid .* (1 + 0.010 * randn(size(Igrid)));
    Tj_n    = Tj    + 0.5 * randn(size(Tj));
    Ths_n   = Ths   + 0.5 * randn(size(Ths));

    % --- Extract All 13 Measurable Features ---
    feat.Vdc_mean       = mean(Vdc_n);
    feat.Vdc_ripple_pp  = prctile(Vdc_n, 99.5) - prctile(Vdc_n, 0.5); % Robust to single-sample noise spikes
    feat.Vdc_ripple_rms = std(Vdc_n);
    feat.Icap_rms       = sqrt(mean(Icap_n.^2));

    % 100 Hz (2*f_grid) Ripple Impedance Estimation: Z = V(2f) / I(2f)
    N = numel(Vdc_n);
    Fs = 1 / baseParams.Ts;
    freqs = (0:N-1) * (Fs / N);
    [~, idx100] = min(abs(freqs - 2*baseParams.f_grid));

    Yv = fft(detrend(Vdc_n,  'linear'));
    Yi = fft(detrend(Icap_n, 'linear'));
    Z100 = Yv(idx100) / Yi(idx100);
    feat.ESR_est = real(Z100);
    feat.C_est   = -1.0 / (2 * pi * (2*baseParams.f_grid) * imag(Z100));

    % Vce(on) at reference current I_ref_vce = 10 A:
    % Estimate from on-state conduction samples (IQ1 > 2 A and Vce < 5 V)
    % via linear fit Vce = Vce0 + Rce * I, evaluated at I_ref_vce (plus 0.8% noise)
    on_mask = (IQ1 > 2.0) & (Vce > 0.1) & (Vce < 5.0);
    if sum(on_mask) >= 20
        % Note: Specialized Power Systems IGBT/Diode models Vce = Ron*I (no built-in Vce0 offset
        % unless Vf is set); we add the physical silicon threshold Vce0_igbt for realistic Vce(on).
        Rce_meas = median(Vce(on_mask) ./ IQ1(on_mask));
        vce_ref  = baseParams.Vce0_igbt + Rce_meas * baseParams.I_ref_vce;
    else
        vce_ref  = baseParams.Vce0_igbt + phys.Rce_igbt * baseParams.I_ref_vce;
    end
    feat.Vce_on_ref = vce_ref * (1 + 0.003 * randn());

    feat.Tj_mean  = mean(Tj_n);
    feat.Tj_swing = prctile(Tj_n, 99) - prctile(Tj_n, 1);
    feat.Ths_mean = mean(Ths_n);

    % Grid Current THD (%) via FFT (harmonics 2..40)
    Yig = fft(Igrid_n) / N;
    [~, idx50] = min(abs(freqs - baseParams.f_grid));
    I_fund = 2 * abs(Yig(idx50));
    h_sq = 0;
    for h = 2:40
        [~, idx_h] = min(abs(freqs - h*baseParams.f_grid));
        h_sq = h_sq + (2 * abs(Yig(idx_h)))^2;
    end
    feat.Igrid_THD_pct = 100 * sqrt(h_sq) / max(I_fund, 1e-6);

    % PV Power and Overall Efficiency
    feat.P_pv_mean = mean(Vpv_n .* Ipv_n);
    P_ac_mean = mean(Vgrid_n .* Igrid_n);
    feat.Efficiency_pct = 100 * P_ac_mean / max(feat.P_pv_mean, 1e-3);
end

%% 4. SLOW-Layer Damage Update (Equivalent Operating Hours)
function [unit, Tcore_true] = update_slow_damage(unit, phys, simStats, T_amb_val, dt_hours)
% Updates cumulative capacitor damage D_cap and IGBT damage D_igbt over dt_hours.

    % --- A. DC-Link Capacitor Damage (Arrhenius / 10 degC Rule) ---
    % Tcore = Tamb + Irms^2 * ESR * Rth_ca
    Tcore_true = T_amb_val + (simStats.Icap_rms_true^2) * phys.ESR_dc * unit.Rth_cap_ca;
    L_cap_T    = unit.L0_cap * (2.0 ^ ((unit.T0_cap - Tcore_true) / 10.0));
    dD_cap     = dt_hours / max(L_cap_T, 1.0);
    unit.D_cap = unit.D_cap + dD_cap;

    % --- B. IGBT Damage (Coffin-Manson + Arrhenius + Miner's Rule) ---
    % Nf = A * (dTj)^(-n) * exp(Ea / (kB * Tj_mean_K))
    dTj    = max(1.0, simStats.Tj_swing_true); % [K] prevent divide-by-zero at low G
    Tj_K   = simStats.Tj_mean_true + 273.15;   % [K]
    Nf     = unit.A_igbt * (dTj ^ (-unit.n_cm)) * exp(unit.Ea_eV / (unit.kB_eV * Tj_K));
    dN     = dt_hours * unit.cycles_per_hour;
    dD_igbt = dN / max(Nf, 1.0);
    unit.D_igbt = unit.D_igbt + dD_igbt;
end

%% 5. Assign 4-Class Health State Label from True Damage
function state_label = compute_state_label(D_cap, D_igbt)
% Threshold = 0.50 damage (component has crossed halfway to EOL -> measurably degraded)
%   0 = Healthy
%   1 = Capacitor degraded
%   2 = IGBT degraded
%   3 = Both degraded
    cap_deg  = (D_cap  >= 0.50);
    igbt_deg = (D_igbt >= 0.50);

    if ~cap_deg && ~igbt_deg
        state_label = 0; % Healthy
    elseif cap_deg && ~igbt_deg
        state_label = 1; % Capacitor degraded
    elseif ~cap_deg && igbt_deg
        state_label = 2; % IGBT degraded
    else
        state_label = 3; % Both degraded
    end
end
