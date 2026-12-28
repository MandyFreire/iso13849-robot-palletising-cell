"""Write codesys/visualization.json: python -m tools.build_layout

The file lists every element of the screen with its position, colours and the
PLC variable that drives it. Variables are relative to PLC_PRG.
"""

import json
from pathlib import Path

OUTPUT = Path(__file__).resolve().parent.parent / "codesys" / "visualization.json"
BACKGROUND, PANEL, LINE = "#14202B", "#1E2D3A", "#5C7285"
TEXT, QUIET, BELT, WOOD, CARTON = "#F2F5F7", "#9FB1C0", "#2C3E4D", "#8A6A45", "#D9A866"
GREEN, RED, AMBER, BLUE = "#2EB872", "#E5484D", "#F5A524", "#3B9EFF"

elements = []


def add(kind, x, y, w, h, **options):
    """Options: fill, frame, frame_width, text, size, bold, align, color,
    alarm (BOOL variable), alarm_fill, hidden (BOOL variable), move_x, move_y,
    rotate (degrees), center, text_variable, tap or toggle (BOOL variable)."""
    elements.append({"id": f"E{len(elements) + 1:02}", "type": kind,
                     "x": x, "y": y, "w": w, "h": h, **options})


def label(x, y, w, text, size=14, color=QUIET, **options):
    add("label", x, y, w, size + 8, text=text, size=size, color=color, **options)


def build():
    elements.clear()
    # Robot reach, behind everything else
    add("ellipse", 350, 180, 260, 260, frame=LINE, frame_width=1)
    # Header
    label(24, 14, 620, "Robot palletising cell", 24, TEXT, bold=True)
    for text, fill, hidden in (("RUNNING", GREEN, "fbView.xNotRunning"),
                               ("ENABLED, PRESS START", AMBER, "fbView.xNotReady"),
                               ("STOPPED", RED, "fbView.xNotStopped")):
        add("rectangle", 880, 14, 380, 40, fill=fill, text=text, size=18, bold=True,
            align="center", color="#0B141B", hidden=hidden)

    # Conveyors
    add("rectangle", 40, 200, 380, 44, fill=BELT, frame=LINE)
    add("rectangle", 330, 392, 520, 80, fill=BELT, frame=LINE)
    add("rectangle", 300, 392, 60, 80, fill=PANEL, frame=LINE)
    label(40, 172, 160, "Carton infeed")
    label(292, 476, 80, "Pallets", align="center")
    label(700, 476, 150, "Pallet exit", align="right")
    add("rectangle", 0, 207, 30, 30, fill=CARTON, frame="#8A6330",
        move_x="fbProcess.iInfeedX", hidden="fbProcess.xInfeedEmpty")
    # Pallet with six cartons
    add("rectangle", 400, 400, 90, 64, fill=WOOD, frame="#5B4429",
        move_x="fbProcess.iPalletOffset")
    for n in range(6):
        add("rectangle", 403 + 29 * (n % 3), 403 + 30 * (n // 3), 26, 27, fill=CARTON,
            frame="#8A6330", move_x="fbProcess.iPalletOffset",
            hidden=f"fbView.axNoCarton[{n + 1}]")

    # Fence, sides interrupted by the infeed, the exit and the door
    for x, y, w, h in ((220, 90, 420, 6), (220, 90, 6, 104), (220, 250, 6, 314), (634, 90, 6, 296),
                       (634, 478, 6, 86), (220, 558, 30, 6), (350, 558, 290, 6)):
        add("rectangle", x, y, w, h, fill=TEXT)
    # Guard door: closed, then open
    add("rectangle", 250, 556, 100, 10, fill=GREEN, hidden="fbView.xSF1Trip")
    add("rectangle", 246, 562, 10, 60, fill=RED, hidden="xDoorOk")
    label(250, 530, 100, "Door", align="center")
    # Muting sensors and light curtain
    for x, name in ((537, "xSensor1"), (587, "xSensor2")):
        add("rectangle", x, 382, 6, 10, fill=LINE, alarm=name, alarm_fill=AMBER)
        add("rectangle", x, 472, 6, 10, fill=LINE, alarm=name, alarm_fill=AMBER)
    label(510, 484, 110, "Muting sensors", 13, align="center")
    for fill, hidden in ((GREEN, "fbView.xNoBeam"), (AMBER, "fbView.xNoMuting"),
                         (RED, "fbView.xNoInterruption")):
        add("rectangle", 634, 386, 8, 92, fill=fill, hidden=hidden)
    label(650, 362, 110, "Light curtain", 13)

    # Robot
    add("rectangle", 480, 302, 130, 16, fill="#F28C38", rotate="fbProcess.lrArmAngle",
        center=[480, 310])
    add("ellipse", 452, 282, 56, 56, fill="#F28C38", frame="#0B141B", frame_width=2,
        alarm="fbView.xNotStopped", alarm_fill="#F28C38")
    add("ellipse", 470, 300, 20, 20, fill=RED, alarm="xRobotEnable", alarm_fill=GREEN)
    add("rectangle", -15, -15, 30, 30, fill=CARTON, frame="#8A6330",
        move_x="fbProcess.iGripperX", move_y="fbProcess.iGripperY",
        hidden="fbProcess.xGripperEmpty")
    add("ellipse", -8, -8, 16, 16, fill="#0B141B", frame=TEXT, frame_width=2,
        move_x="fbProcess.iGripperX", move_y="fbProcess.iGripperY")

    # Person: shoulders and head
    add("ellipse", -18, -10, 36, 20, fill=BLUE, move_x="fbPerson.iX", move_y="fbPerson.iY")
    add("ellipse", -9, -9, 18, 18, fill="#FFE1C4", move_x="fbPerson.iX", move_y="fbPerson.iY")

    # Safety functions
    tiles = (("SF1", "Guard door", "fbView.xSF1Trip", "fbView.sSF1"),
             ("SF2", "Light curtain and muting", "fbView.xSF2Trip", "fbView.sSF2"),
             ("SF3", "Emergency stop", "fbView.xSF3Trip", "fbView.sSF3"),
             ("SF4", "Enabling device", None, "fbView.sSF4"),
             ("SF5", "Reset and restart", "fbView.xSF5Trip", "fbView.sSF5"))
    for n, (key, name, trip, state) in enumerate(tiles):
        y = 72 + 68 * n
        add("rectangle", 880, y, 380, 60, fill=PANEL)
        if trip:
            add("rectangle", 880, y, 10, 60, fill=GREEN, alarm=trip, alarm_fill=RED)
        else:
            add("rectangle", 880, y, 10, 60, fill=LINE)
        label(904, y + 18, 50, key, 18, TEXT, bold=True)
        label(960, y + 8, 290, name, 14)
        label(960, y + 29, 290, "", 17, TEXT, text_variable=state)
        add("rectangle", 877, y - 3, 386, 66, frame=TEXT, frame_width=2,
            hidden=f"fbView.axNoFocus[{n + 1}]")
    add("rectangle", 880, 414, 380, 30, fill=AMBER, text="CONTACTOR FEEDBACK FAULT", size=15,
        bold=True, align="center", color="#0B141B", hidden="fbView.xNoFault")

    # Buttons
    buttons = (("RESET", "tap", "xResetButton", "xReset", BLUE),
               ("START", "tap", "xStartButton", "xStart", GREEN),
               ("E-STOP", "toggle", "xEstopReleased", "fbView.xSF3Trip", RED),
               ("DOOR", "toggle", "xPersonToDoor", "fbView.xSF1Trip", RED),
               ("PERSON AT EXIT", "toggle", "xPersonToExit", "fbPerson.xInCurtain", RED),
               ("WELD", "toggle", "xContactorWelded", "xWelded", AMBER),
               ("AUTOMATIC", "toggle", "xAutomatic", "xAutomatic", GREEN),
               ("OVERRIDE", "tap", "xOverrideButton", "xOverrideButton", AMBER),
               ("DEMO", "toggle", "xDemo", "xDemo", GREEN))
    for n, (text, action, variable, lamp, color) in enumerate(buttons):
        add("button", 880 + 129 * (n % 3), 454 + 52 * (n // 3), 122, 44, fill=BELT, frame=LINE,
            text=text, size=13, bold=True, align="center", color=TEXT, alarm=lamp,
            alarm_fill=color, **{action: variable})

    # Caption
    add("rectangle", 24, 626, 1236, 78, fill=PANEL)
    label(44, 632, 1196, "", 20, BLUE, bold=True, text_variable="fbDemo.sTitle")
    label(44, 664, 1196, "", 20, TEXT, text_variable="fbDemo.sCaption")
    return json.dumps({"name": "Cell", "width": 1280, "height": 720,
                       "background": BACKGROUND, "font": "Segoe UI",
                       "elements": elements}, indent=1) + "\n"


if __name__ == "__main__":
    OUTPUT.write_text(build(), encoding="utf-8")
    print(len(elements), "elements")
