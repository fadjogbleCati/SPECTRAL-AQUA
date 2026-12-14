function tests = test_quality
% Unit tests for the dosing / water-quality program.  Run:  runtests("test_quality")
tests = functiontests(localfunctions);
end

function in = inputs(varargin)
in = struct('PumpFlow', 130, 'ClPlant', 0.8, 'TurbPlant', 0.2, 'EStop', false, ...
    'ClDma', [0.7 0.6 0.55], 'TurbDma', [0.2 0.2 0.2], 'PhDma', [7.4 7.4 7.4]);
for k = 1:2:numel(varargin), in.(varargin{k}) = varargin{k + 1}; end
end

function run(q, n, varargin)
for k = 1:n, q.scan(inputs(varargin{:}), 1); end
end

function testNoDosingWithoutProvenFlow(tc)
q = QualityController();
run(q, 5);
verifyEqual(tc, q.DoseMgL, 0);                  % flow not yet proven
run(q, 6);
verifyGreaterThan(tc, q.DoseMgL, 0.5);
run(q, 1, 'PumpFlow', 0);
verifyEqual(tc, q.DoseMgL, 0);                  % pumps stopped: dosing stops at once
end

function testPiTrimRaisesDoseWhenResidualLow(tc)
q = QualityController();
run(q, 11);
d0 = q.DoseMgL;
run(q, 300, 'ClPlant', 0.5);
verifyGreaterThan(tc, q.DoseMgL, d0 + 0.3);
verifyLessThanOrEqual(tc, q.DoseMgL, q.FfDose + q.TrimMax + 1e-9);   % anti-windup
end

function testAnalyzerFaultHoldsDose(tc)
q = QualityController();
run(q, 11); run(q, 200, 'ClPlant', 0.6);
d = q.DoseMgL;
run(q, 300, 'ClPlant', -1);
verifyTrue(tc, q.AlarmAnalyzer(1));
verifyEqual(tc, q.DoseMgL, d, 'AbsTol', 1e-9);   % fail-safe: keep disinfecting
end

function testOverdoseTrip(tc)
q = QualityController();
run(q, 75, 'ClPlant', 2.8);
verifyTrue(tc, q.AlarmOverdose);
verifyEqual(tc, q.DoseMgL, 0);
q.applyCommand(struct('cmd', "resetAlarms"));
run(q, 1);
verifyGreaterThan(tc, q.DoseMgL, 0);
end

function testTurbidityWithdrawsQualityPermit(tc)
q = QualityController();
run(q, 59, 'TurbPlant', 2.0); verifyTrue(tc, q.QualityOK);
run(q, 2, 'TurbPlant', 2.0);  verifyFalse(tc, q.QualityOK);
run(q, 60, 'TurbPlant', 0.5); verifyFalse(tc, q.QualityOK);   % needs 120 s clear
run(q, 61, 'TurbPlant', 0.5); verifyTrue(tc, q.QualityOK);
end

function testDmaChlorineLowAlarm(tc)
q = QualityController();
run(q, 301, 'ClDma', [0.7 0.15 0.55]);
verifyEqual(tc, q.AlarmDmaClLow, [false true false]);
run(q, 1, 'ClDma', [0.7 0.3 0.55]);
verifyFalse(tc, q.AlarmDmaClLow(2));
end

function testDmaPhAndTurbidity(tc)
q = QualityController();
run(q, 301, 'PhDma', [7.4 7.4 6.2], 'TurbDma', [0.2 1.5 0.2]);
verifyTrue(tc, q.AlarmDmaPh(3)); verifyTrue(tc, q.AlarmDmaTurb(2));
end

function testModesAndValidation(tc)
q = QualityController();
verifyTrue(tc, q.applyCommand(struct('cmd', "setDosingMode", 'value', "MANUAL")));
verifyTrue(tc, q.applyCommand(struct('cmd', "setManualDose", 'value', 1.5)));
run(q, 11); verifyEqual(tc, q.DoseMgL, 1.5);
verifyFalse(tc, q.applyCommand(struct('cmd', "setManualDose", 'value', 9)));
verifyFalse(tc, q.applyCommand(struct('cmd', "setChlorineSetpoint", 'value', 4)));
q.applyCommand(struct('cmd', "setDosingMode", 'value', "OFF"));
run(q, 1); verifyEqual(tc, q.DoseMgL, 0);
end
