"""The beam distribution is dumped at screens, markers and wire scanners, never at a
BPM, and with ``beam_outputs`` off at none of them, in every code whose lattice file
decides where."""

import re
import types
import warnings

import pytest

from laura.models.element import (
    BeamPositionMonitor,
    Marker,
    Quadrupole,
    Screen,
    WireScanner,
)
from laura.models.element_list import ElementList, SectionLattice
from laura.translator.converters.section import SectionLatticeTranslator

DUMPS = {"SCR", "MRK", "WS"}


@pytest.fixture(params=[True, False], ids=["on", "off"])
def beam_outputs(request):
    return request.param


@pytest.fixture
def section(beam_outputs):
    elements = {}
    for i, (cls, name) in enumerate(
        [(Screen, "SCR"), (BeamPositionMonitor, "BPM"), (Marker, "MRK"), (WireScanner, "WS")]
    ):
        elements[name] = cls(name=name, machine_area="T", physical={"middle": {"z": 0.5 * (i + 1)}})
    elements["Q1"] = Quadrupole(
        name="Q1", machine_area="T", physical={"middle": {"z": 2.5}, "length": 0.1},
        magnetic={"k1l": 0.1, "length": 0.1},
    )
    translator = SectionLatticeTranslator.from_section(
        SectionLattice(name="SEC", order=list(elements), elements=ElementList(elements=elements))
    )
    translator.beam_outputs = beam_outputs
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        yield translator


def expected(beam_outputs):
    return DUMPS if beam_outputs else set()


def test_elegant(section, beam_outputs):
    text = section.to_elegant()
    assert {line.split(":")[0] for line in text.splitlines() if ": watch" in line} == expected(beam_outputs)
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
    assert set(section.gpt_screen_positions) - {"Q1"} == expected(beam_outputs)


def test_csrtrack(section, beam_outputs):
    section.csrtrack_headers = {
        "tracker": types.SimpleNamespace(end_time_marker="", write_csrtrack=lambda: "")
    }
    rhos = re.findall(r"rho=([\d.]+), psi=0.0, marker=screen\d+a", section.to_csrtrack())
    # plus the end screen
    assert [float(r) for r in rhos[:-1]] == ([0.5, 1.5, 2.0] if beam_outputs else [])


@pytest.mark.parametrize("cls", [Marker, Screen])
def test_csrtrack_has_one_screen_at_a_dumping_end(cls):
    """A second, overlapping screen on the end screen is an error in CSRTrack's lattice."""
    elements = {
        n: cls(name=n, machine_area="T", physical={"middle": {"z": z}})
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
    assert monitors == expected(beam_outputs)


def test_genesis(section, beam_outputs):
    dumped = {n for n, d in section._translate().items() if "dumpbeam = 1" in d.to_genesis(index="")}
    assert dumped == expected(beam_outputs)


def test_rftrack(section, beam_outputs):
    screens = {
        n for n, d in section._translate().items() if "rft.Screen(" in d.to_rftrack_repr("v")[0][0]
    }
    assert screens == expected(beam_outputs)


def test_bdsim(section, beam_outputs):
    pytest.importorskip("pybdsim")
    sampled = {re.search(r"range=(\w+)", str(s)).group(1) for s in section.to_bdsim().samplers}
    assert sampled == expected(beam_outputs)


def test_cheetah(section, beam_outputs):
    pytest.importorskip("cheetah")
    types_ = {e.name: type(e).__name__ for e in section.to_cheetah().elements}
    assert {n for n, t in types_.items() if t == "Screen"} == expected(beam_outputs)
    assert types_["BPM"] == "BPM"


def test_xsuite(section, beam_outputs):
    pytest.importorskip("xtrack")
    line = section.to_xsuite(beam_length=10, save=False)
    types_ = {n: type(e).__name__ for n, e in line.element_dict.items()}
    assert {n for n, t in types_.items() if t == "ParticlesMonitor"} == expected(beam_outputs)
    assert types_["BPM"] in {"BeamStatsMonitor", "BeamPositionMonitor"}  # the latter before xtrack has the former
