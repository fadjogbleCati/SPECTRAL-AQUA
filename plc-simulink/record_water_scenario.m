function sc = record_water_scenario(hours, dt, net)
% RECORD_WATER_SCENARIO - Closed-loop run of the MATLAB water soft-PLC
% (WaterPlc: treatment -> quality -> pump station -> network) against
% WaterNetworkPlant through a scripted night, recording per scan every PLC
% input (U) and output (Y) in WaterPLC.slx port order (water_io.m), so the
% Simulink model can be fed the same inputs and compared scan by scan.
%
% The script exercises every program: manual backwashes, blower / wash-pump
% aborts, filter disable, a river event, analyzer / coagulant / intake faults,
% MANUAL / OFF modes, duty changes, pump fault, dead-head, overdose, DMA
% analyzer and pressure transmitter faults, a burst with local auto-isolation,
% minimum night flow, the full SPECTRAL write path (link dead, Mode 5 close,
% busy, authority, envelope, Mode 5 limit, Mode 4, rollback, confirm, revert
% after 15 min, bad mode, unknown valve), a stuck valve, link loss, mains
% failure and E-stop.
%
%   sc = record_water_scenario(14, 1)   % 14 process hours from 20:00, 1 s scans
%   n = water_test_topologies();
%   sc = record_water_scenario(14, 1, n.five)   % the same night on another network
%   (the script uses DMA1..3, V-DMA1..3, V-ISO-17/18 and V-BYP-23: the network
%   must have them, in the same positions)
arguments
    hours (1,1) double = 14
    dt (1,1) double = 1
    net = []
end
here = fileparts(mfilename('fullpath'));
addpath(fullfile(fileparts(here), 'plc-matlab'));
rng(11);
io = water_io();
plc = WaterPlc();
if isempty(net), plant = WaterNetworkPlant(); else, plant = WaterNetworkPlant(net); plc.configureNetwork(net); end
startHour = 20;
N_ = round(hours * 3600 / dt);
nu = sum(cell2mat(io.in(:,2)));  ny = sum(cell2mat(io.out(:,3)));
U = zeros(N_, nu);  Y = zeros(N_, ny);
linkUp = false;  lastReason = 0;
pulse = struct();

% ---------------- the script: {hour after start, action} ------------------------
sp = @(v) struct('cmd', "remoteValve", 'source', "SPECTRAL", 'valve', v{1}, 'value', v{2}, 'mode', v{3}, 'requestId', "R");
ev = {
    0,      @() C(struct('cmd', "setAuthority", 'valve', "V-ISO-17", 'value', "REMOTE"))
    0,      @() C(struct('cmd', "setAuthority", 'valve', "V-ISO-18", 'value', "REMOTE"))
    0,      @() C(struct('cmd', "setClosedLoopAllowed", 'valve', "V-ISO-17", 'value', true))
    0,      @() C(struct('cmd', "setClosedLoopAllowed", 'valve', "V-ISO-18", 'value', true))
    0.10,   @() C(sp({"V-ISO-17", false, "ClosedLoop"}))              % link dead -> refused
    0.30,   @() C(struct('cmd', "startBackwash", 'filter', 1))
    0.50,   @() setLink(true)
    0.55,   @() C(sp({"V-ISO-17", false, "ClosedLoop"}))              % Mode 5 close
    0.5506, @() C(sp({"V-ISO-18", false, "ClosedLoop"}))              % busy (valve moving)
    0.60,   @() C(sp({"V-ISO-18", false, "ClosedLoop"}))
    0.65,   @() C(sp({"V-DMA1", false, "ClosedLoop"}))                % authority LOCAL
    0.66,   @() C(struct('cmd', "setAuthority", 'valve', "V-DMA1", 'value', "REMOTE"))
    0.67,   @() C(sp({"V-DMA1", false, "ClosedLoop"}))                % not in the envelope
    0.68,   @() C(struct('cmd', "setClosedLoopAllowed", 'valve', "V-DMA1", 'value', true))
    0.69,   @() C(sp({"V-DMA1", false, "ClosedLoop"}))                % Mode 5 limit (2 active)
    0.70,   @() C(sp({"V-DMA1", false, "OperatorApproved"}))          % Mode 4 ok
    0.75,   @() C(struct('cmd', "rollbackRemote", 'source', "SPECTRAL", 'valve', "V-DMA1"))
    0.80,   @() C(struct('cmd', "confirmRemote", 'source', "SPECTRAL", 'valve', "V-ISO-17"))
    0.95,   @() C(struct('cmd', "confirmRemote", 'source', "SPECTRAL", 'valve', "V-ISO-18"))   % reverted already
    1.00,   @() C(sp({"V-ISO-18", false, "Bogus"}))                   % bad mode
    1.01,   @() C(sp({"V-X", false, "ClosedLoop"}))                   % unknown valve
    1.10,   @() C(struct('cmd', "setValve", 'valve', "V-ISO-17", 'value', true))
    1.20,   @() setStuck("V-BYP-23")
    1.21,   @() C(struct('cmd', "setValve", 'valve', "V-BYP-23", 'value', true))   % travel fault
    1.30,   @() C(struct('cmd', "resetAlarms"))
    1.40,   @() setLink(false)
    1.50,   @() setLink(true)
    1.50,   @() C(struct('cmd', "startBackwash", 'filter', 2))
    1.5503, @() setP('BlowerFault', true)                       % abort in air scour
    1.70,   @() setP('BlowerFault', false)
    1.75,   @() C(struct('cmd', "resetAlarms"))
    1.90,   @() C(struct('cmd', "setBurstAutoIsolate", 'dma', 3, 'value', true))
    2.00,   @() setP('LeakMode', "burst")
    2.20,   @() C(struct('cmd', "setFilterEnabled", 'filter', 3, 'value', false))
    2.50,   @() setP('LeakMode', "none")
    2.60,   @() C(struct('cmd', "setBurstAutoIsolate", 'dma', 3, 'value', false))
    2.62,   @() C(struct('cmd', "resetAlarms"))
    2.65,   @() C(struct('cmd', "setValve", 'valve', "V-DMA3", 'value', true))
    2.70,   @() C(struct('cmd', "setFilterEnabled", 'filter', 3, 'value', true))
    3.00,   @() setP('Contamination', true)                     % river event
    3.00,   @() setPsf(2, true)
    3.20,   @() setPsf(2, false)
    3.25,   @() C(struct('cmd', "resetAlarms"))
    3.30,   @() C(struct('cmd', "setLowPressure", 'value', 2.0))
    3.60,   @() C(struct('cmd', "setLowPressure", 'value', 1.5))
    4.00,   @() C(struct('cmd', "setMode", 'value', "MANUAL"))
    4.00,   @() C(struct('cmd', "setPump", 'pump', 1, 'value', true))
    4.10,   @() C(struct('cmd', "setDosingMode", 'value', "MANUAL"))
    4.10,   @() C(struct('cmd', "setManualDose", 'value', 3.0))           % overdose
    4.20,   @() setP('Contamination', false)
    4.30,   @() C(struct('cmd', "setMode", 'value', "AUTO"))
    4.40,   @() C(struct('cmd', "setDuty", 'value', 2))
    4.50,   @() setPf(1, true)
    4.60,   @() C(struct('cmd', "setDosingMode", 'value', "AUTO"))
    4.70,   @() setPf(1, false)
    4.75,   @() C(struct('cmd', "resetAlarms"))
    5.00,   @() setP('DischargeClosed', true)                    % dead-head
    5.00,   @() setP('RawAnalyzerFault', true)
    5.05,   @() setP('DischargeClosed', false)
    5.10,   @() C(struct('cmd', "resetAlarms"))
    5.20,   @() C(struct('cmd', "setTankBand", 'start', 50, 'stop', 88))
    5.20,   @() setP('RawAnalyzerFault', false)
    5.25,   @() C(struct('cmd', "resetAlarms"))
    5.30,   @() C(struct('cmd', "setAssistBand", 'start', 25, 'stop', 45))
    5.40,   @() setP('CoagPumpFault', true)
    5.50,   @() C(struct('cmd', "setChlorineSetpoint", 'value', 1.0))
    5.50,   @() setP('CoagPumpFault', false)
    5.55,   @() C(struct('cmd', "resetAlarms"))
    5.90,   @() C(struct('cmd', "setMnfLimit", 'dma', 1, 'value', 5))
    6.00,   @() setIf(1, true)
    6.20,   @() setIf(1, false)
    6.25,   @() C(struct('cmd', "resetAlarms"))
    6.50,   @() setAf(1, true)
    6.60,   @() setAf(1, false)
    6.65,   @() C(struct('cmd', "resetAlarms"))
    6.70,   @() setAf(3, true)
    6.80,   @() setAf(3, false)
    6.85,   @() C(struct('cmd', "resetAlarms"))
    7.00,   @() C(struct('cmd', "setTreatmentMode", 'value', "MANUAL"))
    7.00,   @() C(struct('cmd', "setIntake", 'pump', 1, 'value', true))
    7.00,   @() C(struct('cmd', "setCoagDose", 'value', 25))
    7.50,   @() C(struct('cmd', "setTreatmentMode", 'value', "AUTO"))
    7.60,   @() C(struct('cmd', "setIntakeDuty", 'value', 2))
    7.60,   @() C(struct('cmd', "setClearWellBand", 'start', 70, 'stop', 90))
    8.00,   @() C(struct('cmd', "setTreatmentMode", 'value', "OFF"))
    8.20,   @() C(struct('cmd', "setTreatmentMode", 'value', "AUTO"))
    8.50,   @() C(struct('cmd', "startBackwash", 'filter', 4))
    8.50,   @() C(struct('cmd', "startBackwash", 'filter', 9))           % rejected
    8.5917, @() setP('BwPumpFault', true)                         % abort in water wash
    8.70,   @() setP('BwPumpFault', false)
    8.75,   @() C(struct('cmd', "resetAlarms"))
    9.00,   @() C(struct('cmd', "setMode", 'value', "OFF"))
    9.20,   @() C(struct('cmd', "setMode", 'value', "AUTO"))
    9.30,   @() C(struct('cmd', "setDosingMode", 'value', "OFF"))
    9.40,   @() C(struct('cmd', "setDosingMode", 'value', "AUTO"))
    10.00,  @() setP('PowerFail', true)
    10.05,  @() setP('PowerFail', false)
    10.20,  @() setP('EStop', true)
    10.25,  @() setP('EStop', false)
    10.30,  @() C(struct('cmd', "resetAlarms"))
    11.00,  @() C(struct('cmd', "startBackwash", 'filter', 3))
    12.00,  @() C(struct('cmd', "setIntakeEnabled", 'pump', 2, 'value', false))
    12.50,  @() C(struct('cmd', "setIntakeEnabled", 'pump', 2, 'value', true))
    12.60,  @() C(struct('cmd', "setPumpEnabled", 'pump', 1, 'value', false))
    13.00,  @() C(struct('cmd', "setPumpEnabled", 'pump', 1, 'value', true))
    13.10,  @() C(struct('cmd', "setAuthority", 'valve', "V-DMA2", 'value', "REMOTE"))
    13.10,  @() C(struct('cmd', "setClosedLoopAllowed", 'valve', "V-DMA2", 'value', true))
    13.12,  @() C(sp({"V-DMA1", false, "ClosedLoop"}))               % Mode 5 on the DMA inlets
    13.16,  @() C(sp({"V-DMA2", false, "ClosedLoop"}))
    13.25,  @() C(struct('cmd', "rollbackRemote", 'source', "SPECTRAL", 'valve', "V-DMA1"))
    13.30,  @() C(struct('cmd', "rollbackRemote", 'source', "SPECTRAL", 'valve', "V-DMA2"))
    13.40,  @() setStuck(["V-ISO-17" "V-BYP-23"])
    13.41,  @() C(struct('cmd', "setValve", 'valve', "V-ISO-17", 'value', false))   % travel fault
    };
evT = round(cell2mat(ev(:,1)) * 3600 / dt);
done = false(size(ev, 1), 1);

for k = 1:N_
    pulse = water_no_pulse();
    for e = find(~done & evT <= k - 1)'
        done(e) = true;  ev{e, 2}();
    end
    t = (k - 1) * dt;  h = mod(startHour + t / 3600, 24);
    in = plant.readInputs();  in.Hour = h;
    in.LinkAge = 100;  if linkUp, in.LinkAge = mod(t, 5); end   % heartbeat every 5 s
    in = rmfield(in, setdiff(fieldnames(in), io.in(:,1)));
    U(k, :) = water_pack_inputs(io, in, plc, pulse);
    plc.scan(in, dt);
    Y(k, :) = water_pack_outputs(io, plc, double(pulse.MbCmd > 0), lastReason);
    plant.step(plc.outputs(), dt, h);
end
sc.t = (0:N_-1)' * dt;  sc.dt = dt;  sc.U = U;  sc.Y = Y;
sc.ExternalInput = [sc.t U];
names = {};  analog = [];
for i = 1:size(io.out, 1)
    w = io.out{i,3};
    if w == 1, names{end+1} = io.out{i,2}; %#ok<AGROW>
    else, names = [names, arrayfun(@(j) sprintf('%s%d', io.out{i,2}, j), 1:w, 'UniformOutput', false)]; end %#ok<AGROW>
    analog = [analog, repmat(io.out{i,4}, 1, w)]; %#ok<AGROW>
end
sc.yNames = names;  sc.analog = logical(analog);
sc.fb = repelem(io.out(:,1)', cell2mat(io.out(:,3))');
sc.events = sum(done);

    % ---- nested helpers: one HMI / SPECTRAL command, recorded as the PLC sees it ----
    function C(c)
        [pulse, lastReason] = water_command(plc, c, pulse, lastReason);
    end
    function setLink(v), linkUp = v; end
    function setP(name, v), plant.(name) = v; end
    function setStuck(ids), plant.ValveStuck = ismember(plc.Network.ValveId, ids); end
    function setPsf(i, v), plant.PressureSensorFault(i) = v; end
    function setPf(i, v), plant.PumpFaultInjected(i) = v; end
    function setIf(i, v), plant.IntakeFaultInjected(i) = v; end
    function setAf(i, v), plant.AnalyzerFault(i) = v; end
end
