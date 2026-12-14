function nets = water_test_topologies()
% WATER_TEST_TOPOLOGIES - Network topologies the equivalence tests run on
%   (parsed by plc-matlab/water_topology_parse, so the PLC accepts every one).
%
%   default  - the default network: 3 DMAs, 6 valves, segment S-17
%   five     - the default plus DMA4 East and DMA5 Harbour, boundary V-BND-34,
%              segment S-50 with V-ISO-50/51 (11 valves; same as test_topology)
%   max      - the fixed maximum of WaterPLC.slx: 8 DMAs, 24 valves, 8 segments,
%              one normally open boundary and one normally closed inlet
%   min      - the minimum: 2 DMAs with ids out of order (DMA9, DMA2), 2 valves
%
%   nets = water_test_topologies();  nets.five.DmaId
here = fileparts(mfilename('fullpath'));
addpath(fullfile(fileparts(here), 'plc-matlab'));
def = water_default_topology();
nets.default = water_topology_parse(def);

% ---- five DMAs --------------------------------------------------------------------
t = def;
d = t.dmas(3);
d.id = "DMA4"; d.name = "East"; d.baseDemand = 35; t.dmas(4) = d;
d.id = "DMA5"; d.name = "Harbour"; d.baseDemand = 45; d.elevation = 1; t.dmas(5) = d;
v = t.valves(1);
v.id = "V-DMA4"; v.to = "DMA4"; t.valves(end+1) = v;
v.id = "V-DMA5"; v.to = "DMA5"; t.valves(end+1) = v;
v = t.valves(6);
v.id = "V-BND-34"; v.from = "DMA3"; v.to = "DMA4"; t.valves(end+1) = v;
v = t.valves(4);
v.id = "V-ISO-50"; v.from = "DMA5"; v.to = "S-50"; t.valves(end+1) = v;
v.id = "V-ISO-51"; t.valves(end+1) = v;
t.segments = {t.segments; struct('id', "S-50", 'dma', "DMA5", 'share', 0.2)};
t.name = "Five DMAs";
nets.five = water_topology_parse(jsonencode(t));

% ---- the maximum: 8 DMAs, 24 valves -------------------------------------------------
dm = cell(8, 1);  vl = {};  sg = cell(8, 1);
for i = 1:8
    dm{i} = struct('id', sprintf('DMA%d', i), 'name', sprintf('Zone %d', i), 'baseDemand', 20 + 5 * i, ...
        'elevation', mod(i, 4), 'travelH', 1 + mod(i, 3), 'bgLeak', 0.3, 'mnfLimit', 10 + 2 * i);
    vl{end+1} = struct('id', sprintf('V-DMA%d', i), 'kind', 'inlet', 'from', 'TRUNK', 'to', sprintf('DMA%d', i), ...
        'normalOpen', i ~= 8); %#ok<AGROW>
    sg{i} = struct('id', sprintf('S-%d0', i), 'dma', sprintf('DMA%d', i), 'share', 0.1);
end
for i = 1:7
    vl{end+1} = struct('id', sprintf('V-BND-%d%d', i, i + 1), 'kind', 'boundary', 'from', sprintf('DMA%d', i), ...
        'to', sprintf('DMA%d', i + 1), 'normalOpen', i == 4); %#ok<AGROW>
end
for i = 1:8
    vl{end+1} = struct('id', sprintf('V-ISO-%d0', i), 'kind', 'isolation', 'from', sprintf('DMA%d', i), ...
        'to', sprintf('S-%d0', i), 'normalOpen', true); %#ok<AGROW>
end
vl{end+1} = struct('id', 'V-ISO-11', 'kind', 'isolation', 'from', 'DMA1', 'to', 'S-10', 'normalOpen', true);
nets.max = water_topology_parse(jsonencode(struct('schema', 'water-network/1', 'version', 1, 'name', 'Eight DMAs', ...
    'dmas', {dm}, 'valves', {vl}, 'segments', {sg})));

% ---- the minimum: 2 DMAs, 2 valves --------------------------------------------------
dm = {struct('id', 'DMA9', 'name', 'Hill', 'baseDemand', 30, 'elevation', 8, 'travelH', 2, 'bgLeak', 0.2, 'mnfLimit', 12), ...
      struct('id', 'DMA2', 'name', 'Valley', 'baseDemand', 70, 'elevation', 0, 'travelH', 1, 'bgLeak', 0.4, 'mnfLimit', 28)};
vl = {struct('id', 'V-HILL', 'kind', 'inlet', 'from', 'TRUNK', 'to', 'DMA9', 'normalOpen', true), ...
      struct('id', 'V-VALLEY', 'kind', 'inlet', 'from', 'TRUNK', 'to', 'DMA2', 'normalOpen', true)};
nets.min = water_topology_parse(jsonencode(struct('schema', 'water-network/1', 'version', 1, 'name', 'Two DMAs', ...
    'dmas', {dm}, 'valves', {vl}, 'segments', {{}})));
end
