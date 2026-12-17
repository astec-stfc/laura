"""ELEGANT: export a stretch of JFEL as a lattice (.lte) file.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity.
ELEGANT also needs a command (.ele) file; a minimal one is written here, and
run if ELEGANT is installed.
"""

import shutil
import subprocess
from pathlib import Path

from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

output = Path("output") / "elegant"
output.mkdir(parents=True, exist_ok=True)

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
translator = SectionLatticeTranslator.from_section(section)
translator.directory = str(output)  # field and wake files are written here

lattice = translator.to_elegant(charge=250e-12)  # a string; the line is named after the section
(output / "S02_L02.lte").write_text(lattice)

# ELEGANT's reference momentum is given in the command file, as p_central
(output / "S02_L02.ele").write_text("""\
&run_setup lattice = "S02_L02.lte", use_beamline = "S02_L02", p_central_mev = 35,
    centroid = "%s.cen", default_order = 2 &end
&run_control &end
&twiss_output matched = 0, beta_x = 10, beta_y = 10, filename = "%s.twi" &end
&bunched_beam n_particles_per_bunch = 1 &end
&track &end
""")

if shutil.which("elegant"):
    subprocess.run(["elegant", "S02_L02.ele"], cwd=output, check=True, capture_output=True)
    print(f"ELEGANT ran; its output is in {output}")
else:
    print(f"ELEGANT is not installed; the lattice is in {output / 'S02_L02.lte'}")
