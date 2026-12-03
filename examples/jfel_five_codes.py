"""One lattice, five codes: the same stretch of JFEL in Xsuite, Ocelot,
Cheetah, Bmad and ELEGANT, compared.

JFEL S02 -> L02: five quadrupoles, four correctors and the 4 m L02 cavity,
which takes the beam from 35 to about 118 MeV/c. Each code starts from the
same Twiss parameters (beta = 10 m, alpha = 0 in both planes) and reports the
beta functions and the reference energy at the end. Bmad and ELEGANT are
skipped when they are not installed.

    pip install "laura-lattices @ git+https://github.com/astec-stfc/laura-lattices@v0.1.4"
"""

import shutil
import subprocess
from pathlib import Path

import numpy as np
from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

P0 = 35e6  # reference momentum at the start [eV/c]
ELECTRON_MASS, C = 0.51099895e6, 299792458.0
E0 = float(np.hypot(P0, ELECTRON_MASS))  # total energy at the start [eV]
BETA = 10.0  # starting beta in both planes [m], with alpha = 0
output = Path("output") / "five_codes"
output.mkdir(parents=True, exist_ok=True)

machine = LAURA(lattice=JFEL)
section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")


def translator():
    """A fresh translator for each code, writing its files to ``output``."""
    t = SectionLatticeTranslator.from_section(section)
    t.directory = str(output)
    return t


def xsuite():
    import xtrack as xt

    reference = xt.Particles(mass0=ELECTRON_MASS, q0=-1, p0c=P0)
    line = translator().to_xsuite(beam_length=1, particle_ref=reference, save=False)
    line.build_tracker()
    start = line.element_names[0]
    tw = line.twiss(start=start, end="_end_point",
                    init=xt.TwissInit(betx=BETA, bety=BETA, element_name=start))
    # the reference momentum rises at each ReferenceEnergyIncrease
    p_end = P0 + sum(e.Delta_p0c for e in line.elements if isinstance(e, xt.ReferenceEnergyIncrease))
    return tw.betx[-1], tw.bety[-1], np.hypot(p_end, ELECTRON_MASS)


def ocelot():
    from ocelot import Twiss, twiss

    lattice = translator().to_ocelot(Brho=-P0 / C)
    end = twiss(lattice, Twiss(beta_x=BETA, beta_y=BETA, E=E0 / 1e9))[-1]
    return end.beta_x, end.beta_y, end.E * 1e9


def cheetah():
    import torch
    from cheetah import ParameterBeam

    f64 = {"dtype": torch.float64}  # LAURA builds Cheetah elements in double precision
    beam = ParameterBeam.from_twiss(
        beta_x=torch.tensor(BETA, **f64), alpha_x=torch.tensor(0.0, **f64),
        emittance_x=torch.tensor(1e-9, **f64),
        beta_y=torch.tensor(BETA, **f64), alpha_y=torch.tensor(0.0, **f64),
        emittance_y=torch.tensor(1e-9, **f64),
        energy=torch.tensor(E0, **f64), **f64,
    )
    out = translator().to_cheetah(Brho=-P0 / C).track(beam)
    return float(out.beta_x), float(out.beta_y), float(out.energy)


def bmad():
    from pytao import Tao

    t = translator()
    t.reference_energy = E0  # written as beginning[e_tot]
    text = t.to_bmad(particle="electron") + f"beginning[beta_a] = {BETA}\nbeginning[beta_b] = {BETA}\n"
    (output / "S02_L02.bmad").write_text(text)
    tao = Tao(f"-lat {output / 'S02_L02.bmad'} -noplot")
    get = lambda attribute: tao.lat_list("end", attribute)[0]  # noqa: E731
    return get("ele.a.beta"), get("ele.b.beta"), get("ele.e_tot")


def elegant():
    import sdds

    if not shutil.which("elegant"):
        raise ImportError("elegant is not on the PATH")
    (output / "S02_L02.lte").write_text(translator().to_elegant())
    (output / "S02_L02.ele").write_text(f"""\
&run_setup lattice = "S02_L02.lte", use_beamline = "S02_L02", p_central_mev = {P0 / 1e6} &end
&twiss_output matched = 0, beta_x = {BETA}, beta_y = {BETA}, filename = "%s.twi" &end
&run_control &end
&bunched_beam &end
&track &end
""")
    subprocess.run(["elegant", "S02_L02.ele"], cwd=output, check=True, capture_output=True)
    twi = sdds.SDDS(0)
    twi.load(str(output / "S02_L02.twi"))
    column = lambda name: twi.columnData[twi.columnName.index(name)][0]  # noqa: E731
    p_end = column("pCentral0")[-1] * ELECTRON_MASS  # pCentral is beta * gamma
    return column("betax")[-1], column("betay")[-1], np.hypot(p_end, ELECTRON_MASS)


print(f"{'code':10s} {'beta_x [m]':>11s} {'beta_y [m]':>11s} {'energy [MeV]':>13s}")
for code in (xsuite, ocelot, cheetah, bmad, elegant):
    try:
        beta_x, beta_y, energy = code()
    except Exception as error:
        if code not in (bmad, elegant):  # pip-installable: a failure is a real one
            raise
        print(f"{code.__name__:10s} skipped (not installed, or cannot start): {error}")
        continue
    print(f"{code.__name__:10s} {beta_x:11.3f} {beta_y:11.3f} {energy / 1e6:13.3f}")
