%% params_pv_inverter.m
% =========================================================================
% Master Parameter File for 200 W Single-Phase Grid-Tied Solar PV Inverter
% Project: Predictive Maintenance of Solar Inverters (7th-Sem EE Minor Project)
%
% Purpose:
%   Defines all physical, control, electro-thermal, solver, and ageing
%   parameters in one central location with units and plain-English comments.
%   Ageing parameters (C_dc, ESR_dc, Rce_igbt, Rth_igbt) are stored as plain
%   base-workspace scalar variables so the ageing loop can update them
%   between runs without rebuilding the Simulink model.
%
% Default Setup Assumed (adjust if your MATLAB release differs):
%   - MATLAB R2023b or newer (compatible with R2021b-R2025a)
%   - Simulink + Simscape Electrical (Specialized Power Systems)
%   - Optional: Parallel Computing Toolbox (for parsim speedup)
% =========================================================================

%% 1. Solver and Simulation Timing Parameters
Ts          = 2e-6;       % [s] Discrete solver sample time (500 kHz; 25 pts/20kHz, 50 pts/10kHz)
T_sim       = 0.35;       % [s] Fast-layer simulation duration (17.5 cycles at 50 Hz)
T_settle    = 0.25;       % [s] Settling window ignored during feature extraction (last 5 cycles used)
f_grid      = 50;         % [Hz] Indian grid fundamental frequency
w_grid      = 2*pi*f_grid;% [rad/s] Grid angular frequency (314.159 rad/s)
f_sw_boost  = 20e3;       % [Hz] DC-DC boost converter switching frequency
f_sw_inv    = 10e3;       % [Hz] Full-bridge inverter SPWM carrier frequency (effective 20 kHz unipolar)

%% 2. Operating Conditions (Updated per Snapshot in Ageing Engine)
G_irr       = 1000;       % [W/m^2] Solar irradiance (STC = 1000 W/m^2; range 400-1000)
T_amb       = 25;         % [degC]  Ambient temperature (STC = 25 degC; range 15-45)
T_pv_cell   = 25;         % [degC]  PV module cell temperature (approximated as T_amb + 0.025*G_irr in ageing)

%% 3. PV Array Parameters (~200 W at STC: 1000 W/m^2, 25 degC)
PV.Vmp      = 30.0;       % [V]   Voltage at Maximum Power Point (MPP)
PV.Imp      = 6.7;        % [A]   Current at MPP (Pmp = 30.0 * 6.7 = 201.0 W)
PV.Pmp      = PV.Vmp * PV.Imp; % [W] Rated STC power (201.0 W)
PV.Voc      = 37.0;       % [V]   Open-circuit voltage at STC
PV.Isc      = 7.2;        % [A]   Short-circuit current at STC
PV.N_cells  = 60;         % [-]   Number of series-connected silicon cells
PV.N_ser    = 1;          % [-]   Number of series modules
PV.N_par    = 1;          % [-]   Number of parallel strings
PV.Rs       = 0.28;       % [Ohm] Single-diode series resistance
PV.Rsh      = 250.0;      % [Ohm] Single-diode shunt resistance
PV.a_ideal  = 1.05;       % [-]   Diode ideality factor
PV.alpha_I  = 0.0005;     % [1/degC] Isc temperature coefficient (+0.05 %/degC)
PV.beta_V   = -0.0032;    % [1/degC] Voc temperature coefficient (-0.32 %/degC)
PV.q        = 1.6021766e-19; % [C] Elementary charge
PV.kB       = 1.380649e-23;  % [J/K] Boltzmann constant

%% 4. DC-DC Boost Converter Passive Components
% Design: D_nom = 1 - 30/48 = 0.375; L_b = Vpv*D/(f_sw_boost*dI_L) = 420 uH -> 470 uH
L_boost     = 470e-6;     % [H]   Boost inductor (gives ~1.20 A pk-pk ripple = 17.9% of Imp)
R_Lboost    = 0.03;       % [Ohm] Boost inductor copper ESR
C_in        = 220e-6;     % [F]   PV input decoupling capacitor (keeps Vpv ripple < 0.5%)
R_Cin       = 0.05;       % [Ohm] Input capacitor ESR
Ron_boost   = 0.025;      % [Ohm] Boost MOSFET/IGBT on-state resistance
Vf_diode    = 0.7;        % [V]   Boost diode forward voltage drop
Ron_diode   = 0.02;       % [Ohm] Boost diode on-state resistance

%% 5. DC-Link Electrolytic Capacitor (HEALTHY BASELINE + AGEING VARIABLES)
% Design: C_dc = P / (2*pi*f_grid * Vdc * dVdc_pp) = 200/(314.16*48*1.92) = 6.91 mF -> 6.8 mF
V_dc_ref    = 48.0;       % [V]   Nominal DC-link reference voltage
C_dc_0      = 6.8e-3;     % [F]   Healthy initial DC-link capacitance (6800 uF, 63V-80V electrolytic)
ESR_dc_0    = 0.045;      % [Ohm] Healthy initial DC-link ESR (45 mOhm)

% Workspace variables referenced directly by Simulink DC-link branch block:
C_dc        = C_dc_0;     % [F]   Current DC-link capacitance (degrades down to 0.80*C_dc_0 = 5.44 mF)
ESR_dc      = ESR_dc_0;   % [Ohm] Current DC-link ESR (degrades up to 2.00*ESR_dc_0 = 0.090 Ohm)

% Capacitor thermal parameters (used in Simulink electro-thermal block & ageing engine)
Rth_cap_ca  = 10.0;       % [K/W] Capacitor core-to-ambient thermal resistance
Cth_cap_ca  = 0.05;       % [J/K] Scaled thermal capacitance for fast-sim convergence

%% 6. Single-Phase Full-Bridge Inverter & IGBT Parameters (AGEING VARIABLES)
% All four H-bridge IGBTs are assumed to age equally (stated project assumption)
Vce0_igbt   = 1.10;       % [V]   IGBT threshold (zero-current) collector-emitter voltage
Rce_igbt_0  = 0.040;      % [Ohm] Healthy initial IGBT on-state slope resistance
Rth_igbt_0  = 1.20;       % [K/W] Healthy initial IGBT junction-to-case thermal resistance
I_ref_vce   = 10.0;       % [A]   Reference collector current for Vce(on) health indicator
                          %       Healthy Vce(on)@10A = 1.10 + 0.040*10 = 1.500 V
                          %       EOL (+5% Vce_on)    = 1.575 V -> Rce_EOL = 0.0475 Ohm (+18.75% Rce)
                          %       Wait: to make bond-wire lift-off cleanly reach +5% Vce(on),
                          %       delta_Rce_EOL = (0.05 * 1.500) / 10 = 0.0075 Ohm.

% Workspace variables referenced directly by Simulink IGBT & electro-thermal blocks:
Rce_igbt    = Rce_igbt_0; % [Ohm] Current IGBT on-state resistance (rises with bond-wire lift-off)
Rth_igbt    = Rth_igbt_0; % [K/W] Current IGBT Rth(j-c) (rises up to +20% = 1.44 K/W with solder fatigue)

% Switching loss parameters (typical 100V-600V low-power IGBT scaled to 48V DC-link)
E_sw_ref    = 0.25e-3;    % [J]   Total switching energy (Eon + Eoff) per pulse at V_ref, I_ref
V_sw_ref    = 48.0;       % [V]   Reference voltage for switching loss scaling
I_sw_ref    = 10.0;       % [A]   Reference current for switching loss scaling

% Foster RC Thermal Network for one IGBT + shared heatsink
Cth_igbt_jc = 0.020;      % [J/K] Junction-to-case thermal capacitance (tau_jc = 24 ms; captures 50 Hz swing)
Rth_hs_ha   = 2.00;       % [K/W] Heatsink-to-ambient thermal resistance (shared by 4 IGBTs)
Cth_hs_ha   = 0.080;      % [J/K] Scaled heatsink thermal capacitance for fast-sim settling

% Analytical steady-state thermal initial guesses (prevents long thermal warm-up in 0.35 s run)
P_igbt_est  = 2.2;        % [W]   Approximate average loss per IGBT at rated load
T_hs_init   = T_amb + 4 * P_igbt_est * Rth_hs_ha; % [degC] Initial heatsink temperature
T_j_init    = T_hs_init + P_igbt_est * Rth_igbt;  % [degC] Initial IGBT junction temperature
T_cap_init  = T_amb + (3.5^2) * ESR_dc * Rth_cap_ca; % [degC] Initial capacitor core temperature

%% 7. Output LC Filter and Low-Voltage Grid Source
% Design: L_f = 1.2 mH (dI_pp_max = 1.0 A = 9% I_pk), C_f = 15 uF (fc = 1186 Hz, Qc = 2.7 VAR)
L_filt      = 1.2e-3;     % [H]   Inverter output filter inductor
R_Lfilt     = 0.05;       % [Ohm] Filter inductor winding resistance
C_filt      = 15e-6;      % [F]   Filter capacitor
R_damp      = 1.5;        % [Ohm] Passive damping resistor in series with C_filt

V_grid_rms  = 24.0;       % [V]   Low-voltage grid RMS voltage
V_grid_pk   = V_grid_rms * sqrt(2); % [V] Grid peak voltage (33.941 V)
R_grid      = 0.05;       % [Ohm] Grid series resistance
L_grid      = 0.2e-3;     % [H]   Grid series inductance

%% 8. Control System Parameters
% 8a. Perturb & Observe (P&O) MPPT Controller
Ts_mppt     = 2e-3;       % [s]   MPPT update period (500 Hz, fast enough to settle in < 0.1 s)
D_init      = 0.375;      % [-]   Initial boost duty cycle (matches STC steady state 1 - 30/48)
D_step      = 0.002;      % [-]   Duty-cycle perturbation step size
D_min       = 0.10;       % [-]   Minimum boost duty cycle
D_max       = 0.75;       % [-]   Maximum boost duty cycle

% 8b. Single-Phase SOGI-PLL (Grid Synchronization)
k_sogi      = 1.414;      % [-]   SOGI damping gain (sqrt(2) gives optimal transient/filtering)
Kp_pll      = 10.0;       % [rad/(s*V)] PLL PI proportional gain
Ki_pll      = 150.0;      % [rad/(s^2*V)] PLL PI integral gain

% 8c. Outer DC-Link Voltage PI Controller (BW ~ 12 Hz, well below 100 Hz ripple)
Kp_vdc      = 0.45;       % [A/V]     Voltage loop proportional gain
Ki_vdc      = 18.0;       % [A/(V*s)] Voltage loop integral gain
I_ref_max   = 18.0;       % [A]       Peak grid current reference upper limit
I_ref_min   = 0.0;        % [A]       Peak grid current reference lower limit (no grid-to-DC power)

% 8d. Inner Grid Current PR Controller (Resonant at 50 Hz, damped with wc = 5 rad/s)
Kp_curr     = 3.5;        % [V/A]     Current loop proportional gain
Kr_curr     = 250.0;      % [V/(A*s)] Current loop resonant gain at 50 Hz
wc_pr       = 5.0;        % [rad/s]   PR resonant damping bandwidth (tolerates small freq drift)

%% 9. End-of-Life (EOL) Thresholds (Strict Project Scope)
EOL.C_drop_frac   = 0.20; % [-] Capacitor EOL: Capacitance down 20% (C <= 0.80 * C_dc_0)
EOL.ESR_mult      = 2.00; % [-] Capacitor EOL: ESR doubled (ESR >= 2.00 * ESR_dc_0)
EOL.Vce_rise_frac = 0.05; % [-] IGBT EOL: Vce(on)@I_ref up 5%
EOL.Rth_rise_frac = 0.20; % [-] IGBT EOL: Rth(j-c) up 20%

% Compute corresponding EOL resistance value for IGBT bond-wire lift-off:
Vce_healthy_ref   = Vce0_igbt + Rce_igbt_0 * I_ref_vce; % [V] 1.500 V
EOL.Rce_eol       = Rce_igbt_0 + (EOL.Vce_rise_frac * Vce_healthy_ref) / I_ref_vce; % [Ohm] 0.0475 Ohm
EOL.Rth_eol       = Rth_igbt_0 * (1 + EOL.Rth_rise_frac); % [K/W] 1.440 K/W
EOL.C_eol         = C_dc_0 * (1 - EOL.C_drop_frac);       % [F]   5.44 mF
EOL.ESR_eol       = ESR_dc_0 * EOL.ESR_mult;              % [Ohm] 0.090 Ohm

fprintf('[params_pv_inverter] Loaded all parameters successfully.\n');
fprintf('  PV Rated: %.1f W (%.1f V, %.2f A) | Vdc = %.1f V | Grid = %.1f Vrms, %d Hz\n', ...
    PV.Pmp, PV.Vmp, PV.Imp, V_dc_ref, V_grid_rms, f_grid);
fprintf('  Healthy Cap: C = %.2f mF, ESR = %.1f mOhm | Healthy IGBT: Rce = %.1f mOhm, Rth = %.2f K/W\n', ...
    C_dc_0*1e3, ESR_dc_0*1e3, Rce_igbt_0*1e3, Rth_igbt_0);
