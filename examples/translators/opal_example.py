"""OPAL: export a stretch of JFEL as an OPAL input file.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity.
OPAL's input carries its run settings as well as the lattice, so the
translator needs six headers first: option, distribution, field solver, beam,
track and run. SIMBA sets these from the beam; here they are set by hand.
"""

from pathlib import Path

import numpy as np
from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.codes.opal import (
    OpalBeam,
    OpalDistribution,
    OpalFieldSolver,
    OpalOption,
    OpalRun,
    OpalTrack,
)
from laura.translator.converters.section import SectionLatticeTranslator

P0, ELECTRON_MASS = 35e6, 0.51099895e6  # [eV/c], [eV]
N = 1000  # macroparticles
output = Path("output") / "opal"
output.mkdir(parents=True, exist_ok=True)

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)
translator.directory = str(output)  # field maps are written here

translator.opal_headers = {
    "option": OpalOption(),
    # OPAL reads its starting particles from this file, which you supply
    "distribution": OpalDistribution(input_particle_definition='"S02_L02_beam.opal"'),
    "fieldsolver": OpalFieldSolver(npart=N, space_charge_mode="False"),
    "beam": OpalBeam(PC=P0 / 1e9, NPART=N, CHARGE=-1, PARTICLE="ELECTRON", BCURRENT=1.0),
    "track": OpalTrack(DT=1e-12, MAXSTEPS=100000, LINE="S02_L02", ZSTOP=0.0),  # ZSTOP is set on export
    "run": OpalRun(),
}
kinetic = (np.hypot(P0, ELECTRON_MASS) - ELECTRON_MASS) / 1e6  # [MeV], for dipole fields
text = translator.to_opal(energy=kinetic)
(output / "S02_L02.in").write_text(text)
print(f"wrote {output / 'S02_L02.in'} ({len(text.splitlines())} lines)")
