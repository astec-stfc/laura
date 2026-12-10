"""Xsuite: export a stretch of JFEL and track a beam through it.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity,
which takes the beam from 35 to about 118 MeV/c.
"""

import numpy as np
import xtrack as xt
from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

machine = LAURA(lattice=JFEL)

# one section from S02 to the start of S03, so Xsuite gets a single Line
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)

# the reference particle at the start: Xsuite needs it for the cavity's
# energy gain and edge focusing, and for solenoid strengths
reference = xt.Particles(mass0=xt.ELECTRON_MASS_EV, q0=-1, p0c=35e6)
line = translator.to_xsuite(beam_length=1000, particle_ref=reference, save=False)
line.build_tracker()

# a small Gaussian beam: 100 um, 10 urad, 0.1% momentum spread, 1 ps long
rng = np.random.default_rng(1)
n = 1000
particles = line.build_particles(
    x=rng.normal(0, 1e-4, n), px=rng.normal(0, 1e-5, n),
    y=rng.normal(0, 1e-4, n), py=rng.normal(0, 1e-5, n),
    zeta=rng.normal(0, 3e-4, n), delta=rng.normal(0, 1e-3, n),
)
line.track(particles)

momentum = particles.p0c * (1 + particles.delta)
print(f"{len(line.element_names)} elements, {line.get_length():.3f} m")
print(f"mean momentum at the end: {np.mean(momentum) / 1e6:.2f} MeV/c")
print(f"beam size at the end: sigma_x {np.std(particles.x) * 1e6:.1f} um, "
      f"sigma_y {np.std(particles.y) * 1e6:.1f} um")
