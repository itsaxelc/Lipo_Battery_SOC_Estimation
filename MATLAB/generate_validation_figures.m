
%% LiPo Battery - 1RC Model Validation Figures
% Generate publication-quality figures from MATLAB simulation results.

% Preserve all existing simulation variables

% Create output directory
output_dir = fullfile('..', 'Results', 'Figures');

if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

%% Figure 1 - Dynamic Current Profile
fig = figure('Color', 'w', 'Position', [100 100 1000 500]);

plot(model_matlab.time_s, model_matlab.current_A, ...
    'LineWidth', 1.5);

grid on;
box on;
xlabel('Time (s)');
ylabel('Current (A)');
title('Dynamic Battery Discharge Current Profile');

saveas(fig, fullfile(output_dir, '05_Current_Profile.png'));

%% Figure 2 - State of Charge
fig = figure('Color', 'w', 'Position', [100 100 1000 500]);

plot(model_matlab.time_s, model_matlab.SOC * 100, ...
    'LineWidth', 1.8);

grid on;
box on;
xlabel('Time (s)');
ylabel('State of Charge (%)');
title('Battery State of Charge Evolution');
ylim([0 100]);

saveas(fig, fullfile(output_dir, '02_SOC_Response.png'));

%% Figure 3 - RC Polarization Voltage
fig = figure('Color', 'w', 'Position', [100 100 1000 500]);

plot(model_matlab.time_s, model_matlab.VRC_V * 1000, ...
    'LineWidth', 1.5);

grid on;
box on;
xlabel('Time (s)');
ylabel('Polarization Voltage (mV)');
title('Thevenin RC Branch Polarization Voltage');

saveas(fig, fullfile(output_dir, '03_RC_Polarization.png'));

%% Figure 4 - Terminal Voltage
fig = figure('Color', 'w', 'Position', [100 100 1000 500]);

plot(model_matlab.time_s, model_matlab.Vterminal_V, ...
    'LineWidth', 1.5);

grid on;
box on;
xlabel('Time (s)');
ylabel('Terminal Voltage (V)');
title('Battery Terminal Voltage Response');

saveas(fig, fullfile(output_dir, '04_Terminal_Voltage.png'));

%% Figure 5 - Model Validation: MATLAB vs Simulink
fig = figure('Color', 'w', 'Position', [100 100 1100 700]);

subplot(3,1,1);
plot(model_matlab.time_s, model_matlab.SOC * 100, 'b', ...
    'LineWidth', 1.5);
hold on;
plot(SOC_simulink.Time, SOC_simulink.Data * 100, 'r--', ...
    'LineWidth', 1.2);
grid on;
ylabel('SOC (%)');
title('MATLAB vs Simulink Validation');
legend('MATLAB', 'Simulink', 'Location', 'best');

subplot(3,1,2);
plot(model_matlab.time_s, model_matlab.VRC_V * 1000, 'b', ...
    'LineWidth', 1.5);
hold on;
plot(VRC_simulink.Time, VRC_simulink.Data * 1000, 'r--', ...
    'LineWidth', 1.2);
grid on;
ylabel('VRC (mV)');
legend('MATLAB', 'Simulink', 'Location', 'best');

subplot(3,1,3);
plot(model_matlab.time_s, model_matlab.Vterminal_V, 'b', ...
    'LineWidth', 1.5);
hold on;
plot(Vterminal_simulink.Time, Vterminal_simulink.Data, 'r--', ...
    'LineWidth', 1.2);
grid on;
xlabel('Time (s)');
ylabel('Voltage (V)');
legend('MATLAB', 'Simulink', 'Location', 'best');

saveas(fig, fullfile(output_dir, '06_Model_Validation.png'));

fprintf('\n====================================\n');
fprintf(' VALIDATION FIGURES GENERATED\n');
fprintf('====================================\n');
fprintf('Output directory: %s\n', output_dir);
fprintf('Five figures generated successfully.\n');
