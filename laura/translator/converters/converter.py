from typing import Dict, List

from laura.models.element import (
    ACDipole,
    Aperture,
    BeamBeam,
    CombinedCorrector,
    CrabCavity,
    Crystal,
    Decapole,
    Diagnostic,
    Dipole,
    Drift,
    ElectrostaticSeparator,
    Element,
    HorizontalCorrector,
    Laser,
    Magnet,
    Marker,
    MatrixTransform,
    NonLinearLens,
    Plasma,
    PlasmaLens,
    RFCavity,
    RFDeflectingCavity,
    RFMultipole,
    Screen,
    Solenoid,
    Target,
    TwissMatch,
    VerticalCorrector,
    Wakefield,
    Wiggler,
    Wire,
    WireScanner,
)
from laura.models.base_models import attach_functional_scope
from laura.translator.utils.fields import FieldMap

from .ac_dipole import ACDipoleTranslator
from .aperture import ApertureTranslator, CrystalTranslator, TargetTranslator
from .base import BaseElementTranslator
from .beam_beam import BeamBeamTranslator
from .cavity import RFCavityTranslator
from .diagnostic import DiagnosticTranslator, WireScannerTranslator
from .drift import DriftTranslator
from .electrostatic_separator import ElectrostaticSeparatorTranslator
from .laser import LaserTranslator
from .magnet import (
    CorrectorTranslator,
    DecapoleTranslator,
    DipoleTranslator,
    MagnetTranslator,
    NonLinearLensTranslator,
    SolenoidTranslator,
    WigglerTranslator,
)
from .matrix import MatrixTransformTranslator
from .plasma import PlasmaLensTranslator, PlasmaTranslator
from .rf_multipole import RFMultipoleTranslator
from .twiss import TwissMatchTranslator
from .wake import WakefieldTranslator
from .wire import WireTranslator


def translate_elements(
    elements: List[Element],
    master_lattice: str = None,
    directory: str = ".",
    verbose: bool = True,
    beam_outputs: bool = True,
) -> Dict[str, BaseElementTranslator]:
    """
    Function for translating a list of elements into their respective Translator classes.

    Parameters
    ----------
    elements: List[Element]
        List of :class:`~laura.models.element.Element` objects.
    master_lattice: str
        Directory containing lattice/data files including field/wakefield files.
    directory: str
        Directory to which files will be written.
    verbose: bool
        Print debug messages and warnings.
    beam_outputs: bool
        Dump the beam at screens, markers and wire scanners; see
        :func:`~laura.translator.utils.functions.writes_beam`. The last element, the
        end of the section, keeps its dump either way.

    Returns
    -------
    Dict[str, BaseElementTranslator]
        Dictionary of :class:`~laura.translator.converters.base.BaseElementTranslator` objects, keyed
        by their original name.
    """
    elem_dict = {}
    for elem in elements:
        if isinstance(elem, Magnet):
            if isinstance(elem, Solenoid):
                translator = SolenoidTranslator
            elif type(elem) in [
                CombinedCorrector,
                HorizontalCorrector,
                VerticalCorrector,
            ]:
                translator = CorrectorTranslator
            elif isinstance(elem, Decapole):
                translator = DecapoleTranslator
            elif isinstance(elem, Dipole):
                translator = DipoleTranslator
            elif isinstance(elem, Wiggler):
                translator = WigglerTranslator
            elif isinstance(elem, NonLinearLens):
                translator = NonLinearLensTranslator
            else:
                translator = MagnetTranslator
        elif type(elem) in [RFCavity, RFDeflectingCavity, CrabCavity]:
            translator = RFCavityTranslator
        elif isinstance(elem, Drift):
            translator = DriftTranslator
        elif isinstance(elem, WireScanner):
            translator = WireScannerTranslator
        elif (
            isinstance(elem, Diagnostic)
            or isinstance(elem, Marker)
            or isinstance(elem, Screen)
        ):
            translator = DiagnosticTranslator
        elif isinstance(elem, Aperture):
            translator = ApertureTranslator
        elif isinstance(elem, PlasmaLens):
            translator = PlasmaLensTranslator
        elif isinstance(elem, Target):
            translator = TargetTranslator
        elif isinstance(elem, Crystal):
            translator = CrystalTranslator
        elif isinstance(elem, Plasma):
            translator = PlasmaTranslator
        elif isinstance(elem, Laser):
            translator = LaserTranslator
        elif isinstance(elem, TwissMatch):
            translator = TwissMatchTranslator
        elif isinstance(elem, MatrixTransform):
            translator = MatrixTransformTranslator
        elif isinstance(elem, ElectrostaticSeparator):
            translator = ElectrostaticSeparatorTranslator
        elif isinstance(elem, ACDipole):
            translator = ACDipoleTranslator
        elif isinstance(elem, Wire):
            translator = WireTranslator
        elif isinstance(elem, BeamBeam):
            translator = BeamBeamTranslator
        elif isinstance(elem, RFMultipole):
            translator = RFMultipoleTranslator
        elif isinstance(elem, Wakefield):
            translator = WakefieldTranslator
        else:
            translator = BaseElementTranslator
        try:
            payload = elem.model_dump(by_alias=False)
            simulation = getattr(elem, "simulation", None)
            if simulation is not None:
                payload["simulation"] = simulation.model_dump(by_alias=False, exclude_unset=True)
                for key in ("field_definition", "wakefield_definition"):
                    field = getattr(simulation, key, None)
                    if isinstance(field, FieldMap):
                        payload["simulation"][key] = field.model_copy()
            elem_dict.update({elem.name: translator.model_validate(payload)})
        except Exception:
            raise Exception(
                f"Element {elem.name} failed validation: {elem.model_dump().keys()}"
            )
        elem_dict[elem.name].master_lattice = master_lattice
        elem_dict[elem.name].directory = directory
        elem_dict[elem.name].beam_outputs = beam_outputs
        attach_functional_scope(elem_dict[elem.name], elem.functional_scope)
    if elem_dict:
        elem_dict[elem.name].beam_outputs = True  # the section end always dumps
    return elem_dict
