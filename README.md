# LiPo Battery Management System (BMS)
## State of Charge Estimation Using Extended Kalman Filter

<p align="center">
  <b>MATLAB · Simulink · Battery Modeling · State Estimation</b>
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

This project focuses on the modeling of a Lithium-Polymer (LiPo) battery and the development of State of Charge (SOC) estimation algorithms for Battery Management System (BMS) applications.

A **3S LiPo battery pack (11.1 V, 2200 mAh)** is modeled using a first-order Thevenin equivalent circuit. Two SOC estimation approaches are implemented and evaluated:

- **Coulomb Counting (CC):** current integration-based SOC estimation.
- **Extended Kalman Filter (EKF):** nonlinear state estimation combining battery dynamics and terminal voltage measurements.

The project investigates estimation accuracy, robustness to measurement noise, initial SOC uncertainty, and battery model parameter variations.

The complete simulation workflow is developed using MATLAB and Simulink.

## 2. Project Objectives

- Develop a discrete-time first-order Thevenin equivalent battery model.
- Simulate SOC evolution under dynamic discharge conditions.
- Implement Coulomb Counting and Extended Kalman Filter algorithms.
- Estimate both SOC and RC polarization voltage using a two-state EKF.
- Validate numerical consistency between MATLAB and Simulink implementations.
- Evaluate algorithm robustness under measurement noise and parameter uncertainty.
- Compare the performance of voltage-feedback estimation against conventional Coulomb Counting.

## 3. Battery Specifications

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

**Parameter provenance:** nominal voltage, capacity and advertised discharge rate are based on the product listing. The equivalent circuit parameters and OCV-SOC relationship are provisional engineering assumptions, not experimentally identified battery characteristics.

## 4. Battery Modeling

### 4.1 First-Order Thevenin Equivalent Circuit

The battery is represented by an open-circuit voltage source, an ohmic resistance, and one parallel RC polarization branch.

The model contains:

- \(OCV(SOC)\): open-circuit voltage.
- \(R_0\): internal ohmic resistance.
- \(R_1\): polarization resistance.
- \(C_1\): polarization capacitance.
- \(V_{RC}\): polarization voltage.

### 4.2 Equivalent Circuit Parameters

| Parameter | Pack Value |
|---|---:|
| \(R_0\) | 19.5 mΩ |
| \(R_1\) | 11.25 mΩ |
| \(C_1\) | 833.33 F |
| Time constant \(\tau=R_1C_1\) | 9.375 s |

These values are provisional model parameters and are not experimental measurements.

### 4.3 State Equations

The state vector is defined as:

\[
x_k =
\begin{bmatrix}
SOC_k\\
V_{RC,k}
\end{bmatrix}
\]

The discrete-time SOC equation is:

\[
SOC_{k+1}=SOC_k-\frac{\eta I_k T_s}{Q}
\]

The polarization voltage is modeled as:

\[
V_{RC,k+1}=aV_{RC,k}+R_1(1-a)I_k
\]

where:

\[
a=e^{-\frac{T_s}{R_1C_1}}
\]

The terminal voltage is calculated as:

\[
V_t=OCV(SOC)-R_0I-V_{RC}
\]

**Sign convention:** positive current corresponds to battery discharge; negative current corresponds to charging.

### 4.4 OCV-SOC Relationship

A lookup table is used to represent the nonlinear relationship between open-circuit voltage and SOC.

The OCV values are based on a generic LiPo voltage profile and are used as provisional simulation data.

Linear interpolation is applied between lookup table points.

## 5. Current Profile

A dynamic discharge profile is used to evaluate the model and estimation algorithms.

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

## 6. SOC Estimation Algorithms

### 6.1 Coulomb Counting

Coulomb Counting estimates SOC by integrating the measured battery current over time.

\[
SOC_k=SOC_{k-1}
-\frac{\eta I_{k-1}\Delta t}{Q}
\]

This method is computationally simple but sensitive to current measurement bias, capacity uncertainty, and initial SOC errors.

### 6.2 Extended Kalman Filter (EKF)

The EKF combines the battery state equations with terminal voltage measurements to correct the estimated state.

The state vector contains:

\[
x_k=
\begin{bmatrix}
SOC_k\\
V_{RC,k}
\end{bmatrix}
\]

The state transition Jacobian is:

\[
F=
\begin{bmatrix}
1&0\\
0&a
\end{bmatrix}
\]

The voltage observation function is:

\[
h(x_k,I_k)=OCV(SOC_k)-R_0I_k-V_{RC,k}
\]

The observation Jacobian is:

\[
H_k=
\begin{bmatrix}
\frac{dOCV}{dSOC}&-1
\end{bmatrix}
\]

The EKF performs prediction and measurement correction steps to estimate SOC and polarization voltage.

The implementation uses a Joseph-form covariance update to improve numerical stability.

## 7. MATLAB and Simulink Validation

The battery model is implemented independently in MATLAB and Simulink.

The same current profile and battery parameters are applied to both implementations.

| Compared variable | MAE |
|---|---:|
| SOC | 0 |
| OCV | 0 V |
| Current | 0 A |
| RC polarization voltage | \(2.38\times10^{-8}\) V |
| Terminal voltage | \(2.38\times10^{-8}\) V |

The maximum terminal voltage discrepancy is approximately:

\[
7.16\times10^{-8}\ V
\]

These results demonstrate numerical consistency between the two implementations.

They do not establish physical accuracy against a real battery.

## 8. EKF Performance Evaluation

### 8.1 Ideal Simulation

Both algorithms are evaluated using the same initial SOC, battery capacity, current profile, and synthetic voltage data.

| Algorithm | SOC MAE | SOC RMSE |
|---|---:|---:|
| Coulomb Counting | 0% | 0% |
| EKF | 0% | 0% |

The zero-error result is expected because the reference and estimation conditions use the same model parameters and synthetic data.

### 8.2 Robustness to Initial SOC Error and Voltage Noise

The EKF robustness test introduces:

- True initial SOC: 90%.
- Estimated initial SOC: 85%.
- Initial SOC error: 5 percentage points.
- Voltage measurement noise standard deviation: 10 mV.
- Random seed: 1.

Results:

| Metric | Coulomb Counting | EKF |
|---|---:|---:|
| MAE | 5.0000% | 0.078799% |
| RMSE | 5.0000% | 0.130164% |
| Maximum error | 5.0000% | 5.0000% |

The EKF progressively corrects the initial SOC offset through voltage feedback, whereas Coulomb Counting maintains the initial estimation error.

The EKF maximum error occurs at the initial sample, before the voltage-based correction takes effect.

### 8.3 Sensitivity to Battery Parameter Uncertainty

The EKF is evaluated under three independent parameter perturbations.

| Perturbed parameter | Uncertainty | MAE | RMSE | Maximum error |
|---|---:|---:|---:|---:|
| Capacity \(Q\) | +10% | 0.058634% | 0.081068% | 0.213808% |
| Ohmic resistance \(R_0\) | +20% | 0.490182% | 0.666809% | 1.720988% |
| Polarization resistance \(R_1\) | +20% | 0.282306% | 0.382183% | 0.990052% |

The results indicate that the EKF is affected by errors in the equivalent circuit parameters.

The \(R_0\) perturbation produces the largest estimation error among the three tested scenarios.

**Note:** The parameter perturbations have different magnitudes, so these results should not be interpreted as a normalized sensitivity ranking. Metrics are calculated over valid EKF samples only.

## 9. Simulation Results

The following figures document the main simulation and validation stages.

| Figure | Description |
|---|---|
| `01_Simulink_Architecture.png` | Simulink battery model architecture |
| `02_SOC_Response.png` | SOC response |
| `03_RC_Polarization.png` | RC polarization voltage |
| `04_Terminal_Voltage.png` | Battery terminal voltage |
| `05_Current_Profile.png` | Dynamic discharge current |
| `06_Model_Validation.png` | MATLAB/Simulink model comparison |
| `08_EKF_SOC_Comparison.png` | SOC estimation comparison |
| `09_EKF_Robustness.png` | EKF robustness test |
| `10_EKF_Innovation.png` | Innovation analysis |
| `11_EKF_Kalman_Gain.png` | Kalman gain evolution |
| `13_EKF_Capacity_Sensitivity.png` | Capacity uncertainty |
| `14_EKF_R0_Sensitivity.png` | Ohmic resistance uncertainty |
| `15_EKF_R1_Sensitivity.png` | Polarization resistance uncertainty |
| `16_EKF_Parameter_Sensitivity.png` | Overall parameter sensitivity comparison |

Figures can be accessed in the `Results/Figures/` directory.

## 10. Project Structure

The project is organized into MATLAB algorithms, Simulink implementation, and simulation results.

```text
LiPo_Battery_SOC_Estimation/
│
├── MATLAB/
│   ├── battery_parameters.m
│   ├── generate_current_profile.m
│   └── battery_model_1RC.m
│
├── Algorithms/
│   ├── coulomb_counting.m
│   ├── ekf_parameters.m
│   ├── ekf_soc_estimation.m
│   ├── performance_metrics.m
│   └── test_ekf_robustness.m
│
├── Simulink/
│   └── battery_1RC.slx
│
└── Results/
    ├── Figures/
    └── Data/
```

*The tree illustrates the main project organization. Update filenames if your final repository differs.*

## 11. Getting Started

### Requirements

- MATLAB R2018a or later.
- Simulink 9.1 or compatible version.
- MATLAB scripts and the Simulink model included in the repository.

### Setup

Clone the repository:

```bash
git clone https://github.com/itsaxelc/LiPo_Battery_SOC_Estimation.git
```

Open MATLAB and navigate to the project directory:

```matlab
cd('LiPo_Battery_SOC_Estimation')
```

Initialize battery parameters:

```matlab
cd('MATLAB')
battery_parameters
```

Generate the dynamic current profile:

```matlab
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
open_system('../Simulink/battery_1RC.slx')
```

Run the model after confirming that the model configuration and workspace variables are available.

**Important:** Run the setup scripts before executing the Simulink model. The model uses the `current_input` workspace variable.

For the estimation algorithms, add the `Algorithms` directory to the MATLAB path:

```matlab
addpath('../Algorithms')
```

## 12. Limitations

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

## 13. Future Improvements

Potential extensions include:

1. Experimental characterization of the LiPo battery using controlled charge/discharge tests.
2. Identification of \(R_0\), \(R_1\), and \(C_1\) from experimental measurements.
3. Temperature-dependent battery modeling.
4. Investigation of battery aging and capacity estimation.
5. Validation using independent experimental SOC reference data.
6. Embedded implementation of the EKF in C on an STM32 microcontroller.
7. Integration of voltage, current, and temperature monitoring for a complete BMS prototype.

## 14. References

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

*This project was developed for academic and engineering purposes. It is not a certified battery protection system and should not be used as the sole safety mechanism for a physical battery pack.*
