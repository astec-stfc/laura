"""PALS: export a stretch of JFEL as a PALS lattice document.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity, as
one branch of a ``*.pals.yaml`` file. A multipass layout exports with
``MachineLayoutTranslator.to_pals_multipass``.
"""

from pathlib import Path

from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

output = Path("output") / "pals"
output.mkdir(parents=True, exist_ok=True)

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)

text = translator.to_pals(particle="electron")
(output / "S02_L02.pals.yaml").write_text(text)
print(f"wrote {output / 'S02_L02.pals.yaml'} ({len(text.splitlines())} lines)")
