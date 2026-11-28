
%% EKF - Single Step Demonstration

% Load model parameters from workspace
Ts = simulation.Ts_s;
Q = battery.capacity_As;
R0 = battery.ECM.R0_Ohm;
R1 = battery.ECM.R1_Ohm;
C1 = battery.ECM.C1_F;

eta = 1.0;
a = exp(-Ts/(R1*C1));

% Initial state estimate
x_est = [0.85; 0.0];

% Initial covariance
P = P0;

% First current sample
I = current_profile.current_A(1);
I_voltage = current_profile.current_A(2);   % Mesure à t=1

% Example measured voltage
V_measured = model_matlab.Vterminal_V(2);

%% Prediction

SOC_pred = x_est(1) - eta*I*Ts/Q;

VRC_pred = a*x_est(2) + R1*(1-a)*I;

x_pred = [SOC_pred; VRC_pred];

F = [1 0; 0 a];

P_pred = F*P*F' + Qn;

%% Observation Jacobian

SOC_table = battery.OCV.SOC;
OCV_table = battery.OCV.voltage_V;

idx = find(SOC_table <= SOC_pred, 1, 'last');

idx = max(1, min(idx, length(SOC_table)-1));

dOCV_dSOC = ...
    (OCV_table(idx+1)-OCV_table(idx)) / ...
    (SOC_table(idx+1)-SOC_table(idx));

H = [dOCV_dSOC, -1];

%% Voltage Prediction

OCV_pred = interp1(SOC_table, OCV_table, SOC_pred, 'linear');

V_pred = OCV_pred - R0*I_voltage - VRC_pred;

%% Correction

innovation = V_measured - V_pred;

S = H*P_pred*H' + Rn;

K = P_pred*H'/S;

x_corrected = x_pred + K*innovation;

P_corrected = (eye(2)-K*H)*P_pred;

%% Display

fprintf('\n========== EKF SINGLE STEP ==========\n');

fprintf('Measured current       : %.6f A\n', I);
fprintf('Measured voltage      : %.6f V\n', V_measured);
fprintf('Predicted voltage     : %.6f V\n', V_pred);
fprintf('Innovation            : %.6f V\n', innovation);

fprintf('\nPredicted SOC          : %.6f %%\n', x_pred(1)*100);
fprintf('Corrected SOC          : %.6f %%\n', x_corrected(1)*100);

fprintf('Predicted VRC          : %.8f V\n', x_pred(2));
fprintf('Corrected VRC          : %.8f V\n', x_corrected(2));

fprintf('\nKalman gain:\n');
disp(K);

fprintf('Corrected covariance:\n');
disp(P_corrected);
