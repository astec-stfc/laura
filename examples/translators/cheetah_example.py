"""Cheetah: export a stretch of JFEL as a Segment and track a beam through it.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity,
which takes the beam from 35 to about 118 MeV/c.
"""

import numpy as np
import torch
from cheetah import ParticleBeam
from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

P0, ELECTRON_MASS, C = 35e6, 0.51099895e6, 299792458.0

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)
segment = translator.to_cheetah(Brho=-P0 / C)  # Brho only normalises solenoids

# Cheetah carries the energy on the beam, not the lattice. LAURA builds the
# elements in double precision, so the beam must be float64 too
f64 = {"dtype": torch.float64}
beam = ParticleBeam.from_parameters(
    num_particles=1000,
    sigma_x=torch.tensor(1e-4, **f64), sigma_px=torch.tensor(1e-5, **f64),
    sigma_y=torch.tensor(1e-4, **f64), sigma_py=torch.tensor(1e-5, **f64),
    energy=torch.tensor(float(np.hypot(P0, ELECTRON_MASS)), **f64),  # total energy [eV]
    **f64,
)
out = segment.track(beam)

print(f"{len(segment.elements)} elements, {float(segment.length):.3f} m")
print(f"energy at the end {float(out.energy) / 1e6:.2f} MeV")
print(f"beam size at the end: sigma_x {float(out.sigma_x) * 1e6:.1f} um, "
      f"sigma_y {float(out.sigma_y) * 1e6:.1f} um")
