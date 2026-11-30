"""GPT: export a stretch of JFEL as a GPT input file.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity.
GPT needs a licence, so the input file is written but not run. The header
(beam, tracking settings) comes from the translator's ``gpt_headers``.
"""

from pathlib import Path

from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

P0, C = 35e6, 299792458.0  # reference momentum [eV/c]
output = Path("output") / "gpt"
output.mkdir(parents=True, exist_ok=True)

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)
translator.directory = str(output)  # field maps (GDF) are written here

start = section.elements.elements[section.order[0]].physical.start.z
end = section.elements.elements[section.order[-1]].physical.end.z
text = translator.to_gpt(
    startz=start, endz=end,
    Brho=-P0 / C,  # rigidity at the start; raised after each cavity by an estimate of its gain
    charge_sign=-1,
)
(output / "S02_L02.in").write_text(text)
print(f"wrote {output / 'S02_L02.in'} ({len(text.splitlines())} lines) and "
      f"{sorted(p.name for p in output.iterdir() if p.suffix != '.in')}")
