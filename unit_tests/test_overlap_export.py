"""A marker inside a quad needs a negative drift: warned about by the codes given one, refused by codes that cannot
track one, and silent elsewhere."""

import warnings

import pytest

from unit_tests.helpers import quad
from laura.models.element import Marker
from laura.models.element_list import ElementList, SectionLattice
from laura.models.exceptions import LatticeError
from laura.translator.converters.section import SectionLatticeTranslator


def overlapping():
    elements = [
        quad("Q1", length=0.2, middle=[0, 0, 1.1]),
        Marker(name="M", hardware_class="Marker", machine_area="S", physical={"middle": [0, 0, 1.1]}),
        quad("Q2", length=0.2, middle=[0, 0, 2.1]),
    ]
    registry = {e.name: e for e in elements}
    section = SectionLattice(name="line", order=list(registry), elements=ElementList(elements=registry))
    return SectionLatticeTranslator.from_section(section)


def overlap_warnings(export):
    with warnings.catch_warnings(record=True) as caught:
        warnings.simplefilter("always")
        export(overlapping())
    return [str(w.message) for w in caught if "overlap" in str(w.message)]


@pytest.mark.parametrize(
    "code, export",
    [
        ("ELEGANT", lambda t: t.to_elegant()),
        ("Ocelot", lambda t: pytest.importorskip("ocelot") and t.to_ocelot()),
        ("Xsuite", lambda t: pytest.importorskip("xtrack") and t.to_xsuite(beam_length=1, save=False)),
    ],
)
def test_a_code_given_a_negative_drift_warns(code, export):
    assert overlap_warnings(export) == [f"Q1 and M overlap by 0.1 m, so {code} is given the negative drift line_drift_1"]


@pytest.mark.parametrize(
    "export",
    [
        lambda t: t.create_drifts(),  # drift lengths alone are not an export
        lambda t: t.to_bmad(),  # superimposes the marker
        lambda t: t.to_astra(),  # places by position
    ],
)
def test_codes_without_a_negative_drift_stay_quiet(export):
    assert overlap_warnings(export) == []


@pytest.mark.parametrize(
    "code, export",
    [
        ("MAD-X", lambda t: t.to_madx()),
        ("BDSIM", lambda t: pytest.importorskip("pybdsim") and t.to_bdsim()),
        ("Wake-T", lambda t: pytest.importorskip("wake_t") and t.to_wake_t()),
    ],
)
def test_codes_without_negative_drifts_refuse_an_overlap(code, export):
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        with pytest.raises(LatticeError, match=f"{code} cannot track .* Q1 and M overlap"):
            export(overlapping())


def test_elegant_still_exports_the_negative_drift():
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        assert "l = -0.1" in overlapping().to_elegant()
