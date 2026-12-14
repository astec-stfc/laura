"""With ``beam_outputs`` on, each code dumps the beam wherever it always has; off, at
none of a section's elements but the last, in every code whose lattice file decides where."""

import re
import types
import warnings

import pytest

from laura.models.element import (
    BeamArrivalMonitor,
    BeamPositionMonitor,
    Camera,
    ChargeDiagnostic,
    Marker,
    Quadrupole,
    Screen,
    WireScanner,
)
from laura.models.element_list import ElementList, SectionLattice
from laura.translator.converters.converter import translate_elements
from laura.translator.converters.section import SectionLatticeTranslator

NAMES = ["SCR", "BPM", "MRK", "WS", "BAM"]


@pytest.fixture(params=[True, False], ids=["on", "off"])
def beam_outputs(request):
    return request.param


@pytest.fixture
def section(beam_outputs):
    elements = {}
    for i, (cls, name) in enumerate(
        zip([Screen, BeamPositionMonitor, Marker, WireScanner, BeamArrivalMonitor], NAMES)
    ):
        elements[name] = cls(name=name, machine_area="T", physical={"middle": {"z": 0.5 * (i + 1)}})
    elements["Q1"] = Quadrupole(
        name="Q1", machine_area="T", physical={"middle": {"z": 3.5}, "length": 0.1},
        magnetic={"k1l": 0.1, "length": 0.1},
    )
    translator = SectionLatticeTranslator.from_section(
        SectionLattice(name="SEC", order=list(elements), elements=ElementList(elements=elements))
    )
    translator.beam_outputs = beam_outputs
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        yield translator


def test_elegant(section, beam_outputs):
    text = section.to_elegant()
    dumps = {line.split(":")[0] for line in text.splitlines() if ": watch" in line}
    assert dumps == ({"SCR", "MRK", "WS", "BAM"} if beam_outputs else set())
    assert "BPM: moni" in text


def test_the_section_end_dumps_regardless():
    """elegant has no other end-of-line dump than the last element's ``watch``."""
    elements = {
        n: Marker(name=n, machine_area="T", physical={"middle": {"z": z}})
        for n, z in (("M1", 0.5), ("END", 1.0))
    }
    translator = SectionLatticeTranslator.from_section(
        SectionLattice(name="SEC", order=list(elements), elements=ElementList(elements=elements))
    )
    translator.beam_outputs = False
    text = translator.to_elegant()
    assert "M1: marker" in text and "END: watch" in text


def test_gpt(section, beam_outputs):
    section.to_gpt(0, 3)
    assert set(section.gpt_screen_positions) - {"Q1"} == (set(NAMES) if beam_outputs else set())


def test_csrtrack(section, beam_outputs):
    section.csrtrack_headers = {
        "tracker": types.SimpleNamespace(end_time_marker="", write_csrtrack=lambda: "")
    }
    rhos = re.findall(r"rho=([\d.]+), psi=0.0, marker=screen\d+a", section.to_csrtrack())
    # plus the end screen
    assert [float(r) for r in rhos[:-1]] == ([0.5] if beam_outputs else [])


def test_csrtrack_has_one_screen_at_a_dumping_end():
    """A second, overlapping screen on the end screen is an error in CSRTrack's lattice."""
    elements = {
        n: Screen(name=n, machine_area="T", physical={"middle": {"z": z}})
        for n, z in (("M1", 0.5), ("END", 1.0))
    }
    translator = SectionLatticeTranslator.from_section(
        SectionLattice(name="SEC", order=list(elements), elements=ElementList(elements=elements))
    )
    translator.csrtrack_headers = {
        "tracker": types.SimpleNamespace(end_time_marker="", write_csrtrack=lambda: "")
    }
    rhos = re.findall(r"rho=([\d.]+), psi=0.0, marker=screen\d+a", translator.to_csrtrack())
    assert [float(r) for r in rhos] == [0.5, 1.0]


def test_opal(section, beam_outputs):
    monitors = {n for n, d in section._translate().items() if ": monitor" in d.to_opal(sval=0)}
    assert monitors == (set(NAMES) if beam_outputs else set())


def test_genesis(section, beam_outputs):
    dumped = {n for n, d in section._translate().items() if "dumpbeam = 1" in d.to_genesis(index="")}
    assert dumped == ({"SCR", "MRK", "WS"} if beam_outputs else set())


@pytest.mark.parametrize("cls", [Camera, ChargeDiagnostic])
def test_genesis_writes_unmapped_diagnostics_as_drifts(cls):
    element = translate_elements([cls(name="D", machine_area="T", physical={"middle": {"z": 0.5}})])["D"]
    assert element.to_genesis(index="") == "D: drift = {l = 0.0};\n"


def test_rftrack(section, beam_outputs):
    screens = {
        n for n, d in section._translate().items() if "rft.Screen(" in d.to_rftrack_repr("v")[0][0]
    }
    assert screens == ({"SCR", "MRK"} if beam_outputs else set())


def test_bdsim(section, beam_outputs):
    pytest.importorskip("pybdsim")
    sampled = {re.search(r"range=(\w+)", str(s)).group(1) for s in section.to_bdsim().samplers}
    assert sampled == ({"SCR", "BPM", "MRK"} if beam_outputs else set())


def test_cheetah(section, beam_outputs):
    pytest.importorskip("cheetah")
    types_ = {e.name: type(e).__name__ for e in section.to_cheetah().elements}
    assert {n for n in NAMES if types_[n] == "Screen"} == (set(NAMES) if beam_outputs else set())


def test_xsuite(section, beam_outputs):
    pytest.importorskip("xtrack")
    line = section.to_xsuite(beam_length=10, save=False)
    types_ = {n: type(e).__name__ for n, e in line.element_dict.items()}
    assert {n for n, t in types_.items() if t == "ParticlesMonitor"} == ({"SCR"} if beam_outputs else set())
    assert types_["BPM"] in {"BeamStatsMonitor", "BeamPositionMonitor"}  # the latter before xtrack has the former
