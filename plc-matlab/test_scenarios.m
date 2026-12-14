function tests = test_scenarios
% Closed-loop tests: PLC + simulated plant (WaterPlc + WaterNetworkPlant).
% Run:  runtests("test_scenarios")
tests = functiontests(localfunctions);
end

function [plc, plant] = rig()
rng(3);
plant = WaterNetworkPlant(); plc = WaterPlc();
end

function runFor(plc, plant, seconds, h0, linkAge)
if nargin < 5, linkAge = 0; end
for k = 1:seconds
    h = mod(h0 + k / 3600, 24);
    in = plant.readInputs(); in.Hour = h; in.LinkAge = linkAge;
    plc.scan(in, 1);
    plant.step(plc.outputs(), 1, h);
end
end

function testNormalDayHasNoAlarms(tc)
L = simulate_water_day(24, {}, 'Seed', 2);
verifyEqual(tc, unique(L.alarms), "");
verifyGreaterThan(tc, min(L.pDma, [], 'all'), 1.8);
verifyGreaterThan(tc, min(L.tank), 25); verifyLessThan(tc, max(L.tank), 95);
verifyGreaterThan(tc, min(L.clDma(L.h > 4, :), [], 'all'), 0.4);
end

function testNightBurstDetected(tc)
L = simulate_water_day(3, {1.5, "injectLeak", "burst"}, 'StartHour', 0);
after = L.alarms(L.h > 1.5 + 2/60);
verifyTrue(tc, all(contains(after, "burst3")));
verifyFalse(tc, any(contains(L.alarms, ["burst1" "burst2"])));
end

function testSmallLeakFoundByNightFlow(tc)
L = simulate_water_day(5, {0.5, "injectLeak", "leak"}, 'StartHour', 0);
verifyFalse(tc, any(contains(L.alarms, "burst")));          % too small for burst logic
verifyTrue(tc, contains(L.alarms(end), "nightFlow3"));       % found at 04:00
verifyFalse(tc, contains(L.alarms(end), ["nightFlow1" "nightFlow2"]));
end

function testRawWaterEventStopsIntake(tc)
% river event: the treatment PLC stops the intake, the clear well rides through,
% the pump station keeps supplying clean water, the intake resumes by itself
[plc, plant] = rig();
plant.TankLevel = 40;                       % transfer pumps are running
runFor(plc, plant, 120, 10);
verifyTrue(tc, any(plant.IntakeRunning));
plant.Contamination = true;
runFor(plc, plant, 600, 10);
verifyTrue(tc, plc.Treatment.AlarmRawHigh);
verifyFalse(tc, any(plant.IntakeRunning));
verifyTrue(tc, any(plant.PumpRunning));     % clear well buffers the town
verifyFalse(tc, plc.Station.QualityHold);
verifyLessThan(tc, plant.TurbPlant, 0.3);
plant.Contamination = false;
runFor(plc, plant, 900, 10);
verifyFalse(tc, plc.Treatment.AlarmRawHigh);
verifyTrue(tc, any(plant.IntakeRunning));   % automatic resume
end

function testFilterBreakthroughStopsTankFill(tc)
% backwash impossible (wash pump failed) -> filters break through ->
% plant turbidity > 1 NTU -> quality permit withdrawn -> transfer pumps stop
[plc, plant] = rig();
plant.TankLevel = 40;
plant.BwPumpFault = true;
plant.FilterHL(:) = 2.9;                    % every filter is blinded
runFor(plc, plant, 900, 10);
verifyTrue(tc, plc.Treatment.AlarmBackwashFault);
verifyTrue(tc, plc.Station.QualityHold);
verifyFalse(tc, any(plant.PumpRunning));
end

function testBackwashCycleClosedLoop(tc)
[plc, plant] = rig();
plant.FilterHL(3) = 2.1;
runFor(plc, plant, 90, 10);
verifyEqual(tc, plc.Treatment.BwActive, 3);
verifyEqual(tc, sum(plc.Treatment.Step > 0), 1);       % one filter at a time
runFor(plc, plant, 900, 10);
verifyEqual(tc, plc.Treatment.Step(3), 0);             % back in service
verifyLessThan(tc, plant.FilterHL(3), 0.5);            % washed clean
verifyEqual(tc, plc.Treatment.BwCount, 1);
end

function testPumpFaultFailover(tc)
[plc, plant] = rig();
plant.TankLevel = 40;
runFor(plc, plant, 30, 10);
lead = find(plant.PumpRunning);
plant.PumpFaultInjected(lead) = true;
runFor(plc, plant, 30, 10);
verifyTrue(tc, plc.Station.AlarmPumpFault(lead));
verifyTrue(tc, plant.PumpRunning(3 - lead));
end

function testMode5IsolationAndReroute(tc)
% SPECTRAL, in Mode 5 inside the signed envelope, isolates segment S-17 (2 valves)
[plc, plant] = rig();
for v = ["V-ISO-17" "V-ISO-18"]
    plc.applyCommand(struct('cmd', "setAuthority", 'valve', v, 'value', "REMOTE"));
    plc.applyCommand(struct('cmd', "setClosedLoopAllowed", 'valve', v, 'value', true));
end
plant.LeakMode = "burst";
runFor(plc, plant, 120, 2);
leakBefore = plant.LeakFlow;
verifyGreaterThan(tc, leakBefore, 30);
c = @(v) struct('cmd', "remoteValve", 'source', "SPECTRAL", 'valve', v, 'value', false, ...
    'mode', "ClosedLoop", 'requestId', "ISO-S17");
verifyTrue(tc, plc.applyCommand(c("V-ISO-17")));
runFor(plc, plant, 40, 2);                  % travel 30 s + move gap
verifyTrue(tc, plc.applyCommand(c("V-ISO-18")));
runFor(plc, plant, 40, 2);
verifyEqual(tc, plant.LeakFlow, 0);
verifyFalse(tc, plant.SegmentSupplied);
verifyTrue(tc, plant.Supplied(3));          % rest of DMA3 still in supply
verifyEqual(tc, plc.Network.ClosedLoopActive, 2);
% a third valve is refused at the PLC, whatever SPECTRAL decides
plc.applyCommand(struct('cmd', "setAuthority", 'valve', "V-BYP-23", 'value', "REMOTE"));
plc.applyCommand(struct('cmd', "setClosedLoopAllowed", 'valve', "V-BYP-23", 'value', true));
cb = c("V-BYP-23"); cb.value = true;
verifyFalse(tc, plc.applyCommand(cb));
end

function testSpectralCannotWriteLocalCommands(tc)
[plc, ~] = rig();
for name = ["setMode" "setValve" "setAuthority" "setDosingMode" "resetAlarms"]
    verifyFalse(tc, plc.applyCommand(struct('cmd', name, 'source', "SPECTRAL", 'value', "OFF")));
end
end

function testEStopStopsPumpsAndDosing(tc)
[plc, plant] = rig();
plant.TankLevel = 40;
runFor(plc, plant, 60, 10);
plant.EStop = true;
runFor(plc, plant, 2, 10);
verifyFalse(tc, any(plant.PumpRunning));
verifyEqual(tc, plc.Quality.DoseMgL, 0);
end
