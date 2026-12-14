classdef WaterNetworkPlant < handle
    % WATERNETWORKPLANT - Simulated water system the PLC programs control.
    %   Replace this with real I/O (or the DAF simulator) when moving to hardware.
    %
    %   River intake (IP-1, IP-2) -> coagulation (DP-2) -> 2 clarifiers -> 4 rapid
    %   gravity filters -> clear well R1 (when the PLC output struct carries the
    %   treatment outputs; otherwise R1 is fed at a fixed ProdM3h).
    %   Clear-water reservoir R1 -> pump station (PU-1, PU-2, parallel) -> rising
    %   main -> elevated tank T1 -> trunk main -> three district metered areas.
    %   DMA3 contains segment S-17 between isolation valves V-ISO-17 and V-ISO-18,
    %   and can also be fed from DMA2 through the normally closed cross-connection
    %   V-BYP-23. Chlorine is dosed at the pump station outlet.
    %
    %   Valve order (all arrays): 1 V-DMA1, 2 V-DMA2, 3 V-DMA3, 4 V-ISO-17,
    %                             5 V-ISO-18, 6 V-BYP-23
    %   Heads in m above the reservoir datum, flows in m3/h, pressures to the
    %   PLC in bar (4-20 mA = 0..10 bar), chlorine mg/L, turbidity NTU.
    properties
        % ---- reservoir and production ---------------------------------------
        ResCapM3   double = 1500
        ResLevel   double = 60          % [%]
        ProdM3h    double = 110         % fixed works output into R1 (no treatment outputs)
        % ---- treatment works ------------------------------------------------
        IntakeQ    double = 65          % per intake pump [m3/h]
        RawTurbBase double = 6          % river turbidity [NTU]
        RawTurbEvent double = 150       % during a raw-water event (Contamination)
        TauRaw     double = 120         % [s]
        CoagOptA   double = 8           % jar-test optimum dose = A + B * raw [mg/L]
        CoagOptB   double = 0.6
        TauClar    double = 600         % clarifier response [s]
        kSludge    double = 2.2e-5      % blanket rise [% per s per (m3/h * NTU)]
        BlowRate   double = 0.2         % blanket fall while blowing down [%/s]
        BlowQ      double = 30          % blow-down flow per valve [m3/h]
        HlClean    double = 0.3         % clean-bed head loss [m]
        kHl        double = 3.1e-6      % head-loss growth [m per s per (m3/h * NTU)]
        BwQ        double = 300         % backwash pump flow from the clear well [m3/h]
        TauWash    double = 90          % [s]
        % ---- pumps: H = H0 - kP*Qp^2 per pump, parallel ----------------------
        H0         double = 60          % shut-off head [m]
        kP         double = 0.0012
        rMain      double = 0.0004      % rising main loss coefficient
        Zstatic    double = 30          % tank floor above reservoir [m]
        % ---- tank -------------------------------------------------------------
        TankCapM3   double = 1200
        TankHeightM double = 6
        TankLevel   double = 65         % [%]
        % ---- network ----------------------------------------------------------
        Zdma       double = [2 5 0]     % critical node elevation per DMA [m]
        rTrunk     double = 0.0001
        rDma       double = [0.0004 0.0004 0.0004]
        rByp       double = 0.004       % cross-connection DMA2 -> DMA3
        BaseDemand double = [50 40 60]  % at pattern factor 1 [m3/h]
        PReq       double = 10          % pressure for full demand [m]
        BgLeakC    double = [0.3 0.25 0.35]   % background leakage [m3/h per sqrt(m)]
        SegShare   double = 0.15        % share of DMA3 demand inside segment S-17
        LeakC      double = 1.6         % injected leak, ~8 m3/h at 25 m
        BurstC     double = 15          % injected burst, ~70 m3/h
        ValveTravelS double = 30        % full stroke time [s]
        % ---- quality ----------------------------------------------------------
        ClRawDemand double = 0.1        % chlorine consumed at once by clean water [mg/L]
        Kb         double = 0.02        % bulk decay in the tank [1/h]
        TravelH    double = [1 2 3]     % travel time tank -> DMA [h]
        Kw         double = 0.1         % decay in the pipes [1/h]
        TauQ       double = 1200        % DMA quality response [s]
        TauAnalyzer double = 60         % analyzer response [s]
        IntrusionM double = 12          % below this pressure a leak lets water in [m]

        % ---- operator / test inputs (simulation panel) ----------------------
        EStop     logical = false
        PowerFail logical = false
        PumpFaultInjected logical = [false false]
        DischargeClosed logical = false             % closed discharge valve: dead-head
        LeakMode string = "none"                    % "none" | "leak" | "burst" (segment S-17)
        Contamination logical = false               % raw-water event: chlorine demand + turbidity
        ValveStuck logical = false(1, 6)
        PressureSensorFault logical = false(1, 3)   % PT-DMA wire break
        AnalyzerFault logical = false(1, 4)         % 1 = plant, 2..4 = DMA1..3
        IntakeFaultInjected logical = [false false]
        CoagPumpFault logical = false
        BlowerFault logical = false
        BwPumpFault logical = false
        RawAnalyzerFault logical = false

        % ---- states ------------------------------------------------------------
        PumpRunning logical = [false false]
        PumpFlow   double = 0           % FT-PS [m3/h]
        DischargeM double = 36          % pump discharge head [m]
        ValvePos   double = [100 100 100 100 100 0]   % [%]
        DmaFlow    double = [17 13 20]  % FT-DMA [m3/h]
        DmaPressM  double = [0 0 0]
        Supplied   logical = [true true true]
        SegmentSupplied logical = true
        Demand     double = [0 0 0]     % delivered consumer demand [m3/h]
        LeakFlow   double = 0           % injected leak/burst flow [m3/h]
        PatternF   double = 1
        ClPump     double = 0.8         % chlorine leaving the pump station [mg/L]
        ClPlantMeas double = 0.8        % AIT-CL-PS state (analyzer lag)
        ClTank     double = 0.8
        TurbPlant  double = 0.2
        TurbTank   double = 0.2
        ClDma      double = [0.72 0.65 0.59]
        TurbDma    double = [0.2 0.2 0.2]
        PhDma      double = [7.4 7.4 7.4]
        Intrusion  logical = false
        % ---- treatment states -------------------------------------------------
        IntakeRunning logical = [false false]
        RawFlow    double = 0           % FT-RAW [m3/h]
        RawTurb    double = 6           % [NTU]
        RawOrg     double = 0           % share of event water in the raw water
        CoagRunning logical = false
        SettledTurb double = 0.25       % [NTU]
        SludgeLevel double = [40 45]    % sludge blanket [%]
        FilterHL   double = [0.6 1.0 1.4 1.85]   % head loss [m]
        FilterTurb double = [0.09 0.09 0.09 0.09] % filtrate [NTU]
        FilterFlow double = [0 0 0 0]   % [m3/h]
        BlowerRunning logical = false
        BwPumpRunning logical = false
        ProdFlow   double = 0           % filtered water into the clear well [m3/h]
        CwDemand   double = 0           % extra chlorine demand carried by produced water [mg/L]
        WasteM3    double = 0           % blow-down + rinse + wash water
        RawSpillM3 double = 0           % raw water with no filter to take it
        SpilledM3  double = 0
        UnservedM3 double = 0
        LeakM3     double = 0
    end

    methods
        function in = readInputs(obj)
            % sensor values as the PLC sees them (noise, ranges, faults)
            p = obj.DmaPressM / 10.2 + 0.01 * randn(1, 3);
            p(obj.PressureSensorFault) = -2.5;                  % 0 mA wire break
            q = max(0, obj.DmaFlow + 0.3 * randn(1, 3));
            cl = max(0, obj.ClDma + 0.005 * randn(1, 3));
            cl(obj.AnalyzerFault(2:4)) = -1;
            clp = max(0, obj.ClPlantMeas + 0.005 * randn);
            if obj.AnalyzerFault(1), clp = -1; end
            in = struct( ...
                'TankLevel', obj.TankLevel + 0.05 * randn, ...
                'ResLevel', obj.ResLevel, ...
                'PumpRunning', obj.PumpRunning, ...
                'PumpFlow', max(0, obj.PumpFlow + 0.5 * randn) * (obj.PumpFlow > 1), ...
                'DischargeBar', obj.DischargeM / 10.2 + 0.01 * randn, ...
                'EStop', obj.EStop, 'PowerOK', ~obj.PowerFail, ...
                'ValveOpenLS', obj.ValvePos >= 98, 'ValveClosedLS', obj.ValvePos <= 2, ...
                'DmaFlow', q, 'DmaPressBar', p, ...
                'ClPlant', clp, 'TurbPlant', obj.TurbPlant + 0.01 * randn, ...
                'ClDma', cl, 'TurbDma', obj.TurbDma + 0.01 * randn(1, 3), ...
                'PhDma', obj.PhDma + 0.01 * randn(1, 3), ...
                'IntakeRunning', obj.IntakeRunning, ...
                'RawFlow', max(0, obj.RawFlow + 0.5 * randn) * (obj.RawFlow > 1), ...
                'RawTurb', obj.RawTurb * (1 + 0.01 * randn) - (obj.RawTurb + 1) * obj.RawAnalyzerFault, ...
                'SettledTurb', max(0, obj.SettledTurb + 0.01 * randn), ...
                'SludgeLevel', obj.SludgeLevel + 0.2 * randn(1, 2), ...
                'FilterHL', obj.FilterHL + 0.005 * randn(1, 4), ...
                'FilterTurb', max(0, obj.FilterTurb + 0.003 * randn(1, 4)), ...
                'CoagRunning', obj.CoagRunning, 'BlowerRunning', obj.BlowerRunning, ...
                'BwPumpRunning', obj.BwPumpRunning);
        end

        function step(obj, out, dt, hour)
            % out: struct Pump(1x2), ValveOpen(1x6), DoseMgL ; dt [s] ; hour 0..24
            % ---- valve actuators ---------------------------------------------
            rate = 100 / obj.ValveTravelS * dt;
            tgt = 100 * double(out.ValveOpen);
            mv = ~obj.ValveStuck;
            obj.ValvePos(mv) = obj.ValvePos(mv) + max(-rate, min(rate, tgt(mv) - obj.ValvePos(mv)));
            a = obj.ValvePos / 100;

            % ---- pumps and rising main ------------------------------------------
            obj.PumpRunning = out.Pump & ~obj.PumpFaultInjected & ~obj.PowerFail & ~obj.EStop;
            n = sum(obj.PumpRunning);
            Ht = obj.Zstatic + obj.TankLevel / 100 * obj.TankHeightM;
            if n == 0
                Qp = 0; Hd = Ht;                                   % check valve holds tank head
            elseif obj.DischargeClosed
                Qp = 0; Hd = obj.H0;                               % dead-head
            elseif obj.ResLevel <= 1
                Qp = 0; Hd = 3;                                    % suction empty: cavitation
            else
                Qp = sqrt(max(obj.H0 - Ht, 0) / (obj.kP / n^2 + obj.rMain));
                Hd = Ht + obj.rMain * Qp^2;
            end
            obj.PumpFlow = Qp; obj.DischargeM = Hd;

            % ---- distribution network (fixed point, pressure-driven demand) -----
            obj.PatternF = WaterNetworkPlant.pattern(hour);
            segOpen = a(4) > 0.02 || a(5) > 0.02;                  % S-17 is fed from either end
            obj.SegmentSupplied = segOpen;
            cond = [WaterNetworkPlant.g(obj.rDma(1), a(1)), WaterNetworkPlant.g(obj.rDma(2), a(2)), ...
                    WaterNetworkPlant.g(obj.rDma(3), a(3)) + WaterNetworkPlant.g(obj.rByp, a(6))];
            supplied = cond > 0;
            rEff = zeros(1, 3); rEff(supplied) = 1 ./ cond(supplied).^2;
            switch obj.LeakMode
                case "leak",  cl = obj.LeakC;
                case "burst", cl = obj.BurstC;
                otherwise,    cl = 0;
            end
            Q = obj.DmaFlow; P = zeros(1, 3); dem = zeros(1, 3); leak = 0;
            for it = 1:6
                Htr = Ht - obj.rTrunk * sum(Q)^2;
                Qn = zeros(1, 3);
                for i = 1:3
                    if ~supplied(i) || obj.TankLevel <= 0, continue; end
                    P(i) = max(Htr - obj.Zdma(i) - rEff(i) * Q(i)^2, 0);
                    dem(i) = obj.BaseDemand(i) * obj.PatternF * min(1, sqrt(P(i) / obj.PReq));
                    if i == 3 && ~segOpen, dem(i) = dem(i) * (1 - obj.SegShare); end
                    Qn(i) = dem(i) + obj.BgLeakC(i) * sqrt(P(i));
                    if i == 3 && segOpen
                        leak = cl * sqrt(P(i)); Qn(i) = Qn(i) + leak;
                    end
                end
                Q = 0.5 * Q + 0.5 * Qn;
            end
            P(~supplied) = 0; Q(~supplied) = 0;
            if ~(supplied(3) && segOpen), leak = 0; end
            obj.DmaFlow = Q; obj.DmaPressM = P; obj.Supplied = supplied;
            obj.Demand = dem; obj.LeakFlow = leak;
            full = obj.BaseDemand * obj.PatternF;
            obj.UnservedM3 = obj.UnservedM3 + sum(max(full - dem, 0)) / 3600 * dt;
            obj.LeakM3 = obj.LeakM3 + leak / 3600 * dt;

            % ---- tank and reservoir ---------------------------------------------
            vol = obj.TankLevel / 100 * obj.TankCapM3 + (Qp - sum(Q)) / 3600 * dt;
            if vol > obj.TankCapM3
                obj.SpilledM3 = obj.SpilledM3 + vol - obj.TankCapM3; vol = obj.TankCapM3;
            end
            obj.TankLevel = max(vol, 0) / obj.TankCapM3 * 100;
            if isfield(out, 'IntakePump')
                prod = obj.stepTreatment(out, dt, hour); qbw = obj.BwQ * obj.BwPumpRunning;
                demandCl = obj.ClRawDemand + obj.CwDemand;
            else                                                   % fixed works output
                prod = obj.ProdM3h; qbw = 0;
                demandCl = obj.ClRawDemand + 0.9 * obj.Contamination;
                obj.TurbPlant = obj.TurbPlant + (0.2 + 2.3 * obj.Contamination - obj.TurbPlant) * min(1, dt / 120);
            end
            rv = obj.ResLevel / 100 * obj.ResCapM3 + (prod - Qp - qbw) / 3600 * dt;
            obj.ResLevel = min(max(rv, 0), obj.ResCapM3) / obj.ResCapM3 * 100;

            % ---- water quality ----------------------------------------------------
            if Qp > 0
                obj.ClPump = max(0, out.DoseMgL - demandCl);
            end
            obj.ClPlantMeas = obj.ClPlantMeas + (obj.ClPump - obj.ClPlantMeas) * min(1, dt / obj.TauAnalyzer);
            V = max(obj.TankLevel / 100 * obj.TankCapM3, 50);
            mix = min(1, Qp / 3600 * dt / V);
            obj.ClTank = obj.ClTank + (obj.ClPump - obj.ClTank) * mix - obj.Kb / 3600 * obj.ClTank * dt;
            obj.TurbTank = obj.TurbTank + (obj.TurbPlant - obj.TurbTank) * mix;
            obj.Intrusion = leak > 0 && P(3) < obj.IntrusionM;
            aq = min(1, dt / obj.TauQ);
            for i = 1:3
                if ~supplied(i)                                    % stagnant: decay only
                    obj.ClDma(i) = obj.ClDma(i) * (1 - obj.Kw / 3600 * dt); continue;
                end
                clT = obj.ClTank * exp(-obj.Kw * obj.TravelH(i));
                tuT = obj.TurbTank; phT = 7.4 - 0.4 * max(obj.TurbTank - 0.2, 0);
                if i == 3 && obj.Intrusion
                    clT = max(clT - 0.5, 0); tuT = tuT + 2.5; phT = phT - 0.5;
                end
                obj.ClDma(i) = obj.ClDma(i) + (clT - obj.ClDma(i)) * aq;
                obj.TurbDma(i) = obj.TurbDma(i) + (tuT - obj.TurbDma(i)) * aq;
                obj.PhDma(i) = obj.PhDma(i) + (phT - obj.PhDma(i)) * aq;
            end
        end
    end

    methods (Access = private)
        function prod = stepTreatment(obj, out, dt, hour)
            % intake -> coagulation/clarifiers -> filters; returns flow into R1 [m3/h]
            ok = ~obj.PowerFail && ~obj.EStop;
            tgt = obj.RawTurbBase * (1 + 0.15 * sin(2 * pi * (hour - 9) / 24)) ...
                + (obj.RawTurbEvent - obj.RawTurbBase) * obj.Contamination;
            a = min(1, dt / obj.TauRaw);
            obj.RawTurb = obj.RawTurb + (tgt - obj.RawTurb) * a;
            obj.RawOrg = obj.RawOrg + (double(obj.Contamination) - obj.RawOrg) * a;
            obj.IntakeRunning = logical(out.IntakePump) & ~obj.IntakeFaultInjected & ok;
            qraw = obj.IntakeQ * sum(obj.IntakeRunning); obj.RawFlow = qraw;
            % coagulation + clarifiers (two equal units in parallel)
            obj.CoagRunning = out.CoagDoseMgL > 0 && ~obj.CoagPumpFault && ok;
            dose = out.CoagDoseMgL * obj.CoagRunning;
            r = min(dose / (obj.CoagOptA + obj.CoagOptB * obj.RawTurb), 1);
            frac = 0.04 + 0.96 * (1 - r)^2;                       % share of turbidity not settled
            carry = 0.4 * mean(max(obj.SludgeLevel - 85, 0));     % blanket carry-over
            if qraw > 0
                obj.SettledTurb = obj.SettledTurb + (obj.RawTurb * frac + carry - obj.SettledTurb) ...
                    * min(1, dt / obj.TauClar);
            end
            blow = logical(out.BlowDown) & ok;
            ld = qraw / 2 * max(obj.RawTurb - obj.SettledTurb, 0);
            obj.SludgeLevel = min(max(obj.SludgeLevel + (obj.kSludge * ld - obj.BlowRate * blow) * dt, 0), 100);
            qblow = min(obj.BlowQ * sum(blow), qraw);
            qcl = qraw - qblow;
            % filters
            inl = logical(out.FilterInlet); outl = logical(out.FilterOutlet);
            wst = logical(out.FilterWaste); wsh = logical(out.FilterWash);
            path = inl & (outl | wst);
            qf = zeros(1, 4);
            if any(path), qf(path) = qcl / sum(path);
            else, obj.RawSpillM3 = obj.RawSpillM3 + qcl / 3600 * dt; end
            obj.FilterFlow = qf;
            obj.FilterHL = obj.FilterHL + obj.kHl * qf * obj.SettledTurb * dt;
            obj.BlowerRunning = logical(out.AirBlower) && ~obj.BlowerFault && ok;
            obj.BwPumpRunning = logical(out.BwPump) && ~obj.BwPumpFault && ok;
            if obj.BwPumpRunning
                obj.FilterHL(wsh) = obj.FilterHL(wsh) + (obj.HlClean - obj.FilterHL(wsh)) * min(1, dt / obj.TauWash);
            end
            ft = 0.08 + 0.05 * obj.SettledTurb + 3 * max(obj.FilterHL - 2.4, 0);   % breakthrough
            obj.FilterTurb(path) = obj.FilterTurb(path) + (ft(path) - obj.FilterTurb(path)) * min(1, dt / 60);
            pm = path & outl;
            prod = sum(qf(pm));
            obj.WasteM3 = obj.WasteM3 + (sum(qf(path & ~outl)) + qblow + obj.BwQ * obj.BwPumpRunning) / 3600 * dt;
            obj.ProdFlow = prod;
            if prod > 0
                tf = sum(qf(pm) .* obj.FilterTurb(pm)) / prod;
                obj.TurbPlant = obj.TurbPlant + (tf - obj.TurbPlant) * min(1, dt / 60);
                Vcw = max(obj.ResLevel / 100 * obj.ResCapM3, 50);
                obj.CwDemand = obj.CwDemand + (0.9 * obj.RawOrg - obj.CwDemand) * min(1, prod / 3600 * dt / Vcw);
            end
        end
    end

    methods (Static)
        function f = pattern(h)
            % diurnal demand factor: night ~0.3, morning peak ~1.5, evening ~1.1
            gw = @(c, w) exp(-(mod(h - c + 12, 24) - 12).^2 / w^2);
            f = 0.3 + 1.2 * gw(7.5, 1.8) + 0.8 * gw(19, 2.2) + 0.35 * gw(13, 3);
        end
        function c = g(r, a)
            % conductance of a valve-controlled path (0 when closed)
            if a <= 0.02, c = 0; else, c = a / sqrt(r); end
        end
    end
end
