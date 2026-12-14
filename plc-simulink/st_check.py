"""st_check.py - Runs PLC Coder generated Structured Text (and the OpenPLC
wrapper program) against the recorded MATLAB reference scenario, scan by scan,
with no PLC IDE needed.

It translates the IEC 61131-3 subset used here (FUNCTION_BLOCK / PROGRAM /
FUNCTION, VAR sections incl. AT %located variables, :=, IF/ELSIF/ELSE, CASE,
FOR, AND/OR/XOR/NOT, comparisons, + - * / MOD, MIN/MAX/ABS/TRUNC, X_TO_Y
conversions, arrays, FB instances with named-argument calls and inst.member
access) into Python and executes it. CONFIGURATION blocks are ignored.

    python st_check.py fb <file.st> <U.csv> <Y.csv>   # PLC_Main alone

Water treatment copy (taken from the irrigation project): the input / output
layout of PLC_Main (names, widths, which outputs are analog) is read from the
io.json that generate_water_st.m writes next to the .st file (water_io.m
order). Logic outputs must match exactly, analog ones within 1e-9.
Exit code 0 = all identical. (The irrigation 'program' mode for its OpenPLC
wrapper is kept below but not used for the water PLC.)
"""
import json
import keyword
import os
import math
import re
import sys

KEYWORDS = {"IF", "THEN", "ELSIF", "ELSE", "END_IF", "CASE", "OF", "END_CASE", "FOR", "TO",
            "BY", "DO", "END_FOR", "AND", "OR", "XOR", "NOT", "MOD", "TRUE", "FALSE"}
TOK = re.compile(r"\s*(?:(\d+\.\d*(?:[Ee][-+]?\d+)?|\d+[Ee][-+]?\d+|\d+)|([A-Za-z_]\w*)|"
                 r"(:=|=>|<>|<=|>=|\*\*|[-+*/()\[\],;:=<>&.]))")
EOF_ = ("eof", "<eof>")
INT_TYPES = {"SINT", "INT", "DINT", "LINT", "USINT", "UINT", "UDINT", "ULINT", "BYTE", "WORD", "DWORD"}
REAL_TYPES = {"REAL", "LREAL"}


def strip_comments(src):
    return re.sub(r"\(\*.*?\*\)", " ", src, flags=re.S)


def tokenize(src):
    src = strip_comments(src)
    out, pos = [], 0
    while True:
        m = TOK.match(src, pos)
        if not m:
            if src[pos:].strip():
                raise SyntaxError("cannot tokenize near: " + src[pos:pos + 40])
            return out
        num, ident, op = m.groups()
        if num is not None:
            out.append(("num", num))
        elif ident is not None:
            out.append(("kw", ident.upper()) if ident.upper() in KEYWORDS else ("id", ident))
        else:
            out.append(("op", op))
        pos = m.end()


class CaseStop:
    """A CASE branch ends at ELSE / END_CASE or at the next '<label>:'."""
    def __init__(self, p):
        self.p = p

    def hit(self):
        p = self.p
        if p.peek()[1] in ("ELSE", "END_CASE"):
            return True
        k = 1 if p.peek()[1] == "-" else 0
        return p.peek(k)[0] == "num" and p.peek(k + 1)[1] in (":", ",")


class Parser:
    def __init__(self, toks, instances=None, conv=None, inout=None):
        self.t, self.i = toks, 0
        self.inout = inout or {}             # FB type -> its VAR_IN_OUT names
        self.inst = instances or {}          # instance name -> FB type
        self.conv = conv if conv is not None else set()

    def peek(self, k=0):
        return self.t[self.i + k] if self.i + k < len(self.t) else EOF_

    def take(self, val=None):
        tok = self.peek()
        if val is not None and tok[1] != val:
            raise SyntaxError(f"expected {val}, got {tok} at token {self.i}")
        self.i += 1
        return tok

    def at(self, *vals):
        return self.peek()[1] in vals

    # ---- expressions (IEC 61131-3 precedence), emitted fully parenthesised
    def expr(self):
        e = self.xor_()
        while self.at("OR"):
            self.take(); e = f"({e} or {self.xor_()})"
        return e

    def xor_(self):
        e = self.and_()
        while self.at("XOR"):
            self.take(); e = f"(bool({e}) != bool({self.and_()}))"
        return e

    def and_(self):
        e = self.eq()
        while self.at("AND", "&"):
            self.take(); e = f"({e} and {self.eq()})"
        return e

    def eq(self):
        e = self.cmp()
        while self.at("=", "<>"):
            op = "==" if self.take()[1] == "=" else "!="
            e = f"({e} {op} {self.cmp()})"
        return e

    def cmp(self):
        e = self.add()
        while self.at("<", ">", "<=", ">="):
            op = self.take()[1]; e = f"({e} {op} {self.add()})"
        return e

    def add(self):
        e = self.mul()
        while self.at("+", "-"):
            op = self.take()[1]; e = f"({e} {op} {self.mul()})"
        return e

    def mul(self):
        e = self.unary()
        while self.at("*", "/", "MOD"):
            op = self.take()[1]
            r = self.unary()
            e = f"_mod({e}, {r})" if op == "MOD" else f"_div({e}, {r})" if op == "/" else f"({e} * {r})"
        return e

    def unary(self):
        if self.at("-"):
            self.take(); return f"(-{self.unary()})"
        if self.at("NOT"):
            self.take(); return f"(not {self.unary()})"
        return self.primary()

    def primary(self):
        kind, v = self.take()
        if kind == "num":
            return v
        if v == "TRUE":
            return "True"
        if v == "FALSE":
            return "False"
        if v == "(":
            e = self.expr(); self.take(")"); return e
        if kind == "id":
            if self.at("("):
                self.take()
                args = []
                if not self.at(")"):
                    args.append(self.arg())
                    while self.at(","):
                        self.take(); args.append(self.arg())
                self.take(")")
                return f"{self.func(v)}({', '.join(args)})"
            return self.ref(v)
        raise SyntaxError(f"unexpected {v}")

    def arg(self):
        # formal call argument (IEC 61131-3 'name := value', e.g. rt_floord(u := x))
        if self.peek()[0] == "id" and self.peek(1) == ("op", ":="):
            name = self.take()[1]; self.take()
            return f"{name}={self.expr()}"
        return self.expr()

    def ref(self, name):
        e = name
        while self.at("[", "."):
            if self.take()[1] == "[":
                e = f"{e}[{self.expr()}]"; self.take("]")
            else:
                e = f"{e}[{self.take()[1]!r}]"
        return e

    def func(self, name):
        u = name.upper()
        if u in ("MIN", "MAX", "ABS"):
            return u.lower()
        if u == "TRUNC":
            return "_trunc"
        m = re.fullmatch(r"([A-Z]+)_TO_([A-Z]+)", u)
        if m:
            self.conv.add((m.group(1), m.group(2)))
            return f"_cv_{m.group(1)}_{m.group(2)}"
        return f"_fn_{name}"                 # user FUNCTION

    # ---- statements -> python lines
    def stmts(self, ind, stop):
        out = []
        while not (stop.hit() if isinstance(stop, CaseStop) else self.at(*stop)):
            out += self.stmt(ind)
        return out or [ind + "pass"]

    def stmt(self, ind):
        if self.at(";"):
            self.take(); return []
        if self.at("IF"):
            self.take(); c = self.expr(); self.take("THEN")
            out = [f"{ind}if {c}:"] + self.stmts(ind + "    ", ("ELSIF", "ELSE", "END_IF"))
            while self.at("ELSIF"):
                self.take(); c = self.expr(); self.take("THEN")
                out += [f"{ind}elif {c}:"] + self.stmts(ind + "    ", ("ELSIF", "ELSE", "END_IF"))
            if self.at("ELSE"):
                self.take(); out += [f"{ind}else:"] + self.stmts(ind + "    ", ("END_IF",))
            self.take("END_IF"); self.semi()
            return out
        if self.at("FOR"):
            self.take(); v = self.take()[1]; self.take(":="); a = self.expr(); self.take("TO"); b = self.expr()
            step = "1"
            if self.at("BY"):
                self.take(); step = self.expr()
            self.take("DO")
            out = [f"{ind}for {v} in _rng({a}, {b}, {step}):"] + self.stmts(ind + "    ", ("END_FOR",))
            self.take("END_FOR"); self.semi()
            return out
        if self.at("CASE"):
            self.take(); sel = self.expr(); self.take("OF")
            tmp = f"_sel{self.i}"
            out, first = [f"{ind}{tmp} = {sel}"], True
            while not self.at("ELSE", "END_CASE"):
                labels = [self.expr()]
                while self.at(","):
                    self.take(); labels.append(self.expr())
                self.take(":")
                out += [f"{ind}{'if' if first else 'elif'} {tmp} in ({', '.join(labels)},):"] + \
                    self.stmts(ind + "    ", CaseStop(self))
                first = False
            if self.at("ELSE"):
                self.take(); out += [f"{ind}else:"] + self.stmts(ind + "    ", ("END_CASE",))
            self.take("END_CASE"); self.semi()
            return out
        kind, name = self.take()
        if kind != "id":
            raise SyntaxError(f"statement cannot start with {name}")
        if self.at("(") and name in self.inst:          # FB call with named inputs
            self.take()
            out, back = [], []
            while not self.at(")"):
                p = self.take()[1]; self.take(":=")
                e = self.expr()
                out.append(f"{ind}{name}[{p!r}] = _cp({e})")
                if p in self.inout.get(self.inst[name], ()):   # VAR_IN_OUT: written back to the caller's variable
                    back.append(f"{ind}{e} = _cp({name}[{p!r}])")
                if self.at(","):
                    self.take()
            self.take(")"); self.semi()
            return out + [f"{ind}_pou_{self.inst[name]}({name})"] + back
        lhs = self.ref(name)
        self.take(":=")
        rhs = self.expr()
        self.semi()
        return [f"{ind}{lhs} = {rhs}"]

    def semi(self):
        if self.at(";"):
            self.take()


# ---- runtime helpers ---------------------------------------------------------
def _trunc(x):
    return math.trunc(x)


def _div(a, b):
    if isinstance(a, int) and isinstance(b, int) and not isinstance(a, bool):
        return int(a / b)
    return a / b


def _mod(a, b):
    return int(math.fmod(a, b))


def _rng(a, b, s):
    return range(int(a), int(b) + (1 if s > 0 else -1), int(s))


def _cp(v):
    return list(v) if isinstance(v, list) else v


def _round_half_away(x):
    return int(math.floor(abs(x) + 0.5)) * (1 if x >= 0 else -1)


def make_conv(src, dst):
    if dst in REAL_TYPES:
        return float
    if dst == "BOOL":
        return bool
    if src in REAL_TYPES:                    # IEC: REAL -> integer rounds
        return _round_half_away
    return lambda x: int(x)


DEFAULT = {"BOOL": False, "LREAL": 0.0, "REAL": 0.0}


def parse_vars(block):
    """name -> dict(sec, typ, dims, init, at)."""
    vars_ = {}
    for sec, body in re.findall(r"(VAR_INPUT|VAR_OUTPUT|VAR_IN_OUT|VAR_TEMP|VAR)\b(.*?)END_VAR", block, flags=re.S):
        for line in strip_comments(body).split(";"):
            line = line.strip()
            if not line:
                continue
            m = re.fullmatch(r"(\w+)\s*(?:AT\s*(%[\w.]+)\s*)?:\s*(?:ARRAY\s*\[(\d+)\.\.(\d+)\]\s*OF\s*)?(\w+)"
                             r"\s*(?::=\s*(.+))?", line, flags=re.S)
            if not m:
                raise SyntaxError("cannot parse declaration: " + line)
            name, at, lo, hi, typ, init = m.groups()
            dims = int(hi) - int(lo) + 1 if lo is not None else None
            vars_[name] = dict(sec=sec, typ=typ, dims=dims, init=init, at=at)
    return vars_


class Project:
    def __init__(self, st_text):
        st_text = strip_comments(st_text)
        st_text = re.sub(r"CONFIGURATION.*?END_CONFIGURATION", "", st_text, flags=re.S)
        # ST identifiers that are Python keywords (PLC Coder names a TON input 'in'): rename
        pykw = sorted(k for k in keyword.kwlist if k.islower())
        st_text = re.sub(r"\b(" + "|".join(pykw) + r")\b", r"\1_", st_text)
        self.pous = {}
        for kind, name, ret, body in re.findall(
                r"\b(FUNCTION_BLOCK|PROGRAM|FUNCTION)\s+(\w+)\s*(?::\s*(\w+))?(.*?)END_\1\b", st_text, flags=re.S):
            self.pous[name] = dict(kind=kind, ret=ret, body=body)
        self.ns = {k: v for k, v in globals().items() if k.startswith("_")}
        self.ns.update(min=min, max=max, abs=abs)
        conv = set()
        srcs = []
        for name, p in self.pous.items():
            body = p["body"]
            ends = list(re.finditer(r"END_VAR", body))
            p["vars"] = parse_vars(body[:ends[-1].end()] if ends else "")
            p["code"] = body[ends[-1].end():] if ends else body
        # VAR_IN_OUT parameters of each FB: the caller copies them back after the call
        inout = {n: {v for v, d in p["vars"].items() if d["sec"] == "VAR_IN_OUT"} for n, p in self.pous.items()}
        for name, p in self.pous.items():
            inst = {n: v["typ"] for n, v in p["vars"].items() if v["typ"] in self.pous}
            parser = Parser(tokenize(p["code"]), inst, conv, inout)
            lines = parser.stmts("    ", (EOF_[1],))
            srcs.append(self.emit(name, p, lines))
        for s, d in conv:
            self.ns[f"_cv_{s}_{d}"] = make_conv(s, d)
        for src in srcs:
            exec(compile(src, "<st>", "exec"), self.ns)

    def emit(self, name, p, lines):
        v = p["vars"]
        if p["kind"] == "FUNCTION":
            args = [n for n, d in v.items() if d["sec"] == "VAR_INPUT"]
            loc = [n for n, d in v.items() if d["sec"] != "VAR_INPUT"]
            src = [f"def _fn_{name}({', '.join(args)}):", f"    {name} = {DEFAULT.get(p['ret'], 0)!r}"]
            src += [f"    {n} = {self.init_expr(v[n])}" for n in loc]
            return "\n".join(src + lines + [f"    return {name}"])
        kept = [n for n, d in v.items() if d["sec"] != "VAR_TEMP"]
        temps = [n for n, d in v.items() if d["sec"] == "VAR_TEMP"]
        src = [f"def _pou_{name}(S):"]
        src += [f"    {n} = S[{n!r}]" for n in kept]
        src += [f"    {n} = {self.init_expr(v[n])}" for n in temps]
        src += lines
        src += [f"    S[{n!r}] = {n}" for n in kept]
        return "\n".join(src)

    def init_expr(self, d):
        if d["init"] is not None and d["dims"]:
            # array initialiser list: a,b,c  or  [a,b,c]  (one value per element, or one for all)
            items = [x for x in d["init"].strip().strip("[]").split(",") if x.strip()]
            es = [Parser(tokenize(x)).expr() for x in items]
            if len(es) == d["dims"]:
                return "[" + ", ".join(es) + "]"
            assert len(es) == 1, "array initialiser length: " + d["init"]
            e = es[0]
        elif d["init"] is not None:
            e = Parser(tokenize(d["init"])).expr()
        else:
            e = repr(DEFAULT.get(d["typ"], 0))
        return f"[{e}] * {d['dims']}" if d["dims"] else e

    def new_state(self, pou):
        S = {}
        for n, d in self.pous[pou]["vars"].items():
            if d["sec"] == "VAR_TEMP":
                continue
            if d["typ"] in self.pous:
                S[n] = self.new_state(d["typ"])
            else:
                S[n] = eval(self.init_expr(d), dict(self.ns))
        return S

    def scan_fn(self, pou):
        return self.ns[f"_pou_{pou}"]


# ---- scenario layout (record_scenario.m) --------------------------------------
U_ORDER = [("Moisture", 3), ("TankLevel", 1), ("Rain", 1), ("PumpRunning", 1), ("EStop", 1),
           ("RainForecast", 1), ("FlowLpm", 1), ("PressureBar", 1), ("RainTips", 1), ("Mode", 1),
           ("ZoneEnabled", 3), ("MoistureLow", 3), ("MoistureHigh", 3), ("MaxRunTime", 1),
           ("ManualValve", 3), ("ManualPump", 1), ("ResetAlarms", 1), ("SocPct", 1), ("PvKW", 1),
           ("BaseLoadKW", 1), ("Blackout", 1), ("Strategy", 1), ("BudgetKWh", 1)]
Y_ORDER = [("Valve", 3), ("Pump", 1), ("InletValve", 1), ("ActiveZone", 1), ("AlarmTankLow", 1),
           ("AlarmPumpFault", 1), ("AlarmSensorFault", 3), ("AlarmMaxRun", 3), ("AlarmLineBurst", 1),
           ("AlarmNoFlow", 1), ("AlarmLeak", 1), ("AlarmPressureSensor", 1), ("ExpectedLpm", 1),
           ("RainMm24h", 1), ("RainRecent", 1), ("CropCritical", 1), ("FeedBuilding", 1),
           ("FeedField", 1), ("EnergyOK", 1), ("SurplusKW", 1), ("AlarmBatteryLow", 1)]


def y_names():
    out = []
    for n, k in Y_ORDER:
        out += [n] if k == 1 else [f"{n}[{j}]" for j in range(k)]
    return out


def unpack(u):
    d, c = {}, 0
    for n, w in U_ORDER:
        d[n] = u[c] if w == 1 else list(u[c:c + w])
        c += w
    return d


def read_csv(path):
    return [list(map(float, l.split(","))) for l in open(path) if l.strip()]


# ---- PLC_Main alone ---------------------------------------------------------
def run_fb(proj, U):
    fb = next(n for n, p in proj.pous.items() if p["kind"] == "FUNCTION_BLOCK")
    S, scan = proj.new_state(fb), proj.scan_fn(fb)
    S["ssMethodType"] = 0
    scan(S)
    S["ssMethodType"] = 1
    # PLC Coder renames ports that clash with ST keywords / identifiers (Reset -> b_Reset)
    have = proj.pous[fb]["vars"]
    ren = {n: (n if n in have else "b_" + n) for n, _ in U_ORDER + Y_ORDER}
    missing = [n for n, m in ren.items() if m not in have]
    assert not missing, "ports not found in " + fb + ": " + ", ".join(missing)
    for u in U:
        S.update({ren[k]: v for k, v in unpack(u).items()})
        scan(S)
        y = []
        for n, w in Y_ORDER:
            y += [float(x) for x in S[ren[n]]] if w > 1 else [float(S[ren[n]])]
        yield y


# ---- OpenPLC program through its registers ----------------------------------
# (location, scale) for every register the program reads
REG_IN = {"Mode": ("%MW1", 1), "Strategy": ("%MW2", 1), "ManualPump": ("%MW4", 1),
          "ManualValve": (["%MW5", "%MW6", "%MW7"], 1), "ZoneEnabled": (["%MW8", "%MW9", "%MW10"], 1),
          "MoistureLow": (["%MW11", "%MW12", "%MW13"], 10), "MoistureHigh": (["%MW14", "%MW15", "%MW16"], 10),
          "MaxRunTime": ("%MW17", 1), "Moisture": (["%MW20", "%MW21", "%MW22"], 10), "TankLevel": ("%MW23", 10),
          "Rain": ("%MW24", 1), "PumpRunning": ("%MW25", 1), "EStop": ("%MW26", 1), "RainForecast": ("%MW27", 1),
          "FlowLpm": ("%MW28", 10), "PressureBar": ("%MW29", 100), "RainTips": ("%MW30", 1),
          "SocPct": ("%MW31", 10), "PvKW": ("%MW32", 100), "BaseLoadKW": ("%MW33", 100), "Blackout": ("%MW34", 1),
          "BudgetKWh": ("%MW35", 100)}
# output -> (location(s), scale) ; scale None = coil
REG_OUT = [("Valve", ["%QX0.0", "%QX0.1", "%QX0.2"], None), ("Pump", "%QX0.3", None),
           ("InletValve", "%QX0.4", None), ("ActiveZone", "%MW100", 1), ("AlarmTankLow", "%QX1.0", None),
           ("AlarmPumpFault", "%QX1.1", None), ("AlarmSensorFault", ["%QX1.2", "%QX1.3", "%QX1.4"], None),
           ("AlarmMaxRun", ["%QX1.5", "%QX1.6", "%QX1.7"], None), ("AlarmLineBurst", "%QX2.0", None),
           ("AlarmNoFlow", "%QX2.1", None), ("AlarmLeak", "%QX2.2", None), ("AlarmPressureSensor", "%QX2.3", None),
           ("ExpectedLpm", "%MW101", 10), ("RainMm24h", "%MW102", 10), ("RainRecent", "%QX2.6", None),
           ("CropCritical", "%QX2.7", None), ("FeedBuilding", "%QX0.5", None), ("FeedField", "%QX0.6", None),
           ("EnergyOK", "%QX3.0", None), ("SurplusKW", "%MW103", 100), ("AlarmBatteryLow", "%QX2.4", None)]


class Program:
    def __init__(self, proj, name="IrrigationMain"):
        self.proj, self.scan = proj, proj.scan_fn(name)
        self.S = proj.new_state(name)
        self.loc = {d["at"]: n for n, d in proj.pous[name]["vars"].items() if d["at"]}
        for k in ("%MW0", "%MW3", "%MW18", "%MW19"):
            assert k in self.loc, k

    def w(self, at, v):
        self.S[self.loc[at]] = int(v)

    def r(self, at):
        return self.S[self.loc[at]]

    def step(self):
        self.scan(self.S)


def run_program(proj, U):
    P = Program(proj)
    P.w("%MW19", 1)                                   # configuration valid
    hb = 0
    for u in U:
        d = unpack(u)
        hb = (hb + 1) % 65536
        P.w("%MW0", hb)
        for n, (at, sc) in REG_IN.items():
            v = d[n]
            if isinstance(at, list):
                for a, x in zip(at, v):
                    P.w(a, round(x * sc))
            else:
                P.w(at, round(v * sc))
        if d["ResetAlarms"]:
            P.w("%MW3", 1)
        P.step()
        assert P.r("%MW3") == 0, "reset register must be written back to 0"
        y = []
        for n, at, sc in REG_OUT:
            ats = at if isinstance(at, list) else [at]
            for a in ats:
                v = P.r(a)
                y.append(float(v) if sc is None else v / sc)
        yield y


def program_selftests(proj):
    """Wrapper behaviour the scenario cannot show: boot defaults, watchdog,
    reset handshake and rain counter wrap."""
    fails = []

    def check(cond, msg):
        print(("  ok   " if cond else "  FAIL ") + msg)
        if not cond:
            fails.append(msg)
    print("\nWrapper self-tests:")
    # boot: all registers 0 -> Mode OFF, defaults, nothing energised; comms lost after 5 s
    P = Program(proj)
    for _ in range(49):
        P.step()
    check(not P.r("%QX2.5"), "no comms alarm during the first 4.9 s")
    P.step()
    check(P.r("%QX2.5") is True, "comms lost after 50 scans without heartbeat")
    check(not any(P.r(f"%QX0.{i}") for i in range(4)), "valves and pump off at boot")
    # AUTO with a heartbeat and a dry zone 1 -> irrigates using built-in setpoints
    P = Program(proj)
    P.w("%MW1", 1); P.w("%MW23", 800); P.w("%MW31", 900); P.w("%MW32", 500); P.w("%MW35", 600)
    P.w("%MW28", 1200); P.w("%MW29", 250)
    P.w("%MW20", 250); P.w("%MW21", 500); P.w("%MW22", 500)        # zone 1 at 25 % < 30 % default
    for k in range(40):
        P.w("%MW0", k + 1); P.w("%MW25", 1 if P.r("%QX0.3") else 0)
        P.step()
    check(P.r("%QX0.0") and P.r("%QX0.3"), "defaults (ConfigValid = 0): zone 1 + pump run below 30 %")
    check(P.r("%MW100") == 1 and P.r("%MW106") == 1, "status: ActiveZone 1, mode AUTO")
    # heartbeat stops -> OFF within 5 s
    for k in range(51):
        P.step()
    check(P.r("%QX2.5") and not P.r("%QX0.0") and not P.r("%QX0.3") and P.r("%MW106") == 0,
          "heartbeat lost: comms alarm, valve + pump off, mode 0")
    P.w("%MW0", 999); P.step()
    check(not P.r("%QX2.5") and P.r("%MW106") == 1, "heartbeat back: alarm clears, AUTO again")
    P.w("%MW18", 1)
    for k in range(60):
        P.step()
    check(not P.r("%QX2.5"), "watchdog disabled by MW18 = 1")
    # reset handshake
    P.w("%MW3", 1); P.step()
    check(P.r("%MW3") == 0, "reset register written back to 0")
    # rain counter: wrap 65530 -> 4 counts 10 tips = 2 mm; a counter reset counts 0
    P = Program(proj)
    P.w("%MW18", 1); P.w("%MW30", 65530); P.step(); P.step()
    P.w("%MW30", 4); P.step(); P.step()
    check(abs(P.r("%MW102") - 20) <= 1, f"counter wrap 65530->4 = 10 tips = 2.0 mm (got {P.r('%MW102') / 10} mm)")
    P.w("%MW30", 1); P.step(); P.step()
    check(abs(P.r("%MW102") - 20) <= 1, "counter reset 4->1 adds no rain")
    # scan counter
    c0 = P.r("%MW104"); P.step()
    check(P.r("%MW104") == (c0 + 1) % 65536, "scan counter increments")
    return fails


ANALOG = {"ActiveZone": 0.0, "ExpectedLpm": 1e-9, "RainMm24h": 1e-9, "SurplusKW": 1e-9}


def load_layout(st_file):
    """Port layout from io.json next to the ST file (water PLC), if present."""
    global U_ORDER, Y_ORDER, ANALOG
    p = os.path.join(os.path.dirname(os.path.abspath(st_file)), "io.json")
    if not os.path.exists(p):
        return
    j = json.load(open(p, encoding="utf-8"))
    U_ORDER = [(n, int(w)) for n, w in j["inputs"]]
    Y_ORDER = [(n, int(w)) for n, w in j["outputs"]]
    ANALOG = {n: 1e-9 for n in j.get("analog", [])}


def compare(gen, U, Y, tol_scale=None):
    names = y_names()
    analog = ANALOG
    if tol_scale:                                  # register outputs: allow 1 LSB of rounding
        analog = {"ActiveZone": 0.0, "ExpectedLpm": 0.1 + 1e-9, "RainMm24h": 0.1 + 1e-9, "SurplusKW": 0.01 + 1e-9}
    mism, first, changes, prev = [0] * len(names), [None] * len(names), [0] * len(names), None
    n = 0
    for k, (y, yref) in enumerate(zip(gen, Y)):
        n += 1
        for j, (a, b) in enumerate(zip(y, yref)):
            if abs(a - b) > analog.get(names[j].split("[")[0], 0):
                mism[j] += 1
                if first[j] is None:
                    first[j] = (k, a, b)
            if prev is not None and y[j] != prev[j]:
                changes[j] += 1
        prev = y
    print(f"\n{'signal':22s}{'changes':>8s}{'mismatch':>9s}  first mismatch (scan, ST, MATLAB)")
    for j, nm in enumerate(names):
        print(f"{nm:22s}{changes[j]:8d}{mism[j]:9d}  {first[j] if first[j] else ''}")
    return n, len(names), sum(mism)


def main(mode, st_file, u_csv, y_csv):
    load_layout(st_file)
    proj = Project(open(st_file, encoding="utf-8").read())
    U, Y = read_csv(u_csv), read_csv(y_csv)
    print("POUs: " + ", ".join(f"{p['kind']} {n}" for n, p in proj.pous.items()))
    if mode == "fb":
        n, m, bad = compare(run_fb(proj, U), U, Y)
        what = "PLC_Main"
        fails = []
    else:
        n, m, bad = compare(run_program(proj, U), U, Y, tol_scale=True)
        what = "OpenPLC program IrrigationMain (via Modbus registers)"
        fails = program_selftests(proj)
    if bad == 0 and not fails:
        print(f"\nST EQUIVALENT: {what}: {n} scans x {m} outputs identical to the MATLAB soft-PLC")
        return 0
    print(f"\nST MISMATCH: {bad} sample(s) differ, {len(fails)} self-test(s) failed")
    return 1


if __name__ == "__main__":
    if sys.argv[1] in ("fb", "program"):
        sys.exit(main(*sys.argv[1:5]))
    sys.exit(main("fb", *sys.argv[1:4]))      # old form: st_check.py <st> <U> <Y>
