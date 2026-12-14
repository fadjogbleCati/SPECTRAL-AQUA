function water_plc_stop()
% WATER_PLC_STOP - Ask a running water_plc_main to stop gracefully.
%   Works from any MATLAB session. The PLC picks up the request on its next
%   100 ms scan, stops publishing, and exits.
stopFile = fullfile(fileparts(mfilename("fullpath")), "plc.stop");
fid = fopen(stopFile, "w"); fclose(fid);
fprintf("Stop request written: %s\n", stopFile);
end
