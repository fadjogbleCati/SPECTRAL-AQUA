(*
 *
 * File: WaterPLC_codegen.st
 *
 * IEC 61131-3 Structured Text (ST) code generated for subsystem "WaterPLC_codegen/PLC_Main"
 *
 * Model name                      : WaterPLC_codegen
 * Model version                   : 1.2
 * Model creator                   : arg
 * Model last modified by          : arg
 * Model last modified on          : Mon Dec 14 08:57:25 2026
 * Model sample time               : 0.1s
 * Subsystem name                  : WaterPLC_codegen/PLC_Main
 * Subsystem sample time           : 0.1s
 * Simulink PLC Coder version      : 26.2 (R2026b) 22-May-2026
 * ST code generated on            : Mon Dec 14 08:57:50 2026
 *
 * Target IDE selection            : Generic
 * Test Bench included             : No
 *
 *)
FUNCTION_BLOCK PLC_Main
VAR_INPUT
    ssMethodType: SINT;
    ResLevel: LREAL;
    IntakeRunning: ARRAY [0..1] OF LREAL;
    RawFlow: LREAL;
    RawTurb: LREAL;
    SettledTurb: LREAL;
    SludgeLevel: ARRAY [0..1] OF LREAL;
    FilterHL: ARRAY [0..3] OF LREAL;
    FilterTurb: ARRAY [0..3] OF LREAL;
    CoagRunning: LREAL;
    BlowerRunning: LREAL;
    BwPumpRunning: LREAL;
    EStop: LREAL;
    PowerOK: LREAL;
    ClPlant: LREAL;
    TurbPlant: LREAL;
    ClDma: ARRAY [0..7] OF LREAL;
    TurbDma: ARRAY [0..7] OF LREAL;
    PhDma: ARRAY [0..7] OF LREAL;
    PumpFlow: LREAL;
    TankLevel: LREAL;
    PumpRunning: ARRAY [0..1] OF LREAL;
    DischargeBar: LREAL;
    DmaFlow: ARRAY [0..7] OF LREAL;
    DmaPressBar: ARRAY [0..7] OF LREAL;
    ValveOpenLS: ARRAY [0..23] OF LREAL;
    ValveClosedLS: ARRAY [0..23] OF LREAL;
    Hour: LREAL;
    LinkAge: LREAL;
    TMode: LREAL;
    IntakeEnabled: ARRAY [0..1] OF LREAL;
    ManualIntake: ARRAY [0..1] OF LREAL;
    CwStart: LREAL;
    CwStop: LREAL;
    ManualCoagDose: LREAL;
    FilterEnabled: ARRAY [0..3] OF LREAL;
    QMode: LREAL;
    ClSet: LREAL;
    ManualDose: LREAL;
    SMode: LREAL;
    PumpEnabled: ARRAY [0..1] OF LREAL;
    ManualPump: ARRAY [0..1] OF LREAL;
    TankStart: LREAL;
    TankStop: LREAL;
    AssistStart: LREAL;
    AssistStop: LREAL;
    AuthRemote: ARRAY [0..23] OF LREAL;
    AllowCL: ARRAY [0..23] OF LREAL;
    BurstAutoIsolate: ARRAY [0..7] OF LREAL;
    LowPressBar: LREAL;
    MnfLimit: ARRAY [0..7] OF LREAL;
    DmaEn: ARRAY [0..7] OF LREAL;
    ValveEn: ARRAY [0..23] OF LREAL;
    NormalOpen: ARRAY [0..23] OF LREAL;
    DmaInlet: ARRAY [0..7] OF LREAL;
    NetLoad: LREAL;
    b_Reset: LREAL;
    IntakeDutyCmd: LREAL;
    BwCmd: ARRAY [0..3] OF LREAL;
    PumpDutyCmd: LREAL;
    MbCmd: LREAL;
    MbValve: LREAL;
    MbValue: LREAL;
    MbMode: LREAL;
END_VAR
VAR_OUTPUT
    Intake: ARRAY [0..1] OF BOOL;
    CoagDose: LREAL;
    BlowDown: ARRAY [0..1] OF BOOL;
    FilterInlet: ARRAY [0..3] OF BOOL;
    FilterOutlet: ARRAY [0..3] OF BOOL;
    FilterWaste: ARRAY [0..3] OF BOOL;
    FilterWash: ARRAY [0..3] OF BOOL;
    AirBlower: BOOL;
    BwPump: BOOL;
    IntakeDuty: LREAL;
    FilterStep: ARRAY [0..3] OF LREAL;
    BwActive: LREAL;
    BwCount: LREAL;
    BwBlocked: BOOL;
    CoagFlowProven: BOOL;
    AlarmIntakeFault: ARRAY [0..1] OF BOOL;
    AlarmRawHigh: BOOL;
    AlarmRawAnalyzer: BOOL;
    AlarmCoagFault: BOOL;
    AlarmSettledHigh: BOOL;
    AlarmSludgeHigh: ARRAY [0..1] OF BOOL;
    AlarmFilterHL: ARRAY [0..3] OF BOOL;
    AlarmBackwashFault: BOOL;
    AlarmNoFilter: BOOL;
    DoseMgL: LREAL;
    QualityOK: BOOL;
    DoseFlowProven: BOOL;
    Trim: LREAL;
    AlarmAnalyzer: ARRAY [0..8] OF BOOL;
    AlarmOverdose: BOOL;
    AlarmPlantTurb: BOOL;
    AlarmDmaClLow: ARRAY [0..7] OF BOOL;
    AlarmDmaClHigh: ARRAY [0..7] OF BOOL;
    AlarmDmaTurb: ARRAY [0..7] OF BOOL;
    AlarmDmaPh: ARRAY [0..7] OF BOOL;
    Pump: ARRAY [0..1] OF BOOL;
    PumpDuty: LREAL;
    AlarmPumpFault: ARRAY [0..1] OF BOOL;
    AlarmResLow: BOOL;
    AlarmTankHH: BOOL;
    AlarmDeadHead: BOOL;
    AlarmPowerFail: BOOL;
    QualityHold: BOOL;
    ValveOut: ARRAY [0..23] OF BOOL;
    CmdSource: ARRAY [0..23] OF LREAL;
    RevertPending: ARRAY [0..23] OF BOOL;
    ClosedLoopActive: LREAL;
    RevertCount: LREAL;
    MbAck: BOOL;
    MbReason: LREAL;
    LinkAlive: BOOL;
    AlarmLinkLost: BOOL;
    AlarmLowPressure: ARRAY [0..7] OF BOOL;
    AlarmBurst: ARRAY [0..7] OF BOOL;
    AlarmNightFlow: ARRAY [0..7] OF BOOL;
    AlarmPressureSensor: ARRAY [0..7] OF BOOL;
    AlarmValveFault: ARRAY [0..23] OF BOOL;
    MnfLast: ARRAY [0..7] OF LREAL;
END_VAR
VAR
    i0_FB_Network: FB_Network;
    i0_FB_Quality: FB_Quality;
    i0_FB_PumpStation: FB_PumpStation;
    i0_FB_Treatment: FB_Treatment;
END_VAR
VAR_TEMP
    rtb_analyzers18: ARRAY [0..8] OF BOOL;
END_VAR
CASE ssMethodType OF
    0: 
        (* Outport: '<Root>/ValveOut' incorporates:
         *  Outport: '<Root>/AlarmBurst'
         *  Outport: '<Root>/AlarmLinkLost'
         *  Outport: '<Root>/AlarmLowPressure'
         *  Outport: '<Root>/AlarmNightFlow'
         *  Outport: '<Root>/AlarmPressureSensor'
         *  Outport: '<Root>/AlarmValveFault'
         *  Outport: '<Root>/ClosedLoopActive'
         *  Outport: '<Root>/CmdSource'
         *  Outport: '<Root>/LinkAlive'
         *  Outport: '<Root>/MbAck'
         *  Outport: '<Root>/MbReason'
         *  Outport: '<Root>/MnfLast'
         *  Outport: '<Root>/RevertCount'
         *  Outport: '<Root>/RevertPending' *)
        i0_FB_Network(ssMethodType := 0, DmaFlow := DmaFlow, DmaPressBar := DmaPressBar, ValveOpenLS := ValveOpenLS, ValveClosedLS := ValveClosedLS, Hour := Hour, LinkAge := LinkAge, AuthRemote := AuthRemote, AllowCL := AllowCL, BurstAutoIsolate := BurstAutoIsolate, LowPressBar := LowPressBar, MnfLimit := MnfLimit, DmaEn := DmaEn, ValveEn := ValveEn, NormalOpen := NormalOpen, DmaInlet := DmaInlet, NetLoad := NetLoad, b_Reset := b_Reset, MbCmd := MbCmd, MbValve := MbValve, MbValue := MbValue, MbMode := MbMode);
        (* Outport: '<Root>/DoseMgL' incorporates:
         *  Outport: '<Root>/AlarmDmaClHigh'
         *  Outport: '<Root>/AlarmDmaClLow'
         *  Outport: '<Root>/AlarmDmaPh'
         *  Outport: '<Root>/AlarmDmaTurb'
         *  Outport: '<Root>/AlarmOverdose'
         *  Outport: '<Root>/AlarmPlantTurb'
         *  Outport: '<Root>/DoseFlowProven'
         *  Outport: '<Root>/QualityOK'
         *  Outport: '<Root>/Trim' *)
        i0_FB_Quality(ssMethodType := 0, EStop := EStop, ClPlant := ClPlant, TurbPlant := TurbPlant, ClDma := ClDma, TurbDma := TurbDma, PhDma := PhDma, PumpFlow := PumpFlow, QMode := QMode, ClSet := ClSet, ManualDose := ManualDose, DmaEn := DmaEn, NetLoad := NetLoad, b_Reset := b_Reset);
        (* Outport: '<Root>/QualityOK' incorporates:
         *  Outport: '<Root>/AlarmDeadHead'
         *  Outport: '<Root>/AlarmPowerFail'
         *  Outport: '<Root>/AlarmPumpFault'
         *  Outport: '<Root>/AlarmResLow'
         *  Outport: '<Root>/AlarmTankHH'
         *  Outport: '<Root>/Pump'
         *  Outport: '<Root>/PumpDuty'
         *  Outport: '<Root>/QualityHold' *)
        i0_FB_PumpStation(ssMethodType := 0, ResLevel := ResLevel, EStop := EStop, PowerOK := PowerOK, TankLevel := TankLevel, PumpRunning := PumpRunning, DischargeBar := DischargeBar, SMode := SMode, PumpEnabled := PumpEnabled, ManualPump := ManualPump, TankStart := TankStart, TankStop := TankStop, AssistStart := AssistStart, AssistStop := AssistStop, b_Reset := b_Reset, PumpDutyCmd := PumpDutyCmd, QualityOK := QualityOK);
        (* Outport: '<Root>/Intake' incorporates:
         *  Outport: '<Root>/AirBlower'
         *  Outport: '<Root>/AlarmBackwashFault'
         *  Outport: '<Root>/AlarmCoagFault'
         *  Outport: '<Root>/AlarmFilterHL'
         *  Outport: '<Root>/AlarmIntakeFault'
         *  Outport: '<Root>/AlarmNoFilter'
         *  Outport: '<Root>/AlarmRawAnalyzer'
         *  Outport: '<Root>/AlarmRawHigh'
         *  Outport: '<Root>/AlarmSettledHigh'
         *  Outport: '<Root>/AlarmSludgeHigh'
         *  Outport: '<Root>/BlowDown'
         *  Outport: '<Root>/BwActive'
         *  Outport: '<Root>/BwBlocked'
         *  Outport: '<Root>/BwCount'
         *  Outport: '<Root>/BwPump'
         *  Outport: '<Root>/CoagDose'
         *  Outport: '<Root>/CoagFlowProven'
         *  Outport: '<Root>/FilterInlet'
         *  Outport: '<Root>/FilterOutlet'
         *  Outport: '<Root>/FilterStep'
         *  Outport: '<Root>/FilterWash'
         *  Outport: '<Root>/FilterWaste'
         *  Outport: '<Root>/IntakeDuty' *)
        i0_FB_Treatment(ssMethodType := 0, ResLevel := ResLevel, IntakeRunning := IntakeRunning, RawFlow := RawFlow, RawTurb := RawTurb, SettledTurb := SettledTurb, SludgeLevel := SludgeLevel, FilterHL := FilterHL, FilterTurb := FilterTurb, CoagRunning := CoagRunning, BlowerRunning := BlowerRunning, BwPumpRunning := BwPumpRunning, EStop := EStop, PowerOK := PowerOK, TMode := TMode, IntakeEnabled := IntakeEnabled, ManualIntake := ManualIntake, CwStart := CwStart, CwStop := CwStop, ManualCoagDose := ManualCoagDose, FilterEnabled := FilterEnabled, b_Reset := b_Reset, IntakeDutyCmd := IntakeDutyCmd, BwCmd := BwCmd);
        (* Outport: '<Root>/DoseMgL' incorporates:
         *  Outport: '<Root>/AlarmDmaClHigh'
         *  Outport: '<Root>/AlarmDmaClLow'
         *  Outport: '<Root>/AlarmDmaPh'
         *  Outport: '<Root>/AlarmDmaTurb'
         *  Outport: '<Root>/AlarmOverdose'
         *  Outport: '<Root>/AlarmPlantTurb'
         *  Outport: '<Root>/DoseFlowProven'
         *  Outport: '<Root>/QualityOK'
         *  Outport: '<Root>/Trim' *)
        i0_FB_Quality(ssMethodType := 17, EStop := EStop, ClPlant := ClPlant, TurbPlant := TurbPlant, ClDma := ClDma, TurbDma := TurbDma, PhDma := PhDma, PumpFlow := PumpFlow, QMode := QMode, ClSet := ClSet, ManualDose := ManualDose, DmaEn := DmaEn, NetLoad := NetLoad, b_Reset := b_Reset);
        DoseMgL := i0_FB_Quality.DoseMgL;
        QualityOK := i0_FB_Quality.QualityOK;
        DoseFlowProven := i0_FB_Quality.DoseFlowProven;
        Trim := i0_FB_Quality.Trim;
        rtb_analyzers18 := i0_FB_Quality.AlarmAnalyzer;
        AlarmOverdose := i0_FB_Quality.AlarmOverdose;
        AlarmPlantTurb := i0_FB_Quality.AlarmPlantTurb;
        AlarmDmaClLow := i0_FB_Quality.AlarmDmaClLow;
        AlarmDmaClHigh := i0_FB_Quality.AlarmDmaClHigh;
        AlarmDmaTurb := i0_FB_Quality.AlarmDmaTurb;
        AlarmDmaPh := i0_FB_Quality.AlarmDmaPh;
        (* Outport: '<Root>/QualityOK' incorporates:
         *  Outport: '<Root>/AlarmDeadHead'
         *  Outport: '<Root>/AlarmPowerFail'
         *  Outport: '<Root>/AlarmPumpFault'
         *  Outport: '<Root>/AlarmResLow'
         *  Outport: '<Root>/AlarmTankHH'
         *  Outport: '<Root>/Pump'
         *  Outport: '<Root>/PumpDuty'
         *  Outport: '<Root>/QualityHold' *)
        i0_FB_PumpStation(ssMethodType := 17, ResLevel := ResLevel, EStop := EStop, PowerOK := PowerOK, TankLevel := TankLevel, PumpRunning := PumpRunning, DischargeBar := DischargeBar, SMode := SMode, PumpEnabled := PumpEnabled, ManualPump := ManualPump, TankStart := TankStart, TankStop := TankStop, AssistStart := AssistStart, AssistStop := AssistStop, b_Reset := b_Reset, PumpDutyCmd := PumpDutyCmd, QualityOK := QualityOK);
        Pump := i0_FB_PumpStation.Pump;
        PumpDuty := i0_FB_PumpStation.PumpDuty;
        AlarmPumpFault := i0_FB_PumpStation.AlarmPumpFault;
        AlarmResLow := i0_FB_PumpStation.AlarmResLow;
        AlarmTankHH := i0_FB_PumpStation.AlarmTankHH;
        AlarmDeadHead := i0_FB_PumpStation.AlarmDeadHead;
        AlarmPowerFail := i0_FB_PumpStation.AlarmPowerFail;
        QualityHold := i0_FB_PumpStation.QualityHold;
        (* Outport: '<Root>/Intake' incorporates:
         *  Outport: '<Root>/AirBlower'
         *  Outport: '<Root>/AlarmBackwashFault'
         *  Outport: '<Root>/AlarmCoagFault'
         *  Outport: '<Root>/AlarmFilterHL'
         *  Outport: '<Root>/AlarmIntakeFault'
         *  Outport: '<Root>/AlarmNoFilter'
         *  Outport: '<Root>/AlarmRawAnalyzer'
         *  Outport: '<Root>/AlarmRawHigh'
         *  Outport: '<Root>/AlarmSettledHigh'
         *  Outport: '<Root>/AlarmSludgeHigh'
         *  Outport: '<Root>/BlowDown'
         *  Outport: '<Root>/BwActive'
         *  Outport: '<Root>/BwBlocked'
         *  Outport: '<Root>/BwCount'
         *  Outport: '<Root>/BwPump'
         *  Outport: '<Root>/CoagDose'
         *  Outport: '<Root>/CoagFlowProven'
         *  Outport: '<Root>/FilterInlet'
         *  Outport: '<Root>/FilterOutlet'
         *  Outport: '<Root>/FilterStep'
         *  Outport: '<Root>/FilterWash'
         *  Outport: '<Root>/FilterWaste'
         *  Outport: '<Root>/IntakeDuty' *)
        i0_FB_Treatment(ssMethodType := 17, ResLevel := ResLevel, IntakeRunning := IntakeRunning, RawFlow := RawFlow, RawTurb := RawTurb, SettledTurb := SettledTurb, SludgeLevel := SludgeLevel, FilterHL := FilterHL, FilterTurb := FilterTurb, CoagRunning := CoagRunning, BlowerRunning := BlowerRunning, BwPumpRunning := BwPumpRunning, EStop := EStop, PowerOK := PowerOK, TMode := TMode, IntakeEnabled := IntakeEnabled, ManualIntake := ManualIntake, CwStart := CwStart, CwStop := CwStop, ManualCoagDose := ManualCoagDose, FilterEnabled := FilterEnabled, b_Reset := b_Reset, IntakeDutyCmd := IntakeDutyCmd, BwCmd := BwCmd);
        Intake := i0_FB_Treatment.Intake;
        CoagDose := i0_FB_Treatment.CoagDose;
        BlowDown := i0_FB_Treatment.BlowDown;
        FilterInlet := i0_FB_Treatment.FilterInlet;
        FilterOutlet := i0_FB_Treatment.FilterOutlet;
        FilterWaste := i0_FB_Treatment.FilterWaste;
        FilterWash := i0_FB_Treatment.FilterWash;
        AirBlower := i0_FB_Treatment.AirBlower;
        BwPump := i0_FB_Treatment.BwPump;
        IntakeDuty := i0_FB_Treatment.IntakeDuty;
        FilterStep := i0_FB_Treatment.FilterStep;
        BwActive := i0_FB_Treatment.BwActive;
        BwCount := i0_FB_Treatment.BwCount;
        BwBlocked := i0_FB_Treatment.BwBlocked;
        CoagFlowProven := i0_FB_Treatment.CoagFlowProven;
        AlarmIntakeFault := i0_FB_Treatment.AlarmIntakeFault;
        AlarmRawHigh := i0_FB_Treatment.AlarmRawHigh;
        AlarmRawAnalyzer := i0_FB_Treatment.AlarmRawAnalyzer;
        AlarmCoagFault := i0_FB_Treatment.AlarmCoagFault;
        AlarmSettledHigh := i0_FB_Treatment.AlarmSettledHigh;
        AlarmSludgeHigh := i0_FB_Treatment.AlarmSludgeHigh;
        AlarmFilterHL := i0_FB_Treatment.AlarmFilterHL;
        AlarmBackwashFault := i0_FB_Treatment.AlarmBackwashFault;
        AlarmNoFilter := i0_FB_Treatment.AlarmNoFilter;
    1: 
        (* Outport: '<Root>/ValveOut' incorporates:
         *  Outport: '<Root>/AlarmBurst'
         *  Outport: '<Root>/AlarmLinkLost'
         *  Outport: '<Root>/AlarmLowPressure'
         *  Outport: '<Root>/AlarmNightFlow'
         *  Outport: '<Root>/AlarmPressureSensor'
         *  Outport: '<Root>/AlarmValveFault'
         *  Outport: '<Root>/ClosedLoopActive'
         *  Outport: '<Root>/CmdSource'
         *  Outport: '<Root>/LinkAlive'
         *  Outport: '<Root>/MbAck'
         *  Outport: '<Root>/MbReason'
         *  Outport: '<Root>/MnfLast'
         *  Outport: '<Root>/RevertCount'
         *  Outport: '<Root>/RevertPending' *)
        i0_FB_Network(ssMethodType := 3, DmaFlow := DmaFlow, DmaPressBar := DmaPressBar, ValveOpenLS := ValveOpenLS, ValveClosedLS := ValveClosedLS, Hour := Hour, LinkAge := LinkAge, AuthRemote := AuthRemote, AllowCL := AllowCL, BurstAutoIsolate := BurstAutoIsolate, LowPressBar := LowPressBar, MnfLimit := MnfLimit, DmaEn := DmaEn, ValveEn := ValveEn, NormalOpen := NormalOpen, DmaInlet := DmaInlet, NetLoad := NetLoad, b_Reset := b_Reset, MbCmd := MbCmd, MbValve := MbValve, MbValue := MbValue, MbMode := MbMode);
        ValveOut := i0_FB_Network.ValveOut;
        CmdSource := i0_FB_Network.CmdSource;
        RevertPending := i0_FB_Network.RevertPending;
        ClosedLoopActive := i0_FB_Network.ClosedLoopActive;
        RevertCount := i0_FB_Network.RevertCount;
        MbAck := i0_FB_Network.MbAck;
        MbReason := i0_FB_Network.MbReason;
        LinkAlive := i0_FB_Network.LinkAlive;
        AlarmLinkLost := i0_FB_Network.AlarmLinkLost;
        AlarmLowPressure := i0_FB_Network.AlarmLowPressure;
        AlarmBurst := i0_FB_Network.AlarmBurst;
        AlarmNightFlow := i0_FB_Network.AlarmNightFlow;
        AlarmPressureSensor := i0_FB_Network.AlarmPressureSensor;
        AlarmValveFault := i0_FB_Network.AlarmValveFault;
        MnfLast := i0_FB_Network.MnfLast;
        (* Outport: '<Root>/AlarmAnalyzer' incorporates:
         *  Outport: '<Root>/AlarmDmaClHigh'
         *  Outport: '<Root>/AlarmDmaClLow'
         *  Outport: '<Root>/AlarmDmaPh'
         *  Outport: '<Root>/AlarmDmaTurb'
         *  Outport: '<Root>/AlarmOverdose'
         *  Outport: '<Root>/AlarmPlantTurb'
         *  Outport: '<Root>/DoseFlowProven'
         *  Outport: '<Root>/DoseMgL'
         *  Outport: '<Root>/QualityOK'
         *  Outport: '<Root>/Trim' *)
        i0_FB_Quality(ssMethodType := 3, EStop := EStop, ClPlant := ClPlant, TurbPlant := TurbPlant, ClDma := ClDma, TurbDma := TurbDma, PhDma := PhDma, PumpFlow := PumpFlow, QMode := QMode, ClSet := ClSet, ManualDose := ManualDose, DmaEn := DmaEn, NetLoad := NetLoad, b_Reset := b_Reset);
        DoseMgL := i0_FB_Quality.DoseMgL;
        QualityOK := i0_FB_Quality.QualityOK;
        DoseFlowProven := i0_FB_Quality.DoseFlowProven;
        Trim := i0_FB_Quality.Trim;
        AlarmAnalyzer := i0_FB_Quality.AlarmAnalyzer;
        AlarmOverdose := i0_FB_Quality.AlarmOverdose;
        AlarmPlantTurb := i0_FB_Quality.AlarmPlantTurb;
        AlarmDmaClLow := i0_FB_Quality.AlarmDmaClLow;
        AlarmDmaClHigh := i0_FB_Quality.AlarmDmaClHigh;
        AlarmDmaTurb := i0_FB_Quality.AlarmDmaTurb;
        AlarmDmaPh := i0_FB_Quality.AlarmDmaPh;
        (* Outport: '<Root>/QualityOK' incorporates:
         *  Outport: '<Root>/AlarmDeadHead'
         *  Outport: '<Root>/AlarmPowerFail'
         *  Outport: '<Root>/AlarmPumpFault'
         *  Outport: '<Root>/AlarmResLow'
         *  Outport: '<Root>/AlarmTankHH'
         *  Outport: '<Root>/Pump'
         *  Outport: '<Root>/PumpDuty'
         *  Outport: '<Root>/QualityHold' *)
        i0_FB_PumpStation(ssMethodType := 3, ResLevel := ResLevel, EStop := EStop, PowerOK := PowerOK, TankLevel := TankLevel, PumpRunning := PumpRunning, DischargeBar := DischargeBar, SMode := SMode, PumpEnabled := PumpEnabled, ManualPump := ManualPump, TankStart := TankStart, TankStop := TankStop, AssistStart := AssistStart, AssistStop := AssistStop, b_Reset := b_Reset, PumpDutyCmd := PumpDutyCmd, QualityOK := QualityOK);
        Pump := i0_FB_PumpStation.Pump;
        PumpDuty := i0_FB_PumpStation.PumpDuty;
        AlarmPumpFault := i0_FB_PumpStation.AlarmPumpFault;
        AlarmResLow := i0_FB_PumpStation.AlarmResLow;
        AlarmTankHH := i0_FB_PumpStation.AlarmTankHH;
        AlarmDeadHead := i0_FB_PumpStation.AlarmDeadHead;
        AlarmPowerFail := i0_FB_PumpStation.AlarmPowerFail;
        QualityHold := i0_FB_PumpStation.QualityHold;
        (* Outport: '<Root>/Intake' incorporates:
         *  Outport: '<Root>/AirBlower'
         *  Outport: '<Root>/AlarmBackwashFault'
         *  Outport: '<Root>/AlarmCoagFault'
         *  Outport: '<Root>/AlarmFilterHL'
         *  Outport: '<Root>/AlarmIntakeFault'
         *  Outport: '<Root>/AlarmNoFilter'
         *  Outport: '<Root>/AlarmRawAnalyzer'
         *  Outport: '<Root>/AlarmRawHigh'
         *  Outport: '<Root>/AlarmSettledHigh'
         *  Outport: '<Root>/AlarmSludgeHigh'
         *  Outport: '<Root>/BlowDown'
         *  Outport: '<Root>/BwActive'
         *  Outport: '<Root>/BwBlocked'
         *  Outport: '<Root>/BwCount'
         *  Outport: '<Root>/BwPump'
         *  Outport: '<Root>/CoagDose'
         *  Outport: '<Root>/CoagFlowProven'
         *  Outport: '<Root>/FilterInlet'
         *  Outport: '<Root>/FilterOutlet'
         *  Outport: '<Root>/FilterStep'
         *  Outport: '<Root>/FilterWash'
         *  Outport: '<Root>/FilterWaste'
         *  Outport: '<Root>/IntakeDuty' *)
        i0_FB_Treatment(ssMethodType := 3, ResLevel := ResLevel, IntakeRunning := IntakeRunning, RawFlow := RawFlow, RawTurb := RawTurb, SettledTurb := SettledTurb, SludgeLevel := SludgeLevel, FilterHL := FilterHL, FilterTurb := FilterTurb, CoagRunning := CoagRunning, BlowerRunning := BlowerRunning, BwPumpRunning := BwPumpRunning, EStop := EStop, PowerOK := PowerOK, TMode := TMode, IntakeEnabled := IntakeEnabled, ManualIntake := ManualIntake, CwStart := CwStart, CwStop := CwStop, ManualCoagDose := ManualCoagDose, FilterEnabled := FilterEnabled, b_Reset := b_Reset, IntakeDutyCmd := IntakeDutyCmd, BwCmd := BwCmd);
        Intake := i0_FB_Treatment.Intake;
        CoagDose := i0_FB_Treatment.CoagDose;
        BlowDown := i0_FB_Treatment.BlowDown;
        FilterInlet := i0_FB_Treatment.FilterInlet;
        FilterOutlet := i0_FB_Treatment.FilterOutlet;
        FilterWaste := i0_FB_Treatment.FilterWaste;
        FilterWash := i0_FB_Treatment.FilterWash;
        AirBlower := i0_FB_Treatment.AirBlower;
        BwPump := i0_FB_Treatment.BwPump;
        IntakeDuty := i0_FB_Treatment.IntakeDuty;
        FilterStep := i0_FB_Treatment.FilterStep;
        BwActive := i0_FB_Treatment.BwActive;
        BwCount := i0_FB_Treatment.BwCount;
        BwBlocked := i0_FB_Treatment.BwBlocked;
        CoagFlowProven := i0_FB_Treatment.CoagFlowProven;
        AlarmIntakeFault := i0_FB_Treatment.AlarmIntakeFault;
        AlarmRawHigh := i0_FB_Treatment.AlarmRawHigh;
        AlarmRawAnalyzer := i0_FB_Treatment.AlarmRawAnalyzer;
        AlarmCoagFault := i0_FB_Treatment.AlarmCoagFault;
        AlarmSettledHigh := i0_FB_Treatment.AlarmSettledHigh;
        AlarmSludgeHigh := i0_FB_Treatment.AlarmSludgeHigh;
        AlarmFilterHL := i0_FB_Treatment.AlarmFilterHL;
        AlarmBackwashFault := i0_FB_Treatment.AlarmBackwashFault;
        AlarmNoFilter := i0_FB_Treatment.AlarmNoFilter;
END_CASE;
END_FUNCTION_BLOCK
FUNCTION_BLOCK FB_Network
VAR_INPUT
    ssMethodType: SINT;
    DmaFlow: ARRAY [0..7] OF LREAL;
    DmaPressBar: ARRAY [0..7] OF LREAL;
    ValveOpenLS: ARRAY [0..23] OF LREAL;
    ValveClosedLS: ARRAY [0..23] OF LREAL;
    Hour: LREAL;
    LinkAge: LREAL;
    AuthRemote: ARRAY [0..23] OF LREAL;
    AllowCL: ARRAY [0..23] OF LREAL;
    BurstAutoIsolate: ARRAY [0..7] OF LREAL;
    LowPressBar: LREAL;
    MnfLimit: ARRAY [0..7] OF LREAL;
    DmaEn: ARRAY [0..7] OF LREAL;
    ValveEn: ARRAY [0..23] OF LREAL;
    NormalOpen: ARRAY [0..23] OF LREAL;
    DmaInlet: ARRAY [0..7] OF LREAL;
    NetLoad: LREAL;
    b_Reset: LREAL;
    MbCmd: LREAL;
    MbValve: LREAL;
    MbValue: LREAL;
    MbMode: LREAL;
END_VAR
VAR_OUTPUT
    ValveOut: ARRAY [0..23] OF BOOL;
    CmdSource: ARRAY [0..23] OF LREAL;
    RevertPending: ARRAY [0..23] OF BOOL;
    ClosedLoopActive: LREAL;
    RevertCount: LREAL;
    MbAck: BOOL;
    MbReason: LREAL;
    LinkAlive: BOOL;
    AlarmLinkLost: BOOL;
    AlarmLowPressure: ARRAY [0..7] OF BOOL;
    AlarmBurst: ARRAY [0..7] OF BOOL;
    AlarmNightFlow: ARRAY [0..7] OF BOOL;
    AlarmPressureSensor: ARRAY [0..7] OF BOOL;
    AlarmValveFault: ARRAY [0..23] OF BOOL;
    MnfLast: ARRAY [0..7] OF LREAL;
END_VAR
VAR
    z1linkalive_DSTATE: BOOL;
    z1ET_DSTATE: LREAL;
    z1inwindow_DSTATE: BOOL;
    cmd_not_empty: BOOL;
    etGap: LREAL;
    gapQ: BOOL;
    clActive: LREAL;
    b_revertCount: LREAL;
    reason: LREAL;
    z1windows_DSTATE: LREAL;
    z1baselinevalid_DSTATE: ARRAY [0..7] OF BOOL;
    z1baseline_DSTATE: ARRAY [0..7] OF LREAL;
    z1windowm3_DSTATE: ARRAY [0..7] OF LREAL;
    z1MNFlast_DSTATE: ARRAY [0..7] OF LREAL;
    z1Q_DSTATE: ARRAY [0..7] OF BOOL;
    z1Q_DSTATE_b: ARRAY [0..7] OF BOOL;
    z1ET_DSTATE_g: ARRAY [0..7] OF LREAL;
    z1Q_DSTATE_m: ARRAY [0..7] OF BOOL;
    z1ET_DSTATE_j: ARRAY [0..7] OF LREAL;
    z1Q_DSTATE_o: ARRAY [0..7] OF BOOL;
    src: ARRAY [0..23] OF LREAL;
    pending: ARRAY [0..23] OF BOOL;
    etRevert: ARRAY [0..23] OF LREAL;
    etTravel: ARRAY [0..23] OF LREAL;
    fault: ARRAY [0..23] OF BOOL;
    moving: ARRAY [0..23] OF BOOL;
    cmd: ARRAY [0..23] OF BOOL;
    prevCmd: ARRAY [0..23] OF BOOL;
    i0_ton: ton;
END_VAR
VAR_TEMP
    minV: LREAL;
    b_normalOpen: ARRAY [0..23] OF BOOL;
    inUse: ARRAY [0..23] OF BOOL;
    pendingMove: BOOL;
    known: BOOL;
    anyMoving: BOOL;
    v: BOOL;
    q: BOOL;
    b_q: BOOL;
    b_known: BOOL;
    busy: BOOL;
    k: DINT;
    j: DINT;
    b_k: DINT;
    c_k: DINT;
    d_k: DINT;
    rtb_Compare_os: BOOL;
    rtb_ANDburstcondition: ARRAY [0..7] OF BOOL;
    rtb_z1baselinevalidrestart: ARRAY [0..7] OF LREAL;
    rtb_first: ARRAY [0..7] OF LREAL;
    rtb_NOTR_he: BOOL;
    rtb_IN0: LREAL;
    rtb_AND0204h: BOOL;
    rtb_Compare_gl: ARRAY [0..7] OF BOOL;
    rtb_z1windowsrestart: LREAL;
    rtb_ANDwindowended: BOOL;
    rtb_z1windowm3restart: ARRAY [0..7] OF LREAL;
    rtb_windowend: ARRAY [0..7] OF LREAL;
    rtb_ORvalid: ARRAY [0..7] OF BOOL;
    rtb_ORnotconfirming: ARRAY [0..7] OF BOOL;
    rtb_IN0_ky: ARRAY [0..7] OF LREAL;
    rtb_track: ARRAY [0..7] OF LREAL;
    i: DINT;
    AlarmPressureSensor_0: BOOL;
    rtb_z1baselinevalidrestartv: DINT;
    rtb_ANDburstcondition_0: BOOL;
    rtb_z1windowm3restart_0: LREAL;
    rtb_IN0_tmp_tmp: BOOL;
    temp1: BOOL;
    temp2: BOOL;
    temp3: BOOL;
END_VAR
CASE ssMethodType OF
    0: 
        (* InitializeConditions for UnitDelay: '<S6>/z^-1 link alive' *)
        z1linkalive_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S19>/z^-1 ET' *)
        z1ET_DSTATE := 0.0;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 in window' *)
        z1inwindow_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 window s' *)
        z1windows_DSTATE := 0.0;
        FOR i := 0 TO 7 DO 
            (* InitializeConditions for UnitDelay: '<S7>/z^-1 baseline valid' *)
            z1baselinevalid_DSTATE[i] := FALSE;
            (* InitializeConditions for UnitDelay: '<S7>/z^-1 baseline' *)
            z1baseline_DSTATE[i] := 0.0;
            (* InitializeConditions for UnitDelay: '<S7>/z^-1 window m3' *)
            z1windowm3_DSTATE[i] := 0.0;
            (* InitializeConditions for UnitDelay: '<S7>/z^-1 MNF last' *)
            z1MNFlast_DSTATE[i] := -1.0;
            (* InitializeConditions for UnitDelay: '<S14>/z^-1 Q' *)
            z1Q_DSTATE[i] := FALSE;
            (* InitializeConditions for UnitDelay: '<S15>/z^-1 Q' *)
            z1Q_DSTATE_b[i] := FALSE;
            (* InitializeConditions for UnitDelay: '<S18>/z^-1 ET' *)
            z1ET_DSTATE_g[i] := 0.0;
            (* InitializeConditions for UnitDelay: '<S16>/z^-1 Q' *)
            z1Q_DSTATE_m[i] := FALSE;
            (* InitializeConditions for UnitDelay: '<S20>/z^-1 ET' *)
            z1ET_DSTATE_j[i] := 0.0;
            (* InitializeConditions for UnitDelay: '<S17>/z^-1 Q' *)
            z1Q_DSTATE_o[i] := FALSE;
        END_FOR;
        (* SystemInitialize for MATLAB Function: '<S8>/Valve command mailbox' *)
        cmd_not_empty := FALSE;
        b_revertCount := 0.0;
        reason := 0.0;
        (* SystemInitialize for MATLAB Function: '<S8>/Valve command mailbox' *)
        FOR i := 0 TO 23 DO 
            src[i] := 0.0;
            pending[i] := FALSE;
            etRevert[i] := 0.0;
            etTravel[i] := 0.0;
            fault[i] := FALSE;
            moving[i] := FALSE;
        END_FOR;
        etGap := 5.0;
        gapQ := TRUE;
        clActive := 0.0;
    3: 
        (* Logic: '<S6>/ANY REMOTE' *)
        rtb_AND0204h := AuthRemote[0] <> 0.0;
        FOR i := 0 TO 22 DO 
            rtb_AND0204h := rtb_AND0204h OR (AuthRemote[i + 1] <> 0.0);
        END_FOR;
        (* RelationalOperator: '<S9>/Compare' incorporates:
         *  Constant: '<S9>/Constant' *)
        LinkAlive := LinkAge < 10.0;
        (* Logic: '<S6>/AND remote, link dead' incorporates:
         *  Logic: '<S6>/ANY REMOTE'
         *  Logic: '<S6>/NOT alive' *)
        AlarmLinkLost := rtb_AND0204h AND ( NOT LinkAlive);
        (* RelationalOperator: '<S23>/Compare' incorporates:
         *  Constant: '<S23>/Constant' *)
        rtb_Compare_os := NetLoad <> 0.0;
        (* Switch: '<S7>/z^-1 baseline valid restart?' incorporates:
         *  Product: '<S18>/IN ? : 0' *)
        (* Logic: '<S7>/AND burst condition' *)
        (* Switch: '<S7>/first?' *)
        FOR i := 0 TO 7 DO 
            (* Switch: '<S7>/z^-1 baseline valid restart?' incorporates:
             *  Constant: '<S7>/z^-1 baseline valid ic'
             *  UnitDelay: '<S7>/z^-1 baseline valid' *)
            IF rtb_Compare_os THEN 
                rtb_z1baselinevalidrestartv := 0;
                rtb_z1baselinevalidrestart[i] := 0.0;
            ELSE 
                rtb_z1baselinevalidrestartv := BOOL_TO_DINT(z1baselinevalid_DSTATE[i]);
                rtb_z1baselinevalidrestart[i] := DINT_TO_LREAL(rtb_z1baselinevalidrestartv);
            END_IF;
            (* End of Switch: '<S7>/z^-1 baseline valid restart?' *)
            
            (* RelationalOperator: '<S13>/Compare' *)
            rtb_IN0 := DmaFlow[i];
            (* Logic: '<S7>/AND first reading' incorporates:
             *  Constant: '<S13>/Constant'
             *  Logic: '<S7>/NOT valid'
             *  RelationalOperator: '<S13>/Compare' *)
            rtb_ANDburstcondition_0 := (rtb_z1baselinevalidrestartv = 0) AND (rtb_IN0 > 0.0);
            rtb_ANDburstcondition[i] := rtb_ANDburstcondition_0;
            (* UnitDelay: '<S7>/z^-1 baseline' *)
            rtb_first[i] := z1baseline_DSTATE[i];
            (* Switch: '<S7>/z^-1 baseline restart?' incorporates:
             *  Constant: '<S7>/z^-1 baseline ic' *)
            IF rtb_Compare_os THEN 
                rtb_first[i] := 0.0;
            END_IF;
            (* End of Switch: '<S7>/z^-1 baseline restart?' *)
            
            (* Switch: '<S7>/first?' *)
            IF rtb_ANDburstcondition_0 THEN 
                rtb_first[i] := rtb_IN0;
            END_IF;
            (* End of Switch: '<S7>/first?' *)
        END_FOR;
        (* Logic: '<S19>/NOT R' incorporates:
         *  Logic: '<S7>/OR low cleared' *)
        rtb_IN0_tmp_tmp :=  NOT rtb_Compare_os;
        (* Product: '<S19>/IN ? : 0' incorporates:
         *  Constant: '<S19>/dt'
         *  Constant: '<S7>/PT 600 s'
         *  DataTypeConversion: '<S19>/BOOL_TO_REAL not R'
         *  Logic: '<S19>/NOT R'
         *  MinMax: '<S19>/MIN PT'
         *  Product: '<S19>/reset'
         *  Sum: '<S19>/ET + dt'
         *  UnitDelay: '<S19>/z^-1 ET' *)
        rtb_IN0 := MIN((z1ET_DSTATE * BOOL_TO_LREAL(rtb_IN0_tmp_tmp)) + 0.1, 600.0);
        (* Logic: '<S19>/AND Q' incorporates:
         *  Constant: '<S7>/PT 600 s'
         *  RelationalOperator: '<S19>/ET >= PT' *)
        rtb_NOTR_he := rtb_IN0 >= 600.0;
        (* Switch: '<S7>/armed?' incorporates:
         *  Constant: '<S7>/tau 60'
         *  Constant: '<S7>/tau 900' *)
        IF rtb_NOTR_he THEN 
            ClosedLoopActive := 900.0;
        ELSE 
            ClosedLoopActive := 60.0;
        END_IF;
        (* End of Switch: '<S7>/armed?' *)
        
        (* MinMax: '<S7>/MIN 1' incorporates:
         *  Constant: '<S7>/Ts'
         *  Product: '<S7>/Ts div tau' *)
        minV := 0.1 / ClosedLoopActive;
        (* Logic: '<S7>/AND 02-04 h' incorporates:
         *  Constant: '<S21>/Constant'
         *  Constant: '<S22>/Constant'
         *  RelationalOperator: '<S21>/Compare'
         *  RelationalOperator: '<S22>/Compare' *)
        rtb_AND0204h := (Hour >= 2.0) AND (Hour < 4.0);
        (* RelationalOperator: '<S10>/Compare' *)
        (* RelationalOperator: '<S10>/Compare' incorporates:
         *  Constant: '<S10>/Constant' *)
        FOR i := 0 TO 7 DO 
            rtb_Compare_gl[i] := DmaEn[i] <> 0.0;
        END_FOR;
        (* End of RelationalOperator: '<S10>/Compare' *)
        
        (* Switch: '<S7>/z^-1 in window restart?' incorporates:
         *  Constant: '<S7>/z^-1 in window ic'
         *  Constant: '<S7>/z^-1 window s ic'
         *  Switch: '<S7>/z^-1 window s restart?'
         *  UnitDelay: '<S7>/z^-1 in window'
         *  UnitDelay: '<S7>/z^-1 window s' *)
        IF rtb_Compare_os THEN 
            ClosedLoopActive := 0.0;
            rtb_z1windowsrestart := 0.0;
        ELSE 
            ClosedLoopActive := BOOL_TO_LREAL(z1inwindow_DSTATE);
            rtb_z1windowsrestart := z1windows_DSTATE;
        END_IF;
        (* End of Switch: '<S7>/z^-1 in window restart?' *)
        
        (* Logic: '<S7>/AND window ended' incorporates:
         *  Constant: '<S24>/Constant'
         *  Logic: '<S7>/NOT in window'
         *  RelationalOperator: '<S24>/Compare' *)
        rtb_ANDwindowended := (( NOT rtb_AND0204h) AND (ClosedLoopActive <> 0.0)) AND (rtb_z1windowsrestart > 0.0);
        (* Switch: '<S7>/z^-1 window m3 restart?' incorporates:
         *  Sum: '<S7>/base + step' *)
        (* Switch: '<S7>/window end?' *)
        (* Logic: '<S7>/OR valid' *)
        FOR i := 0 TO 7 DO 
            (* Switch: '<S7>/z^-1 window m3 restart?' incorporates:
             *  Constant: '<S7>/z^-1 window m3 ic'
             *  UnitDelay: '<S7>/z^-1 window m3' *)
            IF rtb_Compare_os THEN 
                rtb_z1windowm3restart_0 := 0.0;
                rtb_z1windowm3restart[i] := 0.0;
            ELSE 
                rtb_z1windowm3restart_0 := z1windowm3_DSTATE[i];
                rtb_z1windowm3restart[i] := rtb_z1windowm3restart_0;
            END_IF;
            (* End of Switch: '<S7>/z^-1 window m3 restart?' *)
            
            (* Switch: '<S7>/window end?' incorporates:
             *  Product: '<S7>/average'
             *  Switch: '<S7>/z^-1 MNF last restart?' *)
            IF rtb_ANDwindowended THEN 
                rtb_windowend[i] := rtb_z1windowm3restart_0 / rtb_z1windowsrestart;
            ELSIF rtb_Compare_os THEN 
                (* Switch: '<S7>/z^-1 MNF last restart?' incorporates:
                 *  Constant: '<S7>/z^-1 MNF last ic' *)
                rtb_windowend[i] := -1.0;
            ELSE 
                (* Switch: '<S7>/z^-1 MNF last restart?' incorporates:
                 *  UnitDelay: '<S7>/z^-1 MNF last' *)
                rtb_windowend[i] := z1MNFlast_DSTATE[i];
            END_IF;
            (* End of Switch: '<S7>/window end?' *)
            
            (* Logic: '<S7>/OR valid' *)
            rtb_ANDburstcondition_0 := (rtb_z1baselinevalidrestart[i] <> 0.0) OR rtb_ANDburstcondition[i];
            rtb_ORvalid[i] := rtb_ANDburstcondition_0;
            (* Logic: '<S7>/AND burst condition' incorporates:
             *  Constant: '<S7>/margin 20'
             *  Gain: '<S7>/x 1.3'
             *  RelationalOperator: '<S7>/Q > threshold'
             *  Sum: '<S7>/1.3 x base + 20' *)
            rtb_ANDburstcondition[i] := ((rtb_Compare_gl[i] AND rtb_NOTR_he) AND rtb_ANDburstcondition_0) AND (DmaFlow[i] > ((1.3 * rtb_first[i]) + 20.0));
        END_FOR;
        (* Logic: '<S14>/NOT R' incorporates:
         *  Logic: '<S7>/OR reset or new network' *)
        rtb_NOTR_he := (b_Reset = 0.0) AND ( NOT rtb_Compare_os);
        FOR i := 0 TO 7 DO 
            (* Logic: '<S7>/AND PT fault' *)
            rtb_ANDburstcondition_0 := rtb_Compare_gl[i];
            (* RelationalOperator: '<S12>/Compare' *)
            rtb_z1windowm3restart_0 := DmaPressBar[i];
            (* Logic: '<S14>/OR set' incorporates:
             *  Constant: '<S11>/Constant'
             *  Constant: '<S12>/Constant'
             *  Logic: '<S14>/AND hold'
             *  Logic: '<S7>/AND PT fault'
             *  Logic: '<S7>/AND PT in range'
             *  Logic: '<S7>/NOT in range'
             *  RelationalOperator: '<S11>/Compare'
             *  RelationalOperator: '<S12>/Compare'
             *  UnitDelay: '<S14>/z^-1 Q' *)
            AlarmPressureSensor_0 := (rtb_ANDburstcondition_0 AND ((rtb_z1windowm3restart_0 < -0.5) OR (rtb_z1windowm3restart_0 > 10.5))) OR (z1Q_DSTATE[i] AND rtb_NOTR_he);
            AlarmPressureSensor[i] := AlarmPressureSensor_0;
            (* Logic: '<S7>/NOT PT fault' *)
            AlarmPressureSensor_0 :=  NOT AlarmPressureSensor_0;
            AlarmNightFlow[i] := AlarmPressureSensor_0;
            (* Logic: '<S7>/AND low pressure' incorporates:
             *  RelationalOperator: '<S7>/P < limit' *)
            AlarmLowPressure[i] := (rtb_ANDburstcondition_0 AND AlarmPressureSensor_0) AND (rtb_z1windowm3restart_0 < LowPressBar);
        END_FOR;
        (* Logic: '<S7>/OR not confirming' *)
        (* Switch: '<S7>/z^-1 baseline valid restart?' incorporates:
         *  Product: '<S18>/IN ? : 0' *)
        FOR i := 0 TO 7 DO 
            (* Logic: '<S15>/AND hold' incorporates:
             *  Logic: '<S15>/NOT R'
             *  UnitDelay: '<S15>/z^-1 Q' *)
            AlarmPressureSensor_0 := z1Q_DSTATE_b[i] AND rtb_NOTR_he;
            (* Logic: '<S7>/NOT burst cond' *)
            rtb_ANDburstcondition_0 := rtb_ANDburstcondition[i];
            (* Logic: '<S7>/OR not confirming' incorporates:
             *  Logic: '<S7>/NOT burst cond' *)
            rtb_ORnotconfirming[i] := ( NOT rtb_ANDburstcondition_0) OR AlarmPressureSensor_0;
            (* Product: '<S18>/IN ? : 0' incorporates:
             *  Constant: '<S18>/dt'
             *  Constant: '<S7>/PT 30 s'
             *  DataTypeConversion: '<S18>/BOOL_TO_REAL IN'
             *  DataTypeConversion: '<S18>/BOOL_TO_REAL not R'
             *  Logic: '<S15>/NOT R'
             *  MinMax: '<S18>/MIN PT'
             *  Product: '<S18>/reset'
             *  Sum: '<S18>/ET + dt'
             *  UnitDelay: '<S18>/z^-1 ET' *)
            rtb_z1windowm3restart_0 := MIN((z1ET_DSTATE_g[i] * BOOL_TO_LREAL(rtb_NOTR_he)) + 0.1, 30.0) * BOOL_TO_LREAL(rtb_ANDburstcondition_0);
            rtb_z1baselinevalidrestart[i] := rtb_z1windowm3restart_0;
            (* Logic: '<S15>/OR set' incorporates:
             *  Constant: '<S7>/PT 30 s'
             *  Logic: '<S18>/AND Q'
             *  RelationalOperator: '<S18>/ET >= PT' *)
            AlarmBurst[i] := (rtb_ANDburstcondition_0 AND (rtb_z1windowm3restart_0 >= 30.0)) OR AlarmPressureSensor_0;
            (* DataTypeConversion: '<S20>/BOOL_TO_REAL IN' *)
            MnfLast[i] := BOOL_TO_LREAL(AlarmLowPressure[i]);
        END_FOR;
        (* Product: '<S20>/IN ? : 0' *)
        FOR i := 0 TO 7 DO 
            (* Product: '<S20>/IN ? : 0' incorporates:
             *  Constant: '<S20>/dt'
             *  Constant: '<S7>/PT 60 s'
             *  DataTypeConversion: '<S19>/BOOL_TO_REAL not R'
             *  Logic: '<S19>/NOT R'
             *  MinMax: '<S20>/MIN PT'
             *  Product: '<S20>/reset'
             *  Sum: '<S20>/ET + dt'
             *  UnitDelay: '<S20>/z^-1 ET' *)
            rtb_z1windowm3restart_0 := MIN((z1ET_DSTATE_j[i] * BOOL_TO_LREAL(rtb_IN0_tmp_tmp)) + 0.1, 60.0) * MnfLast[i];
            rtb_IN0_ky[i] := rtb_z1windowm3restart_0;
            (* Logic: '<S16>/OR set' incorporates:
             *  Constant: '<S7>/+0.3'
             *  Constant: '<S7>/PT 60 s'
             *  Logic: '<S16>/AND hold'
             *  Logic: '<S16>/NOT R'
             *  Logic: '<S20>/AND Q'
             *  Logic: '<S7>/NOT P ok'
             *  Logic: '<S7>/OR low cleared'
             *  RelationalOperator: '<S20>/ET >= PT'
             *  RelationalOperator: '<S7>/P > limit + 0.3'
             *  Sum: '<S7>/limit + 0.3'
             *  UnitDelay: '<S16>/z^-1 Q' *)
            AlarmLowPressure[i] := (AlarmLowPressure[i] AND (rtb_z1windowm3restart_0 >= 60.0)) OR (z1Q_DSTATE_m[i] AND ((rtb_IN0_tmp_tmp AND AlarmNightFlow[i]) AND (DmaPressBar[i] <= (LowPressBar + 0.3))));
            (* Logic: '<S17>/OR set' incorporates:
             *  Logic: '<S17>/AND hold'
             *  Logic: '<S7>/AND MNF > limit'
             *  RelationalOperator: '<S7>/MNF > limit'
             *  UnitDelay: '<S17>/z^-1 Q' *)
            AlarmNightFlow[i] := ((rtb_Compare_gl[i] AND rtb_ANDwindowended) AND (rtb_windowend[i] > MnfLimit[i])) OR (z1Q_DSTATE_o[i] AND rtb_NOTR_he);
            (* Switch: '<S7>/acc?' incorporates:
             *  Switch: '<S7>/clear acc?' *)
            IF rtb_AND0204h THEN 
                (* Update for UnitDelay: '<S7>/z^-1 window m3' incorporates:
                 *  Gain: '<S7>/x dt'
                 *  Sum: '<S7>/acc + Q dt' *)
                z1windowm3_DSTATE[i] := (0.1 * DmaFlow[i]) + rtb_z1windowm3restart[i];
            ELSIF rtb_ANDwindowended THEN 
                (* Update for UnitDelay: '<S7>/z^-1 window m3' incorporates:
                 *  Constant: '<S7>/zero'
                 *  Switch: '<S7>/clear acc?' *)
                z1windowm3_DSTATE[i] := 0.0;
            ELSE 
                (* Update for UnitDelay: '<S7>/z^-1 window m3' incorporates:
                 *  Switch: '<S7>/clear acc?' *)
                z1windowm3_DSTATE[i] := rtb_z1windowm3restart[i];
            END_IF;
            (* End of Switch: '<S7>/acc?' *)
            
            (* Sum: '<S7>/base + step' incorporates:
             *  MinMax: '<S7>/MIN 1'
             *  Product: '<S7>/(Q - base) x alpha'
             *  Sum: '<S7>/Q - base' *)
            rtb_z1windowm3restart_0 := rtb_first[i];
            rtb_z1windowm3restart[i] := ((DmaFlow[i] - rtb_z1windowm3restart_0) * minV) + rtb_z1windowm3restart_0;
        END_FOR;
        (* Switch: '<S7>/count?' incorporates:
         *  Switch: '<S7>/clear s?' *)
        IF rtb_AND0204h THEN 
            (* Update for UnitDelay: '<S7>/z^-1 window s' incorporates:
             *  Constant: '<S7>/Ts'
             *  Sum: '<S7>/s + dt' *)
            z1windows_DSTATE := rtb_z1windowsrestart + 0.1;
        ELSIF rtb_ANDwindowended THEN 
            (* Update for UnitDelay: '<S7>/z^-1 window s' incorporates:
             *  Constant: '<S7>/zero'
             *  Switch: '<S7>/clear s?' *)
            z1windows_DSTATE := 0.0;
        ELSE 
            (* Update for UnitDelay: '<S7>/z^-1 window s' incorporates:
             *  Switch: '<S7>/clear s?' *)
            z1windows_DSTATE := rtb_z1windowsrestart;
        END_IF;
        (* End of Switch: '<S7>/count?' *)
        (* Switch: '<S7>/track?' *)
        FOR i := 0 TO 7 DO 
            (* Switch: '<S7>/slot in use?' incorporates:
             *  Constant: '<S7>/no night' *)
            IF rtb_Compare_gl[i] THEN 
                MnfLast[i] := rtb_windowend[i];
            ELSE 
                MnfLast[i] := -1.0;
            END_IF;
            (* End of Switch: '<S7>/slot in use?' *)
            
            (* Switch: '<S7>/track?' incorporates:
             *  Logic: '<S7>/AND track' *)
            IF rtb_ORvalid[i] AND rtb_ORnotconfirming[i] THEN 
                rtb_track[i] := rtb_z1windowm3restart[i];
            ELSE 
                rtb_track[i] := rtb_first[i];
            END_IF;
            (* End of Switch: '<S7>/track?' *)
        END_FOR;
        (* MF_VALVE_MAILBOX - Network program, valve part (NetworkController.m): *)
        (* 1. command mailbox, evaluated against the state at the end of the last scan *)
        (* (= applyCommand between two scans): operator setValve, SPECTRAL remoteValve *)
        (* (Mode 4 OperatorApproved / Mode 5 ClosedLoop), confirmRemote, rollbackRemote; *)
        (* 2. Mode 5 revert timers;  3. local burst auto-isolation; *)
        (* 4. valve travel supervision and the gap between moves;  5. ClosedLoopActive. *)
        (* Fixed sizes: 24 valve slots, 8 DMA slots. The loaded network says which slots *)
        (* are in use (ValveEn, DmaEn), each valve's normal position and each DMA's inlet *)
        (* valve (DmaInlet). NetLoad (loadNetwork) restarts the valves at their normal *)
        (* position, like NetworkController.configure; the revert counter is kept. *)
        (* Body of the 'Valve command mailbox' MATLAB Function block in WaterPLC.slx. *)
        (* MbCmd: 0 none, 1 setValve (HMI), 2 remoteValve, 3 confirmRemote, 4 rollbackRemote *)
        (* MbValve: valve slot 1..24 (0 or an unused slot = unknown valve) *)
        (* MbMode: 4 OperatorApproved, 5 ClosedLoop (anything else = bad mode) *)
        (* CmdSource: 0 NORMAL 1 HMI 4 OperatorApproved 5 ClosedLoop 6 ClosedLoopConfirmed *)
        (* 7 REVERTED 8 ROLLBACK 9 LOCAL-PROTECT *)
        (* MbReason: 0 ok 1 unknown valve 2 authority LOCAL 3 link not alive 4 bad mode *)
        (* 5 valve fault 6 another valve is moving 7 not in Mode 5 envelope *)
        (* 8 Mode 5 limit reached 9 nothing to confirm / roll back *)
        (* MATLAB Function 'PLC_Main/FB_Network/S3 Valve command mailbox/Valve command mailbox': '<S25>:1' *)
        (* '<S25>:1:24' NV = 24; *)
        (* '<S25>:1:24' ND = 8; *)
        (* '<S25>:1:25' T_REVERT = 900; *)
        (* '<S25>:1:25' T_TRAVEL = 60; *)
        (* '<S25>:1:25' T_GAP = 5; *)
        (* '<S25>:1:25' MAX_CL = 2; *)
        (* '<S25>:1:26' normalOpen = NormalOpen ~= 0; *)
        (* '<S25>:1:26' inUse = ValveEn ~= 0; *)
        (* MATLAB Function: '<S8>/Valve command mailbox' incorporates:
         *  Constant: '<S8>/Ts'
         *  UnitDelay: '<S6>/z^-1 link alive' *)
        FOR i := 0 TO 23 DO 
            b_normalOpen[i] := NormalOpen[i] <> 0.0;
            inUse[i] := ValveEn[i] <> 0.0;
        END_FOR;
        (* '<S25>:1:29' if isempty(cmd) *)
        IF  NOT cmd_not_empty THEN 
            (* '<S25>:1:30' revertCount = 0; *)
            (* '<S25>:1:30' reason = 0; *)
            (* '<S25>:1:31' cmd = normalOpen; *)
            cmd_not_empty := TRUE;
            (* '<S25>:1:31' src = zeros(1, NV); *)
            (* '<S25>:1:31' prevCmd = normalOpen; *)
            FOR i := 0 TO 23 DO 
                cmd[i] := b_normalOpen[i];
                prevCmd[i] := b_normalOpen[i];
            END_FOR;
            (* '<S25>:1:31' pending = false(1, NV); *)
            (* '<S25>:1:32' etRevert = zeros(1, NV); *)
            (* '<S25>:1:32' etTravel = zeros(1, NV); *)
            (* '<S25>:1:32' fault = false(1, NV); *)
            (* '<S25>:1:32' moving = false(1, NV); *)
            (* '<S25>:1:33' etGap = T_GAP; *)
            (* '<S25>:1:33' gapQ = true; *)
            (* '<S25>:1:33' clActive = 0; *)
        END_IF;
        (* '<S25>:1:35' if NetLoad *)
        IF rtb_Compare_os THEN 
            (* a new network: restart (NetworkController.configure) *)
            (* '<S25>:1:36' cmd = normalOpen; *)
            (* '<S25>:1:36' src = zeros(1, NV); *)
            (* '<S25>:1:36' prevCmd = normalOpen; *)
            (* '<S25>:1:36' pending = false(1, NV); *)
            (* '<S25>:1:37' etRevert = zeros(1, NV); *)
            (* '<S25>:1:37' etTravel = zeros(1, NV); *)
            (* '<S25>:1:37' fault = false(1, NV); *)
            (* '<S25>:1:37' moving = false(1, NV); *)
            FOR i := 0 TO 23 DO 
                rtb_Compare_os := b_normalOpen[i];
                cmd[i] := rtb_Compare_os;
                src[i] := 0.0;
                prevCmd[i] := rtb_Compare_os;
                pending[i] := FALSE;
                etRevert[i] := 0.0;
                etTravel[i] := 0.0;
                fault[i] := FALSE;
                moving[i] := FALSE;
            END_FOR;
            (* '<S25>:1:38' etGap = T_GAP; *)
            etGap := 5.0;
            (* '<S25>:1:38' gapQ = true; *)
            gapQ := TRUE;
            (* '<S25>:1:38' clActive = 0; *)
            clActive := 0.0;
        END_IF;
        (* '<S25>:1:40' pendingMove = false; *)
        pendingMove := FALSE;
        (* ---- alarm reset (HMI, before the scan) ------------------------------------------ *)
        (* '<S25>:1:43' if Reset *)
        IF b_Reset <> 0.0 THEN 
            (* '<S25>:1:44' for k = 1:NV *)
            FOR k := 0 TO 23 DO 
                (* '<S25>:1:44' , *)
                (* '<S25>:1:44' fault(k) = false; *)
                fault[k] := FALSE;
                (* '<S25>:1:44' etTravel(k) = 0; *)
                etTravel[k] := 0.0;
            END_FOR;
        END_IF;
        (* ---- 1. command mailbox --------------------------------------------------------- *)
        (* '<S25>:1:48' MbAck = MbCmd >= 1 && MbCmd <= 4; *)
        IF (MbCmd >= 1.0) AND (MbCmd <= 4.0) THEN 
            MbAck := TRUE;
        ELSE 
            MbAck := FALSE;
        END_IF;
        (* '<S25>:1:49' if MbAck *)
        IF MbAck THEN 
            (* '<S25>:1:50' k = MbValve; *)
            (* '<S25>:1:50' r = 0; *)
            reason := 0.0;
            (* '<S25>:1:51' known = k >= 1 && k <= NV && k == floor(k); *)
            IF (MbValve >= 1.0) AND (MbValve <= 24.0) THEN 
                IF MbValve = rt_floord(u := MbValve) THEN 
                    b_known := TRUE;
                ELSE 
                    b_known := FALSE;
                END_IF;
            ELSE 
                b_known := FALSE;
            END_IF;
            known := b_known;
            (* '<S25>:1:52' if known *)
            IF b_known THEN 
                (* '<S25>:1:52' , *)
                (* '<S25>:1:52' known = inUse(k); *)
                known := inUse[TRUNC(MbValve) - 1];
            END_IF;
            (* '<S25>:1:53' anyMoving = false; *)
            anyMoving := FALSE;
            (* '<S25>:1:54' for j = 1:NV *)
            FOR j := 0 TO 23 DO 
                (* '<S25>:1:55' if moving(j) && ~fault(j) *)
                IF moving[j] THEN 
                    IF  NOT fault[j] THEN 
                        (* '<S25>:1:55' , *)
                        (* '<S25>:1:55' anyMoving = true; *)
                        anyMoving := TRUE;
                    END_IF;
                END_IF;
            END_FOR;
            (* '<S25>:1:57' busy = anyMoving || ~gapQ; *)
            IF anyMoving OR ( NOT gapQ) THEN 
                busy := TRUE;
            ELSE 
                busy := FALSE;
            END_IF;
            (* '<S25>:1:58' if MbCmd == 1 *)
            IF MbCmd = 1.0 THEN 
                (* operator (local HMI) *)
                (* '<S25>:1:59' if ~known *)
                IF  NOT known THEN 
                    (* '<S25>:1:59' , *)
                    (* '<S25>:1:59' r = 1; *)
                    reason := 1.0;
                ELSIF fault[TRUNC(MbValve) - 1] THEN 
                    (* '<S25>:1:60' elseif fault(k) *)
                    (* '<S25>:1:60' , *)
                    (* '<S25>:1:60' r = 5; *)
                    reason := 5.0;
                ELSIF busy THEN 
                    (* '<S25>:1:61' elseif busy *)
                    (* '<S25>:1:61' , *)
                    (* '<S25>:1:61' r = 6; *)
                    reason := 6.0;
                ELSE 
                    (* '<S25>:1:62' else *)
                    (* '<S25>:1:63' v = MbValue ~= 0; *)
                    v := MbValue <> 0.0;
                    (* '<S25>:1:64' if cmd(k) ~= v *)
                    IF cmd[TRUNC(MbValve) - 1] <> v THEN 
                        (* '<S25>:1:64' , *)
                        (* '<S25>:1:64' pendingMove = true; *)
                        pendingMove := TRUE;
                    END_IF;
                    (* '<S25>:1:65' cmd(k) = v; *)
                    cmd[TRUNC(MbValve) - 1] := v;
                    (* '<S25>:1:65' src(k) = 1; *)
                    src[TRUNC(MbValve) - 1] := 1.0;
                    (* '<S25>:1:65' pending(k) = false; *)
                    pending[TRUNC(MbValve) - 1] := FALSE;
                END_IF;
            ELSIF MbCmd = 2.0 THEN 
                (* '<S25>:1:67' elseif MbCmd == 2 *)
                (* SPECTRAL Mode 4 / Mode 5 *)
                (* '<S25>:1:68' v = MbValue ~= 0; *)
                v := MbValue <> 0.0;
                (* '<S25>:1:69' if ~known *)
                IF  NOT known THEN 
                    (* '<S25>:1:69' , *)
                    (* '<S25>:1:69' r = 1; *)
                    reason := 1.0;
                ELSIF AuthRemote[TRUNC(MbValve) - 1] = 0.0 THEN 
                    (* '<S25>:1:70' elseif ~AuthRemote(k) *)
                    (* '<S25>:1:70' , *)
                    (* '<S25>:1:70' r = 2; *)
                    reason := 2.0;
                ELSIF  NOT z1linkalive_DSTATE THEN 
                    (* '<S25>:1:71' elseif ~LinkAlivePrev *)
                    (* '<S25>:1:71' , *)
                    (* '<S25>:1:71' r = 3; *)
                    reason := 3.0;
                ELSIF (MbMode <> 4.0) AND (MbMode <> 5.0) THEN 
                    (* '<S25>:1:72' elseif MbMode ~= 4 && MbMode ~= 5 *)
                    (* '<S25>:1:72' , *)
                    (* '<S25>:1:72' r = 4; *)
                    reason := 4.0;
                ELSIF fault[TRUNC(MbValve) - 1] THEN 
                    (* '<S25>:1:73' elseif fault(k) *)
                    (* '<S25>:1:73' , *)
                    (* '<S25>:1:73' r = 5; *)
                    reason := 5.0;
                ELSIF busy THEN 
                    (* '<S25>:1:74' elseif busy *)
                    (* '<S25>:1:74' , *)
                    (* '<S25>:1:74' r = 6; *)
                    reason := 6.0;
                ELSE 
                    temp1 := FALSE;
                    temp2 := FALSE;
                    IF MbMode = 5.0 THEN 
                        IF AllowCL[TRUNC(MbValve) - 1] = 0.0 THEN 
                            (* '<S25>:1:75' elseif MbMode == 5 && ~AllowCL(k) *)
                            (* '<S25>:1:75' , *)
                            (* '<S25>:1:75' r = 7; *)
                            reason := 7.0;
                        ELSE 
                            temp2 := TRUE;
                        END_IF;
                    ELSE 
                        temp2 := TRUE;
                    END_IF;
                    IF temp2 THEN 
                        IF MbMode = 5.0 THEN 
                            IF b_normalOpen[TRUNC(MbValve) - 1] <> v THEN 
                                IF clActive >= 2.0 THEN 
                                    (* '<S25>:1:76' elseif MbMode == 5 && v ~= normalOpen(k) && clActive >= MAX_CL *)
                                    (* '<S25>:1:76' , *)
                                    (* '<S25>:1:76' r = 8; *)
                                    reason := 8.0;
                                ELSE 
                                    temp1 := TRUE;
                                END_IF;
                            ELSE 
                                temp1 := TRUE;
                            END_IF;
                        ELSE 
                            temp1 := TRUE;
                        END_IF;
                    END_IF;
                    IF temp1 THEN 
                        (* '<S25>:1:77' else *)
                        (* '<S25>:1:78' prevCmd(k) = cmd(k); *)
                        rtb_NOTR_he := cmd[TRUNC(MbValve) - 1];
                        prevCmd[TRUNC(MbValve) - 1] := rtb_NOTR_he;
                        (* '<S25>:1:79' if cmd(k) ~= v *)
                        IF rtb_NOTR_he <> v THEN 
                            (* '<S25>:1:79' , *)
                            (* '<S25>:1:79' pendingMove = true; *)
                            pendingMove := TRUE;
                        END_IF;
                        (* '<S25>:1:80' cmd(k) = v; *)
                        cmd[TRUNC(MbValve) - 1] := v;
                        (* '<S25>:1:80' src(k) = MbMode; *)
                        src[TRUNC(MbValve) - 1] := MbMode;
                        (* '<S25>:1:81' pending(k) = MbMode == 5; *)
                        pending[TRUNC(MbValve) - 1] := MbMode = 5.0;
                        (* '<S25>:1:82' etRevert(k) = 0; *)
                        etRevert[TRUNC(MbValve) - 1] := 0.0;
                    END_IF;
                END_IF;
            ELSIF MbCmd = 3.0 THEN 
                (* '<S25>:1:84' elseif MbCmd == 3 *)
                (* confirm a Mode 5 action *)
                (* '<S25>:1:85' if ~known *)
                IF  NOT known THEN 
                    (* '<S25>:1:85' , *)
                    (* '<S25>:1:85' r = 9; *)
                    reason := 9.0;
                ELSIF  NOT pending[TRUNC(MbValve) - 1] THEN 
                    (* '<S25>:1:86' elseif ~pending(k) *)
                    (* '<S25>:1:86' , *)
                    (* '<S25>:1:86' r = 9; *)
                    reason := 9.0;
                ELSE 
                    (* '<S25>:1:87' else *)
                    (* '<S25>:1:88' pending(k) = false; *)
                    pending[TRUNC(MbValve) - 1] := FALSE;
                    (* '<S25>:1:88' src(k) = 6; *)
                    src[TRUNC(MbValve) - 1] := 6.0;
                END_IF;
            ELSE 
                (* '<S25>:1:90' else *)
                (* roll back a remote action *)
                (* '<S25>:1:91' if ~known *)
                IF  NOT known THEN 
                    (* '<S25>:1:91' , *)
                    (* '<S25>:1:91' r = 9; *)
                    reason := 9.0;
                ELSIF src[TRUNC(MbValve) - 1] < 4.0 THEN 
                    (* '<S25>:1:92' elseif src(k) < 4 || src(k) > 6 *)
                    (* '<S25>:1:92' , *)
                    (* '<S25>:1:92' r = 9; *)
                    reason := 9.0;
                ELSIF src[TRUNC(MbValve) - 1] > 6.0 THEN 
                    (* '<S25>:1:92' elseif src(k) < 4 || src(k) > 6 *)
                    (* '<S25>:1:92' , *)
                    (* '<S25>:1:92' r = 9; *)
                    reason := 9.0;
                ELSIF busy THEN 
                    (* '<S25>:1:93' elseif busy *)
                    (* '<S25>:1:93' , *)
                    (* '<S25>:1:93' r = 6; *)
                    reason := 6.0;
                ELSE 
                    (* '<S25>:1:94' else *)
                    (* '<S25>:1:95' v = prevCmd(k); *)
                    (* '<S25>:1:96' if cmd(k) ~= v *)
                    rtb_NOTR_he := prevCmd[TRUNC(MbValve) - 1];
                    IF cmd[TRUNC(MbValve) - 1] <> rtb_NOTR_he THEN 
                        (* '<S25>:1:96' , *)
                        (* '<S25>:1:96' pendingMove = true; *)
                        pendingMove := TRUE;
                    END_IF;
                    (* '<S25>:1:97' cmd(k) = v; *)
                    cmd[TRUNC(MbValve) - 1] := rtb_NOTR_he;
                    (* '<S25>:1:97' src(k) = 8; *)
                    src[TRUNC(MbValve) - 1] := 8.0;
                    (* '<S25>:1:97' pending(k) = false; *)
                    pending[TRUNC(MbValve) - 1] := FALSE;
                END_IF;
            END_IF;
            (* '<S25>:1:100' reason = r; *)
        END_IF;
        (* ---- 2. Mode 5 revert timers ------------------------------------------------------- *)
        (* '<S25>:1:104' for k = 1:NV *)
        FOR b_k := 0 TO 23 DO 
            (* '<S25>:1:105' [etRevert(k), q] = ton(etRevert(k), pending(k), T_REVERT, Ts); *)
            i0_ton(et := etRevert[b_k], in := pending[b_k], pt := 900.0, b_dt := 0.1);
            q := i0_ton.q;
            (* '<S25>:1:106' if q *)
            IF q THEN 
                (* '<S25>:1:107' cmd(k) = prevCmd(k); *)
                cmd[b_k] := prevCmd[b_k];
                (* '<S25>:1:107' src(k) = 7; *)
                src[b_k] := 7.0;
                (* '<S25>:1:107' pending(k) = false; *)
                pending[b_k] := FALSE;
                (* '<S25>:1:108' revertCount = revertCount + 1; *)
                b_revertCount := b_revertCount + 1.0;
                (* '<S25>:1:108' etRevert(k) = 0; *)
                etRevert[b_k] := 0.0;
            END_IF;
        END_FOR;
        (* ---- 3. local burst auto-isolation (off by default) ------------------------------- *)
        (* '<S25>:1:113' for i = 1:ND *)
        FOR i := 0 TO 7 DO 
            (* '<S25>:1:114' k = DmaInlet(i); *)
            (* '<S25>:1:115' if DmaEn(i) ~= 0 && k >= 1 && k <= NV && k == floor(k) *)
            IF DmaEn[i] <> 0.0 THEN 
                minV := DmaInlet[i];
                IF minV >= 1.0 THEN 
                    IF minV <= 24.0 THEN 
                        IF minV = rt_floord(u := minV) THEN 
                            (* '<S25>:1:116' if BurstAlarm(i) && BurstAutoIsolate(i) && cmd(k) *)
                            IF AlarmBurst[i] THEN 
                                IF BurstAutoIsolate[i] <> 0.0 THEN 
                                    IF cmd[TRUNC(minV) - 1] THEN 
                                        (* '<S25>:1:117' cmd(k) = false; *)
                                        cmd[TRUNC(minV) - 1] := FALSE;
                                        (* '<S25>:1:117' src(k) = 9; *)
                                        src[TRUNC(minV) - 1] := 9.0;
                                        (* '<S25>:1:117' pending(k) = false; *)
                                        pending[TRUNC(minV) - 1] := FALSE;
                                    END_IF;
                                END_IF;
                            END_IF;
                        END_IF;
                    END_IF;
                END_IF;
            END_IF;
        END_FOR;
        (* ---- 4. valve travel supervision --------------------------------------------------- *)
        (* '<S25>:1:123' anyMoving = false; *)
        anyMoving := FALSE;
        (* '<S25>:1:124' for k = 1:NV *)
        FOR c_k := 0 TO 23 DO 
            (* '<S25>:1:125' moving(k) = inUse(k) && ~((cmd(k) && ZSO(k)) || (~cmd(k) && ZSC(k))); *)
            IF inUse[c_k] THEN 
                rtb_Compare_os := cmd[c_k];
                temp1 := FALSE;
                temp2 := FALSE;
                temp3 := FALSE;
                IF rtb_Compare_os THEN 
                    IF ValveOpenLS[c_k] <> 0.0 THEN 
                        temp1 := TRUE;
                    ELSE 
                        temp3 := TRUE;
                    END_IF;
                ELSE 
                    temp3 := TRUE;
                END_IF;
                IF temp3 THEN 
                    IF  NOT rtb_Compare_os THEN 
                        IF ValveClosedLS[c_k] <> 0.0 THEN 
                            temp1 := TRUE;
                        ELSE 
                            temp2 := TRUE;
                        END_IF;
                    ELSE 
                        temp2 := TRUE;
                    END_IF;
                END_IF;
                IF temp2 THEN 
                    rtb_NOTR_he := TRUE;
                    moving[c_k] := TRUE;
                END_IF;
                IF temp1 THEN 
                    rtb_NOTR_he := FALSE;
                    moving[c_k] := FALSE;
                END_IF;
            ELSE 
                rtb_NOTR_he := FALSE;
                moving[c_k] := FALSE;
            END_IF;
            (* unused slots never move *)
            (* '<S25>:1:126' [etTravel(k), q] = ton(etTravel(k), moving(k) && ~fault(k), T_TRAVEL, Ts); *)
            IF rtb_NOTR_he THEN 
                IF  NOT fault[c_k] THEN 
                    rtb_Compare_os := TRUE;
                ELSE 
                    rtb_Compare_os := FALSE;
                END_IF;
            ELSE 
                rtb_Compare_os := FALSE;
            END_IF;
            i0_ton(et := etTravel[c_k], in := rtb_Compare_os, pt := 60.0, b_dt := 0.1);
            b_q := i0_ton.q;
            (* '<S25>:1:127' if q *)
            IF b_q THEN 
                (* '<S25>:1:127' , *)
                (* '<S25>:1:127' fault(k) = true; *)
                fault[c_k] := TRUE;
            END_IF;
            (* '<S25>:1:128' if moving(k) && ~fault(k) *)
            IF rtb_NOTR_he THEN 
                IF  NOT fault[c_k] THEN 
                    (* '<S25>:1:128' , *)
                    (* '<S25>:1:128' anyMoving = true; *)
                    anyMoving := TRUE;
                END_IF;
            END_IF;
        END_FOR;
        (* the gap restarts on every new move command, then counts while no valve is moving *)
        (* '<S25>:1:131' [etGap, gapQ] = ton(etGap, ~anyMoving && ~pendingMove, T_GAP, Ts); *)
        IF ( NOT anyMoving) AND ( NOT pendingMove) THEN 
            rtb_Compare_os := TRUE;
        ELSE 
            rtb_Compare_os := FALSE;
        END_IF;
        i0_ton(et := etGap, in := rtb_Compare_os, pt := 5.0, b_dt := 0.1);
        gapQ := i0_ton.q;
        (* ---- 5. outputs -------------------------------------------------------------------- *)
        (* '<S25>:1:134' clActive = 0; *)
        clActive := 0.0;
        (* '<S25>:1:135' for k = 1:NV *)
        (* '<S25>:1:138' ValveOut = cmd; *)
        (* '<S25>:1:138' CmdSource = src; *)
        (* '<S25>:1:138' RevertPending = pending; *)
        (* '<S25>:1:138' ClosedLoopActive = clActive; *)
        (* '<S25>:1:139' RevertCount = revertCount; *)
        RevertCount := b_revertCount;
        (* '<S25>:1:139' ValveFault = fault; *)
        (* MATLAB Function: '<S8>/Valve command mailbox' *)
        FOR d_k := 0 TO 23 DO 
            (* '<S25>:1:136' if (src(k) == 5 || src(k) == 6) && cmd(k) ~= normalOpen(k) *)
            minV := src[d_k];
            temp1 := FALSE;
            IF minV = 5.0 THEN 
                temp1 := TRUE;
            ELSIF minV = 6.0 THEN 
                temp1 := TRUE;
            END_IF;
            IF temp1 THEN 
                IF cmd[d_k] <> b_normalOpen[d_k] THEN 
                    (* '<S25>:1:136' , *)
                    (* '<S25>:1:136' clActive = clActive + 1; *)
                    clActive := clActive + 1.0;
                END_IF;
            END_IF;
            ValveOut[d_k] := cmd[d_k];
            CmdSource[d_k] := minV;
            RevertPending[d_k] := pending[d_k];
            AlarmValveFault[d_k] := fault[d_k];
        END_FOR;
        ClosedLoopActive := clActive;
        (* '<S25>:1:139' MbReason = reason; *)
        MbReason := reason;
        (* Update for UnitDelay: '<S6>/z^-1 link alive' *)
        z1linkalive_DSTATE := LinkAlive;
        (* Update for UnitDelay: '<S19>/z^-1 ET' *)
        z1ET_DSTATE := rtb_IN0;
        (* Update for UnitDelay: '<S7>/z^-1 in window' *)
        z1inwindow_DSTATE := rtb_AND0204h;
        FOR i := 0 TO 7 DO 
            (* Update for UnitDelay: '<S7>/z^-1 baseline valid' *)
            z1baselinevalid_DSTATE[i] := rtb_ORvalid[i];
            (* Update for UnitDelay: '<S7>/z^-1 baseline' *)
            z1baseline_DSTATE[i] := rtb_track[i];
            (* Update for UnitDelay: '<S7>/z^-1 MNF last' *)
            z1MNFlast_DSTATE[i] := rtb_windowend[i];
            (* Update for UnitDelay: '<S14>/z^-1 Q' *)
            z1Q_DSTATE[i] := AlarmPressureSensor[i];
            (* Update for UnitDelay: '<S15>/z^-1 Q' *)
            z1Q_DSTATE_b[i] := AlarmBurst[i];
            (* Update for UnitDelay: '<S18>/z^-1 ET' *)
            z1ET_DSTATE_g[i] := rtb_z1baselinevalidrestart[i];
            (* Update for UnitDelay: '<S16>/z^-1 Q' *)
            z1Q_DSTATE_m[i] := AlarmLowPressure[i];
            (* Update for UnitDelay: '<S20>/z^-1 ET' *)
            z1ET_DSTATE_j[i] := rtb_IN0_ky[i];
            (* Update for UnitDelay: '<S17>/z^-1 Q' *)
            z1Q_DSTATE_o[i] := AlarmNightFlow[i];
        END_FOR;
END_CASE;
END_FUNCTION_BLOCK
FUNCTION rt_floord: LREAL
VAR_INPUT
    u: LREAL;
END_VAR
rt_floord := DINT_TO_LREAL(TRUNC(u));
IF u = rt_floord THEN 
    rt_floord := u;
ELSIF u < 0.0 THEN 
    rt_floord := rt_floord - 1.0;
END_IF;
END_FUNCTION
FUNCTION_BLOCK ton
VAR_INPUT
    in: BOOL;
    pt: LREAL;
    b_dt: LREAL;
END_VAR
VAR_OUTPUT
    q: BOOL;
END_VAR
VAR_IN_OUT
    et: LREAL;
END_VAR
(* '<S25>:1:144' if in *)
IF in THEN 
    (* '<S25>:1:144' , *)
    (* '<S25>:1:144' et = min(et + dt, pt); *)
    et := MIN(et + b_dt, pt);
ELSE 
    (* '<S25>:1:144' else *)
    (* '<S25>:1:144' , *)
    (* '<S25>:1:144' et = 0; *)
    et := 0.0;
END_IF;
(* '<S25>:1:145' q = in && et >= pt; *)
IF in AND (et >= pt) THEN 
    q := TRUE;
ELSE 
    q := FALSE;
END_IF;
END_FUNCTION_BLOCK
FUNCTION_BLOCK FB_Quality
VAR_INPUT
    ssMethodType: SINT;
    EStop: LREAL;
    ClPlant: LREAL;
    TurbPlant: LREAL;
    ClDma: ARRAY [0..7] OF LREAL;
    TurbDma: ARRAY [0..7] OF LREAL;
    PhDma: ARRAY [0..7] OF LREAL;
    PumpFlow: LREAL;
    QMode: LREAL;
    ClSet: LREAL;
    ManualDose: LREAL;
    DmaEn: ARRAY [0..7] OF LREAL;
    NetLoad: LREAL;
    b_Reset: LREAL;
END_VAR
VAR_OUTPUT
    DoseMgL: LREAL;
    QualityOK: BOOL;
    DoseFlowProven: BOOL;
    Trim: LREAL;
    AlarmAnalyzer: ARRAY [0..8] OF BOOL;
    AlarmOverdose: BOOL;
    AlarmPlantTurb: BOOL;
    AlarmDmaClLow: ARRAY [0..7] OF BOOL;
    AlarmDmaClHigh: ARRAY [0..7] OF BOOL;
    AlarmDmaTurb: ARRAY [0..7] OF BOOL;
    AlarmDmaPh: ARRAY [0..7] OF BOOL;
END_VAR
VAR
    z1Q_DSTATE_md: BOOL;
    z1trim_DSTATE: LREAL;
    z1turbidityalarm_DSTATE: BOOL;
    z1Q_DSTATE: BOOL;
    z1ET_DSTATE: LREAL;
    z1ET_DSTATE_l: LREAL;
    z1ET_DSTATE_k: LREAL;
    z1ET_DSTATE_f: LREAL;
    z1integral_DSTATE: LREAL;
    NOTR: BOOL := TRUE;
    NOTR_m: BOOL := TRUE;
    NOTR_l: BOOL := TRUE;
    BOOL_TO_REALnotR: LREAL := 1.0;
    BOOL_TO_REALnotR_n: LREAL := 1.0;
    BOOL_TO_REALnotR_nz: LREAL := 1.0;
    z1Q_DSTATE_m: ARRAY [0..7] OF BOOL;
    z1Q_DSTATE_l: ARRAY [0..7] OF BOOL;
    z1ET_DSTATE_p: ARRAY [0..7] OF LREAL;
    z1Q_DSTATE_g: ARRAY [0..7] OF BOOL;
    z1ET_DSTATE_h: ARRAY [0..7] OF LREAL;
    z1Q_DSTATE_a: ARRAY [0..7] OF BOOL;
    z1ET_DSTATE_a: ARRAY [0..7] OF LREAL;
    z1Q_DSTATE_j: ARRAY [0..7] OF BOOL;
    z1ET_DSTATE_j: ARRAY [0..7] OF LREAL;
END_VAR
VAR_TEMP
    rtb_ANDturb1: ARRAY [0..7] OF BOOL;
    rtb_ORset_j: BOOL;
    rtb_NOTR_d: BOOL;
    rtb_ORset_lz: ARRAY [0..7] OF BOOL;
    rtb_IN0: LREAL;
    rtb_IN0_je: LREAL;
    rtb_errorSPPV: LREAL;
    rtb_IN0_a: LREAL;
    rtb_IN0_kj: ARRAY [0..7] OF LREAL;
    rtb_IN0_e: ARRAY [0..7] OF LREAL;
    rtb_IN0_np: ARRAY [0..7] OF LREAL;
    i: DINT;
    PhDma_0: LREAL;
    rtb_ANDturb1_0: BOOL;
    ClDma_0: LREAL;
    rtb_NOTR_h_tmp: BOOL;
    temp2: LREAL;
    temp3: LREAL;
    temp4: LREAL;
END_VAR
CASE ssMethodType OF
    0: 
        (* InitializeConditions for UnitDelay: '<S61>/z^-1 Q' *)
        z1Q_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S62>/z^-1 ET' *)
        z1ET_DSTATE := 0.0;
        (* InitializeConditions for UnitDelay: '<S69>/z^-1 ET' *)
        z1ET_DSTATE_l := 0.0;
        (* InitializeConditions for UnitDelay: '<S68>/z^-1 Q' *)
        z1Q_DSTATE_md := FALSE;
        (* InitializeConditions for UnitDelay: '<S51>/z^-1 trim' *)
        z1trim_DSTATE := 0.0;
        (* InitializeConditions for UnitDelay: '<S51>/z^-1 integral' *)
        z1integral_DSTATE := 0.0;
        (* InitializeConditions for UnitDelay: '<S70>/z^-1 ET' *)
        z1ET_DSTATE_k := 0.0;
        (* InitializeConditions for UnitDelay: '<S71>/z^-1 ET' *)
        z1ET_DSTATE_f := 0.0;
        (* InitializeConditions for UnitDelay: '<S52>/z^-1 turbidity alarm' *)
        z1turbidityalarm_DSTATE := FALSE;
        FOR i := 0 TO 7 DO 
            (* InitializeConditions for UnitDelay: '<S60>/z^-1 Q' *)
            z1Q_DSTATE_m[i] := FALSE;
            (* InitializeConditions for UnitDelay: '<S78>/z^-1 Q' *)
            z1Q_DSTATE_l[i] := FALSE;
            (* InitializeConditions for UnitDelay: '<S82>/z^-1 ET' *)
            z1ET_DSTATE_p[i] := 0.0;
            (* InitializeConditions for UnitDelay: '<S79>/z^-1 Q' *)
            z1Q_DSTATE_g[i] := FALSE;
            (* InitializeConditions for UnitDelay: '<S83>/z^-1 ET' *)
            z1ET_DSTATE_h[i] := 0.0;
            (* InitializeConditions for UnitDelay: '<S80>/z^-1 Q' *)
            z1Q_DSTATE_a[i] := FALSE;
            (* InitializeConditions for UnitDelay: '<S84>/z^-1 ET' *)
            z1ET_DSTATE_a[i] := 0.0;
            (* InitializeConditions for UnitDelay: '<S81>/z^-1 Q' *)
            z1Q_DSTATE_j[i] := FALSE;
            (* InitializeConditions for UnitDelay: '<S85>/z^-1 ET' *)
            z1ET_DSTATE_j[i] := 0.0;
        END_FOR;
    3: 
        (* Logic: '<S61>/OR set' incorporates:
         *  Constant: '<S65>/Constant'
         *  Constant: '<S66>/Constant'
         *  Logic: '<S50>/AND plant 0..5'
         *  Logic: '<S50>/NOT plant ok'
         *  Logic: '<S61>/AND hold'
         *  Logic: '<S61>/NOT R'
         *  RelationalOperator: '<S65>/Compare'
         *  RelationalOperator: '<S66>/Compare'
         *  UnitDelay: '<S61>/z^-1 Q' *)
        rtb_ORset_j := ((ClPlant < 0.0) OR (ClPlant > 5.0)) OR (z1Q_DSTATE AND (b_Reset = 0.0));
        (* SignalConversion: '<S50>/ConcatBufferAtanalyzers [1 + 8]In1' *)
        AlarmAnalyzer[0] := rtb_ORset_j;
        (* Logic: '<S50>/OR reset or new network' incorporates:
         *  Constant: '<S64>/Constant'
         *  Logic: '<S53>/OR Cl high cleared'
         *  Logic: '<S53>/OR Cl low cleared'
         *  Logic: '<S53>/OR pH cleared'
         *  Logic: '<S53>/OR turbidity cleared'
         *  Logic: '<S82>/NOT R'
         *  RelationalOperator: '<S64>/Compare' *)
        rtb_NOTR_h_tmp := NetLoad = 0.0;
        (* Logic: '<S60>/NOT R' incorporates:
         *  Logic: '<S50>/OR reset or new network' *)
        rtb_NOTR_d := (b_Reset = 0.0) AND rtb_NOTR_h_tmp;
        (* Logic: '<S53>/AND turb > 1' *)
        (* Logic: '<S60>/OR set' *)
        FOR i := 0 TO 7 DO 
            (* RelationalOperator: '<S56>/Compare' incorporates:
             *  Constant: '<S56>/Constant' *)
            rtb_ANDturb1_0 := DmaEn[i] <> 0.0;
            rtb_ANDturb1[i] := rtb_ANDturb1_0;
            (* RelationalOperator: '<S55>/Compare' *)
            ClDma_0 := ClDma[i];
            (* Logic: '<S60>/OR set' incorporates:
             *  Constant: '<S54>/Constant'
             *  Constant: '<S55>/Constant'
             *  Logic: '<S50>/AND DMA 0..5'
             *  Logic: '<S50>/AND DMA not ok'
             *  Logic: '<S50>/NOT DMA ok'
             *  Logic: '<S60>/AND hold'
             *  RelationalOperator: '<S54>/Compare'
             *  RelationalOperator: '<S55>/Compare'
             *  UnitDelay: '<S60>/z^-1 Q' *)
            rtb_ANDturb1_0 := (rtb_ANDturb1_0 AND ((ClDma_0 < 0.0) OR (ClDma_0 > 5.0))) OR (z1Q_DSTATE_m[i] AND rtb_NOTR_d);
            rtb_ORset_lz[i] := rtb_ANDturb1_0;
            (* SignalConversion: '<S50>/ConcatBufferAtanalyzers [1 + 8]In2' *)
            AlarmAnalyzer[i + 1] := rtb_ANDturb1_0;
        END_FOR;
        (* RelationalOperator: '<S63>/Compare' incorporates:
         *  Constant: '<S63>/Constant' *)
        DoseFlowProven := PumpFlow > 5.0;
        (* Product: '<S62>/IN ? : 0' incorporates:
         *  Constant: '<S50>/PT 10 s'
         *  Constant: '<S62>/dt'
         *  DataTypeConversion: '<S62>/BOOL_TO_REAL IN'
         *  MinMax: '<S62>/MIN PT'
         *  Sum: '<S62>/ET + dt'
         *  UnitDelay: '<S62>/z^-1 ET' *)
        rtb_IN0 := MIN(z1ET_DSTATE + 0.1, 10.0) * BOOL_TO_LREAL(DoseFlowProven);
        (* Logic: '<S62>/AND Q' incorporates:
         *  Constant: '<S50>/PT 10 s'
         *  RelationalOperator: '<S62>/ET >= PT' *)
        DoseFlowProven := DoseFlowProven AND (rtb_IN0 >= 10.0);
        (* RelationalOperator: '<S58>/Compare' incorporates:
         *  Constant: '<S58>/Constant' *)
        rtb_NOTR_d := QMode = 1.0;
        (* Logic: '<S51>/AND Cl > 2.5 valid' incorporates:
         *  Constant: '<S67>/Constant'
         *  Logic: '<S51>/NOT analyzer'
         *  RelationalOperator: '<S67>/Compare' *)
        AlarmPlantTurb := ( NOT rtb_ORset_j) AND (ClPlant > 2.5);
        (* Product: '<S69>/IN ? : 0' incorporates:
         *  Constant: '<S51>/PT 60 s'
         *  Constant: '<S69>/dt'
         *  DataTypeConversion: '<S69>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S69>/BOOL_TO_REAL not R'
         *  Logic: '<S69>/NOT R'
         *  MinMax: '<S69>/MIN PT'
         *  Product: '<S69>/reset'
         *  Sum: '<S69>/ET + dt'
         *  UnitDelay: '<S69>/z^-1 ET' *)
        rtb_IN0_je := MIN((BOOL_TO_LREAL(b_Reset = 0.0) * z1ET_DSTATE_l) + 0.1, 60.0) * BOOL_TO_LREAL(AlarmPlantTurb);
        (* Logic: '<S68>/OR set' incorporates:
         *  Constant: '<S51>/PT 60 s'
         *  Logic: '<S68>/AND hold'
         *  Logic: '<S68>/NOT R'
         *  Logic: '<S69>/AND Q'
         *  RelationalOperator: '<S69>/ET >= PT'
         *  UnitDelay: '<S68>/z^-1 Q' *)
        AlarmOverdose := (AlarmPlantTurb AND (rtb_IN0_je >= 60.0)) OR (z1Q_DSTATE_md AND (b_Reset = 0.0));
        (* UnitDelay: '<S51>/z^-1 trim' *)
        Trim := z1trim_DSTATE;
        (* Sum: '<S51>/error SP - PV' *)
        rtb_errorSPPV := ClSet - ClPlant;
        (* MinMax: '<S51>/MIN integral' incorporates:
         *  Constant: '<S51>/+1'
         *  Constant: '<S51>/-1'
         *  Gain: '<S51>/Kp div Ti'
         *  Gain: '<S51>/x Ts'
         *  MinMax: '<S51>/MAX integral'
         *  Sum: '<S51>/I + Kp div Ti e dt'
         *  UnitDelay: '<S51>/z^-1 integral' *)
        temp2 := MAX(((0.002 * rtb_errorSPPV) * 0.1) + z1integral_DSTATE, -1.0);
        rtb_IN0_a := MIN(temp2, 1.0);
        (* Switch: '<S51>/hold trim?' incorporates:
         *  Constant: '<S51>/+1'
         *  Constant: '<S51>/-1'
         *  Gain: '<S51>/Kp'
         *  Logic: '<S51>/NOT AUTO'
         *  Logic: '<S51>/NOT proven'
         *  Logic: '<S51>/OR hold'
         *  MinMax: '<S51>/MAX trim'
         *  MinMax: '<S51>/MIN integral'
         *  MinMax: '<S51>/MIN trim'
         *  Sum: '<S51>/Kp e + I'
         *  Switch: '<S51>/hold integral?' *)
        rtb_ANDturb1_0 := (( NOT rtb_ORset_j) AND DoseFlowProven) AND rtb_NOTR_d;
        IF rtb_ANDturb1_0 THEN 
            temp3 := MAX((0.6 * rtb_errorSPPV) + rtb_IN0_a, -1.0);
            Trim := MIN(temp3, 1.0);
        END_IF;
        (* End of Switch: '<S51>/hold trim?' *)
        
        (* Switch: '<S51>/permit?' incorporates:
         *  Constant: '<S51>/0 dose'
         *  Constant: '<S57>/Constant'
         *  Logic: '<S51>/AND dose permit'
         *  Logic: '<S51>/NOT E-stop'
         *  Logic: '<S51>/NOT overdose'
         *  RelationalOperator: '<S57>/Compare' *)
        IF (DoseFlowProven AND ( NOT AlarmOverdose)) AND (EStop = 0.0) THEN 
            (* Switch: '<S51>/AUTO?' incorporates:
             *  Constant: '<S51>/FF 0.9'
             *  Constant: '<S59>/Constant'
             *  RelationalOperator: '<S59>/Compare'
             *  Sum: '<S51>/FF + trim'
             *  Switch: '<S51>/MANUAL?' *)
            IF rtb_NOTR_d THEN 
                DoseMgL := Trim + 0.9;
            ELSIF QMode = 2.0 THEN 
                (* Switch: '<S51>/MANUAL?' *)
                DoseMgL := ManualDose;
            ELSE 
                (* Switch: '<S51>/MANUAL?' incorporates:
                 *  Constant: '<S51>/0 dose' *)
                DoseMgL := 0.0;
            END_IF;
            (* End of Switch: '<S51>/AUTO?' *)
        ELSE 
            DoseMgL := 0.0;
        END_IF;
        (* End of Switch: '<S51>/permit?' *)
        
        (* MinMax: '<S51>/MIN 3' incorporates:
         *  Constant: '<S51>/0 dose'
         *  Constant: '<S51>/max 3'
         *  MinMax: '<S51>/MAX 0' *)
        temp4 := MAX(DoseMgL, 0.0);
        DoseMgL := MIN(temp4, 3.0);
        (* Switch: '<S51>/hold integral?' *)
        IF rtb_ANDturb1_0 THEN 
            (* Update for UnitDelay: '<S51>/z^-1 integral' incorporates:
             *  MinMax: '<S51>/MIN integral' *)
            z1integral_DSTATE := rtb_IN0_a;
        END_IF;
        (* RelationalOperator: '<S72>/Compare' incorporates:
         *  Constant: '<S72>/Constant' *)
        AlarmPlantTurb := TurbPlant < 0.7;
        (* Product: '<S70>/IN ? : 0' incorporates:
         *  Constant: '<S52>/PT 120 s'
         *  Constant: '<S70>/dt'
         *  DataTypeConversion: '<S70>/BOOL_TO_REAL IN'
         *  MinMax: '<S70>/MIN PT'
         *  Sum: '<S70>/ET + dt'
         *  UnitDelay: '<S70>/z^-1 ET' *)
        rtb_IN0_a := MIN(z1ET_DSTATE_k + 0.1, 120.0) * BOOL_TO_LREAL(AlarmPlantTurb);
        (* Logic: '<S70>/AND Q' incorporates:
         *  Constant: '<S52>/PT 120 s'
         *  RelationalOperator: '<S70>/ET >= PT' *)
        rtb_NOTR_d := AlarmPlantTurb AND (rtb_IN0_a >= 120.0);
        (* RelationalOperator: '<S73>/Compare' incorporates:
         *  Constant: '<S73>/Constant' *)
        AlarmPlantTurb := TurbPlant > 1.0;
        (* Product: '<S71>/IN ? : 0' incorporates:
         *  Constant: '<S52>/PT 60 s'
         *  Constant: '<S71>/dt'
         *  DataTypeConversion: '<S71>/BOOL_TO_REAL IN'
         *  MinMax: '<S71>/MIN PT'
         *  Sum: '<S71>/ET + dt'
         *  UnitDelay: '<S71>/z^-1 ET' *)
        rtb_errorSPPV := MIN(z1ET_DSTATE_f + 0.1, 60.0) * BOOL_TO_LREAL(AlarmPlantTurb);
        (* Logic: '<S52>/AND not cleared' incorporates:
         *  Constant: '<S52>/PT 60 s'
         *  Logic: '<S52>/NOT clear'
         *  Logic: '<S52>/OR set'
         *  Logic: '<S71>/AND Q'
         *  RelationalOperator: '<S71>/ET >= PT'
         *  UnitDelay: '<S52>/z^-1 turbidity alarm' *)
        AlarmPlantTurb := ( NOT rtb_NOTR_d) AND ((AlarmPlantTurb AND (rtb_errorSPPV >= 60.0)) OR z1turbidityalarm_DSTATE);
        (* Logic: '<S52>/NOT alarm' *)
        QualityOK :=  NOT AlarmPlantTurb;
        (* Product: '<S82>/IN ? : 0' *)
        FOR i := 0 TO 7 DO 
            (* Logic: '<S53>/AND in use, analyzer ok' incorporates:
             *  Logic: '<S53>/NOT analyzer' *)
            rtb_ANDturb1_0 := rtb_ANDturb1[i];
            rtb_NOTR_d := rtb_ANDturb1_0 AND ( NOT rtb_ORset_lz[i]);
            (* RelationalOperator: '<S74>/Compare' *)
            ClDma_0 := ClDma[i];
            (* Logic: '<S53>/AND Cl < 0.2' incorporates:
             *  Constant: '<S74>/Constant'
             *  RelationalOperator: '<S74>/Compare' *)
            AlarmDmaClLow[i] := rtb_NOTR_d AND (ClDma_0 < 0.2);
            (* Logic: '<S53>/AND Cl > 2' incorporates:
             *  Constant: '<S77>/Constant'
             *  RelationalOperator: '<S77>/Compare' *)
            rtb_NOTR_d := rtb_NOTR_d AND (ClDma_0 > 2.0);
            (* RelationalOperator: '<S86>/Compare' *)
            PhDma_0 := PhDma[i];
            (* Logic: '<S53>/AND pH out' incorporates:
             *  Constant: '<S86>/Constant'
             *  Constant: '<S89>/Constant'
             *  Logic: '<S53>/OR pH out'
             *  RelationalOperator: '<S86>/Compare'
             *  RelationalOperator: '<S89>/Compare' *)
            AlarmDmaPh[i] := rtb_ANDturb1_0 AND ((PhDma_0 < 6.5) OR (PhDma_0 > 8.5));
            (* Logic: '<S53>/AND turb > 1' incorporates:
             *  Constant: '<S91>/Constant'
             *  RelationalOperator: '<S91>/Compare' *)
            rtb_ANDturb1[i] := rtb_ANDturb1_0 AND (TurbDma[i] > 1.0);
            (* Product: '<S82>/IN ? : 0' incorporates:
             *  Constant: '<S53>/PT 300 s'
             *  Constant: '<S82>/dt'
             *  DataTypeConversion: '<S82>/BOOL_TO_REAL IN'
             *  MinMax: '<S82>/MIN PT'
             *  Product: '<S82>/reset'
             *  Sum: '<S82>/ET + dt'
             *  UnitDelay: '<S82>/z^-1 ET' *)
            PhDma_0 := MIN((z1ET_DSTATE_p[i] * BOOL_TO_LREAL(rtb_NOTR_h_tmp)) + 0.1, 300.0) * BOOL_TO_LREAL(rtb_NOTR_d);
            rtb_IN0_kj[i] := PhDma_0;
            (* Logic: '<S78>/OR set' incorporates:
             *  Constant: '<S53>/PT 300 s'
             *  Constant: '<S75>/Constant'
             *  Logic: '<S53>/OR Cl high cleared'
             *  Logic: '<S78>/AND hold'
             *  Logic: '<S78>/NOT R'
             *  Logic: '<S82>/AND Q'
             *  RelationalOperator: '<S75>/Compare'
             *  RelationalOperator: '<S82>/ET >= PT'
             *  UnitDelay: '<S78>/z^-1 Q' *)
            AlarmDmaClHigh[i] := (rtb_NOTR_d AND (PhDma_0 >= 300.0)) OR (z1Q_DSTATE_l[i] AND ((ClDma_0 >= 1.9) AND rtb_NOTR_h_tmp));
        END_FOR;
        (* Product: '<S83>/IN ? : 0' *)
        FOR i := 0 TO 7 DO 
            (* DataTypeConversion: '<S83>/BOOL_TO_REAL IN' *)
            rtb_NOTR_d := AlarmDmaClLow[i];
            (* Product: '<S83>/IN ? : 0' incorporates:
             *  Constant: '<S53>/PT 300 s'
             *  Constant: '<S83>/dt'
             *  DataTypeConversion: '<S83>/BOOL_TO_REAL IN'
             *  MinMax: '<S83>/MIN PT'
             *  Product: '<S83>/reset'
             *  Sum: '<S83>/ET + dt'
             *  UnitDelay: '<S83>/z^-1 ET' *)
            ClDma_0 := MIN((z1ET_DSTATE_h[i] * BOOL_TO_LREAL(rtb_NOTR_h_tmp)) + 0.1, 300.0) * BOOL_TO_LREAL(rtb_NOTR_d);
            rtb_IN0_e[i] := ClDma_0;
            (* Logic: '<S79>/OR set' incorporates:
             *  Constant: '<S53>/PT 300 s'
             *  Constant: '<S76>/Constant'
             *  Logic: '<S53>/OR Cl low cleared'
             *  Logic: '<S79>/AND hold'
             *  Logic: '<S79>/NOT R'
             *  Logic: '<S83>/AND Q'
             *  RelationalOperator: '<S76>/Compare'
             *  RelationalOperator: '<S83>/ET >= PT'
             *  UnitDelay: '<S79>/z^-1 Q' *)
            AlarmDmaClLow[i] := (rtb_NOTR_d AND (ClDma_0 >= 300.0)) OR (z1Q_DSTATE_g[i] AND ((ClDma[i] <= 0.25) AND rtb_NOTR_h_tmp));
        END_FOR;
        (* Product: '<S84>/IN ? : 0' *)
        FOR i := 0 TO 7 DO 
            (* DataTypeConversion: '<S84>/BOOL_TO_REAL IN' *)
            rtb_NOTR_d := AlarmDmaPh[i];
            (* Product: '<S84>/IN ? : 0' incorporates:
             *  Constant: '<S53>/PT 300 s'
             *  Constant: '<S84>/dt'
             *  DataTypeConversion: '<S84>/BOOL_TO_REAL IN'
             *  MinMax: '<S84>/MIN PT'
             *  Product: '<S84>/reset'
             *  Sum: '<S84>/ET + dt'
             *  UnitDelay: '<S84>/z^-1 ET' *)
            ClDma_0 := MIN((z1ET_DSTATE_a[i] * BOOL_TO_LREAL(rtb_NOTR_h_tmp)) + 0.1, 300.0) * BOOL_TO_LREAL(rtb_NOTR_d);
            rtb_IN0_np[i] := ClDma_0;
            (* RelationalOperator: '<S88>/Compare' incorporates:
             *  Logic: '<S84>/AND Q' *)
            PhDma_0 := PhDma[i];
            (* Logic: '<S80>/OR set' incorporates:
             *  Constant: '<S53>/PT 300 s'
             *  Constant: '<S87>/Constant'
             *  Constant: '<S88>/Constant'
             *  Logic: '<S53>/AND pH back'
             *  Logic: '<S53>/OR pH cleared'
             *  Logic: '<S80>/AND hold'
             *  Logic: '<S80>/NOT R'
             *  Logic: '<S84>/AND Q'
             *  RelationalOperator: '<S84>/ET >= PT'
             *  RelationalOperator: '<S87>/Compare'
             *  RelationalOperator: '<S88>/Compare'
             *  UnitDelay: '<S80>/z^-1 Q' *)
            AlarmDmaPh[i] := (rtb_NOTR_d AND (ClDma_0 >= 300.0)) OR (z1Q_DSTATE_a[i] AND (((PhDma_0 <= 6.6) OR (PhDma_0 >= 8.4)) AND rtb_NOTR_h_tmp));
        END_FOR;
        (* Update for UnitDelay: '<S61>/z^-1 Q' *)
        z1Q_DSTATE := rtb_ORset_j;
        (* Update for UnitDelay: '<S62>/z^-1 ET' *)
        z1ET_DSTATE := rtb_IN0;
        (* Update for UnitDelay: '<S69>/z^-1 ET' *)
        z1ET_DSTATE_l := rtb_IN0_je;
        (* Update for UnitDelay: '<S68>/z^-1 Q' *)
        z1Q_DSTATE_md := AlarmOverdose;
        (* Update for UnitDelay: '<S51>/z^-1 trim' *)
        z1trim_DSTATE := Trim;
        (* Update for UnitDelay: '<S70>/z^-1 ET' *)
        z1ET_DSTATE_k := rtb_IN0_a;
        (* Update for UnitDelay: '<S71>/z^-1 ET' *)
        z1ET_DSTATE_f := rtb_errorSPPV;
        (* Update for UnitDelay: '<S52>/z^-1 turbidity alarm' *)
        z1turbidityalarm_DSTATE := AlarmPlantTurb;
        FOR i := 0 TO 7 DO 
            (* DataTypeConversion: '<S85>/BOOL_TO_REAL IN' *)
            rtb_ANDturb1_0 := rtb_ANDturb1[i];
            (* Product: '<S85>/IN ? : 0' incorporates:
             *  Constant: '<S53>/PT 300 s'
             *  Constant: '<S85>/dt'
             *  DataTypeConversion: '<S85>/BOOL_TO_REAL IN'
             *  MinMax: '<S85>/MIN PT'
             *  Product: '<S85>/reset'
             *  Sum: '<S85>/ET + dt'
             *  UnitDelay: '<S85>/z^-1 ET' *)
            rtb_IN0 := MIN((z1ET_DSTATE_j[i] * BOOL_TO_LREAL(rtb_NOTR_h_tmp)) + 0.1, 300.0) * BOOL_TO_LREAL(rtb_ANDturb1_0);
            (* Logic: '<S81>/OR set' incorporates:
             *  Constant: '<S53>/PT 300 s'
             *  Constant: '<S90>/Constant'
             *  Logic: '<S53>/OR turbidity cleared'
             *  Logic: '<S81>/AND hold'
             *  Logic: '<S81>/NOT R'
             *  Logic: '<S85>/AND Q'
             *  RelationalOperator: '<S85>/ET >= PT'
             *  RelationalOperator: '<S90>/Compare'
             *  UnitDelay: '<S81>/z^-1 Q' *)
            rtb_NOTR_d := (rtb_ANDturb1_0 AND (rtb_IN0 >= 300.0)) OR (z1Q_DSTATE_j[i] AND ((TurbDma[i] >= 0.8) AND rtb_NOTR_h_tmp));
            AlarmDmaTurb[i] := rtb_NOTR_d;
            (* Update for UnitDelay: '<S60>/z^-1 Q' *)
            z1Q_DSTATE_m[i] := rtb_ORset_lz[i];
            (* Update for UnitDelay: '<S78>/z^-1 Q' *)
            z1Q_DSTATE_l[i] := AlarmDmaClHigh[i];
            (* Update for UnitDelay: '<S82>/z^-1 ET' *)
            z1ET_DSTATE_p[i] := rtb_IN0_kj[i];
            (* Update for UnitDelay: '<S79>/z^-1 Q' *)
            z1Q_DSTATE_g[i] := AlarmDmaClLow[i];
            (* Update for UnitDelay: '<S83>/z^-1 ET' *)
            z1ET_DSTATE_h[i] := rtb_IN0_e[i];
            (* Update for UnitDelay: '<S80>/z^-1 Q' *)
            z1Q_DSTATE_a[i] := AlarmDmaPh[i];
            (* Update for UnitDelay: '<S84>/z^-1 ET' *)
            z1ET_DSTATE_a[i] := rtb_IN0_np[i];
            (* Update for UnitDelay: '<S81>/z^-1 Q' *)
            z1Q_DSTATE_j[i] := rtb_NOTR_d;
            (* Update for UnitDelay: '<S85>/z^-1 ET' *)
            z1ET_DSTATE_j[i] := rtb_IN0;
        END_FOR;
    17: 
        (* ConstCode for Logic: '<S62>/NOT R' *)
        NOTR := TRUE;
        (* ConstCode for DataTypeConversion: '<S62>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR := 1.0;
        (* ConstCode for Logic: '<S70>/NOT R' *)
        NOTR_m := TRUE;
        (* ConstCode for DataTypeConversion: '<S70>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_n := 1.0;
        (* ConstCode for Logic: '<S71>/NOT R' *)
        NOTR_l := TRUE;
        (* ConstCode for DataTypeConversion: '<S71>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_nz := 1.0;
END_CASE;
END_FUNCTION_BLOCK
FUNCTION_BLOCK FB_PumpStation
VAR_INPUT
    ssMethodType: SINT;
    ResLevel: LREAL;
    EStop: LREAL;
    PowerOK: LREAL;
    TankLevel: LREAL;
    PumpRunning: ARRAY [0..1] OF LREAL;
    DischargeBar: LREAL;
    SMode: LREAL;
    PumpEnabled: ARRAY [0..1] OF LREAL;
    ManualPump: ARRAY [0..1] OF LREAL;
    TankStart: LREAL;
    TankStop: LREAL;
    AssistStart: LREAL;
    AssistStop: LREAL;
    b_Reset: LREAL;
    PumpDutyCmd: LREAL;
    QualityOK: BOOL;
END_VAR
VAR_OUTPUT
    Pump: ARRAY [0..1] OF BOOL;
    PumpDuty: LREAL;
    AlarmPumpFault: ARRAY [0..1] OF BOOL;
    AlarmResLow: BOOL;
    AlarmTankHH: BOOL;
    AlarmDeadHead: BOOL;
    AlarmPowerFail: BOOL;
    QualityHold: BOOL;
END_VAR
VAR
    z1Q_DSTATE_f: BOOL;
    z1Q_DSTATE_b: BOOL;
    z1Q_DSTATE_l: BOOL;
    z1Q_DSTATE: BOOL;
    z1Q_DSTATE_c: BOOL;
    z1ET_DSTATE: LREAL;
    z1duty_DSTATE: LREAL;
    z1demand_DSTATE: BOOL;
    z1ET_DSTATE_c: LREAL;
    NOTR: BOOL := TRUE;
    NOTR_g: BOOL := TRUE;
    NOTR_b: BOOL := TRUE;
    BOOL_TO_REALnotR: LREAL := 1.0;
    BOOL_TO_REALnotR_e: LREAL := 1.0;
    BOOL_TO_REALnotR_g: LREAL := 1.0;
    z1ET_DSTATE_n: ARRAY [0..1] OF LREAL;
    z1ET_DSTATE_k: ARRAY [0..1] OF LREAL;
    z1Q_DSTATE_p: ARRAY [0..1] OF BOOL;
    z1pump_DSTATE: ARRAY [0..1] OF BOOL;
    z1minoffQ_DSTATE: ARRAY [0..1] OF BOOL;
    z1minrunQ_DSTATE: ARRAY [0..1] OF BOOL;
    z1ET_DSTATE_a: ARRAY [0..1] OF LREAL;
END_VAR
VAR_TEMP
    rtb_ORset_m2: BOOL;
    rtb_ORset_ew: BOOL;
    rtb_Compare_j4: BOOL;
    rtb_Compare_dm: BOOL;
    rtb_ANDQ_o: BOOL;
    rtb_ANDhold_kr: BOOL;
    rtb_BOOL_TO_REALnotR: DINT;
    rtb_IN0: LREAL;
    rtb_NOTR_dz: BOOL;
    rtb_IN0_og: LREAL;
    rtb_IN0_j_0: LREAL;
    AlarmPumpFault_0: BOOL;
    rtb_ANDhold_l_0: BOOL;
    rtb_NOTpump_idx_0: BOOL;
    rtb_NOTpump_idx_1: BOOL;
    rtb_ANDhold_l_idx_0: BOOL;
    rtb_IN0_j_idx_0: LREAL;
    AlarmPumpFault_1: BOOL;
END_VAR
CASE ssMethodType OF
    0: 
        (* InitializeConditions for UnitDelay: '<S30>/z^-1 Q' *)
        z1Q_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S32>/z^-1 Q' *)
        z1Q_DSTATE_c := FALSE;
        (* InitializeConditions for UnitDelay: '<S33>/z^-1 Q' *)
        z1Q_DSTATE_f := FALSE;
        (* InitializeConditions for UnitDelay: '<S31>/z^-1 Q' *)
        z1Q_DSTATE_b := FALSE;
        (* InitializeConditions for UnitDelay: '<S40>/z^-1 Q' *)
        z1Q_DSTATE_l := FALSE;
        (* InitializeConditions for UnitDelay: '<S41>/z^-1 ET' *)
        z1ET_DSTATE := 0.0;
        (* InitializeConditions for UnitDelay: '<S42>/z^-1 duty' *)
        z1duty_DSTATE := 1.0;
        (* InitializeConditions for UnitDelay: '<S42>/z^-1 demand' *)
        z1demand_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S47>/z^-1 ET' *)
        z1ET_DSTATE_c := 0.0;
        (* InitializeConditions for UnitDelay: '<S43>/z^-1 Q' *)
        z1Q_DSTATE_p[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S42>/z^-1 pump' *)
        z1pump_DSTATE[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S42>/z^-1 min off Q' *)
        z1minoffQ_DSTATE[0] := TRUE;
        (* InitializeConditions for UnitDelay: '<S42>/z^-1 min run Q' *)
        z1minrunQ_DSTATE[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S44>/z^-1 ET' *)
        z1ET_DSTATE_a[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S45>/z^-1 ET' *)
        z1ET_DSTATE_n[0] := 60.0;
        (* InitializeConditions for UnitDelay: '<S46>/z^-1 ET' *)
        z1ET_DSTATE_k[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S43>/z^-1 Q' *)
        z1Q_DSTATE_p[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S42>/z^-1 pump' *)
        z1pump_DSTATE[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S42>/z^-1 min off Q' *)
        z1minoffQ_DSTATE[1] := TRUE;
        (* InitializeConditions for UnitDelay: '<S42>/z^-1 min run Q' *)
        z1minrunQ_DSTATE[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S44>/z^-1 ET' *)
        z1ET_DSTATE_a[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S45>/z^-1 ET' *)
        z1ET_DSTATE_n[1] := 60.0;
        (* InitializeConditions for UnitDelay: '<S46>/z^-1 ET' *)
        z1ET_DSTATE_k[1] := 0.0;
    3: 
        (* Logic: '<S30>/OR set' incorporates:
         *  Logic: '<S30>/AND hold'
         *  Logic: '<S30>/NOT reset'
         *  RelationalOperator: '<S30>/X < SET'
         *  RelationalOperator: '<S30>/X >= RESET'
         *  UnitDelay: '<S30>/z^-1 Q' *)
        rtb_ORset_m2 := (TankLevel < AssistStart) OR ((TankLevel < AssistStop) AND z1Q_DSTATE);
        (* Logic: '<S32>/OR set' incorporates:
         *  Logic: '<S32>/AND hold'
         *  Logic: '<S32>/NOT reset'
         *  RelationalOperator: '<S32>/X < SET'
         *  RelationalOperator: '<S32>/X >= RESET'
         *  UnitDelay: '<S32>/z^-1 Q' *)
        rtb_ORset_ew := (TankLevel < TankStart) OR ((TankLevel < TankStop) AND z1Q_DSTATE_c);
        (* Logic: '<S33>/OR set' incorporates:
         *  Constant: '<S26>/HH 97 %'
         *  Logic: '<S33>/AND hold'
         *  Logic: '<S33>/NOT reset'
         *  RelationalOperator: '<S33>/X < RESET'
         *  RelationalOperator: '<S33>/X >= SET'
         *  UnitDelay: '<S33>/z^-1 Q' *)
        AlarmTankHH := (TankLevel >= 97.0) OR ((TankLevel >= TankStop) AND z1Q_DSTATE_f);
        (* Logic: '<S26>/NOT mains OK' *)
        AlarmPowerFail := PowerOK = 0.0;
        (* Logic: '<S26>/NOT QualityOK' *)
        QualityHold :=  NOT QualityOK;
        (* Logic: '<S31>/OR set' incorporates:
         *  Constant: '<S37>/Constant'
         *  Constant: '<S38>/Constant'
         *  Logic: '<S31>/AND hold'
         *  Logic: '<S31>/NOT reset'
         *  RelationalOperator: '<S37>/Compare'
         *  RelationalOperator: '<S38>/Compare'
         *  UnitDelay: '<S31>/z^-1 Q' *)
        AlarmResLow := (ResLevel < 15.0) OR ((ResLevel <= 30.0) AND z1Q_DSTATE_b);
        (* RelationalOperator: '<S34>/Compare' incorporates:
         *  Constant: '<S34>/Constant' *)
        rtb_Compare_j4 := SMode = 1.0;
        (* RelationalOperator: '<S35>/Compare' incorporates:
         *  Constant: '<S35>/Constant' *)
        rtb_Compare_dm := SMode = 2.0;
        (* Logic: '<S27>/AND running high P' incorporates:
         *  Constant: '<S39>/Constant'
         *  Logic: '<S27>/ANY running'
         *  RelationalOperator: '<S39>/Compare' *)
        rtb_ANDQ_o := ((PumpRunning[0] <> 0.0) OR (PumpRunning[1] <> 0.0)) AND (DischargeBar > 5.5);
        (* Logic: '<S40>/AND hold' incorporates:
         *  Logic: '<S40>/NOT R'
         *  UnitDelay: '<S40>/z^-1 Q' *)
        rtb_ANDhold_kr := z1Q_DSTATE_l AND (b_Reset = 0.0);
        (* Product: '<S41>/IN ? : 0' incorporates:
         *  Constant: '<S27>/PT 10 s'
         *  Constant: '<S41>/dt'
         *  DataTypeConversion: '<S41>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S41>/BOOL_TO_REAL not R'
         *  Logic: '<S41>/NOT R'
         *  MinMax: '<S41>/MIN PT'
         *  Product: '<S41>/reset'
         *  Sum: '<S41>/ET + dt'
         *  UnitDelay: '<S41>/z^-1 ET' *)
        rtb_IN0 := MIN((BOOL_TO_LREAL(b_Reset = 0.0) * z1ET_DSTATE) + 0.1, 10.0) * BOOL_TO_LREAL(rtb_ANDQ_o);
        (* Logic: '<S41>/AND Q' incorporates:
         *  Constant: '<S27>/PT 10 s'
         *  RelationalOperator: '<S41>/ET >= PT' *)
        rtb_ANDQ_o := rtb_ANDQ_o AND (rtb_IN0 >= 10.0);
        (* Logic: '<S40>/OR set' *)
        AlarmDeadHead := rtb_ANDQ_o OR rtb_ANDhold_kr;
        (* Switch: '<S42>/operator duty?' incorporates:
         *  Constant: '<S49>/Constant'
         *  RelationalOperator: '<S49>/Compare'
         *  UnitDelay: '<S42>/z^-1 duty' *)
        IF PumpDutyCmd > 0.0 THEN 
            PumpDuty := PumpDutyCmd;
        ELSE 
            PumpDuty := z1duty_DSTATE;
        END_IF;
        (* End of Switch: '<S42>/operator duty?' *)
        
        (* Logic: '<S43>/NOT R' *)
        rtb_NOTR_dz := b_Reset = 0.0;
        (* Logic: '<S43>/AND hold' incorporates:
         *  UnitDelay: '<S43>/z^-1 Q' *)
        rtb_ANDhold_l_0 := z1Q_DSTATE_p[0] AND rtb_NOTR_dz;
        rtb_ANDhold_l_idx_0 := rtb_ANDhold_l_0;
        (* Logic: '<S42>/AND available' incorporates:
         *  Logic: '<S42>/NOT fault' *)
        Pump[0] := (PumpEnabled[0] <> 0.0) AND ( NOT rtb_ANDhold_l_0);
        (* Logic: '<S43>/AND hold' incorporates:
         *  UnitDelay: '<S43>/z^-1 Q' *)
        rtb_ANDhold_l_0 := z1Q_DSTATE_p[1] AND rtb_NOTR_dz;
        (* Logic: '<S42>/AND available' incorporates:
         *  Logic: '<S42>/NOT fault' *)
        Pump[1] := (PumpEnabled[1] <> 0.0) AND ( NOT rtb_ANDhold_l_0);
        (* Switch: '<S42>/rotate?' incorporates:
         *  Constant: '<S42>/three'
         *  Logic: '<S42>/ALL available'
         *  Logic: '<S42>/AND new cycle, both ok'
         *  Logic: '<S42>/NOT last demand'
         *  Sum: '<S42>/3 - duty'
         *  UnitDelay: '<S42>/z^-1 demand' *)
        IF (rtb_ORset_ew AND ( NOT z1demand_DSTATE)) AND (Pump[0] AND Pump[1]) THEN 
            PumpDuty := 3.0 - PumpDuty;
        END_IF;
        (* End of Switch: '<S42>/rotate?' *)
        
        (* RelationalOperator: '<S48>/Compare' incorporates:
         *  Constant: '<S48>/Constant' *)
        rtb_NOTR_dz := PumpDuty = 1.0;
        (* Logic: '<S42>/AND d1 a1' incorporates:
         *  Logic: '<S42>/NOT d1 b' *)
        rtb_NOTpump_idx_0 :=  NOT rtb_NOTR_dz;
        (* Logic: '<S42>/XOR lead = 1' incorporates:
         *  Logic: '<S42>/AND d1 a1'
         *  Logic: '<S42>/AND d1 a2'
         *  Logic: '<S42>/AND d2 a1'
         *  Logic: '<S42>/AND d2 a2'
         *  Logic: '<S42>/AND failover'
         *  Logic: '<S42>/NOT d1'
         *  Logic: '<S42>/NOT duty avail'
         *  Logic: '<S42>/OR duty avail'
         *  Logic: '<S42>/OR other avail' *)
        rtb_NOTR_dz := (((rtb_NOTpump_idx_0 OR ( NOT Pump[0])) AND (rtb_NOTR_dz OR ( NOT Pump[1]))) AND ((rtb_NOTR_dz AND Pump[1]) OR (rtb_NOTpump_idx_0 AND Pump[0]))) XOR rtb_NOTR_dz;
        (* SignalConversion: '<S42>/ConcatBufferAtlead one-hotIn1' *)
        rtb_NOTpump_idx_0 := rtb_NOTR_dz;
        (* Logic: '<S42>/NOT lead 1' *)
        rtb_NOTpump_idx_1 :=  NOT rtb_NOTR_dz;
        (* UnitDelay: '<S42>/z^-1 pump' *)
        AlarmPumpFault_0 := z1pump_DSTATE[0];
        AlarmPumpFault_1 := z1pump_DSTATE[1];
        (* Logic: '<S42>/AND assist wanted' incorporates:
         *  Logic: '<S42>/AND lead cmd'
         *  Logic: '<S42>/ANY lead running'
         *  SignalConversion: '<S42>/ConcatBufferAtlead one-hotIn1' *)
        rtb_NOTR_dz := ((rtb_Compare_j4 AND ((rtb_NOTR_dz AND AlarmPumpFault_0) OR (rtb_NOTpump_idx_1 AND AlarmPumpFault_1))) AND rtb_ORset_ew) AND rtb_ORset_m2;
        (* Product: '<S47>/IN ? : 0' incorporates:
         *  Constant: '<S42>/PT stagger'
         *  Constant: '<S47>/dt'
         *  DataTypeConversion: '<S47>/BOOL_TO_REAL IN'
         *  MinMax: '<S47>/MIN PT'
         *  Sum: '<S47>/ET + dt'
         *  UnitDelay: '<S47>/z^-1 ET' *)
        rtb_IN0_og := MIN(z1ET_DSTATE_c + 0.1, 10.0) * BOOL_TO_LREAL(rtb_NOTR_dz);
        (* Logic: '<S47>/AND Q' incorporates:
         *  Constant: '<S42>/PT stagger'
         *  RelationalOperator: '<S47>/ET >= PT' *)
        rtb_NOTR_dz := rtb_NOTR_dz AND (rtb_IN0_og >= 10.0);
        (* Logic: '<S42>/OR request' incorporates:
         *  Logic: '<S42>/AND AUTO req'
         *  Logic: '<S42>/AND MANUAL req'
         *  Logic: '<S42>/AND lag req'
         *  Logic: '<S42>/AND lead req'
         *  Logic: '<S42>/NOT lead'
         *  Logic: '<S42>/OR auto request' *)
        rtb_NOTpump_idx_0 := (rtb_Compare_j4 AND (((rtb_NOTpump_idx_0 AND Pump[0]) AND rtb_ORset_ew) OR ((((rtb_NOTpump_idx_1 AND Pump[0]) AND rtb_ORset_ew) AND rtb_ORset_m2) AND rtb_NOTR_dz))) OR ((rtb_Compare_dm AND (ManualPump[0] <> 0.0)) AND Pump[0]);
        rtb_NOTpump_idx_1 := (rtb_Compare_j4 AND (((rtb_NOTpump_idx_1 AND Pump[1]) AND rtb_ORset_ew) OR ((((( NOT rtb_NOTpump_idx_1) AND Pump[1]) AND rtb_ORset_ew) AND rtb_ORset_m2) AND rtb_NOTR_dz))) OR ((rtb_Compare_dm AND (ManualPump[1] <> 0.0)) AND Pump[1]);
        (* Logic: '<S42>/NOT AUTO' *)
        rtb_Compare_dm :=  NOT rtb_Compare_j4;
        (* Logic: '<S42>/NOT inhibit' incorporates:
         *  Constant: '<S29>/Constant'
         *  Constant: '<S36>/Constant'
         *  Logic: '<S28>/OR inhibit'
         *  RelationalOperator: '<S29>/Compare'
         *  RelationalOperator: '<S36>/Compare' *)
        rtb_ANDhold_kr := ((((((EStop = 0.0) AND (SMode <> 0.0)) AND ( NOT AlarmPowerFail)) AND ( NOT AlarmResLow)) AND ( NOT AlarmTankHH)) AND ( NOT rtb_ANDhold_kr)) AND ( NOT QualityHold);
        (* DataTypeConversion: '<S44>/BOOL_TO_REAL not R' incorporates:
         *  Logic: '<S44>/NOT R' *)
        rtb_BOOL_TO_REALnotR := BOOL_TO_DINT(b_Reset = 0.0);
        (* Logic: '<S42>/AND not inhibited' incorporates:
         *  Logic: '<S42>/AND AUTO'
         *  Logic: '<S42>/AND hold min run'
         *  Logic: '<S42>/AND not AUTO'
         *  Logic: '<S42>/AND start after min off'
         *  Logic: '<S42>/NOT min run done'
         *  Logic: '<S42>/OR anti-cycling'
         *  Logic: '<S42>/OR mode'
         *  Logic: '<S42>/OR request'
         *  Logic: '<S42>/OR running or rested'
         *  UnitDelay: '<S42>/z^-1 min off Q'
         *  UnitDelay: '<S42>/z^-1 min run Q'
         *  UnitDelay: '<S42>/z^-1 pump' *)
        rtb_NOTR_dz := ((rtb_Compare_j4 AND ((rtb_NOTpump_idx_0 AND (AlarmPumpFault_0 OR z1minoffQ_DSTATE[0])) OR ((AlarmPumpFault_0 AND ( NOT z1minrunQ_DSTATE[0])) AND Pump[0]))) OR (rtb_Compare_dm AND rtb_NOTpump_idx_0)) AND rtb_ANDhold_kr;
        Pump[0] := rtb_NOTR_dz;
        (* Logic: '<S42>/AND RUN no FB' incorporates:
         *  Logic: '<S42>/NOT running' *)
        AlarmPumpFault_0 := rtb_NOTR_dz AND (PumpRunning[0] = 0.0);
        (* Product: '<S44>/IN ? : 0' incorporates:
         *  Constant: '<S42>/PT feedback'
         *  Constant: '<S44>/dt'
         *  DataTypeConversion: '<S44>/BOOL_TO_REAL IN'
         *  MinMax: '<S44>/MIN PT'
         *  Product: '<S44>/reset'
         *  Sum: '<S44>/ET + dt'
         *  UnitDelay: '<S44>/z^-1 ET' *)
        rtb_IN0_j_0 := MIN((z1ET_DSTATE_a[0] * DINT_TO_LREAL(rtb_BOOL_TO_REALnotR)) + 0.1, 5.0) * BOOL_TO_LREAL(AlarmPumpFault_0);
        rtb_IN0_j_idx_0 := rtb_IN0_j_0;
        (* Logic: '<S44>/AND Q' incorporates:
         *  Constant: '<S42>/PT feedback'
         *  RelationalOperator: '<S44>/ET >= PT' *)
        AlarmPumpFault[0] := AlarmPumpFault_0 AND (rtb_IN0_j_0 >= 5.0);
        (* Logic: '<S42>/AND not inhibited' incorporates:
         *  Logic: '<S42>/AND AUTO'
         *  Logic: '<S42>/AND hold min run'
         *  Logic: '<S42>/AND not AUTO'
         *  Logic: '<S42>/AND start after min off'
         *  Logic: '<S42>/NOT min run done'
         *  Logic: '<S42>/OR anti-cycling'
         *  Logic: '<S42>/OR mode'
         *  Logic: '<S42>/OR request'
         *  Logic: '<S42>/OR running or rested'
         *  UnitDelay: '<S42>/z^-1 min off Q'
         *  UnitDelay: '<S42>/z^-1 min run Q'
         *  UnitDelay: '<S42>/z^-1 pump' *)
        rtb_NOTR_dz := ((rtb_Compare_j4 AND ((rtb_NOTpump_idx_1 AND (AlarmPumpFault_1 OR z1minoffQ_DSTATE[1])) OR ((AlarmPumpFault_1 AND ( NOT z1minrunQ_DSTATE[1])) AND Pump[1]))) OR (rtb_Compare_dm AND rtb_NOTpump_idx_1)) AND rtb_ANDhold_kr;
        (* Logic: '<S42>/AND RUN no FB' incorporates:
         *  Logic: '<S42>/NOT running' *)
        AlarmPumpFault_0 := rtb_NOTR_dz AND (PumpRunning[1] = 0.0);
        (* Product: '<S44>/IN ? : 0' incorporates:
         *  Constant: '<S42>/PT feedback'
         *  Constant: '<S44>/dt'
         *  DataTypeConversion: '<S44>/BOOL_TO_REAL IN'
         *  MinMax: '<S44>/MIN PT'
         *  Product: '<S44>/reset'
         *  Sum: '<S44>/ET + dt'
         *  UnitDelay: '<S44>/z^-1 ET' *)
        rtb_IN0_j_0 := MIN((z1ET_DSTATE_a[1] * DINT_TO_LREAL(rtb_BOOL_TO_REALnotR)) + 0.1, 5.0) * BOOL_TO_LREAL(AlarmPumpFault_0);
        (* Logic: '<S44>/AND Q' incorporates:
         *  Constant: '<S42>/PT feedback'
         *  RelationalOperator: '<S44>/ET >= PT' *)
        AlarmPumpFault[1] := AlarmPumpFault_0 AND (rtb_IN0_j_0 >= 5.0);
        (* Logic: '<S42>/NOT trip' *)
        rtb_Compare_j4 :=  NOT rtb_ANDQ_o;
        (* Update for UnitDelay: '<S30>/z^-1 Q' *)
        z1Q_DSTATE := rtb_ORset_m2;
        (* Update for UnitDelay: '<S32>/z^-1 Q' *)
        z1Q_DSTATE_c := rtb_ORset_ew;
        (* Update for UnitDelay: '<S33>/z^-1 Q' *)
        z1Q_DSTATE_f := AlarmTankHH;
        (* Update for UnitDelay: '<S31>/z^-1 Q' *)
        z1Q_DSTATE_b := AlarmResLow;
        (* Update for UnitDelay: '<S40>/z^-1 Q' *)
        z1Q_DSTATE_l := AlarmDeadHead;
        (* Update for UnitDelay: '<S41>/z^-1 ET' *)
        z1ET_DSTATE := rtb_IN0;
        (* Update for UnitDelay: '<S42>/z^-1 duty' *)
        z1duty_DSTATE := PumpDuty;
        (* Update for UnitDelay: '<S42>/z^-1 demand' *)
        z1demand_DSTATE := rtb_ORset_ew;
        (* Update for UnitDelay: '<S47>/z^-1 ET' *)
        z1ET_DSTATE_c := rtb_IN0_og;
        (* Logic: '<S42>/AND pump out' incorporates:
         *  Logic: '<S42>/NOT FB timeout' *)
        rtb_ORset_m2 := (Pump[0] AND ( NOT AlarmPumpFault[0])) AND rtb_Compare_j4;
        Pump[0] := rtb_ORset_m2;
        (* Logic: '<S42>/NOT pump' *)
        rtb_NOTpump_idx_0 :=  NOT rtb_ORset_m2;
        (* Logic: '<S43>/OR set' incorporates:
         *  Logic: '<S42>/AND pump out'
         *  Logic: '<S42>/NOT FB timeout' *)
        AlarmPumpFault_0 := AlarmPumpFault[0] OR rtb_ANDhold_l_idx_0;
        AlarmPumpFault[0] := AlarmPumpFault_0;
        (* Product: '<S45>/IN ? : 0' incorporates:
         *  Constant: '<S42>/PT min off'
         *  Constant: '<S45>/dt'
         *  DataTypeConversion: '<S45>/BOOL_TO_REAL IN'
         *  MinMax: '<S45>/MIN PT'
         *  Sum: '<S45>/ET + dt'
         *  UnitDelay: '<S45>/z^-1 ET' *)
        rtb_IN0 := MIN(z1ET_DSTATE_n[0] + 0.1, 60.0) * BOOL_TO_LREAL(rtb_NOTpump_idx_0);
        (* Product: '<S46>/IN ? : 0' incorporates:
         *  Constant: '<S42>/PT min run'
         *  Constant: '<S46>/dt'
         *  DataTypeConversion: '<S46>/BOOL_TO_REAL IN'
         *  MinMax: '<S46>/MIN PT'
         *  Sum: '<S46>/ET + dt'
         *  UnitDelay: '<S46>/z^-1 ET' *)
        rtb_IN0_og := MIN(z1ET_DSTATE_k[0] + 0.1, 120.0) * BOOL_TO_LREAL(rtb_ORset_m2);
        (* Update for UnitDelay: '<S43>/z^-1 Q' *)
        z1Q_DSTATE_p[0] := AlarmPumpFault_0;
        (* Update for UnitDelay: '<S42>/z^-1 pump' *)
        z1pump_DSTATE[0] := rtb_ORset_m2;
        (* Update for UnitDelay: '<S42>/z^-1 min off Q' incorporates:
         *  Constant: '<S42>/PT min off'
         *  Logic: '<S45>/AND Q'
         *  RelationalOperator: '<S45>/ET >= PT' *)
        z1minoffQ_DSTATE[0] := rtb_NOTpump_idx_0 AND (rtb_IN0 >= 60.0);
        (* Update for UnitDelay: '<S42>/z^-1 min run Q' incorporates:
         *  Constant: '<S42>/PT min run'
         *  Logic: '<S46>/AND Q'
         *  RelationalOperator: '<S46>/ET >= PT' *)
        z1minrunQ_DSTATE[0] := rtb_ORset_m2 AND (rtb_IN0_og >= 120.0);
        (* Update for UnitDelay: '<S44>/z^-1 ET' *)
        z1ET_DSTATE_a[0] := rtb_IN0_j_idx_0;
        (* Update for UnitDelay: '<S45>/z^-1 ET' *)
        z1ET_DSTATE_n[0] := rtb_IN0;
        (* Update for UnitDelay: '<S46>/z^-1 ET' *)
        z1ET_DSTATE_k[0] := rtb_IN0_og;
        (* Logic: '<S42>/AND pump out' incorporates:
         *  Logic: '<S42>/AND not inhibited'
         *  Logic: '<S42>/NOT FB timeout' *)
        rtb_ORset_m2 := (rtb_NOTR_dz AND ( NOT AlarmPumpFault[1])) AND rtb_Compare_j4;
        Pump[1] := rtb_ORset_m2;
        (* Logic: '<S42>/NOT pump' *)
        rtb_NOTpump_idx_0 :=  NOT rtb_ORset_m2;
        (* Logic: '<S43>/OR set' incorporates:
         *  Logic: '<S42>/AND pump out'
         *  Logic: '<S42>/NOT FB timeout'
         *  Logic: '<S43>/AND hold' *)
        AlarmPumpFault_0 := AlarmPumpFault[1] OR rtb_ANDhold_l_0;
        AlarmPumpFault[1] := AlarmPumpFault_0;
        (* Product: '<S45>/IN ? : 0' incorporates:
         *  Constant: '<S42>/PT min off'
         *  Constant: '<S45>/dt'
         *  DataTypeConversion: '<S45>/BOOL_TO_REAL IN'
         *  MinMax: '<S45>/MIN PT'
         *  Sum: '<S45>/ET + dt'
         *  UnitDelay: '<S45>/z^-1 ET' *)
        rtb_IN0 := MIN(z1ET_DSTATE_n[1] + 0.1, 60.0) * BOOL_TO_LREAL(rtb_NOTpump_idx_0);
        (* Product: '<S46>/IN ? : 0' incorporates:
         *  Constant: '<S42>/PT min run'
         *  Constant: '<S46>/dt'
         *  DataTypeConversion: '<S46>/BOOL_TO_REAL IN'
         *  MinMax: '<S46>/MIN PT'
         *  Sum: '<S46>/ET + dt'
         *  UnitDelay: '<S46>/z^-1 ET' *)
        rtb_IN0_og := MIN(z1ET_DSTATE_k[1] + 0.1, 120.0) * BOOL_TO_LREAL(rtb_ORset_m2);
        (* Update for UnitDelay: '<S43>/z^-1 Q' *)
        z1Q_DSTATE_p[1] := AlarmPumpFault_0;
        (* Update for UnitDelay: '<S42>/z^-1 pump' *)
        z1pump_DSTATE[1] := rtb_ORset_m2;
        (* Update for UnitDelay: '<S42>/z^-1 min off Q' incorporates:
         *  Constant: '<S42>/PT min off'
         *  Logic: '<S45>/AND Q'
         *  RelationalOperator: '<S45>/ET >= PT' *)
        z1minoffQ_DSTATE[1] := rtb_NOTpump_idx_0 AND (rtb_IN0 >= 60.0);
        (* Update for UnitDelay: '<S42>/z^-1 min run Q' incorporates:
         *  Constant: '<S42>/PT min run'
         *  Logic: '<S46>/AND Q'
         *  RelationalOperator: '<S46>/ET >= PT' *)
        z1minrunQ_DSTATE[1] := rtb_ORset_m2 AND (rtb_IN0_og >= 120.0);
        (* Update for UnitDelay: '<S44>/z^-1 ET' incorporates:
         *  Product: '<S44>/IN ? : 0' *)
        z1ET_DSTATE_a[1] := rtb_IN0_j_0;
        (* Update for UnitDelay: '<S45>/z^-1 ET' *)
        z1ET_DSTATE_n[1] := rtb_IN0;
        (* Update for UnitDelay: '<S46>/z^-1 ET' *)
        z1ET_DSTATE_k[1] := rtb_IN0_og;
    17: 
        (* ConstCode for Logic: '<S45>/NOT R' *)
        NOTR := TRUE;
        (* ConstCode for DataTypeConversion: '<S45>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR := 1.0;
        (* ConstCode for Logic: '<S46>/NOT R' *)
        NOTR_g := TRUE;
        (* ConstCode for DataTypeConversion: '<S46>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_e := 1.0;
        (* ConstCode for Logic: '<S47>/NOT R' *)
        NOTR_b := TRUE;
        (* ConstCode for DataTypeConversion: '<S47>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_g := 1.0;
END_CASE;
END_FUNCTION_BLOCK
FUNCTION_BLOCK FB_Treatment
VAR_INPUT
    ssMethodType: SINT;
    ResLevel: LREAL;
    IntakeRunning: ARRAY [0..1] OF LREAL;
    RawFlow: LREAL;
    RawTurb: LREAL;
    SettledTurb: LREAL;
    SludgeLevel: ARRAY [0..1] OF LREAL;
    FilterHL: ARRAY [0..3] OF LREAL;
    FilterTurb: ARRAY [0..3] OF LREAL;
    CoagRunning: LREAL;
    BlowerRunning: LREAL;
    BwPumpRunning: LREAL;
    EStop: LREAL;
    PowerOK: LREAL;
    TMode: LREAL;
    IntakeEnabled: ARRAY [0..1] OF LREAL;
    ManualIntake: ARRAY [0..1] OF LREAL;
    CwStart: LREAL;
    CwStop: LREAL;
    ManualCoagDose: LREAL;
    FilterEnabled: ARRAY [0..3] OF LREAL;
    b_Reset: LREAL;
    IntakeDutyCmd: LREAL;
    BwCmd: ARRAY [0..3] OF LREAL;
END_VAR
VAR_OUTPUT
    Intake: ARRAY [0..1] OF BOOL;
    CoagDose: LREAL;
    BlowDown: ARRAY [0..1] OF BOOL;
    FilterInlet: ARRAY [0..3] OF BOOL;
    FilterOutlet: ARRAY [0..3] OF BOOL;
    FilterWaste: ARRAY [0..3] OF BOOL;
    FilterWash: ARRAY [0..3] OF BOOL;
    AirBlower: BOOL;
    BwPump: BOOL;
    IntakeDuty: LREAL;
    FilterStep: ARRAY [0..3] OF LREAL;
    BwActive: LREAL;
    BwCount: LREAL;
    BwBlocked: BOOL;
    CoagFlowProven: BOOL;
    AlarmIntakeFault: ARRAY [0..1] OF BOOL;
    AlarmRawHigh: BOOL;
    AlarmRawAnalyzer: BOOL;
    AlarmCoagFault: BOOL;
    AlarmSettledHigh: BOOL;
    AlarmSludgeHigh: ARRAY [0..1] OF BOOL;
    AlarmFilterHL: ARRAY [0..3] OF BOOL;
    AlarmBackwashFault: BOOL;
    AlarmNoFilter: BOOL;
END_VAR
VAR
    z1Q_DSTATE: BOOL;
    z1Q_DSTATE_f: BOOL;
    z1Q_DSTATE_n: BOOL;
    z1Q_DSTATE_k: BOOL;
    z1ET_DSTATE: LREAL;
    z1ET_DSTATE_l: LREAL;
    z1Q_DSTATE_m: BOOL;
    z1Q_DSTATE_g: BOOL;
    z1duty_DSTATE: LREAL;
    z1demand_DSTATE: BOOL;
    z1ET_DSTATE_i: LREAL;
    z1ET_DSTATE_gz: LREAL;
    z1helddose_DSTATE: LREAL;
    z1ET_DSTATE_b: LREAL;
    z1ET_DSTATE_pn: LREAL;
    z1cycleQ_DSTATE: BOOL;
    z1ET_DSTATE_la: LREAL;
    bwFault: BOOL;
    b_bwActive: LREAL;
    etStep: LREAL;
    etAux: LREAL;
    b_bwCount: LREAL;
    z1nextclarifier_DSTATE: LREAL;
    NOTR: BOOL := TRUE;
    NOTR_d: BOOL := TRUE;
    NOTtrip: BOOL := TRUE;
    NOTR_dl: BOOL := TRUE;
    NOTR_p: BOOL := TRUE;
    NOTR_g: BOOL := TRUE;
    NOTR_h: BOOL := TRUE;
    NOTR_f: BOOL := TRUE;
    NOTR_j: BOOL := TRUE;
    NOTR_m: BOOL := TRUE;
    NOTR_gs: BOOL := TRUE;
    NOTR_gh: BOOL := TRUE;
    BOOL_TO_REALnotR: LREAL := 1.0;
    BOOL_TO_REALnotR_f: LREAL := 1.0;
    BOOL_TO_REALnotR_g: LREAL := 1.0;
    BOOL_TO_REALnotR_b: LREAL := 1.0;
    BOOL_TO_REALnotR_j: LREAL := 1.0;
    BOOL_TO_REALnotR_d: LREAL := 1.0;
    BOOL_TO_REALnotR_bf: LREAL := 1.0;
    BOOL_TO_REALnotR_m: LREAL := 1.0;
    BOOL_TO_REALnotR_ff: LREAL := 1.0;
    BOOL_TO_REALnotR_i: LREAL := 1.0;
    BOOL_TO_REALnotR_e: LREAL := 1.0;
    manualBw: ARRAY [0..3] OF BOOL;
    b_step: ARRAY [0..3] OF LREAL;
    etHl: ARRAY [0..3] OF LREAL;
    etTu: ARRAY [0..3] OF LREAL;
    runTime: ARRAY [0..3] OF LREAL;
    z1Q_DSTATE_bj: ARRAY [0..3] OF BOOL;
    z1ET_DSTATE_h: ARRAY [0..3] OF LREAL;
    z1Q_DSTATE_b: ARRAY [0..1] OF BOOL;
    z1pump_DSTATE: ARRAY [0..1] OF BOOL;
    z1minrunQ_DSTATE: ARRAY [0..1] OF BOOL;
    z1ET_DSTATE_g: ARRAY [0..1] OF LREAL;
    z1ET_DSTATE_k: ARRAY [0..1] OF LREAL;
    z1ET_DSTATE_p: ARRAY [0..1] OF LREAL;
    z1blowactive_DSTATE: ARRAY [0..1] OF BOOL;
    z1ET_DSTATE_e: ARRAY [0..1] OF LREAL;
    z1Q_DSTATE_a: ARRAY [0..1] OF BOOL;
    z1Q_DSTATE_o: ARRAY [0..1] OF BOOL;
    z1ET_DSTATE_gc: ARRAY [0..1] OF LREAL;
    z1filterstep_DSTATE: ARRAY [0..3] OF LREAL;
    z1minoffQ_DSTATE: ARRAY [0..1] OF BOOL;
    b_d: ARRAY [0..3] OF INT := 120,180,300,300;
END_VAR
VAR_TEMP
    nSvc: DINT;
    anyWant: BOOL;
    k: DINT;
    best: LREAL;
    anyAir: BOOL;
    anyWater: BOOL;
    hlQ: BOOL;
    tuQ: BOOL;
    fbQ: BOOL;
    stQ: BOOL;
    permit: BOOL;
    run: BOOL;
    b_i: DINT;
    f_i: DINT;
    rtb_IN0: LREAL;
    rtb_IN0_e: LREAL;
    rtb_SUMinservice: LREAL;
    rtb_Compare_mq: BOOL;
    rtb_ORset_o: BOOL;
    rtb_ORset_ag: BOOL;
    rtb_NOTmainsOK_c: BOOL;
    rtb_Compare_ey: BOOL;
    rtb_Compare_d1: BOOL;
    rtb_Compare_ng: BOOL;
    rtb_NOTR_d: BOOL;
    rtb_IN0_g0: LREAL;
    rtb_NOTinhibit_o: BOOL;
    rtb_AUTOandanalyzerok: LREAL;
    rtb_IN0_k5: LREAL;
    rtb_IN0_p: LREAL;
    rtb_IN0_co: LREAL;
    rtb_BwReq: ARRAY [0..3] OF BOOL;
    rtb_IN0_my_0: LREAL;
    rtb_IN0_ne_0: LREAL;
    AlarmIntakeFault_0: BOOL;
    rtb_IN0_or_0: LREAL;
    AlarmIntakeFault_1: BOOL;
    AlarmSludgeHigh_0: BOOL;
    rtb_BOOL_TO_REALIN_k_0: LREAL;
    rtb_Compare_fm_idx_1: BOOL;
    rtb_ANDleadcmd_f_idx_0: BOOL;
    rtb_BOOL_TO_REALIN_k_idx_0: LREAL;
    rtb_BOOL_TO_REALIN_k_idx_1: LREAL;
    rtb_BOOL_TO_REALIN_k_idx_2: LREAL;
    rtb_IN0_m_idx_0: LREAL;
    rtb_IN0_l_idx_0: LREAL;
    rtb_IN0_or_idx_0: LREAL;
    rtb_IN0_my_idx_0: LREAL;
    rtb_IN0_ne_idx_0: LREAL;
    rtb_IN0_m_idx_1: LREAL;
    rtb_BOOL_TO_REALIN_k_1: DINT;
    rtb_BOOL_TO_REALIN_k_2: DINT;
    rtb_Compare_fm_0: BOOL;
    rtb_BOOL_TO_REALIN_k_3: LREAL;
    rtb_NOTinhibit_b_tmp: BOOL;
    rtb_NOTinhibit_b_tmp_0: BOOL;
    temp1: BOOL;
    temp5: LREAL;
END_VAR
CASE ssMethodType OF
    0: 
        (* InitializeConditions for UnitDelay: '<S92>/z^-1 filter step' *)
        z1filterstep_DSTATE[0] := 0.0;
        z1filterstep_DSTATE[1] := 0.0;
        z1filterstep_DSTATE[2] := 0.0;
        z1filterstep_DSTATE[3] := 0.0;
        (* InitializeConditions for UnitDelay: '<S105>/z^-1 Q' *)
        z1Q_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S106>/z^-1 Q' *)
        z1Q_DSTATE_f := FALSE;
        (* InitializeConditions for UnitDelay: '<S107>/z^-1 ET' *)
        z1ET_DSTATE := 0.0;
        (* InitializeConditions for UnitDelay: '<S108>/z^-1 ET' *)
        z1ET_DSTATE_l := 0.0;
        (* InitializeConditions for UnitDelay: '<S98>/z^-1 Q' *)
        z1Q_DSTATE_m := FALSE;
        (* InitializeConditions for UnitDelay: '<S99>/z^-1 Q' *)
        z1Q_DSTATE_g := FALSE;
        (* InitializeConditions for UnitDelay: '<S116>/z^-1 duty' *)
        z1duty_DSTATE := 1.0;
        (* InitializeConditions for UnitDelay: '<S116>/z^-1 demand' *)
        z1demand_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S121>/z^-1 ET' *)
        z1ET_DSTATE_i := 0.0;
        (* InitializeConditions for UnitDelay: '<S127>/z^-1 ET' *)
        z1ET_DSTATE_gz := 0.0;
        (* InitializeConditions for UnitDelay: '<S94>/z^-1 held dose' *)
        z1helddose_DSTATE := 13.0;
        (* InitializeConditions for UnitDelay: '<S124>/z^-1 Q' *)
        z1Q_DSTATE_n := FALSE;
        (* InitializeConditions for UnitDelay: '<S126>/z^-1 ET' *)
        z1ET_DSTATE_b := 0.0;
        (* InitializeConditions for UnitDelay: '<S125>/z^-1 Q' *)
        z1Q_DSTATE_k := FALSE;
        (* InitializeConditions for UnitDelay: '<S128>/z^-1 ET' *)
        z1ET_DSTATE_pn := 0.0;
        (* InitializeConditions for UnitDelay: '<S95>/z^-1 next clarifier' *)
        z1nextclarifier_DSTATE := 1.0;
        (* InitializeConditions for UnitDelay: '<S95>/z^-1 cycle Q' *)
        z1cycleQ_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S137>/z^-1 ET' *)
        z1ET_DSTATE_la := 0.0;
        (* InitializeConditions for UnitDelay: '<S117>/z^-1 Q' *)
        z1Q_DSTATE_b[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S116>/z^-1 pump' *)
        z1pump_DSTATE[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S116>/z^-1 min off Q' *)
        z1minoffQ_DSTATE[0] := TRUE;
        (* InitializeConditions for UnitDelay: '<S116>/z^-1 min run Q' *)
        z1minrunQ_DSTATE[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S118>/z^-1 ET' *)
        z1ET_DSTATE_g[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S119>/z^-1 ET' *)
        z1ET_DSTATE_k[0] := 120.0;
        (* InitializeConditions for UnitDelay: '<S120>/z^-1 ET' *)
        z1ET_DSTATE_p[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S95>/z^-1 blow active' *)
        z1blowactive_DSTATE[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S136>/z^-1 ET' *)
        z1ET_DSTATE_e[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S133>/z^-1 Q' *)
        z1Q_DSTATE_a[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S134>/z^-1 Q' *)
        z1Q_DSTATE_o[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S135>/z^-1 ET' *)
        z1ET_DSTATE_gc[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S117>/z^-1 Q' *)
        z1Q_DSTATE_b[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S116>/z^-1 pump' *)
        z1pump_DSTATE[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S116>/z^-1 min off Q' *)
        z1minoffQ_DSTATE[1] := TRUE;
        (* InitializeConditions for UnitDelay: '<S116>/z^-1 min run Q' *)
        z1minrunQ_DSTATE[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S118>/z^-1 ET' *)
        z1ET_DSTATE_g[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S119>/z^-1 ET' *)
        z1ET_DSTATE_k[1] := 120.0;
        (* InitializeConditions for UnitDelay: '<S120>/z^-1 ET' *)
        z1ET_DSTATE_p[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S95>/z^-1 blow active' *)
        z1blowactive_DSTATE[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S136>/z^-1 ET' *)
        z1ET_DSTATE_e[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S133>/z^-1 Q' *)
        z1Q_DSTATE_a[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S134>/z^-1 Q' *)
        z1Q_DSTATE_o[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S135>/z^-1 ET' *)
        z1ET_DSTATE_gc[1] := 0.0;
        (* SystemInitialize for MATLAB Function: '<S96>/SFC Backwash sequencer' *)
        (* '<S146>:1:17' step = zeros(1, 4); *)
        (* '<S146>:1:17' bwActive = 0; *)
        b_bwActive := 0.0;
        (* '<S146>:1:17' runTime = zeros(1, 4); *)
        (* '<S146>:1:17' bwCount = 0; *)
        b_bwCount := 0.0;
        (* '<S146>:1:18' manualBw = false(1, 4); *)
        (* '<S146>:1:18' bwFault = false; *)
        bwFault := FALSE;
        (* InitializeConditions for UnitDelay: '<S147>/z^-1 Q' *)
        (* '<S146>:1:19' etHl = zeros(1, 4); *)
        (* '<S146>:1:19' etTu = zeros(1, 4); *)
        z1Q_DSTATE_bj[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S148>/z^-1 ET' *)
        z1ET_DSTATE_h[0] := 0.0;
        (* SystemInitialize for MATLAB Function: '<S96>/SFC Backwash sequencer' *)
        b_step[0] := 0.0;
        runTime[0] := 0.0;
        manualBw[0] := FALSE;
        etHl[0] := 0.0;
        etTu[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S147>/z^-1 Q' *)
        z1Q_DSTATE_bj[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S148>/z^-1 ET' *)
        z1ET_DSTATE_h[1] := 0.0;
        (* SystemInitialize for MATLAB Function: '<S96>/SFC Backwash sequencer' *)
        b_step[1] := 0.0;
        runTime[1] := 0.0;
        manualBw[1] := FALSE;
        etHl[1] := 0.0;
        etTu[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S147>/z^-1 Q' *)
        z1Q_DSTATE_bj[2] := FALSE;
        (* InitializeConditions for UnitDelay: '<S148>/z^-1 ET' *)
        z1ET_DSTATE_h[2] := 0.0;
        (* SystemInitialize for MATLAB Function: '<S96>/SFC Backwash sequencer' *)
        b_step[2] := 0.0;
        runTime[2] := 0.0;
        manualBw[2] := FALSE;
        etHl[2] := 0.0;
        etTu[2] := 0.0;
        (* InitializeConditions for UnitDelay: '<S147>/z^-1 Q' *)
        z1Q_DSTATE_bj[3] := FALSE;
        (* InitializeConditions for UnitDelay: '<S148>/z^-1 ET' *)
        z1ET_DSTATE_h[3] := 0.0;
        (* SystemInitialize for MATLAB Function: '<S96>/SFC Backwash sequencer' *)
        b_step[3] := 0.0;
        runTime[3] := 0.0;
        manualBw[3] := FALSE;
        etHl[3] := 0.0;
        etTu[3] := 0.0;
        (* '<S146>:1:19' etStep = 0; *)
        etStep := 0.0;
        (* '<S146>:1:19' etAux = 0; *)
        etAux := 0.0;
    3: 
        (* Logic: '<S105>/OR set' incorporates:
         *  Constant: '<S103>/Constant'
         *  Constant: '<S104>/Constant'
         *  Logic: '<S105>/AND hold'
         *  Logic: '<S105>/NOT R'
         *  Logic: '<S92>/AND in range'
         *  Logic: '<S92>/NOT in range'
         *  RelationalOperator: '<S103>/Compare'
         *  RelationalOperator: '<S104>/Compare'
         *  UnitDelay: '<S105>/z^-1 Q' *)
        AlarmRawAnalyzer := ((RawTurb < 0.0) OR (RawTurb > 1000.0)) OR (z1Q_DSTATE AND (b_Reset = 0.0));
        (* Logic: '<S92>/NOT analyzer fault' *)
        AlarmBackwashFault :=  NOT AlarmRawAnalyzer;
        (* Logic: '<S92>/AND raw > 100 NTU' incorporates:
         *  Constant: '<S111>/Constant'
         *  RelationalOperator: '<S111>/Compare' *)
        AlarmSettledHigh := AlarmBackwashFault AND (RawTurb > 100.0);
        (* Logic: '<S92>/OR raw < 70 or fault' incorporates:
         *  Constant: '<S110>/Constant'
         *  Logic: '<S92>/NOT raw ok'
         *  RelationalOperator: '<S110>/Compare' *)
        AlarmCoagFault := ( NOT AlarmBackwashFault) OR (RawTurb < 70.0);
        (* Product: '<S107>/IN ? : 0' incorporates:
         *  Constant: '<S107>/dt'
         *  Constant: '<S92>/PT 300 s'
         *  DataTypeConversion: '<S107>/BOOL_TO_REAL IN'
         *  MinMax: '<S107>/MIN PT'
         *  Sum: '<S107>/ET + dt'
         *  UnitDelay: '<S107>/z^-1 ET' *)
        rtb_IN0 := MIN(z1ET_DSTATE + 0.1, 300.0) * BOOL_TO_LREAL(AlarmCoagFault);
        (* Product: '<S108>/IN ? : 0' incorporates:
         *  Constant: '<S108>/dt'
         *  Constant: '<S92>/PT 120 s'
         *  DataTypeConversion: '<S108>/BOOL_TO_REAL IN'
         *  MinMax: '<S108>/MIN PT'
         *  Sum: '<S108>/ET + dt'
         *  UnitDelay: '<S108>/z^-1 ET' *)
        rtb_IN0_e := MIN(z1ET_DSTATE_l + 0.1, 120.0) * BOOL_TO_LREAL(AlarmSettledHigh);
        (* Logic: '<S106>/OR set' incorporates:
         *  Constant: '<S92>/PT 120 s'
         *  Constant: '<S92>/PT 300 s'
         *  Logic: '<S106>/AND hold'
         *  Logic: '<S106>/NOT R'
         *  Logic: '<S107>/AND Q'
         *  Logic: '<S108>/AND Q'
         *  RelationalOperator: '<S107>/ET >= PT'
         *  RelationalOperator: '<S108>/ET >= PT'
         *  UnitDelay: '<S106>/z^-1 Q' *)
        AlarmRawHigh := (AlarmSettledHigh AND (rtb_IN0_e >= 120.0)) OR (z1Q_DSTATE_f AND (( NOT AlarmCoagFault) OR (rtb_IN0 < 300.0)));
        (* UnitDelay: '<S92>/z^-1 filter step' incorporates:
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN' *)
        rtb_BOOL_TO_REALIN_k_0 := z1filterstep_DSTATE[0];
        (* Sum: '<S92>/SUM in service' incorporates:
         *  Constant: '<S112>/Constant'
         *  Constant: '<S113>/Constant'
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S92>/BOOL_TO_REAL svc'
         *  Logic: '<S92>/AND aborted + reset'
         *  Logic: '<S92>/OR in service'
         *  RelationalOperator: '<S112>/Compare'
         *  RelationalOperator: '<S113>/Compare' *)
        rtb_BOOL_TO_REALIN_k_1 := BOOL_TO_DINT((rtb_BOOL_TO_REALIN_k_0 = 0.0) OR ((rtb_BOOL_TO_REALIN_k_0 = 6.0) AND (b_Reset <> 0.0)));
        (* UnitDelay: '<S92>/z^-1 filter step' incorporates:
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN' *)
        rtb_BOOL_TO_REALIN_k_0 := z1filterstep_DSTATE[1];
        (* Sum: '<S92>/SUM in service' incorporates:
         *  Constant: '<S112>/Constant'
         *  Constant: '<S113>/Constant'
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S92>/BOOL_TO_REAL svc'
         *  Logic: '<S92>/AND aborted + reset'
         *  Logic: '<S92>/OR in service'
         *  RelationalOperator: '<S112>/Compare'
         *  RelationalOperator: '<S113>/Compare' *)
        rtb_BOOL_TO_REALIN_k_2 := BOOL_TO_DINT((rtb_BOOL_TO_REALIN_k_0 = 0.0) OR ((rtb_BOOL_TO_REALIN_k_0 = 6.0) AND (b_Reset <> 0.0)));
        (* UnitDelay: '<S92>/z^-1 filter step' incorporates:
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN' *)
        rtb_BOOL_TO_REALIN_k_0 := z1filterstep_DSTATE[2];
        rtb_BOOL_TO_REALIN_k_3 := z1filterstep_DSTATE[3];
        (* RelationalOperator: '<S97>/Compare' incorporates:
         *  Constant: '<S97>/Constant' *)
        rtb_Compare_mq := EStop <> 0.0;
        (* Logic: '<S98>/OR set' incorporates:
         *  Constant: '<S114>/Constant'
         *  Constant: '<S115>/Constant'
         *  Logic: '<S98>/AND hold'
         *  Logic: '<S98>/NOT reset'
         *  RelationalOperator: '<S114>/Compare'
         *  RelationalOperator: '<S115>/Compare'
         *  UnitDelay: '<S98>/z^-1 Q' *)
        rtb_ORset_o := (ResLevel < 55.0) OR ((ResLevel < 75.0) AND z1Q_DSTATE_m);
        (* Logic: '<S99>/OR set' incorporates:
         *  Logic: '<S99>/AND hold'
         *  Logic: '<S99>/NOT reset'
         *  RelationalOperator: '<S99>/X < SET'
         *  RelationalOperator: '<S99>/X >= RESET'
         *  UnitDelay: '<S99>/z^-1 Q' *)
        rtb_ORset_ag := (ResLevel < CwStart) OR ((ResLevel < CwStop) AND z1Q_DSTATE_g);
        (* Logic: '<S92>/NOT mains OK' *)
        rtb_NOTmainsOK_c := PowerOK = 0.0;
        (* RelationalOperator: '<S100>/Compare' incorporates:
         *  Constant: '<S100>/Constant' *)
        rtb_Compare_ey := TMode = 1.0;
        (* RelationalOperator: '<S101>/Compare' incorporates:
         *  Constant: '<S101>/Constant' *)
        rtb_Compare_d1 := TMode = 2.0;
        (* Switch: '<S116>/operator duty?' incorporates:
         *  Constant: '<S123>/Constant'
         *  RelationalOperator: '<S123>/Compare'
         *  UnitDelay: '<S116>/z^-1 duty' *)
        IF IntakeDutyCmd > 0.0 THEN 
            IntakeDuty := IntakeDutyCmd;
        ELSE 
            IntakeDuty := z1duty_DSTATE;
        END_IF;
        (* End of Switch: '<S116>/operator duty?' *)
        
        (* Logic: '<S117>/NOT R' *)
        rtb_NOTR_d := b_Reset = 0.0;
        (* Logic: '<S117>/AND hold' incorporates:
         *  UnitDelay: '<S117>/z^-1 Q' *)
        AlarmSludgeHigh_0 := z1Q_DSTATE_b[0] AND rtb_NOTR_d;
        AlarmSludgeHigh[0] := AlarmSludgeHigh_0;
        (* Logic: '<S116>/AND available' incorporates:
         *  Logic: '<S116>/NOT fault' *)
        BlowDown[0] := (IntakeEnabled[0] <> 0.0) AND ( NOT AlarmSludgeHigh_0);
        (* Logic: '<S117>/AND hold' incorporates:
         *  UnitDelay: '<S117>/z^-1 Q' *)
        AlarmSludgeHigh_0 := z1Q_DSTATE_b[1] AND rtb_NOTR_d;
        (* Logic: '<S116>/AND available' incorporates:
         *  Logic: '<S116>/NOT fault' *)
        BlowDown[1] := (IntakeEnabled[1] <> 0.0) AND ( NOT AlarmSludgeHigh_0);
        (* Switch: '<S116>/rotate?' incorporates:
         *  Constant: '<S116>/three'
         *  Logic: '<S116>/ALL available'
         *  Logic: '<S116>/AND new cycle, both ok'
         *  Logic: '<S116>/NOT last demand'
         *  Sum: '<S116>/3 - duty'
         *  UnitDelay: '<S116>/z^-1 demand' *)
        IF (rtb_ORset_ag AND ( NOT z1demand_DSTATE)) AND (BlowDown[0] AND BlowDown[1]) THEN 
            IntakeDuty := 3.0 - IntakeDuty;
        END_IF;
        (* End of Switch: '<S116>/rotate?' *)
        
        (* RelationalOperator: '<S122>/Compare' incorporates:
         *  Constant: '<S122>/Constant' *)
        AlarmCoagFault := IntakeDuty = 1.0;
        (* Logic: '<S116>/AND d1 a1' incorporates:
         *  Logic: '<S116>/NOT d1 b' *)
        rtb_Compare_fm_idx_1 :=  NOT AlarmCoagFault;
        (* Logic: '<S116>/XOR lead = 1' incorporates:
         *  Logic: '<S116>/AND d1 a1'
         *  Logic: '<S116>/AND d1 a2'
         *  Logic: '<S116>/AND d2 a1'
         *  Logic: '<S116>/AND d2 a2'
         *  Logic: '<S116>/AND failover'
         *  Logic: '<S116>/NOT d1'
         *  Logic: '<S116>/NOT duty avail'
         *  Logic: '<S116>/OR duty avail'
         *  Logic: '<S116>/OR other avail' *)
        AlarmCoagFault := (((rtb_Compare_fm_idx_1 OR ( NOT BlowDown[0])) AND (AlarmCoagFault OR ( NOT BlowDown[1]))) AND ((AlarmCoagFault AND BlowDown[1]) OR (rtb_Compare_fm_idx_1 AND BlowDown[0]))) XOR AlarmCoagFault;
        (* Logic: '<S116>/NOT lead 1' *)
        rtb_Compare_fm_idx_1 :=  NOT AlarmCoagFault;
        (* UnitDelay: '<S116>/z^-1 pump' *)
        AlarmIntakeFault_1 := z1pump_DSTATE[0];
        AlarmIntakeFault[0] := AlarmIntakeFault_1;
        (* Logic: '<S116>/AND lead cmd' incorporates:
         *  SignalConversion: '<S116>/ConcatBufferAtlead one-hotIn1' *)
        rtb_ANDleadcmd_f_idx_0 := AlarmCoagFault AND AlarmIntakeFault_1;
        (* UnitDelay: '<S116>/z^-1 pump' *)
        AlarmIntakeFault_1 := z1pump_DSTATE[1];
        (* Logic: '<S116>/AND assist wanted' incorporates:
         *  Logic: '<S116>/AND lead cmd'
         *  Logic: '<S116>/ANY lead running' *)
        CoagFlowProven := ((rtb_Compare_ey AND (rtb_ANDleadcmd_f_idx_0 OR (rtb_Compare_fm_idx_1 AND AlarmIntakeFault_1))) AND rtb_ORset_ag) AND rtb_ORset_o;
        (* Product: '<S121>/IN ? : 0' incorporates:
         *  Constant: '<S116>/PT stagger'
         *  Constant: '<S121>/dt'
         *  DataTypeConversion: '<S121>/BOOL_TO_REAL IN'
         *  MinMax: '<S121>/MIN PT'
         *  Sum: '<S121>/ET + dt'
         *  UnitDelay: '<S121>/z^-1 ET' *)
        rtb_IN0_g0 := MIN(z1ET_DSTATE_i + 0.1, 15.0) * BOOL_TO_LREAL(CoagFlowProven);
        (* Logic: '<S121>/AND Q' incorporates:
         *  Constant: '<S116>/PT stagger'
         *  RelationalOperator: '<S121>/ET >= PT' *)
        rtb_NOTR_d := CoagFlowProven AND (rtb_IN0_g0 >= 15.0);
        (* Logic: '<S116>/OR request' incorporates:
         *  Logic: '<S116>/AND AUTO req'
         *  Logic: '<S116>/AND MANUAL req'
         *  Logic: '<S116>/AND lag req'
         *  Logic: '<S116>/AND lead req'
         *  Logic: '<S116>/NOT lead'
         *  Logic: '<S116>/OR auto request'
         *  SignalConversion: '<S116>/ConcatBufferAtlead one-hotIn1' *)
        rtb_Compare_fm_0 := (rtb_Compare_ey AND (((AlarmCoagFault AND BlowDown[0]) AND rtb_ORset_ag) OR ((((rtb_Compare_fm_idx_1 AND BlowDown[0]) AND rtb_ORset_ag) AND rtb_ORset_o) AND rtb_NOTR_d))) OR ((rtb_Compare_d1 AND (ManualIntake[0] <> 0.0)) AND BlowDown[0]);
        rtb_ANDleadcmd_f_idx_0 := (rtb_Compare_ey AND (((rtb_Compare_fm_idx_1 AND BlowDown[1]) AND rtb_ORset_ag) OR ((((( NOT rtb_Compare_fm_idx_1) AND BlowDown[1]) AND rtb_ORset_ag) AND rtb_ORset_o) AND rtb_NOTR_d))) OR ((rtb_Compare_d1 AND (ManualIntake[1] <> 0.0)) AND BlowDown[1]);
        (* Logic: '<S116>/NOT AUTO' *)
        rtb_NOTR_d :=  NOT rtb_Compare_ey;
        (* Logic: '<S93>/OR inhibit' incorporates:
         *  Constant: '<S102>/Constant'
         *  Logic: '<S94>/NOT E-stop'
         *  Logic: '<S95>/NOT E-stop'
         *  Logic: '<S95>/NOT OFF'
         *  Logic: '<S95>/NOT OFF 2'
         *  Logic: '<S95>/NOT mains fail'
         *  MATLAB Function: '<S96>/SFC Backwash sequencer'
         *  RelationalOperator: '<S102>/Compare' *)
        rtb_Compare_ng :=  NOT rtb_Compare_mq;
        rtb_NOTinhibit_b_tmp := TMode <> 0.0;
        rtb_NOTinhibit_b_tmp_0 :=  NOT rtb_NOTmainsOK_c;
        (* Logic: '<S116>/NOT inhibit' incorporates:
         *  Constant: '<S109>/Constant'
         *  Constant: '<S112>/Constant'
         *  Constant: '<S113>/Constant'
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S92>/BOOL_TO_REAL svc'
         *  Logic: '<S92>/AND aborted + reset'
         *  Logic: '<S92>/OR in service'
         *  Logic: '<S93>/OR inhibit'
         *  RelationalOperator: '<S109>/Compare'
         *  RelationalOperator: '<S112>/Compare'
         *  RelationalOperator: '<S113>/Compare'
         *  Sum: '<S92>/SUM in service' *)
        rtb_NOTinhibit_o := (((rtb_Compare_ng AND rtb_NOTinhibit_b_tmp) AND rtb_NOTinhibit_b_tmp_0) AND ( NOT AlarmRawHigh)) AND ((((BOOL_TO_DINT((rtb_BOOL_TO_REALIN_k_0 = 0.0) OR ((rtb_BOOL_TO_REALIN_k_0 = 6.0) AND (b_Reset <> 0.0))) + rtb_BOOL_TO_REALIN_k_1) + rtb_BOOL_TO_REALIN_k_2) + BOOL_TO_DINT((rtb_BOOL_TO_REALIN_k_3 = 0.0) OR ((rtb_BOOL_TO_REALIN_k_3 = 6.0) AND (b_Reset <> 0.0)))) <> 0);
        (* DataTypeConversion: '<S118>/BOOL_TO_REAL not R' incorporates:
         *  DataTypeConversion: '<S126>/BOOL_TO_REAL not R'
         *  Logic: '<S118>/NOT R' *)
        rtb_BOOL_TO_REALIN_k_0 := BOOL_TO_LREAL(b_Reset = 0.0);
        (* Logic: '<S116>/AND not inhibited' incorporates:
         *  Logic: '<S116>/AND AUTO'
         *  Logic: '<S116>/AND hold min run'
         *  Logic: '<S116>/AND not AUTO'
         *  Logic: '<S116>/AND start after min off'
         *  Logic: '<S116>/NOT min run done'
         *  Logic: '<S116>/OR anti-cycling'
         *  Logic: '<S116>/OR mode'
         *  Logic: '<S116>/OR request'
         *  Logic: '<S116>/OR running or rested'
         *  UnitDelay: '<S116>/z^-1 min off Q'
         *  UnitDelay: '<S116>/z^-1 min run Q' *)
        rtb_Compare_fm_idx_1 := ((rtb_Compare_ey AND ((rtb_Compare_fm_0 AND (AlarmIntakeFault[0] OR z1minoffQ_DSTATE[0])) OR ((AlarmIntakeFault[0] AND ( NOT z1minrunQ_DSTATE[0])) AND BlowDown[0]))) OR (rtb_NOTR_d AND rtb_Compare_fm_0)) AND rtb_NOTinhibit_o;
        (* Logic: '<S116>/AND RUN no FB' incorporates:
         *  Logic: '<S116>/NOT running' *)
        AlarmIntakeFault_0 := rtb_Compare_fm_idx_1 AND (IntakeRunning[0] = 0.0);
        (* Product: '<S118>/IN ? : 0' incorporates:
         *  Constant: '<S116>/PT feedback'
         *  Constant: '<S118>/dt'
         *  DataTypeConversion: '<S118>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S118>/BOOL_TO_REAL not R'
         *  MinMax: '<S118>/MIN PT'
         *  Product: '<S118>/reset'
         *  Sum: '<S118>/ET + dt'
         *  UnitDelay: '<S118>/z^-1 ET' *)
        rtb_BOOL_TO_REALIN_k_3 := MIN((z1ET_DSTATE_g[0] * rtb_BOOL_TO_REALIN_k_0) + 0.1, 5.0) * BOOL_TO_LREAL(AlarmIntakeFault_0);
        rtb_IN0_l_idx_0 := rtb_BOOL_TO_REALIN_k_3;
        (* Logic: '<S118>/AND Q' incorporates:
         *  Constant: '<S116>/PT feedback'
         *  RelationalOperator: '<S118>/ET >= PT' *)
        AlarmIntakeFault_0 := AlarmIntakeFault_0 AND (rtb_BOOL_TO_REALIN_k_3 >= 5.0);
        (* Logic: '<S116>/AND pump out' incorporates:
         *  Logic: '<S116>/NOT FB timeout' *)
        rtb_Compare_fm_idx_1 := rtb_Compare_fm_idx_1 AND ( NOT AlarmIntakeFault_0);
        Intake[0] := rtb_Compare_fm_idx_1;
        (* Logic: '<S116>/NOT pump' *)
        rtb_Compare_fm_0 :=  NOT rtb_Compare_fm_idx_1;
        (* Logic: '<S117>/OR set' *)
        AlarmIntakeFault[0] := AlarmIntakeFault_0 OR AlarmSludgeHigh[0];
        (* Product: '<S119>/IN ? : 0' incorporates:
         *  Constant: '<S116>/PT min off'
         *  Constant: '<S119>/dt'
         *  DataTypeConversion: '<S119>/BOOL_TO_REAL IN'
         *  MinMax: '<S119>/MIN PT'
         *  Sum: '<S119>/ET + dt'
         *  UnitDelay: '<S119>/z^-1 ET' *)
        rtb_IN0_or_0 := MIN(z1ET_DSTATE_k[0] + 0.1, 120.0) * BOOL_TO_LREAL(rtb_Compare_fm_0);
        rtb_IN0_or_idx_0 := rtb_IN0_or_0;
        (* Update for UnitDelay: '<S116>/z^-1 min off Q' incorporates:
         *  Constant: '<S116>/PT min off'
         *  Logic: '<S119>/AND Q'
         *  RelationalOperator: '<S119>/ET >= PT' *)
        z1minoffQ_DSTATE[0] := rtb_Compare_fm_0 AND (rtb_IN0_or_0 >= 120.0);
        (* Product: '<S120>/IN ? : 0' incorporates:
         *  Constant: '<S116>/PT min run'
         *  Constant: '<S120>/dt'
         *  DataTypeConversion: '<S120>/BOOL_TO_REAL IN'
         *  MinMax: '<S120>/MIN PT'
         *  Sum: '<S120>/ET + dt'
         *  UnitDelay: '<S120>/z^-1 ET' *)
        rtb_IN0_m_idx_0 := MIN(z1ET_DSTATE_p[0] + 0.1, 300.0) * BOOL_TO_LREAL(rtb_Compare_fm_idx_1);
        (* Logic: '<S116>/AND not inhibited' incorporates:
         *  Logic: '<S116>/AND AUTO'
         *  Logic: '<S116>/AND hold min run'
         *  Logic: '<S116>/AND not AUTO'
         *  Logic: '<S116>/AND start after min off'
         *  Logic: '<S116>/NOT min run done'
         *  Logic: '<S116>/OR anti-cycling'
         *  Logic: '<S116>/OR mode'
         *  Logic: '<S116>/OR request'
         *  Logic: '<S116>/OR running or rested'
         *  UnitDelay: '<S116>/z^-1 min off Q'
         *  UnitDelay: '<S116>/z^-1 min run Q'
         *  UnitDelay: '<S116>/z^-1 pump' *)
        rtb_Compare_fm_idx_1 := ((rtb_Compare_ey AND ((rtb_ANDleadcmd_f_idx_0 AND (AlarmIntakeFault_1 OR z1minoffQ_DSTATE[1])) OR ((AlarmIntakeFault_1 AND ( NOT z1minrunQ_DSTATE[1])) AND BlowDown[1]))) OR (rtb_NOTR_d AND rtb_ANDleadcmd_f_idx_0)) AND rtb_NOTinhibit_o;
        (* Logic: '<S116>/AND RUN no FB' incorporates:
         *  Logic: '<S116>/NOT running' *)
        AlarmIntakeFault_0 := rtb_Compare_fm_idx_1 AND (IntakeRunning[1] = 0.0);
        (* Product: '<S118>/IN ? : 0' incorporates:
         *  Constant: '<S116>/PT feedback'
         *  Constant: '<S118>/dt'
         *  DataTypeConversion: '<S118>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S118>/BOOL_TO_REAL not R'
         *  MinMax: '<S118>/MIN PT'
         *  Product: '<S118>/reset'
         *  Sum: '<S118>/ET + dt'
         *  UnitDelay: '<S118>/z^-1 ET' *)
        rtb_BOOL_TO_REALIN_k_3 := MIN((z1ET_DSTATE_g[1] * rtb_BOOL_TO_REALIN_k_0) + 0.1, 5.0) * BOOL_TO_LREAL(AlarmIntakeFault_0);
        (* Logic: '<S118>/AND Q' incorporates:
         *  Constant: '<S116>/PT feedback'
         *  RelationalOperator: '<S118>/ET >= PT' *)
        AlarmIntakeFault_0 := AlarmIntakeFault_0 AND (rtb_BOOL_TO_REALIN_k_3 >= 5.0);
        (* Logic: '<S116>/AND pump out' incorporates:
         *  Logic: '<S116>/NOT FB timeout' *)
        rtb_Compare_fm_idx_1 := rtb_Compare_fm_idx_1 AND ( NOT AlarmIntakeFault_0);
        Intake[1] := rtb_Compare_fm_idx_1;
        (* Logic: '<S116>/NOT pump' *)
        rtb_Compare_fm_0 :=  NOT rtb_Compare_fm_idx_1;
        (* Logic: '<S117>/OR set' incorporates:
         *  Logic: '<S117>/AND hold' *)
        AlarmIntakeFault_1 := AlarmIntakeFault_0 OR AlarmSludgeHigh_0;
        AlarmIntakeFault[1] := AlarmIntakeFault_1;
        (* Product: '<S119>/IN ? : 0' incorporates:
         *  Constant: '<S116>/PT min off'
         *  Constant: '<S119>/dt'
         *  DataTypeConversion: '<S119>/BOOL_TO_REAL IN'
         *  MinMax: '<S119>/MIN PT'
         *  Sum: '<S119>/ET + dt'
         *  UnitDelay: '<S119>/z^-1 ET' *)
        rtb_IN0_or_0 := MIN(z1ET_DSTATE_k[1] + 0.1, 120.0) * BOOL_TO_LREAL(rtb_Compare_fm_0);
        (* Update for UnitDelay: '<S116>/z^-1 min off Q' incorporates:
         *  Constant: '<S116>/PT min off'
         *  Logic: '<S119>/AND Q'
         *  RelationalOperator: '<S119>/ET >= PT' *)
        z1minoffQ_DSTATE[1] := rtb_Compare_fm_0 AND (rtb_IN0_or_0 >= 120.0);
        (* Product: '<S120>/IN ? : 0' incorporates:
         *  Constant: '<S116>/PT min run'
         *  Constant: '<S120>/dt'
         *  DataTypeConversion: '<S120>/BOOL_TO_REAL IN'
         *  MinMax: '<S120>/MIN PT'
         *  Sum: '<S120>/ET + dt'
         *  UnitDelay: '<S120>/z^-1 ET' *)
        rtb_IN0_m_idx_1 := MIN(z1ET_DSTATE_p[1] + 0.1, 300.0) * BOOL_TO_LREAL(rtb_Compare_fm_idx_1);
        (* RelationalOperator: '<S130>/Compare' incorporates:
         *  Constant: '<S130>/Constant' *)
        CoagFlowProven := RawFlow > 10.0;
        (* Product: '<S127>/IN ? : 0' incorporates:
         *  Constant: '<S127>/dt'
         *  Constant: '<S94>/PT 10 s'
         *  DataTypeConversion: '<S127>/BOOL_TO_REAL IN'
         *  MinMax: '<S127>/MIN PT'
         *  Sum: '<S127>/ET + dt'
         *  UnitDelay: '<S127>/z^-1 ET' *)
        rtb_SUMinservice := MIN(z1ET_DSTATE_gz + 0.1, 10.0) * BOOL_TO_LREAL(CoagFlowProven);
        (* Logic: '<S127>/AND Q' incorporates:
         *  Constant: '<S94>/PT 10 s'
         *  RelationalOperator: '<S127>/ET >= PT' *)
        CoagFlowProven := CoagFlowProven AND (rtb_SUMinservice >= 10.0);
        (* Switch: '<S94>/AUTO and analyzer ok?' incorporates:
         *  Constant: '<S94>/A 10 mg per L'
         *  Constant: '<S94>/max 60'
         *  Gain: '<S94>/B 0.5'
         *  Logic: '<S94>/AND auto ok'
         *  MinMax: '<S94>/MIN max dose'
         *  Sum: '<S94>/jar test A + B x NTU'
         *  UnitDelay: '<S94>/z^-1 held dose' *)
        IF rtb_Compare_ey AND AlarmBackwashFault THEN 
            rtb_AUTOandanalyzerok := MIN((0.5 * RawTurb) + 10.0, 60.0);
        ELSE 
            rtb_AUTOandanalyzerok := z1helddose_DSTATE;
        END_IF;
        (* End of Switch: '<S94>/AUTO and analyzer ok?' *)
        
        (* Switch: '<S94>/flow proven, no E-stop?' incorporates:
         *  Constant: '<S94>/0 dose'
         *  Logic: '<S94>/AND dose permit' *)
        IF CoagFlowProven AND rtb_Compare_ng THEN 
            (* Switch: '<S94>/AUTO?' incorporates:
             *  Switch: '<S94>/MANUAL?' *)
            IF rtb_Compare_ey THEN 
                CoagDose := rtb_AUTOandanalyzerok;
            ELSIF rtb_Compare_d1 THEN 
                (* Switch: '<S94>/MANUAL?' *)
                CoagDose := ManualCoagDose;
            ELSE 
                (* Switch: '<S94>/MANUAL?' incorporates:
                 *  Constant: '<S94>/0 dose' *)
                CoagDose := 0.0;
            END_IF;
            (* End of Switch: '<S94>/AUTO?' *)
        ELSE 
            CoagDose := 0.0;
        END_IF;
        (* End of Switch: '<S94>/flow proven, no E-stop?' *)
        
        (* MinMax: '<S94>/MIN 60' incorporates:
         *  Constant: '<S94>/0 dose'
         *  Constant: '<S94>/max 60'
         *  MinMax: '<S94>/MAX 0' *)
        temp5 := MAX(CoagDose, 0.0);
        CoagDose := MIN(temp5, 60.0);
        (* Logic: '<S94>/AND dosing no FB' incorporates:
         *  Constant: '<S129>/Constant'
         *  Logic: '<S94>/NOT running'
         *  MinMax: '<S94>/MIN 60'
         *  RelationalOperator: '<S129>/Compare' *)
        AlarmCoagFault := (CoagDose > 0.0) AND (CoagRunning = 0.0);
        (* Product: '<S126>/IN ? : 0' incorporates:
         *  Constant: '<S126>/dt'
         *  Constant: '<S94>/PT 10 s'
         *  DataTypeConversion: '<S126>/BOOL_TO_REAL IN'
         *  MinMax: '<S126>/MIN PT'
         *  Product: '<S126>/reset'
         *  Sum: '<S126>/ET + dt'
         *  UnitDelay: '<S126>/z^-1 ET' *)
        rtb_IN0_k5 := MIN((rtb_BOOL_TO_REALIN_k_0 * z1ET_DSTATE_b) + 0.1, 10.0) * BOOL_TO_LREAL(AlarmCoagFault);
        (* Logic: '<S124>/OR set' incorporates:
         *  Constant: '<S94>/PT 10 s'
         *  Logic: '<S124>/AND hold'
         *  Logic: '<S124>/NOT R'
         *  Logic: '<S126>/AND Q'
         *  RelationalOperator: '<S126>/ET >= PT'
         *  UnitDelay: '<S124>/z^-1 Q' *)
        AlarmCoagFault := (AlarmCoagFault AND (rtb_IN0_k5 >= 10.0)) OR (z1Q_DSTATE_n AND (b_Reset = 0.0));
        (* RelationalOperator: '<S132>/Compare' incorporates:
         *  Constant: '<S132>/Constant' *)
        AlarmSettledHigh := SettledTurb > 3.0;
        (* Product: '<S128>/IN ? : 0' incorporates:
         *  Constant: '<S128>/dt'
         *  Constant: '<S94>/PT 300 s'
         *  DataTypeConversion: '<S128>/BOOL_TO_REAL IN'
         *  MinMax: '<S128>/MIN PT'
         *  Sum: '<S128>/ET + dt'
         *  UnitDelay: '<S128>/z^-1 ET' *)
        rtb_IN0_p := MIN(z1ET_DSTATE_pn + 0.1, 300.0) * BOOL_TO_LREAL(AlarmSettledHigh);
        (* Logic: '<S125>/OR set' incorporates:
         *  Constant: '<S131>/Constant'
         *  Constant: '<S94>/PT 300 s'
         *  Logic: '<S125>/AND hold'
         *  Logic: '<S125>/NOT R'
         *  Logic: '<S128>/AND Q'
         *  RelationalOperator: '<S128>/ET >= PT'
         *  RelationalOperator: '<S131>/Compare'
         *  UnitDelay: '<S125>/z^-1 Q' *)
        AlarmSettledHigh := (AlarmSettledHigh AND (rtb_IN0_p >= 300.0)) OR (z1Q_DSTATE_k AND (SettledTurb >= 2.0999999999999996));
        (* Logic: '<S95>/NOT Q (free running)' incorporates:
         *  UnitDelay: '<S95>/z^-1 cycle Q' *)
        AlarmBackwashFault :=  NOT z1cycleQ_DSTATE;
        (* Product: '<S137>/IN ? : 0' incorporates:
         *  Constant: '<S137>/dt'
         *  Constant: '<S95>/PT 900 s'
         *  DataTypeConversion: '<S137>/BOOL_TO_REAL IN'
         *  MinMax: '<S137>/MIN PT'
         *  Sum: '<S137>/ET + dt'
         *  UnitDelay: '<S137>/z^-1 ET' *)
        rtb_IN0_co := MIN(z1ET_DSTATE_la + 0.1, 900.0) * BOOL_TO_LREAL(AlarmBackwashFault);
        (* Logic: '<S137>/AND Q' incorporates:
         *  Constant: '<S95>/PT 900 s'
         *  RelationalOperator: '<S137>/ET >= PT' *)
        rtb_Compare_d1 := AlarmBackwashFault AND (rtb_IN0_co >= 900.0);
        (* Logic: '<S95>/AND pulse not OFF' *)
        AlarmBackwashFault := rtb_Compare_d1 AND rtb_NOTinhibit_b_tmp;
        (* RelationalOperator: '<S141>/Compare' incorporates:
         *  Constant: '<S141>/Constant'
         *  UnitDelay: '<S95>/z^-1 next clarifier' *)
        BwBlocked := z1nextclarifier_DSTATE = 1.0;
        (* UnitDelay: '<S95>/z^-1 blow active' *)
        rtb_Compare_fm_0 := z1blowactive_DSTATE[0];
        (* Switch: '<S95>/start blow-down?' incorporates:
         *  Constant: '<S140>/Constant'
         *  Logic: '<S95>/AND set mask'
         *  RelationalOperator: '<S140>/Compare'
         *  SignalConversion: '<S95>/ConcatBufferAtone-hot nextIn1' *)
        IF AlarmBackwashFault AND BwBlocked THEN 
            rtb_Compare_fm_0 := SludgeLevel[0] >= 20.0;
        END_IF;
        (* Product: '<S136>/IN ? : 0' incorporates:
         *  Constant: '<S136>/dt'
         *  Constant: '<S95>/PT 60 s'
         *  DataTypeConversion: '<S136>/BOOL_TO_REAL IN'
         *  MinMax: '<S136>/MIN PT'
         *  Sum: '<S136>/ET + dt'
         *  UnitDelay: '<S136>/z^-1 ET' *)
        rtb_IN0_my_0 := MIN(z1ET_DSTATE_e[0] + 0.1, 60.0) * BOOL_TO_LREAL(rtb_Compare_fm_0);
        rtb_IN0_my_idx_0 := rtb_IN0_my_0;
        (* Logic: '<S95>/AND not done' incorporates:
         *  Constant: '<S95>/PT 60 s'
         *  Logic: '<S136>/AND Q'
         *  Logic: '<S95>/NOT done'
         *  RelationalOperator: '<S136>/ET >= PT' *)
        AlarmSludgeHigh_0 := rtb_Compare_fm_0 AND (( NOT rtb_Compare_fm_0) OR (rtb_IN0_my_0 < 60.0));
        rtb_ANDleadcmd_f_idx_0 := AlarmSludgeHigh_0;
        (* Logic: '<S133>/OR set' incorporates:
         *  Constant: '<S142>/Constant'
         *  Constant: '<S143>/Constant'
         *  Logic: '<S133>/AND hold'
         *  Logic: '<S133>/NOT reset'
         *  RelationalOperator: '<S140>/Compare'
         *  RelationalOperator: '<S142>/Compare'
         *  RelationalOperator: '<S143>/Compare'
         *  UnitDelay: '<S133>/z^-1 Q' *)
        AlarmIntakeFault_0 := (SludgeLevel[0] > 70.0) OR ((SludgeLevel[0] >= 50.0) AND z1Q_DSTATE_a[0]);
        rtb_NOTinhibit_o := AlarmIntakeFault_0;
        (* Logic: '<S95>/AND blow-down valves' incorporates:
         *  Logic: '<S95>/OR timed or extra' *)
        BlowDown[0] := (((AlarmSludgeHigh_0 OR AlarmIntakeFault_0) AND rtb_Compare_ng) AND rtb_NOTinhibit_b_tmp_0) AND rtb_NOTinhibit_b_tmp;
        (* RelationalOperator: '<S139>/Compare' incorporates:
         *  Constant: '<S139>/Constant'
         *  RelationalOperator: '<S140>/Compare' *)
        rtb_Compare_fm_0 := SludgeLevel[0] > 85.0;
        (* Product: '<S135>/IN ? : 0' incorporates:
         *  Constant: '<S135>/dt'
         *  Constant: '<S95>/PT 60 s'
         *  DataTypeConversion: '<S135>/BOOL_TO_REAL IN'
         *  MinMax: '<S135>/MIN PT'
         *  Sum: '<S135>/ET + dt'
         *  UnitDelay: '<S135>/z^-1 ET' *)
        rtb_IN0_ne_0 := MIN(z1ET_DSTATE_gc[0] + 0.1, 60.0) * BOOL_TO_LREAL(rtb_Compare_fm_0);
        rtb_IN0_ne_idx_0 := rtb_IN0_ne_0;
        (* Logic: '<S134>/OR set' incorporates:
         *  Constant: '<S138>/Constant'
         *  Constant: '<S95>/PT 60 s'
         *  Logic: '<S134>/AND hold'
         *  Logic: '<S134>/NOT R'
         *  Logic: '<S135>/AND Q'
         *  RelationalOperator: '<S135>/ET >= PT'
         *  RelationalOperator: '<S138>/Compare'
         *  RelationalOperator: '<S140>/Compare'
         *  UnitDelay: '<S134>/z^-1 Q' *)
        AlarmSludgeHigh[0] := (rtb_Compare_fm_0 AND (rtb_IN0_ne_0 >= 60.0)) OR (z1Q_DSTATE_o[0] AND (SludgeLevel[0] >= 70.0));
        (* UnitDelay: '<S95>/z^-1 blow active' *)
        rtb_Compare_fm_0 := z1blowactive_DSTATE[1];
        (* Switch: '<S95>/start blow-down?' incorporates:
         *  Constant: '<S140>/Constant'
         *  Logic: '<S95>/AND set mask'
         *  Logic: '<S95>/NOT CL-1'
         *  RelationalOperator: '<S140>/Compare' *)
        IF AlarmBackwashFault AND ( NOT BwBlocked) THEN 
            rtb_Compare_fm_0 := SludgeLevel[1] >= 20.0;
        END_IF;
        (* Product: '<S136>/IN ? : 0' incorporates:
         *  Constant: '<S136>/dt'
         *  Constant: '<S95>/PT 60 s'
         *  DataTypeConversion: '<S136>/BOOL_TO_REAL IN'
         *  MinMax: '<S136>/MIN PT'
         *  Sum: '<S136>/ET + dt'
         *  UnitDelay: '<S136>/z^-1 ET' *)
        rtb_IN0_my_0 := MIN(z1ET_DSTATE_e[1] + 0.1, 60.0) * BOOL_TO_LREAL(rtb_Compare_fm_0);
        (* Logic: '<S95>/AND not done' incorporates:
         *  Constant: '<S95>/PT 60 s'
         *  Logic: '<S136>/AND Q'
         *  Logic: '<S95>/NOT done'
         *  RelationalOperator: '<S136>/ET >= PT' *)
        AlarmSludgeHigh_0 := rtb_Compare_fm_0 AND (( NOT rtb_Compare_fm_0) OR (rtb_IN0_my_0 < 60.0));
        (* Logic: '<S133>/OR set' incorporates:
         *  Constant: '<S142>/Constant'
         *  Constant: '<S143>/Constant'
         *  Logic: '<S133>/AND hold'
         *  Logic: '<S133>/NOT reset'
         *  RelationalOperator: '<S140>/Compare'
         *  RelationalOperator: '<S142>/Compare'
         *  RelationalOperator: '<S143>/Compare'
         *  UnitDelay: '<S133>/z^-1 Q' *)
        AlarmIntakeFault_0 := (SludgeLevel[1] > 70.0) OR ((SludgeLevel[1] >= 50.0) AND z1Q_DSTATE_a[1]);
        (* Logic: '<S95>/AND blow-down valves' incorporates:
         *  Logic: '<S95>/OR timed or extra' *)
        BlowDown[1] := (((AlarmSludgeHigh_0 OR AlarmIntakeFault_0) AND rtb_Compare_ng) AND rtb_NOTinhibit_b_tmp_0) AND rtb_NOTinhibit_b_tmp;
        (* RelationalOperator: '<S139>/Compare' incorporates:
         *  Constant: '<S139>/Constant'
         *  RelationalOperator: '<S140>/Compare' *)
        rtb_Compare_fm_0 := SludgeLevel[1] > 85.0;
        (* Product: '<S135>/IN ? : 0' incorporates:
         *  Constant: '<S135>/dt'
         *  Constant: '<S95>/PT 60 s'
         *  DataTypeConversion: '<S135>/BOOL_TO_REAL IN'
         *  MinMax: '<S135>/MIN PT'
         *  Sum: '<S135>/ET + dt'
         *  UnitDelay: '<S135>/z^-1 ET' *)
        rtb_IN0_ne_0 := MIN(z1ET_DSTATE_gc[1] + 0.1, 60.0) * BOOL_TO_LREAL(rtb_Compare_fm_0);
        (* Logic: '<S134>/OR set' incorporates:
         *  Constant: '<S138>/Constant'
         *  Constant: '<S95>/PT 60 s'
         *  Logic: '<S134>/AND hold'
         *  Logic: '<S134>/NOT R'
         *  Logic: '<S135>/AND Q'
         *  RelationalOperator: '<S135>/ET >= PT'
         *  RelationalOperator: '<S138>/Compare'
         *  RelationalOperator: '<S140>/Compare'
         *  UnitDelay: '<S134>/z^-1 Q' *)
        AlarmSludgeHigh[1] := (rtb_Compare_fm_0 AND (rtb_IN0_ne_0 >= 60.0)) OR (z1Q_DSTATE_o[1] AND (SludgeLevel[1] >= 70.0));
        (* Switch: '<S95>/alternate' *)
        IF AlarmBackwashFault THEN 
            (* Update for UnitDelay: '<S95>/z^-1 next clarifier' incorporates:
             *  Constant: '<S95>/three'
             *  Sum: '<S95>/3 - next' *)
            z1nextclarifier_DSTATE := 3.0 - z1nextclarifier_DSTATE;
        END_IF;
        (* End of Switch: '<S95>/alternate' *)
        
        (* RelationalOperator: '<S145>/Compare' incorporates:
         *  Constant: '<S145>/Constant' *)
        AlarmFilterHL[0] := FilterHL[0] > 2.5;
        AlarmFilterHL[1] := FilterHL[1] > 2.5;
        AlarmFilterHL[2] := FilterHL[2] > 2.5;
        AlarmFilterHL[3] := FilterHL[3] > 2.5;
        (* MATLAB Function: '<S96>/SFC Backwash sequencer' incorporates:
         *  Constant: '<S96>/Ts' *)
        (* MF_FILTER_SEQUENCER - Treatment works, sections 5-8 (TreatmentPlantController.m): *)
        (* filter enable / disable, backwash requests (head loss, filtrate turbidity, *)
        (* run time, operator), start of one backwash (permissives, dirtiest first) and *)
        (* the 4-step sequence DRAIN -> AIR SCOUR -> WATER WASH -> RINSE, with blower / *)
        (* wash-pump feedback supervision and abort. *)
        (* Body of the 'SFC Backwash sequencer' MATLAB Function block in WaterPLC.slx *)
        (* (PLC Coder turns it into a FUNCTION_BLOCK). Filter step: *)
        (* 0 SERVICE 1 DRAIN 2 AIR SCOUR 3 WATER WASH 4 RINSE 5 DISABLED 6 ABORTED *)
        (* MATLAB Function 'PLC_Main/FB_Treatment/S5 Filters/SFC Backwash sequencer': '<S146>:1' *)
        (* '<S146>:1:12' HL_BW = 2.0; *)
        (* '<S146>:1:12' HL_DELAY = 60; *)
        (* '<S146>:1:12' TURB_BW = 0.3; *)
        (* '<S146>:1:12' TURB_DELAY = 120; *)
        (* '<S146>:1:12' RUN_MAX = 86400; *)
        (* '<S146>:1:13' STEP_TIME = [120 180 300 300]; *)
        (* '<S146>:1:13' CW_MIN = 35; *)
        (* '<S146>:1:13' MIN_IN_SERVICE = 2; *)
        (* '<S146>:1:13' AUX_FB = 10; *)
        (* '<S146>:1:16' if isempty(step) *)
        (* ---- commands from the HMI (applied before the scan) ------------------------- *)
        (* '<S146>:1:23' if Reset *)
        IF b_Reset <> 0.0 THEN 
            (* '<S146>:1:24' bwFault = false; *)
            bwFault := FALSE;
            (* '<S146>:1:25' for i = 1:4 *)
            (* '<S146>:1:26' if step(i) == 6 *)
            IF b_step[0] = 6.0 THEN 
                (* '<S146>:1:26' , *)
                (* '<S146>:1:26' step(i) = 0; *)
                b_step[0] := 0.0;
            END_IF;
            (* aborted filters back in service *)
            (* '<S146>:1:26' if step(i) == 6 *)
            IF b_step[1] = 6.0 THEN 
                (* '<S146>:1:26' , *)
                (* '<S146>:1:26' step(i) = 0; *)
                b_step[1] := 0.0;
            END_IF;
            (* aborted filters back in service *)
            (* '<S146>:1:26' if step(i) == 6 *)
            IF b_step[2] = 6.0 THEN 
                (* '<S146>:1:26' , *)
                (* '<S146>:1:26' step(i) = 0; *)
                b_step[2] := 0.0;
            END_IF;
            (* aborted filters back in service *)
            (* '<S146>:1:26' if step(i) == 6 *)
            IF b_step[3] = 6.0 THEN 
                (* '<S146>:1:26' , *)
                (* '<S146>:1:26' step(i) = 0; *)
                b_step[3] := 0.0;
            END_IF;
            (* aborted filters back in service *)
        END_IF;
        (* '<S146>:1:29' for i = 1:4 *)
        (* ---- 5. filter enable and backwash requests ----------------------------------- *)
        (* '<S146>:1:34' for i = 1:4 *)
        (* '<S146>:1:41' svc = false(1, 4); *)
        (* '<S146>:1:41' nSvc = 0; *)
        nSvc := -1;
        (* '<S146>:1:42' for i = 1:4 *)
        (* '<S146>:1:46' BwReq = false(1, 4); *)
        (* '<S146>:1:47' for i = 1:4 *)
        FOR b_i := 0 TO 3 DO 
            (* '<S146>:1:30' if BwCmd(i) *)
            IF BwCmd[b_i] <> 0.0 THEN 
                (* '<S146>:1:30' , *)
                (* '<S146>:1:30' manualBw(i) = true; *)
                manualBw[b_i] := TRUE;
            END_IF;
            (* startBackwash (accepted only in service) *)
            (* '<S146>:1:35' if ~FilterEnabled(i) && step(i) == 0 *)
            rtb_BOOL_TO_REALIN_k_0 := FilterEnabled[b_i];
            temp1 := FALSE;
            IF rtb_BOOL_TO_REALIN_k_0 = 0.0 THEN 
                IF b_step[b_i] = 0.0 THEN 
                    (* '<S146>:1:36' step(i) = 5; *)
                    b_step[b_i] := 5.0;
                    (* '<S146>:1:36' manualBw(i) = false; *)
                    manualBw[b_i] := FALSE;
                ELSE 
                    temp1 := TRUE;
                END_IF;
            ELSE 
                temp1 := TRUE;
            END_IF;
            IF temp1 THEN 
                IF rtb_BOOL_TO_REALIN_k_0 <> 0.0 THEN 
                    IF b_step[b_i] = 5.0 THEN 
                        (* '<S146>:1:37' elseif FilterEnabled(i) && step(i) == 5 *)
                        (* '<S146>:1:38' step(i) = 0; *)
                        b_step[b_i] := 0.0;
                    END_IF;
                END_IF;
            END_IF;
            (* '<S146>:1:43' svc(i) = step(i) == 0; *)
            rtb_Compare_fm_0 := b_step[b_i] = 0.0;
            (* '<S146>:1:44' if svc(i) *)
            IF rtb_Compare_fm_0 THEN 
                (* '<S146>:1:44' , *)
                (* '<S146>:1:44' nSvc = nSvc + 1; *)
                nSvc := nSvc + 1;
                (* '<S146>:1:48' , *)
                (* '<S146>:1:48' runTime(i) = runTime(i) + Ts; *)
                runTime[b_i] := runTime[b_i] + 0.1;
                IF FilterHL[b_i] > 2.0 THEN 
                    rtb_NOTR_d := TRUE;
                ELSE 
                    rtb_NOTR_d := FALSE;
                END_IF;
            ELSE 
                rtb_NOTR_d := FALSE;
            END_IF;
            (* '<S146>:1:48' if svc(i) *)
            (* '<S146>:1:49' [etHl(i), hlQ] = ton(etHl(i), svc(i) && HL(i) > HL_BW, HL_DELAY, Ts); *)
            (* IEC TON (Ton.m) *)
            (* '<S146>:1:113' if in *)
            IF rtb_NOTR_d THEN 
                (* '<S146>:1:113' , *)
                (* '<S146>:1:113' et = min(et + dt, pt); *)
                rtb_BOOL_TO_REALIN_k_0 := MIN(etHl[b_i] + 0.1, 60.0);
            ELSE 
                (* '<S146>:1:113' else *)
                (* '<S146>:1:113' , *)
                (* '<S146>:1:113' et = 0; *)
                rtb_BOOL_TO_REALIN_k_0 := 0.0;
            END_IF;
            (* '<S146>:1:114' q = in && et >= pt; *)
            IF rtb_NOTR_d AND (rtb_BOOL_TO_REALIN_k_0 >= 60.0) THEN 
                hlQ := TRUE;
            ELSE 
                hlQ := FALSE;
            END_IF;
            etHl[b_i] := rtb_BOOL_TO_REALIN_k_0;
            (* '<S146>:1:50' [etTu(i), tuQ] = ton(etTu(i), svc(i) && Turb(i) > TURB_BW, TURB_DELAY, Ts); *)
            IF rtb_Compare_fm_0 THEN 
                IF FilterTurb[b_i] > 0.3 THEN 
                    rtb_NOTR_d := TRUE;
                ELSE 
                    rtb_NOTR_d := FALSE;
                END_IF;
            ELSE 
                rtb_NOTR_d := FALSE;
            END_IF;
            (* IEC TON (Ton.m) *)
            (* '<S146>:1:113' if in *)
            IF rtb_NOTR_d THEN 
                (* '<S146>:1:113' , *)
                (* '<S146>:1:113' et = min(et + dt, pt); *)
                rtb_BOOL_TO_REALIN_k_0 := MIN(etTu[b_i] + 0.1, 120.0);
            ELSE 
                (* '<S146>:1:113' else *)
                (* '<S146>:1:113' , *)
                (* '<S146>:1:113' et = 0; *)
                rtb_BOOL_TO_REALIN_k_0 := 0.0;
            END_IF;
            (* '<S146>:1:114' q = in && et >= pt; *)
            IF rtb_NOTR_d AND (rtb_BOOL_TO_REALIN_k_0 >= 120.0) THEN 
                tuQ := TRUE;
            ELSE 
                tuQ := FALSE;
            END_IF;
            etTu[b_i] := rtb_BOOL_TO_REALIN_k_0;
            (* '<S146>:1:51' BwReq(i) = svc(i) && (hlQ || tuQ || runTime(i) >= RUN_MAX || manualBw(i)); *)
            IF rtb_Compare_fm_0 THEN 
                IF hlQ OR tuQ THEN 
                    rtb_BwReq[b_i] := TRUE;
                ELSIF runTime[b_i] >= 86400.0 THEN 
                    rtb_BwReq[b_i] := TRUE;
                ELSIF manualBw[b_i] THEN 
                    rtb_BwReq[b_i] := TRUE;
                ELSE 
                    rtb_BwReq[b_i] := FALSE;
                END_IF;
            ELSE 
                rtb_BwReq[b_i] := FALSE;
            END_IF;
        END_FOR;
        (* ---- 6. start one backwash ------------------------------------------------------ *)
        (* '<S146>:1:55' permit = bwActive == 0 && ~EStop && ~PowerFail && ~bwFault && Cw > CW_MIN ... *)
        (* '<S146>:1:56'     && nSvc - 1 >= MIN_IN_SERVICE && ~Off; *)
        IF ((((((b_bwActive = 0.0) AND rtb_Compare_ng) AND rtb_NOTinhibit_b_tmp_0) AND ( NOT bwFault)) AND (ResLevel > 35.0)) AND (nSvc >= 2)) AND rtb_NOTinhibit_b_tmp THEN 
            permit := TRUE;
        ELSE 
            permit := FALSE;
        END_IF;
        (* '<S146>:1:57' anyWant = false; *)
        anyWant := FALSE;
        (* '<S146>:1:57' k = 0; *)
        k := -1;
        (* '<S146>:1:57' best = -1; *)
        best := -1.0;
        (* '<S146>:1:58' for i = 1:4 *)
        FOR f_i := 0 TO 3 DO 
            (* '<S146>:1:59' if BwReq(i) && (Auto || manualBw(i)) *)
            IF rtb_BwReq[f_i] THEN 
                temp1 := FALSE;
                IF rtb_Compare_ey THEN 
                    temp1 := TRUE;
                ELSIF manualBw[f_i] THEN 
                    temp1 := TRUE;
                END_IF;
                IF temp1 THEN 
                    (* '<S146>:1:60' anyWant = true; *)
                    anyWant := TRUE;
                    (* '<S146>:1:61' if HL(i) > best *)
                    rtb_BOOL_TO_REALIN_k_0 := FilterHL[f_i];
                    IF rtb_BOOL_TO_REALIN_k_0 > best THEN 
                        (* '<S146>:1:61' , *)
                        (* '<S146>:1:61' best = HL(i); *)
                        best := rtb_BOOL_TO_REALIN_k_0;
                        (* '<S146>:1:61' k = i; *)
                        k := f_i;
                    END_IF;
                    (* dirtiest filter first *)
                END_IF;
            END_IF;
        END_FOR;
        (* '<S146>:1:64' BwBlocked = anyWant && ~permit && bwActive == 0; *)
        IF (anyWant AND ( NOT permit)) AND (b_bwActive = 0.0) THEN 
            BwBlocked := TRUE;
        ELSE 
            BwBlocked := FALSE;
        END_IF;
        (* '<S146>:1:65' if permit && anyWant *)
        IF permit AND anyWant THEN 
            (* '<S146>:1:66' bwActive = k; *)
            b_bwActive := DINT_TO_LREAL(k) + 1.0;
            (* '<S146>:1:66' step(k) = 1; *)
            b_step[k] := 1.0;
            (* '<S146>:1:66' manualBw(k) = false; *)
            manualBw[k] := FALSE;
            (* '<S146>:1:66' etStep = 0; *)
            etStep := 0.0;
        END_IF;
        (* ---- 7. backwash sequence ------------------------------------------------------ *)
        (* '<S146>:1:70' if bwActive > 0 *)
        IF b_bwActive > 0.0 THEN 
            (* '<S146>:1:71' k = bwActive; *)
            (* '<S146>:1:71' s = step(k); *)
            (* '<S146>:1:72' auxBad = (s == 2 && ~BlowerRun) || (s == 3 && ~BwPumpRun); *)
            rtb_BOOL_TO_REALIN_k_idx_0 := b_step[TRUNC(b_bwActive) - 1];
            temp1 := FALSE;
            IF rtb_BOOL_TO_REALIN_k_idx_0 = 2.0 THEN 
                IF BlowerRunning = 0.0 THEN 
                    rtb_Compare_ey := TRUE;
                ELSE 
                    temp1 := TRUE;
                END_IF;
            ELSE 
                temp1 := TRUE;
            END_IF;
            IF temp1 THEN 
                IF rtb_BOOL_TO_REALIN_k_idx_0 = 3.0 THEN 
                    IF BwPumpRunning = 0.0 THEN 
                        rtb_Compare_ey := TRUE;
                    ELSE 
                        rtb_Compare_ey := FALSE;
                    END_IF;
                ELSE 
                    rtb_Compare_ey := FALSE;
                END_IF;
            END_IF;
            (* '<S146>:1:73' [etAux, fbQ] = ton(etAux, auxBad, AUX_FB, Ts); *)
            (* IEC TON (Ton.m) *)
            (* '<S146>:1:113' if in *)
            IF rtb_Compare_ey THEN 
                (* '<S146>:1:113' , *)
                (* '<S146>:1:113' et = min(et + dt, pt); *)
                rtb_BOOL_TO_REALIN_k_0 := MIN(etAux + 0.1, 10.0);
            ELSE 
                (* '<S146>:1:113' else *)
                (* '<S146>:1:113' , *)
                (* '<S146>:1:113' et = 0; *)
                rtb_BOOL_TO_REALIN_k_0 := 0.0;
            END_IF;
            (* '<S146>:1:114' q = in && et >= pt; *)
            IF rtb_Compare_ey AND (rtb_BOOL_TO_REALIN_k_0 >= 10.0) THEN 
                fbQ := TRUE;
            ELSE 
                fbQ := FALSE;
            END_IF;
            etAux := rtb_BOOL_TO_REALIN_k_0;
            (* '<S146>:1:74' if fbQ || EStop || PowerFail *)
            IF (fbQ OR rtb_Compare_mq) OR rtb_NOTmainsOK_c THEN 
                (* '<S146>:1:75' bwFault = true; *)
                bwFault := TRUE;
                (* abort: filter held out of service *)
                (* '<S146>:1:76' step(k) = 6; *)
                b_step[TRUNC(b_bwActive) - 1] := 6.0;
                (* '<S146>:1:76' bwActive = 0; *)
                b_bwActive := 0.0;
                (* '<S146>:1:76' etStep = 0; *)
                etStep := 0.0;
                (* '<S146>:1:76' etAux = 0; *)
                etAux := 0.0;
            ELSE 
                (* '<S146>:1:77' else *)
                (* '<S146>:1:78' [etStep, stQ] = ton(etStep, true, STEP_TIME(s), Ts); *)
                (* IEC TON (Ton.m) *)
                (* '<S146>:1:113' if in *)
                (* '<S146>:1:113' , *)
                (* '<S146>:1:113' et = min(et + dt, pt); *)
                rtb_BOOL_TO_REALIN_k_idx_1 := INT_TO_LREAL(b_d[TRUNC(rtb_BOOL_TO_REALIN_k_idx_0) - 1]);
                rtb_BOOL_TO_REALIN_k_0 := MIN(etStep + 0.1, rtb_BOOL_TO_REALIN_k_idx_1);
                (* '<S146>:1:114' q = in && et >= pt; *)
                IF rtb_BOOL_TO_REALIN_k_0 >= rtb_BOOL_TO_REALIN_k_idx_1 THEN 
                    stQ := TRUE;
                ELSE 
                    stQ := FALSE;
                END_IF;
                etStep := rtb_BOOL_TO_REALIN_k_0;
                (* '<S146>:1:79' if stQ *)
                IF stQ THEN 
                    (* '<S146>:1:80' etStep = 0; *)
                    etStep := 0.0;
                    (* '<S146>:1:80' etAux = 0; *)
                    etAux := 0.0;
                    (* '<S146>:1:81' if s < 4 *)
                    IF rtb_BOOL_TO_REALIN_k_idx_0 < 4.0 THEN 
                        (* '<S146>:1:82' step(k) = s + 1; *)
                        b_step[TRUNC(b_bwActive) - 1] := rtb_BOOL_TO_REALIN_k_idx_0 + 1.0;
                    ELSE 
                        (* '<S146>:1:83' else *)
                        (* '<S146>:1:84' step(k) = 0; *)
                        b_step[TRUNC(b_bwActive) - 1] := 0.0;
                        (* '<S146>:1:84' runTime(k) = 0; *)
                        runTime[TRUNC(b_bwActive) - 1] := 0.0;
                        (* '<S146>:1:84' bwActive = 0; *)
                        b_bwActive := 0.0;
                        (* '<S146>:1:84' bwCount = bwCount + 1; *)
                        b_bwCount := b_bwCount + 1.0;
                    END_IF;
                END_IF;
            END_IF;
        ELSE 
            (* '<S146>:1:88' else *)
            (* '<S146>:1:89' etAux = 0; *)
            etAux := 0.0;
        END_IF;
        (* ---- 8. write outputs ------------------------------------------------------------ *)
        (* '<S146>:1:93' Inlet = false(1, 4); *)
        (* '<S146>:1:93' Outlet = false(1, 4); *)
        (* '<S146>:1:93' Waste = false(1, 4); *)
        (* '<S146>:1:93' Wash = false(1, 4); *)
        (* '<S146>:1:94' anyAir = false; *)
        anyAir := FALSE;
        (* '<S146>:1:94' anyWater = false; *)
        anyWater := FALSE;
        (* '<S146>:1:94' NoFilter = true; *)
        AlarmNoFilter := TRUE;
        (* '<S146>:1:95' for i = 1:4 *)
        (* '<S146>:1:96' s = step(i); *)
        (* '<S146>:1:97' Inlet(i) = s == 0 || s == 4; *)
        IF b_step[0] = 0.0 THEN 
            FilterInlet[0] := TRUE;
            FilterOutlet[0] := TRUE;
        ELSE 
            IF b_step[0] = 4.0 THEN 
                FilterInlet[0] := TRUE;
            ELSE 
                FilterInlet[0] := FALSE;
            END_IF;
            IF b_step[0] = 1.0 THEN 
                FilterOutlet[0] := TRUE;
            ELSE 
                FilterOutlet[0] := FALSE;
            END_IF;
        END_IF;
        (* '<S146>:1:98' Outlet(i) = s == 0 || s == 1; *)
        (* '<S146>:1:99' Waste(i) = s == 4; *)
        FilterWaste[0] := b_step[0] = 4.0;
        (* '<S146>:1:100' Wash(i) = s == 2 || s == 3; *)
        IF b_step[0] = 2.0 THEN 
            FilterWash[0] := TRUE;
            (* '<S146>:1:101' , *)
            (* '<S146>:1:101' anyAir = true; *)
            anyAir := TRUE;
        ELSIF b_step[0] = 3.0 THEN 
            FilterWash[0] := TRUE;
        ELSE 
            FilterWash[0] := FALSE;
        END_IF;
        (* '<S146>:1:101' if s == 2 *)
        (* '<S146>:1:102' if s == 3 *)
        IF b_step[0] = 3.0 THEN 
            (* '<S146>:1:102' , *)
            (* '<S146>:1:102' anyWater = true; *)
            anyWater := TRUE;
        END_IF;
        (* '<S146>:1:103' if s == 0 *)
        IF b_step[0] = 0.0 THEN 
            (* '<S146>:1:103' , *)
            (* '<S146>:1:103' NoFilter = false; *)
            AlarmNoFilter := FALSE;
        END_IF;
        (* '<S146>:1:96' s = step(i); *)
        (* '<S146>:1:97' Inlet(i) = s == 0 || s == 4; *)
        IF b_step[1] = 0.0 THEN 
            FilterInlet[1] := TRUE;
            FilterOutlet[1] := TRUE;
        ELSE 
            IF b_step[1] = 4.0 THEN 
                FilterInlet[1] := TRUE;
            ELSE 
                FilterInlet[1] := FALSE;
            END_IF;
            IF b_step[1] = 1.0 THEN 
                FilterOutlet[1] := TRUE;
            ELSE 
                FilterOutlet[1] := FALSE;
            END_IF;
        END_IF;
        (* '<S146>:1:98' Outlet(i) = s == 0 || s == 1; *)
        (* '<S146>:1:99' Waste(i) = s == 4; *)
        FilterWaste[1] := b_step[1] = 4.0;
        (* '<S146>:1:100' Wash(i) = s == 2 || s == 3; *)
        IF b_step[1] = 2.0 THEN 
            FilterWash[1] := TRUE;
            (* '<S146>:1:101' , *)
            (* '<S146>:1:101' anyAir = true; *)
            anyAir := TRUE;
        ELSIF b_step[1] = 3.0 THEN 
            FilterWash[1] := TRUE;
        ELSE 
            FilterWash[1] := FALSE;
        END_IF;
        (* '<S146>:1:101' if s == 2 *)
        (* '<S146>:1:102' if s == 3 *)
        IF b_step[1] = 3.0 THEN 
            (* '<S146>:1:102' , *)
            (* '<S146>:1:102' anyWater = true; *)
            anyWater := TRUE;
        END_IF;
        (* '<S146>:1:103' if s == 0 *)
        IF b_step[1] = 0.0 THEN 
            (* '<S146>:1:103' , *)
            (* '<S146>:1:103' NoFilter = false; *)
            AlarmNoFilter := FALSE;
        END_IF;
        (* '<S146>:1:96' s = step(i); *)
        (* '<S146>:1:97' Inlet(i) = s == 0 || s == 4; *)
        IF b_step[2] = 0.0 THEN 
            FilterInlet[2] := TRUE;
            FilterOutlet[2] := TRUE;
        ELSE 
            IF b_step[2] = 4.0 THEN 
                FilterInlet[2] := TRUE;
            ELSE 
                FilterInlet[2] := FALSE;
            END_IF;
            IF b_step[2] = 1.0 THEN 
                FilterOutlet[2] := TRUE;
            ELSE 
                FilterOutlet[2] := FALSE;
            END_IF;
        END_IF;
        (* '<S146>:1:98' Outlet(i) = s == 0 || s == 1; *)
        (* '<S146>:1:99' Waste(i) = s == 4; *)
        FilterWaste[2] := b_step[2] = 4.0;
        (* '<S146>:1:100' Wash(i) = s == 2 || s == 3; *)
        IF b_step[2] = 2.0 THEN 
            FilterWash[2] := TRUE;
            (* '<S146>:1:101' , *)
            (* '<S146>:1:101' anyAir = true; *)
            anyAir := TRUE;
        ELSIF b_step[2] = 3.0 THEN 
            FilterWash[2] := TRUE;
        ELSE 
            FilterWash[2] := FALSE;
        END_IF;
        (* '<S146>:1:101' if s == 2 *)
        (* '<S146>:1:102' if s == 3 *)
        IF b_step[2] = 3.0 THEN 
            (* '<S146>:1:102' , *)
            (* '<S146>:1:102' anyWater = true; *)
            anyWater := TRUE;
        END_IF;
        (* '<S146>:1:103' if s == 0 *)
        IF b_step[2] = 0.0 THEN 
            (* '<S146>:1:103' , *)
            (* '<S146>:1:103' NoFilter = false; *)
            AlarmNoFilter := FALSE;
        END_IF;
        (* '<S146>:1:96' s = step(i); *)
        (* '<S146>:1:97' Inlet(i) = s == 0 || s == 4; *)
        IF b_step[3] = 0.0 THEN 
            FilterInlet[3] := TRUE;
            FilterOutlet[3] := TRUE;
        ELSE 
            IF b_step[3] = 4.0 THEN 
                FilterInlet[3] := TRUE;
            ELSE 
                FilterInlet[3] := FALSE;
            END_IF;
            IF b_step[3] = 1.0 THEN 
                FilterOutlet[3] := TRUE;
            ELSE 
                FilterOutlet[3] := FALSE;
            END_IF;
        END_IF;
        (* '<S146>:1:98' Outlet(i) = s == 0 || s == 1; *)
        (* '<S146>:1:99' Waste(i) = s == 4; *)
        FilterWaste[3] := b_step[3] = 4.0;
        (* '<S146>:1:100' Wash(i) = s == 2 || s == 3; *)
        IF b_step[3] = 2.0 THEN 
            FilterWash[3] := TRUE;
            (* '<S146>:1:101' , *)
            (* '<S146>:1:101' anyAir = true; *)
            anyAir := TRUE;
        ELSIF b_step[3] = 3.0 THEN 
            FilterWash[3] := TRUE;
        ELSE 
            FilterWash[3] := FALSE;
        END_IF;
        (* '<S146>:1:101' if s == 2 *)
        (* '<S146>:1:102' if s == 3 *)
        IF b_step[3] = 3.0 THEN 
            (* '<S146>:1:102' , *)
            (* '<S146>:1:102' anyWater = true; *)
            anyWater := TRUE;
        END_IF;
        (* '<S146>:1:103' if s == 0 *)
        IF b_step[3] = 0.0 THEN 
            (* '<S146>:1:103' , *)
            (* '<S146>:1:103' NoFilter = false; *)
            AlarmNoFilter := FALSE;
        END_IF;
        (* '<S146>:1:105' run = ~EStop && ~PowerFail && bwActive > 0; *)
        IF (rtb_Compare_ng AND rtb_NOTinhibit_b_tmp_0) AND (b_bwActive > 0.0) THEN 
            run := TRUE;
        ELSE 
            run := FALSE;
        END_IF;
        (* '<S146>:1:106' Blower = run && anyAir; *)
        IF run AND anyAir THEN 
            AirBlower := TRUE;
        ELSE 
            AirBlower := FALSE;
        END_IF;
        (* '<S146>:1:107' BwPump = run && anyWater; *)
        IF run AND anyWater THEN 
            BwPump := TRUE;
        ELSE 
            BwPump := FALSE;
        END_IF;
        (* '<S146>:1:108' Step = step; *)
        (* '<S146>:1:108' BwActive = bwActive; *)
        BwActive := b_bwActive;
        (* '<S146>:1:108' BwCount = bwCount; *)
        BwCount := b_bwCount;
        (* '<S146>:1:108' BwFault = bwFault; *)
        AlarmBackwashFault := bwFault;
        FilterStep[0] := b_step[0];
        (* Product: '<S148>/IN ? : 0' incorporates:
         *  Constant: '<S148>/dt'
         *  Constant: '<S96>/PT 60 s'
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN'
         *  MinMax: '<S148>/MIN PT'
         *  Sum: '<S148>/ET + dt'
         *  UnitDelay: '<S148>/z^-1 ET' *)
        rtb_BOOL_TO_REALIN_k_0 := MIN(z1ET_DSTATE_h[0] + 0.1, 60.0) * BOOL_TO_LREAL(AlarmFilterHL[0]);
        rtb_BOOL_TO_REALIN_k_idx_0 := rtb_BOOL_TO_REALIN_k_0;
        (* Logic: '<S147>/OR set' incorporates:
         *  Constant: '<S144>/Constant'
         *  Constant: '<S96>/PT 60 s'
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN'
         *  Logic: '<S147>/AND hold'
         *  Logic: '<S147>/NOT R'
         *  Logic: '<S148>/AND Q'
         *  RelationalOperator: '<S144>/Compare'
         *  RelationalOperator: '<S148>/ET >= PT'
         *  UnitDelay: '<S147>/z^-1 Q' *)
        rtb_Compare_mq := (AlarmFilterHL[0] AND (rtb_BOOL_TO_REALIN_k_0 >= 60.0)) OR (z1Q_DSTATE_bj[0] AND (FilterHL[0] >= 2.0));
        AlarmFilterHL[0] := rtb_Compare_mq;
        (* Update for UnitDelay: '<S92>/z^-1 filter step' incorporates:
         *  MATLAB Function: '<S96>/SFC Backwash sequencer' *)
        z1filterstep_DSTATE[0] := b_step[0];
        (* MATLAB Function: '<S96>/SFC Backwash sequencer' *)
        FilterStep[1] := b_step[1];
        (* Product: '<S148>/IN ? : 0' incorporates:
         *  Constant: '<S148>/dt'
         *  Constant: '<S96>/PT 60 s'
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN'
         *  MinMax: '<S148>/MIN PT'
         *  Sum: '<S148>/ET + dt'
         *  UnitDelay: '<S148>/z^-1 ET' *)
        rtb_BOOL_TO_REALIN_k_0 := MIN(z1ET_DSTATE_h[1] + 0.1, 60.0) * BOOL_TO_LREAL(AlarmFilterHL[1]);
        rtb_BOOL_TO_REALIN_k_idx_1 := rtb_BOOL_TO_REALIN_k_0;
        (* Logic: '<S147>/OR set' incorporates:
         *  Constant: '<S144>/Constant'
         *  Constant: '<S96>/PT 60 s'
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN'
         *  Logic: '<S147>/AND hold'
         *  Logic: '<S147>/NOT R'
         *  Logic: '<S148>/AND Q'
         *  RelationalOperator: '<S144>/Compare'
         *  RelationalOperator: '<S148>/ET >= PT'
         *  UnitDelay: '<S147>/z^-1 Q' *)
        rtb_NOTmainsOK_c := (AlarmFilterHL[1] AND (rtb_BOOL_TO_REALIN_k_0 >= 60.0)) OR (z1Q_DSTATE_bj[1] AND (FilterHL[1] >= 2.0));
        AlarmFilterHL[1] := rtb_NOTmainsOK_c;
        (* Update for UnitDelay: '<S92>/z^-1 filter step' incorporates:
         *  MATLAB Function: '<S96>/SFC Backwash sequencer' *)
        z1filterstep_DSTATE[1] := b_step[1];
        (* MATLAB Function: '<S96>/SFC Backwash sequencer' *)
        FilterStep[2] := b_step[2];
        (* Product: '<S148>/IN ? : 0' incorporates:
         *  Constant: '<S148>/dt'
         *  Constant: '<S96>/PT 60 s'
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN'
         *  MinMax: '<S148>/MIN PT'
         *  Sum: '<S148>/ET + dt'
         *  UnitDelay: '<S148>/z^-1 ET' *)
        rtb_BOOL_TO_REALIN_k_0 := MIN(z1ET_DSTATE_h[2] + 0.1, 60.0) * BOOL_TO_LREAL(AlarmFilterHL[2]);
        rtb_BOOL_TO_REALIN_k_idx_2 := rtb_BOOL_TO_REALIN_k_0;
        (* Logic: '<S147>/OR set' incorporates:
         *  Constant: '<S144>/Constant'
         *  Constant: '<S96>/PT 60 s'
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN'
         *  Logic: '<S147>/AND hold'
         *  Logic: '<S147>/NOT R'
         *  Logic: '<S148>/AND Q'
         *  RelationalOperator: '<S144>/Compare'
         *  RelationalOperator: '<S148>/ET >= PT'
         *  UnitDelay: '<S147>/z^-1 Q' *)
        rtb_Compare_ey := (AlarmFilterHL[2] AND (rtb_BOOL_TO_REALIN_k_0 >= 60.0)) OR (z1Q_DSTATE_bj[2] AND (FilterHL[2] >= 2.0));
        AlarmFilterHL[2] := rtb_Compare_ey;
        (* Update for UnitDelay: '<S92>/z^-1 filter step' incorporates:
         *  MATLAB Function: '<S96>/SFC Backwash sequencer' *)
        z1filterstep_DSTATE[2] := b_step[2];
        (* MATLAB Function: '<S96>/SFC Backwash sequencer' *)
        FilterStep[3] := b_step[3];
        (* Product: '<S148>/IN ? : 0' incorporates:
         *  Constant: '<S148>/dt'
         *  Constant: '<S96>/PT 60 s'
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN'
         *  MinMax: '<S148>/MIN PT'
         *  Sum: '<S148>/ET + dt'
         *  UnitDelay: '<S148>/z^-1 ET' *)
        rtb_BOOL_TO_REALIN_k_0 := MIN(z1ET_DSTATE_h[3] + 0.1, 60.0) * BOOL_TO_LREAL(AlarmFilterHL[3]);
        (* Logic: '<S147>/OR set' incorporates:
         *  Constant: '<S144>/Constant'
         *  Constant: '<S96>/PT 60 s'
         *  DataTypeConversion: '<S148>/BOOL_TO_REAL IN'
         *  Logic: '<S147>/AND hold'
         *  Logic: '<S147>/NOT R'
         *  Logic: '<S148>/AND Q'
         *  RelationalOperator: '<S144>/Compare'
         *  RelationalOperator: '<S148>/ET >= PT'
         *  UnitDelay: '<S147>/z^-1 Q' *)
        rtb_Compare_ng := (AlarmFilterHL[3] AND (rtb_BOOL_TO_REALIN_k_0 >= 60.0)) OR (z1Q_DSTATE_bj[3] AND (FilterHL[3] >= 2.0));
        AlarmFilterHL[3] := rtb_Compare_ng;
        (* Update for UnitDelay: '<S92>/z^-1 filter step' incorporates:
         *  MATLAB Function: '<S96>/SFC Backwash sequencer' *)
        z1filterstep_DSTATE[3] := b_step[3];
        (* Update for UnitDelay: '<S105>/z^-1 Q' *)
        z1Q_DSTATE := AlarmRawAnalyzer;
        (* Update for UnitDelay: '<S106>/z^-1 Q' *)
        z1Q_DSTATE_f := AlarmRawHigh;
        (* Update for UnitDelay: '<S107>/z^-1 ET' *)
        z1ET_DSTATE := rtb_IN0;
        (* Update for UnitDelay: '<S108>/z^-1 ET' *)
        z1ET_DSTATE_l := rtb_IN0_e;
        (* Update for UnitDelay: '<S98>/z^-1 Q' *)
        z1Q_DSTATE_m := rtb_ORset_o;
        (* Update for UnitDelay: '<S99>/z^-1 Q' *)
        z1Q_DSTATE_g := rtb_ORset_ag;
        (* Update for UnitDelay: '<S116>/z^-1 duty' *)
        z1duty_DSTATE := IntakeDuty;
        (* Update for UnitDelay: '<S116>/z^-1 demand' *)
        z1demand_DSTATE := rtb_ORset_ag;
        (* Update for UnitDelay: '<S121>/z^-1 ET' *)
        z1ET_DSTATE_i := rtb_IN0_g0;
        (* Update for UnitDelay: '<S127>/z^-1 ET' *)
        z1ET_DSTATE_gz := rtb_SUMinservice;
        (* Update for UnitDelay: '<S94>/z^-1 held dose' *)
        z1helddose_DSTATE := rtb_AUTOandanalyzerok;
        (* Update for UnitDelay: '<S124>/z^-1 Q' *)
        z1Q_DSTATE_n := AlarmCoagFault;
        (* Update for UnitDelay: '<S126>/z^-1 ET' *)
        z1ET_DSTATE_b := rtb_IN0_k5;
        (* Update for UnitDelay: '<S125>/z^-1 Q' *)
        z1Q_DSTATE_k := AlarmSettledHigh;
        (* Update for UnitDelay: '<S128>/z^-1 ET' *)
        z1ET_DSTATE_pn := rtb_IN0_p;
        (* Update for UnitDelay: '<S95>/z^-1 cycle Q' *)
        z1cycleQ_DSTATE := rtb_Compare_d1;
        (* Update for UnitDelay: '<S137>/z^-1 ET' *)
        z1ET_DSTATE_la := rtb_IN0_co;
        (* Update for UnitDelay: '<S117>/z^-1 Q' *)
        z1Q_DSTATE_b[0] := AlarmIntakeFault[0];
        (* Update for UnitDelay: '<S116>/z^-1 pump' *)
        z1pump_DSTATE[0] := Intake[0];
        (* Update for UnitDelay: '<S116>/z^-1 min run Q' incorporates:
         *  Constant: '<S116>/PT min run'
         *  Logic: '<S120>/AND Q'
         *  RelationalOperator: '<S120>/ET >= PT'
         *  UnitDelay: '<S116>/z^-1 pump' *)
        z1minrunQ_DSTATE[0] := Intake[0] AND (rtb_IN0_m_idx_0 >= 300.0);
        (* Update for UnitDelay: '<S118>/z^-1 ET' *)
        z1ET_DSTATE_g[0] := rtb_IN0_l_idx_0;
        (* Update for UnitDelay: '<S119>/z^-1 ET' *)
        z1ET_DSTATE_k[0] := rtb_IN0_or_idx_0;
        (* Update for UnitDelay: '<S120>/z^-1 ET' incorporates:
         *  RelationalOperator: '<S120>/ET >= PT' *)
        z1ET_DSTATE_p[0] := rtb_IN0_m_idx_0;
        (* Update for UnitDelay: '<S95>/z^-1 blow active' *)
        z1blowactive_DSTATE[0] := rtb_ANDleadcmd_f_idx_0;
        (* Update for UnitDelay: '<S136>/z^-1 ET' *)
        z1ET_DSTATE_e[0] := rtb_IN0_my_idx_0;
        (* Update for UnitDelay: '<S133>/z^-1 Q' *)
        z1Q_DSTATE_a[0] := rtb_NOTinhibit_o;
        (* Update for UnitDelay: '<S134>/z^-1 Q' *)
        z1Q_DSTATE_o[0] := AlarmSludgeHigh[0];
        (* Update for UnitDelay: '<S135>/z^-1 ET' *)
        z1ET_DSTATE_gc[0] := rtb_IN0_ne_idx_0;
        (* Update for UnitDelay: '<S117>/z^-1 Q' incorporates:
         *  Logic: '<S117>/OR set' *)
        z1Q_DSTATE_b[1] := AlarmIntakeFault_1;
        (* Update for UnitDelay: '<S116>/z^-1 pump' incorporates:
         *  Logic: '<S116>/AND pump out' *)
        z1pump_DSTATE[1] := rtb_Compare_fm_idx_1;
        (* Update for UnitDelay: '<S116>/z^-1 min run Q' incorporates:
         *  Constant: '<S116>/PT min run'
         *  Logic: '<S116>/AND pump out'
         *  Logic: '<S120>/AND Q'
         *  RelationalOperator: '<S120>/ET >= PT' *)
        z1minrunQ_DSTATE[1] := rtb_Compare_fm_idx_1 AND (rtb_IN0_m_idx_1 >= 300.0);
        (* Update for UnitDelay: '<S118>/z^-1 ET' incorporates:
         *  Product: '<S118>/IN ? : 0' *)
        z1ET_DSTATE_g[1] := rtb_BOOL_TO_REALIN_k_3;
        (* Update for UnitDelay: '<S119>/z^-1 ET' incorporates:
         *  Product: '<S119>/IN ? : 0' *)
        z1ET_DSTATE_k[1] := rtb_IN0_or_0;
        (* Update for UnitDelay: '<S120>/z^-1 ET' incorporates:
         *  RelationalOperator: '<S120>/ET >= PT' *)
        z1ET_DSTATE_p[1] := rtb_IN0_m_idx_1;
        (* Update for UnitDelay: '<S95>/z^-1 blow active' incorporates:
         *  Logic: '<S95>/AND not done' *)
        z1blowactive_DSTATE[1] := AlarmSludgeHigh_0;
        (* Update for UnitDelay: '<S136>/z^-1 ET' incorporates:
         *  Product: '<S136>/IN ? : 0' *)
        z1ET_DSTATE_e[1] := rtb_IN0_my_0;
        (* Update for UnitDelay: '<S133>/z^-1 Q' incorporates:
         *  Logic: '<S133>/OR set' *)
        z1Q_DSTATE_a[1] := AlarmIntakeFault_0;
        (* Update for UnitDelay: '<S134>/z^-1 Q' *)
        z1Q_DSTATE_o[1] := AlarmSludgeHigh[1];
        (* Update for UnitDelay: '<S135>/z^-1 ET' incorporates:
         *  Product: '<S135>/IN ? : 0' *)
        z1ET_DSTATE_gc[1] := rtb_IN0_ne_0;
        (* Update for UnitDelay: '<S147>/z^-1 Q' incorporates:
         *  Logic: '<S147>/OR set' *)
        z1Q_DSTATE_bj[0] := rtb_Compare_mq;
        (* Update for UnitDelay: '<S148>/z^-1 ET' *)
        z1ET_DSTATE_h[0] := rtb_BOOL_TO_REALIN_k_idx_0;
        (* Update for UnitDelay: '<S147>/z^-1 Q' incorporates:
         *  Logic: '<S147>/OR set' *)
        z1Q_DSTATE_bj[1] := rtb_NOTmainsOK_c;
        (* Update for UnitDelay: '<S148>/z^-1 ET' *)
        z1ET_DSTATE_h[1] := rtb_BOOL_TO_REALIN_k_idx_1;
        (* Update for UnitDelay: '<S147>/z^-1 Q' incorporates:
         *  Logic: '<S147>/OR set' *)
        z1Q_DSTATE_bj[2] := rtb_Compare_ey;
        (* Update for UnitDelay: '<S148>/z^-1 ET' *)
        z1ET_DSTATE_h[2] := rtb_BOOL_TO_REALIN_k_idx_2;
        (* Update for UnitDelay: '<S147>/z^-1 Q' incorporates:
         *  Logic: '<S147>/OR set' *)
        z1Q_DSTATE_bj[3] := rtb_Compare_ng;
        (* Update for UnitDelay: '<S148>/z^-1 ET' incorporates:
         *  Product: '<S148>/IN ? : 0' *)
        z1ET_DSTATE_h[3] := rtb_BOOL_TO_REALIN_k_0;
    17: 
        (* ConstCode for Logic: '<S107>/NOT R' *)
        NOTR := TRUE;
        (* ConstCode for DataTypeConversion: '<S107>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR := 1.0;
        (* ConstCode for Logic: '<S108>/NOT R' *)
        NOTR_d := TRUE;
        (* ConstCode for DataTypeConversion: '<S108>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_f := 1.0;
        (* ConstCode for Logic: '<S116>/NOT trip' *)
        NOTtrip := TRUE;
        (* ConstCode for Logic: '<S119>/NOT R' *)
        NOTR_dl := TRUE;
        (* ConstCode for DataTypeConversion: '<S119>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_g := 1.0;
        (* ConstCode for Logic: '<S120>/NOT R' *)
        NOTR_p := TRUE;
        (* ConstCode for DataTypeConversion: '<S120>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_b := 1.0;
        (* ConstCode for Logic: '<S121>/NOT R' *)
        NOTR_g := TRUE;
        (* ConstCode for DataTypeConversion: '<S121>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_j := 1.0;
        (* ConstCode for Logic: '<S127>/NOT R' *)
        NOTR_h := TRUE;
        (* ConstCode for DataTypeConversion: '<S127>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_d := 1.0;
        (* ConstCode for Logic: '<S128>/NOT R' *)
        NOTR_f := TRUE;
        (* ConstCode for DataTypeConversion: '<S128>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_bf := 1.0;
        (* ConstCode for Logic: '<S135>/NOT R' *)
        NOTR_j := TRUE;
        (* ConstCode for DataTypeConversion: '<S135>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_m := 1.0;
        (* ConstCode for Logic: '<S136>/NOT R' *)
        NOTR_m := TRUE;
        (* ConstCode for DataTypeConversion: '<S136>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_ff := 1.0;
        (* ConstCode for Logic: '<S137>/NOT R' *)
        NOTR_gs := TRUE;
        (* ConstCode for DataTypeConversion: '<S137>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_i := 1.0;
        (* ConstCode for Logic: '<S148>/NOT R' *)
        NOTR_gh := TRUE;
        (* ConstCode for DataTypeConversion: '<S148>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_e := 1.0;
END_CASE;
END_FUNCTION_BLOCK
