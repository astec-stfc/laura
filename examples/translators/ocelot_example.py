"""Ocelot: export a stretch of JFEL as a MagneticLattice and track a beam
through it.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity,
which takes the beam from 35 to about 118 MeV/c.
"""

import numpy as np
from laura_lattices import JFEL
from ocelot import ParticleArray, track
from ocelot.cpbd.navi import Navigator

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

P0, ELECTRON_MASS, C = 35e6, 0.51099895e6, 299792458.0

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)
lattice = translator.to_ocelot(Brho=-P0 / C)  # Brho only normalises solenoids

# Ocelot carries the energy on the beam, not the lattice
rng = np.random.default_rng(1)
n = 1000
beam = ParticleArray(n=n)
beam.E = np.hypot(P0, ELECTRON_MASS) / 1e9  # total energy [GeV]
beam.rparticles[:] = 0.0
beam.rparticles[0] = rng.normal(0, 1e-4, n)  # x
beam.rparticles[1] = rng.normal(0, 1e-5, n)  # x'
beam.rparticles[2] = rng.normal(0, 1e-4, n)  # y
beam.rparticles[3] = rng.normal(0, 1e-5, n)  # y'
beam.q_array[:] = 1e-15
track(lattice, beam, Navigator(lattice), print_progress=False)

print(f"{len(lattice.sequence)} elements, {lattice.totalLen:.3f} m")
print(f"energy at the end {beam.E * 1e3:.2f} MeV")
print(f"beam size at the end: sigma_x {np.std(beam.x()) * 1e6:.1f} um, "
      f"sigma_y {np.std(beam.y()) * 1e6:.1f} um")
