"""Write the element-support matrix in the docs from LAURA's conversion tables.

    python tools/support_matrix.py            # rewrite docs/source/Translator/support_matrix.rst
    python tools/support_matrix.py --check    # exit 1 if the file is out of date

For each beamline element type and each code: what the element becomes (the
code's element or class), *drift* when it is written as a drift, a dash when
the code reports it as unsupported, or a tick for a code whose translator
handles each element itself. It needs every code's Python package installed
(``.[full]``), so it is run by hand, and ``unit_tests/test_support_matrix.py``
fails when the committed file no longer matches the tables.
"""

import argparse
import importlib
import sys
import warnings
from pathlib import Path

OUTPUT = Path(__file__).parents[1] / "docs" / "source" / "Translator" / "support_matrix.rst"
DRIFT, UNSUPPORTED, HANDLED = "*drift*", "--", "✓"
DRIFT_NAMES = {"drift", "drif", "edrift"}

TEXT_CODES = {  # column title -> (code, how the type is looked up)
    "ELEGANT": ("elegant", "named"),
    "MAD-X": ("madx", "named"),
    "Bmad": ("bmad", "named"),
    "OPAL": ("opal", "mapped"),
    "Genesis": ("genesis", "named"),
    "PALS": ("pals", "mapped"),
    "ASTRA": ("astra", "handled"),
    "GPT": ("gpt", "handled"),
    "CSRTrack": ("csrtrack", "handled"),
}
OBJECT_CODES = {
    "Xsuite": ("xsuite", "class"),
    "BDSIM": ("bdsim", "class"),
    "Ocelot": ("ocelot", "class"),
    "Cheetah": ("cheetah", "class"),
    "Wake-T": ("wake_t", "class"),
    "RF-Track": ("rftrack", "builder"),
    "ImpactX": ("impactx", "builder"),
    "Slipstream": ("slipstream", "handled"),
}


# Cells a category translator decides itself, from the element's attributes or
# its own rules, rather than from the type tables; checked against real JFEL
# exports by unit_tests/test_support_matrix.py
BY_SHAPE = "by shape"
OVERRIDES = {
    ("elegant", "Aperture"): f"``rcol``/``ecol``, {BY_SHAPE}",
    ("elegant", "Collimator"): f"``rcol``/``ecol``, {BY_SHAPE}",
    ("elegant", "Wiggler"): "``cwiggler``",
    ("madx", "Aperture"): f"``rcollimator``/``ecollimator``, {BY_SHAPE}",
    ("madx", "Collimator"): f"``rcollimator``/``ecollimator``, {BY_SHAPE}",
    ("xsuite", "Aperture"): f"``LimitRect``/``LimitEllipse``, {BY_SHAPE}",
    ("xsuite", "Collimator"): f"``LimitRect``/``LimitEllipse``, {BY_SHAPE}",
    **{
        ("xsuite", t): "``ParticlesMonitor``; ``Marker`` with ``beam_outputs`` off"
        for t in ("Screen", "Marker", "WireScanner")
    },
    ("bdsim", "Aperture"): "``RCol``/``ECol``; *drift* with no material",
    ("bdsim", "Collimator"): "``RCol``/``ECol``; *drift* with no material",
    ("bdsim", "RFCavity"): "``RFCavity``, in slices",
    ("cheetah", "Collimator"): "``Aperture``, with a drift",
    ("ocelot", "Combined_Corrector"): "``Hcor`` + ``Vcor``",
}


def _unsupported(code):
    try:
        module = importlib.import_module(f"laura.translator.converters.codes.{code}")
    except ImportError:
        return set()
    return set(getattr(module, f"{code}_unsupported", ()))


def _cell(code, how, hardware_type):
    """What ``hardware_type`` becomes in ``code``, as the translator decides it."""
    from laura.translator import converters

    if hardware_type in _unsupported(code):
        return UNSUPPORTED
    if (code, hardware_type) in OVERRIDES:
        return OVERRIDES[(code, hardware_type)]
    if how == "handled":
        return HANDLED
    if how in ("named", "mapped"):
        rules = getattr(converters, f"type_conversion_rules_{code}")
        if how == "mapped":  # unmapped types become drifts
            name = rules.get(hardware_type)
            if name is None:
                return DRIFT
        else:  # the mapped name, or the type's own, if the code has such an element
            name = rules.get(hardware_type, hardware_type)
            if name.lower() not in getattr(converters, f"elements_{code}"):
                return DRIFT
        return DRIFT if name.lower() in DRIFT_NAMES else f"``{name}``"
    rules = getattr(
        importlib.import_module(f"laura.translator.conversion_rules.codes.{code}_conversion"),
        f"{code}_conversion_rules",
    )
    if hardware_type not in rules:
        return DRIFT
    if how == "builder":  # builder functions, not classes
        return HANDLED
    name = rules[hardware_type].__name__
    return DRIFT if name.lower() in DRIFT_NAMES else f"``{name}``"


def _table(title, codes, types):
    lines = [
        f".. list-table:: {title}",
        "   :header-rows: 1",
        "   :stub-columns: 1",
        "   :class: sticky-table",  # first column and header stay in view (_static/custom.css)
        "",
        "   * - Element",
        *[f"     - {column}" for column in codes],
    ]
    for hardware_type in types:
        lines.append(f"   * - ``{hardware_type}``")
        lines += [f"     - {_cell(code, how, hardware_type)}" for code, how in codes.values()]
    return "\n".join(lines)


def render():
    from laura.models.element import ELEMENT_REGISTRY, PhysicalBaseElement

    types = sorted(
        name for name, cls in ELEMENT_REGISTRY.items()
        if isinstance(cls, type) and issubclass(cls, PhysicalBaseElement)
    )
    return "\n\n".join([
        ".. Generated by tools/support_matrix.py from LAURA's conversion tables: do not edit.",
        _table("Codes that read text files", TEXT_CODES, types),
        _table("Codes built as Python objects", OBJECT_CODES, types),
    ]) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--check", action="store_true", help="only check that the file is up to date")
    args = parser.parse_args()
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        text = render()
    if args.check:
        if not OUTPUT.exists() or OUTPUT.read_text() != text:
            print(f"{OUTPUT} is out of date: run python tools/support_matrix.py")
            return 1
        return 0
    OUTPUT.write_text(text)
    print(f"wrote {OUTPUT}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
