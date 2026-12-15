function water_plc_app(host, port)
% WATER_PLC_APP - Entry point of the compiled soft-PLC (MATLAB Compiler).
%   water_plc_app.exe                     connects to the gateway at 127.0.0.1:5021
%   water_plc_app.exe 127.0.0.1 5023      other host / port
% Runs without a MATLAB licence; needs the free MATLAB Runtime R2026b. plc.stop and
% network.retain.json are read and written in the folder it is started from.
% Build: package_plc_app (see ../scripts/build-packages.ps1).
if nargin < 1, host = "127.0.0.1"; end
if nargin < 2, port = "5021"; end
port = str2double(string(port));
if isnan(port), error("water_plc_app: port must be a number"); end
water_plc_main(string(host), port);
end
