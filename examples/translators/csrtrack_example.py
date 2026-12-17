"""CSRTrack: export JFEL's bunch compressor (VBC) as a CSRTrack input file.

CSRTrack is for short sections with coherent synchrotron radiation, such as a
chicane. Its input carries the run settings as well as the lattice, so the
translator needs headers first: the particles to read, the CSR forces, the
step control, when to stop, and what to write. SIMBA sets these from the
beam; here they are set by hand.
"""

from pathlib import Path

from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.codes.csrtrack import (
    CsrTrackForces,
    CsrTrackMonitor,
    CsrTrackParticles,
    CsrTrackTracker,
    CsrTrackTrackStep,
)
from laura.translator.converters.section import SectionLatticeTranslator

output = Path("output") / "csrtrack"
output.mkdir(parents=True, exist_ok=True)

machine = LAURA(lattice=JFEL)
vbc = machine.sections["VBC"]  # four dipoles, a collimator and a screen
translator = SectionLatticeTranslator.from_section(vbc)
translator.directory = str(output)

start, end = vbc.order[0], vbc.order[-1]
translator.csrtrack_headers = {
    # the starting particles, as an ASTRA file you supply
    "particles": CsrTrackParticles(
        particle_definition=start, format="astra", array="#file{\nname=" + start + ".astra\n}"
    ),
    "forces": CsrTrackForces(type="projected"),  # 1D CSR; "csr_g_to_p" for 3D
    "track_step": CsrTrackTrackStep(),
    "tracker": CsrTrackTracker(end_time_marker="screen1a"),  # stop at the screen
    "monitor": CsrTrackMonitor(name=end + ".fmt2"),
}
text = translator.to_csrtrack()
(output / "csrtrk.in").write_text(text)
print(f"wrote {output / 'csrtrk.in'} ({len(text.splitlines())} lines)")
