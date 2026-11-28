
%% EKF ROBUSTNESS TEST
% Initial SOC error + voltage measurement noise

clc;

%% 1. Reproducible voltage noise

rng(1);

sigma_voltage_test = 0.01;

voltage_noise = sigma_voltage_test * ...
    randn(size(model_matlab.Vterminal_V));

voltage_measured = ...
    model_matlab.Vterminal_V + voltage_noise;

%% 2. Introduce initial SOC error

simulation_ekf = simulation;
simulation_ekf.SOC_initial = 0.85;

%% 3. Run EKF with imperfect initial SOC

ekf_robust = ekf_soc_estimation( ...
    current_profile.current_A, ...
    voltage_measured, ...
    current_profile.time_s, ...
    battery, ...
    simulation_ekf, ...
    ekf);

%% 4. Run Coulomb Counting with same initial error

SOC_CC_robust = coulomb_counting( ...
    current_profile.current_A, ...
    current_profile.time_s, ...
    battery.capacity_As, ...
    simulation_ekf.SOC_initial, ...
    1.0);

%% 5. Compare against reference

idx = ekf_robust.valid;

error_EKF_robust = ...
    model_matlab.SOC(idx) - ekf_robust.SOC(idx);

error_CC_robust = ...
    model_matlab.SOC(idx) - SOC_CC_robust(idx);

MAE_EKF_robust = mean(abs(error_EKF_robust))*100;
RMSE_EKF_robust = sqrt(mean(error_EKF_robust.^2))*100;
MAX_EKF_robust = max(abs(error_EKF_robust))*100;

MAE_CC_robust = mean(abs(error_CC_robust))*100;
RMSE_CC_robust = sqrt(mean(error_CC_robust.^2))*100;
MAX_CC_robust = max(abs(error_CC_robust))*100;

%% 6. Display results

fprintf('\n========== EKF ROBUSTNESS TEST ==========\n');

fprintf('True initial SOC       : %.2f %%\n', ...
    simulation.SOC_initial*100);

fprintf('Estimated initial SOC  : %.2f %%\n', ...
    simulation_ekf.SOC_initial*100);

fprintf('Voltage noise sigma    : %.3f V\n', ...
    sigma_voltage_test);

fprintf('Valid EKF samples      : %d\n', ...
    ekf_robust.valid_samples);

fprintf('\n--- EKF PERFORMANCE ---\n');
fprintf('MAE                    : %.6f %%\n', MAE_EKF_robust);
fprintf('RMSE                   : %.6f %%\n', RMSE_EKF_robust);
fprintf('Maximum error          : %.6f %%\n', MAX_EKF_robust);

fprintf('\n--- COULOMB COUNTING PERFORMANCE ---\n');
fprintf('MAE                    : %.6f %%\n', MAE_CC_robust);
fprintf('RMSE                   : %.6f %%\n', RMSE_CC_robust);
fprintf('Maximum error          : %.6f %%\n', MAX_CC_robust);

fprintf('\n--- FINAL VALID SOC ---\n');
fprintf('Reference              : %.4f %%\n', ...
    model_matlab.SOC(ekf_robust.final_valid_index)*100);

fprintf('EKF                    : %.4f %%\n', ...
    ekf_robust.SOC(ekf_robust.final_valid_index)*100);

fprintf('Coulomb Counting       : %.4f %%\n', ...
    SOC_CC_robust(ekf_robust.final_valid_index)*100);
