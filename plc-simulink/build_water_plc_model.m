function mdl = build_water_plc_model(Ts)
% BUILD_WATER_PLC_MODEL - Generates WaterPLC.slx: the four water soft-PLC
% programs (plc-matlab/*Controller.m, run by WaterPlc.m) as Simulink block
% diagrams, one function block per program, in scan order:
%   FB_Treatment   -> TreatmentPlantController.m (intake, coagulation,
%                     clarifier blow-down, filters + backwash sequencer)
%   FB_Quality     -> QualityController.m (chlorine dosing PI, QualityOK)
%   FB_PumpStation -> PumpStationController.m (uses QualityOK, same scan)
%   FB_Network     -> NetworkController.m (DMA supervision, valve mailbox
%                     with the SPECTRAL Mode 4 / Mode 5 write path)
%
% Drawn with PLC-style blocks, like the irrigation model: CMP / REL
% comparators, AND / OR / NOT, TON timers, SR latches, HYST two-point
% switches, Unit Delay (= value of the previous scan), Goto/From tags.
% Duty/standby pump logic is one reusable block (intake and pump station).
% Two indexed state machines are MATLAB Function blocks (PLC Coder turns
% them into ST too): the filter backwash sequencer (mf_filter_sequencer.m)
% and the valve command mailbox (mf_valve_mailbox.m).
%
% One Simulink step = one PLC scan (fixed-step discrete, step size Ts).
% HMI commands are inputs: held configuration values and one-scan pulses
% (see water_io.m). Proven scan-by-scan against the MATLAB classes by
% test_water_simulink_equivalence.m - rebuild after changing the .m logic.
%
%   build_water_plc_model        % Ts = 0.1 s (live scan time)
%   build_water_plc_model(1)     % 1 s steps (equivalence test)
arguments
    Ts (1,1) double = 0.1
end
mdl = 'WaterPLC';
assignin('base', 'BUILD_T0', tic);
here = fileparts(mfilename('fullpath'));
if bdIsLoaded(mdl), close_system(mdl, 0); end
f = fullfile(here, [mdl '.slx']);
if isfile(f), delete(f); end

new_system(mdl);
set_param(mdl, 'Solver', 'FixedStepDiscrete', 'FixedStep', 'Ts', 'StopTime', '3600', ...
    'SaveOutput', 'on', 'SaveFormat', 'Dataset', 'SignalLogging', 'on');
assignin(get_param(mdl, 'ModelWorkspace'), 'Ts', Ts);

io = water_io();
fbs = {'T', 'FB_Treatment', @buildTreatment; 'Q', 'FB_Quality', @buildQuality; ...
       'S', 'FB_PumpStation', @buildStation; 'N', 'FB_Network', @buildNetwork};
% ---------------------------------------------------------------- root inports
for i = 1:size(io.in, 1)
    y = 40 + (i - 1) * 34;
    A(mdl, io.in{i,1}, 'simulink/Sources/In1', 'PortDimensions', num2str(io.in{i,2}), ...
        'SampleTime', 'Ts', 'OutDataTypeStr', 'double', 'Position', [40 y 70 y + 14]);
    add_block('simulink/Signal Routing/Goto', [mdl '/Goto in ' io.in{i,1}], 'GotoTag', ['in_' io.in{i,1}], ...
        'ShowName', 'off', 'Position', [110 y - 3 110 + tagW(io.in{i,1}) + 20 y + 17]);
    W(mdl, [io.in{i,1} '/1'], ['Goto in ' io.in{i,1} '/1']);
end
% ---------------------------------------------------------------- function blocks
yFb = 40;  yOut = 40;
for r = 1:size(fbs, 1)
    key = fbs{r,1};  fb = [mdl '/' fbs{r,2}];
    ins = io.in(cellfun(@(c) any(strcmp(c, key)), io.in(:,3)), :);
    outs = io.out(strcmp(io.out(:,1), key), :);
    extra = {};
    if key == 'S', extra = {'QualityOK'}; end
    setappdata(0, 'plcPrefix', [key '_']);
    SUB(fb);
    names = [ins(:,1); extra(:)];
    for i = 1:numel(names)
        y = 40 + (i - 1) * 40;
        A(fb, names{i}, 'simulink/Sources/In1', 'Position', [30 y 60 y + 14]);
        G(fb, names{i}, [names{i} '/1'], [100 y - 3 100 + tagW(names{i}) y + 17]);
    end
    tags = fbs{r,3}(fb);                       % draws the sections, returns out name -> tag
    for i = 1:size(outs, 1)
        y = 40 + (i - 1) * 40;
        o = F(fb, tags.(outs{i,2}));
        set_param([fb '/From ' tags.(outs{i,2})], 'Position', [1300 y - 3 1300 + tagW(tags.(outs{i,2})) y + 17]);
        A(fb, outs{i,2}, 'simulink/Sinks/Out1', 'Position', [1500 y 1530 y + 14]);
        W(fb, o, [outs{i,2} '/1']);
    end
    nIn = numel(names);  nOut = size(outs, 1);
    h = 30 * max(nIn, nOut) + 20;
    set_param(fb, 'Position', [520 yFb 820 yFb + h]);
    for i = 1:size(ins, 1)
        nm = ['From in ' ins{i,1} ' ' key];
        add_block('simulink/Signal Routing/From', [mdl '/' nm], 'GotoTag', ['in_' ins{i,1}], 'ShowName', 'off');
        ph = get_param(fb, 'PortHandles');  p = get_param(ph.Inport(i), 'Position');
        set_param([mdl '/' nm], 'Position', [500 - tagW(ins{i,1}) - 40 p(2) - 9 480 p(2) + 9]);
        W(mdl, [nm '/1'], sprintf('%s/%d', fbs{r,2}, i));
    end
    ph = get_param(fb, 'PortHandles');
    for i = 1:nOut
        p = get_param(ph.Outport(i), 'Position');
        A(mdl, outs{i,2}, 'simulink/Sinks/Out1', 'Position', [900 p(2) - 7 930 p(2) + 7]);
        W(mdl, sprintf('%s/%d', fbs{r,2}, i), [outs{i,2} '/1']);
        set_param(ph.Outport(i), 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', outs{i,2});
    end
    yFb = yFb + h + 60;
    note(fb, fbNote(key));
end
% QualityOK: FB_Quality -> FB_PumpStation, same scan (quality runs first)
qo = find(strcmp(io.out(strcmp(io.out(:,1), 'Q'), 2), 'QualityOK'));
ph = get_param([mdl '/FB_PumpStation'], 'PortHandles');
W(mdl, sprintf('FB_Quality/%d', qo), sprintf('FB_PumpStation/%d', numel(ph.Inport)));
% root outports must be in io.out order (the equivalence test reads them that way)
for i = 1:size(io.out, 1), set_param([mdl '/' io.out{i,2}], 'Port', num2str(i)); end
note(mdl, sprintf(['Water network soft-PLC as block diagrams (generated by build_water_plc_model.m).\n' ...
    'One step = one PLC scan (Ts). Scan order: FB_Treatment, FB_Quality -> FB_PumpStation (QualityOK), FB_Network.\n' ...
    'Double-click a function block, then a section, to drill down. Same logic as plc-matlab/*Controller.m,\n' ...
    'proven scan-by-scan by test_water_simulink_equivalence.m']));
rmappdata(0, 'plcPrefix');
save_system(mdl, f);
fprintf('Built %s (Ts = %g s) in %.0f s\n', f, Ts, toc(evalin('base', 'BUILD_T0')));
end

function t = fbNote(key)
switch key
    case 'T', t = sprintf(['FB_Treatment = TreatmentPlantController.m (scan). S1 raw water / demand, S2 intake duty/standby,\n' ...
            'S3 coagulation, S4 clarifier blow-down, S5 filters (SFC backwash sequencer). Double-click a section.']);
    case 'Q', t = sprintf(['FB_Quality = QualityController.m (scan). S1 analyzers + flow proving, S2 dosing PI with feed-forward,\n' ...
            'S3 QualityOK permit (filtered water turbidity), S4 DMA quality alarms.']);
    case 'S', t = sprintf(['FB_PumpStation = PumpStationController.m (scan). S1 tank / clear-well bands and protections,\n' ...
            'S2 dead-head, S3 duty/standby pumps (same block as the intake). QualityOK comes from FB_Quality this scan.']);
    otherwise, t = sprintf(['FB_Network = NetworkController.m (scan). S1 SPECTRAL link, S2 DMA supervision (low pressure,\n' ...
            'burst against a flow baseline, minimum night flow), S3 valve command mailbox (Mode 4 / Mode 5 write path).\n' ...
            'Sized for 8 DMA and 24 valve slots; the loaded network comes in as DmaEn, ValveEn, NormalOpen, DmaInlet.']);
end
end

% =========================================================================
%  FB_Treatment  (TreatmentPlantController.m :: scan)
% =========================================================================
function tags = buildTreatment(fb)
% ---- S1 raw water and clear-well demand ------------------------------------------
s = [fb '/S1 Raw water and demand'];  SUB(s);
G(s, 'EStopB', CMP(s, 'E-stop', '~=', '0', F(s, 'EStop')));
G(s, 'PowerFail', LOGIC(s, 'NOT mains OK', 'NOT', {F(s, 'PowerOK')}));
G(s, 'AUTO', CMP(s, 'Mode = AUTO', '==', '1', F(s, 'TMode')));
G(s, 'MANUAL', CMP(s, 'Mode = MANUAL', '==', '2', F(s, 'TMode')));
G(s, 'OFF', CMP(s, 'Mode = OFF', '==', '0', F(s, 'TMode')));
inr = LOGIC(s, 'AND in range', 'AND', {CMP(s, 'NTU >= 0', '>=', '0', F(s, 'RawTurb')), ...
    CMP(s, 'NTU <= 1000', '<=', '1000', F(s, 'RawTurb'))});
[q, ~] = SRL(s, 'SR raw analyzer', LOGIC(s, 'NOT in range', 'NOT', {inr}), F(s, 'Reset'));
G(s, 'RawAnalyzer', q);
G(s, 'RawOk', LOGIC(s, 'NOT analyzer fault', 'NOT', {q}));
CONST(s, 'false', '0');  CONST(s, 'PT 120 s', '120');  CONST(s, 'PT 300 s', '300');
[hi, ~] = TON(s, 'TON river high 120 s', LOGIC(s, 'AND raw > 100 NTU', 'AND', {F(s, 'RawOk'), ...
    CMP(s, 'raw > 100 NTU', '>', '100', F(s, 'RawTurb'))}), 'PT 120 s/1', 'false/1');
[lo, ~] = TON(s, 'TON river clear 300 s', LOGIC(s, 'OR raw < 70 or fault', 'OR', {LOGIC(s, 'NOT raw ok', 'NOT', {F(s, 'RawOk')}), ...
    CMP(s, 'raw < 70 NTU', '<', '70', F(s, 'RawTurb'))}), 'PT 300 s/1', 'false/1');
[q, ~] = SRL(s, 'SR river event', hi, lo);
G(s, 'RawHigh', q);
G(s, 'Demand', HYSTV(s, 'HYST lead demand', F(s, 'ResLevel'), '<', F(s, 'CwStart'), '>=', F(s, 'CwStop')));
G(s, 'Assist', HYST(s, 'HYST assist demand', F(s, 'ResLevel'), '<', '55', '>=', '75', '0', ''));
sp = UD(s, 'z^-1 filter step', '0', F(s, 'Step'));
svc = LOGIC(s, 'OR in service', 'OR', {CMP(s, 'step = 0', '==', '0', sp), ...
    LOGIC(s, 'AND aborted + reset', 'AND', {CMP(s, 'step = 6', '==', '6', sp), F(s, 'Reset')})});
A(s, 'SUM in service', 'simulink/Math Operations/Sum of Elements');  W(s, D(s, 'BOOL_TO_REAL svc', svc), 'SUM in service/1');
G(s, 'NoSvc', CMP(s, 'none in service', '==', '0', 'SUM in service/1'));
finish(s, sprintf(['S1 Raw water and demand: analyzer plausibility (latched), river event (> 100 NTU for 120 s stops\n' ...
    'the intake, < 70 NTU for 300 s resumes), clear-well demand hysteresis, filters in service (last scan)']));

% ---- S2 intake pumps ---------------------------------------------------------------
s = [fb '/S2 Intake duty-standby'];  SUB(s);
inh = LOGIC(s, 'OR inhibit', 'OR', {F(s, 'EStopB'), F(s, 'OFF'), F(s, 'PowerFail'), F(s, 'RawHigh'), F(s, 'NoSvc')});
CONST(s, 'no trip', '0');
[p, fl, du] = DUTY(s, 'DUTY intake IP-1, IP-2', struct('stagger', 15, 'fb', 5, 'run', 300, 'off', 120), ...
    {F(s, 'Demand'), F(s, 'Assist'), F(s, 'IntakeEnabled'), F(s, 'ManualIntake'), F(s, 'IntakeRunning'), ...
     F(s, 'AUTO'), F(s, 'MANUAL'), inh, F(s, 'IntakeDutyCmd'), F(s, 'Reset'), 'no trip/1'});
G(s, 'Intake', p);  G(s, 'IntakeFault', fl);  G(s, 'Duty', du);
finish(s, 'S2 Intake: inhibit (E-stop, OFF, mains, river event, no filter) -> duty/standby block (rotation, failover, stagger, min run/off, feedback)');

% ---- S3 coagulation ------------------------------------------------------------------
s = [fb '/S3 Coagulation'];  SUB(s);
CONST(s, 'false', '0');  CONST(s, 'PT 10 s', '10');  CONST(s, 'PT 300 s', '300');
[fp, ~] = TON(s, 'TON flow proving', CMP(s, 'raw flow > 10', '>', '10', F(s, 'RawFlow')), 'PT 10 s/1', 'false/1');
G(s, 'FlowProven', fp);
CONST(s, 'A 10 mg per L', '10');
jar = SUMB(s, 'jar test A + B x NTU', '++', {'A 10 mg per L/1', GAIN(s, 'B 0.5', '0.5', F(s, 'RawTurb'))});
CONST(s, 'max 60', '60');
jar = MINMAX(s, 'MIN max dose', 'min', {jar, 'max 60/1'});
hp = UD(s, 'z^-1 held dose', '13', '');
hold = SWITCH(s, 'AUTO and analyzer ok?', jar, LOGIC(s, 'AND auto ok', 'AND', {F(s, 'AUTO'), F(s, 'RawOk')}), hp);
W(s, hold, 'z^-1 held dose/1');
CONST(s, '0 dose', '0');
d = SWITCH(s, 'AUTO?', hold, F(s, 'AUTO'), SWITCH(s, 'MANUAL?', F(s, 'ManualCoagDose'), F(s, 'MANUAL'), '0 dose/1'));
d = SWITCH(s, 'flow proven, no E-stop?', d, LOGIC(s, 'AND dose permit', 'AND', {fp, LOGIC(s, 'NOT E-stop', 'NOT', {F(s, 'EStopB')})}), '0 dose/1');
d = MINMAX(s, 'MIN 60', 'min', {MINMAX(s, 'MAX 0', 'max', {d, '0 dose/1'}), 'max 60/1'});
G(s, 'CoagDose', d);
[cq, ~] = TON(s, 'TON coag feedback 10 s', LOGIC(s, 'AND dosing no FB', 'AND', {CMP(s, 'dose > 0', '>', '0', d), ...
    LOGIC(s, 'NOT running', 'NOT', {F(s, 'CoagRunning')})}), 'PT 10 s/1', F(s, 'Reset'));
[q, ~] = SRL(s, 'SR coag pump fault', cq, F(s, 'Reset'));
G(s, 'CoagFault', q);
[tq, ~] = TON(s, 'TON settled high 300 s', CMP(s, 'settled > 3 NTU', '>', '3', F(s, 'SettledTurb')), 'PT 300 s/1', 'false/1');
[q, ~] = SRL(s, 'SR settled high', tq, CMP(s, 'settled < 2.1', '<', '0.7*3', F(s, 'SettledTurb')));
G(s, 'SettledHigh', q);
finish(s, sprintf(['S3 Coagulation: flow-paced jar-test dose (10 + 0.5 x NTU, max 60), held on analyzer fault,\n' ...
    'only on proven flow; dosing pump feedback (latched); settled turbidity alarm']));

% ---- S4 clarifier blow-down ---------------------------------------------------------
s = [fb '/S4 Clarifier blow-down'];  SUB(s);
CONST(s, 'false', '0');  CONST(s, 'PT 900 s', '900');  CONST(s, 'PT 60 s', '60');
cqp = UD(s, 'z^-1 cycle Q', '0', '');
[pulse, ~] = TON(s, 'TON blow-down cycle 900 s', LOGIC(s, 'NOT Q (free running)', 'NOT', {cqp}), 'PT 900 s/1', 'false/1');
W(s, pulse, 'z^-1 cycle Q/1');
trig = LOGIC(s, 'AND pulse not OFF', 'AND', {pulse, LOGIC(s, 'NOT OFF', 'NOT', {F(s, 'OFF')})});
np = UD(s, 'z^-1 next clarifier', '1', '');
n1 = CMP(s, 'next = CL-1', '==', '1', np);
oh = CAT(s, 'one-hot next', {n1, LOGIC(s, 'NOT CL-1', 'NOT', {n1})});
setm = LOGIC(s, 'AND set mask', 'AND', {trig, oh});
bap = UD(s, 'z^-1 blow active', '0', '');
CONST(s, 'three', '3');
W(s, SWITCH(s, 'alternate', SUMB(s, '3 - next', '+-', {'three/1', np}), trig, np), 'z^-1 next clarifier/1');
ba1 = SWITCH(s, 'start blow-down?', CMP(s, 'blanket >= 20 %', '>=', '20', F(s, 'SludgeLevel')), setm, bap);
[bq, ~] = TON(s, 'TON blow-down 60 s [2]', ba1, 'PT 60 s/1', 'false/1');
ba = LOGIC(s, 'AND not done', 'AND', {ba1, LOGIC(s, 'NOT done', 'NOT', {bq})});
W(s, ba, 'z^-1 blow active/1');
ex = HYST(s, 'HYST extra blow-down', F(s, 'SludgeLevel'), '>', '70', '<', '50', '0', '');
[tq, ~] = TON(s, 'TON blanket high 60 s', CMP(s, 'blanket > 85 %', '>', '85', F(s, 'SludgeLevel')), 'PT 60 s/1', 'false/1');
[q, ~] = SRL(s, 'SR blanket high', tq, CMP(s, 'blanket < 70 %', '<', '70', F(s, 'SludgeLevel')));
G(s, 'SludgeHigh', q);
G(s, 'BlowDown', LOGIC(s, 'AND blow-down valves', 'AND', {LOGIC(s, 'OR timed or extra', 'OR', {ba, ex}), ...
    LOGIC(s, 'NOT E-stop', 'NOT', {F(s, 'EStopB')}), LOGIC(s, 'NOT mains fail', 'NOT', {F(s, 'PowerFail')}), ...
    LOGIC(s, 'NOT OFF 2', 'NOT', {F(s, 'OFF')})}));
finish(s, sprintf(['S4 Clarifier blow-down (vectors = CL-1, CL-2): one timed blow-down every 900 s, alternating,\n' ...
    'skipped below 20 %%; extra blow-down 70 -> 50 %%; blanket high-high alarm']));

% ---- S5 filters --------------------------------------------------------------------
s = [fb '/S5 Filters'];  SUB(s);
CONST(s, 'false', '0');  CONST(s, 'PT 60 s', '60');
[tq, ~] = TON(s, 'TON head loss high 60 s [4]', CMP(s, 'HL > 2.5 m', '>', '2.5', F(s, 'FilterHL')), 'PT 60 s/1', 'false/1');
[q, ~] = SRL(s, 'SR head loss alarm', tq, CMP(s, 'HL < 2.0 m', '<', '2.0', F(s, 'FilterHL')));
G(s, 'FilterHLAlarm', q);
CONST(s, 'Ts', 'Ts');
seq = MFB(s, 'SFC Backwash sequencer', 'mf_filter_sequencer.m', ...
    {F(s, 'FilterEnabled'), F(s, 'BwCmd'), F(s, 'Reset'), F(s, 'FilterHL'), F(s, 'FilterTurb'), F(s, 'ResLevel'), ...
     F(s, 'EStopB'), F(s, 'PowerFail'), F(s, 'AUTO'), F(s, 'OFF'), F(s, 'BlowerRunning'), F(s, 'BwPumpRunning'), 'Ts/1'});
names = {'Step','BwActive','BwCount','BwBlocked','BwReq','BwFault','Inlet','Outlet','Waste','Wash','Blower','BwPumpCmd','NoFilter'};
for i = 1:numel(names), G(s, names{i}, seq{i}); end
finish(s, sprintf(['S5 Filters: head-loss alarm; SFC backwash sequencer (MATLAB Function -> ST FUNCTION_BLOCK):\n' ...
    'requests, permissives, dirtiest first, DRAIN -> AIR SCOUR -> WATER WASH -> RINSE, feedback supervision, abort']));

layout(fb, {'S1 Raw water and demand', 'S2 Intake duty-standby', 'S3 Coagulation', 'S4 Clarifier blow-down', 'S5 Filters'});
tags = struct('Intake', 'Intake', 'CoagDose', 'CoagDose', 'BlowDown', 'BlowDown', 'FilterInlet', 'Inlet', ...
    'FilterOutlet', 'Outlet', 'FilterWaste', 'Waste', 'FilterWash', 'Wash', 'AirBlower', 'Blower', 'BwPump', 'BwPumpCmd', ...
    'IntakeDuty', 'Duty', 'FilterStep', 'Step', 'BwActive', 'BwActive', 'BwCount', 'BwCount', 'BwBlocked', 'BwBlocked', ...
    'CoagFlowProven', 'FlowProven', 'AlarmIntakeFault', 'IntakeFault', 'AlarmRawHigh', 'RawHigh', ...
    'AlarmRawAnalyzer', 'RawAnalyzer', 'AlarmCoagFault', 'CoagFault', 'AlarmSettledHigh', 'SettledHigh', ...
    'AlarmSludgeHigh', 'SludgeHigh', 'AlarmFilterHL', 'FilterHLAlarm', 'AlarmBackwashFault', 'BwFault', 'AlarmNoFilter', 'NoFilter');
end

% =========================================================================
%  FB_Quality  (QualityController.m :: scan)
% =========================================================================
function tags = buildQuality(fb)
s = [fb '/S1 Analyzers and flow'];  SUB(s);
G(s, 'EStopB', CMP(s, 'E-stop', '~=', '0', F(s, 'EStop')));
G(s, 'AUTO', CMP(s, 'Mode = AUTO', '==', '1', F(s, 'QMode')));
G(s, 'MANUAL', CMP(s, 'Mode = MANUAL', '==', '2', F(s, 'QMode')));
pin = LOGIC(s, 'AND plant 0..5', 'AND', {CMP(s, 'plant Cl >= 0', '>=', '0', F(s, 'ClPlant')), CMP(s, 'plant Cl <= 5', '<=', '5', F(s, 'ClPlant'))});
[q1, ~] = SRL(s, 'SR plant analyzer', LOGIC(s, 'NOT plant ok', 'NOT', {pin}), F(s, 'Reset'));
G(s, 'DmaEnB', CMP(s, 'DMA slot in use', '~=', '0', F(s, 'DmaEn')));
G(s, 'NetLoadB', CMP(s, 'loadNetwork', '~=', '0', F(s, 'NetLoad')));
din = LOGIC(s, 'AND DMA 0..5', 'AND', {CMP(s, 'DMA Cl >= 0', '>=', '0', F(s, 'ClDma')), CMP(s, 'DMA Cl <= 5', '<=', '5', F(s, 'ClDma'))});
[q2, ~] = SRL(s, 'SR DMA analyzers [8]', LOGIC(s, 'AND DMA not ok', 'AND', {F(s, 'DmaEnB'), LOGIC(s, 'NOT DMA ok', 'NOT', {din})}), ...
    LOGIC(s, 'OR reset or new network', 'OR', {F(s, 'Reset'), F(s, 'NetLoadB')}));
G(s, 'AnPlant', q1);  G(s, 'AnDma', q2);
G(s, 'Analyzer', CAT(s, 'analyzers [1 + 8]', {q1, q2}));
CONST(s, 'false', '0');  CONST(s, 'PT 10 s', '10');
[fp, ~] = TON(s, 'TON flow proving', CMP(s, 'flow > 5', '>', '5', F(s, 'PumpFlow')), 'PT 10 s/1', 'false/1');
G(s, 'FlowProven', fp);
finish(s, 'S1 Analyzers (plausibility 0..5 mg/L, latched) and flow proving (no dosing into a dead pipe)');

s = [fb '/S2 Dosing PI'];  SUB(s);
hold = LOGIC(s, 'OR hold', 'OR', {F(s, 'AnPlant'), LOGIC(s, 'NOT proven', 'NOT', {F(s, 'FlowProven')}), LOGIC(s, 'NOT AUTO', 'NOT', {F(s, 'AUTO')})});
err = SUMB(s, 'error SP - PV', '+-', {F(s, 'ClSet'), F(s, 'ClPlant')});
ip = UD(s, 'z^-1 integral', '0', '');
CONST(s, '-1', '-1');  CONST(s, '+1', '1');
clamp = @(nm, x) MINMAX(s, ['MIN ' nm], 'min', {MINMAX(s, ['MAX ' nm], 'max', {x, '-1/1'}), '+1/1'});
in1 = clamp('integral', SUMB(s, 'I + Kp div Ti e dt', '++', {ip, GAIN(s, 'x Ts', 'Ts', GAIN(s, 'Kp div Ti', '0.6/300', err))}));
tn = clamp('trim', SUMB(s, 'Kp e + I', '++', {GAIN(s, 'Kp', '0.6', err), in1}));
W(s, SWITCH(s, 'hold integral?', ip, hold, in1), 'z^-1 integral/1');
tp = UD(s, 'z^-1 trim', '0', '');
tr = SWITCH(s, 'hold trim?', tp, hold, tn);
W(s, tr, 'z^-1 trim/1');
G(s, 'Trim', tr);
CONST(s, 'FF 0.9', '0.9');  CONST(s, '0 dose', '0');  CONST(s, 'max 3', '3');
d = SWITCH(s, 'AUTO?', SUMB(s, 'FF + trim', '++', {'FF 0.9/1', tr}), F(s, 'AUTO'), ...
    SWITCH(s, 'MANUAL?', F(s, 'ManualDose'), F(s, 'MANUAL'), '0 dose/1'));
CONST(s, 'PT 60 s', '60');
[oq, ~] = TON(s, 'TON overdose 60 s', LOGIC(s, 'AND Cl > 2.5 valid', 'AND', {LOGIC(s, 'NOT analyzer', 'NOT', {F(s, 'AnPlant')}), ...
    CMP(s, 'Cl > 2.5', '>', '2.5', F(s, 'ClPlant'))}), 'PT 60 s/1', F(s, 'Reset'));
[od, ~] = SRL(s, 'SR overdose', oq, F(s, 'Reset'));
G(s, 'Overdose', od);
d = SWITCH(s, 'permit?', d, LOGIC(s, 'AND dose permit', 'AND', {F(s, 'FlowProven'), LOGIC(s, 'NOT overdose', 'NOT', {od}), ...
    LOGIC(s, 'NOT E-stop', 'NOT', {F(s, 'EStopB')})}), '0 dose/1');
G(s, 'Dose', MINMAX(s, 'MIN 3', 'min', {MINMAX(s, 'MAX 0', 'max', {d, '0 dose/1'}), 'max 3/1'}));
finish(s, sprintf(['S2 Dosing: feed-forward 0.9 mg/L + PI trim (Kp 0.6, Ti 300 s, anti-windup +-1) on the plant residual;\n' ...
    'hold on analyzer fault / no flow / not AUTO; overdose trip > 2.5 mg/L for 60 s (latched)']));

s = [fb '/S3 QualityOK permit'];  SUB(s);
CONST(s, 'false', '0');  CONST(s, 'PT 60 s', '60');  CONST(s, 'PT 120 s', '120');
[tq, ~] = TON(s, 'TON turbidity > 1 NTU 60 s', CMP(s, 'turb > 1', '>', '1.0', F(s, 'TurbPlant')), 'PT 60 s/1', 'false/1');
[cq, ~] = TON(s, 'TON turbidity < 0.7 120 s', CMP(s, 'turb < 0.7', '<', '0.7*1.0', F(s, 'TurbPlant')), 'PT 120 s/1', 'false/1');
ap = UD(s, 'z^-1 turbidity alarm', '0', '');
a = LOGIC(s, 'AND not cleared', 'AND', {LOGIC(s, 'NOT clear', 'NOT', {cq}), LOGIC(s, 'OR set', 'OR', {tq, ap})});
W(s, a, 'z^-1 turbidity alarm/1');
G(s, 'PlantTurb', a);
G(s, 'QualityOK', LOGIC(s, 'NOT alarm', 'NOT', {a}));
finish(s, 'S3 QualityOK: filtered water turbidity > 1 NTU for 60 s withdraws the permit; < 0.7 NTU for 120 s restores it');

s = [fb '/S4 DMA quality alarms'];  SUB(s);
CONST(s, 'false', '0');  CONST(s, 'PT 300 s', '300');
aok = LOGIC(s, 'AND in use, analyzer ok', 'AND', {F(s, 'DmaEnB'), LOGIC(s, 'NOT analyzer', 'NOT', {F(s, 'AnDma')})});
en = F(s, 'DmaEnB');  nl = F(s, 'NetLoadB');
% a new network restarts the timers and clears the latches (QualityController.configure)
latch = @(nm, set, clr) SRL(s, ['SR ' nm], TON(s, ['TON ' nm ' 300 s'], set, 'PT 300 s/1', nl), ...
    LOGIC(s, ['OR ' nm ' cleared'], 'OR', {clr, nl}));
G(s, 'ClLow', latch('Cl low', LOGIC(s, 'AND Cl < 0.2', 'AND', {aok, CMP(s, 'Cl < 0.2', '<', '0.2', F(s, 'ClDma'))}), ...
    CMP(s, 'Cl > 0.25', '>', '0.2 + 0.05', F(s, 'ClDma'))));
G(s, 'ClHigh', latch('Cl high', LOGIC(s, 'AND Cl > 2', 'AND', {aok, CMP(s, 'Cl > 2', '>', '2.0', F(s, 'ClDma'))}), ...
    CMP(s, 'Cl < 1.9', '<', '2.0 - 0.1', F(s, 'ClDma'))));
G(s, 'DmaTurb', latch('turbidity', LOGIC(s, 'AND turb > 1', 'AND', {en, CMP(s, 'turb > 1', '>', '1.0', F(s, 'TurbDma'))}), ...
    CMP(s, 'turb < 0.8', '<', '0.8 * 1.0', F(s, 'TurbDma'))));
G(s, 'Ph', latch('pH', LOGIC(s, 'AND pH out', 'AND', {en, LOGIC(s, 'OR pH out', 'OR', {CMP(s, 'pH < 6.5', '<', '6.5', F(s, 'PhDma')), ...
    CMP(s, 'pH > 8.5', '>', '8.5', F(s, 'PhDma'))})}), ...
    LOGIC(s, 'AND pH back', 'AND', {CMP(s, 'pH > 6.6', '>', '6.5 + 0.1', F(s, 'PhDma')), CMP(s, 'pH < 8.4', '<', '8.5 - 0.1', F(s, 'PhDma'))})));
finish(s, sprintf(['S4 DMA quality alarms (vectors = DMA slots 1..8, unused slots never alarm): chlorine low / high,\n' ...
    'turbidity, pH; 300 s on-delay, self-clearing with hysteresis; loadNetwork restarts them']));

layout(fb, {'S1 Analyzers and flow', 'S2 Dosing PI', 'S3 QualityOK permit', 'S4 DMA quality alarms'});
tags = struct('DoseMgL', 'Dose', 'QualityOK', 'QualityOK', 'DoseFlowProven', 'FlowProven', 'Trim', 'Trim', ...
    'AlarmAnalyzer', 'Analyzer', 'AlarmOverdose', 'Overdose', 'AlarmPlantTurb', 'PlantTurb', 'AlarmDmaClLow', 'ClLow', ...
    'AlarmDmaClHigh', 'ClHigh', 'AlarmDmaTurb', 'DmaTurb', 'AlarmDmaPh', 'Ph');
end

% =========================================================================
%  FB_PumpStation  (PumpStationController.m :: scan)
% =========================================================================
function tags = buildStation(fb)
s = [fb '/S1 Bands and protections'];  SUB(s);
G(s, 'EStopB', CMP(s, 'E-stop', '~=', '0', F(s, 'EStop')));
G(s, 'PowerFail', LOGIC(s, 'NOT mains OK', 'NOT', {F(s, 'PowerOK')}));
G(s, 'AUTO', CMP(s, 'Mode = AUTO', '==', '1', F(s, 'SMode')));
G(s, 'MANUAL', CMP(s, 'Mode = MANUAL', '==', '2', F(s, 'SMode')));
G(s, 'OFF', CMP(s, 'Mode = OFF', '==', '0', F(s, 'SMode')));
G(s, 'QualityHold', LOGIC(s, 'NOT QualityOK', 'NOT', {F(s, 'QualityOK')}));
G(s, 'ResLow', HYST(s, 'HYST dry run 15-30 %', F(s, 'ResLevel'), '<', '15', '>', '30', '0', ''));
CONST(s, 'HH 97 %', '97');
G(s, 'TankHH', HYSTV(s, 'HYST tank high-high', F(s, 'TankLevel'), '>=', 'HH 97 %/1', '<', F(s, 'TankStop')));
G(s, 'Demand', HYSTV(s, 'HYST duty demand', F(s, 'TankLevel'), '<', F(s, 'TankStart'), '>=', F(s, 'TankStop')));
G(s, 'Assist', HYSTV(s, 'HYST assist demand', F(s, 'TankLevel'), '<', F(s, 'AssistStart'), '>=', F(s, 'AssistStop')));
finish(s, 'S1 Tank fill bands (duty, assist), tank high-high 97 %, clear-well dry-run protection 15 / 30 %, QualityOK hold');

s = [fb '/S2 Dead-head'];  SUB(s);
CONST(s, 'PT 10 s', '10');
cond = LOGIC(s, 'AND running high P', 'AND', {LOGIC(s, 'ANY running', 'OR', {F(s, 'PumpRunning')}), ...
    CMP(s, 'P > 5.5 bar', '>', '5.5', F(s, 'DischargeBar'))});
[dq, ~] = TON(s, 'TON dead-head 10 s', cond, 'PT 10 s/1', F(s, 'Reset'));
[q, qp] = SRL(s, 'SR dead-head', dq, F(s, 'Reset'));
G(s, 'DeadHeadTrip', dq);  G(s, 'DeadHead', q);  G(s, 'DeadHeadP', qp);
finish(s, 'S2 Dead-head: a pump running against > 5.5 bar for 10 s trips both pumps (latched until reset)');

s = [fb '/S3 Pump duty-standby'];  SUB(s);
inh = LOGIC(s, 'OR inhibit', 'OR', {F(s, 'EStopB'), F(s, 'OFF'), F(s, 'PowerFail'), F(s, 'ResLow'), F(s, 'TankHH'), ...
    F(s, 'DeadHeadP'), F(s, 'QualityHold')});
[p, fl, du] = DUTY(s, 'DUTY pumps PU-1, PU-2', struct('stagger', 10, 'fb', 5, 'run', 120, 'off', 60), ...
    {F(s, 'Demand'), F(s, 'Assist'), F(s, 'PumpEnabled'), F(s, 'ManualPump'), F(s, 'PumpRunning'), ...
     F(s, 'AUTO'), F(s, 'MANUAL'), inh, F(s, 'PumpDutyCmd'), F(s, 'Reset'), F(s, 'DeadHeadTrip')});
G(s, 'Pump', p);  G(s, 'PumpFault', fl);  G(s, 'Duty', du);
finish(s, 'S3 Pumps: inhibit (E-stop, OFF, mains, dry run, high-high, dead-head, quality hold) -> the same duty/standby block as the intake');

layout(fb, {'S1 Bands and protections', 'S2 Dead-head', 'S3 Pump duty-standby'});
tags = struct('Pump', 'Pump', 'PumpDuty', 'Duty', 'AlarmPumpFault', 'PumpFault', 'AlarmResLow', 'ResLow', ...
    'AlarmTankHH', 'TankHH', 'AlarmDeadHead', 'DeadHead', 'AlarmPowerFail', 'PowerFail', 'QualityHold', 'QualityHold');
end

% =========================================================================
%  FB_Network  (NetworkController.m :: scan + applyCommand)
% =========================================================================
function tags = buildNetwork(fb)
s = [fb '/S1 SPECTRAL link'];  SUB(s);
al = CMP(s, 'heartbeat age < 10 s', '<', '10', F(s, 'LinkAge'));
G(s, 'LinkAlive', al);
G(s, 'LinkAlivePrev', UD(s, 'z^-1 link alive', '0', al));
G(s, 'LinkLost', LOGIC(s, 'AND remote, link dead', 'AND', {LOGIC(s, 'ANY REMOTE', 'OR', {F(s, 'AuthRemote')}), ...
    LOGIC(s, 'NOT alive', 'NOT', {al})}));
finish(s, 'S1 SPECTRAL link: heartbeat watchdog 10 s; link lost is an alarm only while a valve has REMOTE authority');

s = [fb '/S2 DMA supervision'];  SUB(s);
CONST(s, 'false', '0');  CONST(s, 'true', '1');  CONST(s, 'zero', '0');
CONST(s, 'PT 600 s', '600');  CONST(s, 'PT 60 s', '60');  CONST(s, 'PT 30 s', '30');
p = F(s, 'DmaPressBar');  q = F(s, 'DmaFlow');
en = CMP(s, 'DMA slot in use', '~=', '0', F(s, 'DmaEn'));
nl = CMP(s, 'loadNetwork', '~=', '0', F(s, 'NetLoad'));
G(s, 'NetLoadB', nl);
rnl = LOGIC(s, 'OR reset or new network', 'OR', {F(s, 'Reset'), nl});
inr = LOGIC(s, 'AND PT in range', 'AND', {CMP(s, 'P >= -0.5', '>=', '-0.5', p), CMP(s, 'P <= 10.5', '<=', '10.5', p)});
[ps, ~] = SRL(s, 'SR PT fault [8]', LOGIC(s, 'AND PT fault', 'AND', {en, LOGIC(s, 'NOT in range', 'NOT', {inr})}), rnl);
G(s, 'PressureSensor', ps);
pok = LOGIC(s, 'NOT PT fault', 'NOT', {ps});
[armed, ~] = TON(s, 'TON burst armed 600 s', 'true/1', 'PT 600 s/1', nl);   % armed again after a new network
CONST(s, 'tau 900', '900');  CONST(s, 'tau 60', '60');  CONST(s, 'Ts', 'Ts');  CONST(s, 'one', '1');
tau = SWITCH(s, 'armed?', 'tau 900/1', armed, 'tau 60/1');
A(s, 'Ts div tau', 'simulink/Math Operations/Product', 'Inputs', '*/');  W(s, 'Ts/1', 'Ts div tau/1');  W(s, tau, 'Ts div tau/2');
alpha = MINMAX(s, 'MIN 1', 'min', {'one/1', 'Ts div tau/1'});
lc = LOGIC(s, 'AND low pressure', 'AND', {en, pok, REL(s, 'P < limit', '<', p, F(s, 'LowPressBar'))});
[lq, ~] = TON(s, 'TON low pressure 60 s [8]', lc, 'PT 60 s/1', nl);
CONST(s, '+0.3', '0.3');
clr = LOGIC(s, 'OR low cleared', 'OR', {nl, LOGIC(s, 'NOT P ok', 'NOT', {pok}), ...
    REL(s, 'P > limit + 0.3', '>', p, SUMB(s, 'limit + 0.3', '++', {F(s, 'LowPressBar'), '+0.3/1'}))});
[q1, ~] = SRL(s, 'SR low pressure', lq, clr);
G(s, 'LowPressure', q1);
% burst against a flow baseline (exponential average, frozen while a burst is being confirmed)
bp = UDR(s, 'z^-1 baseline', '0', nl);  vp = UDR(s, 'z^-1 baseline valid', '0', nl);
init = LOGIC(s, 'AND first reading', 'AND', {LOGIC(s, 'NOT valid', 'NOT', {vp}), CMP(s, 'Q > 0', '>', '0', q)});
b1 = SWITCH(s, 'first?', q, init, bp);
v1 = LOGIC(s, 'OR valid', 'OR', {vp, init});
CONST(s, 'margin 20', '20');
thr = SUMB(s, '1.3 x base + 20', '++', {GAIN(s, 'x 1.3', '1.3', b1), 'margin 20/1'});
bc = LOGIC(s, 'AND burst condition', 'AND', {en, armed, v1, REL(s, 'Q > threshold', '>', q, thr)});
[btq, ~] = TON(s, 'TON burst 30 s [8]', bc, 'PT 30 s/1', rnl);
[bq, bqp] = SRL(s, 'SR burst', btq, rnl);
G(s, 'Burst', bq);
upd = LOGIC(s, 'AND track', 'AND', {v1, LOGIC(s, 'OR not confirming', 'OR', {LOGIC(s, 'NOT burst cond', 'NOT', {bc}), bqp})});
A(s, '(Q - base) x alpha', 'simulink/Math Operations/Product', 'Inputs', '2');
W(s, SUMB(s, 'Q - base', '+-', {q, b1}), '(Q - base) x alpha/1');  W(s, alpha, '(Q - base) x alpha/2');
b2 = SWITCH(s, 'track?', SUMB(s, 'base + step', '++', {b1, '(Q - base) x alpha/1'}), upd, b1);
W(s, b2, 'z^-1 baseline/1');
W(s, v1, 'z^-1 baseline valid/1');
% minimum night flow, averaged over 02:00-04:00, evaluated when the window ends
inw = LOGIC(s, 'AND 02-04 h', 'AND', {CMP(s, 'hour >= 2', '>=', '2', F(s, 'Hour')), CMP(s, 'hour < 4', '<', '4', F(s, 'Hour'))});
ipv = UDR(s, 'z^-1 in window', '0', nl);  W(s, inw, 'z^-1 in window/1');
sp = UDR(s, 'z^-1 window s', '0', nl);  ap = UDR(s, 'z^-1 window m3', '0', nl);  lp = UDR(s, 'z^-1 MNF last', '-1', nl);
ev = LOGIC(s, 'AND window ended', 'AND', {LOGIC(s, 'NOT in window', 'NOT', {inw}), ipv, CMP(s, 'seconds > 0', '>', '0', sp)});
W(s, SWITCH(s, 'acc?', SUMB(s, 'acc + Q dt', '++', {ap, GAIN(s, 'x dt', 'Ts', q)}), inw, SWITCH(s, 'clear acc?', 'zero/1', ev, ap)), 'z^-1 window m3/1');
W(s, SWITCH(s, 'count?', SUMB(s, 's + dt', '++', {sp, 'Ts/1'}), inw, SWITCH(s, 'clear s?', 'zero/1', ev, sp)), 'z^-1 window s/1');
A(s, 'average', 'simulink/Math Operations/Product', 'Inputs', '*/');  W(s, ap, 'average/1');  W(s, sp, 'average/2');
last = SWITCH(s, 'window end?', 'average/1', ev, lp);
W(s, last, 'z^-1 MNF last/1');
CONST(s, 'no night', '-1');
G(s, 'MnfLast', SWITCH(s, 'slot in use?', last, en, 'no night/1'));
[q2, ~] = SRL(s, 'SR night flow', LOGIC(s, 'AND MNF > limit', 'AND', {en, ev, REL(s, 'MNF > limit', '>', last, F(s, 'MnfLimit'))}), rnl);
G(s, 'NightFlow', q2);
finish(s, sprintf(['S2 DMA supervision (vectors = DMA slots 1..8, unused slots never alarm): PT plausibility, low pressure 60 s,\n' ...
    'burst = Q > 1.3 x baseline + 20 m3/h for 30 s (armed 10 min after start-up or a new network),\n' ...
    'minimum night flow 02:00-04:00 against its limit. loadNetwork (NetLoad) restarts timers, latches and averages']));

s = [fb '/S3 Valve command mailbox'];  SUB(s);
CONST(s, 'Ts', 'Ts');
mb = MFB(s, 'Valve command mailbox', 'mf_valve_mailbox.m', ...
    {F(s, 'MbCmd'), F(s, 'MbValve'), F(s, 'MbValue'), F(s, 'MbMode'), F(s, 'AuthRemote'), F(s, 'AllowCL'), ...
     F(s, 'LinkAlivePrev'), F(s, 'Reset'), F(s, 'Burst'), F(s, 'BurstAutoIsolate'), F(s, 'ValveOpenLS'), ...
     F(s, 'ValveClosedLS'), 'Ts/1', F(s, 'NetLoadB'), F(s, 'ValveEn'), F(s, 'NormalOpen'), F(s, 'DmaEn'), F(s, 'DmaInlet')});
names = {'ValveOut','CmdSource','RevertPending','ClosedLoopActive','RevertCount','ValveFault','MbAck','MbReason'};
for i = 1:numel(names), G(s, names{i}, mb{i}); end
finish(s, sprintf(['S3 Valves (MATLAB Function -> ST FUNCTION_BLOCK), 24 valve slots: operator / SPECTRAL mailbox with the\n' ...
    'Mode 4 / Mode 5 checks (authority, link, envelope, max 2, one move at a time), 15 min Mode 5 revert, burst\n' ...
    'auto-isolation of each DMA''s inlet (DmaInlet), travel supervision; loadNetwork restarts at the normal positions']));

layout(fb, {'S1 SPECTRAL link', 'S2 DMA supervision', 'S3 Valve command mailbox'});
tags = struct('ValveOut', 'ValveOut', 'CmdSource', 'CmdSource', 'RevertPending', 'RevertPending', ...
    'ClosedLoopActive', 'ClosedLoopActive', 'RevertCount', 'RevertCount', 'MbAck', 'MbAck', 'MbReason', 'MbReason', ...
    'LinkAlive', 'LinkAlive', 'AlarmLinkLost', 'LinkLost', 'AlarmLowPressure', 'LowPressure', 'AlarmBurst', 'Burst', ...
    'AlarmNightFlow', 'NightFlow', 'AlarmPressureSensor', 'PressureSensor', 'AlarmValveFault', 'ValveFault', 'MnfLast', 'MnfLast');
end

% =========================================================================
%  DUTY - duty / standby pair (intake IP-1/2 and pump station PU-1/2)
% =========================================================================
function [pumpO, faultO, dutyO] = DUTY(sys, name, P, ins)
% ins: Demand, Assist, Enabled[2], Manual[2], Running[2], AUTO, MANUAL, Inhibit,
%      DutyCmd (0 / 1 / 2), Reset, Trip (forces both off after the feedback check)
s = [sys '/' name];  SUB(s);
pn = {'Demand','Assist','Enabled','Manual','Running','AUTO','MANUAL','Inhibit','DutyCmd','Reset','Trip'};
for i = 1:numel(pn), A(s, pn{i}, 'simulink/Sources/In1'); end
% availability, duty rotation on each new demand cycle, failover
[fq, fqp] = SRL(s, 'SR fault', '', 'Reset/1');         % set input wired below (feedback TON)
avail = LOGIC(s, 'AND available', 'AND', {'Enabled/1', LOGIC(s, 'NOT fault', 'NOT', {fqp})});
ld = UD(s, 'z^-1 demand', '0', 'Demand/1');
rot = LOGIC(s, 'AND new cycle, both ok', 'AND', {'Demand/1', LOGIC(s, 'NOT last demand', 'NOT', {ld}), ...
    LOGIC(s, 'ALL available', 'AND', {avail})});
dp = UD(s, 'z^-1 duty', '1', '');
d0 = SWITCH(s, 'operator duty?', 'DutyCmd/1', CMP(s, 'duty cmd > 0', '>', '0', 'DutyCmd/1'), dp);
CONST(s, 'three', '3');
dn = SWITCH(s, 'rotate?', SUMB(s, '3 - duty', '+-', {'three/1', d0}), rot, d0);
W(s, dn, 'z^-1 duty/1');
d1 = CMP(s, 'duty = 1', '==', '1', dn);
a1 = SEL(s, 'avail 1', avail, 1, 2);  a2 = SEL(s, 'avail 2', avail, 2, 2);
ad = LOGIC(s, 'OR duty avail', 'OR', {LOGIC(s, 'AND d1 a1', 'AND', {d1, a1}), LOGIC(s, 'AND d2 a2', 'AND', {LOGIC(s, 'NOT d1', 'NOT', {d1}), a2})});
ao = LOGIC(s, 'OR other avail', 'OR', {LOGIC(s, 'AND d1 a2', 'AND', {d1, a2}), LOGIC(s, 'AND d2 a1', 'AND', {LOGIC(s, 'NOT d1 b', 'NOT', {d1}), a1})});
sw = LOGIC(s, 'AND failover', 'AND', {LOGIC(s, 'NOT duty avail', 'NOT', {ad}), ao});
l1 = LOGIC(s, 'XOR lead = 1', 'XOR', {d1, sw});
L = CAT(s, 'lead one-hot', {l1, LOGIC(s, 'NOT lead 1', 'NOT', {l1})});
lag = LOGIC(s, 'NOT lead', 'NOT', {L});
% requests
pp = UD(s, 'z^-1 pump', '0', '');  rqp = UD(s, 'z^-1 min run Q', '0', '');  oqp = UD(s, 'z^-1 min off Q', '1', '');
CONST(s, 'false', '0');
CONST(s, 'PT stagger', num2str(P.stagger));  CONST(s, 'PT feedback', num2str(P.fb));
CONST(s, 'PT min run', num2str(P.run));  CONST(s, 'PT min off', num2str(P.off));
leadRun = LOGIC(s, 'ANY lead running', 'OR', {LOGIC(s, 'AND lead cmd', 'AND', {L, pp})});
[st, ~] = TON(s, 'TON stagger', LOGIC(s, 'AND assist wanted', 'AND', {'AUTO/1', leadRun, 'Demand/1', 'Assist/1'}), 'PT stagger/1', 'false/1');
ra = LOGIC(s, 'OR auto request', 'OR', {LOGIC(s, 'AND lead req', 'AND', {L, avail, 'Demand/1'}), ...
    LOGIC(s, 'AND lag req', 'AND', {lag, avail, 'Demand/1', 'Assist/1', st})});
req = LOGIC(s, 'OR request', 'OR', {LOGIC(s, 'AND AUTO req', 'AND', {'AUTO/1', ra}), ...
    LOGIC(s, 'AND MANUAL req', 'AND', {'MANUAL/1', 'Manual/1', avail})});
pa = LOGIC(s, 'OR anti-cycling', 'OR', {LOGIC(s, 'AND start after min off', 'AND', {req, LOGIC(s, 'OR running or rested', 'OR', {pp, oqp})}), ...
    LOGIC(s, 'AND hold min run', 'AND', {pp, LOGIC(s, 'NOT min run done', 'NOT', {rqp}), avail})});
pr = LOGIC(s, 'OR mode', 'OR', {LOGIC(s, 'AND AUTO', 'AND', {'AUTO/1', pa}), ...
    LOGIC(s, 'AND not AUTO', 'AND', {LOGIC(s, 'NOT AUTO', 'NOT', {'AUTO/1'}), req})});
p1 = LOGIC(s, 'AND not inhibited', 'AND', {pr, LOGIC(s, 'NOT inhibit', 'NOT', {'Inhibit/1'})});
% feedback supervision -> fault latch, trip
[fbq, ~] = TON(s, 'TON feedback [2]', LOGIC(s, 'AND RUN no FB', 'AND', {p1, LOGIC(s, 'NOT running', 'NOT', {'Running/1'})}), ...
    'PT feedback/1', 'Reset/1');
W(s, fbq, 'SR fault/1');
p2 = LOGIC(s, 'AND pump out', 'AND', {p1, LOGIC(s, 'NOT FB timeout', 'NOT', {fbq}), LOGIC(s, 'NOT trip', 'NOT', {'Trip/1'})});
W(s, p2, 'z^-1 pump/1');
[rq, ~] = TON(s, 'TON min run [2]', p2, 'PT min run/1', 'false/1');
[oq, ~] = TON(s, 'TON min off [2]', LOGIC(s, 'NOT pump', 'NOT', {p2}), 'PT min off/1', 'false/1', num2str(P.off));
W(s, rq, 'z^-1 min run Q/1');  W(s, oq, 'z^-1 min off Q/1');
A(s, 'Pump', 'simulink/Sinks/Out1');  W(s, p2, 'Pump/1');
A(s, 'Fault', 'simulink/Sinks/Out1');  W(s, fq, 'Fault/1');
A(s, 'Duty', 'simulink/Sinks/Out1');  W(s, dn, 'Duty/1');
arrange(s);
set_param(s, 'BackgroundColor', 'lightBlue');
for i = 1:numel(ins), W(sys, ins{i}, sprintf('%s/%d', name, i)); end
pumpO = [name '/1'];  faultO = [name '/2'];  dutyO = [name '/3'];
end

% =========================================================================
%  reusable PLC blocks
% =========================================================================
function [q, et] = TON(sys, name, inSrc, ptSrc, rSrc, et0)
% IEC 61131-3 TON (Ton.m): ET := IN ? min(ET+dt, PT) : 0 ; Q := IN AND ET >= PT
% R (alarm reset) clears ET before the scan, like Ton.update(false, 0).
% et0: elapsed time at power-up (min-off timers start "rested")
if nargin < 6, et0 = '0'; end
s = [sys '/' name];  SUB(s);
A(s, 'IN', 'simulink/Sources/In1');  A(s, 'PT', 'simulink/Sources/In1');  A(s, 'R', 'simulink/Sources/In1');
etp = UD(s, 'z^-1 ET', et0, '');
nr = D(s, 'BOOL_TO_REAL not R', LOGIC(s, 'NOT R', 'NOT', {'R/1'}));
etr = PROD(s, 'reset', {etp, nr});
CONST(s, 'dt', 'Ts');
acc = SUMB(s, 'ET + dt', '++', {etr, 'dt/1'});
lim = MINMAX(s, 'MIN PT', 'min', {acc, 'PT/1'});
et1 = PROD(s, 'IN ? : 0', {lim, D(s, 'BOOL_TO_REAL IN', 'IN/1')});
W(s, et1, 'z^-1 ET/1');
qq = LOGIC(s, 'AND Q', 'AND', {'IN/1', REL(s, 'ET >= PT', '>=', et1, 'PT/1')});
A(s, 'Q', 'simulink/Sinks/Out1');  W(s, qq, 'Q/1');
A(s, 'ET', 'simulink/Sinks/Out1');  W(s, et1, 'ET/1');
arrange(s);
set_param(s, 'BackgroundColor', 'cyan');
W(sys, inSrc, [name '/1']);  W(sys, ptSrc, [name '/2']);  W(sys, rSrc, [name '/3']);
q = [name '/1'];  et = [name '/2'];
end

function [q, qp] = SRL(sys, name, sSrc, rSrc)
% SR latch (set-dominant): Q := S OR (Q_prev AND NOT R). Qp = Q_prev AND NOT R
% is the value seen by logic that runs earlier in the scan than the set.
s = [sys '/' name];  SUB(s);
A(s, 'S', 'simulink/Sources/In1');  A(s, 'R', 'simulink/Sources/In1');
qprev = UD(s, 'z^-1 Q', '0', '');
qp1 = LOGIC(s, 'AND hold', 'AND', {qprev, LOGIC(s, 'NOT R', 'NOT', {'R/1'})});
q1 = LOGIC(s, 'OR set', 'OR', {'S/1', qp1});
W(s, q1, 'z^-1 Q/1');
A(s, 'Q', 'simulink/Sinks/Out1');  W(s, q1, 'Q/1');
A(s, 'Qprev', 'simulink/Sinks/Out1');  W(s, qp1, 'Qprev/1');
arrange(s);
set_param(s, 'BackgroundColor', 'orange');
if ~isempty(sSrc), W(sys, sSrc, [name '/1']); end
W(sys, rSrc, [name '/2']);
q = [name '/1'];  qp = [name '/2'];
end

function q = HYST(sys, name, xSrc, sOp, sC, rOp, rC, ic, fSrc)
% two-point switch: Q := X sOp sC  OR  (NOT (X rOp rC) AND Q_prev); optional F forces FALSE
s = [sys '/' name];  SUB(s);
A(s, 'X', 'simulink/Sources/In1');
if ~isempty(fSrc), A(s, 'F', 'simulink/Sources/In1'); end
qprev = UD(s, 'z^-1 Q', ic, '');
sb = CMP(s, ['set ' sOp ' ' sC], sOp, sC, 'X/1');
rb = CMP(s, ['reset ' rOp ' ' rC], rOp, rC, 'X/1');
hold = LOGIC(s, 'AND hold', 'AND', {LOGIC(s, 'NOT reset', 'NOT', {rb}), qprev});
q1 = LOGIC(s, 'OR set', 'OR', {sb, hold});
if ~isempty(fSrc), q1 = LOGIC(s, 'AND not forced', 'AND', {q1, LOGIC(s, 'NOT F', 'NOT', {'F/1'})}); end
W(s, q1, 'z^-1 Q/1');
A(s, 'Q', 'simulink/Sinks/Out1');  W(s, q1, 'Q/1');
arrange(s);
set_param(s, 'BackgroundColor', 'green');
W(sys, xSrc, [name '/1']);
if ~isempty(fSrc), W(sys, fSrc, [name '/2']); end
q = [name '/1'];
end

function q = HYSTV(sys, name, xSrc, sOp, sSrc, rOp, rSrc)
% two-point switch with set points from inputs (HMI bands): Q := X sOp SET OR (NOT (X rOp RESET) AND Q_prev)
s = [sys '/' name];  SUB(s);
A(s, 'X', 'simulink/Sources/In1');  A(s, 'SET', 'simulink/Sources/In1');  A(s, 'RESET', 'simulink/Sources/In1');
qprev = UD(s, 'z^-1 Q', '0', '');
sb = REL(s, ['X ' sOp ' SET'], sOp, 'X/1', 'SET/1');
rb = REL(s, ['X ' rOp ' RESET'], rOp, 'X/1', 'RESET/1');
hold = LOGIC(s, 'AND hold', 'AND', {LOGIC(s, 'NOT reset', 'NOT', {rb}), qprev});
q1 = LOGIC(s, 'OR set', 'OR', {sb, hold});
W(s, q1, 'z^-1 Q/1');
A(s, 'Q', 'simulink/Sinks/Out1');  W(s, q1, 'Q/1');
arrange(s);
set_param(s, 'BackgroundColor', 'green');
W(sys, xSrc, [name '/1']);  W(sys, sSrc, [name '/2']);  W(sys, rSrc, [name '/3']);
q = [name '/1'];
end

function outs = MFB(sys, name, file, ins)
% MATLAB Function block whose body is a .m file of this folder (kept as the source of truth)
p = [sys '/' name];
add_block('simulink/User-Defined Functions/MATLAB Function', p);
here = fileparts(mfilename('fullpath'));
ch = find(sfroot, '-isa', 'Stateflow.EMChart', 'Path', p);
ch.Script = fileread(fullfile(here, file));
set_param(p, 'BackgroundColor', 'yellow');
for i = 1:numel(ins), W(sys, ins{i}, sprintf('%s/%d', name, i)); end
n = numel(get_param(p, 'PortHandles').Outport);
outs = arrayfun(@(i) sprintf('%s/%d', name, i), 1:n, 'UniformOutput', false);
end

% =========================================================================
%  primitive helpers (every helper returns the 'block/port' of its output)
% =========================================================================
function p = A(sys, name, lib, varargin)
p = [sys '/' name];
add_block(lib, p, varargin{:});
end

function W(sys, src, dst)
add_line(sys, src, dst, 'autorouting', 'smart');
end

function SUB(p)
add_block('simulink/Ports & Subsystems/Subsystem', p);
Simulink.SubSystem.deleteContents(p);
end

function t = ptag(tag)
t = [getappdata(0, 'plcPrefix') tag];             % tags are global: one prefix per FB
end

function o = F(sys, tag)
nm = ['From ' tag];
if getSimulinkBlockHandle([sys '/' nm]) == -1
    add_block('simulink/Signal Routing/From', [sys '/' nm], 'GotoTag', ptag(tag), 'ShowName', 'off', ...
        'Position', [0 0 tagW(tag) 20]);
end
o = [nm '/1'];
end

function G(sys, tag, src, pos)
nm = ['Goto ' tag];
if nargin < 4, pos = [0 0 tagW(tag) 20]; end
add_block('simulink/Signal Routing/Goto', [sys '/' nm], 'GotoTag', ptag(tag), 'TagVisibility', 'global', ...
    'ShowName', 'off', 'Position', pos);
W(sys, src, [nm '/1']);
end

function w = tagW(tag)
w = max(50, 8 * numel(tag) + 40);     % wide enough to print the tag name
end

function o = LOGIC(sys, name, op, ins)
if strcmp(op, 'NOT')
    A(sys, name, 'simulink/Logic and Bit Operations/Logical Operator', 'Operator', 'NOT');
else
    A(sys, name, 'simulink/Logic and Bit Operations/Logical Operator', 'Operator', op, 'Inputs', num2str(numel(ins)));
end
for i = 1:numel(ins), W(sys, ins{i}, sprintf('%s/%d', name, i)); end
o = [name '/1'];
end

function o = CMP(sys, name, op, c, src)
A(sys, name, 'simulink/Logic and Bit Operations/Compare To Constant', 'relop', op, 'const', c);
W(sys, src, [name '/1']);
o = [name '/1'];
end

function o = REL(sys, name, op, a, b)
A(sys, name, 'simulink/Logic and Bit Operations/Relational Operator', 'Operator', op);
W(sys, a, [name '/1']);  W(sys, b, [name '/2']);
o = [name '/1'];
end

function o = UDR(sys, name, ic, rSrc)
% unit delay whose value reads as its initial value ic in a scan where rSrc is TRUE
% (state restarted before the scan, e.g. by loadNetwork); its input is wired later
u = UD(sys, name, ic, '');
CONST(sys, [name ' ic'], ic);
o = SWITCH(sys, [name ' restart?'], [name ' ic/1'], rSrc, u);
end

function o = UD(sys, name, ic, src)
A(sys, name, 'simulink/Discrete/Unit Delay', 'InitialCondition', ic, 'SampleTime', 'Ts');
if ~isempty(src), W(sys, src, [name '/1']); end
o = [name '/1'];
end

function o = CONST(sys, name, v)
A(sys, name, 'simulink/Sources/Constant', 'Value', v);
o = [name '/1'];
end

function o = D(sys, name, src)
A(sys, name, 'simulink/Signal Attributes/Data Type Conversion', 'OutDataTypeStr', 'double');
W(sys, src, [name '/1']);
o = [name '/1'];
end

function o = GAIN(sys, name, k, src)
A(sys, name, 'simulink/Math Operations/Gain', 'Gain', k);
W(sys, src, [name '/1']);
o = [name '/1'];
end

function o = SUMB(sys, name, signs, ins)
A(sys, name, 'simulink/Math Operations/Sum', 'Inputs', signs);
for i = 1:numel(ins), W(sys, ins{i}, sprintf('%s/%d', name, i)); end
o = [name '/1'];
end

function o = PROD(sys, name, ins)
A(sys, name, 'simulink/Math Operations/Product', 'Inputs', num2str(numel(ins)));
for i = 1:numel(ins), W(sys, ins{i}, sprintf('%s/%d', name, i)); end
o = [name '/1'];
end

function o = MINMAX(sys, name, fn, ins)
A(sys, name, 'simulink/Math Operations/MinMax', 'Function', fn, 'Inputs', num2str(numel(ins)));
for i = 1:numel(ins), W(sys, ins{i}, sprintf('%s/%d', name, i)); end
o = [name '/1'];
end

function o = SWITCH(sys, name, aTrue, ctrl, aFalse)
A(sys, name, 'simulink/Signal Routing/Switch', 'Criteria', 'u2 ~= 0');
W(sys, aTrue, [name '/1']);  W(sys, ctrl, [name '/2']);  W(sys, aFalse, [name '/3']);
o = [name '/1'];
end

function o = CAT(sys, name, ins)
A(sys, name, 'simulink/Math Operations/Vector Concatenate', 'NumInputs', num2str(numel(ins)));
for i = 1:numel(ins), W(sys, ins{i}, sprintf('%s/%d', name, i)); end
o = [name '/1'];
end

function o = SEL(sys, name, src, idx, width)
A(sys, name, 'simulink/Signal Routing/Selector', 'IndexOptions', 'Index vector (dialog)', ...
    'Indices', num2str(idx), 'InputPortWidth', num2str(width));
W(sys, src, [name '/1']);
o = [name '/1'];
end

function layout(fb, secs)
for k = 1:numel(secs)
    c = mod(k - 1, 3);  r = floor((k - 1) / 3);
    x = 360 + c * 300;  y = 60 + r * 240;
    set_param([fb '/' secs{k}], 'Position', [x y x + 250 y + 170], 'ContentPreviewEnabled', 'on');
end
end

function finish(s, txt)
t = tic; arrange(s); ta = toc(t);
note(s, txt);
fprintf('[build] %-55s arrange %.1f s, total %.0f s\n', s, ta, toc(evalin('base', 'BUILD_T0')));
end

function arrange(s)
try, Simulink.BlockDiagram.arrangeSystem(s); catch, end
% auto-layout shrinks tag blocks to '-T-': widen them so the tag name shows
tb = [find_system(s, 'SearchDepth', 1, 'BlockType', 'From'); find_system(s, 'SearchDepth', 1, 'BlockType', 'Goto')];
for i = 1:numel(tb)
    p = get_param(tb{i}, 'Position');  w = tagW(get_param(tb{i}, 'GotoTag'));
    if strcmp(get_param(tb{i}, 'BlockType'), 'From'), p(1) = p(3) - w; else, p(3) = p(1) + w; end
    set_param(tb{i}, 'Position', p);
end
end

function note(s, txt)
try
    pos = get_param(find_system(s, 'SearchDepth', 1, 'Type', 'Block'), 'Position');
    if iscell(pos), pos = vertcat(pos{:}); end
    top = min(pos(:, 2));  left = min(pos(:, 1));
    try
        a = Simulink.Annotation(s, txt);
    catch
        a = Simulink.Annotation([s '/' strrep(txt, '/', '|')]);
    end
    a.Position = [left, top - 70, left + 760, top - 10];
    a.FontSize = 12;
    a.HorizontalAlignment = 'left';
catch
end
end
