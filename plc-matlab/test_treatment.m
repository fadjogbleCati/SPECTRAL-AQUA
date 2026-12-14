function tests = test_treatment
% Unit tests of TreatmentPlantController with synthetic inputs (no plant).
% Run:  runtests("test_treatment")
tests = functiontests(localfunctions);
end

function in = inputs(cw, varargin)
in = struct('ResLevel', cw, 'IntakeRunning', [true true], 'RawFlow', 65, 'RawTurb', 6, ...
    'SettledTurb', 0.3, 'SludgeLevel', [40 40], 'FilterHL', [0.5 0.5 0.5 0.5], ...
    'FilterTurb', [0.1 0.1 0.1 0.1], 'CoagRunning', true, 'BlowerRunning', true, ...
    'BwPumpRunning', true, 'EStop', false, 'PowerOK', true);
for i = 1:2:numel(varargin), in.(varargin{i}) = varargin{i + 1}; end
end

function run(t, in, n)
for k = 1:n, t.scan(in, 1); end
end

function testIntakeFollowsClearWellBand(tc)
t = TreatmentPlantController();
run(t, inputs(70), 2);  verifyEqual(tc, sum(t.Intake), 1);       % lead below 75 %
run(t, inputs(80), 2);  verifyEqual(tc, sum(t.Intake), 1);       % hysteresis
run(t, inputs(93), 400); verifyEqual(tc, sum(t.Intake), 0);      % stop >= 92 % after min run
run(t, inputs(60), 130); verifyEqual(tc, sum(t.Intake), 1);      % lead (after min off)
run(t, inputs(50), 14); verifyEqual(tc, sum(t.Intake), 1);
run(t, inputs(50), 2);  verifyEqual(tc, sum(t.Intake), 2);       % assist after 15 s stagger
end

function testDutyRotatesAndFailsOver(tc)
t = TreatmentPlantController();
run(t, inputs(70), 2); first = find(t.Intake);
run(t, inputs(95), 400); run(t, inputs(70), 130); second = find(t.Intake);
verifyNotEqual(tc, first, second);
in = inputs(70); in.IntakeRunning(second) = false;
run(t, in, 6);
verifyTrue(tc, t.AlarmIntakeFault(second));
verifyEqual(tc, find(t.Intake), first);                          % standby took over
end

function testRawTurbidityStopsAndResumesIntake(tc)
t = TreatmentPlantController();
run(t, inputs(70), 5); verifyEqual(tc, sum(t.Intake), 1);
run(t, inputs(70, 'RawTurb', 120), 119); verifyEqual(tc, sum(t.Intake), 1);
run(t, inputs(70, 'RawTurb', 120), 2);   verifyTrue(tc, t.AlarmRawHigh); verifyEqual(tc, sum(t.Intake), 0);
run(t, inputs(70, 'RawTurb', 80), 400);  verifyTrue(tc, t.AlarmRawHigh);   % 70..100: no resume
run(t, inputs(70, 'RawTurb', 30), 299);  verifyTrue(tc, t.AlarmRawHigh);
run(t, inputs(70, 'RawTurb', 30), 2);    verifyFalse(tc, t.AlarmRawHigh);
run(t, inputs(70, 'RawTurb', 30), 130);  verifyEqual(tc, sum(t.Intake), 1);
end

function testCoagulantDoseIsFlowPacedAndProven(tc)
t = TreatmentPlantController();
run(t, inputs(70, 'RawFlow', 0), 20); verifyEqual(tc, t.CoagDose, 0);       % no flow, no dose
run(t, inputs(70, 'RawTurb', 20), 9);  verifyEqual(tc, t.CoagDose, 0);
run(t, inputs(70, 'RawTurb', 20), 2);  verifyEqual(tc, t.CoagDose, 20, 'AbsTol', 1e-9);  % 10 + 0.5*20
run(t, inputs(70, 'RawTurb', 200), 1); verifyEqual(tc, t.CoagDose, 60);     % capped
run(t, inputs(70, 'RawTurb', -1), 1);
verifyTrue(tc, t.AlarmRawAnalyzer); verifyEqual(tc, t.CoagDose, 60);       % hold last dose
end

function testCoagulantPumpFeedbackFault(tc)
t = TreatmentPlantController();
run(t, inputs(70, 'CoagRunning', false), 20);
verifyTrue(tc, t.AlarmCoagFault);
t.applyCommand(struct('cmd', 'resetAlarms'));
verifyFalse(tc, t.AlarmCoagFault);
end

function testBlowDownCycleAlternatesAndSkipsThinBlanket(tc)
t = TreatmentPlantController();
seen = zeros(0, 2);
for k = 1:1900
    t.scan(inputs(70), 1);
    if any(t.BlowDown), seen(end+1, :) = t.BlowDown; end %#ok<AGROW>
end
verifyEqual(tc, size(seen, 1), 2 * 59);    % TON Q ends the blow on its 60th scan
verifyEqual(tc, unique(seen, 'rows'), [0 1; 1 0]);               % one at a time, both used
t2 = TreatmentPlantController();
run(t2, inputs(70, 'SludgeLevel', [10 10]), 1900);
verifyFalse(tc, any(t2.BlowDown));
run(t2, inputs(70, 'SludgeLevel', [75 10]), 1); verifyEqual(tc, t2.BlowDown, [true false]);  % extra
run(t2, inputs(70, 'SludgeLevel', [60 10]), 1); verifyEqual(tc, t2.BlowDown, [true false]);  % hysteresis
run(t2, inputs(70, 'SludgeLevel', [45 10]), 1); verifyFalse(tc, any(t2.BlowDown));
end

function testBackwashSequenceOnHeadLoss(tc)
t = TreatmentPlantController();
in = inputs(70, 'FilterHL', [0.5 2.2 2.4 0.5]);
run(t, in, 59); verifyEqual(tc, t.BwActive, 0);
run(t, in, 1);  verifyEqual(tc, t.BwActive, 3);                  % dirtiest first, after 60 s
verifyEqual(tc, t.Step, [0 0 1 0]);
verifyFalse(tc, t.FilterInlet(3)); verifyTrue(tc, t.FilterOutlet(3));     % drain
run(t, in, 120); verifyEqual(tc, t.Step(3), 2); verifyTrue(tc, t.AirBlower);
verifyTrue(tc, t.FilterWash(3));
run(t, in, 180); verifyEqual(tc, t.Step(3), 3); verifyTrue(tc, t.BwPump); verifyFalse(tc, t.AirBlower);
run(t, in, 300); verifyEqual(tc, t.Step(3), 4); verifyTrue(tc, t.FilterWaste(3)); verifyTrue(tc, t.FilterInlet(3));
in.FilterHL(3) = 0.3;
run(t, in, 300); verifyEqual(tc, t.Step(3), 0); verifyEqual(tc, t.BwCount, 1);
run(t, in, 1);  verifyEqual(tc, t.BwActive, 2);                  % next one only now
end

function testBackwashPermissives(tc)
t = TreatmentPlantController();
in = inputs(30, 'FilterHL', [2.2 0.5 0.5 0.5]);                  % clear well too low
run(t, in, 100); verifyEqual(tc, t.BwActive, 0); verifyTrue(tc, t.BwBlocked);
t.applyCommand(struct('cmd', 'setFilterEnabled', 'filter', 2, 'value', false));
t.applyCommand(struct('cmd', 'setFilterEnabled', 'filter', 3, 'value', false));
in.ResLevel = 70;
run(t, in, 5); verifyEqual(tc, t.BwActive, 0);                   % would leave < 2 in service
verifyEqual(tc, t.Step, [0 5 5 0]);
t.applyCommand(struct('cmd', 'setFilterEnabled', 'filter', 2, 'value', true));
run(t, in, 2); verifyEqual(tc, t.BwActive, 1);
end

function testBlowerFaultAbortsBackwash(tc)
t = TreatmentPlantController();
in = inputs(70, 'FilterHL', [2.2 0.5 0.5 0.5], 'BlowerRunning', false);
run(t, in, 61 + 120 + 11);
verifyTrue(tc, t.AlarmBackwashFault);
verifyEqual(tc, t.Step(1), 6); verifyFalse(tc, t.FilterInlet(1)); verifyFalse(tc, t.AirBlower);
run(t, inputs(70, 'FilterHL', [0.5 2.2 0.5 0.5]), 100);
verifyEqual(tc, t.BwActive, 0);                                  % no new wash until reset
t.applyCommand(struct('cmd', 'resetAlarms'));
verifyEqual(tc, t.Step(1), 0);
end

function testManualBackwashAndTurbidityRequest(tc)
t = TreatmentPlantController();
verifyTrue(tc, t.applyCommand(struct('cmd', 'startBackwash', 'filter', 4)));
run(t, inputs(70), 1); verifyEqual(tc, t.BwActive, 4);
verifyFalse(tc, t.applyCommand(struct('cmd', 'startBackwash', 'filter', 4)));   % not in service
verifyEqual(tc, t.LastReject, "filter not in service");
verifyFalse(tc, t.applyCommand(struct('cmd', 'setFilterEnabled', 'filter', 4, 'value', false)));
t2 = TreatmentPlantController();
run(t2, inputs(70, 'FilterTurb', [0.1 0.5 0.1 0.1]), 121);
verifyEqual(tc, t2.BwActive, 2);                                 % breakthrough
end

function testEStopAndModes(tc)
t = TreatmentPlantController();
run(t, inputs(70), 20); verifyEqual(tc, sum(t.Intake), 1); verifyGreaterThan(tc, t.CoagDose, 0);
run(t, inputs(70, 'EStop', true), 1);
verifyEqual(tc, sum(t.Intake), 0); verifyEqual(tc, t.CoagDose, 0); verifyFalse(tc, any(t.BlowDown));
t.applyCommand(struct('cmd', 'setTreatmentMode', 'value', 'MANUAL'));
t.applyCommand(struct('cmd', 'setIntake', 'pump', 2, 'value', true));
t.applyCommand(struct('cmd', 'setCoagDose', 'value', 25));
run(t, inputs(95), 20);
verifyEqual(tc, t.Intake, [false true]); verifyEqual(tc, t.CoagDose, 25);
t.applyCommand(struct('cmd', 'setTreatmentMode', 'value', 'OFF'));
run(t, inputs(50), 2); verifyEqual(tc, sum(t.Intake), 0); verifyEqual(tc, t.CoagDose, 0);
end

function testRejectsBadCommands(tc)
t = TreatmentPlantController();
verifyFalse(tc, t.applyCommand(struct('cmd', 'setTreatmentMode', 'value', 'FAST')));
verifyFalse(tc, t.applyCommand(struct('cmd', 'setIntake', 'pump', 3, 'value', true)));
verifyFalse(tc, t.applyCommand(struct('cmd', 'setClearWellBand', 'start', 80, 'stop', 85)));
verifyFalse(tc, t.applyCommand(struct('cmd', 'setCoagDose', 'value', 90)));
verifyFalse(tc, t.applyCommand(struct('cmd', 'startBackwash', 'filter', 7)));
p = WaterPlc();
verifyFalse(tc, p.applyCommand(struct('cmd', 'startBackwash', 'filter', 1, 'source', 'SPECTRAL')));
verifyEqual(tc, p.LastReject, "not allowed from SPECTRAL");
verifyTrue(tc, p.applyCommand(struct('cmd', 'startBackwash', 'filter', 1)));
end
