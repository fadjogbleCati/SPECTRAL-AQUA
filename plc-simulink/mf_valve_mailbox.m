function [ValveOut, CmdSource, RevertPending, ClosedLoopActive, RevertCount, ValveFault, MbAck, MbReason] = ...
    mf_valve_mailbox(MbCmd, MbValve, MbValue, MbMode, AuthRemote, AllowCL, LinkAlivePrev, Reset, ...
                     BurstAlarm, BurstAutoIsolate, ZSO, ZSC, Ts, NetLoad, ValveEn, NormalOpen, DmaEn, DmaInlet)
% MF_VALVE_MAILBOX - Network program, valve part (NetworkController.m):
%   1. command mailbox, evaluated against the state at the end of the last scan
%      (= applyCommand between two scans): operator setValve, SPECTRAL remoteValve
%      (Mode 4 OperatorApproved / Mode 5 ClosedLoop), confirmRemote, rollbackRemote;
%   2. Mode 5 revert timers;  3. local burst auto-isolation;
%   4. valve travel supervision and the gap between moves;  5. ClosedLoopActive.
%   Fixed sizes: 24 valve slots, 8 DMA slots. The loaded network says which slots
%   are in use (ValveEn, DmaEn), each valve's normal position and each DMA's inlet
%   valve (DmaInlet). NetLoad (loadNetwork) restarts the valves at their normal
%   position, like NetworkController.configure; the revert counter is kept.
%   Body of the 'Valve command mailbox' MATLAB Function block in WaterPLC.slx.
%   MbCmd: 0 none, 1 setValve (HMI), 2 remoteValve, 3 confirmRemote, 4 rollbackRemote
%   MbValve: valve slot 1..24 (0 or an unused slot = unknown valve)
%   MbMode: 4 OperatorApproved, 5 ClosedLoop (anything else = bad mode)
%   CmdSource: 0 NORMAL 1 HMI 4 OperatorApproved 5 ClosedLoop 6 ClosedLoopConfirmed
%              7 REVERTED 8 ROLLBACK 9 LOCAL-PROTECT
%   MbReason: 0 ok 1 unknown valve 2 authority LOCAL 3 link not alive 4 bad mode
%             5 valve fault 6 another valve is moving 7 not in Mode 5 envelope
%             8 Mode 5 limit reached 9 nothing to confirm / roll back
%#codegen
NV = 24; ND = 8;
T_REVERT = 900; T_TRAVEL = 60; T_GAP = 5; MAX_CL = 2;
normalOpen = NormalOpen ~= 0;  inUse = ValveEn ~= 0;

persistent cmd src prevCmd pending etRevert etTravel fault moving etGap gapQ clActive revertCount reason
if isempty(cmd)
    revertCount = 0; reason = 0;
    cmd = normalOpen; src = zeros(1, NV); prevCmd = normalOpen; pending = false(1, NV);
    etRevert = zeros(1, NV); etTravel = zeros(1, NV); fault = false(1, NV); moving = false(1, NV);
    etGap = T_GAP; gapQ = true; clActive = 0;
end
if NetLoad                                   % a new network: restart (NetworkController.configure)
    cmd = normalOpen; src = zeros(1, NV); prevCmd = normalOpen; pending = false(1, NV);
    etRevert = zeros(1, NV); etTravel = zeros(1, NV); fault = false(1, NV); moving = false(1, NV);
    etGap = T_GAP; gapQ = true; clActive = 0;
end
pendingMove = false;

% ---- alarm reset (HMI, before the scan) ------------------------------------------
if Reset
    for k = 1:NV, fault(k) = false; etTravel(k) = 0; end
end

% ---- 1. command mailbox ---------------------------------------------------------
MbAck = MbCmd >= 1 && MbCmd <= 4;
if MbAck
    k = MbValve; r = 0;
    known = k >= 1 && k <= NV && k == floor(k);
    if known, known = inUse(k); end
    anyMoving = false;
    for j = 1:NV
        if moving(j) && ~fault(j), anyMoving = true; end
    end
    busy = anyMoving || ~gapQ;
    if MbCmd == 1                                             % operator (local HMI)
        if ~known, r = 1;
        elseif fault(k), r = 5;
        elseif busy, r = 6;
        else
            v = MbValue ~= 0;
            if cmd(k) ~= v, pendingMove = true; end
            cmd(k) = v; src(k) = 1; pending(k) = false;
        end
    elseif MbCmd == 2                                         % SPECTRAL Mode 4 / Mode 5
        v = MbValue ~= 0;
        if ~known, r = 1;
        elseif ~AuthRemote(k), r = 2;
        elseif ~LinkAlivePrev, r = 3;
        elseif MbMode ~= 4 && MbMode ~= 5, r = 4;
        elseif fault(k), r = 5;
        elseif busy, r = 6;
        elseif MbMode == 5 && ~AllowCL(k), r = 7;
        elseif MbMode == 5 && v ~= normalOpen(k) && clActive >= MAX_CL, r = 8;
        else
            prevCmd(k) = cmd(k);
            if cmd(k) ~= v, pendingMove = true; end
            cmd(k) = v; src(k) = MbMode;
            pending(k) = MbMode == 5;
            etRevert(k) = 0;
        end
    elseif MbCmd == 3                                         % confirm a Mode 5 action
        if ~known, r = 9;
        elseif ~pending(k), r = 9;
        else
            pending(k) = false; src(k) = 6;
        end
    else                                                      % roll back a remote action
        if ~known, r = 9;
        elseif src(k) < 4 || src(k) > 6, r = 9;
        elseif busy, r = 6;
        else
            v = prevCmd(k);
            if cmd(k) ~= v, pendingMove = true; end
            cmd(k) = v; src(k) = 8; pending(k) = false;
        end
    end
    reason = r;
end

% ---- 2. Mode 5 revert timers -------------------------------------------------------
for k = 1:NV
    [etRevert(k), q] = ton(etRevert(k), pending(k), T_REVERT, Ts);
    if q
        cmd(k) = prevCmd(k); src(k) = 7; pending(k) = false;
        revertCount = revertCount + 1; etRevert(k) = 0;
    end
end

% ---- 3. local burst auto-isolation (off by default) -------------------------------
for i = 1:ND
    k = DmaInlet(i);
    if DmaEn(i) ~= 0 && k >= 1 && k <= NV && k == floor(k)
        if BurstAlarm(i) && BurstAutoIsolate(i) && cmd(k)
            cmd(k) = false; src(k) = 9; pending(k) = false;
        end
    end
end

% ---- 4. valve travel supervision ---------------------------------------------------
anyMoving = false;
for k = 1:NV
    moving(k) = inUse(k) && ~((cmd(k) && ZSO(k)) || (~cmd(k) && ZSC(k)));   % unused slots never move
    [etTravel(k), q] = ton(etTravel(k), moving(k) && ~fault(k), T_TRAVEL, Ts);
    if q, fault(k) = true; end
    if moving(k) && ~fault(k), anyMoving = true; end
end
% the gap restarts on every new move command, then counts while no valve is moving
[etGap, gapQ] = ton(etGap, ~anyMoving && ~pendingMove, T_GAP, Ts);

% ---- 5. outputs --------------------------------------------------------------------
clActive = 0;
for k = 1:NV
    if (src(k) == 5 || src(k) == 6) && cmd(k) ~= normalOpen(k), clActive = clActive + 1; end
end
ValveOut = cmd; CmdSource = src; RevertPending = pending; ClosedLoopActive = clActive;
RevertCount = revertCount; ValveFault = fault; MbReason = reason;
end

function [et, q] = ton(et, in, pt, dt)
% IEC TON (Ton.m)
if in, et = min(et + dt, pt); else, et = 0; end
q = in && et >= pt;
end
