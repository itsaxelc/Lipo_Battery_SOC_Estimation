
%% GENERATE_CURRENT_PROFILE
% LiPo 3S - Current Profile Generator
% Compatible with MATLAB R2018a
%
% Convention:
% Positive current = discharge
% Negative current = charge

%% Load battery parameters if necessary

if ~exist('battery', 'var') || ~exist('simulation', 'var')
    battery_parameters;
end

%% Simulation settings

Ts = simulation.Ts_s;
SOC_initial = simulation.SOC_initial;
Q = battery.capacity_As;

t = (0:Ts:simulation.duration_s)';

N = length(t);

%% Select current profile

% 1 = Constant discharge
% 2 = Pulsed discharge
% 3 = Dynamic current

profile_type = 3;

I = zeros(N,1);

switch profile_type

    case 1
        %% Constant discharge: 1C

        I(:) = battery.capacity_Ah;

    case 2
        %% Pulsed discharge

        for k = 1:N

            time = t(k);

            if mod(time, 120) < 60
                I(k) = 2.2;
            else
                I(k) = 0;
            end

        end

    case 3
        %% Dynamic current profile

        for k = 1:N

            time = t(k);

            if time < 600
                I(k) = 1.0;

            elseif time < 1200
                I(k) = 3.0;

            elseif time < 1800
                I(k) = 0.5;

            elseif time < 2400
                I(k) = 4.0;

            else
                I(k) = 1.5;

            end

        end

    otherwise

        error('Invalid current profile type.');

end

%% Calculate theoretical SOC

SOC_true = zeros(N,1);

SOC_true(1) = SOC_initial;

for k = 2:N

    % Stop discharge when battery is empty
    if SOC_true(k-1) <= 0 && I(k) > 0
        I(k) = 0;
    end

    SOC_true(k) = SOC_true(k-1) ...
        - I(k-1)*Ts/Q;

    % SOC physical limits
    SOC_true(k) = max(0, min(1, SOC_true(k)));

end

%% Store simulation inputs

current_profile.time_s = t;
current_profile.current_A = I;
current_profile.SOC_true = SOC_true;
current_profile.type = profile_type;

%% Plot current profile

figure;

subplot(2,1,1);

plot(t, I, 'LineWidth', 1.3);
grid on;

xlabel('Time (s)');
ylabel('Current (A)');
title('Battery Current Profile');

subplot(2,1,2);

plot(t, SOC_true*100, 'LineWidth', 1.3);
grid on;

xlabel('Time (s)');
ylabel('SOC (%)');
title('Theoretical State of Charge');

%% Display information

fprintf('\n===== Current Profile =====\n');

fprintf('Profile type        : %d\n', profile_type);
fprintf('Duration            : %.1f s\n', t(end));
fprintf('Maximum current     : %.2f A\n', max(I));
fprintf('Minimum current     : %.2f A\n', min(I));
fprintf('Initial SOC         : %.2f %%\n', ...
    SOC_true(1)*100);
fprintf('Final SOC           : %.2f %%\n', ...
    SOC_true(end)*100);

fprintf('===========================\n');
