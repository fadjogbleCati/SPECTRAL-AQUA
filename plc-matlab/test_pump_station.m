function tests = test_pump_station
% Unit tests for the pump station program.  Run:  runtests("test_pump_station")
tests = functiontests(localfunctions);
end

function in = inputs(tank, varargin)
in = struct('TankLevel', tank, 'ResLevel', 70, 'PumpRunning', [true true], ...
    'DischargeBar', 3.5, 'EStop', false, 'PowerOK', true, 'QualityOK', true);
for k = 1:2:numel(varargin), in.(varargin{k}) = varargin{k + 1}; end
end

function plc = run(plc, in, n)
for k = 1:n, plc.scan(in, 1); end
end

function testStartsBelowStartLevelStopsAtStop(tc)
plc = PumpStationController();
run(plc, inputs(60), 3);
verifyFalse(tc, any(plc.Pump));                % inside the band, no demand yet
run(plc, inputs(40), 1);
verifyEqual(tc, sum(plc.Pump), 1);             % duty pump only
run(plc, inputs(70), 130);
verifyEqual(tc, sum(plc.Pump), 1);             % hysteresis: keep filling
run(plc, inputs(91), 1);
verifyFalse(tc, any(plc.Pump));
end

function testDutyRotatesEachCycle(tc)
plc = PumpStationController();
run(plc, inputs(40), 1); first = find(plc.Pump);
run(plc, inputs(91), 130); run(plc, inputs(91), 70);   % stop, min off elapsed
run(plc, inputs(40), 1); second = find(plc.Pump);
verifyNotEqual(tc, first, second);
end

function testAssistJoinsAfterStagger(tc)
plc = PumpStationController();
run(plc, inputs(25), 5);
verifyEqual(tc, sum(plc.Pump), 1);             % stagger delay
run(plc, inputs(25), 6);
verifyEqual(tc, sum(plc.Pump), 2);
run(plc, inputs(55), 125);
verifyEqual(tc, sum(plc.Pump), 1);             % assist leaves at AssistStop after min run
end

function testMinRunTimeAntiCycling(tc)
plc = PumpStationController();
run(plc, inputs(40), 1);
verifyEqual(tc, sum(plc.Pump), 1);
plc.TankStart = 30; plc.TankStop = 41;          % demand drops at once
run(plc, inputs(42), 10);
verifyEqual(tc, sum(plc.Pump), 1);              % kept on: min run time
run(plc, inputs(42), 115);
verifyFalse(tc, any(plc.Pump));
end

function testFeedbackFaultFailsOver(tc)
plc = PumpStationController();
in = inputs(40); in.PumpRunning = [false true];
run(plc, in, 1); lead = find(plc.Pump);
if lead == 2, in.PumpRunning = [true false]; end
run(plc, in, 7);
verifyTrue(tc, plc.AlarmPumpFault(lead));
verifyFalse(tc, plc.Pump(lead));
run(plc, in, 2);
verifyTrue(tc, plc.Pump(3 - lead));             % standby took over
end

function testDryRunProtectionWithHysteresis(tc)
plc = PumpStationController();
run(plc, inputs(40, 'ResLevel', 10), 1);
verifyTrue(tc, plc.AlarmResLow); verifyFalse(tc, any(plc.Pump));
run(plc, inputs(40, 'ResLevel', 20), 1);
verifyTrue(tc, plc.AlarmResLow);                % still below reset
run(plc, inputs(40, 'ResLevel', 35), 1);
verifyFalse(tc, plc.AlarmResLow); verifyTrue(tc, any(plc.Pump));
end

function testDeadHeadTripLatched(tc)
plc = PumpStationController();
run(plc, inputs(40, 'DischargeBar', 5.9), 11);
verifyTrue(tc, plc.AlarmDeadHead); verifyFalse(tc, any(plc.Pump));
run(plc, inputs(40), 5);
verifyFalse(tc, any(plc.Pump));                 % latched until reset
plc.applyCommand(struct('cmd', "resetAlarms"));
run(plc, inputs(40), 1);
verifyFalse(tc, any(plc.Pump));                 % min off time after the trip
run(plc, inputs(40), 60);
verifyTrue(tc, any(plc.Pump));
end

function testQualityHoldStopsPumping(tc)
plc = PumpStationController();
run(plc, inputs(40), 1); verifyTrue(tc, any(plc.Pump));
run(plc, inputs(40, 'QualityOK', false), 1);
verifyTrue(tc, plc.QualityHold); verifyFalse(tc, any(plc.Pump));
end

function testEStopAndPowerFail(tc)
plc = PumpStationController();
run(plc, inputs(40, 'EStop', true), 1); verifyFalse(tc, any(plc.Pump));
run(plc, inputs(40, 'PowerOK', false), 1); verifyTrue(tc, plc.AlarmPowerFail); verifyFalse(tc, any(plc.Pump));
end

function testManualAndOffModes(tc)
plc = PumpStationController();
plc.applyCommand(struct('cmd', "setMode", 'value', "MANUAL"));
plc.applyCommand(struct('cmd', "setPump", 'pump', 2, 'value', true));
run(plc, inputs(95), 1);
verifyEqual(tc, plc.Pump, [false true]);       % manual, tank above stop is fine
run(plc, inputs(98), 1);
verifyFalse(tc, any(plc.Pump));                % high-high interlock still active
plc.applyCommand(struct('cmd', "setMode", 'value', "OFF"));
run(plc, inputs(20), 1); verifyFalse(tc, any(plc.Pump));
end

function testRejectsBadCommands(tc)
plc = PumpStationController();
verifyFalse(tc, plc.applyCommand(struct('cmd', "setTankBand", 'start', 80, 'stop', 60)));
verifyFalse(tc, plc.applyCommand(struct('cmd', "setTankBand", 'start', 50, 'stop', 98)));
verifyFalse(tc, plc.applyCommand(struct('cmd', "setPump", 'pump', 3, 'value', true)));
verifyFalse(tc, plc.applyCommand(struct('cmd', "setMode", 'value', "TURBO")));
verifyTrue(tc, plc.applyCommand(struct('cmd', "setTankBand", 'start', 40, 'stop', 85)));
end
