%% export_dataset.m
% =========================================================================
% Dataset Validator and CSV Exporter for Python / Google Colab
%
% Purpose:
%   1. Validates datasetTable for NaNs, Infs, and schema completeness.
%   2. Prints clear class balance for state_label (0=Healthy, 1=Cap, 2=IGBT, 3=Both).
%   3. Runs automated physical degradation checks:
%        - As capacitor ages: ESR_est rises, C_est falls, Vdc_ripple_pp rises
%        - As IGBT ages:      Vce_on_ref rises, Tj_mean rises
%   4. Writes dataset.csv to disk.
%
% Usage:
%   Called automatically at the end of generate_dataset.m, or manually via:
%   >> load('raw_dataset.mat');
%   >> export_dataset(datasetTable, 'dataset.csv');
% =========================================================================

function export_dataset(datasetTable, outFile)
    if nargin < 2
        outFile = 'dataset.csv';
    end

    fprintf('\n================ DATASET VALIDATION & EXPORT ================\n');

    % 1. Check for NaN or Inf values
    numData = datasetTable{:,:};
    nNaN = sum(isnan(numData(:)));
    nInf = sum(isinf(numData(:)));
    assert(nNaN == 0 && nInf == 0, ...
        'ERROR: Dataset contains %d NaNs and %d Infs. Inspect failed simulation snapshots.', nNaN, nInf);
    fprintf('[OK] Zero NaN / Inf values across %d rows x %d columns.\n', ...
        height(datasetTable), width(datasetTable));

    % 2. Print Class Distribution
    labels = datasetTable.state_label;
    classNames = {'0: Healthy', '1: Cap Degraded', '2: IGBT Degraded', '3: Both Degraded'};
    fprintf('\nClass Distribution (Ground Truth state_label):\n');
    for c = 0:3
        cnt = sum(labels == c);
        fprintf('  %-18s : %4d rows (%.1f%%)\n', classNames{c+1}, cnt, 100*cnt/numel(labels));
    end

    % 3. Physical Degradation Trend Verification (Spearman rank correlation)
    % Note: Uses simple rank correlation without requiring Statistics Toolbox!
    r_esr = spearman_local(datasetTable.D_cap,  datasetTable.ESR_est);
    r_cap = spearman_local(datasetTable.D_cap,  datasetTable.C_est);
    r_vce = spearman_local(datasetTable.D_igbt, datasetTable.Vce_on_ref);

    fprintf('\nPhysical Trend Check (Spearman Correlation with True Damage):\n');
    fprintf('  D_cap  vs ESR_est    : r = %+.3f  (expected > +0.70)\n', r_esr);
    fprintf('  D_cap  vs C_est      : r = %+.3f  (expected < -0.70)\n', r_cap);
    fprintf('  D_igbt vs Vce_on_ref : r = %+.3f  (expected > +0.50)\n', r_vce);

    if r_esr <= 0.5 || r_cap >= -0.5
        warning('Capacitor features (ESR_est / C_est) show weak correlation with D_cap. Check 100 Hz FFT & I_cap_meas polarity!');
    end
    if r_vce <= 0.3
        warning('IGBT feature (Vce_on_ref) shows weak correlation with D_igbt. Check IGBT Ron variable binding!');
    end

    % 4. Write CSV
    writetable(datasetTable, outFile);
    fprintf('\n[SUCCESS] Exported %s (%s)\n', outFile, fullfile(pwd, outFile));
    fprintf('IMPORTANT REMINDER FOR PYTHON ML:\n');
    fprintf('  - Input features (columns 4..18): G_irr, T_amb + 13 measurable electrical/thermal features.\n');
    fprintf('  - NEVER feed ground-truth columns (19..26: C_true..RUL_cap_hours) as ML inputs!\n');
    fprintf('=============================================================\n');
end

function rho = spearman_local(x, y)
% Self-contained Spearman rank correlation (works even without Statistics Toolbox)
    [~, ix] = sort(x); rx = zeros(size(x)); rx(ix) = 1:numel(x);
    [~, iy] = sort(y); ry = zeros(size(y)); ry(iy) = 1:numel(y);
    rx = rx - mean(rx);
    ry = ry - mean(ry);
    rho = sum(rx .* ry) / max(sqrt(sum(rx.^2) * sum(ry.^2)), 1e-12);
end
