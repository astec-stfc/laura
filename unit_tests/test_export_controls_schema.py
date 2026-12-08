"""A default (uncollapsed) ``export_machine`` writes a tree that loads back on
its own: each element's controls schema is copied in, and referred to from the
element's own file, where references resolve.

Before, the reference was written as the loader held it (relative to the
lattice root when read from a summary file) and the schema was copied only
with ``collapse_schema``, so a saved JFEL failed to reload."""

import yaml

from laura import LAURA
from laura.exporters.yaml_exporter import export_machine

SCHEMA = {"variables": {"READI": {"dtype": "float", "identifier": "{name}:READI",
                                  "protocol": "CA", "type": "statistical", "units": "A"}}}
QUAD = {
    "name": "Q1", "hardware_class": "Magnet", "hardware_type": "Quadrupole", "machine_area": "A",
    "physical": {"length": 0.1, "middle": {"x": 0.0, "y": 0.0, "z": 1.0}},
    "magnetic": {"length": 0.1, "k1l": 0.5},
}


def _write(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(yaml.safe_dump(data))


def _machine(root, element_list):
    _write(root / "sections.yaml", {"sections": {"A": ["Q1"]}})
    _write(root / "layouts.yaml", {"default_layout": "line", "layouts": {"line": ["A"]}})
    return LAURA(element_list=str(element_list), section=str(root / "sections.yaml"),
                 layout=str(root / "layouts.yaml"))


def _reloads(machine, out):
    export_machine(path=str(out), machine=machine, overwrite=True)
    reloaded = LAURA(element_list=str(out), section=str(out / "_sections.yaml"),
                     layout=str(out / "_layouts.yaml"))
    variables = reloaded.get_element("Q1").controls.variables
    assert variables["READI"].identifier == "Q1:READI"
    assert (out / "Magnet" / "Quadrupole" / "_schema.yaml").exists()


def test_per_element_files_with_a_local_schema(tmp_path):
    src = tmp_path / "src"
    _write(src / "Magnet" / "Quadrupole" / "_schema.yaml", SCHEMA)
    _write(src / "Magnet" / "Quadrupole" / "Q1.yaml", {**QUAD, "controls": {"schema": "_schema.yaml"}})
    _reloads(_machine(tmp_path, src), tmp_path / "out")


def test_a_summary_file_with_a_root_relative_schema(tmp_path):
    src = tmp_path / "src"
    _write(src / "Magnet" / "Quadrupole" / "_schema.yaml", SCHEMA)
    ref = {"schema": "Magnet/Quadrupole/_schema.yaml"}
    _write(src / "summary.yaml", {"Q1": {**QUAD, "controls": ref}})
    _reloads(_machine(tmp_path, src / "summary.yaml"), tmp_path / "out")
