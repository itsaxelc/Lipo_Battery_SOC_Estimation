
function soc_est = coulomb_counting(current_A, time_s, ...
                                    capacity_As, SOC_initial, eta)

% COULOMB_COUNTING
% Battery State of Charge estimation using current integration.
%
% Convention:
%   I > 0 : Discharging
%   I < 0 : Charging
%
% Inputs:
%   current_A  : Measured current [A]
%   time_s     : Time vector [s]
%   capacity_As: Battery capacity [A.s]
%   SOC_initial: Initial SOC [0...1]
%   eta        : Coulombic efficiency [0...1]
%
% Output:
%   soc_est    : Estimated SOC [0...1]

    current_A = current_A(:);
    time_s = time_s(:);

    N = length(current_A);

    if length(time_s) ~= N
        error('Current and time vectors must have the same length.');
    end

    if capacity_As <= 0
        error('Battery capacity must be positive.');
    end

    if SOC_initial < 0 || SOC_initial > 1
        error('Initial SOC must be between 0 and 1.');
    end

    if eta <= 0 || eta > 1
        error('Coulombic efficiency must be in (0,1].');
    end

    if any(diff(time_s) <= 0)
        error('Time vector must be strictly increasing.');
    end

    soc_est = zeros(N,1);
    soc_est(1) = SOC_initial;

    for k = 2:N

        dt = time_s(k) - time_s(k-1);

        soc_est(k) = soc_est(k-1) ...
                   - eta * current_A(k-1) * dt / capacity_As;

        soc_est(k) = min(max(soc_est(k),0),1);

    end

end


