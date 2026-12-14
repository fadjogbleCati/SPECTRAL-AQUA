function [pulse, reason] = water_command(plc, c, pulse, reason)
% WATER_COMMAND - Applies one HMI / SPECTRAL command to the MATLAB WaterPlc (as the
%   runtime does between two scans) and records what WaterPLC.slx sees for it:
%   held configuration is read from the programs by water_pack_inputs; command
%   pulses go into `pulse`; the mailbox verdict (reason code) into `reason`.
reasonCode = containers.Map({'', 'unknown valve', 'authority LOCAL', 'SPECTRAL link not alive', 'bad mode', 'valve fault', ...
    'another valve is moving', 'valve not in the Mode 5 envelope', 'Mode 5 limit reached', 'nothing to confirm', ...
    'no remote action to roll back'}, {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 9});
if string(c.cmd) == "loadNetwork"           % c.T: a parsed topology (water_topology_parse)
    plc.configureNetwork(c.T);  pulse.NetLoad = 1;
    return
end
ok = plc.applyCommand(c);
switch string(c.cmd)
    case "resetAlarms", pulse.Reset = 1;
    case "setIntakeDuty", if ok, pulse.IntakeDutyCmd = c.value; end
    case "setDuty", if ok, pulse.PumpDutyCmd = c.value; end
    case "startBackwash", if ok, pulse.BwCmd(c.filter) = 1; end
    case {"setValve", "remoteValve", "confirmRemote", "rollbackRemote"}
        codes = struct('setValve', 1, 'remoteValve', 2, 'confirmRemote', 3, 'rollbackRemote', 4);
        pulse.MbCmd = codes.(char(c.cmd));
        kv = find(plc.Network.ValveId == string(c.valve), 1);  if isempty(kv), kv = 0; end
        pulse.MbValve = kv;
        if isfield(c, 'value'), pulse.MbValue = double(c.value); end
        if isfield(c, 'mode')
            pulse.MbMode = 4 * (string(c.mode) == "OperatorApproved") + 5 * (string(c.mode) == "ClosedLoop");
        end
        reason = reasonCode(char(plc.Network.LastReject));
end
end
