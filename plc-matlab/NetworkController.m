classdef NetworkController < handle
    % NETWORKCONTROLLER - Soft-PLC program for the distribution network valves.
    %
    % Executed once per scan cycle (like a PLC main task):
    %   1. read inputs   2. evaluate logic   3. write outputs
    %
    % Field I/O (sizes follow the loaded network topology, see configure)
    %   Inputs : valve limit switches (open / closed) per motorised valve,
    %            DMA inlet flow FT-DMA<n> [m3/h], critical-node pressure
    %            PT-DMA<n> [bar], hour of day, age of the last SPECTRAL heartbeat [s]
    %   Outputs: valve open commands, one per valve
    %   Default network: V-DMA1, V-DMA2, V-DMA3, V-ISO-17, V-ISO-18, V-BYP-23
    %
    % Write path (the PLC is the final enforcer of the autonomy the utility grants)
    %   Authority per valve: "LOCAL" (HMI only) or "REMOTE" (SPECTRAL may write).
    %   Only the local HMI can change authority or the Mode 5 envelope.
    %   HMI setValve       - always allowed (operator take-over); cancels any revert.
    %   remoteValve        - from SPECTRAL, accepted only if authority REMOTE,
    %                        heartbeat alive, valve healthy, no other valve moving:
    %       mode "OperatorApproved" (Mode 4): a person approved it in SPECTRAL.
    %       mode "ClosedLoop"       (Mode 5): also needs AllowClosedLoop(valve) and
    %                        fewer than MaxClosedLoopActive valves away from normal by
    %                        ClosedLoop; reverts after RevertTimeout unless confirmed.
    %   confirmRemote      - keeps a ClosedLoop action (stops the revert timer).
    %   rollbackRemote     - returns a remote action to the state before it.
    %   Water hammer: one valve moves at a time, MoveGap seconds between moves.
    %   Valve fault: not at the commanded limit within TravelTimeout (latched).
    %
    % Supervision per DMA
    %   LOW PRESSURE - pressure < LowPressBar for LowPressDelay (clears at +0.3 bar)
    %   BURST        - flow > BurstFactor * baseline + BurstMargin for BurstDelay
    %                  (baseline = 15-min moving average, frozen while confirming;
    %                  armed ArmTime after start-up), latched;
    %                  optional local auto-isolation of the DMA inlet (off by default)
    %   NIGHT FLOW   - minimum night flow, average 02:00-04:00 > MnfLimit (latched warning)
    %   PRESSURE SENSOR - signal out of range (wire break), latched

    properties
        ValveId string = ["V-DMA1" "V-DMA2" "V-DMA3" "V-ISO-17" "V-ISO-18" "V-BYP-23"]
        NormalOpen logical = [true true true true true false]
        NumDma double = 3
        DmaId string = ["DMA1" "DMA2" "DMA3"]
        DmaInlet double = [1 2 3]       % inlet valve of each DMA (burst auto-isolation)

        % ---- Configuration / setpoints -------------------------------------
        Authority string                % per valve: "LOCAL" | "REMOTE"
        AllowClosedLoop logical         % per valve: inside the signed Mode 5 envelope
        RevertTimeout double = 900      % ClosedLoop action reverts unless confirmed [s]
        TravelTimeout double = 60       % [s]
        MaxClosedLoopActive double = 2
        LinkTimeout double = 10         % SPECTRAL heartbeat timeout [s]
        MoveGap double = 5              % minimum time between valve moves [s]
        LowPressBar double = 1.5
        LowPressDelay double = 60
        BurstFactor double = 1.3
        BurstMargin double = 20         % [m3/h]
        BurstDelay double = 30
        BaselineTau double = 900        % [s]
        ArmTime double = 600            % burst detection armed after start-up [s]
        MnfStartH double = 2
        MnfEndH double = 4
        MnfLimit double = [20 16 24]    % [m3/h]
        BurstAutoIsolate logical = [false false false]

        % ---- Commanded state -------------------------------------------------
        Cmd logical                     % commanded open
        CmdSource string                % NORMAL | HMI | OperatorApproved | ClosedLoop |
                                        % ClosedLoopConfirmed | REVERTED | ROLLBACK | LOCAL-PROTECT
        RequestId string
        PrevCmd logical
        RevertPending logical
        PendingMove logical = false

        % ---- Internal state -------------------------------------------------
        RevertTimer
        TravelTimer
        GapTimer
        LowPressTimer
        BurstTimer
        ArmTimer
        Baseline double = [NaN NaN NaN]
        MnfAcc double = [0 0 0]
        MnfS double = 0
        InMnf logical = false
        ScanCount double = 0

        % ---- Alarms / status -----------------------------------------------
        AlarmLowPressure logical = [false false false]
        AlarmBurst logical = [false false false]
        AlarmNightFlow logical = [false false false]
        AlarmPressureSensor logical = [false false false]
        AlarmValveFault logical
        AlarmLinkLost logical = false
        LinkAlive logical = false
        Moving logical
        MnfLast double = [NaN NaN NaN]
        ClosedLoopActive double = 0
        LastReject string = ""
        RevertCount double = 0
        DmaFlow double = [0 0 0]
        DmaPressBar double = [0 0 0]

        % ---- Diagnostics -----------------------------------------------------
        DiagLowCond logical = [false false false]
        DiagBurstCond logical = [false false false]
        DiagMnfActive logical = false

        % ---- Outputs -------------------------------------------------------
        ValveOut logical
    end

    methods
        function obj = NetworkController()
            obj.reset();
        end

        function configure(obj, T)
            % CONFIGURE - load a parsed network topology (water_topology_parse). The
            % program starts again: commands at their normal state, authority LOCAL,
            % no Mode 5 envelope, alarms and baselines cleared.
            m = numel(T.DmaId);
            obj.ValveId = T.ValveId; obj.NormalOpen = T.NormalOpen;
            obj.NumDma = m; obj.DmaId = T.DmaId; obj.DmaInlet = T.DmaInlet;
            obj.MnfLimit = T.MnfLimit;
            obj.BurstAutoIsolate = false(1, m);
            obj.Baseline = NaN(1, m); obj.MnfAcc = zeros(1, m); obj.MnfS = 0; obj.InMnf = false;
            obj.AlarmLowPressure = false(1, m); obj.AlarmBurst = false(1, m);
            obj.AlarmNightFlow = false(1, m); obj.AlarmPressureSensor = false(1, m);
            obj.MnfLast = NaN(1, m); obj.DmaFlow = zeros(1, m); obj.DmaPressBar = zeros(1, m);
            obj.DiagLowCond = false(1, m); obj.DiagBurstCond = false(1, m);
            obj.ClosedLoopActive = 0; obj.LastReject = ""; obj.PendingMove = false;
            obj.reset();
        end

        function reset(obj)
            n = numel(obj.ValveId);
            obj.Authority = repmat("LOCAL", 1, n);
            obj.AllowClosedLoop = false(1, n);
            obj.Cmd = obj.NormalOpen;
            obj.PrevCmd = obj.NormalOpen;
            obj.ValveOut = obj.NormalOpen;
            obj.CmdSource = repmat("NORMAL", 1, n);
            obj.RequestId = repmat("", 1, n);
            obj.RevertPending = false(1, n);
            obj.AlarmValveFault = false(1, n);
            obj.Moving = false(1, n);
            obj.RevertTimer = arrayfun(@(~) Ton(obj.RevertTimeout), 1:n);
            obj.TravelTimer = arrayfun(@(~) Ton(obj.TravelTimeout), 1:n);
            obj.GapTimer = Ton(obj.MoveGap);
            obj.GapTimer.ET = obj.MoveGap; obj.GapTimer.Q = true;
            obj.LowPressTimer = arrayfun(@(~) Ton(obj.LowPressDelay), 1:obj.NumDma);
            obj.BurstTimer = arrayfun(@(~) Ton(obj.BurstDelay), 1:obj.NumDma);
            obj.ArmTimer = Ton(obj.ArmTime);
        end

        function scan(obj, in, dt)
            % SCAN - one PLC scan. in: struct of inputs, dt: scan time [s]
            obj.ScanCount = obj.ScanCount + 1;
            n = numel(obj.ValveId);

            % ---- 1. Link supervision -----------------------------------------
            age = inf; if isfield(in, 'LinkAge'), age = in.LinkAge; end
            obj.LinkAlive = age < obj.LinkTimeout;
            obj.AlarmLinkLost = any(obj.Authority == "REMOTE") && ~obj.LinkAlive;

            % ---- 2. ClosedLoop revert timers (Mode 5 rollback) ---------------
            for k = 1:n
                obj.RevertTimer(k).PT = obj.RevertTimeout;
                if obj.RevertTimer(k).update(obj.RevertPending(k), dt)
                    obj.Cmd(k) = obj.PrevCmd(k);
                    obj.CmdSource(k) = "REVERTED";
                    obj.RevertPending(k) = false;
                    obj.RevertCount = obj.RevertCount + 1;
                    obj.RevertTimer(k).update(false, 0);
                end
            end

            % ---- 3. DMA supervision ------------------------------------------
            q = in.DmaFlow; p = in.DmaPressBar;
            obj.DmaFlow = q; obj.DmaPressBar = p;
            obj.AlarmPressureSensor = obj.AlarmPressureSensor | ~(p >= -0.5 & p <= 10.5);
            pOk = ~obj.AlarmPressureSensor;
            obj.ArmTimer.PT = obj.ArmTime;
            armed = obj.ArmTimer.update(true, dt);       % baseline settles first after a restart
            tau = obj.BaselineTau; if ~armed, tau = 60; end
            for i = 1:obj.NumDma
                obj.DiagLowCond(i) = pOk(i) && p(i) < obj.LowPressBar;
                obj.LowPressTimer(i).PT = obj.LowPressDelay;
                if obj.LowPressTimer(i).update(obj.DiagLowCond(i), dt)
                    obj.AlarmLowPressure(i) = true;
                elseif ~pOk(i) || p(i) > obj.LowPressBar + 0.3
                    obj.AlarmLowPressure(i) = false;
                end
                if isnan(obj.Baseline(i)) && q(i) > 0, obj.Baseline(i) = q(i); end   % first valid reading
                obj.DiagBurstCond(i) = armed && ~isnan(obj.Baseline(i)) && ...
                    q(i) > obj.BurstFactor * obj.Baseline(i) + obj.BurstMargin;
                if ~isnan(obj.Baseline(i)) && (~obj.DiagBurstCond(i) || obj.AlarmBurst(i))
                    % baseline frozen while a burst is being confirmed; tracks again once latched
                    obj.Baseline(i) = obj.Baseline(i) + (q(i) - obj.Baseline(i)) * min(1, dt / tau);
                end
                obj.BurstTimer(i).PT = obj.BurstDelay;
                if obj.BurstTimer(i).update(obj.DiagBurstCond(i), dt)
                    obj.AlarmBurst(i) = true;
                end
                k = obj.DmaInlet(i);
                if obj.AlarmBurst(i) && obj.BurstAutoIsolate(i) && obj.Cmd(k)
                    obj.Cmd(k) = false; obj.CmdSource(k) = "LOCAL-PROTECT";   % local autonomy, off by default
                    obj.RevertPending(k) = false;
                end
            end
            % minimum night flow (average over the window, evaluated at its end)
            h = in.Hour;
            inWin = h >= obj.MnfStartH && h < obj.MnfEndH;
            if inWin
                obj.MnfAcc = obj.MnfAcc + q * dt; obj.MnfS = obj.MnfS + dt;
            elseif obj.InMnf && obj.MnfS > 0
                obj.MnfLast = obj.MnfAcc / obj.MnfS;
                obj.AlarmNightFlow = obj.AlarmNightFlow | (obj.MnfLast > obj.MnfLimit);
                obj.MnfAcc(:) = 0; obj.MnfS = 0;
            end
            obj.InMnf = inWin; obj.DiagMnfActive = inWin;

            % ---- 4. Valve travel supervision ---------------------------------
            atPos = (obj.Cmd & in.ValveOpenLS) | (~obj.Cmd & in.ValveClosedLS);
            obj.Moving = ~atPos;
            for k = 1:n
                obj.TravelTimer(k).PT = obj.TravelTimeout;
                if obj.TravelTimer(k).update(obj.Moving(k) && ~obj.AlarmValveFault(k), dt)
                    obj.AlarmValveFault(k) = true;           % stuck valve / actuator fault
                end
            end
            obj.GapTimer.PT = obj.MoveGap;
            % the gap restarts on every new move command, then counts while no valve is moving
            obj.GapTimer.update(~any(obj.Moving & ~obj.AlarmValveFault) && ~obj.PendingMove, dt);
            obj.PendingMove = false;

            % ---- 5. Write outputs --------------------------------------------
            active = ismember(obj.CmdSource, ["ClosedLoop" "ClosedLoopConfirmed"]) & (obj.Cmd ~= obj.NormalOpen);
            obj.ClosedLoopActive = sum(active);
            obj.ValveOut = obj.Cmd;
        end

        function b = busy(obj)
            b = obj.PendingMove || any(obj.Moving & ~obj.AlarmValveFault) || ~obj.GapTimer.Q;
        end

        function resetAlarms(obj)
            obj.AlarmBurst(:) = false; obj.AlarmNightFlow(:) = false;
            obj.AlarmPressureSensor(:) = false; obj.AlarmValveFault(:) = false;
            for i = 1:obj.NumDma, obj.BurstTimer(i).update(false, 0); end
            for k = 1:numel(obj.ValveId), obj.TravelTimer(k).update(false, 0); end
        end

        function ok = applyCommand(obj, c)
            % APPLYCOMMAND - HMI / SPECTRAL write request. Returns false if rejected;
            % the reason is left in LastReject.
            ok = false; obj.LastReject = "";
            src = "HMI"; if isfield(c, 'source'), src = upper(string(c.source)); end
            fromSpectral = src == "SPECTRAL";
            k = 0;
            if isfield(c, 'valve'), k = find(obj.ValveId == string(c.valve), 1); if isempty(k), k = 0; end; end
            dmaOk = @(d) isnumeric(d) && isscalar(d) && d >= 1 && d <= obj.NumDma && d == round(d);
            switch string(c.cmd)
                case "setValve"                                   % local operator
                    if fromSpectral, obj.LastReject = "SPECTRAL must use remoteValve";
                    elseif k == 0, obj.LastReject = "unknown valve";
                    elseif obj.AlarmValveFault(k), obj.LastReject = "valve fault";
                    elseif obj.busy(), obj.LastReject = "another valve is moving";
                    else
                        obj.setCmd(k, logical(c.value), "HMI", ""); obj.RevertPending(k) = false; ok = true;
                    end
                case "setAuthority"
                    v = upper(string(c.value));
                    if fromSpectral, obj.LastReject = "authority is set locally only";
                    elseif k == 0 || ~ismember(v, ["LOCAL" "REMOTE"]), obj.LastReject = "bad value";
                    else, obj.Authority(k) = v; ok = true; end
                case "setClosedLoopAllowed"                       % the signed Mode 5 envelope
                    if fromSpectral, obj.LastReject = "envelope is set locally only";
                    elseif k == 0, obj.LastReject = "unknown valve";
                    else, obj.AllowClosedLoop(k) = logical(c.value); ok = true; end
                case "remoteValve"
                    mode = string(c.mode);
                    rid = ""; if isfield(c, 'requestId'), rid = string(c.requestId); end
                    if k == 0, obj.LastReject = "unknown valve";
                    elseif obj.Authority(k) ~= "REMOTE", obj.LastReject = "authority LOCAL";
                    elseif ~obj.LinkAlive, obj.LastReject = "SPECTRAL link not alive";
                    elseif ~ismember(mode, ["OperatorApproved" "ClosedLoop"]), obj.LastReject = "bad mode";
                    elseif obj.AlarmValveFault(k), obj.LastReject = "valve fault";
                    elseif obj.busy(), obj.LastReject = "another valve is moving";
                    elseif mode == "ClosedLoop" && ~obj.AllowClosedLoop(k)
                        obj.LastReject = "valve not in the Mode 5 envelope";
                    elseif mode == "ClosedLoop" && logical(c.value) ~= obj.NormalOpen(k) ...
                            && obj.ClosedLoopActive >= obj.MaxClosedLoopActive
                        obj.LastReject = "Mode 5 limit reached";
                    else
                        obj.PrevCmd(k) = obj.Cmd(k);
                        obj.setCmd(k, logical(c.value), mode, rid);
                        obj.RevertPending(k) = mode == "ClosedLoop";
                        obj.RevertTimer(k).update(false, 0);
                        ok = true;
                    end
                case "confirmRemote"
                    if k == 0 || ~obj.RevertPending(k), obj.LastReject = "nothing to confirm";
                    else
                        obj.RevertPending(k) = false; obj.CmdSource(k) = "ClosedLoopConfirmed"; ok = true;
                    end
                case "rollbackRemote"
                    if k == 0 || ~ismember(obj.CmdSource(k), ["OperatorApproved" "ClosedLoop" "ClosedLoopConfirmed"])
                        obj.LastReject = "no remote action to roll back";
                    elseif obj.busy(), obj.LastReject = "another valve is moving";
                    else
                        obj.setCmd(k, obj.PrevCmd(k), "ROLLBACK", ""); obj.RevertPending(k) = false; ok = true;
                    end
                case "setBurstAutoIsolate"
                    if fromSpectral || ~isfield(c, 'dma') || ~dmaOk(c.dma), obj.LastReject = "rejected";
                    else, obj.BurstAutoIsolate(c.dma) = logical(c.value); ok = true; end
                case "setLowPressure"
                    if isnumeric(c.value) && c.value >= 0.5 && c.value <= 5, obj.LowPressBar = c.value; ok = true;
                    else, obj.LastReject = "range 0.5..5 bar"; end
                case "setMnfLimit"
                    if isfield(c, 'dma') && dmaOk(c.dma) && isnumeric(c.value) && c.value > 0 && c.value < 500
                        obj.MnfLimit(c.dma) = c.value; ok = true;
                    else, obj.LastReject = "bad value"; end
                case "resetAlarms"
                    obj.resetAlarms(); ok = true;
                otherwise
                    obj.LastReject = "unknown command";
            end
        end
    end

    methods (Access = private)
        function setCmd(obj, k, v, source, rid)
            if obj.Cmd(k) ~= v, obj.PendingMove = true; end
            obj.Cmd(k) = v; obj.CmdSource(k) = source; obj.RequestId(k) = rid;
        end
    end
end
