function sc = record_water_fuzz(hours, dt, seed)
% RECORD_WATER_FUZZ - Open-loop randomized scenario for the equivalence test.
% A realistic night (record_water_scenario) never reaches many protections,
% so this one drives every field input of WaterPlc directly: each analog input
% jumps between values on both sides of every threshold the programs use and
% holds them long enough for the on-delay timers to expire; running
% feedbacks follow the PLC's own commands (with fault periods); valve limit
% switches follow the valve commands after a travel time (with stuck
% periods); the clock runs at 12x so the 02:00-04:00 night-flow window comes
% every 2 h; and random HMI / SPECTRAL commands - valid and invalid - arrive
% every few minutes. Same output format as record_water_scenario.
%
%   sc = record_water_fuzz(12, 1, 1)   % 12 h of 1 s scans, seed 1
arguments
    hours (1,1) double = 12
    dt (1,1) double = 1
    seed (1,1) double = 1
end
here = fileparts(mfilename('fullpath'));
addpath(fullfile(fileparts(here), 'plc-matlab'));
rng(seed);
io = water_io();
plc = WaterPlc();
T = plc.Treatment; S = plc.Station; N = plc.Network;
N_ = round(hours * 3600 / dt);
U = zeros(N_, sum(cell2mat(io.in(:,2))));  Y = zeros(N_, sum(cell2mat(io.out(:,3))));

% levels each analog input jumps between (straddling the thresholds in the programs)
lv = struct( ...
    'ResLevel', [5 14 20 33 40 50 60 72 80 91 95], 'RawTurb', [-5 5 40 65 85 110 160 1200], ...
    'SettledTurb', [0.5 1.5 2.5 3.5], 'SludgeLevel', [10 18 25 55 72 80 90], ...
    'FilterHL', [0.4 1.2 1.9 2.1 2.4 2.8], 'FilterTurb', [0.05 0.1 0.25 0.4], ...
    'ClPlant', [-1 0.3 0.7 0.8 0.9 1.5 2.4 2.7 6], 'TurbPlant', [0.2 0.6 0.8 1.2 1.6], ...
    'ClDma', [-1 0.1 0.22 0.27 0.6 1.85 1.95 2.2 6], 'TurbDma', [0.3 0.75 0.85 1.3], ...
    'PhDma', [6.2 6.55 6.65 7.4 8.35 8.45 8.8], 'TankLevel', [10 27 35 47 55 80 89 93 98], ...
    'DischargeBar', [3 4.5 5.4 6.2], 'DmaPressBar', [-2 0.8 1.4 1.7 1.95 2.5 4 11], ...
    'DmaFlow', [0 5 18 25 30 45 60 95 140], 'LinkAge', [0 1 2 3 4 0 2 9 15 100]);
hold = 400;                          % mean hold time of a level [s]
st = struct();
for f = string(fieldnames(lv))'
    w = io.in{strcmp(io.in(:,1), f), 2};
    st.(f) = lv.(f)(randi(numel(lv.(f)), 1, w));
end
fault = struct('Intake', [false false], 'Pump', [false false], 'Coag', false, 'Blower', false, 'BwPump', false, ...
    'Stuck', false(1, 6), 'EStop', false, 'PowerFail', false);
pos = 100 * double(N.NormalOpen);    % valve positions [%]
reason = 0;
valves = [N.ValveId "V-X"];
for v0 = N.ValveId           % start with every valve open to SPECTRAL (the commands change it)
    plc.applyCommand(struct('cmd', "setAuthority", 'valve', v0, 'value', "REMOTE"));
    plc.applyCommand(struct('cmd', "setClosedLoopAllowed", 'valve', v0, 'value', true));
end

for k = 1:N_
    t = (k - 1) * dt;
    % ---- inputs: piecewise constant levels -------------------------------------------
    for f = string(fieldnames(lv))'
        flip = rand(size(st.(f))) < dt / hold;
        st.(f)(flip) = lv.(f)(randi(numel(lv.(f)), 1, nnz(flip)));
    end
    for f = ["Intake" "Pump" "Stuck"]
        fault.(f) = xor(fault.(f), rand(size(fault.(f))) < dt / 1500);
    end
    for f = ["Coag" "Blower" "BwPump"]
        fault.(f) = xor(fault.(f), rand < dt / 2500);
    end
    fault.EStop = xor(fault.EStop, rand < dt / (fault.EStop * 100 + ~fault.EStop * 9000));
    fault.PowerFail = xor(fault.PowerFail, rand < dt / (fault.PowerFail * 150 + ~fault.PowerFail * 9000));
    in = st;
    in.IntakeRunning = T.Intake & ~fault.Intake;
    in.PumpRunning = S.Pump & ~fault.Pump;
    in.RawFlow = 65 * sum(in.IntakeRunning) + 8 * (rand < 0.5);
    in.PumpFlow = 60 * sum(in.PumpRunning) + 3 * (rand < 0.5);
    in.CoagRunning = T.CoagDose > 0 && ~fault.Coag;
    in.BlowerRunning = T.AirBlower && ~fault.Blower;
    in.BwPumpRunning = T.BwPump && ~fault.BwPump;
    in.EStop = fault.EStop;  in.PowerOK = ~fault.PowerFail;
    in.Hour = mod(t / 300, 24);
    mv = ~fault.Stuck;
    pos(mv) = pos(mv) + max(-100 / 30 * dt, min(100 / 30 * dt, 100 * double(N.ValveOut(mv)) - pos(mv)));
    in.ValveOpenLS = pos >= 98;  in.ValveClosedLS = pos <= 2;
    % ---- random commands (valid and invalid) -----------------------------------------
    pulse = water_no_pulse();
    if rand < dt / 45
        c = randomCommand();
        [pulse, reason] = water_command(plc, c, pulse, reason);
    end
    U(k, :) = water_pack_inputs(io, in, plc, pulse);
    plc.scan(in, dt);
    Y(k, :) = water_pack_outputs(io, plc, double(pulse.MbCmd > 0), reason);
end
sc.t = (0:N_-1)' * dt;  sc.dt = dt;  sc.U = U;  sc.Y = Y;
sc.ExternalInput = [sc.t U];
ref = record_meta(io);
sc.yNames = ref.yNames;  sc.analog = ref.analog;  sc.fb = ref.fb;

    function c = randomCommand()
        v = valves(randi(numel(valves)));  m = ["AUTO" "MANUAL" "OFF"];  auth = ["LOCAL" "REMOTE"];
        r = rand;
        if r < 0.30          % SPECTRAL write path
            modes = ["ClosedLoop" "ClosedLoop" "OperatorApproved" "Bogus"];
            switch randi(3)
                case 1, c = struct('cmd', "remoteValve", 'source', "SPECTRAL", 'valve', v, 'value', rand < 0.5, ...
                        'mode', modes(randi(4)), 'requestId', "F");
                case 2, c = struct('cmd', "confirmRemote", 'source', "SPECTRAL", 'valve', v);
                otherwise, c = struct('cmd', "rollbackRemote", 'source', "SPECTRAL", 'valve', v);
            end
        elseif r < 0.42      % local network configuration
            switch randi(5)
                case 1, c = struct('cmd', "setValve", 'valve', v, 'value', rand < 0.6);
                case 2, c = struct('cmd', "setAuthority", 'valve', v, 'value', auth(randi(2)));
                case 3, c = struct('cmd', "setClosedLoopAllowed", 'valve', v, 'value', rand < 0.6);
                case 4, c = struct('cmd', "setBurstAutoIsolate", 'dma', randi(3), 'value', rand < 0.5);
                otherwise, c = struct('cmd', "setLowPressure", 'value', 1 + rand);
            end
        elseif r < 0.62      % treatment works
            switch randi(8)
                case 1, c = struct('cmd', "setTreatmentMode", 'value', m(randi(3)));
                case 2, c = struct('cmd', "setIntake", 'pump', randi(2), 'value', rand < 0.6);
                case 3, c = struct('cmd', "setIntakeEnabled", 'pump', randi(2), 'value', rand < 0.7);
                case 4, c = struct('cmd', "setIntakeDuty", 'value', randi(3));
                case 5, c = struct('cmd', "setClearWellBand", 'start', 60 + randi(15), 'stop', 85 + randi(10));
                case 6, c = struct('cmd', "setCoagDose", 'value', 70 * rand);
                case 7, c = struct('cmd', "startBackwash", 'filter', randi(5));
                otherwise, c = struct('cmd', "setFilterEnabled", 'filter', randi(4), 'value', rand < 0.35);
            end
        elseif r < 0.80      % pump station
            switch randi(6)
                case 1, c = struct('cmd', "setMode", 'value', m(randi(3)));
                case 2, c = struct('cmd', "setPump", 'pump', randi(2), 'value', rand < 0.6);
                case 3, c = struct('cmd', "setPumpEnabled", 'pump', randi(2), 'value', rand < 0.7);
                case 4, c = struct('cmd', "setDuty", 'value', randi(3));
                case 5, c = struct('cmd', "setTankBand", 'start', 35 + randi(15), 'stop', 80 + randi(10));
                otherwise, c = struct('cmd', "setAssistBand", 'start', 15 + randi(15), 'stop', 40 + randi(10));
            end
        elseif r < 0.90      % dosing
            switch randi(3)
                case 1, c = struct('cmd', "setDosingMode", 'value', m(randi(3)));
                case 2, c = struct('cmd', "setChlorineSetpoint", 'value', 0.4 + rand);
                otherwise, c = struct('cmd', "setManualDose", 'value', 3.5 * rand);
            end
        else
            c = struct('cmd', "resetAlarms");
        end
    end
end

function m = record_meta(io)
names = {};  analog = [];
for i = 1:size(io.out, 1)
    w = io.out{i,3};
    if w == 1, names{end+1} = io.out{i,2}; %#ok<AGROW>
    else, names = [names, arrayfun(@(j) sprintf('%s%d', io.out{i,2}, j), 1:w, 'UniformOutput', false)]; end %#ok<AGROW>
    analog = [analog, repmat(io.out{i,4}, 1, w)]; %#ok<AGROW>
end
m.yNames = names;  m.analog = logical(analog);
m.fb = repelem(io.out(:,1)', cell2mat(io.out(:,3))');
end
