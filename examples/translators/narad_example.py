"""NARAD: export a stretch of JFEL as a NARAD instance.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity, as
one beamline of a ``*.narad.yaml`` file. At the layout level ``to_narad``
writes the whole layout as one file.
"""

from pathlib import Path

from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

output = Path("output") / "narad"
output.mkdir(parents=True, exist_ok=True)

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)

text = translator.to_narad(particle="electron")
(output / "S02_L02.narad.yaml").write_text(text)
print(f"wrote {output / 'S02_L02.narad.yaml'} ({len(text.splitlines())} lines)")
