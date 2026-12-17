import glob
import logging
import os
import shutil
from typing import Literal, Optional, Union
from warnings import warn

import yaml

from ..importers.yaml_loader import (
    COMBINED_SCHEMAS_KEY,
    COMBINED_TEMPLATES_KEY,
    INHERIT_KEYS,
    NON_INHERITED_FIELDS,
    RawFileNamespace,
    _strip_non_inherited,
    collapse_controls_schema,
    collect_template_filenames,
    get_controls_schema_variables,
    resolve_controls_schema_path,
    resolve_inheritance,
)
from ..models.element import PhysicalElement
from ..models.element_list import (
    _SECTION_METADATA,
    MachineModel,
    SectionLattice,
    expand_section_order,
)
from ..models.magnetic import MagneticElement
from ..translator.utils.fields import FieldMap
from ..utils.controls_schema_extract import extract_schemas as _extract_schemas
from .yaml_tidy import externalise_shared_fields, family_templates, rounded

_log = logging.getLogger("laura.exporter.yaml")

PositionMode = Literal["global", "s", "reference", "sequential"]

_ABUT_TOLERANCE = 1e-9

_FIELD_SLOTS = ("field_definition", "wakefield_definition")


def _externalise_fields(ele, directory: str | None):
    """Write out any field the element carries as samples rather than as a name.

    Returns a shallow copy of *ele* holding the file names; the caller's model
    keeps its samples.
    """
    simulation = getattr(ele, "simulation", None)
    if simulation is None or directory is None:
        return ele
    written = {}
    for slot in _FIELD_SLOTS:
        value = getattr(simulation, slot, None)
        if not isinstance(value, FieldMap) or not value.read or not value.filename:
            continue
        sidecar = value.model_copy()
        sidecar.filename = os.path.abspath(
            os.path.join(directory, os.path.basename(value.filename))
        )
        path = sidecar.write_field_file(code="hdf5", location=sidecar.filename)
        replacement = FieldMap(field_type=value.field_type)
        replacement.filename = path or sidecar.filename
        written[slot] = replacement
    if not written:
        return ele
    return ele.model_copy(update={"simulation": simulation.model_copy(update=written)})


def _find_schema(lookup, schema_ref: str, schema_root: Union[str, None], ele):
    """``lookup(schema_ref, base_dir)``, trying the flat schema root before the
    legacy per-element directory layout; raises the last `FileNotFoundError`."""
    base_dirs = (
        (None,)
        if schema_root is None
        else (schema_root, os.path.join(schema_root, ele.subdirectory))
    )
    for base_dir in base_dirs:
        try:
            return lookup(schema_ref, base_dir)
        except FileNotFoundError as exc:
            error = exc
    raise error


def _export_roots(
    machine,
    collapse_schema: bool,
    schema_root: Union[str, None],
    collapse_inheritance: bool,
    template_root: Union[str, None],
) -> tuple:
    """`schema_root` and `template_root`, each defaulting to
    `machine.element_list` when that is a path and the matching collapse is
    on, and the template namespace (or ``None``)."""
    element_list = getattr(machine, "element_list", None)
    if isinstance(element_list, str):
        if collapse_schema and schema_root is None:
            schema_root = element_list
        if collapse_inheritance and template_root is None:
            template_root = element_list
    namespace = _template_namespace(template_root) if collapse_inheritance else None
    return schema_root, template_root, namespace


def represent_tuple(dumper, data):
    return dumper.represent_sequence("tag:yaml.org,2002:seq", data)


yaml.add_representer(tuple, represent_tuple)


class _ExportDumper(getattr(yaml, "CDumper", yaml.Dumper)):
    """``yaml.Dumper`` with libyaml's emitter where PyYAML has it: the same text,
    written in about half the time, which on a 5k-element machine is seconds."""


# the Python Dumper's own tables, shared rather than copied, so a representer
# registered on it later (simba registers one for dict) applies here too
_ExportDumper.yaml_representers = yaml.Dumper.yaml_representers
_ExportDumper.yaml_multi_representers = yaml.Dumper.yaml_multi_representers


def _clean_export_data(data: dict, ele: PhysicalElement) -> dict:
    """Remove computed / internal fields and restore essential identification fields
    that may have been stripped by exclude_defaults."""
    # --- Essential identification fields (have subclass-level defaults) ---
    data["hardware_type"] = ele.hardware_type
    data["hardware_class"] = ele.hardware_class

    # --- Computed fields on PhysicalElement ---
    if "physical" in data and isinstance(data["physical"], dict):
        data["physical"].pop("_physical_angle", None)
        phys_dict = data["physical"]
        if (
            "s" in phys_dict
            and "middle" not in phys_dict
            and ele.physical.middle is not None
        ):
            phys_dict["middle"] = ele.physical.middle.model_dump(exclude_defaults=True)

    # --- Computed fields on MagneticElement / Dipole_Magnet ---
    if "magnetic" in data and isinstance(data["magnetic"], dict):
        data["magnetic"].pop("half_gap", None)
        data["magnetic"].pop("rho", None)
        # Restore order (subclass default matches actual value, but useful in YAML)
        if hasattr(ele, "magnetic") and isinstance(ele.magnetic, MagneticElement):
            data["magnetic"]["order"] = ele.magnetic.order

    if (
        isinstance(data.get("simulation"), dict)
        and getattr(ele, "simulation", None) is not None
    ):
        for name in type(ele.simulation).model_computed_fields:
            data["simulation"].pop(name, None)

    # --- Empty alias (Aliases([]) serialises as {} or []) ---
    alias = data.get("alias")
    if isinstance(alias, (dict, list)) and not alias:
        data.pop("alias", None)

    return data


def _is_empty(value) -> bool:
    """True for a value that says nothing: ``None`` or an empty container.

    ``0``, ``0.0``, ``False`` and ``""`` are values someone may have written and
    are never empty by this test.
    """
    if value is None:
        return True
    return isinstance(value, (dict, list, tuple, set)) and not value


_MEANINGFUL_WHEN_EMPTY = frozenset(
    {
        "physical.middle",
        "physical.position",
        "physical.centre",
        "physical.datum",
        "physical.reference_placement",
    }
)

_MULTIPOLE_SLOTS = "magnetic.multipoles"


def _prune_empty(data: dict, path: str = "") -> dict:
    """Drop the keys that carry nothing, depth-first.

    ``exclude_defaults=True`` drops a field equal to its default, but a
    sub-model whose own fields are all defaults is not equal to anything and
    dumps as ``{}``. These are removed, except if they are in
    `_MEANINGFUL_WHEN_EMPTY`.

    List *entries* are recursed into but never removed -- position matters in a
    list, and an empty entry is a hole, not an absence.
    """
    pruned = {}
    for key, value in data.items():
        here = f"{path}.{key}" if path else key
        if isinstance(value, dict):
            value = _prune_empty(value, here)
        elif isinstance(value, (list, tuple)):
            value = [
                _prune_empty(item, here) if isinstance(item, dict) else item
                for item in value
            ]
        if (
            path == _MULTIPOLE_SLOTS
            and isinstance(value, dict)
            and set(value) == {"order"}
        ):
            continue
        if _is_empty(value) and here not in _MEANINGFUL_WHEN_EMPTY:
            continue
        pruned[key] = value
    return pruned


def _collapse_dump_controls(
    dump: dict,
    ele: PhysicalElement,
    schema_root: Union[str, None],
    embedded: Optional[dict] = None,
) -> None:
    """Collapse ``dump['controls']`` in place to its schema's override form.

    See :func:`laura.importers.yaml_loader.collapse_controls_schema`. If the
    schema can't be found, ``variables`` is already complete, so the dangling
    ``schema``/``identifier_pattern`` is dropped rather than left for the
    reload to fail on.

    With ``embedded`` each schema is looked up once and kept there under its
    path relative to a combined file, and the collapsed ``controls`` name that
    key.
    """
    controls = dump.get("controls")
    if not isinstance(controls, dict) or not controls.get("schema"):
        return
    schema_ref = controls["schema"]
    if embedded is None:
        embedded, key = {}, schema_ref
    else:
        key = os.path.join(ele.subdirectory, schema_ref)
    if key not in embedded:
        try:
            embedded[key] = _find_schema(
                get_controls_schema_variables, schema_ref, schema_root, ele
            )
        except FileNotFoundError as error:
            warn(f"Cannot collapse controls schema for {ele.name}: {error}")
            embedded[key] = None
    if embedded[key] is None:
        dump["controls"] = {
            k: v
            for k, v in controls.items()
            if k not in ("schema", "identifier_pattern")
        }
        return
    live_variables = ele.controls.variables if ele.controls is not None else None
    dump["controls"] = collapse_controls_schema(
        {**controls, "schema": key},
        ele.name,
        embedded[key],
        live_variables=live_variables,
    )


def _template_namespace(template_root: Union[str, None]):
    """``name -> raw element dict`` for whatever an ``inherits_from`` may name.

    Mirrors what the loader builds during import: the ``_templates`` block plus
    the ordinary elements of a combined file, or every named element file in a
    directory.
    """
    if not template_root or not os.path.exists(template_root):
        return None
    if os.path.isfile(template_root):
        try:
            with open(template_root, "r") as stream:
                raw = yaml.safe_load(stream) or {}
        except Exception as error:
            _log.debug("Cannot read templates from %s: %s", template_root, error)
            return None
        if not isinstance(raw, dict):
            return None
        namespace = {
            name: value
            for name, value in raw.items()
            if isinstance(value, dict) and not name.startswith("_")
        }
        namespace.update(raw.get(COMBINED_TEMPLATES_KEY) or {})
        return namespace
    files = sorted(
        glob.glob(
            os.path.join(os.path.abspath(template_root), "**", "*.yaml"), recursive=True
        )
        + glob.glob(
            os.path.join(os.path.abspath(template_root), "**", "*.yml"), recursive=True
        )
    )
    return RawFileNamespace(collect_template_filenames(files))


def _strip_inherited(dump: dict, parent: dict, excluded) -> None:
    """Remove from *dump* every key the parent already supplies identically.

    Anything in *excluded* is left alone however well it matches:
    those keys are never inherited, so dropping one would lose it outright
    rather than shorten it.
    """
    for key, parent_value in parent.items():
        if key not in dump or key in INHERIT_KEYS:
            continue
        rule = excluded.get(key, _INHERITABLE)
        if rule is None:  # the whole key is never inherited
            continue
        child_value = dump[key]
        if isinstance(child_value, dict) and isinstance(parent_value, dict):
            nested = {} if rule is _INHERITABLE else {name: None for name in rule}
            _strip_inherited(child_value, parent_value, nested)
            if not child_value:
                dump.pop(key)
        elif child_value == parent_value:
            dump.pop(key)


def _restore_overrides(dump: dict, full: dict, parent: dict, excluded) -> None:
    """Put back into *dump* each value left out as a schema default that
    *parent* would replace with a different one on reload.

    *full* is the element's dump with its defaults. ``controls`` is left to
    the schema collapse.
    """
    for key, parent_value in parent.items():
        if key not in full or key in INHERIT_KEYS or key == "controls":
            continue
        rule = excluded.get(key, _INHERITABLE)
        if rule is None:
            continue
        value = full[key]
        if isinstance(value, dict) and isinstance(parent_value, dict):
            nested = {} if rule is _INHERITABLE else {name: None for name in rule}
            child = dump.get(key)
            child = child if isinstance(child, dict) else {}
            _restore_overrides(child, value, parent_value, nested)
            if child:
                dump[key] = child
        elif key not in dump and value != parent_value:
            dump[key] = value


def _collapse_dump_inheritance(dump: dict, ele, namespace) -> Optional[str]:
    """Write the element as ``inherits_from`` plus only what differs.

    The inverse of :func:`~laura.importers.yaml_loader.resolve_inheritance`.

    Returns the name of the parent it collapsed against, so a caller writing a
    self-contained file knows which definitions it has to carry with it, or
    ``None`` when the dump was left expanded.
    """
    parent_name = next(
        (dump[key] for key in INHERIT_KEYS if dump.get(key) is not None), None
    )
    if parent_name is None:
        return None
    for key in INHERIT_KEYS:
        dump.pop(key, None)

    parent_raw = namespace.get(parent_name) if namespace is not None else None
    if not isinstance(parent_raw, dict):
        warn(
            f"Cannot collapse inheritance for {ele.name}: no definition of "
            f"'{parent_name}' was found, so it is written out in full."
        )
        return None

    try:
        parent = resolve_inheritance(dict(parent_raw), namespace)
    except Exception as error:  # a parent whose own chain is broken
        warn(f"Cannot collapse inheritance for {ele.name}: {error}")
        return None

    _strip_inherited(dump, parent, NON_INHERITED_FIELDS)
    _restore_overrides(dump, ele.base_model_dump(), parent, NON_INHERITED_FIELDS)
    dump["inherits_from"] = parent_name
    return parent_name


def _gather_template_chain(name: Optional[str], namespace, collected: dict) -> None:
    """Add *name* and everything it in turn inherits from to *collected*.

    A collapsed element is only loadable where its parent is, and a parent may
    itself be a child. Walking the chain is what makes an export carrying its
    templates self-contained rather than self-contained one level deep.
    """
    while name is not None and name not in collected:
        raw = namespace.get(name) if namespace is not None else None
        if not isinstance(raw, dict):
            return
        collected[name] = raw
        name = next(
            (raw[key] for key in INHERIT_KEYS if raw.get(key) is not None), None
        )


def _copy_controls_schema(
    ele: PhysicalElement,
    schema_root: Union[str, None],
    destination_dir: str,
    copied: set,
) -> None:
    """Copy the schema file `ele.controls` references into `destination_dir`
    (once per destination path), so an exported tree using `collapse_schema`
    is loadable on its own."""
    controls = getattr(ele, "controls", None)
    schema_ref = getattr(controls, "schema_", None) if controls is not None else None
    if not schema_ref:
        return
    dest_path = os.path.join(destination_dir, schema_ref)
    if dest_path in copied:
        return
    copied.add(dest_path)
    try:
        src_path = _find_schema(
            resolve_controls_schema_path, schema_ref, schema_root, ele
        )
    except FileNotFoundError as error:
        warn(f"Cannot copy controls schema for {ele.name}: {error}")
        return
    if os.path.abspath(src_path) == os.path.abspath(dest_path):
        return
    os.makedirs(os.path.dirname(dest_path), exist_ok=True)
    shutil.copyfile(src_path, dest_path)


def _uncollapsed_schema_root(machine, schema_root: Union[str, None]) -> Union[str, None]:
    """Where an uncollapsed export finds schemas: ``schema_root``, else the
    folder ``machine.element_list`` is (or is in)."""
    if schema_root is not None:
        return schema_root
    element_list = getattr(machine, "element_list", None)
    if not isinstance(element_list, str):
        return None
    return element_list if os.path.isdir(element_list) else os.path.dirname(element_list)


def _export_controls_schema(
    dump: dict,
    ele: PhysicalElement,
    schema_root: Union[str, None],
    export_root: str,
    directory: str,
    copied: set,
) -> None:
    """Copy the schema an uncollapsed ``dump`` refers to into the exported
    tree, at its place under `schema_root`, and point ``dump`` at the copy from
    `directory`, the element file's own folder, where the loader resolves it.

    The reference as loaded may be relative to the element's folder or, from a
    summary file, to the lattice root; written as it was, it pointed nowhere.
    """
    controls = dump.get("controls")
    if not isinstance(controls, dict) or not controls.get("schema"):
        return
    try:
        src_path = os.path.abspath(
            _find_schema(resolve_controls_schema_path, controls["schema"], schema_root, ele)
        )
    except FileNotFoundError as error:
        warn(f"Cannot copy controls schema for {ele.name}: {error}")
        return
    relative = (
        os.path.relpath(src_path, schema_root) if schema_root is not None else ""
    )
    if not relative or relative.startswith(os.pardir):  # not under the root
        relative = os.path.join(ele.subdirectory, os.path.basename(src_path))
    dest_path = os.path.join(export_root, relative)
    if dest_path not in copied:
        copied.add(dest_path)
        if os.path.abspath(dest_path) != src_path:
            os.makedirs(os.path.dirname(dest_path), exist_ok=True)
            shutil.copyfile(src_path, dest_path)
    controls["schema"] = os.path.relpath(dest_path, directory).replace(os.sep, "/")


def _copy_templates(
    dump: dict, namespace, destination_root: str, namespace_copy: dict
) -> None:
    """Write the definitions ``dump`` now inherits from into the exported tree.

    Written to the export root as ``_<name>.yaml``, so the loader treats them
    as definitions to inherit from rather than as machine elements.
    """
    parent_name = next(
        (dump[key] for key in INHERIT_KEYS if dump.get(key) is not None), None
    )
    collected: dict = {}
    _gather_template_chain(parent_name, namespace, collected)
    for name, raw in collected.items():
        if name in namespace_copy:
            continue
        namespace_copy[name] = raw
        with open(os.path.join(destination_root, f"_{name}.yaml"), "w") as handle:
            yaml.dump(raw, handle, Dumper=_ExportDumper)


_POSITION_KEYS = ("middle", "s", "s_point", "reference_placement")

_INHERITABLE = object()


def _sequential_position(dump: dict, phys_dict: dict, ele, prev_ele, name: str) -> dict:
    """Drop the position entirely, leaving order and length to carry it.

    Only correct where the elements abut: a gap with no ``Drift`` in it exists
    nowhere else in the file, so an element that does not abut keeps an
    explicit ``s`` and anchors the rest of the line from there.
    """
    phys = ele.physical
    if phys.s is None:
        return dump

    s_start = phys.s - phys.length / 2.0
    if prev_ele is None:
        abuts = abs(s_start) <= _ABUT_TOLERANCE
    else:
        prev_phys = getattr(prev_ele, "physical", None)
        if prev_phys is None or prev_phys.s is None:
            return dump
        abuts = abs(s_start - (prev_phys.s + prev_phys.length / 2.0)) <= _ABUT_TOLERANCE

    if abuts:
        for key in _POSITION_KEYS:
            phys_dict.pop(key, None)
    else:
        phys_dict.pop("middle", None)
        phys_dict.pop("reference_placement", None)
        phys_dict["s"] = round(s_start, 6)
        phys_dict["s_point"] = "start"
        warn(
            f"Element '{name}' does not abut its predecessor, so sequential "
            "export cannot drop its position: it is written with an explicit "
            "s instead. Add a Drift element to carry the gap if you want the "
            "fully sequential form."
        )
    return dump


def _apply_position_mode(
    dump: dict,
    ele,
    mode: PositionMode,
    prev_name: Optional[str] = None,
    prev_ele=None,
) -> dict:
    """Replace the physical positioning data in-place using the requested mode.

    ``"global"`` (default) — keep existing ``middle`` / Cartesian output.
    ``"s"``      — replace ``middle`` with arc-length ``s`` value.
    ``"reference"`` — replace ``middle`` with a ``reference_placement``
                      using ``s_offset`` relative to *prev_ele* (arc-length
                      from prev element's exit to this element's middle).
                      Falls back to ``"s"`` when no previous element is
                      available (i.e. the first element in a section).
    ``"sequential"`` — write no position at all, leaving the section order and
                      the element lengths to fix it on reload. Requires the
                      elements to abut; see :func:`_sequential_position`.
    """
    if mode == "global":
        return dump

    phys = getattr(ele, "physical", None)
    if phys is None or "physical" not in dump:
        return dump

    phys_dict = dump["physical"]

    if mode == "sequential":
        return _sequential_position(dump, phys_dict, ele, prev_ele, ele.name)

    if mode == "s":
        if phys.s is not None:
            phys_dict.pop("middle", None)
            phys_dict["s"] = round(phys.s, 6)
            if phys.s_point != "middle":
                phys_dict["s_point"] = phys.s_point

    elif mode == "reference":
        prev_phys = (
            getattr(prev_ele, "physical", None) if prev_ele is not None else None
        )
        if (
            prev_name is not None
            and prev_phys is not None
            and phys.s is not None
            and prev_phys.s is not None
        ):
            # Arc-length from prev element's exit (s_mid + L/2) to this element's middle.
            # ReferencePlacement.point defaults to "end", so LAURA resolves from prev.end.
            s_offset = round(phys.s - (prev_phys.s + prev_phys.length / 2.0), 6)
            phys_dict.pop("middle", None)
            phys_dict["reference_placement"] = {
                "element": prev_name,
                "s_offset": s_offset,
            }
        elif phys.s is not None:
            # First element in its section — no predecessor, fall back to s-coordinate.
            phys_dict.pop("middle", None)
            phys_dict["s"] = round(phys.s, 6)
            if phys.s_point != "middle":
                phys_dict["s_point"] = phys.s_point

    return dump


def _repeat_signature(elem) -> dict:
    """What has to match for two occurrences of a repeated name to collapse."""
    return _strip_non_inherited(elem.base_model_dump(exclude_defaults=True))


def _machine_view(machine) -> tuple:
    """``(sections, elements)`` as plain dicts, whatever ``machine`` is.

    ``machine`` may be a :class:`MachineModel`, a
    :class:`~laura.models.element_list.MachineLayout` (whose ``elements`` are
    names) or a :class:`~laura.models.element_list.SectionLattice`.
    ``isinstance`` rather than ``hasattr``, because
    :meth:`ElementList.__getattr__` answers to every name.
    """
    sections = (
        {machine.name: machine}
        if isinstance(machine, SectionLattice)
        else machine.sections
    )
    elements = dict(machine.elements) if isinstance(machine, MachineModel) else {}
    for section in sections.values():
        for name, elem in section.elements.elements.items():
            elements.setdefault(name, elem)
    return sections, elements


def _repeat_aliases(machine: MachineModel, position_mode: PositionMode) -> dict:
    """``{numbered name: the name to write instead}`` for collapsible repeats.

    The inverse of :meth:`SectionLattice.number_repeated_elements`. Only in
    sequential mode, where the position lives in the order rather than on the
    elements.
    """
    if position_mode != "sequential":
        return {}
    aliases: dict = {}
    sections, all_elements = _machine_view(machine)
    for section in sections.values():
        groups: dict = {}
        for name in section.order:
            original = section._repeat_origins.get(name)
            elem = all_elements.get(name)
            if original is None or elem is None:
                continue
            groups.setdefault(original, []).append((name, _repeat_signature(elem)))
        for original, members in groups.items():
            if original in all_elements:
                continue
            if any(signature != members[0][1] for _, signature in members):
                warn(
                    f"'{original}' was expanded into "
                    f"{', '.join(name for name, _ in members)} on load and the copies "
                    "no longer match each other, so they are written out separately "
                    "rather than collapsed back into one repeated name."
                )
                continue
            aliases.update({name: original for name, _ in members})
    return aliases


def _iter_section_order(machine: MachineModel, aliases: Optional[dict] = None):
    """Yield ``(name, elem, prev_name, prev_elem)`` in section order.

    Each element appears at most once (first section occurrence wins), under
    the name ``aliases`` collapses it to where there is one (see
    :func:`_repeat_aliases`).
    """
    aliases = aliases or {}
    seen: set = set()
    sections, all_elements = _machine_view(machine)
    for section in sections.values():
        prev_name: Optional[str] = None
        prev_elem = None
        for name in section.order:
            elem = all_elements.get(name)
            if elem is None:
                continue
            out_name = aliases.get(name, name)
            if out_name not in seen:
                seen.add(out_name)
                yield out_name, elem, prev_name, prev_elem
            prev_name = out_name
            prev_elem = elem
    for name, elem in all_elements.items():
        if name not in seen and name not in aliases and elem is not None:
            yield name, elem, None, None


def _add_nested_lines(entries, authored: dict, definitions: dict, out: dict) -> None:
    """Add the line definitions an authored order refers to, recursively."""
    for entry in entries:
        target = entry if isinstance(entry, str) else next(iter(entry))
        if target not in authored or target in out:
            continue
        out[target] = {
            "elements": authored[target],
            "type": definitions[target].get("type", "beam"),
        }
        _add_nested_lines(authored[target], authored, definitions, out)


def _authored_sections(machine: MachineModel, flat: dict) -> dict:
    """Put authored ``repeat`` counts and nested lines back into ``flat``;
    the inverse of :func:`~laura.models.element_list.expand_section_order`.
    """
    definitions = (
        machine._section_definitions if isinstance(machine, MachineModel) else {}
    ) or {}
    if not any("authored" in definition for definition in definitions.values()):
        return flat

    authored = {
        name: definition.get("authored", definition["elements"])
        for name, definition in definitions.items()
    }
    compact = {
        name: entry | {"elements": authored.get(name, entry["elements"])}
        for name, entry in flat.items()
    }
    for name in list(compact):
        _add_nested_lines(compact[name]["elements"], authored, definitions, compact)

    written = {name: entry["elements"] for name, entry in compact.items()}
    try:
        mismatched = [
            name
            for name in flat
            if expand_section_order(name, written[name], written)
            != flat[name]["elements"]
        ]
    except Exception as error:  # a line the export can no longer resolve
        mismatched = [str(error)]
    if mismatched:
        warn(
            "The authored section repetition no longer describes the machine "
            f"({', '.join(map(str, mismatched))}), so the section orders are "
            "written out fully expanded."
        )
        return flat
    return compact


def export_machine_sections(
    path: str,
    machine: MachineModel,
    filename: str = "_sections.yaml",
    aliases: Optional[dict] = None,
    authored: bool = True,
) -> None:
    """Write the section orders out beside the exported elements.

    A ``"sequential"`` export is only reloadable alongside these orders.
    *aliases* (from :func:`_repeat_aliases`) puts a repeated name back where the
    loader numbered it. *authored* puts back authored ``repeat`` counts and
    nested lines; turn it off when the elements are written under their
    numbered names. The ``_`` prefix keeps the file out of the element list
    on reload.
    """
    os.makedirs(path, exist_ok=True)
    aliases = aliases or {}
    flat = {
        name: {
            "elements": [aliases.get(n, n) for n in section.order],
            "type": section.section_type,
        }
        | (
            {"space_charge": section.space_charge.model_dump(exclude_none=True)}
            if section.space_charge is not None
            else {}
        )
        | {
            key: getattr(value, "value", value)  # an enum is written as its value
            for key in _SECTION_METADATA
            if (value := getattr(section, key, None)) is not None
        }
        for name, section in _machine_view(machine)[0].items()
    }
    with open(os.path.join(path, filename), "w") as handle:
        yaml.dump(
            {"sections": _authored_sections(machine, flat) if authored else flat},
            handle,
            sort_keys=False,
            Dumper=_ExportDumper,
        )


def export_functional_definitions(
    path: str, machine: MachineModel, filename: str = "_functional_definitions.yaml"
) -> None:
    """Write the machine's functional definitions out beside the exported elements.

    An element whose strength names a definition holds only the name, so the
    export is only reloadable with these values (pass the file as
    ``functional_definitions``). Nothing is written for a machine without any.
    """
    definitions = getattr(machine, "functional_definitions", None)
    if not definitions:
        return
    os.makedirs(path, exist_ok=True)
    with open(os.path.join(path, filename), "w") as handle:
        yaml.dump({"functional_definitions": dict(definitions)}, handle, sort_keys=False)


def export_machine_layouts(
    path: str,
    machine: MachineModel,
    filename: str = "_layouts.yaml",
) -> None:
    """Write the machine's layouts out beside the exported elements, in the
    form ``MachineModel(layout=...)`` reads. Nothing is written for a machine
    without layouts."""
    if not isinstance(machine, MachineModel) or not machine._layout_entries:
        return
    layouts = {
        layout: [
            name
            if (direction, multipass, momentum, overrides) == (1, None, None, {})
            else {
                name: {
                    key: value
                    for key, value, default in (
                        ("direction", direction, 1),
                        ("multipass", multipass, None),
                        ("momentum", momentum, None),
                        ("overrides", overrides, {}),
                    )
                    if value != default
                }
            }
            for name, direction, multipass, momentum, overrides in entries
        ]
        for layout, entries in machine._layout_entries.items()
    }
    out = {"default_layout": machine.default_path} if machine.default_path else {}
    out["layouts"] = layouts
    if machine._layout_metadata:
        out["layout_metadata"] = machine._layout_metadata
    if machine.particle is not None:
        out["particle"] = machine.particle
    os.makedirs(path, exist_ok=True)
    with open(os.path.join(path, filename), "w") as handle:
        yaml.dump(out, handle, sort_keys=False, Dumper=_ExportDumper)


def export_as_yaml(
    filename: Union[str, None],
    ele,
    position_mode: PositionMode = "global",
    *,
    prev_name: Optional[str] = None,
    prev_ele=None,
    collapse_schema: bool = False,
    schema_root: Union[str, None] = None,
    field_directory: Optional[str] = None,
    collapse_inheritance: bool = False,
    template_root: Union[str, None] = None,
    namespace=None,
    round_floats: bool = False,
) -> Union[dict, None]:
    """Export a single element as YAML.

    Parameters
    ----------
    filename:
        Output path, or ``None`` to return the dict instead of writing.
    ele:
        Element to export.
    position_mode:
        How to represent the physical position:

        ``"global"`` (default)
            Cartesian ``middle: {x, y, z}`` coordinates.
        ``"s"``
            Arc-length ``s: <float>`` value (requires a resolved trajectory).
        ``"reference"``
            ``reference_placement`` with ``s_offset`` relative to *prev_ele*.
            The first element of a section (no predecessor) falls back to
            ``"s"`` mode.
        ``"sequential"``
            No position at all: the section order and the element lengths
            carry it. An element that does not abut its predecessor is
            written with an explicit ``s`` instead, and warns.
    prev_name:
        Name of the preceding element in section order (used by
        ``"reference"`` mode).
    prev_ele:
        Preceding element object (used by ``"reference"`` mode).
    collapse_schema:
        If True and `ele.controls` names a schema (see
        `laura.models.control.ControlsInformation.schema_`), write
        `controls` as `{schema, identifier_pattern, variables}` with only
        the per-element overrides. Falls back to the full expansion (with a
        warning) if the schema can't be found.
    schema_root:
        The YAML root the schema path in `controls.schema` is relative to
        (typically the directory the lattice was loaded from); required for
        `collapse_schema`.
    field_directory:
        Where to write any field the element holds as samples rather than as a
        file name. Defaults to *filename*'s own directory.
    collapse_inheritance:
        If True and the element declares `inherits_from`, write that
        declaration plus only the keys that differ from the resolved parent.
        Falls back to the full expansion if the parent cannot be found.
    template_root:
        The combined file or element directory the parent named by
        `inherits_from` is defined in (typically the lattice the element was
        loaded from); required for `collapse_inheritance`.
    namespace:
        An already-built ``name -> raw element dict`` namespace to use in
        place of reading `template_root`.
    round_floats:
        If True, take the floating-point noise out of every float (see
        `laura.exporters.yaml_tidy.rounded`): positions and lengths to
        0.1 nm, everything else to 12 significant figures.
    """
    if field_directory is None and filename is not None:
        field_directory = os.path.dirname(os.path.abspath(filename))
    ele = _externalise_fields(ele, field_directory)
    if round_floats:
        ele = rounded(ele)
    try:
        dump = ele.base_model_dump(exclude_defaults=True)
    except Exception:
        dump = ele.base_model_dump()
    dump.pop("CASCADING_RULES", None)
    dump = _clean_export_data(dump, ele)
    dump = _apply_position_mode(dump, ele, position_mode, prev_name, prev_ele)
    if collapse_schema:
        _collapse_dump_controls(dump, ele, schema_root)
    if collapse_inheritance:
        if namespace is None:
            namespace = _template_namespace(template_root)
        _collapse_dump_inheritance(dump, ele, namespace)
    dump = _prune_empty(dump)
    if filename is not None:
        with open(filename, "w") as yaml_file:
            yaml.dump(dump, yaml_file, Dumper=_ExportDumper)
    else:
        return dump


def export_machine_combined_file(
    path: str,
    machine: MachineModel,
    position_mode: PositionMode = "global",
    collapse_schema: bool = False,
    schema_root: Union[str, None] = None,
    collapse_inheritance: bool = False,
    template_root: Union[str, None] = None,
    write_sections: bool = True,
) -> None:
    """Export all elements to a single combined ``summary.yaml``.

    Parameters
    ----------
    path:
        Directory in which to write ``summary.yaml``.
    machine:
        Machine model to export.
    position_mode:
        Position representation — ``"global"`` (default), ``"s"``,
        ``"reference"`` (each element relative to its section predecessor),
        or ``"sequential"`` (no position at all, carried by the section
        order and the lengths). See `export_as_yaml`.
    collapse_schema:
        If True, elements referencing a controls schema are written in
        collapsed form (see `export_as_yaml`) and the schemas embedded under
        `laura.importers.yaml_loader.COMBINED_SCHEMAS_KEY`, so the file is
        loadable via `read_yaml_combined_file` on its own. Falls back to full
        expansion (with a warning) for any element whose schema can't be found.
    schema_root:
        As `export_as_yaml`; defaults to `machine.element_list`
        when that is a directory path.
    collapse_inheritance:
        If True, elements declaring `inherits_from` are written in collapsed
        form (see `export_as_yaml`). Parents that are themselves
        exported elements are left where they are rather than duplicated.
    template_root:
        As `export_as_yaml`; defaults to `machine.element_list`.
    write_sections:
        Also write the section orders to `_sections.yaml` and the layouts to
        `_layouts.yaml` (see `export_machine_sections` and
        `export_machine_layouts`), which the export needs to load back as a
        machine. In `"sequential"` mode the orders are its only positions.
    """
    filename = os.path.join(path, "summary.yaml")
    os.makedirs(path, exist_ok=True)
    schema_root, template_root, namespace = _export_roots(
        machine, collapse_schema, schema_root, collapse_inheritance, template_root
    )

    aliases = _repeat_aliases(machine, position_mode)

    embedded_schemas = {}
    embedded_templates: dict = {}
    combined_yaml = {}
    for name, elem, prev_name, prev_elem in _iter_section_order(machine, aliases):
        dump = export_as_yaml(
            None, elem, position_mode, prev_name=prev_name, prev_ele=prev_elem
        )
        if name != elem.name:  # a collapsed repeat, written under the original name
            dump["name"] = name
        if collapse_schema:
            _collapse_dump_controls(dump, elem, schema_root, embedded_schemas)
        if collapse_inheritance:
            _gather_template_chain(
                _collapse_dump_inheritance(dump, elem, namespace),
                namespace,
                embedded_templates,
            )
        combined_yaml[name] = _prune_empty(dump)

    embedded_schemas = {k: v for k, v in embedded_schemas.items() if v is not None}
    if embedded_schemas:
        combined_yaml[COMBINED_SCHEMAS_KEY] = embedded_schemas
    embedded_templates = {
        k: v for k, v in embedded_templates.items() if k not in combined_yaml
    }
    if embedded_templates:
        combined_yaml[COMBINED_TEMPLATES_KEY] = embedded_templates

    with open(filename, "w") as yaml_file:
        yaml.dump(combined_yaml, yaml_file, Dumper=_ExportDumper)

    export_functional_definitions(path, machine)
    if write_sections:
        export_machine_sections(
            path, machine, aliases=aliases, authored=position_mode == "sequential"
        )
        export_machine_layouts(path, machine)


def export_machine(
    path: str,
    machine: MachineModel,
    overwrite: bool = False,
    verbose: bool = False,
    position_mode: PositionMode = "global",
    collapse_schema: bool = False,
    schema_root: Union[str, None] = None,
    copy_schemas: bool = True,
    collapse_inheritance: bool = False,
    template_root: Union[str, None] = None,
    copy_templates: bool = True,
    write_sections: bool = True,
    round_floats: bool = False,
    field_directory: Optional[str] = None,
    field_reference: Optional[str] = None,
    auto_templates: bool = False,
    extract_schemas: bool = False,
) -> None:
    """Export each element to its own YAML file.

    Parameters
    ----------
    path:
        Root output directory.  Sub-directories mirror ``elem.subdirectory``.
    machine:
        Machine model to export.
    overwrite:
        Overwrite existing files when ``True`` (default ``False``).
    verbose:
        Log each file path at DEBUG level.
    position_mode:
        Position representation — ``"global"`` (default), ``"s"``,
        ``"reference"`` (each element relative to its section predecessor),
        or ``"sequential"`` (no position at all). See `export_as_yaml`.
    collapse_schema:
        As `export_as_yaml`.
    schema_root:
        As `export_as_yaml`; defaults to `machine.element_list`
        when that is a directory path.
    copy_schemas:
        Copy each controls schema file referenced into the exported tree
        (once each), so it loads on its own. Without `collapse_schema` the
        element files refer to the copy, relative to their own folder.
    collapse_inheritance:
        As `export_as_yaml`.
    template_root:
        As `export_as_yaml`; defaults to `machine.element_list`.
    copy_templates:
        When `collapse_inheritance` is set, also write each definition
        inherited from (and its own chain of parents) into the export root
        as `_<name>.yaml`.
    write_sections:
        Also write the section orders to `_sections.yaml` and the layouts to
        `_layouts.yaml` (see `export_machine_sections` and
        `export_machine_layouts`), which the export needs to load back as a
        machine. In `"sequential"` mode the orders are its only positions.
    round_floats:
        As `export_as_yaml`.
    field_directory:
        If given, write every field an element holds as samples to this
        directory as HDF5, once per distinct field, and have the elements name
        the file instead (see
        `laura.exporters.yaml_tidy.externalise_shared_fields`). Without it,
        samples are written into the element files.
    field_reference:
        What the elements call `field_directory`, e.g.
        ``"$master_lattice$Data_Files/"``; defaults to its absolute path.
    auto_templates:
        If True, give each family of identical devices (same type, model and
        length) a ``_<name>.yaml`` template in `path` and write its members as
        ``inherits_from`` it plus what differs (see
        `laura.exporters.yaml_tidy.family_templates`). Elements that already
        inherit from something are left to `collapse_inheritance`.
    extract_schemas:
        If True, write the controls variables shared by the elements in each
        directory once, as a ``_schema.yaml`` there (see
        `laura.utils.controls_schema_extract`).
    """
    os.makedirs(path, exist_ok=True)
    schema_root, template_root, namespace = _export_roots(
        machine, collapse_schema, schema_root, collapse_inheritance, template_root
    )
    aliases = _repeat_aliases(machine, position_mode)
    copied_schemas = set()
    uncollapsed_root = _uncollapsed_schema_root(machine, schema_root)
    copied_templates = {name: None for name in _machine_view(machine)[1]}

    field_names = {}
    if field_directory is not None:
        field_names = externalise_shared_fields(
            (elem for _, elem, _, _ in _iter_section_order(machine, aliases)),
            field_directory,
            field_reference,
        )

    def prepared(elem):
        names = field_names.get(elem.name)
        if not names:
            return elem
        return elem.model_copy(
            update={"simulation": elem.simulation.model_copy(update=names)}
        )

    template_of: dict = {}
    if auto_templates:
        dumps = {
            name: (
                elem,
                export_as_yaml(
                    None,
                    prepared(elem),
                    position_mode,
                    prev_name=prev_name,
                    prev_ele=prev_elem,
                    round_floats=round_floats,
                ),
            )
            for name, elem, prev_name, prev_elem in _iter_section_order(
                machine, aliases
            )
        }
        templates, template_of = family_templates(dumps)
        for template_name, raw in templates.items():
            with open(os.path.join(path, f"_{template_name}.yaml"), "w") as handle:
                yaml.dump(raw, handle, Dumper=_ExportDumper)
            copied_templates[template_name] = raw
        namespace = _TemplateOverlay(templates, namespace)

    for name, elem, prev_name, prev_elem in _iter_section_order(machine, aliases):
        directory = os.path.join(path, elem.subdirectory)
        os.makedirs(directory, exist_ok=True)
        filename = os.path.join(directory, name + ".yaml")
        if overwrite or not os.path.isfile(filename):
            if verbose:
                _log.debug("Exporting element '%s' to file '%s'", name, filename)
            out = prepared(elem)
            if name in template_of:
                out = out.model_copy(update={"inherits_from": template_of[name]})
            dump = export_as_yaml(
                None,
                out,
                position_mode,
                prev_name=prev_name,
                prev_ele=prev_elem,
                collapse_schema=collapse_schema,
                schema_root=schema_root,
                collapse_inheritance=collapse_inheritance or name in template_of,
                template_root=template_root,
                namespace=namespace,
                round_floats=round_floats,
            )
            if name != elem.name:  # a collapsed repeat, written under the original name
                dump["name"] = name
            if copy_schemas and not collapse_schema:
                _export_controls_schema(
                    dump, elem, uncollapsed_root, path, directory, copied_schemas
                )
            with open(filename, "w") as yaml_file:
                yaml.dump(dump, yaml_file, Dumper=_ExportDumper)
            if collapse_schema and copy_schemas:
                _copy_controls_schema(elem, schema_root, directory, copied_schemas)
            if collapse_inheritance and copy_templates:
                _copy_templates(dump, namespace, path, copied_templates)
    export_functional_definitions(path, machine)
    if extract_schemas:
        _extract_schemas(path, apply=True)
    if write_sections:
        export_machine_sections(
            path, machine, aliases=aliases, authored=position_mode == "sequential"
        )
        export_machine_layouts(path, machine)


class _TemplateOverlay:
    """Templates made during export, in front of those the machine came with."""

    def __init__(self, templates: dict, underlying=None):
        self._templates = templates
        self._underlying = underlying

    def get(self, name, default=None):
        if name in self._templates:
            return self._templates[name]
        if self._underlying is None:
            return default
        return self._underlying.get(name, default)


def export_elements(
    path: str,
    elements: list,
    position_mode: PositionMode = "global",
    collapse_schema: bool = False,
    schema_root: Union[str, None] = None,
    copy_schemas: bool = True,
    collapse_inheritance: bool = False,
    template_root: Union[str, None] = None,
    copy_templates: bool = True,
) -> None:
    """Export a list of elements to individual YAML files.

    Parameters
    ----------
    path:
        Root output directory.
    elements:
        Ordered list of elements to export.
    position_mode:
        Position representation — ``"global"`` (default), ``"s"``,
        ``"reference"`` (each element relative to its predecessor in the
        list), or ``"sequential"`` (no position at all).
    collapse_schema:
        As `export_as_yaml`.
    schema_root:
        As `export_as_yaml`.
    copy_schemas:
        As `export_machine`.
    collapse_inheritance:
        As `export_as_yaml`.
    template_root:
        As `export_as_yaml`.
    copy_templates:
        As `export_machine`.
    """
    namespace = _template_namespace(template_root) if collapse_inheritance else None
    copied_schemas = set()
    copied_templates = {elem.name: None for elem in elements if elem is not None}
    prev_name: Optional[str] = None
    prev_elem = None
    for elem in elements:
        if elem is None:
            continue
        directory = os.path.join(path, elem.subdirectory)
        os.makedirs(directory, exist_ok=True)
        filename = os.path.join(directory, elem.name + ".yaml")
        dump = export_as_yaml(
            None,
            elem,
            position_mode,
            prev_name=prev_name,
            prev_ele=prev_elem,
            collapse_schema=collapse_schema,
            schema_root=schema_root,
            collapse_inheritance=collapse_inheritance,
            template_root=template_root,
            namespace=namespace,
        )
        if copy_schemas and not collapse_schema:
            _export_controls_schema(dump, elem, schema_root, path, directory, copied_schemas)
        with open(filename, "w") as yaml_file:
            yaml.dump(dump, yaml_file, Dumper=_ExportDumper)
        if collapse_schema and copy_schemas:
            _copy_controls_schema(elem, schema_root, directory, copied_schemas)
        if collapse_inheritance and copy_templates:
            _copy_templates(dump, namespace, path, copied_templates)
        prev_name = elem.name
        prev_elem = elem
