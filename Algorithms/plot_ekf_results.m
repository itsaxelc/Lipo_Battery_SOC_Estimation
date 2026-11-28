
%% EKF SOC ESTIMATION - COMPARISON PLOT

figure('Name','SOC Estimation Comparison');

t = current_profile.time_s;

plot(t, SOC_reference*100, 'k-', 'LineWidth', 2);
hold on;

plot(t, SOC_CC*100, 'b--', 'LineWidth', 1.5);

valid_idx = ekf_result.valid;

plot(ekf_result.time_s(valid_idx), ...
     ekf_result.SOC(valid_idx)*100, ...
     'r-', 'LineWidth', 1.5);

plot([t(1) t(end)], [10 10], 'm:', 'LineWidth', 1.2);

grid on;

xlabel('Time (s)');
ylabel('State of Charge (%)');

title('Comparison of SOC Estimation Methods');

legend('Reference SOC', ...
       'Coulomb Counting', ...
       'EKF', ...
       'OCV lower limit', ...
       'Location', 'best');

xlim([0 3600]);
ylim([0 100]);

saveas(gcf, ...
    '..\Results\Figures\08_EKF_SOC_Comparison.png');
