import json
import re
from copy import deepcopy
from textwrap import wrap
from typing import TYPE_CHECKING, Any, Dict, List, Literal, Optional
from warnings import warn

import numpy as np
from pydantic import PositiveInt

if TYPE_CHECKING:
    from cheetah import Segment
    from ocelot.cpbd.magnetic_lattice import MagneticLattice
    from pybdsim.Builder import Machine
    from wake_t import Beamline
    from xtrack import Line

from ...models.base_models import IgnoreExtra
from ...models.constants import electron_mass, elementary_charge, speed_of_light
from ...models.element_list import SectionLattice
from ..utils.reference import Reference, reference_momentum
from ...models.rf import WakefieldElement
from ...models.simulation import (
    DiagnosticSimulationElement,
    TwissMatchSimulationElement,
    WakefieldSimulationElement,
)
from ..utils.alignment import sagitta, to_frame
from ..utils.bmad import (
    BmadBody,
    bmad_beginning_datum,
    bmad_leading_drift,
    bmad_patch,
    bmad_patch_values,
    bmad_safe_names,
)
from ..utils.fields import FieldMap
from ..utils.functions import (
    bmad_functional_definitions,
    cavity_energy_gain,
    elegant_functional_definitions,
    functional_fields,
    madx_functional_definitions,
    sanitize_string,
)
from ..utils.pals import (
    PalsBeamLine,
    fold_repeated_cells,
    pals_document,
    pals_safe_names,
)
from .ac_dipole import ACDipoleTranslator
from .aperture import ApertureTranslator
from .cavity import RFCavityTranslator
from .codes.bdsim import use_before_samplers
from .codes.cheetah import set_cheetah_tracking_method
from .codes import (
    astra_unsupported,
    bdsim_unsupported,
    bmad_unsupported,
    cheetah_unsupported,
    csrtrack_unsupported,
    elegant_unsupported,
    genesis_unsupported,
    gpt_unsupported,
    madx_unsupported,
    ocelot_unsupported,
    opal_unsupported,
    pals_unsupported,
    rftrack_unsupported,
    slipstream_unsupported,
    wake_t_unsupported,
    xsuite_unsupported,
)
from .codes.gpt import GptCcs, GptDtMinT, GptZMinMax
from .codes.slipstream import SlipstreamElement
from .converter import translate_elements
from .diagnostic import DiagnosticTranslator
from .magnet import MagnetTranslator, SolenoidTranslator, ocelot_field_map_solenoid
from .matrix import MatrixTransformTranslator, madx_gamma
from .wake import WakefieldTranslator


def _s_bounds(element) -> tuple:
    """Arc-length positions of an element's entrance and exit faces.

    ``physical.s`` is the middle of the element, and is only set once
    ``resolve_positions`` has run; before that the trajectory, or failing that
    the raw z of the middle, is the best available answer.
    """
    physical = element.physical
    middle = physical.s
    if middle is None:
        trajectory = getattr(physical, "_trajectory", None)
        middle = (
            trajectory.s_at_xyz(physical.middle)
            if trajectory is not None
            else physical.middle.z
        )
    half_length = physical.length / 2
    return middle - half_length, middle + half_length


unsupported_elements = {
    "bmad": bmad_unsupported,
    "astra": astra_unsupported,
    "bdsim": bdsim_unsupported,
    "cheetah": cheetah_unsupported,
    "csrtrack": csrtrack_unsupported,
    "elegant": elegant_unsupported,
    "fbpic": [],  # to_fbpic skips, with a warning, every element but plasmas, lasers and drifts
    "genesis": genesis_unsupported,
    "gpt": gpt_unsupported,
    "hipace": [],  # to_hipace skips, with a warning, every element but plasmas and drifts
    "impactx": [],  # impactx_conversion.to_dicts already warns per element it writes as a drift
    "madx": madx_unsupported,
    "narad": pals_unsupported,  # NARAD elements are written by the PALS writer
    "ocelot": ocelot_unsupported,
    "opal": opal_unsupported,
    "slipstream": slipstream_unsupported,
    "pals": pals_unsupported,
    "rftrack": rftrack_unsupported,
    "wake_t": wake_t_unsupported,
    "warpx": [],  # to_warpx skips, with a warning, every element but plasmas and drifts
    "xsuite": xsuite_unsupported,
}

_BMAD_SPACE_CHARGE_COM = {
    "n_bin": "number_of_bins",
    "ds_track_step": "step_size",
    "beam_chamber_height": "chamber_height",
    "n_shield_images": "shield_images",
    "particle_bin_span": "bin_span",
    "lsc_sigma_cutoff": "sigma_cutoff",
}
"""Bmad's ``space_charge_com`` namelist against the section fields holding it,
in the order the header states them."""


def fix_ring_reference(translators: dict, geometry) -> None:
    """In a closed section, write every cavity with ``change_p0 = 0``: a ring's
    reference is its design momentum, which a cavity restores energy about
    rather than carries."""
    if getattr(geometry, "value", geometry) != "closed":
        return
    for translator in translators.values():
        simulation = getattr(translator, "simulation", None)
        if simulation is not None and "change_p0" in type(simulation).model_fields:
            simulation.change_p0 = 0


def _bdsim_rigidity_after(cavity, Brho: float) -> float:
    """``Brho`` past a written BDSIM ``rfcavity`` (or its slices), raised as
    BDSIM's design particle is for its default ``constantinz`` field: by
    ``gradient * l * cos(phase)`` per unit charge, whatever the frequency
    (``BDSBeamlineIntegral::Integrate``)."""
    # an electron's mass, as to_gpt; a user cavityFieldType=pillbox adds a transit-time factor
    mc2 = electron_mass * speed_of_light**2 / elementary_charge
    gain = sum(
        float(s.get("gradient", 0.0)) * float(s["l"]) * np.cos(float(s.get("phase", 0.0)))
        for s in (cavity if isinstance(cavity, list) else [cavity])
    )
    kinetic = np.hypot(Brho * speed_of_light, mc2) - mc2 + gain
    return float(np.copysign(np.sqrt(kinetic * (kinetic + 2 * mc2)) / speed_of_light, Brho))


class SectionLatticeTranslator(SectionLattice):
    """
    Translator class for converting a :class:`~laura.models.element_list.SectionLattice` instance into a string or
    object that can be understood by various simulation codes.
    """

    directory: str = "."
    """Directory to which files will be written."""

    astra_headers: Dict = {}
    """Headers for ASTRA input file; see :class:`~laura.translator.converters.codes.astra.AstraHeader`
    and its child classes."""

    csrtrack_headers: Dict = {}
    """Headers for CSRTrack input file; see :class:`~laura.translator.converters.codes.csrtrack.CsrTrackElement`
    and its child classes."""

    gpt_headers: Dict = {}
    """Headers for GPT input file; see :class:`~laura.translator.converters.codes.gpt.GptElement`
    and its child classes."""

    gpt_screen_positions: Dict = {}
    """``{element name: z}`` of each GPT screen as written by :meth:`to_gpt`; past a
    dipole, z is measured in that dipole's ccs rather than the survey frame."""

    opal_headers: Dict = {}
    """Headers for OPAL input file; see :class:`~laura.translator.converters.codes.opal.OpalHeader`
    and its child classes.
    
    WARNING: OPAL not fully benchmarked / tested.
    """

    csr_enable: Optional[bool] = None
    """Flag to enable calculation of CSR in the drifts synthesised between
    elements. ``None`` follows the lattice -- see :meth:`_collective_flag`."""

    lsc_enable: Optional[bool] = None
    """Flag to enable calculation of LSC in the drifts synthesised between
    elements. ``None`` follows the lattice -- see :meth:`_collective_flag`."""

    sr_enable: Optional[bool] = None
    """Flag to enable synchrotron-radiation energy loss (Bmad's
    ``radiation_damping_on``). ``None`` follows the lattice."""

    isr_enable: Optional[bool] = None
    """Flag to enable incoherent synchrotron-radiation emittance growth (Bmad's
    ``radiation_fluctuations_on``). ``None`` follows the lattice."""

    wakefield_enable: bool = True
    """Flag to enable structure wakefields on accelerating cavities."""

    tw_focusing: bool = True
    """Flag to use travelling-wave focusing for TravellingWave cavities;
    see :attr:`~laura.translator.converters.cavity.RFCavityTranslator.tw_focusing`."""

    beam_outputs: bool = True
    """Dump the beam distribution wherever each code's lattice normally does; off, only
    at the end. ASTRA, Ocelot, Bmad, MAD-X, ImpactX and Wake-T ignore it."""

    cheetah_tracking_method: Literal["auto", "linear", "second_order"] = "auto"
    """Tracking method for Cheetah's drifts, quadrupoles, dipoles and (as ``drift_kick_drift``
    for ``second_order``) transverse deflecting cavities. ``second_order`` is
    better but slower. ``auto`` writes ``linear``, for
    :func:`~laura.translator.converters.codes.cheetah.choose_cheetah_tracking_method`
    to raise to ``second_order`` if the beam needs it."""

    cheetah_patches: bool = False
    """Follow sideways steps and turns in the layout with Cheetah ``Patch`` elements
    (Cheetah >= 0.8.5); below 10 um / 10 urad they are taken
    as layout rounding. Off by default: a dipole stored at zero angle where the layout
    bends then steers the beam off the axis, where Cheetah otherwise tracks straight through."""

    opal_version: str = "202210"
    """Version of OPAL to write for; propagated to the elements, which use it
    where classic OPAL and OPAL-X take different conventions."""

    lsc_bins: PositiveInt = 20
    """Number of LSC bins for drifts."""

    verbose: bool = False
    """Print debug messages and warnings"""

    @classmethod
    def from_section(cls, section: SectionLattice) -> "SectionLatticeTranslator":
        """
        Method for creating an instance of this class based on an existing
        :class:`~laura.models.element_list.SectionLattice`.

        Parameters
        ----------
        section: SectionLattice
            The existing :class:`~laura.models.element_list.SectionLattice`

        Returns
        -------
        :class:`~laura.translator.converters.section.SectionLatticeTranslator`
            An instance of this class.

        """
        return cls.model_validate(
            {
                "name": section.model_copy().name,
                "order": section.model_copy().order,
                "elements": section.model_copy().elements,
                "master_lattice": section.model_copy().master_lattice,
                "functional_definitions": section.functional_definitions,
                "resolve_functional": section.resolve_functional,
                "geometry": section.geometry,
                "reference_energy": section.reference_energy,
                "revolution_frequency": section.revolution_frequency,
                "space_charge": section.space_charge,
                "beampipe_aperture_type": section.beampipe_aperture_type,
                "beampipe_size": section.beampipe_size,
                "beampipe_material": section.beampipe_material,
            }
        )

    def _collective_flag(self, flag: str) -> bool:
        """Resolved ``csr_enable``/``lsc_enable``: an explicit setting wins,
        otherwise follow the lattice via :meth:`~SectionLattice._collective_default`.
        """
        explicit = getattr(self, flag)
        return self._collective_default(flag) if explicit is None else explicit

    def _translate(self, elements=None) -> dict:
        """
        Translate ``elements`` (by default this section's own elements, without
        drifts) with :func:`~laura.translator.converters.converter.translate_elements`.
        """
        if elements is None:
            elements = list(self.elements.elements.values())
        return translate_elements(
            elements,
            master_lattice=self.master_lattice,
            directory=self.directory,
            verbose=self.verbose,
            beam_outputs=self.beam_outputs,
        )

    @staticmethod
    def _end_screen(lastelem, output_filename: str, physical) -> DiagnosticTranslator:
        """A screen named ``end_screen`` placed at ``physical``, after ``lastelem``."""
        return DiagnosticTranslator(
            name="end_screen",
            hardware_class="Diagnostic",
            hardware_type="Diagnostic",
            machine_area=lastelem.machine_area,
            simulation=DiagnosticSimulationElement(output_filename=output_filename),
            physical=physical,
        )

    def _reference(
        self,
        Brho: float | None = None,
        momentum: float | None = None,
        energy: float | None = None,
        particle: str | None = None,
        fallback: bool = True,
    ) -> Reference | None:
        """
        The reference momentum at the start of the section, from at most one of a signed rigidity ``Brho`` [T m],
        a ``momentum`` [eV/c] or a total ``energy`` [eV] of ``particle`` (electron if unnamed), else (if
        ``fallback``) from :attr:`reference_energy`; see
        :func:`~laura.translator.utils.reference.reference_momentum`.
        """
        return reference_momentum(
            Brho=Brho,
            momentum=momentum,
            energy=energy,
            particle=particle,
            fallback_energy=self.reference_energy if fallback else None,
        )

    def _brho(self, Brho=None, momentum=None, energy=None, particle=None) -> float:
        """:meth:`_reference`'s signed rigidity [T m], or 0 where there is nothing to go on."""
        ref = self._reference(Brho, momentum, energy, particle)
        return ref.brho if ref else 0.0

    def _rftrack_p_q(self, P_Q, Brho, momentum, energy, particle) -> float:
        """
        RF-Track's momentum over charge [MV/c], ``Brho * c / 1e6``: only dipoles use it. NaN, so ``autophase()``
        sets it as the beam accelerates, unless one is given: never :attr:`reference_energy`, which would hold
        it at the section's start. ``P_Q`` is the deprecated way to give it.
        """
        if P_Q is not None:
            warn(
                "P_Q is deprecated: pass Brho [T m] (P_Q = Brho * c / 1e6), momentum [eV/c] or energy [eV]",
                FutureWarning,
                stacklevel=3,
            )
            if Brho or momentum or energy:
                raise ValueError("Give P_Q or one of Brho, momentum and energy, not both")
            return P_Q
        ref = self._reference(Brho, momentum, energy, particle, fallback=False)
        return ref.brho * speed_of_light / 1e6 if ref else float("nan")

    def _check_elements_supported(self, code):
        hw_types = set([e.hardware_type for e in list(self.elements.elements.values())])
        unsupported = unsupported_elements[code.lower()]
        if len(list(hw_types & set(unsupported))) > 0:
            unsupported = " ".join(list(hw_types & set(unsupported)))
            if self.verbose:
                warn(
                    f"WARNING! Elements {unsupported} not supported for {code};"
                    f"Note that this may lead to errors or inaccurate results when tracking through these elements."
                    f"NB The element may be supported in the code, but not yet by the LAURA converter;"
                    f"Raise an issue if you want this to be rectified."
                )

    def to_bmad(
        self,
        *,
        particle: str | None = None,
        space_charge_n_bin: int | None = None,
        initial_twiss: TwissMatchSimulationElement | None = None,
    ) -> str:
        """
        Create a Bmad-compatible lattice file for this section.

        Parameters
        ----------
        particle: str | None
            Particle for this lattice
        space_charge_n_bin: int | None
            Optional positive number of Bmad space-charge bins.
        initial_twiss: TwissMatchSimulationElement | None
            Optional beginning Twiss parameters.

        Returns
        -------
        str
            A Bmad-compatible lattice file.
        """
        geometry = getattr(self.geometry, "value", self.geometry) or "open"
        body = self._bmad_body(geometry)
        header = self.bmad_header(
            geometry,
            particle=particle,
            space_charge_n_bin=space_charge_n_bin,
            reference_energy=self.reference_energy,
            initial_twiss=initial_twiss if initial_twiss is not None else body.origin,
            beginning=body.beginning,
        )
        return (
            f"{header}{body.definitions}\n{body.line}"
            f"{body.superpositions}use, {body.name}\n"
        )

    def bmad_header(
        self,
        geometry: str,
        *,
        particle: str | None = None,
        space_charge_n_bin: int | None = None,
        reference_energy: float | None = None,
        initial_twiss: TwissMatchSimulationElement | None = None,
        beginning: str = "",
    ) -> str:
        """
        The file-level statements a Bmad lattice opens with.

        One file holds several lines
        (:meth:`~laura.translator.converters.layout.MachineLayoutTranslator.to_bmad_multipass`)
        but only ever one header.

        Parameters
        ----------
        geometry: str
            ``open`` or ``closed``.
        particle: str | None
            Written only if given.
        space_charge_n_bin: int | None
            Optional positive number of Bmad space-charge bins.
        reference_energy: float | None
            Written as ``beginning[e_tot]``.
        initial_twiss: TwissMatchSimulationElement | None
            Written as ``beginning[beta_a]`` and friends.
        beginning: str
            The floor-position datum from :meth:`_bmad_body`.
        """
        header = bmad_functional_definitions(
            self.functional_definitions, self.resolve_functional
        )
        if particle:
            header += f"parameter[particle] = {particle}\n"
        enabled = (
            "T"
            if self._collective_flag("csr_enable")
            or self._collective_flag("lsc_enable")
            else "F"
        )
        header += f"bmad_com[csr_and_space_charge_on] = {enabled}\n"
        for switch, flag in (
            ("radiation_damping_on", "sr_enable"),
            ("radiation_fluctuations_on", "isr_enable"),
        ):
            on = "T" if self._collective_flag(flag) else "F"
            header += f"bmad_com[{switch}] = {on}\n"
        space_charge = dict(_BMAD_SPACE_CHARGE_COM)
        for attribute, field in _BMAD_SPACE_CHARGE_COM.items():
            value = getattr(self.space_charge, field, None)
            if value is None:
                del space_charge[attribute]
            else:
                space_charge[attribute] = value
        if space_charge_n_bin is not None:
            if space_charge_n_bin < 1:
                raise ValueError("space_charge_n_bin must be positive")
            space_charge["n_bin"] = space_charge_n_bin
        for attribute, value in space_charge.items():
            header += f"space_charge_com[{attribute}] = {value}\n"
        header += f"parameter[geometry] = {geometry}\n"
        if reference_energy is not None:
            header += f"beginning[e_tot] = {reference_energy}\n"
        header += beginning
        if initial_twiss is not None:
            for attribute, value in (
                ("beta_a", initial_twiss.beta_x),
                ("alpha_a", initial_twiss.alpha_x),
                ("beta_b", initial_twiss.beta_y),
                ("alpha_b", initial_twiss.alpha_y),
            ):
                header += f"beginning[{attribute}] = {value}\n"
            for attribute, value in (
                ("eta_x", initial_twiss.eta_x),
                ("etap_x", initial_twiss.eta_xp),
                ("eta_y", initial_twiss.eta_y),
                ("etap_y", initial_twiss.eta_yp),
            ):
                if value:
                    header += f"beginning[{attribute}] = {value}\n"
        return header

    def _bmad_body(
        self, geometry: str, *, multipass: bool = False, starts_lattice: bool = True
    ) -> BmadBody:
        """
        This section's Bmad element definitions and its one ``line``, split from
        the header so a parent can put several sections in one file.

        Parameters
        ----------
        geometry: str
            ``open`` or ``closed``, handed to every element that reads it.
        multipass: bool
            Write ``line[multipass]``, so Bmad makes a lord and one slave per
            traversal rather than repeating the elements.
        starts_lattice: bool
            Whether this section starts the lattice, so that a leading
            `TwissMatch` gives its beginning Twiss rather than being an element
            of the line.
        """
        self._check_elements_supported("bmad")
        all_elements = list(self.elements.elements.values())
        ordered_elements = self._get_all_elements()

        has_origin = bool(
            starts_lattice
            and ordered_elements
            and ordered_elements[0].hardware_type == "TwissMatch"
        )
        origin = None
        if has_origin:
            seed = ordered_elements[0]
            ordered_elements = ordered_elements[1:]
            all_elements = [
                element for element in all_elements if element.name != seed.name
            ]
            origin = seed.simulation

        by_name = {element.name: element for element in all_elements}
        s_bounds = _s_bounds

        def logical_corrector_part(element):
            parent = by_name.get(element.subelement)
            return (
                parent is not None
                and parent.hardware_type == "Combined_Corrector"
                and element.hardware_type
                in {"Horizontal_Corrector", "Vertical_Corrector"}
            )

        superimposed_names = {
            element.name
            for element in all_elements
            if element.is_subelement() and not logical_corrector_part(element)
        }
        backbone = []
        previous_end = None
        for element in ordered_elements:
            if element.name in superimposed_names:
                continue
            start, end = s_bounds(element)
            if previous_end is not None and start < previous_end - 1e-9:
                superimposed_names.add(element.name)
            else:
                backbone.append(element)
                previous_end = end

        if not backbone:
            raise ValueError(
                "A Bmad lattice needs at least one non-superimposed element"
            )

        backbone_section = self.model_copy(
            update={"order": [element.name for element in backbone]}
        )
        section = backbone_section.create_drifts(keep_diagnostic_length=True)
        keys = list(section)
        at = {key: index for index, key in enumerate(keys)}
        patch_definitions = ""
        patches: Dict[str, str] = {}
        superseded: set = set()
        for count, (previous, following) in enumerate(
            zip(backbone, backbone[1:]), start=1
        ):
            definition, patch = bmad_patch(
                f"{self.name}_patch_{count}", previous, following
            )
            if patch is None:
                continue
            patch_definitions += definition
            patches[previous.name] = patch
            superseded.update(keys[at[previous.name] + 1 : at[following.name]])
        ordered_members = []
        for key in keys:
            if key in superseded:
                continue
            ordered_members.append(key)
            if key in patches:
                ordered_members.append(patches[key])

        superimposed = [
            element for element in all_elements if element.name in superimposed_names
        ]
        elements = self._translate(
            [
                *(element for key, element in section.items() if key not in superseded),
                *superimposed,
            ]
        )
        target_types = {
            element.name: elements[element.name]
            ._convert_type_bmad(elements[element.name].hardware_type)
            .lower()
            for element in superimposed
        }
        thin_kickers = {
            element.name
            for element in superimposed
            if target_types[element.name] in {"kicker", "hkicker", "vkicker"}
        }
        renames = bmad_safe_names([*elements, *ordered_members, self.name])

        def rename(item: str) -> str:
            return renames.get(item, item)

        lead = (
            max(s_bounds(backbone[0])[0] - s_bounds(seed)[1], 0.0)
            if has_origin
            else 0.0
        )
        lead_definition, lead_name = bmad_leading_drift(
            sanitize_string(self.name), lead
        )
        if lead_name is None:
            lead = 0.0
        definitions = lead_definition + patch_definitions
        declared_twiss = False
        for element_name, translator in elements.items():
            if element_name in renames:
                translator.name = renames[element_name]
            if element_name in thin_kickers:
                parameters = translator._bmad_parameters()
                parameters["l"] = 0.0
                definitions += translator._format_bmad(parameters=parameters)
            else:
                if hasattr(translator, "bmad_geometry"):
                    translator.bmad_geometry = geometry
                if hasattr(translator, "bmad_active_fixer"):
                    translator.bmad_active_fixer = not declared_twiss
                    declared_twiss = True
                definitions += translator.to_bmad()
        name = sanitize_string(rename(self.name))
        member_names = [sanitize_string(rename(item)) for item in ordered_members]
        if lead_name is not None:
            member_names.insert(0, lead_name)
        members = ", ".join(member_names)
        lattice_start = s_bounds(backbone[0])[0] - lead
        superpositions = ""
        for element in superimposed:
            translator = elements[element.name]
            target_type = target_types[element.name]
            if target_type == "drift":
                warn(
                    f"Bmad cannot superimpose drift-like element {element.name!r}; "
                    "it is defined but left out of the lattice."
                )
                continue
            start, end = s_bounds(element)
            position = (start + end) / 2 if element.name in thin_kickers else start
            offset = position - lattice_start
            if abs(offset) < 1e-12:
                offset = 0.0
            superpositions += (
                f"superimpose, element = {sanitize_string(rename(element.name))}, "
                f"offset = {offset:.16g}, ele_origin = beginning\n"
            )
        keyword = "line[multipass]" if multipass else "line"
        return BmadBody(
            definitions=definitions,
            line=f"{name}: {keyword} = ({members})\n",
            superpositions=superpositions,
            beginning=bmad_beginning_datum(backbone[0], lead),
            origin=origin,
            name=name,
            renames=renames,
        )

    def _pals_beamline(self, particle: str | None = None) -> PalsBeamLine:
        """
        Build this section's PALS branch: its definitions and its line.

        Kept apart from :meth:`to_pals` because a PALS document holds a whole
        machine, so a layout writes one branch per section into a single
        document rather than one document per section..

        Parameters
        ----------
        particle: str | None
            Reference species for the branch.

        Returns
        -------
        PalsBeamLine
            The branch, ready for
            :func:`~laura.translator.utils.pals.pals_document`.
        """
        self._check_elements_supported("pals")
        all_elements = list(self.elements.elements.values())
        ordered_elements = self._get_all_elements()
        by_name = {element.name: element for element in all_elements}

        initial_twiss = None
        begin_name = None
        if ordered_elements and ordered_elements[0].hardware_type == "TwissMatch":
            seed = ordered_elements[0]
            initial_twiss = seed.simulation
            begin_name = seed.name
            ordered_elements = ordered_elements[1:]

        if not ordered_elements:
            raise ValueError("A PALS branch needs at least one element")

        def logical_corrector_part(element) -> bool:
            parent = by_name.get(element.subelement)
            return (
                parent is not None
                and parent.hardware_type == "Combined_Corrector"
                and element.hardware_type
                in {"Horizontal_Corrector", "Vertical_Corrector"}
            )

        # subelements, and an element starting inside the one before, leave the
        # line and are superimposed on it, as the Bmad writer does
        superimposed = [
            element
            for element in ordered_elements
            if element.is_subelement() and not logical_corrector_part(element)
        ]
        previous_end = None
        for element in ordered_elements:
            if element.is_subelement():
                continue
            start, end = _s_bounds(element)
            if previous_end is not None and start < previous_end - 1e-12:
                superimposed.append(element)
            else:
                previous_end = end
        ordered_elements = [
            element
            for element in ordered_elements
            if not element.is_subelement() and element not in superimposed
        ]

        section = self.model_copy(
            update={"order": [element.name for element in ordered_elements]}
        ).create_drifts(
            csr_enable=self.csr_enable,
            lsc_enable=self.lsc_enable,
            lsc_bins=self.lsc_bins,
            keep_diagnostic_length=True,
        )
        elements = translate_elements(
            section.values(),
            master_lattice=self.master_lattice,
            directory=self.directory,
        )
        start = max(_s_bounds(ordered_elements[0])[0], 0.0)
        overlays = translate_elements(
            superimposed,
            master_lattice=self.master_lattice,
            directory=self.directory,
        )

        renames = pals_safe_names(
            [*elements, *overlays, self.name, *([begin_name] if begin_name else [])]
        )
        definitions: Dict[str, Any] = {}
        line: list = []
        for name, translator in elements.items():
            translator.name = renames.get(name, name)
            definitions.update(translator.to_pals())
            line.append(translator.name)
        offsets: Dict[str, float] = {}
        for name, translator in overlays.items():
            translator.name = renames.get(name, name)
            definitions.update(translator.to_pals())
            offsets[translator.name] = _s_bounds(by_name[name])[0] - start

        name = renames.get(self.name, self.name)
        sublines, line = fold_repeated_cells(name, definitions, line)

        geometry = getattr(self.geometry, "value", self.geometry) or "open"
        return PalsBeamLine(
            name=name,
            definitions=definitions,
            line=line,
            sublines=sublines,
            periodic=str(geometry).lower() == "closed",
            particle=particle,
            energy=self.reference_energy,
            twiss=initial_twiss,
            begin_name=renames.get(begin_name, begin_name),
            s_position=start,
            superimposed=offsets,
        )

    def to_pals(self, *, particle: str | None = None) -> str:
        """
        Create a PALS document holding this section as a single-branch lattice.

        Parameters
        ----------
        particle: str | None
            Reference species for the branch.

        Returns
        -------
        str
            The contents of a ``*.pals.yaml`` file.
        """
        beamline = self._pals_beamline(particle=particle)
        return pals_document([beamline], f"{beamline.name}_lattice")

    def to_narad(self, *, particle: str | None = None, **kwargs) -> str:
        """
        Create a NARAD instance holding this section as a single beamline.

        Parameters
        ----------
        particle: str | None
            Reference species for the section's ``BeginningEle``.
        **kwargs
            Passed to :func:`~laura.translator.converters.codes.narad.narad_instance`.

        Returns
        -------
        str
            The contents of a ``*.narad.yaml`` file.
        """
        from .codes.narad import narad_yaml  # narad imports this module

        self._check_elements_supported("narad")

        return narad_yaml({self.name: self}, particle, **kwargs)

    def to_astra(self) -> str:
        """
        Create an ASTRA-compatible input file based on the lattice information and
        the settings provided in :attr:`~astra_headers`.

        Returns
        -------
        str
            An ASTRA-compatible input file.
        """
        from .codes.astra import section_header_text_astra

        self._check_elements_supported("astra")

        headers = [
            "&APERTURE",
            "&CAVITY",
            "&SOLENOID",
            "&QUADRUPOLE",
            "&DIPOLE",
            "&WAKE",
        ]
        counter = {k: 1 for k in headers}
        written = []
        element_headers = {h: "" for h in headers}
        elem_dict = self._translate()
        astrastr = ""
        for h in self.astra_headers.values():
            astrastr += h.write_astra()
        h_max = next(
            (h.h_max for h in self.astra_headers.values() if getattr(h, "h_max", None)),
            0.0,
        )
        aperture_min_length = max(1e-3, 1e-9 * speed_of_light * h_max)
        for e in elem_dict.values():
            for key, count in counter.items():
                if (key == "&APERTURE" and isinstance(e, ApertureTranslator)) or (
                    "&" + e.hardware_type.upper().replace("RF", "").replace("FIELD", "")
                    == key
                ):
                    if key not in written:
                        element_headers[
                            key
                        ] += f"{section_header_text_astra[key]} = True\n"
                        written.append(key)
                    if isinstance(e, ApertureTranslator):
                        element_headers[key] += e.to_astra(
                            n=count, min_length=aperture_min_length
                        )
                    else:
                        element_headers[key] += e.to_astra(n=count)
                    if key == "&APERTURE":
                        counter[key] += e.aperture.number_of_elements
                    elif isinstance(e, WakefieldTranslator):
                        counter[key] += e.astra_wake_spacing[1]
                    else:
                        counter[key] += 1
                    if (
                        not isinstance(e, WakefieldTranslator)
                        and hasattr(e.simulation, "wakefield_definition")
                        and isinstance(
                            e.simulation.wakefield_definition, (str, FieldMap)
                        )
                    ):
                        w = WakefieldTranslator(
                            name=e.name + "_wake",
                            hardware_class="Wakefield",
                            hardware_type="Wakefield",
                            machine_area=e.machine_area,
                            physical=e.physical,
                            cavity=WakefieldElement(
                                cell_length=e.cavity.cell_length,
                                n_cells=e.cavity.n_cells,
                            ),
                            simulation=WakefieldSimulationElement(
                                wakefield_definition=e.simulation.wakefield_definition
                            ),
                            directory=e.directory,
                        )
                        if "&WAKE" not in written:
                            element_headers[
                                "&WAKE"
                            ] += f"{section_header_text_astra['&WAKE']} = True\n"
                            written.append("&WAKE")
                        element_headers["&WAKE"] += w.to_astra(n=counter["&WAKE"])
                        counter["&WAKE"] += w.astra_wake_spacing[1]
        for k, v in element_headers.items():
            astrastr += k + "\n"
            astrastr += v + "\n"
            astrastr += "/ \n"
        return astrastr

    def to_slipstream(self) -> list:
        """
        Create a list of :class:`~laura.translator.converters.codes.slipstream.
        SlipstreamElement` records for the ``slipstream`` accelerator-tracking
        package, in section order -- see ``plans/LAURA_INTERFACE_PLAN.md`` in
        the ``slipstream`` repo for the full design and the consuming
        ``slipstream.tracking.native.laura_import.parse_laura_lattice``.

        Same shape as :meth:`to_ocelot`/:meth:`to_cheetah`: a direct Python
        object, not a text lattice file.

        Returns
        -------
        list[SlipstreamElement]
        """
        self._check_elements_supported("slipstream")
        section_with_drifts = self.create_drifts(
            csr_enable=False,
            lsc_enable=False,
        )
        elem_dict = translate_elements(
            section_with_drifts.values(),
            master_lattice=self.master_lattice,
            directory=self.directory,
        )
        records = []
        for d in elem_dict.values():
            record = d.to_slipstream()
            record.dx, record.dy, record.tilt = d.dx, d.dy, d.roll
            records.append(record)
        return records

    def to_gpt(
        self,
        startz: float,
        endz: float,
        *,
        Brho: float | None = None,
        momentum: float | None = None,
        energy: float | None = None,
        particle: str | None = None,
        dtmin: float | None = None,
        charge_sign: int = -1,
        aperture_dtmax: bool = False,
    ) -> str:
        """
        Create a GPT-compatible input file based on the lattice information and
        the settings provided in :attr:`~gpt_headers`.

        Downstream of each RF cavity, magnets are scaled to `Brho` raised by
        :func:`~laura.translator.utils.functions.cavity_energy_gain`, an estimate.

        Parameters
        ----------
        startz: float
            Start longitudinal location of the lattice.
        endz: float
            End longitudinal location of the lattice.
        Brho, momentum, energy, particle:
            Reference momentum at the start of the section; see :meth:`_reference`. GPT takes the
            rigidity's size, and its sign from ``charge_sign``.
        dtmin: float, optional
            Minimum time step size for integration
        charge_sign: int, optional
            Particle charge sign
        aperture_dtmax: bool, optional
            Hold GPT's time step down while the bunch passes each aperture; the
            caller defines the timing variables of
            :meth:`~laura.translator.converters.aperture.ApertureTranslator.to_gpt`.

        Returns
        -------
        str
            A GPT-compatible input file.
        """
        self._check_elements_supported("gpt")
        Brho = abs(self._brho(Brho, momentum, energy, particle))
        fulltext = ""
        for header in self.gpt_headers.values():
            fulltext += header.write_gpt()
        elem_dict = self._translate()
        self._apply_wakefield_enable(elem_dict)
        self._apply_tw_focusing(elem_dict)
        self.gpt_screen_positions = {}
        kwargs = {"charge_sign": charge_sign, "aperture_dtmax": aperture_dtmax}
        for i, element in enumerate(list(elem_dict.values())):
            if i == 0:
                # origin at z = 0, the frame of the screens, zminmax and the beam
                start = element.physical.start
                ccs = GptCcs(
                    name="wcs",
                    position=[start.x, start.y, 0.0],
                    rotation=list(
                        element.physical.global_rotation.model_dump().values()
                    ),
                )
            element.ccs = ccs
            fulltext += element.to_gpt(Brho, **kwargs)
            if isinstance(element, RFCavityTranslator):
                mc2 = electron_mass * speed_of_light**2 / elementary_charge
                kinetic = (
                    np.hypot(Brho * speed_of_light, mc2)
                    - mc2
                    + cavity_energy_gain(element) * 1e6
                )
                Brho = np.sqrt(kinetic * (kinetic + 2 * mc2)) / speed_of_light
            if isinstance(element, ApertureTranslator):
                element._warn_dropped_misalignment("gpt", {"dx", "dy", "dz"})
            elif not isinstance(element, MagnetTranslator):
                element._warn_dropped_misalignment("gpt", set())
            if (
                element.hardware_type.lower() == "rfcavity"
                and isinstance(element.simulation.wakefield_definition, FieldMap)
                and getattr(element.simulation, "wakefield_enable", True)
            ):
                w = WakefieldTranslator(
                    name=element.name + "_wake",
                    hardware_class="Wakefield",
                    hardware_type="Wakefield",
                    machine_area=element.machine_area,
                    physical=element.physical,
                    cavity=WakefieldElement(
                        cell_length=element.cavity.cell_length,
                        n_cells=element.cavity.n_cells,
                    ),
                    simulation=WakefieldSimulationElement(
                        wakefield_definition=element.simulation.wakefield_definition,
                    ),
                    directory=element.directory,
                )
                w.ccs = element.ccs  # model_post_init resets ccs to the origin
                fulltext += w.to_gpt(Brho, **kwargs)
            ccs = deepcopy(element.ccs)
            if element.beam_outputs and (
                element.hardware_class.lower() == "diagnostic"
                or element.hardware_type.lower() == "marker"
            ):
                # a screen's z is measured from the origin of the ccs it is written in
                relpos = list(element.physical.middle.model_dump().values())
                if ccs.name != "wcs":
                    relpos, _ = ccs.relative_position(
                        relpos,
                        list(element.physical.global_rotation.model_dump().values()),
                    )
                self.gpt_screen_positions[element.name] = relpos[2] + 0.001
                fulltext += f'screen({ccs.name_as_str}, "I", {str(relpos[2] + 0.001)}, {ccs.name_as_str});\n'
                # if self.gpt_headers["setfile"].particle_definition == "laser":
        lastelem = list(elem_dict.values())[-1]
        lastscreen = self._end_screen(
            lastelem, f"{self.name}_out.gdf", lastelem.physical
        )
        fulltext += lastscreen.to_gpt(Brho, output_ccs="wcs")
        relpos, relrot = ccs.relative_position(
            list(lastelem.physical.end.model_dump().values()),
            list(lastelem.physical.global_rotation.model_dump().values()),
        )
        if ccs.name == "wcs":
            relpos[2] = lastelem.physical.end.z
        fulltext += f'screen({ccs.name_as_str}, "I", {relpos[2]}, {ccs.name_as_str});\n'
        self.gpt_screen_positions.setdefault(lastelem.name, relpos[2])
        zminmax = GptZMinMax(
            ECS='"wcs", "I"',
            zmin=startz - 0.1,
            zmax=endz + 1,
        )
        fulltext += zminmax.write_gpt()
        if dtmin is not None:
            dtmint = GptDtMinT(dtmin=dtmin)
            fulltext += dtmint.write_gpt()
        return fulltext

    def to_opal(
        self,
        *,
        Brho: float | None = None,
        momentum: float | None = None,
        energy: float | None = None,
        particle: str | None = None,
        breakstr: str = "",
    ) -> str:
        """
        Create an OPAL-compatible input file based on the lattice information and
        the settings provided in :attr:`~opal_headers`.

        Each RF cavity raises the design energy by
        :func:`~laura.translator.utils.functions.cavity_energy_gain`, an estimate.

        The section starts at s = 0, where OPAL puts the beam: ``ELEMEDGE`` is the distance from
        the entrance of the first element (a leading drift counts), and ``ZSTOP`` is the length
        of the section, wherever it is in the machine.

        Parameters
        ----------
        Brho, momentum, energy, particle:
            Reference momentum at the start of the section; see :meth:`_reference`.
        breakstr: str
            String for separating sections in the lattice file.

        Returns
        -------
        str
            An OPAL-compatible input file.
        """
        self._check_elements_supported("opal")
        self._warn_dropped_wakes("OPAL")
        ref = self._reference(Brho, momentum, energy, particle)
        pc = ref.momentum / 1e6 if ref else 0.0  # OPAL's design energy is pc [MeV]
        check_dict = [
            "option",
            "distribution",
            "fieldsolver",
            "beam",
            "track",
            "run",
        ]
        for k in check_dict:
            if k not in self.opal_headers:
                raise KeyError(f"Header {k} must be defined for OPAL.")
        fulltext = ""
        fulltext += self.opal_headers["option"].write_opal()
        fulltext += f"{breakstr}\n// LATTICE\n"
        zstops = []
        elem_dict = self._translate()
        written = []
        svals = self.get_resolved_s_values(as_dict=True, at_entrance=True)
        # OPAL starts the beam at s = 0 and tracks until ZSTOP, so the section must start there
        s0 = min((svals[n] for n in elem_dict if n in svals), default=0.0)
        z0 = min((d.physical.start.z for d in elem_dict.values()), default=0.0)
        dt = self.opal_headers["track"].DT
        # with staged steps, the longest one fits a thin element into every stage
        dt = max(dt) if isinstance(dt, (list, tuple)) else dt
        for d in elem_dict.values():
            d.opal_version = self.opal_version
            d.opal_time_step = float(dt)
            if isinstance(d, RFCavityTranslator):
                pc += cavity_energy_gain(d)
            if d.subelement:
                phys = d.physical
                traj = getattr(phys, "_trajectory", None)
                sval = (
                    traj.s_at_xyz(phys.start) - s0
                    if traj is not None
                    else phys.start.z - z0
                )
            else:
                sval = svals[d.name] - s0
            stnew = d.to_opal(sval=sval, designenergy=pc)
            if len(stnew) > 0:
                written.append(d.name)
                fulltext += stnew
            # ZSTOP is a path length, like ELEMEDGE: after a bend the path is longer than z
            phys = d.physical
            if not d.subelement and phys.s is not None:
                zstops.append(phys.s + phys.length / 2.0 - s0)
            else:
                zstops.append(phys.end.z - z0)
        zstop = max(zstops)
        self.opal_headers["track"].ZSTOP = zstop
        fulltext += "\n" + self.name + ": LINE=("
        for e, element in list(elem_dict.items()):
            if len((fulltext + e).splitlines()[-1]) > 60:
                fulltext += "\n"
            if element.name in written:
                fulltext += e.replace("-", "_") + ", "
        fulltext = fulltext[:-2] + ");\n"

        fulltext += self.opal_headers["distribution"].write_opal()
        fulltext += self.opal_headers["fieldsolver"].write_opal()
        fulltext += self.opal_headers["beam"].write_opal()
        fulltext += self.opal_headers["track"].write_opal()
        fulltext += self.opal_headers["run"].write_opal()
        fulltext += "ENDTRACK;\n\n Quit;\n"
        return fulltext

    def format_string(self, string: str):
        fulltext = ""
        for s in string.strip().split(", "):
            if len((fulltext + s).splitlines()[-1]) > 60:
                fulltext += "&\n"
            fulltext += s + ", "
        return fulltext[:-2] + "\n"

    def _apply_wakefield_enable(self, elem_dict: dict) -> None:
        """
        Switch structure wakefields off on the translated elements when
        :attr:`~wakefield_enable` is False.

        Only ever turns wakefields off, so a per-element
        ``simulation.wakefield_enable`` set by the caller is still respected
        when the section-level flag is left on. The translated elements are
        throwaway copies, so the underlying lattice definition is unchanged.

        Parameters
        ----------
        elem_dict: dict
            The translated elements about to be written
        """
        if self.wakefield_enable:
            return
        for d in elem_dict.values():
            sim = getattr(d, "simulation", None)
            if sim is not None and hasattr(sim, "wakefield_enable"):
                sim.wakefield_enable = False

    def _warn_dropped_wakes(self, code: str) -> None:
        """
        Warn that ``code`` is written without the structure wakefields that are
        switched on, since LAURA doesn't export wakes to it.

        Parameters
        ----------
        code: str
            Name of the code being written
        """
        if not self.wakefield_enable:
            return
        names = [
            e.name
            for e in self.elements.elements.values()
            if getattr(getattr(e, "simulation", None), "wakefield_definition", None)
            and getattr(e.simulation, "wakefield_enable", True)
        ]
        if names:
            warn(
                f"{code} is written without structure wakefields; dropped on {', '.join(names)}"
            )

    def _apply_tw_focusing(self, elem_dict: dict) -> None:
        """Pass :attr:`~tw_focusing` on to the translated cavities."""
        for d in elem_dict.values():
            if isinstance(d, RFCavityTranslator):
                d.tw_focusing = self.tw_focusing

    def to_elegant(
        self,
        *,
        charge: float | None = None,
        Brho: float | None = None,
        momentum: float | None = None,
        energy: float | None = None,
        particle: str | None = None,
    ) -> str:
        """
        Create an ELEGANT-compatible input file based on the lattice information.

        Parameters
        ----------
        charge: float
            Bunch charge
        Brho, momentum, energy, particle:
            Reference momentum; see :meth:`_reference`. Only AC dipoles need it: ELEGANT states a
            ``BUMPER``'s strength as an angle rather than as an integrated field.

        Returns
        -------
        str
            An ELEGANT-compatible lattice file.
        """
        self._check_elements_supported("elegant")
        section_with_drifts = self.create_drifts(
            csr_enable=self.csr_enable,
            lsc_enable=self.lsc_enable,
            lsc_bins=self.lsc_bins,
        )
        elem_dict = self._translate(section_with_drifts.values())
        self._apply_wakefield_enable(elem_dict)
        self._apply_tw_focusing(elem_dict)
        fix_ring_reference(elem_dict, self.geometry)
        string = ""
        if charge:
            string += f"{self.name}_Q: CHARGE, TOTAL = {charge};\n"

        Brho = self._brho(Brho, momentum, energy, particle)
        for d in elem_dict.values():
            if isinstance(d, ACDipoleTranslator):
                string += self.format_string(d.to_elegant(Brho=Brho))
            else:
                string += self.format_string(d.to_elegant())

        lstring = f"{self.name}: LINE = ("
        if charge:
            lstring += f"{self.name}_Q, "
        for elem in section_with_drifts.keys():
            lstring += f"{elem}, "
        lstring = f"{lstring[:-2]})" + "\n"
        lstring = "&\n".join(
            wrap(lstring, 80, break_long_words=False, break_on_hyphens=False)
        )
        return (
            elegant_functional_definitions(
                self.functional_definitions, self.resolve_functional
            )
            + string
            + lstring
        )

    def to_genesis(
        self, *, split_element: str | None = None, chicanes: Dict | None = None
    ) -> str:
        """
        Create a Genesis-compatible input file based on the lattice information.

        Parameters
        ----------
        split_element: str, optional
            Name of the element at which to split the lattice into two sections for Genesis
            (e.g., for simulating a two-stage FEL). If `None`, no split is performed.
        chicanes: Dict, optional
            Dictionary defining chicane parameters to be added to the lattice.
            Keys are chicane element names, and values contain `start`, `end`, `r56`, `dipole_length`, `drift_length`,
            with the last of these being the drift length between the first and second dipoles.

        Returns
        -------
        str
            A Genesis-compatible lattice file (v4).
        """
        self._check_elements_supported("genesis")
        elem_dict = self._translate(self.create_drifts().values())
        string = ""
        if isinstance(chicanes, dict):
            by_start = {c["start"]: c for c in chicanes.values()}
            kept, end = {}, None
            for k, v in elem_dict.items():
                if end is None:
                    kept[k] = by_start.get(k, v)
                    if k in by_start:
                        end = by_start[k]["end"]
                elif k == end:
                    end = None
            elem_dict = kept

        for i, (name, d) in enumerate(elem_dict.items()):
            if isinstance(d, dict):
                string += (
                    f"{i}{name}: CHICANE = {{l = {d['length']}, delay = {abs(d['r56']) / 2}, "
                    f"lb = {d['dipole_length']}, ld = {d['drift_length']}}};\n"
                )
            else:
                string += d.to_genesis(index=i)
        labels = [f"{i}{elem}" for i, elem in enumerate(elem_dict.keys())]
        string += f"{self.name}: LINE = {{{', '.join(labels)}}};\n"
        if isinstance(split_element, str):
            if split_element in elem_dict.keys():
                split = list(elem_dict.keys()).index(split_element)
                string += (
                    f"{self.name}_SPLIT_1: LINE = {{{', '.join(labels[:split])}}};\n"
                )
                string += (
                    f"{self.name}_SPLIT_2: LINE = {{{', '.join(labels[split:])}}};\n"
                )
            else:
                warn(
                    f"Element {split_element} not found in section {self.name} for GENESIS split."
                )
        return string

    def to_ocelot(
        self,
        *,
        save: bool = False,
        Brho: float | None = None,
        momentum: float | None = None,
        energy: float | None = None,
        particle: str | None = None,
        field_maps: bool = False,
    ) -> "MagneticLattice":
        """
        Create an Ocelot-compatible magnetic lattice object based on the lattice information.

        Parameters
        ----------
        save: bool
            Flag to indicate whether to save the lattice to a file.
        Brho, momentum, energy, particle:
            Reference momentum, to normalise solenoid strengths; see :meth:`_reference`.
        field_maps: bool
            Track a solenoid with an on-axis field map through it (Ocelot >= 26);
            see :meth:`~laura.translator.converters.magnet.SolenoidTranslator._ocelot_field_map`.
            A saved lattice file holds its hard-edge equivalent.

        Returns
        -------
        MagneticLattice
            An Ocelot `MagneticLattice` object.
        """
        from ocelot.cpbd.elements import Aperture as OcelotAperture
        from ocelot.cpbd.elements import Drift as OcelotDrift
        from ocelot.cpbd.elements import Matrix as OcelotMatrix
        from ocelot.cpbd.elements import Octupole, Undulator
        from ocelot.cpbd.magnetic_lattice import MagneticLattice
        from ocelot.cpbd.transformations import runge_kutta
        from ocelot.cpbd.transformations.kick import KickTM
        from ocelot.cpbd.transformations.second_order import SecondTM

        # RungeKuttaOcelotTM is Ocelot >= 26; SIMBA <= 0.7.2 pins ocelot-desy 25.06
        runge_kutta_tm = getattr(runge_kutta, "RungeKuttaOcelotTM", runge_kutta.RungeKuttaTM)
        self._check_elements_supported("ocelot")
        Brho = self._brho(Brho, momentum, energy, particle)

        elem_dict = self._translate(self.create_drifts().values())
        helical = any(
            getattr(getattr(d, "magnetic", None), "helical", False)
            for d in elem_dict.values()
            if d.hardware_type == "Wiggler"
        )
        method = {
            "global": SecondTM,
            Octupole: KickTM,
            Undulator: SecondTM if helical else runge_kutta_tm,
        }
        if field_maps and ocelot_field_map_solenoid() is not None:
            method[ocelot_field_map_solenoid()] = runge_kutta_tm
        elements = []

        symbolic = not self.resolve_functional
        for d in elem_dict.values():
            obj = (
                d.to_ocelot(Brho=Brho, field_maps=field_maps)
                if isinstance(d, SolenoidTranslator)
                else d.to_ocelot()
            )
            objs = list(obj) if isinstance(obj, (list, tuple)) else [obj]
            # an OCELOT bend's tilt rolls its frame, so it cannot take a roll error
            roll = d.roll - d.dz_rot * d._curved
            for o in objs:
                # an Aperture's dx/dy are its centre, already set with its offset
                if not isinstance(o, OcelotAperture):
                    o.dx, o.dy = d.dx, d.dy
                o.tilt += roll
            d._warn_dropped_misalignment(
                "ocelot", {"dx", "dy", "dx_rot", "dy_rot"}, tilt=True
            )
            if (d.dx or d.dy) and roll:
                warn(f"OCELOT offsets {d.name!r} before rolling it, unlike LAURA.")
            if symbolic and objs:
                objs[0].laura_functional_fields = functional_fields(d)
            oce_len = sum(getattr(o, "l", 0.0) or 0.0 for o in objs)
            gap = d.physical.length - oce_len
            if gap > 1e-9:
                objs.append(OcelotDrift(l=gap, eid=f"{d.name}_len"))
            alignment = d.ocelot_alignment() if d.physical.length else None
            if alignment is not None:
                unit = {f"r{i}{i}": 1.0 for i in range(1, 7)}
                objs = [
                    OcelotMatrix(
                        eid=f"{d.name}_align_in",
                        **unit,
                        **{f"b{i}": float(v) for i, v in enumerate(alignment[0], 1)},
                    ),
                    *objs,
                    OcelotMatrix(
                        eid=f"{d.name}_align_out",
                        **unit,
                        **{f"b{i}": float(v) for i, v in enumerate(alignment[1], 1)},
                    ),
                ]
            elements.extend(objs)

        maglat = MagneticLattice(elements, method=method)
        if symbolic:
            maglat.laura_functional_definitions = dict(
                self.functional_definitions or IgnoreExtra.functional_definitions
            )
        if save:
            maglat.save_as_py_file(
                f"{self.directory}/{self.name}.ocelot.py", remove_rep_drifts=False
            )

        return maglat

    @staticmethod
    def _rftrack_roll(d) -> float:
        """Roll [rad] to append ``d`` with: its ``tilt`` plus roll error, but only
        the ``tilt`` on a bend, whose roll error would roll its frame too."""
        return d.roll - d.dz_rot * d._curved

    def to_rftrack(
        self,
        *,
        Brho: float | None = None,
        momentum: float | None = None,
        energy: float | None = None,
        particle: str | None = None,
        P_Q: float | None = None,
        save: bool = False,
        sc_nsteps: int = 0,
    ) -> object:
        """
        Create an RF-Track ``Lattice`` object based on the lattice information.

        Parameters
        ----------
        Brho, momentum, energy, particle:
            Reference momentum, forwarded to every element as RF-Track's momentum over charge; see
            :meth:`_rftrack_p_q`.
        P_Q: float, optional
            Deprecated: momentum over charge [MV/c], ``Brho * c / 1e6``.
        save: bool
            If ``True``, also write a standalone Python script reconstructing
            this lattice to ``{self.directory}/{self.name}.rftrack.py`` (see
            :func:`_save_rftrack_py_file`).
        sc_nsteps: int
            If ``> 0``, apply this many evenly-spaced space-charge kicks per
            element via ``Element.set_sc_nsteps``. The space-charge engine is
            configured separately by the tracking driver; see
            :func:`~laura.translator.conversion_rules.codes.rftrack_conversion.space_charge_engine`.

        Returns
        -------
        RF_Track.Lattice
            An RF-Track ``Lattice`` object, with elements appended in section order.
        """
        self._check_elements_supported("rftrack")
        from ..conversion_rules.codes.rftrack_conversion import get_rftrack

        rft = get_rftrack()
        P_Q = self._rftrack_p_q(P_Q, Brho, momentum, energy, particle)
        elem_dict = self._translate(self.create_drifts().values())
        lattice = rft.Lattice()
        for d in elem_dict.values():
            elem = d.to_rftrack(P_Q=P_Q)
            d._warn_dropped_misalignment("RF-Track", set(), tilt=True)
            roll = self._rftrack_roll(d)
            for e in elem if isinstance(elem, list) else [elem]:
                if sc_nsteps > 0:
                    e.set_sc_nsteps(sc_nsteps)
                if roll:
                    lattice.append(e, 0.0, 0.0, 0.0, roll, 0.0, 0.0, "center")
                else:
                    lattice.append(e)
        if save:
            self._save_rftrack_py_file(elem_dict, P_Q, sc_nsteps)
        return lattice

    def to_rftrack_volume(
        self,
        *,
        Brho: float | None = None,
        momentum: float | None = None,
        energy: float | None = None,
        particle: str | None = None,
        P_Q: float | None = None,
        save: bool = False,
    ) -> object:
        """
        Create an RF-Track ``Volume`` (time-integration environment) for
        space-charge-dominated and cathode regimes, with every element placed at
        its own position, so overlapping fields (a solenoid around a gun) add up.

        The Volume frame has its origin at the first element's entrance and +z
        along it. Field maps start at their first sample, measured from the field
        reference position (as ASTRA's ``C_pos``/``S_pos``); other elements
        start at their entrance. Volume space charge is driven by the
        ``sc_dt_mm`` tracking option, set by the tracking driver.

        Parameters
        ----------
        Brho, momentum, energy, particle, P_Q:
            See :func:`to_rftrack`.
        save: bool
            If ``True``, also write a standalone Python script reconstructing
            this Volume to ``{self.directory}/{self.name}.rftrack.py``.

        Returns
        -------
        RF_Track.Volume
        """
        self._check_elements_supported("rftrack")
        from ..conversion_rules.codes.rftrack_conversion import get_rftrack

        rft = get_rftrack()
        P_Q = self._rftrack_p_q(P_Q, Brho, momentum, energy, particle)
        elem_dict = self._translate()
        first = next(iter(elem_dict.values())).physical
        origin, R0 = ( # noqa N803
            np.asarray(first.start.array, dtype=float),
            first.rotation_matrix,
        )  
        volume = rft.Volume()
        placements = {}
        for name, d in elem_dict.items():
            elem = d.to_rftrack(P_Q=P_Q, volume=True)
            objs = elem if isinstance(elem, list) else [elem]
            d._warn_dropped_misalignment("RF-Track", set(), tilt=True)
            placements[name] = self._rftrack_placements(d, objs, origin, R0)
            for e, p in zip(objs, placements[name]):
                volume.add(e, *p, "entrance")
        if save:
            self._save_rftrack_py_file(elem_dict, P_Q, placements=placements)
        return volume

    @classmethod
    def _rftrack_placements(cls, d, objs, origin, R0) -> list:  # noqa N803
        """``(x, y, z, roll, pitch, yaw)`` [m, rad] of each of ``d``'s RF-Track
        ``objs`` in the Volume frame;
        a list is laid end to end, but a bend's
        ``[arc, entrance edge, exit edge]`` has its edges just outside its faces."""
        R = d.physical.rotation_matrix  # noqa N803

        def placed(point, rotation):
            axis = R0.T @ rotation[:, 2]
            yaw = float(np.arctan2(axis[0], axis[2]))
            return (*map(float, R0.T @ (point - origin)), roll, 0.0, yaw)

        roll = cls._rftrack_roll(d)
        start = np.asarray(d.physical.start.array, dtype=float)
        if type(objs[0]).__name__ == "SBend":
            _, edge, _ = objs
            end = np.asarray(d.physical.end.array, dtype=float)
            return [
                placed(start, R),
                placed(start - R[:, 2] * edge.get_length(), R),
                placed(end, d.physical.end_rotation_matrix),
            ]
        if type(objs[0]).__name__ in ("RF_FieldMap_1d", "Static_Magnetic_FieldMap_1d"):
            z0 = float(d.simulation.field_definition.z_values[0])
            start = d.get_field_reference_position() + R[:, 2] * z0
        placements = []
        for o in objs:
            placements.append(placed(start, R))
            start = start + R[:, 2] * o.get_length()
        return placements

    def _save_rftrack_py_file(
        self,
        elem_dict: dict,
        P_Q: float,
        sc_nsteps: int = 0,
        placements: Optional[dict] = None,
    ) -> None:
        """
        Write a standalone Python script to ``{self.directory}/{self.name}.rftrack.py``
        that reconstructs this lattice using only ``RF_Track``/``numpy``.

        Parameters
        ----------
        elem_dict: dict
            Element-name -> translator instance, in section order (as built
            by :func:`to_rftrack`).
        P_Q: float
            Beam reference momentum-over-charge [MV/c]; see :func:`to_rftrack`.
        sc_nsteps: int
            Per-element space-charge kicks to emit as ``set_sc_nsteps`` calls;
            see :func:`to_rftrack`.
        placements: dict, optional
            Element-name -> per-object ``(x, y, z, roll, pitch, yaw)``, as
            built by :func:`to_rftrack_volume`; if given, the script builds a
            ``volume`` instead of a ``lattice``.
        """
        import re

        lines = ["import numpy as np", "import RF_Track as rft", ""]
        appends = []
        for name, d in elem_dict.items():
            varname = "el_" + re.sub(r"\W", "_", name)
            elem_lines, varnames = d.to_rftrack_repr(
                varname, P_Q=P_Q, volume=placements is not None
            )
            lines += elem_lines
            if sc_nsteps > 0:
                for vn in varnames:
                    lines.append(f"{vn}.set_sc_nsteps({sc_nsteps})")
            if placements is not None:
                appends += [
                    f"volume.add({vn}, {', '.join(map(repr, p))}, 'entrance')"
                    for vn, p in zip(varnames, placements[name])
                ]
                lines.append("")
                continue
            roll = self._rftrack_roll(d)
            rolled = f", 0.0, 0.0, 0.0, {roll!r}, 0.0, 0.0, 'center'" if roll else ""
            appends += [f"lattice.append({vn}{rolled})" for vn in varnames]
            lines.append("")
        lines.append(
            "volume = rft.Volume()"
            if placements is not None
            else "lattice = rft.Lattice()"
        )
        lines += appends
        with open(f"{self.directory}/{self.name}.rftrack.py", "w") as f:
            f.write("\n".join(lines) + "\n")

    @staticmethod
    def _cheetah_misalignment(element, obj) -> None:
        """Write ``element``'s offsets and roll onto the Cheetah ``obj``; a
        Cheetah bend's ``tilt`` rolls its frame, so it takes no roll error."""
        from torch import float64, tensor

        written = set()
        if hasattr(obj, "misalignment"):
            obj.misalignment = tensor([element.dx, element.dy], dtype=float64)
            written = {"dx", "dy"}
        roll = element.roll - element.dz_rot * element._curved
        if hasattr(obj, "tilt") and roll:
            obj.tilt = obj.tilt + roll
        element._warn_dropped_misalignment("cheetah", written, hasattr(obj, "tilt"))

    def _cheetah_element(self, element, Brho: float) -> Any:
        """``element`` as a Cheetah element, misaligned, with its LAURA name (before
        Cheetah sanitises it) as ``metadata["laura_name"]`` (Cheetah >= 0.8.3); None if it has none."""
        obj = (
            element.to_cheetah(Brho=Brho)
            if isinstance(element, SolenoidTranslator)
            else element.to_cheetah()
        )
        if obj is not None:
            self._cheetah_misalignment(element, obj)
            if hasattr(obj, "metadata"):
                obj.metadata["laura_name"] = element.name
        return obj

    def _cheetah_subelements(self, elem_dict: dict, Brho: float) -> list:
        """
        The section's zero-length subelements (a BPM, screen or marker inside a magnet) as
        ``(s, Cheetah element)`` in s order, for :meth:`to_cheetah` to inline. Cheetah cannot
        overlap thick elements, so a thick subelement is left out with a warning; a combined
        corrector's H/V parts are the corrector itself.
        """
        by_name = self.elements.elements
        bounds = [_s_bounds(element) for element in elem_dict.values()]
        first, last = min(b[0] for b in bounds), max(b[1] for b in bounds)
        found = []
        for element in by_name.values():
            if not element.is_subelement():
                continue
            parent = by_name.get(element.subelement) if isinstance(element.subelement, str) else None
            if (
                parent is not None
                and parent.hardware_type == "Combined_Corrector"
                and element.hardware_type in {"Horizontal_Corrector", "Vertical_Corrector"}
            ):
                continue
            s = _s_bounds(element)[0]
            if not first - 1e-9 <= s <= last + 1e-9:
                continue
            if element.physical.length:
                warn(
                    f"{element.name} overlaps {element.subelement}; Cheetah cannot superimpose "
                    "thick elements, so it is left out."
                )
                continue
            obj = self._cheetah_element(self._translate([element])[element.name], Brho)
            if obj is not None:
                found.append((s, obj))
        return sorted(found, key=lambda item: item[0])

    @staticmethod
    def _cheetah_inline(element, obj, start: float, inside: list) -> list:
        """
        ``obj`` cut where the zero-length subelements ``inside`` (``(s, Cheetah element)``)
        sit, with them between the pieces. Cheetah cuts only drifts, quadrupoles and
        solenoids; anything else takes them at its exit, with a warning.
        """
        from torch import tensor

        if not inside:
            return [obj]
        copy = obj.split(obj.length)
        if len(copy) != 1 or copy[0] is obj:
            warn(
                f"{element.name}: Cheetah cannot split a {type(obj).__name__}, so it takes "
                f"{', '.join(sub.name for _, sub in inside)} at its exit."
            )
            return [obj, *(sub for _, sub in inside)]
        edges = [0.0, *(s - start for s, _ in inside), float(obj.length)]
        pieces = []
        for i, (a, b) in enumerate(zip(edges, edges[1:])):
            piece = obj.split(obj.length)[0]
            piece.length = tensor(b - a, dtype=obj.length.dtype)
            piece.name = f"{obj.name}_split_{i}"
            pieces.append(piece)
        inlined = [pieces[0]]
        for (_, sub), piece in zip(inside, pieces[1:]):
            inlined += [sub, piece]
        return inlined

    @staticmethod
    def _cheetah_patch(previous, following) -> Any:
        """
        A Cheetah ``Patch`` (0.8.5) for a sideways step or a turn between two neighbours, from
        the Bmad writer's geometry (:func:`~laura.translator.utils.bmad.bmad_patch_values`);
        None where the drift between them says it all, or the step and turn are below
        10 um / 10 urad (layout rounding). A gap that only runs backwards (an overlap)
        keeps its negative drift. See :attr:`cheetah_patches`.
        """
        import cheetah
        from torch import float64, tensor

        values = bmad_patch_values(previous, following)
        if values is None or not hasattr(cheetah, "Patch"):
            return None
        if all(abs(v) <= 1e-5 for key, v in values.items() if key != "z_offset"):
            return None
        return cheetah.Patch(
            position_offset=tensor(
                [values["x_offset"], values["y_offset"], values["z_offset"]], dtype=float64
            ),
            pitch=tensor([values["x_pitch"], values["y_pitch"]], dtype=float64),
            tilt=tensor(values["tilt"], dtype=float64),
            name=f"{previous.name}_patch",
            sanitize_name=True,
            dtype=float64,
        )

    def to_cheetah(
        self,
        *,
        save: bool = False,
        Brho: float | None = None,
        momentum: float | None = None,
        energy: float | None = None,
        particle: str | None = None,
    ) -> "Segment":
        """
        Create a Cheetah-compatible lattice segment object based on the lattice information.

        Parameters
        ----------
        save: bool
            Flag to indicate whether to save the lattice to a file.
        Brho, momentum, energy, particle:
            Reference momentum, to normalise solenoid strengths; see :meth:`_reference`.

        Returns
        -------
        Segment
            A Cheetah `Segment` object.
        """
        import cheetah
        from cheetah import Segment

        self._check_elements_supported("cheetah")
        self._warn_dropped_wakes("Cheetah")
        Brho = self._brho(Brho, momentum, energy, particle)
        if self.cheetah_patches and not hasattr(cheetah, "Patch"):
            warn("cheetah_patches needs Cheetah >= 0.8.5, which has Patch; the layout's steps and turns are left out.")

        elem_dict = self._translate(self.create_drifts().values())
        self._apply_tw_focusing(elem_dict)
        subelements = self._cheetah_subelements(elem_dict, Brho)
        segment = []
        previous = None  # the last element of the lattice itself (not a drift createDrifts made)
        gap = []  # the drift pieces since it, which a patch replaces
        for element in elem_dict.values():
            if element.subelement:
                continue
            elem = self._cheetah_element(element, Brho)
            if elem is None:
                continue
            generated = element.name not in self.elements.elements
            if not generated:
                patch = (
                    self._cheetah_patch(previous, element)
                    if self.cheetah_patches and previous is not None
                    else None
                )
                if patch is not None:
                    at = segment.index(gap[0]) if gap else len(segment)
                    segment = [e for e in segment if e not in gap]
                    segment.insert(at, patch)
                previous, gap = element, []
            start, end = _s_bounds(element)
            while subelements and subelements[0][0] <= start + 1e-9:
                segment.append(subelements.pop(0)[1])
            inside = []
            while subelements and subelements[0][0] < end - 1e-9:
                inside.append(subelements.pop(0))
            pieces = self._cheetah_inline(element, elem, start, inside)
            segment += pieces
            if generated:
                gap += [e for e in pieces if all(e is not sub for _, sub in inside)]
        segment += [sub for _, sub in subelements]
        if not segment:
            raise ValueError(f"No cheetah elements added for {self.name}")
        full_segment = Segment(elements=segment, name=self.name)
        set_cheetah_tracking_method(
            full_segment, self.cheetah_tracking_method.replace("auto", "linear")
        )

        if save:
            full_segment.to_lattice_json(filepath=f"{self.directory}/{self.name}.cheetah.json")

        return full_segment

    def to_xsuite(
        self,
        beam_length: int,
        *,
        env: Any = None,
        particle_ref: Any = None,
        save: bool = False,
        turns: int = 1,
        field_maps: bool = False,
    ) -> "Line":
        """
        Create an Xsuite-compatible lattice line object based on the lattice information.

        Parameters
        ----------
        beam_length: int
            Number of particles in the beam
        env: xtrack.Environment
            xtrack Environment object; if `None`, it will be created
        particle_ref: xtrack.Particles
            xtrack Particles object
        save: bool
            Flag to indicate whether to save the `Line` to JSON.
        turns: int
            How many turns the line will be tracked for.
        field_maps: bool
            Solenoids with an on-axis field map as ``xt.SplineBoris`` pieces through it,
            rather than hard-edge; see
            :meth:`~laura.translator.converters.magnet.SolenoidTranslator.to_xsuite`.

        Returns
        -------
        Line
            A Xsuite `Line` object.
        """
        import xtrack as xt

        self._check_elements_supported("xsuite")
        self._warn_dropped_wakes("Xsuite")

        if not isinstance(env, xt.Environment):
            env = xt.Environment()
        definitions = self.functional_definitions or IgnoreExtra.functional_definitions
        if not self.resolve_functional:
            for name, value in definitions.items():
                env[name] = value
        elem_dict = self._translate(self.create_drifts().values())
        self._apply_tw_focusing(elem_dict)

        def _is_symbolic(val: Any) -> bool:
            if isinstance(val, str):
                return any(nam in val for nam in definitions)
            if isinstance(val, (list, tuple)):
                return any(_is_symbolic(v) for v in val)
            return False

        gamma = (
            float(particle_ref.gamma0[0])
            if isinstance(particle_ref, xt.Particles)
            else None
        )
        line = env.new_line()
        p0c = particle_ref.p0c[0] if isinstance(particle_ref, xt.Particles) else None
        element_types = {}
        for i, element in enumerate(list(elem_dict.values())):
            if not element.subelement:
                if isinstance(element, ACDipoleTranslator):
                    parts = element.to_xsuite(
                        beam_length=beam_length,
                        revolution_frequency=self.revolution_frequency,
                    )
                elif isinstance(element, SolenoidTranslator):
                    # ks is read against the p0c here, which each cavity's edges raise
                    Brho = (
                        float(p0c / (speed_of_light * particle_ref.q0))
                        if p0c is not None
                        else 0.0
                    )
                    parts = element.to_xsuite(
                        beam_length=beam_length, Brho=Brho, field_maps=field_maps
                    )
                elif isinstance(element, MatrixTransformTranslator):
                    parts = element.to_xsuite(beam_length=beam_length, gamma=gamma)
                else:
                    parts = element.to_xsuite(beam_length=beam_length)
                # a thick aperture comes back as entrance limit, drift, exit limit
                for name, component, properties in (
                    parts if isinstance(parts, list) else [parts]
                ):
                    if turns > 1 and "stop_at_turn" in properties:
                        properties["stop_at_turn"] = int(turns)
                    if "shift_x" in getattr(component, "_xofields", ()):
                        # rot_s_rad rolls a bend's frame (design tilt); the error rolls the field only
                        curved = component in (xt.Bend, xt.RBend)
                        frame = element.roll - element.dz_rot * curved
                        angle = (
                            element.resolve(element.magnetic.KnL(0)) if curved else 0.0
                        )
                        # xtrack rolls a bend about its arc midpoint, LAURA about its chord
                        offset, rotation = to_frame(
                            element._misalignment(),
                            tilt=frame,
                            rolled=False,
                            chord=sagitta(element.physical.length, float(angle or 0.0)),
                        )
                        misalignment = {
                            "shift_x": float(offset[0])
                            + properties.get("shift_x", 0.0),
                            "shift_y": float(offset[1])
                            + properties.get("shift_y", 0.0),
                            "shift_s": float(offset[2]),
                            "rot_x_rad": -float(rotation[0]),
                            "rot_y_rad": float(rotation[1]),
                            "rot_s_rad": frame,
                            "rot_s_rad_no_frame": float(rotation[2]) * curved,
                        }
                        misalignment = {k: v for k, v in misalignment.items() if v}
                        if misalignment:
                            # Bmad pivots about the centre; xtrack defaults to the entrance
                            misalignment["rot_shift_anchor"] = (
                                element.physical.length / 2
                            )
                        # a field-map solenoid (SplineBoris) takes only shift_x / shift_y
                        fields = component._xofields
                        dropped = [k for k in misalignment if k not in fields and k != "rot_shift_anchor"]
                        if dropped:
                            warn(
                                f"{element.name}: Xsuite's {component.__name__} takes no "
                                f"{', '.join(dropped)}, so they are dropped."
                            )
                        misalignment = {k: v for k, v in misalignment.items() if k in fields}
                        properties.update(misalignment)
                    if any(_is_symbolic(v) for v in properties.values()):
                        env.new(name, component, **properties)
                        obj, args = env[name], (name,)
                    else:
                        obj = component(**properties)
                        args = (name, obj)
                    edges = (
                        isinstance(element, RFCavityTranslator)
                        and isinstance(obj, xt.Cavity)
                        and p0c is not None
                        and obj.length > 0
                        # a ring's reference stays at its design momentum
                        and element.simulation.change_p0
                    )
                    if edges:
                        entrance, ahead, after, retime, exit, p0c = element.xsuite_edges(
                            obj, p0c, float(particle_ref.mass0)
                        )
                        line.append(f"{name}_entrance", entrance)
                        line.append(f"{name}_p0c", ahead)
                    line.append(*args)
                    if edges:
                        line.append(f"{name}_p0c_exit", after)
                        line.append(f"{name}_zeta", retime)
                        line.append(f"{name}_exit", exit)
                element_types[element.name] = element.hardware_type
        if p0c is None and any(
            isinstance(e, RFCavityTranslator) for e in elem_dict.values()
        ):
            warn(
                f"{self.name}: Xsuite cavities are written without edge focusing, as no particle_ref was given"
            )
        line.metadata["laura_element_types"] = element_types
        line.metadata["laura_functional_definitions"] = dict(
            self.functional_definitions or IgnoreExtra.functional_definitions
        )
        if isinstance(particle_ref, xt.Particles):
            line.particle_ref = particle_ref
        if save:
            line.to_json(f"{self.directory}/{self.name}.xsuite.json")
        return line

    def to_impactx(
        self,
        *,
        model: str = "exact",
        Brho: float | None = None,
        momentum: float | None = None,
        energy: float | None = None,
        particle: str = "electron",
        save: bool = False,
        field_maps: bool = False,
    ) -> list:
        """
        ImpactX elements for this section, as the dicts
        ``KnownElementsList.from_dicts`` reads.

        Parameters
        ----------
        model: str
            Fidelity tier, ``"linear"``, ``"paraxial"`` or ``"exact"``; see
            :func:`~laura.translator.conversion_rules.codes.impactx_conversion.tier`.
        Brho, momentum, energy:
            Reference momentum; see :meth:`_reference`.
        particle: str
            Design particle.
        save: bool
            Also write ``{directory}/{name}.impactx.json``.
        field_maps: bool
            Thick ``RFCavity`` from standing-wave field maps; see
            :meth:`~laura.translator.converters.base.BaseElementTranslator.to_impactx`.

        Returns
        -------
        list[dict]
        """
        from ..conversion_rules.codes.impactx_conversion import reference

        self._check_elements_supported("impactx")
        ref = self._reference(Brho, momentum, energy, particle)
        energy = ref.energy if ref else None
        charge = abs(reference(None, particle)["charge"])
        elements = []
        for d in self._translate(self.create_drifts().values()).values():
            if not d.subelement:
                elements += d.to_impactx(
                    model=model, energy=energy, particle=particle, field_maps=field_maps
                )
                if energy and d.hardware_type == "RFCavity" and d.simulation.change_p0:
                    energy += (
                        float(d.voltage) * charge * np.cos(np.radians(float(d.phase)))
                    )
        if save:
            with open(f"{self.directory}/{self.name}.impactx.json", "w") as f:
                json.dump(elements, f, indent=1)
        return elements

    def to_csrtrack(self) -> str:
        """
        Create a CSRTrack-compatible input file based on the lattice information and
        the settings provided in :attr:`~csrtrack_headers`.

        Returns
        -------
        str
            A CSRTrack-compatible lattice file.
        """
        self._check_elements_supported("csrtrack")
        headers = ["dipole", "quadrupole", "screen"]
        counter = {k: 1 for k in headers}
        elem_dict = self._translate()
        csrtrackstr = "io_path{logfile = log.txt}\nlattice{\n"
        lastelem = list(elem_dict.values())[-1]
        # A CSRTrack screen spans [z, z + 1e-6]; two screens at the same place (or one at the end screen's
        # place) would give a section of negative length, which CSRTrack rejects ("error in lattice").
        screen_length = 1e-6
        end_z = lastelem.physical.end.z
        last_screen_z = None
        for e in elem_dict.values():
            key = e.hardware_type.lower()
            if key == "screen":
                z = e.physical.middle.z
                if (
                    not e.beam_outputs
                    or (last_screen_z is not None and z < last_screen_z + screen_length)
                    or z > end_z - screen_length
                ):
                    continue
                last_screen_z = z
            if key in counter:
                csrtrackstr += e.to_csrtrack(n=counter[key])
                e._warn_dropped_misalignment("CSRTrack", set())
                counter[key] += 1
            elif e.hardware_class not in ("Diagnostic", "Marker") and self.verbose:
                warn(f"Element of type {e.hardware_type} not supported for CSRTrack")
        lastscreen = self._end_screen(
            lastelem,
            "end_screen.csrtrack",
            lastelem.physical.model_copy(update={"middle": lastelem.physical.end}),
        )
        csrtrackstr += lastscreen.to_csrtrack(n=counter["screen"])
        csrtrackstr += "}\n"
        self.csrtrack_headers["tracker"].end_time_marker = (
            "screen" + str(counter["screen"]) + "b"
        )
        for h in self.csrtrack_headers.values():
            csrtrackstr += h.write_csrtrack()
        return csrtrackstr

    def to_madx(
        self,
        *,
        beam: Dict[str, Any] | None = None,
        refer: str = "entry",
        Brho: float | str | None = None,
        momentum: float | None = None,
        energy: float | None = None,
        particle: str | None = None,
    ) -> str:
        """
        Create a MAD-X-compatible ``SEQUENCE`` definition based on the lattice
        information, suitable for :meth:`cpymad.madx.Madx.input` (see the
        `MAD-X User Guide <https://madx.web.cern.ch/webguide/manual.html>`_).

        Parameters
        ----------
        beam: dict
            A dictionary describing a beam distribution with the keys as defined in the
            `Beam Section of the MAD-X User Guide <https://madx.web.cern.ch/webguide/manual.html#Ch7.S1>`_.
            Its energy converts ``MatrixTransform`` maps to MAD-X's (t, pt).
        refer: str
            Gives a reference position for element placement, related to the ``at=`` parameter.
        Brho, momentum, energy, particle:
            Reference momentum, to normalise solenoid strengths; see :meth:`_reference`. ``Brho``
            may also name a MAD-X variable.

        Returns
        -------
        str
            A MAD-X-compatible ``SEQUENCE`` definition. Alignment errors go
            into a ``<name>_errors`` macro, to ``exec`` after each ``USE``
            (done here when ``beam`` is given).
        """
        self._warn_dropped_wakes("MAD-X")
        self._check_elements_supported("madx")
        if not isinstance(Brho, str):
            Brho = self._brho(Brho, momentum, energy, particle)
        elem_dict = self._translate(self.create_drifts().values())
        svals = self.get_s_values(as_dict=True, at_entrance=True)
        exit_svals = self.get_s_values(as_dict=True, at_entrance=False)
        length = max(exit_svals.values()) if exit_svals else 0.0
        centre = str(refer).lower() in ("centre", "center")
        refer = "centre" if centre else "entry"
        fulltext = ""
        errors = ""
        for d in elem_dict.values():
            at = d.physical.start.z if d.subelement else svals[d.name]
            if centre:
                at += d.physical.length / 2
            if isinstance(d, SolenoidTranslator):
                fulltext += d.to_madx(at=at, Brho=Brho)
            elif isinstance(d, MatrixTransformTranslator):
                fulltext += d.to_madx(at=at, gamma=madx_gamma(beam))
            else:
                fulltext += d.to_madx(at=at)
            alignment = d.madx_alignment()
            if alignment:
                terms = ", ".join(f"{k} = {v}" for k, v in alignment.items())
                errors += (
                    f"select, flag=error, clear;\n"
                    f"select, flag=error, range={sanitize_string(d.name)};\n"
                    f"ealign, {terms};\n"
                )

        seqstring = madx_functional_definitions(
            self.functional_definitions, self.resolve_functional
        )
        has_beam = isinstance(beam, Dict)
        if has_beam:
            beamstr = "BEAM"
            for k, v in beam.items():
                beamstr += f", {k.upper()}={v}"
            beamstr += f", SEQUENCE = {sanitize_string(self.name)};\n"
            seqstring += beamstr
        seqstring += (
            f"{sanitize_string(self.name)}: SEQUENCE, refer={refer}, l = {length};\n"
        )
        seqstring += fulltext
        seqstring += "ENDSEQUENCE;\n"
        macro = f"{sanitize_string(self.name)}_errors"
        if errors:
            # EALIGN needs a USEd sequence, and every USE wipes it: re-run with ``exec``
            errors += "select, flag=error, clear;\n"
            seqstring += f"{macro}: macro = {{\n{errors}}};\n"
        if has_beam:
            seqstring += f"USE, PERIOD={sanitize_string(self.name)};"
            if errors:
                seqstring += f"\nexec, {macro};"
        return seqstring

    def to_wake_t(self) -> "Beamline":
        """
        Create a Wake-T-compatible beamline object based on the lattice information.

        Returns
        -------
        Beamline
            A Wake-T `Beamline` object.
        """
        from wake_t import Beamline

        self._check_elements_supported("wake_t")

        elem_dict = self._translate(self.create_drifts().values())
        beamline = []
        for element in elem_dict.values():
            if not element.subelement:
                if element.length > 0:
                    beamline.append(element.to_wake_t())
                    element._warn_dropped_misalignment("Wake-T", set())
        return Beamline(beamline)

    def to_fbpic(self) -> List:
        """
        Create a list of FBPIC objects based on the lattice information.

        Returns
        -------
        List
            A list of FBPIC objects.
        """
        self._check_elements_supported("fbpic")
        elem_dict = self._translate(self.create_drifts().values())
        beamline = []
        if not any(
            [elem.hardware_type.lower() == "plasma" for elem in elem_dict.values()]
        ):
            raise ValueError(
                f"No plasma elements defined for {self.name}; cannot run FBPIC"
            )
        for element in list(elem_dict.values()):
            if element.hardware_type.lower() in ["plasma", "laser"]:
                beamline.append(element)
            elif "drift" in element.hardware_type.lower():
                pass
            else:
                warn(
                    f"Element type {element.hardware_type} not supported for FBPIC; "
                    f"skipping {element.name}"
                )

        return beamline

    def to_hipace(
        self, *, include_ions: bool = False, directory: str | None = None, beam_gamma: float | None = None
    ) -> dict[str, dict]:
        """
        HiPACE++ input parameters for each plasma stage and plasma lens, one run
        each; see :func:`~laura.translator.converters.plasma.PlasmaTranslator.to_hipace`.

        Parameters
        ----------
        include_ions : bool
            Model the background ions as mobile
        directory : str or None
            Where to write the density files of ``custom`` profiles
        beam_gamma : float or None
            Lorentz factor of the incoming beam's slowest particles: fixes the time step
            of a laser stage whose ``dt_bunch`` is ``auto``

        Returns
        -------
        dict[str, dict]
            ``{stage name: {input key: value}}``, in beamline order
        """
        self._check_elements_supported("hipace")
        stages = {}
        for element in self._translate(self.create_drifts().values()).values():
            if element.hardware_type.lower() in ("plasma", "plasmalens"):
                stages[element.name] = element.to_hipace(
                    include_ions=include_ions, directory=directory, beam_gamma=beam_gamma
                )
            elif "drift" not in element.hardware_type.lower() and self.verbose:
                warn(f"Element type {element.hardware_type} not supported for HiPACE++; "
                     f"skipping {element.name}")
        if not stages:
            raise ValueError(f"No plasma elements defined for {self.name}; cannot run HiPACE++")
        return stages

    def to_warpx(
        self,
        *,
        include_ions: bool = False,
        zstart: float | None = None,
        antenna_offset: float | None = None,
        Brho: float = 0.0,
        charge_sign: int = -1,
        directory: str | None = None,
        z_reference: float | None = None,
        rest_energy: float = 0.51099895e6,
        auto_phase: bool = True,
    ) -> dict:
        """
        WarpX input parameters for this line, run as one simulation: its
        elements as WarpX's ``lattice.elements``, which start at box z = 0, plus
        the plasma, box and laser of its plasma stage or plasma lens, if any
        (:func:`~laura.translator.converters.plasma.PlasmaTranslator.to_warpx`).
        Any unsupported element with a length is a drift of that length, with a warning.
        A line without a stage brings no box: the caller sets one.

        With ``z_reference`` the run lasts until the reference particle, tracked
        along the axis through the cavities, reaches the end of the line.

        Parameters
        ----------
        include_ions : bool
            Model the background ions as mobile
        zstart : float or None
            Lattice z of box z = 0 at t = 0; None puts the line's start there.
            What lies behind it -- a beam starting inside the line -- is left out
        antenna_offset : float or None
            How far ahead of the laser centre the antenna sits [m]
        Brho : float
            Beam rigidity [T m], for the quadrupole gradients
        charge_sign : int
            Beam charge sign: WarpX tracks with the real charge, and LAURA's
            ``k1`` focuses the design particle
        directory : str or None
            Where to write the density files of ``custom`` profiles
        z_reference : float or None
            Box z of the reference particle at t = 0, of momentum ``Brho``
        rest_energy : float
            Rest energy of the reference particle [eV]
        auto_phase : bool
            Find each cavity's crest with the reference particle
            (:func:`~laura.translator.utils.fields.onaxis.autophase`);
            otherwise take the cavity's stored ``crest``

        Returns
        -------
        dict
            ``{input key: value}``, in SI units

        Raises
        ------
        ValueError
            For more than one plasma stage or lens, a quadrupole strength without
            ``Brho``, cavities to auto-phase without a reference particle, or a
            reference particle that stops before the end of the line
        """
        from math import factorial

        from ..utils.fields.onaxis import MultipoleTerm, autophase, render, track

        self._check_elements_supported("warpx")
        translated = list(self._translate(self.create_drifts().values()).values())
        elements = [e for e in translated if float(e.physical.length or 0.0) > 0]
        if not elements:
            raise ValueError(f"{self.name} has no elements with a length; cannot run WarpX")
        if zstart is None:
            zstart = float(elements[0].physical.start.z)
        params, lattice, stage, terms = {}, [], None, []
        apertures = [a for a in (e.warpx_aperture(zstart) for e in translated if isinstance(e, ApertureTranslator))
                     if a is not None and a["z"][1] >= 0]  # thin ones too; none wholly behind box z = 0
        if apertures:
            params["_apertures"] = apertures

        def place(name: str, length: float, **fields) -> None:
            key = re.sub(r"\W", "_", name)
            lattice.append(key)
            params.update({f"{key}.type": "drift", f"{key}.ds": length} | {
                f"{key}.{k}": v for k, v in fields.items()})

        lead = float(elements[0].physical.start.z) - zstart
        if lead > 0:
            place("lead_in", lead)
        cut = max(-lead, 0.0)  # what lies behind box z = 0, where WarpX's lattice starts
        for element in elements:
            kind = element.hardware_type.lower()
            length = float(element.physical.length)
            if cut >= length:  # wholly behind the beam
                cut -= length
                continue
            length, cut = length - cut, 0.0
            if kind in ("plasma", "plasmalens"):
                if stage is not None:
                    raise ValueError(
                        f"{self.name}: a WarpX line holds one plasma stage or plasma lens; "
                        f"it has {stage} and {element.name}."
                    )
                stage = element.name
                params |= element.to_warpx(
                    include_ions=include_ions,
                    z_entrance=float(element.physical.start.z) - zstart,
                    antenna_offset=antenna_offset,
                    directory=directory,
                )
                if kind == "plasmalens":
                    place(element.name, length, type="plasmalens", dBdx=element.focusing_strength)
                else:
                    place(element.name, length)
                element._warn_dropped_misalignment("WarpX", set())
            elif kind == "quadrupole":
                if element.k1 and not Brho:
                    raise ValueError(f"{self.name}: WarpX quadrupole gradients need Brho.")
                if element.magnetic.tilt or element.magnetic.multipoles.skew(1):
                    warn(f"WarpX quadrupoles are upright; the tilt and skew of {element.name} are ignored.")
                if getattr(element.simulation, "field_definition", None) is not None:
                    warn(f"WarpX quadrupoles are hard-edged; the field map of {element.name} is ignored.")
                place(element.name, length, type="quad", dBdx=charge_sign * Brho * element.k1)
                element._warn_dropped_misalignment("WarpX", set())
            elif kind in ("sextupole", "octupole"):  # no lattice element: a hard-edged particle field over a drift
                n = 2 if kind == "sextupole" else 3
                knl = float(getattr(element, f"k{n}l"))
                if knl and not Brho:
                    raise ValueError(f"{self.name}: WarpX {kind} fields need Brho.")
                if element.magnetic.tilt or element.magnetic.multipoles.skew(n):
                    warn(f"WarpX {kind}s are upright; the tilt and skew of {element.name} are ignored.")
                terms.append(MultipoleTerm(
                    n, charge_sign * Brho * knl / float(element.magnetic.length) / factorial(n),
                    float(element.magnetic.length), float(element.physical.start.z) - zstart,
                    x=float(element.physical.start.x + element.dx), y=float(element.physical.start.y + element.dy)))
                place(element.name, length)
                element._warn_dropped_misalignment("WarpX", {"dx", "dy"})
            else:
                mapped = (element.warpx_field_terms(zstart)
                          if kind in ("rfcavity", "solenoid", "wiggler") else [])
                if not auto_phase:
                    for term in mapped:
                        term.crest = np.radians(float(element.cavity.crest))
                terms += mapped
                aperture = isinstance(element, ApertureTranslator)  # a drift in the lattice; see _apertures
                if "drift" not in kind and not mapped and not aperture:
                    field = getattr(getattr(element, "simulation", None), "field_definition", None)
                    kind_of_map = getattr(field, "field_type", None)
                    why = f" (its {kind_of_map} field map is not supported)" if kind_of_map else ""
                    warn(f"Element type {element.hardware_type} not supported for WarpX{why}; "
                         f"{element.name} is a drift")
                place(element.name, length)
                kept = {"dx", "dy", "dz"} if mapped else {"dx", "dy"} if aperture else set()
                element._warn_dropped_misalignment("WarpX", kept)
        params["lattice.elements"] = lattice
        if z_reference is not None and Brho:
            p0c = Brho * speed_of_light
            if auto_phase:
                autophase(terms, z_reference, p0c, rest_energy, charge_sign)
            end = sum(params[f"{key}.ds"] for key in lattice)
            arrival, energy = track(terms, z_reference, p0c, rest_energy, charge_sign, end)
            if energy == -np.inf:
                raise ValueError(f"{self.name}: the reference particle stops before the end of the line.")
            beta0, beta1 = (pc / np.hypot(pc, rest_energy)
                            for pc in (p0c, np.sqrt((energy + rest_energy) ** 2 - rest_energy**2)))
            if abs(beta1 - beta0) > 1e-3:
                warn(f"{self.name}: the reference particle's speed goes from {beta0:.4f} c to "
                     f"{beta1:.4f} c; a box moving at constant speed (its average) loses track "
                     "of a beam accelerated this much, e.g. in a gun.")
            params["stop_time"] = arrival
        elif auto_phase and any(t.frequency for t in terms):
            raise ValueError(f"{self.name}: auto-phasing the cavities needs z_reference and Brho.")
        return params | render(terms)

    def to_bdsim(
        self,
        *,
        save: bool = False,
        beam=None,
        charge_sign: int | float = 1,
        integrator_set: str = "bdsimmatrix",
        Brho: float | None = None,
        momentum: float | None = None,
        energy: float | None = None,
        particle: str | None = None,
        rf_slices_per_wavelength: int = 10,
    ) -> "Machine":
        """
        Create a BDSIM-compatible Machine object based on the lattice information.

        Parameters
        ----------
        save: bool
            Flag to indicate whether to save the lattice to a file.
        beam: Beam | None
            BDSIM `Beam` object.
        charge_sign: int or float
            Beam particle charge sign; see
            :meth:`~laura.translator.converters.base.BaseElementTranslator.to_bdsim`.
        integrator_set: str
            BDSIM ``integratorSet`` option the lattice will be tracked with; see
            :meth:`~laura.translator.converters.base.BaseElementTranslator.to_bdsim`.
        Brho, momentum, energy, particle:
            Reference momentum at the start of the section, for solenoids; see :meth:`_reference`. BDSIM
            scales ``ks`` by its design rigidity, which it raises through each cavity, so this is raised the
            same way.
        rf_slices_per_wavelength: int
            Slices each RF cavity is written as, per RF wavelength; see
            :meth:`~laura.translator.converters.cavity.RFCavityTranslator.to_bdsim`.

        Returns
        -------
        Machine
            A BDSIM `Machine` object, with its ``integratorSet`` and
            ``buildPoleFaceGeometry=0`` options set; add to ``machine.options``
            rather than replacing them.
        """
        from pybdsim.Beam import Beam
        from pybdsim.Builder import GmadObject, Machine
        from pybdsim.Builder import Marker as Marker_bds
        from pybdsim.Options import Options

        from ..utils.functions import bdsim_functional_definitions

        self._check_elements_supported("bdsim")
        Brho = self._brho(Brho, momentum, energy, particle)
        elem_dict = self._translate(self.create_drifts().values())
        elements = []
        samplers = set()
        if any(
            q is not None
            for q in [
                self.beampipe_aperture_type,
                self.beampipe_size,
                self.beampipe_material,
            ]
        ):
            section_aperture = {
                "type": self.beampipe_aperture_type,
                "size": self.beampipe_size,
                "material": self.beampipe_material,
            }
        else:
            section_aperture = None

        for d in elem_dict.values():
            kwargs = {"Brho": Brho} if isinstance(d, SolenoidTranslator) else {}
            if isinstance(d, RFCavityTranslator):
                kwargs = {"rf_slices_per_wavelength": rf_slices_per_wavelength}
            built = d.to_bdsim(
                section_aperture=section_aperture,
                charge_sign=charge_sign,
                integrator_set=integrator_set,
                **kwargs,
            )
            if Brho and isinstance(d, RFCavityTranslator):
                Brho = _bdsim_rigidity_after(built, Brho)
            # a thin multipole with skew terms comes back as several elements
            built = built if isinstance(built, list) else [built]
            elements.extend(built)
            if d.beam_outputs:
                samplers.update(id(b) for b in built if isinstance(b, Marker_bds))

        machine = Machine()
        machine.AddOptions(
            Options(integratorSet=f'"{integrator_set}"', buildPoleFaceGeometry=0)
        )
        sanitized_name = self.name.replace("-", "_")
        definitions = bdsim_functional_definitions(
            self.functional_definitions, self.resolve_functional
        )
        variables_file = f"{sanitized_name}_variables.gmad"
        if definitions:
            machine.AddIncludePre(variables_file)

        for be in elements:
            if isinstance(be, GmadObject):
                # a definition an element refers to (a crystal), not part of the line
                machine.AddObject(be)
                continue
            machine.Append(be)
            if id(be) in samplers:
                machine.AddSampler(be.name)
        if isinstance(beam, Beam):
            machine.AddBeam(beam)
        if save:
            if definitions:
                with open(f"{self.directory}/{variables_file}", "w") as vfile:
                    vfile.write(definitions)
            main_file = f"{self.directory}/{sanitized_name}.gmad"
            machine.Write(main_file)
            use_before_samplers(main_file)

        return machine
