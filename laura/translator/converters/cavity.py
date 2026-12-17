from typing import Dict
from warnings import warn

import numpy as np
from pydantic import computed_field, model_validator

from laura.models.constants import speed_of_light
from laura.models.rf import RFCavityElement
from laura.models.simulation import RFCavitySimulationElement
from laura.translator.utils.fields import FieldMap
from laura.translator.utils.fields.gdf import gpt_tw_mockup
from laura.translator.utils.fields.opal import opal_tw_window

from ..converters import (
    elements_bmad,
    elements_elegant,
    elements_madx,
    elements_opal,
)
from ..utils.functions import (
    cavity_energy_gain,
    sanitize_string,
    transit_time_integral,
)
from .base import BaseElementTranslator, ocelot_attributes
from .codes.slipstream import SlipstreamElement


class RFCavityTranslator(BaseElementTranslator):
    """
    Translator class for converting a :class:`~laura.models.element.RFCavity` element instance into a string or
    object that can be understood by various simulation codes.
    """

    cavity: RFCavityElement
    """Cavity element."""

    simulation: RFCavitySimulationElement
    """Cavity simulation element"""

    wakefile: str | None = None
    """Name of wakefile associated with the cavity."""

    trwakefile: str | None = None
    """Name of transverse wakefile associated with the cavity."""

    zwakefile: str | None = None
    """Name of longitudinal wakefile associated with the cavity."""

    tw_focusing: bool = True
    """Use travelling-wave transverse focusing for TravellingWave cavities. Set from
    :attr:`~laura.translator.converters.section.SectionLatticeTranslator.tw_focusing`."""

    bmad_geometry: str | None = None
    """Geometry of the branch this cavity is being written into, when known.

    Set to ``"closed"`` by :meth:`SectionLatticeTranslator.to_bmad` so the
    cavity can pick the form Bmad allows there; see :meth:`to_bmad`."""

    @model_validator(mode="before")
    @classmethod
    def preserve_cavity_subtype_and_madx_defaults(cls, data):
        """Rebuild the specialised cavity payload needed by each exporter.

        ``translate_elements`` passes a serialised element dictionary to its
        translators. MAD-X ``TWCAVITY`` does not use the ASTRA-only mode
        fraction, so supply its neutral value when the serialized payload has
        none. Deflecting versus accelerating output is selected from
        ``hardware_type``, not from the payload model class.
        """
        if not isinstance(data, dict) or not isinstance(data.get("cavity"), dict):
            return data

        payload = dict(data)
        cavity = dict(payload["cavity"])
        if str(cavity.get("structure_type", "")).lower() == "travellingwave":
            if cavity.get("mode_numerator") is None:
                cavity["mode_numerator"] = 1
            if cavity.get("mode_denominator") is None:
                cavity["mode_denominator"] = 1
            payload["cavity"] = RFCavityElement(**cavity)

        return payload

    @computed_field
    @property
    def structure_type(self) -> str:
        """
        The structure type, spelled the one way the rest of this class tests for.
        Works for US and British spelling (Travelling/Traveling wave)
        """
        value = str(getattr(self.cavity, "structure_type", "StandingWave"))
        return {
            "travellingwave": "TravellingWave",
            "travelingwave": "TravellingWave",
            "standingwave": "StandingWave",
        }.get(value.replace("_", "").lower(), value)

    @property
    def phase(self) -> float:
        """Cavity phase, resolving a functional definition if set symbolically."""
        return self.resolve(self.cavity.phase)

    @property
    def field_amplitude(self) -> float:
        """Cavity field amplitude, resolving a functional definition if set symbolically."""
        return self.resolve(self.simulation.field_amplitude)

    @property
    def voltage(self) -> float:
        """Voltage [V] for codes that take one: :attr:`field_amplitude`, times
        :meth:`voltage_factor`."""
        return self.field_amplitude * self.voltage_factor()

    def voltage_factor(self) -> float:
        """1 for a standing-wave cavity; an effective length [m] turning a
        travelling-wave cavity's gradient into a voltage."""
        if self.structure_type != "TravellingWave":
            return 1.0
        return abs((self.get_cells() + 3.8) * self.cavity.cell_length / np.sqrt(2))

    @computed_field
    @property
    def tcolumn(self) -> str | None:
        return f'"{self.simulation.t_column}"' if self.simulation.t_column else None

    @computed_field
    @property
    def zcolumn(self) -> str | None:
        return f'"{self.simulation.z_column}"' if self.simulation.z_column else None

    @computed_field
    @property
    def wxcolumn(self) -> str | None:
        return f'"{self.simulation.wx_column}"' if self.simulation.wx_column else None

    @computed_field
    @property
    def wycolumn(self) -> str | None:
        return f'"{self.simulation.wy_column}"' if self.simulation.wy_column else None

    @computed_field
    @property
    def wzcolumn(self) -> str | None:
        return f'"{self.simulation.wz_column}"' if self.simulation.wz_column else None

    def to_bmad(self) -> str:
        """
        Generate a Bmad RF or crab-cavity definition.

        Returns
        -------
        str
            String representation of the element for Bmad
        """
        self.start_write()
        etype = self._convert_type_bmad(self.hardware_type)
        if etype == "lcavity" and self.bmad_geometry == "closed":
            etype = "rfcavity"
        parameters = self._bmad_parameters(etype)
        frequency, voltage = parameters.get("rf_frequency"), parameters.get("voltage")
        if (
            etype == "rfcavity"
            and isinstance(frequency, (int, float))
            and frequency == 0
        ):
            # Tao cannot find a closed orbit through an rfcavity with rf_frequency = 0
            # (the maps hold NaN), so a cavity that is off is written as the drift it is.
            if isinstance(voltage, (int, float)) and voltage == 0:
                warn(
                    f"RF cavity {self.name!r} has zero voltage and zero frequency; "
                    "written to Bmad as a drift of the same length."
                )
                return self._format_bmad(
                    "drift", {"l": parameters["l"]} if "l" in parameters else {}
                )
            warn(
                f"RF cavity {self.name!r} has zero frequency but voltage {voltage}; "
                "Bmad cannot track a closed orbit through an rfcavity with "
                "rf_frequency = 0."
            )
        phase = self.cavity.phase
        sign, offset = (1, 90) if etype in ("crab_cavity", "rfcavity") else (-1, 0)
        parameters["phi0"] = (
            f"({sign} * ({phase}) + {offset}) / 360"
            if not self._resolve_functional and self.is_functional(phase)
            else (sign * self.resolve(phase) + offset) / 360
        )
        voltage = parameters.get("voltage")
        if voltage is not None and self.structure_type == "TravellingWave":
            factor = self.travelling_wave_voltage_factor()
            parameters["voltage"] = (
                f"({voltage}) * {factor}"
                if not self._resolve_functional and self.is_functional(voltage)
                else factor * self.resolve(voltage)
            )
        if "cavity_type" in elements_bmad[etype]:
            structure = str(self.structure_type).replace("_", "").lower()
            parameters["cavity_type"] = {
                "standingwave": "standing_wave",
                "travellingwave": "traveling_wave",
                "travelingwave": "traveling_wave",
            }.get(structure, structure)
        self._bmad_sr_wake(parameters)
        return self._format_bmad(etype, parameters)

    def set_wakefield_column_names(self, wakefield_file_name: str | None) -> None:
        """
        Set the column names for the wakefield file, based on ``wakefield_definition``.

        Parameters
        ----------
        wakefield_file_name: str or None
            Name of the wakefield file; nothing is set if there is no file
        """
        if wakefield_file_name is None:
            return
        if all([x is not None for x in [self.wxcolumn, self.wycolumn, self.wzcolumn]]):
            self.wakefile = f'"{wakefield_file_name}"'
            return
        elif self.wzcolumn is not None and all(
            [x is None for x in [self.wxcolumn, self.wycolumn]]
        ):
            self.zwakefile = f'"{wakefield_file_name}"'
            return
        elif self.wzcolumn is None and all(
            [x is not None for x in [self.wxcolumn, self.wycolumn]]
        ):
            self.trwakefile = f'"{wakefield_file_name}"'
            return

    def to_slipstream(self) -> SlipstreamElement:
        """
        ``slipstream`` record for this cavity -- carries both a raw-field
        representation (``field_map_hdf5_path``/``wakefield_hdf5_path``/
        ``e_max_v_per_m``/``n_cells``/``injector_phase_deg``, for slipstream's
        space-charge ``Injector``, real Boris-pusher field tables read
        directly from LAURA's own HDF5 format -- ``start_write()`` resolves
        both ``simulation.field_definition``/``wakefield_definition`` into
        real ``FieldMap``s with an absolute ``.filename``, the same
        resolution ``to_astra()``/``to_elegant()`` use internally, but no
        ASTRA/elegant-format regeneration is involved here) and a lumped peak
        voltage (``voltage_v``, for slipstream's linac ``ElementSpec``/
        ``LinacTracker``, an elegant-``RFCA``-style single kick --
        ``phase_deg`` is applied separately by the tracker, not baked in
        here). ``voltage_v`` is :attr:`voltage`, the number :meth:`to_elegant`
        writes as ``VOLT=`` (the travelling-wave compensation factor times the
        field amplitude; the amplitude itself for a standing-wave structure).

        Returns
        -------
        SlipstreamElement
        """
        self.start_write()
        field_map_hdf5_path = getattr(
            self.simulation.field_definition, "filename", None
        )
        wakefield_hdf5_path = getattr(
            self.simulation.wakefield_definition, "filename", None
        )
        # get_field_reference_position()[2] + self.dz, not physical.start.z --
        # the exact computation _write_astra_cavity uses for ASTRA's own
        # C_pos, see SolenoidTranslator.to_slipstream()'s identical fix.
        field_ref_pos = self.get_field_reference_position()
        deflector = self.hardware_type in ("RFDeflectingCavity", "CrabCavity")
        return SlipstreamElement(
            name=self.name,
            hardware_type=self.hardware_type,
            length=self.physical.length,
            z_m=float(field_ref_pos[2]) + self.dz,
            field_map_hdf5_path=field_map_hdf5_path,
            wakefield_hdf5_path=wakefield_hdf5_path,
            e_max_v_per_m=self.field_amplitude,
            frequency_hz=self.cavity.frequency,
            n_cells=self.get_cells() or 0,
            # elegant's own PHASE convention ("all phases are +90 degrees",
            # see to_elegant()'s own comment), not LAURA's native
            # off-crest-is-zero self.phase -- ready for slipstream's
            # ElementSpec.phase_rad = phase_deg * pi/180 unconverted, the
            # exact convention parse_elegant_lattice already assumes.
            phase_deg=-self.phase if deflector else 90.0 - self.phase,
            # ASTRA's/Injector's own convention instead (self.phase verbatim,
            # off-crest-is-zero) -- confirmed directly against
            # Injector.from_astra's own cavity construction (injector.py:595,
            # Auto_phase=T reads ASTRA's own Phi straight into phase_deg with
            # no transform at all -- a different convention than elegant's).
            injector_phase_deg=self.phase,
            crest_deg=self.cavity.crest,
            voltage_v=self.field_amplitude if deflector else self.voltage,
            cell_length=self.cavity.cell_length or 0.0,
            # Same overrides to_elegant() applies: elegant's own N_KICKS
            # convention is 3 per physical cell, and a TravellingWave
            # structure forces elegant's TW1 body-focus model regardless of
            # the raw (standing-wave-default) "SRS" simulation setting.
            n_kicks=3 * self.get_cells() if (self.get_cells() or 0) > 1 else 1,
            change_p0=bool(self.simulation.change_p0),
            end1_focus=bool(self.simulation.end1_focus),
            end2_focus=bool(self.simulation.end2_focus),
            body_focus_model=(
                "TW1"
                if self.cavity.structure_type == "TravellingWave"
                else self.simulation.body_focus_model
            ),
        )

    def to_elegant(self) -> str:
        """
        Writes the cavity element string for ELEGANT.

        Returns
        -------
        str
            String representation of the element for ELEGANT
        """
        self.start_write()
        wholestring = ""
        etype = self._convert_type_elegant(self.hardware_type)
        if self.hardware_type == "RFCavity" and not self._wakefield_active():
            etype = "rfca"
        elif self._wakefield_active():
            wakefield_file_name = self.generate_field_file_name(
                self.simulation.wakefield_definition, code="elegant"
            )
            wake, sim = self.simulation.wakefield_definition, self.simulation
            sim.t_column = sim.t_column or "t"
            for col in ("Wx", "Wy", "Wz"):
                if getattr(
                    getattr(wake, col, None), "value", None
                ) is not None and not getattr(sim, f"{col.lower()}_column"):
                    setattr(sim, f"{col.lower()}_column", col)
            self.set_wakefield_column_names(wakefield_file_name)
        string = f"{self.name}: {etype}"
        preferred = {
            "n_kicks": (
                "simulation_n_kicks" if self.simulation.n_kicks else "cavity_n_cells"
            )
        }
        keys = []
        for output, direct, nested in (
            ("wakefile", "wakefile", "simulation_wakefile"),
            ("zwakefile", "zwakefile", "simulation_zwakefile"),
            ("trwakefile", "trwakefile", "simulation_trwakefile"),
            ("tcolumn", "tcolumn", "simulation_t_column"),
            ("zcolumn", "zcolumn", "simulation_z_column"),
            ("wxcolumn", "wxcolumn", "simulation_wx_column"),
            ("wycolumn", "wycolumn", "simulation_wy_column"),
            ("wzcolumn", "wzcolumn", "simulation_wz_column"),
        ):
            preferred[output] = direct if getattr(self, direct) is not None else nested
        emitted = set()
        # `_convert_keyword_elegant`, built once rather than per key
        convert = self._keyword_converter_elegant(
            self._convert_type_elegant(self.hardware_type)
        )
        for source_key, value in self.full_dump(
            resolve=self._resolve_functional
        ).items():
            converted_key = convert(source_key).lower()
            if preferred.get(converted_key, source_key) != source_key:
                continue
            if converted_key in emitted:
                continue
            if (
                source_key not in {"name", "type", "commandtype"}
                and converted_key in elements_elegant[etype]
                and value is not None
            ):
                key = converted_key
                emitted.add(key)
                # rftmez0 uses frequency instead of freq
                if etype == "rftmez0" and key == "freq":
                    key = "frequency"
                functional = self.is_functional(value)
                if self.hardware_type in [
                    "RFCavity",
                    "RFDeflectingCavity",
                    "CrabCavity",
                ]:
                    if key == "phase":
                        if etype == "rftmez0":
                            # If using rftmez0 or similar
                            if functional:
                                value = self._rpn(value, 360.0, "/", 2 * 3.14159, "*")
                            else:
                                value = (value / 360.0) * (2 * 3.14159)
                        elif etype in ("rfdf", "rftm110"):
                            # elegant's deflectors kick as cos(phase + wt)
                            value = (
                                self._rpn(0, value, "-") if functional else 0 - value
                            )
                        else:
                            value = (
                                self._rpn(90, value, "-") if functional else 90 - value
                            )

                # In ELEGANT the voltages need to be compensated
                if key == "volt":
                    if self.structure_type == "TravellingWave":
                        factor = abs(
                            (self.get_cells() + 3.8)
                            * self.cavity.cell_length
                            * (1 / np.sqrt(2))
                        )
                        value = (
                            self._rpn(factor, value, "*")
                            if functional
                            else factor * value
                        )
                    elif functional:
                        value = self._elegant_value(value)
                elif key == "voltage" and functional:
                    value = self._elegant_value(value)
                # If using rftmez0 or similar
                if key == "ez_peak":
                    value = (
                        self._rpn(1e-3 / np.sqrt(2), value, "*", "abs")
                        if functional
                        else abs(1e-3 / (np.sqrt(2)) * value)
                    )

                if key == "wakefile":
                    value = value

                if key == "body_focus_model" and (
                    not self.length or self.field_amplitude == 0
                ):
                    continue
                if (
                    key == "body_focus_model"
                    and self.structure_type == "TravellingWave"
                    and self.tw_focusing
                ):
                    value = "TW1"

                # In CAVITY NKICK = n_cells
                if (
                    key == "n_kicks"
                    and source_key == "cavity_n_cells"
                    and self.get_cells() > 1
                ):
                    value = 3 * self.get_cells()

                if key == "n_bins" and not functional and value > 0 and self.verbose:
                    print(
                        "WARNING: Cavity n_bins is not zero - check log file to ensure correct behaviour!"
                    )
                value = 1 if value is True else value
                value = 0 if value is False else value
                if key not in keys:
                    string += f", {key} = {value!s}"
                keys.append(key)
        self._warn_dropped_misalignment("elegant", emitted, "tilt" in emitted)
        wholestring += f"{string};\n"
        return wholestring

    def to_ocelot(self) -> object:
        """
        Creates the cavity element for Ocelot.

        Returns
        -------
        object
            Ocelot Cavity object
        """
        from ..conversion_rules.codes import ocelot_conversion

        type_conversion_rules_ocelot = ocelot_conversion.ocelot_conversion_rules
        self.start_write()
        self.generate_field_file_name(
            self.simulation.wakefield_definition, code="ocelot"
        )
        obj = type_conversion_rules_ocelot[self.hardware_type](eid=self.name)
        attributes = ocelot_attributes(type(obj))
        convert = self._keyword_converter("ocelot")
        for key, value in self.full_dump().items():
            if (
                not key == "name"
                and not key == "type"
                and not key == "commandtype"
                and (value.size > 0 if isinstance(value, np.ndarray) else value)
                and convert(key) in attributes
            ):
                key = convert(key).lower()
                if self.hardware_type in ["RFCavity", "RFDeflectingCavity"]:
                    if key == "v":
                        if self.structure_type == "TravellingWave":
                            value = (
                                value
                                * 1e-9
                                * abs(
                                    (self.get_cells() + 3.8)
                                    * self.cavity.cell_length
                                    * (1 / np.sqrt(2))
                                )
                            )
                        else:
                            value = value * 1e-9
                setattr(obj, key, value)
        if not obj.l:
            obj.l = 1e-9
        return obj

    def to_cheetah(self) -> object:
        """
        Creates the cavity element for Cheetah.

        Returns
        -------
        object
            Cheetah Cavity object
        """
        from torch import float64, tensor

        from ..conversion_rules.codes import cheetah_conversion

        type_conversion_rules_cheetah = cheetah_conversion.cheetah_conversion_rules
        self.start_write()
        obj = type_conversion_rules_cheetah[self.hardware_type](
            name=self.name,
            length=tensor(self.physical.length, dtype=float64),
            sanitize_name=True,
        )
        buffers = obj.__class__(
            length=tensor(self.physical.length, dtype=float64)
        )._buffers
        for key, value in self.full_dump().items():
            if (key not in ["name", "type", "commandtype"]) and (
                self._convert_keyword_cheetah(key) in buffers
            ):
                key = self._convert_keyword_cheetah(key)
                value = (
                    getattr(self, key)
                    if hasattr(self, key) and getattr(self, key) is not None
                    else value
                )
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
        if hasattr(obj, "cavity_type"):
            if self.cavity.structure_type == "TravellingWave" and self.tw_focusing:
                obj.cavity_type = "traveling_wave"
            else:
                obj.cavity_type = "standing_wave"
        self._cheetah_float64(obj)
        return obj

    def to_astra(self, n: int = 0, **kwargs: dict) -> str:
        """
        Writes the cavity element string for ASTRA.

        Parameters
        ----------
        n: int
            Element index number
        **kwargs: dict
            Keyword args

        Returns
        -------
        str
            String representation of the element for ASTRA
        """
        self.start_write()
        field_ref_pos = self.get_field_reference_position()
        auto_phase = kwargs["auto_phase"] if "auto_phase" in kwargs else True
        crest = self.cavity.crest if not auto_phase else 0
        field_file_name = self.generate_field_file_name(
            self.simulation.field_definition, code="astra"
        )
        if field_file_name is None:
            raise ValueError(
                f"{self.name}: ASTRA cavities need a field map "
                "(simulation.field_definition)."
            )
        return self._write_astra_dictionary(
            {
                "C_pos": {"value": field_ref_pos[2] + self.dz, "default": 0},
                "FILE_EFieLD": {"value": f"'{field_file_name}'", "default": ""},
                "C_numb": {"value": self.get_cells()},
                "Nue": {
                    "value": float(self.cavity.frequency) / 1e9,
                    "default": 2998.5,
                },
                "MaxE": {
                    "value": float(self.field_amplitude) / 1e6,
                    "default": 0,
                },
                "Phi": {"value": crest - self.phase, "default": 0.0},
                "C_smooth": {"value": self.simulation.smooth, "default": None},
                "C_xoff": {
                    "value": field_ref_pos[0] + self.dx,
                    "default": None,
                    "type": "not_zero",
                },
                "C_yoff": {
                    "value": field_ref_pos[1] + self.dy,
                    "default": None,
                    "type": "not_zero",
                },
                "C_xrot": {
                    "value": self._astra_rotation("x"),
                    "default": None,
                    "type": "not_zero",
                },
                "C_yrot": {
                    "value": self._astra_rotation("y"),
                    "default": None,
                    "type": "not_zero",
                },
                "C_zrot": {
                    "value": self._astra_rotation("z"),
                    "default": None,
                    "type": "not_zero",
                },
            },
            n,
        )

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
        obj = type_conversion_rules_xsuite[self.hardware_type]
        properties = {}
        for key, value in self.full_dump(resolve=self._resolve_functional).items():
            if (key not in ["name", "type", "commandtype"]) and (
                self._convert_keyword_xsuite(key) in list(obj.__dict__.keys())
            ):
                key = self._convert_keyword_xsuite(key)
                functional = self.is_functional(value)
                if key == "phase":
                    value = (
                        f"(90 - ({value})) * {np.pi / 180}"
                        if functional
                        else np.radians(90 - value)
                    )
                if key == "voltage" and not functional:
                    if self.structure_type == "TravellingWave":
                        value = value * abs(
                            (self.get_cells() + 3.8)
                            * self.cavity.cell_length
                            * (1 / np.sqrt(2))
                        )
                    else:
                        value = value
                if value is not None:
                    properties.update({key: value})
        if self.get_cells() > 1 and not properties.get("num_kicks"):
            properties["num_kicks"] = 3 * self.get_cells()
        return self.name, obj, properties

    def to_bdsim(
        self,
        section_aperture: Dict | None = None,
        charge_sign: int | float = 1,
        integrator_set: str = "bdsimmatrix",
        rf_slices_per_wavelength: int = 10,
    ) -> object:
        """
        Generates a BDSIM object based on the element's properties and type.

        BDSIM's ``rfcavity`` field is uniform along the element and phased to
        its centre, so one cavity many wavelengths long averages its own
        field away. The cavity is therefore written as equal-phase slices,
        with the gradient raised by one slice's transit-time factor so that
        the beam gains the full voltage. BDSIM's design rigidity leaves that
        factor out, so it overshoots the gain slightly.

        Parameters
        ----------
        section_aperture: dict, optional
                Dictionary containing aperture information for the section,
                which may be used to set the aperture of the BDSIM element.
        charge_sign: int or float, optional
                Beam particle charge sign; unused here.
        integrator_set: str, optional
                BDSIM ``integratorSet`` option; unused here.
        rf_slices_per_wavelength: int, optional
                Slices per RF wavelength, at least 2.5 mm long; slices get a
                1 mm wall, as BDSIM's cavity needs a length over twice it.
                BDSIM steps each slice at 2.5% of its length, so tracking
                through cavities slows in proportion.

        Returns
        -------
        object | list
            BDSIM object, or one per slice
        """
        from ..conversion_rules.codes import bdsim_conversion

        obj = bdsim_conversion.bdsim_conversion_rules[self.hardware_type]
        keywords = self._bdsim_keywords(obj, section_aperture)
        if "phase" in keywords:
            keywords["phase"] = -self.cavity.phase * np.pi / 180
        if "gradient" in keywords:
            if self.structure_type == "TravellingWave" and obj.__name__ != "RFX":
                keywords["gradient"] *= abs(
                    (self.get_cells() + 3.8)
                    * self.cavity.cell_length
                    * (1 / np.sqrt(2))
                    / self.physical.length
                )
            else:
                keywords["gradient"] /= self.physical.length
        keywords = self._bdsim_charge_sign(obj, keywords, charge_sign, integrator_set)
        frequency = float(keywords.get("frequency") or 0.0)
        length = float(keywords.get("l") or 0.0)
        if "gradient" not in keywords or frequency <= 0 or length <= 0:
            return obj(**keywords)
        wavelength = speed_of_light / frequency
        n = max(1, round(length / max(wavelength / rf_slices_per_wavelength, 2.5e-3)))
        # beta = 1; a slow (gun) beam sees a smaller transit-time factor
        x = np.pi * length / n / wavelength
        keywords["gradient"] = float(keywords["gradient"]) * x / np.sin(x)
        keywords["l"] = length / n
        if n == 1:
            return obj(**keywords)
        # a pillbox needs l > 2 * wall (BDSIM's default wall, 2.5 mm, fails 5 mm X-band slices)
        keywords["beampipeThickness"] = 1e-3
        return [
            obj(**{**keywords, "name": f"{keywords['name']}_{i + 1}"}) for i in range(n)
        ]

    def rf_focusing(
        self,
        length: float,
        voltage: float,
        cos_phi: float,
        p0c: float,
        p1: float | None = None,
    ) -> tuple:
        """
        The cavity's transverse 2x2 map in (x, px), px over the local reference
        momentum: hard-edge (Chambers) lenses about an accelerating drift for a
        travelling wave, and the Rosenzweig-Serafini matrix for a standing wave,
        or a travelling wave when :attr:`~tw_focusing` is off.

        Parameters
        ----------
        length: float
            Cavity length [m]
        voltage: float
            Peak energy gain [eV]
        cos_phi: float
            Cosine of the phase off crest
        p0c: float
            Reference momentum ahead of the cavity [eV]
        p1: float, optional
            Reference momentum after it [eV]; defaults to ``p0c`` plus the gain

        Returns
        -------
        tuple
            (map, accelerating-drift body, exit lens, reference momentum after)
        """
        L = length  # noqa N806
        gain = voltage * cos_phi
        p1 = p0c + gain if p1 is None else p1
        log_ratio = np.log1p(gain / p0c) / (gain / p0c) if gain else 1.0
        body = np.array([[1, L * log_ratio], [0, p0c / p1]])
        exit = np.array([[1, 0], [gain / (2 * L * p1), 1]])
        if self.structure_type == "TravellingWave" and self.tw_focusing:
            target = exit @ body @ np.array([[1, 0], [-gain / (2 * L * p0c), 1]])
        else:
            alpha = np.sqrt(0.125) * voltage / p0c * log_ratio
            c, s = np.cos(alpha), np.sin(alpha)
            target = np.array(
                [
                    [
                        c - np.sqrt(2) * cos_phi * s,
                        np.sinc(alpha / np.pi) * log_ratio * L,
                    ],
                    [
                        -voltage / (p1 * np.sqrt(2) * L) * (0.5 + cos_phi**2) * s,
                        p0c / p1 * (c + np.sqrt(2) * cos_phi * s),
                    ],
                ]
            )
        return target, body, exit, p1

    def xsuite_edges(self, cavity: object, p0c: float, mass0: float) -> tuple:
        """
        Transverse focusing for an Xsuite cavity, which has none of its own; see
        :meth:`rf_focusing`.

        The reference momentum is raised in two steps, either side of the
        cavity, so that through it the beam's slip behind the reference,
        averaged over the kicks, is zero; a ``TimeDelay`` then takes off what
        is left at the exit. The steps only
        rescale ``px``, so the transverse map is unchanged.

        Parameters
        ----------
        cavity: xtrack.Cavity
            The cavity
        p0c: float
            Reference momentum ahead of the cavity [eV]
        mass0: float
            Rest energy of the reference particle [eV]

        Returns
        -------
        tuple
            (entrance map, reference increase ahead, reference increase after,
            zeta shift, exit lens, reference momentum after)
        """
        import xtrack as xt

        cos_phi = np.sin(cavity.phase + np.radians(cavity.lag))
        target, body, exit, p1 = self.rf_focusing(
            cavity.length, cavity.voltage, cos_phi, p0c
        )
        # the beam's 1/beta - 1 along the cavity, at a constant energy gain
        # (m^2 / (p (E + p)), without the cancellation of subtracting them)
        length = cavity.length
        s = (np.arange(400) + 0.5) / 400 * length
        energy = (
            np.hypot(p0c, mass0)
            + (np.hypot(p1, mass0) - np.hypot(p0c, mass0)) * s / length
        )
        p = np.sqrt(np.maximum(energy**2 - mass0**2, 0.0))
        slower = mass0**2 / (p * (energy + p))
        # a reference this much slower than light keeps the slip, weighted by
        # how many kicks it passes, zero on average: (L - s) weights 1/beta
        r = np.sum((length - s) * slower) / np.sum(length - s)
        mean = mass0 / np.sqrt(r * (r + 2)) if r > 0 else p0c
        # the slip left at the exit, put back so the next element starts on time
        slip = np.sum(r - slower) / (1 + r) * length / len(s)

        def taylor_map(m: np.ndarray) -> object:
            m1 = np.eye(6)
            m1[:2, :2] = m1[2:4, 2:4] = m
            return xt.FirstOrderTaylorMap(m1=m1)

        return (
            taylor_map(np.linalg.inv(exit @ body) @ target),
            xt.ReferenceEnergyIncrease(Delta_p0c=mean - p0c),
            xt.ReferenceEnergyIncrease(Delta_p0c=p1 - mean),
            xt.TimeDelay(shift_zeta=slip),  # zeta -= shift_zeta
            taylor_map(exit),
            p1,
        )

    def to_madx(self, at: float = None) -> str:
        """
        Writes the cavity element string for MAD-X.

        MAD-X ``VOLT`` is in MV and ``FREQ`` in MHz (LAURA stores volts and Hz),
        and ``LAG`` is the phase lag in fractions of a full RF cycle with the
        crest at ``LAG = 0.25`` (a sine convention), so LAURA's
        off-crest-is-zero ``phase`` [deg] is converted via
        ``lag = (90 - phase) / 360`` -- the same +90 degree convention used for
        ELEGANT, expressed as a fraction of 360 degrees rather than degrees.

        A travelling-wave cavity (``cavity.structure_type == "TravellingWave"``)
        is written as an ``RFCAVITY`` with its travelling-wave voltage: MAD-X's
        ``TWCAVITY`` does not accelerate.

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
        etype = self._convert_type_madx(self.hardware_type)
        string = f"{sanitize_string(self.name)}: {etype}"
        for key, value in self._dump_items(
            self._convert_keyword_madx,
            elements_madx[etype],
            resolve=self._resolve_functional,
            unique=False,
        ):
            functional = self.is_functional(value) and not self._resolve_functional
            if key == "lag":
                value = (
                    f"(90 - ({value})) / 360" if functional else (90 - value) / 360.0
                )
            if key == "volt":
                if self.structure_type == "TravellingWave":
                    factor = abs(
                        (self.get_cells() + 3.8)
                        * self.cavity.cell_length
                        * (1 / np.sqrt(2))
                    )
                else:
                    factor = 1.0
                value = (
                    f"({value}) * {factor / 1e6}"
                    if functional
                    else factor * value / 1e6
                )
            if key == "freq" and not functional:
                value = value / 1e6
            string += f", {key} {':=' if functional else '='} {self._flag(value)}"
        if at is not None:
            string += f", at = {at}"
        return f"{string};\n"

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
        if etype == "rfcavity" and self.structure_type == "TravellingWave":
            etype = "travelingwave"
        wholestring = f"{self.name.replace('-', '_')}: {etype}"
        if etype.lower() == "drift" or self.simulation.field_definition is None:
            return ""
        if not self.field_amplitude:
            return ""
        for key, value in self._dump_items(
            self._convert_keyword_opal,
            elements_opal[etype],
            unique=False,
            overrides=self._opal_alignment(),
        ):
            if key == "lag":
                value = -value * np.pi / 180
            if key in ("freq", "volt"):
                value = value / 1e6
            wholestring += f", {key} = {self._flag(value)}"
        if isinstance(self.simulation.field_definition, FieldMap):
            wholestring += f', fmapfn = "{self.generate_field_file_name(self.simulation.field_definition, code="opal")}"'
            if self.structure_type == "TravellingWave":
                mode = float(self.simulation.field_definition.mode_numerator) / float(
                    self.simulation.field_definition.mode_denominator
                )
                wholestring += f", mode = {mode}"
                field = self.simulation.field_definition
                if field.start_cell_z is not None:
                    sval += opal_tw_window(field, field.frequency)[0]
        wholestring += f", ELEMEDGE = {sval};\n"
        return wholestring

    def travelling_wave_voltage_factor(self) -> float:
        """
        Factor turning a travelling-wave field amplitude into a voltage.

        LAURA holds a travelling-wave cavity's ``field_amplitude`` as a
        gradient-like number rather than as the voltage a standing-wave cavity's
        amplitude is.

        Returns
        -------
        float
            The effective length [m] to multiply the amplitude by.
        """
        return abs((self.get_cells() + 3.8) * self.cavity.cell_length / np.sqrt(2))

    def get_cells(self) -> int:
        """
        Get the number of cavity cells.

        Returns
        -------
        int or None
            The number of cavity cells, or None if not defined.
        """
        if (
            self.cavity.n_cells == 0 or self.cavity.n_cells is None
        ) and self.cavity.cell_length > 0:
            cells = round(
                (self.physical.length - self.cavity.cell_length)
                / self.cavity.cell_length
            )
            cells = int(cells - (cells % 3))
        elif self.cavity.n_cells:
            if self.cavity.cell_length == self.physical.length:
                cells = 1
            else:
                cells = int(self.cavity.n_cells - (self.cavity.n_cells % 3))
        else:
            cells = 0
        return cells

    def to_gpt(self, Brho: float = 0.0, *args, **kwargs) -> str:
        """
        Write a string representation of the cavity for GPT

        #TODO note that not all possible ways of writing a cavity in GPT are currently supported.

        Parameters
        ----------
        Brho: float
            Magnetic rigidity; not used

        Returns
        -------
        str
            String representation of the cavity for GPT.
        """
        self.start_write()
        field_ref_pos = self.get_field_reference_position()
        ccs_label, value_text = self.ccs.ccs_text(
            field_ref_pos, list(self.physical.rotation.model_dump().values())
        )
        relpos, _ = self.ccs.relative_position(
            field_ref_pos, list(self.physical.global_rotation.model_dump().values())
        )
        field = self.simulation.field_definition
        # a real travelling wave (two standing waves) needs a map that marks its cells
        travelling = (
            self.structure_type == "TravellingWave"
            and self.tw_focusing
            and getattr(field, "field_type", None) == "1DElectroDynamic"
            and getattr(field, "cavity_type", None) == "TravellingWave"
            and getattr(field, "start_cell_z", None) is not None
        )
        field_file_name = self.generate_field_file_name(
            field,
            code="gpt",
            **({"tw_cells": self.get_cells()} if travelling else {}),
        )
        self.generate_field_file_name(self.simulation.wakefield_definition, code="gpt")
        """
        map1D_TM("wcs","z",linacposition,"mockup2m.gdf","Z","Ez",ffacl,phil,w);
        wakefield("wcs","z",  6.78904 + 4.06667 / 2, 4.06667, 50, "Sz5um10mm.gdf", "z","","","Wz", "FieldFactorWz", 10 * 122 / 4.06667) ;
        """
        subname = str(relpos[2]).replace(".", "")
        output = ""
        if field_file_name is not None:
            output = (
                f"f{subname} = {self.cavity.frequency!s};\n"
                f"w{subname} = 2*pi*f{subname};\n"
                f"phi{subname} = {(self.cavity.crest + 90 - self.phase + 0) % 360.0!s}/deg;\n"
            )
            if self.structure_type == "TravellingWave" and not travelling:
                output += f"ffac{subname} = {self._gpt_tw_ffac()!s};\n"
            else:
                output += f"ffac{subname} = {self.field_amplitude!s};\n"

            output += f'map1D_TM("{self.ccs.name}", {ccs_label}, {value_text}, "{field_file_name!s}", "z", "Ez", ffac{subname}, phi{subname}, w{subname});\n'
            if travelling:
                # Ez cos(wt + phi) - Ez_im sin(wt + phi): a forward wave in the body
                output += f'map1D_TM("{self.ccs.name}", {ccs_label}, {value_text}, "{field_file_name!s}", "z", "Ez_im", ffac{subname}, phi{subname} + pi/2, w{subname});\n'
        else:
            output = ""
        return output

    def warpx_field_terms(self, zstart: float) -> list:
        """
        The cavity's on-axis map as an analytic RF field for WarpX (see
        :mod:`~laura.translator.utils.fields.onaxis`), as :meth:`to_gpt` builds it.
        The phase is ``crest - phase``, the crest to be found by
        :func:`~laura.translator.utils.fields.onaxis.autophase`.

        Parameters
        ----------
        zstart : float
            Lattice z of WarpX's z = 0

        Returns
        -------
        list[FieldTerm]
            The terms, or none for a map that is not ``1DElectroDynamic``
        """
        from laura.translator.utils.fields.gdf import gpt_tw_field
        from laura.translator.utils.fields.onaxis import FieldTerm, Profile

        self.update_field_definition()  # loads the map if it is still a file name
        field = self.simulation.field_definition
        if getattr(field, "field_type", None) != "1DElectroDynamic":
            return []
        travelling = (
            self.structure_type == "TravellingWave"
            and self.tw_focusing
            and getattr(field, "cavity_type", None) == "TravellingWave"
            and getattr(field, "start_cell_z", None) is not None
        )
        if travelling:
            z, real, imag = gpt_tw_field(field, self.get_cells())
            parts, amplitude = [(real, 0.0), (imag, np.pi / 2)], self.field_amplitude
        elif self.structure_type == "TravellingWave":
            z, ez = gpt_tw_mockup(field)
            parts, amplitude = [(ez, 0.0)], self._gpt_tw_ffac()
        else:
            z, ez = field.z.value.val, field.Ez.value.val
            parts, amplitude = [(ez, 0.0)], self.field_amplitude
        ref = self.get_field_reference_position()
        return [
            FieldTerm(Profile.fit(z, f), float(amplitude), "E", z=float(ref[2] + self.dz) - zstart,
                      x=float(ref[0] + self.dx), y=float(ref[1] + self.dy),
                      frequency=float(self.cavity.frequency),
                      phase=offset, off_crest=-np.radians(float(self.phase)), group=self.name)
            for f, offset in parts
        ]

    def _gpt_tw_ffac(self) -> float:
        """
        Field factor for GPT's standing-wave mock-up of a travelling-wave structure
        (see :func:`~laura.translator.utils.fields.gdf.gpt_tw_mockup`), set so that
        its on-crest gain matches
        :func:`~laura.translator.utils.functions.cavity_energy_gain`.

        Returns
        -------
        float
            The field factor [V/m]
        """
        field = self.simulation.field_definition
        if (
            getattr(field, "field_type", None) != "1DElectroDynamic"
            or field.start_cell_z is None
        ):
            # the old factor, tuned on CLARA's maps
            return 1.007 * (9.0 / (2.0 * np.pi)) * self.field_amplitude
        mockup = transit_time_integral(*gpt_tw_mockup(field), self.cavity.frequency)
        return cavity_energy_gain(self, phase=0) * 1e6 / mockup
