function ok = test_water_simulink_equivalence(hours, rebuild)
% TEST_WATER_SIMULINK_EQUIVALENCE - Proves WaterPLC.slx (block diagrams) and
% the MATLAB soft-PLC classes give the SAME outputs on EVERY scan, on two
% scenarios recorded from the MATLAB classes:
%   night - record_water_scenario: closed loop with WaterNetworkPlant through a
%           scripted night (backwashes, river event, faults, burst, the whole
%           SPECTRAL Mode 4 / Mode 5 write path, ...)
%   fuzz  - record_water_fuzz: open loop, every input driven across every
%           threshold, random valid and invalid commands
% The model is sized for 8 DMAs and 24 valves; the network is an input. So the
% night also runs on a five-DMA network, and a second fuzz run loads a new
% network every hour for 24 h (mostly the 8 DMA / 24 valve maximum, also five DMAs,
% two DMAs and the default), with noise on the unused slots (water_test_topologies).
% Each is simulated through WaterPLC.slx with the recorded inputs and all
% outputs are compared scan by scan (logic exact, analog 1e-9). An output that
% never changes in either scenario is listed as not exercised.
%
%   test_water_simulink_equivalence            % 14 h night + 12 h fuzz, 1 s scans
%   test_water_simulink_equivalence(14, false) % reuse WaterPLC.slx if built at 1 s
arguments
    hours (1,1) double = 14
    rebuild (1,1) logical = true
end
here = fileparts(mfilename('fullpath'));
cd(here);
mdl = 'WaterPLC';
if rebuild || ~isfile(fullfile(here, [mdl '.slx'])), build_water_plc_model(1); end
fprintf('Recording the reference scenarios from the MATLAB classes...\n');
n = water_test_topologies();
scs = {'night', record_water_scenario(hours, 1); 'night, five DMAs', record_water_scenario(hours, 1, n.five); ...
       'fuzz', record_water_fuzz(12, 1, 1); ...
       'fuzz, network loads', record_water_fuzz(24, 1, 3, {n.max, n.five, n.max, n.min, n.max, n.default}, 1)};
load_system(mdl);
ok = true;  changed = zeros(1, size(scs{1, 2}.Y, 2));
for r = 1:size(scs, 1)
    sc = scs{r, 2};
    fprintf('\n==== %s: %d scans =====================================\n', scs{r, 1}, numel(sc.t));
    tic;
    out = sim(mdl, 'StopTime', num2str(sc.t(end)), 'LoadExternalInput', 'on', ...
        'ExternalInput', 'sc.ExternalInput', 'SaveOutput', 'on', 'SaveFormat', 'Structure', ...
        'OutputSaveName', 'yout', 'SignalLogging', 'off', 'SrcWorkspace', 'current');
    fprintf('Simulink run: %.1f s\n', toc);
    Ys = cell2mat(arrayfun(@(g) timeFirst(g.values, numel(sc.t)), out.yout.signals(:)', 'UniformOutput', false));
    assert(isequal(size(Ys), size(sc.Y)), 'output size %s vs reference %s', mat2str(size(Ys)), mat2str(size(sc.Y)));
    nbad = 0;
    for j = 1:size(sc.Y, 2)
        if sc.analog(j), bad = abs(Ys(:, j) - sc.Y(:, j)) > 1e-9;
        else,            bad = Ys(:, j) ~= sc.Y(:, j); end
        changed(j) = changed(j) + nnz(diff(sc.Y(:, j)));
        if any(bad)
            k = find(bad, 1);  nbad = nbad + 1;
            fprintf('  MISMATCH %-22s %6d scans, first t=%gs (%.3f h) ref=%g sim=%g\n', sc.yNames{j}, nnz(bad), ...
                sc.t(k), sc.t(k) / 3600, sc.Y(k, j), Ys(k, j));
        end
    end
    if nbad == 0
        fprintf('  EQUIVALENT: %d scans x %d outputs identical\n', numel(sc.t), size(sc.Y, 2));
    else
        ok = false;  fprintf('  NOT EQUIVALENT: %d outputs differ\n', nbad);
    end
end
close_system(mdl, 0);
sc = scs{1, 2};
fb = struct('T', 'FB_Treatment', 'Q', 'FB_Quality', 'S', 'FB_PumpStation', 'N', 'FB_Network');
fprintf('\n%-24s %s\n', 'function block', 'outputs exercised (changed at least once)');
for key = ["T" "Q" "S" "N"]
    m = strcmp(sc.fb, key);
    fprintf('%-24s %d / %d\n', fb.(key), nnz(changed(m) > 0), nnz(m));
end
if any(changed == 0)
    fprintf('Not exercised: %s\n', strjoin(sc.yNames(changed == 0), ', '));
end
if ok, fprintf('\nRESULT: EQUIVALENT on all scenarios\n'); else, fprintf('\nRESULT: NOT EQUIVALENT\n'); end
end

function v = timeFirst(v, n)
% logged values are [N x w] or [1 x w x N] (row vectors from MATLAB Function blocks)
v = double(v);
if size(v, 1) ~= n, v = permute(v, [ndims(v) 1:ndims(v) - 1]); end
v = reshape(v, n, []);
end
