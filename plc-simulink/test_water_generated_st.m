function ok = test_water_generated_st(minutes)
% TEST_WATER_GENERATED_ST - Proves the PLC Coder Structured Text equals the
% MATLAB soft-PLC, scan by scan: generates PLC_Main at the shipping 100 ms scan
% (generate_water_st), records both reference scenarios at 100 ms from the
% MATLAB classes (scripted night, compressed, and the randomized fuzz) and runs
% the ST in st_check.py (a small IEC 61131-3 interpreter, needs Python 3).
%
% The third scenario loads a new network every 8 minutes (8 DMAs / 24 valves, five
% DMAs, two DMAs, the default; water_test_topologies).
%
%   test_water_generated_st        % 30 min of each scenario = 3 x 18000 scans (~6 min)
arguments
    minutes (1,1) double = 30
end
here = fileparts(mfilename('fullpath'));
cd(here);
tmp = fullfile(tempdir, 'water_st_check');
if ~isfolder(tmp), mkdir(tmp); end
files = generate_water_st(0.1, 'generic', fullfile(tmp, 'st'));
st = fullfile(here, files{1});
if ~isfile(st), st = files{1}; end
n = water_test_topologies();
scs = {'fuzz', record_water_fuzz(minutes / 60, 0.1, 2); 'night', record_water_scenario(minutes / 60, 0.1); ...
       'loads', record_water_fuzz(minutes / 60, 0.1, 4, {n.max, n.five, n.min, n.default}, 8 / 60)};
ok = true;
for r = 1:size(scs, 1)
    d = fullfile(tmp, scs{r, 1});  if ~isfolder(d), mkdir(d); end
    writeCsv(scs{r, 2}.U, fullfile(d, 'U.csv'));
    writeCsv(scs{r, 2}.Y, fullfile(d, 'Y.csv'));
    fprintf('\n==== ST vs MATLAB, %s scenario (%d scans of 100 ms) ====\n', scs{r, 1}, size(scs{r, 2}.U, 1));
    [s, o] = system(sprintf('python "%s" fb "%s" "%s" "%s"', fullfile(here, 'st_check.py'), st, ...
        fullfile(d, 'U.csv'), fullfile(d, 'Y.csv')));
    lines = splitlines(o);
    keep = ~cellfun(@(l) ~isempty(regexp(l, '^\S+\s+\d+\s+0\s*$', 'once')), lines);  % hide clean rows
    fprintf('%s\n', strjoin(lines(keep), newline));
    ok = ok && s == 0;
end
if ok, fprintf('\nRESULT: generated ST EQUIVALENT to the MATLAB soft-PLC\n'); else, fprintf('\nRESULT: ST MISMATCH\n'); end
end

function writeCsv(M, f)
fid = fopen(f, 'w');
fprintf(fid, [repmat('%.17g,', 1, size(M, 2) - 1) '%.17g\n'], M.');
fclose(fid);
end
