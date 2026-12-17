"""ASTRA: export a stretch of JFEL as an ASTRA input file.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity.
ASTRA tracks through field maps: LAURA writes each cavity's map next to the
input file, in ASTRA's format. The run settings (&NEWRUN and the like) come
from the translator's ``astra_headers``.
"""

from pathlib import Path

from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

output = Path("output") / "astra"
output.mkdir(parents=True, exist_ok=True)

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)
translator.directory = str(output)  # the cavity's field map is written here

text = translator.to_astra()
(output / "S02_L02.in").write_text(text)
print(f"wrote {output / 'S02_L02.in'} and {sorted(p.name for p in output.iterdir() if p.suffix != '.in')}")
print("namelists:", sorted({line.split()[0] for line in text.splitlines() if line.startswith("&")}))
