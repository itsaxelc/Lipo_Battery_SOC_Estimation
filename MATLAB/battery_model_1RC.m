
function model = battery_model_1RC(battery, simulation, current_profile)
% BATTERY_MODEL_1RC
% First-order Thevenin equivalent circuit model for a 3S LiPo pack.
%
% Current convention:
%   I > 0 : discharge
%   I < 0 : charge
%
% Inputs:
%   battery         : battery parameters structure
%   simulation      : simulation configuration structure
%   current_profile : time and current vectors
%
% Output:
%   model           : SOC, OCV, RC polarization and terminal voltage

%% 1. Validate inputs

if ~isfield(battery, 'capacity_As') || ...
   ~isfield(battery, 'ECM') || ...
   ~isfield(battery, 'OCV')
    error('Battery parameters structure is incomplete.');
end

if ~isfield(simulation, 'Ts_s') || ...
   ~isfield(simulation, 'SOC_initial') || ...
   ~isfield(simulation, 'VRC_initial_V')
    error('Simulation configuration is incomplete.');
end

if ~isfield(current_profile, 'time_s') || ...
   ~isfield(current_profile, 'current_A')
    error('Current profile must contain time_s and current_A.');
end

%% 2. Retrieve parameters

Ts = simulation.Ts_s;
Q  = battery.capacity_As;

R0 = battery.ECM.R0_Ohm;
R1 = battery.ECM.R1_Ohm;
C1 = battery.ECM.C1_F;

SOC_initial = simulation.SOC_initial;
VRC_initial = simulation.VRC_initial_V;

SOC_table = battery.OCV.SOC(:);
OCV_table = battery.OCV.voltage_V(:);

%% 3. Retrieve input profile

time_s   = current_profile.time_s(:);
current_A = current_profile.current_A(:);

N = length(time_s);

if length(current_A) ~= N
    error('Time and current vectors must have the same length.');
end

if N < 2
    error('Current profile must contain at least two samples.');
end

if any(diff(time_s) <= 0)
    error('Time vector must be strictly increasing.');
end

if abs(Ts - mean(diff(time_s))) > 1e-6
    error('Simulation Ts_s does not match the current profile time step.');
end

if Q <= 0 || R0 < 0 || R1 <= 0 || C1 <= 0
    error('Invalid battery ECM parameters.');
end

if SOC_initial < 0 || SOC_initial > 1
    error('Initial SOC must be between 0 and 1.');
end

if length(SOC_table) ~= length(OCV_table) || ...
   any(diff(SOC_table) <= 0)
    error('Invalid OCV lookup table.');
end

%% 4. Preallocate model variables

SOC = zeros(N, 1);
SOC_unclamped = zeros(N, 1);

VRC = zeros(N, 1);
OCV = zeros(N, 1);
Vterminal = zeros(N, 1);
Vohmic = zeros(N, 1);

SOC(1) = SOC_initial;
SOC_unclamped(1) = SOC_initial;
VRC(1) = VRC_initial;

%% 5. Discrete-time RC model coefficient

a = exp(-Ts / (R1 * C1));

%% 6. Simulation loop

for k = 1:N

    % Clamp SOC only for OCV lookup.
    % The physical SOC state is maintained separately.

    SOC_lookup = min(max(SOC(k), SOC_table(1)), SOC_table(end));

    % Open-circuit voltage of the pack
    OCV(k) = interp1(SOC_table, OCV_table, ...
                     SOC_lookup, 'linear');

    % Ohmic voltage drop
    Vohmic(k) = R0 * current_A(k);

    % Terminal voltage
    Vterminal(k) = OCV(k) ...
                 - Vohmic(k) ...
                 - VRC(k);

    % Update states for the next sample
    if k < N

        % Coulomb counting
        SOC_unclamped(k+1) = SOC(k) ...
                           - current_A(k) * Ts / Q;

        % Physical SOC limitation
        SOC(k+1) = min(max(SOC_unclamped(k+1), 0), 1);

        % RC polarization dynamics
        VRC(k+1) = a * VRC(k) ...
                 + R1 * (1 - a) * current_A(k);

    end

end

%% 7. Store outputs

model.time_s = time_s;
model.current_A = current_A;

model.SOC = SOC;
model.SOC_unclamped = SOC_unclamped;

model.VRC_V = VRC;
model.OCV_V = OCV;
model.Vohmic_V = Vohmic;
model.Vterminal_V = Vterminal;

model.RC_coefficient = a;
model.time_constant_s = R1 * C1;

end
