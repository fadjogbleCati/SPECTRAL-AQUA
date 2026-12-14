function a = water_alarm_list(plc)
% WATER_ALARM_LIST - Names of all active alarms of a WaterPlc (for logs, events, HMI).
S = plc.Station; N = plc.Network; Q = plc.Quality; T = plc.Treatment;
a = strings(1, 0);
no = extractAfter(N.DmaId, 3);      % DMA number from its id (DMA3 -> "3"), used in alarm names
for i = 1:2, if T.AlarmIntakeFault(i), a(end+1) = "intakeFault" + i; end, end
if T.AlarmRawHigh,       a(end+1) = "rawTurbidityHigh"; end
if T.AlarmRawAnalyzer,   a(end+1) = "analyzerRaw"; end
if T.AlarmCoagFault,     a(end+1) = "coagulantPumpFault"; end
if T.AlarmSettledHigh,   a(end+1) = "settledTurbidityHigh"; end
for i = 1:2, if T.AlarmSludgeHigh(i), a(end+1) = "sludgeHigh" + i; end, end
for i = 1:4, if T.AlarmFilterHL(i), a(end+1) = "filterHeadLoss" + i; end, end
if T.AlarmBackwashFault, a(end+1) = "backwashFault"; end
if T.AlarmNoFilter,      a(end+1) = "noFilterInService"; end
for i = 1:2, if S.AlarmPumpFault(i), a(end+1) = "pumpFault" + i; end, end
if S.AlarmResLow,    a(end+1) = "reservoirLow"; end
if S.AlarmTankHH,    a(end+1) = "tankHighHigh"; end
if S.AlarmDeadHead,  a(end+1) = "deadHead"; end
if S.AlarmPowerFail, a(end+1) = "powerFail"; end
if S.QualityHold,    a(end+1) = "qualityHold"; end
if S.EStop,          a(end+1) = "eStop"; end
for i = 1:N.NumDma
    if N.AlarmLowPressure(i),    a(end+1) = "lowPressure" + no(i); end
    if N.AlarmBurst(i),          a(end+1) = "burst" + no(i); end
    if N.AlarmNightFlow(i),      a(end+1) = "nightFlow" + no(i); end
    if N.AlarmPressureSensor(i), a(end+1) = "pressureSensor" + no(i); end
end
for k = 1:numel(N.ValveId)
    if N.AlarmValveFault(k), a(end+1) = "valveFault:" + N.ValveId(k); end
end
if N.AlarmLinkLost, a(end+1) = "spectralLinkLost"; end
an = ["Plant" "Dma" + no];
for i = 1:numel(an), if Q.AlarmAnalyzer(i), a(end+1) = "analyzer" + an(i); end, end
if Q.AlarmOverdose,  a(end+1) = "overdose"; end
if Q.AlarmPlantTurb, a(end+1) = "plantTurbidity"; end
for i = 1:numel(Q.AlarmDmaClLow)
    if Q.AlarmDmaClLow(i),  a(end+1) = "chlorineLow" + no(i); end
    if Q.AlarmDmaClHigh(i), a(end+1) = "chlorineHigh" + no(i); end
    if Q.AlarmDmaTurb(i),   a(end+1) = "turbidity" + no(i); end
    if Q.AlarmDmaPh(i),     a(end+1) = "ph" + no(i); end
end
end
