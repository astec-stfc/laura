"""Slipstream: export a stretch of JFEL as Slipstream element records.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity.
``to_slipstream`` returns plain records, drifts included, from which the
Slipstream tracking package builds its own elements; Slipstream itself is not
needed to make them.
"""

from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)

records = translator.to_slipstream()
print(f"{len(records)} records; the first five:")
for record in records[:5]:
    print(f"  {record.name:28s} {record.hardware_type:20s} {record.length:.4f} m")
