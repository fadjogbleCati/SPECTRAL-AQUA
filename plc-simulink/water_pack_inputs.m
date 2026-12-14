function urow = water_pack_inputs(io, in, plc, pulse)
% WATER_PACK_INPUTS - One scan of WaterPLC.slx root inputs (water_io order) from the
%   field inputs struct `in`, the HMI configuration held in the WaterPlc programs, the
%   loaded network topology and the command pulses of this scan.
%   Network arrays fill the first slots of the fixed maximum sizes (topology order);
%   the unused slots are 0, unless `in` already carries values for them (the fuzz test
%   puts noise there to show that the logic ignores them).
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
u.DmaEn = true(1, N.NumDma); u.ValveEn = true(1, numel(N.ValveId));
u.NormalOpen = N.NormalOpen; u.DmaInlet = N.DmaInlet;
for f = string(fieldnames(pulse))', u.(f) = pulse.(f); end
urow = cell2mat(cellfun(@(n, w) slots(u.(n), w, 0), io.in(:,1)', io.in(:,2)', 'UniformOutput', false));
end

function v = slots(v, w, fill)
v = double(v(:)');
assert(numel(v) <= w, 'more values than slots');
v = [v, repmat(fill, 1, w - numel(v))];
end
