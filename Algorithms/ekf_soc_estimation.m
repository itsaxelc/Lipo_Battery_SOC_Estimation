
function result = ekf_soc_estimation( ...
    current_A, voltage_V, time_s, battery, simulation, ekf)

% ============================================================
% EXTENDED KALMAN FILTER - LiPo SOC ESTIMATION
% Thevenin 1-RC battery model
%
% State vector:
% x = [SOC ; VRC]
%
% OCV validity domain: 10% to 100% SOC
% Discharge current: positive
% ============================================================

%% 1. Battery parameters

Q = battery.capacity_As;

R0 = battery.ECM.R0_Ohm;
R1 = battery.ECM.R1_Ohm;
C1 = battery.ECM.C1_F;

Ts = simulation.Ts_s;
eta = 1.0;

a = exp(-Ts/(R1*C1));

SOC_table = battery.OCV.SOC;
OCV_table = battery.OCV.voltage_V;

SOC_min_OCV = min(SOC_table);
SOC_max_OCV = max(SOC_table);

%% 2. Input validation

current_A = current_A(:);
voltage_V = voltage_V(:);
time_s = time_s(:);

N = length(time_s);

if length(current_A) ~= N || length(voltage_V) ~= N
    error('Current, voltage and time vectors must have equal lengths.');
end

if any(diff(time_s) <= 0)
    error('Time vector must be strictly increasing.');
end

if Q <= 0 || R1 <= 0 || C1 <= 0
    error('Invalid battery parameters.');
end

%% 3. EKF initialization

x = [simulation.SOC_initial; 0];

P = ekf.P0;

Qn = ekf.Qn;
Rn = ekf.Rn;

SOC_est = NaN(N,1);
VRC_est = NaN(N,1);
Vterminal_est = NaN(N,1);

innovation = NaN(N,1);
kalman_gain = NaN(2,N);

valid = false(N,1);

% Initial state is valid only inside OCV domain
if x(1) >= SOC_min_OCV && x(1) <= SOC_max_OCV

    valid(1) = true;

    SOC_est(1) = x(1);
    VRC_est(1) = x(2);

    OCV_initial = interp1(SOC_table, OCV_table, x(1));

    Vterminal_est(1) = OCV_initial ...
                     - R0*current_A(1) ...
                     - x(2);
end

%% 4. EKF recursive estimation

for k = 2:N

    % Stop EKF if estimated SOC is outside OCV domain
    if x(1) < SOC_min_OCV || x(1) > SOC_max_OCV
        break;
    end

    %% Prediction

    dt = time_s(k) - time_s(k-1);

    % State prediction
    SOC_pred = x(1) - eta*current_A(k-1)*dt/Q;

    VRC_pred = exp(-dt/(R1*C1))*x(2) ...
             + R1*(1-exp(-dt/(R1*C1)))*current_A(k-1);

    x_pred = [SOC_pred; VRC_pred];

    % State transition Jacobian
    a_k = exp(-dt/(R1*C1));

    F = [1 0;
         0 a_k];

    % Covariance prediction
    P_pred = F*P*F' + Qn;

    %% Check OCV domain before voltage correction

    if SOC_pred < SOC_min_OCV || SOC_pred > SOC_max_OCV
        x = x_pred;
        break;
    end

    %% Voltage prediction

    OCV_pred = interp1(SOC_table, OCV_table, SOC_pred, 'linear');

    V_pred = OCV_pred ...
           - R0*current_A(k) ...
           - VRC_pred;

    %% Observation Jacobian

    idx = find(SOC_table <= SOC_pred, 1, 'last');

    idx = max(1, min(idx, length(SOC_table)-1));

    dOCV_dSOC = ...
        (OCV_table(idx+1)-OCV_table(idx)) / ...
        (SOC_table(idx+1)-SOC_table(idx));

    H = [dOCV_dSOC, -1];

    %% Correction

    innovation(k) = voltage_V(k) - V_pred;

    S = H*P_pred*H' + Rn;

    K = (P_pred*H')/S;

    x = x_pred + K*innovation(k);

    % Limit SOC to physical bounds
    x(1) = min(max(x(1), 0), 1);

    % Joseph covariance update
    I2 = eye(2);

    P = (I2-K*H)*P_pred*(I2-K*H)' + K*Rn*K';

    %% Store results

    if x(1) < SOC_min_OCV || x(1) > SOC_max_OCV
        break;
    end

    SOC_est(k) = x(1);
    VRC_est(k) = x(2);

    OCV_corrected = interp1(SOC_table, OCV_table, x(1), 'linear');

    Vterminal_est(k) = OCV_corrected ...
                     - R0*current_A(k) ...
                     - x(2);

    kalman_gain(:,k) = K;

    valid(k) = true;

end

%% 5. Results

result.time_s = time_s;
result.SOC = SOC_est;
result.VRC_V = VRC_est;
result.Vterminal_V = Vterminal_est;

result.innovation_V = innovation;
result.kalman_gain = kalman_gain;

result.valid = valid;
result.valid_samples = sum(valid);

result.valid_SOC_min = SOC_min_OCV;
result.valid_SOC_max = SOC_max_OCV;

result.final_valid_index = find(valid, 1, 'last');

end
