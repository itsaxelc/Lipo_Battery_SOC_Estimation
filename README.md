# LiPo Battery Management System (BMS)
## State of Charge Estimation Using an Extended Kalman Filter

<p align="center">
  <b>MATLAB | Simulink | Battery Modeling | State Estimation</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/MATLAB-R2018a-orange?logo=mathworks" />
  <img src="https://img.shields.io/badge/Simulink-9.1-blue?logo=mathworks" />
  <img src="https://img.shields.io/badge/Model-Thevenin%201--RC-green" />
  <img src="https://img.shields.io/badge/Algorithm-EKF-purple" />
  <img src="https://img.shields.io/badge/Status-Simulation%20Complete-success" />
</p>

---

## 1. Project Overview

This project focuses on modeling a Lithium-Polymer (LiPo) battery and developing State of Charge (SOC) estimation algorithms for Battery Management System (BMS) applications.

A **3S LiPo battery pack (11.1 V, 2200 mAh)** is modeled using a first-order Thevenin equivalent circuit. Two SOC estimation approaches are implemented and evaluated:

- **Coulomb Counting (CC):** Current integration-based SOC estimation.
- **Extended Kalman Filter (EKF):** Nonlinear state estimation combining battery dynamics and terminal voltage measurements.

The project investigates estimation accuracy, robustness to measurement noise, initial SOC uncertainty, and battery model parameter variations.

The complete simulation workflow is developed using MATLAB and Simulink.

## 2. Project Architecture

The project is organized around three main components:

1. **Battery modeling:** A discrete-time first-order Thevenin equivalent circuit.
2. **SOC estimation:** Coulomb Counting and a two-state Extended Kalman Filter.
3. **Simulation and validation:** MATLAB reference implementation and Simulink model comparison.

### Simulink Model Architecture

![Simulink Architecture](Results/Figures/01_Simulink_architecture.png)

## 3. Battery Specifications and Modeling

### 3.1 Battery Specifications

The modeled battery is a commercial 3S LiPo pack.

| Parameter | Value |
|---|---:|
| Battery chemistry | Lithium Polymer |
| Number of cells | 3S |
| Nominal voltage | 11.1 V |
| Maximum voltage | 12.6 V |
| Nominal capacity | 2.2 Ah |
| Advertised discharge rate | 50C |
| Simulation temperature | 25 °C |
| Initial SOC | 90% |
| Simulation duration | 3600 s |
| Sampling period | 1 s |

**Parameter provenance:** Nominal voltage, capacity, and advertised discharge rate are based on the product listing. Equivalent circuit parameters and the OCV-SOC relationship are provisional engineering assumptions, not experimentally identified battery characteristics.

### 3.2 First-Order Thevenin Equivalent Circuit

The battery is represented by an open-circuit voltage source, an ohmic resistance, and one parallel RC polarization branch.

The model contains:

- $OCV(SOC)$: Open-circuit voltage.
- $R_0$: Internal ohmic resistance.
- $R_1$: Polarization resistance.
- $C_1$: Polarization capacitance.
- $V_{RC}$: Polarization voltage.

| Parameter | Pack Value |
|---|---:|
| $R_0$ | 19.5 mΩ |
| $R_1$ | 11.25 mΩ |
| $C_1$ | 833.33 F |
| Time constant $\tau=R_1C_1$ | 9.375 s |

These values are provisional model parameters and are not experimental measurements.

### 3.3 State Equations

The state vector is defined as:

$$
x_k =
\begin{bmatrix}
SOC_k \\
V_{RC,k}
\end{bmatrix}
$$

The discrete-time SOC equation is:

$$
SOC_{k+1}=SOC_k-\frac{\eta I_k T_s}{Q}
$$

The polarization voltage is modeled as:

$$
V_{RC,k+1}=aV_{RC,k}+R_1(1-a)I_k
$$

where:

$$
a=e^{-\frac{T_s}{R_1C_1}}
$$

The terminal voltage is calculated as:

$$
V_t=OCV(SOC)-R_0I-V_{RC}
$$

**Sign convention:** Positive current corresponds to battery discharge; negative current corresponds to charging.

### 3.4 OCV-SOC Relationship

A lookup table is used to represent the nonlinear relationship between open-circuit voltage and SOC.

The OCV values are based on a generic LiPo voltage profile and are used as provisional simulation data. Linear interpolation is applied between lookup table points.

## 4. Discharge Profiles

A dynamic discharge profile is used to evaluate the battery model and SOC estimation algorithms.

| Time interval | Current |
|---|---:|
| 0–600 s | 1.0 A |
| 600–1200 s | 3.0 A |
| 1200–1800 s | 0.5 A |
| 1800–2400 s | 4.0 A |
| 2400–3600 s | 1.5 A |

Simulation characteristics:

- Total duration: 3600 s.
- Sampling period: 1 s.
- Total samples: 3601.
- Initial SOC: 90%.
- Final reference SOC: approximately 2.88%.

### Current Profile

![Current Profile](Results/Figures/05_Current_Profile.png)

## 5. SOC Estimation Algorithms

### 5.1 Coulomb Counting

Coulomb Counting estimates SOC by integrating the measured battery current over time.

$$
SOC_k=SOC_{k-1}-\frac{\eta I_{k-1}\Delta t}{Q}
$$

This method is computationally simple but sensitive to current measurement bias, capacity uncertainty, and initial SOC errors.

### 5.2 Extended Kalman Filter (EKF)

The EKF combines the battery state equations with terminal voltage measurements to correct the estimated state.

The state vector contains:

$$
x_k =
\begin{bmatrix}
SOC_k \\
V_{RC,k}
\end{bmatrix}
$$

The state transition Jacobian is:

$$
F =
\begin{bmatrix}
1 & 0 \\
0 & a
\end{bmatrix}
$$

The voltage observation function is:

$$
h(x_k,I_k)=OCV(SOC_k)-R_0I_k-V_{RC,k}
$$

The observation Jacobian is:

$$
H_k =
\begin{bmatrix}
\frac{dOCV}{dSOC} & -1
\end{bmatrix}
$$

The EKF performs prediction and measurement correction steps to estimate SOC and polarization voltage.

The implementation uses a Joseph-form covariance update to improve numerical stability.

## 6. Simulation Results

### 6.1 Battery Model Response

**SOC Response**

![SOC Response](Results/Figures/02_SOC_Response.png)

**RC Polarization Voltage**

![RC Polarization](Results/Figures/03_RC_Polarization.png)

**Terminal Voltage**

![Terminal Voltage](Results/Figures/04_Terminal_Voltage.png)

### 6.2 MATLAB and Simulink Validation

The battery model is implemented independently in MATLAB and Simulink using the same current profile and battery parameters.

| Compared variable | MAE |
|---|---:|
| SOC | 0 |
| OCV | 0 V |
| Current | 0 A |
| RC polarization voltage | $2.38 \times 10^{-8}$ V |
| Terminal voltage | $2.38 \times 10^{-8}$ V |

The maximum terminal voltage discrepancy is approximately:

$$
7.16 \times 10^{-8}\ V
$$

![MATLAB Simulink Validation](Results/Figures/06_Model_Validation.png)

These results demonstrate numerical consistency between the two implementations. They do not establish physical accuracy against a real battery.

### 6.3 Coulomb Counting Evaluation

The Coulomb Counting implementation is evaluated under ideal conditions and different sources of uncertainty.

**Ideal validation**

![Coulomb Counting Validation](Results/Figures/07_Coulomb_Counting_Validation.png)

**Current measurement bias**

![Coulomb Counting Bias](Results/Figures/07_Coulomb_Counting_Bias_Analysis.png)

**Initial SOC bias**

![Coulomb Counting Initial SOC Bias](Results/Figures/07_Coulomb_Counting_Initial_SOC_Bias.png)

**Battery capacity uncertainty**

![Coulomb Counting Capacity Uncertainty](Results/Figures/07_Coulomb_Counting_Battery_Capacity_Uncertainty_Analysis.png)

### 6.4 EKF Performance Evaluation

**SOC Estimation Comparison**

![EKF SOC Comparison](Results/Figures/08_EKF_SOC_Comparison.png)

Under ideal simulated conditions, both Coulomb Counting and EKF achieve zero SOC error because the reference and estimation conditions use the same model parameters and synthetic data.

**Robustness to Initial SOC Error and Voltage Noise**

The robustness test introduces:

- True initial SOC: 90%.
- Estimated initial SOC: 85%.
- Initial SOC error: 5 percentage points.
- Voltage measurement noise standard deviation: 10 mV.
- Random seed: 1.

| Metric | Coulomb Counting | EKF |
|---|---:|---:|
| MAE | 5.0000% | 0.078799% |
| RMSE | 5.0000% | 0.130164% |
| Maximum error | 5.0000% | 5.0000% |

The EKF progressively corrects the initial SOC offset through voltage feedback, whereas Coulomb Counting maintains the initial estimation error.

The EKF maximum error occurs at the initial sample, before the voltage-based correction takes effect.

![EKF Robustness](Results/Figures/09_EKF_Robustness.png)

**Innovation Analysis**

![EKF Innovation](Results/Figures/10_EKF_Innovation.png)

**Kalman Gain Evolution**

![EKF Kalman Gain](Results/Figures/11_EKF_Kalman_Gain.png)

### 6.5 EKF Parameter Sensitivity

The EKF is evaluated under three independent parameter perturbations.

| Perturbed parameter | Uncertainty | MAE | RMSE | Maximum error |
|---|---:|---:|---:|---:|
| Capacity $Q$ | +10% | 0.058634% | 0.081068% | 0.213808% |
| Ohmic resistance $R_0$ | +20% | 0.490182% | 0.666809% | 1.720988% |
| Polarization resistance $R_1$ | +20% | 0.282306% | 0.382183% | 0.990052% |

**Capacity Sensitivity**

![EKF Capacity Sensitivity](Results/Figures/13_EKF_Capacity_Sensitivity.png)

**Ohmic Resistance Sensitivity**

![EKF R0 Sensitivity](Results/Figures/14_EKF_R0_Sensitivity.png)

**Polarization Resistance Sensitivity**

![EKF R1 Sensitivity](Results/Figures/15_EKF_R1_Sensitivity.png)

**Overall Parameter Sensitivity Comparison**

![EKF Parameter Sensitivity](Results/Figures/16_EKF_Parameter_Sensitivity.png)

The results indicate that the EKF is affected by errors in the equivalent circuit parameters. The $R_0$ perturbation produces the largest estimation error among the three tested scenarios.

**Note:** The parameter perturbations have different magnitudes, so these results should not be interpreted as a normalized sensitivity ranking. Metrics are calculated over valid EKF samples only.

## 7. Project Structure

```text
LiPo_Battery_SOC_Estimation/
│
├── Algorithms/
│   ├── coulomb_counting.m
│   ├── ekf_parameters.m
│   ├── ekf_soc_estimation.m
│   ├── plot_ekf_diagnostics.m
│   ├── plot_ekf_results.m
│   ├── plot_ekf_robustness.m
│   ├── test_coulomb_counting.m
│   ├── test_ekf_robustness.m
│   ├── test_ekf_single_step.m
│   └── test_ekf_soc_estimation.m
│
├── MATLAB/
│   ├── battery_model_1RC.m
│   ├── battery_parameters.m
│   ├── generate_current_profile.m
│   └── generate_validation_figures.m
│
├── Simulink/
│   └── battery_1RC.slx
│
├── Results/
│   └── Figures/
│       ├── 01_Simulink_architecture.png
│       ├── 02_SOC_Response.png
│       ├── 03_RC_Polarization.png
│       ├── 04_Terminal_Voltage.png
│       ├── 05_Current_Profile.png
│       ├── 06_Model_Validation.png
│       ├── 07_Coulomb_Counting_*.png
│       ├── 08_EKF_SOC_Comparison.png
│       ├── 09_EKF_Robustness.png
│       ├── 10_EKF_Innovation.png
│       ├── 11_EKF_Kalman_Gain.png
│       ├── 12_EKF_Validation_Summary.png
│       ├── 13_EKF_Capacity_Sensitivity.png
│       ├── 14_EKF_R0_Sensitivity.png
│       ├── 15_EKF_R1_Sensitivity.png
│       └── 16_EKF_Parameter_Sensitivity.png
│
├── profiles/
│   ├── profile1.png
│   ├── profile1_graph.png
│   ├── profile2.png
│   ├── profile2_graph.png
│   ├── profile3.png
│   └── profile3_graph.png
│
├── LICENSE
├── README.md
├── Tables.docx
└── .gitignore
```

## 8. Getting Started

### Requirements

- MATLAB R2018a or later.
- Simulink 9.1 or compatible version.

### Clone the Repository

```bash
git clone https://github.com/itsaxelc/Lipo_Battery_SOC_Estimation.git
cd Lipo_Battery_SOC_Estimation
```

### Initialize the MATLAB Environment

Open MATLAB in the project root directory and execute:

```matlab
addpath('MATLAB')
addpath('Algorithms')
```

Initialize battery parameters and generate the current profile:

```matlab
battery_parameters
generate_current_profile
```

Run the MATLAB reference model:

```matlab
model_matlab = battery_model_1RC( ...
    battery, simulation, current_profile);
```

Prepare the current input for Simulink:

```matlab
current_input = timeseries( ...
    current_profile.current_A, ...
    current_profile.time_s);
```

Open the Simulink model:

```matlab
open_system('Simulink/battery_1RC.slx')
```

Run the model after confirming that the required workspace variables are available.

**Important:** The Simulink model uses the `current_input` workspace variable. Run the initialization scripts before starting the simulation.

## 9. Limitations

The current implementation is a simulation-based study and has several limitations:

- Battery equivalent circuit parameters have not been experimentally identified.
- The OCV-SOC relationship is based on a generic LiPo lookup table.
- Battery temperature is assumed constant at 25 °C.
- Cell-to-cell imbalance is not modeled.
- Battery aging and capacity degradation are not considered.
- Sensor characteristics are represented using simplified noise assumptions.
- No experimental validation has been performed on a physical battery.
- No embedded real-time implementation has been completed.

Consequently, the reported estimation errors characterize the simulated scenarios and should not be interpreted as experimentally demonstrated BMS accuracy.

## 10. Future Improvements

Potential extensions include:

1. Experimental characterization of the LiPo battery using controlled charge/discharge tests.
2. Identification of $R_0$, $R_1$, and $C_1$ from experimental measurements.
3. Temperature-dependent battery modeling.
4. Investigation of battery aging and capacity estimation.
5. Validation using independent experimental SOC reference data.
6. Embedded implementation of the EKF in C on an STM32 microcontroller.
7. Integration of voltage, current, and temperature monitoring for a complete BMS prototype.

## 11. References

- [Battery modeling and SOC estimation – Energies, 2017, 10(6), 764](https://www.mdpi.com/1996-1073/10/6/764)
- [Battery modeling and estimation – Energies, 2011, 4(4), 582](https://www.mdpi.com/1996-1073/4/4/582)
- [Battery product specifications – Shop4makers](https://shop4makers.com/produit/batterie-lipo-3s-2200mah-11-1v-50c-xt60/)

These references provide background and methodological context; they are not the experimental source of the provisional parameter values used in this project.

---

## Author

**Cédric Compaoré**

Final-Year Engineering Student – Aeronautical Engineering and Space Technologies

Interested in avionics, embedded systems, control systems, and autonomous aerial systems.

- GitHub: [@itsaxelc](https://github.com/itsaxelc)

---