
%% EKF INTERNAL DIAGNOSTICS

t = ekf_robust.time_s;
valid_idx = ekf_robust.valid;

%% Figure 1: Voltage innovation

figure('Name','EKF Voltage Innovation');

plot(t(valid_idx), ...
     ekf_robust.innovation_V(valid_idx), ...
     'b-', 'LineWidth', 1);

hold on;

plot([t(1) t(end)], [0 0], ...
     'k--', 'LineWidth', 1);

grid on;

xlabel('Time (s)');
ylabel('Voltage Innovation (V)');

title('EKF Voltage Innovation');

legend('Innovation', 'Zero reference', ...
       'Location', 'best');

saveas(gcf, ...
    '..\Results\Figures\10_EKF_Innovation.png');


%% Figure 2: Kalman Gain

figure('Name','EKF Kalman Gain');

subplot(2,1,1);

plot(t(valid_idx), ...
     ekf_robust.kalman_gain(1,valid_idx), ...
     'r-', 'LineWidth', 1.2);

grid on;

xlabel('Time (s)');
ylabel('K_{SOC}');

title('Kalman Gain - SOC Correction');


subplot(2,1,2);

plot(t(valid_idx), ...
     ekf_robust.kalman_gain(2,valid_idx), ...
     'b-', 'LineWidth', 1.2);

grid on;

xlabel('Time (s)');
ylabel('K_{VRC}');

title('Kalman Gain - VRC Correction');

saveas(gcf, ...
    '..\Results\Figures\11_EKF_Kalman_Gain.png');
