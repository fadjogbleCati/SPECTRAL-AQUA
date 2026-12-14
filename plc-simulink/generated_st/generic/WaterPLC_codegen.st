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
 * Model last modified on          : Mon Dec 14 05:10:03 2026
 * Model sample time               : 0.1s
 * Subsystem name                  : WaterPLC_codegen/PLC_Main
 * Subsystem sample time           : 0.1s
 * Simulink PLC Coder version      : 26.2 (R2026b) 22-May-2026
 * ST code generated on            : Mon Dec 14 05:11:05 2026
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
    ClDma: ARRAY [0..2] OF LREAL;
    TurbDma: ARRAY [0..2] OF LREAL;
    PhDma: ARRAY [0..2] OF LREAL;
    PumpFlow: LREAL;
    TankLevel: LREAL;
    PumpRunning: ARRAY [0..1] OF LREAL;
    DischargeBar: LREAL;
    DmaFlow: ARRAY [0..2] OF LREAL;
    DmaPressBar: ARRAY [0..2] OF LREAL;
    ValveOpenLS: ARRAY [0..5] OF LREAL;
    ValveClosedLS: ARRAY [0..5] OF LREAL;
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
    AuthRemote: ARRAY [0..5] OF LREAL;
    AllowCL: ARRAY [0..5] OF LREAL;
    BurstAutoIsolate: ARRAY [0..2] OF LREAL;
    LowPressBar: LREAL;
    MnfLimit: ARRAY [0..2] OF LREAL;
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
    AlarmAnalyzer: ARRAY [0..3] OF BOOL;
    AlarmOverdose: BOOL;
    AlarmPlantTurb: BOOL;
    AlarmDmaClLow: ARRAY [0..2] OF BOOL;
    AlarmDmaClHigh: ARRAY [0..2] OF BOOL;
    AlarmDmaTurb: ARRAY [0..2] OF BOOL;
    AlarmDmaPh: ARRAY [0..2] OF BOOL;
    Pump: ARRAY [0..1] OF BOOL;
    PumpDuty: LREAL;
    AlarmPumpFault: ARRAY [0..1] OF BOOL;
    AlarmResLow: BOOL;
    AlarmTankHH: BOOL;
    AlarmDeadHead: BOOL;
    AlarmPowerFail: BOOL;
    QualityHold: BOOL;
    ValveOut: ARRAY [0..5] OF BOOL;
    CmdSource: ARRAY [0..5] OF LREAL;
    RevertPending: ARRAY [0..5] OF BOOL;
    ClosedLoopActive: LREAL;
    RevertCount: LREAL;
    MbAck: BOOL;
    MbReason: LREAL;
    LinkAlive: BOOL;
    AlarmLinkLost: BOOL;
    AlarmLowPressure: ARRAY [0..2] OF BOOL;
    AlarmBurst: ARRAY [0..2] OF BOOL;
    AlarmNightFlow: ARRAY [0..2] OF BOOL;
    AlarmPressureSensor: ARRAY [0..2] OF BOOL;
    AlarmValveFault: ARRAY [0..5] OF BOOL;
    MnfLast: ARRAY [0..2] OF LREAL;
END_VAR
VAR
    i0_FB_Network: FB_Network;
    i0_FB_Quality: FB_Quality;
    i0_FB_PumpStation: FB_PumpStation;
    i0_FB_Treatment: FB_Treatment;
END_VAR
VAR_TEMP
    rtb_analyzers4: ARRAY [0..3] OF BOOL;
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
        i0_FB_Network(ssMethodType := 0, DmaFlow := DmaFlow, DmaPressBar := DmaPressBar, ValveOpenLS := ValveOpenLS, ValveClosedLS := ValveClosedLS, Hour := Hour, LinkAge := LinkAge, AuthRemote := AuthRemote, AllowCL := AllowCL, BurstAutoIsolate := BurstAutoIsolate, LowPressBar := LowPressBar, MnfLimit := MnfLimit, b_Reset := b_Reset, MbCmd := MbCmd, MbValve := MbValve, MbValue := MbValue, MbMode := MbMode);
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
        i0_FB_Quality(ssMethodType := 0, EStop := EStop, ClPlant := ClPlant, TurbPlant := TurbPlant, ClDma := ClDma, TurbDma := TurbDma, PhDma := PhDma, PumpFlow := PumpFlow, QMode := QMode, ClSet := ClSet, ManualDose := ManualDose, b_Reset := b_Reset);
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
        i0_FB_Network(ssMethodType := 17, DmaFlow := DmaFlow, DmaPressBar := DmaPressBar, ValveOpenLS := ValveOpenLS, ValveClosedLS := ValveClosedLS, Hour := Hour, LinkAge := LinkAge, AuthRemote := AuthRemote, AllowCL := AllowCL, BurstAutoIsolate := BurstAutoIsolate, LowPressBar := LowPressBar, MnfLimit := MnfLimit, b_Reset := b_Reset, MbCmd := MbCmd, MbValve := MbValve, MbValue := MbValue, MbMode := MbMode);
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
        i0_FB_Quality(ssMethodType := 17, EStop := EStop, ClPlant := ClPlant, TurbPlant := TurbPlant, ClDma := ClDma, TurbDma := TurbDma, PhDma := PhDma, PumpFlow := PumpFlow, QMode := QMode, ClSet := ClSet, ManualDose := ManualDose, b_Reset := b_Reset);
        DoseMgL := i0_FB_Quality.DoseMgL;
        QualityOK := i0_FB_Quality.QualityOK;
        DoseFlowProven := i0_FB_Quality.DoseFlowProven;
        Trim := i0_FB_Quality.Trim;
        rtb_analyzers4 := i0_FB_Quality.AlarmAnalyzer;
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
        i0_FB_Network(ssMethodType := 3, DmaFlow := DmaFlow, DmaPressBar := DmaPressBar, ValveOpenLS := ValveOpenLS, ValveClosedLS := ValveClosedLS, Hour := Hour, LinkAge := LinkAge, AuthRemote := AuthRemote, AllowCL := AllowCL, BurstAutoIsolate := BurstAutoIsolate, LowPressBar := LowPressBar, MnfLimit := MnfLimit, b_Reset := b_Reset, MbCmd := MbCmd, MbValve := MbValve, MbValue := MbValue, MbMode := MbMode);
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
        i0_FB_Quality(ssMethodType := 3, EStop := EStop, ClPlant := ClPlant, TurbPlant := TurbPlant, ClDma := ClDma, TurbDma := TurbDma, PhDma := PhDma, PumpFlow := PumpFlow, QMode := QMode, ClSet := ClSet, ManualDose := ManualDose, b_Reset := b_Reset);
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
    DmaFlow: ARRAY [0..2] OF LREAL;
    DmaPressBar: ARRAY [0..2] OF LREAL;
    ValveOpenLS: ARRAY [0..5] OF LREAL;
    ValveClosedLS: ARRAY [0..5] OF LREAL;
    Hour: LREAL;
    LinkAge: LREAL;
    AuthRemote: ARRAY [0..5] OF LREAL;
    AllowCL: ARRAY [0..5] OF LREAL;
    BurstAutoIsolate: ARRAY [0..2] OF LREAL;
    LowPressBar: LREAL;
    MnfLimit: ARRAY [0..2] OF LREAL;
    b_Reset: LREAL;
    MbCmd: LREAL;
    MbValve: LREAL;
    MbValue: LREAL;
    MbMode: LREAL;
END_VAR
VAR_OUTPUT
    ValveOut: ARRAY [0..5] OF BOOL;
    CmdSource: ARRAY [0..5] OF LREAL;
    RevertPending: ARRAY [0..5] OF BOOL;
    ClosedLoopActive: LREAL;
    RevertCount: LREAL;
    MbAck: BOOL;
    MbReason: LREAL;
    LinkAlive: BOOL;
    AlarmLinkLost: BOOL;
    AlarmLowPressure: ARRAY [0..2] OF BOOL;
    AlarmBurst: ARRAY [0..2] OF BOOL;
    AlarmNightFlow: ARRAY [0..2] OF BOOL;
    AlarmPressureSensor: ARRAY [0..2] OF BOOL;
    AlarmValveFault: ARRAY [0..5] OF BOOL;
    MnfLast: ARRAY [0..2] OF LREAL;
END_VAR
VAR
    z1linkalive_DSTATE: BOOL;
    z1ET_DSTATE: LREAL;
    z1inwindow_DSTATE: BOOL;
    cmd_not_empty: BOOL;
    b_revertCount: LREAL;
    etGap: LREAL;
    clActive: LREAL;
    reason: LREAL;
    gapQ: BOOL;
    z1windows_DSTATE: LREAL;
    NOTR: BOOL := TRUE;
    NOTR_p: BOOL := TRUE;
    BOOL_TO_REALnotR: LREAL := 1.0;
    BOOL_TO_REALnotR_d: LREAL := 1.0;
    src: ARRAY [0..5] OF LREAL;
    pending: ARRAY [0..5] OF BOOL;
    etRevert: ARRAY [0..5] OF LREAL;
    etTravel: ARRAY [0..5] OF LREAL;
    fault: ARRAY [0..5] OF BOOL;
    moving: ARRAY [0..5] OF BOOL;
    cmd: ARRAY [0..5] OF BOOL;
    prevCmd: ARRAY [0..5] OF BOOL;
    z1baselinevalid_DSTATE: ARRAY [0..2] OF BOOL;
    z1MNFlast_DSTATE: ARRAY [0..2] OF LREAL;
    z1Q_DSTATE: ARRAY [0..2] OF BOOL;
    z1Q_DSTATE_h: ARRAY [0..2] OF BOOL;
    z1ET_DSTATE_o: ARRAY [0..2] OF LREAL;
    z1Q_DSTATE_f: ARRAY [0..2] OF BOOL;
    z1ET_DSTATE_a: ARRAY [0..2] OF LREAL;
    z1Q_DSTATE_o: ARRAY [0..2] OF BOOL;
    z1windowm3_DSTATE: ARRAY [0..2] OF LREAL;
    z1baseline_DSTATE: ARRAY [0..2] OF LREAL;
    NORMAL_OPEN: ARRAY [0..5] OF BOOL := TRUE,TRUE,TRUE,TRUE,TRUE,FALSE;
END_VAR
VAR_TEMP
    minV: LREAL;
    pendingMove: BOOL;
    anyMoving: BOOL;
    v: BOOL;
    q: BOOL;
    b_q: BOOL;
    busy: BOOL;
    k: DINT;
    j: DINT;
    b_k: DINT;
    c_k: DINT;
    d_k: DINT;
    rtb_IN0: LREAL;
    rtb_ANDQ_fc: BOOL;
    rtb_AND0204h: BOOL;
    rtb_ANDwindowended: BOOL;
    i: DINT;
    AlarmBurst_0: BOOL;
    rtb_IN0_m_0: LREAL;
    rtb_IN0_n_0: LREAL;
    AlarmNightFlow_0: BOOL;
    rtb_ORvalid_0: BOOL;
    rtb_ANDburstcondition_0: BOOL;
    rtb_ORvalid_idx_0: BOOL;
    rtb_IN0_m_idx_0: LREAL;
    rtb_IN0_n_idx_0: LREAL;
    rtb_ORvalid_idx_1: BOOL;
    rtb_IN0_m_idx_1: LREAL;
    rtb_IN0_n_idx_1: LREAL;
    rtb_ORnotconfirming_idx_0: BOOL;
    rtb_first_idx_0: LREAL;
    rtb_ORnotconfirming_idx_1: BOOL;
    rtb_first_idx_1: LREAL;
    rtb_first_idx_2: LREAL;
    rtb_ANDburstcondition_idx_0: BOOL;
    rtb_ANDburstcondition_idx_1: BOOL;
    rtb_ANDburstcondition_idx_2: BOOL;
    temp1: BOOL;
    temp2: BOOL;
END_VAR
CASE ssMethodType OF
    0: 
        (* InitializeConditions for UnitDelay: '<S6>/z^-1 link alive' *)
        z1linkalive_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S18>/z^-1 ET' *)
        z1ET_DSTATE := 0.0;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 in window' *)
        z1inwindow_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 window s' *)
        z1windows_DSTATE := 0.0;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 baseline valid' *)
        z1baselinevalid_DSTATE[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 baseline' *)
        z1baseline_DSTATE[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 window m3' *)
        z1windowm3_DSTATE[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 MNF last' *)
        z1MNFlast_DSTATE[0] := -1.0;
        (* InitializeConditions for UnitDelay: '<S13>/z^-1 Q' *)
        z1Q_DSTATE[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S14>/z^-1 Q' *)
        z1Q_DSTATE_h[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S17>/z^-1 ET' *)
        z1ET_DSTATE_o[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S15>/z^-1 Q' *)
        z1Q_DSTATE_f[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S19>/z^-1 ET' *)
        z1ET_DSTATE_a[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S16>/z^-1 Q' *)
        z1Q_DSTATE_o[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 baseline valid' *)
        z1baselinevalid_DSTATE[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 baseline' *)
        z1baseline_DSTATE[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 window m3' *)
        z1windowm3_DSTATE[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 MNF last' *)
        z1MNFlast_DSTATE[1] := -1.0;
        (* InitializeConditions for UnitDelay: '<S13>/z^-1 Q' *)
        z1Q_DSTATE[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S14>/z^-1 Q' *)
        z1Q_DSTATE_h[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S17>/z^-1 ET' *)
        z1ET_DSTATE_o[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S15>/z^-1 Q' *)
        z1Q_DSTATE_f[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S19>/z^-1 ET' *)
        z1ET_DSTATE_a[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S16>/z^-1 Q' *)
        z1Q_DSTATE_o[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 baseline valid' *)
        z1baselinevalid_DSTATE[2] := FALSE;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 baseline' *)
        z1baseline_DSTATE[2] := 0.0;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 window m3' *)
        z1windowm3_DSTATE[2] := 0.0;
        (* InitializeConditions for UnitDelay: '<S7>/z^-1 MNF last' *)
        z1MNFlast_DSTATE[2] := -1.0;
        (* InitializeConditions for UnitDelay: '<S13>/z^-1 Q' *)
        z1Q_DSTATE[2] := FALSE;
        (* InitializeConditions for UnitDelay: '<S14>/z^-1 Q' *)
        z1Q_DSTATE_h[2] := FALSE;
        (* InitializeConditions for UnitDelay: '<S17>/z^-1 ET' *)
        z1ET_DSTATE_o[2] := 0.0;
        (* InitializeConditions for UnitDelay: '<S15>/z^-1 Q' *)
        z1Q_DSTATE_f[2] := FALSE;
        (* InitializeConditions for UnitDelay: '<S19>/z^-1 ET' *)
        z1ET_DSTATE_a[2] := 0.0;
        (* InitializeConditions for UnitDelay: '<S16>/z^-1 Q' *)
        z1Q_DSTATE_o[2] := FALSE;
        (* SystemInitialize for MATLAB Function: '<S8>/Valve command mailbox' *)
        cmd_not_empty := FALSE;
        (* SystemInitialize for MATLAB Function: '<S8>/Valve command mailbox' *)
        FOR i := 0 TO 5 DO 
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
        b_revertCount := 0.0;
        reason := 0.0;
    3: 
        (* Logic: '<S6>/ANY REMOTE' *)
        rtb_AND0204h := AuthRemote[0] <> 0.0;
        FOR i := 0 TO 4 DO 
            rtb_AND0204h := rtb_AND0204h OR (AuthRemote[i + 1] <> 0.0);
        END_FOR;
        (* RelationalOperator: '<S9>/Compare' incorporates:
         *  Constant: '<S9>/Constant' *)
        LinkAlive := LinkAge < 10.0;
        (* Logic: '<S6>/AND remote, link dead' incorporates:
         *  Logic: '<S6>/ANY REMOTE'
         *  Logic: '<S6>/NOT alive' *)
        AlarmLinkLost := rtb_AND0204h AND ( NOT LinkAlive);
        (* Logic: '<S7>/AND first reading' incorporates:
         *  Constant: '<S12>/Constant'
         *  Logic: '<S7>/NOT valid'
         *  RelationalOperator: '<S12>/Compare'
         *  UnitDelay: '<S7>/z^-1 baseline valid' *)
        rtb_ANDburstcondition_0 := ( NOT z1baselinevalid_DSTATE[0]) AND (DmaFlow[0] > 0.0);
        rtb_ANDburstcondition_idx_0 := rtb_ANDburstcondition_0;
        (* UnitDelay: '<S7>/z^-1 baseline' *)
        rtb_first_idx_0 := z1baseline_DSTATE[0];
        (* Switch: '<S7>/first?' incorporates:
         *  RelationalOperator: '<S12>/Compare' *)
        IF rtb_ANDburstcondition_0 THEN 
            rtb_first_idx_0 := DmaFlow[0];
        END_IF;
        (* Logic: '<S7>/AND first reading' incorporates:
         *  Constant: '<S12>/Constant'
         *  Logic: '<S7>/NOT valid'
         *  RelationalOperator: '<S12>/Compare'
         *  UnitDelay: '<S7>/z^-1 baseline valid' *)
        rtb_ANDburstcondition_0 := ( NOT z1baselinevalid_DSTATE[1]) AND (DmaFlow[1] > 0.0);
        rtb_ANDburstcondition_idx_1 := rtb_ANDburstcondition_0;
        (* UnitDelay: '<S7>/z^-1 baseline' *)
        rtb_first_idx_1 := z1baseline_DSTATE[1];
        (* Switch: '<S7>/first?' incorporates:
         *  RelationalOperator: '<S12>/Compare' *)
        IF rtb_ANDburstcondition_0 THEN 
            rtb_first_idx_1 := DmaFlow[1];
        END_IF;
        (* Logic: '<S7>/AND first reading' incorporates:
         *  Constant: '<S12>/Constant'
         *  Logic: '<S7>/NOT valid'
         *  RelationalOperator: '<S12>/Compare'
         *  UnitDelay: '<S7>/z^-1 baseline valid' *)
        rtb_ANDburstcondition_0 := ( NOT z1baselinevalid_DSTATE[2]) AND (DmaFlow[2] > 0.0);
        (* UnitDelay: '<S7>/z^-1 baseline' *)
        rtb_first_idx_2 := z1baseline_DSTATE[2];
        (* Switch: '<S7>/first?' incorporates:
         *  RelationalOperator: '<S12>/Compare' *)
        IF rtb_ANDburstcondition_0 THEN 
            rtb_first_idx_2 := DmaFlow[2];
        END_IF;
        (* Product: '<S18>/IN ? : 0' incorporates:
         *  Constant: '<S18>/dt'
         *  Constant: '<S7>/PT 600 s'
         *  MinMax: '<S18>/MIN PT'
         *  Sum: '<S18>/ET + dt'
         *  UnitDelay: '<S18>/z^-1 ET' *)
        rtb_IN0 := MIN(z1ET_DSTATE + 0.1, 600.0);
        (* Logic: '<S18>/AND Q' incorporates:
         *  Constant: '<S7>/PT 600 s'
         *  RelationalOperator: '<S18>/ET >= PT' *)
        rtb_ANDQ_fc := rtb_IN0 >= 600.0;
        (* Switch: '<S7>/armed?' incorporates:
         *  Constant: '<S7>/tau 60'
         *  Constant: '<S7>/tau 900' *)
        IF rtb_ANDQ_fc THEN 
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
         *  Constant: '<S20>/Constant'
         *  Constant: '<S21>/Constant'
         *  RelationalOperator: '<S20>/Compare'
         *  RelationalOperator: '<S21>/Compare' *)
        rtb_AND0204h := (Hour >= 2.0) AND (Hour < 4.0);
        (* Logic: '<S7>/AND window ended' incorporates:
         *  Constant: '<S22>/Constant'
         *  Logic: '<S7>/NOT in window'
         *  RelationalOperator: '<S22>/Compare'
         *  UnitDelay: '<S7>/z^-1 in window'
         *  UnitDelay: '<S7>/z^-1 window s' *)
        rtb_ANDwindowended := (( NOT rtb_AND0204h) AND z1inwindow_DSTATE) AND (z1windows_DSTATE > 0.0);
        (* UnitDelay: '<S7>/z^-1 MNF last' *)
        MnfLast[0] := z1MNFlast_DSTATE[0];
        MnfLast[1] := z1MNFlast_DSTATE[1];
        MnfLast[2] := z1MNFlast_DSTATE[2];
        (* Switch: '<S7>/window end?' incorporates:
         *  Product: '<S7>/average'
         *  UnitDelay: '<S7>/z^-1 window m3'
         *  UnitDelay: '<S7>/z^-1 window s' *)
        IF rtb_ANDwindowended THEN 
            MnfLast[0] := z1windowm3_DSTATE[0] / z1windows_DSTATE;
            MnfLast[1] := z1windowm3_DSTATE[1] / z1windows_DSTATE;
            MnfLast[2] := z1windowm3_DSTATE[2] / z1windows_DSTATE;
        END_IF;
        (* End of Switch: '<S7>/window end?' *)
        
        (* Logic: '<S7>/OR valid' incorporates:
         *  UnitDelay: '<S7>/z^-1 baseline valid' *)
        rtb_ORvalid_0 := z1baselinevalid_DSTATE[0] OR rtb_ANDburstcondition_idx_0;
        rtb_ORvalid_idx_0 := rtb_ORvalid_0;
        (* Logic: '<S7>/AND burst condition' incorporates:
         *  Constant: '<S7>/margin 20'
         *  Gain: '<S7>/x 1.3'
         *  RelationalOperator: '<S7>/Q > threshold'
         *  Sum: '<S7>/1.3 x base + 20' *)
        rtb_ANDburstcondition_idx_0 := (rtb_ANDQ_fc AND rtb_ORvalid_0) AND (DmaFlow[0] > ((1.3 * rtb_first_idx_0) + 20.0));
        (* Logic: '<S7>/OR valid' incorporates:
         *  UnitDelay: '<S7>/z^-1 baseline valid' *)
        rtb_ORvalid_0 := z1baselinevalid_DSTATE[1] OR rtb_ANDburstcondition_idx_1;
        rtb_ORvalid_idx_1 := rtb_ORvalid_0;
        (* Logic: '<S7>/AND burst condition' incorporates:
         *  Constant: '<S7>/margin 20'
         *  Gain: '<S7>/x 1.3'
         *  RelationalOperator: '<S7>/Q > threshold'
         *  Sum: '<S7>/1.3 x base + 20' *)
        rtb_ANDburstcondition_idx_1 := (rtb_ANDQ_fc AND rtb_ORvalid_0) AND (DmaFlow[1] > ((1.3 * rtb_first_idx_1) + 20.0));
        (* Logic: '<S7>/OR valid' incorporates:
         *  Logic: '<S7>/AND first reading'
         *  UnitDelay: '<S7>/z^-1 baseline valid' *)
        rtb_ORvalid_0 := z1baselinevalid_DSTATE[2] OR rtb_ANDburstcondition_0;
        (* Logic: '<S7>/AND burst condition' incorporates:
         *  Constant: '<S7>/margin 20'
         *  Gain: '<S7>/x 1.3'
         *  RelationalOperator: '<S7>/Q > threshold'
         *  Sum: '<S7>/1.3 x base + 20' *)
        rtb_ANDburstcondition_idx_2 := (rtb_ANDQ_fc AND rtb_ORvalid_0) AND (DmaFlow[2] > ((1.3 * rtb_first_idx_2) + 20.0));
        (* Logic: '<S13>/NOT R' *)
        rtb_ANDQ_fc := b_Reset = 0.0;
        (* Logic: '<S13>/OR set' incorporates:
         *  Constant: '<S10>/Constant'
         *  Constant: '<S11>/Constant'
         *  Logic: '<S13>/AND hold'
         *  Logic: '<S7>/AND PT in range'
         *  Logic: '<S7>/NOT in range'
         *  RelationalOperator: '<S10>/Compare'
         *  RelationalOperator: '<S11>/Compare'
         *  UnitDelay: '<S13>/z^-1 Q' *)
        rtb_ANDburstcondition_0 := ((DmaPressBar[0] < -0.5) OR (DmaPressBar[0] > 10.5)) OR (z1Q_DSTATE[0] AND rtb_ANDQ_fc);
        AlarmPressureSensor[0] := rtb_ANDburstcondition_0;
        (* Logic: '<S7>/NOT PT fault' *)
        AlarmNightFlow_0 :=  NOT rtb_ANDburstcondition_0;
        AlarmNightFlow[0] := AlarmNightFlow_0;
        (* Logic: '<S7>/AND low pressure' incorporates:
         *  RelationalOperator: '<S11>/Compare'
         *  RelationalOperator: '<S7>/P < limit' *)
        AlarmLowPressure[0] := AlarmNightFlow_0 AND (DmaPressBar[0] < LowPressBar);
        (* Logic: '<S13>/OR set' incorporates:
         *  Constant: '<S10>/Constant'
         *  Constant: '<S11>/Constant'
         *  Logic: '<S13>/AND hold'
         *  Logic: '<S7>/AND PT in range'
         *  Logic: '<S7>/NOT in range'
         *  RelationalOperator: '<S10>/Compare'
         *  RelationalOperator: '<S11>/Compare'
         *  UnitDelay: '<S13>/z^-1 Q' *)
        rtb_ANDburstcondition_0 := ((DmaPressBar[1] < -0.5) OR (DmaPressBar[1] > 10.5)) OR (z1Q_DSTATE[1] AND rtb_ANDQ_fc);
        AlarmPressureSensor[1] := rtb_ANDburstcondition_0;
        (* Logic: '<S7>/NOT PT fault' *)
        AlarmNightFlow_0 :=  NOT rtb_ANDburstcondition_0;
        AlarmNightFlow[1] := AlarmNightFlow_0;
        (* Logic: '<S7>/AND low pressure' incorporates:
         *  RelationalOperator: '<S11>/Compare'
         *  RelationalOperator: '<S7>/P < limit' *)
        AlarmLowPressure[1] := AlarmNightFlow_0 AND (DmaPressBar[1] < LowPressBar);
        (* Logic: '<S13>/OR set' incorporates:
         *  Constant: '<S10>/Constant'
         *  Constant: '<S11>/Constant'
         *  Logic: '<S13>/AND hold'
         *  Logic: '<S7>/AND PT in range'
         *  Logic: '<S7>/NOT in range'
         *  RelationalOperator: '<S10>/Compare'
         *  RelationalOperator: '<S11>/Compare'
         *  UnitDelay: '<S13>/z^-1 Q' *)
        rtb_ANDburstcondition_0 := ((DmaPressBar[2] < -0.5) OR (DmaPressBar[2] > 10.5)) OR (z1Q_DSTATE[2] AND rtb_ANDQ_fc);
        AlarmPressureSensor[2] := rtb_ANDburstcondition_0;
        (* Logic: '<S7>/NOT PT fault' *)
        AlarmNightFlow_0 :=  NOT rtb_ANDburstcondition_0;
        (* Logic: '<S7>/AND low pressure' incorporates:
         *  RelationalOperator: '<S11>/Compare'
         *  RelationalOperator: '<S7>/P < limit' *)
        AlarmLowPressure[2] := AlarmNightFlow_0 AND (DmaPressBar[2] < LowPressBar);
        (* Logic: '<S14>/NOT R' *)
        rtb_ANDQ_fc := b_Reset = 0.0;
        (* DataTypeConversion: '<S17>/BOOL_TO_REAL not R' incorporates:
         *  Logic: '<S17>/NOT R' *)
        ClosedLoopActive := BOOL_TO_LREAL(b_Reset = 0.0);
        (* Logic: '<S14>/AND hold' incorporates:
         *  UnitDelay: '<S14>/z^-1 Q' *)
        AlarmBurst_0 := z1Q_DSTATE_h[0] AND rtb_ANDQ_fc;
        (* Logic: '<S7>/OR not confirming' incorporates:
         *  Logic: '<S7>/NOT burst cond' *)
        rtb_ORnotconfirming_idx_0 := ( NOT rtb_ANDburstcondition_idx_0) OR AlarmBurst_0;
        (* Product: '<S17>/IN ? : 0' incorporates:
         *  Constant: '<S17>/dt'
         *  Constant: '<S7>/PT 30 s'
         *  DataTypeConversion: '<S17>/BOOL_TO_REAL IN'
         *  Logic: '<S7>/NOT burst cond'
         *  MinMax: '<S17>/MIN PT'
         *  Product: '<S17>/reset'
         *  Sum: '<S17>/ET + dt'
         *  UnitDelay: '<S17>/z^-1 ET' *)
        rtb_IN0_m_0 := MIN((z1ET_DSTATE_o[0] * ClosedLoopActive) + 0.1, 30.0) * BOOL_TO_LREAL(rtb_ANDburstcondition_idx_0);
        rtb_IN0_m_idx_0 := rtb_IN0_m_0;
        (* Logic: '<S14>/OR set' incorporates:
         *  Constant: '<S7>/PT 30 s'
         *  Logic: '<S17>/AND Q'
         *  Logic: '<S7>/NOT burst cond'
         *  RelationalOperator: '<S17>/ET >= PT' *)
        AlarmBurst[0] := (rtb_ANDburstcondition_idx_0 AND (rtb_IN0_m_0 >= 30.0)) OR AlarmBurst_0;
        (* Product: '<S19>/IN ? : 0' incorporates:
         *  Constant: '<S19>/dt'
         *  Constant: '<S7>/PT 60 s'
         *  DataTypeConversion: '<S19>/BOOL_TO_REAL IN'
         *  MinMax: '<S19>/MIN PT'
         *  Sum: '<S19>/ET + dt'
         *  UnitDelay: '<S19>/z^-1 ET' *)
        rtb_IN0_n_0 := MIN(z1ET_DSTATE_a[0] + 0.1, 60.0) * BOOL_TO_LREAL(AlarmLowPressure[0]);
        rtb_IN0_n_idx_0 := rtb_IN0_n_0;
        (* Logic: '<S15>/OR set' incorporates:
         *  Constant: '<S7>/+0.3'
         *  Constant: '<S7>/PT 60 s'
         *  DataTypeConversion: '<S19>/BOOL_TO_REAL IN'
         *  Logic: '<S15>/AND hold'
         *  Logic: '<S15>/NOT R'
         *  Logic: '<S19>/AND Q'
         *  Logic: '<S7>/NOT P ok'
         *  Logic: '<S7>/OR low cleared'
         *  RelationalOperator: '<S19>/ET >= PT'
         *  RelationalOperator: '<S7>/P > limit + 0.3'
         *  Sum: '<S7>/limit + 0.3'
         *  UnitDelay: '<S15>/z^-1 Q' *)
        rtb_ANDburstcondition_idx_0 := (AlarmLowPressure[0] AND (rtb_IN0_n_0 >= 60.0)) OR (z1Q_DSTATE_f[0] AND (AlarmNightFlow[0] AND (DmaPressBar[0] <= (LowPressBar + 0.3))));
        AlarmLowPressure[0] := rtb_ANDburstcondition_idx_0;
        (* Logic: '<S14>/AND hold' incorporates:
         *  UnitDelay: '<S14>/z^-1 Q' *)
        AlarmBurst_0 := z1Q_DSTATE_h[1] AND rtb_ANDQ_fc;
        (* Logic: '<S7>/OR not confirming' incorporates:
         *  Logic: '<S7>/NOT burst cond' *)
        rtb_ORnotconfirming_idx_1 := ( NOT rtb_ANDburstcondition_idx_1) OR AlarmBurst_0;
        (* Product: '<S17>/IN ? : 0' incorporates:
         *  Constant: '<S17>/dt'
         *  Constant: '<S7>/PT 30 s'
         *  DataTypeConversion: '<S17>/BOOL_TO_REAL IN'
         *  Logic: '<S7>/NOT burst cond'
         *  MinMax: '<S17>/MIN PT'
         *  Product: '<S17>/reset'
         *  Sum: '<S17>/ET + dt'
         *  UnitDelay: '<S17>/z^-1 ET' *)
        rtb_IN0_m_0 := MIN((z1ET_DSTATE_o[1] * ClosedLoopActive) + 0.1, 30.0) * BOOL_TO_LREAL(rtb_ANDburstcondition_idx_1);
        rtb_IN0_m_idx_1 := rtb_IN0_m_0;
        (* Logic: '<S14>/OR set' incorporates:
         *  Constant: '<S7>/PT 30 s'
         *  Logic: '<S17>/AND Q'
         *  Logic: '<S7>/NOT burst cond'
         *  RelationalOperator: '<S17>/ET >= PT' *)
        AlarmBurst[1] := (rtb_ANDburstcondition_idx_1 AND (rtb_IN0_m_0 >= 30.0)) OR AlarmBurst_0;
        (* Product: '<S19>/IN ? : 0' incorporates:
         *  Constant: '<S19>/dt'
         *  Constant: '<S7>/PT 60 s'
         *  DataTypeConversion: '<S19>/BOOL_TO_REAL IN'
         *  MinMax: '<S19>/MIN PT'
         *  Sum: '<S19>/ET + dt'
         *  UnitDelay: '<S19>/z^-1 ET' *)
        rtb_IN0_n_0 := MIN(z1ET_DSTATE_a[1] + 0.1, 60.0) * BOOL_TO_LREAL(AlarmLowPressure[1]);
        rtb_IN0_n_idx_1 := rtb_IN0_n_0;
        (* Logic: '<S15>/OR set' incorporates:
         *  Constant: '<S7>/+0.3'
         *  Constant: '<S7>/PT 60 s'
         *  DataTypeConversion: '<S19>/BOOL_TO_REAL IN'
         *  Logic: '<S15>/AND hold'
         *  Logic: '<S15>/NOT R'
         *  Logic: '<S19>/AND Q'
         *  Logic: '<S7>/NOT P ok'
         *  Logic: '<S7>/OR low cleared'
         *  RelationalOperator: '<S19>/ET >= PT'
         *  RelationalOperator: '<S7>/P > limit + 0.3'
         *  Sum: '<S7>/limit + 0.3'
         *  UnitDelay: '<S15>/z^-1 Q' *)
        rtb_ANDburstcondition_idx_1 := (AlarmLowPressure[1] AND (rtb_IN0_n_0 >= 60.0)) OR (z1Q_DSTATE_f[1] AND (AlarmNightFlow[1] AND (DmaPressBar[1] <= (LowPressBar + 0.3))));
        AlarmLowPressure[1] := rtb_ANDburstcondition_idx_1;
        (* Logic: '<S14>/AND hold' incorporates:
         *  UnitDelay: '<S14>/z^-1 Q' *)
        AlarmBurst_0 := z1Q_DSTATE_h[2] AND rtb_ANDQ_fc;
        (* Product: '<S17>/IN ? : 0' incorporates:
         *  Constant: '<S17>/dt'
         *  Constant: '<S7>/PT 30 s'
         *  DataTypeConversion: '<S17>/BOOL_TO_REAL IN'
         *  Logic: '<S7>/NOT burst cond'
         *  MinMax: '<S17>/MIN PT'
         *  Product: '<S17>/reset'
         *  Sum: '<S17>/ET + dt'
         *  UnitDelay: '<S17>/z^-1 ET' *)
        rtb_IN0_m_0 := MIN((z1ET_DSTATE_o[2] * ClosedLoopActive) + 0.1, 30.0) * BOOL_TO_LREAL(rtb_ANDburstcondition_idx_2);
        (* Logic: '<S14>/OR set' incorporates:
         *  Constant: '<S7>/PT 30 s'
         *  Logic: '<S17>/AND Q'
         *  Logic: '<S7>/NOT burst cond'
         *  RelationalOperator: '<S17>/ET >= PT' *)
        AlarmBurst[2] := (rtb_ANDburstcondition_idx_2 AND (rtb_IN0_m_0 >= 30.0)) OR AlarmBurst_0;
        (* Product: '<S19>/IN ? : 0' incorporates:
         *  Constant: '<S19>/dt'
         *  Constant: '<S7>/PT 60 s'
         *  DataTypeConversion: '<S19>/BOOL_TO_REAL IN'
         *  MinMax: '<S19>/MIN PT'
         *  Sum: '<S19>/ET + dt'
         *  UnitDelay: '<S19>/z^-1 ET' *)
        rtb_IN0_n_0 := MIN(z1ET_DSTATE_a[2] + 0.1, 60.0) * BOOL_TO_LREAL(AlarmLowPressure[2]);
        (* Logic: '<S15>/OR set' incorporates:
         *  Constant: '<S7>/+0.3'
         *  Constant: '<S7>/PT 60 s'
         *  DataTypeConversion: '<S19>/BOOL_TO_REAL IN'
         *  Logic: '<S15>/AND hold'
         *  Logic: '<S15>/NOT R'
         *  Logic: '<S19>/AND Q'
         *  Logic: '<S7>/NOT PT fault'
         *  Logic: '<S7>/OR low cleared'
         *  RelationalOperator: '<S19>/ET >= PT'
         *  RelationalOperator: '<S7>/P > limit + 0.3'
         *  Sum: '<S7>/limit + 0.3'
         *  UnitDelay: '<S15>/z^-1 Q' *)
        AlarmNightFlow_0 := (AlarmLowPressure[2] AND (rtb_IN0_n_0 >= 60.0)) OR (z1Q_DSTATE_f[2] AND (AlarmNightFlow_0 AND (DmaPressBar[2] <= (LowPressBar + 0.3))));
        AlarmLowPressure[2] := AlarmNightFlow_0;
        (* Logic: '<S16>/NOT R' *)
        rtb_ANDQ_fc := b_Reset = 0.0;
        (* Logic: '<S16>/OR set' incorporates:
         *  Logic: '<S16>/AND hold'
         *  Logic: '<S7>/AND MNF > limit'
         *  RelationalOperator: '<S7>/MNF > limit'
         *  UnitDelay: '<S16>/z^-1 Q' *)
        AlarmNightFlow[0] := (rtb_ANDwindowended AND (MnfLast[0] > MnfLimit[0])) OR (z1Q_DSTATE_o[0] AND rtb_ANDQ_fc);
        AlarmNightFlow[1] := (rtb_ANDwindowended AND (MnfLast[1] > MnfLimit[1])) OR (z1Q_DSTATE_o[1] AND rtb_ANDQ_fc);
        AlarmNightFlow[2] := (rtb_ANDwindowended AND (MnfLast[2] > MnfLimit[2])) OR (z1Q_DSTATE_o[2] AND rtb_ANDQ_fc);
        (* Switch: '<S7>/acc?' incorporates:
         *  Switch: '<S7>/clear acc?'
         *  Switch: '<S7>/clear s?'
         *  Switch: '<S7>/count?' *)
        IF rtb_AND0204h THEN 
            (* Update for UnitDelay: '<S7>/z^-1 window m3' incorporates:
             *  Gain: '<S7>/x dt'
             *  Sum: '<S7>/acc + Q dt' *)
            z1windowm3_DSTATE[0] := (0.1 * DmaFlow[0]) + z1windowm3_DSTATE[0];
            z1windowm3_DSTATE[1] := (0.1 * DmaFlow[1]) + z1windowm3_DSTATE[1];
            z1windowm3_DSTATE[2] := (0.1 * DmaFlow[2]) + z1windowm3_DSTATE[2];
            (* Update for UnitDelay: '<S7>/z^-1 window s' incorporates:
             *  Constant: '<S7>/Ts'
             *  Sum: '<S7>/s + dt' *)
            z1windows_DSTATE := z1windows_DSTATE + 0.1;
        ELSIF rtb_ANDwindowended THEN 
            (* Update for UnitDelay: '<S7>/z^-1 window m3' incorporates:
             *  Constant: '<S7>/zero'
             *  Switch: '<S7>/clear acc?' *)
            z1windowm3_DSTATE[0] := 0.0;
            z1windowm3_DSTATE[1] := 0.0;
            z1windowm3_DSTATE[2] := 0.0;
            (* Update for UnitDelay: '<S7>/z^-1 window s' incorporates:
             *  Constant: '<S7>/zero'
             *  Switch: '<S7>/clear s?' *)
            z1windows_DSTATE := 0.0;
        END_IF;
        (* End of Switch: '<S7>/acc?' *)
        
        (* Switch: '<S7>/track?' incorporates:
         *  Logic: '<S7>/AND track'
         *  Logic: '<S7>/NOT burst cond'
         *  Logic: '<S7>/OR not confirming'
         *  Logic: '<S7>/OR valid' *)
        IF rtb_ORvalid_idx_0 AND rtb_ORnotconfirming_idx_0 THEN 
            (* Update for UnitDelay: '<S7>/z^-1 baseline' incorporates:
             *  MinMax: '<S7>/MIN 1'
             *  Product: '<S7>/(Q - base) x alpha'
             *  Sum: '<S7>/Q - base'
             *  Sum: '<S7>/base + step' *)
            z1baseline_DSTATE[0] := ((DmaFlow[0] - rtb_first_idx_0) * minV) + rtb_first_idx_0;
        ELSE 
            (* Update for UnitDelay: '<S7>/z^-1 baseline' *)
            z1baseline_DSTATE[0] := rtb_first_idx_0;
        END_IF;
        IF rtb_ORvalid_idx_1 AND rtb_ORnotconfirming_idx_1 THEN 
            (* Update for UnitDelay: '<S7>/z^-1 baseline' incorporates:
             *  MinMax: '<S7>/MIN 1'
             *  Product: '<S7>/(Q - base) x alpha'
             *  Sum: '<S7>/Q - base'
             *  Sum: '<S7>/base + step' *)
            z1baseline_DSTATE[1] := ((DmaFlow[1] - rtb_first_idx_1) * minV) + rtb_first_idx_1;
        ELSE 
            (* Update for UnitDelay: '<S7>/z^-1 baseline' *)
            z1baseline_DSTATE[1] := rtb_first_idx_1;
        END_IF;
        IF rtb_ORvalid_0 AND (( NOT rtb_ANDburstcondition_idx_2) OR AlarmBurst_0) THEN 
            (* Update for UnitDelay: '<S7>/z^-1 baseline' incorporates:
             *  MinMax: '<S7>/MIN 1'
             *  Product: '<S7>/(Q - base) x alpha'
             *  Sum: '<S7>/Q - base'
             *  Sum: '<S7>/base + step' *)
            z1baseline_DSTATE[2] := ((DmaFlow[2] - rtb_first_idx_2) * minV) + rtb_first_idx_2;
        ELSE 
            (* Update for UnitDelay: '<S7>/z^-1 baseline' *)
            z1baseline_DSTATE[2] := rtb_first_idx_2;
        END_IF;
        (* End of Switch: '<S7>/track?' *)
        
        (* MATLAB Function: '<S8>/Valve command mailbox' incorporates:
         *  Constant: '<S8>/Ts'
         *  UnitDelay: '<S6>/z^-1 link alive' *)
        (* MF_VALVE_MAILBOX - Network program, valve part (NetworkController.m): *)
        (* 1. command mailbox, evaluated against the state at the end of the last scan *)
        (* (= applyCommand between two scans): operator setValve, SPECTRAL remoteValve *)
        (* (Mode 4 OperatorApproved / Mode 5 ClosedLoop), confirmRemote, rollbackRemote; *)
        (* 2. Mode 5 revert timers;  3. local burst auto-isolation; *)
        (* 4. valve travel supervision and the gap between moves;  5. ClosedLoopActive. *)
        (* Body of the 'Valve command mailbox' MATLAB Function block in WaterPLC.slx. *)
        (* MbCmd: 0 none, 1 setValve (HMI), 2 remoteValve, 3 confirmRemote, 4 rollbackRemote *)
        (* MbMode: 4 OperatorApproved, 5 ClosedLoop (anything else = bad mode) *)
        (* CmdSource: 0 NORMAL 1 HMI 4 OperatorApproved 5 ClosedLoop 6 ClosedLoopConfirmed *)
        (* 7 REVERTED 8 ROLLBACK 9 LOCAL-PROTECT *)
        (* MbReason: 0 ok 1 unknown valve 2 authority LOCAL 3 link not alive 4 bad mode *)
        (* 5 valve fault 6 another valve is moving 7 not in Mode 5 envelope *)
        (* 8 Mode 5 limit reached 9 nothing to confirm / roll back *)
        (* MATLAB Function 'PLC_Main/FB_Network/S3 Valve command mailbox/Valve command mailbox': '<S23>:1' *)
        (* '<S23>:1:19' NORMAL_OPEN = [true true true true true false]; *)
        (* '<S23>:1:20' T_REVERT = 900; *)
        (* '<S23>:1:20' T_TRAVEL = 60; *)
        (* '<S23>:1:20' T_GAP = 5; *)
        (* '<S23>:1:20' MAX_CL = 2; *)
        (* '<S23>:1:23' if isempty(cmd) *)
        IF  NOT cmd_not_empty THEN 
            (* '<S23>:1:24' cmd = NORMAL_OPEN; *)
            cmd_not_empty := TRUE;
            (* '<S23>:1:24' src = zeros(1, 6); *)
            (* '<S23>:1:24' prevCmd = NORMAL_OPEN; *)
            FOR i := 0 TO 5 DO 
                cmd[i] := NORMAL_OPEN[i];
                prevCmd[i] := NORMAL_OPEN[i];
            END_FOR;
            (* '<S23>:1:24' pending = false(1, 6); *)
            (* '<S23>:1:25' etRevert = zeros(1, 6); *)
            (* '<S23>:1:25' etTravel = zeros(1, 6); *)
            (* '<S23>:1:25' fault = false(1, 6); *)
            (* '<S23>:1:25' moving = false(1, 6); *)
            (* '<S23>:1:26' etGap = T_GAP; *)
            (* '<S23>:1:26' gapQ = true; *)
            (* '<S23>:1:26' clActive = 0; *)
            (* '<S23>:1:26' revertCount = 0; *)
            (* '<S23>:1:26' reason = 0; *)
        END_IF;
        (* '<S23>:1:28' pendingMove = false; *)
        pendingMove := FALSE;
        (* ---- alarm reset (HMI, before the scan) ------------------------------------------ *)
        (* '<S23>:1:31' if Reset *)
        IF b_Reset <> 0.0 THEN 
            (* '<S23>:1:32' for k = 1:6 *)
            FOR k := 0 TO 5 DO 
                (* '<S23>:1:32' , *)
                (* '<S23>:1:32' fault(k) = false; *)
                fault[k] := FALSE;
                (* '<S23>:1:32' etTravel(k) = 0; *)
                etTravel[k] := 0.0;
            END_FOR;
        END_IF;
        (* ---- 1. command mailbox --------------------------------------------------------- *)
        (* '<S23>:1:36' MbAck = MbCmd >= 1 && MbCmd <= 4; *)
        IF (MbCmd >= 1.0) AND (MbCmd <= 4.0) THEN 
            MbAck := TRUE;
        ELSE 
            MbAck := FALSE;
        END_IF;
        (* '<S23>:1:37' if MbAck *)
        IF MbAck THEN 
            (* '<S23>:1:38' k = MbValve; *)
            (* '<S23>:1:38' r = 0; *)
            reason := 0.0;
            (* '<S23>:1:39' anyMoving = false; *)
            anyMoving := FALSE;
            (* '<S23>:1:40' for j = 1:6 *)
            FOR j := 0 TO 5 DO 
                (* '<S23>:1:41' if moving(j) && ~fault(j) *)
                IF moving[j] THEN 
                    IF  NOT fault[j] THEN 
                        (* '<S23>:1:41' , *)
                        (* '<S23>:1:41' anyMoving = true; *)
                        anyMoving := TRUE;
                    END_IF;
                END_IF;
            END_FOR;
            (* '<S23>:1:43' busy = anyMoving || ~gapQ; *)
            IF anyMoving OR ( NOT gapQ) THEN 
                busy := TRUE;
            ELSE 
                busy := FALSE;
            END_IF;
            (* '<S23>:1:44' if MbCmd == 1 *)
            IF MbCmd = 1.0 THEN 
                (* operator (local HMI) *)
                (* '<S23>:1:45' if k < 1 || k > 6 *)
                IF (MbValve < 1.0) OR (MbValve > 6.0) THEN 
                    (* '<S23>:1:45' , *)
                    (* '<S23>:1:45' r = 1; *)
                    reason := 1.0;
                ELSIF fault[TRUNC(MbValve) - 1] THEN 
                    (* '<S23>:1:46' elseif fault(k) *)
                    (* '<S23>:1:46' , *)
                    (* '<S23>:1:46' r = 5; *)
                    reason := 5.0;
                ELSIF busy THEN 
                    (* '<S23>:1:47' elseif busy *)
                    (* '<S23>:1:47' , *)
                    (* '<S23>:1:47' r = 6; *)
                    reason := 6.0;
                ELSE 
                    (* '<S23>:1:48' else *)
                    (* '<S23>:1:49' v = MbValue ~= 0; *)
                    v := MbValue <> 0.0;
                    (* '<S23>:1:50' if cmd(k) ~= v *)
                    IF cmd[TRUNC(MbValve) - 1] <> v THEN 
                        (* '<S23>:1:50' , *)
                        (* '<S23>:1:50' pendingMove = true; *)
                        pendingMove := TRUE;
                    END_IF;
                    (* '<S23>:1:51' cmd(k) = v; *)
                    cmd[TRUNC(MbValve) - 1] := v;
                    (* '<S23>:1:51' src(k) = 1; *)
                    src[TRUNC(MbValve) - 1] := 1.0;
                    (* '<S23>:1:51' pending(k) = false; *)
                    pending[TRUNC(MbValve) - 1] := FALSE;
                END_IF;
            ELSIF MbCmd = 2.0 THEN 
                (* '<S23>:1:53' elseif MbCmd == 2 *)
                (* SPECTRAL Mode 4 / Mode 5 *)
                (* '<S23>:1:54' v = MbValue ~= 0; *)
                v := MbValue <> 0.0;
                (* '<S23>:1:55' if k < 1 || k > 6 *)
                IF (MbValve < 1.0) OR (MbValve > 6.0) THEN 
                    (* '<S23>:1:55' , *)
                    (* '<S23>:1:55' r = 1; *)
                    reason := 1.0;
                ELSIF AuthRemote[TRUNC(MbValve) - 1] = 0.0 THEN 
                    (* '<S23>:1:56' elseif ~AuthRemote(k) *)
                    (* '<S23>:1:56' , *)
                    (* '<S23>:1:56' r = 2; *)
                    reason := 2.0;
                ELSIF  NOT z1linkalive_DSTATE THEN 
                    (* '<S23>:1:57' elseif ~LinkAlivePrev *)
                    (* '<S23>:1:57' , *)
                    (* '<S23>:1:57' r = 3; *)
                    reason := 3.0;
                ELSIF (MbMode <> 4.0) AND (MbMode <> 5.0) THEN 
                    (* '<S23>:1:58' elseif MbMode ~= 4 && MbMode ~= 5 *)
                    (* '<S23>:1:58' , *)
                    (* '<S23>:1:58' r = 4; *)
                    reason := 4.0;
                ELSIF fault[TRUNC(MbValve) - 1] THEN 
                    (* '<S23>:1:59' elseif fault(k) *)
                    (* '<S23>:1:59' , *)
                    (* '<S23>:1:59' r = 5; *)
                    reason := 5.0;
                ELSIF busy THEN 
                    (* '<S23>:1:60' elseif busy *)
                    (* '<S23>:1:60' , *)
                    (* '<S23>:1:60' r = 6; *)
                    reason := 6.0;
                ELSE 
                    temp1 := FALSE;
                    temp2 := FALSE;
                    IF MbMode = 5.0 THEN 
                        IF AllowCL[TRUNC(MbValve) - 1] = 0.0 THEN 
                            (* '<S23>:1:61' elseif MbMode == 5 && ~AllowCL(k) *)
                            (* '<S23>:1:61' , *)
                            (* '<S23>:1:61' r = 7; *)
                            reason := 7.0;
                        ELSE 
                            temp2 := TRUE;
                        END_IF;
                    ELSE 
                        temp2 := TRUE;
                    END_IF;
                    IF temp2 THEN 
                        IF MbMode = 5.0 THEN 
                            IF NORMAL_OPEN[TRUNC(MbValve) - 1] <> v THEN 
                                IF clActive >= 2.0 THEN 
                                    (* '<S23>:1:62' elseif MbMode == 5 && v ~= NORMAL_OPEN(k) && clActive >= MAX_CL *)
                                    (* '<S23>:1:62' , *)
                                    (* '<S23>:1:62' r = 8; *)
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
                        (* '<S23>:1:63' else *)
                        (* '<S23>:1:64' prevCmd(k) = cmd(k); *)
                        rtb_ANDQ_fc := cmd[TRUNC(MbValve) - 1];
                        prevCmd[TRUNC(MbValve) - 1] := rtb_ANDQ_fc;
                        (* '<S23>:1:65' if cmd(k) ~= v *)
                        IF rtb_ANDQ_fc <> v THEN 
                            (* '<S23>:1:65' , *)
                            (* '<S23>:1:65' pendingMove = true; *)
                            pendingMove := TRUE;
                        END_IF;
                        (* '<S23>:1:66' cmd(k) = v; *)
                        cmd[TRUNC(MbValve) - 1] := v;
                        (* '<S23>:1:66' src(k) = MbMode; *)
                        src[TRUNC(MbValve) - 1] := MbMode;
                        (* '<S23>:1:67' pending(k) = MbMode == 5; *)
                        pending[TRUNC(MbValve) - 1] := MbMode = 5.0;
                        (* '<S23>:1:68' etRevert(k) = 0; *)
                        etRevert[TRUNC(MbValve) - 1] := 0.0;
                    END_IF;
                END_IF;
            ELSIF MbCmd = 3.0 THEN 
                (* '<S23>:1:70' elseif MbCmd == 3 *)
                (* confirm a Mode 5 action *)
                (* '<S23>:1:71' if k < 1 || k > 6 *)
                IF (MbValve < 1.0) OR (MbValve > 6.0) THEN 
                    (* '<S23>:1:71' , *)
                    (* '<S23>:1:71' r = 9; *)
                    reason := 9.0;
                ELSIF  NOT pending[TRUNC(MbValve) - 1] THEN 
                    (* '<S23>:1:72' elseif ~pending(k) *)
                    (* '<S23>:1:72' , *)
                    (* '<S23>:1:72' r = 9; *)
                    reason := 9.0;
                ELSE 
                    (* '<S23>:1:73' else *)
                    (* '<S23>:1:74' pending(k) = false; *)
                    pending[TRUNC(MbValve) - 1] := FALSE;
                    (* '<S23>:1:74' src(k) = 6; *)
                    src[TRUNC(MbValve) - 1] := 6.0;
                END_IF;
            ELSE 
                (* '<S23>:1:76' else *)
                (* roll back a remote action *)
                (* '<S23>:1:77' if k < 1 || k > 6 *)
                IF (MbValve < 1.0) OR (MbValve > 6.0) THEN 
                    (* '<S23>:1:77' , *)
                    (* '<S23>:1:77' r = 9; *)
                    reason := 9.0;
                ELSIF src[TRUNC(MbValve) - 1] < 4.0 THEN 
                    (* '<S23>:1:78' elseif src(k) < 4 || src(k) > 6 *)
                    (* '<S23>:1:78' , *)
                    (* '<S23>:1:78' r = 9; *)
                    reason := 9.0;
                ELSIF src[TRUNC(MbValve) - 1] > 6.0 THEN 
                    (* '<S23>:1:78' elseif src(k) < 4 || src(k) > 6 *)
                    (* '<S23>:1:78' , *)
                    (* '<S23>:1:78' r = 9; *)
                    reason := 9.0;
                ELSIF busy THEN 
                    (* '<S23>:1:79' elseif busy *)
                    (* '<S23>:1:79' , *)
                    (* '<S23>:1:79' r = 6; *)
                    reason := 6.0;
                ELSE 
                    (* '<S23>:1:80' else *)
                    (* '<S23>:1:81' v = prevCmd(k); *)
                    (* '<S23>:1:82' if cmd(k) ~= v *)
                    rtb_ANDQ_fc := prevCmd[TRUNC(MbValve) - 1];
                    IF cmd[TRUNC(MbValve) - 1] <> rtb_ANDQ_fc THEN 
                        (* '<S23>:1:82' , *)
                        (* '<S23>:1:82' pendingMove = true; *)
                        pendingMove := TRUE;
                    END_IF;
                    (* '<S23>:1:83' cmd(k) = v; *)
                    cmd[TRUNC(MbValve) - 1] := rtb_ANDQ_fc;
                    (* '<S23>:1:83' src(k) = 8; *)
                    src[TRUNC(MbValve) - 1] := 8.0;
                    (* '<S23>:1:83' pending(k) = false; *)
                    pending[TRUNC(MbValve) - 1] := FALSE;
                END_IF;
            END_IF;
            (* '<S23>:1:86' reason = r; *)
        END_IF;
        (* ---- 2. Mode 5 revert timers ------------------------------------------------------- *)
        (* '<S23>:1:90' for k = 1:6 *)
        FOR b_k := 0 TO 5 DO 
            (* '<S23>:1:91' [etRevert(k), q] = ton(etRevert(k), pending(k), T_REVERT, Ts); *)
            (* IEC TON (Ton.m) *)
            (* '<S23>:1:127' if in *)
            IF pending[b_k] THEN 
                (* '<S23>:1:127' , *)
                (* '<S23>:1:127' et = min(et + dt, pt); *)
                minV := MIN(etRevert[b_k] + 0.1, 900.0);
                IF minV >= 900.0 THEN 
                    q := TRUE;
                ELSE 
                    q := FALSE;
                END_IF;
            ELSE 
                (* '<S23>:1:127' else *)
                (* '<S23>:1:127' , *)
                (* '<S23>:1:127' et = 0; *)
                minV := 0.0;
                q := FALSE;
            END_IF;
            (* '<S23>:1:128' q = in && et >= pt; *)
            etRevert[b_k] := minV;
            (* '<S23>:1:92' if q *)
            IF q THEN 
                (* '<S23>:1:93' cmd(k) = prevCmd(k); *)
                cmd[b_k] := prevCmd[b_k];
                (* '<S23>:1:93' src(k) = 7; *)
                src[b_k] := 7.0;
                (* '<S23>:1:93' pending(k) = false; *)
                pending[b_k] := FALSE;
                (* '<S23>:1:94' revertCount = revertCount + 1; *)
                b_revertCount := b_revertCount + 1.0;
                (* '<S23>:1:94' etRevert(k) = 0; *)
                etRevert[b_k] := 0.0;
            END_IF;
        END_FOR;
        (* ---- 3. local burst auto-isolation (off by default) ------------------------------- *)
        (* '<S23>:1:99' for i = 1:3 *)
        (* '<S23>:1:100' if BurstAlarm(i) && BurstAutoIsolate(i) && cmd(i) *)
        IF AlarmBurst[0] THEN 
            IF BurstAutoIsolate[0] <> 0.0 THEN 
                IF cmd[0] THEN 
                    (* '<S23>:1:101' cmd(i) = false; *)
                    cmd[0] := FALSE;
                    (* '<S23>:1:101' src(i) = 9; *)
                    src[0] := 9.0;
                    (* '<S23>:1:101' pending(i) = false; *)
                    pending[0] := FALSE;
                END_IF;
            END_IF;
        END_IF;
        (* '<S23>:1:100' if BurstAlarm(i) && BurstAutoIsolate(i) && cmd(i) *)
        IF AlarmBurst[1] THEN 
            IF BurstAutoIsolate[1] <> 0.0 THEN 
                IF cmd[1] THEN 
                    (* '<S23>:1:101' cmd(i) = false; *)
                    cmd[1] := FALSE;
                    (* '<S23>:1:101' src(i) = 9; *)
                    src[1] := 9.0;
                    (* '<S23>:1:101' pending(i) = false; *)
                    pending[1] := FALSE;
                END_IF;
            END_IF;
        END_IF;
        (* '<S23>:1:100' if BurstAlarm(i) && BurstAutoIsolate(i) && cmd(i) *)
        IF AlarmBurst[2] THEN 
            IF BurstAutoIsolate[2] <> 0.0 THEN 
                IF cmd[2] THEN 
                    (* '<S23>:1:101' cmd(i) = false; *)
                    cmd[2] := FALSE;
                    (* '<S23>:1:101' src(i) = 9; *)
                    src[2] := 9.0;
                    (* '<S23>:1:101' pending(i) = false; *)
                    pending[2] := FALSE;
                END_IF;
            END_IF;
        END_IF;
        (* ---- 4. valve travel supervision --------------------------------------------------- *)
        (* '<S23>:1:106' anyMoving = false; *)
        anyMoving := FALSE;
        (* '<S23>:1:107' for k = 1:6 *)
        FOR c_k := 0 TO 5 DO 
            (* '<S23>:1:108' moving(k) = ~((cmd(k) && ZSO(k)) || (~cmd(k) && ZSC(k))); *)
            rtb_ANDwindowended := cmd[c_k];
            temp1 := FALSE;
            IF rtb_ANDwindowended THEN 
                IF ValveOpenLS[c_k] <> 0.0 THEN 
                    rtb_ANDwindowended := TRUE;
                ELSE 
                    temp1 := TRUE;
                END_IF;
            ELSE 
                temp1 := TRUE;
            END_IF;
            IF temp1 THEN 
                IF  NOT rtb_ANDwindowended THEN 
                    IF ValveClosedLS[c_k] <> 0.0 THEN 
                        rtb_ANDwindowended := TRUE;
                    ELSE 
                        rtb_ANDwindowended := FALSE;
                    END_IF;
                ELSE 
                    rtb_ANDwindowended := FALSE;
                END_IF;
            END_IF;
            rtb_ANDQ_fc :=  NOT rtb_ANDwindowended;
            moving[c_k] := rtb_ANDQ_fc;
            (* '<S23>:1:109' [etTravel(k), q] = ton(etTravel(k), moving(k) && ~fault(k), T_TRAVEL, Ts); *)
            IF rtb_ANDQ_fc THEN 
                IF  NOT fault[c_k] THEN 
                    rtb_ANDwindowended := TRUE;
                ELSE 
                    rtb_ANDwindowended := FALSE;
                END_IF;
            ELSE 
                rtb_ANDwindowended := FALSE;
            END_IF;
            (* IEC TON (Ton.m) *)
            (* '<S23>:1:127' if in *)
            IF rtb_ANDwindowended THEN 
                (* '<S23>:1:127' , *)
                (* '<S23>:1:127' et = min(et + dt, pt); *)
                minV := MIN(etTravel[c_k] + 0.1, 60.0);
            ELSE 
                (* '<S23>:1:127' else *)
                (* '<S23>:1:127' , *)
                (* '<S23>:1:127' et = 0; *)
                minV := 0.0;
            END_IF;
            (* '<S23>:1:128' q = in && et >= pt; *)
            IF rtb_ANDwindowended AND (minV >= 60.0) THEN 
                b_q := TRUE;
            ELSE 
                b_q := FALSE;
            END_IF;
            etTravel[c_k] := minV;
            (* '<S23>:1:110' if q *)
            IF b_q THEN 
                (* '<S23>:1:110' , *)
                (* '<S23>:1:110' fault(k) = true; *)
                fault[c_k] := TRUE;
            END_IF;
            (* '<S23>:1:111' if moving(k) && ~fault(k) *)
            IF rtb_ANDQ_fc THEN 
                IF  NOT fault[c_k] THEN 
                    (* '<S23>:1:111' , *)
                    (* '<S23>:1:111' anyMoving = true; *)
                    anyMoving := TRUE;
                END_IF;
            END_IF;
        END_FOR;
        (* the gap restarts on every new move command, then counts while no valve is moving *)
        (* '<S23>:1:114' [etGap, gapQ] = ton(etGap, ~anyMoving && ~pendingMove, T_GAP, Ts); *)
        IF ( NOT anyMoving) AND ( NOT pendingMove) THEN 
            rtb_ANDwindowended := TRUE;
        ELSE 
            rtb_ANDwindowended := FALSE;
        END_IF;
        (* IEC TON (Ton.m) *)
        (* '<S23>:1:127' if in *)
        IF rtb_ANDwindowended THEN 
            (* '<S23>:1:127' , *)
            (* '<S23>:1:127' et = min(et + dt, pt); *)
            minV := MIN(etGap + 0.1, 5.0);
        ELSE 
            (* '<S23>:1:127' else *)
            (* '<S23>:1:127' , *)
            (* '<S23>:1:127' et = 0; *)
            minV := 0.0;
        END_IF;
        (* '<S23>:1:128' q = in && et >= pt; *)
        IF rtb_ANDwindowended AND (minV >= 5.0) THEN 
            gapQ := TRUE;
        ELSE 
            gapQ := FALSE;
        END_IF;
        etGap := minV;
        (* ---- 5. outputs -------------------------------------------------------------------- *)
        (* '<S23>:1:117' clActive = 0; *)
        clActive := 0.0;
        (* '<S23>:1:118' for k = 1:6 *)
        (* '<S23>:1:121' ValveOut = cmd; *)
        (* '<S23>:1:121' CmdSource = src; *)
        (* '<S23>:1:121' RevertPending = pending; *)
        (* '<S23>:1:121' ClosedLoopActive = clActive; *)
        (* '<S23>:1:122' RevertCount = revertCount; *)
        RevertCount := b_revertCount;
        (* '<S23>:1:122' ValveFault = fault; *)
        (* MATLAB Function: '<S8>/Valve command mailbox' *)
        FOR d_k := 0 TO 5 DO 
            (* '<S23>:1:119' if (src(k) == 5 || src(k) == 6) && cmd(k) ~= NORMAL_OPEN(k) *)
            rtb_first_idx_0 := src[d_k];
            temp1 := FALSE;
            IF rtb_first_idx_0 = 5.0 THEN 
                temp1 := TRUE;
            ELSIF rtb_first_idx_0 = 6.0 THEN 
                temp1 := TRUE;
            END_IF;
            IF temp1 THEN 
                IF cmd[d_k] <> NORMAL_OPEN[d_k] THEN 
                    (* '<S23>:1:119' , *)
                    (* '<S23>:1:119' clActive = clActive + 1; *)
                    clActive := clActive + 1.0;
                END_IF;
            END_IF;
            ValveOut[d_k] := cmd[d_k];
            CmdSource[d_k] := rtb_first_idx_0;
            RevertPending[d_k] := pending[d_k];
            AlarmValveFault[d_k] := fault[d_k];
        END_FOR;
        ClosedLoopActive := clActive;
        (* '<S23>:1:122' MbReason = reason; *)
        MbReason := reason;
        (* Update for UnitDelay: '<S6>/z^-1 link alive' *)
        z1linkalive_DSTATE := LinkAlive;
        (* Update for UnitDelay: '<S18>/z^-1 ET' *)
        z1ET_DSTATE := rtb_IN0;
        (* Update for UnitDelay: '<S7>/z^-1 in window' *)
        z1inwindow_DSTATE := rtb_AND0204h;
        (* Update for UnitDelay: '<S7>/z^-1 baseline valid' *)
        z1baselinevalid_DSTATE[0] := rtb_ORvalid_idx_0;
        (* Update for UnitDelay: '<S7>/z^-1 MNF last' *)
        z1MNFlast_DSTATE[0] := MnfLast[0];
        (* Update for UnitDelay: '<S13>/z^-1 Q' *)
        z1Q_DSTATE[0] := AlarmPressureSensor[0];
        (* Update for UnitDelay: '<S14>/z^-1 Q' *)
        z1Q_DSTATE_h[0] := AlarmBurst[0];
        (* Update for UnitDelay: '<S17>/z^-1 ET' *)
        z1ET_DSTATE_o[0] := rtb_IN0_m_idx_0;
        (* Update for UnitDelay: '<S15>/z^-1 Q' incorporates:
         *  Logic: '<S15>/OR set' *)
        z1Q_DSTATE_f[0] := rtb_ANDburstcondition_idx_0;
        (* Update for UnitDelay: '<S19>/z^-1 ET' *)
        z1ET_DSTATE_a[0] := rtb_IN0_n_idx_0;
        (* Update for UnitDelay: '<S16>/z^-1 Q' *)
        z1Q_DSTATE_o[0] := AlarmNightFlow[0];
        (* Update for UnitDelay: '<S7>/z^-1 baseline valid' *)
        z1baselinevalid_DSTATE[1] := rtb_ORvalid_idx_1;
        (* Update for UnitDelay: '<S7>/z^-1 MNF last' *)
        z1MNFlast_DSTATE[1] := MnfLast[1];
        (* Update for UnitDelay: '<S13>/z^-1 Q' *)
        z1Q_DSTATE[1] := AlarmPressureSensor[1];
        (* Update for UnitDelay: '<S14>/z^-1 Q' *)
        z1Q_DSTATE_h[1] := AlarmBurst[1];
        (* Update for UnitDelay: '<S17>/z^-1 ET' *)
        z1ET_DSTATE_o[1] := rtb_IN0_m_idx_1;
        (* Update for UnitDelay: '<S15>/z^-1 Q' incorporates:
         *  Logic: '<S15>/OR set' *)
        z1Q_DSTATE_f[1] := rtb_ANDburstcondition_idx_1;
        (* Update for UnitDelay: '<S19>/z^-1 ET' *)
        z1ET_DSTATE_a[1] := rtb_IN0_n_idx_1;
        (* Update for UnitDelay: '<S16>/z^-1 Q' *)
        z1Q_DSTATE_o[1] := AlarmNightFlow[1];
        (* Update for UnitDelay: '<S7>/z^-1 baseline valid' incorporates:
         *  Logic: '<S7>/OR valid' *)
        z1baselinevalid_DSTATE[2] := rtb_ORvalid_0;
        (* Update for UnitDelay: '<S7>/z^-1 MNF last' *)
        z1MNFlast_DSTATE[2] := MnfLast[2];
        (* Update for UnitDelay: '<S13>/z^-1 Q' incorporates:
         *  Logic: '<S13>/OR set' *)
        z1Q_DSTATE[2] := rtb_ANDburstcondition_0;
        (* Update for UnitDelay: '<S14>/z^-1 Q' *)
        z1Q_DSTATE_h[2] := AlarmBurst[2];
        (* Update for UnitDelay: '<S17>/z^-1 ET' incorporates:
         *  Product: '<S17>/IN ? : 0' *)
        z1ET_DSTATE_o[2] := rtb_IN0_m_0;
        (* Update for UnitDelay: '<S15>/z^-1 Q' incorporates:
         *  Logic: '<S15>/OR set' *)
        z1Q_DSTATE_f[2] := AlarmNightFlow_0;
        (* Update for UnitDelay: '<S19>/z^-1 ET' incorporates:
         *  Product: '<S19>/IN ? : 0' *)
        z1ET_DSTATE_a[2] := rtb_IN0_n_0;
        (* Update for UnitDelay: '<S16>/z^-1 Q' *)
        z1Q_DSTATE_o[2] := AlarmNightFlow[2];
    17: 
        (* ConstCode for Logic: '<S18>/NOT R' *)
        NOTR := TRUE;
        (* ConstCode for DataTypeConversion: '<S18>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR := 1.0;
        (* ConstCode for Logic: '<S19>/NOT R' *)
        NOTR_p := TRUE;
        (* ConstCode for DataTypeConversion: '<S19>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_d := 1.0;
END_CASE;
END_FUNCTION_BLOCK
FUNCTION_BLOCK FB_Quality
VAR_INPUT
    ssMethodType: SINT;
    EStop: LREAL;
    ClPlant: LREAL;
    TurbPlant: LREAL;
    ClDma: ARRAY [0..2] OF LREAL;
    TurbDma: ARRAY [0..2] OF LREAL;
    PhDma: ARRAY [0..2] OF LREAL;
    PumpFlow: LREAL;
    QMode: LREAL;
    ClSet: LREAL;
    ManualDose: LREAL;
    b_Reset: LREAL;
END_VAR
VAR_OUTPUT
    DoseMgL: LREAL;
    QualityOK: BOOL;
    DoseFlowProven: BOOL;
    Trim: LREAL;
    AlarmAnalyzer: ARRAY [0..3] OF BOOL;
    AlarmOverdose: BOOL;
    AlarmPlantTurb: BOOL;
    AlarmDmaClLow: ARRAY [0..2] OF BOOL;
    AlarmDmaClHigh: ARRAY [0..2] OF BOOL;
    AlarmDmaTurb: ARRAY [0..2] OF BOOL;
    AlarmDmaPh: ARRAY [0..2] OF BOOL;
END_VAR
VAR
    z1Q_DSTATE_n: BOOL;
    z1trim_DSTATE: LREAL;
    z1turbidityalarm_DSTATE: BOOL;
    z1Q_DSTATE: BOOL;
    z1ET_DSTATE: LREAL;
    z1ET_DSTATE_h: LREAL;
    z1ET_DSTATE_g: LREAL;
    z1ET_DSTATE_j: LREAL;
    z1integral_DSTATE: LREAL;
    NOTR: BOOL := TRUE;
    NOTR_p: BOOL := TRUE;
    NOTR_d: BOOL := TRUE;
    NOTR_n: BOOL := TRUE;
    NOTR_c: BOOL := TRUE;
    NOTR_j: BOOL := TRUE;
    NOTR_a: BOOL := TRUE;
    BOOL_TO_REALnotR: LREAL := 1.0;
    BOOL_TO_REALnotR_b: LREAL := 1.0;
    BOOL_TO_REALnotR_c: LREAL := 1.0;
    BOOL_TO_REALnotR_m: LREAL := 1.0;
    BOOL_TO_REALnotR_j: LREAL := 1.0;
    BOOL_TO_REALnotR_e: LREAL := 1.0;
    BOOL_TO_REALnotR_i: LREAL := 1.0;
    z1ET_DSTATE_i: ARRAY [0..2] OF LREAL;
    z1Q_DSTATE_pl: ARRAY [0..2] OF BOOL;
    z1ET_DSTATE_f: ARRAY [0..2] OF LREAL;
    z1Q_DSTATE_a: ARRAY [0..2] OF BOOL;
    z1ET_DSTATE_b: ARRAY [0..2] OF LREAL;
    z1Q_DSTATE_al: ARRAY [0..2] OF BOOL;
    z1ET_DSTATE_d: ARRAY [0..2] OF LREAL;
    z1Q_DSTATE_b: ARRAY [0..2] OF BOOL;
    z1Q_DSTATE_p: ARRAY [0..2] OF BOOL;
END_VAR
VAR_TEMP
    rtb_ORset_j0: BOOL;
    rtb_NOTR_ev: BOOL;
    rtb_IN0: LREAL;
    rtb_IN0_hg: LREAL;
    rtb_errorSPPV: LREAL;
    rtb_IN0_iq: LREAL;
    AlarmDmaPh_0: BOOL;
    AlarmDmaClHigh_0: BOOL;
    rtb_ORset_l_0: BOOL;
    rtb_ORset_l_idx_0: BOOL;
    rtb_ORset_l_idx_1: BOOL;
    temp2: LREAL;
    temp3: LREAL;
    temp4: LREAL;
END_VAR
CASE ssMethodType OF
    0: 
        (* InitializeConditions for UnitDelay: '<S58>/z^-1 Q' *)
        z1Q_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S59>/z^-1 ET' *)
        z1ET_DSTATE := 0.0;
        (* InitializeConditions for UnitDelay: '<S65>/z^-1 ET' *)
        z1ET_DSTATE_h := 0.0;
        (* InitializeConditions for UnitDelay: '<S64>/z^-1 Q' *)
        z1Q_DSTATE_n := FALSE;
        (* InitializeConditions for UnitDelay: '<S49>/z^-1 trim' *)
        z1trim_DSTATE := 0.0;
        (* InitializeConditions for UnitDelay: '<S49>/z^-1 integral' *)
        z1integral_DSTATE := 0.0;
        (* InitializeConditions for UnitDelay: '<S66>/z^-1 ET' *)
        z1ET_DSTATE_g := 0.0;
        (* InitializeConditions for UnitDelay: '<S67>/z^-1 ET' *)
        z1ET_DSTATE_j := 0.0;
        (* InitializeConditions for UnitDelay: '<S50>/z^-1 turbidity alarm' *)
        z1turbidityalarm_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S57>/z^-1 Q' *)
        z1Q_DSTATE_p[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S74>/z^-1 Q' *)
        z1Q_DSTATE_pl[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S78>/z^-1 ET' *)
        z1ET_DSTATE_i[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S75>/z^-1 Q' *)
        z1Q_DSTATE_a[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S79>/z^-1 ET' *)
        z1ET_DSTATE_f[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S76>/z^-1 Q' *)
        z1Q_DSTATE_al[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S80>/z^-1 ET' *)
        z1ET_DSTATE_b[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S77>/z^-1 Q' *)
        z1Q_DSTATE_b[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S81>/z^-1 ET' *)
        z1ET_DSTATE_d[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S57>/z^-1 Q' *)
        z1Q_DSTATE_p[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S74>/z^-1 Q' *)
        z1Q_DSTATE_pl[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S78>/z^-1 ET' *)
        z1ET_DSTATE_i[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S75>/z^-1 Q' *)
        z1Q_DSTATE_a[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S79>/z^-1 ET' *)
        z1ET_DSTATE_f[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S76>/z^-1 Q' *)
        z1Q_DSTATE_al[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S80>/z^-1 ET' *)
        z1ET_DSTATE_b[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S77>/z^-1 Q' *)
        z1Q_DSTATE_b[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S81>/z^-1 ET' *)
        z1ET_DSTATE_d[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S57>/z^-1 Q' *)
        z1Q_DSTATE_p[2] := FALSE;
        (* InitializeConditions for UnitDelay: '<S74>/z^-1 Q' *)
        z1Q_DSTATE_pl[2] := FALSE;
        (* InitializeConditions for UnitDelay: '<S78>/z^-1 ET' *)
        z1ET_DSTATE_i[2] := 0.0;
        (* InitializeConditions for UnitDelay: '<S75>/z^-1 Q' *)
        z1Q_DSTATE_a[2] := FALSE;
        (* InitializeConditions for UnitDelay: '<S79>/z^-1 ET' *)
        z1ET_DSTATE_f[2] := 0.0;
        (* InitializeConditions for UnitDelay: '<S76>/z^-1 Q' *)
        z1Q_DSTATE_al[2] := FALSE;
        (* InitializeConditions for UnitDelay: '<S80>/z^-1 ET' *)
        z1ET_DSTATE_b[2] := 0.0;
        (* InitializeConditions for UnitDelay: '<S77>/z^-1 Q' *)
        z1Q_DSTATE_b[2] := FALSE;
        (* InitializeConditions for UnitDelay: '<S81>/z^-1 ET' *)
        z1ET_DSTATE_d[2] := 0.0;
    3: 
        (* Logic: '<S58>/OR set' incorporates:
         *  Constant: '<S61>/Constant'
         *  Constant: '<S62>/Constant'
         *  Logic: '<S48>/AND plant 0..5'
         *  Logic: '<S48>/NOT plant ok'
         *  Logic: '<S58>/AND hold'
         *  Logic: '<S58>/NOT R'
         *  RelationalOperator: '<S61>/Compare'
         *  RelationalOperator: '<S62>/Compare'
         *  UnitDelay: '<S58>/z^-1 Q' *)
        rtb_ORset_j0 := ((ClPlant < 0.0) OR (ClPlant > 5.0)) OR (z1Q_DSTATE AND (b_Reset = 0.0));
        (* SignalConversion: '<S48>/ConcatBufferAtanalyzers [4]In1' *)
        AlarmAnalyzer[0] := rtb_ORset_j0;
        (* Logic: '<S57>/NOT R' *)
        rtb_NOTR_ev := b_Reset = 0.0;
        (* Logic: '<S57>/OR set' incorporates:
         *  Constant: '<S52>/Constant'
         *  Constant: '<S53>/Constant'
         *  Logic: '<S48>/AND DMA 0..5'
         *  Logic: '<S48>/NOT DMA ok'
         *  Logic: '<S57>/AND hold'
         *  RelationalOperator: '<S52>/Compare'
         *  RelationalOperator: '<S53>/Compare'
         *  UnitDelay: '<S57>/z^-1 Q' *)
        rtb_ORset_l_0 := ((ClDma[0] < 0.0) OR (ClDma[0] > 5.0)) OR (z1Q_DSTATE_p[0] AND rtb_NOTR_ev);
        rtb_ORset_l_idx_0 := rtb_ORset_l_0;
        (* SignalConversion: '<S48>/ConcatBufferAtanalyzers [4]In2' *)
        AlarmAnalyzer[1] := rtb_ORset_l_0;
        (* Logic: '<S57>/OR set' incorporates:
         *  Constant: '<S52>/Constant'
         *  Constant: '<S53>/Constant'
         *  Logic: '<S48>/AND DMA 0..5'
         *  Logic: '<S48>/NOT DMA ok'
         *  Logic: '<S57>/AND hold'
         *  RelationalOperator: '<S52>/Compare'
         *  RelationalOperator: '<S53>/Compare'
         *  UnitDelay: '<S57>/z^-1 Q' *)
        rtb_ORset_l_0 := ((ClDma[1] < 0.0) OR (ClDma[1] > 5.0)) OR (z1Q_DSTATE_p[1] AND rtb_NOTR_ev);
        rtb_ORset_l_idx_1 := rtb_ORset_l_0;
        (* SignalConversion: '<S48>/ConcatBufferAtanalyzers [4]In2' *)
        AlarmAnalyzer[2] := rtb_ORset_l_0;
        (* Logic: '<S57>/OR set' incorporates:
         *  Constant: '<S52>/Constant'
         *  Constant: '<S53>/Constant'
         *  Logic: '<S48>/AND DMA 0..5'
         *  Logic: '<S48>/NOT DMA ok'
         *  Logic: '<S57>/AND hold'
         *  RelationalOperator: '<S52>/Compare'
         *  RelationalOperator: '<S53>/Compare'
         *  UnitDelay: '<S57>/z^-1 Q' *)
        rtb_ORset_l_0 := ((ClDma[2] < 0.0) OR (ClDma[2] > 5.0)) OR (z1Q_DSTATE_p[2] AND rtb_NOTR_ev);
        (* SignalConversion: '<S48>/ConcatBufferAtanalyzers [4]In2' *)
        AlarmAnalyzer[3] := rtb_ORset_l_0;
        (* RelationalOperator: '<S60>/Compare' incorporates:
         *  Constant: '<S60>/Constant' *)
        DoseFlowProven := PumpFlow > 5.0;
        (* Product: '<S59>/IN ? : 0' incorporates:
         *  Constant: '<S48>/PT 10 s'
         *  Constant: '<S59>/dt'
         *  DataTypeConversion: '<S59>/BOOL_TO_REAL IN'
         *  MinMax: '<S59>/MIN PT'
         *  Sum: '<S59>/ET + dt'
         *  UnitDelay: '<S59>/z^-1 ET' *)
        rtb_IN0 := MIN(z1ET_DSTATE + 0.1, 10.0) * BOOL_TO_LREAL(DoseFlowProven);
        (* Logic: '<S59>/AND Q' incorporates:
         *  Constant: '<S48>/PT 10 s'
         *  RelationalOperator: '<S59>/ET >= PT' *)
        DoseFlowProven := DoseFlowProven AND (rtb_IN0 >= 10.0);
        (* RelationalOperator: '<S55>/Compare' incorporates:
         *  Constant: '<S55>/Constant' *)
        rtb_NOTR_ev := QMode = 1.0;
        (* Logic: '<S49>/AND Cl > 2.5 valid' incorporates:
         *  Constant: '<S63>/Constant'
         *  Logic: '<S49>/NOT analyzer'
         *  RelationalOperator: '<S63>/Compare' *)
        AlarmPlantTurb := ( NOT rtb_ORset_j0) AND (ClPlant > 2.5);
        (* Product: '<S65>/IN ? : 0' incorporates:
         *  Constant: '<S49>/PT 60 s'
         *  Constant: '<S65>/dt'
         *  DataTypeConversion: '<S65>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S65>/BOOL_TO_REAL not R'
         *  Logic: '<S65>/NOT R'
         *  MinMax: '<S65>/MIN PT'
         *  Product: '<S65>/reset'
         *  Sum: '<S65>/ET + dt'
         *  UnitDelay: '<S65>/z^-1 ET' *)
        rtb_IN0_hg := MIN((BOOL_TO_LREAL(b_Reset = 0.0) * z1ET_DSTATE_h) + 0.1, 60.0) * BOOL_TO_LREAL(AlarmPlantTurb);
        (* Logic: '<S64>/OR set' incorporates:
         *  Constant: '<S49>/PT 60 s'
         *  Logic: '<S64>/AND hold'
         *  Logic: '<S64>/NOT R'
         *  Logic: '<S65>/AND Q'
         *  RelationalOperator: '<S65>/ET >= PT'
         *  UnitDelay: '<S64>/z^-1 Q' *)
        AlarmOverdose := (AlarmPlantTurb AND (rtb_IN0_hg >= 60.0)) OR (z1Q_DSTATE_n AND (b_Reset = 0.0));
        (* UnitDelay: '<S49>/z^-1 trim' *)
        Trim := z1trim_DSTATE;
        (* Sum: '<S49>/error SP - PV' *)
        rtb_errorSPPV := ClSet - ClPlant;
        (* MinMax: '<S49>/MIN integral' incorporates:
         *  Constant: '<S49>/+1'
         *  Constant: '<S49>/-1'
         *  Gain: '<S49>/Kp div Ti'
         *  Gain: '<S49>/x Ts'
         *  MinMax: '<S49>/MAX integral'
         *  Sum: '<S49>/I + Kp div Ti e dt'
         *  UnitDelay: '<S49>/z^-1 integral' *)
        temp2 := MAX(((0.002 * rtb_errorSPPV) * 0.1) + z1integral_DSTATE, -1.0);
        rtb_IN0_iq := MIN(temp2, 1.0);
        (* Switch: '<S49>/hold trim?' incorporates:
         *  Constant: '<S49>/+1'
         *  Constant: '<S49>/-1'
         *  Gain: '<S49>/Kp'
         *  Logic: '<S49>/NOT AUTO'
         *  Logic: '<S49>/NOT proven'
         *  Logic: '<S49>/OR hold'
         *  MinMax: '<S49>/MAX trim'
         *  MinMax: '<S49>/MIN integral'
         *  MinMax: '<S49>/MIN trim'
         *  Sum: '<S49>/Kp e + I'
         *  Switch: '<S49>/hold integral?' *)
        AlarmDmaPh_0 := (( NOT rtb_ORset_j0) AND DoseFlowProven) AND rtb_NOTR_ev;
        IF AlarmDmaPh_0 THEN 
            temp3 := MAX((0.6 * rtb_errorSPPV) + rtb_IN0_iq, -1.0);
            Trim := MIN(temp3, 1.0);
        END_IF;
        (* End of Switch: '<S49>/hold trim?' *)
        
        (* Switch: '<S49>/permit?' incorporates:
         *  Constant: '<S49>/0 dose'
         *  Constant: '<S54>/Constant'
         *  Logic: '<S49>/AND dose permit'
         *  Logic: '<S49>/NOT E-stop'
         *  Logic: '<S49>/NOT overdose'
         *  RelationalOperator: '<S54>/Compare' *)
        IF (DoseFlowProven AND ( NOT AlarmOverdose)) AND (EStop = 0.0) THEN 
            (* Switch: '<S49>/AUTO?' incorporates:
             *  Constant: '<S49>/FF 0.9'
             *  Constant: '<S56>/Constant'
             *  RelationalOperator: '<S56>/Compare'
             *  Sum: '<S49>/FF + trim'
             *  Switch: '<S49>/MANUAL?' *)
            IF rtb_NOTR_ev THEN 
                DoseMgL := Trim + 0.9;
            ELSIF QMode = 2.0 THEN 
                (* Switch: '<S49>/MANUAL?' *)
                DoseMgL := ManualDose;
            ELSE 
                (* Switch: '<S49>/MANUAL?' incorporates:
                 *  Constant: '<S49>/0 dose' *)
                DoseMgL := 0.0;
            END_IF;
            (* End of Switch: '<S49>/AUTO?' *)
        ELSE 
            DoseMgL := 0.0;
        END_IF;
        (* End of Switch: '<S49>/permit?' *)
        
        (* MinMax: '<S49>/MIN 3' incorporates:
         *  Constant: '<S49>/0 dose'
         *  Constant: '<S49>/max 3'
         *  MinMax: '<S49>/MAX 0' *)
        temp4 := MAX(DoseMgL, 0.0);
        DoseMgL := MIN(temp4, 3.0);
        (* Switch: '<S49>/hold integral?' *)
        IF AlarmDmaPh_0 THEN 
            (* Update for UnitDelay: '<S49>/z^-1 integral' incorporates:
             *  MinMax: '<S49>/MIN integral' *)
            z1integral_DSTATE := rtb_IN0_iq;
        END_IF;
        (* RelationalOperator: '<S68>/Compare' incorporates:
         *  Constant: '<S68>/Constant' *)
        AlarmPlantTurb := TurbPlant < 0.7;
        (* Product: '<S66>/IN ? : 0' incorporates:
         *  Constant: '<S50>/PT 120 s'
         *  Constant: '<S66>/dt'
         *  DataTypeConversion: '<S66>/BOOL_TO_REAL IN'
         *  MinMax: '<S66>/MIN PT'
         *  Sum: '<S66>/ET + dt'
         *  UnitDelay: '<S66>/z^-1 ET' *)
        rtb_IN0_iq := MIN(z1ET_DSTATE_g + 0.1, 120.0) * BOOL_TO_LREAL(AlarmPlantTurb);
        (* Logic: '<S66>/AND Q' incorporates:
         *  Constant: '<S50>/PT 120 s'
         *  RelationalOperator: '<S66>/ET >= PT' *)
        rtb_NOTR_ev := AlarmPlantTurb AND (rtb_IN0_iq >= 120.0);
        (* RelationalOperator: '<S69>/Compare' incorporates:
         *  Constant: '<S69>/Constant' *)
        AlarmPlantTurb := TurbPlant > 1.0;
        (* Product: '<S67>/IN ? : 0' incorporates:
         *  Constant: '<S50>/PT 60 s'
         *  Constant: '<S67>/dt'
         *  DataTypeConversion: '<S67>/BOOL_TO_REAL IN'
         *  MinMax: '<S67>/MIN PT'
         *  Sum: '<S67>/ET + dt'
         *  UnitDelay: '<S67>/z^-1 ET' *)
        rtb_errorSPPV := MIN(z1ET_DSTATE_j + 0.1, 60.0) * BOOL_TO_LREAL(AlarmPlantTurb);
        (* Logic: '<S50>/AND not cleared' incorporates:
         *  Constant: '<S50>/PT 60 s'
         *  Logic: '<S50>/NOT clear'
         *  Logic: '<S50>/OR set'
         *  Logic: '<S67>/AND Q'
         *  RelationalOperator: '<S67>/ET >= PT'
         *  UnitDelay: '<S50>/z^-1 turbidity alarm' *)
        AlarmPlantTurb := ( NOT rtb_NOTR_ev) AND ((AlarmPlantTurb AND (rtb_errorSPPV >= 60.0)) OR z1turbidityalarm_DSTATE);
        (* Logic: '<S50>/NOT alarm' *)
        QualityOK :=  NOT AlarmPlantTurb;
        (* Update for UnitDelay: '<S58>/z^-1 Q' *)
        z1Q_DSTATE := rtb_ORset_j0;
        (* Update for UnitDelay: '<S59>/z^-1 ET' *)
        z1ET_DSTATE := rtb_IN0;
        (* Update for UnitDelay: '<S65>/z^-1 ET' *)
        z1ET_DSTATE_h := rtb_IN0_hg;
        (* Update for UnitDelay: '<S64>/z^-1 Q' *)
        z1Q_DSTATE_n := AlarmOverdose;
        (* Update for UnitDelay: '<S49>/z^-1 trim' *)
        z1trim_DSTATE := Trim;
        (* Update for UnitDelay: '<S66>/z^-1 ET' *)
        z1ET_DSTATE_g := rtb_IN0_iq;
        (* Update for UnitDelay: '<S67>/z^-1 ET' *)
        z1ET_DSTATE_j := rtb_errorSPPV;
        (* Update for UnitDelay: '<S50>/z^-1 turbidity alarm' *)
        z1turbidityalarm_DSTATE := AlarmPlantTurb;
        (* Logic: '<S51>/NOT analyzer' *)
        rtb_ORset_j0 :=  NOT rtb_ORset_l_idx_0;
        (* Logic: '<S51>/AND Cl < 0.2' incorporates:
         *  Constant: '<S70>/Constant'
         *  RelationalOperator: '<S70>/Compare' *)
        rtb_NOTR_ev := rtb_ORset_j0 AND (ClDma[0] < 0.2);
        (* Logic: '<S51>/AND Cl > 2' incorporates:
         *  Constant: '<S73>/Constant'
         *  RelationalOperator: '<S70>/Compare'
         *  RelationalOperator: '<S73>/Compare' *)
        rtb_ORset_j0 := rtb_ORset_j0 AND (ClDma[0] > 2.0);
        (* Logic: '<S51>/OR pH out' incorporates:
         *  Constant: '<S82>/Constant'
         *  Constant: '<S85>/Constant'
         *  RelationalOperator: '<S82>/Compare'
         *  RelationalOperator: '<S85>/Compare' *)
        AlarmDmaPh_0 := (PhDma[0] < 6.5) OR (PhDma[0] > 8.5);
        (* Product: '<S78>/IN ? : 0' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S78>/dt'
         *  DataTypeConversion: '<S78>/BOOL_TO_REAL IN'
         *  MinMax: '<S78>/MIN PT'
         *  Sum: '<S78>/ET + dt'
         *  UnitDelay: '<S78>/z^-1 ET' *)
        rtb_IN0 := MIN(z1ET_DSTATE_i[0] + 0.1, 300.0) * BOOL_TO_LREAL(rtb_ORset_j0);
        (* Logic: '<S74>/OR set' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S71>/Constant'
         *  Logic: '<S74>/AND hold'
         *  Logic: '<S74>/NOT R'
         *  Logic: '<S78>/AND Q'
         *  RelationalOperator: '<S70>/Compare'
         *  RelationalOperator: '<S71>/Compare'
         *  RelationalOperator: '<S78>/ET >= PT'
         *  UnitDelay: '<S74>/z^-1 Q' *)
        AlarmDmaClHigh_0 := (rtb_ORset_j0 AND (rtb_IN0 >= 300.0)) OR (z1Q_DSTATE_pl[0] AND (ClDma[0] >= 1.9));
        AlarmDmaClHigh[0] := AlarmDmaClHigh_0;
        (* Product: '<S79>/IN ? : 0' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S79>/dt'
         *  DataTypeConversion: '<S79>/BOOL_TO_REAL IN'
         *  MinMax: '<S79>/MIN PT'
         *  Sum: '<S79>/ET + dt'
         *  UnitDelay: '<S79>/z^-1 ET' *)
        rtb_IN0_hg := MIN(z1ET_DSTATE_f[0] + 0.1, 300.0) * BOOL_TO_LREAL(rtb_NOTR_ev);
        (* Logic: '<S75>/OR set' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S72>/Constant'
         *  Logic: '<S75>/AND hold'
         *  Logic: '<S75>/NOT R'
         *  Logic: '<S79>/AND Q'
         *  RelationalOperator: '<S70>/Compare'
         *  RelationalOperator: '<S72>/Compare'
         *  RelationalOperator: '<S79>/ET >= PT'
         *  UnitDelay: '<S75>/z^-1 Q' *)
        rtb_NOTR_ev := (rtb_NOTR_ev AND (rtb_IN0_hg >= 300.0)) OR (z1Q_DSTATE_a[0] AND (ClDma[0] <= 0.25));
        AlarmDmaClLow[0] := rtb_NOTR_ev;
        (* Product: '<S80>/IN ? : 0' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S80>/dt'
         *  DataTypeConversion: '<S80>/BOOL_TO_REAL IN'
         *  MinMax: '<S80>/MIN PT'
         *  Sum: '<S80>/ET + dt'
         *  UnitDelay: '<S80>/z^-1 ET' *)
        rtb_errorSPPV := MIN(z1ET_DSTATE_b[0] + 0.1, 300.0) * BOOL_TO_LREAL(AlarmDmaPh_0);
        (* Logic: '<S76>/OR set' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S83>/Constant'
         *  Constant: '<S84>/Constant'
         *  Logic: '<S51>/AND pH back'
         *  Logic: '<S76>/AND hold'
         *  Logic: '<S76>/NOT R'
         *  Logic: '<S80>/AND Q'
         *  RelationalOperator: '<S80>/ET >= PT'
         *  RelationalOperator: '<S82>/Compare'
         *  RelationalOperator: '<S83>/Compare'
         *  RelationalOperator: '<S84>/Compare'
         *  UnitDelay: '<S76>/z^-1 Q' *)
        AlarmDmaPh_0 := (AlarmDmaPh_0 AND (rtb_errorSPPV >= 300.0)) OR (z1Q_DSTATE_al[0] AND ((PhDma[0] <= 6.6) OR (PhDma[0] >= 8.4)));
        AlarmDmaPh[0] := AlarmDmaPh_0;
        (* RelationalOperator: '<S87>/Compare' incorporates:
         *  Constant: '<S87>/Constant' *)
        rtb_ORset_j0 := TurbDma[0] > 1.0;
        (* Product: '<S81>/IN ? : 0' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S81>/dt'
         *  DataTypeConversion: '<S81>/BOOL_TO_REAL IN'
         *  MinMax: '<S81>/MIN PT'
         *  Sum: '<S81>/ET + dt'
         *  UnitDelay: '<S81>/z^-1 ET' *)
        rtb_IN0_iq := MIN(z1ET_DSTATE_d[0] + 0.1, 300.0) * BOOL_TO_LREAL(rtb_ORset_j0);
        (* Logic: '<S77>/OR set' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S86>/Constant'
         *  Logic: '<S77>/AND hold'
         *  Logic: '<S77>/NOT R'
         *  Logic: '<S81>/AND Q'
         *  RelationalOperator: '<S81>/ET >= PT'
         *  RelationalOperator: '<S86>/Compare'
         *  RelationalOperator: '<S87>/Compare'
         *  UnitDelay: '<S77>/z^-1 Q' *)
        rtb_ORset_j0 := (rtb_ORset_j0 AND (rtb_IN0_iq >= 300.0)) OR (z1Q_DSTATE_b[0] AND (TurbDma[0] >= 0.8));
        AlarmDmaTurb[0] := rtb_ORset_j0;
        (* Update for UnitDelay: '<S57>/z^-1 Q' incorporates:
         *  Logic: '<S51>/NOT analyzer' *)
        z1Q_DSTATE_p[0] := rtb_ORset_l_idx_0;
        (* Update for UnitDelay: '<S74>/z^-1 Q' *)
        z1Q_DSTATE_pl[0] := AlarmDmaClHigh_0;
        (* Update for UnitDelay: '<S78>/z^-1 ET' *)
        z1ET_DSTATE_i[0] := rtb_IN0;
        (* Update for UnitDelay: '<S75>/z^-1 Q' *)
        z1Q_DSTATE_a[0] := rtb_NOTR_ev;
        (* Update for UnitDelay: '<S79>/z^-1 ET' *)
        z1ET_DSTATE_f[0] := rtb_IN0_hg;
        (* Update for UnitDelay: '<S76>/z^-1 Q' *)
        z1Q_DSTATE_al[0] := AlarmDmaPh_0;
        (* Update for UnitDelay: '<S80>/z^-1 ET' *)
        z1ET_DSTATE_b[0] := rtb_errorSPPV;
        (* Update for UnitDelay: '<S77>/z^-1 Q' *)
        z1Q_DSTATE_b[0] := rtb_ORset_j0;
        (* Update for UnitDelay: '<S81>/z^-1 ET' *)
        z1ET_DSTATE_d[0] := rtb_IN0_iq;
        (* Logic: '<S51>/NOT analyzer' *)
        rtb_ORset_j0 :=  NOT rtb_ORset_l_idx_1;
        (* Logic: '<S51>/AND Cl < 0.2' incorporates:
         *  Constant: '<S70>/Constant'
         *  RelationalOperator: '<S70>/Compare' *)
        rtb_NOTR_ev := rtb_ORset_j0 AND (ClDma[1] < 0.2);
        (* Logic: '<S51>/AND Cl > 2' incorporates:
         *  Constant: '<S73>/Constant'
         *  RelationalOperator: '<S70>/Compare'
         *  RelationalOperator: '<S73>/Compare' *)
        rtb_ORset_j0 := rtb_ORset_j0 AND (ClDma[1] > 2.0);
        (* Logic: '<S51>/OR pH out' incorporates:
         *  Constant: '<S82>/Constant'
         *  Constant: '<S85>/Constant'
         *  RelationalOperator: '<S82>/Compare'
         *  RelationalOperator: '<S85>/Compare' *)
        AlarmDmaPh_0 := (PhDma[1] < 6.5) OR (PhDma[1] > 8.5);
        (* Product: '<S78>/IN ? : 0' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S78>/dt'
         *  DataTypeConversion: '<S78>/BOOL_TO_REAL IN'
         *  MinMax: '<S78>/MIN PT'
         *  Sum: '<S78>/ET + dt'
         *  UnitDelay: '<S78>/z^-1 ET' *)
        rtb_IN0 := MIN(z1ET_DSTATE_i[1] + 0.1, 300.0) * BOOL_TO_LREAL(rtb_ORset_j0);
        (* Logic: '<S74>/OR set' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S71>/Constant'
         *  Logic: '<S74>/AND hold'
         *  Logic: '<S74>/NOT R'
         *  Logic: '<S78>/AND Q'
         *  RelationalOperator: '<S70>/Compare'
         *  RelationalOperator: '<S71>/Compare'
         *  RelationalOperator: '<S78>/ET >= PT'
         *  UnitDelay: '<S74>/z^-1 Q' *)
        AlarmDmaClHigh_0 := (rtb_ORset_j0 AND (rtb_IN0 >= 300.0)) OR (z1Q_DSTATE_pl[1] AND (ClDma[1] >= 1.9));
        AlarmDmaClHigh[1] := AlarmDmaClHigh_0;
        (* Product: '<S79>/IN ? : 0' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S79>/dt'
         *  DataTypeConversion: '<S79>/BOOL_TO_REAL IN'
         *  MinMax: '<S79>/MIN PT'
         *  Sum: '<S79>/ET + dt'
         *  UnitDelay: '<S79>/z^-1 ET' *)
        rtb_IN0_hg := MIN(z1ET_DSTATE_f[1] + 0.1, 300.0) * BOOL_TO_LREAL(rtb_NOTR_ev);
        (* Logic: '<S75>/OR set' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S72>/Constant'
         *  Logic: '<S75>/AND hold'
         *  Logic: '<S75>/NOT R'
         *  Logic: '<S79>/AND Q'
         *  RelationalOperator: '<S70>/Compare'
         *  RelationalOperator: '<S72>/Compare'
         *  RelationalOperator: '<S79>/ET >= PT'
         *  UnitDelay: '<S75>/z^-1 Q' *)
        rtb_NOTR_ev := (rtb_NOTR_ev AND (rtb_IN0_hg >= 300.0)) OR (z1Q_DSTATE_a[1] AND (ClDma[1] <= 0.25));
        AlarmDmaClLow[1] := rtb_NOTR_ev;
        (* Product: '<S80>/IN ? : 0' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S80>/dt'
         *  DataTypeConversion: '<S80>/BOOL_TO_REAL IN'
         *  MinMax: '<S80>/MIN PT'
         *  Sum: '<S80>/ET + dt'
         *  UnitDelay: '<S80>/z^-1 ET' *)
        rtb_errorSPPV := MIN(z1ET_DSTATE_b[1] + 0.1, 300.0) * BOOL_TO_LREAL(AlarmDmaPh_0);
        (* Logic: '<S76>/OR set' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S83>/Constant'
         *  Constant: '<S84>/Constant'
         *  Logic: '<S51>/AND pH back'
         *  Logic: '<S76>/AND hold'
         *  Logic: '<S76>/NOT R'
         *  Logic: '<S80>/AND Q'
         *  RelationalOperator: '<S80>/ET >= PT'
         *  RelationalOperator: '<S82>/Compare'
         *  RelationalOperator: '<S83>/Compare'
         *  RelationalOperator: '<S84>/Compare'
         *  UnitDelay: '<S76>/z^-1 Q' *)
        AlarmDmaPh_0 := (AlarmDmaPh_0 AND (rtb_errorSPPV >= 300.0)) OR (z1Q_DSTATE_al[1] AND ((PhDma[1] <= 6.6) OR (PhDma[1] >= 8.4)));
        AlarmDmaPh[1] := AlarmDmaPh_0;
        (* RelationalOperator: '<S87>/Compare' incorporates:
         *  Constant: '<S87>/Constant' *)
        rtb_ORset_j0 := TurbDma[1] > 1.0;
        (* Product: '<S81>/IN ? : 0' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S81>/dt'
         *  DataTypeConversion: '<S81>/BOOL_TO_REAL IN'
         *  MinMax: '<S81>/MIN PT'
         *  Sum: '<S81>/ET + dt'
         *  UnitDelay: '<S81>/z^-1 ET' *)
        rtb_IN0_iq := MIN(z1ET_DSTATE_d[1] + 0.1, 300.0) * BOOL_TO_LREAL(rtb_ORset_j0);
        (* Logic: '<S77>/OR set' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S86>/Constant'
         *  Logic: '<S77>/AND hold'
         *  Logic: '<S77>/NOT R'
         *  Logic: '<S81>/AND Q'
         *  RelationalOperator: '<S81>/ET >= PT'
         *  RelationalOperator: '<S86>/Compare'
         *  RelationalOperator: '<S87>/Compare'
         *  UnitDelay: '<S77>/z^-1 Q' *)
        rtb_ORset_j0 := (rtb_ORset_j0 AND (rtb_IN0_iq >= 300.0)) OR (z1Q_DSTATE_b[1] AND (TurbDma[1] >= 0.8));
        AlarmDmaTurb[1] := rtb_ORset_j0;
        (* Update for UnitDelay: '<S57>/z^-1 Q' incorporates:
         *  Logic: '<S51>/NOT analyzer' *)
        z1Q_DSTATE_p[1] := rtb_ORset_l_idx_1;
        (* Update for UnitDelay: '<S74>/z^-1 Q' *)
        z1Q_DSTATE_pl[1] := AlarmDmaClHigh_0;
        (* Update for UnitDelay: '<S78>/z^-1 ET' *)
        z1ET_DSTATE_i[1] := rtb_IN0;
        (* Update for UnitDelay: '<S75>/z^-1 Q' *)
        z1Q_DSTATE_a[1] := rtb_NOTR_ev;
        (* Update for UnitDelay: '<S79>/z^-1 ET' *)
        z1ET_DSTATE_f[1] := rtb_IN0_hg;
        (* Update for UnitDelay: '<S76>/z^-1 Q' *)
        z1Q_DSTATE_al[1] := AlarmDmaPh_0;
        (* Update for UnitDelay: '<S80>/z^-1 ET' *)
        z1ET_DSTATE_b[1] := rtb_errorSPPV;
        (* Update for UnitDelay: '<S77>/z^-1 Q' *)
        z1Q_DSTATE_b[1] := rtb_ORset_j0;
        (* Update for UnitDelay: '<S81>/z^-1 ET' *)
        z1ET_DSTATE_d[1] := rtb_IN0_iq;
        (* Logic: '<S51>/NOT analyzer' incorporates:
         *  Logic: '<S57>/OR set' *)
        rtb_ORset_j0 :=  NOT rtb_ORset_l_0;
        (* Logic: '<S51>/AND Cl < 0.2' incorporates:
         *  Constant: '<S70>/Constant'
         *  RelationalOperator: '<S70>/Compare' *)
        rtb_NOTR_ev := rtb_ORset_j0 AND (ClDma[2] < 0.2);
        (* Logic: '<S51>/AND Cl > 2' incorporates:
         *  Constant: '<S73>/Constant'
         *  RelationalOperator: '<S70>/Compare'
         *  RelationalOperator: '<S73>/Compare' *)
        rtb_ORset_j0 := rtb_ORset_j0 AND (ClDma[2] > 2.0);
        (* Logic: '<S51>/OR pH out' incorporates:
         *  Constant: '<S82>/Constant'
         *  Constant: '<S85>/Constant'
         *  RelationalOperator: '<S82>/Compare'
         *  RelationalOperator: '<S85>/Compare' *)
        AlarmDmaPh_0 := (PhDma[2] < 6.5) OR (PhDma[2] > 8.5);
        (* Product: '<S78>/IN ? : 0' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S78>/dt'
         *  DataTypeConversion: '<S78>/BOOL_TO_REAL IN'
         *  MinMax: '<S78>/MIN PT'
         *  Sum: '<S78>/ET + dt'
         *  UnitDelay: '<S78>/z^-1 ET' *)
        rtb_IN0 := MIN(z1ET_DSTATE_i[2] + 0.1, 300.0) * BOOL_TO_LREAL(rtb_ORset_j0);
        (* Logic: '<S74>/OR set' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S71>/Constant'
         *  Logic: '<S74>/AND hold'
         *  Logic: '<S74>/NOT R'
         *  Logic: '<S78>/AND Q'
         *  RelationalOperator: '<S70>/Compare'
         *  RelationalOperator: '<S71>/Compare'
         *  RelationalOperator: '<S78>/ET >= PT'
         *  UnitDelay: '<S74>/z^-1 Q' *)
        AlarmDmaClHigh_0 := (rtb_ORset_j0 AND (rtb_IN0 >= 300.0)) OR (z1Q_DSTATE_pl[2] AND (ClDma[2] >= 1.9));
        AlarmDmaClHigh[2] := AlarmDmaClHigh_0;
        (* Product: '<S79>/IN ? : 0' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S79>/dt'
         *  DataTypeConversion: '<S79>/BOOL_TO_REAL IN'
         *  MinMax: '<S79>/MIN PT'
         *  Sum: '<S79>/ET + dt'
         *  UnitDelay: '<S79>/z^-1 ET' *)
        rtb_IN0_hg := MIN(z1ET_DSTATE_f[2] + 0.1, 300.0) * BOOL_TO_LREAL(rtb_NOTR_ev);
        (* Logic: '<S75>/OR set' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S72>/Constant'
         *  Logic: '<S75>/AND hold'
         *  Logic: '<S75>/NOT R'
         *  Logic: '<S79>/AND Q'
         *  RelationalOperator: '<S70>/Compare'
         *  RelationalOperator: '<S72>/Compare'
         *  RelationalOperator: '<S79>/ET >= PT'
         *  UnitDelay: '<S75>/z^-1 Q' *)
        rtb_NOTR_ev := (rtb_NOTR_ev AND (rtb_IN0_hg >= 300.0)) OR (z1Q_DSTATE_a[2] AND (ClDma[2] <= 0.25));
        AlarmDmaClLow[2] := rtb_NOTR_ev;
        (* Product: '<S80>/IN ? : 0' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S80>/dt'
         *  DataTypeConversion: '<S80>/BOOL_TO_REAL IN'
         *  MinMax: '<S80>/MIN PT'
         *  Sum: '<S80>/ET + dt'
         *  UnitDelay: '<S80>/z^-1 ET' *)
        rtb_errorSPPV := MIN(z1ET_DSTATE_b[2] + 0.1, 300.0) * BOOL_TO_LREAL(AlarmDmaPh_0);
        (* Logic: '<S76>/OR set' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S83>/Constant'
         *  Constant: '<S84>/Constant'
         *  Logic: '<S51>/AND pH back'
         *  Logic: '<S76>/AND hold'
         *  Logic: '<S76>/NOT R'
         *  Logic: '<S80>/AND Q'
         *  RelationalOperator: '<S80>/ET >= PT'
         *  RelationalOperator: '<S82>/Compare'
         *  RelationalOperator: '<S83>/Compare'
         *  RelationalOperator: '<S84>/Compare'
         *  UnitDelay: '<S76>/z^-1 Q' *)
        AlarmDmaPh_0 := (AlarmDmaPh_0 AND (rtb_errorSPPV >= 300.0)) OR (z1Q_DSTATE_al[2] AND ((PhDma[2] <= 6.6) OR (PhDma[2] >= 8.4)));
        AlarmDmaPh[2] := AlarmDmaPh_0;
        (* RelationalOperator: '<S87>/Compare' incorporates:
         *  Constant: '<S87>/Constant' *)
        rtb_ORset_j0 := TurbDma[2] > 1.0;
        (* Product: '<S81>/IN ? : 0' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S81>/dt'
         *  DataTypeConversion: '<S81>/BOOL_TO_REAL IN'
         *  MinMax: '<S81>/MIN PT'
         *  Sum: '<S81>/ET + dt'
         *  UnitDelay: '<S81>/z^-1 ET' *)
        rtb_IN0_iq := MIN(z1ET_DSTATE_d[2] + 0.1, 300.0) * BOOL_TO_LREAL(rtb_ORset_j0);
        (* Logic: '<S77>/OR set' incorporates:
         *  Constant: '<S51>/PT 300 s'
         *  Constant: '<S86>/Constant'
         *  Logic: '<S77>/AND hold'
         *  Logic: '<S77>/NOT R'
         *  Logic: '<S81>/AND Q'
         *  RelationalOperator: '<S81>/ET >= PT'
         *  RelationalOperator: '<S86>/Compare'
         *  RelationalOperator: '<S87>/Compare'
         *  UnitDelay: '<S77>/z^-1 Q' *)
        rtb_ORset_j0 := (rtb_ORset_j0 AND (rtb_IN0_iq >= 300.0)) OR (z1Q_DSTATE_b[2] AND (TurbDma[2] >= 0.8));
        AlarmDmaTurb[2] := rtb_ORset_j0;
        (* Update for UnitDelay: '<S57>/z^-1 Q' incorporates:
         *  Logic: '<S57>/OR set' *)
        z1Q_DSTATE_p[2] := rtb_ORset_l_0;
        (* Update for UnitDelay: '<S74>/z^-1 Q' *)
        z1Q_DSTATE_pl[2] := AlarmDmaClHigh_0;
        (* Update for UnitDelay: '<S78>/z^-1 ET' *)
        z1ET_DSTATE_i[2] := rtb_IN0;
        (* Update for UnitDelay: '<S75>/z^-1 Q' *)
        z1Q_DSTATE_a[2] := rtb_NOTR_ev;
        (* Update for UnitDelay: '<S79>/z^-1 ET' *)
        z1ET_DSTATE_f[2] := rtb_IN0_hg;
        (* Update for UnitDelay: '<S76>/z^-1 Q' *)
        z1Q_DSTATE_al[2] := AlarmDmaPh_0;
        (* Update for UnitDelay: '<S80>/z^-1 ET' *)
        z1ET_DSTATE_b[2] := rtb_errorSPPV;
        (* Update for UnitDelay: '<S77>/z^-1 Q' *)
        z1Q_DSTATE_b[2] := rtb_ORset_j0;
        (* Update for UnitDelay: '<S81>/z^-1 ET' *)
        z1ET_DSTATE_d[2] := rtb_IN0_iq;
    17: 
        (* ConstCode for Logic: '<S59>/NOT R' *)
        NOTR := TRUE;
        (* ConstCode for DataTypeConversion: '<S59>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR := 1.0;
        (* ConstCode for Logic: '<S66>/NOT R' *)
        NOTR_p := TRUE;
        (* ConstCode for DataTypeConversion: '<S66>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_b := 1.0;
        (* ConstCode for Logic: '<S67>/NOT R' *)
        NOTR_d := TRUE;
        (* ConstCode for DataTypeConversion: '<S67>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_c := 1.0;
        (* ConstCode for Logic: '<S78>/NOT R' *)
        NOTR_n := TRUE;
        (* ConstCode for DataTypeConversion: '<S78>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_m := 1.0;
        (* ConstCode for Logic: '<S79>/NOT R' *)
        NOTR_c := TRUE;
        (* ConstCode for DataTypeConversion: '<S79>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_j := 1.0;
        (* ConstCode for Logic: '<S80>/NOT R' *)
        NOTR_j := TRUE;
        (* ConstCode for DataTypeConversion: '<S80>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_e := 1.0;
        (* ConstCode for Logic: '<S81>/NOT R' *)
        NOTR_a := TRUE;
        (* ConstCode for DataTypeConversion: '<S81>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_i := 1.0;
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
    z1Q_DSTATE_l: BOOL;
    z1Q_DSTATE_a: BOOL;
    z1Q_DSTATE_np: BOOL;
    z1Q_DSTATE: BOOL;
    z1Q_DSTATE_n: BOOL;
    z1ET_DSTATE: LREAL;
    z1duty_DSTATE: LREAL;
    z1demand_DSTATE: BOOL;
    z1ET_DSTATE_i: LREAL;
    NOTR: BOOL := TRUE;
    NOTR_a: BOOL := TRUE;
    NOTR_i: BOOL := TRUE;
    BOOL_TO_REALnotR: LREAL := 1.0;
    BOOL_TO_REALnotR_m: LREAL := 1.0;
    BOOL_TO_REALnotR_c: LREAL := 1.0;
    z1ET_DSTATE_a: ARRAY [0..1] OF LREAL;
    z1ET_DSTATE_e: ARRAY [0..1] OF LREAL;
    z1Q_DSTATE_g: ARRAY [0..1] OF BOOL;
    z1pump_DSTATE: ARRAY [0..1] OF BOOL;
    z1minoffQ_DSTATE: ARRAY [0..1] OF BOOL;
    z1minrunQ_DSTATE: ARRAY [0..1] OF BOOL;
    z1ET_DSTATE_d: ARRAY [0..1] OF LREAL;
END_VAR
VAR_TEMP
    rtb_ORset_j: BOOL;
    rtb_ORset_av: BOOL;
    rtb_Compare_e3: BOOL;
    rtb_Compare_bb: BOOL;
    rtb_ANDQ_fa: BOOL;
    rtb_ANDhold_kc: BOOL;
    rtb_BOOL_TO_REALnotR: DINT;
    rtb_IN0: LREAL;
    rtb_NOTR_ajg: BOOL;
    rtb_IN0_k: LREAL;
    rtb_IN0_ng_0: LREAL;
    AlarmPumpFault_0: BOOL;
    rtb_ANDhold_a_0: BOOL;
    rtb_NOTpump_idx_0: BOOL;
    rtb_NOTpump_idx_1: BOOL;
    rtb_ANDhold_a_idx_0: BOOL;
    rtb_IN0_ng_idx_0: LREAL;
    AlarmPumpFault_1: BOOL;
END_VAR
CASE ssMethodType OF
    0: 
        (* InitializeConditions for UnitDelay: '<S28>/z^-1 Q' *)
        z1Q_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S30>/z^-1 Q' *)
        z1Q_DSTATE_n := FALSE;
        (* InitializeConditions for UnitDelay: '<S31>/z^-1 Q' *)
        z1Q_DSTATE_l := FALSE;
        (* InitializeConditions for UnitDelay: '<S29>/z^-1 Q' *)
        z1Q_DSTATE_a := FALSE;
        (* InitializeConditions for UnitDelay: '<S38>/z^-1 Q' *)
        z1Q_DSTATE_np := FALSE;
        (* InitializeConditions for UnitDelay: '<S39>/z^-1 ET' *)
        z1ET_DSTATE := 0.0;
        (* InitializeConditions for UnitDelay: '<S40>/z^-1 duty' *)
        z1duty_DSTATE := 1.0;
        (* InitializeConditions for UnitDelay: '<S40>/z^-1 demand' *)
        z1demand_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S45>/z^-1 ET' *)
        z1ET_DSTATE_i := 0.0;
        (* InitializeConditions for UnitDelay: '<S41>/z^-1 Q' *)
        z1Q_DSTATE_g[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S40>/z^-1 pump' *)
        z1pump_DSTATE[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S40>/z^-1 min off Q' *)
        z1minoffQ_DSTATE[0] := TRUE;
        (* InitializeConditions for UnitDelay: '<S40>/z^-1 min run Q' *)
        z1minrunQ_DSTATE[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S42>/z^-1 ET' *)
        z1ET_DSTATE_d[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S43>/z^-1 ET' *)
        z1ET_DSTATE_a[0] := 60.0;
        (* InitializeConditions for UnitDelay: '<S44>/z^-1 ET' *)
        z1ET_DSTATE_e[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S41>/z^-1 Q' *)
        z1Q_DSTATE_g[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S40>/z^-1 pump' *)
        z1pump_DSTATE[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S40>/z^-1 min off Q' *)
        z1minoffQ_DSTATE[1] := TRUE;
        (* InitializeConditions for UnitDelay: '<S40>/z^-1 min run Q' *)
        z1minrunQ_DSTATE[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S42>/z^-1 ET' *)
        z1ET_DSTATE_d[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S43>/z^-1 ET' *)
        z1ET_DSTATE_a[1] := 60.0;
        (* InitializeConditions for UnitDelay: '<S44>/z^-1 ET' *)
        z1ET_DSTATE_e[1] := 0.0;
    3: 
        (* Logic: '<S28>/OR set' incorporates:
         *  Logic: '<S28>/AND hold'
         *  Logic: '<S28>/NOT reset'
         *  RelationalOperator: '<S28>/X < SET'
         *  RelationalOperator: '<S28>/X >= RESET'
         *  UnitDelay: '<S28>/z^-1 Q' *)
        rtb_ORset_j := (TankLevel < AssistStart) OR ((TankLevel < AssistStop) AND z1Q_DSTATE);
        (* Logic: '<S30>/OR set' incorporates:
         *  Logic: '<S30>/AND hold'
         *  Logic: '<S30>/NOT reset'
         *  RelationalOperator: '<S30>/X < SET'
         *  RelationalOperator: '<S30>/X >= RESET'
         *  UnitDelay: '<S30>/z^-1 Q' *)
        rtb_ORset_av := (TankLevel < TankStart) OR ((TankLevel < TankStop) AND z1Q_DSTATE_n);
        (* Logic: '<S31>/OR set' incorporates:
         *  Constant: '<S24>/HH 97 %'
         *  Logic: '<S31>/AND hold'
         *  Logic: '<S31>/NOT reset'
         *  RelationalOperator: '<S31>/X < RESET'
         *  RelationalOperator: '<S31>/X >= SET'
         *  UnitDelay: '<S31>/z^-1 Q' *)
        AlarmTankHH := (TankLevel >= 97.0) OR ((TankLevel >= TankStop) AND z1Q_DSTATE_l);
        (* Logic: '<S24>/NOT mains OK' *)
        AlarmPowerFail := PowerOK = 0.0;
        (* Logic: '<S24>/NOT QualityOK' *)
        QualityHold :=  NOT QualityOK;
        (* Logic: '<S29>/OR set' incorporates:
         *  Constant: '<S35>/Constant'
         *  Constant: '<S36>/Constant'
         *  Logic: '<S29>/AND hold'
         *  Logic: '<S29>/NOT reset'
         *  RelationalOperator: '<S35>/Compare'
         *  RelationalOperator: '<S36>/Compare'
         *  UnitDelay: '<S29>/z^-1 Q' *)
        AlarmResLow := (ResLevel < 15.0) OR ((ResLevel <= 30.0) AND z1Q_DSTATE_a);
        (* RelationalOperator: '<S32>/Compare' incorporates:
         *  Constant: '<S32>/Constant' *)
        rtb_Compare_e3 := SMode = 1.0;
        (* RelationalOperator: '<S33>/Compare' incorporates:
         *  Constant: '<S33>/Constant' *)
        rtb_Compare_bb := SMode = 2.0;
        (* Logic: '<S25>/AND running high P' incorporates:
         *  Constant: '<S37>/Constant'
         *  Logic: '<S25>/ANY running'
         *  RelationalOperator: '<S37>/Compare' *)
        rtb_ANDQ_fa := ((PumpRunning[0] <> 0.0) OR (PumpRunning[1] <> 0.0)) AND (DischargeBar > 5.5);
        (* Logic: '<S38>/AND hold' incorporates:
         *  Logic: '<S38>/NOT R'
         *  UnitDelay: '<S38>/z^-1 Q' *)
        rtb_ANDhold_kc := z1Q_DSTATE_np AND (b_Reset = 0.0);
        (* Product: '<S39>/IN ? : 0' incorporates:
         *  Constant: '<S25>/PT 10 s'
         *  Constant: '<S39>/dt'
         *  DataTypeConversion: '<S39>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S39>/BOOL_TO_REAL not R'
         *  Logic: '<S39>/NOT R'
         *  MinMax: '<S39>/MIN PT'
         *  Product: '<S39>/reset'
         *  Sum: '<S39>/ET + dt'
         *  UnitDelay: '<S39>/z^-1 ET' *)
        rtb_IN0 := MIN((BOOL_TO_LREAL(b_Reset = 0.0) * z1ET_DSTATE) + 0.1, 10.0) * BOOL_TO_LREAL(rtb_ANDQ_fa);
        (* Logic: '<S39>/AND Q' incorporates:
         *  Constant: '<S25>/PT 10 s'
         *  RelationalOperator: '<S39>/ET >= PT' *)
        rtb_ANDQ_fa := rtb_ANDQ_fa AND (rtb_IN0 >= 10.0);
        (* Logic: '<S38>/OR set' *)
        AlarmDeadHead := rtb_ANDQ_fa OR rtb_ANDhold_kc;
        (* Switch: '<S40>/operator duty?' incorporates:
         *  Constant: '<S47>/Constant'
         *  RelationalOperator: '<S47>/Compare'
         *  UnitDelay: '<S40>/z^-1 duty' *)
        IF PumpDutyCmd > 0.0 THEN 
            PumpDuty := PumpDutyCmd;
        ELSE 
            PumpDuty := z1duty_DSTATE;
        END_IF;
        (* End of Switch: '<S40>/operator duty?' *)
        
        (* Logic: '<S41>/NOT R' *)
        rtb_NOTR_ajg := b_Reset = 0.0;
        (* Logic: '<S41>/AND hold' incorporates:
         *  UnitDelay: '<S41>/z^-1 Q' *)
        rtb_ANDhold_a_0 := z1Q_DSTATE_g[0] AND rtb_NOTR_ajg;
        rtb_ANDhold_a_idx_0 := rtb_ANDhold_a_0;
        (* Logic: '<S40>/AND available' incorporates:
         *  Logic: '<S40>/NOT fault' *)
        Pump[0] := (PumpEnabled[0] <> 0.0) AND ( NOT rtb_ANDhold_a_0);
        (* Logic: '<S41>/AND hold' incorporates:
         *  UnitDelay: '<S41>/z^-1 Q' *)
        rtb_ANDhold_a_0 := z1Q_DSTATE_g[1] AND rtb_NOTR_ajg;
        (* Logic: '<S40>/AND available' incorporates:
         *  Logic: '<S40>/NOT fault' *)
        Pump[1] := (PumpEnabled[1] <> 0.0) AND ( NOT rtb_ANDhold_a_0);
        (* Switch: '<S40>/rotate?' incorporates:
         *  Constant: '<S40>/three'
         *  Logic: '<S40>/ALL available'
         *  Logic: '<S40>/AND new cycle, both ok'
         *  Logic: '<S40>/NOT last demand'
         *  Sum: '<S40>/3 - duty'
         *  UnitDelay: '<S40>/z^-1 demand' *)
        IF (rtb_ORset_av AND ( NOT z1demand_DSTATE)) AND (Pump[0] AND Pump[1]) THEN 
            PumpDuty := 3.0 - PumpDuty;
        END_IF;
        (* End of Switch: '<S40>/rotate?' *)
        
        (* RelationalOperator: '<S46>/Compare' incorporates:
         *  Constant: '<S46>/Constant' *)
        rtb_NOTR_ajg := PumpDuty = 1.0;
        (* Logic: '<S40>/AND d1 a1' incorporates:
         *  Logic: '<S40>/NOT d1 b' *)
        rtb_NOTpump_idx_0 :=  NOT rtb_NOTR_ajg;
        (* Logic: '<S40>/XOR lead = 1' incorporates:
         *  Logic: '<S40>/AND d1 a1'
         *  Logic: '<S40>/AND d1 a2'
         *  Logic: '<S40>/AND d2 a1'
         *  Logic: '<S40>/AND d2 a2'
         *  Logic: '<S40>/AND failover'
         *  Logic: '<S40>/NOT d1'
         *  Logic: '<S40>/NOT duty avail'
         *  Logic: '<S40>/OR duty avail'
         *  Logic: '<S40>/OR other avail' *)
        rtb_NOTR_ajg := (((rtb_NOTpump_idx_0 OR ( NOT Pump[0])) AND (rtb_NOTR_ajg OR ( NOT Pump[1]))) AND ((rtb_NOTR_ajg AND Pump[1]) OR (rtb_NOTpump_idx_0 AND Pump[0]))) XOR rtb_NOTR_ajg;
        (* SignalConversion: '<S40>/ConcatBufferAtlead one-hotIn1' *)
        rtb_NOTpump_idx_0 := rtb_NOTR_ajg;
        (* Logic: '<S40>/NOT lead 1' *)
        rtb_NOTpump_idx_1 :=  NOT rtb_NOTR_ajg;
        (* UnitDelay: '<S40>/z^-1 pump' *)
        AlarmPumpFault_0 := z1pump_DSTATE[0];
        AlarmPumpFault_1 := z1pump_DSTATE[1];
        (* Logic: '<S40>/AND assist wanted' incorporates:
         *  Logic: '<S40>/AND lead cmd'
         *  Logic: '<S40>/ANY lead running'
         *  SignalConversion: '<S40>/ConcatBufferAtlead one-hotIn1' *)
        rtb_NOTR_ajg := ((rtb_Compare_e3 AND ((rtb_NOTR_ajg AND AlarmPumpFault_0) OR (rtb_NOTpump_idx_1 AND AlarmPumpFault_1))) AND rtb_ORset_av) AND rtb_ORset_j;
        (* Product: '<S45>/IN ? : 0' incorporates:
         *  Constant: '<S40>/PT stagger'
         *  Constant: '<S45>/dt'
         *  DataTypeConversion: '<S45>/BOOL_TO_REAL IN'
         *  MinMax: '<S45>/MIN PT'
         *  Sum: '<S45>/ET + dt'
         *  UnitDelay: '<S45>/z^-1 ET' *)
        rtb_IN0_k := MIN(z1ET_DSTATE_i + 0.1, 10.0) * BOOL_TO_LREAL(rtb_NOTR_ajg);
        (* Logic: '<S45>/AND Q' incorporates:
         *  Constant: '<S40>/PT stagger'
         *  RelationalOperator: '<S45>/ET >= PT' *)
        rtb_NOTR_ajg := rtb_NOTR_ajg AND (rtb_IN0_k >= 10.0);
        (* Logic: '<S40>/OR request' incorporates:
         *  Logic: '<S40>/AND AUTO req'
         *  Logic: '<S40>/AND MANUAL req'
         *  Logic: '<S40>/AND lag req'
         *  Logic: '<S40>/AND lead req'
         *  Logic: '<S40>/NOT lead'
         *  Logic: '<S40>/OR auto request' *)
        rtb_NOTpump_idx_0 := (rtb_Compare_e3 AND (((rtb_NOTpump_idx_0 AND Pump[0]) AND rtb_ORset_av) OR ((((rtb_NOTpump_idx_1 AND Pump[0]) AND rtb_ORset_av) AND rtb_ORset_j) AND rtb_NOTR_ajg))) OR ((rtb_Compare_bb AND (ManualPump[0] <> 0.0)) AND Pump[0]);
        rtb_NOTpump_idx_1 := (rtb_Compare_e3 AND (((rtb_NOTpump_idx_1 AND Pump[1]) AND rtb_ORset_av) OR ((((( NOT rtb_NOTpump_idx_1) AND Pump[1]) AND rtb_ORset_av) AND rtb_ORset_j) AND rtb_NOTR_ajg))) OR ((rtb_Compare_bb AND (ManualPump[1] <> 0.0)) AND Pump[1]);
        (* Logic: '<S40>/NOT AUTO' *)
        rtb_Compare_bb :=  NOT rtb_Compare_e3;
        (* Logic: '<S40>/NOT inhibit' incorporates:
         *  Constant: '<S27>/Constant'
         *  Constant: '<S34>/Constant'
         *  Logic: '<S26>/OR inhibit'
         *  RelationalOperator: '<S27>/Compare'
         *  RelationalOperator: '<S34>/Compare' *)
        rtb_ANDhold_kc := ((((((EStop = 0.0) AND (SMode <> 0.0)) AND ( NOT AlarmPowerFail)) AND ( NOT AlarmResLow)) AND ( NOT AlarmTankHH)) AND ( NOT rtb_ANDhold_kc)) AND ( NOT QualityHold);
        (* DataTypeConversion: '<S42>/BOOL_TO_REAL not R' incorporates:
         *  Logic: '<S42>/NOT R' *)
        rtb_BOOL_TO_REALnotR := BOOL_TO_DINT(b_Reset = 0.0);
        (* Logic: '<S40>/AND not inhibited' incorporates:
         *  Logic: '<S40>/AND AUTO'
         *  Logic: '<S40>/AND hold min run'
         *  Logic: '<S40>/AND not AUTO'
         *  Logic: '<S40>/AND start after min off'
         *  Logic: '<S40>/NOT min run done'
         *  Logic: '<S40>/OR anti-cycling'
         *  Logic: '<S40>/OR mode'
         *  Logic: '<S40>/OR request'
         *  Logic: '<S40>/OR running or rested'
         *  UnitDelay: '<S40>/z^-1 min off Q'
         *  UnitDelay: '<S40>/z^-1 min run Q'
         *  UnitDelay: '<S40>/z^-1 pump' *)
        rtb_NOTR_ajg := ((rtb_Compare_e3 AND ((rtb_NOTpump_idx_0 AND (AlarmPumpFault_0 OR z1minoffQ_DSTATE[0])) OR ((AlarmPumpFault_0 AND ( NOT z1minrunQ_DSTATE[0])) AND Pump[0]))) OR (rtb_Compare_bb AND rtb_NOTpump_idx_0)) AND rtb_ANDhold_kc;
        Pump[0] := rtb_NOTR_ajg;
        (* Logic: '<S40>/AND RUN no FB' incorporates:
         *  Logic: '<S40>/NOT running' *)
        AlarmPumpFault_0 := rtb_NOTR_ajg AND (PumpRunning[0] = 0.0);
        (* Product: '<S42>/IN ? : 0' incorporates:
         *  Constant: '<S40>/PT feedback'
         *  Constant: '<S42>/dt'
         *  DataTypeConversion: '<S42>/BOOL_TO_REAL IN'
         *  MinMax: '<S42>/MIN PT'
         *  Product: '<S42>/reset'
         *  Sum: '<S42>/ET + dt'
         *  UnitDelay: '<S42>/z^-1 ET' *)
        rtb_IN0_ng_0 := MIN((z1ET_DSTATE_d[0] * DINT_TO_LREAL(rtb_BOOL_TO_REALnotR)) + 0.1, 5.0) * BOOL_TO_LREAL(AlarmPumpFault_0);
        rtb_IN0_ng_idx_0 := rtb_IN0_ng_0;
        (* Logic: '<S42>/AND Q' incorporates:
         *  Constant: '<S40>/PT feedback'
         *  RelationalOperator: '<S42>/ET >= PT' *)
        AlarmPumpFault[0] := AlarmPumpFault_0 AND (rtb_IN0_ng_0 >= 5.0);
        (* Logic: '<S40>/AND not inhibited' incorporates:
         *  Logic: '<S40>/AND AUTO'
         *  Logic: '<S40>/AND hold min run'
         *  Logic: '<S40>/AND not AUTO'
         *  Logic: '<S40>/AND start after min off'
         *  Logic: '<S40>/NOT min run done'
         *  Logic: '<S40>/OR anti-cycling'
         *  Logic: '<S40>/OR mode'
         *  Logic: '<S40>/OR request'
         *  Logic: '<S40>/OR running or rested'
         *  UnitDelay: '<S40>/z^-1 min off Q'
         *  UnitDelay: '<S40>/z^-1 min run Q'
         *  UnitDelay: '<S40>/z^-1 pump' *)
        rtb_NOTR_ajg := ((rtb_Compare_e3 AND ((rtb_NOTpump_idx_1 AND (AlarmPumpFault_1 OR z1minoffQ_DSTATE[1])) OR ((AlarmPumpFault_1 AND ( NOT z1minrunQ_DSTATE[1])) AND Pump[1]))) OR (rtb_Compare_bb AND rtb_NOTpump_idx_1)) AND rtb_ANDhold_kc;
        (* Logic: '<S40>/AND RUN no FB' incorporates:
         *  Logic: '<S40>/NOT running' *)
        AlarmPumpFault_0 := rtb_NOTR_ajg AND (PumpRunning[1] = 0.0);
        (* Product: '<S42>/IN ? : 0' incorporates:
         *  Constant: '<S40>/PT feedback'
         *  Constant: '<S42>/dt'
         *  DataTypeConversion: '<S42>/BOOL_TO_REAL IN'
         *  MinMax: '<S42>/MIN PT'
         *  Product: '<S42>/reset'
         *  Sum: '<S42>/ET + dt'
         *  UnitDelay: '<S42>/z^-1 ET' *)
        rtb_IN0_ng_0 := MIN((z1ET_DSTATE_d[1] * DINT_TO_LREAL(rtb_BOOL_TO_REALnotR)) + 0.1, 5.0) * BOOL_TO_LREAL(AlarmPumpFault_0);
        (* Logic: '<S42>/AND Q' incorporates:
         *  Constant: '<S40>/PT feedback'
         *  RelationalOperator: '<S42>/ET >= PT' *)
        AlarmPumpFault[1] := AlarmPumpFault_0 AND (rtb_IN0_ng_0 >= 5.0);
        (* Logic: '<S40>/NOT trip' *)
        rtb_Compare_e3 :=  NOT rtb_ANDQ_fa;
        (* Update for UnitDelay: '<S28>/z^-1 Q' *)
        z1Q_DSTATE := rtb_ORset_j;
        (* Update for UnitDelay: '<S30>/z^-1 Q' *)
        z1Q_DSTATE_n := rtb_ORset_av;
        (* Update for UnitDelay: '<S31>/z^-1 Q' *)
        z1Q_DSTATE_l := AlarmTankHH;
        (* Update for UnitDelay: '<S29>/z^-1 Q' *)
        z1Q_DSTATE_a := AlarmResLow;
        (* Update for UnitDelay: '<S38>/z^-1 Q' *)
        z1Q_DSTATE_np := AlarmDeadHead;
        (* Update for UnitDelay: '<S39>/z^-1 ET' *)
        z1ET_DSTATE := rtb_IN0;
        (* Update for UnitDelay: '<S40>/z^-1 duty' *)
        z1duty_DSTATE := PumpDuty;
        (* Update for UnitDelay: '<S40>/z^-1 demand' *)
        z1demand_DSTATE := rtb_ORset_av;
        (* Update for UnitDelay: '<S45>/z^-1 ET' *)
        z1ET_DSTATE_i := rtb_IN0_k;
        (* Logic: '<S40>/AND pump out' incorporates:
         *  Logic: '<S40>/NOT FB timeout' *)
        rtb_ORset_j := (Pump[0] AND ( NOT AlarmPumpFault[0])) AND rtb_Compare_e3;
        Pump[0] := rtb_ORset_j;
        (* Logic: '<S40>/NOT pump' *)
        rtb_NOTpump_idx_0 :=  NOT rtb_ORset_j;
        (* Logic: '<S41>/OR set' incorporates:
         *  Logic: '<S40>/AND pump out'
         *  Logic: '<S40>/NOT FB timeout' *)
        AlarmPumpFault_0 := AlarmPumpFault[0] OR rtb_ANDhold_a_idx_0;
        AlarmPumpFault[0] := AlarmPumpFault_0;
        (* Product: '<S43>/IN ? : 0' incorporates:
         *  Constant: '<S40>/PT min off'
         *  Constant: '<S43>/dt'
         *  DataTypeConversion: '<S43>/BOOL_TO_REAL IN'
         *  MinMax: '<S43>/MIN PT'
         *  Sum: '<S43>/ET + dt'
         *  UnitDelay: '<S43>/z^-1 ET' *)
        rtb_IN0 := MIN(z1ET_DSTATE_a[0] + 0.1, 60.0) * BOOL_TO_LREAL(rtb_NOTpump_idx_0);
        (* Product: '<S44>/IN ? : 0' incorporates:
         *  Constant: '<S40>/PT min run'
         *  Constant: '<S44>/dt'
         *  DataTypeConversion: '<S44>/BOOL_TO_REAL IN'
         *  MinMax: '<S44>/MIN PT'
         *  Sum: '<S44>/ET + dt'
         *  UnitDelay: '<S44>/z^-1 ET' *)
        rtb_IN0_k := MIN(z1ET_DSTATE_e[0] + 0.1, 120.0) * BOOL_TO_LREAL(rtb_ORset_j);
        (* Update for UnitDelay: '<S41>/z^-1 Q' *)
        z1Q_DSTATE_g[0] := AlarmPumpFault_0;
        (* Update for UnitDelay: '<S40>/z^-1 pump' *)
        z1pump_DSTATE[0] := rtb_ORset_j;
        (* Update for UnitDelay: '<S40>/z^-1 min off Q' incorporates:
         *  Constant: '<S40>/PT min off'
         *  Logic: '<S43>/AND Q'
         *  RelationalOperator: '<S43>/ET >= PT' *)
        z1minoffQ_DSTATE[0] := rtb_NOTpump_idx_0 AND (rtb_IN0 >= 60.0);
        (* Update for UnitDelay: '<S40>/z^-1 min run Q' incorporates:
         *  Constant: '<S40>/PT min run'
         *  Logic: '<S44>/AND Q'
         *  RelationalOperator: '<S44>/ET >= PT' *)
        z1minrunQ_DSTATE[0] := rtb_ORset_j AND (rtb_IN0_k >= 120.0);
        (* Update for UnitDelay: '<S42>/z^-1 ET' *)
        z1ET_DSTATE_d[0] := rtb_IN0_ng_idx_0;
        (* Update for UnitDelay: '<S43>/z^-1 ET' *)
        z1ET_DSTATE_a[0] := rtb_IN0;
        (* Update for UnitDelay: '<S44>/z^-1 ET' *)
        z1ET_DSTATE_e[0] := rtb_IN0_k;
        (* Logic: '<S40>/AND pump out' incorporates:
         *  Logic: '<S40>/AND not inhibited'
         *  Logic: '<S40>/NOT FB timeout' *)
        rtb_ORset_j := (rtb_NOTR_ajg AND ( NOT AlarmPumpFault[1])) AND rtb_Compare_e3;
        Pump[1] := rtb_ORset_j;
        (* Logic: '<S40>/NOT pump' *)
        rtb_NOTpump_idx_0 :=  NOT rtb_ORset_j;
        (* Logic: '<S41>/OR set' incorporates:
         *  Logic: '<S40>/AND pump out'
         *  Logic: '<S40>/NOT FB timeout'
         *  Logic: '<S41>/AND hold' *)
        AlarmPumpFault_0 := AlarmPumpFault[1] OR rtb_ANDhold_a_0;
        AlarmPumpFault[1] := AlarmPumpFault_0;
        (* Product: '<S43>/IN ? : 0' incorporates:
         *  Constant: '<S40>/PT min off'
         *  Constant: '<S43>/dt'
         *  DataTypeConversion: '<S43>/BOOL_TO_REAL IN'
         *  MinMax: '<S43>/MIN PT'
         *  Sum: '<S43>/ET + dt'
         *  UnitDelay: '<S43>/z^-1 ET' *)
        rtb_IN0 := MIN(z1ET_DSTATE_a[1] + 0.1, 60.0) * BOOL_TO_LREAL(rtb_NOTpump_idx_0);
        (* Product: '<S44>/IN ? : 0' incorporates:
         *  Constant: '<S40>/PT min run'
         *  Constant: '<S44>/dt'
         *  DataTypeConversion: '<S44>/BOOL_TO_REAL IN'
         *  MinMax: '<S44>/MIN PT'
         *  Sum: '<S44>/ET + dt'
         *  UnitDelay: '<S44>/z^-1 ET' *)
        rtb_IN0_k := MIN(z1ET_DSTATE_e[1] + 0.1, 120.0) * BOOL_TO_LREAL(rtb_ORset_j);
        (* Update for UnitDelay: '<S41>/z^-1 Q' *)
        z1Q_DSTATE_g[1] := AlarmPumpFault_0;
        (* Update for UnitDelay: '<S40>/z^-1 pump' *)
        z1pump_DSTATE[1] := rtb_ORset_j;
        (* Update for UnitDelay: '<S40>/z^-1 min off Q' incorporates:
         *  Constant: '<S40>/PT min off'
         *  Logic: '<S43>/AND Q'
         *  RelationalOperator: '<S43>/ET >= PT' *)
        z1minoffQ_DSTATE[1] := rtb_NOTpump_idx_0 AND (rtb_IN0 >= 60.0);
        (* Update for UnitDelay: '<S40>/z^-1 min run Q' incorporates:
         *  Constant: '<S40>/PT min run'
         *  Logic: '<S44>/AND Q'
         *  RelationalOperator: '<S44>/ET >= PT' *)
        z1minrunQ_DSTATE[1] := rtb_ORset_j AND (rtb_IN0_k >= 120.0);
        (* Update for UnitDelay: '<S42>/z^-1 ET' incorporates:
         *  Product: '<S42>/IN ? : 0' *)
        z1ET_DSTATE_d[1] := rtb_IN0_ng_0;
        (* Update for UnitDelay: '<S43>/z^-1 ET' *)
        z1ET_DSTATE_a[1] := rtb_IN0;
        (* Update for UnitDelay: '<S44>/z^-1 ET' *)
        z1ET_DSTATE_e[1] := rtb_IN0_k;
    17: 
        (* ConstCode for Logic: '<S43>/NOT R' *)
        NOTR := TRUE;
        (* ConstCode for DataTypeConversion: '<S43>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR := 1.0;
        (* ConstCode for Logic: '<S44>/NOT R' *)
        NOTR_a := TRUE;
        (* ConstCode for DataTypeConversion: '<S44>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_m := 1.0;
        (* ConstCode for Logic: '<S45>/NOT R' *)
        NOTR_i := TRUE;
        (* ConstCode for DataTypeConversion: '<S45>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_c := 1.0;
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
    z1Q_DSTATE_j: BOOL;
    z1Q_DSTATE_e: BOOL;
    z1Q_DSTATE_h: BOOL;
    z1ET_DSTATE: LREAL;
    z1ET_DSTATE_h: LREAL;
    z1Q_DSTATE_n: BOOL;
    z1Q_DSTATE_m: BOOL;
    z1duty_DSTATE: LREAL;
    z1demand_DSTATE: BOOL;
    z1ET_DSTATE_k: LREAL;
    z1ET_DSTATE_hc: LREAL;
    z1helddose_DSTATE: LREAL;
    z1ET_DSTATE_am: LREAL;
    z1ET_DSTATE_kg: LREAL;
    z1cycleQ_DSTATE: BOOL;
    z1ET_DSTATE_e: LREAL;
    bwFault: BOOL;
    b_bwActive: LREAL;
    etStep: LREAL;
    etAux: LREAL;
    b_bwCount: LREAL;
    z1nextclarifier_DSTATE: LREAL;
    NOTR: BOOL := TRUE;
    NOTR_h: BOOL := TRUE;
    NOTtrip: BOOL := TRUE;
    NOTR_l: BOOL := TRUE;
    NOTR_f: BOOL := TRUE;
    NOTR_n: BOOL := TRUE;
    NOTR_p: BOOL := TRUE;
    NOTR_m: BOOL := TRUE;
    NOTR_np: BOOL := TRUE;
    NOTR_g: BOOL := TRUE;
    NOTR_a: BOOL := TRUE;
    NOTR_au: BOOL := TRUE;
    BOOL_TO_REALnotR: LREAL := 1.0;
    BOOL_TO_REALnotR_d: LREAL := 1.0;
    BOOL_TO_REALnotR_i: LREAL := 1.0;
    BOOL_TO_REALnotR_n: LREAL := 1.0;
    BOOL_TO_REALnotR_dv: LREAL := 1.0;
    BOOL_TO_REALnotR_e: LREAL := 1.0;
    BOOL_TO_REALnotR_k: LREAL := 1.0;
    BOOL_TO_REALnotR_a: LREAL := 1.0;
    BOOL_TO_REALnotR_kt: LREAL := 1.0;
    BOOL_TO_REALnotR_ij: LREAL := 1.0;
    BOOL_TO_REALnotR_h: LREAL := 1.0;
    manualBw: ARRAY [0..3] OF BOOL;
    b_step: ARRAY [0..3] OF LREAL;
    etHl: ARRAY [0..3] OF LREAL;
    etTu: ARRAY [0..3] OF LREAL;
    runTime: ARRAY [0..3] OF LREAL;
    z1Q_DSTATE_c: ARRAY [0..3] OF BOOL;
    z1ET_DSTATE_l: ARRAY [0..3] OF LREAL;
    z1Q_DSTATE_f: ARRAY [0..1] OF BOOL;
    z1pump_DSTATE: ARRAY [0..1] OF BOOL;
    z1minrunQ_DSTATE: ARRAY [0..1] OF BOOL;
    z1ET_DSTATE_a: ARRAY [0..1] OF LREAL;
    z1ET_DSTATE_g: ARRAY [0..1] OF LREAL;
    z1ET_DSTATE_d: ARRAY [0..1] OF LREAL;
    z1blowactive_DSTATE: ARRAY [0..1] OF BOOL;
    z1ET_DSTATE_ec: ARRAY [0..1] OF LREAL;
    z1Q_DSTATE_k: ARRAY [0..1] OF BOOL;
    z1Q_DSTATE_el: ARRAY [0..1] OF BOOL;
    z1ET_DSTATE_j: ARRAY [0..1] OF LREAL;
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
    rtb_IN0_i5: LREAL;
    rtb_SUMinservice: LREAL;
    rtb_Compare_lj: BOOL;
    rtb_ORset_pn: BOOL;
    rtb_ORset_khl: BOOL;
    rtb_NOTmainsOK_m: BOOL;
    rtb_Compare_fk: BOOL;
    rtb_Compare_ed: BOOL;
    rtb_Compare_lh: BOOL;
    rtb_NOTR_pr: BOOL;
    rtb_IN0_c: LREAL;
    rtb_NOTinhibit_l: BOOL;
    rtb_AUTOandanalyzerok: LREAL;
    rtb_IN0_i: LREAL;
    rtb_IN0_o: LREAL;
    rtb_IN0_ey: LREAL;
    rtb_BwReq: ARRAY [0..3] OF BOOL;
    rtb_IN0_iu_0: LREAL;
    rtb_IN0_nh_0: LREAL;
    AlarmIntakeFault_0: BOOL;
    rtb_IN0_bs_0: LREAL;
    AlarmIntakeFault_1: BOOL;
    AlarmSludgeHigh_0: BOOL;
    rtb_BOOL_TO_REALIN_n_0: LREAL;
    rtb_Compare_nh_idx_1: BOOL;
    rtb_ANDleadcmd_e_idx_0: BOOL;
    rtb_BOOL_TO_REALIN_n_idx_0: LREAL;
    rtb_BOOL_TO_REALIN_n_idx_1: LREAL;
    rtb_BOOL_TO_REALIN_n_idx_2: LREAL;
    rtb_IN0_mw_idx_0: LREAL;
    rtb_IN0_nn_idx_0: LREAL;
    rtb_IN0_bs_idx_0: LREAL;
    rtb_IN0_iu_idx_0: LREAL;
    rtb_IN0_nh_idx_0: LREAL;
    rtb_IN0_mw_idx_1: LREAL;
    rtb_BOOL_TO_REALIN_n_1: DINT;
    rtb_BOOL_TO_REALIN_n_2: DINT;
    rtb_Compare_nh_0: BOOL;
    rtb_BOOL_TO_REALIN_n_3: LREAL;
    rtb_NOTinhibit_k_tmp: BOOL;
    rtb_NOTinhibit_k_tmp_0: BOOL;
    temp1: BOOL;
    temp5: LREAL;
END_VAR
CASE ssMethodType OF
    0: 
        (* InitializeConditions for UnitDelay: '<S88>/z^-1 filter step' *)
        z1filterstep_DSTATE[0] := 0.0;
        z1filterstep_DSTATE[1] := 0.0;
        z1filterstep_DSTATE[2] := 0.0;
        z1filterstep_DSTATE[3] := 0.0;
        (* InitializeConditions for UnitDelay: '<S101>/z^-1 Q' *)
        z1Q_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S102>/z^-1 Q' *)
        z1Q_DSTATE_j := FALSE;
        (* InitializeConditions for UnitDelay: '<S103>/z^-1 ET' *)
        z1ET_DSTATE := 0.0;
        (* InitializeConditions for UnitDelay: '<S104>/z^-1 ET' *)
        z1ET_DSTATE_h := 0.0;
        (* InitializeConditions for UnitDelay: '<S94>/z^-1 Q' *)
        z1Q_DSTATE_n := FALSE;
        (* InitializeConditions for UnitDelay: '<S95>/z^-1 Q' *)
        z1Q_DSTATE_m := FALSE;
        (* InitializeConditions for UnitDelay: '<S112>/z^-1 duty' *)
        z1duty_DSTATE := 1.0;
        (* InitializeConditions for UnitDelay: '<S112>/z^-1 demand' *)
        z1demand_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S117>/z^-1 ET' *)
        z1ET_DSTATE_k := 0.0;
        (* InitializeConditions for UnitDelay: '<S123>/z^-1 ET' *)
        z1ET_DSTATE_hc := 0.0;
        (* InitializeConditions for UnitDelay: '<S90>/z^-1 held dose' *)
        z1helddose_DSTATE := 13.0;
        (* InitializeConditions for UnitDelay: '<S120>/z^-1 Q' *)
        z1Q_DSTATE_e := FALSE;
        (* InitializeConditions for UnitDelay: '<S122>/z^-1 ET' *)
        z1ET_DSTATE_am := 0.0;
        (* InitializeConditions for UnitDelay: '<S121>/z^-1 Q' *)
        z1Q_DSTATE_h := FALSE;
        (* InitializeConditions for UnitDelay: '<S124>/z^-1 ET' *)
        z1ET_DSTATE_kg := 0.0;
        (* InitializeConditions for UnitDelay: '<S91>/z^-1 next clarifier' *)
        z1nextclarifier_DSTATE := 1.0;
        (* InitializeConditions for UnitDelay: '<S91>/z^-1 cycle Q' *)
        z1cycleQ_DSTATE := FALSE;
        (* InitializeConditions for UnitDelay: '<S133>/z^-1 ET' *)
        z1ET_DSTATE_e := 0.0;
        (* InitializeConditions for UnitDelay: '<S113>/z^-1 Q' *)
        z1Q_DSTATE_f[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S112>/z^-1 pump' *)
        z1pump_DSTATE[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S112>/z^-1 min off Q' *)
        z1minoffQ_DSTATE[0] := TRUE;
        (* InitializeConditions for UnitDelay: '<S112>/z^-1 min run Q' *)
        z1minrunQ_DSTATE[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S114>/z^-1 ET' *)
        z1ET_DSTATE_a[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S115>/z^-1 ET' *)
        z1ET_DSTATE_g[0] := 120.0;
        (* InitializeConditions for UnitDelay: '<S116>/z^-1 ET' *)
        z1ET_DSTATE_d[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S91>/z^-1 blow active' *)
        z1blowactive_DSTATE[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S132>/z^-1 ET' *)
        z1ET_DSTATE_ec[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S129>/z^-1 Q' *)
        z1Q_DSTATE_k[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S130>/z^-1 Q' *)
        z1Q_DSTATE_el[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S131>/z^-1 ET' *)
        z1ET_DSTATE_j[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S113>/z^-1 Q' *)
        z1Q_DSTATE_f[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S112>/z^-1 pump' *)
        z1pump_DSTATE[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S112>/z^-1 min off Q' *)
        z1minoffQ_DSTATE[1] := TRUE;
        (* InitializeConditions for UnitDelay: '<S112>/z^-1 min run Q' *)
        z1minrunQ_DSTATE[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S114>/z^-1 ET' *)
        z1ET_DSTATE_a[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S115>/z^-1 ET' *)
        z1ET_DSTATE_g[1] := 120.0;
        (* InitializeConditions for UnitDelay: '<S116>/z^-1 ET' *)
        z1ET_DSTATE_d[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S91>/z^-1 blow active' *)
        z1blowactive_DSTATE[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S132>/z^-1 ET' *)
        z1ET_DSTATE_ec[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S129>/z^-1 Q' *)
        z1Q_DSTATE_k[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S130>/z^-1 Q' *)
        z1Q_DSTATE_el[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S131>/z^-1 ET' *)
        z1ET_DSTATE_j[1] := 0.0;
        (* SystemInitialize for MATLAB Function: '<S92>/SFC Backwash sequencer' *)
        (* '<S142>:1:17' step = zeros(1, 4); *)
        (* '<S142>:1:17' bwActive = 0; *)
        b_bwActive := 0.0;
        (* '<S142>:1:17' runTime = zeros(1, 4); *)
        (* '<S142>:1:17' bwCount = 0; *)
        b_bwCount := 0.0;
        (* '<S142>:1:18' manualBw = false(1, 4); *)
        (* '<S142>:1:18' bwFault = false; *)
        bwFault := FALSE;
        (* InitializeConditions for UnitDelay: '<S143>/z^-1 Q' *)
        (* '<S142>:1:19' etHl = zeros(1, 4); *)
        (* '<S142>:1:19' etTu = zeros(1, 4); *)
        z1Q_DSTATE_c[0] := FALSE;
        (* InitializeConditions for UnitDelay: '<S144>/z^-1 ET' *)
        z1ET_DSTATE_l[0] := 0.0;
        (* SystemInitialize for MATLAB Function: '<S92>/SFC Backwash sequencer' *)
        b_step[0] := 0.0;
        runTime[0] := 0.0;
        manualBw[0] := FALSE;
        etHl[0] := 0.0;
        etTu[0] := 0.0;
        (* InitializeConditions for UnitDelay: '<S143>/z^-1 Q' *)
        z1Q_DSTATE_c[1] := FALSE;
        (* InitializeConditions for UnitDelay: '<S144>/z^-1 ET' *)
        z1ET_DSTATE_l[1] := 0.0;
        (* SystemInitialize for MATLAB Function: '<S92>/SFC Backwash sequencer' *)
        b_step[1] := 0.0;
        runTime[1] := 0.0;
        manualBw[1] := FALSE;
        etHl[1] := 0.0;
        etTu[1] := 0.0;
        (* InitializeConditions for UnitDelay: '<S143>/z^-1 Q' *)
        z1Q_DSTATE_c[2] := FALSE;
        (* InitializeConditions for UnitDelay: '<S144>/z^-1 ET' *)
        z1ET_DSTATE_l[2] := 0.0;
        (* SystemInitialize for MATLAB Function: '<S92>/SFC Backwash sequencer' *)
        b_step[2] := 0.0;
        runTime[2] := 0.0;
        manualBw[2] := FALSE;
        etHl[2] := 0.0;
        etTu[2] := 0.0;
        (* InitializeConditions for UnitDelay: '<S143>/z^-1 Q' *)
        z1Q_DSTATE_c[3] := FALSE;
        (* InitializeConditions for UnitDelay: '<S144>/z^-1 ET' *)
        z1ET_DSTATE_l[3] := 0.0;
        (* SystemInitialize for MATLAB Function: '<S92>/SFC Backwash sequencer' *)
        b_step[3] := 0.0;
        runTime[3] := 0.0;
        manualBw[3] := FALSE;
        etHl[3] := 0.0;
        etTu[3] := 0.0;
        (* '<S142>:1:19' etStep = 0; *)
        etStep := 0.0;
        (* '<S142>:1:19' etAux = 0; *)
        etAux := 0.0;
    3: 
        (* Logic: '<S101>/OR set' incorporates:
         *  Constant: '<S100>/Constant'
         *  Constant: '<S99>/Constant'
         *  Logic: '<S101>/AND hold'
         *  Logic: '<S101>/NOT R'
         *  Logic: '<S88>/AND in range'
         *  Logic: '<S88>/NOT in range'
         *  RelationalOperator: '<S100>/Compare'
         *  RelationalOperator: '<S99>/Compare'
         *  UnitDelay: '<S101>/z^-1 Q' *)
        AlarmRawAnalyzer := ((RawTurb < 0.0) OR (RawTurb > 1000.0)) OR (z1Q_DSTATE AND (b_Reset = 0.0));
        (* Logic: '<S88>/NOT analyzer fault' *)
        AlarmBackwashFault :=  NOT AlarmRawAnalyzer;
        (* Logic: '<S88>/AND raw > 100 NTU' incorporates:
         *  Constant: '<S107>/Constant'
         *  RelationalOperator: '<S107>/Compare' *)
        AlarmSettledHigh := AlarmBackwashFault AND (RawTurb > 100.0);
        (* Logic: '<S88>/OR raw < 70 or fault' incorporates:
         *  Constant: '<S106>/Constant'
         *  Logic: '<S88>/NOT raw ok'
         *  RelationalOperator: '<S106>/Compare' *)
        AlarmCoagFault := ( NOT AlarmBackwashFault) OR (RawTurb < 70.0);
        (* Product: '<S103>/IN ? : 0' incorporates:
         *  Constant: '<S103>/dt'
         *  Constant: '<S88>/PT 300 s'
         *  DataTypeConversion: '<S103>/BOOL_TO_REAL IN'
         *  MinMax: '<S103>/MIN PT'
         *  Sum: '<S103>/ET + dt'
         *  UnitDelay: '<S103>/z^-1 ET' *)
        rtb_IN0 := MIN(z1ET_DSTATE + 0.1, 300.0) * BOOL_TO_LREAL(AlarmCoagFault);
        (* Product: '<S104>/IN ? : 0' incorporates:
         *  Constant: '<S104>/dt'
         *  Constant: '<S88>/PT 120 s'
         *  DataTypeConversion: '<S104>/BOOL_TO_REAL IN'
         *  MinMax: '<S104>/MIN PT'
         *  Sum: '<S104>/ET + dt'
         *  UnitDelay: '<S104>/z^-1 ET' *)
        rtb_IN0_i5 := MIN(z1ET_DSTATE_h + 0.1, 120.0) * BOOL_TO_LREAL(AlarmSettledHigh);
        (* Logic: '<S102>/OR set' incorporates:
         *  Constant: '<S88>/PT 120 s'
         *  Constant: '<S88>/PT 300 s'
         *  Logic: '<S102>/AND hold'
         *  Logic: '<S102>/NOT R'
         *  Logic: '<S103>/AND Q'
         *  Logic: '<S104>/AND Q'
         *  RelationalOperator: '<S103>/ET >= PT'
         *  RelationalOperator: '<S104>/ET >= PT'
         *  UnitDelay: '<S102>/z^-1 Q' *)
        AlarmRawHigh := (AlarmSettledHigh AND (rtb_IN0_i5 >= 120.0)) OR (z1Q_DSTATE_j AND (( NOT AlarmCoagFault) OR (rtb_IN0 < 300.0)));
        (* UnitDelay: '<S88>/z^-1 filter step' incorporates:
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN' *)
        rtb_BOOL_TO_REALIN_n_0 := z1filterstep_DSTATE[0];
        (* Sum: '<S88>/SUM in service' incorporates:
         *  Constant: '<S108>/Constant'
         *  Constant: '<S109>/Constant'
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S88>/BOOL_TO_REAL svc'
         *  Logic: '<S88>/AND aborted + reset'
         *  Logic: '<S88>/OR in service'
         *  RelationalOperator: '<S108>/Compare'
         *  RelationalOperator: '<S109>/Compare' *)
        rtb_BOOL_TO_REALIN_n_1 := BOOL_TO_DINT((rtb_BOOL_TO_REALIN_n_0 = 0.0) OR ((rtb_BOOL_TO_REALIN_n_0 = 6.0) AND (b_Reset <> 0.0)));
        (* UnitDelay: '<S88>/z^-1 filter step' incorporates:
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN' *)
        rtb_BOOL_TO_REALIN_n_0 := z1filterstep_DSTATE[1];
        (* Sum: '<S88>/SUM in service' incorporates:
         *  Constant: '<S108>/Constant'
         *  Constant: '<S109>/Constant'
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S88>/BOOL_TO_REAL svc'
         *  Logic: '<S88>/AND aborted + reset'
         *  Logic: '<S88>/OR in service'
         *  RelationalOperator: '<S108>/Compare'
         *  RelationalOperator: '<S109>/Compare' *)
        rtb_BOOL_TO_REALIN_n_2 := BOOL_TO_DINT((rtb_BOOL_TO_REALIN_n_0 = 0.0) OR ((rtb_BOOL_TO_REALIN_n_0 = 6.0) AND (b_Reset <> 0.0)));
        (* UnitDelay: '<S88>/z^-1 filter step' incorporates:
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN' *)
        rtb_BOOL_TO_REALIN_n_0 := z1filterstep_DSTATE[2];
        rtb_BOOL_TO_REALIN_n_3 := z1filterstep_DSTATE[3];
        (* RelationalOperator: '<S93>/Compare' incorporates:
         *  Constant: '<S93>/Constant' *)
        rtb_Compare_lj := EStop <> 0.0;
        (* Logic: '<S94>/OR set' incorporates:
         *  Constant: '<S110>/Constant'
         *  Constant: '<S111>/Constant'
         *  Logic: '<S94>/AND hold'
         *  Logic: '<S94>/NOT reset'
         *  RelationalOperator: '<S110>/Compare'
         *  RelationalOperator: '<S111>/Compare'
         *  UnitDelay: '<S94>/z^-1 Q' *)
        rtb_ORset_pn := (ResLevel < 55.0) OR ((ResLevel < 75.0) AND z1Q_DSTATE_n);
        (* Logic: '<S95>/OR set' incorporates:
         *  Logic: '<S95>/AND hold'
         *  Logic: '<S95>/NOT reset'
         *  RelationalOperator: '<S95>/X < SET'
         *  RelationalOperator: '<S95>/X >= RESET'
         *  UnitDelay: '<S95>/z^-1 Q' *)
        rtb_ORset_khl := (ResLevel < CwStart) OR ((ResLevel < CwStop) AND z1Q_DSTATE_m);
        (* Logic: '<S88>/NOT mains OK' *)
        rtb_NOTmainsOK_m := PowerOK = 0.0;
        (* RelationalOperator: '<S96>/Compare' incorporates:
         *  Constant: '<S96>/Constant' *)
        rtb_Compare_fk := TMode = 1.0;
        (* RelationalOperator: '<S97>/Compare' incorporates:
         *  Constant: '<S97>/Constant' *)
        rtb_Compare_ed := TMode = 2.0;
        (* Switch: '<S112>/operator duty?' incorporates:
         *  Constant: '<S119>/Constant'
         *  RelationalOperator: '<S119>/Compare'
         *  UnitDelay: '<S112>/z^-1 duty' *)
        IF IntakeDutyCmd > 0.0 THEN 
            IntakeDuty := IntakeDutyCmd;
        ELSE 
            IntakeDuty := z1duty_DSTATE;
        END_IF;
        (* End of Switch: '<S112>/operator duty?' *)
        
        (* Logic: '<S113>/NOT R' *)
        rtb_NOTR_pr := b_Reset = 0.0;
        (* Logic: '<S113>/AND hold' incorporates:
         *  UnitDelay: '<S113>/z^-1 Q' *)
        AlarmSludgeHigh_0 := z1Q_DSTATE_f[0] AND rtb_NOTR_pr;
        AlarmSludgeHigh[0] := AlarmSludgeHigh_0;
        (* Logic: '<S112>/AND available' incorporates:
         *  Logic: '<S112>/NOT fault' *)
        BlowDown[0] := (IntakeEnabled[0] <> 0.0) AND ( NOT AlarmSludgeHigh_0);
        (* Logic: '<S113>/AND hold' incorporates:
         *  UnitDelay: '<S113>/z^-1 Q' *)
        AlarmSludgeHigh_0 := z1Q_DSTATE_f[1] AND rtb_NOTR_pr;
        (* Logic: '<S112>/AND available' incorporates:
         *  Logic: '<S112>/NOT fault' *)
        BlowDown[1] := (IntakeEnabled[1] <> 0.0) AND ( NOT AlarmSludgeHigh_0);
        (* Switch: '<S112>/rotate?' incorporates:
         *  Constant: '<S112>/three'
         *  Logic: '<S112>/ALL available'
         *  Logic: '<S112>/AND new cycle, both ok'
         *  Logic: '<S112>/NOT last demand'
         *  Sum: '<S112>/3 - duty'
         *  UnitDelay: '<S112>/z^-1 demand' *)
        IF (rtb_ORset_khl AND ( NOT z1demand_DSTATE)) AND (BlowDown[0] AND BlowDown[1]) THEN 
            IntakeDuty := 3.0 - IntakeDuty;
        END_IF;
        (* End of Switch: '<S112>/rotate?' *)
        
        (* RelationalOperator: '<S118>/Compare' incorporates:
         *  Constant: '<S118>/Constant' *)
        AlarmCoagFault := IntakeDuty = 1.0;
        (* Logic: '<S112>/AND d1 a1' incorporates:
         *  Logic: '<S112>/NOT d1 b' *)
        rtb_Compare_nh_idx_1 :=  NOT AlarmCoagFault;
        (* Logic: '<S112>/XOR lead = 1' incorporates:
         *  Logic: '<S112>/AND d1 a1'
         *  Logic: '<S112>/AND d1 a2'
         *  Logic: '<S112>/AND d2 a1'
         *  Logic: '<S112>/AND d2 a2'
         *  Logic: '<S112>/AND failover'
         *  Logic: '<S112>/NOT d1'
         *  Logic: '<S112>/NOT duty avail'
         *  Logic: '<S112>/OR duty avail'
         *  Logic: '<S112>/OR other avail' *)
        AlarmCoagFault := (((rtb_Compare_nh_idx_1 OR ( NOT BlowDown[0])) AND (AlarmCoagFault OR ( NOT BlowDown[1]))) AND ((AlarmCoagFault AND BlowDown[1]) OR (rtb_Compare_nh_idx_1 AND BlowDown[0]))) XOR AlarmCoagFault;
        (* Logic: '<S112>/NOT lead 1' *)
        rtb_Compare_nh_idx_1 :=  NOT AlarmCoagFault;
        (* UnitDelay: '<S112>/z^-1 pump' *)
        AlarmIntakeFault_1 := z1pump_DSTATE[0];
        AlarmIntakeFault[0] := AlarmIntakeFault_1;
        (* Logic: '<S112>/AND lead cmd' incorporates:
         *  SignalConversion: '<S112>/ConcatBufferAtlead one-hotIn1' *)
        rtb_ANDleadcmd_e_idx_0 := AlarmCoagFault AND AlarmIntakeFault_1;
        (* UnitDelay: '<S112>/z^-1 pump' *)
        AlarmIntakeFault_1 := z1pump_DSTATE[1];
        (* Logic: '<S112>/AND assist wanted' incorporates:
         *  Logic: '<S112>/AND lead cmd'
         *  Logic: '<S112>/ANY lead running' *)
        CoagFlowProven := ((rtb_Compare_fk AND (rtb_ANDleadcmd_e_idx_0 OR (rtb_Compare_nh_idx_1 AND AlarmIntakeFault_1))) AND rtb_ORset_khl) AND rtb_ORset_pn;
        (* Product: '<S117>/IN ? : 0' incorporates:
         *  Constant: '<S112>/PT stagger'
         *  Constant: '<S117>/dt'
         *  DataTypeConversion: '<S117>/BOOL_TO_REAL IN'
         *  MinMax: '<S117>/MIN PT'
         *  Sum: '<S117>/ET + dt'
         *  UnitDelay: '<S117>/z^-1 ET' *)
        rtb_IN0_c := MIN(z1ET_DSTATE_k + 0.1, 15.0) * BOOL_TO_LREAL(CoagFlowProven);
        (* Logic: '<S117>/AND Q' incorporates:
         *  Constant: '<S112>/PT stagger'
         *  RelationalOperator: '<S117>/ET >= PT' *)
        rtb_NOTR_pr := CoagFlowProven AND (rtb_IN0_c >= 15.0);
        (* Logic: '<S112>/OR request' incorporates:
         *  Logic: '<S112>/AND AUTO req'
         *  Logic: '<S112>/AND MANUAL req'
         *  Logic: '<S112>/AND lag req'
         *  Logic: '<S112>/AND lead req'
         *  Logic: '<S112>/NOT lead'
         *  Logic: '<S112>/OR auto request'
         *  SignalConversion: '<S112>/ConcatBufferAtlead one-hotIn1' *)
        rtb_Compare_nh_0 := (rtb_Compare_fk AND (((AlarmCoagFault AND BlowDown[0]) AND rtb_ORset_khl) OR ((((rtb_Compare_nh_idx_1 AND BlowDown[0]) AND rtb_ORset_khl) AND rtb_ORset_pn) AND rtb_NOTR_pr))) OR ((rtb_Compare_ed AND (ManualIntake[0] <> 0.0)) AND BlowDown[0]);
        rtb_ANDleadcmd_e_idx_0 := (rtb_Compare_fk AND (((rtb_Compare_nh_idx_1 AND BlowDown[1]) AND rtb_ORset_khl) OR ((((( NOT rtb_Compare_nh_idx_1) AND BlowDown[1]) AND rtb_ORset_khl) AND rtb_ORset_pn) AND rtb_NOTR_pr))) OR ((rtb_Compare_ed AND (ManualIntake[1] <> 0.0)) AND BlowDown[1]);
        (* Logic: '<S112>/NOT AUTO' *)
        rtb_NOTR_pr :=  NOT rtb_Compare_fk;
        (* Logic: '<S89>/OR inhibit' incorporates:
         *  Constant: '<S98>/Constant'
         *  Logic: '<S90>/NOT E-stop'
         *  Logic: '<S91>/NOT E-stop'
         *  Logic: '<S91>/NOT OFF'
         *  Logic: '<S91>/NOT OFF 2'
         *  Logic: '<S91>/NOT mains fail'
         *  MATLAB Function: '<S92>/SFC Backwash sequencer'
         *  RelationalOperator: '<S98>/Compare' *)
        rtb_Compare_lh :=  NOT rtb_Compare_lj;
        rtb_NOTinhibit_k_tmp := TMode <> 0.0;
        rtb_NOTinhibit_k_tmp_0 :=  NOT rtb_NOTmainsOK_m;
        (* Logic: '<S112>/NOT inhibit' incorporates:
         *  Constant: '<S105>/Constant'
         *  Constant: '<S108>/Constant'
         *  Constant: '<S109>/Constant'
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S88>/BOOL_TO_REAL svc'
         *  Logic: '<S88>/AND aborted + reset'
         *  Logic: '<S88>/OR in service'
         *  Logic: '<S89>/OR inhibit'
         *  RelationalOperator: '<S105>/Compare'
         *  RelationalOperator: '<S108>/Compare'
         *  RelationalOperator: '<S109>/Compare'
         *  Sum: '<S88>/SUM in service' *)
        rtb_NOTinhibit_l := (((rtb_Compare_lh AND rtb_NOTinhibit_k_tmp) AND rtb_NOTinhibit_k_tmp_0) AND ( NOT AlarmRawHigh)) AND ((((BOOL_TO_DINT((rtb_BOOL_TO_REALIN_n_0 = 0.0) OR ((rtb_BOOL_TO_REALIN_n_0 = 6.0) AND (b_Reset <> 0.0))) + rtb_BOOL_TO_REALIN_n_1) + rtb_BOOL_TO_REALIN_n_2) + BOOL_TO_DINT((rtb_BOOL_TO_REALIN_n_3 = 0.0) OR ((rtb_BOOL_TO_REALIN_n_3 = 6.0) AND (b_Reset <> 0.0)))) <> 0);
        (* DataTypeConversion: '<S114>/BOOL_TO_REAL not R' incorporates:
         *  DataTypeConversion: '<S122>/BOOL_TO_REAL not R'
         *  Logic: '<S114>/NOT R' *)
        rtb_BOOL_TO_REALIN_n_0 := BOOL_TO_LREAL(b_Reset = 0.0);
        (* Logic: '<S112>/AND not inhibited' incorporates:
         *  Logic: '<S112>/AND AUTO'
         *  Logic: '<S112>/AND hold min run'
         *  Logic: '<S112>/AND not AUTO'
         *  Logic: '<S112>/AND start after min off'
         *  Logic: '<S112>/NOT min run done'
         *  Logic: '<S112>/OR anti-cycling'
         *  Logic: '<S112>/OR mode'
         *  Logic: '<S112>/OR request'
         *  Logic: '<S112>/OR running or rested'
         *  UnitDelay: '<S112>/z^-1 min off Q'
         *  UnitDelay: '<S112>/z^-1 min run Q' *)
        rtb_Compare_nh_idx_1 := ((rtb_Compare_fk AND ((rtb_Compare_nh_0 AND (AlarmIntakeFault[0] OR z1minoffQ_DSTATE[0])) OR ((AlarmIntakeFault[0] AND ( NOT z1minrunQ_DSTATE[0])) AND BlowDown[0]))) OR (rtb_NOTR_pr AND rtb_Compare_nh_0)) AND rtb_NOTinhibit_l;
        (* Logic: '<S112>/AND RUN no FB' incorporates:
         *  Logic: '<S112>/NOT running' *)
        AlarmIntakeFault_0 := rtb_Compare_nh_idx_1 AND (IntakeRunning[0] = 0.0);
        (* Product: '<S114>/IN ? : 0' incorporates:
         *  Constant: '<S112>/PT feedback'
         *  Constant: '<S114>/dt'
         *  DataTypeConversion: '<S114>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S114>/BOOL_TO_REAL not R'
         *  MinMax: '<S114>/MIN PT'
         *  Product: '<S114>/reset'
         *  Sum: '<S114>/ET + dt'
         *  UnitDelay: '<S114>/z^-1 ET' *)
        rtb_BOOL_TO_REALIN_n_3 := MIN((z1ET_DSTATE_a[0] * rtb_BOOL_TO_REALIN_n_0) + 0.1, 5.0) * BOOL_TO_LREAL(AlarmIntakeFault_0);
        rtb_IN0_nn_idx_0 := rtb_BOOL_TO_REALIN_n_3;
        (* Logic: '<S114>/AND Q' incorporates:
         *  Constant: '<S112>/PT feedback'
         *  RelationalOperator: '<S114>/ET >= PT' *)
        AlarmIntakeFault_0 := AlarmIntakeFault_0 AND (rtb_BOOL_TO_REALIN_n_3 >= 5.0);
        (* Logic: '<S112>/AND pump out' incorporates:
         *  Logic: '<S112>/NOT FB timeout' *)
        rtb_Compare_nh_idx_1 := rtb_Compare_nh_idx_1 AND ( NOT AlarmIntakeFault_0);
        Intake[0] := rtb_Compare_nh_idx_1;
        (* Logic: '<S112>/NOT pump' *)
        rtb_Compare_nh_0 :=  NOT rtb_Compare_nh_idx_1;
        (* Logic: '<S113>/OR set' *)
        AlarmIntakeFault[0] := AlarmIntakeFault_0 OR AlarmSludgeHigh[0];
        (* Product: '<S115>/IN ? : 0' incorporates:
         *  Constant: '<S112>/PT min off'
         *  Constant: '<S115>/dt'
         *  DataTypeConversion: '<S115>/BOOL_TO_REAL IN'
         *  MinMax: '<S115>/MIN PT'
         *  Sum: '<S115>/ET + dt'
         *  UnitDelay: '<S115>/z^-1 ET' *)
        rtb_IN0_bs_0 := MIN(z1ET_DSTATE_g[0] + 0.1, 120.0) * BOOL_TO_LREAL(rtb_Compare_nh_0);
        rtb_IN0_bs_idx_0 := rtb_IN0_bs_0;
        (* Update for UnitDelay: '<S112>/z^-1 min off Q' incorporates:
         *  Constant: '<S112>/PT min off'
         *  Logic: '<S115>/AND Q'
         *  RelationalOperator: '<S115>/ET >= PT' *)
        z1minoffQ_DSTATE[0] := rtb_Compare_nh_0 AND (rtb_IN0_bs_0 >= 120.0);
        (* Product: '<S116>/IN ? : 0' incorporates:
         *  Constant: '<S112>/PT min run'
         *  Constant: '<S116>/dt'
         *  DataTypeConversion: '<S116>/BOOL_TO_REAL IN'
         *  MinMax: '<S116>/MIN PT'
         *  Sum: '<S116>/ET + dt'
         *  UnitDelay: '<S116>/z^-1 ET' *)
        rtb_IN0_mw_idx_0 := MIN(z1ET_DSTATE_d[0] + 0.1, 300.0) * BOOL_TO_LREAL(rtb_Compare_nh_idx_1);
        (* Logic: '<S112>/AND not inhibited' incorporates:
         *  Logic: '<S112>/AND AUTO'
         *  Logic: '<S112>/AND hold min run'
         *  Logic: '<S112>/AND not AUTO'
         *  Logic: '<S112>/AND start after min off'
         *  Logic: '<S112>/NOT min run done'
         *  Logic: '<S112>/OR anti-cycling'
         *  Logic: '<S112>/OR mode'
         *  Logic: '<S112>/OR request'
         *  Logic: '<S112>/OR running or rested'
         *  UnitDelay: '<S112>/z^-1 min off Q'
         *  UnitDelay: '<S112>/z^-1 min run Q'
         *  UnitDelay: '<S112>/z^-1 pump' *)
        rtb_Compare_nh_idx_1 := ((rtb_Compare_fk AND ((rtb_ANDleadcmd_e_idx_0 AND (AlarmIntakeFault_1 OR z1minoffQ_DSTATE[1])) OR ((AlarmIntakeFault_1 AND ( NOT z1minrunQ_DSTATE[1])) AND BlowDown[1]))) OR (rtb_NOTR_pr AND rtb_ANDleadcmd_e_idx_0)) AND rtb_NOTinhibit_l;
        (* Logic: '<S112>/AND RUN no FB' incorporates:
         *  Logic: '<S112>/NOT running' *)
        AlarmIntakeFault_0 := rtb_Compare_nh_idx_1 AND (IntakeRunning[1] = 0.0);
        (* Product: '<S114>/IN ? : 0' incorporates:
         *  Constant: '<S112>/PT feedback'
         *  Constant: '<S114>/dt'
         *  DataTypeConversion: '<S114>/BOOL_TO_REAL IN'
         *  DataTypeConversion: '<S114>/BOOL_TO_REAL not R'
         *  MinMax: '<S114>/MIN PT'
         *  Product: '<S114>/reset'
         *  Sum: '<S114>/ET + dt'
         *  UnitDelay: '<S114>/z^-1 ET' *)
        rtb_BOOL_TO_REALIN_n_3 := MIN((z1ET_DSTATE_a[1] * rtb_BOOL_TO_REALIN_n_0) + 0.1, 5.0) * BOOL_TO_LREAL(AlarmIntakeFault_0);
        (* Logic: '<S114>/AND Q' incorporates:
         *  Constant: '<S112>/PT feedback'
         *  RelationalOperator: '<S114>/ET >= PT' *)
        AlarmIntakeFault_0 := AlarmIntakeFault_0 AND (rtb_BOOL_TO_REALIN_n_3 >= 5.0);
        (* Logic: '<S112>/AND pump out' incorporates:
         *  Logic: '<S112>/NOT FB timeout' *)
        rtb_Compare_nh_idx_1 := rtb_Compare_nh_idx_1 AND ( NOT AlarmIntakeFault_0);
        Intake[1] := rtb_Compare_nh_idx_1;
        (* Logic: '<S112>/NOT pump' *)
        rtb_Compare_nh_0 :=  NOT rtb_Compare_nh_idx_1;
        (* Logic: '<S113>/OR set' incorporates:
         *  Logic: '<S113>/AND hold' *)
        AlarmIntakeFault_1 := AlarmIntakeFault_0 OR AlarmSludgeHigh_0;
        AlarmIntakeFault[1] := AlarmIntakeFault_1;
        (* Product: '<S115>/IN ? : 0' incorporates:
         *  Constant: '<S112>/PT min off'
         *  Constant: '<S115>/dt'
         *  DataTypeConversion: '<S115>/BOOL_TO_REAL IN'
         *  MinMax: '<S115>/MIN PT'
         *  Sum: '<S115>/ET + dt'
         *  UnitDelay: '<S115>/z^-1 ET' *)
        rtb_IN0_bs_0 := MIN(z1ET_DSTATE_g[1] + 0.1, 120.0) * BOOL_TO_LREAL(rtb_Compare_nh_0);
        (* Update for UnitDelay: '<S112>/z^-1 min off Q' incorporates:
         *  Constant: '<S112>/PT min off'
         *  Logic: '<S115>/AND Q'
         *  RelationalOperator: '<S115>/ET >= PT' *)
        z1minoffQ_DSTATE[1] := rtb_Compare_nh_0 AND (rtb_IN0_bs_0 >= 120.0);
        (* Product: '<S116>/IN ? : 0' incorporates:
         *  Constant: '<S112>/PT min run'
         *  Constant: '<S116>/dt'
         *  DataTypeConversion: '<S116>/BOOL_TO_REAL IN'
         *  MinMax: '<S116>/MIN PT'
         *  Sum: '<S116>/ET + dt'
         *  UnitDelay: '<S116>/z^-1 ET' *)
        rtb_IN0_mw_idx_1 := MIN(z1ET_DSTATE_d[1] + 0.1, 300.0) * BOOL_TO_LREAL(rtb_Compare_nh_idx_1);
        (* RelationalOperator: '<S126>/Compare' incorporates:
         *  Constant: '<S126>/Constant' *)
        CoagFlowProven := RawFlow > 10.0;
        (* Product: '<S123>/IN ? : 0' incorporates:
         *  Constant: '<S123>/dt'
         *  Constant: '<S90>/PT 10 s'
         *  DataTypeConversion: '<S123>/BOOL_TO_REAL IN'
         *  MinMax: '<S123>/MIN PT'
         *  Sum: '<S123>/ET + dt'
         *  UnitDelay: '<S123>/z^-1 ET' *)
        rtb_SUMinservice := MIN(z1ET_DSTATE_hc + 0.1, 10.0) * BOOL_TO_LREAL(CoagFlowProven);
        (* Logic: '<S123>/AND Q' incorporates:
         *  Constant: '<S90>/PT 10 s'
         *  RelationalOperator: '<S123>/ET >= PT' *)
        CoagFlowProven := CoagFlowProven AND (rtb_SUMinservice >= 10.0);
        (* Switch: '<S90>/AUTO and analyzer ok?' incorporates:
         *  Constant: '<S90>/A 10 mg per L'
         *  Constant: '<S90>/max 60'
         *  Gain: '<S90>/B 0.5'
         *  Logic: '<S90>/AND auto ok'
         *  MinMax: '<S90>/MIN max dose'
         *  Sum: '<S90>/jar test A + B x NTU'
         *  UnitDelay: '<S90>/z^-1 held dose' *)
        IF rtb_Compare_fk AND AlarmBackwashFault THEN 
            rtb_AUTOandanalyzerok := MIN((0.5 * RawTurb) + 10.0, 60.0);
        ELSE 
            rtb_AUTOandanalyzerok := z1helddose_DSTATE;
        END_IF;
        (* End of Switch: '<S90>/AUTO and analyzer ok?' *)
        
        (* Switch: '<S90>/flow proven, no E-stop?' incorporates:
         *  Constant: '<S90>/0 dose'
         *  Logic: '<S90>/AND dose permit' *)
        IF CoagFlowProven AND rtb_Compare_lh THEN 
            (* Switch: '<S90>/AUTO?' incorporates:
             *  Switch: '<S90>/MANUAL?' *)
            IF rtb_Compare_fk THEN 
                CoagDose := rtb_AUTOandanalyzerok;
            ELSIF rtb_Compare_ed THEN 
                (* Switch: '<S90>/MANUAL?' *)
                CoagDose := ManualCoagDose;
            ELSE 
                (* Switch: '<S90>/MANUAL?' incorporates:
                 *  Constant: '<S90>/0 dose' *)
                CoagDose := 0.0;
            END_IF;
            (* End of Switch: '<S90>/AUTO?' *)
        ELSE 
            CoagDose := 0.0;
        END_IF;
        (* End of Switch: '<S90>/flow proven, no E-stop?' *)
        
        (* MinMax: '<S90>/MIN 60' incorporates:
         *  Constant: '<S90>/0 dose'
         *  Constant: '<S90>/max 60'
         *  MinMax: '<S90>/MAX 0' *)
        temp5 := MAX(CoagDose, 0.0);
        CoagDose := MIN(temp5, 60.0);
        (* Logic: '<S90>/AND dosing no FB' incorporates:
         *  Constant: '<S125>/Constant'
         *  Logic: '<S90>/NOT running'
         *  MinMax: '<S90>/MIN 60'
         *  RelationalOperator: '<S125>/Compare' *)
        AlarmCoagFault := (CoagDose > 0.0) AND (CoagRunning = 0.0);
        (* Product: '<S122>/IN ? : 0' incorporates:
         *  Constant: '<S122>/dt'
         *  Constant: '<S90>/PT 10 s'
         *  DataTypeConversion: '<S122>/BOOL_TO_REAL IN'
         *  MinMax: '<S122>/MIN PT'
         *  Product: '<S122>/reset'
         *  Sum: '<S122>/ET + dt'
         *  UnitDelay: '<S122>/z^-1 ET' *)
        rtb_IN0_i := MIN((rtb_BOOL_TO_REALIN_n_0 * z1ET_DSTATE_am) + 0.1, 10.0) * BOOL_TO_LREAL(AlarmCoagFault);
        (* Logic: '<S120>/OR set' incorporates:
         *  Constant: '<S90>/PT 10 s'
         *  Logic: '<S120>/AND hold'
         *  Logic: '<S120>/NOT R'
         *  Logic: '<S122>/AND Q'
         *  RelationalOperator: '<S122>/ET >= PT'
         *  UnitDelay: '<S120>/z^-1 Q' *)
        AlarmCoagFault := (AlarmCoagFault AND (rtb_IN0_i >= 10.0)) OR (z1Q_DSTATE_e AND (b_Reset = 0.0));
        (* RelationalOperator: '<S128>/Compare' incorporates:
         *  Constant: '<S128>/Constant' *)
        AlarmSettledHigh := SettledTurb > 3.0;
        (* Product: '<S124>/IN ? : 0' incorporates:
         *  Constant: '<S124>/dt'
         *  Constant: '<S90>/PT 300 s'
         *  DataTypeConversion: '<S124>/BOOL_TO_REAL IN'
         *  MinMax: '<S124>/MIN PT'
         *  Sum: '<S124>/ET + dt'
         *  UnitDelay: '<S124>/z^-1 ET' *)
        rtb_IN0_o := MIN(z1ET_DSTATE_kg + 0.1, 300.0) * BOOL_TO_LREAL(AlarmSettledHigh);
        (* Logic: '<S121>/OR set' incorporates:
         *  Constant: '<S127>/Constant'
         *  Constant: '<S90>/PT 300 s'
         *  Logic: '<S121>/AND hold'
         *  Logic: '<S121>/NOT R'
         *  Logic: '<S124>/AND Q'
         *  RelationalOperator: '<S124>/ET >= PT'
         *  RelationalOperator: '<S127>/Compare'
         *  UnitDelay: '<S121>/z^-1 Q' *)
        AlarmSettledHigh := (AlarmSettledHigh AND (rtb_IN0_o >= 300.0)) OR (z1Q_DSTATE_h AND (SettledTurb >= 2.0999999999999996));
        (* Logic: '<S91>/NOT Q (free running)' incorporates:
         *  UnitDelay: '<S91>/z^-1 cycle Q' *)
        AlarmBackwashFault :=  NOT z1cycleQ_DSTATE;
        (* Product: '<S133>/IN ? : 0' incorporates:
         *  Constant: '<S133>/dt'
         *  Constant: '<S91>/PT 900 s'
         *  DataTypeConversion: '<S133>/BOOL_TO_REAL IN'
         *  MinMax: '<S133>/MIN PT'
         *  Sum: '<S133>/ET + dt'
         *  UnitDelay: '<S133>/z^-1 ET' *)
        rtb_IN0_ey := MIN(z1ET_DSTATE_e + 0.1, 900.0) * BOOL_TO_LREAL(AlarmBackwashFault);
        (* Logic: '<S133>/AND Q' incorporates:
         *  Constant: '<S91>/PT 900 s'
         *  RelationalOperator: '<S133>/ET >= PT' *)
        rtb_Compare_ed := AlarmBackwashFault AND (rtb_IN0_ey >= 900.0);
        (* Logic: '<S91>/AND pulse not OFF' *)
        AlarmBackwashFault := rtb_Compare_ed AND rtb_NOTinhibit_k_tmp;
        (* RelationalOperator: '<S137>/Compare' incorporates:
         *  Constant: '<S137>/Constant'
         *  UnitDelay: '<S91>/z^-1 next clarifier' *)
        BwBlocked := z1nextclarifier_DSTATE = 1.0;
        (* UnitDelay: '<S91>/z^-1 blow active' *)
        rtb_Compare_nh_0 := z1blowactive_DSTATE[0];
        (* Switch: '<S91>/start blow-down?' incorporates:
         *  Constant: '<S136>/Constant'
         *  Logic: '<S91>/AND set mask'
         *  RelationalOperator: '<S136>/Compare'
         *  SignalConversion: '<S91>/ConcatBufferAtone-hot nextIn1' *)
        IF AlarmBackwashFault AND BwBlocked THEN 
            rtb_Compare_nh_0 := SludgeLevel[0] >= 20.0;
        END_IF;
        (* Product: '<S132>/IN ? : 0' incorporates:
         *  Constant: '<S132>/dt'
         *  Constant: '<S91>/PT 60 s'
         *  DataTypeConversion: '<S132>/BOOL_TO_REAL IN'
         *  MinMax: '<S132>/MIN PT'
         *  Sum: '<S132>/ET + dt'
         *  UnitDelay: '<S132>/z^-1 ET' *)
        rtb_IN0_iu_0 := MIN(z1ET_DSTATE_ec[0] + 0.1, 60.0) * BOOL_TO_LREAL(rtb_Compare_nh_0);
        rtb_IN0_iu_idx_0 := rtb_IN0_iu_0;
        (* Logic: '<S91>/AND not done' incorporates:
         *  Constant: '<S91>/PT 60 s'
         *  Logic: '<S132>/AND Q'
         *  Logic: '<S91>/NOT done'
         *  RelationalOperator: '<S132>/ET >= PT' *)
        AlarmSludgeHigh_0 := rtb_Compare_nh_0 AND (( NOT rtb_Compare_nh_0) OR (rtb_IN0_iu_0 < 60.0));
        rtb_ANDleadcmd_e_idx_0 := AlarmSludgeHigh_0;
        (* Logic: '<S129>/OR set' incorporates:
         *  Constant: '<S138>/Constant'
         *  Constant: '<S139>/Constant'
         *  Logic: '<S129>/AND hold'
         *  Logic: '<S129>/NOT reset'
         *  RelationalOperator: '<S136>/Compare'
         *  RelationalOperator: '<S138>/Compare'
         *  RelationalOperator: '<S139>/Compare'
         *  UnitDelay: '<S129>/z^-1 Q' *)
        AlarmIntakeFault_0 := (SludgeLevel[0] > 70.0) OR ((SludgeLevel[0] >= 50.0) AND z1Q_DSTATE_k[0]);
        rtb_NOTinhibit_l := AlarmIntakeFault_0;
        (* Logic: '<S91>/AND blow-down valves' incorporates:
         *  Logic: '<S91>/OR timed or extra' *)
        BlowDown[0] := (((AlarmSludgeHigh_0 OR AlarmIntakeFault_0) AND rtb_Compare_lh) AND rtb_NOTinhibit_k_tmp_0) AND rtb_NOTinhibit_k_tmp;
        (* RelationalOperator: '<S135>/Compare' incorporates:
         *  Constant: '<S135>/Constant'
         *  RelationalOperator: '<S136>/Compare' *)
        rtb_Compare_nh_0 := SludgeLevel[0] > 85.0;
        (* Product: '<S131>/IN ? : 0' incorporates:
         *  Constant: '<S131>/dt'
         *  Constant: '<S91>/PT 60 s'
         *  DataTypeConversion: '<S131>/BOOL_TO_REAL IN'
         *  MinMax: '<S131>/MIN PT'
         *  Sum: '<S131>/ET + dt'
         *  UnitDelay: '<S131>/z^-1 ET' *)
        rtb_IN0_nh_0 := MIN(z1ET_DSTATE_j[0] + 0.1, 60.0) * BOOL_TO_LREAL(rtb_Compare_nh_0);
        rtb_IN0_nh_idx_0 := rtb_IN0_nh_0;
        (* Logic: '<S130>/OR set' incorporates:
         *  Constant: '<S134>/Constant'
         *  Constant: '<S91>/PT 60 s'
         *  Logic: '<S130>/AND hold'
         *  Logic: '<S130>/NOT R'
         *  Logic: '<S131>/AND Q'
         *  RelationalOperator: '<S131>/ET >= PT'
         *  RelationalOperator: '<S134>/Compare'
         *  RelationalOperator: '<S136>/Compare'
         *  UnitDelay: '<S130>/z^-1 Q' *)
        AlarmSludgeHigh[0] := (rtb_Compare_nh_0 AND (rtb_IN0_nh_0 >= 60.0)) OR (z1Q_DSTATE_el[0] AND (SludgeLevel[0] >= 70.0));
        (* UnitDelay: '<S91>/z^-1 blow active' *)
        rtb_Compare_nh_0 := z1blowactive_DSTATE[1];
        (* Switch: '<S91>/start blow-down?' incorporates:
         *  Constant: '<S136>/Constant'
         *  Logic: '<S91>/AND set mask'
         *  Logic: '<S91>/NOT CL-1'
         *  RelationalOperator: '<S136>/Compare' *)
        IF AlarmBackwashFault AND ( NOT BwBlocked) THEN 
            rtb_Compare_nh_0 := SludgeLevel[1] >= 20.0;
        END_IF;
        (* Product: '<S132>/IN ? : 0' incorporates:
         *  Constant: '<S132>/dt'
         *  Constant: '<S91>/PT 60 s'
         *  DataTypeConversion: '<S132>/BOOL_TO_REAL IN'
         *  MinMax: '<S132>/MIN PT'
         *  Sum: '<S132>/ET + dt'
         *  UnitDelay: '<S132>/z^-1 ET' *)
        rtb_IN0_iu_0 := MIN(z1ET_DSTATE_ec[1] + 0.1, 60.0) * BOOL_TO_LREAL(rtb_Compare_nh_0);
        (* Logic: '<S91>/AND not done' incorporates:
         *  Constant: '<S91>/PT 60 s'
         *  Logic: '<S132>/AND Q'
         *  Logic: '<S91>/NOT done'
         *  RelationalOperator: '<S132>/ET >= PT' *)
        AlarmSludgeHigh_0 := rtb_Compare_nh_0 AND (( NOT rtb_Compare_nh_0) OR (rtb_IN0_iu_0 < 60.0));
        (* Logic: '<S129>/OR set' incorporates:
         *  Constant: '<S138>/Constant'
         *  Constant: '<S139>/Constant'
         *  Logic: '<S129>/AND hold'
         *  Logic: '<S129>/NOT reset'
         *  RelationalOperator: '<S136>/Compare'
         *  RelationalOperator: '<S138>/Compare'
         *  RelationalOperator: '<S139>/Compare'
         *  UnitDelay: '<S129>/z^-1 Q' *)
        AlarmIntakeFault_0 := (SludgeLevel[1] > 70.0) OR ((SludgeLevel[1] >= 50.0) AND z1Q_DSTATE_k[1]);
        (* Logic: '<S91>/AND blow-down valves' incorporates:
         *  Logic: '<S91>/OR timed or extra' *)
        BlowDown[1] := (((AlarmSludgeHigh_0 OR AlarmIntakeFault_0) AND rtb_Compare_lh) AND rtb_NOTinhibit_k_tmp_0) AND rtb_NOTinhibit_k_tmp;
        (* RelationalOperator: '<S135>/Compare' incorporates:
         *  Constant: '<S135>/Constant'
         *  RelationalOperator: '<S136>/Compare' *)
        rtb_Compare_nh_0 := SludgeLevel[1] > 85.0;
        (* Product: '<S131>/IN ? : 0' incorporates:
         *  Constant: '<S131>/dt'
         *  Constant: '<S91>/PT 60 s'
         *  DataTypeConversion: '<S131>/BOOL_TO_REAL IN'
         *  MinMax: '<S131>/MIN PT'
         *  Sum: '<S131>/ET + dt'
         *  UnitDelay: '<S131>/z^-1 ET' *)
        rtb_IN0_nh_0 := MIN(z1ET_DSTATE_j[1] + 0.1, 60.0) * BOOL_TO_LREAL(rtb_Compare_nh_0);
        (* Logic: '<S130>/OR set' incorporates:
         *  Constant: '<S134>/Constant'
         *  Constant: '<S91>/PT 60 s'
         *  Logic: '<S130>/AND hold'
         *  Logic: '<S130>/NOT R'
         *  Logic: '<S131>/AND Q'
         *  RelationalOperator: '<S131>/ET >= PT'
         *  RelationalOperator: '<S134>/Compare'
         *  RelationalOperator: '<S136>/Compare'
         *  UnitDelay: '<S130>/z^-1 Q' *)
        AlarmSludgeHigh[1] := (rtb_Compare_nh_0 AND (rtb_IN0_nh_0 >= 60.0)) OR (z1Q_DSTATE_el[1] AND (SludgeLevel[1] >= 70.0));
        (* Switch: '<S91>/alternate' *)
        IF AlarmBackwashFault THEN 
            (* Update for UnitDelay: '<S91>/z^-1 next clarifier' incorporates:
             *  Constant: '<S91>/three'
             *  Sum: '<S91>/3 - next' *)
            z1nextclarifier_DSTATE := 3.0 - z1nextclarifier_DSTATE;
        END_IF;
        (* End of Switch: '<S91>/alternate' *)
        
        (* RelationalOperator: '<S141>/Compare' incorporates:
         *  Constant: '<S141>/Constant' *)
        AlarmFilterHL[0] := FilterHL[0] > 2.5;
        AlarmFilterHL[1] := FilterHL[1] > 2.5;
        AlarmFilterHL[2] := FilterHL[2] > 2.5;
        AlarmFilterHL[3] := FilterHL[3] > 2.5;
        (* MATLAB Function: '<S92>/SFC Backwash sequencer' incorporates:
         *  Constant: '<S92>/Ts' *)
        (* MF_FILTER_SEQUENCER - Treatment works, sections 5-8 (TreatmentPlantController.m): *)
        (* filter enable / disable, backwash requests (head loss, filtrate turbidity, *)
        (* run time, operator), start of one backwash (permissives, dirtiest first) and *)
        (* the 4-step sequence DRAIN -> AIR SCOUR -> WATER WASH -> RINSE, with blower / *)
        (* wash-pump feedback supervision and abort. *)
        (* Body of the 'SFC Backwash sequencer' MATLAB Function block in WaterPLC.slx *)
        (* (PLC Coder turns it into a FUNCTION_BLOCK). Filter step: *)
        (* 0 SERVICE 1 DRAIN 2 AIR SCOUR 3 WATER WASH 4 RINSE 5 DISABLED 6 ABORTED *)
        (* MATLAB Function 'PLC_Main/FB_Treatment/S5 Filters/SFC Backwash sequencer': '<S142>:1' *)
        (* '<S142>:1:12' HL_BW = 2.0; *)
        (* '<S142>:1:12' HL_DELAY = 60; *)
        (* '<S142>:1:12' TURB_BW = 0.3; *)
        (* '<S142>:1:12' TURB_DELAY = 120; *)
        (* '<S142>:1:12' RUN_MAX = 86400; *)
        (* '<S142>:1:13' STEP_TIME = [120 180 300 300]; *)
        (* '<S142>:1:13' CW_MIN = 35; *)
        (* '<S142>:1:13' MIN_IN_SERVICE = 2; *)
        (* '<S142>:1:13' AUX_FB = 10; *)
        (* '<S142>:1:16' if isempty(step) *)
        (* ---- commands from the HMI (applied before the scan) ------------------------- *)
        (* '<S142>:1:23' if Reset *)
        IF b_Reset <> 0.0 THEN 
            (* '<S142>:1:24' bwFault = false; *)
            bwFault := FALSE;
            (* '<S142>:1:25' for i = 1:4 *)
            (* '<S142>:1:26' if step(i) == 6 *)
            IF b_step[0] = 6.0 THEN 
                (* '<S142>:1:26' , *)
                (* '<S142>:1:26' step(i) = 0; *)
                b_step[0] := 0.0;
            END_IF;
            (* aborted filters back in service *)
            (* '<S142>:1:26' if step(i) == 6 *)
            IF b_step[1] = 6.0 THEN 
                (* '<S142>:1:26' , *)
                (* '<S142>:1:26' step(i) = 0; *)
                b_step[1] := 0.0;
            END_IF;
            (* aborted filters back in service *)
            (* '<S142>:1:26' if step(i) == 6 *)
            IF b_step[2] = 6.0 THEN 
                (* '<S142>:1:26' , *)
                (* '<S142>:1:26' step(i) = 0; *)
                b_step[2] := 0.0;
            END_IF;
            (* aborted filters back in service *)
            (* '<S142>:1:26' if step(i) == 6 *)
            IF b_step[3] = 6.0 THEN 
                (* '<S142>:1:26' , *)
                (* '<S142>:1:26' step(i) = 0; *)
                b_step[3] := 0.0;
            END_IF;
            (* aborted filters back in service *)
        END_IF;
        (* '<S142>:1:29' for i = 1:4 *)
        (* ---- 5. filter enable and backwash requests ----------------------------------- *)
        (* '<S142>:1:34' for i = 1:4 *)
        (* '<S142>:1:41' svc = false(1, 4); *)
        (* '<S142>:1:41' nSvc = 0; *)
        nSvc := -1;
        (* '<S142>:1:42' for i = 1:4 *)
        (* '<S142>:1:46' BwReq = false(1, 4); *)
        (* '<S142>:1:47' for i = 1:4 *)
        FOR b_i := 0 TO 3 DO 
            (* '<S142>:1:30' if BwCmd(i) *)
            IF BwCmd[b_i] <> 0.0 THEN 
                (* '<S142>:1:30' , *)
                (* '<S142>:1:30' manualBw(i) = true; *)
                manualBw[b_i] := TRUE;
            END_IF;
            (* startBackwash (accepted only in service) *)
            (* '<S142>:1:35' if ~FilterEnabled(i) && step(i) == 0 *)
            rtb_BOOL_TO_REALIN_n_0 := FilterEnabled[b_i];
            temp1 := FALSE;
            IF rtb_BOOL_TO_REALIN_n_0 = 0.0 THEN 
                IF b_step[b_i] = 0.0 THEN 
                    (* '<S142>:1:36' step(i) = 5; *)
                    b_step[b_i] := 5.0;
                    (* '<S142>:1:36' manualBw(i) = false; *)
                    manualBw[b_i] := FALSE;
                ELSE 
                    temp1 := TRUE;
                END_IF;
            ELSE 
                temp1 := TRUE;
            END_IF;
            IF temp1 THEN 
                IF rtb_BOOL_TO_REALIN_n_0 <> 0.0 THEN 
                    IF b_step[b_i] = 5.0 THEN 
                        (* '<S142>:1:37' elseif FilterEnabled(i) && step(i) == 5 *)
                        (* '<S142>:1:38' step(i) = 0; *)
                        b_step[b_i] := 0.0;
                    END_IF;
                END_IF;
            END_IF;
            (* '<S142>:1:43' svc(i) = step(i) == 0; *)
            rtb_Compare_nh_0 := b_step[b_i] = 0.0;
            (* '<S142>:1:44' if svc(i) *)
            IF rtb_Compare_nh_0 THEN 
                (* '<S142>:1:44' , *)
                (* '<S142>:1:44' nSvc = nSvc + 1; *)
                nSvc := nSvc + 1;
                (* '<S142>:1:48' , *)
                (* '<S142>:1:48' runTime(i) = runTime(i) + Ts; *)
                runTime[b_i] := runTime[b_i] + 0.1;
                IF FilterHL[b_i] > 2.0 THEN 
                    rtb_NOTR_pr := TRUE;
                ELSE 
                    rtb_NOTR_pr := FALSE;
                END_IF;
            ELSE 
                rtb_NOTR_pr := FALSE;
            END_IF;
            (* '<S142>:1:48' if svc(i) *)
            (* '<S142>:1:49' [etHl(i), hlQ] = ton(etHl(i), svc(i) && HL(i) > HL_BW, HL_DELAY, Ts); *)
            (* IEC TON (Ton.m) *)
            (* '<S142>:1:113' if in *)
            IF rtb_NOTR_pr THEN 
                (* '<S142>:1:113' , *)
                (* '<S142>:1:113' et = min(et + dt, pt); *)
                rtb_BOOL_TO_REALIN_n_0 := MIN(etHl[b_i] + 0.1, 60.0);
            ELSE 
                (* '<S142>:1:113' else *)
                (* '<S142>:1:113' , *)
                (* '<S142>:1:113' et = 0; *)
                rtb_BOOL_TO_REALIN_n_0 := 0.0;
            END_IF;
            (* '<S142>:1:114' q = in && et >= pt; *)
            IF rtb_NOTR_pr AND (rtb_BOOL_TO_REALIN_n_0 >= 60.0) THEN 
                hlQ := TRUE;
            ELSE 
                hlQ := FALSE;
            END_IF;
            etHl[b_i] := rtb_BOOL_TO_REALIN_n_0;
            (* '<S142>:1:50' [etTu(i), tuQ] = ton(etTu(i), svc(i) && Turb(i) > TURB_BW, TURB_DELAY, Ts); *)
            IF rtb_Compare_nh_0 THEN 
                IF FilterTurb[b_i] > 0.3 THEN 
                    rtb_NOTR_pr := TRUE;
                ELSE 
                    rtb_NOTR_pr := FALSE;
                END_IF;
            ELSE 
                rtb_NOTR_pr := FALSE;
            END_IF;
            (* IEC TON (Ton.m) *)
            (* '<S142>:1:113' if in *)
            IF rtb_NOTR_pr THEN 
                (* '<S142>:1:113' , *)
                (* '<S142>:1:113' et = min(et + dt, pt); *)
                rtb_BOOL_TO_REALIN_n_0 := MIN(etTu[b_i] + 0.1, 120.0);
            ELSE 
                (* '<S142>:1:113' else *)
                (* '<S142>:1:113' , *)
                (* '<S142>:1:113' et = 0; *)
                rtb_BOOL_TO_REALIN_n_0 := 0.0;
            END_IF;
            (* '<S142>:1:114' q = in && et >= pt; *)
            IF rtb_NOTR_pr AND (rtb_BOOL_TO_REALIN_n_0 >= 120.0) THEN 
                tuQ := TRUE;
            ELSE 
                tuQ := FALSE;
            END_IF;
            etTu[b_i] := rtb_BOOL_TO_REALIN_n_0;
            (* '<S142>:1:51' BwReq(i) = svc(i) && (hlQ || tuQ || runTime(i) >= RUN_MAX || manualBw(i)); *)
            IF rtb_Compare_nh_0 THEN 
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
        (* '<S142>:1:55' permit = bwActive == 0 && ~EStop && ~PowerFail && ~bwFault && Cw > CW_MIN ... *)
        (* '<S142>:1:56'     && nSvc - 1 >= MIN_IN_SERVICE && ~Off; *)
        IF ((((((b_bwActive = 0.0) AND rtb_Compare_lh) AND rtb_NOTinhibit_k_tmp_0) AND ( NOT bwFault)) AND (ResLevel > 35.0)) AND (nSvc >= 2)) AND rtb_NOTinhibit_k_tmp THEN 
            permit := TRUE;
        ELSE 
            permit := FALSE;
        END_IF;
        (* '<S142>:1:57' anyWant = false; *)
        anyWant := FALSE;
        (* '<S142>:1:57' k = 0; *)
        k := -1;
        (* '<S142>:1:57' best = -1; *)
        best := -1.0;
        (* '<S142>:1:58' for i = 1:4 *)
        FOR f_i := 0 TO 3 DO 
            (* '<S142>:1:59' if BwReq(i) && (Auto || manualBw(i)) *)
            IF rtb_BwReq[f_i] THEN 
                temp1 := FALSE;
                IF rtb_Compare_fk THEN 
                    temp1 := TRUE;
                ELSIF manualBw[f_i] THEN 
                    temp1 := TRUE;
                END_IF;
                IF temp1 THEN 
                    (* '<S142>:1:60' anyWant = true; *)
                    anyWant := TRUE;
                    (* '<S142>:1:61' if HL(i) > best *)
                    rtb_BOOL_TO_REALIN_n_0 := FilterHL[f_i];
                    IF rtb_BOOL_TO_REALIN_n_0 > best THEN 
                        (* '<S142>:1:61' , *)
                        (* '<S142>:1:61' best = HL(i); *)
                        best := rtb_BOOL_TO_REALIN_n_0;
                        (* '<S142>:1:61' k = i; *)
                        k := f_i;
                    END_IF;
                    (* dirtiest filter first *)
                END_IF;
            END_IF;
        END_FOR;
        (* '<S142>:1:64' BwBlocked = anyWant && ~permit && bwActive == 0; *)
        IF (anyWant AND ( NOT permit)) AND (b_bwActive = 0.0) THEN 
            BwBlocked := TRUE;
        ELSE 
            BwBlocked := FALSE;
        END_IF;
        (* '<S142>:1:65' if permit && anyWant *)
        IF permit AND anyWant THEN 
            (* '<S142>:1:66' bwActive = k; *)
            b_bwActive := DINT_TO_LREAL(k) + 1.0;
            (* '<S142>:1:66' step(k) = 1; *)
            b_step[k] := 1.0;
            (* '<S142>:1:66' manualBw(k) = false; *)
            manualBw[k] := FALSE;
            (* '<S142>:1:66' etStep = 0; *)
            etStep := 0.0;
        END_IF;
        (* ---- 7. backwash sequence ------------------------------------------------------ *)
        (* '<S142>:1:70' if bwActive > 0 *)
        IF b_bwActive > 0.0 THEN 
            (* '<S142>:1:71' k = bwActive; *)
            (* '<S142>:1:71' s = step(k); *)
            (* '<S142>:1:72' auxBad = (s == 2 && ~BlowerRun) || (s == 3 && ~BwPumpRun); *)
            rtb_BOOL_TO_REALIN_n_idx_0 := b_step[TRUNC(b_bwActive) - 1];
            temp1 := FALSE;
            IF rtb_BOOL_TO_REALIN_n_idx_0 = 2.0 THEN 
                IF BlowerRunning = 0.0 THEN 
                    rtb_Compare_fk := TRUE;
                ELSE 
                    temp1 := TRUE;
                END_IF;
            ELSE 
                temp1 := TRUE;
            END_IF;
            IF temp1 THEN 
                IF rtb_BOOL_TO_REALIN_n_idx_0 = 3.0 THEN 
                    IF BwPumpRunning = 0.0 THEN 
                        rtb_Compare_fk := TRUE;
                    ELSE 
                        rtb_Compare_fk := FALSE;
                    END_IF;
                ELSE 
                    rtb_Compare_fk := FALSE;
                END_IF;
            END_IF;
            (* '<S142>:1:73' [etAux, fbQ] = ton(etAux, auxBad, AUX_FB, Ts); *)
            (* IEC TON (Ton.m) *)
            (* '<S142>:1:113' if in *)
            IF rtb_Compare_fk THEN 
                (* '<S142>:1:113' , *)
                (* '<S142>:1:113' et = min(et + dt, pt); *)
                rtb_BOOL_TO_REALIN_n_0 := MIN(etAux + 0.1, 10.0);
            ELSE 
                (* '<S142>:1:113' else *)
                (* '<S142>:1:113' , *)
                (* '<S142>:1:113' et = 0; *)
                rtb_BOOL_TO_REALIN_n_0 := 0.0;
            END_IF;
            (* '<S142>:1:114' q = in && et >= pt; *)
            IF rtb_Compare_fk AND (rtb_BOOL_TO_REALIN_n_0 >= 10.0) THEN 
                fbQ := TRUE;
            ELSE 
                fbQ := FALSE;
            END_IF;
            etAux := rtb_BOOL_TO_REALIN_n_0;
            (* '<S142>:1:74' if fbQ || EStop || PowerFail *)
            IF (fbQ OR rtb_Compare_lj) OR rtb_NOTmainsOK_m THEN 
                (* '<S142>:1:75' bwFault = true; *)
                bwFault := TRUE;
                (* abort: filter held out of service *)
                (* '<S142>:1:76' step(k) = 6; *)
                b_step[TRUNC(b_bwActive) - 1] := 6.0;
                (* '<S142>:1:76' bwActive = 0; *)
                b_bwActive := 0.0;
                (* '<S142>:1:76' etStep = 0; *)
                etStep := 0.0;
                (* '<S142>:1:76' etAux = 0; *)
                etAux := 0.0;
            ELSE 
                (* '<S142>:1:77' else *)
                (* '<S142>:1:78' [etStep, stQ] = ton(etStep, true, STEP_TIME(s), Ts); *)
                (* IEC TON (Ton.m) *)
                (* '<S142>:1:113' if in *)
                (* '<S142>:1:113' , *)
                (* '<S142>:1:113' et = min(et + dt, pt); *)
                rtb_BOOL_TO_REALIN_n_idx_1 := INT_TO_LREAL(b_d[TRUNC(rtb_BOOL_TO_REALIN_n_idx_0) - 1]);
                rtb_BOOL_TO_REALIN_n_0 := MIN(etStep + 0.1, rtb_BOOL_TO_REALIN_n_idx_1);
                (* '<S142>:1:114' q = in && et >= pt; *)
                IF rtb_BOOL_TO_REALIN_n_0 >= rtb_BOOL_TO_REALIN_n_idx_1 THEN 
                    stQ := TRUE;
                ELSE 
                    stQ := FALSE;
                END_IF;
                etStep := rtb_BOOL_TO_REALIN_n_0;
                (* '<S142>:1:79' if stQ *)
                IF stQ THEN 
                    (* '<S142>:1:80' etStep = 0; *)
                    etStep := 0.0;
                    (* '<S142>:1:80' etAux = 0; *)
                    etAux := 0.0;
                    (* '<S142>:1:81' if s < 4 *)
                    IF rtb_BOOL_TO_REALIN_n_idx_0 < 4.0 THEN 
                        (* '<S142>:1:82' step(k) = s + 1; *)
                        b_step[TRUNC(b_bwActive) - 1] := rtb_BOOL_TO_REALIN_n_idx_0 + 1.0;
                    ELSE 
                        (* '<S142>:1:83' else *)
                        (* '<S142>:1:84' step(k) = 0; *)
                        b_step[TRUNC(b_bwActive) - 1] := 0.0;
                        (* '<S142>:1:84' runTime(k) = 0; *)
                        runTime[TRUNC(b_bwActive) - 1] := 0.0;
                        (* '<S142>:1:84' bwActive = 0; *)
                        b_bwActive := 0.0;
                        (* '<S142>:1:84' bwCount = bwCount + 1; *)
                        b_bwCount := b_bwCount + 1.0;
                    END_IF;
                END_IF;
            END_IF;
        ELSE 
            (* '<S142>:1:88' else *)
            (* '<S142>:1:89' etAux = 0; *)
            etAux := 0.0;
        END_IF;
        (* ---- 8. write outputs ------------------------------------------------------------ *)
        (* '<S142>:1:93' Inlet = false(1, 4); *)
        (* '<S142>:1:93' Outlet = false(1, 4); *)
        (* '<S142>:1:93' Waste = false(1, 4); *)
        (* '<S142>:1:93' Wash = false(1, 4); *)
        (* '<S142>:1:94' anyAir = false; *)
        anyAir := FALSE;
        (* '<S142>:1:94' anyWater = false; *)
        anyWater := FALSE;
        (* '<S142>:1:94' NoFilter = true; *)
        AlarmNoFilter := TRUE;
        (* '<S142>:1:95' for i = 1:4 *)
        (* '<S142>:1:96' s = step(i); *)
        (* '<S142>:1:97' Inlet(i) = s == 0 || s == 4; *)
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
        (* '<S142>:1:98' Outlet(i) = s == 0 || s == 1; *)
        (* '<S142>:1:99' Waste(i) = s == 4; *)
        FilterWaste[0] := b_step[0] = 4.0;
        (* '<S142>:1:100' Wash(i) = s == 2 || s == 3; *)
        IF b_step[0] = 2.0 THEN 
            FilterWash[0] := TRUE;
            (* '<S142>:1:101' , *)
            (* '<S142>:1:101' anyAir = true; *)
            anyAir := TRUE;
        ELSIF b_step[0] = 3.0 THEN 
            FilterWash[0] := TRUE;
        ELSE 
            FilterWash[0] := FALSE;
        END_IF;
        (* '<S142>:1:101' if s == 2 *)
        (* '<S142>:1:102' if s == 3 *)
        IF b_step[0] = 3.0 THEN 
            (* '<S142>:1:102' , *)
            (* '<S142>:1:102' anyWater = true; *)
            anyWater := TRUE;
        END_IF;
        (* '<S142>:1:103' if s == 0 *)
        IF b_step[0] = 0.0 THEN 
            (* '<S142>:1:103' , *)
            (* '<S142>:1:103' NoFilter = false; *)
            AlarmNoFilter := FALSE;
        END_IF;
        (* '<S142>:1:96' s = step(i); *)
        (* '<S142>:1:97' Inlet(i) = s == 0 || s == 4; *)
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
        (* '<S142>:1:98' Outlet(i) = s == 0 || s == 1; *)
        (* '<S142>:1:99' Waste(i) = s == 4; *)
        FilterWaste[1] := b_step[1] = 4.0;
        (* '<S142>:1:100' Wash(i) = s == 2 || s == 3; *)
        IF b_step[1] = 2.0 THEN 
            FilterWash[1] := TRUE;
            (* '<S142>:1:101' , *)
            (* '<S142>:1:101' anyAir = true; *)
            anyAir := TRUE;
        ELSIF b_step[1] = 3.0 THEN 
            FilterWash[1] := TRUE;
        ELSE 
            FilterWash[1] := FALSE;
        END_IF;
        (* '<S142>:1:101' if s == 2 *)
        (* '<S142>:1:102' if s == 3 *)
        IF b_step[1] = 3.0 THEN 
            (* '<S142>:1:102' , *)
            (* '<S142>:1:102' anyWater = true; *)
            anyWater := TRUE;
        END_IF;
        (* '<S142>:1:103' if s == 0 *)
        IF b_step[1] = 0.0 THEN 
            (* '<S142>:1:103' , *)
            (* '<S142>:1:103' NoFilter = false; *)
            AlarmNoFilter := FALSE;
        END_IF;
        (* '<S142>:1:96' s = step(i); *)
        (* '<S142>:1:97' Inlet(i) = s == 0 || s == 4; *)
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
        (* '<S142>:1:98' Outlet(i) = s == 0 || s == 1; *)
        (* '<S142>:1:99' Waste(i) = s == 4; *)
        FilterWaste[2] := b_step[2] = 4.0;
        (* '<S142>:1:100' Wash(i) = s == 2 || s == 3; *)
        IF b_step[2] = 2.0 THEN 
            FilterWash[2] := TRUE;
            (* '<S142>:1:101' , *)
            (* '<S142>:1:101' anyAir = true; *)
            anyAir := TRUE;
        ELSIF b_step[2] = 3.0 THEN 
            FilterWash[2] := TRUE;
        ELSE 
            FilterWash[2] := FALSE;
        END_IF;
        (* '<S142>:1:101' if s == 2 *)
        (* '<S142>:1:102' if s == 3 *)
        IF b_step[2] = 3.0 THEN 
            (* '<S142>:1:102' , *)
            (* '<S142>:1:102' anyWater = true; *)
            anyWater := TRUE;
        END_IF;
        (* '<S142>:1:103' if s == 0 *)
        IF b_step[2] = 0.0 THEN 
            (* '<S142>:1:103' , *)
            (* '<S142>:1:103' NoFilter = false; *)
            AlarmNoFilter := FALSE;
        END_IF;
        (* '<S142>:1:96' s = step(i); *)
        (* '<S142>:1:97' Inlet(i) = s == 0 || s == 4; *)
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
        (* '<S142>:1:98' Outlet(i) = s == 0 || s == 1; *)
        (* '<S142>:1:99' Waste(i) = s == 4; *)
        FilterWaste[3] := b_step[3] = 4.0;
        (* '<S142>:1:100' Wash(i) = s == 2 || s == 3; *)
        IF b_step[3] = 2.0 THEN 
            FilterWash[3] := TRUE;
            (* '<S142>:1:101' , *)
            (* '<S142>:1:101' anyAir = true; *)
            anyAir := TRUE;
        ELSIF b_step[3] = 3.0 THEN 
            FilterWash[3] := TRUE;
        ELSE 
            FilterWash[3] := FALSE;
        END_IF;
        (* '<S142>:1:101' if s == 2 *)
        (* '<S142>:1:102' if s == 3 *)
        IF b_step[3] = 3.0 THEN 
            (* '<S142>:1:102' , *)
            (* '<S142>:1:102' anyWater = true; *)
            anyWater := TRUE;
        END_IF;
        (* '<S142>:1:103' if s == 0 *)
        IF b_step[3] = 0.0 THEN 
            (* '<S142>:1:103' , *)
            (* '<S142>:1:103' NoFilter = false; *)
            AlarmNoFilter := FALSE;
        END_IF;
        (* '<S142>:1:105' run = ~EStop && ~PowerFail && bwActive > 0; *)
        IF (rtb_Compare_lh AND rtb_NOTinhibit_k_tmp_0) AND (b_bwActive > 0.0) THEN 
            run := TRUE;
        ELSE 
            run := FALSE;
        END_IF;
        (* '<S142>:1:106' Blower = run && anyAir; *)
        IF run AND anyAir THEN 
            AirBlower := TRUE;
        ELSE 
            AirBlower := FALSE;
        END_IF;
        (* '<S142>:1:107' BwPump = run && anyWater; *)
        IF run AND anyWater THEN 
            BwPump := TRUE;
        ELSE 
            BwPump := FALSE;
        END_IF;
        (* '<S142>:1:108' Step = step; *)
        (* '<S142>:1:108' BwActive = bwActive; *)
        BwActive := b_bwActive;
        (* '<S142>:1:108' BwCount = bwCount; *)
        BwCount := b_bwCount;
        (* '<S142>:1:108' BwFault = bwFault; *)
        AlarmBackwashFault := bwFault;
        FilterStep[0] := b_step[0];
        (* Product: '<S144>/IN ? : 0' incorporates:
         *  Constant: '<S144>/dt'
         *  Constant: '<S92>/PT 60 s'
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN'
         *  MinMax: '<S144>/MIN PT'
         *  Sum: '<S144>/ET + dt'
         *  UnitDelay: '<S144>/z^-1 ET' *)
        rtb_BOOL_TO_REALIN_n_0 := MIN(z1ET_DSTATE_l[0] + 0.1, 60.0) * BOOL_TO_LREAL(AlarmFilterHL[0]);
        rtb_BOOL_TO_REALIN_n_idx_0 := rtb_BOOL_TO_REALIN_n_0;
        (* Logic: '<S143>/OR set' incorporates:
         *  Constant: '<S140>/Constant'
         *  Constant: '<S92>/PT 60 s'
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN'
         *  Logic: '<S143>/AND hold'
         *  Logic: '<S143>/NOT R'
         *  Logic: '<S144>/AND Q'
         *  RelationalOperator: '<S140>/Compare'
         *  RelationalOperator: '<S144>/ET >= PT'
         *  UnitDelay: '<S143>/z^-1 Q' *)
        rtb_Compare_lj := (AlarmFilterHL[0] AND (rtb_BOOL_TO_REALIN_n_0 >= 60.0)) OR (z1Q_DSTATE_c[0] AND (FilterHL[0] >= 2.0));
        AlarmFilterHL[0] := rtb_Compare_lj;
        (* Update for UnitDelay: '<S88>/z^-1 filter step' incorporates:
         *  MATLAB Function: '<S92>/SFC Backwash sequencer' *)
        z1filterstep_DSTATE[0] := b_step[0];
        (* MATLAB Function: '<S92>/SFC Backwash sequencer' *)
        FilterStep[1] := b_step[1];
        (* Product: '<S144>/IN ? : 0' incorporates:
         *  Constant: '<S144>/dt'
         *  Constant: '<S92>/PT 60 s'
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN'
         *  MinMax: '<S144>/MIN PT'
         *  Sum: '<S144>/ET + dt'
         *  UnitDelay: '<S144>/z^-1 ET' *)
        rtb_BOOL_TO_REALIN_n_0 := MIN(z1ET_DSTATE_l[1] + 0.1, 60.0) * BOOL_TO_LREAL(AlarmFilterHL[1]);
        rtb_BOOL_TO_REALIN_n_idx_1 := rtb_BOOL_TO_REALIN_n_0;
        (* Logic: '<S143>/OR set' incorporates:
         *  Constant: '<S140>/Constant'
         *  Constant: '<S92>/PT 60 s'
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN'
         *  Logic: '<S143>/AND hold'
         *  Logic: '<S143>/NOT R'
         *  Logic: '<S144>/AND Q'
         *  RelationalOperator: '<S140>/Compare'
         *  RelationalOperator: '<S144>/ET >= PT'
         *  UnitDelay: '<S143>/z^-1 Q' *)
        rtb_NOTmainsOK_m := (AlarmFilterHL[1] AND (rtb_BOOL_TO_REALIN_n_0 >= 60.0)) OR (z1Q_DSTATE_c[1] AND (FilterHL[1] >= 2.0));
        AlarmFilterHL[1] := rtb_NOTmainsOK_m;
        (* Update for UnitDelay: '<S88>/z^-1 filter step' incorporates:
         *  MATLAB Function: '<S92>/SFC Backwash sequencer' *)
        z1filterstep_DSTATE[1] := b_step[1];
        (* MATLAB Function: '<S92>/SFC Backwash sequencer' *)
        FilterStep[2] := b_step[2];
        (* Product: '<S144>/IN ? : 0' incorporates:
         *  Constant: '<S144>/dt'
         *  Constant: '<S92>/PT 60 s'
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN'
         *  MinMax: '<S144>/MIN PT'
         *  Sum: '<S144>/ET + dt'
         *  UnitDelay: '<S144>/z^-1 ET' *)
        rtb_BOOL_TO_REALIN_n_0 := MIN(z1ET_DSTATE_l[2] + 0.1, 60.0) * BOOL_TO_LREAL(AlarmFilterHL[2]);
        rtb_BOOL_TO_REALIN_n_idx_2 := rtb_BOOL_TO_REALIN_n_0;
        (* Logic: '<S143>/OR set' incorporates:
         *  Constant: '<S140>/Constant'
         *  Constant: '<S92>/PT 60 s'
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN'
         *  Logic: '<S143>/AND hold'
         *  Logic: '<S143>/NOT R'
         *  Logic: '<S144>/AND Q'
         *  RelationalOperator: '<S140>/Compare'
         *  RelationalOperator: '<S144>/ET >= PT'
         *  UnitDelay: '<S143>/z^-1 Q' *)
        rtb_Compare_fk := (AlarmFilterHL[2] AND (rtb_BOOL_TO_REALIN_n_0 >= 60.0)) OR (z1Q_DSTATE_c[2] AND (FilterHL[2] >= 2.0));
        AlarmFilterHL[2] := rtb_Compare_fk;
        (* Update for UnitDelay: '<S88>/z^-1 filter step' incorporates:
         *  MATLAB Function: '<S92>/SFC Backwash sequencer' *)
        z1filterstep_DSTATE[2] := b_step[2];
        (* MATLAB Function: '<S92>/SFC Backwash sequencer' *)
        FilterStep[3] := b_step[3];
        (* Product: '<S144>/IN ? : 0' incorporates:
         *  Constant: '<S144>/dt'
         *  Constant: '<S92>/PT 60 s'
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN'
         *  MinMax: '<S144>/MIN PT'
         *  Sum: '<S144>/ET + dt'
         *  UnitDelay: '<S144>/z^-1 ET' *)
        rtb_BOOL_TO_REALIN_n_0 := MIN(z1ET_DSTATE_l[3] + 0.1, 60.0) * BOOL_TO_LREAL(AlarmFilterHL[3]);
        (* Logic: '<S143>/OR set' incorporates:
         *  Constant: '<S140>/Constant'
         *  Constant: '<S92>/PT 60 s'
         *  DataTypeConversion: '<S144>/BOOL_TO_REAL IN'
         *  Logic: '<S143>/AND hold'
         *  Logic: '<S143>/NOT R'
         *  Logic: '<S144>/AND Q'
         *  RelationalOperator: '<S140>/Compare'
         *  RelationalOperator: '<S144>/ET >= PT'
         *  UnitDelay: '<S143>/z^-1 Q' *)
        rtb_Compare_lh := (AlarmFilterHL[3] AND (rtb_BOOL_TO_REALIN_n_0 >= 60.0)) OR (z1Q_DSTATE_c[3] AND (FilterHL[3] >= 2.0));
        AlarmFilterHL[3] := rtb_Compare_lh;
        (* Update for UnitDelay: '<S88>/z^-1 filter step' incorporates:
         *  MATLAB Function: '<S92>/SFC Backwash sequencer' *)
        z1filterstep_DSTATE[3] := b_step[3];
        (* Update for UnitDelay: '<S101>/z^-1 Q' *)
        z1Q_DSTATE := AlarmRawAnalyzer;
        (* Update for UnitDelay: '<S102>/z^-1 Q' *)
        z1Q_DSTATE_j := AlarmRawHigh;
        (* Update for UnitDelay: '<S103>/z^-1 ET' *)
        z1ET_DSTATE := rtb_IN0;
        (* Update for UnitDelay: '<S104>/z^-1 ET' *)
        z1ET_DSTATE_h := rtb_IN0_i5;
        (* Update for UnitDelay: '<S94>/z^-1 Q' *)
        z1Q_DSTATE_n := rtb_ORset_pn;
        (* Update for UnitDelay: '<S95>/z^-1 Q' *)
        z1Q_DSTATE_m := rtb_ORset_khl;
        (* Update for UnitDelay: '<S112>/z^-1 duty' *)
        z1duty_DSTATE := IntakeDuty;
        (* Update for UnitDelay: '<S112>/z^-1 demand' *)
        z1demand_DSTATE := rtb_ORset_khl;
        (* Update for UnitDelay: '<S117>/z^-1 ET' *)
        z1ET_DSTATE_k := rtb_IN0_c;
        (* Update for UnitDelay: '<S123>/z^-1 ET' *)
        z1ET_DSTATE_hc := rtb_SUMinservice;
        (* Update for UnitDelay: '<S90>/z^-1 held dose' *)
        z1helddose_DSTATE := rtb_AUTOandanalyzerok;
        (* Update for UnitDelay: '<S120>/z^-1 Q' *)
        z1Q_DSTATE_e := AlarmCoagFault;
        (* Update for UnitDelay: '<S122>/z^-1 ET' *)
        z1ET_DSTATE_am := rtb_IN0_i;
        (* Update for UnitDelay: '<S121>/z^-1 Q' *)
        z1Q_DSTATE_h := AlarmSettledHigh;
        (* Update for UnitDelay: '<S124>/z^-1 ET' *)
        z1ET_DSTATE_kg := rtb_IN0_o;
        (* Update for UnitDelay: '<S91>/z^-1 cycle Q' *)
        z1cycleQ_DSTATE := rtb_Compare_ed;
        (* Update for UnitDelay: '<S133>/z^-1 ET' *)
        z1ET_DSTATE_e := rtb_IN0_ey;
        (* Update for UnitDelay: '<S113>/z^-1 Q' *)
        z1Q_DSTATE_f[0] := AlarmIntakeFault[0];
        (* Update for UnitDelay: '<S112>/z^-1 pump' *)
        z1pump_DSTATE[0] := Intake[0];
        (* Update for UnitDelay: '<S112>/z^-1 min run Q' incorporates:
         *  Constant: '<S112>/PT min run'
         *  Logic: '<S116>/AND Q'
         *  RelationalOperator: '<S116>/ET >= PT'
         *  UnitDelay: '<S112>/z^-1 pump' *)
        z1minrunQ_DSTATE[0] := Intake[0] AND (rtb_IN0_mw_idx_0 >= 300.0);
        (* Update for UnitDelay: '<S114>/z^-1 ET' *)
        z1ET_DSTATE_a[0] := rtb_IN0_nn_idx_0;
        (* Update for UnitDelay: '<S115>/z^-1 ET' *)
        z1ET_DSTATE_g[0] := rtb_IN0_bs_idx_0;
        (* Update for UnitDelay: '<S116>/z^-1 ET' incorporates:
         *  RelationalOperator: '<S116>/ET >= PT' *)
        z1ET_DSTATE_d[0] := rtb_IN0_mw_idx_0;
        (* Update for UnitDelay: '<S91>/z^-1 blow active' *)
        z1blowactive_DSTATE[0] := rtb_ANDleadcmd_e_idx_0;
        (* Update for UnitDelay: '<S132>/z^-1 ET' *)
        z1ET_DSTATE_ec[0] := rtb_IN0_iu_idx_0;
        (* Update for UnitDelay: '<S129>/z^-1 Q' *)
        z1Q_DSTATE_k[0] := rtb_NOTinhibit_l;
        (* Update for UnitDelay: '<S130>/z^-1 Q' *)
        z1Q_DSTATE_el[0] := AlarmSludgeHigh[0];
        (* Update for UnitDelay: '<S131>/z^-1 ET' *)
        z1ET_DSTATE_j[0] := rtb_IN0_nh_idx_0;
        (* Update for UnitDelay: '<S113>/z^-1 Q' incorporates:
         *  Logic: '<S113>/OR set' *)
        z1Q_DSTATE_f[1] := AlarmIntakeFault_1;
        (* Update for UnitDelay: '<S112>/z^-1 pump' incorporates:
         *  Logic: '<S112>/AND pump out' *)
        z1pump_DSTATE[1] := rtb_Compare_nh_idx_1;
        (* Update for UnitDelay: '<S112>/z^-1 min run Q' incorporates:
         *  Constant: '<S112>/PT min run'
         *  Logic: '<S112>/AND pump out'
         *  Logic: '<S116>/AND Q'
         *  RelationalOperator: '<S116>/ET >= PT' *)
        z1minrunQ_DSTATE[1] := rtb_Compare_nh_idx_1 AND (rtb_IN0_mw_idx_1 >= 300.0);
        (* Update for UnitDelay: '<S114>/z^-1 ET' incorporates:
         *  Product: '<S114>/IN ? : 0' *)
        z1ET_DSTATE_a[1] := rtb_BOOL_TO_REALIN_n_3;
        (* Update for UnitDelay: '<S115>/z^-1 ET' incorporates:
         *  Product: '<S115>/IN ? : 0' *)
        z1ET_DSTATE_g[1] := rtb_IN0_bs_0;
        (* Update for UnitDelay: '<S116>/z^-1 ET' incorporates:
         *  RelationalOperator: '<S116>/ET >= PT' *)
        z1ET_DSTATE_d[1] := rtb_IN0_mw_idx_1;
        (* Update for UnitDelay: '<S91>/z^-1 blow active' incorporates:
         *  Logic: '<S91>/AND not done' *)
        z1blowactive_DSTATE[1] := AlarmSludgeHigh_0;
        (* Update for UnitDelay: '<S132>/z^-1 ET' incorporates:
         *  Product: '<S132>/IN ? : 0' *)
        z1ET_DSTATE_ec[1] := rtb_IN0_iu_0;
        (* Update for UnitDelay: '<S129>/z^-1 Q' incorporates:
         *  Logic: '<S129>/OR set' *)
        z1Q_DSTATE_k[1] := AlarmIntakeFault_0;
        (* Update for UnitDelay: '<S130>/z^-1 Q' *)
        z1Q_DSTATE_el[1] := AlarmSludgeHigh[1];
        (* Update for UnitDelay: '<S131>/z^-1 ET' incorporates:
         *  Product: '<S131>/IN ? : 0' *)
        z1ET_DSTATE_j[1] := rtb_IN0_nh_0;
        (* Update for UnitDelay: '<S143>/z^-1 Q' incorporates:
         *  Logic: '<S143>/OR set' *)
        z1Q_DSTATE_c[0] := rtb_Compare_lj;
        (* Update for UnitDelay: '<S144>/z^-1 ET' *)
        z1ET_DSTATE_l[0] := rtb_BOOL_TO_REALIN_n_idx_0;
        (* Update for UnitDelay: '<S143>/z^-1 Q' incorporates:
         *  Logic: '<S143>/OR set' *)
        z1Q_DSTATE_c[1] := rtb_NOTmainsOK_m;
        (* Update for UnitDelay: '<S144>/z^-1 ET' *)
        z1ET_DSTATE_l[1] := rtb_BOOL_TO_REALIN_n_idx_1;
        (* Update for UnitDelay: '<S143>/z^-1 Q' incorporates:
         *  Logic: '<S143>/OR set' *)
        z1Q_DSTATE_c[2] := rtb_Compare_fk;
        (* Update for UnitDelay: '<S144>/z^-1 ET' *)
        z1ET_DSTATE_l[2] := rtb_BOOL_TO_REALIN_n_idx_2;
        (* Update for UnitDelay: '<S143>/z^-1 Q' incorporates:
         *  Logic: '<S143>/OR set' *)
        z1Q_DSTATE_c[3] := rtb_Compare_lh;
        (* Update for UnitDelay: '<S144>/z^-1 ET' incorporates:
         *  Product: '<S144>/IN ? : 0' *)
        z1ET_DSTATE_l[3] := rtb_BOOL_TO_REALIN_n_0;
    17: 
        (* ConstCode for Logic: '<S103>/NOT R' *)
        NOTR := TRUE;
        (* ConstCode for DataTypeConversion: '<S103>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR := 1.0;
        (* ConstCode for Logic: '<S104>/NOT R' *)
        NOTR_h := TRUE;
        (* ConstCode for DataTypeConversion: '<S104>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_d := 1.0;
        (* ConstCode for Logic: '<S112>/NOT trip' *)
        NOTtrip := TRUE;
        (* ConstCode for Logic: '<S115>/NOT R' *)
        NOTR_l := TRUE;
        (* ConstCode for DataTypeConversion: '<S115>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_i := 1.0;
        (* ConstCode for Logic: '<S116>/NOT R' *)
        NOTR_f := TRUE;
        (* ConstCode for DataTypeConversion: '<S116>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_n := 1.0;
        (* ConstCode for Logic: '<S117>/NOT R' *)
        NOTR_n := TRUE;
        (* ConstCode for DataTypeConversion: '<S117>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_dv := 1.0;
        (* ConstCode for Logic: '<S123>/NOT R' *)
        NOTR_p := TRUE;
        (* ConstCode for DataTypeConversion: '<S123>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_e := 1.0;
        (* ConstCode for Logic: '<S124>/NOT R' *)
        NOTR_m := TRUE;
        (* ConstCode for DataTypeConversion: '<S124>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_k := 1.0;
        (* ConstCode for Logic: '<S131>/NOT R' *)
        NOTR_np := TRUE;
        (* ConstCode for DataTypeConversion: '<S131>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_a := 1.0;
        (* ConstCode for Logic: '<S132>/NOT R' *)
        NOTR_g := TRUE;
        (* ConstCode for DataTypeConversion: '<S132>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_kt := 1.0;
        (* ConstCode for Logic: '<S133>/NOT R' *)
        NOTR_a := TRUE;
        (* ConstCode for DataTypeConversion: '<S133>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_ij := 1.0;
        (* ConstCode for Logic: '<S144>/NOT R' *)
        NOTR_au := TRUE;
        (* ConstCode for DataTypeConversion: '<S144>/BOOL_TO_REAL not R' *)
        BOOL_TO_REALnotR_h := 1.0;
END_CASE;
END_FUNCTION_BLOCK
