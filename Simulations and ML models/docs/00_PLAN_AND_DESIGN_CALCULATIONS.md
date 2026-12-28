# 00 — Project Plan, Assumptions & Complete Design Calculations

**Project Title:** Predictive Maintenance of Solar Inverters (Simulation-Only Minor Project, 7th-Semester EE)  
**Reference Architecture:** Follows the four-layer architecture proposed in [Karim, *AI-Driven Predictive Maintenance for Solar Inverter Systems*, TechRxiv (Oct 2025)](https://www.techrxiv.org/doi/10.36227/techrxiv.175977633.34528041) — *Simulink Physical Model -> Data Processing & Feature Extraction -> AI Analytics (Anomaly Detection, Fault Classification, RUL) -> Maintenance Decision Support*. Because that preprint shares no dataset or code, **none of its accuracy numbers are reused**; every number in your project will come strictly from your own MATLAB/Simulink runs and Python notebook.

---

## 1. Default Setup Assumptions (Replace Only If Needed)

Because setup fields were left open, the codebase uses these standard student-lab defaults:

| Item | Assumed Default | Compatibility Notes |
| :--- | :--- | :--- |
| **MATLAB Release** | R2023b (works on R2021b–R2025a) | `build_pv_inverter_model.m` discovers `sps_lib` / `powerlib` / `re_lib` paths dynamically via `find_system` + `try/catch`. |
| **MATLAB Toolboxes** | Simulink, Simscape Electrical (Specialized Power Systems) | No Statistics/ML or Deep Learning Toolbox required in MATLAB (all ML runs in Python; Spearman check is self-contained). Parallel Computing Toolbox is optional. |
| **Python Environment** | Python 3.11 / Free Google Colab (CPU or T4 GPU) | Uses `numpy`, `pandas`, `scipy`, `matplotlib`, `seaborn`, `scikit-learn`, `torch`, `joblib`. |
| **Grid Standard** | Single-phase 24 Vrms (scaled lab voltage), 50 Hz (Indian grid) | Current THD target `< 5%` per [IEEE 519](https://www.fabrico.io/blog/total-harmonic-distortion/). |

---

## 2. Short Project Execution Plan

1. **Stage 1 — Healthy Physical Model (MATLAB/Simulink):** Run `params_pv_inverter.m` -> `build_pv_inverter_model.m` -> `sanity_test_pv_inverter.m`. Verify the 200 W PV curve, MPPT tracking efficiency (`> 97%`), 48 V DC-link with 100 Hz ripple, grid current THD (`< 5%`), and 100 Hz impedance estimation of `ESR` and `C`.
2. **Stage 2 — Two-Time-Scale Run-to-Failure Dataset (MATLAB):** Run `generate_dataset.m` in `QUICK` mode (5 units, ~6–10 min) first to verify physical degradation trends in `export_dataset.m`. Then switch to `FULL` mode (40 units, ~45–90 min, faster with Fast Restart) to generate `dataset.csv`.
3. **Stage 3 — Machine Learning & Prognostics (Python / Google Colab):** Upload `dataset.csv` and run `solar_inverter_pdm.ipynb` to execute EDA & Health Index (Part A), Anomaly Detection (Part B), 4-Class Health Classification (Part C), Capacitor RUL Estimation with LSTM/GRU vs. baselines (Part D), and Maintenance Cost Comparison (Part E).
4. **Stage 4 — Defense & Report:** Use `TEACHER_PACK.md` and `RUN_GUIDE_AND_VERIFICATION.md` to prepare your 10-slide deck, 5-minute viva speech, and Q&A defense.

---

## 3. Strict Project Scope

Only **two** physical wear-out mechanisms are modelled (no open-circuit, short-circuit, shading, or grid faults):

1. **DC-Link Electrolytic Capacitor Ageing (Main Prognostic Task — RUL):**
   - Mechanism: Electrolyte evaporation driven by core temperature (`T_core`) decreases capacitance `C` and increases Equivalent Series Resistance (`ESR`), following the [Arrhenius 10 °C doubling/halving rule](https://www.tdk.com/en/tech-mag/electronics_primer/10).
   - End-of-Life (EOL) criteria: **`C` drops by 20%** (`C <= 0.80 * C_0`) **or `ESR` doubles** (`ESR >= 2.0 * ESR_0`), matching standard electrolytic capacitor EOL definitions ([HYDRA](https://www.hydra-components.com/knowledge/film-vs-electrolytic-capacitor-lifetime/)).
2. **IGBT Ageing (Health Indicator Tracking & Classification):**
   - Mechanism: Thermal cycling causes aluminum bond-wire lift-off (raising on-state collector-emitter voltage `Vce(on)` via `Rce`) and die-attach solder fatigue (raising junction-to-case thermal resistance `Rth(j-c)`), modelled via a Coffin-Manson / LESIT-style power-cycling law and Miner's rule ([MDPI Electronics, 2021](https://www.mdpi.com/2079-9292/10/2/194); [MDPI Electronics, 2022](https://www.mdpi.com/2079-9292/11/7/1021)).
   - EOL criteria: **`Vce(on)` rises by 5%** or **`Rth(j-c)` rises by 20%**. All four H-bridge IGBTs are assumed to age equally.

---

## 4. Complete Power-Electronics & Control Design Calculations

### 4.1 PV Array (STC: $G = 1000\text{ W/m}^2$, $T_c = 25^\circ\text{C}$)
- Target ratings: $V_{mp} = 30.0\text{ V}$, $I_{mp} = 6.7\text{ A} \implies P_{mp} = 30.0 \times 6.7 = \mathbf{201.0\text{ W}}$.
- Open-circuit / short-circuit: $V_{oc} = 37.0\text{ V}$, $I_{sc} = 7.2\text{ A}$, $N_s = 60$ cells ($V_{oc}/\text{cell} \approx 0.617\text{ V}$).
- Single-diode parameters: $R_s = 0.28\,\Omega$, $R_{sh} = 250\,\Omega$, ideality factor $a = 1.05$, $\alpha_{Isc} = +0.05\%/^\circ\text{C}$, $\beta_{Voc} = -0.32\%/^\circ\text{C}$.

### 4.2 DC-Link Voltage & Grid Operating Point
- Nominal DC-link voltage: $V_{dc} = \mathbf{48.0\text{ V}}$.
- Grid: $V_{g,\text{rms}} = \mathbf{24.0\text{ V}}$, $f_g = \mathbf{50\text{ Hz}}$ ($\omega_g = 2\pi \times 50 = 314.16\text{ rad/s}$).
- Peak grid voltage: $\hat{V}_g = \sqrt{2} \times 24.0 = \mathbf{33.94\text{ V}}$.
- Nominal inverter modulation index:
  $$m_a \approx \frac{\hat{V}_g}{V_{dc}} = \frac{33.94}{48.0} = \mathbf{0.707}$$
  This leaves ~29% voltage headroom above $\hat{V}_g$ to overcome filter impedance and DC-link ripple without over-modulation.
- Rated AC grid current (assuming $\eta \approx 0.94$, $P_{ac} \approx 188\text{ W}$):
  $$I_{g,\text{rms}} = \frac{188}{24.0} \approx \mathbf{7.83\text{ A}}, \qquad \hat{I}_g = \sqrt{2} \times 7.83 \approx \mathbf{11.08\text{ A}}$$

### 4.3 DC-DC Boost Converter ($f_{sw,b} = 20\text{ kHz}$)
- Nominal duty cycle at STC:
  $$D = 1 - \frac{V_{pv}}{V_{dc}} = 1 - \frac{30.0}{48.0} = \mathbf{0.375}$$
- Boost inductor $L_b$ for target inductor current ripple $\Delta I_{L,pp} = 20\%$ of $I_{mp}$ ($0.20 \times 6.7 = 1.34\text{ A}$):
  $$L_b = \frac{V_{pv} \cdot D}{f_{sw,b} \cdot \Delta I_{L,pp}} = \frac{30.0 \times 0.375}{20000 \times 1.34} = \frac{11.25}{26800} = 419.8\,\mu\text{H}$$
  **Selected value:** $L_b = \mathbf{470\,\mu\text{H}}$ (standard value; gives $\Delta I_{L,pp} = 1.20\text{ A} = 17.9\%$ of $I_{mp}$, ensuring Continuous Conduction Mode across 400–1000 W/m²), with $R_{Lb} = 0.03\,\Omega$.
- Input PV capacitor $C_{in}$ (target PV voltage ripple $\Delta V_{pv} \le 0.5\%$ of $30\text{ V} = 0.15\text{ V}$):
  $$C_{in} \ge \frac{\Delta I_{L,pp}}{8 \cdot f_{sw,b} \cdot \Delta V_{pv}} = \frac{1.20}{8 \times 20000 \times 0.15} = 50\,\mu\text{F}$$
  **Selected value:** $C_{in} = \mathbf{220\,\mu\text{F}}$ ($R_{Cin} = 0.05\,\Omega$) for stiff PV terminal voltage during P&O steps.

### 4.4 DC-Link Electrolytic Capacitor ($C_{dc,0}$ and $ESR_{dc,0}$)
In a single-phase inverter, instantaneous AC power pulsates at $2 f_g = 100\text{ Hz}$: $p_{ac}(t) = P_{ac}(1 - \cos(2\omega_g t))$. The DC-link capacitor absorbs the pulsating energy $\Delta E = P_{dc} / \omega_g$ every half-cycle of 100 Hz. Equating $\Delta E = C_{dc} V_{dc} \Delta V_{dc,pp}$ yields:
$$C_{dc} = \frac{P_{dc}}{2\pi f_g \cdot V_{dc} \cdot \Delta V_{dc,pp}}$$
For $P_{dc} = 200\text{ W}$, $f_g = 50\text{ Hz}$, $V_{dc} = 48\text{ V}$, and target $\Delta V_{dc,pp} = 4\%$ of $48\text{ V} = 1.92\text{ V}$:
$$C_{dc} = \frac{200}{314.16 \times 48 \times 1.92} = \frac{200}{28952.9} = \mathbf{6.91\text{ mF}}$$
- **Selected healthy value:** $C_{dc,0} = \mathbf{6.8\text{ mF}}$ ($6800\,\mu\text{F}$, squarely in the millifarad range as expected!).
- Capacitive reactance at 100 Hz: $X_C(100\text{ Hz}) = \frac{1}{2\pi (100)(6.8\times 10^{-3})} = \mathbf{0.234\,\Omega}$.
- Healthy initial ESR (typical 63–80 V, 6800 µF aluminum electrolytic bank): $ESR_{dc,0} = \mathbf{45\text{ m}\Omega}$ ($0.045\,\Omega$).
- **EOL targets:** $C_{\text{EOL}} = 0.80 \times 6.8\text{ mF} = \mathbf{5.44\text{ mF}}$; $ESR_{\text{EOL}} = 2.0 \times 45\text{ m}\Omega = \mathbf{90\text{ m}\Omega}$.
- **100 Hz Impedance Extraction Check:** $Z(100\text{ Hz}) = \frac{V_{dc}(2f_g)}{I_{cap}(2f_g)} = ESR - j\frac{1}{2\pi (2f_g) C}$. Since $ESR / X_C \approx 0.19$ (rising to $0.31$ at EOL), both the real part ($ESR$) and imaginary part ($-1/(\omega C)$) are cleanly separable via FFT!

### 4.5 Inverter Output LC Filter ($f_{sw,inv} = 10\text{ kHz}$, Unipolar SPWM)
- Unipolar SPWM doubles effective switching frequency to $20\text{ kHz}$ and halves switching step to $V_{dc}$. Maximum peak-to-peak inductor current ripple occurs at $m_a \sin\theta = 0.5$:
  $$\Delta I_{Lf,pp,\max} = \frac{V_{dc}}{4 \cdot L_f \cdot f_{sw,inv}}$$
  Targeting $\Delta I_{Lf,pp,\max} \le 15\%$ of $\hat{I}_g$ ($0.15 \times 11.08 = 1.66\text{ A}$):
  $$L_f \ge \frac{48}{4 \times 10000 \times 1.66} = 0.72\text{ mH}$$
  **Selected value:** $L_f = \mathbf{1.2\text{ mH}}$ ($R_{Lf} = 0.05\,\Omega$), giving $\Delta I_{Lf,pp,\max} = \mathbf{1.0\text{ A}}$ (~9% of peak current) and fundamental drop $\omega_g L_f I_{g,\text{rms}} = 2.95\text{ V}$.
- Filter capacitor $C_f$ (limit reactive power $Q_c \le 5\%$ of $200\text{ W} = 10\text{ VAR}$):
  $$C_{f,\max} = \frac{Q_c}{\omega_g V_{g,\text{rms}}^2} = \frac{10}{314.16 \times 24^2} = 55.3\,\mu\text{F}$$
  **Selected value:** $C_f = \mathbf{15\,\mu\text{F}}$, giving cutoff frequency:
  $$f_c = \frac{1}{2\pi\sqrt{L_f C_f}} = \frac{1}{2\pi\sqrt{1.2\times 10^{-3} \times 15\times 10^{-6}}} = \mathbf{1186\text{ Hz}}$$
  (more than $23\times$ above 50 Hz and nearly $17\times$ below the 20 kHz unipolar ripple frequency!) with $Q_c = 2.71\text{ VAR}$ (1.35% of rated power). Passive damping resistor $R_d = \mathbf{1.5\,\Omega}$ in series with $C_f$ damps resonance.

### 4.6 Control Loops & Electro-Thermal Network
- **P&O MPPT:** Update period $T_{mppt} = 2\text{ ms}$, duty step $\Delta D = 0.002$, clamped to $[0.10, 0.75]$, initialized at $D_0 = 0.375$.
- **Outer DC-Link Voltage PI:** Error $e_v = V_{dc} - V_{dc,\text{ref}}$ (positive error exports more power to grid). Gains $K_{p,v} = 0.45\text{ A/V}$, $K_{i,v} = 18.0\text{ A/(V}\cdot\text{s)}$ (~12 Hz bandwidth, safely below 100 Hz ripple so the loop does not inject 3rd-harmonic grid current).
- **Inner Current PR Controller:** $G_{PR}(s) = K_{p,i} + \frac{2 K_{r,i} \omega_c s}{s^2 + 2\omega_c s + \omega_g^2}$ with $K_{p,i} = 3.5\text{ V/A}$, $K_{r,i} = 250\text{ V/(A}\cdot\text{s)}$, $\omega_c = 5\text{ rad/s}$, plus grid voltage feedforward $v_g(t)$.
- **IGBT Foster RC Thermal Network:** $V_{ce0} = 1.10\text{ V}$, $R_{ce,0} = 40\text{ m}\Omega$ ($V_{ce,\text{on}}@10\text{ A} = 1.500\text{ V}$; $+5\%$ EOL $= 1.575\text{ V} \implies R_{ce,\text{EOL}} = 47.5\text{ m}\Omega$), $R_{th,jc,0} = 1.20\text{ K/W}$ ($+20\%$ EOL $= 1.44\text{ K/W}$), $C_{th,jc} = 0.02\text{ J/K}$ ($\tau_{jc} = 24\text{ ms}$ captures 50 Hz junction swing $\Delta T_j$), shared heatsink $R_{th,ha} = 2.0\text{ K/W}$, $C_{th,ha} = 0.08\text{ J/K}$ initialized at analytical steady state.
- **Solver:** `FixedStepDiscrete`, $T_s = 2\,\mu\text{s}$ ($500\text{ kHz}$), `powergui` in `Discrete` mode, $T_{\text{sim}} = 0.35\text{ s}$ (features from last 5 grid cycles $[0.25, 0.35]\text{ s}$).
