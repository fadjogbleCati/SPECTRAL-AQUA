function log = simulate_water_day(hours, events, opts)
% SIMULATE_WATER_DAY - Run the soft-PLC against the plant offline (no gateway).
%   log = simulate_water_day(24)                       % normal day
%   log = simulate_water_day(6, {2, "injectLeak", "burst"})
%   events: cell rows {hour, cmd, value} applied to the plant (sim commands)
%   or, if cmd is a struct, sent to the PLC as a command.
%   Uses 1 s steps. Returns a struct of time series (one sample per minute).
arguments
    hours double = 24
    events cell = {}
    opts.StartHour double = 0
    opts.Plot logical = false
    opts.Seed double = 1
end
rng(opts.Seed);
plant = WaterNetworkPlant(); plc = WaterPlc();
dt = 1; N = round(hours * 3600 / dt);
nl = floor(N / 60);
log = struct('h', zeros(nl, 1), 'tank', 0, 'res', 0, 'pumps', 0, 'qPump', 0, ...
    'qDma', zeros(nl, 3), 'pDma', zeros(nl, 3), 'clPlant', 0, 'clDma', zeros(nl, 3), ...
    'dose', 0, 'valves', zeros(nl, 6), 'leak', 0, 'alarms', strings(nl, 1));
for f = ["tank" "res" "pumps" "qPump" "clPlant" "dose" "leak"], log.(f) = zeros(nl, 1); end
done = false(size(events, 1), 1);
for k = 1:N
    t = k * dt; h = opts.StartHour + t / 3600;
    for e = 1:size(events, 1)
        if ~done(e) && h >= events{e, 1}
            done(e) = true;
            if isstruct(events{e, 2}), plc.applyCommand(events{e, 2});
            else, applySim(plant, events{e, 2}, events{e, 3}); end
        end
    end
    in = plant.readInputs(); in.Hour = mod(h, 24); in.LinkAge = 0;
    plc.scan(in, dt);
    plant.step(plc.outputs(), dt, mod(h, 24));
    if mod(k, 60) == 0
        i = k / 60;
        log.h(i) = h; log.tank(i) = plant.TankLevel; log.res(i) = plant.ResLevel;
        log.pumps(i) = sum(plant.PumpRunning); log.qPump(i) = plant.PumpFlow;
        log.qDma(i, :) = plant.DmaFlow; log.pDma(i, :) = plant.DmaPressM / 10.2;
        log.clPlant(i) = plant.ClPlantMeas; log.clDma(i, :) = plant.ClDma;
        log.dose(i) = plc.Quality.DoseMgL; log.valves(i, :) = plant.ValvePos;
        log.leak(i) = plant.LeakFlow; log.alarms(i) = activeAlarms(plc);
    end
end
log.plant = plant; log.plc = plc;
if opts.Plot, plotDay(log); end
end

function applySim(p, name, v)
switch string(name)
    case "injectLeak", p.LeakMode = string(v);
    case "injectContamination", p.Contamination = logical(v);
    case "injectPumpFault", p.PumpFaultInjected(v) = true;
    case "setPowerFail", p.PowerFail = logical(v);
    case "setEStop", p.EStop = logical(v);
    case "closeDischarge", p.DischargeClosed = logical(v);
    case "injectValveStuck", p.ValveStuck(v) = true;
    case "injectPressureSensorFault", p.PressureSensorFault(v) = true;
    case "injectAnalyzerFault", p.AnalyzerFault(v) = true;
    otherwise, error("unknown sim command %s", name);
end
end

function s = activeAlarms(plc)
a = water_alarm_list(plc);
s = strjoin(a, ",");
end

function plotDay(log)
figure("Name", "Water soft-PLC day", "Color", "w");
tiledlayout(4, 1, "TileSpacing", "compact");
nexttile; plot(log.h, log.tank, log.h, log.res); ylabel("level %"); grid on
yyaxis right; stairs(log.h, log.pumps); ylabel("pumps running"); ylim([0 2.5]);
legend("tank T1", "reservoir R1", "pumps");
nexttile; plot(log.h, log.qDma, log.h, log.leak, "k:"); ylabel("flow m^3/h"); grid on
legend("DMA1", "DMA2", "DMA3", "leak S-17");
nexttile; plot(log.h, log.pDma); ylabel("pressure bar"); grid on
nexttile; plot(log.h, log.clPlant, log.h, log.clDma, log.h, log.dose, "--"); ylabel("Cl mg/L");
legend("plant", "DMA1", "DMA2", "DMA3", "dose"); xlabel("hour"); grid on
end
