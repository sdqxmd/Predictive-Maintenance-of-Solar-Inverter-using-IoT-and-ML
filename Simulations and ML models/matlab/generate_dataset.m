%% generate_dataset.m
% =========================================================================
% Run-to-Failure Dataset Generator (QUICK and FULL Modes)
%
% Generates multi-unit degradation trajectories for the 200 W Solar Inverter
% using the two-time-scale architecture (FAST Simulink + SLOW MATLAB loop).
%
% Modes:
%   RUN_MODE = 'QUICK' ->  5 units x ~20 snapshots (~100 runs, ~6-10 min on laptop)
%   RUN_MODE = 'FULL'  -> 40 units x ~40 snapshots (~1600 runs, ~45-90 min on laptop,
%                                                   or ~15-25 min with FastRestart)
%
% Output:
%   Saves raw_dataset.mat and automatically calls export_dataset.m to produce
%   dataset.csv ready for Python / Google Colab.
%
% Usage:
%   >> RUN_MODE = 'QUICK';   % First test with QUICK, then switch to 'FULL'
%   >> generate_dataset
% =========================================================================

clc;
if ~exist('RUN_MODE', 'var')
    RUN_MODE = 'QUICK'; % Safe default so students don't accidentally wait 1 hour on first test
end

% Fix random seed for 100% reproducible dataset generation
rng(42, 'twister');

% Load parameters and ageing engine
params_pv_inverter;
eng = ageing_engine();

modelName = 'pv_inverter_pdm';
if ~exist([modelName '.slx'], 'file')
    error('Model %s.slx not found. Run build_pv_inverter_model.m first.', modelName);
end

% Pack base parameters into a struct for clean passing
baseParams.C_dc_0     = C_dc_0;
baseParams.ESR_dc_0   = ESR_dc_0;
baseParams.Rce_igbt_0 = Rce_igbt_0;
baseParams.Rth_igbt_0 = Rth_igbt_0;
baseParams.Vce0_igbt  = Vce0_igbt;
baseParams.I_ref_vce  = I_ref_vce;
baseParams.Rth_cap_ca = Rth_cap_ca;
baseParams.Rth_hs_ha  = Rth_hs_ha;
baseParams.P_igbt_est = P_igbt_est;
baseParams.Ts         = Ts;
baseParams.T_settle   = T_settle;
baseParams.T_sim      = T_sim;
baseParams.f_grid     = f_grid;

%% 1. Configure QUICK vs. FULL Mode
switch upper(RUN_MODE)
    case 'QUICK'
        N_units       = 5;
        max_snapshots = 25;   % Stop when D_cap >= 1.0 (typically ~18-22 snapshots)
        dt_hours      = 1600; % [hours/snapshot] Larger step in QUICK mode to reach EOL in ~20 steps
    case 'FULL'
        N_units       = 40;
        max_snapshots = 55;   % Stop when D_cap >= 1.0 (typically ~35-45 snapshots)
        dt_hours      = 850;  % [hours/snapshot] Finer time resolution for LSTM sliding windows
    otherwise
        error('Unknown RUN_MODE "%s". Choose ''QUICK'' or ''FULL''.', RUN_MODE);
end

fprintf('\n=================================================================\n');
fprintf('Starting Dataset Generation | Mode: %s (%d units)\n', upper(RUN_MODE), N_units);
fprintf('Estimated run time: ~%.0f to %.0f minutes (depends on CPU & FastRestart)\n', ...
    N_units*max_snapshots*0.8*3/60, N_units*max_snapshots*0.8*6/60);
fprintf('=================================================================\n');

%% 2. Load Model and Ensure Fast Restart is OFF
% IMPORTANT: In Specialized Power Systems, circuit parameters (C_dc, ESR_dc,
% IGBT Ron) are NON-TUNABLE during Fast Restart. Keeping FastRestart OFF
% guarantees that every snapshot compiles with the updated aged component values.
% Force-close any previously loaded Fast-Restart session in memory first!
if bdIsLoaded(modelName)
    try, set_param(modelName, 'SimulationCommand', 'stop'); catch, end
    close_system(modelName, 0);
end
load_system(modelName);
useFastRestart = false;
set_param(modelName, 'FastRestart', 'off');
assert(strcmp(get_param(modelName, 'FastRestart'), 'off'), ...
    'FastRestart is still ON! Run bdclose(''all'') and retry.');
fprintf('[MODE] Fast Restart kept OFF so non-tunable RLC/IGBT ageing parameters update every snapshot.\n');

%% 3. Main Run-to-Failure Loop (Slow Layer Driving Fast Layer)
rows = {};
rowIdx = 0;
tAllStart = tic;

for u = 1:N_units
    unit = eng.init_unit(u, baseParams);
    hours = 0.0;
    unitRowsStart = rowIdx + 1;

    fprintf('\n--- Unit %02d / %02d (L0_cap = %.0f h, A_igbt = %.2e) ---\n', ...
        u, N_units, unit.L0_cap, unit.A_igbt);

    for snap = 1:max_snapshots
        % 1. Map current damage to physical parameters
        phys = eng.map_damage_to_phys(unit, baseParams);

        % 2. Draw random operating condition: G in [400, 1000] W/m^2, T_amb in [15, 45] degC
        G_irr_val = 400.0 + 600.0 * rand();
        T_amb_val = 15.0  + 30.0  * rand();

        % 3. Run FAST Simulink snapshot and extract 13 measurable features
        [feat, simStats] = eng.run_fast_snapshot(modelName, phys, G_irr_val, T_amb_val, baseParams);

        % 4. Compute ground-truth 4-class state label
        state_label = eng.compute_state_label(unit.D_cap, unit.D_igbt);

        % 5. Record snapshot row (RUL_cap_hours will be back-filled once unit reaches EOL)
        rowIdx = rowIdx + 1;
        rows(rowIdx, :) = { ...
            u, snap, hours, G_irr_val, T_amb_val, ...
            feat.Vdc_mean, feat.Vdc_ripple_pp, feat.Vdc_ripple_rms, feat.Icap_rms, ...
            feat.ESR_est, feat.C_est, feat.Vce_on_ref, feat.Tj_mean, feat.Tj_swing, ...
            feat.Ths_mean, feat.Igrid_THD_pct, feat.Efficiency_pct, feat.P_pv_mean, ...
            phys.C_dc, phys.ESR_dc, phys.Rce_igbt, phys.Rth_igbt, ...
            unit.D_cap, unit.D_igbt, state_label, NaN ...
        }; %#ok<SAGROW>

        % Check if DC-link capacitor reached End-of-Life (D_cap >= 1.0)
        if unit.D_cap >= 1.0
            fprintf('  Snap %2d | %6.0f h | D_cap=%.2f (EOL!), D_igbt=%.2f | State=%d | ESR_est=%.1f mOhm\n', ...
                snap, hours, unit.D_cap, unit.D_igbt, state_label, feat.ESR_est*1e3);
            break;
        elseif mod(snap, 5) == 0 || snap == 1
            fprintf('  Snap %2d | %6.0f h | D_cap=%.2f, D_igbt=%.2f | State=%d | ESR_est=%.1f mOhm\n', ...
                snap, hours, unit.D_cap, unit.D_igbt, state_label, feat.ESR_est*1e3);
        end

        % 6. Advance SLOW ageing layer by dt_hours
        [unit, ~] = eng.update_slow_damage(unit, phys, simStats, T_amb_val, dt_hours);
        hours = hours + dt_hours;
    end

    % Back-fill true Capacitor Remaining Useful Life (RUL_cap_hours = t_EOL - t_current)
    t_eol_unit = rows{rowIdx, 3}; % Hours at the final snapshot of this unit
    for r = unitRowsStart:rowIdx
        rows{r, 26} = max(0.0, t_eol_unit - rows{r, 3});
    end
end

% Turn off Fast Restart cleanly
if useFastRestart
    try
        set_param(modelName, 'FastRestart', 'off');
    catch
    end
end

totalMin = toc(tAllStart) / 60;
fprintf('\n=================================================================\n');
fprintf('Finished %d total snapshots across %d units in %.2f minutes.\n', rowIdx, N_units, totalMin);
fprintf('=================================================================\n');

%% 4. Build MATLAB Table, Save .mat, and Export dataset.csv
colNames = { ...
    'unit_id', 'snapshot', 'hours', 'G_irr', 'T_amb', ...
    'Vdc_mean', 'Vdc_ripple_pp', 'Vdc_ripple_rms', 'Icap_rms', ...
    'ESR_est', 'C_est', 'Vce_on_ref', 'Tj_mean', 'Tj_swing', ...
    'Ths_mean', 'Igrid_THD_pct', 'Efficiency_pct', 'P_pv_mean', ...
    'C_true', 'ESR_true', 'Rce_true', 'Rth_true', ...
    'D_cap', 'D_igbt', 'state_label', 'RUL_cap_hours' ...
};

datasetTable = cell2table(rows, 'VariableNames', colNames);
save('raw_dataset.mat', 'datasetTable', 'RUN_MODE', 'N_units', 'dt_hours');
fprintf('[SAVED] raw_dataset.mat (%d rows x %d columns)\n', height(datasetTable), width(datasetTable));

% Call dedicated exporter + automated physical trend verifier
export_dataset(datasetTable, 'dataset.csv');
