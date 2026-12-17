"""ImpactX: export a stretch of JFEL as ImpactX element dicts.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity.
The dicts are what ImpactX's ``KnownElementsList.from_dicts`` reads; ImpactX
itself comes from conda-forge, so it is only used here if it is installed.
"""

import json
from pathlib import Path

import numpy as np
from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

P0, ELECTRON_MASS = 35e6, 0.51099895e6
output = Path("output") / "impactx"
output.mkdir(parents=True, exist_ok=True)

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)
translator.directory = str(output)

elements = translator.to_impactx(
    model="exact",  # or "paraxial" / "linear"
    energy=float(np.hypot(P0, ELECTRON_MASS)),  # total energy of the design particle [eV]
    particle="electron",
    save=True,  # also writes output/impactx/S02_L02.impactx.json
)
print(f"{len(elements)} elements; the first three:")
for element in elements[:3]:
    print(" ", json.dumps(element))

try:
    import impactx  # noqa: F401
except ImportError:
    print("ImpactX is not installed")
else:
    from laura.translator.conversion_rules.codes.impactx_conversion import lattice

    # a KnownElementsList; lattice() turns each LinearMap's R into the AMReX matrix from_dicts needs
    line = lattice(elements)
    print(f"ImpactX read {len(line)} elements")
