function p = water_no_pulse()
% WATER_NO_PULSE - Command pulses of a scan with no command.
p = struct('Reset', 0, 'IntakeDutyCmd', 0, 'BwCmd', [0 0 0 0], 'PumpDutyCmd', 0, ...
    'NetLoad', 0, 'MbCmd', 0, 'MbValve', 0, 'MbValue', 0, 'MbMode', 0);
end
