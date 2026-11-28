
%% Coulomb Counting - First Test

% Battery parameters
Q = battery.capacity_As;
SOC_initial = simulation.SOC_initial;
eta = 1.0;

% Measured current and time
current_A = current_profile.current_A;
time_s = current_profile.time_s;

% Run Coulomb Counting
SOC_CC = coulomb_counting(current_A, time_s, ...
                          Q, SOC_initial, eta);
%% Current sensor bias experiment

current_bias_A = 0.05;  % +50 mA sensor bias

% Simulated measured current
current_measured_A = current_profile.current_A + current_bias_A;

% Coulomb Counting with biased current
SOC_CC_biased = coulomb_counting( ...
    current_measured_A, ...
    time_s, ...
    Q, ...
    SOC_initial, ...
    eta);

% Error relative to reference
error_biased = SOC_reference - SOC_CC_biased;

MAE_biased = mean(abs(error_biased)) * 100;
RMSE_biased = sqrt(mean(error_biased.^2)) * 100;
MAX_ERROR_biased = max(abs(error_biased)) * 100;

fprintf('\n--- Current Sensor Bias Experiment ---\n');
fprintf('Current sensor bias : +%.0f mA\n', current_bias_A*1000);
fprintf('Final reference SOC : %.4f %%\n', SOC_reference(end)*100);
fprintf('Final biased SOC    : %.4f %%\n', SOC_CC_biased(end)*100);
fprintf('SOC MAE             : %.6f %%\n', MAE_biased);
fprintf('SOC RMSE            : %.6f %%\n', RMSE_biased);
fprintf('Maximum SOC error   : %.6f %%\n', MAX_ERROR_biased);

%% Plot comparison

figure;

plot(time_s, SOC_reference*100, 'b', 'LineWidth', 1.8);
hold on;

plot(time_s, SOC_CC*100, 'g--', 'LineWidth', 1.5);

plot(time_s, SOC_CC_biased*100, 'r-.', 'LineWidth', 1.5);

grid on;

xlabel('Time (s)');
ylabel('State of Charge (%)');
title('Coulomb Counting Sensitivity to Current Sensor Bias');

legend('Reference SOC', ...
       'Ideal Coulomb Counting', ...
       'Biased Coulomb Counting', ...
       'Location', 'best');

hold off;

%% Battery Capacity Uncertainty Experiment

capacity_error = -0.10;  % -10% capacity estimation error

% Estimated battery capacity
Q_estimated = Q * (1 + capacity_error);

% Coulomb Counting with incorrect capacity
SOC_CC_capacity = coulomb_counting( ...
    current_A, ...
    time_s, ...
    Q_estimated, ...
    SOC_initial, ...
    eta);

% Error relative to reference
error_capacity = SOC_reference - SOC_CC_capacity;

MAE_capacity = mean(abs(error_capacity)) * 100;
RMSE_capacity = sqrt(mean(error_capacity.^2)) * 100;
MAX_ERROR_capacity = max(abs(error_capacity)) * 100;

fprintf('\n--- Battery Capacity Uncertainty Experiment ---\n');
fprintf('Real capacity       : %.0f As\n', Q);
fprintf('Estimated capacity  : %.0f As\n', Q_estimated);
fprintf('Capacity error      : %.1f %%\n', capacity_error*100);
fprintf('Final reference SOC : %.4f %%\n', SOC_reference(end)*100);
fprintf('Final estimated SOC : %.4f %%\n', SOC_CC_capacity(end)*100);
fprintf('SOC MAE             : %.6f %%\n', MAE_capacity);
fprintf('SOC RMSE            : %.6f %%\n', RMSE_capacity);
fprintf('Maximum SOC error   : %.6f %%\n', MAX_ERROR_capacity);

%% Plot comparison

figure;

plot(time_s, SOC_reference*100, 'b', 'LineWidth', 1.8);
hold on;

plot(time_s, SOC_CC*100, 'g--', 'LineWidth', 1.5);

plot(time_s, SOC_CC_capacity*100, 'r-.', 'LineWidth', 1.5);

grid on;

xlabel('Time (s)');
ylabel('State of Charge (%)');

title('Coulomb Counting Sensitivity to Battery Capacity Uncertainty');

legend('Reference SOC', ...
       'Ideal Coulomb Counting', ...
       'Estimated Capacity (-10%)', ...
       'Location', 'best');

hold off;

% Reference SOC from the 1-RC model
SOC_reference = model_matlab.SOC;

% Performance metrics
error_SOC = SOC_reference - SOC_CC;

MAE = mean(abs(error_SOC)) * 100;
RMSE = sqrt(mean(error_SOC.^2)) * 100;
MAX_ERROR = max(abs(error_SOC)) * 100;

fprintf('\n====================================\n');
fprintf(' COULOMB COUNTING RESULTS\n');
fprintf('====================================\n');

fprintf('Initial SOC       : %.2f %%\n', SOC_CC(1)*100);
fprintf('Final SOC         : %.2f %%\n', SOC_CC(end)*100);

fprintf('SOC MAE           : %.8f %%\n', MAE);
fprintf('SOC RMSE          : %.8f %%\n', RMSE);
fprintf('Maximum SOC error : %.8f %%\n', MAX_ERROR);

%% Initial SOC Uncertainty Experiment

SOC_initial_estimated = 0.85;  % Actual initial SOC is 0.90

% Coulomb Counting with incorrect initial SOC
SOC_CC_initial_error = coulomb_counting( ...
    current_A, ...
    time_s, ...
    Q, ...
    SOC_initial_estimated, ...
    eta);

% Error relative to reference
error_initial = SOC_reference - SOC_CC_initial_error;

MAE_initial = mean(abs(error_initial)) * 100;
RMSE_initial = sqrt(mean(error_initial.^2)) * 100;
MAX_ERROR_initial = max(abs(error_initial)) * 100;

fprintf('\n--- Initial SOC Uncertainty Experiment ---\n');
fprintf('Real initial SOC      : %.2f %%\n', SOC_initial*100);
fprintf('Estimated initial SOC : %.2f %%\n', SOC_initial_estimated*100);
fprintf('Initial SOC error     : %.2f points\n', ...
    (SOC_initial_estimated-SOC_initial)*100);
fprintf('Final reference SOC   : %.4f %%\n', SOC_reference(end)*100);
fprintf('Final estimated SOC   : %.4f %%\n', SOC_CC_initial_error(end)*100);
fprintf('SOC MAE               : %.6f %%\n', MAE_initial);
fprintf('SOC RMSE              : %.6f %%\n', RMSE_initial);
fprintf('Maximum SOC error     : %.6f %%\n', MAX_ERROR_initial);

%% Plot comparison

figure;

plot(time_s, SOC_reference*100, 'b', 'LineWidth', 1.8);
hold on;

plot(time_s, SOC_CC*100, 'g--', 'LineWidth', 1.5);

plot(time_s, SOC_CC_initial_error*100, 'r-.', 'LineWidth', 1.5);

grid on;

xlabel('Time (s)');
ylabel('State of Charge (%)');

title('Coulomb Counting Sensitivity to Initial SOC Error');

legend('Reference SOC', ...
       'Ideal Coulomb Counting', ...
       'Initial SOC = 85%', ...
       'Location', 'best');

hold off;

% Plot SOC comparison
figure('Color','w','Position',[100 100 1000 500]);

plot(time_s, SOC_reference*100, 'b', 'LineWidth',1.8);
hold on;

plot(time_s, SOC_CC*100, 'r--', 'LineWidth',1.5);

grid on;
box on;

xlabel('Time (s)');
ylabel('State of Charge (%)');

title('SOC Estimation - Coulomb Counting');

legend('Reference SOC','Coulomb Counting','Location','best');
