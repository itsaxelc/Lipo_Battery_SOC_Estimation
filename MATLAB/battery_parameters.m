
%% ============================================================
%  LiPo Battery SOC Estimation
%  Centralized battery and simulation parameters
%
%  Initial configuration: one equivalent LiPo cell
%  ECM: Thevenin first-order (1-RC)
%
%  MATLAB compatibility: R2018a
%% ============================================================

%% Battery configuration

battery.N_series = 3;

battery.capacity_Ah = 2.2;
battery.capacity_As = battery.capacity_Ah * 3600;

battery.voltage_nominal_V = 11.1;
battery.voltage_max_V = 12.6;

battery.advertised_discharge_C = 50;
battery.advertised_discharge_A = ...
    battery.advertised_discharge_C * battery.capacity_Ah;

%% Equivalent Circuit Model - 1RC

% Provisional parameters per cell
battery.ECM.R0_cell_Ohm = 0.0065;
battery.ECM.R1_cell_Ohm = 0.00375;
battery.ECM.C1_cell_F = 2500;

% Equivalent parameters for the 3S pack
battery.ECM.R0_Ohm = ...
    battery.N_series * battery.ECM.R0_cell_Ohm;

battery.ECM.R1_Ohm = ...
    battery.N_series * battery.ECM.R1_cell_Ohm;

battery.ECM.C1_F = ...
    battery.ECM.C1_cell_F / battery.N_series;

battery.ECM.tau_s = ...
    battery.ECM.R1_Ohm * battery.ECM.C1_F;

%% Equivalent Circuit Model - Thevenin 1RC

% Provisional parameters per cell
battery.ECM.R0_cell_Ohm = 6.5e-3;
battery.ECM.R1_cell_Ohm = 3.75e-3;
battery.ECM.C1_cell_F   = 2500;

% Equivalent parameters for the complete series pack
battery.ECM.R0_Ohm = ...
    battery.N_series * battery.ECM.R0_cell_Ohm;

battery.ECM.R1_Ohm = ...
    battery.N_series * battery.ECM.R1_cell_Ohm;

battery.ECM.C1_F = ...
    battery.ECM.C1_cell_F / battery.N_series;

% RC time constant
battery.ECM.tau_s = ...
    battery.ECM.R1_Ohm * battery.ECM.C1_F;

%% OCV-SOC characteristic

% Provisional generic cell-level OCV table
battery.OCV.SOC = ...
    [0.1; 0.2; 0.3; 0.4; 0.5; ...
     0.6; 0.7; 0.8; 0.9; 1.0];

battery.OCV.voltage_cell_V = ...
    [3.60; 3.68; 3.73; 3.77; 3.80; ...
     3.84; 3.90; 3.98; 4.08; 4.20];

% Equivalent 3S pack OCV
battery.OCV.voltage_V = ...
    battery.N_series * battery.OCV.voltage_cell_V;

%% 4. Simulation configuration

simulation.Ts_s = 1.0;
simulation.duration_s = 3600;

simulation.SOC_initial = 0.90;
simulation.VRC_initial_V = 0.0;

simulation.temperature_C = 25;

% Current convention:
% Positive current = discharge
% Negative current = charge

simulation.current_positive_is_discharge = true;

%% 5. Model boundaries

model.SOC_min = 0.10;
model.SOC_max = 1.00;

model.ECM_type = 'Thevenin_1RC';

%% 6. Parameter provenance

battery.provenance.capacity = ...
    'Product listing: nominal capacity';

battery.provenance.voltage = ...
    'Product listing: nominal and maximum voltage';

battery.provenance.ECM = ...
    'Provisional engineering estimates; not measured';

battery.provenance.OCV = ...
    'Provisional generic LiPo lookup table; not measured';

battery.provenance.temperature = ...
    'Assumed constant temperature: 25 degC';

%% 7. Display configuration summary

fprintf('\n====================================\n');
fprintf(' LiPo Battery Model Configuration\n');
fprintf('====================================\n');

fprintf('Cells modeled       : %d\n', battery.N_series);
fprintf('Capacity            : %.2f Ah\n', battery.capacity_Ah);
fprintf('Nominal voltage     : %.2f V\n', ...
    battery.voltage_nominal_V);
fprintf('Maximum voltage     : %.2f V\n', ...
    battery.voltage_max_V);

fprintf('\n--- Thevenin 1-RC (3S Pack) ---\n');
fprintf('R0                  : %.3f mOhm\n', ...
    battery.ECM.R0_Ohm * 1000);
fprintf('R1                  : %.3f mOhm\n', ...
    battery.ECM.R1_Ohm * 1000);
fprintf('C1                  : %.2f F\n', ...
    battery.ECM.C1_F);
fprintf('Time constant       : %.3f s\n', ...
    battery.ECM.tau_s);

fprintf('====================================\n\n');
