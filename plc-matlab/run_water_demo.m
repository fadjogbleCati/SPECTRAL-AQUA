function run_water_demo(mode)
% RUN_WATER_DEMO - One command from the MATLAB desktop.
%   run_water_demo            % live: launches the .NET gateway + React HMI (start.bat desktop,
%                             % own windows, http://localhost:5174) and runs the soft-PLC here;
%                             % the PLC retries the gateway (127.0.0.1:5021) every 2 s
%   run_water_demo("offline") % no gateway: 24 h with a burst in segment S-17 at 02:00,
%                             % run twice - no action, and SPECTRAL Mode 5 isolating
%                             % S-17 at 02:20 (V-ISO-17 then V-ISO-18) - and plotted
% Stop the live PLC with Ctrl+C or water_plc_stop.
arguments
    mode string = "live"
end
here = fileparts(mfilename("fullpath"));
cd(here);
if mode ~= "offline"
    startBat = fullfile(fileparts(here), "start.bat");
    fprintf("Launching gateway + HMI (%s desktop)...\n", startBat);
    system(sprintf('"%s" desktop &', startBat));   % '&': own console window, MATLAB not blocked
    water_plc_main();
    return
end
burst = {2, "injectLeak", "burst"};
A = simulate_water_day(24, burst);
% Mode 5: the local HMI grants authority and the signed envelope, SPECTRAL isolates
ev = burst;
for v = ["V-ISO-17" "V-ISO-18"]
    ev(end+1, :) = {0, struct('cmd', "setAuthority", 'valve', v, 'value', "REMOTE"), []};
    ev(end+1, :) = {0, struct('cmd', "setClosedLoopAllowed", 'valve', v, 'value', true), []};
end
iso = @(v) struct('cmd', "remoteValve", 'source', "SPECTRAL", 'valve', v, 'value', false, ...
    'mode', "ClosedLoop", 'requestId', "ISO-S17");
ev(end+1, :) = {2 + 20/60, iso("V-ISO-17"), []};
ev(end+1, :) = {2 + 22/60, iso("V-ISO-18"), []};
ev(end+1, :) = {2 + 25/60, struct('cmd', "confirmRemote", 'source', "SPECTRAL", 'valve', "V-ISO-17"), []};
ev(end+1, :) = {2 + 26/60, struct('cmd', "confirmRemote", 'source', "SPECTRAL", 'valve', "V-ISO-18"), []};
B = simulate_water_day(24, ev, 'Plot', true);
fprintf("\n%-26s %12s %12s\n", "24 h, burst at 02:00", "no action", "Mode 5");
fprintf("%-26s %12.0f %12.0f\n", "water lost to burst [m3]", A.plant.LeakM3, B.plant.LeakM3);
fprintf("%-26s %12.0f %12.0f\n", "demand not served [m3]", A.plant.UnservedM3, B.plant.UnservedM3);
fprintf("%-26s %12.1f %12.1f\n", "min tank level [%]", min(A.tank), min(B.tank));
fprintf("%-26s %12s %12s\n", "alarms at 24:00", A.alarms(end), B.alarms(end));
end
