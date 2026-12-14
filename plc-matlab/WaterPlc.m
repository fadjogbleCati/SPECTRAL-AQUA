classdef WaterPlc < handle
    % WATERPLC - The PLC main task: runs the three programs once per scan, in
    %   order, and routes HMI / SPECTRAL commands to the program that owns them.
    %     0. TreatmentPlantController (intake, clarifiers, filters -> clear well R1)
    %     1. QualityController     (dosing; gives the QualityOK permit)
    %     2. PumpStationController (uses QualityOK)
    %     3. NetworkController     (valves, DMA supervision, SPECTRAL write path)
    properties
        Treatment
        Quality
        Station
        Network
        LastCommandOk logical = true
        LastReject string = ""
    end
    properties (Constant)
        TreatmentCmds = ["setTreatmentMode" "setIntake" "setIntakeEnabled" "setIntakeDuty" ...
                         "setClearWellBand" "setCoagDose" "startBackwash" "setFilterEnabled"]
        StationCmds = ["setMode" "setPump" "setPumpEnabled" "setDuty" "setTankBand" "setAssistBand"]
        QualityCmds = ["setDosingMode" "setChlorineSetpoint" "setManualDose"]
        NetworkCmds = ["setValve" "setAuthority" "setClosedLoopAllowed" "remoteValve" ...
                       "confirmRemote" "rollbackRemote" "setBurstAutoIsolate" "setLowPressure" "setMnfLimit"]
        % SPECTRAL may only send these; everything else is local (HMI) only
        RemoteCmds = ["remoteValve" "confirmRemote" "rollbackRemote"]
    end

    methods
        function obj = WaterPlc()
            obj.Treatment = TreatmentPlantController();
            obj.Quality = QualityController();
            obj.Station = PumpStationController();
            obj.Network = NetworkController();
        end

        function scan(obj, in, dt)
            obj.Treatment.scan(in, dt);
            obj.Quality.scan(in, dt);
            in.QualityOK = obj.Quality.QualityOK;
            obj.Station.scan(in, dt);
            obj.Network.scan(in, dt);
        end

        function configureNetwork(obj, T)
            % load a parsed network topology into the programs that depend on it
            obj.Network.configure(T);
            obj.Quality.configure(numel(T.DmaId));
        end

        function out = outputs(obj)
            % field outputs, in the form WaterNetworkPlant.step expects
            T = obj.Treatment;
            out = struct('Pump', obj.Station.Pump, 'ValveOpen', obj.Network.ValveOut, ...
                'DoseMgL', obj.Quality.DoseMgL, 'IntakePump', T.Intake, 'CoagDoseMgL', T.CoagDose, ...
                'BlowDown', T.BlowDown, 'FilterInlet', T.FilterInlet, 'FilterOutlet', T.FilterOutlet, ...
                'FilterWaste', T.FilterWaste, 'FilterWash', T.FilterWash, ...
                'AirBlower', T.AirBlower, 'BwPump', T.BwPump);
        end

        function resetAlarms(obj)
            obj.Treatment.resetAlarms(); obj.Quality.resetAlarms(); obj.Station.resetAlarms(); obj.Network.resetAlarms();
        end

        function ok = applyCommand(obj, c)
            name = string(c.cmd);
            src = "HMI"; if isfield(c, 'source'), src = upper(string(c.source)); end
            obj.LastReject = "";
            if src == "SPECTRAL" && ~ismember(name, obj.RemoteCmds)
                ok = false; obj.LastReject = "not allowed from SPECTRAL";
            elseif name == "resetAlarms"
                obj.resetAlarms(); ok = true;
            elseif ismember(name, obj.TreatmentCmds)
                ok = obj.Treatment.applyCommand(c); obj.LastReject = obj.Treatment.LastReject;
            elseif ismember(name, obj.StationCmds)
                ok = obj.Station.applyCommand(c);
            elseif ismember(name, obj.QualityCmds)
                ok = obj.Quality.applyCommand(c);
            elseif ismember(name, obj.NetworkCmds)
                ok = obj.Network.applyCommand(c); obj.LastReject = obj.Network.LastReject;
            else
                ok = false; obj.LastReject = "unknown command";
            end
            if ~ok && obj.LastReject == "", obj.LastReject = "rejected"; end
            obj.LastCommandOk = ok;
        end
    end
end
