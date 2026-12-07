"""A solenoid's ``S0L`` is its integrated field [T*m]: every code turns an
electron the same way, and each import gets the field back."""

import subprocess
import warnings
from shutil import which

import numpy as np
import pytest

from laura.models.element import Solenoid
from laura.translator.converters.codes.bdsim import use_before_samplers
from unit_tests import test_ac_dipole_export as ac
from unit_tests.test_misalignment_export import section, translator

B, L, P0C, C, X0 = 1.0, 0.5, 1e9, 299792458.0, 1e-3
BRHO = -P0C / C  # p / q for an electron
K = B / (2 * BRHO)
c, s = np.cos(K * L), np.sin(K * L)
# (x, px, y, py) at the exit for x = X0 at the entrance
EXPECTED = [c * c * X0, -K * s * c * X0, -s * c * X0, K * s * s * X0]


def solenoid():
    return Solenoid(
        name="S1",
        machine_area="S",
        physical={"s": L, "length": L},
        magnetic={"length": L, "fields": {"S0L": B * L}},
    )


def test_madx_and_its_import(tmp_path):
    madx = pytest.importorskip("cpymad.madx").Madx(stdout=False)
    from laura.translator.converters.codes.madx import MadxLatticeImporter

    text = section(solenoid()).to_madx(
        beam={"particle": "electron", "pc": P0C / 1e9}, Brho=BRHO
    )
    madx.input(text)
    tw = madx.twiss(betx=1, bety=1, x=X0)
    assert [tw.x[-1], tw.px[-1], tw.y[-1], tw.py[-1]] == pytest.approx(EXPECTED)
    (tmp_path / "line.madx").write_text(text)
    imported = MadxLatticeImporter(
        source_file=str(tmp_path / "line.madx")
    ).create_laura_element_dictionary()
    assert imported["s1"].magnetic.fields.S0L == pytest.approx(B * L)


def test_madx_takes_the_rigidity_as_a_variable_read_once():
    """MAD-X evaluates a solenoid's ``ks`` as it is defined, ``:=`` or not."""
    madx = pytest.importorskip("cpymad.madx").Madx(stdout=False)
    madx.input(f"brho = {BRHO};")
    madx.input(
        section(solenoid()).to_madx(
            beam={"particle": "electron", "pc": P0C / 1e9}, Brho="brho"
        )
    )
    madx.input("brho = 1;")
    tw = madx.twiss(betx=1, bety=1, x=X0)
    assert [tw.x[-1], tw.px[-1], tw.y[-1], tw.py[-1]] == pytest.approx(EXPECTED)


def test_ocelot():
    ocelot = pytest.importorskip("ocelot")

    lattice = section(solenoid()).to_ocelot(Brho=BRHO)
    energy = np.hypot(P0C, 0.51099895e6) / 1e9
    final = ocelot.lattice_transfer_map(lattice, energy=energy) @ [X0, 0, 0, 0, 0, 0]
    assert list(final[:4]) == pytest.approx(EXPECTED, rel=1e-6)


def test_cheetah():
    cheetah = pytest.importorskip("cheetah")
    import torch

    beam = cheetah.ParticleBeam(
        particles=torch.tensor([[X0, 0, 0, 0, 0, 0, 1.0]], dtype=torch.float64),
        energy=torch.tensor(np.hypot(P0C, 0.51099895e6), dtype=torch.float64),
        species=cheetah.Species("electron"),
    )
    final = section(solenoid()).to_cheetah(Brho=BRHO).track(beam).particles[0, :4]
    assert final.tolist() == pytest.approx(EXPECTED, rel=1e-6)


def test_xsuite_and_its_import():
    xt = pytest.importorskip("xtrack")
    from laura.translator.converters.codes.xsuite import XsuiteLatticeImporter

    ref = xt.Particles(p0c=P0C, mass0=xt.ELECTRON_MASS_EV, q0=-1)
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", FutureWarning)
        native = section(solenoid()).to_xsuite(
            beam_length=1, save=False, particle_ref=ref
        )
    particles = native.build_particles(x=[X0])
    native.track(particles)
    final = [particles.x[0], particles.px[0], particles.y[0], particles.py[0]]
    assert final == pytest.approx(EXPECTED)
    imported = XsuiteLatticeImporter(line=native).create_element_dictionary()["S1"]
    assert imported.magnetic.fields.S0L == pytest.approx(B * L)


@pytest.mark.skipif(which("elegant") is None, reason="elegant is not installed")
def test_elegant_and_its_import(tmp_path):
    from laura.translator.converters.codes.elegant import ElegantLatticeImporter

    pc = P0C / 0.51099895e6
    (tmp_path / "lat.lte").write_text(
        translator(solenoid()).to_elegant() + "LN: line=(S1)\n"
    )
    (tmp_path / "beam.sdds").write_text(
        "SDDS1\n"
        + "".join(
            f"&column name={n}, units={u}, type=double &end\n"
            for n, u in (("x", "m"), ("xp", '""'), ("y", "m"), ("yp", '""'))
            + (("t", "s"), ("p", '"m$be$nc"'))
        )
        + "&data mode=ascii, no_row_counts=1 &end\n"
        + f"{X0} 0 0 0 0 {pc}\n"
    )
    (tmp_path / "run.ele").write_text(
        f"&run_setup lattice=lat.lte, use_beamline=LN, p_central={pc}, "
        "output=out.sdds &end\n&run_control &end\n"
        "&sdds_beam input=beam.sdds &end\n&track &end\n"
    )
    subprocess.run(["elegant", "run.ele"], cwd=tmp_path, check=True, capture_output=True)
    output = subprocess.run(
        ["sdds2stream", "-col=x,xp,y,yp", "out.sdds"],
        cwd=tmp_path, check=True, capture_output=True, text=True,
    ).stdout
    assert [float(v) for v in output.split()] == pytest.approx(EXPECTED, rel=1e-6)
    imported = ElegantLatticeImporter(
        source_file=str(tmp_path / "lat.lte"), beamline="LN"
    ).create_laura_element_dictionary()["S1"]
    assert imported.magnetic.fields.S0L == pytest.approx(B * L)


@pytest.mark.skipif(not ac.LIBTAO.exists(), reason="libtao is not installed")
def test_bmad_and_its_import(tmp_path):
    from laura.translator.converters.codes.bmad import BmadLatticeImporter

    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        tao = ac.TestBmadParity.parsed(tmp_path, translator(solenoid()))
        tao.cmd(f"set particle_start x = {X0}")
        orbit = tao.ele_orbit("S1")
        imported = BmadLatticeImporter(
            lattice_file=str(tmp_path / "lat.bmad"), libtao=str(ac.LIBTAO)
        ).create_laura_element_dictionary(1)["LN_1"]["S1"]
    final = [orbit["x"], orbit["px"], orbit["y"], orbit["py"]]
    assert final == pytest.approx(EXPECTED, rel=1e-6)
    assert imported.magnetic.fields.S0L == pytest.approx(B * L)


@pytest.mark.skipif(which("bdsim") is None, reason="BDSIM is not installed")
def test_bdsim(tmp_path):
    pybdsim = pytest.importorskip("pybdsim")
    pytest.importorskip("ROOT")
    from pybdsim.Beam import Beam

    beam = Beam("e-", np.hypot(P0C, 0.51099895e6) / 1e9, "reference")
    beam.SetX0(X0, unitsstring="m")
    machine = section(solenoid()).to_bdsim(beam=beam, charge_sign=-1, Brho=BRHO)
    machine.AddSampler("S1")
    machine.Write(str(tmp_path / "lat.gmad"))
    use_before_samplers(str(tmp_path / "lat.gmad"))
    subprocess.run(
        ["bdsim", "--file=lat.gmad", "--batch", "--outfile=out", "--ngenerate=1"],
        cwd=tmp_path, check=True, capture_output=True,
    )
    hit = pybdsim.Data.SamplerData(pybdsim.Data.Load(str(tmp_path / "out.root")), "S1").data
    final = [hit["x"][0], hit["xp"][0], hit["y"][0], hit["yp"][0]]
    assert final == pytest.approx(EXPECTED, rel=1e-4)


def test_normalised_codes_warn_without_the_rigidity():
    with pytest.warns(UserWarning, match="rigidity"):
        text = translator(solenoid()).to_madx()
    assert "ks" not in text


def test_bdsim_without_the_rigidity_writes_an_unpowered_solenoid():
    pytest.importorskip("pybdsim")
    with pytest.warns(UserWarning, match="rigidity"):
        machine = section(solenoid()).to_bdsim()
    assert machine.elements["S1"]["ks"] == 0.0


def test_bdsim_normalises_a_solenoid_past_a_cavity_to_the_raised_rigidity():
    """BDSIM multiplies ``ks`` by its design rigidity, raised through each
    cavity by gradient * l * cos(phase); checked against BDSIM 1.7.7 tracking."""
    pytest.importorskip("pybdsim")
    from laura.models.element import RFCavity

    cavity = RFCavity(
        name="CAV", machine_area="S",
        physical={"middle": {"z": 0.5}, "length": 1.0},
        cavity={"structure_type": "StandingWave", "frequency": 3e9, "phase": 0.0},
        simulation={"field_amplitude": 1e9},
    )
    downstream = Solenoid(
        name="S2", machine_area="S",
        physical={"middle": {"z": 1.1 + L / 2}, "length": L},
        magnetic={"length": L, "fields": {"S0L": B * L}},
    )
    machine = section(cavity, downstream).to_bdsim(Brho=BRHO)
    # the gain BDSIM's design particle takes from the slices as written
    gain = sum(
        e["gradient"] * e["l"] for n, e in machine.elements.items() if n.startswith("CAV")
    )
    assert gain == pytest.approx(1e9, rel=0.02)  # overshoots by the slices' transit time
    mc2 = 0.51099895e6
    kinetic = np.hypot(P0C, mc2) - mc2 + gain
    raised = -np.sqrt(kinetic * (kinetic + 2 * mc2)) / C
    assert machine.elements["S2"]["ks"] == pytest.approx(B / raised, rel=1e-9)


def test_xsuite_normalises_a_solenoid_past_a_cavity_to_the_raised_momentum():
    """Xsuite reads ``ks`` against the p0c a cavity's edges raised it to."""
    xt = pytest.importorskip("xtrack")
    from laura.models.element import RFCavity

    cavity = RFCavity(
        name="CAV", machine_area="S",
        physical={"middle": {"z": 0.5}, "length": 1.0},
        cavity={"structure_type": "StandingWave", "frequency": 3e9, "phase": 0.0},
        simulation={"field_amplitude": 1e9},
    )
    downstream = Solenoid(
        name="S2", machine_area="S",
        physical={"middle": {"z": 1.1 + L / 2}, "length": L},
        magnetic={"length": L, "fields": {"S0L": B * L}},
    )
    ref = xt.Particles(mass0=xt.ELECTRON_MASS_EV, q0=-1, p0c=P0C)
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        line = section(cavity, downstream).to_xsuite(1, particle_ref=ref, save=False)
    p0c = P0C + sum(
        e.Delta_p0c for e in line.elements if isinstance(e, xt.ReferenceEnergyIncrease)
    )
    assert p0c > 1.5 * P0C
    assert line["S2"].ks == pytest.approx(B / (-p0c / C), rel=1e-9)


W = 5e-3  # tanh fringes, 3W inside each end: the hard edge is L - 6W long


def mapped_solenoid(tmp_path):
    """:func:`solenoid` with an on-axis map of fringes :data:`W` wide."""
    from laura.translator.utils.fields import FieldMap
    from laura.translator.utils.fields.field_parameter import FieldParameter
    from laura.translator.utils.units import UnitValue

    z = np.linspace(0, L, 501)
    field = FieldMap()
    field.filename = str(tmp_path / "solenoid.hdf5")
    field.field_type = "1DMagnetoStatic"
    field.z = FieldParameter(name="z", value=UnitValue(z, "m"))
    bz = 0.5 * (np.tanh((z - 3 * W) / W) - np.tanh((z - L + 3 * W) / W))
    field.Bz = FieldParameter(name="Bz", value=UnitValue(bz, "T"))
    field.read = True
    mapped = solenoid()
    mapped.simulation.field_definition = field.write_field_file(code="hdf5")
    return mapped


def test_ocelot_tracks_a_field_map_solenoid_as_its_hard_edge_equivalent(tmp_path):
    """With ``field_maps`` (Ocelot >= 26) the map is tracked by Runge-Kutta, whose
    fringes turn an electron as the hard edge of the same field integral does."""
    pytest.importorskip("ocelot")
    from laura.translator.converters.magnet import ocelot_field_map_solenoid

    if ocelot_field_map_solenoid() is None:
        pytest.skip("Ocelot before 26 has no mag_field")
    from ocelot.cpbd.beam import ParticleArray
    from ocelot.cpbd.elements import Drift, Solenoid as OcelotSolenoid
    from ocelot.cpbd.magnetic_lattice import MagneticLattice
    from ocelot.cpbd.navi import Navigator
    from ocelot.cpbd.track import track as ocelot_track
    from ocelot.cpbd.transformations.second_order import SecondTM

    def track(lattice):
        p = ParticleArray(1)
        p.rparticles[:, 0] = [X0, 0, 0, 0, 0, 0]
        p.E = np.hypot(P0C, 0.51099895e6) / 1e9
        ocelot_track(lattice, p, Navigator(lattice), print_progress=False)
        return p.rparticles[:4, 0].copy()

    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        lattice = section(mapped_solenoid(tmp_path)).to_ocelot(Brho=BRHO, field_maps=True)
        (element,) = [e for e in lattice.sequence if e.id == "S1"]
        assert type(element) is ocelot_field_map_solenoid()
        hard = MagneticLattice(
            [Drift(l=3 * W), OcelotSolenoid(l=L - 6 * W, k=K), Drift(l=3 * W)], method={"global": SecondTM}
        )
        x, px, y, py = got = track(lattice)
        assert got == pytest.approx(track(hard), rel=0.02)
    assert x * py - y * px == pytest.approx(0.0, abs=1e-10)  # Larmor: no angular momentum left


def test_xsuite_tracks_a_field_map_solenoid_as_its_hard_edge_equivalent(tmp_path):
    """With ``field_maps`` an on-axis map becomes SplineBoris pieces, whose fringes
    turn an electron as the hard edge of the same field integral does."""
    xt = pytest.importorskip("xtrack")
    if not hasattr(xt, "SplineBoris"):
        pytest.skip("xtrack has no SplineBoris")
    w = W
    mapped = mapped_solenoid(tmp_path)
    ref = xt.Particles(p0c=P0C, mass0=xt.ELECTRON_MASS_EV, q0=-1)

    def track(line):
        p = line.build_particles(x=[X0])
        line.track(p)
        return np.array([p.x[0], p.px[0], p.y[0], p.py[0]])

    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        plain = section(mapped).to_xsuite(1, particle_ref=ref, save=False)
        line = section(mapped).to_xsuite(1, particle_ref=ref, save=False, field_maps=True)
    assert isinstance(plain["S1"], xt.UniformSolenoid)
    assert isinstance(line["S1"], xt.SplineBoris)
    hard = xt.Line(elements=[
        xt.Drift(length=3 * w), xt.UniformSolenoid(length=L - 6 * w, ks=B / BRHO), xt.Drift(length=3 * w),
    ])
    hard.particle_ref = ref.copy()
    x, px, y, py = got = track(line)
    assert got == pytest.approx(track(hard), rel=0.02)
    assert x * py - y * px == pytest.approx(0.0, abs=1e-10)  # Larmor: no angular momentum left
