"""Converters agree on their defaults (issue #87)."""

import inspect
import math

import pytest

from laura.models.constants import speed_of_light
from laura.models.element_list import ElementList, SectionLattice
from laura.translator.converters.fanout import ContainerTranslator
from laura.translator.converters.layout import MachineLayoutTranslator
from laura.translator.converters.model import MachineModelTranslator
from laura.translator.converters.section import SectionLatticeTranslator
from laura.translator.utils.reference import reference_momentum
from unit_tests.helpers import quad


def exporters(cls):
    return [(name, fn) for name, fn in inspect.getmembers(cls, inspect.isfunction) if name.startswith("to_")]


@pytest.mark.parametrize("cls", [SectionLatticeTranslator, ContainerTranslator])
def test_no_exporter_writes_a_file_unless_asked(cls):
    saving = {
        name: inspect.signature(fn).parameters["save"].default
        for name, fn in exporters(cls)
        if "save" in inspect.signature(fn).parameters
    }
    assert saving and all(default is False for default in saving.values()), saving


@pytest.mark.parametrize("cls", [SectionLatticeTranslator, MachineLayoutTranslator, MachineModelTranslator])
def test_optional_arguments_are_keyword_only(cls):
    positional = {
        name: p.name
        for name, fn in exporters(cls)
        for p in inspect.signature(fn).parameters.values()
        if p.kind is p.POSITIONAL_OR_KEYWORD and p.default is not p.empty
    }
    assert positional == {}


PER_SECTION = {
    "to_bdsim": {"beam"},  # a pybdsim Beam belongs to one run, not every section
    "to_genesis": {"split_element", "chicanes"},  # containers build Genesis from elements, not section.to_genesis
}


MOMENTUM = ("Brho", "momentum", "energy", "particle")


@pytest.mark.parametrize("cls", [SectionLatticeTranslator, ContainerTranslator])
def test_every_exporter_that_needs_a_momentum_takes_it_the_same_way(cls):
    needs = {"to_elegant", "to_ocelot", "to_cheetah", "to_madx", "to_bdsim", "to_gpt", "to_opal", "to_rftrack",
             "to_rftrack_volume", "to_impactx"}
    for name, fn in exporters(cls):
        if name in needs:
            assert set(MOMENTUM) <= set(inspect.signature(fn).parameters), name


ELECTRON = 0.51099895e6  # [eV]
P = 100e6  # [eV/c]


@pytest.mark.parametrize("given", [{"Brho": -P / speed_of_light}, {"momentum": P}, {"energy": math.hypot(P, ELECTRON)}])
def test_brho_momentum_and_energy_give_the_same_reference(given):
    ref = reference_momentum(**given)
    assert ref.brho == pytest.approx(-P / speed_of_light)  # negative for an electron
    assert ref.momentum == pytest.approx(P)
    assert ref.energy == pytest.approx(math.hypot(P, ELECTRON))


def test_a_positron_has_a_positive_rigidity():
    assert reference_momentum(momentum=P, particle="positron").brho == pytest.approx(P / speed_of_light)


def test_only_one_momentum_at_a_time():
    with pytest.raises(ValueError, match="at most one"):
        reference_momentum(Brho=1.0, energy=P)


def test_energy_is_total_so_an_old_pc_in_mev_is_refused():
    with pytest.raises(ValueError, match="rest energy"):
        reference_momentum(energy=35.0)


def test_falls_back_on_the_section_energy_only_when_asked():
    assert reference_momentum() is None
    assert reference_momentum(fallback_energy=1e9).energy == pytest.approx(1e9)
    assert reference_momentum(momentum=P, fallback_energy=1e9).momentum == pytest.approx(P)


def translator(reference_energy=1e9):
    t = SectionLatticeTranslator.from_section(SectionLattice(
        name="line", order=["Q"], elements=ElementList(elements={"Q": quad()})
    ))
    t.reference_energy = reference_energy
    return t


def test_rftrack_leaves_p_q_to_autophase_without_a_momentum():
    t = translator()
    assert math.isnan(t._rftrack_p_q(None, None, None, None, None))
    assert t._rftrack_p_q(None, None, P, None, None) == pytest.approx(-P / 1e6)  # [MV/c], signed


def test_p_q_still_works_but_is_deprecated():
    with pytest.warns(FutureWarning, match="P_Q is deprecated"):
        assert translator()._rftrack_p_q(-100.0, None, None, None, None) == -100.0
    with pytest.warns(FutureWarning), pytest.raises(ValueError):
        translator()._rftrack_p_q(-100.0, None, P, None, None)


@pytest.mark.parametrize("cls", [MachineLayoutTranslator, MachineModelTranslator])
def test_containers_pass_on_every_section_argument(cls):
    section = dict(exporters(SectionLatticeTranslator))
    for name, fn in exporters(cls):
        if name not in section:
            continue
        missing = set(inspect.signature(section[name]).parameters) - set(inspect.signature(fn).parameters)
        assert missing <= PER_SECTION.get(name, set()), (name, missing)
