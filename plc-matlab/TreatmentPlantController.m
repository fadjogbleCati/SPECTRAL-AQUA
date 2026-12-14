classdef TreatmentPlantController < handle
    % TREATMENTPLANTCONTROLLER - Soft-PLC program for the treatment works:
    %   river intake -> coagulation + 2 clarifiers -> 4 rapid gravity filters ->
    %   clear well R1 (the reservoir the pump station draws from).
    %
    % Executed once per scan cycle (like a PLC main task):
    %   1. read inputs   2. evaluate logic   3. write outputs
    %
    % Field I/O
    %   Inputs : clear-well level LT-CW [%] (= R1), intake pump running feedback
    %            IP-1/IP-2, raw flow FT-RAW [m3/h], raw turbidity AIT-RAW [NTU],
    %            settled turbidity AIT-SET [NTU], sludge blanket LT-SB1/2 [%],
    %            filter head loss PDT-F1..4 [m], filtrate turbidity AIT-F1..4 [NTU],
    %            coagulant pump / air blower / backwash pump running feedback,
    %            E-stop, mains OK
    %   Outputs: intake pumps IP-1/IP-2, coagulant dose set point DP-2 [mg/L],
    %            sludge blow-down valves BD-1/BD-2, per filter: inlet, outlet,
    %            filter-to-waste and backwash (underdrain) valves, air blower AB-1,
    %            backwash pump BWP-1
    %
    % Control philosophy
    %   Intake  - AUTO keeps the clear well between CwStart and CwStop (hysteresis);
    %             the assist pump joins below CwAssistStart. Duty rotates on each new
    %             fill cycle, failover on a feedback fault, min run / min off.
    %             Interlocks: E-stop, mains failure, raw turbidity too high (river
    %             event: stop after RawStopDelay, resume when below RawTurbResume
    %             for RawResumeDelay - the clear well rides through), no filter in
    %             service. MANUAL: operator starts each pump. OFF: stopped.
    %   Coagulation - flow-paced dose = CoagA + CoagB * raw turbidity (jar-test
    %             curve), capped at CoagMax, only while raw flow is proven. Raw
    %             analyzer fault: hold the last dose. Dosing pump feedback supervised.
    %             Settled turbidity high is an operator alarm.
    %   Clarifiers - timed sludge blow-down: one valve every BlowInterval for
    %             BlowTime, alternating, skipped while the blanket is thin; extra blow-down while the blanket is above
    %             SludgeBlowOn (until SludgeBlowOff). Blanket high-high alarm.
    %   Filters - backwash request on head loss, filtrate turbidity (breakthrough)
    %             or run time, or by the operator. One filter at a time, only if the
    %             clear well holds enough wash water and MinInService other filters
    %             stay in service. Sequence: 1 DRAIN, 2 AIR SCOUR, 3 WATER WASH,
    %             4 RINSE TO WASTE, then back in service. Blower / pump feedback
    %             missing, E-stop or mains failure abort the wash: the filter is
    %             held out of service (step 6) until the alarm is reset.
    %   Filter step: 0 in service, 1 drain, 2 air scour, 3 water wash,
    %                4 rinse to waste, 5 disabled by operator, 6 aborted (fault)

    properties
        % ---- Configuration / setpoints -------------------------------------
        Mode string = "AUTO"            % "AUTO" | "MANUAL" | "OFF"
        IntakeEnabled logical = [true true]
        Duty double = 1                 % 1 = IP-1 leads, 2 = IP-2 leads
        CwStart double = 75             % lead intake pump starts below [%]
        CwStop double = 92              % and stops at/above [%]
        CwAssistStart double = 55
        CwAssistStop double = 75
        StaggerDelay double = 15        % [s]
        FbTimeout double = 5            % [s]
        MinRunTime double = 300         % [s]
        MinOffTime double = 120         % [s]
        RawTurbStop double = 100        % [NTU]
        RawTurbResume double = 70       % [NTU]
        RawStopDelay double = 120       % [s]
        RawResumeDelay double = 300     % [s]
        FlowMin double = 10             % raw flow proving [m3/h]
        FlowProveDelay double = 10      % [s]
        CoagA double = 10               % dose = A + B * raw turbidity [mg/L]
        CoagB double = 0.5
        CoagMax double = 60             % [mg/L]
        CoagFbTimeout double = 10       % [s]
        SettledHigh double = 3          % [NTU]
        SettledDelay double = 300       % [s]
        BlowInterval double = 900       % one blow-down every ... [s] (alternating)
        BlowTime double = 60            % [s]
        SludgeMinBlow double = 20       % skip the timed blow-down below [%] (saves water)
        SludgeBlowOn double = 70        % extra blow-down above [%]
        SludgeBlowOff double = 50       % until below [%]
        SludgeHigh double = 85          % blanket high-high alarm [%]
        SludgeDelay double = 60         % [s]
        HlBackwash double = 2.0         % head loss for backwash [m]
        HlDelay double = 60             % [s]
        HlHigh double = 2.5             % head loss alarm [m]
        FilterTurbBw double = 0.3       % filtrate turbidity for backwash [NTU]
        FilterTurbDelay double = 120    % [s]
        FilterRunMax double = 86400     % run time for backwash [s]
        StepTime double = [120 180 300 300]   % drain, air scour, water wash, rinse [s]
        CwMinBackwash double = 35       % wash water needed in the clear well [%]
        MinInService double = 2         % other filters that must stay in service
        AuxFbTimeout double = 10        % blower / backwash pump feedback [s]

        % ---- Manual commands (from HMI) ------------------------------------
        ManualIntake logical = [false false]
        ManualCoagDose double = 15
        FilterEnabled logical = true(1, 4)
        ManualBw logical = false(1, 4)  % operator backwash request (until started)

        % ---- Internal state -------------------------------------------------
        FbTimer
        RunTimer
        OffTimer
        StaggerTimer
        RawHighTimer
        RawClearTimer
        FlowTimer
        CoagFbTimer
        SettledTimer
        BlowCycle
        BlowTimer
        SludgeTimer
        HlTimer
        TurbTimer
        HlHighTimer
        StepTimer
        AuxFbTimer
        Demand logical = false
        AssistDemand logical = false
        LastDemand logical = false
        Lead double = 1
        Lag double = 2
        CoagHold double = 13            % last good flow-paced dose [mg/L]
        BlowNext double = 1
        BlowActive logical = [false false]
        SludgeExtra logical = [false false]
        Step double = [0 0 0 0]         % filter sequence step (see header)
        BwActive double = 0             % filter in backwash (0 = none)
        RunTime double = [0 0 0 0]      % in service since last backwash [s]
        BwCount double = 0
        ScanCount double = 0

        % ---- Alarms / status -----------------------------------------------
        AlarmIntakeFault logical = [false false]
        AlarmRawHigh logical = false
        AlarmRawAnalyzer logical = false
        AlarmCoagFault logical = false
        AlarmSettledHigh logical = false
        AlarmSludgeHigh logical = [false false]
        AlarmFilterHL logical = false(1, 4)
        AlarmBackwashFault logical = false
        AlarmNoFilter logical = false
        AlarmPowerFail logical = false
        EStop logical = false
        FlowProven logical = false
        BwRequest logical = false(1, 4)
        BwBlocked logical = false       % a filter wants a wash but a permissive is missing

        % ---- Diagnostics -----------------------------------------------------
        DiagAvail logical = [true true]
        DiagReq logical = [false false]
        DiagInhibit logical = false
        DiagFbIn logical = [false false]
        DiagCwLevel double = 0
        DiagRawTurb double = 0

        % ---- Outputs -------------------------------------------------------
        Intake logical = [false false]
        CoagDose double = 0
        BlowDown logical = [false false]
        FilterInlet logical = true(1, 4)
        FilterOutlet logical = true(1, 4)
        FilterWaste logical = false(1, 4)
        FilterWash logical = false(1, 4)
        AirBlower logical = false
        BwPump logical = false
    end

    properties (Constant)
        StepName = ["SERVICE" "DRAIN" "AIR SCOUR" "WATER WASH" "RINSE" "DISABLED" "ABORTED"]
    end

    methods
        function obj = TreatmentPlantController()
            obj.FbTimer   = [Ton(obj.FbTimeout) Ton(obj.FbTimeout)];
            obj.RunTimer  = [Ton(obj.MinRunTime) Ton(obj.MinRunTime)];
            obj.OffTimer  = [Ton(obj.MinOffTime) Ton(obj.MinOffTime)];
            for i = 1:2                      % pumps have been off "long enough" at boot
                obj.OffTimer(i).ET = obj.MinOffTime; obj.OffTimer(i).Q = true;
            end
            obj.StaggerTimer = Ton(obj.StaggerDelay);
            obj.RawHighTimer = Ton(obj.RawStopDelay);
            obj.RawClearTimer = Ton(obj.RawResumeDelay);
            obj.FlowTimer = Ton(obj.FlowProveDelay);
            obj.CoagFbTimer = Ton(obj.CoagFbTimeout);
            obj.SettledTimer = Ton(obj.SettledDelay);
            obj.BlowCycle = Ton(obj.BlowInterval);
            obj.BlowTimer = [Ton(obj.BlowTime) Ton(obj.BlowTime)];
            obj.SludgeTimer = [Ton(obj.SludgeDelay) Ton(obj.SludgeDelay)];
            obj.HlTimer = arrayfun(@(~) Ton(obj.HlDelay), 1:4);
            obj.TurbTimer = arrayfun(@(~) Ton(obj.FilterTurbDelay), 1:4);
            obj.HlHighTimer = arrayfun(@(~) Ton(obj.HlDelay), 1:4);
            obj.StepTimer = Ton(obj.StepTime(1));
            obj.AuxFbTimer = Ton(obj.AuxFbTimeout);
        end

        function scan(obj, in, dt)
            % SCAN - one PLC scan. in: struct of inputs, dt: scan time [s]
            obj.ScanCount = obj.ScanCount + 1;
            cw = in.ResLevel;

            % ---- 1. Input conditioning / raw water -----------------------------
            obj.EStop = logical(in.EStop);
            obj.AlarmPowerFail = ~logical(in.PowerOK);
            obj.AlarmRawAnalyzer = obj.AlarmRawAnalyzer || ~(in.RawTurb >= 0 && in.RawTurb <= 1000);
            rawOk = ~obj.AlarmRawAnalyzer;
            obj.RawHighTimer.PT = obj.RawStopDelay; obj.RawClearTimer.PT = obj.RawResumeDelay;
            hiQ = obj.RawHighTimer.update(rawOk && in.RawTurb > obj.RawTurbStop, dt);
            loQ = obj.RawClearTimer.update(~rawOk || in.RawTurb < obj.RawTurbResume, dt);
            if hiQ, obj.AlarmRawHigh = true; elseif loQ, obj.AlarmRawHigh = false; end
            if cw < obj.CwStart,           obj.Demand = true;
            elseif cw >= obj.CwStop,       obj.Demand = false; end
            if cw < obj.CwAssistStart,     obj.AssistDemand = true;
            elseif cw >= obj.CwAssistStop, obj.AssistDemand = false; end
            obj.DiagCwLevel = cw; obj.DiagRawTurb = in.RawTurb;
            nSvc = sum(obj.Step == 0);                 % filters in service (last scan)

            % ---- 2. Intake pumps: duty / standby, requests, interlocks ---------
            avail = obj.IntakeEnabled & ~obj.AlarmIntakeFault;
            if obj.Demand && ~obj.LastDemand && all(avail)
                obj.Duty = 3 - obj.Duty;               % rotate duty on each new fill cycle
            end
            obj.LastDemand = obj.Demand;
            lead = obj.Duty; lag = 3 - lead;
            if ~avail(lead) && avail(lag)
                tmp = lead; lead = lag; lag = tmp;     % failover
            end
            obj.Lead = lead; obj.Lag = lag;
            inhibit = obj.EStop || obj.Mode == "OFF" || obj.AlarmPowerFail || obj.AlarmRawHigh ...
                || nSvc == 0;
            req = [false false];
            if obj.Mode == "AUTO"
                req(lead) = obj.Demand && avail(lead);
                stagger = obj.StaggerTimer.update(obj.Intake(lead) && obj.Demand && obj.AssistDemand, dt);
                req(lag) = avail(lag) && obj.Demand && obj.AssistDemand && stagger;
            elseif obj.Mode == "MANUAL"
                obj.StaggerTimer.update(false, dt);
                req = obj.ManualIntake & avail;
            else
                obj.StaggerTimer.update(false, dt);
            end
            pump = [false false];
            for i = 1:2
                if obj.Mode == "AUTO"
                    pump(i) = (req(i) && (obj.Intake(i) || obj.OffTimer(i).Q)) ...
                        || (obj.Intake(i) && ~obj.RunTimer(i).Q && avail(i));
                else
                    pump(i) = req(i);
                end
            end
            pump = pump & ~inhibit;
            for i = 1:2
                obj.FbTimer(i).PT = obj.FbTimeout;
                obj.DiagFbIn(i) = pump(i) && ~in.IntakeRunning(i);
                if obj.FbTimer(i).update(obj.DiagFbIn(i), dt)
                    obj.AlarmIntakeFault(i) = true;    % latched; the other pump takes over
                    pump(i) = false;
                end
            end
            for i = 1:2
                obj.RunTimer(i).PT = obj.MinRunTime; obj.RunTimer(i).update(pump(i), dt);
                obj.OffTimer(i).PT = obj.MinOffTime; obj.OffTimer(i).update(~pump(i), dt);
            end
            obj.DiagAvail = avail; obj.DiagReq = req; obj.DiagInhibit = inhibit;
            obj.Intake = pump;

            % ---- 3. Coagulation -------------------------------------------------
            obj.FlowTimer.PT = obj.FlowProveDelay;
            obj.FlowProven = obj.FlowTimer.update(in.RawFlow > obj.FlowMin, dt);
            switch obj.Mode
                case "AUTO"
                    if rawOk
                        obj.CoagHold = min(obj.CoagA + obj.CoagB * in.RawTurb, obj.CoagMax);
                    end
                    dose = obj.CoagHold;               % analyzer fault: hold the last dose
                case "MANUAL", dose = obj.ManualCoagDose;
                otherwise,     dose = 0;
            end
            if ~obj.FlowProven || obj.EStop, dose = 0; end
            obj.CoagDose = min(max(dose, 0), obj.CoagMax);
            obj.CoagFbTimer.PT = obj.CoagFbTimeout;
            if obj.CoagFbTimer.update(obj.CoagDose > 0 && ~in.CoagRunning, dt)
                obj.AlarmCoagFault = true;             % latched
            end
            obj.SettledTimer.PT = obj.SettledDelay;
            if obj.SettledTimer.update(in.SettledTurb > obj.SettledHigh, dt)
                obj.AlarmSettledHigh = true;
            elseif in.SettledTurb < 0.7 * obj.SettledHigh
                obj.AlarmSettledHigh = false;
            end

            % ---- 4. Clarifier sludge blow-down ---------------------------------
            obj.BlowCycle.PT = obj.BlowInterval;
            pulse = obj.BlowCycle.update(~obj.BlowCycle.Q, dt);   % free-running pulse
            if pulse && obj.Mode ~= "OFF"
                obj.BlowActive(obj.BlowNext) = in.SludgeLevel(obj.BlowNext) >= obj.SludgeMinBlow;
                obj.BlowNext = 3 - obj.BlowNext;                  % alternate clarifiers
            end
            for i = 1:2
                obj.BlowTimer(i).PT = obj.BlowTime;
                if obj.BlowTimer(i).update(obj.BlowActive(i), dt), obj.BlowActive(i) = false; end
                s = in.SludgeLevel(i);
                if s > obj.SludgeBlowOn,      obj.SludgeExtra(i) = true;
                elseif s < obj.SludgeBlowOff, obj.SludgeExtra(i) = false; end
                obj.SludgeTimer(i).PT = obj.SludgeDelay;
                if obj.SludgeTimer(i).update(s > obj.SludgeHigh, dt)
                    obj.AlarmSludgeHigh(i) = true;
                elseif s < obj.SludgeBlowOn
                    obj.AlarmSludgeHigh(i) = false;
                end
            end
            obj.BlowDown = (obj.BlowActive | obj.SludgeExtra) & ~obj.EStop & ~obj.AlarmPowerFail ...
                & obj.Mode ~= "OFF";

            % ---- 5. Filters: backwash requests ---------------------------------
            for i = 1:4
                if ~obj.FilterEnabled(i) && obj.Step(i) == 0
                    obj.Step(i) = 5; obj.ManualBw(i) = false;
                elseif obj.FilterEnabled(i) && obj.Step(i) == 5
                    obj.Step(i) = 0;
                end
            end
            svc = obj.Step == 0;
            for i = 1:4
                if svc(i), obj.RunTime(i) = obj.RunTime(i) + dt; end
                obj.HlTimer(i).PT = obj.HlDelay; obj.TurbTimer(i).PT = obj.FilterTurbDelay;
                obj.HlHighTimer(i).PT = obj.HlDelay;
                hlQ = obj.HlTimer(i).update(svc(i) && in.FilterHL(i) > obj.HlBackwash, dt);
                tuQ = obj.TurbTimer(i).update(svc(i) && in.FilterTurb(i) > obj.FilterTurbBw, dt);
                if obj.HlHighTimer(i).update(in.FilterHL(i) > obj.HlHigh, dt)
                    obj.AlarmFilterHL(i) = true;
                elseif in.FilterHL(i) < obj.HlBackwash
                    obj.AlarmFilterHL(i) = false;
                end
                obj.BwRequest(i) = svc(i) && (hlQ || tuQ || obj.RunTime(i) >= obj.FilterRunMax ...
                    || obj.ManualBw(i));
            end

            % ---- 6. Filters: start one backwash --------------------------------
            permit = obj.BwActive == 0 && ~obj.EStop && ~obj.AlarmPowerFail ...
                && ~obj.AlarmBackwashFault && cw > obj.CwMinBackwash ...
                && sum(svc) - 1 >= obj.MinInService && obj.Mode ~= "OFF";
            want = obj.BwRequest & (obj.Mode == "AUTO" | obj.ManualBw);
            obj.BwBlocked = any(want) && ~permit && obj.BwActive == 0;
            if permit && any(want)
                hl = in.FilterHL; hl(~want) = -1;
                [~, k] = max(hl);                      % dirtiest filter first
                obj.BwActive = k; obj.Step(k) = 1; obj.ManualBw(k) = false;
                obj.StepTimer.update(false, 0);
            end

            % ---- 7. Filters: backwash sequence ---------------------------------
            if obj.BwActive > 0
                k = obj.BwActive; s = obj.Step(k);
                obj.StepTimer.PT = obj.StepTime(s);
                obj.AuxFbTimer.PT = obj.AuxFbTimeout;
                auxBad = (s == 2 && ~in.BlowerRunning) || (s == 3 && ~in.BwPumpRunning);
                fbQ = obj.AuxFbTimer.update(auxBad, dt);
                if fbQ || obj.EStop || obj.AlarmPowerFail
                    obj.AlarmBackwashFault = true;     % abort: filter held out of service
                    obj.Step(k) = 6; obj.BwActive = 0;
                    obj.StepTimer.update(false, 0); obj.AuxFbTimer.update(false, 0);
                elseif obj.StepTimer.update(true, dt)
                    obj.StepTimer.update(false, 0); obj.AuxFbTimer.update(false, 0);
                    if s < 4
                        obj.Step(k) = s + 1;
                    else
                        obj.Step(k) = 0; obj.RunTime(k) = 0; obj.BwActive = 0;
                        obj.BwCount = obj.BwCount + 1;
                    end
                end
            else
                obj.AuxFbTimer.update(false, dt);
            end

            % ---- 8. Write outputs ----------------------------------------------
            s = obj.Step;
            obj.FilterInlet  = s == 0 | s == 4;
            obj.FilterOutlet = s == 0 | s == 1;
            obj.FilterWaste  = s == 4;
            obj.FilterWash   = s == 2 | s == 3;
            run = ~obj.EStop && ~obj.AlarmPowerFail && obj.BwActive > 0;
            obj.AirBlower = run && any(s == 2);
            obj.BwPump = run && any(s == 3);
            obj.AlarmNoFilter = ~any(s == 0);
        end

        function resetAlarms(obj)
            obj.AlarmIntakeFault(:) = false;
            for i = 1:2, obj.FbTimer(i).update(false, 0); end
            obj.AlarmRawAnalyzer = false;
            obj.AlarmCoagFault = false; obj.CoagFbTimer.update(false, 0);
            obj.AlarmBackwashFault = false;
            obj.Step(obj.Step == 6) = 0;               % aborted filters back in service
        end

        function ok = applyCommand(obj, c)
            % APPLYCOMMAND - HMI write request. Returns false if rejected.
            ok = true; obj.LastReject = "";
            pumpOk = @(p) isnumeric(p) && isscalar(p) && (p == 1 || p == 2);
            filtOk = @(f) isnumeric(f) && isscalar(f) && any(f == 1:4);
            pctOk  = @(v) isnumeric(v) && isscalar(v) && v >= 20 && v <= 98;
            switch string(c.cmd)
                case "setTreatmentMode"
                    v = upper(string(c.value));
                    if ismember(v, ["AUTO" "MANUAL" "OFF"])
                        obj.Mode = v; obj.ManualIntake(:) = false;
                    else, ok = false; end
                case "setIntake"
                    if pumpOk(c.pump), obj.ManualIntake(c.pump) = logical(c.value); else, ok = false; end
                case "setIntakeEnabled"
                    if pumpOk(c.pump), obj.IntakeEnabled(c.pump) = logical(c.value); else, ok = false; end
                case "setIntakeDuty"
                    if pumpOk(c.value), obj.Duty = c.value; else, ok = false; end
                case "setClearWellBand"
                    if pctOk(c.start) && pctOk(c.stop) && c.start + 10 <= c.stop
                        obj.CwStart = c.start; obj.CwStop = c.stop;
                    else, ok = false; end
                case "setCoagDose"
                    if isnumeric(c.value) && isscalar(c.value) && c.value >= 0 && c.value <= obj.CoagMax
                        obj.ManualCoagDose = c.value;
                    else, ok = false; end
                case "startBackwash"
                    if ~filtOk(c.filter), ok = false; obj.LastReject = "unknown filter";
                    elseif obj.Step(c.filter) ~= 0, ok = false; obj.LastReject = "filter not in service";
                    else, obj.ManualBw(c.filter) = true; end
                case "setFilterEnabled"
                    if ~filtOk(c.filter), ok = false; obj.LastReject = "unknown filter";
                    elseif ismember(obj.Step(c.filter), 1:4), ok = false; obj.LastReject = "backwash in progress";
                    else, obj.FilterEnabled(c.filter) = logical(c.value); end
                case "resetAlarms"
                    obj.resetAlarms();
                otherwise
                    ok = false;
            end
            if ~ok && obj.LastReject == "", obj.LastReject = "rejected"; end
        end
    end

    properties
        LastReject string = ""
    end
end
