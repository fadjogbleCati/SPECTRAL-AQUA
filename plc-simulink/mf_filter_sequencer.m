function [Step, BwActive, BwCount, BwBlocked, BwReq, BwFault, Inlet, Outlet, Waste, Wash, Blower, BwPump, NoFilter] = ...
    mf_filter_sequencer(FilterEnabled, BwCmd, Reset, HL, Turb, Cw, EStop, PowerFail, Auto, Off, BlowerRun, BwPumpRun, Ts)
% MF_FILTER_SEQUENCER - Treatment works, sections 5-8 (TreatmentPlantController.m):
%   filter enable / disable, backwash requests (head loss, filtrate turbidity,
%   run time, operator), start of one backwash (permissives, dirtiest first) and
%   the 4-step sequence DRAIN -> AIR SCOUR -> WATER WASH -> RINSE, with blower /
%   wash-pump feedback supervision and abort.
%   Body of the 'SFC Backwash sequencer' MATLAB Function block in WaterPLC.slx
%   (PLC Coder turns it into a FUNCTION_BLOCK). Filter step:
%   0 SERVICE 1 DRAIN 2 AIR SCOUR 3 WATER WASH 4 RINSE 5 DISABLED 6 ABORTED
%#codegen
HL_BW = 2.0; HL_DELAY = 60; TURB_BW = 0.3; TURB_DELAY = 120; RUN_MAX = 86400;
STEP_TIME = [120 180 300 300]; CW_MIN = 35; MIN_IN_SERVICE = 2; AUX_FB = 10;

persistent step bwActive runTime bwCount manualBw bwFault etHl etTu etStep etAux
if isempty(step)
    step = zeros(1, 4); bwActive = 0; runTime = zeros(1, 4); bwCount = 0;
    manualBw = false(1, 4); bwFault = false;
    etHl = zeros(1, 4); etTu = zeros(1, 4); etStep = 0; etAux = 0;
end

% ---- commands from the HMI (applied before the scan) -------------------------
if Reset
    bwFault = false;
    for i = 1:4
        if step(i) == 6, step(i) = 0; end              % aborted filters back in service
    end
end
for i = 1:4
    if BwCmd(i), manualBw(i) = true; end              % startBackwash (accepted only in service)
end

% ---- 5. filter enable and backwash requests -----------------------------------
for i = 1:4
    if ~FilterEnabled(i) && step(i) == 0
        step(i) = 5; manualBw(i) = false;
    elseif FilterEnabled(i) && step(i) == 5
        step(i) = 0;
    end
end
svc = false(1, 4); nSvc = 0;
for i = 1:4
    svc(i) = step(i) == 0;
    if svc(i), nSvc = nSvc + 1; end
end
BwReq = false(1, 4);
for i = 1:4
    if svc(i), runTime(i) = runTime(i) + Ts; end
    [etHl(i), hlQ] = ton(etHl(i), svc(i) && HL(i) > HL_BW, HL_DELAY, Ts);
    [etTu(i), tuQ] = ton(etTu(i), svc(i) && Turb(i) > TURB_BW, TURB_DELAY, Ts);
    BwReq(i) = svc(i) && (hlQ || tuQ || runTime(i) >= RUN_MAX || manualBw(i));
end

% ---- 6. start one backwash ------------------------------------------------------
permit = bwActive == 0 && ~EStop && ~PowerFail && ~bwFault && Cw > CW_MIN ...
    && nSvc - 1 >= MIN_IN_SERVICE && ~Off;
anyWant = false; k = 0; best = -1;
for i = 1:4
    if BwReq(i) && (Auto || manualBw(i))
        anyWant = true;
        if HL(i) > best, best = HL(i); k = i; end     % dirtiest filter first
    end
end
BwBlocked = anyWant && ~permit && bwActive == 0;
if permit && anyWant
    bwActive = k; step(k) = 1; manualBw(k) = false; etStep = 0;
end

% ---- 7. backwash sequence ------------------------------------------------------
if bwActive > 0
    k = bwActive; s = step(k);
    auxBad = (s == 2 && ~BlowerRun) || (s == 3 && ~BwPumpRun);
    [etAux, fbQ] = ton(etAux, auxBad, AUX_FB, Ts);
    if fbQ || EStop || PowerFail
        bwFault = true;                                % abort: filter held out of service
        step(k) = 6; bwActive = 0; etStep = 0; etAux = 0;
    else
        [etStep, stQ] = ton(etStep, true, STEP_TIME(s), Ts);
        if stQ
            etStep = 0; etAux = 0;
            if s < 4
                step(k) = s + 1;
            else
                step(k) = 0; runTime(k) = 0; bwActive = 0; bwCount = bwCount + 1;
            end
        end
    end
else
    etAux = 0;
end

% ---- 8. write outputs ------------------------------------------------------------
Inlet = false(1, 4); Outlet = false(1, 4); Waste = false(1, 4); Wash = false(1, 4);
anyAir = false; anyWater = false; NoFilter = true;
for i = 1:4
    s = step(i);
    Inlet(i) = s == 0 || s == 4;
    Outlet(i) = s == 0 || s == 1;
    Waste(i) = s == 4;
    Wash(i) = s == 2 || s == 3;
    if s == 2, anyAir = true; end
    if s == 3, anyWater = true; end
    if s == 0, NoFilter = false; end
end
run = ~EStop && ~PowerFail && bwActive > 0;
Blower = run && anyAir;
BwPump = run && anyWater;
Step = step; BwActive = bwActive; BwCount = bwCount; BwFault = bwFault;
end

function [et, q] = ton(et, in, pt, dt)
% IEC TON (Ton.m)
if in, et = min(et + dt, pt); else, et = 0; end
q = in && et >= pt;
end
