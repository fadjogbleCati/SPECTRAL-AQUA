function T = water_topology_parse(t)
% WATER_TOPOLOGY_PARSE - Check a network topology (schema water-network/1, see
%   water_default_topology) and turn it into the arrays the PLC programs and the
%   plant model use. Throws an error with a readable message if the topology is
%   not acceptable: the PLC is the final judge of what it runs, whatever the HMI
%   checked before sending it.
%
%   Limits (fixed array sizes of a real PLC, see plc-simulink for phase 2):
%     2..8 DMAs (ids DMA1..DMA9), 2..24 valves, 0..8 segments.
if ischar(t) || isstring(t), t = jsondecode(char(t)); end
need(isstruct(t) && isfield(t, 'schema') && string(t.schema) == "water-network/1", ...
    'schema must be "water-network/1"');
dmas = cells(field(t, 'dmas')); valves = cells(field(t, 'valves')); segs = cells(field(t, 'segments', []));   % a network may have no segments
m = numel(dmas); nv = numel(valves); ns = numel(segs);
need(m >= 2 && m <= 8, 'a network needs 2 to 8 DMAs');
need(nv >= 2 && nv <= 24, 'a network needs 2 to 24 valves');
need(ns <= 8, 'at most 8 segments');

T = struct();
T.Name = str(field(t, 'name', "network"));
T.Version = num(field(t, 'version', 0));
T.DmaId = strings(1, m); T.DmaName = strings(1, m); T.DmaNo = zeros(1, m);
T.BaseDemand = zeros(1, m); T.Zdma = zeros(1, m); T.TravelH = zeros(1, m);
T.BgLeakC = zeros(1, m); T.MnfLimit = zeros(1, m);
for i = 1:m
    d = dmas{i};
    id = str(field(d, 'id'));
    need(~isempty(regexp(id, '^DMA[1-9]$', 'once')), 'DMA id "%s": use DMA1 .. DMA9', id);
    need(~ismember(id, T.DmaId), 'DMA id %s is used twice', id);
    T.DmaId(i) = id; T.DmaNo(i) = double(extractAfter(id, 3));
    T.DmaName(i) = str(field(d, 'name', id));
    T.BaseDemand(i) = rng(d, 'baseDemand', 1, 500, id);
    T.Zdma(i) = rng(d, 'elevation', -20, 40, id);
    T.TravelH(i) = rng(d, 'travelH', 0.1, 24, id);
    T.BgLeakC(i) = rng(d, 'bgLeak', 0, 5, id);
    T.MnfLimit(i) = rng(d, 'mnfLimit', 1, 500, id);
end

T.SegId = strings(1, ns); T.SegDma = zeros(1, ns); T.SegShare = zeros(1, ns);
for s = 1:ns
    g = segs{s};
    id = str(field(g, 'id'));
    need(~isempty(regexp(id, '^S-[A-Z0-9-]{1,10}$', 'once')), 'segment id "%s": use S-<name>, e.g. S-17', id);
    need(~ismember(id, T.SegId), 'segment id %s is used twice', id);
    T.SegId(s) = id;
    k = find(T.DmaId == str(field(g, 'dma')), 1);
    need(~isempty(k), 'segment %s: unknown DMA', id);
    T.SegDma(s) = k;
    T.SegShare(s) = rng(g, 'share', 0, 0.8, id);
end
for i = 1:m
    need(sum(T.SegShare(T.SegDma == i)) <= 0.9, '%s: segments take more than 90 %% of its demand', T.DmaId(i));
end

T.ValveId = strings(1, nv); T.ValveKind = strings(1, nv);
T.ValveFrom = zeros(1, nv); T.ValveTo = zeros(1, nv); T.NormalOpen = false(1, nv);
for k = 1:nv
    v = valves{k};
    id = str(field(v, 'id'));
    need(~isempty(regexp(id, '^V-[A-Z0-9-]{1,12}$', 'once')), 'valve id "%s": use V-<name>, e.g. V-ISO-17', id);
    need(~ismember(id, T.ValveId), 'valve id %s is used twice', id);
    T.ValveId(k) = id;
    kind = str(field(v, 'kind'));
    from = str(field(v, 'from')); to = str(field(v, 'to'));
    T.NormalOpen(k) = logical(field(v, 'normalOpen', true));
    switch kind
        case "inlet"
            need(from == "TRUNK", '%s: an inlet valve is fed from TRUNK', id);
            T.ValveTo(k) = dmaIndex(to, id);
        case "boundary"
            T.ValveFrom(k) = dmaIndex(from, id); T.ValveTo(k) = dmaIndex(to, id);
            need(T.ValveFrom(k) ~= T.ValveTo(k), '%s: a boundary valve joins two different DMAs', id);
        case "isolation"
            T.ValveFrom(k) = dmaIndex(from, id);
            s = find(T.SegId == to, 1);
            need(~isempty(s), '%s: unknown segment %s', id, to);
            need(T.SegDma(s) == T.ValveFrom(k), '%s: segment %s is not in %s', id, to, from);
            T.ValveTo(k) = s;
        otherwise
            error('water:topology', '%s: kind must be inlet, boundary or isolation', id);
    end
    T.ValveKind(k) = kind;
end
T.DmaInlet = zeros(1, m);                       % first inlet valve of each DMA
for i = 1:m
    k = find(T.ValveKind == "inlet" & T.ValveTo == i, 1);
    need(~isempty(k), '%s has no metered inlet valve from the trunk main', T.DmaId(i));
    T.DmaInlet(i) = k;
end
T.SegValves = cell(1, ns);
for s = 1:ns
    T.SegValves{s} = find(T.ValveKind == "isolation" & T.ValveTo == s);
    need(~isempty(T.SegValves{s}), 'segment %s has no isolation valve', T.SegId(s));
end
% fingerprint of the network content (not of its name or version number), so data
% and models can tell which network they came from
e = water_topology_echo(T); e.name = ""; e.version = 0;
j = double(char(jsonencode(e)));
T.Hash = string(lower(dec2hex(mod(sum(j .* mod(1:numel(j), 9973)), 2^32), 8)));

    function k = dmaIndex(id, vid)
        k = find(T.DmaId == id, 1);
        need(~isempty(k), '%s: unknown DMA "%s"', vid, id);
    end
end

% ---------------------------------------------------------------------------
function need(cond, msg, varargin)
if ~cond, error('water:topology', msg, varargin{:}); end
end

function v = field(s, f, default)
if isstruct(s) && isfield(s, f) && ~isempty(s.(f)), v = s.(f);
elseif nargin > 2, v = default;
else, error('water:topology', 'missing "%s"', f);
end
end

function c = cells(x)
if isempty(x), c = {}; elseif iscell(x), c = x(:)'; else, c = num2cell(x(:)'); end
end

function s = str(x)
need(ischar(x) || isstring(x), 'expected text');
s = string(x);
end

function v = num(x)
need(isnumeric(x) && isscalar(x) && isfinite(x), 'expected a number');
v = double(x);
end

function v = rng(s, f, lo, hi, who)
v = num(field(s, f));
need(v >= lo && v <= hi, '%s: %s must be between %g and %g', who, f, lo, hi);
end
