function tests = test_network
% Unit tests for the network program and the SPECTRAL write path (Mode 4 / Mode 5).
% Run:  runtests("test_network")
tests = functiontests(localfunctions);
end

function in = inputs(net, varargin)
% limit switches follow the command at once (valves already at position)
in = struct('ValveOpenLS', net.Cmd, 'ValveClosedLS', ~net.Cmd, ...
    'DmaFlow', [30 25 35], 'DmaPressBar', [2.8 2.6 3.0], 'Hour', 12, 'LinkAge', 1);
for k = 1:2:numel(varargin), in.(varargin{k}) = varargin{k + 1}; end
end

function run(net, n, varargin)
for k = 1:n, net.scan(inputs(net, varargin{:}), 1); end
end

function c = remote(valve, value, mode)
c = struct('cmd', "remoteValve", 'source', "SPECTRAL", 'valve', valve, ...
    'value', value, 'mode', mode, 'requestId', "REQ-1");
end

function net = remoteReady()
net = NetworkController();
for v = ["V-ISO-17" "V-ISO-18" "V-BYP-23"]
    net.applyCommand(struct('cmd', "setAuthority", 'valve', v, 'value', "REMOTE"));
end
run(net, 6);
end

function testHmiValveCommand(tc)
net = NetworkController(); run(net, 6);
verifyTrue(tc, net.applyCommand(struct('cmd', "setValve", 'valve', "V-DMA2", 'value', false)));
run(net, 1);
verifyFalse(tc, net.ValveOut(2));
verifyEqual(tc, net.CmdSource(2), "HMI");
end

function testRemoteRejectedWhenAuthorityLocal(tc)
net = NetworkController(); run(net, 6);
verifyFalse(tc, net.applyCommand(remote("V-ISO-17", false, "OperatorApproved")));
verifyEqual(tc, net.LastReject, "authority LOCAL");
end

function testOnlyLocalCanGrantAuthorityOrEnvelope(tc)
net = NetworkController();
c = struct('cmd', "setAuthority", 'source', "SPECTRAL", 'valve', "V-ISO-17", 'value', "REMOTE");
verifyFalse(tc, net.applyCommand(c));
c = struct('cmd', "setClosedLoopAllowed", 'source', "SPECTRAL", 'valve', "V-ISO-17", 'value', true);
verifyFalse(tc, net.applyCommand(c));
end

function testMode4ApprovedWrite(tc)
net = remoteReady();
verifyTrue(tc, net.applyCommand(remote("V-ISO-17", false, "OperatorApproved")));
run(net, 1);
verifyFalse(tc, net.ValveOut(4));
verifyEqual(tc, net.CmdSource(4), "OperatorApproved");
verifyEqual(tc, net.RequestId(4), "REQ-1");
run(net, 2000);
verifyFalse(tc, net.ValveOut(4));               % Mode 4: no automatic revert
end

function testRemoteRejectedWhenLinkDead(tc)
net = remoteReady();
run(net, 1, 'LinkAge', 30);
verifyTrue(tc, net.AlarmLinkLost);
verifyFalse(tc, net.applyCommand(remote("V-ISO-17", false, "OperatorApproved")));
end

function testMode5NeedsEnvelope(tc)
net = remoteReady();
verifyFalse(tc, net.applyCommand(remote("V-ISO-17", false, "ClosedLoop")));
verifyEqual(tc, net.LastReject, "valve not in the Mode 5 envelope");
net.applyCommand(struct('cmd', "setClosedLoopAllowed", 'valve', "V-ISO-17", 'value', true));
verifyTrue(tc, net.applyCommand(remote("V-ISO-17", false, "ClosedLoop")));
end

function testMode5RevertsUnlessConfirmed(tc)
net = remoteReady(); net.RevertTimeout = 60;
net.applyCommand(struct('cmd', "setClosedLoopAllowed", 'valve', "V-ISO-17", 'value', true));
net.applyCommand(remote("V-ISO-17", false, "ClosedLoop"));
run(net, 30); verifyFalse(tc, net.ValveOut(4));
run(net, 31); verifyTrue(tc, net.ValveOut(4));   % reverted to the state before
verifyEqual(tc, net.CmdSource(4), "REVERTED");
verifyEqual(tc, net.RevertCount, 1);
end

function testMode5ConfirmKeepsAction(tc)
net = remoteReady(); net.RevertTimeout = 60;
net.applyCommand(struct('cmd', "setClosedLoopAllowed", 'valve', "V-ISO-17", 'value', true));
net.applyCommand(remote("V-ISO-17", false, "ClosedLoop"));
run(net, 30);
verifyTrue(tc, net.applyCommand(struct('cmd', "confirmRemote", 'source', "SPECTRAL", 'valve', "V-ISO-17")));
run(net, 100);
verifyFalse(tc, net.ValveOut(4));
verifyEqual(tc, net.CmdSource(4), "ClosedLoopConfirmed");
end

function testMode5MaxTwoValves(tc)
net = remoteReady();
for v = ["V-ISO-17" "V-ISO-18" "V-BYP-23"]
    net.applyCommand(struct('cmd', "setClosedLoopAllowed", 'valve', v, 'value', true));
end
verifyTrue(tc, net.applyCommand(remote("V-ISO-17", false, "ClosedLoop"))); run(net, 6);
verifyTrue(tc, net.applyCommand(remote("V-ISO-18", false, "ClosedLoop"))); run(net, 6);
verifyFalse(tc, net.applyCommand(remote("V-BYP-23", true, "ClosedLoop")));
verifyEqual(tc, net.LastReject, "Mode 5 limit reached");
end

function testRollback(tc)
net = remoteReady();
net.applyCommand(remote("V-BYP-23", true, "OperatorApproved")); run(net, 6);
verifyTrue(tc, net.ValveOut(6));
verifyTrue(tc, net.applyCommand(struct('cmd', "rollbackRemote", 'source', "SPECTRAL", 'valve', "V-BYP-23")));
run(net, 1);
verifyFalse(tc, net.ValveOut(6));
end

function testOneValveMovesAtATime(tc)
net = remoteReady();
net.applyCommand(remote("V-ISO-17", false, "OperatorApproved"));
% same scan: the first move is still pending
verifyFalse(tc, net.applyCommand(remote("V-ISO-18", false, "OperatorApproved")));
verifyEqual(tc, net.LastReject, "another valve is moving");
run(net, 1);
verifyFalse(tc, net.applyCommand(remote("V-ISO-18", false, "OperatorApproved")));   % move gap
run(net, 5);
verifyTrue(tc, net.applyCommand(remote("V-ISO-18", false, "OperatorApproved")));
end

function testStuckValveFault(tc)
net = NetworkController(); run(net, 6);
net.applyCommand(struct('cmd', "setValve", 'valve', "V-DMA1", 'value', false));
in = inputs(net); in.ValveOpenLS(1) = true; in.ValveClosedLS(1) = false;   % does not move
for k = 1:61, net.scan(in, 1); end
verifyTrue(tc, net.AlarmValveFault(1));
end

function testBurstDetectionLatched(tc)
net = NetworkController();
run(net, 700);                                   % armed, baseline 35 m3/h in DMA3
run(net, 29, 'DmaFlow', [30 25 90]);
verifyFalse(tc, net.AlarmBurst(3));              % not yet confirmed
run(net, 2, 'DmaFlow', [30 25 90]);
verifyTrue(tc, net.AlarmBurst(3));
run(net, 10);
verifyTrue(tc, net.AlarmBurst(3));               % latched
end

function testBurstAutoIsolateIsOptIn(tc)
net = NetworkController(); run(net, 700);
run(net, 31, 'DmaFlow', [30 25 90]);
verifyTrue(tc, net.ValveOut(3));                 % default: alarm only
net = NetworkController(); run(net, 700);
net.applyCommand(struct('cmd', "setBurstAutoIsolate", 'dma', 3, 'value', true));
run(net, 31, 'DmaFlow', [30 25 90]);
verifyFalse(tc, net.ValveOut(3));
verifyEqual(tc, net.CmdSource(3), "LOCAL-PROTECT");
end

function testNoFalseBurstOnDemandRamp(tc)
net = NetworkController();
for k = 1:7200                                   % smooth 2 h ramp 20 -> 80 m3/h
    q = 20 + 60 * k / 7200;
    net.scan(inputs(net, 'DmaFlow', [q q q]), 1);
end
verifyFalse(tc, any(net.AlarmBurst));
end

function testLowPressureWithHysteresis(tc)
net = NetworkController();
run(net, 61, 'DmaPressBar', [2.8 1.2 3.0]);
verifyTrue(tc, net.AlarmLowPressure(2));
run(net, 5, 'DmaPressBar', [2.8 1.7 3.0]);
verifyTrue(tc, net.AlarmLowPressure(2));         % inside hysteresis
run(net, 1, 'DmaPressBar', [2.8 1.9 3.0]);
verifyFalse(tc, net.AlarmLowPressure(2));
end

function testPressureSensorFault(tc)
net = NetworkController();
run(net, 100, 'DmaPressBar', [2.8 -2.5 3.0]);
verifyTrue(tc, net.AlarmPressureSensor(2));
verifyFalse(tc, net.AlarmLowPressure(2));        % a broken sensor is not low pressure
end

function testMinimumNightFlow(tc)
net = NetworkController();
for h = 1.5:1/3600:4.2
    net.scan(inputs(net, 'Hour', h, 'DmaFlow', [15 12 30]), 1);
end
verifyEqual(tc, net.MnfLast, [15 12 30], 'AbsTol', 1e-6);
verifyEqual(tc, net.AlarmNightFlow, [false false true]);
end

function testNoFalseBurstAtStartUp(tc)
% PLC restarts at 06:00: first reading is low, real flow is already at the morning level
net = NetworkController();
run(net, 1, 'DmaFlow', [17 13 20]);
run(net, 900, 'DmaFlow', [45 36 54]);
verifyFalse(tc, any(net.AlarmBurst));
run(net, 31, 'DmaFlow', [45 36 130]);
verifyTrue(tc, net.AlarmBurst(3));               % and armed afterwards
end
