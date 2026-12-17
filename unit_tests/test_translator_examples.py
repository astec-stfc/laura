"""Run the examples the docs show (``examples/getting_started.py`` and every
``examples/translators/*_example.py``), so that they keep working. Each runs
in a scratch directory; an example is skipped when its code's Python package
(or laura-lattices, for JFEL) is missing."""

import runpy
import warnings
from pathlib import Path

import pytest

ROOT = Path(__file__).parents[1] / "examples"
EXAMPLES = [
    ROOT / "getting_started.py",
    ROOT / "jfel_five_codes.py",  # skips Bmad and ELEGANT itself when they are missing
    *sorted((ROOT / "translators").glob("*_example.py")),
]
# the Python modules each example cannot run without; the others only write files
NEEDS = {
    "bdsim": ("pybdsim",),
    "cheetah": ("cheetah",),
    "fbpic": ("fbpic", "laura_lattices.PLASMA"),
    "jfel_five_codes": ("cheetah", "ocelot", "xtrack"),
    "madx": ("cpymad",),
    "ocelot": ("ocelot",),
    "rftrack": ("RF_Track",),
    "wake_t": ("wake_t", "laura_lattices.PLASMA"),
    "xsuite": ("xtrack",),
}


@pytest.mark.slow
@pytest.mark.parametrize("example", EXAMPLES, ids=lambda p: p.stem)
def test_example_runs(example, tmp_path, monkeypatch):
    pytest.importorskip("laura_lattices.JFEL")
    for module in NEEDS.get(example.stem.removesuffix("_example"), ()):
        pytest.importorskip(module)
    monkeypatch.chdir(tmp_path)
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        runpy.run_path(str(example), run_name="__main__")
