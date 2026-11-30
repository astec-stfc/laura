"""BDSIM: export a stretch of JFEL to gmad, and run it if BDSIM is installed.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity,
which takes the beam from 35 to about 118 MeV/c.
"""

import shutil
import subprocess
from pathlib import Path

import numpy as np
from laura_lattices import JFEL
from pybdsim.Beam import Beam

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

ELECTRON_MASS, C = 0.51099895e6, 299792458.0
P0 = 35e6  # reference momentum at the start [eV/c]
output = Path("output") / "bdsim"
output.mkdir(parents=True, exist_ok=True)

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)
translator.directory = str(output)

# BDSIM reads the design energy from the beam; the bunch here is a pencil
# beam on the reference orbit
beam = Beam("e-", np.hypot(P0, ELECTRON_MASS) / 1e9, "reference")

machine_gmad = translator.to_bdsim(
    beam=beam,
    charge_sign=-1,  # BDSIM tracks with the real charge: flip k for electrons
    Brho=-P0 / C,  # signed rigidity at the start, for solenoid strengths
    save=True,  # writes S02_L02.gmad (and its component files) to output/bdsim
)
print(f"{len(machine_gmad.elements)} BDSIM elements "
      f"(the cavity is written as synchronous slices), samplers at every marker")

if shutil.which("bdsim"):
    subprocess.run(
        ["bdsim", "--file=S02_L02.gmad", "--batch", "--outfile=S02_L02", "--ngenerate=10"],
        cwd=output, check=True, capture_output=True,
    )
    print(f"BDSIM output: {output / 'S02_L02.root'}")
else:
    print(f"BDSIM is not installed; the lattice is in {output}")
