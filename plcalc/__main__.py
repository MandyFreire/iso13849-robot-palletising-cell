"""Print the results as Markdown tables: python -m plcalc"""

from plcalc.cell import SAFETY_FUNCTIONS, replacement_years, results


def report():
    lines = ["| ID | Function | PLr | PFH (1/h) | PL | Largest contributor |",
             "| --- | --- | --- | --- | --- | --- |"]
    for key, text, required, pfh, level in results():
        top = max(SAFETY_FUNCTIONS[key][2], key=lambda s: s.pfh)
        lines.append(f"| {key} | {text} | {required} | {pfh:.2e} | {level} "
                     f"| {top.name} ({top.pfh / pfh:.0%}) |")
    unique = {s.name: s for _, _, chain in SAFETY_FUNCTIONS.values() for s in chain}
    lines += ["", "| Subsystem | Category | MTTFD per channel (y) | DC | PFH (1/h) | PL |",
              "| --- | --- | --- | --- | --- | --- |"]
    for s in unique.values():
        own = s.dc > 0
        lines.append(f"| {s.name} | {s.category} | {f'{s.mttfd:.0f}' if own else 'declared'} "
                     f"| {f'{s.dc:.0%}' if own else 'declared'} | {s.pfh:.2e} | {s.pl} |")
    lines += ["", "| Wearing component | T10D (years) |", "| --- | --- |"]
    lines += [f"| {name} | {years:.0f} |" for name, years in replacement_years().items()]
    return "\n".join(lines)


if __name__ == "__main__":
    print(report())
