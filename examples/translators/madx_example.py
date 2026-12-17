"""MAD-X (through cpymad): export a stretch of JFEL as a SEQUENCE and compute
its optics.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity.
MAD-X computes optics at a fixed energy, so the cavity here only matters for
its focusing (MAD-X does not accelerate in TWISS).
"""

from cpymad.madx import Madx
from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

P0, C = 35e6, 299792458.0  # reference momentum [eV/c]

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)

# with `beam`, the text carries BEAM, the SEQUENCE and USE, ready for MAD-X;
# without it you must issue BEAM and USE yourself
text = translator.to_madx(
    beam={"particle": "electron", "pc": P0 / 1e9},
    Brho=-P0 / C,  # signed rigidity, only for solenoid strengths
)

madx = Madx(stdout=False)
madx.input(text)
twiss = madx.twiss(betx=10, bety=10)
print(f"sequence length {madx.sequence['S02_L02'].length:.3f} m")
print(f"beta_x at the end {twiss.betx[-1]:.2f} m, beta_y {twiss.bety[-1]:.2f} m")
