function tests = test_topology
% TEST_TOPOLOGY - Configurable network topology: checks, round trip, and a
%   five-DMA network running in the plant model with the PLC programs.
%   runtests('test_topology')
tests = functiontests(localfunctions);
end

function testDefaultRoundTrip(tc)
T = water_topology_parse(water_default_topology());
verifyEqual(tc, T.DmaId, ["DMA1" "DMA2" "DMA3"]);
verifyEqual(tc, T.ValveId, ["V-DMA1" "V-DMA2" "V-DMA3" "V-ISO-17" "V-ISO-18" "V-BYP-23"]);
verifyEqual(tc, T.DmaInlet, [1 2 3]);
verifyEqual(tc, T.SegValves, {[4 5]});
T2 = water_topology_parse(jsonencode(water_topology_echo(T)));
verifyEqual(tc, T2.Hash, T.Hash);
t = water_default_topology(); t.name = "renamed"; t.version = 7;
verifyEqual(tc, water_topology_parse(t).Hash, T.Hash);          % content only
end

function testNoSegments(tc)
% a network may have no pipe segments (the HMI sends "segments": [])
t = water_default_topology();
t.valves = t.valves([1 2 3 6]); t.segments = [];
T = water_topology_parse(jsonencode(t));
verifyEmpty(tc, T.SegId);
T2 = water_topology_parse(jsonencode(water_topology_echo(T)));
verifyEqual(tc, T2.Hash, T.Hash);
plant = WaterNetworkPlant(T); plc = WaterPlc(); plc.configureNetwork(T);
for k = 1:60, in = plant.readInputs(); in.Hour = 3; plc.scan(in, 1); plant.step(plc.outputs(), 1, 3); end
verifyEqual(tc, numel(plc.Network.ValveOut), 4);
end

function testRejected(tc)
bad = {
    @(t) setfield(t, 'dmas', t.dmas(1)),                                 '2 to 8 DMAs'
    @(t) setv(t, 3, 'to', "DMA9"),                                       'unknown DMA'
    @(t) setv(t, 6, 'to', "DMA2"),                                       'two different DMAs'
    @(t) setv(t, 3, 'kind', "inlet2"),                                   'kind must be'
    @(t) setv(t, 4, 'from', "DMA1"),                                     'is not in DMA1'
    @(t) setv(t, 3, 'to', "DMA2"),                                       'DMA3 has no metered inlet'
    @(t) setv(t, 2, 'id', "V-DMA1"),                                     'used twice'
    @(t) setfield(t, 'schema', "x"),                                     'schema'
    };
for k = 1:size(bad, 1)
    t = bad{k, 1}(water_default_topology());
    try
        water_topology_parse(t); verifyFail(tc, "accepted: " + bad{k, 2});
    catch ME
        verifyTrue(tc, contains(ME.message, bad{k, 2}), ME.message);
    end
end
end

function testFiveDmaNetwork(tc)
T = water_topology_parse(fiveDma());
plc = WaterPlc(); plc.configureNetwork(T);
plant = WaterNetworkPlant(T);
verifySize(tc, plant.readInputs().DmaFlow, [1 5]);
[plant, plc] = runFor(plant, plc, 2 * 3600, 6);
verifyTrue(tc, all(plant.Supplied));
verifyTrue(tc, all(plant.DmaPressM > 10));
verifyEmpty(tc, water_alarm_list(plc));
q0 = plant.DmaFlow(5);
plant.LeakMode = "burst"; plant.LeakAt = "S-50";                      % burst in DMA5's segment
[plant, plc] = runFor(plant, plc, 120, 8);
verifyGreaterThan(tc, plant.DmaFlow(5), q0 + 40);
verifyTrue(tc, any(water_alarm_list(plc) == "burst5"));
% isolate the segment: the leak stops, the rest of DMA5 stays in supply
for v = ["V-ISO-50" "V-ISO-51"]
    setValve(tc, plc, v, false);
    [plant, plc] = runFor(plant, plc, 40, 8);
end
verifyEqual(tc, plant.LeakFlow, 0);
verifyFalse(tc, plant.SegmentSupplied(plant.SegId == "S-50"));
verifyTrue(tc, plant.SegmentSupplied(plant.SegId == "S-17"));
verifyTrue(tc, plant.Supplied(5));
% close the inlet of DMA4 and open the boundary valve DMA3 <-> DMA4: DMA4 stays supplied
setValve(tc, plc, "V-BND-34", true);
[plant, plc] = runFor(plant, plc, 40, 8);
setValve(tc, plc, "V-DMA4", false);
[plant, plc] = runFor(plant, plc, 60, 8);
verifyTrue(tc, plant.Supplied(4));
verifyGreaterThan(tc, plant.DmaPressM(4), 5);
setValve(tc, plc, "V-BND-34", false);
[plant, ~] = runFor(plant, plc, 60, 8);
verifyFalse(tc, plant.Supplied(4));
end

% ---------------------------------------------------------------------------
function setValve(tc, plc, v, value)
ok = plc.applyCommand(struct('cmd', "setValve", 'valve', v, 'value', value));
verifyTrue(tc, ok, v + ": " + plc.Network.LastReject);
end

function t = setv(t, k, f, v)
if iscell(t.valves), t.valves{k}.(f) = v; else, t.valves(k).(f) = v; end
end

function t = fiveDma()
t = water_default_topology();
t.name = "Five DMAs";
d = t.dmas(3);
d.id = "DMA4"; d.name = "East"; d.baseDemand = 35; t.dmas(4) = d;
d.id = "DMA5"; d.name = "Harbour"; d.baseDemand = 45; d.elevation = 1; t.dmas(5) = d;
v = t.valves(1);
v.id = "V-DMA4"; v.to = "DMA4"; t.valves(end+1) = v;
v.id = "V-DMA5"; v.to = "DMA5"; t.valves(end+1) = v;
v.kind = "boundary"; v.normalOpen = false;
v.id = "V-BND-34"; v.from = "DMA3"; v.to = "DMA4"; t.valves(end+1) = v;
v.kind = "isolation"; v.normalOpen = true;
v.id = "V-ISO-50"; v.from = "DMA5"; v.to = "S-50"; t.valves(end+1) = v;
v.id = "V-ISO-51"; t.valves(end+1) = v;
t.segments = {t.segments; struct('id', "S-50", 'dma', "DMA5", 'share', 0.2)};
end

function [plant, plc] = runFor(plant, plc, seconds, hour)
for k = 1:seconds
    in = plant.readInputs(); in.Hour = hour; in.LinkAge = 1;
    plc.scan(in, 1);
    plant.step(plc.outputs(), 1, hour);
end
end
