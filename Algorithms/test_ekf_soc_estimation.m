
%% EKF SOC ESTIMATION - COMPLETE SIMULATION

clc;

%% 1. Prepare EKF parameters

ekf.P0 = P0;
ekf.Qn = Qn;
ekf.Rn = Rn;

%% 2. Run EKF

ekf_result = ekf_soc_estimation( ...
    current_profile.current_A, ...
    model_matlab.Vterminal_V, ...
    current_profile.time_s, ...
    battery, ...
    simulation, ...
    ekf);

%% 3. Reference comparison

SOC_reference = model_matlab.SOC(:);

SOC_CC = coulomb_counting( ...
    current_profile.current_A, ...
    current_profile.time_s, ...
    battery.capacity_As, ...
    simulation.SOC_initial, 1.0);

valid_idx = ekf_result.valid;

SOC_EKF_valid = ekf_result.SOC(valid_idx);
SOC_reference_valid = SOC_reference(valid_idx);

%% 4. Performance metrics

error_EKF = SOC_reference_valid - SOC_EKF_valid;

MAE_EKF = mean(abs(error_EKF))*100;
RMSE_EKF = sqrt(mean(error_EKF.^2))*100;
MAX_EKF = max(abs(error_EKF))*100;

%% 5. Display results

fprintf('\n========== EKF SOC ESTIMATION ==========\n');

fprintf('Total samples          : %d\n', length(SOC_reference));

fprintf('Valid EKF samples      : %d\n', ekf_result.valid_samples);

fprintf('Initial reference SOC  : %.4f %%\n', ...
    SOC_reference(1)*100);

fprintf('Initial EKF SOC        : %.4f %%\n', ...
    ekf_result.SOC(find(valid_idx,1,'first'))*100);

fprintf('Final reference SOC    : %.4f %%\n', ...
    SOC_reference(end)*100);

fprintf('Final Coulomb SOC      : %.4f %%\n', ...
    SOC_CC(end)*100);

fprintf('Final valid EKF SOC    : %.4f %%\n', ...
    ekf_result.SOC(ekf_result.final_valid_index)*100);

fprintf('\n--- EKF PERFORMANCE (VALID DOMAIN) ---\n');

fprintf('SOC MAE                : %.6f %%\n', MAE_EKF);
fprintf('SOC RMSE               : %.6f %%\n', RMSE_EKF);
fprintf('Maximum SOC error      : %.6f %%\n', MAX_EKF);

fprintf('\nEKF OCV validity domain : %.1f to %.1f %%\n', ...
    ekf_result.valid_SOC_min*100, ...
    ekf_result.valid_SOC_max*100);

fprintf('Last valid EKF time    : %.2f s\n', ...
    ekf_result.time_s(ekf_result.final_valid_index));

%% 6. Save results

save('ekf_results.mat', ...
    'ekf_result', ...
    'SOC_reference', ...
    'SOC_CC', ...
    'MAE_EKF', ...
    'RMSE_EKF', ...
    'MAX_EKF');
