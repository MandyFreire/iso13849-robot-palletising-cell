"""Safety functions of the cell: component data, assumptions and results."""

from plcalc.model import b10d, combine, encapsulated, mttfd_from_b10d, t10d, two_channel

DAYS_PER_YEAR = 250
SHIFTS_PER_DAY = 2

# Demands per year, from the cell description.
DOOR_OPENINGS = 4 * SHIFTS_PER_DAY * DAYS_PER_YEAR
CONTACTOR_CYCLES = 16 * DAYS_PER_YEAR  # door, light curtain, daily start, margin
RESETS = 10 * DAYS_PER_YEAR
EMERGENCY_STOPS = 52

SIEMENS_VALUES = "https://sf-ag.com/bibliothek/siemens-produkts-iso-13849-1-and-iec-62061/"
SIEMENS_ESTOP = (
    "https://cache.industry.siemens.com/dl/files/024/21064024/att_1131467/v2/"
    "21064024_E-Stop_SIL3_1500F_DOC_V7_0_1_en.pdf"
)
FDI_SHEET = (
    "https://dattech.com.vn/wp-content/uploads/2023/04/6ES71366BA010CA0_datasheet_en.pdf"
)
FDQ_SHEET = (
    "https://www.mouser.lt/datasheet/3/5917/9/6ES71366DC000CA0_datasheet_en.pdf"
)
CURTAIN_SHEET = (
    "https://www.sick.com/media/pdf/5/95/895/dataSheet_C4P-PA09031S002_1116163_en.pdf"
)
SENSOR_SHEET = (
    "https://www.sick.com/media/pdf/9/59/759/dataSheet_WLA16P-2486A100A00_1125598_en.pdf"
)
ROBOT_MANUAL = (
    "https://library.e.abb.com/public/28a8dc1e4db24112b6cf15440f61ce0b/"
    "3HAC073447%20PM%20OmniCore%20V250XT-en.pdf"
)

ESTOP_B10D = b10d(100_000, 0.20)
CONTACTOR_B10D = b10d(1_000_000, 0.73)
RESET_B10D = 100_000  # assumption: conservative generic value, no datasheet value found

DOOR_SWITCH = encapsulated(
    "Door switch 3SE6315", "4", "e", 2.70e-10, SIEMENS_VALUES)
LIGHT_CURTAIN = encapsulated(
    "Light curtain deTec4", "4", "e", 1.53e-8, CURTAIN_SHEET)
PLC_CPU = encapsulated(
    "CPU 1512SP F-1 PN with PROFIsafe", "4", "e", 2.00e-9, SIEMENS_VALUES)
PLC_INPUT = encapsulated("F-DI 8x24VDC HF", "4", "e", 1.00e-9, FDI_SHEET)
PLC_OUTPUT = encapsulated("F-DQ 8x24VDC/0.5A PP HF", "4", "e", 2.00e-9, FDQ_SHEET)
ROBOT_STOP = encapsulated(
    "OmniCore V250XT protective stop", "3", "d", 1.88e-7, ROBOT_MANUAL)
ROBOT_ESTOP = encapsulated(
    "OmniCore V250XT emergency stop input", "3", "d", 1.88e-7, ROBOT_MANUAL)
ROBOT_ENABLE = encapsulated(
    "OmniCore V250XT enabling device", "3", "d", 1.88e-7, ROBOT_MANUAL)
ROBOT_SPEED = encapsulated(
    "OmniCore V250XT tool speed supervision", "3", "d", 1.88e-7, ROBOT_MANUAL)

# Channels of the subsystems below are identical, so no symmetrisation is needed.
MUTING_SENSORS = two_channel(
    "Muting sensors 2 x WLA16P", "3", mttfd=690, dc=0.90, ccf=75,
    test_interval_hours=1, source=SENSOR_SHEET)
ESTOP_BUTTON = two_channel(
    "Emergency stop 3SU1, 2 NC contacts", "4",
    mttfd=mttfd_from_b10d(ESTOP_B10D, EMERGENCY_STOPS), dc=0.99, ccf=70,
    test_interval_hours=168, source=SIEMENS_ESTOP)
RESET_BUTTON = two_channel(
    "Reset button, NO and NC contacts", "3",
    mttfd=mttfd_from_b10d(RESET_B10D, RESETS), dc=0.90, ccf=70,
    test_interval_hours=24, source="Assumption")
CONTACTORS = two_channel(
    "Contactors 2 x 3RT2 in series", "4",
    mttfd=mttfd_from_b10d(CONTACTOR_B10D, CONTACTOR_CYCLES), dc=0.99, ccf=75,
    test_interval_hours=24, source=SIEMENS_ESTOP)

PLC = (PLC_INPUT, PLC_CPU, PLC_OUTPUT)

# Each safety function stops two separate hazards, so each is calculated twice:
# "a" ends in the robot controller, "b" in the conveyor and dispenser contactors.
SAFETY_FUNCTIONS = {
    "SF1a": ("Door open stops the robot", "d", (DOOR_SWITCH, *PLC, ROBOT_STOP)),
    "SF1b": ("Door open stops the conveyors", "d", (DOOR_SWITCH, *PLC, CONTACTORS)),
    "SF2a": ("Light curtain stops the robot", "d",
             (LIGHT_CURTAIN, MUTING_SENSORS, *PLC, ROBOT_STOP)),
    "SF2b": ("Light curtain stops the conveyors", "d",
             (LIGHT_CURTAIN, MUTING_SENSORS, *PLC, CONTACTORS)),
    "SF3a": ("Emergency stop of the robot", "d", (ESTOP_BUTTON, *PLC, ROBOT_ESTOP)),
    "SF3b": ("Emergency stop of the conveyors", "d", (ESTOP_BUTTON, *PLC, CONTACTORS)),
    "SF4a": ("Enabling device stops the robot", "d", (ROBOT_ENABLE,)),
    "SF4b": ("Reduced speed limit of the robot", "d", (ROBOT_SPEED,)),
    "SF5a": ("Restart prevention of the robot", "d", (RESET_BUTTON, *PLC, ROBOT_STOP)),
    "SF5b": ("Restart prevention of the conveyors", "d", (RESET_BUTTON, *PLC, CONTACTORS)),
}


def results():
    """Rows of (id, description, PLr, PFH, PL)."""
    rows = []
    for key, (text, required, chain) in SAFETY_FUNCTIONS.items():
        pfh, level = combine(chain)
        rows.append((key, text, required, pfh, level))
    return rows


def replacement_years():
    """T10D of each wearing component, to compare with the 20-year mission time."""
    return {
        "Emergency stop button": t10d(ESTOP_B10D, EMERGENCY_STOPS),
        "Reset button": t10d(RESET_B10D, RESETS),
        "Contactors": t10d(CONTACTOR_B10D, CONTACTOR_CYCLES),
    }
