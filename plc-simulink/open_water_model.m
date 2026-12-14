function open_water_model()
% OPEN_WATER_MODEL - Opens the water PLC block diagrams ready to run.
%   Builds WaterPLC.slx at a 1 s scan if it is missing or was last built at
%   another scan time (generate_water_st leaves it at 100 ms), records the 14 h
%   scripted night from the MATLAB soft-PLC (only its inputs are used), loads
%   it as the model's external input and opens the model.
%   Then press Run, open Data Inspector to plot any PLC output, and
%   double-click FB_Treatment / FB_Quality / FB_PumpStation / FB_Network and
%   any section inside to drill in.
here = fileparts(mfilename('fullpath'));
cd(here);
addpath(fullfile(fileparts(here), 'plc-matlab'));
mdl = 'WaterPLC';
fresh = isfile(fullfile(here, [mdl '.slx']));
if fresh
    load_system(mdl);
    fresh = str2double(get_param(mdl, 'FixedStep')) == 1;
    if ~fresh, close_system(mdl, 0); end
end
if ~fresh, build_water_plc_model(1); end
sc = record_water_scenario(14, 1);
assignin('base', 'waterScenario', sc.ExternalInput);
load_system(mdl);
set_param(mdl, 'LoadExternalInput', 'on', 'ExternalInput', 'waterScenario', ...
    'StopTime', num2str(sc.t(end)));
open_system(mdl);
fprintf(['%s is open with the 14 h scripted night (backwashes, river event, faults, burst,\n' ...
    'SPECTRAL Mode 4 / Mode 5 writes, revert, rollback, link loss, E-stop).\n' ...
    'Press Run (~30 s), then Data Inspector to plot the outputs.\n' ...
    'Double-click a block to drill in. Rebuild after editing the logic: build_water_plc_model(1)\n'], mdl);
end
