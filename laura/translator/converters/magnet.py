import re
from copy import deepcopy
from functools import cache
from typing import ClassVar, Dict, Optional, Union
from warnings import warn

import numpy as np
from pydantic import computed_field, field_validator, model_validator

from laura.models.constants import speed_of_light, vacuum_permittivity
from laura.models.laser import LaserElement
from laura.models.magnetic import (
    CombinedCorrectorMagnet,
    CombinedSolenoidQuadrupoleMagnet,
    CorrectorMagnet,
    DipoleMagnet,
    MagneticElement,
    NonLinearLensMagnet,
    SolenoidMagnet,
    WigglerMagnet,
)
from laura.models.simulation import MagnetSimulationElement
from laura.translator.utils.fields import FieldMap
from laura.translator.utils.fields.field_parameter import FieldParameter
from laura.translator.utils.units import UnitValue

from ..converters import (
    elements_genesis,
    elements_madx,
    elements_opal,
    keyword_conversion_rules_elegant,
)
from ..utils.functions import (
    _rotation_matrix,
    expand_substitution,
    sanitize_string,
)
from .base import BaseElementTranslator, elegant_line
from .codes.gpt import GptCcs
from .codes.slipstream import SlipstreamElement

GPT_HARD_EDGE_B1 = 300.0

MAP_SOLENOID_RADIUS = {"astra": 0.001, "opal": 0.005, "gpt": 0.001, "rftrack": 0.001, "warpx": 0.005}
"""Least current-sheet radius, as a fraction of its length, of a solenoid without a field
map; unless ``coil_radius`` is larger, the radius used. It departs from a hard edge by about
half of it. Below it the code's own numerics depart by more: ASTRA's (first order) at 0.0005,
OPAL's (Fourier rebuild, third order) at 0.002-0.003; GPT showed none down to 0.0005, and
RF-Track loses every particle at R = 0. WarpX takes OPAL's: its map is a Fourier series too
(:mod:`~laura.translator.utils.fields.onaxis`)."""


def solenoid_sheet_radius(magnetic, length: float, code: str) -> float:
    """``magnetic.coil_radius``, at least ``code``'s :data:`MAP_SOLENOID_RADIUS` of ``length``."""
    return max(
        getattr(magnetic, "coil_radius", None) or 0.0,
        MAP_SOLENOID_RADIUS[code] * length,
    )


BEND_ANGLE_PER_KICK = 0.01
"""Largest angle [rad] one integration step of a bend may turn through when
``n_kicks`` is left unset. """

BEND_PATH_ERROR = 1e-10
"""Largest relative on-axis path error a gradient bend may carry when
``n_kicks`` is left unset. """


def add(x, y):
    return x + y


_ORDINALS = {1: "First", 2: "Second", 3: "Third"}


def _k_field(order: int):
    """The normalised strength ``k<order>`` as a computed field."""

    def k(self) -> float:
        return self._normalised_strength(order)

    k.__doc__ = f"""
        {_ORDINALS[order]}-order magnetic strength `element.KnL({order}) / element.magnetic.length`

        Returns
        -------
        float:
            k{order}
        """
    return computed_field(property(k))


def _kl_property(order: int) -> property:
    """The integrated strength ``k<order>l``, settable onto the normal multipole."""

    def kl(self) -> float:
        return self.magnetic.KnL(order)

    def set_kl(self, value: float) -> None:
        getattr(self.magnetic.multipoles, f"K{order}L").normal = value

    kl.__doc__ = f"""
        {_ORDINALS[order]}-order normalized magnetic strength `element.KnL({order})`

        Returns
        -------
        float:
            k{order}l
        """
    return property(kl, set_kl)


def _dk_field(order: int):
    """The strength error ``dk<order>``; currently always zero."""

    def dk(self) -> float:
        return 0.0

    dk.__doc__ = f"""
        Error in {_ORDINALS[order].lower()}-order magnetic strength

        Currently returns zero...
        # TODO relate these to ``systematic_multipoles`` and ``random_multipoles``

        Returns
        -------
        float:
            dk{order}
        """
    return computed_field(property(dk))


class MultipoleStrengthTranslator(BaseElementTranslator):
    """
    Base translator for magnets exposing the normalised (``k1``-``k3``),
    integrated (``k1l``-``k3l``) and error (``dk1``-``dk3``) strengths.

    Subclasses declare the fields themselves, so that they keep their place
    among the subclass's own computed fields in :meth:`full_dump`.
    """

    _warn_zero_length: ClassVar[bool] = False
    """Warn when a zero-length magnet falls back to ``k<n> = k<n>l``."""

    def _normalised_strength(self, order: int) -> float:
        """``KnL(order) / length``, or ``KnL(order)`` for a zero-length magnet."""
        try:
            return self.magnetic.KnL(order) / self.magnetic.length
        except ZeroDivisionError:
            if self._warn_zero_length and self.verbose:
                warn(f"Magnet has zero length; returning k{order} = k{order}l")
            return self.magnetic.KnL(order)

    def to_madx(self, at: float | None = None) -> str:
        """
        MAD-X ignores a zero-length quadrupole, sextupole or bend, so a thin
        magnet is written as a ``multipole``. A thick one adds its skew
        ``k<n>s``, which no keyword rule carries.
        """
        multipoles = self.magnetic.multipoles
        length = self.resolve(self.magnetic.length) or 0.0
        if length:
            allowed = elements_madx[self._convert_type_madx(self.hardware_type)]
            string = super().to_madx()[: -len(";\n")]
            for order in (1, 2, 3):
                skew = self.resolve(multipoles.skew(order)) or 0.0
                if skew and f"k{order}s" in allowed:
                    string += f", k{order}s = {skew / length}"
        else:
            self.start_write()
            knl, ksl = (
                [self.resolve(part(order)) or 0.0 for order in range(5)]
                for part in (multipoles.normal, multipoles.skew)
            )
            string = f"{sanitize_string(self.name)}: multipole"
            for key, values in (("knl", knl), ("ksl", ksl)):
                while values and not values[-1]:
                    values.pop()
                if values:
                    string += f", {key} = {{{', '.join(map(str, values))}}}"
            tilt = self.resolve(self.magnetic.tilt) or 0.0
            if tilt:
                string += f", tilt = {tilt}"
        if at is not None:
            string += f", at = {at}"
        return string + ";\n"


class MagnetTranslator(MultipoleStrengthTranslator):
    """
    Base translator class for converting a :class:`~laura.models.element.Magnet` element instance into a string or
    object that can be understood by various simulation codes.
    """

    magnetic: MagneticElement
    """Magnetic element class."""

    simulation: MagnetSimulationElement
    """Magnet simulation class."""

    @model_validator(mode="before")
    @classmethod
    def preserve_combined_solenoid_quadrupole(cls, data):
        if (
            isinstance(data, dict)
            and data.get("hardware_type") == "CombinedSolenoidQuadrupole"
            and isinstance(data.get("magnetic"), dict)
        ):
            data = dict(data)
            data["magnetic"] = CombinedSolenoidQuadrupoleMagnet(**data["magnetic"])
        return data

    k1 = _k_field(1)
    k2 = _k_field(2)
    k3 = _k_field(3)
    k1l = _kl_property(1)
    k2l = _kl_property(2)
    k3l = _kl_property(3)
    dk1 = _dk_field(1)
    dk2 = _dk_field(2)
    dk3 = _dk_field(3)

    def to_bmad(self) -> str:
        """
        Generate a Bmad magnet element.

        Returns
        -------
        str
            String representation of the element for Bmad
        """
        self.start_write()
        if self.hardware_type != "CombinedSolenoidQuadrupole":
            parameters = self._bmad_parameters()
            if self.hardware_type == "Quadrupole":
                self._add_bmad_magnetic_field(
                    parameters,
                    field_scale=self.magnetic.gradient,
                    kind="a" if self.magnetic.skew else "b",
                    n=2,
                    strength_key="k1",
                )
            return self._format_bmad(parameters=parameters)
        parameters = self._bmad_parameters()
        parameters.pop("ks", None)
        # `S0L` is the integrated field [T*m], so tesla rather than Bmad's normalised `ks`
        parameters["bs_field"] = SolenoidTranslator._field(self)
        return self._format_bmad(parameters=parameters)

    def _add_bmad_magnetic_field(
        self,
        parameters: dict,
        *,
        field_scale,
        kind: str,
        n: int,
        strength_key: str,
    ) -> None:
        definition = getattr(self.simulation, "field_definition", None)
        if not isinstance(definition, FieldMap):
            return
        filename = self.generate_field_file_name(
            definition,
            code="bmad",
            field_scale=field_scale,
            kind=kind,
            n=n,
            verbose=getattr(self, "verbose", True),
        )
        if filename:
            parameters.pop(strength_key, None)
            parameters["field_calc"] = "fieldmap"
            parameters["gen_gradients"] = f"call::{filename}"

    def to_astra(self, n: int = 0, **kwargs: dict) -> str:
        """
        Writes the quadrupole element string for ASTRA;
        calls :func:`~_write_astra_quadrupole`.

        Note that in astra `Q_xrot` means a rotation about the y-axis and vice versa.

        Parameters
        ----------
        n: int
            Quad index

        Returns
        -------
        str or None
            String representation of the element for ASTRA, or None if quadrupole strength is zero
        """
        self.start_write()
        if self.hardware_type.lower() == "quadrupole":
            return self._write_astra_quadrupole(n, **kwargs)
        else:
            if self.verbose:
                warn(
                    f"Element type {self.hardware_type} of {self.name} not supported by ASTRA"
                )
            return ""

    def to_csrtrack(self, n: int = 0, **kwargs) -> str:
        """
        Writes the quadrupole element string for CSRTrack;
        calls :func:`_write_csrtrack_quadrupole`.

        Parameters
        ----------
        n: int
            Quad index

        Returns
        -------
        str
            String representation of the element for CSRTrack
        """
        self.start_write()
        if self.hardware_type.lower() == "quadrupole":
            return self._write_csrtrack_quadrupole(n)
        else:
            if self.verbose:
                warn(
                    f"Element type {self.hardware_type} of {self.name} not supported by CSRTrack"
                )
            return ""

    def _write_astra_quadrupole(self, n: int = 0, **kwargs: dict) -> str:
        """
        Writes the quadrupole element string for ASTRA.

        Parameters
        ----------
        n: int
            Quad index

        Returns
        -------
        str
            String representation of the element for ASTRA
        """
        field_ref_pos = self.get_field_reference_position(if_none="middle")
        astradict = {
            "Q_pos": {"value": field_ref_pos[2] + self.dz, "default": 0},
            "Q_xoff": {
                "value": field_ref_pos[0] + self.dx,
                "default": 0,
                "type": "not_zero",
            },
            "Q_yoff": {
                "value": field_ref_pos[1] + self.dy,
                "default": None,
                "type": "not_zero",
            },
            "Q_xrot": {
                "value": self._astra_rotation("x"),
                "default": None,
                "type": "not_zero",
            },
            "Q_yrot": {
                "value": self._astra_rotation("y"),
                "default": None,
                "type": "not_zero",
            },
            "Q_zrot": {
                "value": self._astra_rotation("z"),
                "default": None,
                "type": "not_zero",
            },
            "Q_smooth": {"value": self.simulation.smooth, "default": 2},
            "Q_bore": {
                "value": self.magnetic.bore,
                "default": 0.037,
                "type": "not_zero",
            },
            "Q_noscale": {"value": bool(self.simulation.scale_field)},
        }
        dict_ready = False
        if self.simulation.field_definition and self.magnetic.gradient is not None:
            field_file_name = self.generate_field_file_name(
                self.simulation.field_definition, code="astra"
            )
            astradict.update(
                {
                    "Q_type": {"value": f"'{field_file_name}'", "default": None},
                    "q_grad": {
                        "value": self.magnetic.gradient,
                        "default": None,
                    },
                }
            )
            dict_ready = True
        elif abs(self.k1 + self.dk1) > 0:
            astradict.update(
                {
                    "Q_k": {"value": self.k1 + self.dk1, "default": 0},
                    "Q_length": {"value": self.magnetic.length, "default": 0},
                }
            )
            dict_ready = True
        if dict_ready:
            return self._write_astra_dictionary(astradict, n)
        else:
            return ""

    def _write_csrtrack_quadrupole(self, n: int) -> str:
        """
        Writes the quadrupole element string for CSRTrack.

        Parameters
        ----------
        n: int
            Quad index

        Returns
        -------
        str
            String representation of the element for CSRTrack
        """
        s_comment = (
            f"! quad{n} s={self.physical.s:.6f}\n"
            if self.physical.s is not None
            else ""
        )
        theta = self.physical.rotation.theta + self.physical.global_rotation.theta
        return (
            f"{s_comment}quadrupole{{\n"
            + self._csrtrack_position(self.physical.start, theta, f"quad{n}a")
            + f"properties{{strength={self.magnetic.KnL(1)!s}, alpha=0, horizontal_offset=0,vertical_offset=0}}\n"
            + self._csrtrack_position(self.physical.end, theta, f"quad{n}b")
            + "}\n"
        )

    def to_gpt(self, Brho: float = 0, charge_sign: int = -1, *args, **kwargs) -> str:
        """
        Write a string representation of the magnet for GPT

        #TODO correctors not currently implemented; need to make these `rectmagnet` and not change ccs

        Parameters
        ----------
        Brho: float
            Magnetic rigidity.
        charge_sign: int
            Sign of particle charge

        Returns
        -------
        str
            String representation of the magnet for GPT.
        """
        self.start_write()
        if "corrector" in self.hardware_type.lower():
            return ""
        if self.hardware_type.lower() not in ("quadrupole", "sextupole", "octupole"):
            warn(f"GPT has no {self.hardware_type}; {self.name!r} is not written.")
            return ""
        # GPT "X" is minus Bmad's y_pitch, "Y" its x_pitch (GPT manual; not run)
        rotation = list(self.ccs.rotation)
        rotation[0] += self.dy_rot
        rotation[1] -= self.dx_rot
        rotation[2] += self.roll
        ccs_label, value_text = self.ccs.ccs_text(
            list(self.physical.middle.model_dump().values()),
            rotation,
            offset=(self.dx, self.dy, self.dz),
        )
        length = self.magnetic.length
        kn = self.magnetic.KnL() / length if length else self.magnetic.KnL()
        if self.hardware_type.lower() == "sextupole":
            kn = kn / 2
        if self.hardware_type.lower() == "octupole":
            aperture = self.aperture
            bore = max(
                (
                    aperture.radius or 0,
                    aperture.horizontal_size or 0,
                    aperture.vertical_size or 0,
                )
                if aperture
                else (0,)
            )
            b1 = min(GPT_HARD_EDGE_B1, np.pi / bore) if bore else GPT_HARD_EDGE_B1
            octupole = charge_sign * Brho * kn / 6
            return (
                f'Bmultipole("{self.ccs.name}", {ccs_label}, {value_text}, {length!s}, '
                f"0, 0, 0, 0, 0, 0, 0, 0, 0, {octupole!s}, 0, {b1!s});\n"
            )
        output = f'{self.hardware_type.lower()!s}("{self.ccs.name}", {ccs_label}, {value_text}, {length!s}, {charge_sign * Brho * kn!s});\n'
        return output

    def to_slipstream(self) -> SlipstreamElement:
        """
        ``slipstream`` record: ``k1``/``k2`` from this element's own already-
        computed ``computed_field`` properties -- the same numbers
        ``to_astra()``/``to_elegant()`` use, just not stringified.
        ``grad_t_per_m`` is ``magnetic.gradient``, a real field-gradient value
        -- only meaningfully set for a *profile*-type quadrupole (ASTRA's
        ``Q_type=...data...``, see ``_write_astra_quadrupole``); a "standard"
        quad's real gradient needs a reference momentum to derive from
        ``k1`` (``grad = k1 * Brho``), which isn't known at lattice-
        construction time -- ``Injector.from_astra`` itself has the identical
        limitation (warns and skips ``Q_K`` given without ``Q_grad``), not a
        gap specific to this exporter.

        ``z_m`` uses ``get_field_reference_position(if_none="middle")`` --
        the *center*, matching ``_write_astra_quadrupole``'s own default and
        ``Injector.Quadrupole.z_m``'s own documented contract ("the magnet's
        own center, not its start") -- not exercised by CLARA's real
        injector (no quadrupoles there) but kept consistent with
        ``SolenoidTranslator``/``RFCavityTranslator.to_slipstream()``'s
        identical fix rather than left as the wrong default untested.

        Returns
        -------
        SlipstreamElement
        """
        field_ref_pos = self.get_field_reference_position(if_none="middle")
        return SlipstreamElement(
            name=self.name,
            hardware_type=self.hardware_type,
            length=self.physical.length,
            z_m=float(field_ref_pos[2]) + self.dz,
            k1=self.k1,
            k2=self.k2,
            grad_t_per_m=self.magnetic.gradient
            if self.magnetic.gradient is not None
            else 0.0,
        )


class DipoleTranslator(MultipoleStrengthTranslator):
    """
    Translator class for converting a :class:`~laura.models.element.Dipole` element instance into a string or
    object that can be understood by various simulation codes.
    """

    magnetic: DipoleMagnet
    """Dipole element class."""

    _warn_zero_length: ClassVar[bool] = True

    simulation: MagnetSimulationElement
    """Magnet simulation class."""

    k1 = _k_field(1)
    k2 = _k_field(2)
    k3 = _k_field(3)
    k1l = _kl_property(1)
    k2l = _kl_property(2)
    k3l = _kl_property(3)
    dk1 = _dk_field(1)
    dk2 = _dk_field(2)
    dk3 = _dk_field(3)

    @computed_field
    @property
    def angle(self) -> float:
        """
        Bending angle of the dipole.

        Returns
        -------
        float:
            `element.magnetic.KnL(0)`
        """
        return self.magnetic.KnL(0)

    def _convert_type_elegant(self, etype: str) -> str:
        """``CSRCSBEND`` only when CSR is on, else ``CSBEND``, as
        :meth:`~laura.translator.converters.drift.DriftTranslator.to_elegant`
        chooses ``CSRDRIFT``."""
        converted = super()._convert_type_elegant(etype)
        if converted == "csrcsbend" and not self.simulation.csr_enable:
            return "csbend"
        return converted

    @property
    def fringe_order(self) -> int:
        """``simulation.edge_order``, or 2 when the lattice left it unset."""
        return self.simulation.edge_order or 2

    @property
    def kick_count(self) -> int:
        """``simulation.n_kicks`` if the lattice set it; otherwise enough
        steps that none turns through more than :data:`BEND_ANGLE_PER_KICK`
        and a gradient bend's path is within :data:`BEND_PATH_ERROR`, and
        never fewer than the schema default."""
        default = self.simulation.n_kicks
        if "n_kicks" in self.simulation.model_fields_set:
            return default
        try:
            angle = abs(float(self.resolve(self.angle)))
            length = abs(float(self.resolve(self.magnetic.length)))
            k1l = abs(float(self.resolve(self.magnetic.KnL(1))))
        except (TypeError, ValueError):
            return default
        path_steps = (0.1 * k1l * length * angle**2 / BEND_PATH_ERROR) ** 0.25
        return max(
            default,
            int(np.ceil(angle / BEND_ANGLE_PER_KICK)),
            int(np.ceil(path_steps)),
        )

    def full_dump(self, resolve: bool = True) -> dict:
        """Write :attr:`fringe_order` and :attr:`kick_count` explicitly, so no
        code falls back on its own default."""
        data = super().full_dump(resolve=resolve)
        data["simulation_n_kicks"] = self.kick_count
        data["simulation_edge_order"] = self.fringe_order
        if self.fringe_order == 2:
            for face in ("simulation_edge1_effects", "simulation_edge2_effects"):
                if data.get(face) in (None, 1):
                    data[face] = 3
        if self.fringe_order == 1 and not data.get("simulation_fringe_model"):
            data["simulation_fringe_model"] = "linear_edge"
        return data

    def _warn_second_order_only(self, code: str) -> None:
        if self.simulation.edge_order == 1:
            warn(
                f"{self.name}: edge_order = 1, but {code} always models the "
                "second-order edge terms, so it will not match the other codes."
            )

    def to_madx(self, at: float | None = None) -> str:
        self._warn_second_order_only("MAD-X")
        return super().to_madx(at=at)

    def to_ocelot(self) -> object:
        self._warn_second_order_only("Ocelot (SecondTM)")
        return super().to_ocelot()

    def to_bmad(self) -> str:
        """
        Generate a Bmad dipole element.

        A zero-length dipole that bends is a thin bend: Bmad refuses a
        zero-length ``sbend`` that bends, so it is written as a ``multipole``
        whose ``k0l`` bends the reference orbit, which moves the floor frame.

        Returns
        -------
        str
            String representation of the element for Bmad
        """
        if self.length:
            return super().to_bmad()
        multipoles = self.magnetic.multipoles
        roll = self.resolve(self.magnetic.tilt or 0.0) or 0.0
        parameters = {}
        for order in range(5):
            normal = self.resolve(multipoles.normal(order)) or 0.0
            skew = self.resolve(multipoles.skew(order)) or 0.0
            if not skew:
                strength, tilt = normal, 0.0
            elif not normal:
                strength, tilt = -skew, np.pi / (2 * (order + 1))
            else:
                strength = float(np.hypot(normal, skew))
                tilt = -float(np.arctan2(skew, normal)) / (order + 1)
            tilt += roll
            if strength:
                parameters[f"k{order}l"] = strength
                if tilt:
                    parameters[f"t{order}"] = tilt
        if "k0l" not in parameters:
            return super().to_bmad()
        parameters["k0l_status"] = "bends_reference"
        return self._format_bmad("multipole", parameters)

    def to_astra(self, n: int = 0, **kwargs: dict) -> str:
        """
        Writes the dipole element string for ASTRA;
        calls :func:`~_write_astra_dipole`.

        Note that in astra `Q_xrot` means a rotation about the y-axis and vice versa.

        Parameters
        ----------
        n: int
            Dipole index

        Returns
        -------
        str or None
            String representation of the element for ASTRA, or None if dipole strength is zero
        """
        self.start_write()
        return self._write_astra_dipole(n, **kwargs)

    def _write_astra_dipole(self, n: int = 0, **kwargs: dict) -> str:
        """
        Writes the dipole element string for ASTRA.

        Parameters
        ----------
        n: int
            Dipole index

        Returns
        -------
        str or None
            String representation of the element for ASTRA, or None if dipole strength is zero
        """
        field_strength = 0
        if "momentum" in kwargs:
            field_strength = self.magnetic.field_strength(kwargs["momentum"])
        if field_strength > 0 or abs(self.magnetic.rho) > 0:
            corners = self.corners
            params = {
                "D_Type": {
                    "value": f"'{self.magnetic.plane}'",
                    "default": "'horizontal'",
                },
                "D_Gap": {
                    "type": "list",
                    "value": [self.magnetic.gap, self.magnetic.gap],
                    "default": [0.0001, 0.0001],
                },
                "D1": {"type": "array", "value": [corners[3][0], corners[3][2]]},
                "D3": {"type": "array", "value": [corners[2][0], corners[2][2]]},
                "D4": {"type": "array", "value": [corners[1][0], corners[1][2]]},
                "D2": {"type": "array", "value": [corners[0][0], corners[0][2]]},
                "D_zrot": {"value": self._astra_rotation("z"), "default": 0},
            }
            if field_strength > 0 or not abs(self.magnetic.rho) > 0:
                params["D_strength"] = {
                    "value": field_strength,
                    "default": 1e6,
                }
            else:
                params["D_radius"] = {"value": 1 * self.magnetic.rho, "default": 1e6}
            return self._write_astra_dictionary(params, n)
        else:
            return ""

    @property
    def corners(self) -> list[np.ndarray]:
        """
        Get the corner positions of the dipole for ASTRA.

        Returns
        -------
        np.ndarray
            Dipole corner positions
        """
        corners = [0, 0, 0, 0]
        rotation = self.physical.global_rotation.theta
        theta = self.e1 + rotation
        corners[0] = np.array(
            list(
                map(
                    add,
                    np.transpose(
                        [getattr(self.physical.start, p) for p in ["x", "y", "z"]]
                    ),
                    np.dot(
                        [-self.magnetic.width * self.magnetic.length, 0, 0],
                        _rotation_matrix(theta),
                    ),
                )
            )
        )
        corners[3] = np.array(
            list(
                map(
                    add,
                    np.transpose(
                        [getattr(self.physical.start, p) for p in ["x", "y", "z"]]
                    ),
                    np.dot(
                        [self.magnetic.width * self.magnetic.length, 0, 0],
                        _rotation_matrix(theta),
                    ),
                )
            )
        )
        theta = self.magnetic.KnL(0) - self.e2 + rotation
        corners[1] = np.array(
            list(
                map(
                    add,
                    np.transpose(
                        [getattr(self.physical.end, p) for p in ["x", "y", "z"]]
                    ),
                    np.dot(
                        [-self.magnetic.width * self.magnetic.length, 0, 0],
                        _rotation_matrix(theta),
                    ),
                )
            )
        )
        corners[2] = np.array(
            list(
                map(
                    add,
                    np.transpose(
                        [getattr(self.physical.end, p) for p in ["x", "y", "z"]]
                    ),
                    np.dot(
                        [self.magnetic.width * self.magnetic.length, 0, 0],
                        _rotation_matrix(theta),
                    ),
                )
            )
        )
        return corners

    def _resolve_edge_angle(self, value):
        """
        Resolve a (possibly symbolic) edge angle to a number.

        A string may either reference the bend angle — any expression containing
        the reserved token ``angle`` (e.g. ``"angle"`` or ``"angle/2"``) — or name
        a functional definition. The resolved bend angle (``KnL(0)``) is used for
        the former.
        """
        if not isinstance(value, str):
            return value
        if "angle" in value:
            try:
                return eval(value, {}, {"angle": self.magnetic.KnL(0)})
            except Exception:
                warn(
                    f"Could not evaluate edge angle '{value}' for {self.name}; returning 0"
                )
                return 0
        return self.resolve(value)

    @computed_field
    @property
    def e1(self) -> float:
        """
        Get the dipole entrance edge angle; see :meth:`_resolve_edge_angle`.
        """
        return self._resolve_edge_angle(self.magnetic.entrance_edge_angle)

    @computed_field
    @property
    def e2(self) -> float:
        """
        Get the dipole exit edge angle; see :meth:`_resolve_edge_angle`.
        """
        return self._resolve_edge_angle(self.magnetic.exit_edge_angle)

    @property
    def intersect(self) -> float:
        angle = self.magnetic.KnL(0)
        return self.magnetic.length * np.tan(0.5 * angle) / angle

    def to_slipstream(self) -> SlipstreamElement:
        """
        ``slipstream`` record: ``angle``/``e1``/``e2`` from this element's own
        already-computed ``computed_field`` properties. LAURA has no
        equivalent of elegant's ``CSRCSBEND``-vs-plain-``CSBEND`` distinction
        (both are ASTRA-side/optics-only quantities) -- the CSR flag is left
        for the slipstream-side adapter to decide (see
        ``plans/LAURA_INTERFACE_PLAN.md``'s "Open items", ``slipstream`` repo).

        Returns
        -------
        SlipstreamElement
        """
        return SlipstreamElement(
            name=self.name,
            hardware_type=self.hardware_type,
            length=self.physical.length,
            z_m=self.physical.start.z,
            angle=self.angle,
            e1=self.e1,
            e2=self.e2,
        )

    def to_csrtrack(self, n: int = 0, **kwargs) -> str:
        """
        Writes the dipole element string for CSRTrack.

        Parameters
        ----------
        n: int
            Dipole index

        Returns
        -------
        str
            String representation of the element for CSRTrack
        """
        s_comment = (
            f"! dipole{n} s={self.physical.s:.6f}\n"
            if self.physical.s is not None
            else ""
        )
        theta = self.physical.rotation.theta + self.physical.global_rotation.theta
        return (
            f"{s_comment}dipole{{\n"
            + self._csrtrack_position(self.physical.start, theta - self.e1, f"d{n}a")
            + f"properties{{r={self.magnetic.rho!s}}}\n"
            + self._csrtrack_position(
                self.physical.end, theta - self.angle + self.e2, f"d{n}b"
            )
            + "}\n"
        )

    def to_gpt(self, Brho: float = 0.0, *args, **kwargs) -> str:
        """
        Write a string representation of the magnet for GPT

        Parameters
        ----------
        Brho: float
            Magnetic rigidity.

        Returns
        -------
        str
            String representation of the magnet for GPT.
        """
        self.start_write()
        field = 1.0 * self.magnetic.KnL(0) * Brho / self.magnetic.length
        if abs(field) > 0 and abs(self.rho) < 100:
            relpos, relrot = self.ccs.relative_position(
                list(self.physical.start.model_dump().values()),
                list(self.physical.global_rotation.model_dump().values()),
            )
            relpos = [relpos[0], relpos[1], relpos[2] + abs(self.intersect)]
            coord = self.ccs.gpt_coordinates(
                relpos, angle=self.magnetic.KnL(0), tilt=self.magnetic.tilt
            )
            new_ccs = self.new_ccs(self.ccs)
            fint = self._fringe_integrals()[0]
            if not fint or not self.magnetic.half_gap:
                b1 = GPT_HARD_EDGE_B1
            else:
                b1 = float(np.round(1.0 / (2 * self.magnetic.half_gap * fint), 2))
            dl = self.simulation.deltaL
            face_sign = -1.0 if self.magnetic.KnL(0) < 0 else 1.0
            e1 = face_sign * self.e1
            e2 = face_sign * self.e2
            """
            ccs( "wcs", 0, 0, startofdipole +  intersect1, Cos(theta), 0, -Sin(theta), 0, 1, 0, "bend1" ) ;
            sectormagnet( "wcs", "bend1", rho, field, e1, e2, 0., 100., 0 ) ;
            """
            output = f'ccs( "{self.ccs.name}", {coord}, "{new_ccs.name}");\n'
            output += f'sectormagnet("{self.ccs.name}", "{new_ccs.name}", {abs(self.magnetic.rho)!s}, {abs(field)!s}, {e1!s}, {e2!s}, {dl!s}, {b1!s}, 0);\n'
            self.ccs = deepcopy(new_ccs)
        else:
            output = ""
        return output

    def new_ccs(self, ccs: GptCcs) -> GptCcs:
        """
        Create a new GPT co-ordinate system based on the angle of the magnet.

        Parameters
        ----------
        ccs: :class:`~laura.translator.converters.codes.gpt.GptCcs`
            GPT co-ordinate system

        Returns
        -------
        :class:`~laura.translator.converters.codes.gpt.GptCcs`
            New GPT co-ordinate system.
        """
        if abs(self.magnetic.KnL(0)) > 0 and abs(self.magnetic.rho) < 100:
            number = str(int(ccs.name.split("_")[1]) + 1) if ccs.name != "wcs" else "1"
            name = f"ccs_{number}" if ccs.name != "wcs" else "ccs_1"
            return GptCcs(
                name=name,
                position=list(self.physical.end.model_dump().values()),
                rotation=list(
                    list(self.physical.global_rotation.model_dump().values())
                    + np.array([0, 0, -self.magnetic.KnL(0)])
                ),
                intersect=abs(self.intersect),
            )
        else:
            return ccs

    def to_opal(self, sval: float, designenergy: float | None = None) -> str:
        """
        Generates a string representation of the object's properties in the OPAL format.

        Parameters
        ----------
        sval: float
            S-position of the element
        designenergy: float, optional
            Beam energy at element in MeV

        Returns
        -------
        str
            A formatted string representing the object's properties in OPAL format.
        """
        self.start_write()
        etype = self._convert_type_opal(self.hardware_type)
        if self.e1 == self.e2:
            etype = "sbend"
        wholestring = f"{self.name.replace('-', '_')}: {etype}"
        if (
            etype.lower() == "drift"
            or self.physical.length == 0
            or self.magnetic.KnL(0) == 0
        ):
            return ""
        for key, value in self._dump_items(
            self._convert_keyword_opal,
            elements_opal[etype],
            overrides=self._opal_alignment(),
        ):
            if key in ("k1", "k2", "k3", "k4", "k5", "k6"):
                value = getattr(self, f"{key}l")
            wholestring += f", {key} = {self._flag(self._angle_token(value))}"
        if etype == "monitor":
            wholestring += f', OUTFN = "{self.name}_opal"'
        wholestring += f", DESIGNENERGY = {designenergy}"
        wholestring += f", ELEMEDGE = {sval}"
        wholestring += ', FMAPFN = "1DPROFILE1-DEFAULT";\n'
        return wholestring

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
                Beam particle charge sign; see
                :meth:`~laura.translator.converters.base.BaseElementTranslator.to_bdsim`.
        integrator_set: str, optional
                BDSIM ``integratorSet`` option; see
                :meth:`~laura.translator.converters.base.BaseElementTranslator.to_bdsim`.

        Returns
        -------
        object
            BDSIM object
        """
        from ..conversion_rules.codes import bdsim_conversion
        from ..utils.bdsim import magnet_frame_workaround

        # always an sbend: BDSIM's rbend takes the chord length and measures e1/e2
        # from the chord's normal, where LAURA's are sbend (MAD-X) values
        obj = bdsim_conversion.bdsim_conversion_rules[self.hardware_type]
        keywords = self._bdsim_keywords(obj, section_aperture)
        obj, keywords = magnet_frame_workaround(obj, keywords, integrator_set)
        return obj(
            **self._bdsim_charge_sign(obj, keywords, charge_sign, integrator_set)
        )


class DecapoleTranslator(MagnetTranslator):
    """
    Translator for a :class:`~laura.models.element.Decapole`.

    Only exists to give MAD-X, which has no ``DECAPOLE`` element, a faithful
    export: a thin ``MULTIPOLE`` carrying the integrated strengths in ``knl``
    (or ``ksl`` when the magnet is skew). Every other code has a decapole of its
    own and uses the inherited behaviour.
    """

    def to_madx(self, at: float = None) -> str:
        """
        Generates a MAD-X ``MULTIPOLE`` for this decapole.

        MAD-X's ``MULTIPOLE`` is a thin lens: the physical length is carried by
        ``lrad`` (used for the synchrotron-radiation calculation) rather than
        ``l``. Strengths are the integrated ``KnL`` values, dipole through
        decapole, so the decapole term lands in the fifth slot.

        Parameters
        ----------
        at: float, optional
            S-position at which to place the element inside a MAD-X ``SEQUENCE``;
            see :meth:`~laura.translator.converters.base.BaseElementTranslator.to_madx`.

        Returns
        -------
        str
            String representation of the element for MAD-X
        """
        self.start_write()
        string = sanitize_string(self.name) + ": multipole"
        if self.magnetic.length:
            string += f", lrad = {self.magnetic.length}"
        strengths = [self.magnetic.KnL(order) for order in range(5)]
        keyword = "ksl" if getattr(self.magnetic, "skew", False) else "knl"
        string += f", {keyword} = {{{', '.join(str(v) for v in strengths)}}}"
        if self.roll:
            string += f", tilt = {self.roll}"
        if at is not None:
            string += f", at = {at}"
        return string + ";\n"


@cache
def ocelot_field_map_solenoid() -> type | None:
    """
    A ``Solenoid`` that :meth:`SectionLatticeTranslator.to_ocelot` has tracked by
    ``RungeKuttaOcelotTM`` through its ``mag_field``, as an Ocelot lattice picks a map
    per element class; None before Ocelot 26, which has neither (SIMBA <= 0.7.2 pins
    ocelot-desy 25.06).
    """
    from ocelot.cpbd.elements import Solenoid
    from ocelot.cpbd.transformations import runge_kutta

    if not hasattr(runge_kutta, "RungeKuttaOcelotTM"):
        return None

    # named so a saved lattice file writes it as the hard-edge Solenoid it holds
    return type("Solenoid", (Solenoid,), {"__doc__": "A Solenoid tracked through its mag_field."})


class SolenoidTranslator(BaseElementTranslator):
    """
    Translator class for converting a :class:`~laura.models.element.Solenoid` element instance into a string or
    object that can be understood by various simulation codes.
    """

    magnetic: SolenoidMagnet
    """Solenoid element class."""

    simulation: MagnetSimulationElement
    """Magnet simulation class."""

    Brho: Union[float, str] = 0.0
    """Rigidity ``p / q`` [T*m], negative for electrons, for the codes whose
    solenoid takes a normalised strength: they ignore the
    beam's charge, so its sign sets the sense of rotation. MAD-X also takes
    the name of a variable holding it."""

    def _field(self, scale: Union[float, str] = 1.0) -> Union[float, str]:
        """``S0L`` [T*m] over the length and ``scale``; the field [T] by default."""
        strength = self.magnetic.ks
        length = self.magnetic.length or 1.0
        if isinstance(scale, str):
            return f"{self._field()} / {scale}"
        if not self._resolve_functional and self.is_functional(strength):
            return f"({strength}) / {length * scale}"
        return self.resolve(strength) / (length * scale)

    def full_dump(self, resolve: bool = True) -> dict:
        data = super().full_dump(resolve=resolve)
        # an unset field-map scale would otherwise shadow ``field_amplitude``
        if not data.get("simulation_field_amplitude"):
            data.pop("simulation_field_amplitude", None)
        return data

    @computed_field
    @property
    def field_amplitude(self) -> Union[float, str]:
        """Field [T]."""
        return self._field()

    @computed_field
    @property
    def ks(self) -> Union[float, str, None]:
        """Normalised strength ``B / Brho`` [1/m], once ``Brho`` is known."""
        return self._field(self.Brho) if self.Brho else None

    def _check_rigidity(self, code: str) -> None:
        if not self.Brho and self.resolve(self.magnetic.ks):
            warn(
                f"{code} needs the rigidity (Brho) to normalise solenoid "
                f"{self.name!r}; its strength was not written."
            )

    def to_madx(self, at: float | None = None, Brho: Union[float, str] = 0.0) -> str:
        self.Brho = Brho or self.Brho
        self._check_rigidity("MAD-X")
        return super().to_madx(at=at)

    def to_xsuite(self, beam_length: int, Brho: float = 0.0, field_maps: bool = False) -> tuple | list:
        """A hard-edge ``UniformSolenoid``, or with ``field_maps`` its field map (:meth:`_xsuite_field_map`)."""
        self.Brho = Brho or self.Brho
        self._check_rigidity("Xsuite")
        pieces = self._xsuite_field_map() if field_maps else None
        return pieces or super().to_xsuite(beam_length)

    def _on_axis_map(self, code: str) -> tuple | None:
        """
        ``(z, bz)``: the on-axis field map (``simulation.field_definition``,
        ``1DMagnetoStatic``) placed from the field reference position, z from the
        element's entrance, and scaled to ``field_amplitude`` [T] at its peak. What
        runs past the element is warned of, as ``code`` cuts it off. None without one.
        """
        self.start_write()
        field = self.simulation.field_definition
        field_type = getattr(field, "field_type", None)
        field_type = field_type.decode() if isinstance(field_type, bytes) else field_type
        if field_type != "1DMagnetoStatic":
            return None
        length = self.physical.length
        offset = self.get_field_reference_position()[2] - np.asarray(self.physical.start.array)[2]
        z = np.asarray(field.z_values, dtype=float) + offset
        bz = np.asarray(field.Bz.value.val, dtype=float)
        bz = bz / np.abs(bz).max() * float(self.resolve(self.magnetic.field_amplitude))
        outside = (z < -1e-9) | (z > length + 1e-9)
        if np.abs(bz[outside]).max(initial=0.0) > 0.01 * np.abs(bz).max():
            warn(
                f"{self.name}: its field map runs past the element, which {code} cuts off; "
                "lengthen the element to cover the map."
            )
        return z, bz

    def _xsuite_field_map(self) -> list | None:
        """
        :meth:`_on_axis_map` as one ``xt.SplineBoris`` (xtrack >= 0.106) per map
        interval, which Xsuite expands off axis, fringes included. None without a map.
        """
        import xtrack as xt

        placed = self._on_axis_map("Xsuite") if hasattr(xt, "SplineBoris") else None
        if placed is None:
            return None
        z, bz = placed
        length = self.physical.length
        outside = (z < -1e-9) | (z > length + 1e-9)
        knots = np.unique(np.concatenate(([0.0, length], z[~outside])))
        values = np.interp(knots, z, bz, left=0.0, right=0.0)
        slopes = np.gradient(values, knots)
        zero = xt.Spline4(0.0, 0.0, 0.0, 0.0, 0.0)
        pieces = []
        for i, (s0, s1) in enumerate(zip(knots, knots[1:])):
            h = s1 - s0
            b0, b1, d0, d1 = values[i], values[i + 1], slopes[i], slopes[i + 1]
            spline = xt.Spline4(
                val_start=b0, der_start=d0, val_end=b1, der_end=d1,
                mean=(b0 + b1) / 2 + (d0 - d1) * h / 12,  # a cubic Hermite's mean
            )
            c0 = (6 * (b1 - b0) / h - 4 * d0 - 2 * d1) / h
            c1 = (-6 * (b1 - b0) / h + 2 * d0 + 4 * d1) / h
            gradient = xt.Spline4(-d0 / 2, -c0 / 2, -d1 / 2, -c1 / 2, -(b1 - b0) / (2 * h))
            name = self.name if i == 0 else f"{self.name}_{i}"
            steps = max(1, int(np.ceil(h / 1e-3)))  # Boris steps of at most a millimetre
            pieces.append((name, xt.SplineBoris, {
                "bs": spline, "bx": (zero, gradient), "by": (zero, zero), "length": h, "n_steps": steps,
            }))
        return pieces

    def to_elegant(self) -> str:
        text = super().to_elegant()
        field = self._field()
        if isinstance(field, str):  # elegant takes rpn
            rpn = self._rpn(self.magnetic.ks, self.magnetic.length or 1.0, "/")
            text = text.replace(f"b = {field}", f"b = {rpn}")
        return text

    def _half_ks(self) -> float:
        """OCELOT's and Cheetah's ``k = B / (2 Brho)``, measured to turn as MAD-X's ``ks``."""
        length = self.magnetic.length or 1.0
        return self.resolve(self.magnetic.ks) / (length * 2 * self.Brho)

    def to_ocelot(self, Brho: float = 0.0, field_maps: bool = False) -> object:
        """A hard-edge ``Solenoid``, or with ``field_maps`` one tracked through its field map
        (:meth:`_ocelot_field_map`)."""
        self.Brho = Brho or self.Brho
        self._check_rigidity("OCELOT")
        obj = super().to_ocelot()
        if self.Brho:
            obj.k = self._half_ks()
        return (self._ocelot_field_map(obj) if field_maps else None) or obj

    def _ocelot_field_map(self, hard_edge) -> object | None:
        """
        ``hard_edge`` as an :func:`ocelot_field_map_solenoid`, tracked by Runge-Kutta
        through :meth:`_on_axis_map` expanded off axis to first order, ``B_r = -r Bz' / 2``,
        fringes included. Its ``k`` stays the hard edge's, for Ocelot's linear optics.
        None without a map, or before Ocelot 26 (warned).
        """
        placed = self._on_axis_map("OCELOT")
        if placed is None:
            return None
        cls = ocelot_field_map_solenoid()
        if cls is None:
            warn(f"{self.name}: Ocelot before 26 cannot track a field map; written as a hard edge.")
            return None
        from scipy.interpolate import CubicSpline

        z, bz = placed
        spline = CubicSpline(z, bz * (np.sign(self.Brho) or 1.0))
        slope = spline.derivative()
        dx, dy = self.dx, self.dy  # Runge-Kutta sees the offset only in the field

        def mag_field(x, y, s):
            inside = (s >= z[0]) & (s <= z[-1])
            radial = -0.5 * np.where(inside, slope(s), 0.0)
            return radial * (x - dx), radial * (y - dy), np.where(inside, spline(s), 0.0) + 0.0 * x

        length = hard_edge.l
        # Ocelot gives each physics-process slice as many; scale per slice if slow
        steps = max(200, int(np.ceil(length / 2.5e-4)))
        return cls(l=length, k=hard_edge.k, eid=hard_edge.id, mag_field=mag_field, npoints=steps)

    def to_cheetah(self, Brho: float = 0.0) -> object:
        from torch import float64, tensor

        self.Brho = Brho or self.Brho
        self._check_rigidity("Cheetah")
        obj = super().to_cheetah()
        if self.Brho:
            obj.k = tensor(self._half_ks(), dtype=float64)
        return obj

    def to_bmad(self) -> str:
        """
        Generate a Bmad solenoid element.

        Returns
        -------
        str
            String representation of the element for Bmad
        """
        self.start_write()
        parameters = self._bmad_parameters()
        parameters.pop("ks", None)
        parameters["bs_field"] = self._field()
        MagnetTranslator._add_bmad_magnetic_field(
            self,
            parameters,
            field_scale=parameters["bs_field"],
            kind="bs",
            n=0,
            strength_key="bs_field",
        )
        return self._format_bmad(parameters=parameters)

    def to_astra(self, n: int = 0, **kwargs: dict) -> str:
        """
        Writes the solenoid element string for ASTRA; calls :func:`~_write_astra_solenoid`.

        Parameters
        ----------
        n: int
            Solenoid index

        Returns
        -------
        str
            String representation of the element for ASTRA
        """
        self.start_write()
        return self._write_astra_solenoid(n, **kwargs)

    def _write_astra_solenoid(self, n: int = 0, **kwargs: dict) -> str:
        """
        Writes the solenoid element string for ASTRA.

        Note that in astra `S_xrot` means a rotation about the y-axis and vice versa.

        Parameters
        ----------
        n: int
            Solenoid index

        Returns
        -------
        str
            String representation of the element for ASTRA
        """
        field_ref_pos = self.get_field_reference_position()
        field_file_name = self.generate_field_file_name(
            self._field_map("astra"), code="astra"
        )
        if not isinstance(field_file_name, str):
            raise NotImplementedError(
                f"ASTRA solenoids require fieldmaps; see element {self.name}"
            )
        hard_edge = self.simulation.field_definition is None and not getattr(
            self.magnetic, "coil_radius", None
        )
        return self._write_astra_dictionary(
            {
                "S_pos": {"value": field_ref_pos[2] + self.dz, "default": 0},
                "FILE_BFieLD": {"value": f"'{field_file_name}'", "default": ""},
                "MaxB": {
                    "value": self._map_amplitude("astra"),
                    "default": 0,
                },
                # smoothing a generated (exact) map would only widen its edge
                "S_smooth": {
                    "value": 0
                    if self.simulation.field_definition is None
                    else self.simulation.smooth,
                    "default": 10,
                },
                "S_xoff": {"value": field_ref_pos[0] + self.dx, "default": 0},
                "S_yoff": {"value": field_ref_pos[1] + self.dy, "default": 0},
                "S_xrot": {"value": self._astra_rotation("x"), "default": 0},
                "S_yrot": {"value": self._astra_rotation("y"), "default": 0},
                # a hard edge is the linear limit; higher orders go as (r / R)^2
                **({"S_higher_order": {"value": False}} if hard_edge else {}),
            },
            n,
        )

    def to_slipstream(self) -> SlipstreamElement:
        """
        ``slipstream`` record: ``field_map_hdf5_path`` is the *raw* resolved
        HDF5 source path (``start_write()`` -> ``update_field_definition()``
        turns the raw ``$master_lattice$...`` string into a real ``FieldMap``
        with an absolute ``.filename``, same resolution ``to_astra()`` uses
        internally) -- slipstream reads this file directly with its own
        ``laura`` dependency, no ASTRA-format regeneration involved.
        ``b_max_t`` is ``magnetic.field_amplitude``, the exact quantity
        ``_write_astra_solenoid`` writes as ASTRA's ``MaxB``. ``z_m`` is
        ``get_field_reference_position()[2] + self.dz`` -- the *exact* same
        computation ``_write_astra_solenoid`` uses for ASTRA's own
        ``S_pos`` (not simply ``physical.start.z``, which can differ by a
        few mm for an element whose own ``field_reference_position`` isn't
        ``"start"`` -- found directly via ``Injector.from_laura``'s real
        CLARA cross-check, see ``plans/LAURA_INTERFACE_PLAN.md``).

        Returns
        -------
        SlipstreamElement
        """
        self.start_write()
        field_definition = self.simulation.field_definition
        field_map_hdf5_path = getattr(field_definition, "filename", None)
        field_ref_pos = self.get_field_reference_position()
        return SlipstreamElement(
            name=self.name,
            hardware_type=self.hardware_type,
            length=self.physical.length,
            z_m=float(field_ref_pos[2]) + self.dz,
            field_map_hdf5_path=field_map_hdf5_path,
            b_max_t=self.magnetic.field_amplitude,
            dx=self.dx,
            dy=self.dy,
        )

    def to_gpt(self, Brho: float = 0.0, *args, **kwargs) -> str:
        """
        Write a string representation of the solenoid for GPT: its field map, or
        without one a ``bzsolenoid`` (see :meth:`_gpt_bzsolenoid`).

        Parameters
        ----------
        Brho: float
            Magnetic rigidity.

        Returns
        -------
        str
            String representation of the magnet for GPT.
        """
        self.start_write()
        if self.simulation.field_definition is None:
            return self._gpt_bzsolenoid()
        field_ref_pos = self.get_field_reference_position()
        field_file_name = self.generate_field_file_name(
            self.simulation.field_definition, code="gpt"
        )
        ccs_label, value_text = self.ccs.ccs_text(
            field_ref_pos, list(self.physical.rotation.model_dump().values())
        )
        amplitude = expand_substitution(
            self, self.get_field_amplitude / self.magnetic.length
        )
        if self.simulation.field_definition.field_type.lower() == "1dmagnetostatic":
            array_names = ["z", "Bz"]
            array_names_string = ", ".join([f'"{name}"' for name in array_names])
            """
            map1D_B("wcs",xOffset,0,zOffset+0.,cos(angle),0,-sin(angle),0,1,0,"bas_sol_norm.gdf","Z","Bz",gunSolField);
            """
            output = f'map1D_B("{self.ccs.name}", {ccs_label}, {value_text}, "{field_file_name!s}", {array_names_string}, {amplitude!s});\n'
        elif self.simulation.field_definition.field_type.lower() == "3dmagnetostatic":
            array_names = ["x", "y", "z", "Bx", "By", "Bz"]
            array_names_string = ", ".join([f'"{name}"' for name in array_names])
            """
            map3D_B("wcs", xOffset,0,zOffset+0.,cos(angle),0,-sin(angle),0,1,0, "sol3.gdf", "x", "y", "z", "Bx", "By", "Bz", scale3);
            """
            output = f'map3D_B("{self.ccs.name}", {ccs_label}, {value_text}, "{field_file_name!s}", {array_names_string}, {amplitude!s});\n'
        else:
            raise ValueError(
                f"Solenoid field type {self.field_type} not supported for GPT; see {self.name}"
            )
        return output

    def _gpt_bzsolenoid(self) -> str:
        """
        GPT's ``bzsolenoid``, a current sheet of radius :func:`solenoid_sheet_radius`. Its
        on-axis field integral is ``mu0 nI L`` for any radius, so ``nI = S0L / (mu0 L)``.
        """
        length = self.magnetic.length
        if not length:
            raise NotImplementedError(
                f"GPT has no thin solenoid; see element {self.name}"
            )
        radius = solenoid_sheet_radius(self.magnetic, length, "gpt")
        stands_for = (
            "its coil" if getattr(self.magnetic, "coil_radius", None) else "a hard edge"
        )
        warn(
            f"GPT: {self.name!r} has no field map: writing a bzsolenoid, the analytic field "
            f"of a current sheet of radius {radius:.3g} m, for {stands_for}."
        )
        field = expand_substitution(self, self.get_field_amplitude / length)
        n_i = field * vacuum_permittivity * speed_of_light**2  # B / mu0
        ccs_label, value_text = self.ccs.ccs_text(
            list(self.physical.middle.model_dump().values()), list(self.ccs.rotation)
        )
        return (
            f'bzsolenoid("{self.ccs.name}", {ccs_label}, {value_text}, '
            f"{radius!s}, {length!s}, {n_i!s});\n"
        )

    def is_opalx(self) -> bool:
        """
        Whether :attr:`~opal_version` refers to OPAL-X rather than classic OPAL.

        Classic OPAL releases are dated (``202210``, ``2024.1.0``, ``OPAL-2024.1.0``);
        anything not starting with such a year is treated as OPAL-X
        (``1.1.0``, ``OPALX-1.1.0``).
        """
        version = str(self.opal_version or "").strip().lower()
        if version.startswith("x") or "opalx" in version or "opal-x" in version:
            return True
        return re.match(r"(opal-?)?20\d\d", version) is None

    def _sheet_radius(self, code: str) -> float | None:
        """None with a field map; else ``coil_radius``, at least ``code``'s
        :data:`MAP_SOLENOID_RADIUS` of the length."""
        if self.simulation.field_definition is not None:
            return None
        length = self.magnetic.length
        if not length:
            raise NotImplementedError(
                f"A thin solenoid has no field map; see element {self.name}"
            )
        return solenoid_sheet_radius(self.magnetic, length, code)

    def _map_amplitude(self, code: str):
        """The peak field to scale the map by: a current sheet's peak is ``L / hypot(L, 2R)``
        of ``S0L / L``, so that its field integral is ``S0L``."""
        radius = self._sheet_radius(code)
        if radius is None:
            return self.magnetic.field_amplitude
        length = self.magnetic.length
        return self.magnetic.field_amplitude * length / np.hypot(length, 2 * radius)

    def _field_map(self, code: str) -> FieldMap:
        """
        ``simulation.field_definition``, or without one the on-axis field of a current
        sheet of radius :meth:`_sheet_radius`, normalised to unit peak, on z from the field
        reference position.
        """
        radius = self._sheet_radius(code)
        if radius is None:
            return self.simulation.field_definition
        length = self.magnetic.length
        stands_for = (
            "its coil" if getattr(self.magnetic, "coil_radius", None) else "a hard edge"
        )
        warn(
            f"{code.upper()} needs a field map and {self.name!r} has none: writing the analytic "
            f"field of a current sheet of radius {radius:.3g} m, for {stands_for}."
        )
        half = length / 2 + 50 * radius
        z = np.linspace(-half, half, int(np.ceil(8 * half / radius)) + 1)
        bz = (z + length / 2) / np.hypot(z + length / 2, radius) - (
            z - length / 2
        ) / np.hypot(z - length / 2, radius)
        offset = self.physical.middle.z - self.get_field_reference_position()[2]
        field = FieldMap()
        field.length = len(z)
        field.z = FieldParameter(name="z", value=UnitValue(z + offset, "m"))
        field.Bz = FieldParameter(name="Bz", value=UnitValue(bz / bz.max(), "T"))
        field.field_type = "1DMagnetoStatic"
        field.fourier = int(4 * half / radius)  # OPAL rebuilds the map from these
        field.filename = f"{self.name}_solenoid.hdf5"
        field.read = True
        return field

    def warpx_field_terms(self, zstart: float) -> list:
        """
        The solenoid's on-axis map as an analytic field for WarpX (see
        :mod:`~laura.translator.utils.fields.onaxis`).

        Parameters
        ----------
        zstart : float
            Lattice z of WarpX's z = 0

        Returns
        -------
        list[FieldTerm]
            One term, or none for a map that is not ``1DMagnetoStatic``
        """
        from laura.translator.utils.fields.onaxis import CurrentSheetTerm, FieldTerm, Profile

        self.update_field_definition()  # loads the map if it is still a file name
        if self.simulation.field_definition is None:  # the current sheet of _field_map, in closed form
            radius = self._sheet_radius("warpx")
            stands_for = "its coil" if getattr(self.magnetic, "coil_radius", None) else "a hard edge"
            warn(f"WARPX needs a field map and {self.name!r} has none: writing the analytic field of a "
                 f"current sheet of radius {radius:.3g} m, for {stands_for}.")
            return [CurrentSheetTerm(float(self._map_amplitude("warpx")), float(self.magnetic.length), radius,
                                     z=float(self.physical.middle.z + self.dz) - zstart,
                                     x=float(self.physical.middle.x + self.dx), y=float(self.physical.middle.y + self.dy))]
        field = self._field_map("warpx")
        if field.field_type != "1DMagnetoStatic":
            return []
        ref = self.get_field_reference_position()
        profile = Profile.fit(field.z.value.val, field.Bz.value.val)
        return [FieldTerm(profile, float(self._map_amplitude("warpx")), "B",
                          z=float(ref[2] + self.dz) - zstart, x=float(ref[0] + self.dx),
                          y=float(ref[1] + self.dy))]

    def opal_ks(self, designenergy: float | None = None) -> float:
        """
        The solenoid ``KS`` attribute, in the convention of the target OPAL.

        The field map supplied via ``FMAPFN`` is normalised to unit peak, and
        the two OPAL generations scale it differently:

        - **classic OPAL**: ``KS`` multiplies the normalised map, so it is the
          peak longitudinal field in Tesla -- the same quantity ASTRA takes as
          ``MaxB``.
        - **OPAL-X**: ``KS`` is a rigidity-normalised strength in m^-1, i.e.
          ``B / (B*rho)`` with ``B*rho = pc / c``.

        Parameters
        ----------
        designenergy: float, optional
            Reference momentum at the element in MeV, used for the OPAL-X
            normalisation. Ignored for classic OPAL.

        Returns
        -------
        float
            Value to write for ``KS``
        """
        field = self._map_amplitude("opal")
        if not self.is_opalx():
            return field
        if not designenergy:
            warn(
                f"No reference momentum for {self.name}; cannot normalise the "
                "solenoid KS for OPAL-X, writing the peak field instead"
            )
            return field
        # B*rho [T m] = pc [eV] / c
        brho = (designenergy * 1e6) / 299792458.0
        return field / brho

    def to_opal(self, sval: float, designenergy: float | None = None) -> str:
        """
        Generates a string representation of the object's properties in the OPAL format.

        Parameters
        ----------
        sval: float
            S-position of the element
        designenergy: float, optional
            Beam energy at element in MeV

        Returns
        -------
        str
            A formatted string representing the object's properties in OPAL format.
        """
        self.start_write()
        etype = self._convert_type_opal(self.hardware_type)
        wholestring = f"{self.name.replace('-', '_')}: {etype}"
        for key, value in self._dump_items(
            self._convert_keyword_opal,
            elements_opal[etype],
            overrides=self._opal_alignment(),
        ):
            value = self.opal_ks(designenergy) if key == "ks" else self._flag(value)
            if value is not None:
                wholestring += f", {key} = {value}"
        field = self._field_map("opal")
        if isinstance(field, FieldMap):
            wholestring += (
                f', fmapfn = "{self.generate_field_file_name(field, code="opal")}"'
            )
            sval += float(
                np.linalg.norm(
                    self.get_field_reference_position()
                    - np.asarray(self.physical.start.array)
                )
            )
        wholestring += f", ELEMEDGE = {sval};\n"
        return wholestring

    def to_bdsim(
        self,
        section_aperture: Dict | None = None,
        charge_sign: int | float = 1,
        integrator_set: str = "bdsimmatrix",
        Brho: float = 0.0,
    ) -> object:
        """
        Generates a BDSIM object based on the element's properties and type.

        BDSIM's ``ks`` is normalised [1/m], so it needs the rigidity. (Its
        ``B`` [T] alternative is mis-scaled in BDSIM 1.7.7, 1000 times too weak.)

        Parameters
        ----------
        section_aperture: dict, optional
                Dictionary containing aperture information for the section,
                which may be used to set the aperture of the BDSIM element.
        charge_sign: int or float, optional
                Beam particle charge sign; see
                :meth:`~laura.translator.converters.base.BaseElementTranslator.to_bdsim`.
        integrator_set: str, optional
                BDSIM ``integratorSet`` option; unused here.
        Brho: float, optional
                Magnetic rigidity [T*m] of the reference particle.

        Returns
        -------
        object
            BDSIM object
        """
        from ..conversion_rules.codes import bdsim_conversion

        self.Brho = Brho or self.Brho
        obj = bdsim_conversion.bdsim_conversion_rules[self.hardware_type]
        keywords = self._bdsim_keywords(obj, section_aperture)
        self._check_rigidity("BDSIM")
        keywords["ks"] = self.magnetic.field_amplitude / self.Brho if self.Brho else 0.0
        return obj(**self._bdsim_charge_sign(obj, keywords, charge_sign, integrator_set))


class WigglerTranslator(BaseElementTranslator):
    """
    Translator class for converting a :class:`~laura.models.element.Wiggler` element instance into a string or
    object that can be understood by various simulation codes.
    """

    magnetic: WigglerMagnet
    """Wiggler magnetic element."""

    simulation: MagnetSimulationElement
    """Wiggler simulation element."""

    laser: LaserElement | None = None
    """Laser co-propagating through the wiggler (a laser heater or modulator)."""

    @computed_field
    @property
    def poles(self) -> int:
        """Number of poles, for elegant's planar ``WIGGLER``."""
        return 2 * self.magnetic.num_periods

    @computed_field
    @property
    def sinusoidal(self) -> int:
        """``CWIGGLER`` needs this, or a field map file, to have any field."""
        return 1

    @computed_field
    @property
    def bx_max(self) -> Optional[float]:
        """A helical ``CWIGGLER`` needs the horizontal field too: given only
        ``BY_MAX`` elegant reports ``BMAX=0 and BXMAX=0`` and the optics blow up.
        """
        if not self.magnetic.helical:
            return None
        return self.magnetic.peak_magnetic_field

    def _peak_field_from_strength(self) -> None:
        """For codes that take the peak field, not K: ``B = K / (93.37 * period)``
        when only ``strength`` is given."""
        if not self.magnetic.peak_magnetic_field and self.magnetic.period:
            self.magnetic.peak_magnetic_field = self.magnetic.resolved("strength") / (
                93.3728962 * self.magnetic.period
            )

    def to_bmad(self) -> str:
        """Bmad ``wiggler``, whose ``b_max`` is the peak field: with only K given it
        was written as 0, a wiggler with no field or focusing. A helical one is
        Bmad's ``helical_model``, whose ``b_max`` is each transverse component's peak.
        """
        self.start_write()
        self._peak_field_from_strength()
        parameters = self._bmad_parameters()
        if self.magnetic.helical:
            parameters["field_calc"] = "helical_model"
        return self._format_bmad(parameters=parameters)

    def to_elegant(self) -> str:
        """Elegant string. Helical wigglers go to ``CWIGGLER`` -- elegant's
        plain ``WIGGLER`` is a vertical field only.
        """
        self.start_write()
        self._peak_field_from_strength()
        if self.magnetic.helical:
            self.hardware_type = "cwiggler"
            # conversion_rules were frozen from the original type at init
            self.conversion_rules["elegant"] = (
                keyword_conversion_rules_elegant["cwiggler"]
                | keyword_conversion_rules_elegant["general"]
            )
        elif self.laser is not None and self.laser.peak_power:
            # without a time profile the laser is CW at its Gaussian peak power
            m = self.magnetic
            periods = int(m.num_periods or round(float(m.length) / float(m.period)))
            power = self.laser.peak_power
            profiled = isinstance(self.laser.field_definition, FieldMap)
            if profiled:
                # elegant scales the field by the raw profile, so its power is per unit Ex**2
                power /= self.laser.time_profile_squared()[1].max()
            terms = [
                f"l = {m.length}",
                f"bu = {m.peak_magnetic_field}",
                f"periods = {periods}",
                f"n_steps = {20 * periods}",
                "accuracy = 1e-4",
                f"laser_wavelength = {self.laser.wavelength}",
                f"laser_peak_power = {power}",
                f"laser_w0 = {self.laser.waist}",
            ]
            if profiled:
                profile = self.generate_field_file_name(
                    self.laser.field_definition, code="elegant"
                )
                terms += [
                    f'time_profile = "{profile}=t+Ex"',
                    f"time_offset = {-self.laser.initial_position / speed_of_light}",
                ]
            return elegant_line(f"{self.name}: lsrmdltr", terms)
        return super().to_elegant()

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
            return f"{index}{self.name}: {etype} = {{}};\n"
        terms = []
        for key, value in self._dump_items(
            self._convert_keyword_genesis, elements_genesis[etype]
        ):
            if key == "aw" and not self.magnetic.helical:
                value /= np.sqrt(2)
            terms.append(f"{key} = {self._flag(value)}")
        return f"{index}{self.name}: {etype} = {{{', '.join(terms)}}};\n"

    def to_ocelot(self) -> object:
        """
        Ocelot ``Undulator``, with the period, number of periods and deflection
        parameter set -- without them Ocelot tracks it as a drift, with none of
        the undulator's natural focusing.

        ``strength`` is the peak K: a planar undulator gets ``Kx = K``, a
        helical one ``Kx = Ky = K`` (the reverse of the Ocelot importer).

        Returns
        -------
        object
            Ocelot element
        """
        obj = super().to_ocelot()
        m = self.magnetic
        strength = m.resolved("strength") if m.strength is not None else 0.0
        if m.period:
            obj.lperiod = float(m.period)
            obj.nperiods = int(
                m.num_periods or round(float(m.length) / float(m.period))
            )
        obj.Kx = float(strength)
        obj.Ky = float(strength) if m.helical else 0.0
        return obj

    def warpx_field_terms(self, zstart: float) -> list:
        """
        The wiggler as an ideal undulator field for WarpX
        (:class:`~laura.translator.utils.fields.onaxis.UndulatorTerm`): peak field
        ``peak_magnetic_field``, else from ``strength``, over
        ``num_periods`` periods (else the length) from the element's start.

        Parameters
        ----------
        zstart : float
            Lattice z of WarpX's z = 0

        Returns
        -------
        list[UndulatorTerm]
            One term, or none without a period or a field
        """
        from laura.translator.utils.fields.onaxis import UndulatorTerm

        m = self.magnetic
        field = undulator_peak_field(m)
        if not (m.period and field):
            return []
        ignored = [name for name in ("tilt", "quadratic_roll_off_x", "quadratic_roll_off_y",
                                     "transverse_gradient_x", "transverse_gradient_y") if getattr(m, name)]
        if getattr(self, "laser", None) is not None:
            ignored.append("laser (no inverse-Compton set-up)")
        if ignored:
            warn(f"WarpX: {self.name} is an ideal undulator; its {', '.join(ignored)} are ignored.")
        periods = m.num_periods or int(round(float(m.length or self.physical.length) / float(m.period)))
        start = self.physical.start
        return [UndulatorTerm(field, float(m.period), periods * float(m.period), float(start.z) - zstart,
                              x=float(start.x + self.dx), y=float(start.y + self.dy), helical=bool(m.helical))]


def undulator_peak_field(magnetic) -> float:
    """Peak field [T] of a wiggler: ``peak_magnetic_field``, else ``K / (93.37 lambda_u)``."""
    from laura.translator.utils.fields.onaxis import K_PER_TESLA_METRE

    if magnetic.peak_magnetic_field:
        return float(magnetic.peak_magnetic_field)
    if magnetic.period and magnetic.strength:
        return float(magnetic.resolved("strength")) / (K_PER_TESLA_METRE * float(magnetic.period))
    return 0.0


class CorrectorTranslator(BaseElementTranslator):
    """
    Translator class for converting a :class:`~laura.models.element.HorizontalCorrector`,
    :class:`~laura.models.element.VerticalCorrector`, or
    :class:`~laura.models.element.CombinedCorrector` element instance into a string or
    object that can be understood by various simulation codes.

    A :class:`~laura.models.element.HorizontalCorrector`/
    :class:`~laura.models.element.VerticalCorrector` is expected to populate only
    its own plane; a :class:`~laura.models.element.CombinedCorrector` can carry
    both simultaneously.
    """

    magnetic: CorrectorMagnet | CombinedCorrectorMagnet
    """Corrector magnetic element. A ``CombinedCorrector`` carries the
    per-plane pair (``horizontal``/``vertical``)."""

    simulation: MagnetSimulationElement
    """Magnet simulation class."""

    @field_validator("magnetic", mode="before")
    @classmethod
    def _select_magnetic_shape(cls, v):
        """Pick the pair model when the payload carries per-plane magnets."""
        if isinstance(v, dict) and {"horizontal", "vertical"} & v.keys():
            return CombinedCorrectorMagnet(**v)
        return v

    @computed_field
    @property
    def hangle(self) -> Union[float, str]:
        """Horizontal kick angle [rad] (`magnetic.horizontal_kick`)."""
        return self.magnetic.horizontal_kick

    @computed_field
    @property
    def vangle(self) -> Union[float, str]:
        """Vertical kick angle [rad] (`magnetic.vertical_kick`)."""
        return self.magnetic.vertical_kick

    def to_slipstream(self) -> SlipstreamElement:
        """``slipstream`` record with the kick angles, which used to be dropped (a drift)."""
        record = super().to_slipstream()
        record.kick_x = float(self.resolve(self.hangle) or 0.0)
        record.kick_y = float(self.resolve(self.vangle) or 0.0)
        return record

    def to_opal(self, sval: float, designenergy: float | None = None) -> str:
        if self.physical.length:
            return super().to_opal(sval, designenergy)
        length = 10 * speed_of_light * self.opal_time_step
        thin = self.model_copy(deep=True)
        thin.physical.length = thin.magnetic.length = length
        return BaseElementTranslator.to_opal(thin, sval - length / 2, designenergy)

    def to_ocelot(self) -> object:
        """
        Generates an Ocelot object (or, for a :class:`~laura.models.element.CombinedCorrector`,
        a pair of objects) for the corrector; Ocelot has no combined-plane corrector.

        Returns
        -------
        object or list[object]
            A single Ocelot ``Hcor``/``Vcor``, or (for a `CombinedCorrector`) a
            two-element list ``[Hcor, Vcor]``.
        """
        self.start_write()
        if self.hardware_type == "Combined_Corrector":
            from ocelot.cpbd.elements import Hcor, Vcor

            half_length = self.length / 2
            hcor = Hcor(
                eid=f"{self.name}_H",
                l=half_length,
                angle=self.resolve(self.magnetic.horizontal_kick),
            )
            vcor = Vcor(
                eid=f"{self.name}_V",
                l=half_length,
                angle=self.resolve(self.magnetic.vertical_kick),
            )
            return [hcor, vcor]
        return super().to_ocelot()

    def to_xsuite(self, beam_length: int) -> tuple:
        """
        Generates an Xsuite object for the corrector.

        Represented as an ``xtrack.Multipole`` with the horizontal kick as
        ``knl[0]`` and the vertical kick as ``ksl[0]``, so both planes fit in
        one element.

        Xtrack's normal-multipole convention deflects toward *negative* x for a
        positive ``knl``.

        Returns
        -------
        tuple
            (objectname, Xsuite object, properties[dict])
        """
        name, obj, properties = super().to_xsuite(beam_length=beam_length)

        def _term(value: Union[float, str], negate: bool) -> Union[float, str]:
            if not self._resolve_functional and self.is_functional(value):
                return f"-({value})" if negate else f"{value}"
            resolved = self.resolve(value)
            return -resolved if negate else resolved

        properties["knl"] = [_term(self.magnetic.horizontal_kick, negate=True)]
        properties["ksl"] = [_term(self.magnetic.vertical_kick, negate=False)]
        return name, obj, properties


class NonLinearLensTranslator(BaseElementTranslator):
    """
    Translator class for converting a :class:`~laura.models.element.NonLinearLens` element instance into a string or
    object that can be understood by various simulation codes.
    """

    magnetic: NonLinearLensMagnet
    """NLL magnetic element."""
