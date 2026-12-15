import math
import os
from typing import Any, ClassVar, Dict, Tuple
from warnings import warn

import numpy as np
from pydantic import Field, PrivateAttr, computed_field

from laura.models.element import PhysicalBaseElement
from laura.models.physical import PhysicalElement, Position  # noqa E402
from laura.utils import flatten_dict

from ..converters import (
    elements_bdsim,
    elements_bmad,
    elements_elegant,
    elements_genesis,
    elements_madx,
    elements_opal,
    keyword_conversion_rules_bdsim,
    keyword_conversion_rules_bmad,
    keyword_conversion_rules_cheetah,
    keyword_conversion_rules_elegant,
    keyword_conversion_rules_fbpic,
    keyword_conversion_rules_genesis,
    keyword_conversion_rules_madx,
    keyword_conversion_rules_ocelot,
    keyword_conversion_rules_opal,
    keyword_conversion_rules_pals,
    keyword_conversion_rules_wake_t,
    keyword_conversion_rules_xsuite,
    type_conversion_rules,
    type_conversion_rules_bmad,
    type_conversion_rules_elegant,
    type_conversion_rules_genesis,
    type_conversion_rules_madx,
    type_conversion_rules_opal,
)
from ..converters.codes.gpt import GptCcs
from ..converters.codes.slipstream import SlipstreamElement
from ..utils.alignment import arc_point, sagitta, to_frame
from ..utils.bmad import bmad_misalignment
from ..utils.fields import FieldMap
from ..utils.functions import check_value, expand_substitution, sanitize_string
from ..utils.pals import pals_element_body

_ASTRA_ROTATION_SIGN = {"x": -1.0, "y": -1.0, "z": 1.0}
"""Sign taking a LAURA ``Rotation`` component into ASTRA's ``*_xrot`` family."""

_MISALIGNMENTS = ("dx", "dy", "dz", "dx_rot", "dy_rot", "dz_rot")
"""Alignment-error attributes, in the Bmad sense (see ``bmad/misalignment.py``)."""

_BMAD_MAIN_MULTIPOLE_ORDERS = {
    "sbend": (0, 1),
    "rbend": (0, 1),
    "quadrupole": (1,),
    "sextupole": (2,),
    "octupole": (3,),
    "decapole": (4,),
}
"""Multipole orders a Bmad element definition already expresses on its own."""

_BMAD_NO_APERTURE = ("match", "fixer", "ecollimator", "rcollimator")
"""Bmad classes that get no aperture limits written onto them."""

_MERGED_RULES: Dict[Tuple[str, str], dict] = {}
"""(code, hardware type) -> that type's keyword rules over the general ones.
Built once and shared by every element of the type."""

_KEYWORD_MEMO: Dict[int, dict] = {}
"""id of a shared rules dict -> elegant type -> keyword -> converted keyword."""

_OCELOT_ATTRIBUTES: Dict[type, frozenset] = {}
"""Ocelot element class -> the attributes a default one has."""


def ocelot_attributes(cls: type) -> frozenset:
    """The attributes an Ocelot element of class `cls` takes; see
    :data:`_OCELOT_ATTRIBUTES`."""
    if cls not in _OCELOT_ATTRIBUTES:
        _OCELOT_ATTRIBUTES[cls] = frozenset(cls().element.__dict__)
    return _OCELOT_ATTRIBUTES[cls]


def bmad_limits(name: str, aperture, horizontal: float, vertical: float) -> dict:
    """
    Bmad's four limits for half sizes ``horizontal``/``vertical`` centred
    at ``aperture``'s offset; ``x1``/``y1`` are the negative sides.
    """
    ox, oy = aperture.horizontal_offset, aperture.vertical_offset
    shape = getattr(aperture.shape, "value", aperture.shape)
    if (ox or oy) and shape in ("elliptical", "circular"):
        warn(
            f"Bmad splits an ellipse at the element axis, so the offset "
            f"ellipse of {name!r} is written as two half-ellipses."
        )
    # ponytail: an edge exactly on the axis gives a limit of 0, which Bmad reads as open
    return {
        "x1_limit": horizontal - ox,
        "x2_limit": horizontal + ox,
        "y1_limit": vertical - oy,
        "y2_limit": vertical + oy,
    }


BMAD_EXACT_METHOD = "runge_kutta"
"""Bmad tracking method for the thick :data:`BMAD_EXACT_TYPES` whose lattice chose
none. Not symplectic; ``symp_lie_ptc`` is, and agreed as well, if long-term tracking drifts."""

BMAD_EXACT_TYPES = ("sbend", "rbend", "sextupole", "octupole")


def elegant_line(head: str, terms) -> str:
    """
    Join ``head`` and ``terms`` into one ELEGANT statement, continuing onto a
    new line with ``&`` whenever a line would exceed 76 characters.
    """
    lines = ""
    for term in terms:
        if len(head) + len(term) + 2 > 76:
            lines += f"{head},&\n"
            head = term
        else:
            head += f", {term}"
    return f"{lines}{head};\n"


def wake_weight(element, field) -> float:
    """
    How many times the wake table `field` is applied over `element`, in every code:
    ``length / reference_length`` for a table over that length of
    structure, else once per cell. A zero-length element has
    nothing to scale by, so it takes the per-cell rule.

    Parameters
    ----------
    element:
        The element with the wake: a LAURA element or its translator.
    field: FieldMap or str
        Its wake; a file path has no ``reference_length``, so it is applied per cell.

    Returns
    -------
    float
        The number of wake tables `element` adds up to.
    """
    reference_length = getattr(field, "reference_length", None)
    if reference_length and element.physical.length:
        return element.physical.length / reference_length
    return getattr(getattr(element, "cavity", None), "n_cells", None) or 1


class BaseElementTranslator(PhysicalBaseElement):
    """
    Translator class for converting a :class:`~laura.models.element.Element` instance into a string or
    object that can be understood by various simulation codes.
    """

    _DEPRECATED_METHOD_ALIASES = {
        "_convertKeyword_Bmad": "_convert_keyword_bmad",
        "_convertKeyword_Cheetah": "_convert_keyword_cheetah",
        "_convertKeyword_Elegant": "_convert_keyword_elegant",
        "_convertKeyword_Genesis": "_convert_keyword_genesis",
        "_convertKeyword_Madx": "_convert_keyword_madx",
        "_convertKeyword_Ocelot": "_convert_keyword_ocelot",
        "_convertKeyword_Opal": "_convert_keyword_opal",
        "_convertKeyword_WakeT": "_convert_keyword_wake_t",
        "_convertKeyword_Xsuite": "_convert_keyword_xsuite",
        "_convertType_Bmad": "_convert_type_bmad",
        "_convertType_Cheetah": "_convert_type_cheetah",
        "_convertType_Elegant": "_convert_type_elegant",
        "_convertType_Genesis": "_convert_type_genesis",
        "_convertType_Madx": "_convert_type_madx",
        "_convertType_Ocelot": "_convert_type_ocelot",
        "_convertType_Opal": "_convert_type_opal",
        "_write_ASTRA": "_write_astra",
        "_write_ASTRA_Circular": "_write_astra_circular",
        "_write_ASTRA_Common": "_write_astra_common",
        "_write_ASTRA_Planar": "_write_astra_planar",
        "_write_ASTRA_dictionary": "_write_astra_dictionary",
        "_write_ASTRA_dipole": "_write_astra_dipole",
        "_write_ASTRA_quadrupole": "_write_astra_quadrupole",
        "_write_ASTRA_solenoid": "_write_astra_solenoid",
        "_write_CSRTrack_quadrupole": "_write_csrtrack_quadrupole",
    }

    type_conversion_rules: Dict = {}
    """Conversion rules for keywords when exporting to different code formats."""

    conversion_rules: Dict = {}
    """Conversion rules for keywords when exporting to different code formats."""

    counter: int = Field(ge=1, default=1)
    """
    Counter to indicate the number of elements of this type in the lattice/section.
    #TODO was needed for ASTRA/CSRTrack; may be deprecated.
    """

    master_lattice: str | None = None
    """Location of the directory containing lattice/data/simulation files."""

    directory: str = "./"
    """Directory to which lattice/element files will be written."""

    beam_outputs: bool = True
    """Dump the beam distribution here if the code's lattice normally does; off, the
    element is written as a passive marker or drift."""

    _bmad_written: Dict[str, Any] = PrivateAttr(default_factory=dict)
    """Attributes the last :meth:`to_bmad` actually wrote; see
    :meth:`bmad_attributes`."""

    ccs: GptCcs | None = None
    """Co-ordinate system for GPT elements."""

    opal_version: str = "202210"
    """Version of OPAL being written for. Classic OPAL and OPAL-X disagree on
    some attribute conventions -- notably the solenoid ``KS``; see
    :func:`~laura.translator.converters.magnet.SolenoidTranslator.opal_ks`."""

    opal_time_step: float = 1e-12
    """OPAL ``TRACK`` time step [s];
    OPAL's own default until :meth:`SectionLatticeTranslator.to_opal` sets it."""

    opal_rest_energy: float = 0.51099895
    """Rest energy of the beam's particle [MeV], for OPAL's ``DESIGNENERGY``, which is kinetic;
    an electron's until :meth:`SectionLatticeTranslator.to_opal` sets it."""

    verbose: bool = True
    """Print debug messages and warnings"""

    def model_post_init(self, __context):
        self.type_conversion_rules = type_conversion_rules
        hardware_type = self.hardware_type.lower()
        rules_by_code = {
            "elegant": keyword_conversion_rules_elegant,
            "ocelot": keyword_conversion_rules_ocelot,
            "cheetah": keyword_conversion_rules_cheetah,
            "xsuite": keyword_conversion_rules_xsuite,
            "wake_t": keyword_conversion_rules_wake_t,
            "genesis": keyword_conversion_rules_genesis,
            "opal": keyword_conversion_rules_opal,
            "fbpic": keyword_conversion_rules_fbpic,
            "bmad": keyword_conversion_rules_bmad,
            "madx": keyword_conversion_rules_madx,
            "bdsim": keyword_conversion_rules_bdsim,
            "pals": keyword_conversion_rules_pals,
        }
        for code, rules in rules_by_code.items():
            if (code, hardware_type) not in _MERGED_RULES:
                merged = (
                    rules[hardware_type] | rules["general"]
                    if hardware_type in rules
                    else rules["general"]
                )
                _MERGED_RULES[code, hardware_type] = merged
                _KEYWORD_MEMO.setdefault(id(merged), {})
            self.conversion_rules[code] = _MERGED_RULES[code, hardware_type]
        self.ccs = GptCcs(name="wcs", position=[0, 0, 0], rotation=[0, 0, 0])
        super().model_post_init(__context)

    def full_dump(self, resolve: bool = True) -> Dict[str, Any]:
        """
        Dump the full lattice model as a single-layer dictionary. For attributes within nested models,
        keys will be separated by "_".

        Parameters
        ----------
        resolve: bool
            If True (default), any value that is a string naming a functional
            definition is resolved to its numeric value. Codes that natively
            support symbolic/functional parameters (e.g. Xsuite, ELEGANT) pass
            ``resolve=False`` to keep the symbolic name.

        Returns
        -------
        Dict[str, Any]
            A flattened dictionary containing the attributes of the element.
        """
        data = flatten_dict(
            self.model_dump(exclude={"conversion_rules", "type_conversion_rules"}),
            parent_key="",
            separator="_",
        )
        data.pop("magnetic_gap", None)
        defs = self.functional_scope.definitions
        if resolve and defs:
            data = {
                key: (defs[value] if self.is_functional(value) else value)
                for key, value in data.items()
            }
        return data

    def is_functional(self, value: Any) -> bool:
        """
        True if ``value`` is a string naming an entry in the lattice's functional
        definitions (i.e. it should be resolved to a number, or passed through
        symbolically to codes that support it).
        """
        return isinstance(value, str) and value in self.functional_scope.definitions

    @property
    def _resolve_functional(self) -> bool:
        """The machine's resolution mode. When True, functional attributes are
        baked in as resolved numbers even for codes that support symbolic
        parameters; when False (default) they are rendered symbolically."""
        return self.functional_scope.resolve

    def _raw_multipole_strength(self, order: int) -> str | None:
        """
        Return the stored multipole strength for a given order if it is defined
        symbolically (as a functional-parameter name), otherwise None. Used by
        codes that support functional parameters to emit the symbolic reference
        rather than the resolved number.
        """
        magnetic = getattr(self, "magnetic", None)
        multipoles = getattr(magnetic, "multipoles", None) if magnetic else None
        if multipoles is None:
            return None
        multipole = getattr(multipoles, f"K{order}L", None)
        if multipole is None:
            return None
        raw = multipole.skew if getattr(magnetic, "skew", False) else multipole.normal
        return raw if self.is_functional(raw) else None

    def _functional_strength_expr(self, order: int, code: str) -> str | None:
        """
        Build a code-specific expression for the *normalized* magnet strength
        ``k = KnL(order) / length`` when that strength is defined symbolically;
        return None otherwise.

        For zero-length magnets the normalized strength equals the integrated
        value (mirroring the numeric ``KnL / length`` fall-back).
        """
        raw = self._raw_multipole_strength(order)
        if raw is None:
            return None
        length = getattr(self.magnetic, "length", 0)
        if not length:
            return self._rpn(raw) if code == "elegant" else raw
        if code == "elegant":
            return self._rpn(raw, length, "/")
        return f"{raw} / {length}"

    def _raw_edge_angle(self, which: str, code: str) -> str | None:
        """
        Return a symbolic expression for a dipole edge angle (``which`` is
        ``"entrance_edge_angle"`` or ``"exit_edge_angle"``) if it should be
        carried through to the target code symbolically, otherwise None (in
        which case the caller should fall back to the resolved number, e.g.
        via :attr:`DipoleTranslator.e1 <laura.translator.converters.magnet.DipoleTranslator.e1>`).

        The stored value may be:

        * a plain number -- returns None (nothing symbolic to do).
        * an expression referencing the reserved ``angle`` token (e.g.
          ``"angle"``/``"angle/2"``).
        * the name of a functional definition -- returned as a bare reference
          (rpn-quoted for ELEGANT).
        """
        magnetic = getattr(self, "magnetic", None)
        value = getattr(magnetic, which, None) if magnetic else None
        if not isinstance(value, str):
            return None
        if "angle" in value:
            raw = self._raw_multipole_strength(0)
            if raw is None:
                return None
            if value == "angle":
                return self._rpn(raw) if code == "elegant" else raw
            if value == "angle/2":
                return self._rpn(raw, 2, "/") if code == "elegant" else f"{raw} / 2"
            return value.replace("angle", raw) if code != "elegant" else self._rpn(raw)
        if self.is_functional(value):
            return self._rpn(value) if code == "elegant" else value
        return None

    def _elegant_value(self, value: Any) -> Any:
        """
        Render a value for an ELEGANT keyword. A functional parameter is emitted
        as an rpn variable reference (the quoted name, resolved by the matching
        ``% <value> sto <name>`` line at the top of the file); anything else is
        returned unchanged.
        """
        if self.is_functional(value):
            return f'"{value}"'
        return value

    @staticmethod
    def _rpn(*tokens: Any) -> str:
        """
        Build a quoted ELEGANT rpn expression from ``tokens`` (operands and
        operators in postfix order), e.g. ``_rpn(90, "phi", "-")`` -> ``"90 phi -"``.
        """
        return f'"{" ".join((str(token) for token in tokens))}"'

    @staticmethod
    def _flag(value: Any) -> Any:
        """Write booleans as ``1``/``0``; anything else is returned unchanged."""
        return 1 if value is True else 0 if value is False else value

    def _angle_token(self, value: Any) -> Any:
        """Replace the reserved ``"angle"``/``"angle/2"`` tokens by the bend angle."""
        if value == "angle":
            return self.magnetic.KnL(0)
        if value == "angle/2":
            return self.magnetic.KnL(0) / 2
        return value

    def _magnet_value(self, key: str, value: Any, code: str) -> Tuple[Any, bool]:
        """
        Resolve the magnet-derived value of the ``code`` keyword ``key``: the
        ``"angle"`` tokens, the normalised ``k<n>`` strengths, the bend
        ``angle`` and, except on a bend, ``tilt`` plus :attr:`dz_rot`.

        Returns
        -------
        Tuple[Any, bool]
            The value, and whether it was kept as a functional expression
            (never when :attr:`_resolve_functional` is set).
        """
        symbolic = not self._resolve_functional
        if key == "tilt" and self.dz_rot and not self._curved:
            if isinstance(value, str):
                return f"({value}) + {self.dz_rot}", True
            return value + self.dz_rot, False
        if value in ("angle", "angle/2"):
            if symbolic and key in ("e1", "e2"):
                which = "entrance_edge_angle" if key == "e1" else "exit_edge_angle"
                raw = self._raw_edge_angle(which, code)
                if raw is not None:
                    return raw, True
            return self._angle_token(value), False
        if key in ("k1", "k2", "k3", "k4", "k5", "k6"):
            expr = (
                self._functional_strength_expr(int(key[1]), code) if symbolic else None
            )
            return (expr, True) if expr is not None else (getattr(self, key), False)
        if key == "ks" and isinstance(value, str):
            return value, True  # a functional field or a rigidity variable
        if key == "angle" and symbolic:
            raw = self._raw_multipole_strength(0)
            if raw is not None:
                return raw, True
        return value, False

    def _dump_items(
        self,
        convert,
        allowed,
        resolve: bool = True,
        unique: bool = True,
        overrides: Dict[str, Any] | None = None,
    ):
        """
        Yield ``(keyword, value)`` for each non-None field of :meth:`full_dump`
        whose keyword, after ``convert``, is in ``allowed``, with the value
        ``overrides`` gives that keyword, if any. With ``unique``, only the
        first field mapping onto each keyword is yielded.
        """
        overrides = overrides or {}
        seen = set()
        for key, value in self.full_dump(resolve=resolve).items():
            if value is None or key in ("name", "type", "commandtype"):
                continue
            keyword = convert(key)
            if keyword in allowed and not (unique and keyword in seen):
                seen.add(keyword)
                yield keyword, overrides.get(keyword, value)

    def _opal_alignment(self) -> Dict[str, float]:
        """OPAL values that differ from LAURA's: OPAL pivots about the
        entrance and its ``DTHETA`` turns the other way (measured on a quad).
        """
        # ponytail: bend and RF conventions are unmeasured; assumed the quad's
        lever = (self.physical.length or 0.0) / 2
        return {
            "dx": self.dx + lever * math.sin(self.dx_rot),
            "dy": self.dy + lever * math.sin(self.dy_rot),
            "dtheta": -self.dx_rot,
        }

    def start_write(self) -> None:
        """
        Begin the element writing process; calls :func:`~update_field_definition`.
        """
        self.update_field_definition()

    def to_elegant(self) -> str:
        """
        Generates a string representation of the object's properties in the Elegant format.

        Returns
        -------
        str
            A formatted string representing the object's properties in Elegant format.
        """
        self.start_write()
        etype = self._convert_type_elegant(self.hardware_type)
        if etype == "drift" and self.hardware_type.lower() != "drift":
            warn(
                f"Elegant does not support {self.hardware_type!r}; "
                f"{self.name!r} was exported as a drift."
            )
        terms = []
        allowed = elements_elegant[etype]
        convert = self._keyword_converter_elegant(etype)
        for key, value in self._dump_items(
            convert, allowed, resolve=self._resolve_functional
        ):
            # a straight csbend takes its roll error as ``etilt`` too
            if not (key == "tilt" and "etilt" in allowed):
                value, _ = self._magnet_value(key, value, "elegant")
            if key in ("yaw", "eyaw") and isinstance(value, (int, float)):
                value = -value
            terms.append(f"{key} = {self._elegant_value(self._flag(value))}")
        if "malign_method" in allowed and any(self._misalignment().values()):
            # elegant's default (0) ignores pitch/yaw and treats bend offsets differently
            terms.append("malign_method = 2")
        written = {q for q in _MISALIGNMENTS if convert(q) in allowed}
        self._warn_dropped_misalignment("elegant", written, "tilt" in allowed)
        return elegant_line(f"{self.name}: {etype}", terms)

    def _misalignment(self) -> Dict[str, float]:
        """The alignment errors, keyed by attribute name."""
        return {q: getattr(self, q) for q in _MISALIGNMENTS}

    @staticmethod
    def _csrtrack_position(point: Position, normal: float, marker: str) -> str:
        """
        A CSRTrack field boundary through ``point`` (global frame) whose normal is
        at ``normal`` [rad] to the global z axis. CSRTrack takes the line in Hesse
        form -- ``rho`` its distance from the origin, ``psi`` its normal's angle in
        **degrees** -- with the same angle sign as LAURA and ``y = -x``.
        """
        rho = point.z * math.cos(normal) - point.x * math.sin(normal)
        psi = math.degrees(normal)
        psi = 0.0 if abs(psi) < 1e-8 else psi
        return f"position{{rho={float(rho)!s}, psi={float(psi)!s}, marker={marker}}}\n"

    def _warn_dropped_misalignment(
        self, code: str, written: set, tilt: bool = False
    ) -> None:
        """Warn about non-zero alignment errors ``code`` cannot take: those
        not ``written``, bar a roll error folded into a written ``tilt``."""
        if (
            tilt
            and not self._curved
            and hasattr(getattr(self, "magnetic", None), "tilt")
        ):
            written = written | {"dz_rot"}
        dropped = [q for q, v in self._misalignment().items() if v and q not in written]
        if dropped:
            warn(
                f"{code} cannot take {', '.join(dropped)} on {self.name!r} "
                f"({self.hardware_type}); dropped."
            )

    def to_ocelot(self) -> object:
        """
        Generates an Ocelot object based on the element's properties and type.

        Returns
        -------
        object
            An Ocelot object representing the element, initialized with its properties.
        """
        from ocelot.cpbd.elements import Aperture, Marker

        self.start_write()
        obj = self._convert_type_ocelot(self.hardware_type)(eid=self.name)
        attributes = ocelot_attributes(type(obj))
        convert = self._keyword_converter("ocelot")
        for key, value in self.full_dump().items():
            if (key not in ["name", "type", "commandtype"]) and (
                not type(obj) in [Aperture, Marker] and convert(key) in attributes
            ):
                if value is not None:
                    key = convert(key)
                    if value == "angle":
                        value = self.magnetic.KnL(0)
                    if key in ["k1", "k2", "k3", "k4", "k5", "k6"]:
                        value = getattr(self, f"{key}l")
                        if self.magnetic.length:
                            value = value / self.magnetic.length
                        else:
                            if value:
                                warn(
                                    f"Ocelot cannot take {key}l on zero-length "
                                    f"{self.name!r}; dropped."
                                )
                            value = 0.0
                    if key == "gap":
                        value = 2 * value
                    setattr(obj, convert(key), value)
        return obj

    @staticmethod
    def _cheetah_float64(obj: object) -> object:
        """
        Promotes every floating-point buffer on a Cheetah element to float64.
        """
        from torch import float64

        for bufname, buf in obj._buffers.items():
            if buf is not None and buf.is_floating_point() and buf.dtype != float64:
                obj._buffers[bufname] = buf.to(float64)
        return obj

    def to_cheetah(self) -> object:
        """
        Generates a Cheetah object based on the element's properties and type.

        Returns
        -------
        object
            A Cheetah object representing the element, initialized with its properties.
        """
        from cheetah.accelerator import Aperture as Aperture_Cheetah
        from cheetah.accelerator import Drift as Drift_Cheetah
        from cheetah.accelerator import Marker as Marker_Cheetah
        from cheetah.accelerator import Screen as Screen_Cheetah
        from torch import float64, tensor

        from ..conversion_rules.codes import cheetah_conversion

        type_conversion_rules_cheetah = cheetah_conversion.cheetah_conversion_rules
        self.start_write()
        target = self._convert_type_cheetah(self.hardware_type)
        try:
            obj = target(
                name=self.name,
                length=tensor(self.physical.length, dtype=float64),
                sanitize_name=True,
            )
        except Exception as e:
            if self.hardware_type in type_conversion_rules_cheetah:
                point = Screen_Cheetah if self.beam_outputs else Marker_Cheetah
                fallback = Drift_Cheetah if self.physical.length > 0 else point
                if target is not fallback:
                    warn(
                        f"{self.name}: could not build a Cheetah {target.__name__} ({e}); "
                        f"tracking it as a {fallback.__name__}."
                    )
                if self.physical.length > 0:
                    obj = Drift_Cheetah(
                        name=self.name,
                        length=tensor(self.physical.length, dtype=float64),
                        sanitize_name=True,
                    )
                else:
                    obj = point(name=self.name, sanitize_name=True)
                    if point is Screen_Cheetah:
                        obj.is_active = True
                    return self._cheetah_float64(obj)
            else:
                raise NotImplementedError(
                    f"Cheetah element {self.hardware_type} not implemented, {e}"
                )
        buffers = obj.__class__(
            length=tensor(self.physical.length, dtype=float64)
        )._buffers
        for key, value in self.full_dump().items():
            if (key not in ["name", "type", "commandtype"]) and (
                not type(obj) in [Aperture_Cheetah]
                and self._convert_keyword_cheetah(key) in buffers
            ):
                key = self._convert_keyword_cheetah(key)
                if key == "gap":
                    value = 2 * value
                if isinstance(value, float):
                    dt = float64
                    setattr(
                        obj, self._convert_keyword_cheetah(key), tensor(value, dtype=dt)
                    )
                elif isinstance(value, int):
                    from torch import int64

                    dt = int64
                    setattr(
                        obj, self._convert_keyword_cheetah(key), tensor(value, dtype=dt)
                    )
                if key == "fringe_integral" and "fringe_integral_exit" in buffers:
                    exit_fint = self.magnetic.exit_fringe_integral
                    # Unset exit falls back to the entrance value, as in Cheetah itself.
                    obj.fringe_integral_exit = (
                        obj.fringe_integral.clone()
                        if exit_fint is None
                        else tensor(exit_fint, dtype=float64)
                    )
        self._cheetah_float64(obj)
        if isinstance(obj, Screen_Cheetah):
            obj.is_active = True
        return obj

    def to_xsuite(self, beam_length: int) -> tuple:
        """
        Generates an Xsuite object based on the element's properties and type.

        Parameters
        ----------
        beam_length: int
            Number of macroparticles in the beam

        Returns
        -------
        tuple
            (objectname, Xsuite object, properties[dict])
        """
        from ..conversion_rules.codes import xsuite_conversion

        type_conversion_rules_xsuite = xsuite_conversion.xsuite_conversion_rules
        self.start_write()
        if self.hardware_type in type_conversion_rules_xsuite:
            obj = type_conversion_rules_xsuite[self.hardware_type]
        else:
            if self.verbose:
                warn(
                    f"Could not find hardware type {self.hardware_type} in xsuite conversion rules "
                    f"for element {self.name}; setting as drift"
                )
            obj = type_conversion_rules_xsuite["Drift"]
        properties = {}
        from xtrack.beam_elements import Marker
        from xtrack.monitors import ParticlesMonitor

        if obj == ParticlesMonitor and not self.beam_outputs:
            obj = Marker
        if obj == ParticlesMonitor:
            properties = {
                "num_particles": beam_length,
                "start_at_turn": 0,
                "stop_at_turn": 1,
            }
            return self.name, obj, properties
        convert = self._keyword_converter("xsuite")
        attributes = obj.__dict__.keys()
        for key, value in self.full_dump(resolve=self._resolve_functional).items():
            xkey = convert(key)
            if (key not in ["name", "type", "commandtype"]) and xkey in attributes:
                key = xkey
                if (
                    key in ["k1", "k2", "k3", "k4", "k5", "k6"]
                    and not self._resolve_functional
                ):
                    expr = self._functional_strength_expr(int(key[1]), "xsuite")
                    if expr is not None:
                        value = expr
                if key == "angle":
                    if self.length > 0:
                        raw = (
                            None
                            if self._resolve_functional
                            else self._raw_multipole_strength(0)
                        )
                        if raw is not None:
                            properties.update({"k0": f"{raw} / {self.length}"})
                        else:
                            properties.update(
                                {"k0": self.magnetic.KnL(0) / self.length}
                            )
                if (
                    "edge" in key
                    and isinstance(value, str)
                    and not self.is_functional(value)
                ):
                    if value == "angle":
                        value = self.magnetic.KnL(0)
                    elif value == "angle/2":
                        value = self.magnetic.KnL(0) / 2
                if value is not None:
                    properties.update({xkey: value})
        if self.hardware_type.lower() == "dipole":
            model = "linear" if getattr(self, "fringe_order", 2) == 1 else "full"
            edges = {
                "edge_entry_fint": self.magnetic.edge_field_integral_entrance,
                "edge_exit_fint": self.magnetic.edge_field_integral_exit,
                "edge_entry_hgap": self.magnetic.half_gap,
                "edge_exit_hgap": self.magnetic.exit_half_gap,
                "edge_entry_model": model,
                "edge_exit_model": model,
            }
            properties.update({k: v for k, v in edges.items() if v is not None})
        if "num_multipole_kicks" in properties and self.hardware_type.lower() in (
            "sextupole",
            "octupole",
        ):
            from importlib.metadata import version

            renamed = tuple(int(p) for p in version("xtrack").split(".")[:2]) >= (
                0,
                115,
            )
            properties["integrator"] = "yoshida-6" if renamed else "yoshida4"
        return self.name, obj, properties

    def to_impactx(
        self,
        model: str = "exact",
        energy: float | None = None,
        particle: str = "electron",
        field_maps: bool = False,
    ) -> list:
        """
        ImpactX elements as the dicts ``element.to_dict()`` writes, dispatching
        on ``hardware_type`` via
        :data:`~laura.translator.conversion_rules.codes.impactx_conversion.impactx_conversion_rules`.

        Parameters
        ----------
        model: str
            Fidelity tier, ``"linear"``, ``"paraxial"`` or ``"exact"``.
        energy: float, optional
            Total energy of the design particle [eV], needed by a solenoid.
        particle: str
            Design particle; its mass normalises the RF voltage.
        field_maps: bool
            Write a cavity with a standing-wave field map as a thick
            ``RFCavity``, rather than a thin ``ShortRF``, and a solenoid with
            an on-axis field map as a ``SoftSolenoid``; see
            :func:`~laura.translator.conversion_rules.codes.impactx_conversion.field_map_cavity`
            and :func:`~laura.translator.conversion_rules.codes.impactx_conversion.field_map_solenoid`.

        Returns
        -------
        list[dict]
        """
        from ..conversion_rules.codes.impactx_conversion import reference, to_dicts

        self.start_write()
        return to_dicts(self, model, reference(energy, particle), field_maps)

    def to_genesis(self, index: int) -> str:
        """
        Generates a string representation of the object's properties in the Genesis format.

        Returns
        -------
        str
            A formatted string representing the object's properties in Genesis format.
        """
        self.start_write()
        etype = self._convert_type_genesis(self.hardware_type)
        if "mark" in etype.lower():
            beam = int(self.beam_outputs)
            fld = ", dumpfield = 1" if "photon" in self.hardware_type.lower() else ""
            return f"{index}{self.name}: {etype} = {{dumpbeam = {beam}{fld}}};\n"
        terms = [
            f"{key} = {self._flag(value)}"
            for key, value in self._dump_items(
                self._convert_keyword_genesis, elements_genesis[etype]
            )
        ]
        return f"{index}{self.name}: {etype} = {{{', '.join(terms)}}};\n"

    def to_csrtrack(self, n: int = 0, **kwargs) -> str:
        """
        Base function for writing to CSRTrack; this is empty since only certain elements are supported.

        #TODO add warnings
        """
        return ""

    def to_astra(self, n: int = 0, **kwargs: dict) -> str:
        """
        Base function for writing to ASTRA; this is empty since only certain elements are supported.

        #TODO add warnings
        """
        return ""

    def to_gpt(self, Brho: float = 0.0, *args, **kwargs) -> str:
        """
        Base function for writing to GPT; this is empty since only certain elements are supported.

        #TODO add warnings
        """
        return ""

    def to_rftrack(self, P_Q: float = float("nan"), volume: bool = False) -> object:
        """
        Generates an RF-Track element object based on the element's properties and type.

        Dispatches on ``hardware_type`` via
        :data:`~laura.translator.conversion_rules.codes.rftrack_conversion.rftrack_conversion_rules`;
        no per-category override is needed since builders receive the typed translator.

        Parameters
        ----------
        P_Q: float
            Beam reference momentum-over-charge [MV/c] at this point in the
            lattice. Only used by dipoles; the default, NaN, makes RF-Track's
            ``SBend`` take the bunch's own P/Q, set by ``autophase()`` (as
            quadrupoles always do), which follows acceleration.
        volume: bool
            Build for a ``Volume`` instead, using
            :data:`~laura.translator.conversion_rules.codes.rftrack_conversion.rftrack_volume_conversion_rules`
            where it has an entry (a dipole as a field box).

        Returns
        -------
        object or list of object
            An RF-Track element object (e.g. ``RF_Track.Quadrupole``), with its
            name and aperture (if any) applied. A builder may return a list,
            which
            :func:`~laura.translator.converters.section.SectionLatticeTranslator.to_rftrack`
            flattens into its own Lattice.
        """
        from ..conversion_rules.codes.rftrack_conversion import (
            WAKE_HOST_LENGTH,
            build_drift,
            build_screen,
            get_rftrack,
            rftrack_conversion_rules,
            rftrack_volume_conversion_rules,
        )

        self.start_write()
        builder = rftrack_conversion_rules.get(self.hardware_type, None)
        if builder is build_screen and not self.beam_outputs:
            builder = build_drift
        if volume:
            builder = rftrack_volume_conversion_rules.get(self.hardware_type, builder)
        if builder is None:
            warn(
                f"Element type {self.hardware_type} of {self.name} not supported by "
                f"RF-Track; using a Drift"
            )
            builder = build_drift
        obj = builder(self, P_Q=P_Q)
        wake = self._rftrack_wake_args()
        if wake is not None and not self.physical.length:
            # zero-length elements apply no wake, so it rides on a short Drift after them
            obj = [
                *(obj if isinstance(obj, list) else [obj]),
                get_rftrack().Drift(WAKE_HOST_LENGTH),
            ]
        for o in obj if isinstance(obj, list) else [obj]:
            o.set_name(self.name)
            self._apply_rftrack_aperture(o)
            if wake is not None:
                o.add_collective_effect(get_rftrack().Wakefield_1d(*wake))
                o.set_cfx_nsteps(1)
        return obj

    def to_rftrack_repr(
        self, varname: str, P_Q: float = float("nan"), volume: bool = False
    ) -> tuple:
        """
        Generates the Python source lines that construct this element as an
        ``RF_Track`` object, mirroring :func:`to_rftrack`; used for
        ``SectionLatticeTranslator.to_rftrack(save=True)``.

        Parameters
        ----------
        varname: str
            Python variable name to assign the constructed object to.
        P_Q: float
            Beam reference momentum-over-charge [MV/c]; see :func:`to_rftrack`.
        volume: bool
            Build for a ``Volume``; see :func:`to_rftrack`.

        Returns
        -------
        tuple
            ``(lines, varnames)``. ``lines`` are the Python source lines
            (assumes ``import RF_Track as rft``/``import numpy as np``).
            ``varnames`` lists every object created: usually ``[varname]``,
            or ``{varname}_0``, ``{varname}_1``, ... when the builder
            returns a list.
        """
        from ..conversion_rules.codes.rftrack_conversion import (
            WAKE_HOST_LENGTH,
            _format_args,
            repr_drift,
            repr_screen,
            rftrack_repr_rules,
            rftrack_volume_repr_rules,
        )

        self.start_write()
        repr_fn = rftrack_repr_rules.get(self.hardware_type, repr_drift)
        if repr_fn is repr_screen and not self.beam_outputs:
            repr_fn = repr_drift
        if volume:
            repr_fn = rftrack_volume_repr_rules.get(self.hardware_type, repr_fn)
        result = repr_fn(self, P_Q=P_Q)
        entries = result if isinstance(result, list) else [result]
        wake = self._rftrack_wake_args()
        if wake is not None and not self.physical.length:
            entries = [*entries, (f"Drift({WAKE_HOST_LENGTH!r})", [])]
        lines = []
        varnames = []
        for i, (ctor_expr, post_stmts) in enumerate(entries):
            vn = varname if len(entries) == 1 else f"{varname}_{i}"
            varnames.append(vn)
            lines.append(f"{vn} = rft.{ctor_expr}")
            lines.append(f"{vn}.set_name({self.name!r})")
            lines += self._rftrack_aperture_repr(vn)
            lines += [s.format(var=vn) for s in post_stmts]
            if wake is not None:
                lines.append(
                    f"{vn}.add_collective_effect(rft.Wakefield_1d({_format_args(wake)}))"
                )
                lines.append(f"{vn}.set_cfx_nsteps(1)")
        return lines, varnames

    def _rftrack_wake_args(self):
        """
        ``RF_Track.Wakefield_1d`` arguments for this element's wake (see
        :func:`~laura.translator.utils.fields.rftrack.wakefield_1d_args`): once
        per cell (``n_cells`` over the length, as Xsuite and Ocelot), or once per
        ``reference_length`` for a wake tabulated over that length (as
        ``WakefieldTranslator.astra_wake_spacing``), or just once for a
        zero-length element; ``None`` if it has none, or
        one RF-Track cannot take (with a warning).
        """
        from ..utils.fields import rftrack as fields_rftrack

        if not self._wakefield_active():
            return None
        from ..conversion_rules.codes.rftrack_conversion import WAKE_HOST_LENGTH

        wake, length = self.simulation.wakefield_definition, self.physical.length
        if isinstance(wake, str):
            warn(f"RF-Track: wake of {self.name} dropped (file not read)")
            return None
        if wake.z_values is None:
            warn(f"RF-Track: wake of {self.name} dropped (no sampled wake, only R, L or Cinv)")
            return None
        wake._warn_dropped_wake("RF-Track")
        if not length:
            return fields_rftrack.wakefield_1d_args(wake, factor=1 / WAKE_HOST_LENGTH)
        if getattr(wake, "reference_length", None):
            return fields_rftrack.wakefield_1d_args(
                wake, factor=1 / wake.reference_length
            )
        n_cells = getattr(getattr(self, "cavity", None), "n_cells", None) or 1
        return fields_rftrack.wakefield_1d_args(wake, factor=n_cells / length)

    def _rftrack_aperture_params(self, code: str = "RF-Track"):
        """
        Resolve this element's aperture (if any) into the ``(Rx, Ry, shape)``
        arguments of RF-Track's ``set_aperture``; RF-Track has no standalone
        aperture element. ``code`` names the target in the offset warning.

        Returns
        -------
        tuple or None
            ``(Rx, Ry, shape)`` or ``None`` if there is no aperture to apply.
        """
        aperture = getattr(self, "aperture", None)
        if aperture is None or not getattr(aperture, "shape", None):
            return None
        if aperture.horizontal_offset or aperture.vertical_offset:
            warn(
                f"{code} apertures are centred; the offset of {self.name!r} was dropped."
            )
        shape = aperture.shape
        if shape in ("circular", "elliptical"):
            if aperture.radius is not None:
                rx = ry = aperture.radius
            else:
                rx = aperture.horizontal_size or 0.0
                ry = aperture.vertical_size or rx
            if rx > 0 or ry > 0:
                return (rx, ry, "circular")
        elif shape in ("planar", "rectangular", "scraper"):
            rx = aperture.horizontal_size or 0.0
            ry = aperture.vertical_size or 0.0
            if rx > 0 or ry > 0:
                return (rx, ry, "rectangular")
        return None

    def _apply_rftrack_aperture(self, obj: object) -> None:
        """
        Apply this element's aperture (if any) to an already-built RF-Track object.

        Parameters
        ----------
        obj: object
            The RF-Track element object to apply the aperture to.
        """
        params = self._rftrack_aperture_params()
        if params is not None:
            obj.set_aperture(*params)

    def _rftrack_aperture_repr(self, varname: str) -> list:
        """Text-rendering counterpart of :func:`_apply_rftrack_aperture`, for
        :func:`to_rftrack_repr`."""
        params = self._rftrack_aperture_params()
        if params is None:
            return []
        rx, ry, shape = params
        return [f"{varname}.set_aperture({rx!r}, {ry!r}, {shape!r})"]

    def to_wake_t(self) -> object:
        """
        Generates a Wake-T object based on the element's properties and type.

        Returns
        -------
        object
            Wake-T object
        """
        from ..conversion_rules.codes import wake_t_conversion

        type_conversion_rules_wake_t = wake_t_conversion.wake_t_conversion_rules
        if self.hardware_type in type_conversion_rules_wake_t:
            obj = type_conversion_rules_wake_t[self.hardware_type]()
        else:
            if "drift" not in self.hardware_type.lower() and self.verbose:
                warn(
                    f"Element type {self.hardware_type} not in Wake-T; setting as drift"
                )
            from wake_t.beamline_elements import Drift as Drift_WakeT

            obj = Drift_WakeT()
        obj.element_name = self.name
        for key, value in self.full_dump().items():
            if key not in ["name", "type", "commandtype"] and value is not None:
                key = self._convert_keyword_wake_t(key)
                setattr(obj, self._convert_keyword_wake_t(key), value)
        return obj

    def to_slipstream(self) -> SlipstreamElement:
        """
        Default ``slipstream`` record: a plain drift-equivalent of this
        element's physical length -- mirrors :meth:`to_wake_t`'s own
        fallback-to-drift default. Overridden by
        :class:`~laura.translator.converters.drift.DriftTranslator`,
        :class:`~laura.translator.converters.magnet.MagnetTranslator` (and
        :class:`~laura.translator.converters.magnet.DipoleTranslator`/
        :class:`~laura.translator.converters.magnet.SolenoidTranslator`), and
        :class:`~laura.translator.converters.cavity.RFCavityTranslator`,
        which carry real optics/field parameters through instead. Everything
        else (correctors, diagnostics, apertures, markers, ...) has no
        transport model in slipstream's linac tracker either, so a length-
        only drift is the correct -- not merely convenient -- translation;
        see ``plans/LAURA_INTERFACE_PLAN.md`` (``slipstream`` repo).

        Returns
        -------
        SlipstreamElement
        """
        return SlipstreamElement(
            name=self.name,
            hardware_type=self.hardware_type,
            length=self.physical.length,
            z_m=self.physical.start.z,
        )

    def to_fbpic(self) -> object:
        """
        Generates a FBPIC object based on the element's properties and type.

        Note that this is a placeholder function; FBPIC only supports a limited number of element types,
        and objects such as plasmas form part of the overall simulation object.

        Returns
        -------
        object
            FBPIC object
        """
        pass

    def to_opal(self, sval: float, designenergy: float | None = None) -> str:
        """
        Generates a string representation of the object's properties in the OPAL format.

        Parameters
        ----------
        sval: float
            S-position of the element
        designenergy: float, optional
            Reference momentum at the element [MeV/c]

        Returns
        -------
        str
            A formatted string representing the object's properties in OPAL format.
        """
        self.start_write()
        etype = self._convert_type_opal(self.hardware_type)
        if etype.lower() == "drift":
            return ""
        wholestring = f"{self.name.replace('-', '_')}: {etype}"
        brho = -(designenergy or 0) * 1e6 / 299792458.0
        for key, value in self._dump_items(
            self._convert_keyword_opal,
            elements_opal[etype],
            overrides=self._opal_alignment(),
        ):
            value = self._angle_token(value)
            if (
                brho
                and key in ("k1", "k2", "k3", "dk1", "dk2", "dk3")
                and isinstance(value, (int, float))
            ):
                value = value * brho
            wholestring += f", {key} = {self._flag(value)}"
        if etype == "monitor":
            wholestring += f', OUTFN = "{self.name}_opal"'
        wholestring += f", ELEMEDGE = {sval};\n"
        return wholestring

    _KEYWORD_STRIP_PREFIXES: ClassVar[list] = [
        "",
        "simulation_",
        "cavity_",
        "magnetic_",
        "aperture_",
    ]
    _KEYWORD_STRIP_PREFIXES_WAKE_T: ClassVar[list] = _KEYWORD_STRIP_PREFIXES + [
        "plasma_",
        "laser_",
    ]

    def _bdsim_keywords(
        self, obj: type, section_aperture: Dict | None = None
    ) -> Dict[str, Any]:
        """
        Build the gmad keyword dictionary for a ``pybdsim.Builder`` class.

        Parameters
        ----------
        obj: type
            The ``pybdsim.Builder`` class the element maps to.
        section_aperture: dict, optional
            Section-wide beam-pipe aperture, see
            :func:`~laura.translator.utils.bdsim.bdsim.aperture_params`.

        Returns
        -------
        Dict[str, Any]
            Keyword arguments for ``obj``.
        """
        import inspect

        from ..utils.bdsim import aperture_params, element_aperture_params

        allowed = elements_bdsim.get(obj.__name__, {})
        keywords: Dict[str, Any] = dict(aperture_params(section_aperture))
        keywords.update(element_aperture_params(getattr(self, "aperture", None)))
        for key, value in self.full_dump(resolve=self._resolve_functional).items():
            if value is None:
                continue
            bdsim_key = self._convert_keyword_bdsim(key, allowed)
            if bdsim_key in allowed:
                keywords[bdsim_key] = self._bdsim_value(bdsim_key, value)
        if "material" in allowed and self.material is not None:
            keywords["material"] = self.material
        keywords["name"] = sanitize_string(self.name)
        if "tilt" in allowed and "tilt" not in keywords and self.dz_rot:
            # a roll error on an element with no tilt of its own
            keywords["tilt"] = self._bdsim_value("tilt", None)
        written = {q for q, k in (("dx", "offsetX"), ("dy", "offsetY")) if k in allowed}
        if "tilt" in allowed and not self._curved:
            written.add("dz_rot")
        self._warn_dropped_misalignment("BDSIM", written)

        parameters = inspect.signature(obj).parameters.values()
        if not any(p.kind is inspect.Parameter.VAR_KEYWORD for p in parameters):
            named = {p.name for p in parameters}
            keywords = {k: v for k, v in keywords.items() if k in named}
        return keywords

    def _bdsim_value(self, key: str, value: Any) -> Any:
        """
        Render one gmad keyword value, preserving symbolic/functional parameters.

        gmad has no deferred-assignment operator, so the expression is written
        inline and evaluated at parse time against the block from
        :func:`~laura.translator.utils.functions.bdsim_functional_definitions`.

        Values are returned as :class:`~laura.translator.utils.bdsim.bdsim.GmadExpression`.
        """
        from ..utils.bdsim import GmadExpression

        if key == "tilt":
            # a bend's tilt rolls its frame, so its roll error cannot go in
            return self.roll - self.dz_rot * self._curved

        expression = None
        if not self._resolve_functional:
            if key in ("k1", "k2", "k3", "k4", "k5", "k6"):
                expression = self._functional_strength_expr(int(key[1]), "bdsim")
            elif key == "angle":
                expression = self._raw_multipole_strength(0)
            elif key in ("e1", "e2"):
                expression = self._raw_edge_angle(
                    "entrance_edge_angle" if key == "e1" else "exit_edge_angle",
                    "bdsim",
                )
            elif self.is_functional(value):
                expression = value

        numeric = getattr(self, key, None)
        if isinstance(numeric, bool) or not isinstance(numeric, (int, float)):
            numeric = value

        if expression is None:
            if isinstance(value, str) and isinstance(numeric, (int, float)):
                return numeric
            return value
        resolved = self.functional_scope.definitions.get(str(expression))
        if resolved is None:
            resolved = numeric if isinstance(numeric, (int, float)) else 0.0
        return GmadExpression(resolved, str(expression))

    def _bdsim_type(self, section_aperture: Dict | None = None) -> type:
        """
        Resolve this element's ``pybdsim.Builder`` class, falling back to a drift
        (with a warning) for a ``hardware_type`` BDSIM has no equivalent for.
        """
        from ..conversion_rules.codes import bdsim_conversion

        rules = bdsim_conversion.bdsim_conversion_rules
        if self.hardware_type in rules:
            return rules[self.hardware_type]
        if "drift" not in self.hardware_type.lower() and self.verbose:
            warn(f"Element type {self.hardware_type} not in BDSIM; setting as drift")
        from pybdsim.Builder import Drift as Drift_BDSIM

        return Drift_BDSIM

    def _bdsim_charge_sign(
        self,
        obj: type,
        keywords: Dict[str, Any],
        charge_sign: int | float,
        integrator_set: str = "bdsimmatrix",
    ) -> Dict[str, Any]:
        """
        Negate the strengths in `keywords` that BDSIM reads as a field, for a
        negatively charged beam particle. See
        :data:`~laura.translator.utils.bdsim.bdsim.BDSIM_CHARGE_SIGNED_KEYWORDS`.

        Parameters
        ----------
        obj: type
            The pybdsim builder class the keywords are for.
        keywords: dict
            gmad keywords for this element; see :meth:`_bdsim_keywords`.
        charge_sign: int or float
            Sign of the beam particle's charge.
        integrator_set: str
            BDSIM ``integratorSet`` option.

        Returns
        -------
        Dict[str, Any]
            The keyword dictionary, for chaining into the builder call.
        """
        from ..utils.bdsim import apply_charge_sign

        return apply_charge_sign(keywords, charge_sign, obj.__name__, integrator_set)

    def to_bdsim(
        self,
        section_aperture: Dict | None = None,
        charge_sign: int | float = 1,
        integrator_set: str = "bdsimmatrix",
    ) -> object:
        """
        Generates a BDSIM object based on the element's properties and type.

        Parameters
        ----------
        section_aperture: dict, optional
                Dictionary containing aperture information for the section,
                which may be used to set the aperture of the BDSIM element.
        charge_sign: int or float, optional
                Sign of the charge of the beam particle being tracked.
        integrator_set: str, optional
                BDSIM ``integratorSet`` option, which decides whether a
                quadrupole's ``k1`` follows the particle's charge.

        Returns
        -------
        object
            BDSIM object
        """
        from ..utils.bdsim import magnet_frame_workaround

        obj = self._bdsim_type(section_aperture)
        keywords = self._bdsim_keywords(obj, section_aperture)
        obj, keywords = magnet_frame_workaround(obj, keywords, integrator_set)
        return obj(
            **self._bdsim_charge_sign(obj, keywords, charge_sign, integrator_set)
        )

    _KEYWORD_STRIP_PREFIXES = [
        "",
        "simulation_",
        "cavity_",
        "magnetic_",
        "aperture_",
        "diagnostic_",
    ]
    _KEYWORD_STRIP_PREFIXES_WAKE_T = _KEYWORD_STRIP_PREFIXES + ["plasma_", "laser_"]

    @staticmethod
    def _convert_type(etype: str, rules: dict, default):
        """Look up `etype` in a type-conversion rules dict, falling back to `default`."""
        return rules[etype] if etype in rules else default

    def _convert_keyword(
        self,
        keyword: str,
        conversion_rules: dict,
        element: dict | None = None,
        strip_prefixes=_KEYWORD_STRIP_PREFIXES,
    ) -> str:
        """
        Strip known field-group prefixes from `keyword` and look up each candidate in
        `conversion_rules`; if `element` is given, also accept a candidate that matches
        one of its keys directly. Falls back to the original keyword.
        """
        for strip in strip_prefixes:
            stripped = keyword.removeprefix(strip)
            if stripped in conversion_rules:
                return conversion_rules[stripped]
            elif element is not None and stripped in element.keys():
                return stripped
        return keyword

    def to_madx(self, at: float | None = None) -> str:
        """
        Generates a string representation of the object's properties in the MAD-X
        format (see the `MAD-X User Guide <https://madx.web.cern.ch/webguide/manual.html>`_),
        suitable for :meth:`cpymad.madx.Madx.input`.

        Symbolic/functional parameters are emitted as deferred expressions
        (``key := name`` or ``key := name / length``), which MAD-X keeps live
        against the ``<name> = <value>;`` declarations produced by
        :func:`~laura.translator.utils.functions.madx_functional_definitions`.

        Parameters
        ----------
        at: float, optional
            S-position (measured from the start of the sequence, to the entry
            edge of the element) at which to place the element inside a MAD-X
            ``SEQUENCE``. If given, an ``at = <at>`` clause is appended to the
            element definition; if omitted, only the bare element definition
            (as used e.g. to pre-declare an element type) is returned.

        Returns
        -------
        str
            A formatted string representing the object's properties in MAD-X format.
        """
        self.start_write()
        etype = self._convert_type_madx(self.hardware_type)
        string = f"{sanitize_string(self.name)}: {etype}"
        fringe = self._madx_fringe(etype)
        written = set()
        for key, value in self._dump_items(
            self._keyword_converter_madx(),
            elements_madx[etype],
            resolve=self._resolve_functional,
        ):
            if fringe and key in ("fint", "fintx", "hgap"):
                if key not in fringe:
                    continue  # folded onto the face that is kept
                value = fringe[key]
            value, deferred = self._magnet_value(key, value, "madx")
            deferred = deferred or (
                not self._resolve_functional and self.is_functional(value)
            )
            string += f", {key} {':=' if deferred else '='} {self._flag(value)}"
            written.add(key)
        for key, value in fringe.items():
            if key not in written and key in elements_madx[etype]:
                string += f", {key} = {value}"
        if at is not None:
            string += f", at = {at}"
        return f"{string};\n"

    def _fringe_integrals(self) -> Tuple[Any, Any]:
        """The entrance and exit fringe-field integrals to export."""
        override = getattr(
            getattr(self, "simulation", None), "edge_field_integral", None
        )
        if override is not None:
            return override, override
        return (
            self.magnetic.edge_field_integral_entrance,
            self.magnetic.exit_fringe_integral,
        )

    def _madx_fringe(self, etype: str) -> Dict[str, float]:
        """Return a bend's MAD-X fringe attributes, folded onto one half gap.

        MAD-X carries `fint` and `fintx` but only a single `hgap` for both
        faces, where Bmad has `hgap` and `hgapx`.

        `fintx` is written only when it differs from `fint`.
        """
        magnetic = getattr(self, "magnetic", None)
        if etype not in ("sbend", "rbend") or magnetic is None:
            return {}
        faces = self._fringe_integrals() + (
            magnetic.half_gap,
            magnetic.exit_half_gap,
        )
        if not all(isinstance(value, (int, float)) for value in faces):
            return {}  # a functional parameter; leave it to the normal path
        entry_fint, exit_fint, entry_hgap, exit_hgap = faces
        hgap = entry_hgap or exit_hgap
        if not hgap:
            return {"fint": 0.0, "hgap": 0.0}
        fringe = {"fint": entry_fint * entry_hgap / hgap, "hgap": hgap}
        scaled_exit = exit_fint * exit_hgap / hgap
        if scaled_exit != fringe["fint"]:
            fringe["fintx"] = scaled_exit
        return fringe

    def _convert_type_elegant(self, etype: str) -> str:
        """Converts the element type to the corresponding Elegant type using predefined rules."""
        converted = self._convert_type(etype, type_conversion_rules_elegant, etype)
        if converted.lower() not in elements_elegant:
            return "drift"
        if converted == "watch" and not self.beam_outputs:
            return "marker"
        return converted

    def _convert_keyword_elegant(self, keyword: str) -> str:
        """Converts a keyword to its corresponding Elegant keyword using predefined rules."""
        etype = self._convert_type_elegant(self.hardware_type)
        return self._keyword_converter_elegant(etype)(keyword)

    def _keyword_converter_elegant(self, etype: str):
        """:meth:`_convert_keyword_elegant` for an element of Elegant type ``etype``."""
        etype = etype.lower()
        element = elements_elegant.get(etype, elements_elegant["drift"])
        return self._keyword_converter("elegant", etype, element)

    def _keyword_converter(self, code: str, etype: str | None = None, element=None):
        """:meth:`_convert_keyword` against ``code``'s rules and ``element``,
        the definition of ``code``'s type ``etype``, as a function of the
        keyword alone."""
        rules = self.conversion_rules[code]
        memo = _KEYWORD_MEMO.get(id(rules))
        if memo is None:
            return lambda keyword: self._convert_keyword(keyword, rules, element)
        memo = memo.setdefault(etype, {})

        def convert(keyword: str) -> str:
            if keyword not in memo:
                memo[keyword] = self._convert_keyword(keyword, rules, element)
            return memo[keyword]

        return convert

    def _convert_type_genesis(self, etype: str) -> str:
        """Converts the element type to the corresponding Genesis type; unknown types become drifts."""
        converted = self._convert_type(etype, type_conversion_rules_genesis, etype)
        return converted if converted in elements_genesis else "drift"

    def _convert_keyword_genesis(self, keyword: str) -> str:
        """Converts a keyword to its corresponding Genesis keyword using predefined rules."""
        element = elements_genesis.get(
            self._convert_type_genesis(self.hardware_type), elements_genesis["drift"]
        )
        return self._convert_keyword(keyword, self.conversion_rules["genesis"], element)

    def _convert_type_ocelot(self, etype: str) -> object:
        """Converts the element type to the corresponding Ocelot type using predefined rules."""
        from ocelot.cpbd.elements.drift import Drift as Drift_Oce

        from ..conversion_rules.codes import ocelot_conversion

        return self._convert_type(
            etype, ocelot_conversion.ocelot_conversion_rules, Drift_Oce
        )

    def _convert_keyword_ocelot(self, keyword: str) -> str:
        """Converts a keyword to its corresponding Ocelot keyword using predefined rules."""
        return self._keyword_converter("ocelot")(keyword)

    def _convert_type_cheetah(self, etype: str) -> object:
        """Converts the element type to the corresponding Cheetah type using predefined rules."""
        from cheetah.accelerator import Drift as Drift_Che
        from cheetah.accelerator import Marker as Marker_Che
        from cheetah.accelerator import Screen as Screen_Che

        from ..conversion_rules.codes import cheetah_conversion

        converted = self._convert_type(
            etype, cheetah_conversion.cheetah_conversion_rules, Drift_Che
        )
        if converted is Screen_Che and not self.beam_outputs:
            return Marker_Che
        return converted

    def _convert_keyword_cheetah(self, keyword: str) -> str:
        """Converts a keyword to its corresponding Cheetah keyword using predefined rules."""
        return self._convert_keyword(keyword, self.conversion_rules["cheetah"])

    def _convert_keyword_xsuite(self, keyword: str) -> str:
        """Converts a keyword to its corresponding Xsuite keyword using predefined rules."""
        return self._keyword_converter("xsuite")(keyword)

    def _convert_keyword_wake_t(self, keyword: str) -> str:
        """Converts a keyword to its corresponding Wake-T keyword using predefined rules."""
        return self._convert_keyword(
            keyword,
            self.conversion_rules["wake_t"],
            strip_prefixes=self._KEYWORD_STRIP_PREFIXES_WAKE_T,
        )

    def _convert_keyword_fbpic(self, keyword: str) -> str:
        """Converts a keyword to its corresponding FBPIC keyword using predefined rules."""
        return self._convert_keyword(
            keyword,
            self.conversion_rules["fbpic"],
            strip_prefixes=self._KEYWORD_STRIP_PREFIXES_WAKE_T,
        )

    def _convert_type_opal(self, etype: str) -> str:
        """Converts the element type to the corresponding Opal type; unmapped types become drifts."""
        converted = self._convert_type(etype, type_conversion_rules_opal, "drift")
        if converted == "monitor" and not self.beam_outputs:
            return "drift"
        return converted

    def _convert_keyword_opal(self, keyword: str) -> str:
        """Converts a keyword to its corresponding Opal keyword using predefined rules."""
        element = elements_opal[self._convert_type_opal(self.hardware_type)]
        return self._convert_keyword(keyword, self.conversion_rules["opal"], element)

    def _convert_type_madx(self, etype: str) -> str:
        """Converts the element type to the corresponding MAD-X type, with ``drift`` as a fallback."""
        converted = self._convert_type(etype, type_conversion_rules_madx, etype)
        if converted.lower() in elements_madx:
            return converted
        if self.verbose:
            warn(f"Element type {etype} not in MAD-X; setting as drift")
        return "drift"

    def _convert_keyword_madx(self, keyword: str) -> str:
        """Converts a keyword to its corresponding MAD-X keyword using predefined rules."""
        return self._keyword_converter_madx()(keyword)

    def _keyword_converter_madx(self):
        """:meth:`_convert_keyword_madx` for this element's MAD-X type."""
        etype = self._convert_type_madx(self.hardware_type).lower()
        return self._keyword_converter("madx", etype, elements_madx[etype])

    def _convert_type_bmad(self, etype: str) -> str:
        """
        Converts the element type to the corresponding Bmad type using predefined rules.

        Parameters
        ----------
        etype: str
            The type of the element to be converted.

        Returns
        -------
        str
            The converted MAD-X type, with ``drift`` as a fallback.
        """
        converted = self._convert_type(etype, type_conversion_rules_bmad, etype)
        return converted if converted.lower() in elements_bmad else "drift"

    def _convert_keyword_bmad(self, keyword: str) -> str:
        """Converts a keyword to its corresponding Bmad keyword using predefined rules."""
        element = (
            elements_bmad[self._convert_type_bmad(self.hardware_type).lower()]
            | elements_bmad["common"]
        )
        return self._convert_keyword(
            keyword,
            self.conversion_rules["bmad"],
            element,
            strip_prefixes=self._KEYWORD_STRIP_PREFIXES + ["physical_"],
        )

    def _convert_keyword_bdsim(self, keyword: str, allowed: Dict | None = None) -> str:
        """Converts a keyword to its BDSIM keyword; ``allowed`` is the target
        element's allowlist from ``elements_bdsim.yaml``."""
        return self._convert_keyword(
            keyword, self.conversion_rules["bdsim"], allowed or None
        )

    def _bmad_parameters(self, etype: str | None = None) -> Dict[str, Any]:
        """
        Return the native Bmad attributes represented by this element.

        Parameters
        ----------
        etype: str | None
            Element type

        Returns
        -------
        dict
            Dictionary of Bmad parameters associated with the element
        """
        etype = etype or self._convert_type_bmad(self.hardware_type)
        common = elements_bmad["common"]
        element = elements_bmad[etype] | common
        explicit = self.simulation.model_fields_set
        parameters = {}
        for source_key, value in self.full_dump(
            resolve=self._resolve_functional
        ).items():
            key = self._convert_keyword_bmad(source_key)
            if value is None or key not in element:
                continue
            source_field = source_key.removeprefix("simulation_")
            if source_field not in explicit and (
                key in common
                or source_field in {"horizontal_offset", "vertical_offset", "n_kicks"}
            ):
                continue
            if key == "n_rf_steps" and not (isinstance(value, int) and value >= 0):
                continue
            if value in ("angle", "angle/2") and key in ("e1", "e2"):
                raw = (
                    None
                    if self._resolve_functional
                    else self._raw_edge_angle(
                        "entrance_edge_angle" if key == "e1" else "exit_edge_angle",
                        "bmad",
                    )
                )
                value = (
                    raw
                    if raw is not None
                    else (
                        self.magnetic.KnL(0)
                        if value == "angle"
                        else self.magnetic.KnL(0) / 2
                    )
                )
            elif key in ("k1", "k2", "k3", "k4"):
                expression = (
                    None
                    if self._resolve_functional
                    else self._functional_strength_expr(int(key[1]), "bmad")
                )
                value = expression if expression is not None else getattr(self, key)
            elif key == "angle":
                raw = (
                    None
                    if self._resolve_functional
                    else self._raw_multipole_strength(0)
                )
                value = raw if raw is not None else self.magnetic.KnL(0)
            parameters.setdefault(key, value)
        length = self.length
        cavity = getattr(self, "cavity", None)
        if not length and cavity is not None and etype == "lcavity":
            length = cavity.cell_length * (cavity.n_cells or 1)
        if "l" in element:
            parameters["l"] = length
        if (
            etype in BMAD_EXACT_TYPES
            and length
            and not {"tracking_method", "mat6_calc_method"} & explicit
        ):
            parameters["tracking_method"] = BMAD_EXACT_METHOD
            parameters["mat6_calc_method"] = "tracking"
        if etype in ("sbend", "rbend"):
            entry_fint, exit_fint = self._fringe_integrals()
            entry_hgap = self.magnetic.half_gap
            exit_hgap = self.magnetic.exit_half_gap
            fringe = {"hgap": entry_hgap, "fint": entry_fint}
            if exit_hgap != entry_hgap or exit_fint != entry_fint:
                fringe |= {"hgapx": exit_hgap, "fintx": exit_fint}
            parameters.update({k: v for k, v in fringe.items() if v is not None})
        self._add_bmad_aperture(parameters, element, etype)
        self._add_bmad_multipoles(parameters, etype)
        return parameters

    def _add_bmad_aperture(
        self, parameters: Dict[str, Any], element: Dict[str, Any], etype: str
    ) -> None:
        """
        Write the element's own aperture as Bmad's four limits."""
        aperture = getattr(self, "aperture", None)
        if aperture is None or etype in _BMAD_NO_APERTURE:
            return
        if "x1_limit" not in element:
            return
        horizontal = aperture.radius or aperture.horizontal_size or 0.0
        vertical = aperture.radius or aperture.vertical_size or 0.0
        if not horizontal and not vertical:
            return
        parameters.update(bmad_limits(self.name, aperture, horizontal, vertical))
        shape = getattr(aperture.shape, "value", aperture.shape)
        if shape in ("elliptical", "circular"):
            parameters["aperture_type"] = "elliptical"

    def _add_bmad_multipoles(self, parameters: Dict[str, Any], etype: str) -> None:
        """
        Write the multipole content that Bmad's main attributes cannot hold.
        """
        main_orders = _BMAD_MAIN_MULTIPOLE_ORDERS.get(etype)
        if main_orders is None:
            return
        magnetic = getattr(self, "magnetic", None)
        multipoles = getattr(magnetic, "multipoles", None) if magnetic else None
        if multipoles is None:
            return
        skewed = bool(getattr(magnetic, "skew", False))
        length = getattr(magnetic, "length", 0) or 0

        def _resolved(raw, divisor=1):
            """A stored strength as Bmad wants it, symbolic form preserved."""
            if not self._resolve_functional and self.is_functional(raw):
                return raw if divisor == 1 else f"{raw} / {divisor}"
            value = self.resolve(raw)
            return value / divisor if divisor != 1 else value

        moved = set()
        if skewed:
            for order in main_orders:
                if f"k{order}" in parameters:
                    parameters[f"k{order}"] = _resolved(
                        multipoles.normal(order), length or 1
                    )
                    moved.add(order)

        extra: Dict[str, Any] = {}
        for order in range(5):
            carried = "skew" if (skewed and order not in moved) else "normal"
            scale = math.factorial(order)
            for component, prefix in (("normal", "b"), ("skew", "a")):
                if order in main_orders and component == carried:
                    continue
                value = _resolved(getattr(multipoles, component)(order), scale)
                if not value:
                    continue
                extra[f"{prefix}{order}"] = value
        if extra:
            parameters.update(extra)
            parameters["scale_multipoles"] = False

    def _bmad_common_parameters(self) -> Dict[str, Any]:
        """Return common Bmad attributes represented by this element."""
        return {
            key: value
            for key, value in self._bmad_parameters().items()
            if key in elements_bmad["common"]
        }

    def _format_bmad(
        self,
        etype: str | None = None,
        parameters: Dict[str, Any] | None = None,
    ) -> str:
        """
        Format one Bmad lattice element definition.

        Parameters
        ----------
        etype: str | None
            Element type
        parameters: Dict[str, Any] | None
            Element parameters

        Returns
        -------
        str
            Formatted string for Bmad output
        """
        self.start_write()
        etype = etype or self._convert_type_bmad(self.hardware_type)
        element = elements_bmad[etype] | elements_bmad["common"]
        if parameters is None:
            parameters = self._bmad_parameters(etype)
        else:
            parameters = self._bmad_common_parameters() | parameters
        parameters.update(bmad_misalignment(self, etype, parameters))
        self._bmad_written = dict(parameters)

        def render(key, value):
            if value is True:
                return "T"
            if value is False:
                return "F"
            if element.get(key) == "integer":
                return str(int(value))
            return str(value)

        attributes = "".join(
            f", {key} = {render(key, value)}" for key, value in parameters.items()
        )
        return f"{sanitize_string(self.name)}: {etype}{attributes}\n"

    def to_bmad(self) -> str:
        """
        Generate a Bmad lattice element string.

        Returns
        -------
        str
            String representation of the element for Bmad
        """
        return self._format_bmad()

    def bmad_attributes(self) -> Dict[str, Any]:
        """
        The attributes the last :meth:`to_bmad` call wrote, so that two exports
        of one element can be compared on the values that reached the file.
        """
        return dict((self.__pydantic_private__ or {}).get("_bmad_written", {}))

    def to_pals(self) -> Dict[str, Any]:
        """
        Generate the PALS facility entry for this element.

        Returns
        -------
        dict
            ``{name: body}``, where the body holds the element's PALS ``kind``,
            its ``length`` and its parameter groups.
        """
        self.start_write()
        return {self.name: pals_element_body(self)}

    def _write_astra_dictionary(self, d: dict, n: int | None = 1) -> str:
        """
        Generates a string representation of the object's properties in the ASTRA format.

        Parameters
        ----------
        d: dict
            A dictionary containing the properties of the object to be formatted.
        n: int, optional
            An optional integer to specify the index for ASTRA objects. Default is 1.

        Returns
        -------
        str
            A formatted string representing the object's properties in ASTRA format.
        """
        output = ""
        for k, v in list(d.items()):
            if check_value(self, v) is not None:
                if "type" in v and v["type"] == "list":
                    for i, l in enumerate(check_value(self, v)):
                        if n is not None:
                            param_string = f"{k}({i + 1!s},{n!s}) = {l!s}, "
                        else:
                            param_string = f"{k} = {l!s}\n"
                        if len((output + param_string).splitlines()[-1]) > 70:
                            output += "\n"
                        output += param_string
                elif "type" in v and v["type"] == "array":
                    if n is not None:
                        param_string = f"{k}({n!s}) = ("
                    else:
                        param_string = f"{k} = ("
                    for i, l in enumerate(check_value(self, v)):
                        param_string += f"{l!s}, "
                        if len((output + param_string).splitlines()[-1]) > 70:
                            output += "\n"
                    output += f"{param_string[:-2]}),\n"
                elif "type" in v and v["type"] == "not_zero":
                    if abs(check_value(self, v)) > 0:
                        if n is not None:
                            param_string = f"{k}({n!s}) = {check_value(self, v)!s}, "
                        else:
                            param_string = f"{k} = {check_value(self, v)!s},\n"
                        if len((output + param_string).splitlines()[-1]) > 70:
                            output += "\n"
                        output += param_string
                else:
                    if n is not None:
                        param_string = f"{k}({n!s}) = {check_value(self, v)!s}, "
                    else:
                        param_string = f"{k} = {check_value(self, v)!s},\n"
                    if len((output + param_string).splitlines()[-1]) > 70:
                        output += "\n"
                    output += param_string
        return f"{output[:-2]}\n"

    @computed_field
    @property
    def length(self) -> float:
        leng = self.physical.length
        if leng == 0:
            try:
                return self.magnetic.length
            except Exception:
                return leng
        return leng

    @computed_field
    @property
    def dx(self) -> float:
        return self.physical.error.position.x

    @computed_field
    @property
    def dy(self) -> float:
        return self.physical.error.position.y

    @computed_field
    @property
    def dz(self) -> float:
        return self.physical.error.position.z

    @computed_field
    @property
    def x_rot(self) -> float:
        """Design rotation in the x-plane, i.e. about the **y** axis [rad]."""
        return self.physical.rotation.theta

    @computed_field
    @property
    def y_rot(self) -> float:
        """Design rotation in the y-plane, i.e. about the **x** axis [rad]."""
        return self.physical.rotation.phi

    @computed_field
    @property
    def z_rot(self) -> float:
        """Design roll, about the longitudinal (z) axis [rad]."""
        return self.physical.rotation.psi

    @computed_field
    @property
    def dx_rot(self) -> float:
        """Alignment error in the x-plane, i.e. about the **y** axis [rad]."""
        return self.physical.error.rotation.theta

    @computed_field
    @property
    def dy_rot(self) -> float:
        """Alignment error in the y-plane, i.e. about the **x** axis [rad]."""
        return self.physical.error.rotation.phi

    @computed_field
    @property
    def dz_rot(self) -> float:
        """Roll error, about the longitudinal (z) axis [rad]."""
        return self.physical.error.rotation.psi

    @property
    def roll(self) -> float:
        """Total roll [rad]: the magnet's ``tilt`` plus :attr:`dz_rot`."""
        tilt = getattr(getattr(self, "magnetic", None), "tilt", 0.0) or 0.0
        return float(self.resolve(tilt)) + self.dz_rot

    def madx_alignment(self, s: float | None = None) -> Dict[str, float]:
        """
        MAD-X ``EALIGN`` terms for the alignment errors. MAD-X pivots about
        the entrance, in a bend's entrance frame before its tilt; after
        ``MAKETHIN``, about each slice at ``s`` from the centre. A roll error
        goes into ``tilt`` except on a bend.
        """
        errors = self._misalignment()
        if not any(errors.values()):
            return {}
        curved = self._curved
        if (
            not curved
            and hasattr(getattr(self, "magnetic", None), "tilt")
            and "tilt" in elements_madx[self._convert_type_madx(self.hardware_type)]
        ):
            errors["dz_rot"] = 0.0
        length = self.physical.length or 0.0
        angle = float(self.resolve(self.magnetic.KnL(0))) if curved else 0.0
        offset, rotation = to_frame(
            errors,
            *arc_point(length, angle, -length / 2 if s is None else s),
            tilt=self.roll - self.dz_rot if curved else 0.0,
            rolled=False,
            chord=sagitta(length, angle),
        )
        terms = {
            "dx": offset[0],
            "dy": offset[1],
            "ds": offset[2],
            "dtheta": rotation[1],
            "dphi": -rotation[0],
            "dpsi": rotation[2],
        }
        return {key: float(value) for key, value in terms.items() if value}

    def ocelot_alignment(self) -> tuple | None:
        """
        ``(B in, B out)``, the constant terms of the maps into and out of the
        element's frame for its yaw and pitch, which OCELOT elements cannot take;
        to first order, about the centre. None without either. The offsets and roll
        go on the element itself.
        """
        if not (self.dx_rot or self.dy_rot):
            return None
        curved = self._curved
        length = self.physical.length or 0.0
        angle = float(self.resolve(self.magnetic.KnL(0))) if curved else 0.0
        errors = {"dx_rot": self.dx_rot, "dy_rot": self.dy_rot}
        ends = []
        for s in (-length / 2, length / 2):
            offset, rotation = to_frame(
                errors,
                *arc_point(length, angle, s),
                tilt=self.roll - self.dz_rot if curved else 0.0,
                rolled=False,
                chord=sagitta(length, angle),
            )
            ends.append(
                np.array([offset[0], rotation[1], offset[1], -rotation[0], 0.0, 0.0])
            )
        return -ends[0], ends[1]

    @property
    def _curved(self) -> bool:
        """A bend, whose ``tilt`` every code takes as a roll of the reference
        frame, so its roll error cannot be folded into it."""
        return self.hardware_type == "Dipole" and bool(self.magnetic.KnL(0))

    def _astra_rotation(self, plane: str) -> float:
        """The total design-plus-error rotation for one plane, in ASTRA's
        sense; about z, that includes the magnet's ``tilt``."""
        sign = _ASTRA_ROTATION_SIGN[plane]
        error = self.roll if plane == "z" else getattr(self, f"d{plane}_rot")
        return sign * (getattr(self, f"{plane}_rot") + error)

    def get_field_reference_position(self, if_none: str = "start") -> np.ndarray:
        """
        Returns the position of the field reference point based on the `field_reference_position` attribute.

        Returns
        -------
        list
            The position of the field reference point, which can be 'start', 'middle', or 'end'.
            If `field_reference_position` is not set, it defaults to the start position.

        Raises
        ------
        ValueError
            If `field_reference_position` is set to an invalid value that is not 'start', 'middle', or 'end'.
        """
        if self.simulation.field_reference_position is not None:
            try:
                return np.array(
                    list(
                        getattr(
                            self.physical,
                            self.simulation.field_reference_position.lower(),
                        )
                        .model_dump()
                        .values()
                    )
                )
            except AttributeError:
                if self.verbose:
                    warn(
                        f"field_reference_position should be (start/middle/end) not {self.simulation.field_reference_position}; returning start"
                    )
        else:
            try:
                return np.array(
                    list(getattr(self.physical, if_none.lower()).model_dump().values())
                )
            except AttributeError:
                return np.array(list(self.physical.start.model_dump().values()))
        return np.array(list(self.physical.start.model_dump().values()))

    def update_field_definition(self) -> None:
        """
        Updates the field definitions to allow for the relative sub-directory location
        """
        if hasattr(self, "simulation"):
            if (
                hasattr(self.simulation, "field_definition")
                and self.simulation.field_definition is not None
                and isinstance(self.simulation.field_definition, str)
            ):
                field_kwargs = {
                    "filename": expand_substitution(
                        self,
                        self.simulation.field_definition,
                        self.master_lattice,
                    ),
                }
                if "cavity" in self.hardware_type.lower():
                    field_kwargs.update(
                        {
                            "frequency": self.cavity.frequency,
                            "cavity_type": self.cavity.structure_type,
                            "n_cells": self.cavity.n_cells,
                        }
                    )
                try:
                    self.simulation.field_definition = FieldMap(**field_kwargs)
                except Exception:
                    raise Exception(
                        f"Setting field definition on {self.name} failed: {field_kwargs}"
                    )
            if (
                hasattr(self.simulation, "wakefield_definition")
                and self.simulation.wakefield_definition is not None
                and isinstance(self.simulation.wakefield_definition, str)
            ):
                if hasattr(self, "cavity"):
                    additional = {}
                    if hasattr(self.cavity, "frequency"):
                        additional.update({"frequency": self.cavity.frequency})
                    if hasattr(self.cavity, "structure_type"):
                        additional.update(
                            {"structure_Type": self.cavity.structure_type}
                        )
                    self.simulation.wakefield_definition = FieldMap(
                        filename=expand_substitution(
                            self,
                            self.simulation.wakefield_definition,
                            self.master_lattice,
                        ),
                        n_cells=self.cavity.n_cells,
                        **additional,
                    )
                else:
                    self.simulation.wakefield_definition = FieldMap(
                        filename=expand_substitution(
                            self,
                            self.simulation.wakefield_definition,
                            self.master_lattice,
                        ),
                    )
        laser = getattr(self, "laser", None)
        if laser is not None and isinstance(laser.field_definition, str):
            laser.field_definition = FieldMap(
                filename=expand_substitution(
                    self, laser.field_definition, self.master_lattice
                ),
                field_type="LaserTimeProfile",
            )

    def _wakefield_active(self) -> bool:
        """
        Whether this element should be written with its wakefield applied.

        False if wakefields have been switched off for the element, if no
        wakefield definition is set, or if the definition carries no usable
        data.

        Returns
        -------
        bool
            True if a usable wakefield is defined and enabled
        """
        if not getattr(self.simulation, "wakefield_enable", True):
            return False
        wake = getattr(self.simulation, "wakefield_definition", None)
        if wake is None or wake == "":
            return False
        if not isinstance(wake, str):
            # a field object: only usable if it has a longitudinal coordinate
            try:
                wake.z_values
            except Exception:
                return False
        return True

    @property
    def _reference_length(self) -> float | None:
        """
        Length of structure the wake table covers [m], if it says so and this element
        has a length to scale it by; a zero-length element applies it per cell.
        """
        if not self.physical.length:
            return None
        return getattr(self.simulation.wakefield_definition, "reference_length", None) or None

    @property
    def wake_weight(self) -> float:
        """How many times the wake table is applied over this element: :func:`wake_weight`."""
        return wake_weight(self, self.simulation.wakefield_definition)

    def _bmad_sr_wake(self, parameters: Dict[str, Any]) -> Dict[str, Any]:
        """
        Add this element's short-range wake to its Bmad parameters, if it has one. Bmad
        takes a tabulated wake by ``call::`` and not inline.

        Parameters
        ----------
        parameters: Dict[str, Any]
            Bmad parameters for the element, modified in place

        Returns
        -------
        Dict[str, Any]
            The same parameters
        """
        if self._wakefield_active():
            cavity = getattr(self, "cavity", None)
            wake = self.generate_field_file_name(
                self.simulation.wakefield_definition,
                code="bmad",
                verbose=getattr(self, "verbose", True),
                cell_length=self.physical.length
                / (getattr(cavity, "n_cells", None) or 1),
            )
            if wake:
                parameters["sr_wake"] = f"call::{wake}"
        return parameters

    def generate_field_file_name(
        self, param: FieldMap, code: str, **kwargs
    ) -> str | None:
        """
        Generates a field file name for this element and tracking code.

        Parameters
        ----------
        param: field
            The :class:`~laura.translator.utils.fields.FieldMap` object for which the field file is being generated.
        code: str
            The tracking code for which the field file is being generated (e.g., 'elegant', 'ocelot').

        Returns
        -------
        str | None
            The name of the field file if it exists, otherwise None.
        """
        if hasattr(param, "filename"):
            self.make_directory()
            basename = (
                os.path.basename(param.filename).replace('"', "").replace("'", "")
            )
            efield_basename = os.path.abspath(
                os.path.join(
                    self.directory.replace("\\", "/"), basename.replace("\\", "/")
                )
            )
            filename = param.write_field_file(
                code=code, location=efield_basename, **kwargs
            )
            return os.path.basename(filename) if filename else None
        else:
            if param and self.verbose:
                warn(
                    f"param associated with {self.name} does not have a filename: {param}, it must be a `field` object"
                )
        return None

    @property
    def get_field_amplitude(self) -> float:
        """
        Returns the field amplitude of the element, scaled by `scale_field` if it exists.

        Returns
        -------
        float or None
            The field amplitude of the element, which is either scaled by `scale_field`
            or directly taken from `field_amplitude`.
            Returns None if `field_amplitude` is not defined

        """
        if hasattr(self, "magnetic"):
            if hasattr(self.magnetic, "fields"):
                if hasattr(self.magnetic.fields, "S0L"):
                    # Resolve a functional definition to its number before substitution.
                    s0l = self.resolve(self.magnetic.fields.S0L)
                    if type(self.simulation.scale_field) in [int, float]:
                        return float(self.scale_field) * float(
                            expand_substitution(self, s0l, self.master_lattice)
                        )
                    else:
                        return float(
                            expand_substitution(self, s0l, self.master_lattice)
                        )
                return 0.0
            return 0.0
        return 0.0

    def make_directory(self) -> None:
        if not os.path.isdir(self.directory):
            os.makedirs(self.directory)
