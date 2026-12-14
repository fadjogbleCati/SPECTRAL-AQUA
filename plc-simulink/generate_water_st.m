function files = generate_water_st(Ts, target, outdir)
% GENERATE_WATER_ST - Generates IEC 61131-3 Structured Text from WaterPLC.slx
% with Simulink PLC Coder (engineering time only: the output runs on any IEC
% 61131-3 runtime, e.g. OpenPLC or a CODESYS PLC, with no MathWorks licence on site).
%
%   generate_water_st                    % Ts = 0.1 s scan, generic IEC 61131-3 ST
%   generate_water_st(0.1, 'plcopen')    % PLCopen XML (imports into OpenPLC Editor / CODESYS)
%
% Steps: rebuild WaterPLC.slx at the target scan time, copy it to
% WaterPLC_codegen.slx, wrap the four function blocks into one atomic
% subsystem PLC_Main, make each FB atomic (one FUNCTION_BLOCK per program),
% inline the parameters and call plcgeneratecode. Output: generated_st/<target>/
arguments
    Ts (1,1) double = 0.1
    target (1,:) char = 'generic'
    outdir (1,:) char = fullfile('generated_st', target)
end
here = fileparts(mfilename('fullpath'));
cd(here);
src = build_water_plc_model(Ts);
cg = 'WaterPLC_codegen';
if bdIsLoaded(cg), close_system(cg, 0); end
save_system(src, fullfile(here, [cg '.slx']));   % renames the loaded model to cg
close_system(cg, 0);
load_system(cg);

blk = find_system(cg, 'SearchDepth', 1, 'Type', 'Block');
blk = blk(~ismember(get_param(blk, 'BlockType'), {'Inport', 'Outport'}));
blk = blk(~strcmp(blk, cg));
Simulink.BlockDiagram.createSubsystem(cell2mat(get_param(blk, 'Handle')), 'Name', 'PLC_Main');
main = [cg '/PLC_Main'];
set_param(main, 'TreatAsAtomicUnit', 'on');
% name PLC_Main's ports after the I/O image (createSubsystem calls them In1, Out1, ...)
pc = get_param(main, 'PortConnectivity');
for i = 1:numel(pc)
    if ~isempty(pc(i).SrcBlock) && pc(i).SrcBlock > 0              % input port
        nm = get_param(pc(i).SrcBlock, 'Name');
        b = find_system(main, 'SearchDepth', 1, 'BlockType', 'Inport', 'Port', pc(i).Type);  set_param(b{1}, 'Name', nm);
    elseif ~isempty(pc(i).DstBlock)                                % output port
        nm = get_param(pc(i).DstBlock(1), 'Name');
        b = find_system(main, 'SearchDepth', 1, 'BlockType', 'Outport', 'Port', pc(i).Type);  set_param(b{1}, 'Name', nm);
    end
end
% one FUNCTION_BLOCK per program
for fb = {'FB_Treatment', 'FB_Quality', 'FB_PumpStation', 'FB_Network'}
    set_param([main '/' fb{1}], 'TreatAsAtomicUnit', 'on', 'RTWSystemCode', 'Reusable function', ...
        'RTWFcnNameOpts', 'Use subsystem name');
end
set_param(cg, 'DefaultParameterBehavior', 'Inlined');
cs = getActiveConfigSet(cg);
if isempty(cs.getComponent('PLC Coder'))
    attachComponent(cs, PLCCoder.ConfigComp(get_param(main, 'Handle')));
end
set_param(cg, 'PLC_TargetIDE', target, 'PLC_OutputDir', outdir);
save_system(cg);

files = plcgeneratecode(main);
close_system(cg, 0);
% port order for st_check.py
io = water_io();
j = struct('inputs', {cellfun(@(n, w) {n, w}, io.in(:,1), io.in(:,2), 'UniformOutput', false)}, ...
           'outputs', {cellfun(@(n, w) {n, w}, io.out(:,2), io.out(:,3), 'UniformOutput', false)}, ...
           'analog', {io.out([io.out{:,4}], 2)});
fid = fopen(fullfile(fileparts(files{1}), 'io.json'), 'w');  fwrite(fid, jsonencode(j));  fclose(fid);
fprintf('Generated (%s, Ts = %g s):\n', target, Ts);
fprintf('  %s\n', files{:});
end
