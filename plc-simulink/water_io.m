function io = water_io()
% WATER_IO - The I/O image of WaterPLC.slx: root inports (field inputs, HMI
%   configuration and command pulses) and root outports (field outputs, alarms,
%   status), with their widths and which function block uses / drives them.
%   Single source of truth for build_water_plc_model.m (ports) and
%   record_water_scenario.m (how the MATLAB reference is packed into U and Y).
%
%   io.in  : {name, width, fbs}   fbs = function blocks the input is wired to
%   io.out : {fb, name, width, analog}
T = 'T'; Q = 'Q'; S = 'S'; N = 'N';
io.in = {
    % ---- field inputs -------------------------------------------------------------
    'ResLevel',        1, {T, S}        % R1 clear well [%]
    'IntakeRunning',   2, {T}
    'RawFlow',         1, {T}           % [m3/h]
    'RawTurb',         1, {T}           % [NTU]
    'SettledTurb',     1, {T}
    'SludgeLevel',     2, {T}           % [%]
    'FilterHL',        4, {T}           % [m]
    'FilterTurb',      4, {T}           % [NTU]
    'CoagRunning',     1, {T}
    'BlowerRunning',   1, {T}
    'BwPumpRunning',   1, {T}
    'EStop',           1, {T, Q, S}
    'PowerOK',         1, {T, S}
    'ClPlant',         1, {Q}           % [mg/L]
    'TurbPlant',       1, {Q}
    'ClDma',           3, {Q}
    'TurbDma',         3, {Q}
    'PhDma',           3, {Q}
    'PumpFlow',        1, {Q}           % [m3/h]
    'TankLevel',       1, {S}           % [%]
    'PumpRunning',     2, {S}
    'DischargeBar',    1, {S}
    'DmaFlow',         3, {N}
    'DmaPressBar',     3, {N}
    'ValveOpenLS',     6, {N}           % ZSO
    'ValveClosedLS',   6, {N}           % ZSC
    'Hour',            1, {N}
    'LinkAge',         1, {N}           % [s] since the last SPECTRAL heartbeat
    % ---- HMI configuration (held values) ---------------------------------------
    'TMode',           1, {T}           % 0 OFF 1 AUTO 2 MANUAL
    'IntakeEnabled',   2, {T}
    'ManualIntake',    2, {T}
    'CwStart',         1, {T}
    'CwStop',          1, {T}
    'ManualCoagDose',  1, {T}
    'FilterEnabled',   4, {T}
    'QMode',           1, {Q}
    'ClSet',           1, {Q}
    'ManualDose',      1, {Q}
    'SMode',           1, {S}
    'PumpEnabled',     2, {S}
    'ManualPump',      2, {S}
    'TankStart',       1, {S}
    'TankStop',        1, {S}
    'AssistStart',     1, {S}
    'AssistStop',      1, {S}
    'AuthRemote',      6, {N}           % TRUE = REMOTE (SPECTRAL may write)
    'AllowCL',         6, {N}           % signed Mode 5 envelope
    'BurstAutoIsolate',3, {N}
    'LowPressBar',     1, {N}
    'MnfLimit',        3, {N}
    % ---- HMI / SPECTRAL command pulses (one scan) -------------------------------
    'Reset',           1, {T, Q, S, N}  % resetAlarms
    'IntakeDutyCmd',   1, {T}           % setIntakeDuty: 0 none, 1 / 2
    'BwCmd',           4, {T}           % startBackwash (accepted)
    'PumpDutyCmd',     1, {S}           % setDuty: 0 none, 1 / 2
    'MbCmd',           1, {N}           % 0 none 1 setValve 2 remoteValve 3 confirm 4 rollback
    'MbValve',         1, {N}           % 1..6, 0 = unknown
    'MbValue',         1, {N}
    'MbMode',          1, {N}           % 4 OperatorApproved 5 ClosedLoop
    };
io.out = {
    % ---- FB_Treatment ---------------------------------------------------------------
    T, 'Intake',          2, false
    T, 'CoagDose',        1, true
    T, 'BlowDown',        2, false
    T, 'FilterInlet',     4, false
    T, 'FilterOutlet',    4, false
    T, 'FilterWaste',     4, false
    T, 'FilterWash',      4, false
    T, 'AirBlower',       1, false
    T, 'BwPump',          1, false
    T, 'IntakeDuty',      1, false
    T, 'FilterStep',      4, false
    T, 'BwActive',        1, false
    T, 'BwCount',         1, false
    T, 'BwBlocked',       1, false
    T, 'CoagFlowProven',  1, false
    T, 'AlarmIntakeFault',2, false
    T, 'AlarmRawHigh',    1, false
    T, 'AlarmRawAnalyzer',1, false
    T, 'AlarmCoagFault',  1, false
    T, 'AlarmSettledHigh',1, false
    T, 'AlarmSludgeHigh', 2, false
    T, 'AlarmFilterHL',   4, false
    T, 'AlarmBackwashFault',1, false
    T, 'AlarmNoFilter',   1, false
    % ---- FB_Quality -------------------------------------------------------------------
    Q, 'DoseMgL',         1, true
    Q, 'QualityOK',       1, false
    Q, 'DoseFlowProven',  1, false
    Q, 'Trim',            1, true
    Q, 'AlarmAnalyzer',   4, false
    Q, 'AlarmOverdose',   1, false
    Q, 'AlarmPlantTurb',  1, false
    Q, 'AlarmDmaClLow',   3, false
    Q, 'AlarmDmaClHigh',  3, false
    Q, 'AlarmDmaTurb',    3, false
    Q, 'AlarmDmaPh',      3, false
    % ---- FB_PumpStation -------------------------------------------------------------
    S, 'Pump',            2, false
    S, 'PumpDuty',        1, false
    S, 'AlarmPumpFault',  2, false
    S, 'AlarmResLow',     1, false
    S, 'AlarmTankHH',     1, false
    S, 'AlarmDeadHead',   1, false
    S, 'AlarmPowerFail',  1, false
    S, 'QualityHold',     1, false
    % ---- FB_Network --------------------------------------------------------------------
    N, 'ValveOut',        6, false
    N, 'CmdSource',       6, false
    N, 'RevertPending',   6, false
    N, 'ClosedLoopActive',1, false
    N, 'RevertCount',     1, false
    N, 'MbAck',           1, false
    N, 'MbReason',        1, false
    N, 'LinkAlive',       1, false
    N, 'AlarmLinkLost',   1, false
    N, 'AlarmLowPressure',3, false
    N, 'AlarmBurst',      3, false
    N, 'AlarmNightFlow',  3, false
    N, 'AlarmPressureSensor',3, false
    N, 'AlarmValveFault', 6, false
    N, 'MnfLast',         3, true      % -1 = no night yet (NaN in the MATLAB class)
    };
end
