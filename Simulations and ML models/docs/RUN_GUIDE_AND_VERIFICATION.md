# RUN GUIDE & VERIFICATION CHECKLIST

Follow this exact step-by-step guide to build the Simulink model, verify healthy operation, generate `dataset.csv`, and run the Python ML notebook on Google Colab.

## 1. Exact File Execution Order

### Part A — MATLAB / Simulink (Local Laptop or Lab PC)

Place all six `.m` files in the same MATLAB working folder (e.g., `C:\Users\<You>\Desktop\SolarInverterPdM\matlab\`).

| Step | Command in MATLAB Command Window | What It Does | Expected Output (Approximate) | Expected Run Time | 
| ----- | ----- | ----- | ----- | ----- | 
| **1** | `params_pv_inverter` | Loads all physical, control, thermal, and ageing variables into the base workspace. | Prints rated 201 W PV, 48 V DC-link, 6.8 mF / 45 mOhm healthy cap, 40 mOhm / 1.2 K/W healthy IGBT. | `< 1 second` | 
| **2** | `build_pv_inverter_model` | Dynamically resolves `sps_lib` / `powerlib` block paths, builds `pv_inverter_pdm.slx`, wires all power, control, and thermal blocks, and saves the model. | Prints `[OK] <Block> -> <Exact Library Path>` for every block and `[SUCCESS] Saved pv_inverter_pdm.slx`. Opens the readable left-to-right diagram. | `5–15 seconds` | 
| **3** | `sanity_test_pv_inverter` | Runs one 0.35 s healthy simulation at STC, computes all metrics, runs `assert()` checks, and plots 4 verification charts. | Expected approximately: PV power \~196–201 W, MPPT efficiency >97%, Vdc \~48 V with \~1.8–2.3 V pk-pk 100 Hz ripple, grid current THD \~1.5–4.0% (<5%), efficiency \~88–95%, `[ALL ASSERTIONS PASSED]`. | `5–15 seconds` (includes first-run compilation) | 
| **4a** | `RUN_MODE = 'QUICK'; generate_dataset` | Runs 5 units × \~20 snapshots (\~100 runs) to verify the full ageing loop and CSV export quickly. | Saves `raw_dataset.mat` and `dataset.csv`; prints Spearman trend checks and class counts. | `~6–10 minutes` (`~3–5 min` with Fast Restart) | 
| **4b** | `RUN_MODE = 'FULL'; generate_dataset` | Runs 40 units × \~40 snapshots (\~1,600 runs) for the final ML dataset. | Saves `raw_dataset.mat` and `dataset.csv` (\~1,500–1,700 rows × 26 columns). | `~45–90 minutes` (`~15–25 min` with Fast Restart) | 
| **5** | *(Automatic)* `export_dataset(datasetTable, 'dataset.csv')` | Called automatically at the end of Step 4; validates zero NaNs/Infs and verifies physical degradation correlations. | Prints `[OK] Zero NaN / Inf values`, class distribution, and Spearman correlations (`ESR_est` > +0.7, `C_est` < -0.7, `Vce_on_ref` > +0.5). | `< 2 seconds` | 

### Part B — Python / Machine Learning (Free Google Colab or Local Python 3.11)

1. Open [Google Colab](https://colab.research.google.com/) and upload `solar_inverter_pdm.ipynb`.

2. In the left **Files** panel of Colab, upload the `dataset.csv` produced in Step 4b (FULL mode). *(If running locally instead of Colab, run `pip install -r requirements.txt` first and launch `jupyter notebook solar_inverter_pdm.ipynb`.)*

3. Click **Runtime -> Run all**.

4. **Expected Run Time:** `~1–2 minutes` on free Colab CPU (`< 45 seconds` on Colab T4 GPU).

5. **Expected Outputs:** All plots saved in `plots/` (`partA_*.png` through `partE_*.png`), trained models saved in `saved_models/`, and summary metric tables printed inline in the notebook. *(Remember: do NOT copy or invent metrics — report the exact numbers printed by your own run!)*

## 2. Physical Degradation Verification Checklist (MUST PASS Before ML)

Before trusting any ML accuracy or RUL plot, verify these physical cause-and-effect trends in MATLAB (`export_dataset.m` output) and in Notebook Part A (`partA_feature_vs_age.png`):

| Check | Physical Expectation | How to Verify | What to Debug If It Fails | 
| ----- | ----- | ----- | ----- | 
| **1. Capacitor Ageing -> ESR_est rises** | As `D_cap` increases from 0 to 1, `ESR_est` should roughly double (e.g., \~45 mOhm -> \~90 mOhm) with Spearman `r > +0.70`. | Check `export_dataset.m` console output & Part A `ESR_est` vs. Hours plot. | (a) Verify `DC_Link_Cap` block has `'Resistance'` set to `'ESR_dc'` (string variable name, not a hardcoded number). (b) Check `I_cap_meas` polarity: if `ESR_est` is **negative**, flip `I_cap_meas` LConn/RConn or negate `Icap` in `ageing_engine.m`. | 
| **2. Capacitor Ageing -> C_est falls** | As `D_cap` increases from 0 to 1, `C_est` should drop by \~20% (e.g., \~6.8 mF -> \~5.44 mF) with Spearman `r < -0.70`. | Check `export_dataset.m` console output & Part A `C_est` vs. Hours plot. | (a) Verify `DC_Link_Cap` `'Capacitance'` is `'C_dc'`. (b) Ensure the FFT window `[T_settle, T_sim]` is an **exact integer multiple of 0.02 s** (50 Hz period, e.g., 0.10 s = 5 cycles) to avoid spectral leakage in `Z(100 Hz)`. | 
| **3. Capacitor Ageing -> DC-Link Ripple rises** | `Vdc_ripple_pp` and `Vdc_ripple_rms` should visibly increase at similar irradiance levels as `C_dc` drops and `ESR_dc` rises. | Compare `Vdc_ripple_pp` at early vs. late snapshots (at similar `G_irr`). | Check that `V_dc_ref` PI loop bandwidth is not too fast (keep `Kp_vdc = 0.45`, `Ki_vdc = 18.0` so it doesn't try to fight the 100 Hz ripple). | 
| **4. IGBT Ageing -> Vce(on) rises** | As `D_igbt` increases from 0 to 1, `Vce_on_ref` should rise by \~5% (\~1.50 V -> \~1.575 V) with Spearman `r > +0.50`. | Check `export_dataset.m` console output & Part A `Vce_on_ref` vs. Hours plot. | Verify all four `IGBT_Q1..Q4` blocks have `'Ron'` set to `'Rce_igbt'`. Check `on_mask` in `ageing_engine.m` (`IQ1 > 2.0 & Vce < 5.0`) has >= 20 samples per window. | 
| **5. IGBT Ageing -> Tj_mean rises** | At comparable `G_irr` and `T_amb`, `Tj_mean` should climb as `Rth_igbt` rises by 20% and `Rce_igbt` increases conduction loss. | Compare `Tj_mean - Ths_mean` vs. `D_igbt` in Part A. | Verify `IGBT_ElectroThermal` gains reference `'Rce_igbt'` and `'1/Rth_igbt'` rather than fixed numbers. | 
| **6. All 4 Health Classes Present** | `state_label` should contain non-zero counts of Classes 0, 1, 2, and 3 (at least in FULL mode). | Check class distribution printed by `export_dataset.m`. | If Class 2 (`IGBT Degraded`) is empty, slightly reduce `unit.A_igbt` (e.g., from `2.2e7` to `1.5e7`) in `ageing_engine.m` so more units experience IGBT ageing before capacitor EOL. | 

## 3. Troubleshooting Common Issues

1. **`build_pv_inverter_model` says a block was not found:**

   * Make sure **Simscape Electrical** is installed (`ver` in MATLAB Command Window).

   * If your release renamed a block, open the Simulink Library Browser, click the block once, type `gcb` in the Command Window to see its exact path, and add that path to `candidatePaths` in `build_pv_inverter_model.m`.

2. **Simulink throws an "Algebraic Loop" warning or error:**

   * Our `SOGI_PLL` (`CosDelay`) and fallback `SingleDiodeEq` (`V_delay`) already include `Unit Delay` blocks to break algebraic loops. If one appears in your release, insert a `Unit Delay` (`SampleTime = Ts`) on the feedback line reported by MATLAB.

3. **Simulation is slow (> 10 s per snapshot):**

   * Ensure `FastRestart` printed `[SPEED] Simulink Fast Restart ENABLED`.

   * Close all Scope windows during `generate_dataset.m`.

   * If you have Parallel Computing Toolbox, you can parallelize the outer `for u = 1:N_units` loop across workers (save each unit's rows in a cell array and concatenate after `parfor`).

4. **MPPT efficiency assertion fails (< 97%) in `sanity_test_pv_inverter.m`:**

   * Increase `T_sim` slightly from `0.35` to `0.45` and `T_settle` from `0.25` to `0.35` so P&O has extra cycles to converge, or check that `D_init = 0.375`.

5. **Grid Current THD assertion fails (> 5%):**

   * Check that `SOGI_PLL` has locked cleanly by plotting `sim_Vgrid` and `sim_Igrid` together. If phase lags slightly, increase `Kp_pll` to `15` or `Kr_curr` to `350`.

6. **Colab says `dataset.csv not found`:**

   * Upload `dataset.csv` into the root Colab working directory (`/content/dataset.csv`) using the folder icon on the left sidebar before clicking **Run all**.