"""Bmad: export a stretch of JFEL as a standalone Bmad lattice file.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity.
The file runs in Tao (or any Bmad program) without further edits.
"""

from pathlib import Path

import numpy as np
from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

P0, ELECTRON_MASS = 35e6, 0.51099895e6
output = Path("output") / "bmad"
output.mkdir(parents=True, exist_ok=True)

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)
translator.directory = str(output)  # field-map sidecars are written here

# Bmad's energy at the start is the section's reference_energy, written as
# beginning[e_tot]; a section cut out of a machine may not carry one
translator.reference_energy = float(np.hypot(P0, ELECTRON_MASS))  # total energy [eV]
text = translator.to_bmad(particle="electron")
(output / "S02_L02.bmad").write_text(text)
print(f"wrote {output / 'S02_L02.bmad'}:")
print("\n".join(text.splitlines()[:6]))

try:
    from pytao import Tao
except ImportError:
    Tao = None
if Tao is not None:
    try:
        tao = Tao(f"-lat {output / 'S02_L02.bmad'} -noplot")
    except Exception as error:  # pytao imports, but cannot find Bmad's libtao
        print(f"Tao did not start ({error}); the lattice is in {output}")
    else:
        print(f"Tao loaded it; energy at the end: {tao.lat_list('end', 'ele.e_tot')[0] / 1e6:.2f} MeV")
