"""Wake-T: export a laser-driven plasma stage as a Wake-T Beamline.

From laura-lattices' PLASMA collection: LWFA is a laser-driven stage (its
Plasma element has a ``laser`` block), PWFA a beam-driven one. Tracking needs a
Wake-T particle bunch; see Wake-T's documentation for building one.
"""

from laura_lattices import PLASMA

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

machine = LAURA(lattice=PLASMA)
for name in ("LWFA", "PWFA"):
    stage = machine.sections[name]
    plasma = next(machine.get_element(n) for n in stage.order if machine.get_element(n).hardware_type == "Plasma")
    driver = "laser" if plasma.laser is not None else "beam"
    beamline = SectionLatticeTranslator.from_section(stage).to_wake_t()
    print(f"{name}: {driver}-driven, {len(beamline.elements)} Wake-T elements: "
          f"{[type(e).__name__ for e in beamline.elements]}")
