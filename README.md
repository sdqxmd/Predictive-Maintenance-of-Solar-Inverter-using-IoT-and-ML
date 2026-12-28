<!-- HEADER -->
<img width="100%" src="https://capsule-render.vercel.app/api?type=waving&color=0:0D1117,50:1D4ED8,100:F97316&height=120&section=header" alt="Blue and orange wave header" />

<h1 align="center">☀️ Predictive Maintenance of Solar Inverter</h1>

<h3 align="center">Using IoT &amp; Machine Learning</h3>

<p align="center">
  <b>MATLAB/Simulink · Data Generation · ML Training · Hardware · IoT</b>
</p>

<p align="center">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=21&duration=2800&pause=1200&color=38BDF8&center=true&vCenter=true&width=850&height=60&lines=Simulate+healthy+and+faulty+inverter+operation.;Generate+data.+Train+models.+Evaluate+predictions.;From+simulation+to+hardware+and+IoT+monitoring." alt="Animated introduction to simulation, data generation, machine learning, and hardware validation" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/PROJECT-Final_Year-6366F1?style=for-the-badge&labelColor=161B22" alt="Final-year project" />
  <img src="https://img.shields.io/badge/SIMULATION_%26_ML-Complete-10B981?style=for-the-badge&labelColor=161B22" alt="Simulation and machine learning complete" />
  <img src="https://img.shields.io/badge/NEXT-Hardware_%26_IoT-38BDF8?style=for-the-badge&labelColor=161B22" alt="Hardware and IoT planned after simulation validation" />
</p>

<p align="center">
  <a href="https://github.com/sdqxmd/Predictive-Maintenance-of-Solar-Inverter-using-IoT-and-ML/tree/main/Simulations%20and%20ML%20models">
    <img src="https://img.shields.io/badge/Simulation_%26_ML_Folder-1D4ED8?style=for-the-badge&logo=github&logoColor=white" alt="Browse the simulation and ML models folder" />
  </a>
  <a href="https://github.com/sdqxmd/Predictive-Maintenance-of-Solar-Inverter-using-IoT-and-ML/tree/main/Project%20Images">
    <img src="https://img.shields.io/badge/Project_Images-161B22?style=for-the-badge&logo=github&logoColor=F97316" alt="Browse project images" />
  </a>
</p>

<p align="center">
  <a href="#overview">Overview</a>
  &nbsp;•&nbsp;
  <a href="#simulation">Simulation</a>
  &nbsp;•&nbsp;
  <a href="#project-files">Project Files</a>
  &nbsp;•&nbsp;
  <a href="#dataset">Dataset</a>
  &nbsp;•&nbsp;
  <a href="#machine-learning">Machine Learning</a>
  &nbsp;•&nbsp;
  <a href="#live-dashboard"><b>Live Dashboard</b></a>
  &nbsp;•&nbsp;
  <a href="#hardware-iot">Hardware &amp; IoT</a>
  &nbsp;•&nbsp;
  <a href="#roadmap">Roadmap</a>
</p>

---

<!-- OVERVIEW -->
<a name="overview"></a>
<h2 align="center">🔍 Understanding Inverter Health Through Data</h2>

<p align="center">
  This final-year project develops
  <b>predictive maintenance for a solar inverter</b>
  through MATLAB/Simulink modeling, a simulation-generated ageing dataset,
  machine learning, and a planned hardware implementation with IoT monitoring.
</p>

<p align="center">
  A 200 W grid-tied inverter is aged in simulation from
  <b>healthy operation towards end of life</b>,
  and the resulting dataset is used to train and evaluate machine-learning models.
</p>

<p align="center">
  The study covers <b>DC-link capacitor degradation</b>
  and <b>IGBT wear-out</b>.
  An autoencoder detects anomalies, Random Forest classifies health state,
  and LSTM/GRU networks estimate the capacitor's remaining useful life.
</p>

<p align="center">
  <b>
    The simulation and ML workflow is complete.
    Hardware measurements and IoT monitoring are the next phase.
  </b>
</p>

---

<!-- PROJECT PHASES -->
<h2 align="center">🧭 Two Phases, One Connected Goal</h2>

<table align="center">
  <tr>
    <td width="50%" align="center" valign="top">
      <h3>🖥️ Phase 1 · Simulation &amp; ML</h3>
      <p>
        <img src="https://img.shields.io/badge/STATUS-COMPLETE-10B981?style=flat-square&labelColor=161B22" alt="Simulation and machine learning are complete" />
      </p>
      <p>
        Inverter model built and verified.<br />
        40 inverters aged in simulation.<br />
        2,043-row labeled dataset generated.<br />
        Models trained and tested on unseen inverters.
      </p>
      <p>
        <code>MATLAB</code>
        <code>Simulink</code>
        <code>Data Generation</code>
        <code>ML</code>
      </p>
    </td>
    <td width="50%" align="center" valign="top">
      <h3>🔌 Phase 2 · Hardware &amp; IoT</h3>
      <p>
        <img src="https://img.shields.io/badge/STATUS-PLANNED-6366F1?style=flat-square&labelColor=161B22" alt="Hardware and IoT are planned" />
      </p>
      <p>
        Develop the hardware prototype after simulation validation.<br />
        Acquire physical measurements.<br />
        Integrate networked monitoring and logging.<br />
        Evaluate models using hardware data.
      </p>
      <p>
        <code>Sensing</code>
        <code>Data Acquisition</code>
        <code>IoT</code>
        <code>Validation</code>
      </p>
    </td>
  </tr>
</table>

---

<!-- SIMULATION -->
<a name="simulation"></a>
<h2 align="center">⚡ Inside the MATLAB/Simulink Model</h2>

<p align="center">
  <a href="./Project%20Images/Final%20Simulation%20Model.png">
    <img src="./Project%20Images/Final%20Simulation%20Model.png" width="100%" alt="Final Simulink model: PV array, boost converter, DC-link capacitor, IGBT full bridge, LC filter and AC grid, with control and thermal subsystems" />
  </a>
</p>

<p align="center">
  <sub>
    Final simulation model · Click the image to inspect the full diagram ·
    <a href="./Project%20Images/Simulation%20Model%20Image.jpg">View the initial model</a>
  </sub>
</p>

<table align="center">
  <thead>
    <tr>
      <th align="center">Model Section</th>
      <th align="center">Role</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><b>☀️ PV Source</b></td>
      <td align="center">200 W single-diode PV array with irradiance and temperature inputs.</td>
    </tr>
    <tr>
      <td align="center"><b>🔋 DC–DC Boost Stage</b></td>
      <td align="center">20 kHz boost converter with Perturb &amp; Observe MPPT.</td>
    </tr>
    <tr>
      <td align="center"><b>⚡ DC Link</b></td>
      <td align="center">48 V bus with a 6.8 mF capacitor and 45 mΩ ESR, both of which age.</td>
    </tr>
    <tr>
      <td align="center"><b>🔄 Full-Bridge Inverter</b></td>
      <td align="center">Four IGBTs whose on-state and thermal resistance age.</td>
    </tr>
    <tr>
      <td align="center"><b>〰️ PWM Generation</b></td>
      <td align="center">10 kHz unipolar SPWM with PLL, DC-voltage, and current control loops.</td>
    </tr>
    <tr>
      <td align="center"><b>🔌 Output Filter &amp; Grid</b></td>
      <td align="center">Damped LC filter feeding a 24 V RMS, 50 Hz grid.</td>
    </tr>
    <tr>
      <td align="center"><b>📊 Measurements</b></td>
      <td align="center">Voltages, currents, ripple, THD, and IGBT and capacitor temperatures.</td>
    </tr>
  </tbody>
</table>

<h3 align="center">✅ Healthy Model Verification</h3>

<table align="center">
  <thead>
    <tr>
      <th align="center">Check at 1000 W/m², 25 °C</th>
      <th align="center">Result</th>
      <th align="center">Target</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center">MPPT tracking efficiency</td>
      <td align="center"><b>98.81%</b></td>
      <td align="center">&gt; 97%</td>
    </tr>
    <tr>
      <td align="center">DC-link voltage</td>
      <td align="center"><b>48.00 V</b></td>
      <td align="center">48 V ± 2 V</td>
    </tr>
    <tr>
      <td align="center">Grid current THD</td>
      <td align="center"><b>3.00%</b></td>
      <td align="center">&lt; 5%</td>
    </tr>
    <tr>
      <td align="center">Electrical efficiency</td>
      <td align="center"><b>92.94%</b></td>
      <td align="center">&gt; 80%</td>
    </tr>
    <tr>
      <td align="center">Estimated ESR</td>
      <td align="center"><b>45.6 mΩ</b></td>
      <td align="center">45.0 mΩ true value</td>
    </tr>
    <tr>
      <td align="center">Estimated capacitance</td>
      <td align="center"><b>6.83 mF</b></td>
      <td align="center">6.80 mF true value</td>
    </tr>
  </tbody>
</table>

<p align="center">
  <a href="./Project%20Images/Healthy%20Model%20Verification.png">
    <img src="./Project%20Images/Healthy%20Model%20Verification.png" width="85%" alt="Verification plots: PV curves, DC-link ripple, grid voltage and current, and temperatures" />
  </a>
</p>

<p align="center">
  <sub>Produced by <code>sanity_test_pv_inverter.m</code> in MATLAB R2024b.</sub>
</p>

---

<!-- PROJECT FILES -->
<a name="project-files"></a>
<h2 align="center">📂 Project Files &amp; Model Access</h2>

<p align="center">
  Project images and model files are organized in the folders below.
  The simulation and ML folder contains the complete workflow.
</p>

<table align="center">
  <thead>
    <tr>
      <th align="center">Folder / File</th>
      <th align="center">Purpose</th>
      <th align="center">Availability</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center">
        <a href="https://github.com/sdqxmd/Predictive-Maintenance-of-Solar-Inverter-using-IoT-and-ML/tree/main/Project%20Images">
          <b>Project Images</b>
        </a>
      </td>
      <td align="center">
        Simulation screenshots and project visuals.
      </td>
      <td align="center">
        🟢 Available
      </td>
    </tr>
    <tr>
      <td align="center">
        <a href="https://github.com/sdqxmd/Predictive-Maintenance-of-Solar-Inverter-using-IoT-and-ML/tree/main/Simulations%20and%20ML%20models">
          <b>Simulations and ML models</b>
        </a>
      </td>
      <td align="center">
        Simulation files, dataset, ML models, documentation, and dashboard.
      </td>
      <td align="center">
        🟢 Available
      </td>
    </tr>
    <tr>
      <td align="center">
        <a href="./README.md"><b>README.md</b></a>
      </td>
      <td align="center">
        Project overview, development stages, and documentation.
      </td>
      <td align="center">
        🟢 Available
      </td>
    </tr>
  </tbody>
</table>

<h3 align="center">🧩 Contents of the Models Folder</h3>

<table align="center">
  <thead>
    <tr>
      <th align="center">Folder</th>
      <th align="center">Contents</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><a href="./Simulations%20and%20ML%20models/matlab"><b>matlab</b></a></td>
      <td align="center">Simulink model, parameters, ageing engine, verification, and dataset generator</td>
    </tr>
    <tr>
      <td align="center"><a href="./Simulations%20and%20ML%20models/python"><b>python</b></a></td>
      <td align="center">Executed notebook, <code>dataset.csv</code>, trained models, and result plots</td>
    </tr>
    <tr>
      <td align="center"><a href="./Simulations%20and%20ML%20models/docs"><b>docs</b></a></td>
      <td align="center">Design calculations and step-by-step run guide</td>
    </tr>
    <tr>
      <td align="center"><a href="./Simulations%20and%20ML%20models/dashboard"><b>dashboard</b></a></td>
      <td align="center">Interactive browser dashboard that can load <code>dataset.csv</code></td>
    </tr>
  </tbody>
</table>

<h3 align="center">▶️ How to Run</h3>

**MATLAB** (with Simulink and Simscape Electrical), from the `matlab` folder:

```matlab
params_pv_inverter
sanity_test_pv_inverter        % verify the healthy model
RUN_MODE = 'QUICK';            % use 'FULL' for all 40 inverters
generate_dataset               % writes a new dataset.csv in this folder
```

**Python**, from the `python` folder:

```bash
pip install -r requirements.txt
jupyter notebook solar_inverter_pdm.ipynb
```

The dataset is already included, so the notebook runs without MATLAB.
To use newly generated data, copy `dataset.csv` from `matlab` to `python`.

**Dashboard**: open the [live Solar Inverter Health Monitor](#live-dashboard) and select **Upload dataset.csv**.
It shows six demo inverters until a dataset is loaded. To use it from your computer, download and open `dashboard/index.html`.

<p align="center">
  <a href="https://github.com/sdqxmd/Predictive-Maintenance-of-Solar-Inverter-using-IoT-and-ML/tree/main/Simulations%20and%20ML%20models">
    <img src="https://img.shields.io/badge/Open_Simulation_%26_ML_Folder-1D4ED8?style=for-the-badge&logo=github&logoColor=white" alt="Open the simulation and ML models folder" />
  </a>
</p>

<p align="center">
  <sub>
    Saved models were created with Python 3.14, scikit-learn 1.10, and PyTorch 2.16.
    Re-run the notebook to rebuild them for other versions.
  </sub>
</p>

---

<!-- FAULT STUDIES -->
<h2 align="center">🩺 What Was Investigated?</h2>

<table align="center">
  <tr>
    <td width="33%" align="center" valign="top">
      <h3>🟢 Healthy Operation</h3>
      <p>
        Reference behavior across 400–1000 W/m² irradiance
        and 15–45 °C ambient temperature.
      </p>
    </td>
    <td width="33%" align="center" valign="top">
      <h3>🟡 Capacitor Degradation</h3>
      <p>
        Electrolyte ageing by the Arrhenius 10 °C rule.
        End of life: capacitance down 20% or ESR doubled.
      </p>
    </td>
    <td width="33%" align="center" valign="top">
      <h3>🔴 IGBT Wear-Out</h3>
      <p>
        Bond-wire and solder fatigue by the Coffin–Manson law.
        End of life: on-state voltage up 5% or thermal resistance up 20%.
      </p>
    </td>
  </tr>
</table>

<p align="center">
  <b>Research question:</b>
  Which measurable changes help distinguish normal operating variation
  from developing faults?
</p>

<p align="center">
  <b>Finding:</b>
  estimated capacitance (−0.97), IGBT on-state voltage (+0.96), and estimated ESR (+0.96)
  track ageing most consistently, by average Spearman correlation with operating hours
  across the training inverters.
</p>

<p align="center">
  <a href="./Simulations%20and%20ML%20models/python/plots/partC_feature_importance.png">
    <img src="./Simulations%20and%20ML%20models/python/plots/partC_feature_importance.png" width="85%" alt="Random Forest feature importance, led by estimated ESR and capacitance" />
  </a>
</p>

---

<!-- DATASET -->
<a name="dataset"></a>
<h2 align="center">🗂️ Building the Dataset in MATLAB</h2>

<p align="center">
  <b>Simulation is also the project's data source.</b>
</p>

<p align="center">
  The dataset holds <b>2,043 snapshots from 40 simulated inverters</b>
  and 26 columns: 15 measurable model inputs, 3 identifiers, and 8 ground-truth values.
  Each snapshot runs the Simulink model at a random operating condition,
  then the ageing engine advances the inverter by 850 equivalent hours.
</p>

<h3 align="center">Dataset Coverage</h3>

<table align="center">
  <thead>
    <tr>
      <th align="center">Category</th>
      <th align="center">Coverage</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><b>Operating Conditions</b></td>
      <td align="center">Irradiance of 400–1000 W/m² and ambient temperature of 15–45 °C.</td>
    </tr>
    <tr>
      <td align="center"><b>System Condition</b></td>
      <td align="center">Healthy (787), capacitor degraded (135), IGBT degraded (436), both degraded (685).</td>
    </tr>
    <tr>
      <td align="center"><b>Time-Series Signals</b></td>
      <td align="center">Up to 55 snapshots per inverter, each summarizing five 50 Hz cycles.</td>
    </tr>
    <tr>
      <td align="center"><b>Features</b></td>
      <td align="center">Ripple, estimated ESR and capacitance, on-state voltage, temperatures, THD, efficiency, and power.</td>
    </tr>
    <tr>
      <td align="center"><b>Labels &amp; Metadata</b></td>
      <td align="center">Inverter ID, hours, true component values, damage, health state, and remaining life.</td>
    </tr>
  </tbody>
</table>

<h3 align="center">Data Preparation Workflow</h3>

1. Create an inverter with random manufacturing tolerances.
2. Run the Simulink model at a random operating condition.
3. Add sensor noise and extract the measurable features.
4. Record the health label and true component values.
5. Advance capacitor and IGBT damage, then repeat.
6. Split the data by inverter: 28 for training, 6 for validation, 6 for testing.

<p align="center">
  <b>
    No inverter appears in more than one split,
    and true component values are never used as model inputs.
  </b>
</p>

---

<!-- MACHINE LEARNING -->
<a name="machine-learning"></a>
<h2 align="center">🧠 From Inverter Signals to Machine Learning</h2>

<p align="center">
  Every result below comes from the executed notebook
  and is measured on <b>six inverters the models never saw</b>.
</p>

<h3 align="center">🚨 Anomaly Detection</h3>

<table align="center">
  <thead>
    <tr>
      <th align="center">Method</th>
      <th align="center">False-Alarm Rate</th>
      <th align="center">Inverters Detected</th>
      <th align="center">Average Lead Time</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><b>Autoencoder</b></td>
      <td align="center">1.87%</td>
      <td align="center">6 / 6</td>
      <td align="center">16,292 h</td>
    </tr>
    <tr>
      <td align="center">Isolation Forest</td>
      <td align="center">1.87%</td>
      <td align="center">6 / 6</td>
      <td align="center">12,750 h</td>
    </tr>
    <tr>
      <td align="center">One-Class SVM</td>
      <td align="center">4.67%</td>
      <td align="center">5 / 6</td>
      <td align="center">9,010 h</td>
    </tr>
  </tbody>
</table>

<h3 align="center">🌳 Health-State Classification</h3>

<table align="center">
  <thead>
    <tr>
      <th align="center">Model</th>
      <th align="center">Test Accuracy</th>
      <th align="center">Test F1 (macro)</th>
      <th align="center">Cross-Validation F1</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><b>Random Forest</b></td>
      <td align="center">75.2%</td>
      <td align="center">0.701</td>
      <td align="center">0.606</td>
    </tr>
    <tr>
      <td align="center">SVM (RBF)</td>
      <td align="center">56.5%</td>
      <td align="center">0.538</td>
      <td align="center">0.452</td>
    </tr>
    <tr>
      <td align="center">MLP</td>
      <td align="center">68.0%</td>
      <td align="center">0.452</td>
      <td align="center">0.455</td>
    </tr>
  </tbody>
</table>

<p align="center">
  <a href="./Simulations%20and%20ML%20models/python/plots/partC_confusion_matrices.png">
    <img src="./Simulations%20and%20ML%20models/python/plots/partC_confusion_matrices.png" width="100%" alt="Confusion matrices for Random Forest, SVM and MLP" />
  </a>
</p>

<h3 align="center">⏳ Remaining Useful Life of the Capacitor</h3>

<table align="center">
  <thead>
    <tr>
      <th align="center">Model</th>
      <th align="center">RMSE</th>
      <th align="center">MAE</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><b>LSTM</b></td>
      <td align="center">3,725 h</td>
      <td align="center">3,157 h</td>
    </tr>
    <tr>
      <td align="center">GRU</td>
      <td align="center">3,880 h</td>
      <td align="center">3,311 h</td>
    </tr>
    <tr>
      <td align="center">Random Forest</td>
      <td align="center">4,497 h</td>
      <td align="center">3,656 h</td>
    </tr>
    <tr>
      <td align="center">Health-index extrapolation</td>
      <td align="center">23,205 h</td>
      <td align="center">19,085 h</td>
    </tr>
  </tbody>
</table>

<p align="center">
  <a href="./Simulations%20and%20ML%20models/python/plots/partD_rul_trajectories.png">
    <img src="./Simulations%20and%20ML%20models/python/plots/partD_rul_trajectories.png" width="100%" alt="Predicted and true remaining useful life for three test inverters" />
  </a>
</p>

<h3 align="center">💰 Maintenance Policy Comparison</h3>

<table align="center">
  <thead>
    <tr>
      <th align="center">Policy</th>
      <th align="center">Unplanned Failures</th>
      <th align="center">Cost per 10,000 h</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><b>Fixed interval (40,800 h)</b></td>
      <td align="center">2 / 6</td>
      <td align="center">₹838</td>
    </tr>
    <tr>
      <td align="center">Predictive (LSTM)</td>
      <td align="center">4 / 6</td>
      <td align="center">₹1,136</td>
    </tr>
    <tr>
      <td align="center">Run to failure</td>
      <td align="center">6 / 6</td>
      <td align="center">₹1,546</td>
    </tr>
  </tbody>
</table>

<p align="center">
  Predictive maintenance cost 27% less than running to failure,
  but <b>fixed-interval replacement was cheaper</b> in this test.
  For four of the six inverters, the LSTM never predicted less than the 2,500 h alert threshold.
  Costs are assumed: ₹1,500 planned and ₹6,500 unplanned.
</p>

---

<!-- LIVE DASHBOARD -->
<a name="live-dashboard"></a>
<h2 align="center">🖥️ Try the Live Dashboard</h2>

<p align="center">
  <b>Solar Inverter Health Monitor</b> runs in your browser, with nothing to install.
</p>

<p align="center">
  <a href="https://sdqxmd.github.io/Predictive-Maintenance-of-Solar-Inverter-using-IoT-and-ML/">
    <img src="./Project%20Images/Live%20Dashboard.png" width="90%" alt="Solar Inverter Health Monitor dashboard with ageing controls, health state, and DC-link and grid waveforms" />
  </a>
</p>

<p align="center">
  <a href="https://sdqxmd.github.io/Predictive-Maintenance-of-Solar-Inverter-using-IoT-and-ML/">
    <img src="https://img.shields.io/badge/▶_OPEN_LIVE_DASHBOARD-F97316?style=for-the-badge" height="42" alt="Open the live dashboard" />
  </a>
</p>

<p align="center">
  Age the capacitor and IGBTs, explore the inverter dataset, and compare maintenance costs.<br />
  <sub>Interactive demonstration based on simulation formulas. It is not connected to a physical inverter.</sub>
</p>

---

<!-- LIMITATIONS -->
<h2 align="center">📏 Limitations</h2>

- All data is simulated, with accelerated ageing constants. No hardware data has been used.
- **20 of the 40 inverters reached the 55-snapshot limit before capacitor end of life.** Their remaining life is labeled as zero at the last snapshot, so it is understated. This affects the remaining-life, lead-time, and cost results.
- Because many inverters share that cut-off, simply assuming a 45,900 h life gives a lower MAE (2,978 h) than the LSTM. The remaining-life results are therefore preliminary.
- **IGBT damage has no upper limit in the ageing model.** As a result, 167 rows from 11 inverters contain physically impossible IGBT voltages or temperatures. They distort feature scaling and hide the IGBT voltage signal from the models. In a separate check without those rows, Random Forest accuracy on the remaining test rows rose from 73% to 86%.
- Six test inverters is a small sample, so results may change with a different split.

---

<!-- WORKFLOW -->
<h2 align="center">🔄 How the Project Develops</h2>

```mermaid
flowchart TD
    A["MATLAB / Simulink model"] --> B["Healthy operating runs"]
    A --> C["Ageing scenarios"]

    B --> D["Labeled simulation dataset"]
    C --> D

    D --> E["ML training and evaluation"]
    E --> F{"Validation criteria met?"}

    F -->|Refine| A
    F -->|Yes| G["Hardware measurements — planned"]

    G --> H["IoT monitoring — planned"]
    G -.->|Compare and retrain| E
```

<p align="center">
  Simulation and ML validation guide the transition to hardware.
  Hardware measurements will then support further model evaluation and refinement.
</p>

---

<!-- HARDWARE AND IOT -->
<a name="hardware-iot"></a>
<h2 align="center">📡 Next Phase: Hardware &amp; IoT</h2>

<p align="center">
  With the simulation and ML workflow complete, hardware implementation comes next.
  This phase will extend the study to physical measurements
  and investigate how the developed models perform on measured data.
</p>

<table align="center">
  <thead>
    <tr>
      <th align="center">Planned Area</th>
      <th align="center">Purpose</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><b>🔌 Inverter Prototype</b></td>
      <td align="center">Establish a physical platform for experimental validation.</td>
    </tr>
    <tr>
      <td align="center"><b>📏 Sensing &amp; Acquisition</b></td>
      <td align="center">Collect relevant electrical measurements and operating information.</td>
    </tr>
    <tr>
      <td align="center"><b>🗃️ Measurement Logging</b></td>
      <td align="center">Record timestamped data for analysis and comparison with simulation.</td>
    </tr>
    <tr>
      <td align="center"><b>🌐 IoT Connectivity</b></td>
      <td align="center">Transfer measurements and condition information for remote monitoring.</td>
    </tr>
    <tr>
      <td align="center"><b>📊 Monitoring Interface</b></td>
      <td align="center">Visualize measurements, trends, and model outputs.</td>
    </tr>
    <tr>
      <td align="center"><b>🧪 Model Validation</b></td>
      <td align="center">Compare predictions with experimental observations and refine models where required.</td>
    </tr>
  </tbody>
</table>

<p align="center">
  Hardware components, communication choices, and deployment details
  will be documented during this phase.
</p>

---

<!-- TOOLS -->
<h2 align="center">🛠️ Tools &amp; Methods</h2>

<table align="center">
  <thead>
    <tr>
      <th align="center">Tool / Method</th>
      <th align="center">Role in the Project</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><b>MATLAB</b></td>
      <td align="center">Ageing engine, feature extraction, and dataset generation.</td>
    </tr>
    <tr>
      <td align="center"><b>Simulink</b></td>
      <td align="center">Inverter power stage, control, and electro-thermal modeling.</td>
    </tr>
    <tr>
      <td align="center"><b>Signal Analysis</b></td>
      <td align="center">100 Hz FFT estimation of ESR and capacitance, plus THD.</td>
    </tr>
    <tr>
      <td align="center"><b>Random Forest</b></td>
      <td align="center">Health-state classification and a remaining-life baseline.</td>
    </tr>
    <tr>
      <td align="center"><b>LSTM</b></td>
      <td align="center">Remaining-life estimation from six-snapshot windows.</td>
    </tr>
    <tr>
      <td align="center"><b>Python</b></td>
      <td align="center">Model training and evaluation with scikit-learn and PyTorch.</td>
    </tr>
    <tr>
      <td align="center"><b>Hardware &amp; IoT</b></td>
      <td align="center">Planned physical validation, data acquisition, and remote monitoring.</td>
    </tr>
  </tbody>
</table>

---

<!-- ROADMAP -->
<a name="roadmap"></a>
<h2 align="center">🚧 Project Roadmap</h2>

- [x] Develop an initial MATLAB/Simulink solar inverter model.
- [x] Add the simulation model image to the repository.
- [x] Create a dedicated simulation and ML models folder.
- [x] Upload simulation models and supporting scripts.
- [x] Verify the healthy model at standard test conditions.
- [x] Expand and document the healthy and degraded simulation dataset.
- [x] Complete ML training experiments and model comparisons.
- [x] Upload ML code, saved models, and execution instructions.
- [x] Evaluate models using independent simulation runs.
- [x] Investigate RUL estimation using simulated degradation data.
- [ ] Limit IGBT damage, simulate every capacitor to end of life, then retrain.
- [ ] Develop the hardware prototype.
- [ ] Integrate IoT data logging and monitoring.
- [ ] Evaluate and refine models using hardware measurements.
- [x] Publish results and reproducibility details.

<p align="center">
  <b>Current focus:</b>
  improving the remaining-life data and preparing for hardware and IoT.
</p>

---

<!-- LEARNING OUTCOMES -->
<h2 align="center">📚 Learning Through the Project</h2>

<table align="center">
  <tr>
    <td width="50%" align="center" valign="top">
      <h3>⚡ Power Electronics &amp; Modeling</h3>
      <p>
        Solar inverter operation<br />
        DC–DC conversion and PWM<br />
        Simulation-based fault studies<br />
        RMS, THD, and waveform analysis
      </p>
    </td>
    <td width="50%" align="center" valign="top">
      <h3>🧠 Data &amp; Intelligent Monitoring</h3>
      <p>
        Simulation-generated datasets<br />
        Feature extraction and sequence modeling<br />
        ML training and evaluation<br />
        Hardware measurements and IoT integration
      </p>
    </td>
  </tr>
</table>

---

<!-- COLLABORATION -->
<h2 align="center">🤝 Ideas, Feedback &amp; Collaboration</h2>

<p align="center">
  Suggestions are welcome on inverter modeling, fault representation,
  dataset design, ML evaluation, and hardware validation.
</p>

<p align="center">
  When discussing an experiment, include the operating conditions,
  model settings, observed behavior, and relevant plots or data.
</p>

<p align="center">
  <a href="https://github.com/sdqxmd/Predictive-Maintenance-of-Solar-Inverter-using-IoT-and-ML/issues">
    <img src="https://img.shields.io/badge/Share_an_Idea-1D4ED8?style=for-the-badge&logo=github&logoColor=white" alt="Share an idea through GitHub issues" />
  </a>
</p>

---

<!-- AUTHORS -->
<a name="authors"></a>
<h2 align="center">👨‍💻 Project Team</h2>

<p align="center">
  This project was developed jointly by <b>Mohammad Sadique</b> and <b>Salman Abidi</b>.
</p>

<table align="center">
  <tr>
    <td width="50%" align="center" valign="top">
      <h3>Mohammad Sadique</h3>
      <p>Electrical Engineering · Jamia Millia Islamia, New Delhi</p>
      <p>
        <a href="https://github.com/sdqxmd"><img src="https://img.shields.io/badge/GitHub-161B22?style=for-the-badge&logo=github&logoColor=38BDF8" alt="Mohammad Sadique on GitHub" /></a>
        <a href="https://www.linkedin.com/in/mdsdq/"><img src="https://img.shields.io/badge/LinkedIn-0A66C2?style=for-the-badge" alt="Mohammad Sadique on LinkedIn" /></a>
        <a href="mailto:mohdsadique6970942@gmail.com"><img src="https://img.shields.io/badge/Email-1D4ED8?style=for-the-badge&logo=gmail&logoColor=white" alt="Email Mohammad Sadique" /></a>
      </p>
    </td>
    <td width="50%" align="center" valign="top">
      <h3>Salman Abidi</h3>
      <p>Project partner</p>
      <p>
        <a href="https://github.com/abdisalman110"><img src="https://img.shields.io/badge/GitHub-161B22?style=for-the-badge&logo=github&logoColor=F97316" alt="Salman Abidi on GitHub" /></a>
      </p>
    </td>
  </tr>
</table>

---

<!-- COPYRIGHT -->
<a name="copyright"></a>
<h2 align="center">📜 Copyright &amp; Use</h2>

<p align="center">
  <b>Copyright © 2026 Mohammad Sadique and Salman Abidi. All rights reserved.</b>
</p>

<p align="center">
  This covers the original simulation model, code, dataset, and documentation in this repository.<br />
  Please ask for permission before reusing them, and credit both authors when referring to this work.
</p>

<p align="center">
  <sub>
    MATLAB, Simulink, Python libraries, and other third-party tools
    belong to their respective owners.
  </sub>
</p>

---

<h3 align="center">⭐ Follow the Project as It Develops</h3>

<p align="center">
  Star the repository if you are interested in
  solar inverter monitoring and predictive-maintenance research.
</p>

<p align="center">
  <a href="https://github.com/sdqxmd/Predictive-Maintenance-of-Solar-Inverter-using-IoT-and-ML">
    <img src="https://img.shields.io/badge/Star_This_Project-F97316?style=for-the-badge&logo=github&logoColor=161B22" alt="Star this project on GitHub" />
  </a>
</p>

<p align="center">
  <b>Simulate the system. Learn from the data. Validate with hardware.</b>
</p>

<!-- FOOTER -->
<img width="100%" src="https://capsule-render.vercel.app/api?type=waving&color=0:0D1117,50:1D4ED8,100:F97316&height=90&section=footer" alt="Blue and orange wave footer" />
