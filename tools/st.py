"""Read the Structured Text sources and run them in Python.

Covers only the language subset used in codesys/src. It checks the logic; it
does not replace the CODESYS compiler.
"""

import math
import re
from dataclasses import dataclass, field
from pathlib import Path

SOURCES = Path(__file__).resolve().parent.parent / "codesys" / "src"
# Order in which the units depend on each other.
UNITS = ("FB_TwoChannel", "FB_ResetButton", "FB_Muting", "FB_SafetyCell",
         "FB_CellSimulation", "FB_Check", "PRG_Tests", "FB_Person", "FB_Process", "FB_Demo",
         "FB_View", "PLC_PRG")

VARIABLE = re.compile(r"(\w+)\s*:\s*(.+?)(?:\s*:=\s*(.+?))?;\s*(?:\(\*\s*(.*?)\s*\*\))?$")
ARRAY = re.compile(r"ARRAY\[(\d+)\.\.(\d+)\] OF (.+)")
TOKEN = re.compile(r"'[^']*'|:=|<>|<=|>=|\d+\.\d+|[\w.]+|\S")
WORDS = {"AND": "and", "OR": "or", "NOT": "not", "TRUE": "True", "FALSE": "False",
         "<>": "!=", "=": "==", "MAX": "max", "MIN": "min", "LREAL_TO_DINT": "round",
         "LREAL_TO_INT": "round", "TIME_TO_LREAL": "float", "TIME": "_clock",
         "SIN": "_sin", "COS": "_cos"}
DEFAULTS = {"BOOL": False, "LREAL": 0.0, "INT": 0, "DINT": 0, "TIME": 0}


@dataclass
class Variable:
    name: str
    type: str
    initial: str | None
    comment: str | None


@dataclass
class Unit:
    kind: str
    name: str
    comment: str
    sections: list = field(default_factory=list)   # (section name, [Variable])
    body: str = ""


def load(name):
    text = (SOURCES / f"{name}.st").read_text(encoding="utf-8")
    kind, declared = re.match(r"(FUNCTION_BLOCK|PROGRAM) (\w+)", text).groups()
    assert declared == name
    comment = re.search(r"\(\*\s*(.*?)\s*\*\)", text, re.S).group(1)
    unit = Unit(kind, name, re.sub(r"\s+", " ", comment))
    end = 0
    for match in re.finditer(r"^(VAR\w*(?: CONSTANT)?)\n(.*?)^END_VAR\n", text, re.S | re.M):
        variables = []
        for line in match[2].splitlines():
            if re.fullmatch(r"\s*\(\*.*\*\)\s*", line):
                continue
            parsed = VARIABLE.fullmatch(line.strip())
            if not parsed:
                raise SyntaxError(f"{name}: {line}")
            variables.append(Variable(*parsed.groups()))
        unit.sections.append((match[1], variables))
        end = match.end()
    unit.body = text[end:text.rindex(f"END_{kind}")].strip()
    return unit


def _expression(code, names):
    out = []
    for token in TOKEN.findall(code):
        root = token.split(".")[0]
        if token in WORDS:
            out.append(WORDS[token])
        elif root in UNITS:                      # a program called by another one
            out.append(f"_programs[{root!r}]")
        elif root in names:
            out.append(f"self.{token}")
        elif re.match(r"[\d'(),+\-*/<>\[\].]", token):
            out.append(token)
        else:
            raise NameError(f"unknown name {token!r} in {code!r}")
    return " ".join(out).replace("] .", "].").replace(" [", "[")


def _split_arguments(text):
    parts, depth, start = [], 0, 0
    for i, char in enumerate(text):
        depth += (char == "(") - (char == ")")
        if char == "," and depth == 0:
            parts.append(text[start:i])
            start = i + 1
    return [p for p in parts + [text[start:]] if p.strip()]


def _statements(body):
    """Split into statements; control keywords end at THEN, DO or ELSE."""
    code = re.sub(r"\(\*.*?\*\)", " ", body, flags=re.S)
    pattern = r"\s*(IF\b.*?\bTHEN|ELSIF\b.*?\bTHEN|ELSE\b|FOR\b.*?\bDO|END_IF;?|END_FOR;?|[^;]+;)"
    position = 0
    while code[position:].strip():
        match = re.compile(pattern, re.S).match(code, position)
        if not match:
            raise SyntaxError(code[position:position + 60])
        yield re.sub(r"\s+", " ", match[1])
        position = match.end()


def _translate(unit):
    names = {v.name for _, variables in unit.sections for v in variables}
    lines, depth = ["def _run(self):"], 1

    def add(text, level):
        lines.append("    " * level + text)

    for s in _statements(unit.body):
        if s.startswith("IF "):
            add(f"if {_expression(s[3:-5], names)}:", depth)
            depth += 1
        elif s.startswith("ELSIF "):
            add(f"elif {_expression(s[6:-5], names)}:", depth - 1)
        elif s == "ELSE":
            add("else:", depth - 1)
        elif s.startswith("FOR "):
            name, first, last = re.fullmatch(r"FOR (\w+) := (.+) TO (.+) DO", s).groups()
            add(f"for self.{name} in range({_expression(first, names)}, "
                f"{_expression(last, names)} + 1):", depth)
            depth += 1
        elif s.rstrip(";") in ("END_IF", "END_FOR"):
            depth -= 1
        elif call := re.fullmatch(r"(\w+(?:\[\w+\])?)\((.*)\);", s):
            arguments = [a.split(":=", 1) for a in _split_arguments(call[2])]
            text = ", ".join(f"{k.strip()}={_expression(v, names)}" for k, v in arguments)
            add(f"{_expression(call[1], names)}({text})", depth)
        else:
            target, value = s.rstrip(";").split(":=", 1)
            add(f"{_expression(target, names)} = {_expression(value, names)}", depth)
    assert depth == 1, unit.name
    return "\n".join(lines)


def _initial(variable, classes):
    array = ARRAY.fullmatch(variable.type)
    if array:
        first, last, base = int(array[1]), int(array[2]), array[3]
        element = Variable("", base, None, None)
        return {i: _initial(element, classes) for i in range(first, last + 1)}
    if variable.type in classes:
        return classes[variable.type]()
    if variable.type.startswith("STRING"):
        return ""
    if variable.initial is None:
        return DEFAULTS[variable.type]
    return {"TRUE": True, "FALSE": False}.get(variable.initial) \
        if variable.type == "BOOL" else float(variable.initial)


def _make_class(unit, classes, programs, clock):
    scope = {"_programs": programs, "_clock": clock, "_sin": math.sin, "_cos": math.cos}
    exec(_translate(unit), scope)                # only the sources in this repository
    inputs = {v.name for section, variables in unit.sections
              if section == "VAR_INPUT" for v in variables}

    def __init__(self):
        for _, variables in unit.sections:
            for v in variables:
                setattr(self, v.name, _initial(v, classes))

    def __call__(self, **arguments):
        if not arguments.keys() <= inputs:
            raise TypeError(f"{unit.name}: not inputs: {arguments.keys() - inputs}")
        self.__dict__.update(arguments)
        self._run()

    return type(unit.name, (), {
        "__init__": __init__, "__call__": __call__, "_run": scope["_run"]})


def compile_units(clock=lambda: 0):
    """Python classes for every unit. The clock returns milliseconds."""
    classes, programs = {}, {}
    for name in UNITS:
        unit = load(name)
        classes[name] = _make_class(unit, classes, programs, clock)
        if unit.kind == "PROGRAM":
            programs[name] = classes[name]()
    return classes
