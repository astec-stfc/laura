import logging
import math
import os
import warnings
from contextvars import ContextVar
from copy import deepcopy
from functools import cmp_to_key
from typing import Any, Dict, List, Literal, Optional, Tuple, Union
from warnings import warn

import numpy as np
from pydantic import (
    BaseModel,
    ConfigDict,
    Field,
    NonNegativeFloat,
    PositiveInt,
    PrivateAttr,
    ValidationInfo,
    field_validator,
    model_validator,
)
from yaml import safe_load

from laura._compat import DeprecatedMethodAliases

from ..utils.naming import number_repeated_names
from ..utils.rotation_matrix import (
    euler_angles_to_rotation_matrix,
    rotation_matrix_to_euler,
)
from ._functions import read_yaml
from ._generated import (
    LatticeGeometryEnum,
    _MachineLayoutBase,
    _MachineModelBase,
    _SectionLatticeBase,
)
from .base_models import (
    FunctionalScope,
    ModelBase,
    attach_functional_scope,
    validate_functional_references,
)
from .control import set_attr_by_path
from .element import BaseElement, Diagnostic, Drift, PhysicalBaseElement
from .exceptions import LatticeError
from .magnetic import brho
from .physical import DriftPhysicalElement, PhysicalElement, Position, Rotation
from .reversal import reverse_element
from .simulation import DriftSimulationElement
from .trajectory import Trajectory

_log = logging.getLogger("laura.model")

LatticeType = Literal["beam", "rf", "laser"]
ALLOWED_LATTICE_TYPES = {"beam", "rf", "laser"}

_FUNCTIONALS_VALIDATED = ContextVar("_FUNCTIONALS_VALIDATED", default=False)
"""True while a `MachineModel` builds sections and layouts from elements it has
already checked, so they skip `validate_functional_references`."""

_SECTION_METADATA = ("geometry", "reference_energy")
"""Optional section keys in a sections file, each a `SectionLattice` field."""

OCCURRENCE_SEPARATOR = "#"
"""Selects one traversal of an element on a multipass path, PALS spelling:
``LIN_C#2`` is the second time the beam enters ``LIN_C``."""


def split_occurrence(name: str) -> tuple[str, int | None]:
    """``"LIN_C#2"`` -> ``("LIN_C", 2)``; anything else -> ``(name, None)``.

    Only a positive integer counts as a selector, so an element whose name
    happens to contain a ``#`` is left alone.
    """
    base, separator, number = name.rpartition(OCCURRENCE_SEPARATOR)
    if not separator or not base or not number.isdigit() or int(number) < 1:
        return name, None
    return base, int(number)


def flatten_occurrence(name: str, number: int | None = None) -> str:
    """``NAME#N`` -> the ``NAME.N`` a flattened export writes for that pass.

    ``#N`` addresses a traversal; ``.N`` names the copy export makes of it.

    The pass number goes before any within-section repeat index, so a
    section listing ``DRIFT`` twice gives ``DRIFT.2#1`` -> ``DRIFT.1.2``:
    occurrence first, then the repeat.
    """
    base, occurrence = split_occurrence(name)
    occurrence = number if occurrence is None else occurrence
    if occurrence is None:
        return base
    stem, _, tail = base.rpartition(".")
    if stem and tail.isdigit():
        return f"{stem}.{occurrence}.{tail}"
    return f"{base}.{occurrence}"


def normalise_lattice_type(
    lattice_type: str | None,
    *,
    context: str,
    default: LatticeType = "beam",
) -> LatticeType:
    """Validate and normalise lattice type labels across model layers."""
    if lattice_type is None:
        return default
    if not isinstance(lattice_type, str):
        raise TypeError(f"{context} type must be a string")

    value = lattice_type.strip().lower()
    if value not in ALLOWED_LATTICE_TYPES:
        allowed = ", ".join(sorted(ALLOWED_LATTICE_TYPES))
        raise ValueError(f"{context} type must be one of: {allowed}")

    return value


def expand_section_order(
    section_name: str,
    entries: List[Any],
    authored: Dict[str, List[Any]],
    _stack: tuple = (),
) -> List[str]:
    """Flatten authored repetition and nested lines into a list of element names.

    An entry is either a bare name, or a single-key mapping carrying options::

        - drift1
        - fodo_cell: {repeat: 3}

    A name found in ``authored`` (the ``{section: element list}`` map of every
    authored section) is a nested line and is spliced in expanded; anything
    else is an element name.

    A negative count reverses the entry before repeating it.
    This is a reversal of the order only.

    Repetition only means anything for a sequentially-placed section:
    elsewhere the copies differ by position.
    """
    if section_name in _stack:
        chain = " -> ".join(_stack + (section_name,))
        raise LatticeError(f"Section '{section_name}' includes itself: {chain}")
    stack = _stack + (section_name,)

    expanded: List[str] = []
    for entry in entries:
        if isinstance(entry, str):
            target, count = entry, 1
        elif isinstance(entry, dict) and len(entry) == 1:
            target, options = next(iter(entry.items()))
            if not isinstance(options, dict) or set(options) - {"repeat"}:
                raise TypeError(
                    f"Entry '{target}' in section '{section_name}' must be a name "
                    "or a name with a 'repeat' count"
                )
            count = options.get("repeat", 1)
        else:
            raise TypeError(
                f"Section '{section_name}' entries must be an element or line name, "
                f"optionally with a 'repeat' count; got {entry!r}"
            )

        if isinstance(count, bool) or not isinstance(count, int):
            raise TypeError(
                f"'repeat' for '{target}' in section '{section_name}' must be an "
                f"integer; got {count!r}"
            )
        if count == 0:
            raise ValueError(
                f"'repeat' for '{target}' in section '{section_name}' must not be "
                "zero. Omit the entry instead."
            )

        if target in authored:
            one = expand_section_order(target, authored[target], authored, stack)
        else:
            one = [target]
        if count < 0:
            one = one[::-1]
        expanded.extend(one * abs(count))
    return expanded


def _s_start_of(phys: "PhysicalElement") -> float:
    """Arc-length at the *entrance* of an element carrying an ``s`` value."""
    s, length, pt = phys.s, phys.length, phys.s_point
    if pt == "middle":
        return s - length / 2.0
    if pt == "end":
        return s - length
    return s  # 'start'


def _bend_tilt(elem: object) -> float:
    """Roll of an element's bend plane about the beam axis [rad]."""
    magnetic = getattr(elem, "magnetic", None)
    tilt = getattr(magnetic, "tilt", None) if magnetic is not None else None
    return float(tilt) if isinstance(tilt, (int, float)) else 0.0


def load_functional_definitions(
    value: Union[str, Dict, None], master_lattice: str | None = None
) -> Dict[str, Union[int, float]]:
    """
    Resolve a ``functional_definitions`` specification into a plain dict.

    The specification may be given directly as a mapping of names to numbers
    (e.g. ``{"quad1_k1l": -2, "cav1_phase": 90}``), or as a path to a YAML file
    holding such a mapping, flat or under a top-level ``functional_definitions``
    key. Paths are resolved relative to the working directory, then
    ``master_lattice``, then the package directory.

    Parameters
    ----------
    value: str | dict | None
        The specification to resolve.
    master_lattice: str | None
        Optional base directory used to resolve a relative path.

    Returns
    -------
    Dict[str, Union[int, float]]
        The resolved functional definitions (empty if ``value`` is None/empty).
    """
    if value is None:
        return {}
    if isinstance(value, dict):
        return value
    if isinstance(value, str):
        path = value
        if not os.path.exists(path) and master_lattice:
            candidate = os.path.join(master_lattice, value)
            if os.path.exists(candidate):
                path = candidate
        if not os.path.exists(path):
            candidate = os.path.abspath(os.path.dirname(__file__) + "/../" + value)
            if os.path.exists(candidate):
                path = candidate
        if not os.path.exists(path):
            raise ValueError(f"functional_definitions file {value} does not exist")
        with open(path, "r") as f:
            data = safe_load(f)
        if isinstance(data, dict) and "functional_definitions" in data:
            data = data["functional_definitions"]
        return data or {}
    raise ValueError("functional_definitions must be a path, dict, or None")


TOUCHING = 1e-6
"""Metres: a step shorter than this between two elements is round-off, not an overlap."""


def signed_gap(prev: PhysicalElement, start) -> float:
    """
    Distance along the beam from the exit of ``prev`` to ``start``, negative where they overlap.

    Elements that touch (a step under :data:`TOUCHING`) are not overlapping: the sign of a step of 1e-10 m is
    round-off, and a negative drift of that size changes the tunes of a ring in Ocelot by 0.5 and makes Bmad
    superimpose the next element, so the plain length is returned.
    """
    step = np.asarray(start) - np.asarray(prev.end.array)
    length = float(np.linalg.norm(step))
    if length < TOUCHING:
        return length
    return float(np.copysign(length, step @ prev.end_rotation_matrix[:, 2]))


def insert_drifts(
    elements: Dict[str, Any],
    prefix: str,
    digits: int = 16,
    min_length: float = 0.0,
    **drift_fields,
) -> Dict[str, Any]:
    """
    Return ``elements`` (name -> element, in beam order) with a :class:`Drift`
    filling each gap between one element's end and the next one's start.

    Parameters
    ----------
    elements: dict[str, Any]
        Dictionary of elements
    prefix: str
        Prefix for drift name
    digits: int
        Number of decimal places for rounding
    min_length: float, optional
        Minimum drift length to insert
    drift_fields: dict, optional
        Additional fields to copy

    Returns
    -------
    dict[str, Any]
        ``elements`` with the drifts inserted.
    """
    newelements = {}
    for name, elem, gap in _drift_gaps(elements, prefix, digits, min_length):
        newelements[name] = elem
        if gap is not None:
            drift_name, length, (x1, y1, z1), (x2, y2, z2) = gap
            middle = dict(x=(x1 + x2) / 2.0, y=(y1 + y2) / 2.0, z=(z1 + z2) / 2.0)
            fields = deepcopy(drift_fields)
            if length < 0 and "simulation" in fields:
                fields["simulation"].lsc_enable = False
            newelements[drift_name] = Drift(
                name=drift_name,
                hardware_class="Drift",
                machine_area=elem.machine_area,
                physical=DriftPhysicalElement(
                    length=length,
                    middle=Position(**middle),
                    datum=Position(**middle),
                ),
                **fields,
            )
    return newelements


def drift_lengths(
    elements: Dict[str, Any],
    prefix: str,
    digits: int = 16,
    min_length: float = 0.0,
) -> Dict[str, Tuple[float, bool]]:
    """
    The names and lengths :func:`insert_drifts` would give, in the same order,
    without building the drifts: name -> (length, whether it is a drift, made
    here or already in ``elements``).

    Parameters
    ----------
    elements: dict[str, Any]
        Dictionary of elements
    prefix: str
        Prefix for drift name
    digits: int
        Number of decimal places for rounding
    min_length: float, optional
        Minimum drift length to insert

    Returns
    -------
    dict[str, tuple[float, bool]]
        Dictionary of drift lengths
    """
    lengths = {}
    for name, elem, gap in _drift_gaps(elements, prefix, digits, min_length):
        lengths[name] = (elem.physical.length, elem.hardware_type == "Drift")
        if gap is not None:
            lengths[gap[0]] = (gap[1], True)
    return lengths


def _drift_gaps(
    elements: Dict[str, Any], prefix: str, digits: int, min_length: float
) -> tuple:
    """
    Yield ``(name, element, gap)`` for each of ``elements`` in beam order,
    where ``gap`` is ``(drift name, length, end of the element, start of the
    next)`` for a gap :func:`insert_drifts` fills, and None otherwise.

    Parameters
    ----------
    elements: dict[str, Any]
        Dictionary of elements
    prefix: str
        Prefix for drift name
    digits: int
        Number of decimal places for rounding
    min_length: float
        Minimum drift length to insert

    Returns
    -------
    tuple
        Gaps filled by :func:`insert_drifts`
    """
    items = list(elements.items())
    count = 0
    for (name, elem), (_, following) in zip(items, items[1:] + items[-1:]):
        if following is elem:
            yield name, elem, None
            continue
        end, start = elem.physical.end.array, following.physical.start.array
        try:
            length = round(signed_gap(elem.physical, start), digits)
        except Exception as exc:
            _log.error("Drift calculation error near element '%s': %s", name, exc)
            raise
        if abs(length) > min_length:
            count += 1
            yield name, elem, (f"{prefix}{count}", length, end, start)
        else:
            yield name, elem, None


class _ElementQueries:
    """Element queries shared by :class:`MachineLayout` and :class:`MachineModel`."""

    @staticmethod
    def _normalise_type_filter(
        lattice_type: Union[str, list, None],
        *,
        context: str,
    ) -> set[LatticeType] | None:
        if lattice_type is None:
            return None

        if isinstance(lattice_type, str):
            return {normalise_lattice_type(lattice_type, context=context)}

        if isinstance(lattice_type, list):
            return {
                normalise_lattice_type(value, context=context) for value in lattice_type
            }

        raise TypeError(f"{context} filter must be a str or list[str]")

    def get_all_elements(
        self,
        element_type: Union[str, list, None] = None,
        element_model: Union[str, list, None] = None,
        element_class: Union[str, list, None] = None,
        section_type: Union[str, list, None] = None,
    ) -> List[str]:
        """
        Get all elements in the lattice, or filter them by type/model/class
        # TODO function name implies this returns elements rather than names; rename?

        Parameters
        ----------
        element_type: str | list | None
            Filter by element type; if list, gather multiple types; if None, gather all.
        element_model: str | list | None
            Filter by element model; if list, gather multiple models; if None, gather all.
        element_class: str | list | None
            Filter by element hardware class; if list, gather multiple classes; if None, gather all.
        section_type: str | list | None
            Filter by section type; if list, gather multiple types; if None, gather all.

        Returns
        -------
        List[str]
            Filtered names of elements.
        """
        return self.elements_between(
            end=None,
            start=None,
            element_type=element_type,
            element_class=element_class,
            element_model=element_model,
            section_type=section_type,
        )


class BaseLatticeModel(ModelBase):
    """
    Base-level description for defining lattices. Allows dynamic extensibility via `append`, `remove` functions.

    This class should not be used for creating lattices from scratch; rather, use
    `laura.models.element_list.SectionLattice`, `laura.models.element_list.MachineLayout`.
    """

    name: str
    """Name of lattice model."""

    _basename: str

    master_lattice: str | None = None
    """Top-level directory containing lattice files."""

    functional_definitions: Union[str, Dict[str, Union[int, float]], None] = {}
    """Functional definitions for the lattice, e.g.
    ``{"quad1_k1l": -2, "cav1_phase": 90}``, or a path to a YAML file holding
    such a mapping. The lattice's elements resolve string-valued parameters
    against these (see :class:`~laura.models.base_models.FunctionalScope`)."""

    resolve_functional: bool = False
    """Resolution mode for this lattice's elements. When False (default),
    functional attributes are rendered as their definition name (a string); when
    True they are presented as resolved numbers."""

    revolution_frequency: float | None = None
    """The ring's revolution frequency [Hz], if this lattice is (part of) a closed ring."""

    _functional_source: str | None = None

    _functional_scope: FunctionalScope | None = None

    def model_post_init(self, __context) -> None:
        self._functional_source = (
            self.functional_definitions
            if isinstance(self.functional_definitions, str)
            else None
        )
        self.functional_definitions = load_functional_definitions(
            self.functional_definitions, self.master_lattice
        )
        self._functional_scope = FunctionalScope(
            self.functional_definitions, self.resolve_functional
        )
        elements = getattr(self, "elements", None)
        if isinstance(elements, ElementList) and not _FUNCTIONALS_VALIDATED.get():
            # (a machine that built this from checked elements has attached them)
            loaded = [e for e in elements.list() if isinstance(e, BaseElement)]
            validate_functional_references(
                loaded, self.functional_definitions, self._functional_source
            )
            attach_functional_scope(loaded, self._functional_scope)

    def __str__(self):
        return str({k: v.names() for k, v in getattr(self, self._basename).items()})

    def __repr__(self):
        return self.__str__()


class ElementList(ModelBase):
    """
    A container for an unordered dictionary of :class:`~laura.models.element.BaseElement`.
    """

    elements: Dict[str, Union[BaseElement, dict, None]]

    def __str__(self):
        return str(
            [
                e["name"] if isinstance(e, dict) else e.name
                for e in self.elements.values()
            ]
        )

    def __getitem__(self, item: str) -> int:
        return self.elements[item]

    @property
    def names(self) -> list:
        return [
            e["name"] if isinstance(e, dict) else e.name for e in self.elements.values()
        ]

    def index(self, element: Union[str, BaseElement]):
        if isinstance(element, str):
            return list(self.elements.keys()).index(element)
        return list(self.elements.values()).index(element)

    def _get_attributes_or_none(self, a):
        data = {}
        for k, v in self.elements.items():
            if v is not None and hasattr(v, a):
                data.update({k: getattr(v, a)})
            else:
                data.update({k: None})
        return data

    def __getattr__(self, a):
        try:
            return super().__getattr__(a)
        except Exception:
            # entries not loaded yet (None or raw dicts) cannot say, so only loaded ones decide
            loaded = [v for v in self.elements.values() if isinstance(v, BaseElement)]
            if loaded and not any(hasattr(v, a) for v in loaded):
                raise AttributeError(
                    f"No element in this list has an attribute {a!r}"
                ) from None
            data = self._get_attributes_or_none(a)
            if all([isinstance(d, (Union[BaseElement, None])) for d in data.values()]):
                return ElementList(elements=data)
            return data

    def list(self):
        return list(self.elements.values())


class SectionLattice(DeprecatedMethodAliases, BaseLatticeModel, _SectionLatticeBase):
    """
    A section of a lattice, consisting of a list of elements and their order along the beam path.
    """

    _DEPRECATED_METHOD_ALIASES = {
        "createDrifts": "create_drifts",
    }

    order: List[str]
    """Ordered list of element names."""

    elements: ElementList = Field(default_factory=ElementList)
    """Container for elements."""

    section_type: LatticeType = "beam"
    """Logical lattice type of this section (beam/rf/laser)."""

    geometry: LatticeGeometryEnum | None = None
    """Whether the reference orbit closes on itself (``open``/``closed``)."""

    reference_energy: float | None = None
    """Reference total energy of the design particle [eV], if known."""

    beampipe_aperture_type: Literal["elliptical", "circular", "rectangular"] | None = (
        None
    )
    """Beam pipe aperture shape [optional]"""

    beampipe_size: NonNegativeFloat | List[NonNegativeFloat] | None = None
    """Size of beam pipe [optional]"""

    beampipe_material: Optional[str] = None
    """Beam pipe material [optional]; see `BDSIM manual`_ for more details.

    .. _BDSIM manual: https://bdsim-collaboration.github.io/bdsim/sphinx/index.html#"""

    # other_elements: ElementList = ElementList(elements={})
    # TODO should we put this back in?

    _basename: str = "elements"

    _composed_by: Optional[str] = PrivateAttr(default=None)
    """Name of the layout whose frame this section's stored ``s`` belongs to,
    or ``None`` while it still sits in its own.  A section can be composed for
    only one beam path; :meth:`MachineLayout.arc_lengths` uses this."""

    _composed_frame: Any = PrivateAttr(default=None)
    """The frame :meth:`compose_onto` placed this section on, kept so that a
    later re-resolution measures the section's leading gap from its true
    predecessor rather than from the world origin."""

    _placed_sequentially: bool = PrivateAttr(default=False)
    """True if this section's positions were derived from ``order`` plus lengths
    rather than stated on the elements.  See :meth:`MachineLayout.arc_lengths`."""

    _s_surveyed: bool = PrivateAttr(default=False)
    """True if this section's positions are stated but its ``s`` is not, so
    ``s`` was counted from the first element's distance to the origin, which
    leaves out the extra path of any bend upstream.  See :meth:`chain_s_onto`."""

    _authored_order: Optional[List[Any]] = PrivateAttr(default=None)
    """The section's element list as written, before
    :func:`expand_section_order` flattened its ``repeat`` counts and nested
    lines — ``None`` when the authored list was already flat."""

    _repeat_origins: Dict[str, str] = PrivateAttr(default_factory=dict)
    """``{numbered name: original name}`` for the copies
    :meth:`number_repeated_elements` made, so an exporter can write the
    repetition back out as it was authored rather than as it was expanded."""

    @field_validator("section_type", mode="before")
    @classmethod
    def validate_section_type(cls, value: str | None) -> LatticeType:
        return normalise_lattice_type(value, context="section")

    @model_validator(mode="before")
    @classmethod
    def validate_elements(cls, data: Any) -> Any:
        """
        Turn a list of elements into an ``ElementList`` keyed and ordered by
        ``order``, dropping any element ``order`` does not mention.
        """
        if not isinstance(data, dict) or not isinstance(data.get("elements"), list):
            return data
        elemdict = {}
        for e in data["elements"]:
            nm = e.get("name") if isinstance(e, dict) else getattr(e, "name", None)
            if nm:
                elemdict[nm] = e
        return {
            **data,
            "elements": ElementList(
                elements={
                    e: elemdict[e] for e in (data.get("order") or []) if e in elemdict
                }
            ),
        }

    @property
    def names(self) -> List:
        """List of element names.

        Returns
        -------
        List
            List of element names.
        """
        return self.elements.names

    def __str__(self):
        return str(self.names)

    def __getitem__(self, item: Union[str, int, slice]) -> BaseModel | List[BaseModel]:
        if isinstance(item, int):
            return self.elements[self.names[item]]
        if isinstance(item, slice):
            return [self.elements[name] for name in self.names[item]]
        return self.elements[item]

    def __getattr__(self, a):
        try:
            return super().__getattr__(a)
        except Exception:
            return getattr(self.elements, a)

    def _get_all_elements(self) -> List:
        """
        Get a list of all the elements in order.

        Returns
        -------
        List
            Ordered list of elements.
        """
        # against the dict's keys, which are what `self.elements[e]` looks up:
        # `names` builds a fresh list per call, quadratic over a ring's order
        elements = self.elements.elements
        return [elements[e] for e in self.order if e in elements]

    def _collective_default(self, flag: str) -> bool:
        """Whether synthesised drifts should carry ``flag``: only if some real
        element already has it on. For ``csr_enable`` only the dipoles count:
        every element defaults it on, so switching it off on them is switching it off.
        """
        elements = self._get_all_elements()
        if flag == "csr_enable":
            elements = [
                e
                for e in elements
                if str(getattr(e, "hardware_type", "")).lower() == "dipole"
            ]
        return any(getattr(element.simulation, flag, False) for element in elements)

    def create_drifts(
        self,
        csr_enable: Optional[bool] = None,
        lsc_enable: Optional[bool] = None,
        lsc_bins: PositiveInt = 20,
        keep_diagnostic_length: bool = False,
    ):
        """Insert drifts into a sequence of 'elements'."""
        if csr_enable is None:
            csr_enable = self._collective_default("csr_enable")
        if lsc_enable is None:
            lsc_enable = self._collective_default("lsc_enable")
        return insert_drifts(
            self._beamline(keep_diagnostic_length),
            self.name + "_drift_",
            min_length=1e-12,
            simulation=DriftSimulationElement(
                csr_enable=csr_enable, lsc_enable=lsc_enable, lsc_bins=lsc_bins
            ),
        )

    def drift_lengths(self, keep_diagnostic_length: bool = False) -> Dict[str, float]:
        """:meth:`create_drifts`' names and lengths, in order, without building
        the drifts."""
        lengths = drift_lengths(
            self._beamline(keep_diagnostic_length),
            self.name + "_drift_",
            min_length=1e-12,
        )
        return {name: length for name, (length, _) in lengths.items()}

    def _beamline(self, keep_diagnostic_length: bool = False) -> Dict[str, Any]:
        """The elements :meth:`create_drifts` fills the gaps between: no
        subelements, and diagnostics at zero length unless asked otherwise."""
        elements = {}
        for elem in self._get_all_elements():
            if elem.subelement:
                continue
            if isinstance(elem, Diagnostic) and not keep_diagnostic_length:
                elem = elem.model_copy(
                    update={
                        "physical": elem.physical.model_copy(update={"length": 0.0})
                    }
                )
            elements[elem.name] = elem
        return elements

    def get_s_values(
        self, as_dict: bool = False, at_entrance: bool = False, starting_s: float = 0
    ) -> list | dict:
        """
        Get the S values for the elements in the lattice, as a cumulative sum of
        element and drift lengths.

        Parameters
        ----------
        as_dict: bool, optional
            If True, returns a dictionary with element names as keys and their S values as values.
        at_entrance: bool, optional
            If True, give each element's S value at its entrance rather than its exit.
        starting_s: float, optional
            Initial s position

        Returns
        -------
        list | dict
            A list or dictionary (see `as_dict`) of S values for the elements in the lattice.
        """
        lengths = self.drift_lengths()
        s = [starting_s]
        for length in lengths.values():
            s.append(s[-1] + length)
        s = s[:-1] if at_entrance else s[1:]
        if as_dict:
            return dict(zip(lengths, s))
        return list(s)

    def get_resolved_s_values(
        self, as_dict: bool = False, at_entrance: bool = False
    ) -> list | dict:
        """
        Get true arc-length S values for the elements in the lattice, sourced
        from the resolved :class:`~laura.models.trajectory.Trajectory` built by
        :meth:`resolve_positions` (bend-aware, ``reference_placement``-aware).

        Drifts from :meth:`create_drifts`, which have no ``physical.s``, are
        projected onto the trajectory. Falls back to :meth:`get_s_values` if
        ``resolve_positions`` was never run.

        Parameters
        ----------
        as_dict: bool, optional
            If True, returns a dictionary with element names as keys and their
            S values as values.
        at_entrance: bool, optional
            If True, returns each element's S value at its start rather than
            its middle.

        Returns
        -------
        list | dict
            A list or dictionary of resolved S values for the elements in the
            lattice, in the same order as :meth:`create_drifts`.
        """
        elems = self.create_drifts()

        traj = None
        for e in elems.values():
            phys = getattr(e, "physical", None)
            t = getattr(phys, "_trajectory", None) if phys is not None else None
            if t is not None:
                traj = t
                break
        if traj is None:
            return self.get_s_values(as_dict=as_dict, at_entrance=at_entrance)

        svals = []
        for e in elems.values():
            phys = e.physical
            if phys.s is not None:
                s_mid = phys.s
            else:
                s_mid = traj.s_at_xyz(phys.middle)
            svals.append(s_mid - phys.length / 2.0 if at_entrance else s_mid)

        if as_dict:
            return dict(zip([e.name for e in elems.values()], svals))
        return svals

    # ── s-coordinate support ───────────────────────────────────────────────────

    def _ordered_physicals(self, element_registry: dict) -> List[tuple]:
        """``(name, physical)`` pairs for the section, in ``order``."""
        pairs = []
        for name in self.order:
            elem = element_registry.get(name)
            if elem is None or not hasattr(elem, "physical") or elem.physical is None:
                continue
            pairs.append((name, elem.physical))
        return pairs

    def is_sequential(self, element_registry: dict) -> bool:
        """True if any element in this section is awaiting a position.
        This is the trigger for drift-based placement.
        """
        return any(
            not getattr(phys, "_position_stated", True)
            for _, phys in self._ordered_physicals(element_registry)
        )

    def number_repeated_elements(self, element_registry: dict) -> Dict[str, str]:
        """Give each occurrence of a repeated name in ``order`` its own element.

        A drift-based lattice reuses names freely, but a
        :class:`MachineModel` stores one placement per name.  Each
        occurrence therefore gets its own copy under a numbered name (``D1.1``,
        ``D1.2``, ...).

        Returns ``{new name: original name}`` for the copies made
        so the caller can retire originals nothing refers to any more.
        """
        numbered = number_repeated_names(self.order)
        if numbered == self.order:
            return {}
        renamed: Dict[str, str] = {}
        for old, new in zip(self.order, numbered):
            if new == old:
                continue
            source = element_registry.get(old)
            if source is None:
                continue
            clone = source.model_copy(deep=True)
            clone.name = new
            element_registry[new] = clone
            self.elements.elements[new] = clone
            renamed[new] = old
        self.order = numbered
        self._repeat_origins = renamed
        return renamed

    def _resolve_sequential_placement(self, element_registry: dict) -> bool:
        """Place unpositioned elements by accumulating lengths along ``order``.

        This is drift-based (sequential) placement, hand-written ``Drift``
        elements included, no ``s`` or xyz written on any of them.
        The section is normalised to ``s``.

        An element that states a position (with ``s``) anchors the line: accumulation
        resumes from its exit.

        Returns ``True`` if this section was sequential and has been normalised.
        """
        if not self.is_sequential(element_registry):
            return False
        pairs = self._ordered_physicals(element_registry)

        current_s = 0.0
        anchored = False
        for name, phys in pairs:
            length = phys.length

            if getattr(phys, "_position_stated", True):
                if phys.reference_placement is not None:
                    continue
                if phys.s is None:
                    continue
                stated_start = _s_start_of(phys)
                if anchored and not math.isclose(
                    stated_start, current_s, rel_tol=1e-9, abs_tol=1e-9
                ):
                    warn(
                        f"Section '{self.name}': element '{name}' states s="
                        f"{stated_start:.6g} at its entrance, but the elements before "
                        f"it accumulate to {current_s:.6g}.  The stated value wins and "
                        "re-anchors the rest of the line.",
                        stacklevel=2,
                    )
                current_s = stated_start + length
                anchored = True
                continue

            current_s += length
            phys.s_point = "end"
            phys.s = current_s
            object.__setattr__(phys, "_position_stated", True)
            phys.middle = None
            anchored = True

        return True

    def _detect_coordinate_system(self, element_registry: dict) -> str:
        """Return ``'s'``, ``'global'``, or ``'reference'`` for this section.

        An element is *pending-s* only when ``s`` is set but ``middle`` is still
        ``None``; one with both (e.g. after a round-trip) counts as global.

        Raises :exc:`ValueError` if pending-s and explicit-xyz elements are
        mixed (``reference_placement``-only elements are always allowed).
        """
        has_global = False
        has_s_pending = False
        for name in self.order:
            elem = element_registry.get(name)
            if elem is None or not hasattr(elem, "physical") or elem.physical is None:
                continue
            phys = elem.physical
            if phys.reference_placement is not None:
                continue
            if phys.s is not None and phys.middle is None:
                has_s_pending = True
            elif phys.middle is not None:
                has_global = True
        if has_s_pending and has_global:
            raise ValueError(
                f"Section '{self.name}': cannot mix s-coordinate and global-coordinate "
                "positioning.  All positioned elements must use the same system.  "
                "A sequentially-placed (drift-based) line reaches here already "
                "normalised to s, so anchor it with 's' rather than with "
                "'middle'/'position'/'centre'."
            )
        return "s" if has_s_pending else ("global" if has_global else "reference")

    def _resolve_s_coordinates(self, element_registry: dict) -> Optional[Trajectory]:
        """Integrate the design orbit and place all s-specified elements.

        Elements are sorted by their s_start value and placed sequentially.
        Straight-line drifts fill any gaps between elements.  For bent elements
        the arc geometry from ``_physical_angle`` is used.

        Returns the :class:`~laura.models.trajectory.Trajectory` built during
        integration, or ``None`` if there are no s-specified elements.
        """
        s_elems = [
            element_registry[n]
            for n in self.order
            if element_registry.get(n) is not None
            and hasattr(element_registry[n], "physical")
            and element_registry[n].physical is not None
            and element_registry[n].physical.s is not None
            and element_registry[n].physical.middle is None
        ]
        if not s_elems:
            return None

        def _s_start(elem: object) -> float:
            return _s_start_of(elem.physical)

        def _compare_s_start(a: object, b: object) -> int:
            sa, sb = _s_start(a), _s_start(b)
            if math.isclose(sa, sb, rel_tol=1e-9, abs_tol=1e-9):
                return 0
            return -1 if sa < sb else 1

        s_elems_sorted = sorted(s_elems, key=cmp_to_key(_compare_s_start))

        current_s = 0.0
        current_pos = np.zeros(3)
        current_r = np.eye(3)

        s_list: list[float] = [0.0]
        pos_list: list[np.ndarray] = [np.zeros(3)]
        rot_list: list[np.ndarray] = [np.eye(3)]

        for elem in s_elems_sorted:
            phys = elem.physical
            l = phys.length
            angle = phys._physical_angle
            s_elem_start = _s_start(elem)
            s_elem_end = s_elem_start + l

            # Drift to element entry
            if s_elem_start > current_s + 1e-12:
                drift = s_elem_start - current_s
                current_pos = current_pos + current_r @ np.array([0.0, 0.0, drift])
                current_s = s_elem_start
                s_list.append(current_s)
                pos_list.append(current_pos.copy())
                rot_list.append(current_r.copy())

            overlaps = len(s_list) > 1 and s_elem_start < current_s - TOUCHING
            if overlaps:
                # starts inside what is already placed: begin on that orbit at its own s
                # linear between the start/middle/end samples, so inside a bend it is the chord
                traced = Trajectory(np.array(s_list), np.array(pos_list), np.array(rot_list))
                start_pos = traced._lerp_pos(s_elem_start)
                start_r = traced.rotation_at_s(s_elem_start)
            else:
                start_pos, start_r = current_pos, current_r

            tilt = _bend_tilt(elem)
            if tilt:
                cz, sz = np.cos(tilt), np.sin(tilt)
                rz = np.array([[cz, -sz, 0.0], [sz, cz, 0.0], [0.0, 0.0, 1.0]])
                elem_r = start_r @ rz
            else:
                rz = None
                elem_r = start_r

            # Compute middle and end positions
            if abs(angle) < 1e-9:
                mid_pos = start_pos + start_r @ np.array([0.0, 0.0, l / 2.0])
                end_pos = start_pos + start_r @ np.array([0.0, 0.0, l])
                exit_r = start_r.copy()
            else:
                # Arc in the bend plane using LAURA's Ry(-angle) convention.
                rho = l / angle
                half = angle / 2.0
                local_mid = np.array(
                    [rho * (1.0 - np.cos(half)), 0.0, rho * np.sin(half)]
                )
                local_end = np.array(
                    [rho * (1.0 - np.cos(angle)), 0.0, rho * np.sin(angle)]
                )
                mid_pos = start_pos + elem_r @ local_mid
                end_pos = start_pos + elem_r @ local_end
                ct, st = np.cos(angle), np.sin(angle)
                ry_neg = np.array([[ct, 0.0, st], [0.0, 1.0, 0.0], [-st, 0.0, ct]])
                exit_r = elem_r @ ry_neg if rz is None else elem_r @ ry_neg @ rz.T

            # Set world-frame middle on the element
            phys.middle = Position.from_list(mid_pos.tolist())

            if "rotation" not in phys.model_fields_set:
                yaw, pitch, roll = rotation_matrix_to_euler(start_r)
                phys.rotation = Rotation(theta=yaw, phi=pitch, psi=roll)
                phys.global_rotation = Rotation(theta=0.0, phi=0.0, psi=0.0)

            if overlaps and s_elem_end <= current_s:
                continue  # wholly inside: the orbit is already traced past it
            if overlaps:
                s_list.append(s_elem_end)
                pos_list.append(end_pos)
                rot_list.append(exit_r)
            else:
                s_list.extend([s_elem_start + l / 2.0, s_elem_end])
                pos_list.extend([mid_pos, end_pos])
                rot_list.extend([start_r.copy(), exit_r])

            current_pos = end_pos
            current_r = exit_r
            current_s = s_elem_end

        return Trajectory(np.array(s_list), np.array(pos_list), np.array(rot_list))

    def _build_trajectory_and_assign_s(
        self, element_registry: dict
    ) -> Optional[Trajectory]:
        """Build a :class:`~laura.models.trajectory.Trajectory` from all resolved elements.

        Walks elements in section order, traces the arc-length through start /
        middle / end of each element, assigns the arc-length ``s`` value (at
        middle) back onto each element's physical block, and attaches the
        trajectory as ``phys._trajectory`` for bidirectional sync.
        An uncomposed section starts counting from the arc length its own first
        element states, not from zero.
        """
        if self._composed_frame is not None:
            current_s, prev_end, _ = self._composed_frame
            prev_end = np.array(prev_end)
        else:
            current_s = 0.0
            prev_end = None
            for name in self.order:
                phys = getattr(element_registry.get(name), "physical", None)
                if phys is None or phys.middle is None:
                    continue
                if phys.s is not None:
                    current_s = _s_start_of(phys)
                    start = phys.start
                    prev_end = np.array([start.x, start.y, start.z])
                self._s_surveyed = phys.s is None and not self._placed_sequentially
                break

        s_list = [current_s]
        pos_list = [np.zeros(3) if prev_end is None else prev_end.copy()]
        rot_list = [np.eye(3)]

        elements_to_wire: list[PhysicalElement] = []
        prev_phys: Optional[PhysicalElement] = None

        for name in self.order:
            elem = element_registry.get(name)
            if elem is None or not hasattr(elem, "physical") or elem.physical is None:
                continue
            phys = elem.physical
            if phys.middle is None:
                continue
            try:
                start = phys.start
                start_arr = np.array([start.x, start.y, start.z])
            except RuntimeError:
                continue

            if prev_phys is not None:
                gap = signed_gap(prev_phys, start_arr)
            elif prev_end is not None:
                gap = float(np.linalg.norm(start_arr - prev_end))
            else:
                gap = float(np.linalg.norm(start_arr))
            s_elem_start = current_s + gap

            mid_arr = np.array([phys.middle.x, phys.middle.y, phys.middle.z])
            s_elem_mid = s_elem_start + phys.length / 2.0

            try:
                end = phys.end
                end_arr = np.array([end.x, end.y, end.z])
                prev_phys = phys
            except RuntimeError:
                end_arr = mid_arr
                prev_phys = None
            s_elem_end = s_elem_start + phys.length

            s_list.extend([s_elem_start, s_elem_mid, s_elem_end])
            pos_list.extend([start_arr, mid_arr, end_arr])
            rot_list.extend(
                [phys.rotation_matrix, phys.rotation_matrix, phys.end_rotation_matrix]
            )

            phys._trajectory = None
            phys.s_point = "middle"
            phys.s = s_elem_mid

            current_s = s_elem_end
            prev_end = end_arr
            elements_to_wire.append(phys)

        traj = Trajectory(np.array(s_list), np.array(pos_list), np.array(rot_list))
        for phys in elements_to_wire:
            phys._trajectory = traj
        return traj

    def exit_frame(self, element_registry: dict):
        """``(arc length, position, rotation matrix)`` at this section's exit.

        The frame a following section starts from. ``None`` if the section has
        nothing placed.
        """
        last = None
        for name in self.order:
            elem = element_registry.get(name)
            phys = getattr(elem, "physical", None)
            if phys is not None and phys.middle is not None:
                last = phys
        if last is None:
            return None
        return (
            last.s + (last.length or 0.0) / 2.0,
            np.array(last.end.array),
            last.end_rotation_matrix,
        )

    def compose_onto(self, element_registry: dict, frame) -> None:
        """Move this section so its entrance sits at *frame*.

        A section is resolved in its own frame, starting at the world origin
        pointing along +z.

        The trajectory is transformed by the same rigid motion rather than
        rebuilt: :meth:`_build_trajectory_and_assign_s` measures ``s`` from the
        world origin, which would discard the offset this method just applied.
        """
        if frame is None:
            return
        s_offset, origin, rotation = frame

        physicals = []
        for name in dict.fromkeys(self.order):
            elem = element_registry.get(name)
            phys = getattr(elem, "physical", None)
            if phys is not None and phys.middle is not None:
                physicals.append(phys)
        if not physicals:
            return

        source = next(
            (p._trajectory for p in physicals if p._trajectory is not None), None
        )
        for phys in physicals:
            moved = origin + rotation @ np.array(phys.middle.array)
            yaw, pitch, roll = rotation_matrix_to_euler(rotation @ phys.rotation_matrix)
            phys._trajectory = None
            phys.middle = Position.from_list(moved.tolist())
            phys.rotation = Rotation(theta=yaw, phi=pitch, psi=roll)
            phys.global_rotation = Rotation(theta=0.0, phi=0.0, psi=0.0)
            phys.s = phys.s + s_offset

        if source is not None:
            moved_traj = Trajectory(
                source._s + s_offset,
                (rotation @ source._pos.T).T + origin,
                rotation @ source._rots,
            )
            for phys in physicals:
                phys._trajectory = moved_traj
        self._composed_frame = frame

    def chain_s_onto(self, element_registry: dict, frame) -> None:
        """Continue a surveyed section's ``s`` from frame, the exit of its predecessor.
        Its positions are global and stay put, but its ``s`` started at its first
        element's distance from the origin.
        """
        if frame is None or not self._s_surveyed:
            return
        physicals = [
            p
            for p in (
                getattr(element_registry.get(n), "physical", None)
                for n in dict.fromkeys(self.order)
            )
            if p is not None and p.middle is not None
        ]
        if not physicals:
            return
        s_exit, exit_pos, rotation = frame
        step = np.array(physicals[0].start.array) - np.asarray(exit_pos)
        gap = float(np.linalg.norm(step))
        if gap >= TOUCHING:
            gap = float(np.copysign(gap, step @ np.asarray(rotation)[:, 2]))
        ds = s_exit + gap - _s_start_of(physicals[0])
        traj = physicals[0]._trajectory
        for phys in physicals:
            phys._trajectory = None  # or setting s would move it along the trajectory
            phys.s = phys.s + ds
        if traj is not None:
            moved = Trajectory(traj._s + ds, traj._pos, traj._rots)
            for phys in physicals:
                phys._trajectory = moved
        self._s_surveyed = False

    def resolve_positions(self, element_registry: dict) -> Optional[Trajectory]:
        """Resolve all positioning modes and build the section trajectory.

        Handles three positioning modes in order:

        1. ``reference_placement`` — resolved first, via
           :meth:`resolve_reference_placements`.
        2. ``s``-coordinate — the design orbit is integrated from s=0 at
           the global origin to place each element.
        3. Global xyz (``middle``) — already resolved; s-values and trajectory
           attachment are computed from the existing positions.

        Mixing s and explicit-xyz positioning raises :exc:`ValueError`.

        Returns the :class:`~laura.models.trajectory.Trajectory` for this
        section, or ``None`` if no physical elements are present.
        """
        coord_sys = self._detect_coordinate_system(element_registry)

        # Step 1: resolve reference_placements (unchanged logic)
        self.resolve_reference_placements(element_registry)

        # Step 2: resolve s-coordinates (integrates trajectory)
        traj: Optional[Trajectory] = None
        if coord_sys == "s":
            traj = self._resolve_s_coordinates(element_registry)

        # Step 3: build trajectory and assign s to all elements
        traj = self._build_trajectory_and_assign_s(element_registry)
        return traj

    # ── end s-coordinate support ───────────────────────────────────────────────

    def resolve_reference_placements(self, element_registry: dict) -> None:
        """Resolve any ``reference_placement`` specs in this section.

        Iterates elements in order and, for each one whose physical block
        carries a ``reference_placement``, computes the world-frame ``middle``
        position (and orientation) from the named reference element's frame.

        Parameters
        ----------
        element_registry:
            Mapping of element name → element object covering at minimum all
            elements that might be referenced.  Typically ``MachineModel.elements``.
        """
        for name in self.order:
            elem = element_registry.get(name)
            if elem is None or not hasattr(elem, "physical"):
                continue
            phys = elem.physical
            if phys.reference_placement is None:
                continue

            rp = phys.reference_placement
            ref_name = rp.element
            if ref_name not in element_registry:
                raise ValueError(
                    f"reference_placement on '{name}' names element '{ref_name}' "
                    f"which does not exist in the element registry."
                )
            ref_elem = element_registry[ref_name]
            if not hasattr(ref_elem, "physical"):
                raise ValueError(
                    f"reference_placement on '{name}' names element '{ref_name}' "
                    f"which has no physical data."
                )
            ref_phys = ref_elem.physical

            # Reference point position and rotation matrix in world frame
            if rp.point == "end":
                ref_pos = ref_phys.end
                ref_r = ref_phys.end_rotation_matrix
            elif rp.point == "start":
                ref_pos = ref_phys.start
                ref_r = ref_phys.rotation_matrix  # entry frame = element rotation
            else:  # "middle"
                ref_pos = ref_phys.middle
                ref_r = ref_phys.rotation_matrix

            # Compute new world-frame middle position
            if rp.offset is not None:
                off = np.array([rp.offset.x, rp.offset.y, rp.offset.z])
                delta = ref_r @ off
            elif rp.world_offset is not None:
                delta = np.array(
                    [rp.world_offset.x, rp.world_offset.y, rp.world_offset.z]
                )
            elif rp.s_offset is not None:
                # s_offset is a scalar along the local beam direction (z-axis of ref frame)
                delta = ref_r @ np.array([0.0, 0.0, rp.s_offset])
            else:
                delta = np.zeros(3)

            new_mid = np.array([ref_pos.x, ref_pos.y, ref_pos.z]) + delta

            phys.reference_placement = None
            phys.middle = Position.from_list(new_mid)

            # Determine resolved rotation matrix
            if "rotation" not in phys.model_fields_set:
                resolved_r = ref_r
            else:
                ur = phys.rotation
                r_user = euler_angles_to_rotation_matrix(ur.theta, ur.phi, ur.psi)
                resolved_r = ref_r @ r_user

            yaw, pitch, roll = rotation_matrix_to_euler(resolved_r)
            phys.rotation = Rotation(theta=yaw, phi=pitch, psi=roll)
            phys.global_rotation = Rotation(theta=0.0, phi=0.0, psi=0.0)


class LayoutPass(BaseModel):
    """One traversal of one section by one beam path.

    A layout's ``passes`` are its beam order, one entry per occurrence.
    ``MachineLayout.sections`` is keyed by name and so cannot say that a
    section is entered twice, while this class can.

    The two ways a section comes up twice are not the same thing (see
    ``MachineModel._expand_layout_repeats``):

    * **Repetition** -- N devices at N positions. Expansion has already given
      each occurrence its own section (``ARC.1``, ``ARC.2``), so those arrive
      here as ordinary passes with ``number`` unset.  Nothing about them is
      shared.
    * **Multipass** -- one device entered N times, declared with
      ``multipass: N`` on the layout entry.  Those passes name the *same*
      section and carry ``number`` 1, 2, ...  The hardware is shared.
    """

    section: str
    """Name of the section this pass traverses."""

    direction: int = 1
    """``1`` forwards, ``-1`` backwards. A property of the path, not of the
    section, which is why it lives here and not on :class:`SectionLattice`."""

    number: int | None = None
    """Multipass occurrence number, counting from 1. ``None`` for an ordinary
    single traversal, and for repetition."""

    momentum: float | None = None
    """Beam reference momentum on this pass, in eV/c (multipass only).

    Pass 1 is the reference: the stored value is what the magnet does there,
    and :meth:`MachineLayout.pass_strengths` scales pass N by
    ``Brho(1)/Brho(N)``. Stated on every pass of a section or none.
    """

    overrides: Dict[str, Dict[str, Any]] = {}
    """Element values that hold on this pass only (i.e. multipass only),
    ``{element_name: {attribute_path: value}}``, e.g. an accelerating pass and
    a decelerating pass through one cavity::

        - LINAC: {multipass: 2, overrides: {CAV_01: {cavity.phase: 180}}}
    """

    def __repr__(self) -> str:
        pass_number = "" if self.number is None else f" #{self.number}"
        arrow = "" if self.direction == 1 else " (reversed)"
        return f"<LayoutPass {self.section}{pass_number}{arrow}>"


class MachineLayout(_ElementQueries, BaseLatticeModel, _MachineLayoutBase):
    """
    A machine layout, consisting of a dictionary of lattice sections.
    This class could represent a full beam path, for example.
    """

    sections: Dict[str, SectionLattice]  # = Field(frozen=True)
    """Dictionary of :class:`~laura.models.element_list.SectionLattice`, keyed by name."""

    passes: List[LayoutPass] = []
    """The beam order, one :class:`LayoutPass` per section traversal.

    Empty for a layout built without one, in which case beam order falls 
    back to ``sections`` insertion order."""

    master_lattice: str | None = None
    """Directory containing lattice files. """

    layout_type: LatticeType = "beam"
    """Logical lattice type of this path (beam/rf/laser)."""

    particle: str | None = None
    """Design particle species for this layout, overriding the machine-wide
    value."""

    settings: Dict[str, Dict[str, Any]] = {}
    """Values this beam path runs its devices at, where they differ from the
    stored element: ``{element_name: {attribute_path: value}}``.

    For a device shared by several beam paths that each run it differently,
    such as an undulator-hall quadrupole matched one way for one injector and
    another way for another. The element keeps one value, and each path states
    its own::

        layout_metadata:
          sc_hxr: {settings: {Q5: {magnetic.multipoles.K1L.normal: 0.051}}}

    Unlike a pass's ``overrides``, which say what differs between traversals
    of one path, these hold for the whole path. They are applied to copies
    whenever the path is exported (see
    :meth:`~laura.translator.converters.layout.MachineLayoutTranslator.from_layout`)
    or read one element at a time (:meth:`element_on_pass`), and never to the
    shared element itself. A change made to that element therefore does not
    reach a path that sets the same value here.
    """

    _basename: str = "sections"

    _direction: Dict[str, int] = PrivateAttr(default_factory=dict)
    """``{section name: -1}`` for sections this beam path traverses backwards.
    Set from the layouts file; a section is shared, so this belongs to the path
    rather than to the section."""

    @field_validator("layout_type", mode="before")
    @classmethod
    def validate_layout_type(cls, value: str | None) -> LatticeType:
        return normalise_lattice_type(value, context="layout")

    def model_post_init(self, __context):
        super().model_post_init(__context)
        self.functional_definitions = load_functional_definitions(
            self.functional_definitions, self.master_lattice
        )
        all_elems = [elem for _, elem in self._beam_walk()]
        if len(all_elems) > 0:
            # Stub dicts appear while a model is being built incrementally and
            # carry no physical block to collect.
            if isinstance(all_elems[-1], dict):
                return
            self._all_elements = [
                elem for elem in all_elems if isinstance(elem, PhysicalBaseElement)
            ]
        else:
            self._all_elements = {}

    def _sections_in_beam_order(self) -> List[SectionLattice]:
        """The sections this path traverses, in order, one entry per pass.

        ``passes`` is the authority when it is set, because it is the only
        thing that survives a section being entered twice.
        """
        if not self.passes:
            return list(self.sections.values())
        return [self.sections[entry.section] for entry in self._passes_in_beam_order()]

    def _passes_in_beam_order(self) -> List[LayoutPass]:
        """:attr:`passes`, minus any naming a section this layout does not hold.
        Index-for-index with :meth:`_sections_in_beam_order`.
        """
        return [entry for entry in self.passes if entry.section in self.sections]

    def _beam_walk(self) -> List[tuple[int, BaseElement]]:
        """``(traversal number, element)`` in beam order.

        A multipass section yields its elements once per pass, and they are the
        same objects both times.
        """
        walk = []
        for traversal, section in enumerate(self._sections_in_beam_order()):
            registry = section.elements.elements
            seen = set()
            for name in section.order:
                if name in registry and name not in seen:
                    seen.add(name)
                    walk.append((traversal, registry[name]))
        return walk

    @staticmethod
    def _qualify(names: List[str], multipass: bool) -> List[str]:
        """Number the occurrences of a repeated name, ``NAME#1``, ``NAME#2``.

        Follows :func:`~laura.utils.naming.number_repeated_names`: a name that
        occurs once is left bare, so only what is actually ambiguous grows a
        suffix. Off entirely unless the path is multipass.
        """
        if not multipass:
            return list(names)
        totals: Dict[str, int] = {}
        for name in names:
            totals[name] = totals.get(name, 0) + 1
        seen: Dict[str, int] = {}
        keys = []
        for name in names:
            seen[name] = seen.get(name, 0) + 1
            keys.append(
                f"{name}{OCCURRENCE_SEPARATOR}{seen[name]}"
                if totals[name] > 1
                else name
            )
        return keys

    def _occurrence_keys(self) -> List[str]:
        """:attr:`elements`, with each pass of a multipass element addressable."""
        return self._qualify(self._get_all_element_names(), self.is_multipass)

    def _traversal_direction(
        self, traversal: int, override: Optional[Dict[str, int]]
    ) -> int:
        """Whether traversal *n* runs forwards (1) or backwards (-1).

        Direction is a property of the pass, not of the section.
        """
        sections = self._sections_in_beam_order()
        name = sections[traversal].name if traversal < len(sections) else None
        if override is not None:
            return override.get(name, 1)
        entries = self._passes_in_beam_order()
        if entries:
            return entries[traversal].direction
        return self._direction.get(name, 1)

    @property
    def is_multipass(self) -> bool:
        """Whether any section on this path is entered more than once.
        True only for declared multipass.
        """
        return any(entry.number is not None for entry in self.passes)

    def pass_strengths(self, number: int, section: str = None) -> Dict[str, float]:
        """Integrated multipole strengths as pass ``number`` sees them.

        One magnet at one current holds one **field**, so the field is
        resolved once and normalised per pass (with pass 1 as reference)::

            field  = get_gradient(momentum of pass 1)
            KnL(N) = field * length / Brho(momentum of pass N)

        Returns ``{element_name: KnL}`` for the magnetic elements of the
        section that pass traverses, in beam order.

        ``section`` names which one when more than one is multipass -- for a
        multi-turn ERL, both ``LINAC`` and ``ARC`` have a pass 2.

        Raises
        ------
        LatticeError
            If this path is not multipass, if ``number`` is not one of its
            passes, if ``number`` names a pass of more than one section and
            no ``section`` was given, or if the passes carry no ``momentum``.
        """
        if not self.is_multipass:
            raise LatticeError(
                f"Beam path '{self.name}' is not multipass, so it has no "
                "per-pass strengths: every element is entered once and its "
                "stored strength is the answer."
            )
        passes = [
            entry
            for entry in self.passes
            if entry.number == number and (section is None or entry.section == section)
        ]
        if not passes:
            available = sorted(
                {
                    (entry.section, entry.number)
                    for entry in self.passes
                    if entry.number is not None
                    and (section is None or entry.section == section)
                }
            )
            raise LatticeError(
                f"Beam path '{self.name}' has no pass {number}"
                + ("" if section is None else f" of section '{section}'")
                + f"; it makes {available}."
            )
        if len(passes) > 1:
            raise LatticeError(
                f"Beam path '{self.name}' enters "
                f"{sorted(entry.section for entry in passes)} on pass "
                f"{number}. Name the section as well, e.g. "
                f"pass_strengths({number}, "
                f"'{sorted(entry.section for entry in passes)[0]}')."
            )
        entry = passes[0]
        reference = next(
            (
                other
                for other in self.passes
                if other.section == entry.section and other.number == 1
            ),
            None,
        )
        if entry.momentum is None or reference is None or reference.momentum is None:
            raise LatticeError(
                f"Pass {number} of '{entry.section}' on beam path "
                f"'{self.name}' states no 'momentum', so its strengths cannot "
                "be resolved."
            )

        section = self.sections.get(entry.section)
        strengths: Dict[str, float] = {}
        for name in [] if section is None else section.order:
            element = section.elements.elements.get(name)
            magnetic = getattr(element, "magnetic", None)
            if magnetic is None or not getattr(magnetic, "length", 0):
                continue
            if entry.direction == -1:
                magnetic = reverse_element(element).magnetic
            field = magnetic.get_gradient(reference.momentum)
            strengths[name] = field * magnetic.length / brho(entry.momentum)
        return strengths

    def _pass_entry(self, base: str, number: int) -> "LayoutPass | None":
        """The pass numbered ``number`` whose section contains ``base``."""
        for entry in self.passes:
            if entry.number != number:
                continue
            section = self.sections.get(entry.section)
            if section is not None and base in section.order:
                return entry
        return None

    def apply_pass_values(self, element, entry: "LayoutPass", base: str) -> None:
        """Set on ``element`` the values pass ``entry`` gives ``base``, in place.

        Strengths first, then the author's ``overrides``. Used by export
        and by a caller resolving one element at a time.
        """
        magnetic = getattr(element, "magnetic", None)
        if entry.momentum is not None and magnetic is not None:
            kl = self.pass_strengths(entry.number, entry.section).get(base)
            if kl is not None:
                magnetic.kl = kl
        for path, value in entry.overrides.get(base, {}).items():
            set_attr_by_path(element, path, value)

    def apply_settings(self, element, base: str) -> None:
        """Set on ``element`` the :attr:`settings` this path gives ``base``,
        in place."""
        for path, value in self.settings.get(base, {}).items():
            set_attr_by_path(element, path, value)

    def pass_momentum(self, name: str) -> float | None:
        """The momentum stated for the pass ``NAME#N`` addresses, in eV/c.

        ``None`` for an unqualified name, an unknown pass, or a pass that
        states none.
        """
        base, number = split_occurrence(name)
        if number is None:
            return None
        entry = self._pass_entry(base, number)
        return None if entry is None else entry.momentum

    def element_on_pass(self, name: str):
        """A copy of ``NAME#N``'s element as that pass sees it, flat-named.

        ``get_element`` deliberately returns the shared device for any
        selector. This makes a copy for a single pass,
        named as a flattened export names it (:func:`flatten_occurrence`),
        carrying this path's :attr:`settings`, then that pass's strengths and
        overrides.

        An unqualified ``NAME`` that this path has :attr:`settings` for gives
        a copy carrying them.

        Returns ``None`` for any other unqualified name, an unknown pass, or an
        element no pass of that number reaches, so a caller can fall back to
        the shared device.

        .. note::

           Reversal is **not** applied. ``pass_strengths`` already carries the
           sign of a backwards traversal, which belongs to the line rather
           than the element. Use the flattened export for a reversed pass.
        """
        base, number = split_occurrence(name)
        if number is None:
            if base not in self.settings:
                return None
            source = next(
                (
                    section.elements.elements[base]
                    for section in self.sections.values()
                    if base in section.elements.elements
                ),
                None,
            )
            if source is None:
                return None
            element = source.model_copy(deep=True)
            self.apply_settings(element, base)
            return element
        entry = self._pass_entry(base, number)
        if entry is None:
            return None
        source = self.sections[entry.section].elements.elements.get(base)
        if source is None:
            return None
        element = source.model_copy(deep=True)
        element.name = flatten_occurrence(name)
        self.apply_settings(element, base)
        self.apply_pass_values(element, entry, base)
        self._move_to_arc(element, self.arc_lengths().get(name))
        return element

    @staticmethod
    def _move_to_arc(element, entrance: float | None) -> None:
        """Put ``element``'s ``s`` at this path's arc length for its entrance."""
        phys = getattr(element, "physical", None)
        if phys is None or phys.s is None or entrance is None:
            return
        offset = entrance + (phys.length or 0.0) / 2.0 - phys.s
        # positions are read off the trajectory at s; the device has not moved
        trajectory = phys._trajectory
        if trajectory is not None:
            phys._trajectory = Trajectory(trajectory._s + offset, trajectory._pos, trajectory._rots)
        phys.s = phys.s + offset

    @property
    def names(self) -> List:
        """
        Names of lattice sections

        Returns
        -------
        List
            Names of :attr:`~sections`
        """
        return list(self.sections.keys())

    def __str__(self):
        return str([k for k, v in self.sections.items()])

    def __getattr__(self, item: str):
        try:
            return super().__getattr__(item)
        except AttributeError:
            return getattr(self.sections, item)

    def __getitem__(self, item: str | int) -> SectionLattice:
        """A section by name, or by position along the beam path (a section
        entered twice counts twice)."""
        if isinstance(item, int):
            return self._sections_in_beam_order()[item]
        return self.sections[item]

    @staticmethod
    def _section_origin(section: "SectionLattice") -> float:
        """The arc length a composed section's stored values are measured from.

        Zero while a section still sits in its own frame.  Subtracting it puts
        every section back into section-local coordinates, which is the only
        footing on which a *different* beam path can re-offset it.
        """
        frame = section._composed_frame
        return frame[0] if frame is not None else 0.0

    def _section_span(self, section: "SectionLattice") -> tuple[float, float]:
        """``(first entrance, last exit)`` of a section, in section-local terms.

        Returning the span rather than just the far end lets a reversed section
        be mirrored about *itself*.
        """
        origin = self._section_origin(section)
        lo, hi = None, None
        for name in section.order:
            elem = section.elements.elements.get(name)
            phys = getattr(elem, "physical", None)
            if phys is None or phys.s is None:
                continue
            entrance = _s_start_of(phys) - origin
            lo = entrance if lo is None else min(lo, entrance)
            hi = max(hi or 0.0, entrance + (phys.length or 0.0))
        return (lo or 0.0), (hi or 0.0)

    def arc_lengths(
        self, direction: Optional[Dict[str, int]] = None
    ) -> Dict[str, float]:
        """Arc length of each element's *entrance* along this beam path.

        An element carries one ``s``, resolved in its own section's frame:

        * A **sequentially-placed** section (see
          :meth:`SectionLattice._resolve_sequential_placement`) starts at its
          own ``s = 0``, because placement runs per section and a section may
          appear in several layouts with different predecessors. They are
          chained, giving each one the offset its position in this path.
          A section whose elements state absolute positions already
          has a meaningful ``s`` and is not shifted.
        * A section this path traverses **backwards** measures its arc length
          from the far end.  Pass ``direction={"SECTION": -1}``.

        Nothing is mutated, and this is the arc length only.

        Parameters
        ----------
        direction
            ``{section name: -1}`` for sections this path runs backwards
            through.  Anything not named runs forwards.

        Returns
        -------
        Dict[str, float]
            ``{element name: arc length of its entrance}``, in path order.  An
            element used by two sections of one path is reported at its first
            occurrence, matching the exporter's convention.  A **multipass**
            path reports one entry per pass instead, keyed ``NAME#1``,
            ``NAME#2``: the device is one, but its arc lengths are not.
        """
        unknown = set(direction or self._direction) - set(self.sections)
        if unknown:
            raise LatticeError(
                f"Layout '{self.name}' has no section(s) "
                f"{', '.join(sorted(unknown))} to give a direction to. "
                f"Its sections are: {', '.join(self.sections)}."
            )
        multipass = self.is_multipass
        keys = iter(
            self._qualify([elem.name for _, elem in self._beam_walk()], multipass)
        )
        lengths: Dict[str, float] = {}
        cursor = 0.0
        for traversal, section in enumerate(self._sections_in_beam_order()):
            lo, hi = self._section_span(section)
            origin = self._section_origin(section)
            mine = section._composed_by == self.name and not multipass
            needs_offset = section._placed_sequentially and not mine
            offset = cursor if needs_offset else origin
            backwards = self._traversal_direction(traversal, direction) < 0
            registry = section.elements.elements
            seen = set()
            for name in section.order:
                if name not in registry or name in seen:
                    continue
                seen.add(name)
                key = next(keys)
                phys = getattr(registry[name], "physical", None)
                if phys is None or phys.s is None or key in lengths:
                    continue
                entrance = _s_start_of(phys) - origin
                if backwards:
                    # mirror about the section's own span
                    entrance = lo + hi - entrance - (phys.length or 0.0)
                lengths[key] = offset + entrance
            cursor = offset + hi
        return lengths

    def _get_all_elements(self) -> List[BaseElement]:
        """
        List of all elements defined in the layout

        Returns
        -------
        List[BaseElement]
            List of all elements.
        """
        return self._all_elements

    def _get_all_element_names(self) -> List[str]:
        """
        List of all element names defined in the layout.

        Returns
        -------
        List[str]
            Names of all elements.
        """
        return [
            e.name
            for e in self._get_all_elements()
            if isinstance(e, PhysicalBaseElement)
        ]

    def get_element(self, name: str) -> BaseElement:
        """
        Return the element with a given name.

        An occurrence selector is accepted and ignored: ``LIN_C#2`` is the same
        device as ``LIN_C#1``, which is the whole point of multipass.  Use
        :meth:`arc_lengths` or :meth:`elements_between` for what differs
        between the passes.

        :param str name: Name of the element to look up
        :returns: :class:`~laura.models.element.BaseElement` instance for that element
        """
        names = self._get_all_element_names()
        base = name if name in names else split_occurrence(name)[0]
        if base in names:
            return self._get_all_elements()[names.index(base)]
        else:
            message = "Element %s does not exist along the beam path" % name
            raise LatticeError(message)

    def _lookup_index(self, name: str) -> int:
        """
        Look up the index of an element in a given lattice

        ``NAME#N`` selects the Nth traversal of ``NAME`` along this path.
        Without a selector a name the path enters more than once is refused
        rather than answered for the first pass.

        :param str name: Name of the element to search for
        :returns: List index of the item within that beam path
        """
        names = self._get_all_element_names()
        base, number = split_occurrence(name)
        if name in names:  # a name that happens to contain a '#'
            base, number = name, None
        positions = [index for index, found in enumerate(names) if found == base]
        if not positions:
            message = "Element %s does not exist along the beam path" % name
            raise LatticeError(message)
        if number is not None:
            if number > len(positions):
                raise LatticeError(
                    f"Beam path '{self.name}' enters '{base}' {len(positions)} "
                    f"time(s), so there is no {base}{OCCURRENCE_SEPARATOR}{number}."
                )
            return positions[number - 1]
        if len(positions) > 1 and self.is_multipass:
            self._refuse_ambiguous(base, len(positions))
        return positions[0]

    def _refuse_ambiguous(self, name: str, occurrences: int) -> None:
        """Stop a bare name that a multipass path would answer wrongly.

        The element is entered once per pass, so ``.index()`` silently returns
        the first. The caller has to say which pass it means.
        """
        choices = ", ".join(
            f"{name}{OCCURRENCE_SEPARATOR}{n}" for n in range(1, occurrences + 1)
        )
        raise LatticeError(
            f"Beam path '{self.name}' enters '{name}' {occurrences} times, so "
            f"the name alone does not say where. Ask for one of: {choices}."
        )

    @property
    def elements(self) -> List[str]:
        """
        List of all element names, in beam order.

        Returns
        -------
        List[str]
            List of all element names.  Multipass occurrences are qualified,
            ``NAME#1``/``NAME#2``, so that every name here is one
            :meth:`get_element` and :meth:`elements_between` accept back.
        """
        return self._occurrence_keys()

    def _filter_indices(self, elements, indices, filt, attrib):
        """Positions among ``indices`` whose ``attrib`` matches ``filt``.

        Works on positions rather than objects: two passes of a multipass
        element are the same object, so a caller that needs to keep them apart
        has to carry the position.
        """
        if not isinstance(filt, (str, list)):
            return list(indices)
        # make list of valid types
        if isinstance(filt, str):
            filter_list = [filt.lower()]
        else:
            filter_list = [_type.lower() for _type in filt]
        # apply search criteria
        return [
            i
            for i in indices
            if (
                hasattr(elements[i], attrib)
                and self._match_field_or_alias(elements[i], attrib, filter_list)
            )
        ]

    @staticmethod
    def _match_field_or_alias(ele, attrib, filter_list):
        """Check if a field's value or its alias matches the filter list."""
        value = getattr(ele, attrib, None)
        if value is not None and value.lower() in filter_list:
            return True
        # Also check field alias for the attribute
        field_info = type(ele).model_fields.get(attrib)
        if field_info is not None and field_info.alias is not None:
            if field_info.alias.lower() in filter_list:
                return True
        return False

    def _boundary_index(self, point: str | float, first: bool) -> int:
        """Index of the element named ``point``, or of the first (``first``)
        or last element reaching arc length ``point`` [m], so that an element
        the cut runs through is kept whole."""
        if isinstance(point, str):
            return self._lookup_index(point)
        arcs = self.arc_lengths()
        spans = [
            (i, arcs[key], arcs[key] + (elem.physical.length or 0.0))
            for i, (key, elem) in enumerate(
                zip(self._occurrence_keys(), self._get_all_elements())
            )
            if key in arcs and not elem.subelement
        ]
        if first:
            found = [i for i, entrance, exit in spans if exit > point or entrance >= point]
            return found[0] if found else len(self._get_all_elements())
        found = [i for i, entrance, exit in spans if entrance < point or exit <= point]
        return found[-1] if found else -1

    def elements_between(
        self,
        start: str | float | None = None,
        end: str | float | None = None,
        element_type: Union[str, list, None] = None,
        element_model: Union[str, list, None] = None,
        element_class: Union[str, list, None] = None,
        section_type: Union[str, list, None] = None,
    ) -> List[str]:
        """
        Returns a list of all lattice elements (of a specified type) between
        any two points along the accelerator (inclusive). Elements are ordered according
        to their longitudinal position along the beam path.

        Parameters
        ----------
        start: str | float
            Name of the element defining the start of the search region, or
            an arc length [m] along this path (see :meth:`arc_lengths`); an
            element the cut runs through is included
        end: str | float
            Name or arc length [m] of the end of the search region; a
            `LatticeError` if it comes before `start`
        element_type: str | list | None
            Filter by element type; if list, gather multiple types; if None, gather all.
        element_model: str | list | None
            Filter by element model; if list, gather multiple models; if None, gather all.
        element_class: str | list | None
            Filter by element hardware class; if list, gather multiple classes; if None, gather all.
        section_type: str | list | None
            Filter by section type; if list, gather multiple types; if None, gather all.

        Returns
        -------
        List[str]
            Filtered names of elements.  On a multipass path a name entered
            more than once is returned as ``NAME#1``, ``NAME#2``, which is also
            what ``start`` and ``end`` accept.
        """
        elements = self._get_all_elements()
        keys = self._occurrence_keys()

        first = 0 if start is None else self._boundary_index(start, first=True)
        last = len(elements) if end is None else self._boundary_index(end, first=False) + 1
        if last <= first:
            raise LatticeError(
                f"'{start}' comes after '{end}' along beam path '{self.name}'; "
                "elements_between takes the start first"
            )
        indices = list(range(first, last))

        filtered_section_types = self._normalise_type_filter(
            section_type,
            context="section",
        )
        if filtered_section_types is not None:
            element_to_section = {
                element_name: section_name
                for section_name, section in self.sections.items()
                for element_name in section.names
            }
            allowed_sections = {
                name
                for name, section in self.sections.items()
                if section.section_type in filtered_section_types
            }
            indices = [
                i
                for i in indices
                if element_to_section.get(elements[i].name) in allowed_sections
            ]

        indices = self._filter_indices(elements, indices, element_type, "hardware_type")
        indices = self._filter_indices(
            elements, indices, element_model, "hardware_model"
        )
        indices = self._filter_indices(
            elements, indices, element_class, "hardware_class"
        )

        return [keys[i] for i in indices]

    def define_section(
        self,
        start: str | float | None = None,
        end: str | float | None = None,
        name: str | None = None,
    ) -> SectionLattice:
        """
        One section holding every element from ``start`` to ``end`` (names
        or arc lengths [m], as for :meth:`elements_between`), so that a code
        gets one lattice rather than one per section.

        Each element is a copy as this path runs it: with its :attr:`settings`,
        a pass's values (``NAME#N`` is named ``NAME.N``), and ``s`` along this
        path. Section-level values (beam pipe, space charge, reference energy)
        come from the section ``start`` falls in. Export with
        :meth:`~laura.translator.converters.section.SectionLatticeTranslator.from_section`.
        """
        traversals = range(len(self._sections_in_beam_order()))
        if any(self._traversal_direction(t, None) < 0 for t in traversals):
            # refuses the whole path; per-element reversal would lift it
            raise LatticeError(
                f"Beam path '{self.name}' runs a section backwards, which "
                "define_section does not reverse; use define_layout instead."
            )
        keys = self.elements_between(start, end)
        arcs = self.arc_lengths()
        elements = {}
        for key in keys:
            element = self.element_on_pass(key)
            if element is None:
                element = self.get_element(key).model_copy(deep=True)
            self._move_to_arc(element, arcs.get(key))
            elements[element.name] = element
        first_name = split_occurrence(keys[0])[0]
        first = next(
            s for s in self._sections_in_beam_order() if first_name in s.elements.elements
        )
        return SectionLattice(
            name=name or self.name,
            order=list(elements),
            elements=ElementList(elements=elements),
            master_lattice=self.master_lattice,
            functional_definitions=self.functional_definitions,
            resolve_functional=self.resolve_functional,
            section_type=first.section_type,
            reference_energy=first.reference_energy,
            space_charge=first.space_charge,
            beampipe_aperture_type=first.beampipe_aperture_type,
            beampipe_size=first.beampipe_size,
            beampipe_material=first.beampipe_material,
        )

    def define_layout(
        self,
        start: str | float | None = None,
        end: str | float | None = None,
        name: str | None = None,
    ) -> "MachineLayout":
        """This path cut to the elements from ``start`` to ``end`` (names or
        arc lengths [m], as for :meth:`elements_between`).

        Sections are kept, trimmed at either end, along with their direction
        and this path's :attr:`settings`; neither the sections nor their
        elements are copied. Export with
        :meth:`~laura.translator.converters.layout.MachineLayoutTranslator.from_layout`.
        """
        if self.is_multipass:
            # trimming would have to keep each pass's section and number
            raise LatticeError(
                f"Beam path '{self.name}' is multipass, which define_layout "
                "does not cut; use define_section instead."
            )
        keep = set(self.elements_between(start, end))
        sections = {}
        for section in self._sections_in_beam_order():
            order = [n for n in section.order if n in keep]
            if order:
                registry = section.elements.elements
                sections[section.name] = section.model_copy(
                    update={
                        "order": order,
                        "elements": ElementList(
                            elements={n: registry[n] for n in order}
                        ),
                    }
                )
        layout = MachineLayout(
            name=name or self.name,
            sections=sections,
            passes=[p for p in self.passes if p.section in sections],
            layout_type=self.layout_type,
            particle=self.particle,
            settings=self.settings,
            master_lattice=self.master_lattice,
            functional_definitions=self.functional_definitions,
            resolve_functional=self.resolve_functional,
        )
        layout._direction = {
            k: v for k, v in self._direction.items() if k in sections
        }
        return layout


class MachineModel(_ElementQueries, ModelBase, _MachineModelBase):
    """
    The full model of the accelerator. It describes all :class:`~laura.models.element_list.MachineLayout` and
    :class:`~laura.models.element_list.SectionLattice` that particles can follow,
    and the full dictionary of elements.
    """

    model_config = ConfigDict(validate_assignment=False)

    layout: str | Dict | None = None
    """Dictionary containing layout names and the names of the sections of which they are composed."""

    section: str | Dict[str, Dict] | None = None
    """Dictionary containing section names and the elements that compose it."""

    elements: Dict[str, BaseElement] = {}
    """Dictionary containing all elements defined in the machine model."""

    sections: Dict[str, SectionLattice] = {}
    """Dictionary containing :class:`~laura.models.element_list.SectionLattice`, keyed by name."""

    lattices: Dict[str, MachineLayout] = {}
    """Dictionary containing :class:`~laura.models.element_list.MachineLayout`, keyed by name.
    #TODO rationalise either this name `lattices` or the class name `MachineLayout`.
    """

    master_lattice: str | None = None
    """Directory containing lattice YAML files."""

    particle: str | None = None
    """Machine-wide design particle species, overridable per layout."""

    beampipe_aperture_type: Literal["elliptical", "circular", "rectangular"] | None = (
        None
    )
    """Beam pipe aperture shape [optional]"""

    beampipe_size: NonNegativeFloat | List[NonNegativeFloat] | None = None
    """Size of beam pipe [optional]"""

    beampipe_material: Optional[str] = None
    """Beam pipe material [optional]; see `BDSIM manual`_ for more details.

    .. _BDSIM manual: https://bdsim-collaboration.github.io/bdsim/sphinx/index.html#"""

    functional_definitions: Union[str, Dict[str, Union[int, float]], None] = {}
    """Mapping of functional-parameter names to their numeric values, or a path
    to a YAML file holding such a mapping. Resolved at construction and shared
    with every section, layout and element in the machine, and with no other
    machine."""

    resolve_functional: bool = False
    """Whether functional parameters are rendered as resolved numbers rather
    than as their definition names. Applies to this machine only."""

    _functional_source: str | None = None

    _functional_scope: FunctionalScope | None = None

    revolution_frequency: float | None = None
    """The ring's revolution frequency [Hz], if this machine is (part of) a closed ring."""

    _layouts: List[str] = None

    _layout_metadata: Dict[str, Dict[str, LatticeType]] = {}

    _section_definitions: Dict[str, Dict[str, Any]] = {}
    _layout_directions: Dict[str, Dict[str, int]] = {}
    _layout_entries: Dict[str, list] = {}
    _layout_passes: Dict[str, list] = {}

    _default_path: str = None

    @field_validator("beampipe_size", mode="after")
    @classmethod
    def validate_beampipe_size(
        cls,
        v: NonNegativeFloat | List[NonNegativeFloat] | None,
        info: ValidationInfo,
    ) -> NonNegativeFloat | List[NonNegativeFloat] | None:
        beampipe_aperture_type = info.data.get("beampipe_aperture_type")
        if beampipe_aperture_type is None and v is not None:
            warn("beampipe_aperture_type not defined; cannot set beampipe_size")
            return None
        if beampipe_aperture_type == "circular":
            if isinstance(v, float):
                return v
            elif isinstance(v, list):
                warn(
                    "Multiple beampipe_size found for circular beampipe_aperture_type; setting first value"
                )
                return v[0]
            else:
                warn("beampipe_size not defined")
                return None
        elif beampipe_aperture_type == "elliptical":
            if isinstance(v, float):
                warn(
                    "Single beampipe_size found for elliptical beampipe_aperture_type; setting circular radius"
                )
                return v
            elif isinstance(v, list):
                return v
            else:
                warn("beampipe_size not defined")
                return None
        elif beampipe_aperture_type == "rectangular":
            if isinstance(v, float):
                warn(
                    "Single beampipe_size found for rectangular beampipe_aperture_type; setting square aperture"
                )
                return v
            elif isinstance(v, list):
                return v
            else:
                warn("beampipe_size not defined")
                return None
        elif isinstance(beampipe_aperture_type, str):
            warn(
                f"beampipe_aperture_type {beampipe_aperture_type} not recognised; cannot set beampipe_size"
            )
        return None

    @staticmethod
    def _normalise_section_definitions(
        sections: Dict[str, Any],
    ) -> Dict[str, Dict[str, Any]]:
        normalised_sections = {}

        for section_name, section_data in sections.items():
            space_charge = None
            metadata = {}
            if isinstance(section_data, list):
                elements = section_data
                section_type = "beam"
            elif isinstance(section_data, dict):
                if "elements" not in section_data:
                    raise KeyError(
                        f"Section '{section_name}' must define an 'elements' list"
                    )
                elements = section_data["elements"]
                section_type = normalise_lattice_type(
                    section_data.get("type", section_data.get("section_type")),
                    context=f"section '{section_name}'",
                )
                space_charge = section_data.get("space_charge")
                metadata = {
                    key: section_data[key]
                    for key in _SECTION_METADATA
                    if section_data.get(key) is not None
                }
            else:
                raise TypeError(f"Section '{section_name}' must be a list or dict")

            if not isinstance(elements, list):
                raise TypeError(f"Section '{section_name}' elements must be a list")

            normalised_sections[section_name] = {
                "elements": elements,
                "type": section_type,
            } | metadata
            if space_charge is not None:
                normalised_sections[section_name]["space_charge"] = space_charge

        authored = {
            name: definition["elements"]
            for name, definition in normalised_sections.items()
        }
        for name, definition in normalised_sections.items():
            expanded = expand_section_order(name, authored[name], authored)
            if expanded != authored[name]:
                definition["authored"] = authored[name]
            definition["elements"] = expanded

        return normalised_sections

    @staticmethod
    def _normalise_layouts(
        layouts: Dict[str, Any],
    ) -> tuple[Dict[str, list], Dict[str, Dict[str, int]], Dict[str, list]]:
        """Split ``{layout: [entries]}`` into section names and per-section direction.

        An entry is a bare section name, or a single-key mapping carrying
        options -- the same shape as a section's element list::

            layouts:
              RING:
                - ARC_A
                - ARC_B: {direction: -1}

        ``direction: -1`` means this beam path traverses that section backwards.
        It says nothing about the section itself.

        ``multipass: N`` says this entry is the Nth traversal of hardware an
        earlier entry has already been through::

            layouts:
              ERL:
                - INJECTOR
                - LINAC: {multipass: 1}
                - ARC
                - LINAC: {multipass: 2}
                - DUMP

        Without it a section listed twice is repetition, N devices at N
        positions (see :meth:`_expand_layout_repeats`).

        ``momentum`` and ``overrides: {ELEMENT: {path: value}}`` hold on this
        traversal only -- see :class:`LayoutPass`.

        The third return is the entry list as authored,
        ``[(name, direction, multipass, momentum, overrides)]`` per layout,
        keeping one item per occurrence.
        """
        areas: Dict[str, list] = {}
        directions: Dict[str, Dict[str, int]] = {}
        occurrences: Dict[str, list] = {}
        for layout_name, entries in layouts.items():
            if not isinstance(entries, list):
                raise TypeError(f"Layout '{layout_name}' must be a list of sections")
            names: list = []
            marked: Dict[str, int] = {}
            listed: list = []
            for entry in entries:
                if isinstance(entry, str):
                    names.append(entry)
                    listed.append((entry, 1, None, None, {}))
                    continue
                if not isinstance(entry, dict) or len(entry) != 1:
                    raise TypeError(
                        f"Layout '{layout_name}' entries must be a section name, "
                        f"optionally with a 'direction', a 'multipass' or "
                        f"'overrides'; got {entry!r}"
                    )
                section_name, options = next(iter(entry.items()))
                if not isinstance(options, dict) or set(options) - {
                    "direction",
                    "multipass",
                    "momentum",
                    "overrides",
                }:
                    raise TypeError(
                        f"Entry '{section_name}' in layout '{layout_name}' must be a "
                        "section name, or a section name with a 'direction', "
                        "a 'multipass', a 'momentum' and/or 'overrides'"
                    )
                direction = options.get("direction", 1)
                if direction not in (1, -1):
                    raise ValueError(
                        f"'direction' for '{section_name}' in layout "
                        f"'{layout_name}' must be 1 or -1; got {direction!r}"
                    )
                multipass = options.get("multipass")
                if multipass is not None and (
                    isinstance(multipass, bool)
                    or not isinstance(multipass, int)
                    or multipass < 1
                ):
                    raise ValueError(
                        f"'multipass' for '{section_name}' in layout "
                        f"'{layout_name}' must be a pass number counting from "
                        f"1; got {multipass!r}"
                    )
                momentum = options.get("momentum")
                if momentum is not None:
                    try:
                        if isinstance(momentum, bool):
                            raise TypeError
                        momentum = float(momentum)
                    except (TypeError, ValueError):
                        momentum = None
                    if momentum is None or momentum <= 0:
                        raise ValueError(
                            f"'momentum' for '{section_name}' in layout "
                            f"'{layout_name}' not a positive beam momentum "
                            f"in eV/c; got {options['momentum']!r}"
                        )
                overrides = MachineModel._normalise_pass_overrides(
                    options.get("overrides"), section_name, layout_name
                )
                names.append(section_name)
                listed.append((section_name, direction, multipass, momentum, overrides))
                if direction == -1:
                    marked[section_name] = -1
            areas[layout_name] = names
            occurrences[layout_name] = listed
            if marked:
                directions[layout_name] = marked
        return areas, directions, occurrences

    @staticmethod
    def _normalise_pass_overrides(
        overrides: Any, section_name: str, layout_name: str
    ) -> Dict[str, Dict[str, Any]]:
        """Check the shape of an entry's ``overrides``, keyed by element name.
        ``{ELEMENT: {attribute.path: value}}``. Checks are done by
        :meth:`_check_pass_overrides`.
        """
        where = f"'{section_name}' in layout '{layout_name}'"
        if overrides is None:
            return {}
        if not isinstance(overrides, dict):
            raise TypeError(
                f"'overrides' for {where} must map an element name to the "
                f"values it takes on this pass, e.g. "
                f"{{CAV_01: {{cavity.phase: 180}}}}; got {overrides!r}"
            )
        normalised: Dict[str, Dict[str, Any]] = {}
        for element_name, values in overrides.items():
            if not isinstance(values, dict) or not all(
                isinstance(path, str) for path in values
            ):
                raise TypeError(
                    f"'overrides' for {where} must give element "
                    f"'{element_name}' a mapping of attribute path to value, "
                    f"e.g. {{cavity.phase: 180}}; got {values!r}"
                )
            normalised[str(element_name)] = dict(values)
        return normalised

    @staticmethod
    def _normalise_layout_metadata(
        layout_metadata: Dict[str, Any] | None,
        directory: str | None = None,
    ) -> Dict[str, Dict[str, LatticeType]]:
        """Normalise ``layout_metadata``; a relative ``settings`` file name is
        taken beside the layouts file, in *directory*, when it is there."""
        if not layout_metadata:
            return {}

        normalised = {}
        for layout_name, metadata in layout_metadata.items():
            particle = settings = None
            if isinstance(metadata, str):
                layout_type = metadata
            elif isinstance(metadata, dict):
                layout_type = metadata.get("type")
                particle = metadata.get("particle")
                settings = metadata.get("settings")
            else:
                raise TypeError(
                    f"layout_metadata['{layout_name}'] must be a string or dict"
                )

            normalised[layout_name] = {
                "type": normalise_lattice_type(
                    layout_type,
                    context=f"layout '{layout_name}'",
                )
            }
            if particle is not None:
                normalised[layout_name]["particle"] = particle
            if isinstance(settings, str) and directory and not os.path.isabs(settings):
                beside = os.path.join(directory, settings)
                if os.path.exists(beside):
                    settings = beside
            if settings is not None:
                normalised[layout_name]["settings"] = settings

        return normalised

    @staticmethod
    def _section_elements_and_type(
        section_name: str,
        section_definition: Dict[str, Any],
    ) -> tuple[list[str], LatticeType]:
        if "elements" not in section_definition:
            raise KeyError(f"Section '{section_name}' is missing 'elements'")

        elements = section_definition["elements"]
        if not isinstance(elements, list):
            raise TypeError(f"Section '{section_name}' elements must be a list")

        section_type = normalise_lattice_type(
            section_definition.get("type"),
            context=f"section '{section_name}'",
        )
        return elements, section_type

    @field_validator("layout", mode="before")
    @classmethod
    def validate_layout(cls, v: str | dict | None) -> str | dict | None:
        if v is None:
            return v
        if isinstance(v, str):
            if os.path.isfile(v):
                return v
            elif os.path.isfile(
                os.path.abspath(os.path.dirname(__file__) + "/../" + v)
            ):
                return os.path.abspath(os.path.dirname(__file__) + "/../" + v)
            else:
                return v
        elif isinstance(v, dict):
            if "layouts" not in v:
                raise KeyError("layout must specify lines each with a list of sections")
            return v
        else:
            raise ValueError("layout must be a str or dict")

    @field_validator("section", mode="before")
    @classmethod
    def validate_section(cls, v: str | dict) -> str | dict:
        if isinstance(v, str):
            if os.path.isfile(v):
                return v
            elif os.path.isfile(
                os.path.abspath(os.path.dirname(__file__) + "/../" + v)
            ):
                return os.path.abspath(os.path.dirname(__file__) + "/../" + v)
            else:
                return v
        elif isinstance(v, dict):
            if "sections" not in v:
                raise KeyError(
                    "section must specify sections each with lists of elements"
                )
            return v
        else:
            warnings.warn(
                "No sections specified. Sections will be generated from elements."
            )

    def model_post_init(self, __context):
        self._functional_source = (
            self.functional_definitions
            if isinstance(self.functional_definitions, str)
            else None
        )
        self.functional_definitions = load_functional_definitions(
            self.functional_definitions, self.master_lattice
        )
        self._functional_scope = FunctionalScope(
            self.functional_definitions, self.resolve_functional
        )
        if isinstance(self.layout, str):
            layout_file = self.layout
            if not os.path.exists(layout_file) and self.master_lattice:
                candidate = os.path.join(self.master_lattice, layout_file)
                if os.path.exists(candidate):
                    layout_file = candidate
            config = read_yaml(layout_file)
            self._layouts, self._layout_directions, self._layout_entries = (
                self._normalise_layouts(config.layouts)
            )
            self._layout_metadata = self._normalise_layout_metadata(
                getattr(config, "layout_metadata", {}),
                directory=os.path.dirname(os.path.abspath(layout_file)),
            )
            if self.particle is None:
                self.particle = getattr(config, "particle", None)
            try:
                self._default_path = config.default_layout
            except AttributeError:
                message = 'Missing "default_layout" in %s ' % layout_file
                warn(message)
        elif self.layout is None:
            self._layouts = {}
            self._layout_directions = {}
            self._layout_entries = {}
            self._layout_metadata = {}
            self._default_path = None
            warnings.warn("No layouts specified. Lattices will be empty.")
        else:
            for key in ["layouts"]:
                if key not in self.layout:
                    raise KeyError("layout must specify layouts")
            self._layouts, self._layout_directions, self._layout_entries = (
                self._normalise_layouts(self.layout["layouts"])
            )
            self._layout_metadata = self._normalise_layout_metadata(
                self.layout.get("layout_metadata", {})
            )
            if self.particle is None:
                self.particle = self.layout.get("particle")
            if "default_layout" in self.layout:
                self._default_path = self.layout["default_layout"]
        if isinstance(self.section, str):
            section_file = self.section
            if not os.path.exists(section_file) and self.master_lattice:
                candidate = os.path.join(self.master_lattice, section_file)
                if os.path.exists(candidate):
                    section_file = candidate
            config = read_yaml(section_file)
            self._section_definitions = self._normalise_section_definitions(
                config.sections
            )
        elif self.section is None:
            self._section_definitions = {}
        else:
            if "sections" not in self.section:
                raise KeyError("section must specify sections with a list of sections")
            self._section_definitions = self._normalise_section_definitions(
                self.section["sections"]
            )
        self._expand_layout_repeats()
        if len(self.elements) > 0:
            validated = not hasattr(self.elements, "get_metadata")
            if validated:
                loaded = [e for e in self.elements.values() if isinstance(e, BaseElement)]
                validate_functional_references(
                    loaded, self.functional_definitions, self._functional_source
                )
                attach_functional_scope(loaded, self._functional_scope)
            else:  # lazily loaded: each element joins as it is read
                self.elements.functional_scope = self._functional_scope
                attach_functional_scope(
                    [e for e in dict.values(self.elements) if e is not None],
                    self._functional_scope,
                )
            token = _FUNCTIONALS_VALIDATED.set(validated)
            try:
                if self.section:
                    self._build_layouts(self.elements)
                else:
                    self._build_sections_from_elements(self.elements)
                self._resolve_all_positions()
                if self.section:
                    self._build_layout_objects()
            finally:
                _FUNCTIONALS_VALIDATED.reset(token)

    def __add__(self, other) -> dict:
        copy = self.elements.copy()
        copy.update(other)
        return copy

    def __radd__(self, other) -> dict:
        copy = other.copy()
        copy.update(self.elements)
        return copy

    def __iter__(self) -> iter:
        return iter(self.elements)

    def __str__(self):
        return str(list(self.elements.keys()))

    def _index_elements(self, elements):
        by_area = {}
        by_name = {}
        for elem in elements.values():
            if elem is None:
                continue
            if isinstance(elem, dict):
                area = elem.get("machine_area")
                name = elem.get("name")
            else:
                area = getattr(elem, "machine_area", None)
                name = elem.name

            if name:
                by_name[name] = elem

            if area:
                by_area.setdefault(area, []).append(elem)

        return by_area, by_name

    def append(self, values: dict) -> None:
        added = [e for e in values.values() if isinstance(e, BaseElement)]
        validate_functional_references(
            added, self.functional_definitions, self._functional_source
        )
        attach_functional_scope(added, self._functional_scope)
        self.elements = values | self.elements
        self._build_sections_from_elements(self.elements)
        self._build_layouts(self.elements)

    def update(self, values: dict) -> None:
        return self.append(values)

    def __getitem__(
        self, item: str | list[str] | tuple[str]
    ) -> BaseModel | List[BaseModel]:
        if isinstance(item, (list, tuple)):
            return [self.elements[subitem] for subitem in item]
        return self.elements[item]

    def __setitem__(self, item: str, value: Any) -> None:
        super().__init__(elements=self + {item: value})

    @property
    def default_path(self) -> str:
        return self._default_path

    @default_path.setter
    def default_path(self, path: str):
        self._default_path = path

    def _build_sections_from_elements(self, elements):
        by_area, by_name = self._index_elements(elements)

        for area, new_elements in by_area.items():
            if area in self.sections:
                continue

            order = [e["name"] if isinstance(e, dict) else e.name for e in new_elements]

            self.sections[area] = SectionLattice(
                name=area,
                elements=new_elements,
                order=order,
                section_type="beam",
                master_lattice=self.master_lattice,
                functional_definitions=self.functional_definitions,
                resolve_functional=self.resolve_functional,
                beampipe_aperture_type=self.beampipe_aperture_type,
                beampipe_size=self.beampipe_size,
                beampipe_material=self.beampipe_material,
            )

            if not self._section_definitions or area not in self._section_definitions:
                self._section_definitions[area] = {
                    "elements": order,
                    "type": "beam",
                }

        self.lattices = {}

    def _build_layouts(self, elements):
        """Build sections (and layout objects when no full-layout definitions exist)."""
        self._build_sections_phase(elements)

    @staticmethod
    def _subelement_index(by_name):
        """Map each parent name to its subelements, as ``(position in by_name, name)``."""
        children = {}
        for position, (name, element) in enumerate(by_name.items()):
            if isinstance(element, dict):
                parent = element.get("subelement")
            else:
                parent = getattr(element, "subelement", None)
            if parent is not None:
                children.setdefault(parent, []).append((position, name))
        return children

    @staticmethod
    def _section_members(elem_names, by_name, children):
        """A section's elements: the ones it orders, plus their subelements
        (from :meth:`_subelement_index`), one generation at a time in ``by_name`` order.
        """
        members = [by_name[name] for name in elem_names if name in by_name]
        seen = {name for name in elem_names if name in by_name}
        parents = set(elem_names)
        while parents:
            found = sorted(
                {c for p in parents for c in children.get(p, ()) if c[1] not in seen}
            )
            members.extend(by_name[name] for _, name in found)
            seen.update(name for _, name in found)
            parents = {name for _, name in found}
        return members

    def _build_sections_phase(self, elements):
        """Create all SectionLattice objects without yet creating MachineLayout objects."""
        by_area, by_name = self._index_elements(elements)
        children = self._subelement_index(by_name)

        if self._section_definitions and not self._layouts:
            # Sections only — no layout wrapper needed
            for area, section_definition in self._section_definitions.items():
                if area in self.sections:
                    continue
                elem_names, section_type = self._section_elements_and_type(
                    area,
                    section_definition,
                )
                new_elements = self._section_members(elem_names, by_name, children)
                _log.debug(
                    "Section %s elements=(%s)",
                    area,
                    [elem.name for elem in new_elements],
                )
                self.sections[area] = SectionLattice(
                    name=area,
                    elements=new_elements,
                    order=elem_names,
                    section_type=section_type,
                    space_charge=section_definition.get("space_charge"),
                    geometry=section_definition.get("geometry"),
                    reference_energy=section_definition.get("reference_energy"),
                    master_lattice=self.master_lattice,
                    functional_definitions=self.functional_definitions,
                    resolve_functional=self.resolve_functional,
                    beampipe_aperture_type=self.beampipe_aperture_type,
                    beampipe_size=self.beampipe_size,
                    beampipe_material=self.beampipe_material,
                )
                self.sections[area]._authored_order = section_definition.get("authored")
            return

        if self._layouts:
            for path, areas in self._layouts.items():
                for area in areas:
                    if area in self._section_definitions:
                        elem_names, section_type = self._section_elements_and_type(
                            area,
                            self._section_definitions[area],
                        )
                        new_elements = self._section_members(
                            elem_names, by_name, children
                        )
                        _log.debug(
                            "Section %s elements=(%s)",
                            area,
                            [elem.name for elem in new_elements],
                        )
                        self.sections[area] = SectionLattice(
                            name=area,
                            elements=new_elements,
                            order=elem_names,
                            section_type=section_type,
                            space_charge=self._section_definitions[area].get(
                                "space_charge"
                            ),
                            geometry=self._section_definitions[area].get("geometry"),
                            reference_energy=self._section_definitions[area].get(
                                "reference_energy"
                            ),
                            master_lattice=self.master_lattice,
                            functional_definitions=self.functional_definitions,
                            resolve_functional=self.resolve_functional,
                            beampipe_aperture_type=self.beampipe_aperture_type,
                            beampipe_size=self.beampipe_size,
                            beampipe_material=self.beampipe_material,
                        )
                        self.sections[area]._authored_order = self._section_definitions[
                            area
                        ].get("authored")

    def _expand_layout_repeats(self) -> None:
        """Give a section listed more than once in one layout its own copy.

        ``MachineLayout.sections`` is keyed by name, so a repeated section (N
        devices at N positions, as in :func:`expand_section_order`) becomes one
        section per occurrence, ``ARC.1``/``ARC.2``, each with its own numbered
        element copies.
        """
        self._layout_passes = {}
        if not self._layout_entries:
            return
        for path, entries in self._layout_entries.items():
            totals: Dict[str, int] = {}
            for name, *_ in entries:
                totals[name] = totals.get(name, 0) + 1
            multipass = self._declared_multipass(path, entries, totals)
            self._check_overrides_are_multipass(path, entries, multipass)
            self._check_pass_momenta(path, entries, multipass)
            expandable = {
                name
                for name, total in totals.items()
                if total > 1
                and name not in multipass
                and name in self._section_definitions
            }
            for name in sorted(expandable):
                self._check_repeat_is_repetition(path, name, entries)
            seen: Dict[str, int] = {}
            names: list = []
            marked: Dict[str, int] = {}
            passes: list = []
            for name, direction, number, momentum, overrides in entries:
                if name in expandable:
                    index = seen.get(name, 0) + 1
                    seen[name] = index
                    definition = self._section_definitions[name]
                    name = f"{name}.{index}"
                    self._section_definitions[name] = self._copy_section_definition(
                        definition, index
                    )
                    number = None
                names.append(name)
                if direction == -1:
                    marked[name] = -1
                passes.append(
                    LayoutPass(
                        section=name,
                        direction=direction,
                        number=number,
                        momentum=momentum,
                        overrides=overrides,
                    )
                )
            self._layout_passes[path] = passes
            self._layouts[path] = list(dict.fromkeys(names))
            if marked:
                self._layout_directions[path] = marked
            else:
                self._layout_directions.pop(path, None)

    def _declared_multipass(self, path: str, entries: list, totals: dict) -> set:
        """Names the layout declares as multipass, refusing incoherent claims.

        ``multipass: N`` is a claim about hardware, so it has to hold for every
        occurrence of that section or none of them.
        """
        declared = set()
        for name, total in totals.items():
            numbers = [number for entry, _, number, _, _ in entries if entry == name]
            stated = [number for number in numbers if number is not None]
            if not stated:
                continue
            if len(stated) != len(numbers):
                raise ValueError(
                    f"Layout '{path}' marks some occurrences of section "
                    f"'{name}' with 'multipass' and not others. Multipass is a "
                    "claim about the hardware so it has to be stated on all sections "
                    "or none. Omit it entirely to get separate devices instead."
                )
            if total == 1:
                raise ValueError(
                    f"Layout '{path}' marks section '{name}' as multipass but "
                    "enters it only once. Multipass means one device entered "
                    "more than once; a single traversal needs no declaration."
                )
            if sorted(stated) != list(range(1, total + 1)):
                raise ValueError(
                    f"Layout '{path}' enters section '{name}' {total} times, so "
                    f"its 'multipass' numbers must be {list(range(1, total + 1))}; "
                    f"got {sorted(stated)}. Each pass is numbered once, counting "
                    "from 1, in the order the beam makes them."
                )
            declared.add(name)
        return declared

    @staticmethod
    def _check_overrides_are_multipass(
        path: str, entries: list, multipass: set
    ) -> None:
        """Refuse ``overrides`` anywhere the pass is not the thing that varies."""
        for name, _, _, _, overrides in entries:
            if overrides and name not in multipass:
                raise ValueError(
                    f"Layout '{path}' gives section '{name}' per-pass "
                    f"'overrides' but does not mark it 'multipass'. Overrides "
                    "say what differs between passes of one shared device. "
                    "Set the value on the element, or declare 'multipass' on "
                    "every occurrence if they really are one device."
                )

    @staticmethod
    def _check_pass_momenta(path: str, entries: list, multipass: set) -> None:
        """Refuse a per-pass ``momentum`` that cannot mean anything, i.e. if
        the section is not multipass. Momenta must be provided for every pass.
        """
        for name in {entry for entry, *_ in entries}:
            stated = [
                momentum
                for entry, _, _, momentum, _ in entries
                if entry == name and momentum is not None
            ]
            if not stated:
                continue
            if name not in multipass:
                raise ValueError(
                    f"Layout '{path}' gives section '{name}' a per-pass "
                    f"'momentum' but does not mark it 'multipass'."
                )
            total = sum(1 for entry, *_ in entries if entry == name)
            if len(stated) != total:
                raise ValueError(
                    f"Layout '{path}' states a 'momentum' on {len(stated)} of "
                    f"the {total} passes of section '{name}'. State the "
                    "momentum on every pass, or on none."
                )

    def _check_repeat_is_repetition(self, path: str, name: str, entries: list) -> None:
        """Refuse the two ways a repeated section cannot mean repetition."""
        directions = {
            direction for entry, direction, _, _, _ in entries if entry == name
        }
        if len(directions) > 1:
            raise ValueError(
                f"Layout '{path}' enters section '{name}' more than once, with a "
                "different 'direction' each time. "
                "To mirror a line without traversing it "
                "backwards, use a section-level 'repeat: -1'."
            )
        if not self._section_definition_is_sequential(self._section_definitions[name]):
            raise ValueError(
                f"Layout '{path}' enters section '{name}' more than once, but "
                f"'{name}' states its own positions. A section listed twice means "
                "two devices at two positions, which only a sequentially-placed "
                "(drift-based) section can express."
            )

    def _section_definition_is_sequential(self, definition: Dict[str, Any]) -> bool:
        """``SectionLattice.is_sequential`` for a section not yet built.

        Same test on the same elements, just reached through the definition:
        the sections do not exist when :meth:`_expand_layout_repeats` runs, and
        they must not, because it decides what they will be.
        """
        for name in definition.get("elements", []):
            element = self.elements.get(name)
            physical = getattr(element, "physical", None)
            if physical is not None and not getattr(physical, "_position_stated", True):
                return True
        return False

    def _copy_section_definition(
        self, definition: Dict[str, Any], occurrence: int
    ) -> Dict[str, Any]:
        """Copy a section definition, giving its elements their own copies too.

        Occurrences must not share element objects. Placement runs per section
        and mutates what it places.

        The original definition is left in place: another layout may still name
        it, and a section may legitimately be repeated in one path and entered
        once in another.
        """
        copied = dict(definition)
        copied.pop("authored", None)
        copied["elements"] = [
            self._copy_element_for_occurrence(name, occurrence)
            for name in definition.get("elements", [])
        ]
        return copied

    def _copy_element_for_occurrence(self, name: str, occurrence: int) -> str:
        """Register ``name.occurrence`` as a copy of ``name``, returning its name.

        Follows :meth:`SectionLattice.number_repeated_elements`: same ``.n``
        suffix, same deep copy, and the same silence when the name resolves to
        nothing, which is how an incrementally-built model reaches here.
        """
        source = self.elements.get(name)
        if not isinstance(source, BaseElement):
            return name
        copy_name = f"{name}.{occurrence}"
        clone = source.model_copy(deep=True)
        clone.name = copy_name
        self.elements[copy_name] = clone
        return copy_name

    def _check_pass_overrides(self, path: str) -> None:
        """Check every ``overrides`` target names a real element and attribute.

        Runs from :meth:`_build_layout_objects`.
        """
        for entry in self._layout_passes.get(path, []):
            section = self.sections.get(entry.section)
            if section is None:
                continue
            for element_name, values in entry.overrides.items():
                if element_name not in section.order:
                    raise ValueError(
                        f"Layout '{path}' overrides '{element_name}' on pass "
                        f"{entry.number} of section '{entry.section}', but "
                        f"'{entry.section}' contains no such element. It "
                        f"contains: {sorted(set(section.order))}"
                    )
                self._check_attribute_paths(path, "overrides", element_name, values)

    def _check_attribute_paths(
        self, path: str, what: str, element_name: str, values: dict
    ) -> None:
        """Refuse a value for an attribute ``element_name`` does not have."""
        element = self.elements.get(element_name)
        if element is None:
            return
        for attribute_path in values:
            obj = element
            try:
                for attribute in attribute_path.split("."):
                    obj = getattr(obj, attribute)
            except AttributeError as missing:
                raise ValueError(
                    f"Layout '{path}' {what} "
                    f"'{attribute_path}' on '{element_name}', but a "
                    f"{type(element).__name__} has no such attribute: "
                    f"{missing}"
                ) from missing

    def _layout_settings(self, path: str, areas: list) -> Dict[str, Dict[str, Any]]:
        """The ``settings`` ``layout_metadata`` gives ``path``, checked.

        Either a mapping or the name of a YAML file holding one, found beside
        the layouts file, then as the layouts file is: as given, then under
        ``master_lattice``.
        """
        settings = self._layout_metadata.get(path, {}).get("settings") or {}
        if isinstance(settings, str):
            filename = settings
            if not os.path.exists(filename) and self.master_lattice:
                filename = os.path.join(self.master_lattice, filename)
            with open(filename) as handle:
                settings = safe_load(handle) or {}
        where = f"'settings' for layout '{path}'"
        if not isinstance(settings, dict) or not all(
            isinstance(values, dict) for values in settings.values()
        ):
            raise TypeError(
                f"{where} must map an element name to the values it takes on "
                f"this path, e.g. {{Q5: {{magnetic.k1l: 0.05}}}}; got {settings!r}"
            )
        members = {
            name
            for area in areas
            if area in self.sections
            for name in self.sections[area].elements.elements
        }
        for element_name, values in settings.items():
            if element_name not in members:
                raise ValueError(
                    f"{where} name '{element_name}', which is in none of its "
                    f"sections ({', '.join(areas)})."
                )
            self._check_attribute_paths(path, "sets", element_name, values)
        return {str(name): dict(values) for name, values in settings.items()}

    def _build_layout_objects(self):
        """Create MachineLayout objects from already-resolved sections.

        Called after :meth:`_resolve_all_positions` so that element positions
        are available when :class:`MachineLayout` ``model_post_init`` runs.
        """
        if not self._layouts:
            return
        for path, areas in self._layouts.items():
            if path not in self.lattices:
                self._check_pass_overrides(path)
                metadata = self._layout_metadata.get(path, {})
                self.lattices[path] = MachineLayout(
                    name=path,
                    sections={
                        area: self.sections[area]
                        for area in areas
                        if area in self.sections
                    },
                    passes=[
                        entry
                        for entry in self._layout_passes.get(path, [])
                        if entry.section in self.sections
                    ],
                    layout_type=metadata.get("type", "beam"),
                    particle=metadata.get("particle"),
                    settings=self._layout_settings(path, areas),
                    master_lattice=self.master_lattice,
                    functional_definitions=self.functional_definitions,
                    resolve_functional=self.resolve_functional,
                )
                self.lattices[path]._direction = dict(
                    self._layout_directions.get(path, {})
                )
        if len(self.lattices) == 1 and self._default_path is None:
            self._default_path = next(iter(self.lattices))

    def _resolve_all_positions(self) -> None:
        """Resolve all positioning modes (reference_placement, s, global) for every section."""
        self._number_sequential_repeats()
        for section in self.sections.values():
            section._placed_sequentially = section._resolve_sequential_placement(
                self.elements
            )
            section.resolve_positions(self.elements)
        self._compose_layout_frames()

    def _compose_layout_frames(self) -> None:
        """Chain each layout's sequentially-placed sections into one frame.

        Sequentially-placed sections each resolve from the world origin, so
        each is moved onto the exit frame of what precedes it in its layout.

        * **A section that states its positions is never moved.**  A surveyed
          machine's coordinates are already global and composing them would
          corrupt them; such a section still contributes its exit frame, so a
          sequential section following one starts from its end.
        * **A section shared by two layouts is composed at most once**, by the
          first layout that reaches it.  Use
          :meth:`MachineLayout.arc_lengths` for the per-path view instead.
        """
        if not self._layouts:
            return
        composed: Dict[str, str] = {}
        for path, areas in self._layouts.items():
            passes = getattr(self, "_layout_passes", {}).get(path)
            if passes:
                areas = [entry.section for entry in passes]
            frame = None
            for area in areas:
                section = self.sections.get(area)
                if section is None:
                    continue
                if section._placed_sequentially and frame is not None:
                    owner = composed.get(area)
                    if owner is None:
                        section.compose_onto(self.elements, frame)
                        section._composed_by = path
                        composed[area] = path
                    elif owner != path:
                        warn(
                            f"Section '{area}' is placed sequentially and appears in "
                            f"both '{owner}' and '{path}', which give it different "
                            f"predecessors. It is positioned for '{owner}'; use "
                            f"{path}.arc_lengths() for its arc length along "
                            f"'{path}'.",
                            stacklevel=2,
                        )
                elif frame is not None and section._s_surveyed and area not in composed:
                    section.chain_s_onto(self.elements, frame)
                    composed[area] = path
                frame = section.exit_frame(self.elements) or frame

    def _number_sequential_repeats(self) -> None:
        """Split repeated names in sequential sections into numbered copies.

        Done here rather than inside the section because retiring the original
        bare name is only safe with every section's order in view: another
        section may still be using it.
        """
        renamed: Dict[str, str] = {}
        for section in self.sections.values():
            if section.is_sequential(self.elements):
                renamed.update(section.number_repeated_elements(self.elements))
        if not renamed:
            return
        still_referenced = {
            name for section in self.sections.values() for name in section.order
        }
        for original in set(renamed.values()) - still_referenced:
            self.elements.pop(original, None)
            for section in self.sections.values():
                section.elements.elements.pop(original, None)
        warn(
            "Repeated element names in a sequentially-placed section were given "
            "one copy per occurrence: "
            + ", ".join(f"{new} (from {old})" for new, old in sorted(renamed.items())),
            stacklevel=2,
        )

    def resolve_reference_placements(self) -> None:
        """(Re-)resolve all reference_placement and s-coordinate specs.

        Called automatically during construction.  Exposed publicly so that
        callers who build the model incrementally can trigger a re-resolution
        after adding new elements.
        """
        self._resolve_all_positions()

    def resolve_positions(self) -> None:
        """Re-resolve all positioning modes and rebuild section trajectories.

        Same as :meth:`resolve_reference_placements`.
        """
        self._resolve_all_positions()

    def get_element(self, name: str) -> BaseElement:
        """
        Return the element with a given name.

        An occurrence selector is accepted and ignored: the passes of a
        multipass element are one device.

        :param str name: Name of the element to look up
        :returns: :class:`~laura.models.element.BaseElement` instance for that element
        """
        base = name if name in self.elements else split_occurrence(name)[0]
        if base in self.elements:
            return self.elements[base]
        else:
            message = (
                "Element %s does not exist anywhere in the accelerator lattice" % name
            )
            raise LatticeError(message)

    def get_sections_by_type(
        self,
        section_type: Union[str, list, None] = None,
    ) -> Dict[str, SectionLattice]:
        """Return sections filtered by section type."""
        filtered_types = self._normalise_type_filter(section_type, context="section")
        if filtered_types is None:
            return self.sections

        return {
            name: section
            for name, section in self.sections.items()
            if section.section_type in filtered_types
        }

    def get_layouts_by_type(
        self,
        layout_type: Union[str, list, None] = None,
    ) -> Dict[str, MachineLayout]:
        """Return layouts filtered by layout type."""
        filtered_types = self._normalise_type_filter(layout_type, context="layout")
        if filtered_types is None:
            return self.lattices

        return {
            name: layout
            for name, layout in self.lattices.items()
            if layout.layout_type in filtered_types
        }

    def _layout_for(self, end: str | float | None, path: str | None) -> MachineLayout:
        """``path``, or the default layout -- or, when the element ``end`` is
        not on it, the layout named after the section ``end`` is in."""
        if path is None:
            if hasattr(self, "_default_path") and self._default_path in self.lattices:
                path = self._default_path
            else:
                raise Exception(
                    '"default_layout" = %s is not defined, and more than one layout exists.'
                    % self._default_path,
                )
            if isinstance(end, str):
                area = self.get_element(end).machine_area
                names = self.lattices[path]._get_all_element_names()
                on_default = end in names or split_occurrence(end)[0] in names
                if not on_default and area in self.lattices:
                    path = area
        elif path not in self.lattices:
            raise Exception('"path" = %s is not defined' % path)
        return self.lattices[path]

    def define_section(
        self,
        start: str | float | None = None,
        end: str | float | None = None,
        path: str | None = None,
        name: str | None = None,
    ) -> SectionLattice:
        """:meth:`MachineLayout.define_section` on beam path ``path``, chosen
        as for :meth:`elements_between`."""
        return self._layout_for(end, path).define_section(start, end, name)

    def define_layout(
        self,
        start: str | float | None = None,
        end: str | float | None = None,
        path: str | None = None,
        name: str | None = None,
    ) -> MachineLayout:
        """:meth:`MachineLayout.define_layout` on beam path ``path``, chosen
        as for :meth:`elements_between`."""
        return self._layout_for(end, path).define_layout(start, end, name)

    def elements_between(
        self,
        start: str | float | None = None,
        end: str | float | None = None,
        element_type: Union[str, list, None] = None,
        element_model: Union[str, list, None] = None,
        element_class: Union[str, list, None] = None,
        path: str = None,
        section_type: Union[str, list, None] = None,
    ) -> List[str]:
        """
        Returns a list of all lattice elements (of a specified type) between
        any two points along the accelerator (inclusive). Elements are ordered according
        to their longitudinal position along the beam path.

        Parameters
        ----------
        start: str | float
            Name of the element defining the start of the search region, or
            an arc length [m] along the path; see
            :meth:`MachineLayout.elements_between`
        end: str | float
            Name or arc length [m] of the end of the search region; a
            `LatticeError` if it comes before `start`
        element_type: str | list | None
            Filter by element type; if list, gather multiple types; if None, gather all.
        element_model: str | list | None
            Filter by element model; if list, gather multiple models; if None, gather all.
        element_class: str | list | None
            Filter by element hardware class; if list, gather multiple classes; if None, gather all.
        path: str
            Optional beam path, i.e. name of :class:`~laura.models.element_list.MachineLayout`.
            If not given, the default layout, or, when `end` is not on it, the
            layout named after the section `end` is in.
        section_type: str | list | None
            Filter by section type; if list, gather multiple types; if None, gather all.

        Returns
        -------
        List[str]
            Filtered names of elements.
        """
        elements = self._layout_for(end, path).elements_between(
            start=start,
            end=end,
            element_type=element_type,
            element_class=element_class,
            element_model=element_model,
            section_type=section_type,
        )
        return elements

    def export_rdf(
        self,
        path: str,
        format: str = "turtle",
        machine_name: str = "machine",
    ) -> None:
        """Serialise this machine model to an RDF file.

        Requires the optional ``rdf`` dependency group::

            pip install "laura-accelerator[rdf]"

        Parameters
        ----------
        path:
            Output file path (e.g. ``"machine.ttl"``).
        format:
            RDF serialisation format.  One of ``"turtle"`` (default),
            ``"json-ld"``, ``"n-triples"`` / ``"nt"``, ``"xml"``.
        machine_name:
            Logical accelerator name embedded in element IRIs.
            Default ``"machine"``.
        """
        from laura.exporters.rdf_exporter import export_machine_rdf  # deferred import

        export_machine_rdf(self, path=path, format=format, machine_name=machine_name)

    def sparql(
        self,
        query: str,
        machine_name: str = "machine",
    ) -> list[dict]:
        """Execute a SPARQL SELECT query over this machine model.

        Standard PREFIX declarations for ``laura:``, ``schema:``, ``qudt:``,
        ``rdf:``, ``rdfs:``, and ``xsd:`` are automatically prepended.

        Requires the optional ``rdf`` dependency group::

            pip install "laura-accelerator[rdf]"

        Parameters
        ----------
        query:
            SPARQL SELECT query string.
        machine_name:
            Logical accelerator name used when building element IRIs.
            Default ``"machine"``.

        Returns
        -------
        list[dict]
            One dict per result row; keys are variable names, values are
            Python native types.
        """
        from laura.query import LAURAQuery  # deferred import

        return LAURAQuery(self, machine_name=machine_name).sparql(query)
