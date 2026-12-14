classdef QualityController < handle
    % QUALITYCONTROLLER - Soft-PLC program for chlorine dosing and water quality.
    %
    % Executed once per scan cycle (like a PLC main task):
    %   1. read inputs   2. evaluate logic   3. write outputs
    %
    % Field I/O
    %   Inputs : pump station flow FT-PS [m3/h], chlorine analyzer at the pump
    %            station outlet AIT-CL-PS [mg/L], turbidity AIT-TU-PS [NTU],
    %            DMA analyzers AIT-CL/TU/PH-DMA1..3, E-stop
    %   Outputs: dose rate set point to the hypochlorite dosing pump DP-1 [mg/L]
    %            (flow-paced: the pump scales by flow), QualityOK permit to the
    %            pump station program
    %
    % Control philosophy
    %   AUTO   - flow-paced feed-forward (FfDose) plus a PI trim on the measured
    %            residual at the plant outlet, set point ClSet. Anti-windup by
    %            clamping the integral. Dosing only while FT-PS shows flow for
    %            FlowProveDelay (never dose into a dead pipe).
    %   MANUAL - operator sets the dose directly (flow interlock still active).
    %   OFF    - no dosing.
    %   Analyzer fault (signal out of range): the PI holds, dose = feed-forward
    %            + last trim (fail-safe: keep disinfecting).
    %   Overdose protection: residual > ClHighHigh for 60 s stops dosing (latched).
    %   Quality permit: plant turbidity > TurbHold for TurbHoldDelay withdraws
    %            QualityOK, so the pump station stops filling the tank. Clears
    %            when turbidity < TurbHold * 0.7 for 120 s (no latch: utility
    %            policy is automatic resume, override in the HMI).
    %   DMA alarms (warnings for the operator and for SPECTRAL):
    %            chlorine low/high, turbidity high, pH out of range, each with
    %            a delay; analyzer fault latched.

    properties
        % ---- Configuration / setpoints -------------------------------------
        Mode string = "AUTO"            % "AUTO" | "MANUAL" | "OFF"
        ClSet double = 0.8              % residual set point at the plant [mg/L]
        FfDose double = 0.9             % feed-forward dose [mg/L]
        Kp double = 0.6
        Ti double = 300                 % integral time [s]
        TrimMax double = 1.0            % [mg/L]
        DoseMax double = 3.0            % [mg/L]
        FlowMin double = 5              % [m3/h]
        FlowProveDelay double = 10      % [s]
        ClHighHigh double = 2.5         % [mg/L]
        TurbHold double = 1.0           % [NTU]
        TurbHoldDelay double = 60       % [s]
        DmaClLow double = 0.2           % [mg/L]
        DmaClHigh double = 2.0
        DmaTurbHigh double = 1.0        % [NTU]
        PhLow double = 6.5
        PhHigh double = 8.5
        DmaAlarmDelay double = 300      % [s]

        % ---- Manual commands (from HMI) ------------------------------------
        ManualDose double = 0.9

        % ---- Internal state -------------------------------------------------
        Integral double = 0
        FlowTimer
        OverdoseTimer
        TurbTimer
        TurbClearTimer
        DmaClLowTimer
        DmaClHighTimer
        DmaTurbTimer
        DmaPhTimer
        ScanCount double = 0

        % ---- Alarms / status -----------------------------------------------
        AlarmAnalyzer logical = [false false false false]   % 1 = plant, 2.. = DMAs in topology order
        AlarmOverdose logical = false
        AlarmPlantTurb logical = false
        AlarmDmaClLow logical = [false false false]
        AlarmDmaClHigh logical = [false false false]
        AlarmDmaTurb logical = [false false false]
        AlarmDmaPh logical = [false false false]
        QualityOK logical = true
        FlowProven logical = false
        Trim double = 0
        ClPlant double = 0
        TurbPlant double = 0
        ClDma double = [0 0 0]
        TurbDma double = [0 0 0]
        PhDma double = [0 0 0]

        % ---- Diagnostics -----------------------------------------------------
        DiagError double = 0
        DiagHold logical = false

        % ---- Outputs -------------------------------------------------------
        DoseMgL double = 0
    end

    methods
        function obj = QualityController()
            obj.FlowTimer = Ton(obj.FlowProveDelay);
            obj.OverdoseTimer = Ton(60);
            obj.TurbTimer = Ton(obj.TurbHoldDelay);
            obj.TurbClearTimer = Ton(120);
            obj.configure(3);
        end

        function configure(obj, m)
            % CONFIGURE - size the DMA quality alarms for m DMAs (cleared)
            mk = @() arrayfun(@(~) Ton(obj.DmaAlarmDelay), 1:m);
            obj.DmaClLowTimer = mk(); obj.DmaClHighTimer = mk();
            obj.DmaTurbTimer = mk(); obj.DmaPhTimer = mk();
            obj.AlarmAnalyzer = [obj.AlarmAnalyzer(1) false(1, m)];
            obj.AlarmDmaClLow = false(1, m); obj.AlarmDmaClHigh = false(1, m);
            obj.AlarmDmaTurb = false(1, m); obj.AlarmDmaPh = false(1, m);
            obj.ClDma = zeros(1, m); obj.TurbDma = zeros(1, m); obj.PhDma = zeros(1, m);
        end

        function scan(obj, in, dt)
            % SCAN - one PLC scan. in: struct of inputs, dt: scan time [s]
            obj.ScanCount = obj.ScanCount + 1;

            % ---- 1. Input conditioning / analyzer plausibility ---------------
            obj.ClPlant = in.ClPlant; obj.TurbPlant = in.TurbPlant;
            obj.ClDma = in.ClDma; obj.TurbDma = in.TurbDma; obj.PhDma = in.PhDma;
            ok = @(v, lo, hi) v >= lo & v <= hi;
            obj.AlarmAnalyzer(1) = obj.AlarmAnalyzer(1) || ~ok(in.ClPlant, 0, 5);
            obj.AlarmAnalyzer(2:end) = obj.AlarmAnalyzer(2:end) | ~ok(in.ClDma, 0, 5);

            % ---- 2. Flow proving (no dosing into a dead pipe) -----------------
            obj.FlowTimer.PT = obj.FlowProveDelay;
            obj.FlowProven = obj.FlowTimer.update(in.PumpFlow > obj.FlowMin, dt);

            % ---- 3. Dosing PI with feed-forward -------------------------------
            obj.DiagHold = obj.AlarmAnalyzer(1) || ~obj.FlowProven || obj.Mode ~= "AUTO";
            obj.DiagError = obj.ClSet - in.ClPlant;
            if ~obj.DiagHold
                obj.Integral = obj.Integral + obj.Kp / obj.Ti * obj.DiagError * dt;
                obj.Integral = min(max(obj.Integral, -obj.TrimMax), obj.TrimMax);   % anti-windup
                obj.Trim = min(max(obj.Kp * obj.DiagError + obj.Integral, -obj.TrimMax), obj.TrimMax);
            end
            switch obj.Mode
                case "AUTO",   dose = obj.FfDose + obj.Trim;
                case "MANUAL", dose = obj.ManualDose;
                otherwise,     dose = 0;
            end
            if ~obj.AlarmAnalyzer(1)
                if obj.OverdoseTimer.update(in.ClPlant > obj.ClHighHigh, dt)
                    obj.AlarmOverdose = true;
                end
            else
                obj.OverdoseTimer.update(false, dt);
            end
            if ~obj.FlowProven || obj.AlarmOverdose || in.EStop
                dose = 0;
            end
            obj.DoseMgL = min(max(dose, 0), obj.DoseMax);

            % ---- 4. Quality permit for the pump station ----------------------
            obj.TurbTimer.PT = obj.TurbHoldDelay;
            if obj.TurbTimer.update(in.TurbPlant > obj.TurbHold, dt)
                obj.AlarmPlantTurb = true;
            end
            if obj.TurbClearTimer.update(in.TurbPlant < 0.7 * obj.TurbHold, dt)
                obj.AlarmPlantTurb = false;
            end
            obj.QualityOK = ~obj.AlarmPlantTurb;

            % ---- 5. DMA quality alarms ---------------------------------------
            for i = 1:numel(obj.ClDma)
                aOk = ~obj.AlarmAnalyzer(i + 1);
                obj.AlarmDmaClLow(i)  = obj.latchDelay(obj.DmaClLowTimer(i),  aOk && in.ClDma(i) < obj.DmaClLow,  in.ClDma(i) > obj.DmaClLow + 0.05, obj.AlarmDmaClLow(i), dt);
                obj.AlarmDmaClHigh(i) = obj.latchDelay(obj.DmaClHighTimer(i), aOk && in.ClDma(i) > obj.DmaClHigh, in.ClDma(i) < obj.DmaClHigh - 0.1, obj.AlarmDmaClHigh(i), dt);
                obj.AlarmDmaTurb(i)   = obj.latchDelay(obj.DmaTurbTimer(i),   in.TurbDma(i) > obj.DmaTurbHigh,  in.TurbDma(i) < 0.8 * obj.DmaTurbHigh, obj.AlarmDmaTurb(i), dt);
                phBad = in.PhDma(i) < obj.PhLow || in.PhDma(i) > obj.PhHigh;
                obj.AlarmDmaPh(i)     = obj.latchDelay(obj.DmaPhTimer(i),     phBad, in.PhDma(i) > obj.PhLow + 0.1 && in.PhDma(i) < obj.PhHigh - 0.1, obj.AlarmDmaPh(i), dt);
            end
        end

        function resetAlarms(obj)
            obj.AlarmAnalyzer(:) = false;
            obj.AlarmOverdose = false;
            obj.OverdoseTimer.update(false, 0);
        end

        function ok = applyCommand(obj, c)
            % APPLYCOMMAND - HMI / SPECTRAL write request. Returns false if rejected.
            ok = true;
            num = @(v, lo, hi) isnumeric(v) && isscalar(v) && v >= lo && v <= hi;
            switch string(c.cmd)
                case "setDosingMode"
                    v = upper(string(c.value));
                    if ismember(v, ["AUTO" "MANUAL" "OFF"]), obj.Mode = v; else, ok = false; end
                case "setChlorineSetpoint"
                    if num(c.value, 0.2, 2.0), obj.ClSet = c.value; else, ok = false; end
                case "setManualDose"
                    if num(c.value, 0, obj.DoseMax), obj.ManualDose = c.value; else, ok = false; end
                case "resetAlarms"
                    obj.resetAlarms();
                otherwise
                    ok = false;
            end
        end
    end

    methods (Static, Access = private)
        function a = latchDelay(t, setCond, clearCond, a, dt)
            % alarm with on-delay; clears itself when the clear condition holds
            if t.update(setCond, dt), a = true; elseif clearCond, a = false; end
        end
    end
end
