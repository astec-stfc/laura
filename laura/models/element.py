"""
LAURA Element Module

The main class for representing accelerator elements in LAURA.
"""

import copy
import os
import warnings
from typing import Any, ClassVar, Dict, List, Optional, Union

import numpy as np
from pydantic import Field, field_validator

from laura._compat import DeprecatedMethodAliases

from ..utils import CascadingAccessMixin, FlowList, StringWithQuotes, flatten_dict
from ._generated import (
    _AcceleratorElementBase,
    _ACDipoleBase,
    _ApertureBase,
    _BeamArrivalMonitorBase,
    _BeamBeamBase,
    _BeamPositionMonitorBase,
    _BunchLengthMonitorBase,
    _CameraBase,
    _ChargeDiagnosticBase,
    _CollimatorBase,
    _CombinedCorrectorBase,
    _CombinedSolenoidQuadrupoleBase,
    _CrabCavityBase,
    _CrystalBase,
    _CrystalElementBase,
    _DecapoleBase,
    _DiagnosticBase,
    _DipoleBase,
    _DriftBase,
    _ElectrostaticSeparatorBase,
    _ElementBase,
    _FaradayCupMonitorBase,
    _HorizontalACDipoleBase,
    _HorizontalCorrectorBase,
    _IntegratedCurrentTransformerBase,
    _LaserAttenuatorBase,
    _LaserBase,
    _LaserEnergyMeterBase,
    _LaserHalfWavePlateBase,
    _LaserMirrorBase,
    _LightingBase,
    _LowLevelRFBase,
    _MagnetBase,
    _MarkerBase,
    _MatrixTransformBase,
    _NonLinearLensBase,
    _OctupoleBase,
    _PhotonMonitorBase,
    _PhysicalAcceleratorElementBase,
    _PIDBase,
    _PlasmaBase,
    _PlasmaLensBase,
    _QuadrupoleBase,
    _RFCavityBase,
    _RFDeflectingCavityBase,
    _RFHeartbeatBase,
    _RFModulatorBase,
    _RFMultipoleBase,
    _RFProtectionBase,
    _ScreenBase,
    _SextupoleBase,
    _ShutterBase,
    _SolenoidBase,
    _StageBase,
    _TargetBase,
    _TargetElementBase,
    _TwissMatchBase,
    _VacuumGaugeBase,
    _ValveBase,
    _VerticalACDipoleBase,
    _VerticalCorrectorBase,
    _WakefieldBase,
    _WallCurrentMonitorBase,
    _WigglerBase,
    _WireBase,
    _WireScannerBase,
)
from .base_models import IgnoreExtra
from .constants import (
    electron_mass,
    elementary_charge,
    speed_of_light,
    vacuum_permittivity,
)
from .control import (
    ControlsInformation,
    MirrorControlsInformation,
    ScreenControlsInformation,
    ShutterControlsInformation,
)
from .diagnostic import (
    BeamArrivalMonitorDiagnostic,
    BeamPositionMonitorDiagnostic,
    BunchLengthMonitorDiagnostic,
    CameraDiagnostic,
    ChargeDiagnosticElement,
    PhotonIntensityMonitorDiagnostic,
    ScreenDiagnostic,
    WireScannerDiagnostic,
)
from .electrical import ElectricalElement
from .laser import (
    LaserElement,
    LaserEnergyMeterElement,
    LaserHalfWavePlateElement,
)
from .lighting import LightingElement
from .magnetic import (
    CombinedCorrectorMagnet,
    CombinedSolenoidQuadrupoleMagnet,
    CorrectorMagnet,
    DecapoleMagnet,
    DipoleMagnet,
    MagneticElement,
    NonLinearLensMagnet,
    OctupoleMagnet,
    QuadrupoleMagnet,
    SextupoleMagnet,
    SolenoidMagnet,
    WigglerMagnet,
)
from .manufacturer import ManufacturerElement
from .physical import PhysicalElement, Rotation
from .plasma import PlasmaElement
from .rf import (
    LowLevelRFElement,
    PIDElement,
    RFCavityElement,
    RFDeflectingCavityElement,
    RFHeartbeatElement,
    RFModulatorElement,
    RFProtectionElement,
    WakefieldElement,
)
from .shutter import ShutterElement, ValveElement
from .simulation import (
    ACDipoleSimulationElement,
    ApertureElement,
    BeamBeamSimulationElement,
    DiagnosticSimulationElement,
    DriftSimulationElement,
    ElectrostaticSeparatorSimulationElement,
    MagnetSimulationElement,
    MatrixTransformSimulationElement,
    PlasmaSimulationElement,
    RFCavitySimulationElement,
    RFMultipoleSimulationElement,
    SimulationElement,
    TwissMatchSimulationElement,
    WakefieldSimulationElement,
    WireSimulationElement,
)

# Re-export from utils for backwards compatibility
flatten = flatten_dict
string_with_quotes = StringWithQuotes
flow_list = FlowList


def _identifies_same_type(class_name: str, hardware_type: str) -> bool:
    """
    Whether ``class_name`` and ``hardware_type`` name the same element type.
    """
    return class_name.replace("_", "") == hardware_type.replace("_", "")


def _coerce_nested_model(value: Any, model_cls):
    if value is None or isinstance(value, model_cls):
        return value if value is not None else model_cls()
    if hasattr(value, "model_dump"):
        return model_cls(**value.model_dump())
    if isinstance(value, dict):
        return model_cls(**value)
    return value


class BaseElement(
    DeprecatedMethodAliases, CascadingAccessMixin, _AcceleratorElementBase, IgnoreExtra
):
    """
    Base-level element class. All LAURA elements derive from this.

    Combines schema base (_AcceleratorElementBase) with utility mixins:
    - IgnoreExtra: Ignores unknown fields (extra="ignore")
    - CascadingAccessMixin: Enables nested attribute access (e.g., quad.k1l)

    """

    _DEPRECATED_METHOD_ALIASES = {
        "YAML_filename": "yaml_filename",
    }

    @field_validator("name", mode="before")
    @classmethod
    def validate_name(cls, v: str) -> str:
        assert isinstance(v, str)
        return v

    @field_validator("alias", mode="before")
    @classmethod
    def validate_alias(cls, v: Union[str, List, None]) -> list:
        if isinstance(v, str):
            return list(map(str.strip, v.split(",")))
        elif isinstance(v, (list, tuple)):
            return list(v)
        elif isinstance(v, dict):
            return v.get("aliases", [])
        elif v is None:
            return []
        else:
            raise ValueError("alias should be a string or a list of strings")

    @field_validator("subelement", mode="before")
    @classmethod
    def validate_subelement(cls, v) -> str | None:
        if v is True:
            return ""
        if v is False or v is None:
            return None
        return str(v)

    def escape_string_list(self, escapes) -> str:
        if len(list(escapes)) > 0:
            return string_with_quotes(",".join(map(str, list(escapes))))
        return string_with_quotes("")

    @property
    def subdirectory(self) -> str:
        if _identifies_same_type(self.__class__.__name__, self.hardware_type):
            return os.path.join(self.hardware_class, self.hardware_type)
        return os.path.join(
            self.hardware_class, self.__class__.__name__, self.hardware_type
        )

    @property
    def yaml_filename(self) -> str:
        return os.path.join(self.subdirectory, self.name + ".yaml")

    @property
    def hardware_info(self) -> Dict[str, str]:
        """
        Retrieve the `hardware_class` and `hardware_type` of the object as a dict

        Returns
        -------
            Dict[str, str]: {"class": `hardware_class`, "type": `hardware_type`}
        """
        return {"class": self.hardware_class, "type": self.hardware_type}

    def flat(self) -> Dict[str, Any]:
        """
        Dump the entire element model as a flat dictionary, with sub-models separated by "_".

        For example, if an element has `element.electrical.maxI` this will be keyed in the dictionary as
        `electrical_maxI: value`

        Returns
        -------
            Dict[str, Any]: Flattened dictionary representing the element.
        """
        return flatten(self.model_dump(), parent_key="", separator="_")

    def is_subelement(self) -> bool:
        """
        Flag to indicate whether the element is a subelement of another, such as a solenoid surrounding
        an RF cavity or a BPM embedded inside a magnet. This precludes it from being included when calculating
        the full length of a beamline.

        Returns
        -------
            bool: True if the element is a subelement.
        """
        return self.subelement is not None


class Element(BaseElement, _ElementBase):
    """
    Standard class for representing elements.
    """

    manufacturer: Optional[ManufacturerElement] = Field(default=None)
    """Manufacturer and serial-number data."""

    controls: ControlsInformation | None = None
    """Control-system process-variable definitions."""

    _NESTED_DEFAULTS: ClassVar[Dict[str, Any]] = {
        "simulation": SimulationElement,
        "electrical": ElectricalElement,
        "manufacturer": ManufacturerElement,
    }
    """Nested models built empty when an element is created without them, by
    attribute; a subclass's entries add to (or override) its parents'."""

    def model_post_init(self, __context: Any) -> None:
        # Preserve prior convenience behavior while keeping declarations schema-first.
        super().model_post_init(__context)
        defaults = {}
        for cls in reversed(type(self).__mro__):
            defaults.update(vars(cls).get("_NESTED_DEFAULTS", {}))
        for attribute, factory in defaults.items():
            if getattr(self, attribute) is None:
                setattr(self, attribute, factory())

    def apply_controls(self, *names: str, **context: Any) -> None:
        """Set this element's control targets from their expressions, or only
        those of the variables in ``names``; see `ControlsInformation.apply`."""
        if self.controls is not None:
            self.controls.apply(self, *names, **context)

    _RETYPE_KEEPS: ClassVar[tuple] = (
        "name",
        "alias",
        "machine_area",
        "subelement",
        "controls",
        "physical",
    )

    def retype(self, hardware_type: Union[str, type], like=None, **fields) -> "Element":
        """This element as another type, in the same place under the same name.

        For when a second source knows better what a device is. ``name``,
        ``alias``, ``machine_area``, ``subelement``, ``controls`` and
        ``physical`` are kept; anything particular to the old type is not.

        Parameters
        ----------
        hardware_type:
            The new type: a class, or a name from ``ELEMENT_REGISTRY``.
        like:
            An element of the new type to take simulation settings from.
        **fields:
            Anything else to set on the new element.

        Returns
        -------
        The new element. This one is left as it was.
        """
        cls = (
            ELEMENT_REGISTRY[hardware_type]
            if isinstance(hardware_type, str)
            else hardware_type
        )
        data = {
            key: copy.deepcopy(getattr(self, key))
            for key in self._RETYPE_KEEPS
            if key in cls.model_fields and getattr(self, key, None) is not None
        }
        data.update(fields)
        old_simulation = getattr(self, "simulation", None)
        simulation_type = cls.model_fields["simulation"].annotation
        if old_simulation is not None and isinstance(
            old_simulation, getattr(simulation_type, "__args__", (simulation_type,))
        ):
            data.setdefault("simulation", old_simulation.model_copy(deep=True))
            return cls(**data)
        new = cls(**data)
        if new.simulation is not None and "simulation" not in fields:
            if like is not None and isinstance(like.simulation, type(new.simulation)):
                new.simulation = like.simulation.model_copy(deep=True)
            if old_simulation is not None:
                shared = old_simulation.model_dump(
                    include=set(type(new.simulation).model_fields)
                )
                new.simulation = new.simulation.model_copy(update=shared)
        return new


class PhysicalBaseElement(Element, _PhysicalAcceleratorElementBase):
    """
    Element with a physical attribute; see :class:`~laura.models.physical.PhysicalElement`.
    """

    physical: Optional[PhysicalElement] = Field(default=None)
    """Physical attributes of the element."""

    aperture: Optional[ApertureElement] = None
    """Aperture attributes of the element [optional]."""

    material: str | Dict | None = None
    """Material attributes of the element [optional]."""

    def model_post_init(self, __context: Any) -> None:
        super().model_post_init(__context)
        self.physical = _coerce_nested_model(self.physical, PhysicalElement)
        # Wire parent reference so _physical_angle can read the bend angle
        if self.physical is not None:
            self.physical._parent = self

    @property
    def bend_angle(self) -> Rotation:
        """
        Bending angle of the element.
        #TODO this probably doesn't do what it should.

        Returns
        -------
            :class:`~laura.models.physical.Rotation`: The rotation attribute of the element.
        """
        return Rotation.from_list([0, 0, 0])

    @property
    def start_angle(self) -> Rotation:
        """
        Initial global rotation angle of the element.
        #TODO this probably doesn't do what it should.
        """
        return self.physical.rotation + self.physical.global_rotation

    @property
    def end_angle(self) -> Rotation:
        """
        Final global rotation angle of the element
        #TODO this probably doesn't do what it should.
        """
        return self.start_angle


class Magnet(PhysicalBaseElement, _MagnetBase):
    """
    Base class for representing magnets.
    """

    hardware_class: str = Field(default="Magnet", frozen=True)
    """Magnet hardware class."""

    magnetic: Optional[MagneticElement] = None
    """Magnetic attributes [optional for a base-level magnet]."""

    simulation: Optional[MagnetSimulationElement] = None
    """Magnet simulation attributes."""

    _NESTED_DEFAULTS = {"simulation": MagnetSimulationElement}

    @property
    def bend_angle(self) -> Rotation:
        """
        Rotation of the magnet based on its bending angle.
        """
        if (
            self.magnetic is not None
            and getattr(self.magnetic, "angle", None) is not None
        ):
            # angle may be stored symbolically as a functional-definition name;
            # geometry needs a number, and KnL() always resolves.
            return Rotation.from_list([0, 0, self.magnetic.KnL(0)])
        return Rotation.from_list([0, 0, 0])

    @property
    def end_angle(self) -> float:
        """End angle of the magnet"""
        return self.start_angle.theta + self.bend_angle.theta


class Dipole(Magnet, _DipoleBase):
    """
    Dipole element.
    """

    hardware_type: str = Field(default="Dipole", frozen=True)
    """Dipole hardware type."""

    magnetic: DipoleMagnet = Field(default_factory=DipoleMagnet)
    """Magnetic attributes of the dipole."""


class Quadrupole(Magnet, _QuadrupoleBase):
    """
    Quadrupole element.
    """

    hardware_type: str = Field(default="Quadrupole", frozen=True)
    """Quadrupole hardware type."""

    magnetic: QuadrupoleMagnet = Field(default_factory=QuadrupoleMagnet)
    """Magnetic attributes of the quadrupole."""


class Sextupole(Magnet, _SextupoleBase):
    """
    Sextupole element.
    """

    hardware_type: str = Field(default="Sextupole", frozen=True)
    """Sextupole hardware type."""

    magnetic: SextupoleMagnet = Field(default_factory=SextupoleMagnet)
    """Magnetic attributes of the sextupole."""


class Octupole(Magnet, _OctupoleBase):
    """
    Octupole element.
    """

    hardware_type: str = Field(default="Octupole", frozen=True)
    """Octupole hardware type."""

    magnetic: OctupoleMagnet = Field(default_factory=OctupoleMagnet)
    """Magnetic attributes of the octupole."""


class Decapole(Magnet, _DecapoleBase):
    """
    Decapole element.
    """

    hardware_type: str = Field(default="Decapole", frozen=True)
    """Decapole hardware type."""

    magnetic: DecapoleMagnet = Field(default_factory=DecapoleMagnet)
    """Magnetic attributes of the decapole."""


class HorizontalCorrector(Dipole, _HorizontalCorrectorBase):
    """
    Horizontal corrector element.
    """

    hardware_type: str = Field(default="Horizontal_Corrector", frozen=True)
    """Horizontal corrector hardware type."""

    magnetic: CorrectorMagnet = Field(default_factory=CorrectorMagnet)
    """Corrector magnetic attributes; only ``horizontal_kick`` (the normal
    component of ``multipoles.K0L``) is expected to be set."""


class VerticalCorrector(Dipole, _VerticalCorrectorBase):
    """
    Vertical corrector element.
    """

    hardware_type: str = Field(default="Vertical_Corrector", frozen=True)
    """Vertical corrector hardware type."""

    magnetic: CorrectorMagnet = Field(default_factory=CorrectorMagnet)
    """Corrector magnetic attributes; only ``vertical_kick`` (the skew
    component of ``multipoles.K0L``) is expected to be set."""


class CombinedCorrector(Dipole, _CombinedCorrectorBase):
    """
    Combined (horizontal + vertical) corrector element.
    """

    hardware_type: str = Field(default="Combined_Corrector", frozen=True)
    """Combined corrector hardware type."""

    magnetic: CombinedCorrectorMagnet = Field(default_factory=CombinedCorrectorMagnet)
    """Per-plane corrector magnetic attributes: a ``horizontal`` and a
    ``vertical`` :class:`~laura.models.magnetic.CorrectorMagnet`."""

    Horizontal_Corrector: str | None = Field(default=None, frozen=True)  # noqa: N815
    """Name of the paired :class:`HorizontalCorrector` element, for hardware/PS
    bookkeeping; a cross-reference, not where the kick strength lives."""

    Vertical_Corrector: str | None = Field(default=None, frozen=True)  # noqa: N815
    """Name of the paired :class:`VerticalCorrector` element; see
    ``Horizontal_Corrector``."""


class Solenoid(Magnet, _SolenoidBase):
    """
    Solenoid element.
    """

    hardware_type: str = Field(default="Solenoid", frozen=True)
    """Solenoid hardware type."""

    magnetic: SolenoidMagnet = Field(default_factory=SolenoidMagnet)
    """Magnetic attributes of the solenoid."""


class CombinedSolenoidQuadrupole(Magnet, _CombinedSolenoidQuadrupoleBase):
    """
    Magnet combining coaxial solenoid and quadrupole fields.
    """

    hardware_type: str = Field(default="CombinedSolenoidQuadrupole", frozen=True)
    """Sol-quad hardware type."""

    magnetic: CombinedSolenoidQuadrupoleMagnet = Field(
        default_factory=CombinedSolenoidQuadrupoleMagnet
    )
    """Magnetic attributes of the sol-quad."""


class NonLinearLens(Magnet, _NonLinearLensBase):
    """
    Non-linear lens element.
    """

    hardware_type: str = Field(default="NonLinearLens", frozen=True)
    """Non-linear lens hardware type."""

    magnetic: NonLinearLensMagnet = Field(default_factory=NonLinearLensMagnet)
    """Magnetic attributes of the non-linear-lens."""


class Wiggler(Magnet, _WigglerBase):
    """
    Wiggler element.
    """

    hardware_type: str = Field(default="Wiggler", frozen=True)
    """Wiggler hardware type."""

    magnetic: WigglerMagnet = Field(default_factory=WigglerMagnet)
    """Magnetic attributes of the wiggler."""

    laser: LaserElement | None = None
    """Laser co-propagating through the wiggler (a laser heater or modulator)."""

    @property
    def deflection_parameter(self) -> float:
        """Peak K: ``strength``, or ``0.934 * B[T] * period[cm]`` from the peak field."""
        m = self.magnetic
        if m.strength:
            return float(m.resolved("strength"))
        return 93.3728962 * float(m.peak_magnetic_field or 0.0) * float(m.period or 0.0)

    @property
    def undulator_length(self) -> float:
        """``num_periods * period`` if both are set, else the element length [m]."""
        m = self.magnetic
        if m.num_periods and m.period:
            return m.num_periods * m.period
        return float(self.physical.length)

    def resonant_wavelength(self, gamma: float) -> float:
        """Wavelength [m] resonant with the wiggler at Lorentz factor ``gamma``."""
        K = self.deflection_parameter
        aw2 = K**2 if self.magnetic.helical else K**2 / 2
        return self.magnetic.period * (1 + aw2) / (2 * gamma**2)

    def laser_energy_modulation(self, gamma: float) -> float:
        """
        Peak energy modulation [eV] the laser gives an on-axis electron at its
        peak, on resonance: ``dE = sqrt(P/P0) * K*L_u*[JJ] / (gamma*sigma_r) * m_e*c**2``,
        with ``P0`` ~8.7 GW and the rms laser spot ``sigma_r = waist/2``.
        Zero without a laser, or with no pulse energy.
        """
        from scipy.special import j0, j1

        laser = self.laser
        if laser is None or laser.peak_power is None:
            return 0.0
        if self.magnetic.helical:
            # planar only; a helical wiggler needs the polarisation-dependent coupling
            raise NotImplementedError(
                "laser modulation is only implemented for planar wigglers"
            )
        if not laser.waist or laser.waist <= 0:
            raise ValueError(f"{self.name}: the laser needs a positive waist")
        K = self.deflection_parameter
        xi = K**2 / (4 + 2 * K**2)
        jj = j0(xi) - j1(xi)
        mc2 = electron_mass * speed_of_light**2
        p0 = (
            4
            * np.pi
            * vacuum_permittivity
            * mc2**2
            * speed_of_light
            / elementary_charge**2
        )
        sigma_r = laser.waist / 2
        return float(
            np.sqrt(laser.peak_power / p0)
            * K
            * self.undulator_length
            * jj
            / (gamma * sigma_r)
            * mc2
            / elementary_charge
        )


class TwissMatch(PhysicalBaseElement, _TwissMatchBase):
    """
    Twiss matching element. Used for changing the Twiss parameters of the beam.
    """

    hardware_type: str = Field(default="TwissMatch", frozen=True)
    """Twiss match hardware type."""

    hardware_class: str = Field(default="TwissMatch", frozen=True)
    """Twiss match hardware class."""

    simulation: Optional[TwissMatchSimulationElement] = None
    """TwissMatch simulation attributes."""

    _NESTED_DEFAULTS = {"simulation": TwissMatchSimulationElement}


class MatrixTransform(PhysicalBaseElement, _MatrixTransformBase):
    """
    Matrix transform element. Applies an instantaneous matrix kick to the beam, up to 3rd order.
    """

    hardware_type: str = Field(default="MatrixTransform", frozen=True)
    """Twiss match hardware type."""

    hardware_class: str = Field(default="Simulation", frozen=True)
    """Twiss match hardware class."""

    simulation: Optional[MatrixTransformSimulationElement] = None
    """Matrix transform simulation attributes."""

    _NESTED_DEFAULTS = {"simulation": MatrixTransformSimulationElement}


class Diagnostic(PhysicalBaseElement, _DiagnosticBase):
    """
    Base class for representing diagnostics.
    """

    hardware_type: str = Field(default="Diagnostic", frozen=True)
    """Diagnostic hardware type."""

    hardware_class: str = Field(default="Diagnostic", frozen=True)
    """Diagnostic hardware class."""

    simulation: Optional[DiagnosticSimulationElement] = None
    """Diagnostic simulation attributes."""

    _NESTED_DEFAULTS = {"simulation": DiagnosticSimulationElement}


class BeamPositionMonitor(Diagnostic, _BeamPositionMonitorBase):
    """
    BPM element.
    """

    hardware_type: str = Field(
        default="Beam_Position_Monitor", frozen=True, alias="BPM"
    )
    """BPM hardware type."""

    hardware_model: str = Field(default="Stripline", frozen=True)
    """BPM hardware model."""

    diagnostic: Optional[BeamPositionMonitorDiagnostic] = None
    """BPM diagnostic attributes."""

    _NESTED_DEFAULTS = {"diagnostic": BeamPositionMonitorDiagnostic}


class BeamArrivalMonitor(Diagnostic, _BeamArrivalMonitorBase):
    """
    BAM element.
    """

    hardware_type: str = Field(default="Beam_Arrival_Monitor", frozen=True, alias="BAM")
    """BAM hardware type."""

    hardware_model: str = Field(default="DESY", frozen=True)
    """BAM hardware model."""

    diagnostic: Optional[BeamArrivalMonitorDiagnostic] = None
    """BAM diagnostic attributes."""

    _NESTED_DEFAULTS = {"diagnostic": BeamArrivalMonitorDiagnostic}


class BunchLengthMonitor(Diagnostic, _BunchLengthMonitorBase):
    """
    BLM element.
    """

    hardware_type: str = Field(default="Bunch_Length_Monitor", frozen=True, alias="BLM")
    """BLM hardware type."""

    hardware_model: str = Field(default="CDR", frozen=True)
    """BLM hardware model."""

    diagnostic: Optional[BunchLengthMonitorDiagnostic] = None
    """BLM diagnostic attributes."""

    _NESTED_DEFAULTS = {"diagnostic": BunchLengthMonitorDiagnostic}


class PhotonMonitor(Diagnostic, _PhotonMonitorBase):
    """
    Photon monitor element.
    """

    hardware_type: str = Field(
        default="Photon_Monitor",
        frozen=True,
    )
    """Photon monitor hardware type."""

    hardware_model: str = Field(default="Photon_Monitor", frozen=True)
    """Photon monitor hardware model."""

    diagnostic: Optional[PhotonIntensityMonitorDiagnostic] = None
    """Diagnostic attributes of the intensity monitor."""

    _NESTED_DEFAULTS = {"diagnostic": PhotonIntensityMonitorDiagnostic}


class Camera(Diagnostic, _CameraBase):
    """
    Camera element.
    """

    hardware_type: str = Field(default="Camera", frozen=True)
    """Camera hardware type."""

    hardware_model: str = Field(default="PCO", frozen=True)
    """Camera hardware model."""

    diagnostic: Optional[CameraDiagnostic] = None
    """Camera diagnostic attributes, including the sensor geometry."""

    _NESTED_DEFAULTS = {"diagnostic": CameraDiagnostic}


class Screen(Diagnostic, _ScreenBase):
    """
    Screen element.
    """

    hardware_type: str = Field(default="Screen", frozen=True)
    """Screen hardware type."""

    hardware_model: str = Field(default="YAG", frozen=True)
    """Screen hardware model."""

    diagnostic: Optional[ScreenDiagnostic] = None
    """Screen diagnostic attributes."""

    controls: ScreenControlsInformation | None = None
    """Screen control attributes of the element."""

    _NESTED_DEFAULTS = {"diagnostic": ScreenDiagnostic}


class WireScanner(Diagnostic, _WireScannerBase):
    """
    Wire scanner element: thin wires stepped through the beam to measure its
    transverse profile. Unrelated to :class:`Wire`, the beam-beam compensating
    wire.
    """

    hardware_type: str = Field(default="WireScanner", frozen=True)
    """Wire scanner hardware type."""

    material: str | Dict | None = "carbon"
    """Material of the scanning wire."""

    diagnostic: Optional[WireScannerDiagnostic] = None
    """Wire-scanner diagnostic attributes."""

    _NESTED_DEFAULTS = {"diagnostic": WireScannerDiagnostic}


class ChargeDiagnostic(Diagnostic, _ChargeDiagnosticBase):
    """
    Generic charge diagnostic element.
    """

    hardware_type: str = Field(default="ChargeDiagnostic", frozen=True)
    """Charge diagnostic hardware type."""

    diagnostic: Optional[ChargeDiagnosticElement] = None
    """Charge diagnostic attributes; inherited by the WCM/Faraday cup/ICT subclasses."""

    _NESTED_DEFAULTS = {"diagnostic": ChargeDiagnosticElement}


class WallCurrentMonitor(ChargeDiagnostic, _WallCurrentMonitorBase):
    """
    WCM charge diagnostic element.
    """

    hardware_type: str = Field(default="Wall_Current_Monitor", frozen=True, alias="WCM")
    """WCM hardware type."""


class FaradayCupMonitor(ChargeDiagnostic, _FaradayCupMonitorBase):
    """
    FCM charge diagnostic element.
    """

    hardware_type: str = Field(default="Faraday_Cup_Monitor", frozen=True, alias="FCM")
    """FCM hardware type."""


class IntegratedCurrentTransformer(ChargeDiagnostic, _IntegratedCurrentTransformerBase):
    """
    ICT charge diagnostic element.
    """

    hardware_type: str = Field(
        default="Integrated_Current_Transformer", frozen=True, alias="ICT"
    )
    """ICT hardware type."""


class Stage(PhysicalBaseElement, _StageBase):
    """
    Moveable stage element.
    """

    hardware_class: str = Field(default="Stage", frozen=True)
    """Moveable stage hardware class."""

    hardware_type: str = Field(default="Stage", frozen=True)
    """Moveable stage hardware type."""

    hardware_model: str = Field(default="Stage", frozen=True)
    """Moveable stage hardware model."""


class VacuumGauge(PhysicalBaseElement, _VacuumGaugeBase):
    """
    Vacuum gauge element.
    """

    hardware_class: str = Field(default="Vacuum", frozen=True)
    """Vacuum gauge hardware class."""

    hardware_type: str = Field(default="VacuumGauge", frozen=True)
    """Vacuum gauge hardware type."""

    hardware_model: str = Field(default="IMG", frozen=True)
    """Vacuum gauge hardware model."""


class Laser(PhysicalBaseElement, _LaserBase):
    """
    Laser element.
    """

    hardware_class: str = Field(default="Laser", frozen=True)
    """Laser hardware type."""

    hardware_type: str = Field(default="Laser", frozen=True)
    """Laser hardware type."""

    hardware_model: str = Field(default="Laser", frozen=True)
    """Laser hardware model."""

    _NESTED_DEFAULTS = {"laser": LaserElement}


class LaserEnergyMeter(Element, _LaserEnergyMeterBase):
    """
    Laser energy meter element.
    """

    hardware_class: str = Field(default="Laser", frozen=True)
    """Laser energy meter hardware class."""

    hardware_type: str = Field(default="LaserEnergyMeter", frozen=True)
    """Laser energy meter hardware type."""

    hardware_model: str = Field(default="Gentec Photodiode", frozen=True)
    """Laser energy meter hardware model.
    #TODO should be manufacturer?"""

    _NESTED_DEFAULTS = {"laser": LaserEnergyMeterElement}


class LaserHalfWavePlate(Element, _LaserHalfWavePlateBase):
    """
    Laser half-wave plate element.
    """

    hardware_class: str = Field(default="Laser", frozen=True)
    """Laser half-wave plate hardware class."""

    hardware_type: str = Field(default="LaserHalfWavePlate", frozen=True)
    """Laser half-wave plate element type."""

    hardware_model: str = Field(default="Newport", frozen=True)
    """Laser half-wave plate hardware model.
    #TODO should be manufacturer?"""

    _NESTED_DEFAULTS = {"laser": LaserHalfWavePlateElement}


class LaserMirror(Element, _LaserMirrorBase):
    """
    Laser mirror element.
    """

    hardware_class: str = Field(default="Laser", frozen=True)
    """Laser mirror hardware class."""

    hardware_type: str = Field(default="LaserMirror", frozen=True)
    """Laser mirror hardware type."""

    hardware_model: str = Field(default="Planar", frozen=True)
    """Laser mirror hardware model."""

    controls: MirrorControlsInformation | None = None
    """Laser mirror control attributes of the element."""


class LaserAttenuator(Element, _LaserAttenuatorBase):
    """
    Laser attenuator element.
    """

    hardware_class: str = Field(default="Laser", frozen=True)
    """Laser attenuator hardware class."""

    hardware_type: str = Field(default="LaserAttenuator", frozen=True)
    """Laser attenuator hardware type."""

    pass


class Plasma(PhysicalBaseElement, _PlasmaBase):
    """
    Plasma element.
    """

    hardware_class: str = Field(default="Plasma", frozen=True)
    """Plasma hardware class."""

    hardware_type: str = Field(default="Plasma", frozen=True)
    """Plasma hardware type."""

    simulation: Optional[PlasmaSimulationElement] = None
    """Plasma simulation attributes."""

    plasma: Optional[PlasmaElement] = None
    """Plasma attributes."""

    laser: Optional[LaserElement] = None
    """Laser attributes; None for a beam-driven stage."""

    # No "laser" default: a stage without one is beam-driven, and codes tell the
    # two apart by ``laser is None``.
    _NESTED_DEFAULTS = {
        "simulation": PlasmaSimulationElement,
        "plasma": PlasmaElement,
    }

    @property
    def length(self) -> float:
        """The plasma's physical length [m]; named explicitly because a laser's field map has a ``length`` too."""
        return self.physical.length

    @length.setter
    def length(self, value: float) -> None:
        self.physical.length = value

    def model_post_init(self, __context: Any) -> None:
        super().model_post_init(__context)
        self._check_profile_fits()

    def _check_profile_fits(self) -> None:
        """
        Warn if the density profile runs past the end of the element.

        Codes track a plasma stage for exactly its ``length``, so any of the
        profile beyond it -- usually the down-ramp -- is silently dropped.
        """
        if self.plasma is None or self.physical is None:
            return
        end = self.plasma.profile_end
        length = self.physical.length or 0.0
        if end is not None and end > length * (1 + 1e-9):
            warnings.warn(
                f"The density profile of {self.name} ends at {end:.6g} m "
                f"(density_profile_start + ramp_up + plateau + ramp_down), past "
                f"the element length of {length:.6g} m; the profile beyond the "
                "element is not tracked. Lengthen the element or shorten the "
                "profile."
            )


class PlasmaLens(PhysicalBaseElement, _PlasmaLensBase):
    """
    Active plasma lens element.
    """

    hardware_class: str = Field(default="Plasma", frozen=True)
    """Plasma lens hardware class."""

    hardware_type: str = Field(default="PlasmaLens", frozen=True)
    """Plasma lens hardware type."""

    simulation: Optional[PlasmaSimulationElement] = None
    """Plasma simulation attributes, used when wakefields are modelled."""

    plasma: Optional[PlasmaElement] = None
    """Capillary plasma, used when wakefields are modelled."""

    _NESTED_DEFAULTS = {
        "simulation": PlasmaSimulationElement,
        "plasma": PlasmaElement,
    }


class Lighting(Element, _LightingBase):
    """
    Lighting element.
    """

    hardware_class: str = Field(default="Lighting", frozen=True)
    """Lighting hardware class."""

    hardware_type: str = Field(default="Lighting", frozen=True)
    """Lighting hardware type."""

    hardware_model: str = Field(default="LED", frozen=True)
    """Lighting hardware model."""

    _NESTED_DEFAULTS = {"lights": LightingElement}


class PowerSupply(Element):
    """
    Generic power supply element.

    Used to represent standalone power-supply units that feed other components
    (for example magnets and RF chains) through control-signal connectivity.
    """

    hardware_class: str = Field(default="Generic", frozen=True)
    """Power supply hardware class."""

    hardware_type: str = Field(default="PowerSupply", frozen=True)
    """Power supply hardware type."""

    hardware_model: str = Field(default="GenericPowerSupply", frozen=True)
    """Power supply hardware model."""


class PID(Element, _PIDBase):
    """
    Proportional-integral-derivative feedback element.
    """

    hardware_class: str = Field(default="Feedback", frozen=True)
    """PID hardware class."""

    hardware_type: str = Field(default="PID", frozen=True)
    """PID hardware type."""

    hardware_model: str = Field(default="RF", frozen=True)
    """PID hardware model."""

    PID: PIDElement = Field(default_factory=PIDElement)
    """PID attributes of the element."""


class LowLevelRF(Element, _LowLevelRFBase):
    """
    Low-level RF element.
    """

    hardware_class: str = Field(default="RF", frozen=True)
    """LLRF hardware class."""

    hardware_type: str = Field(default="Low_Level_RF", frozen=True)
    """LLRF hardware type."""

    hardware_model: str = Field(default="Libera", frozen=True)
    """LLRF hardware model."""

    LLRF: LowLevelRFElement = Field(default_factory=LowLevelRFElement)
    """LLRF attributes of the element."""


class RFCavity(PhysicalBaseElement, _RFCavityBase):
    """
    RFCavity element.
    """

    hardware_class: str = Field(default="RF", frozen=True)
    """RF cavity hardware class."""

    hardware_type: str = Field(default="RFCavity", frozen=True)
    """RF cavity hardware type."""

    hardware_model: str = Field(default="SBand", frozen=True)
    """RF cavity hardware model."""

    simulation: Optional[RFCavitySimulationElement] = None
    """RF cavity simulation attributes."""

    cavity: Optional[RFCavityElement] = None
    """RF cavity structure parameters."""

    _cavity_model: ClassVar[type] = RFCavityElement
    """Which model fills an empty ``cavity``."""

    _NESTED_DEFAULTS = {"simulation": RFCavitySimulationElement}

    def model_post_init(self, __context: Any) -> None:
        super().model_post_init(__context)
        if self.cavity is None:
            self.cavity = type(self)._cavity_model()


class Wakefield(PhysicalBaseElement, _WakefieldBase):
    """
    Wakefield element.
    """

    hardware_class: str = Field(default="Wakefield", frozen=True)
    """Wakefield hardware class."""

    hardware_type: str = Field(default="Wakefield", frozen=True)
    """Wakefield hardware type."""

    hardware_model: str = Field(default="Dielectric", frozen=True)
    """Wakefield hardware model."""

    cavity: Optional[WakefieldElement] = None
    """Wakefield structure parameters."""

    simulation: Optional[WakefieldSimulationElement] = None
    """Wakefield simulation attributes."""

    _NESTED_DEFAULTS = {
        "cavity": WakefieldElement,
        "simulation": WakefieldSimulationElement,
    }


class RFDeflectingCavity(RFCavity, _RFDeflectingCavityBase):
    """
    RF Deflecting Cavity element.
    """

    hardware_type: str = Field(default="RFDeflectingCavity", frozen=True)
    """RF deflecting cavity hardware type."""

    hardware_model: str = Field(default="SBand", frozen=True)
    """RF deflecting cavity hardware model."""

    cavity: Optional[RFDeflectingCavityElement] = None
    """Deflecting-cavity RF structure parameters."""

    _cavity_model: ClassVar[type] = RFDeflectingCavityElement

    _NESTED_DEFAULTS = {"simulation": RFCavitySimulationElement}


class CrabCavity(RFCavity, _CrabCavityBase):
    """
    Crab Cavity element.
    """

    hardware_type: str = Field(default="CrabCavity", frozen=True)
    """Crab cavity hardware type."""

    hardware_model: str = Field(default="SBand", frozen=True)
    """Crab cavity hardware model."""

    cavity: Optional[RFDeflectingCavityElement] = None
    """Crab-cavity RF structure parameters."""

    _cavity_model: ClassVar[type] = RFDeflectingCavityElement

    _NESTED_DEFAULTS = {"simulation": RFCavitySimulationElement}


class RFModulator(Element, _RFModulatorBase):
    """
    RF Modulator element.
    """

    hardware_class: str = Field(default="RF", frozen=True)
    """RF modulator hardware class."""

    hardware_type: str = Field(default="RFModulator", frozen=True)
    """RF modulator hardware type."""

    hardware_model: str = Field(default="Thales", frozen=True)
    """RF modulator hardware model.
    #TODO move to manufacturer?"""

    _NESTED_DEFAULTS = {"modulator": RFModulatorElement}


class RFProtection(Element, _RFProtectionBase):
    """
    RF Protection element.
    """

    hardware_class: str = Field(default="RF", frozen=True)
    """RF protection hardware class."""

    hardware_type: str = Field(default="RFProtection", frozen=True)
    """RF protection hardware type."""

    hardware_model: str = Field(default="PROT", frozen=True)
    """RF protection hardware model."""

    modulator: RFProtectionElement = Field(default_factory=RFProtectionElement)
    """RF protection attributes of the element."""


class RFHeartbeat(Element, _RFHeartbeatBase):
    """
    RF Heartbeat element.
    """

    hardware_class: str = Field(default="RF", frozen=True)
    """RF heartbeat hardware class."""

    hardware_type: str = Field(default="RFHeartbeat", frozen=True)
    """RF heartbeat hardware type."""

    _NESTED_DEFAULTS = {"heartbeat": RFHeartbeatElement}


class Shutter(PhysicalBaseElement, _ShutterBase):
    """
    Shutter element.
    """

    hardware_class: str = Field(default="Shutter", frozen=True)
    """Shutter hardware class"""

    hardware_type: str = Field(default="Shutter", frozen=True)
    """Shutter hardware type"""

    controls: ShutterControlsInformation | None = None
    """Shutter control attributes of the element."""

    _NESTED_DEFAULTS = {"shutter": ShutterElement}


class TargetElement(_TargetElementBase):
    """Transverse shape of a target block."""


class Target(PhysicalBaseElement, _TargetBase):
    """
    A block of material in the beam: a radiator, converter or foil, as BDSIM's
    ``target``; a drift in codes without material interactions.
    """

    hardware_class: str = Field(default="Target", frozen=True)
    """Target hardware class"""

    hardware_type: str = Field(default="Target", frozen=True)
    """Target hardware type"""

    _NESTED_DEFAULTS = {"target": TargetElement}


class CrystalElement(_CrystalElementBase):
    """Geometry, orientation and lattice of a bent crystal (silicon's lattice by default)."""


class Crystal(PhysicalBaseElement, _CrystalBase):
    """
    A bent crystal in the beam, centred on it.
    """

    hardware_class: str = Field(default="Target", frozen=True)
    """Crystal hardware class: material in the beam, as a target"""

    hardware_type: str = Field(default="Crystal", frozen=True)
    """Crystal hardware type"""

    _NESTED_DEFAULTS = {"crystal": CrystalElement}


class Valve(PhysicalBaseElement, _ValveBase):
    """
    Vacuum valve element.
    """

    hardware_class: str = Field(default="Vacuum", frozen=True)
    """Valve hardware class."""

    hardware_type: str = Field(default="Valve", frozen=True)
    """Valve hardware type."""

    _NESTED_DEFAULTS = {"valve": ValveElement}


class Marker(PhysicalBaseElement, _MarkerBase):
    """
    Marker element.
    """

    hardware_class: str = Field(default="Marker", frozen=True)
    """Marker hardware type."""

    hardware_type: str = Field(default="Marker", frozen=True)
    """Marker hardware type."""

    hardware_model: str = Field(default="Simulation", frozen=True)
    """Marker hardware model."""

    simulation: Optional[DiagnosticSimulationElement] = None
    """Marker simulation attributes."""

    _NESTED_DEFAULTS = {"simulation": DiagnosticSimulationElement}


class Aperture(PhysicalBaseElement, _ApertureBase):
    """
    Aperture element.
    """

    hardware_class: str = Field(default="Aperture", frozen=True)
    """Aperture hardware class."""

    hardware_type: str = Field(default="Aperture", frozen=True)
    """Aperture hardware type."""

    hardware_model: str = Field(default="Simulation", frozen=True)
    """Aperture hardware model."""

    _NESTED_DEFAULTS = {"aperture": ApertureElement}


class Collimator(Aperture, _CollimatorBase):
    """
    Collimator element.
    """

    hardware_type: str = Field(default="Collimator", frozen=True)
    """Collimator hardware type."""

    hardware_model: str = Field(default="Simulation", frozen=True)
    """Collimator hardware model."""


class Drift(PhysicalBaseElement, _DriftBase):
    """
    Drift element.
    """

    hardware_class: str = Field(default="Drift", frozen=True)
    """Drift hardware class."""

    hardware_type: str = Field(default="Drift", frozen=True)
    """Drift hardware type."""

    simulation: Optional[DriftSimulationElement] = None
    """Drift simulation attributes."""

    _NESTED_DEFAULTS = {"simulation": DriftSimulationElement}


class ElectrostaticSeparator(PhysicalBaseElement, _ElectrostaticSeparatorBase):
    """
    Electrostatic separator element: a static-field electrode pair providing a
    transverse deflection (see the MAD-X ``ELSEPARATOR`` element; no equivalent
    exists in ELEGANT or Xsuite).
    """

    hardware_type: str = Field(default="ElectrostaticSeparator", frozen=True)
    """Electrostatic separator hardware type."""

    hardware_class: str = Field(default="ElectrostaticSeparator", frozen=True)
    """Electrostatic separator hardware class."""

    simulation: Optional[ElectrostaticSeparatorSimulationElement] = None
    """Electrostatic-separator simulation attributes."""

    _NESTED_DEFAULTS = {"simulation": ElectrostaticSeparatorSimulationElement}


class ACDipole(PhysicalBaseElement, _ACDipoleBase):
    """
    Base class for AC dipole / tune-exciter elements: a thin, RF-driven kicker
    used for AC-dipole tune and optics measurements (see the MAD-X
    ``HACDIPOLE``/``VACDIPOLE`` elements and the Xsuite ``ACDipole`` element).
    """

    hardware_class: str = Field(default="ACDipole", frozen=True)
    """AC dipole hardware class."""

    simulation: Optional[ACDipoleSimulationElement] = None
    """AC-dipole simulation attributes."""

    _NESTED_DEFAULTS = {"simulation": ACDipoleSimulationElement}


class HorizontalACDipole(ACDipole, _HorizontalACDipoleBase):
    """
    Horizontal AC dipole / tune-exciter element.
    """

    hardware_type: str = Field(default="Horizontal_AC_Dipole", frozen=True)
    """Horizontal AC dipole hardware type."""


class VerticalACDipole(ACDipole, _VerticalACDipoleBase):
    """
    Vertical AC dipole / tune-exciter element.
    """

    hardware_type: str = Field(default="Vertical_AC_Dipole", frozen=True)
    """Vertical AC dipole hardware type."""


class Wire(PhysicalBaseElement, _WireBase):
    """
    Compensating wire element: a current-carrying wire used for long-range
    beam-beam compensation (see the MAD-X ``WIRE`` element and the Xsuite
    ``Wire`` element).
    """

    hardware_type: str = Field(default="Wire", frozen=True)
    """Wire hardware type."""

    hardware_class: str = Field(default="Wire", frozen=True)
    """Wire hardware class."""

    simulation: Optional[WireSimulationElement] = None
    """Wire simulation attributes."""

    _NESTED_DEFAULTS = {"simulation": WireSimulationElement}


class BeamBeam(PhysicalBaseElement, _BeamBeamBase):
    """
    Beam-beam interaction element: a weak-strong kick representing the
    electromagnetic field of an opposing (colliding) bunch (see the MAD-X
    ``BEAMBEAM`` element).
    """

    hardware_type: str = Field(default="BeamBeam", frozen=True)
    """Beam-beam hardware type."""

    hardware_class: str = Field(default="BeamBeam", frozen=True)
    """Beam-beam hardware class."""

    simulation: Optional[BeamBeamSimulationElement] = None
    """Beam-beam simulation attributes."""

    _NESTED_DEFAULTS = {"simulation": BeamBeamSimulationElement}


class RFMultipole(PhysicalBaseElement, _RFMultipoleBase):
    """
    Thin RF multipole element: a zero-length multipole kick whose strength
    oscillates at an RF frequency, up to 5th order (see the MAD-X
    ``RFMULTIPOLE`` element and the Xsuite ``RFMultipole`` element).
    """

    hardware_type: str = Field(default="RFMultipole", frozen=True)
    """RF multipole hardware type."""

    hardware_class: str = Field(default="RFMultipole", frozen=True)
    """RF multipole hardware class."""

    simulation: Optional[RFMultipoleSimulationElement] = None
    """RF-multipole simulation attributes."""

    _NESTED_DEFAULTS = {"simulation": RFMultipoleSimulationElement}


ELEMENT_REGISTRY: dict[str, type] = {
    _field.default: _cls
    for _cls in list(vars().values())
    if isinstance(_cls, type)
    and issubclass(_cls, Element)
    and (_field := _cls.model_fields.get("hardware_type")) is not None
    and isinstance(_field.default, str)
    and _field.default != "Generic"
}


from laura._compat import deprecated_aliases  # noqa: E402

__getattr__ = deprecated_aliases(
    __name__,
    globals(),
    {
        "Beam_Arrival_Monitor": "BeamArrivalMonitor",
        "Beam_Position_Monitor": "BeamPositionMonitor",
        "Bunch_Length_Monitor": "BunchLengthMonitor",
        "Combined_Corrector": "CombinedCorrector",
        "Faraday_Cup_Monitor": "FaradayCupMonitor",
        "Horizontal_AC_Dipole": "HorizontalACDipole",
        "Horizontal_Corrector": "HorizontalCorrector",
        "Integrated_Current_Transformer": "IntegratedCurrentTransformer",
        "Low_Level_RF": "LowLevelRF",
        "Photon_Monitor": "PhotonMonitor",
        "Vertical_AC_Dipole": "VerticalACDipole",
        "Vertical_Corrector": "VerticalCorrector",
        "Wall_Current_Monitor": "WallCurrentMonitor",
        "baseElement": "BaseElement",
    },
)
