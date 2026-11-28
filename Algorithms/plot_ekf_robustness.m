
%% EKF ROBUSTNESS - SOC COMPARISON

figure('Name','EKF Robustness Analysis');

t = current_profile.time_s;
idx = ekf_robust.valid;

plot(t, model_matlab.SOC*100, ...
    'k-', 'LineWidth', 2);
hold on;

plot(t, SOC_CC_robust*100, ...
    'b--', 'LineWidth', 1.5);

plot(ekf_robust.time_s(idx), ...
    ekf_robust.SOC(idx)*100, ...
    'r-', 'LineWidth', 1.5);

grid on;

xlabel('Time (s)');
ylabel('State of Charge (%)');

title('EKF Robustness: Initial SOC Error and Voltage Noise');

legend('Reference SOC', ...
       'Coulomb Counting', ...
       'EKF', ...
       'Location', 'best');

xlim([0 3600]);
ylim([0 100]);

saveas(gcf, ...
    '..\Results\Figures\09_EKF_Robustness.png');
