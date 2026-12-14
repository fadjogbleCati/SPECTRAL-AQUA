function sig = water_signal_bus(plc, plant)
% WATER_SIGNAL_BUS - Flat list of field signals, in the shape of the SPECTRAL DAF
%   normalised signal bus: one row per tag with value, UCUM unit, quality.
%   The same tags are used by the IEC 61131-3 port (WaterNetwork.st) and by the
%   SPECTRAL water domain pack, so the soft-PLC, a real PLC (via OPC UA) and the
%   DAF simulator are interchangeable signal sources.
%   quality: "good" | "bad" (sensor fault) - mirrors OPC UA status codes.
S = plc.Station; N = plc.Network; Q = plc.Quality; T = plc.Treatment;
rows = {};
    function add(tag, v, unit, bad)
        if nargin < 4, bad = false; end
        q = "good"; if bad, q = "bad"; end
        if islogical(v), v = double(v); end
        rows(end+1, :) = {tag, v, unit, q};
    end
add("WTP.FT01.RawFlow",   plant.RawFlow, "m3/h");
add("WTP.AIT01.RawTurb",  T.DiagRawTurb, "[NTU]", T.AlarmRawAnalyzer);
add("WTP.AIT02.SetTurb",  plant.SettledTurb, "[NTU]");
add("WTP.DP02.DoseSP",    T.CoagDose, "mg/L");
for i = 1:2
    add("WTP.IP" + i + ".RunCmd",  T.Intake(i), "1");
    add("WTP.IP" + i + ".Running", plant.IntakeRunning(i), "1");
    add("WTP.CL" + i + ".LT01.Sludge", plant.SludgeLevel(i), "%");
    add("WTP.CL" + i + ".BD.OpenCmd",  T.BlowDown(i), "1");
end
for i = 1:4
    f = "WTP.F" + i;
    add(f + ".PDT01.HeadLoss", plant.FilterHL(i), "m");
    add(f + ".AIT01.Turb",     plant.FilterTurb(i), "[NTU]");
    add(f + ".Step",           T.Step(i), "1");
end
add("WTP.AB1.Running",    plant.BlowerRunning, "1");
add("WTP.BWP1.Running",   plant.BwPumpRunning, "1");
add("T1.LT01.Level",     plant.TankLevel, "%");
add("R1.LT01.Level",     plant.ResLevel, "%");
add("PS1.FT01.Flow",     plant.PumpFlow, "m3/h");
add("PS1.PT01.Pressure", plant.DischargeM / 10.2, "bar");
for i = 1:2
    p = "PS1.PU" + i;
    add(p + ".RunCmd",   S.Pump(i), "1");
    add(p + ".Running",  plant.PumpRunning(i), "1");
    add(p + ".Fault",    S.AlarmPumpFault(i), "1");
end
add("PS1.DP01.DoseSP",   Q.DoseMgL, "mg/L");
add("PS1.AIT01.Cl",      Q.ClPlant, "mg/L", Q.AlarmAnalyzer(1));
add("PS1.AIT02.Turb",    Q.TurbPlant, "[NTU]");
for i = 1:numel(plant.DmaId)
    d = plant.DmaId(i);
    add(d + ".FT01.Flow",     plant.DmaFlow(i), "m3/h");
    add(d + ".PT01.Pressure", plant.DmaPressM(i) / 10.2, "bar", N.AlarmPressureSensor(i));
    add(d + ".AIT01.Cl",      Q.ClDma(i), "mg/L", Q.AlarmAnalyzer(i + 1));
    add(d + ".AIT02.Turb",    Q.TurbDma(i), "[NTU]");
    add(d + ".AIT03.pH",      Q.PhDma(i), "[pH]");
end
for k = 1:numel(N.ValveId)
    v = N.ValveId(k);
    add(v + ".OpenCmd",  N.ValveOut(k), "1");
    add(v + ".Position", plant.ValvePos(k), "%");
    add(v + ".ZSO",      plant.ValvePos(k) >= 98, "1");   % open limit switch
    add(v + ".ZSC",      plant.ValvePos(k) <= 2, "1");    % closed limit switch
end
for s = 1:numel(plant.SegId)
    add(plant.SegId(s) + ".Supplied", plant.SegmentSupplied(s), "1");   % fed through an isolation valve
end
sig = cell2struct(rows, {'tag', 'value', 'unit', 'quality'}, 2);
end
