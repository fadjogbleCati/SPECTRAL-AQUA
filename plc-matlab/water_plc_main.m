function water_plc_main(host, port, maxScans, retainFile)
% WATER_PLC_MAIN - Soft-PLC runtime for the water network (pump station,
%   chlorine dosing, DMA and isolation valves).
%
%   water_plc_main                          % connect to gateway at 127.0.0.1:5021
%   water_plc_main("127.0.0.1", 5021)
%   water_plc_main("127.0.0.1", 5021, 600)  % stop after 600 scans (test)
%   water_plc_main("127.0.0.1", 5022, inf, "C:/tmp/net.json")  % own retentive memory (test PLC)
%
% Runs a fixed 100 ms scan cycle. Each scan:
%   read inputs -> run PLC programs -> write outputs -> update simulated plant
% and exchanges data with the gateway over TCP (newline-delimited JSON), the
% same protocol as the irrigation soft-PLC:
%   PLC -> gateway : {"type":"status", ...}           every scan
%                    {"type":"ack", "cmd":..., "ok":..., "reason":..., "requestId":...}
%   gateway -> PLC : {"cmd":"setMode","value":"MANUAL"}, ...
%                    {"cmd":"heartbeat","source":"SPECTRAL"}         (every <= 5 s)
%                    {"cmd":"remoteValve","source":"SPECTRAL","valve":"V-ISO-17",
%                     "value":false,"mode":"ClosedLoop","requestId":"..."}
% The PLC keeps controlling when the gateway, the HMI or SPECTRAL is down.
%
% Programs executed each scan (WaterPlc, in this order):
%   TreatmentPlantController - river intake, coagulation, clarifier blow-down,
%                           filter backwash sequencer -> clear well R1
%   QualityController     - chlorine dosing PI, quality alarms, QualityOK permit
%   PumpStationController - duty/assist pumps on tank level, interlocks
%   NetworkController     - DMA/isolation valves, burst/pressure/night-flow
%                           supervision, SPECTRAL write path (Mode 4 / Mode 5)
% Simulated plant: WaterNetworkPlant (reservoir, pumps, tank, the DMAs, segments and
%                  valves of the loaded network topology, chlorine transport, analyzers)
%
% Network topology: the HMI loads it with {"cmd":"loadNetwork","topology":{...}}
% (schema water-network/1, see water_default_topology). Accepted only while the
% pump station is OFF and no pump runs; the PLC keeps it in network.retain.json
% (its retentive memory) and starts with it after a restart.
arguments
    host string = "127.0.0.1"
    port double = 5021
    maxScans double = inf
    retainFile string = fullfile(plcFolder(), "network.retain.json")
end

scanTime  = 0.1;       % real scan time [s]
timeScale = 60;        % process seconds simulated per real second (1 day = 24 min)
maxSubStep = 1.0;      % max process seconds per logic execution (keeps timers exact)
startHour = 6;         % simulated clock starts at 06:00
plc   = WaterPlc();
topo = water_topology_parse(water_default_topology());
if isfile(retainFile)
    try
        topo = water_topology_parse(fileread(retainFile));
        fprintf("[PLC] Network topology from retentive memory: %s (v%d, %d DMAs, %d valves)\n", ...
            topo.Name, topo.Version, numel(topo.DmaId), numel(topo.ValveId));
    catch ME
        fprintf("[PLC] Retained topology not usable (%s): default network\n", ME.message);
    end
end
plc.configureNetwork(topo);
plant = WaterNetworkPlant(topo);
clockOffset = 0;
processTime = 0;
scanNo = 0;
client = [];
lastConnectTry = -inf;
lastHeartbeat = -inf;  % wall clock of the last SPECTRAL heartbeat
clk = tic;
pending = {};          % acks to send after this scan

stopFile = fullfile(plcFolder(), "plc.stop");
if isfile(stopFile), delete(stopFile); end

fprintf("[PLC] Water network soft-PLC started. Scan %.0f ms, gateway %s:%d\n", ...
    scanTime*1000, host, port);
fprintf("[PLC] Stop with Ctrl+C, or run water_plc_stop\n");

while scanNo < maxScans
    t0 = tic;
    scanNo = scanNo + 1;
    if isfile(stopFile)
        delete(stopFile);
        fprintf("[PLC] Stop request received\n");
        break
    end

    % ---- Communication: connect / receive commands ------------------------
    if isempty(client) && toc(clk) - lastConnectTry > 2
        lastConnectTry = toc(clk);
        try
            client = tcpclient(host, port, "ConnectTimeout", 1, "Timeout", 1);
            configureTerminator(client, "LF");
            fprintf("[PLC] Connected to gateway\n");
        catch
            client = [];
        end
    end
    if ~isempty(client)
        try
            while client.NumBytesAvailable > 0
                handleCommand(readline(client));
            end
        catch ME
            dropConnection(ME);
        end
    end

    % ---- PLC scan (<= 1 s sub-steps so TON timers stay exact) --------------
    dtScan = scanTime * timeScale;
    nSub = max(1, ceil(dtScan / maxSubStep));
    dt = dtScan / nSub;
    for k = 1:nSub
        hour = clockNow();
        in = plant.readInputs();
        in.Hour = hour;
        in.LinkAge = toc(clk) - lastHeartbeat;   % wall-clock seconds (comms are real time)
        plc.scan(in, dt);
        plant.step(plc.outputs(), dt, hour);
        processTime = processTime + dt;
    end

    % ---- Publish process image ----------------------------------------------
    if ~isempty(client)
        try
            for a = 1:numel(pending), writeline(client, jsonencode(pending{a})); end
            writeline(client, jsonencode(snapshot()));
        catch ME
            dropConnection(ME);
        end
    end
    pending = {};

    pause(max(0, scanTime - toc(t0)));
end
fprintf("[PLC] Stopped after %d scans\n", scanNo);

% ======================= nested helpers =====================================
    function hour = clockNow()
        hour = mod(startHour * 3600 + processTime + clockOffset, 86400) / 3600;
    end

    function [ok, reason] = loadNetwork(c)
        ok = false; reason = "";
        if plc.Station.Mode ~= "OFF" || any(plant.PumpRunning)
            reason = "switch the pump station OFF first"; return
        end
        if ~isfield(c, "topology"), reason = "no topology"; return; end
        try
            T = water_topology_parse(c.topology);
        catch ME
            reason = string(ME.message); return
        end
        plc.configureNetwork(T);
        plant.configure(T);
        topo = T;
        try
            fid = fopen(retainFile, "w"); fwrite(fid, jsonencode(water_topology_echo(T), PrettyPrint=true)); fclose(fid);
        catch ME
            fprintf("[PLC] Could not retain the topology: %s\n", ME.message);
        end
        fprintf("[PLC] Network topology loaded: %s (v%d, %d DMAs, %d valves, %d segments, %s)\n", ...
            T.Name, T.Version, numel(T.DmaId), numel(T.ValveId), numel(T.SegId), T.Hash);
        ok = true;
    end

    function dropConnection(ME)
        fprintf("[PLC] Gateway connection lost (%s). Retrying...\n", ME.message);
        client = [];
    end

    function handleCommand(line)
        line = strtrim(line);
        if strlength(line) == 0, return; end
        try
            c = jsondecode(line);
        catch
            fprintf("[PLC] Bad command: %s\n", line); return;
        end
        if ~isfield(c, "cmd"), return; end
        ok = true; reason = "";
        switch string(c.cmd)        % simulation-only commands (plant side)
            case "heartbeat"
                lastHeartbeat = toc(clk); return;          % no ack, no log
            case "setEStop",        plant.EStop = logical(c.value);
            case "setPowerFail",    plant.PowerFail = logical(c.value);
            case "injectPumpFault"
                if isfield(c, "pump") && any(c.pump == [1 2])
                    plant.PumpFaultInjected(c.pump) = logical(c.value);
                else, ok = false; end
            case "closeDischarge",  plant.DischargeClosed = logical(c.value);
            case "injectLeak"                              % "none" | "leak" | "burst", optional "at"
                v = lower(string(c.value));
                at = ""; if isfield(c, "at"), at = string(c.at); end
                if ismember(v, ["none" "leak" "burst"]) && (at == "" || ismember(at, [plant.SegId plant.DmaId]))
                    plant.LeakMode = v; plant.LeakAt = at;
                else, ok = false; end
            case "injectContamination", plant.Contamination = logical(c.value);
            case "injectIntakeFault"
                if isfield(c, "pump") && any(c.pump == [1 2])
                    plant.IntakeFaultInjected(c.pump) = logical(c.value);
                else, ok = false; end
            case "injectCoagPumpFault", plant.CoagPumpFault = logical(c.value);
            case "injectBlowerFault",   plant.BlowerFault = logical(c.value);
            case "injectBwPumpFault",   plant.BwPumpFault = logical(c.value);
            case "injectRawAnalyzerFault", plant.RawAnalyzerFault = logical(c.value);
            case "injectValveStuck"
                k = find(plc.Network.ValveId == string(c.valve), 1);
                if ~isempty(k), plant.ValveStuck(k) = logical(c.value); else, ok = false; end
            case "injectPressureSensorFault"
                if isfield(c, "dma") && any(c.dma == 1:numel(plant.DmaId))
                    plant.PressureSensorFault(c.dma) = logical(c.value);
                else, ok = false; end
            case "injectAnalyzerFault"                     % 1 = plant, 2.. = DMAs in order
                if isfield(c, "index") && any(c.index == 1:numel(plant.DmaId) + 1)
                    plant.AnalyzerFault(c.index) = logical(c.value);
                else, ok = false; end
            case "loadNetwork"
                [ok, reason] = loadNetwork(c);
            case "setTimeScale"
                if isnumeric(c.value) && c.value >= 1 && c.value <= 600
                    timeScale = c.value;
                else, ok = false; end
            case "setTimeOfDay"
                if isnumeric(c.value) && c.value >= 0 && c.value < 24
                    clockOffset = clockOffset + mod(c.value - clockNow(), 24) * 3600;
                else, ok = false; end
            otherwise                                      % PLC program commands
                ok = plc.applyCommand(c);
                reason = plc.LastReject;
        end
        if ~ok && reason == "", reason = "rejected"; end
        rid = ""; if isfield(c, "requestId"), rid = string(c.requestId); end
        src = "HMI"; if isfield(c, "source"), src = string(c.source); end
        pending{end+1} = struct('type', "ack", 'cmd', string(c.cmd), 'source', src, ...
            'ok', ok, 'reason', reason, 'requestId', rid);
        if ok
            fprintf("[PLC] %s command: %s\n", src, line);
        else
            fprintf("[PLC] %s command REJECTED (%s): %s\n", src, reason, line);
        end
    end

    function id = leakAtId()
        [d, sg] = plant.leakSite();
        if sg > 0, id = plant.SegId(sg); else, id = plant.DmaId(d); end
    end

    function s = snapshot()
        S = plc.Station; N = plc.Network; Q = plc.Quality; T = plc.Treatment;
        valves = struct('id', cellstr(N.ValveId), 'cmdOpen', num2cell(N.ValveOut), ...
            'positionPct', num2cell(round(plant.ValvePos, 1)), ...
            'open', num2cell(plant.ValvePos >= 98), 'closed', num2cell(plant.ValvePos <= 2), ...
            'moving', num2cell(N.Moving), 'fault', num2cell(N.AlarmValveFault), ...
            'authority', cellstr(N.Authority), 'closedLoopAllowed', num2cell(N.AllowClosedLoop), ...
            'source', cellstr(N.CmdSource), 'requestId', cellstr(N.RequestId), ...
            'revertPending', num2cell(N.RevertPending), ...
            'revertRemainingS', num2cell(arrayfun(@(t) t.PT - t.ET, N.RevertTimer) .* N.RevertPending));
        s = struct( ...
            'type', "status", 'scan', scanNo, 'processTime', processTime, ...
            'hour', clockNow(), 'timeScale', timeScale, ...
            'alarms', {cellstr(water_alarm_list(plc))}, ...
            'treatment', struct('mode', T.Mode, 'duty', T.Duty, 'lead', T.Lead, ...
                'intakeCmd', T.Intake, 'intakeRunning', plant.IntakeRunning, 'intakeEnabled', T.IntakeEnabled, ...
                'rawFlowM3h', plant.RawFlow, 'rawTurbNtu', plc.Treatment.DiagRawTurb, ...
                'settledTurbNtu', plant.SettledTurb, 'sludgePct', plant.SludgeLevel, ...
                'clearWellPct', plant.ResLevel, 'prodFlowM3h', plant.ProdFlow, ...
                'cwStart', T.CwStart, 'cwStop', T.CwStop, 'cwAssistStart', T.CwAssistStart, ...
                'cwAssistStop', T.CwAssistStop, 'rawStop', T.RawTurbStop, 'rawResume', T.RawTurbResume, ...
                'coagDoseMgL', T.CoagDose, 'coagRunning', plant.CoagRunning, 'flowProven', T.FlowProven, ...
                'coagA', T.CoagA, 'coagB', T.CoagB, 'coagMax', T.CoagMax, 'manualCoagDose', T.ManualCoagDose, ...
                'blowDown', T.BlowDown, 'blowActive', T.BlowActive, 'sludgeExtra', T.SludgeExtra, ...
                'blowNext', T.BlowNext, 'sludgeBlowOn', T.SludgeBlowOn, 'sludgeBlowOff', T.SludgeBlowOff, ...
                'sludgeMinBlow', T.SludgeMinBlow, 'sludgeHigh', T.SludgeHigh, ...
                'filters', struct('step', T.Step, 'stepName', {cellstr(T.StepName(T.Step + 1))}, ...
                    'enabled', T.FilterEnabled, 'headLossM', plant.FilterHL, 'turbNtu', plant.FilterTurb, ...
                    'flowM3h', plant.FilterFlow, 'runTimeS', T.RunTime, 'request', T.BwRequest, ...
                    'manualRequest', T.ManualBw, 'inlet', T.FilterInlet, 'outlet', T.FilterOutlet, ...
                    'waste', T.FilterWaste, 'wash', T.FilterWash), ...
                'hlBackwash', T.HlBackwash, 'hlHigh', T.HlHigh, 'filterTurbBw', T.FilterTurbBw, ...
                'filterRunMaxS', T.FilterRunMax, 'stepTimeS', T.StepTime, 'cwMinBackwash', T.CwMinBackwash, ...
                'minInService', T.MinInService, ...
                'bwActive', T.BwActive, 'bwBlocked', T.BwBlocked, 'bwCount', T.BwCount, ...
                'airBlower', T.AirBlower, 'blowerRunning', plant.BlowerRunning, ...
                'bwPump', T.BwPump, 'bwPumpRunning', plant.BwPumpRunning, ...
                'wasteM3', plant.WasteM3, ...
                'alarms', struct('intakeFault', T.AlarmIntakeFault, 'rawHigh', T.AlarmRawHigh, ...
                    'rawAnalyzer', T.AlarmRawAnalyzer, 'coagFault', T.AlarmCoagFault, ...
                    'settledHigh', T.AlarmSettledHigh, 'sludgeHigh', T.AlarmSludgeHigh, ...
                    'filterHeadLoss', T.AlarmFilterHL, 'backwashFault', T.AlarmBackwashFault, ...
                    'noFilter', T.AlarmNoFilter, 'powerFail', T.AlarmPowerFail, 'eStop', T.EStop), ...
                'logic', struct('avail', T.DiagAvail, 'req', T.DiagReq, 'inhibit', T.DiagInhibit, ...
                    'demand', T.Demand, 'assistDemand', T.AssistDemand, 'fbIn', T.DiagFbIn), ...
                'timers', struct('stagger', tmr(T.StaggerTimer), 'feedback', [tmr(T.FbTimer(1)) tmr(T.FbTimer(2))], ...
                    'minRun', [tmr(T.RunTimer(1)) tmr(T.RunTimer(2))], 'minOff', [tmr(T.OffTimer(1)) tmr(T.OffTimer(2))], ...
                    'rawHigh', tmr(T.RawHighTimer), 'rawClear', tmr(T.RawClearTimer), ...
                    'flowProve', tmr(T.FlowTimer), 'coagFb', tmr(T.CoagFbTimer), 'settled', tmr(T.SettledTimer), ...
                    'blowCycle', tmr(T.BlowCycle), 'blow', [tmr(T.BlowTimer(1)) tmr(T.BlowTimer(2))], ...
                    'sludge', [tmr(T.SludgeTimer(1)) tmr(T.SludgeTimer(2))], ...
                    'headLoss', arrayfun(@tmr, T.HlTimer), 'filterTurb', arrayfun(@tmr, T.TurbTimer), ...
                    'step', tmr(T.StepTimer), 'auxFb', tmr(T.AuxFbTimer))), ...
            'pumpStation', struct('mode', S.Mode, 'duty', S.Duty, 'lead', S.Lead, ...
                'pumpCmd', S.Pump, 'pumpRunning', plant.PumpRunning, 'pumpEnabled', S.PumpEnabled, ...
                'flowM3h', plant.PumpFlow, 'dischargeBar', plant.DischargeM / 10.2, ...
                'tankLevelPct', plant.TankLevel, 'reservoirLevelPct', plant.ResLevel, ...
                'tankStart', S.TankStart, 'tankStop', S.TankStop, ...
                'assistStart', S.AssistStart, 'assistStop', S.AssistStop, ...
                'qualityOK', S.QualityOK, ...
                'alarms', struct('pumpFault', S.AlarmPumpFault, 'reservoirLow', S.AlarmResLow, ...
                    'tankHighHigh', S.AlarmTankHH, 'deadHead', S.AlarmDeadHead, ...
                    'powerFail', S.AlarmPowerFail, 'qualityHold', S.QualityHold, 'eStop', S.EStop), ...
                'timers', struct('stagger', tmr(S.StaggerTimer), 'deadHead', tmr(S.DeadHeadTimer), ...
                    'feedback', [tmr(S.FbTimer(1)) tmr(S.FbTimer(2))], ...
                    'minRun', [tmr(S.RunTimer(1)) tmr(S.RunTimer(2))], ...
                    'minOff', [tmr(S.OffTimer(1)) tmr(S.OffTimer(2))])), ...
            'network', struct('valves', valves, ...
                'linkAlive', N.LinkAlive, 'closedLoopActive', N.ClosedLoopActive, ...
                'maxClosedLoopActive', N.MaxClosedLoopActive, 'revertTimeoutS', N.RevertTimeout, ...
                'revertCount', N.RevertCount, 'lastReject', N.LastReject, ...
                'dmaFlowM3h', plant.DmaFlow, 'dmaPressureBar', plant.DmaPressM / 10.2, ...
                'baselineM3h', N.Baseline, 'mnfM3h', N.MnfLast, 'mnfLimitM3h', N.MnfLimit, ...
                'supplied', plant.Supplied, 'segmentSupplied', {num2cell(plant.SegmentSupplied)}, ...
                'dmaIds', {cellstr(plant.DmaId)}, 'topology', water_topology_echo(topo), ...
                'alarms', struct('lowPressure', N.AlarmLowPressure, 'burst', N.AlarmBurst, ...
                    'nightFlow', N.AlarmNightFlow, 'pressureSensor', N.AlarmPressureSensor, ...
                    'linkLost', N.AlarmLinkLost)), ...
            'quality', struct('mode', Q.Mode, 'clSetMgL', Q.ClSet, 'doseMgL', Q.DoseMgL, ...
                'trimMgL', Q.Trim, 'flowProven', Q.FlowProven, 'qualityOK', Q.QualityOK, ...
                'clPlantMgL', Q.ClPlant, 'turbPlantNtu', Q.TurbPlant, ...
                'clDmaMgL', Q.ClDma, 'turbDmaNtu', Q.TurbDma, 'phDma', Q.PhDma, ...
                'alarms', struct('analyzer', Q.AlarmAnalyzer, 'overdose', Q.AlarmOverdose, ...
                    'plantTurbidity', Q.AlarmPlantTurb, 'chlorineLow', Q.AlarmDmaClLow, ...
                    'chlorineHigh', Q.AlarmDmaClHigh, 'turbidity', Q.AlarmDmaTurb, 'ph', Q.AlarmDmaPh)), ...
            'logic', struct('pumpAvail', S.DiagAvail, 'pumpReq', S.DiagReq, 'pumpInhibit', S.DiagInhibit, ...
                'pumpDemand', S.Demand, 'assistDemand', S.AssistDemand, 'fbIn', S.DiagFbIn, ...
                'deadHeadCond', S.DiagDeadHeadCond, 'lowPressCond', N.DiagLowCond, ...
                'burstCond', N.DiagBurstCond, 'mnfWindow', N.DiagMnfActive, ...
                'doseHold', Q.DiagHold, 'clError', Q.DiagError, 'integral', Q.Integral, ...
                'armed', N.ArmTimer.Q, 'busy', N.busy(), 'moving', N.Moving, ...
                'timers', struct('arm', tmr(N.ArmTimer), 'gap', tmr(N.GapTimer), ...
                    'lowPress', arrayfun(@tmr, N.LowPressTimer), 'burst', arrayfun(@tmr, N.BurstTimer), ...
                    'revert', arrayfun(@tmr, N.RevertTimer), 'travel', arrayfun(@tmr, N.TravelTimer), ...
                    'flowProve', tmr(Q.FlowTimer), 'overdose', tmr(Q.OverdoseTimer), ...
                    'turb', tmr(Q.TurbTimer), 'turbClear', tmr(Q.TurbClearTimer))), ...
            'kpi', struct('leakM3', plant.LeakM3, 'unservedM3', plant.UnservedM3, ...
                'spilledM3', plant.SpilledM3, 'leakFlowM3h', plant.LeakFlow), ...
            'sim', struct('eStop', plant.EStop, 'powerFail', plant.PowerFail, ...
                'pumpFault', plant.PumpFaultInjected, 'dischargeClosed', plant.DischargeClosed, ...
                'leak', plant.LeakMode, 'leakAt', leakAtId(), 'contamination', plant.Contamination, ...
                'valveStuck', plant.ValveStuck, 'pressureSensorFault', plant.PressureSensorFault, ...
                'analyzerFault', plant.AnalyzerFault, 'intakeFault', plant.IntakeFaultInjected, ...
                'coagPumpFault', plant.CoagPumpFault, 'blowerFault', plant.BlowerFault, ...
                'bwPumpFault', plant.BwPumpFault, 'rawAnalyzerFault', plant.RawAnalyzerFault), ...
            'signals', water_signal_bus(plc, plant));
    end
end

function t = tmr(x)
t = struct('et', x.ET, 'pt', x.PT, 'q', x.Q);
end

function d = plcFolder()
% Folder for plc.stop and network.retain.json: next to this file, or, in the compiled
% PLC (water_plc_app.exe, MATLAB Compiler), the folder it was started from.
if isdeployed, d = pwd; else, d = fileparts(mfilename("fullpath")); end
end
