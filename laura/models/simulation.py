import re
from typing import Any, ClassVar, Dict, List, Union

import numpy as np
from pydantic import Field, computed_field, field_validator, model_validator

from ..translator.utils.fields import FieldMap
from ._generated import (
    WaveformInterpolationEnum,
    _ACDipoleSimulationElementBase,
    _ApertureElementBase,
    _BeamBeamSimulationElementBase,
    _DiagnosticSimulationElementBase,
    _DriftSimulationElementBase,
    _ElectrostaticSeparatorSimulationElementBase,
    _MagnetSimulationElementBase,
    _MatrixTransformSimulationElementBase,
    _PlasmaSimulationElementBase,
    _RFCavitySimulationElementBase,
    _RFMultipoleSimulationElementBase,
    _SampledWaveformBase,
    _SimulationElementBase,
    _TwissMatchSimulationElementBase,
    _WakefieldSimulationElementBase,
    _WireSimulationElementBase,
)
from .base_models import FunctionalMixin


class ApertureElement(_ApertureElementBase):
    """Aperture model."""

    pass


class SimulationElement(FunctionalMixin, _SimulationElementBase):
    """
    Simulation element model.
    """

    wakefield_enable: bool = True
    """Flag to indicate whether the wakefield defined by
    :attr:`~wakefield_definition` is applied. Set to False to track the element
    without its wakefield, without discarding the definition itself."""


class MagnetSimulationElement(FunctionalMixin, _MagnetSimulationElementBase):
    """
    Magnet simulation element model.
    """

    field_definition: str | FieldMap | None = None

    smooth: int | None = 2

    field_amplitude: Union[float, str] = Field(
        default=0.0, json_schema_extra={"functional": True}
    )
    """Field amplitude for the magnet simulation. Stored verbatim: a number or a
    string naming a functional definition (resolve via ``resolved("field_amplitude")``)."""


class DriftSimulationElement(_DriftSimulationElementBase):
    """
    Drift simulation element model.
    """

    wakefield_definition: str | FieldMap | None = None
    """A wake file name, or the sampled wake itself."""


class DiagnosticSimulationElement(_DiagnosticSimulationElementBase):
    wakefield_definition: str | FieldMap | None = None
    """A wake file name, or the sampled wake itself."""


class PlasmaSimulationElement(_PlasmaSimulationElementBase):
    """
    Plasma simulation element model.
    """

    _GRID_ATTRS: ClassVar[list[str]] = [
        "r_max",
        "n_longitudinal",
        "n_radial",
        "min_longitudinal_position",
        "max_longitudinal_position",
        "dz_fields",
        "laser_evolution",
        "laser_envelope_substeps",
        "laser_envelope_n_longitudinal",
        "laser_envelope_n_radial",
        "laser_envelope_use_phase",
    ]
    _QS_ATTRS: ClassVar[list[str]] = _GRID_ATTRS + [
        "r_max_plasma",
        "particles_per_radial_cell",
        "ion_motion",
        "ion_mass",
        "free_electrons_per_ion",
        "use_adaptive_grids",
        "adaptive_grid_n_radial",
        "adaptive_grid_r_max",
        "adaptive_grid_r_lim",
    ]

    required_attrs: ClassVar[dict[str, list[str]]] = {
        "common": [
            "length",
            "bunch_pusher",
            "dt_bunch",
            "n_out",
        ],
        # Analytic models: the density (and laser, if any) is all they need.
        "simple_blowout": [],
        "focusing_blowout": [],
        "cold_fluid_1d": _GRID_ATTRS,
        "quasistatic_2d": _QS_ATTRS,
        "quasistatic_2d_ion": _QS_ATTRS,
    }
    """Attributes passed to each Wake-T wakefield model, beyond the density,
    which is passed as a function wherever it is not uniform. The parabolic
    channel goes in that function rather than through Wake-T's deprecated
    ``parabolic_coefficient``, so it is applied once and the same way as in
    FBPIC. Unset (None) attributes are left out, for Wake-T's defaults."""

    @property
    def p_zmin(self) -> float:
        """Start of the plasma column, defaulting to the box lower edge."""
        if self.plasma_min_longitudinal_position is None:
            return self.min_longitudinal_position
        return self.plasma_min_longitudinal_position

    @property
    def p_zmax(self) -> float:
        """End of the plasma column, defaulting to the box upper edge."""
        if self.plasma_max_longitudinal_position is None:
            return self.max_longitudinal_position
        return self.plasma_max_longitudinal_position

    @property
    def p_rmax(self) -> float:
        """Radial extent of the plasma column, defaulting to the box radius."""
        if self.r_max_plasma is None:
            return self.r_max
        return self.r_max_plasma

    @property
    def p_rmax_ionizable(self) -> float:
        """Radial extent of the ionizable species, defaulting to that of the
        plasma column."""
        if self.r_max_ionizable is None:
            return self.p_rmax
        return self.r_max_ionizable

    @property
    def p_rmin(self) -> float:
        """Inner radius of the plasma column, zero (a filled column) unless a
        hollow channel is asked for."""
        if self.r_min_plasma is None:
            return 0.0
        return self.r_min_plasma


class RFCavitySimulationElement(FunctionalMixin, _RFCavitySimulationElementBase):
    """
    RF cavity simulation element model.
    """

    field_definition: str | FieldMap | None = None
    wakefield_definition: str | FieldMap | None = None

    field_amplitude: Union[float, str] = Field(
        default=0.0, json_schema_extra={"functional": True}
    )
    """Cavity field amplitude. Stored verbatim: a number or a string naming a
    functional definition (resolve via ``resolved("field_amplitude")``)."""


class WakefieldSimulationElement(_WakefieldSimulationElementBase):
    """
    Wakefield simulation element model.
    """

    wakefield_definition: str | FieldMap | None = None

    pass


class TwissMatchSimulationElement(_TwissMatchSimulationElementBase):
    @field_validator("beta_x", "beta_y")
    @classmethod
    def validate_beta(cls, value):
        if value <= 0:
            raise ValueError("Twiss beta must be greater than zero")
        return value

    @computed_field
    @property
    def r_matrix(self) -> np.ndarray:
        bx = np.sqrt(self.beta_x)
        by = np.sqrt(self.beta_y)

        r = np.eye(6)

        # x-plane CS transform
        r[0, 0] = bx
        r[0, 5] = self.eta_x

        r[1, 0] = -self.alpha_x / bx
        r[1, 1] = 1.0 / bx
        r[1, 5] = self.eta_xp

        # y-plane CS transform
        r[2, 2] = by
        r[2, 5] = self.eta_y

        r[3, 2] = -self.alpha_y / by
        r[3, 3] = 1.0 / by
        r[3, 5] = self.eta_yp

        # z, δ untouched
        r[4, 4] = 1.0
        r[5, 5] = 1.0

        return r

    @computed_field
    @property
    def r_matrix_7x7(self) -> np.ndarray:
        n = self.r_matrix.shape[0]
        augmented = np.zeros((n + 1, n + 1))
        augmented[:n, :n] = self.r_matrix
        augmented[n, n] = 1
        return augmented


class MatrixTransformSimulationElement(_MatrixTransformSimulationElementBase):
    c_matrix: np.ndarray = Field(default_factory=lambda: np.zeros(6))
    """C-matrix for the element (0th order transformation matrix)."""

    r_matrix: np.ndarray = Field(default_factory=lambda: np.eye(6))
    """R-matrix for the element (1st order transformation matrix)."""

    t_matrix: np.ndarray = Field(default_factory=lambda: np.zeros((6, 6, 6)))
    """T-matrix for the element (2nd order transformation matrix)."""

    u_matrix: np.ndarray = Field(default_factory=lambda: np.zeros((6, 6, 6, 6)))
    """U-matrix for the element (3rd order transformation matrix)."""

    spin_taylor: List[Dict[str, Any]] = Field(default_factory=list)
    """Sparse quaternion Taylor terms indexed as S1, Sx, Sy, and Sz (0--3)."""

    @field_validator("c_matrix", "r_matrix", "t_matrix", "u_matrix", mode="before")
    @classmethod
    def validate_matrix(cls, v, info):
        letter = info.field_name[0]
        example = {"c": "c1", "r": "r21", "t": "t513", "u": "u5132"}[letter]
        shape = (6,) * (len(example) - 1)
        if isinstance(v, dict):
            tensor = np.eye(6) if letter == "r" else np.zeros(shape)

            for key, value in v.items():
                m = re.fullmatch(letter + r"(\d)" * len(shape), key.lower())
                if not m:
                    raise ValueError(
                        f"Invalid {letter.upper()}-matrix element '{key}'. "
                        f"Expected e.g. {example}."
                    )

                indices = tuple(int(index) - 1 for index in m.groups())
                if not all(0 <= index < 6 for index in indices):
                    raise ValueError(
                        f"{letter.upper()}-matrix index out of range: {key}"
                    )

                tensor[indices] = float(value)

            return tensor

        arr = np.asarray(v, dtype=float)
        if arr.shape != shape:
            shape_text = str(shape).replace(" ", "")
            raise ValueError(
                f"{info.field_name} must have shape {shape_text}, got {arr.shape}"
            )
        return arr

    @field_validator("spin_taylor", mode="before")
    @classmethod
    def validate_spin_taylor(cls, terms):
        if terms is None:
            return []
        if not isinstance(terms, (list, tuple)):
            raise ValueError("spin_taylor must be a list of terms")
        required = {"index", "coef", *(f"exp{i}" for i in range(1, 7))}
        for term in terms:
            if not isinstance(term, dict):
                raise ValueError("Each spin Taylor term must be a mapping")
            missing = required - term.keys()
            if missing:
                raise ValueError(
                    f"Spin Taylor term is missing: {', '.join(sorted(missing))}"
                )
            if term["index"] not in range(4):
                raise ValueError("Spin Taylor component index must be between 0 and 3")
        return terms

    @computed_field
    @property
    def r_matrix_7x7(self) -> np.ndarray:
        n = self.r_matrix.shape[0]
        augmented = np.zeros((n + 1, n + 1))
        augmented[:n, :n] = self.r_matrix
        augmented[n, n] = 1
        return augmented


class ElectrostaticSeparatorSimulationElement(
    FunctionalMixin, _ElectrostaticSeparatorSimulationElementBase
):
    """
    Electrostatic separator simulation element model.
    """

    horizontal_field: Union[float, str] = Field(
        default=0.0, json_schema_extra={"functional": True}
    )
    """Horizontal deflecting electric field [V/m]. Stored verbatim: a number, or
    the name of a functional definition."""

    vertical_field: Union[float, str] = Field(
        default=0.0, json_schema_extra={"functional": True}
    )
    """Vertical deflecting electric field [V/m]. Stored verbatim: a number, or
    the name of a functional definition."""

    tilt: float = 0.0
    """Rotation of the separator about the beam axis [rad]."""


class SampledWaveform(_SampledWaveformBase):
    """
    Sampled pulse shape of a device whose strength is a program over time.
    """

    time: List[float] = Field(default_factory=list)
    """Sample times, measured from the moment the device fires [s]."""

    factor: List[float] = Field(default_factory=list)
    """Strength at each sample time, as a fraction of the element's nominal
    strength."""

    interpolation: WaveformInterpolationEnum = WaveformInterpolationEnum.linear
    """How the strength behaves between knots."""

    @model_validator(mode="after")
    def _check_knots(
        self,  # noqa: N804 (pydantic after-validator takes self)
    ) -> "SampledWaveform":
        if len(self.time) != len(self.factor):
            raise ValueError(
                f"waveform has {len(self.time)} time(s) and "
                f"{len(self.factor)} factor(s); they are the two columns of "
                "one sampled trace and must be the same length."
            )
        if any(b < a for a, b in zip(self.time, self.time[1:])):
            raise ValueError(
                "waveform times must be non-decreasing; a trace that goes "
                "backwards in time has no interpolation."
            )
        return self


class ACDipoleSimulationElement(FunctionalMixin, _ACDipoleSimulationElementBase):
    """
    AC dipole / tune-exciter simulation element model.
    """

    field_amplitude: Union[float, str] = Field(
        default=0.0, json_schema_extra={"functional": True}
    )
    """Peak kick voltage/amplitude of the exciter. Stored verbatim: a number, or
    the name of a functional definition."""

    frequency: float = 0.0
    """Drive frequency [Hz]."""

    phase: Union[float, str] = Field(
        default=0.0, json_schema_extra={"functional": True}
    )
    """Phase lag [deg]. Stored verbatim: a number, or the name of a functional
    definition."""

    ramp: List[int] = Field(default_factory=lambda: [0, 0, 0, 0])
    """Turn numbers ``[ramp1, ramp2, ramp3, ramp4]`` defining the ramp-up start,
    flat-top start, flat-top end and ramp-down end."""

    waveform: SampledWaveform | None = None
    """Sampled pulse shape, for a kicker or septum whose strength is a program
    rather than a sinusoid. Carried instead of
    :attr:`~frequency`/:attr:`~phase`/:attr:`~ramp`, not alongside them."""


class WireSimulationElement(_WireSimulationElementBase):
    """
    Compensating wire simulation element model.
    """

    current: float = 0.0
    """Current carried by the wire [A]."""

    interaction_length: float = 0.0
    """Interaction (effective) length of the wire [m]."""

    horizontal_offset: float = 0.0
    """Horizontal offset of the wire from the reference orbit [m]."""

    vertical_offset: float = 0.0
    """Vertical offset of the wire from the reference orbit [m]."""


class BeamBeamSimulationElement(_BeamBeamSimulationElementBase):
    """
    Beam-beam interaction simulation element model.
    """

    charge: float = 1.0
    """Charge of a single particle in the opposing beam, in units of the
    elementary charge (e.g. ``+1`` for protons/positrons, ``-1`` for
    electrons)."""

    n_particles: float = 0.0
    """Number of particles in the opposing (strong) bunch."""

    horizontal_offset: float = 0.0
    """Horizontal offset of the opposing bunch centroid [m]."""

    vertical_offset: float = 0.0
    """Vertical offset of the opposing bunch centroid [m]."""

    horizontal_sigma: float = 0.0
    """Horizontal RMS beam size of the opposing bunch [m]."""

    vertical_sigma: float = 0.0
    """Vertical RMS beam size of the opposing bunch [m]."""

    width: float = 0.0
    """Bunch length of the opposing bunch [m], for the 3D weak-strong model."""


class RFMultipoleSimulationElement(FunctionalMixin, _RFMultipoleSimulationElementBase):
    """
    Thin RF multipole simulation element model.
    """

    frequency: float = 0.0
    """RF frequency [Hz]."""

    phase: Union[float, str] = Field(
        default=0.0, json_schema_extra={"functional": True}
    )
    """Overall phase lag [deg]. Stored verbatim: a number, or the name of a
    functional definition."""

    field_amplitude: Union[float, str] = Field(
        default=0.0, json_schema_extra={"functional": True}
    )
    """Longitudinal voltage [V]. Stored verbatim: a number, or
    the name of a functional definition."""

    knl: List[float] = Field(default_factory=lambda: [0.0] * 5)
    """Integrated normal multipole strengths, order 0 (dipole) to 4 (decapole)."""

    ksl: List[float] = Field(default_factory=lambda: [0.0] * 5)
    """Integrated skew multipole strengths, order 0 (dipole) to 4 (decapole)."""

    pnl: List[float] = Field(default_factory=lambda: [0.0] * 5)
    """Phase of the normal multipole components [deg], order 0 to 4."""

    psl: List[float] = Field(default_factory=lambda: [0.0] * 5)
    """Phase of the skew multipole components [deg], order 0 to 4."""
