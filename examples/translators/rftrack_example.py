"""RF-Track: export a stretch of JFEL as a Lattice and track a bunch through it.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity,
which takes the beam from 35 to about 118 MeV/c. RF-Track is under a CERN
licence: install it yourself with ``pip install rf_track``.
"""

from pathlib import Path

import numpy as np
import RF_Track as rft
from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

P0 = 35.0  # reference momentum at the start [MeV/c]
ELECTRON_MASS = 0.51099895  # [MeV]
output = Path("output") / "rftrack"
output.mkdir(parents=True, exist_ok=True)

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)
translator.directory = str(output)

# the momentum is only used by dipoles; save writes output/rftrack/S02_L02.rftrack.py, a script
# that rebuilds the lattice with only RF_Track and numpy
lattice = translator.to_rftrack(momentum=P0 * 1e6, save=True)

# a bunch of 1000 electrons: x [mm], x' [mrad], y [mm], y' [mrad], t [mm/c], P [MeV/c]
rng = np.random.default_rng(1)
n = 1000
phase_space = np.column_stack([
    rng.normal(0, 0.1, n), rng.normal(0, 0.01, n),
    rng.normal(0, 0.1, n), rng.normal(0, 0.01, n),
    rng.normal(0, 0.3, n), P0 * (1 + rng.normal(0, 1e-3, n)),
])
bunch = rft.Bunch6d(ELECTRON_MASS, 1e-15 / 1.602176634e-19, -1, phase_space)
lattice.autophase(bunch)  # RF-Track phases each cavity to the reference particle
out = lattice.track(bunch)

momentum = out.get_phase_space("%P")[:, 0]
print(f"lattice length {lattice.get_length():.3f} m; standalone script {output / 'S02_L02.py'}")
print(f"mean momentum at the end: {np.mean(momentum):.2f} MeV/c")
