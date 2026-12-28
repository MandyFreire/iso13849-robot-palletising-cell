"""Build the PLCopenXML file that CODESYS imports: python -m tools.build_plcopen"""

import re
import xml.etree.ElementTree as ET
from pathlib import Path

from tools.st import ARRAY, UNITS, load

OUTPUT = Path(__file__).resolve().parent.parent / "codesys" / "palletising_cell.xml"
NAMESPACE = "http://www.plcopen.org/xml/tc6_0200"
XHTML = "http://www.w3.org/1999/xhtml"
CREATED = "2026-12-28T00:00:00"
SECTIONS = {"VAR_INPUT": "inputVars", "VAR_OUTPUT": "outputVars",
            "VAR": "localVars", "VAR CONSTANT": "localVars"}


def add_type(parent, name):
    if array := ARRAY.fullmatch(name):
        node = ET.SubElement(parent, "array")
        ET.SubElement(node, "dimension", lower=array[1], upper=array[2])
        add_type(ET.SubElement(node, "baseType"), array[3])
    elif string := re.fullmatch(r"STRING\((\d+)\)", name):
        ET.SubElement(parent, "string", length=string[1])
    elif name.startswith("FB_"):
        ET.SubElement(parent, "derived", name=name)
    else:
        ET.SubElement(parent, name)


def add_text(parent, tag, text):
    ET.SubElement(ET.SubElement(parent, tag), "xhtml", xmlns=XHTML).text = text


def add_unit(parent, unit):
    kind = {"FUNCTION_BLOCK": "functionBlock", "PROGRAM": "program"}[unit.kind]
    pou = ET.SubElement(parent, "pou", name=unit.name, pouType=kind)
    interface = ET.SubElement(pou, "interface")
    for section, variables in unit.sections:
        constant = {"constant": "true"} if section.endswith("CONSTANT") else {}
        group = ET.SubElement(interface, SECTIONS[section], constant)
        for v in variables:
            node = ET.SubElement(group, "variable", name=v.name)
            add_type(ET.SubElement(node, "type"), v.type)
            if v.initial:
                ET.SubElement(ET.SubElement(node, "initialValue"), "simpleValue",
                              value=v.initial)
            if v.comment:
                add_text(node, "documentation", v.comment)
    add_text(interface, "documentation", unit.comment)
    add_text(ET.SubElement(pou, "body"), "ST", unit.body)


def build():
    project = ET.Element("project", xmlns=NAMESPACE)
    ET.SubElement(project, "fileHeader", companyName="", productName="Palletising cell",
                  productVersion="1.0", creationDateTime=CREATED)
    content = ET.SubElement(project, "contentHeader", name="Palletising cell")
    coordinates = ET.SubElement(content, "coordinateInfo")
    for language in ("fbd", "ld", "sfc"):
        ET.SubElement(ET.SubElement(coordinates, language), "scaling", x="1", y="1")
    types = ET.SubElement(project, "types")
    ET.SubElement(types, "dataTypes")
    pous = ET.SubElement(types, "pous")
    for name in UNITS:
        add_unit(pous, load(name))
    ET.SubElement(ET.SubElement(project, "instances"), "configurations")
    ET.indent(project)
    return '<?xml version="1.0" encoding="utf-8"?>\n' + ET.tostring(project, "unicode") + "\n"


if __name__ == "__main__":
    OUTPUT.write_text(build(), encoding="utf-8")
    print(OUTPUT)
