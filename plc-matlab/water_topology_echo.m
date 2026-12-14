function t = water_topology_echo(T)
% WATER_TOPOLOGY_ECHO - Parsed topology (water_topology_parse) back in its JSON shape,
%   for the status message and the retained copy. Lists are cell arrays so they
%   always encode as JSON arrays, also with a single element.
m = numel(T.DmaId); nv = numel(T.ValveId); ns = numel(T.SegId);
dmas = cell(1, m);
for i = 1:m
    dmas{i} = struct('id', T.DmaId(i), 'name', T.DmaName(i), 'baseDemand', T.BaseDemand(i), ...
        'elevation', T.Zdma(i), 'travelH', T.TravelH(i), 'bgLeak', T.BgLeakC(i), 'mnfLimit', T.MnfLimit(i));
end
valves = cell(1, nv);
for k = 1:nv
    switch T.ValveKind(k)
        case "inlet",     from = "TRUNK";               to = T.DmaId(T.ValveTo(k));
        case "boundary",  from = T.DmaId(T.ValveFrom(k)); to = T.DmaId(T.ValveTo(k));
        otherwise,        from = T.DmaId(T.ValveFrom(k)); to = T.SegId(T.ValveTo(k));
    end
    valves{k} = struct('id', T.ValveId(k), 'kind', T.ValveKind(k), 'from', from, 'to', to, ...
        'normalOpen', T.NormalOpen(k));
end
segs = cell(1, ns);
for s = 1:ns
    segs{s} = struct('id', T.SegId(s), 'dma', T.DmaId(T.SegDma(s)), 'share', T.SegShare(s));
end
t = struct('schema', "water-network/1", 'version', T.Version, 'name', T.Name, ...
    'dmas', {dmas}, 'valves', {valves}, 'segments', {segs});
if isfield(T, 'Hash'), t.hash = T.Hash; end
end
