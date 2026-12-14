classdef PumpStationController < handle
    % PUMPSTATIONCONTROLLER - Soft-PLC program for the transfer pump station.
    %
    % Executed once per scan cycle (like a PLC main task):
    %   1. read inputs   2. evaluate logic   3. write outputs
    %
    % Field I/O
    %   Inputs : tank T1 level [%], reservoir R1 level [%], pump running feedback
    %            (PU-1, PU-2), discharge pressure PT-PS [bar], E-stop, mains OK,
    %            QualityOK permit from QualityController
    %   Outputs: pump run commands PU-1, PU-2
    %
    % Control philosophy
    %   AUTO   - fills tank T1 between TankStart and TankStop (hysteresis). The
    %            duty pump runs first; the assist pump joins below AssistStart
    %            (after StaggerDelay) and leaves at AssistStop. Duty rotates on
    %            every new fill cycle when both pumps are available.
    %            Anti-cycling: MinRunTime once started, MinOffTime once stopped.
    %   MANUAL - operator starts/stops each pump from the HMI (interlocks active).
    %   OFF    - both pumps stopped.
    %   Interlocks (stop at once, any mode):
    %     E-stop; mains failure; reservoir low (dry run, trip < ResLowTrip,
    %     reset > ResLowReset); tank high-high (overflow, latched until < TankStop);
    %     dead-head (discharge > DeadHeadBar for DeadHeadDelay, latched);
    %     quality hold (QualityOK = false: do not pump dirty water to the tank).
    %   Pump fault - no running feedback within FbTimeout (latched); the other
    %            pump takes over as duty (failover).

    properties
        % ---- Configuration / setpoints -------------------------------------
        Mode string = "AUTO"            % "AUTO" | "MANUAL" | "OFF"
        PumpEnabled logical = [true true]
        Duty double = 1                 % 1 = PU-1 leads, 2 = PU-2 leads
        TankStart double = 45           % start duty pump below [%]
        TankStop double = 90            % stop at/above [%]
        AssistStart double = 30         % start assist pump below [%]
        AssistStop double = 50          % stop assist pump at/above [%]
        TankHighHigh double = 97        % overflow trip [%]
        ResLowTrip double = 15          % dry-run trip [%]
        ResLowReset double = 30
        StaggerDelay double = 10        % assist pump start after duty [s]
        FbTimeout double = 5            % running feedback timeout [s]
        MinRunTime double = 120         % [s]
        MinOffTime double = 60          % [s]
        DeadHeadBar double = 5.5        % [bar]
        DeadHeadDelay double = 10       % [s]

        % ---- Manual commands (from HMI) ------------------------------------
        ManualPump logical = [false false]

        % ---- Internal state -------------------------------------------------
        FbTimer
        RunTimer
        OffTimer
        StaggerTimer
        DeadHeadTimer
        Demand logical = false
        AssistDemand logical = false
        LastDemand logical = false
        Lead double = 1
        Lag double = 2
        ScanCount double = 0

        % ---- Alarms / status -----------------------------------------------
        AlarmPumpFault logical = [false false]
        AlarmResLow logical = false
        AlarmTankHH logical = false
        AlarmDeadHead logical = false
        AlarmPowerFail logical = false
        QualityHold logical = false
        EStop logical = false
        QualityOK logical = true

        % ---- Diagnostics (internal signals, for the live logic diagram) ----
        DiagTankLevel double = 0
        DiagResLevel double = 0
        DiagDischargeBar double = 0
        DiagAvail logical = [true true]
        DiagReq logical = [false false]
        DiagInhibit logical = false
        DiagFbIn logical = [false false]
        DiagDeadHeadCond logical = false

        % ---- Outputs -------------------------------------------------------
        Pump logical = [false false]
    end

    methods
        function obj = PumpStationController()
            obj.FbTimer   = [Ton(obj.FbTimeout) Ton(obj.FbTimeout)];
            obj.RunTimer  = [Ton(obj.MinRunTime) Ton(obj.MinRunTime)];
            obj.OffTimer  = [Ton(obj.MinOffTime) Ton(obj.MinOffTime)];
            for i = 1:2                      % pumps have been off "long enough" at boot
                obj.OffTimer(i).ET = obj.MinOffTime; obj.OffTimer(i).Q = true;
            end
            obj.StaggerTimer  = Ton(obj.StaggerDelay);
            obj.DeadHeadTimer = Ton(obj.DeadHeadDelay);
        end

        function scan(obj, in, dt)
            % SCAN - one PLC scan. in: struct of inputs, dt: scan time [s]
            obj.ScanCount = obj.ScanCount + 1;
            lvl = in.TankLevel;

            % ---- 1. Input conditioning / alarms ------------------------------
            obj.EStop = logical(in.EStop);
            obj.AlarmPowerFail = ~logical(in.PowerOK);
            obj.QualityOK = ~isfield(in, 'QualityOK') || logical(in.QualityOK);
            obj.QualityHold = ~obj.QualityOK;
            if in.ResLevel < obj.ResLowTrip
                obj.AlarmResLow = true;                % dry-run protection
            elseif in.ResLevel > obj.ResLowReset
                obj.AlarmResLow = false;
            end
            if lvl >= obj.TankHighHigh
                obj.AlarmTankHH = true;                % overflow protection
            elseif lvl < obj.TankStop
                obj.AlarmTankHH = false;
            end
            if lvl < obj.TankStart,       obj.Demand = true;
            elseif lvl >= obj.TankStop,   obj.Demand = false; end
            if lvl < obj.AssistStart,     obj.AssistDemand = true;
            elseif lvl >= obj.AssistStop, obj.AssistDemand = false; end
            obj.DiagTankLevel = lvl; obj.DiagResLevel = in.ResLevel;
            obj.DiagDischargeBar = in.DischargeBar;

            % ---- 2. Duty / standby selection ---------------------------------
            avail = obj.PumpEnabled & ~obj.AlarmPumpFault;
            if obj.Demand && ~obj.LastDemand && all(avail)
                obj.Duty = 3 - obj.Duty;               % rotate duty on each new fill cycle
            end
            obj.LastDemand = obj.Demand;
            lead = obj.Duty; lag = 3 - lead;
            if ~avail(lead) && avail(lag)
                tmp = lead; lead = lag; lag = tmp;     % failover
            end
            obj.Lead = lead; obj.Lag = lag;
            inhibit = obj.EStop || obj.Mode == "OFF" || obj.AlarmPowerFail || obj.AlarmResLow ...
                || obj.AlarmTankHH || obj.AlarmDeadHead || obj.QualityHold;

            % ---- 3. Pump requests --------------------------------------------
            req = [false false];
            if obj.Mode == "AUTO"
                req(lead) = obj.Demand && avail(lead);
                % NB: update the timer every scan (no && short-circuit) so it resets
                stagger = obj.StaggerTimer.update(obj.Pump(lead) && obj.Demand && obj.AssistDemand, dt);
                req(lag) = avail(lag) && obj.Demand && obj.AssistDemand && stagger;
            elseif obj.Mode == "MANUAL"
                obj.StaggerTimer.update(false, dt);
                req = obj.ManualPump & avail;
            else
                obj.StaggerTimer.update(false, dt);
            end

            % ---- 4. Anti-cycling (AUTO) and interlocks -----------------------
            pump = [false false];
            for i = 1:2
                if obj.Mode == "AUTO"
                    pump(i) = (req(i) && (obj.Pump(i) || obj.OffTimer(i).Q)) ...  % start only after min off
                        || (obj.Pump(i) && ~obj.RunTimer(i).Q && avail(i));     % keep until min run
                else
                    pump(i) = req(i);
                end
            end
            pump = pump & ~inhibit;

            % ---- 5. Feedback and dead-head supervision -----------------------
            for i = 1:2
                obj.FbTimer(i).PT = obj.FbTimeout;
                obj.DiagFbIn(i) = pump(i) && ~in.PumpRunning(i);
                if obj.FbTimer(i).update(obj.DiagFbIn(i), dt)
                    obj.AlarmPumpFault(i) = true;      % latched; other pump takes over
                    pump(i) = false;
                end
            end
            obj.DiagDeadHeadCond = any(in.PumpRunning) && in.DischargeBar > obj.DeadHeadBar;
            obj.DeadHeadTimer.PT = obj.DeadHeadDelay;
            if obj.DeadHeadTimer.update(obj.DiagDeadHeadCond, dt)
                obj.AlarmDeadHead = true;
                pump(:) = false;
            end

            % ---- 6. Min run / min off timers, write outputs ------------------
            for i = 1:2
                obj.RunTimer(i).PT = obj.MinRunTime; obj.RunTimer(i).update(pump(i), dt);
                obj.OffTimer(i).PT = obj.MinOffTime; obj.OffTimer(i).update(~pump(i), dt);
            end
            obj.DiagAvail = avail; obj.DiagReq = req; obj.DiagInhibit = inhibit;
            obj.Pump = pump;
        end

        function resetAlarms(obj)
            obj.AlarmPumpFault(:) = false;
            obj.AlarmDeadHead = false;
            for i = 1:2, obj.FbTimer(i).update(false, 0); end
            obj.DeadHeadTimer.update(false, 0);
        end

        function ok = applyCommand(obj, c)
            % APPLYCOMMAND - HMI / SPECTRAL write request. Returns false if rejected.
            ok = true;
            pumpOk = @(p) isnumeric(p) && isscalar(p) && (p == 1 || p == 2);
            pctOk  = @(v) isnumeric(v) && isscalar(v) && v >= 5 && v <= 95;
            switch string(c.cmd)
                case "setMode"
                    v = upper(string(c.value));
                    if ismember(v, ["AUTO" "MANUAL" "OFF"])
                        obj.Mode = v; obj.ManualPump(:) = false;
                    else, ok = false; end
                case "setPump"
                    if pumpOk(c.pump), obj.ManualPump(c.pump) = logical(c.value); else, ok = false; end
                case "setPumpEnabled"
                    if pumpOk(c.pump), obj.PumpEnabled(c.pump) = logical(c.value); else, ok = false; end
                case "setDuty"
                    if pumpOk(c.value), obj.Duty = c.value; else, ok = false; end
                case "setTankBand"
                    if pctOk(c.start) && pctOk(c.stop) && c.start + 10 <= c.stop && c.stop < obj.TankHighHigh
                        obj.TankStart = c.start; obj.TankStop = c.stop;
                    else, ok = false; end
                case "setAssistBand"
                    if pctOk(c.start) && pctOk(c.stop) && c.start + 10 <= c.stop && c.start < obj.TankStart
                        obj.AssistStart = c.start; obj.AssistStop = c.stop;
                    else, ok = false; end
                case "resetAlarms"
                    obj.resetAlarms();
                otherwise
                    ok = false;
            end
        end
    end
end
