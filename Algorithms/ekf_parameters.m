
%% EKF Parameters Initialization

% Initial state covariance
sigma_SOC_initial = 0.05;
sigma_VRC_initial = 0.01;

P0 = diag([sigma_SOC_initial^2, ...
           sigma_VRC_initial^2]);

% Process noise covariance
Qn = diag([1e-7, 1e-6]);

% Voltage measurement noise covariance
sigma_voltage = 0.01;
Rn = sigma_voltage^2;

%% Display

fprintf('\n========== EKF COVARIANCE MATRICES ==========\n');

fprintf('\nInitial covariance P0:\n');
disp(P0);

fprintf('Process noise covariance Qn:\n');
disp(Qn);

fprintf('Measurement noise covariance Rn:\n');
disp(Rn);
