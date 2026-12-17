"""FBPIC: export a beam-driven plasma stage for FBPIC.

From laura-lattices' PLASMA collection: PWFA is a beam-driven stage.
``to_fbpic`` returns the stage's plasma elements, ready for an FBPIC
simulation (its density profile, and its laser if it has one); building and
running the FBPIC ``Simulation`` is left to the caller, as SIMBA does.
"""

from laura_lattices import PLASMA

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

machine = LAURA(lattice=PLASMA)
stage = machine.sections["PWFA"]
objects = SectionLatticeTranslator.from_section(stage).to_fbpic()
for plasma in objects:
    print(f"{plasma.name}: {plasma.physical.length * 1e3:.1f} mm of plasma, "
          f"density {plasma.plasma.density:.3g} m^-3")
