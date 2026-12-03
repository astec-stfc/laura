"""The element-support matrix in the docs (``Translator/support_matrix.rst``)
is up to date with the conversion tables, and says what real exports do.

Regenerate it with ``python tools/support_matrix.py``."""

import importlib.util
import re
import warnings
from pathlib import Path

import pytest

ROOT = Path(__file__).parents[1]


def _tool():
    spec = importlib.util.spec_from_file_location("support_matrix", ROOT / "tools" / "support_matrix.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def _need_codes():
    # the object codes' conversion maps import their codes
    for module in ("xtrack", "pybdsim", "ocelot", "cheetah", "wake_t"):
        pytest.importorskip(module)


def test_the_committed_matrix_is_up_to_date():
    _need_codes()
    tool = _tool()
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        assert tool.OUTPUT.read_text() == tool.render(), "run python tools/support_matrix.py"


def _exported_types(code, name, machine):
    """The element types (lower case) ``code`` writes for the element ``name``."""
    import xtrack as xt

    from laura.translator.converters.section import SectionLatticeTranslator

    translator = SectionLatticeTranslator.from_section(machine.define_section(name, name, name="X"))
    if code == "xsuite":
        reference = xt.Particles(mass0=xt.ELECTRON_MASS_EV, q0=-1, p0c=35e6)
        line = translator.to_xsuite(beam_length=1, particle_ref=reference, save=False)
        found = {type(line.element_dict[n]).__name__ for n in line.element_names}
    elif code == "ocelot":
        found = {type(e).__name__ for e in translator.to_ocelot().sequence}
    elif code == "cheetah":
        def flatten(segment):
            for element in segment.elements:
                yield from flatten(element) if hasattr(element, "elements") else [type(element).__name__]
        found = set(flatten(translator.to_cheetah()))
    else:
        text = translator.to_madx() if code == "madx" else translator.to_elegant()
        prefixes = (name.upper(), name.upper().replace("-", "_"))
        found = {
            re.split(r"[,;\s]", line.split(":", 1)[1].strip())[0]
            for line in text.splitlines()
            if line.upper().startswith(prefixes) and ":" in line
        }
    found = {f.lower() for f in found if f and not f.lower().startswith("line")}
    # the drifts around a thick element say nothing about it
    return found - {"drift"} or {"drift"}


@pytest.mark.slow
@pytest.mark.parametrize("code", ["xsuite", "ocelot", "cheetah", "madx", "elegant"])
def test_the_matrix_says_what_real_exports_do(code):
    _need_codes()
    pytest.importorskip("laura_lattices.JFEL")
    from laura_lattices import JFEL

    from laura import LAURA

    tool = _tool()
    how = {**tool.TEXT_CODES, **tool.OBJECT_CODES}
    how = dict(how.values())[code]
    machine = LAURA(lattice=JFEL)
    names = (
        machine.elements_between("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01")
        + list(machine.sections["VBC"].order)
        + list(machine.sections["FEL"].order)[:4]
    )
    examples = {}
    for name in names:
        examples.setdefault(machine.get_element(name).hardware_type, name)
    wrong = {}
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        for hardware_type, name in examples.items():
            cell = tool._cell(code, how, hardware_type).lower()
            if cell in (tool.UNSUPPORTED, tool.HANDLED):
                continue
            exported = _exported_types(code, name, machine)
            if not any(t in cell for t in exported):
                wrong[hardware_type] = (cell, sorted(exported))
    assert not wrong, f"{code}: the matrix says {wrong}; add an override in tools/support_matrix.py"
