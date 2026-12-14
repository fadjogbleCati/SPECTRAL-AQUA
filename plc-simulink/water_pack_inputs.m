function urow = water_pack_inputs(io, in, plc, pulse)
% WATER_PACK_INPUTS - One scan of WaterPLC.slx root inputs (water_io order) from the
%   field inputs struct `in`, the HMI configuration held in the WaterPlc programs and
%   the command pulses of this scan.
T = plc.Treatment; Q = plc.Quality; S = plc.Station; N = plc.Network;
modeNum = @(m) double(m == "AUTO") + 2 * double(m == "MANUAL");
u = in;
u.TMode = modeNum(T.Mode); u.IntakeEnabled = T.IntakeEnabled; u.ManualIntake = T.ManualIntake;
u.CwStart = T.CwStart; u.CwStop = T.CwStop; u.ManualCoagDose = T.ManualCoagDose; u.FilterEnabled = T.FilterEnabled;
u.QMode = modeNum(Q.Mode); u.ClSet = Q.ClSet; u.ManualDose = Q.ManualDose;
u.SMode = modeNum(S.Mode); u.PumpEnabled = S.PumpEnabled; u.ManualPump = S.ManualPump;
u.TankStart = S.TankStart; u.TankStop = S.TankStop; u.AssistStart = S.AssistStart; u.AssistStop = S.AssistStop;
u.AuthRemote = N.Authority == "REMOTE"; u.AllowCL = N.AllowClosedLoop; u.BurstAutoIsolate = N.BurstAutoIsolate;
u.LowPressBar = N.LowPressBar; u.MnfLimit = N.MnfLimit;
for f = string(fieldnames(pulse))', u.(f) = pulse.(f); end
urow = cell2mat(cellfun(@(n) double(u.(n)(:)'), io.in(:,1)', 'UniformOutput', false));
end
