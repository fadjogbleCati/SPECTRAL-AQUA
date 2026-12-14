(* =====================================================================
   WaterNetwork - IEC 61131-3 Structured Text
   Hand-port of the MATLAB soft-PLC (PumpStationController.m,
   QualityController.m, NetworkController.m, WaterPlc.m) for a real PLC
   (CODESYS, TwinCAT; Siemens SCL with minor syntax changes).
   Same logic, same tag names as water_signal_bus.m.
   Call PLC_Main once per cycle from the main task (e.g. 100 ms).

   SPECTRAL write path: SPECTRAL never writes outputs. It writes a request
   into the mailbox (RemoteReq rising edge + RemoteValve/RemoteValue/
   RemoteMode/RemoteReqId), e.g. through an OPC UA method or Modbus block.
   The PLC checks authority, envelope, link, valve health and the Mode 5
   limit, and answers in RemoteAck/RemoteOk/RemoteReason.
   Authority and the Mode 5 envelope are inputs from the local HMI only.
   ===================================================================== *)

(* ------------------------------------------------------------------ *)
FUNCTION_BLOCK FB_PumpStation
VAR_INPUT
    TankLevel     : REAL;                  (* T1.LT01.Level % *)
    ResLevel      : REAL;                  (* R1.LT01.Level % *)
    PumpRunning   : ARRAY[1..2] OF BOOL;   (* PS1.PUn.Running *)
    DischargeBar  : REAL;                  (* PS1.PT01.Pressure *)
    EStop         : BOOL;
    PowerOK       : BOOL := TRUE;
    QualityOK     : BOOL := TRUE;          (* permit from FB_Quality *)
    (* HMI *)
    Mode          : INT := 1;              (* 0=OFF 1=AUTO 2=MANUAL *)
    PumpEnabled   : ARRAY[1..2] OF BOOL := [TRUE, TRUE];
    ManualPump    : ARRAY[1..2] OF BOOL;
    TankStart     : REAL := 45.0;
    TankStop      : REAL := 90.0;
    AssistStart   : REAL := 30.0;
    AssistStop    : REAL := 50.0;
    ResetAlarms   : BOOL;
END_VAR
VAR_OUTPUT
    Pump          : ARRAY[1..2] OF BOOL;   (* PS1.PUn.RunCmd *)
    Duty          : INT := 1;
    AlarmPumpFault: ARRAY[1..2] OF BOOL;
    AlarmResLow   : BOOL;
    AlarmTankHH   : BOOL;
    AlarmDeadHead : BOOL;
    AlarmPowerFail: BOOL;
    QualityHold   : BOOL;
END_VAR
VAR
    tonFb         : ARRAY[1..2] OF TON;
    tonRun        : ARRAY[1..2] OF TON;
    tonOff        : ARRAY[1..2] OF TON;
    tonStagger    : TON;
    tonDeadHead   : TON;
    demand, assistDemand, lastDemand, inhibit, stagger, firstScan : BOOL;
    avail, req, cmd : ARRAY[1..2] OF BOOL;
    lead, lag, i  : INT;
END_VAR
VAR CONSTANT
    TANK_HH : REAL := 97.0;  RES_LOW_TRIP : REAL := 15.0;  RES_LOW_RESET : REAL := 30.0;
    DEAD_HEAD_BAR : REAL := 5.5;
    T_STAGGER : TIME := T#10S;  T_FB : TIME := T#5S;  T_MIN_RUN : TIME := T#120S;
    T_MIN_OFF : TIME := T#60S;  T_DEAD_HEAD : TIME := T#10S;
END_VAR

IF ResetAlarms THEN
    AlarmPumpFault[1] := FALSE; AlarmPumpFault[2] := FALSE; AlarmDeadHead := FALSE;
END_IF;
IF NOT firstScan THEN                          (* pumps have been off long enough at boot *)
    firstScan := TRUE;
    FOR i := 1 TO 2 DO tonOff[i](IN := TRUE, PT := T#0S); END_FOR;
END_IF;

(* ---- 1. Input conditioning / alarms -------------------------------- *)
AlarmPowerFail := NOT PowerOK;
QualityHold := NOT QualityOK;
IF ResLevel < RES_LOW_TRIP THEN AlarmResLow := TRUE;
ELSIF ResLevel > RES_LOW_RESET THEN AlarmResLow := FALSE; END_IF;
IF TankLevel >= TANK_HH THEN AlarmTankHH := TRUE;
ELSIF TankLevel < TankStop THEN AlarmTankHH := FALSE; END_IF;
IF TankLevel < TankStart THEN demand := TRUE;
ELSIF TankLevel >= TankStop THEN demand := FALSE; END_IF;
IF TankLevel < AssistStart THEN assistDemand := TRUE;
ELSIF TankLevel >= AssistStop THEN assistDemand := FALSE; END_IF;

(* ---- 2. Duty / standby ---------------------------------------------- *)
FOR i := 1 TO 2 DO avail[i] := PumpEnabled[i] AND NOT AlarmPumpFault[i]; END_FOR;
IF demand AND NOT lastDemand AND avail[1] AND avail[2] THEN Duty := 3 - Duty; END_IF;
lastDemand := demand;
lead := Duty; lag := 3 - Duty;
IF NOT avail[lead] AND avail[lag] THEN lead := 3 - Duty; lag := Duty; END_IF;   (* failover *)
inhibit := EStop OR Mode = 0 OR AlarmPowerFail OR AlarmResLow OR AlarmTankHH
           OR AlarmDeadHead OR QualityHold;

(* ---- 3. Requests ----------------------------------------------------- *)
req[1] := FALSE; req[2] := FALSE;
IF Mode = 1 THEN
    req[lead] := demand AND avail[lead];
    tonStagger(IN := Pump[lead] AND demand AND assistDemand, PT := T_STAGGER);
    req[lag] := avail[lag] AND demand AND assistDemand AND tonStagger.Q;
ELSE
    tonStagger(IN := FALSE, PT := T_STAGGER);
    IF Mode = 2 THEN
        FOR i := 1 TO 2 DO req[i] := ManualPump[i] AND avail[i]; END_FOR;
    END_IF;
END_IF;

(* ---- 4. Anti-cycling and interlocks ------------------------------- *)
FOR i := 1 TO 2 DO
    IF Mode = 1 THEN
        cmd[i] := (req[i] AND (Pump[i] OR tonOff[i].Q))
                  OR (Pump[i] AND NOT tonRun[i].Q AND avail[i]);
    ELSE
        cmd[i] := req[i];
    END_IF;
    cmd[i] := cmd[i] AND NOT inhibit;
END_FOR;

(* ---- 5. Feedback and dead-head supervision ------------------------- *)
FOR i := 1 TO 2 DO
    tonFb[i](IN := cmd[i] AND NOT PumpRunning[i], PT := T_FB);
    IF tonFb[i].Q THEN AlarmPumpFault[i] := TRUE; cmd[i] := FALSE; END_IF;
END_FOR;
tonDeadHead(IN := (PumpRunning[1] OR PumpRunning[2]) AND DischargeBar > DEAD_HEAD_BAR, PT := T_DEAD_HEAD);
IF tonDeadHead.Q THEN AlarmDeadHead := TRUE; cmd[1] := FALSE; cmd[2] := FALSE; END_IF;

(* ---- 6. Min run / min off, outputs ---------------------------------- *)
FOR i := 1 TO 2 DO
    tonRun[i](IN := cmd[i], PT := T_MIN_RUN);
    tonOff[i](IN := NOT cmd[i], PT := T_MIN_OFF);
    Pump[i] := cmd[i];
END_FOR;
END_FUNCTION_BLOCK

(* ------------------------------------------------------------------ *)
FUNCTION_BLOCK FB_Quality
VAR_INPUT
    PumpFlow      : REAL;                  (* PS1.FT01.Flow m3/h *)
    ClPlant       : REAL;                  (* PS1.AIT01.Cl mg/L *)
    TurbPlant     : REAL;                  (* PS1.AIT02.Turb NTU *)
    ClDma         : ARRAY[1..3] OF REAL;
    TurbDma       : ARRAY[1..3] OF REAL;
    PhDma         : ARRAY[1..3] OF REAL;
    EStop         : BOOL;
    (* HMI *)
    Mode          : INT := 1;              (* 0=OFF 1=AUTO 2=MANUAL *)
    ClSet         : REAL := 0.8;
    ManualDose    : REAL := 0.9;
    ResetAlarms   : BOOL;
    CycleS        : REAL := 0.1;           (* task cycle time [s] *)
END_VAR
VAR_OUTPUT
    DoseMgL       : REAL;                  (* PS1.DP01.DoseSP, flow-paced *)
    QualityOK     : BOOL := TRUE;
    FlowProven    : BOOL;
    AlarmAnalyzer : ARRAY[1..4] OF BOOL;   (* 1 = plant, 2..4 = DMA1..3 *)
    AlarmOverdose : BOOL;
    AlarmPlantTurb: BOOL;
    AlarmClLow    : ARRAY[1..3] OF BOOL;
    AlarmClHigh   : ARRAY[1..3] OF BOOL;
    AlarmTurb     : ARRAY[1..3] OF BOOL;
    AlarmPh       : ARRAY[1..3] OF BOOL;
END_VAR
VAR
    integral, trim, err, dose : REAL;
    hold : BOOL;
    tonFlow, tonOverdose, tonTurb, tonTurbClear : TON;
    tonClLow, tonClHigh, tonTurbD, tonPh : ARRAY[1..3] OF TON;
    i : INT;
END_VAR
VAR CONSTANT
    FF_DOSE : REAL := 0.9;  KP : REAL := 0.6;  TI : REAL := 300.0;  TRIM_MAX : REAL := 1.0;
    DOSE_MAX : REAL := 3.0; FLOW_MIN : REAL := 5.0; CL_HH : REAL := 2.5; TURB_HOLD : REAL := 1.0;
    DMA_CL_LOW : REAL := 0.2; DMA_CL_HIGH : REAL := 2.0; DMA_TURB : REAL := 1.0;
    PH_LOW : REAL := 6.5;   PH_HIGH : REAL := 8.5;    T_DMA : TIME := T#300S;
END_VAR

IF ResetAlarms THEN
    FOR i := 1 TO 4 DO AlarmAnalyzer[i] := FALSE; END_FOR;
    AlarmOverdose := FALSE;
END_IF;

(* ---- 1. Analyzer plausibility ------------------------------------- *)
IF ClPlant < 0.0 OR ClPlant > 5.0 THEN AlarmAnalyzer[1] := TRUE; END_IF;
FOR i := 1 TO 3 DO
    IF ClDma[i] < 0.0 OR ClDma[i] > 5.0 THEN AlarmAnalyzer[i + 1] := TRUE; END_IF;
END_FOR;

(* ---- 2. Flow proving ------------------------------------------------- *)
tonFlow(IN := PumpFlow > FLOW_MIN, PT := T#10S);
FlowProven := tonFlow.Q;

(* ---- 3. PI with feed-forward, anti-windup; hold on analyzer fault --- *)
hold := AlarmAnalyzer[1] OR NOT FlowProven OR Mode <> 1;
err := ClSet - ClPlant;
IF NOT hold THEN
    integral := LIMIT(-TRIM_MAX, integral + KP / TI * err * CycleS, TRIM_MAX);
    trim := LIMIT(-TRIM_MAX, KP * err + integral, TRIM_MAX);
END_IF;
CASE Mode OF
    1: dose := FF_DOSE + trim;
    2: dose := ManualDose;
ELSE
    dose := 0.0;
END_CASE;
tonOverdose(IN := NOT AlarmAnalyzer[1] AND ClPlant > CL_HH, PT := T#60S);
IF tonOverdose.Q THEN AlarmOverdose := TRUE; END_IF;
IF NOT FlowProven OR AlarmOverdose OR EStop THEN dose := 0.0; END_IF;
DoseMgL := LIMIT(0.0, dose, DOSE_MAX);

(* ---- 4. Quality permit for the pump station --------------------- *)
tonTurb(IN := TurbPlant > TURB_HOLD, PT := T#60S);
IF tonTurb.Q THEN AlarmPlantTurb := TRUE; END_IF;
tonTurbClear(IN := TurbPlant < 0.7 * TURB_HOLD, PT := T#120S);
IF tonTurbClear.Q THEN AlarmPlantTurb := FALSE; END_IF;
QualityOK := NOT AlarmPlantTurb;

(* ---- 5. DMA alarms (on-delay set, self-clearing) ------------------- *)
FOR i := 1 TO 3 DO
    tonClLow[i](IN := NOT AlarmAnalyzer[i + 1] AND ClDma[i] < DMA_CL_LOW, PT := T_DMA);
    IF tonClLow[i].Q THEN AlarmClLow[i] := TRUE;
    ELSIF ClDma[i] > DMA_CL_LOW + 0.05 THEN AlarmClLow[i] := FALSE; END_IF;
    tonClHigh[i](IN := NOT AlarmAnalyzer[i + 1] AND ClDma[i] > DMA_CL_HIGH, PT := T_DMA);
    IF tonClHigh[i].Q THEN AlarmClHigh[i] := TRUE;
    ELSIF ClDma[i] < DMA_CL_HIGH - 0.1 THEN AlarmClHigh[i] := FALSE; END_IF;
    tonTurbD[i](IN := TurbDma[i] > DMA_TURB, PT := T_DMA);
    IF tonTurbD[i].Q THEN AlarmTurb[i] := TRUE;
    ELSIF TurbDma[i] < 0.8 * DMA_TURB THEN AlarmTurb[i] := FALSE; END_IF;
    tonPh[i](IN := PhDma[i] < PH_LOW OR PhDma[i] > PH_HIGH, PT := T_DMA);
    IF tonPh[i].Q THEN AlarmPh[i] := TRUE;
    ELSIF PhDma[i] > PH_LOW + 0.1 AND PhDma[i] < PH_HIGH - 0.1 THEN AlarmPh[i] := FALSE; END_IF;
END_FOR;
END_FUNCTION_BLOCK

(* ------------------------------------------------------------------ *)
(* Valves: 1 V-DMA1, 2 V-DMA2, 3 V-DMA3, 4 V-ISO-17, 5 V-ISO-18, 6 V-BYP-23 *)
FUNCTION_BLOCK FB_Network
VAR_INPUT
    ZSO           : ARRAY[1..6] OF BOOL;   (* open limit switches *)
    ZSC           : ARRAY[1..6] OF BOOL;   (* closed limit switches *)
    DmaFlow       : ARRAY[1..3] OF REAL;   (* DMAn.FT01.Flow m3/h *)
    DmaPressBar   : ARRAY[1..3] OF REAL;   (* DMAn.PT01.Pressure *)
    Hour          : REAL;                  (* local time 0..24 *)
    SpectralAlive : BOOL;                  (* heartbeat watchdog from the comms layer *)
    CycleS        : REAL := 0.1;
    (* local HMI only *)
    AuthRemote    : ARRAY[1..6] OF BOOL;   (* TRUE = SPECTRAL may write *)
    AllowClosedLoop : ARRAY[1..6] OF BOOL; (* signed Mode 5 envelope *)
    HmiReq        : BOOL;                  (* rising edge = operator valve command *)
    HmiValve      : INT;
    HmiValue      : BOOL;
    BurstAutoIsolate : ARRAY[1..3] OF BOOL;
    LowPressBar   : REAL := 1.5;
    MnfLimit      : ARRAY[1..3] OF REAL := [20.0, 16.0, 24.0];
    ResetAlarms   : BOOL;
    (* SPECTRAL mailbox *)
    RemoteReq     : BOOL;                  (* rising edge *)
    RemoteCmd     : INT;                   (* 1 = set valve, 2 = confirm, 3 = rollback *)
    RemoteValve   : INT;
    RemoteValue   : BOOL;
    RemoteMode    : INT;                   (* 4 = OperatorApproved, 5 = ClosedLoop *)
    RemoteReqId   : DINT;
END_VAR
VAR_OUTPUT
    ValveOut      : ARRAY[1..6] OF BOOL := [TRUE, TRUE, TRUE, TRUE, TRUE, FALSE];
    CmdSource     : ARRAY[1..6] OF INT;    (* 0 NORMAL 1 HMI 4 Mode4 5 Mode5 6 Mode5 confirmed
                                              7 REVERTED 8 ROLLBACK 9 LOCAL-PROTECT *)
    RevertPending : ARRAY[1..6] OF BOOL;
    ClosedLoopActive : INT;
    RemoteAck     : BOOL;                  (* pulse, one cycle *)
    RemoteOk      : BOOL;
    RemoteReason  : INT;                   (* 0 ok 1 unknown valve 2 authority LOCAL 3 link dead
                                              4 bad mode 5 valve fault 6 busy 7 not in envelope
                                              8 Mode 5 limit 9 nothing to confirm/roll back *)
    RemoteAckId   : DINT;
    AlarmLowPressure : ARRAY[1..3] OF BOOL;
    AlarmBurst    : ARRAY[1..3] OF BOOL;
    AlarmNightFlow: ARRAY[1..3] OF BOOL;
    AlarmPressureSensor : ARRAY[1..3] OF BOOL;
    AlarmValveFault : ARRAY[1..6] OF BOOL;
    AlarmLinkLost : BOOL;
    MnfLast       : ARRAY[1..3] OF REAL;
END_VAR
VAR
    prevCmd       : ARRAY[1..6] OF BOOL;
    moving        : ARRAY[1..6] OF BOOL;
    tonRevert, tonTravel : ARRAY[1..6] OF TON;
    tonGap, tonArm : TON;
    tonLow, tonBurst : ARRAY[1..3] OF TON;
    baseline      : ARRAY[1..3] OF REAL;
    baseInit      : ARRAY[1..3] OF BOOL;
    burstCond     : ARRAY[1..3] OF BOOL;
    mnfAcc        : ARRAY[1..3] OF REAL;
    mnfS          : REAL;
    inMnf, inWin, armed, busy, pendingMove, anyMoving, anyRemote : BOOL;
    hmiEdge, remEdge : R_TRIG;
    tau, alpha    : REAL;
    i, k          : INT;
END_VAR
VAR CONSTANT
    NORMAL_OPEN : ARRAY[1..6] OF BOOL := [TRUE, TRUE, TRUE, TRUE, TRUE, FALSE];
    T_REVERT : TIME := T#900S;  T_TRAVEL : TIME := T#60S;  T_GAP : TIME := T#5S;
    T_LOW : TIME := T#60S;  T_BURST : TIME := T#30S;  T_ARM : TIME := T#600S;
    MAX_CL : INT := 2;  BURST_FACTOR : REAL := 1.3;  BURST_MARGIN : REAL := 20.0;
    BASELINE_TAU : REAL := 900.0;  MNF_START : REAL := 2.0;  MNF_END : REAL := 4.0;
END_VAR

IF ResetAlarms THEN
    FOR i := 1 TO 3 DO
        AlarmBurst[i] := FALSE; AlarmNightFlow[i] := FALSE; AlarmPressureSensor[i] := FALSE;
    END_FOR;
    FOR k := 1 TO 6 DO AlarmValveFault[k] := FALSE; END_FOR;
END_IF;
RemoteAck := FALSE;
pendingMove := FALSE;

(* ---- 1. Link supervision -------------------------------------------- *)
anyRemote := FALSE;
FOR k := 1 TO 6 DO anyRemote := anyRemote OR AuthRemote[k]; END_FOR;
AlarmLinkLost := anyRemote AND NOT SpectralAlive;

(* ---- 2. Mode 5 revert timers ---------------------------------------- *)
FOR k := 1 TO 6 DO
    tonRevert[k](IN := RevertPending[k], PT := T_REVERT);
    IF tonRevert[k].Q THEN
        ValveOut[k] := prevCmd[k]; CmdSource[k] := 7; RevertPending[k] := FALSE;
        tonRevert[k](IN := FALSE, PT := T_REVERT);
    END_IF;
END_FOR;

(* ---- 3. DMA supervision ---------------------------------------------- *)
tonArm(IN := TRUE, PT := T_ARM);
armed := tonArm.Q;
IF armed THEN tau := BASELINE_TAU; ELSE tau := 60.0; END_IF;
alpha := MIN(1.0, CycleS / tau);
FOR i := 1 TO 3 DO
    IF DmaPressBar[i] < -0.5 OR DmaPressBar[i] > 10.5 THEN AlarmPressureSensor[i] := TRUE; END_IF;
    tonLow[i](IN := NOT AlarmPressureSensor[i] AND DmaPressBar[i] < LowPressBar, PT := T_LOW);
    IF tonLow[i].Q THEN AlarmLowPressure[i] := TRUE;
    ELSIF AlarmPressureSensor[i] OR DmaPressBar[i] > LowPressBar + 0.3 THEN AlarmLowPressure[i] := FALSE; END_IF;
    IF NOT baseInit[i] AND DmaFlow[i] > 0.0 THEN baseline[i] := DmaFlow[i]; baseInit[i] := TRUE; END_IF;
    burstCond[i] := armed AND baseInit[i] AND DmaFlow[i] > BURST_FACTOR * baseline[i] + BURST_MARGIN;
    IF baseInit[i] AND (NOT burstCond[i] OR AlarmBurst[i]) THEN
        baseline[i] := baseline[i] + (DmaFlow[i] - baseline[i]) * alpha;
    END_IF;
    tonBurst[i](IN := burstCond[i], PT := T_BURST);
    IF tonBurst[i].Q THEN AlarmBurst[i] := TRUE; END_IF;
    IF AlarmBurst[i] AND BurstAutoIsolate[i] AND ValveOut[i] THEN
        ValveOut[i] := FALSE; CmdSource[i] := 9; RevertPending[i] := FALSE;
    END_IF;
END_FOR;
inWin := Hour >= MNF_START AND Hour < MNF_END;
IF inWin THEN
    FOR i := 1 TO 3 DO mnfAcc[i] := mnfAcc[i] + DmaFlow[i] * CycleS; END_FOR;
    mnfS := mnfS + CycleS;
ELSIF inMnf AND mnfS > 0.0 THEN
    FOR i := 1 TO 3 DO
        MnfLast[i] := mnfAcc[i] / mnfS;
        IF MnfLast[i] > MnfLimit[i] THEN AlarmNightFlow[i] := TRUE; END_IF;
        mnfAcc[i] := 0.0;
    END_FOR;
    mnfS := 0.0;
END_IF;
inMnf := inWin;

(* ---- 4. Valve travel supervision ------------------------------------ *)
anyMoving := FALSE;
FOR k := 1 TO 6 DO
    moving[k] := NOT ((ValveOut[k] AND ZSO[k]) OR (NOT ValveOut[k] AND ZSC[k]));
    tonTravel[k](IN := moving[k] AND NOT AlarmValveFault[k], PT := T_TRAVEL);
    IF tonTravel[k].Q THEN AlarmValveFault[k] := TRUE; END_IF;
    anyMoving := anyMoving OR (moving[k] AND NOT AlarmValveFault[k]);
END_FOR;
busy := anyMoving OR NOT tonGap.Q;

(* ---- 5. Operator command (always allowed: take-over) ------------- *)
hmiEdge(CLK := HmiReq);
IF hmiEdge.Q AND HmiValve >= 1 AND HmiValve <= 6 AND NOT AlarmValveFault[HmiValve] AND NOT busy THEN
    IF ValveOut[HmiValve] <> HmiValue THEN pendingMove := TRUE; END_IF;
    ValveOut[HmiValve] := HmiValue; CmdSource[HmiValve] := 1; RevertPending[HmiValve] := FALSE;
END_IF;

(* ---- 6. SPECTRAL mailbox (Mode 4 / Mode 5) ------------------------ *)
ClosedLoopActive := 0;
FOR k := 1 TO 6 DO
    IF (CmdSource[k] = 5 OR CmdSource[k] = 6) AND ValveOut[k] <> NORMAL_OPEN[k] THEN
        ClosedLoopActive := ClosedLoopActive + 1;
    END_IF;
END_FOR;
remEdge(CLK := RemoteReq);
IF remEdge.Q THEN
    RemoteAck := TRUE; RemoteAckId := RemoteReqId; RemoteReason := 0;
    k := RemoteValve;
    IF k < 1 OR k > 6 THEN RemoteReason := 1;
    ELSIF RemoteCmd = 2 THEN                                   (* confirm Mode 5 action *)
        IF RevertPending[k] THEN RevertPending[k] := FALSE; CmdSource[k] := 6;
        ELSE RemoteReason := 9; END_IF;
    ELSIF RemoteCmd = 3 THEN                                   (* rollback *)
        IF CmdSource[k] < 4 OR CmdSource[k] > 6 THEN RemoteReason := 9;
        ELSIF busy THEN RemoteReason := 6;
        ELSE
            IF ValveOut[k] <> prevCmd[k] THEN pendingMove := TRUE; END_IF;
            ValveOut[k] := prevCmd[k]; CmdSource[k] := 8; RevertPending[k] := FALSE;
        END_IF;
    ELSIF NOT AuthRemote[k] THEN RemoteReason := 2;
    ELSIF NOT SpectralAlive THEN RemoteReason := 3;
    ELSIF RemoteMode <> 4 AND RemoteMode <> 5 THEN RemoteReason := 4;
    ELSIF AlarmValveFault[k] THEN RemoteReason := 5;
    ELSIF busy OR pendingMove THEN RemoteReason := 6;
    ELSIF RemoteMode = 5 AND NOT AllowClosedLoop[k] THEN RemoteReason := 7;
    ELSIF RemoteMode = 5 AND RemoteValue <> NORMAL_OPEN[k] AND ClosedLoopActive >= MAX_CL THEN RemoteReason := 8;
    ELSE
        prevCmd[k] := ValveOut[k];
        IF ValveOut[k] <> RemoteValue THEN pendingMove := TRUE; END_IF;
        ValveOut[k] := RemoteValue; CmdSource[k] := RemoteMode;
        RevertPending[k] := RemoteMode = 5;
        tonRevert[k](IN := FALSE, PT := T_REVERT);
    END_IF;
    RemoteOk := RemoteReason = 0;
END_IF;

(* gap between moves restarts on every new move command *)
tonGap(IN := NOT anyMoving AND NOT pendingMove, PT := T_GAP);
END_FUNCTION_BLOCK

(* ------------------------------------------------------------------ *)
PROGRAM PLC_Main
VAR
    quality : FB_Quality;
    station : FB_PumpStation;
    network : FB_Network;
END_VAR
(* Map the I/O image to the FB inputs in the PLC project (AT %I / %Q or
   the OPC UA address space). Order is fixed: quality -> station -> network. *)
quality();
station(QualityOK := quality.QualityOK);
network();
END_PROGRAM
