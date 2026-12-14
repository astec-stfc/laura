from laura.models.simulation import DiagnosticSimulationElement
from laura.models.diagnostic import WireScannerDiagnostic

from .base import BaseElementTranslator


class DiagnosticTranslator(BaseElementTranslator):
    """
    Translator class for converting a :class:`~laura.models.element.Diagnostic` element instance into a string or
    object that can be understood by various simulation codes.
    """

    simulation: DiagnosticSimulationElement
    """Diagnostic simulation element"""

    directory: str = ""
    """Directory to which files will be written."""

    def to_bmad(self) -> str:
        """
        Generate a Bmad lattice element string.

        Returns
        -------
        str
            String representation of the element for Bmad
        """
        self.start_write()
        etype = self._convert_type_bmad(self.hardware_type)
        return self._format_bmad(
            etype, self._bmad_sr_wake(self._bmad_parameters(etype))
        )

    def to_elegant(self) -> str:
        """
        Generates a string representation of the object's properties in the Elegant format.

        Returns
        -------
        str
            A formatted string representing the object's properties in Elegant format.
        """
        self.start_write()
        if (
            self._convert_type_elegant(self.hardware_type) == "watch"
            and not self.simulation.output_filename
        ):
            self.simulation.output_filename = f'"./{self.name}.SDDS"'
        return super().to_elegant()

    def to_csrtrack(self, n: int) -> str:
        """
        Writes the screen element string for CSRTrack.

        Parameters
        ----------
        n: int
            Screen index

        Returns
        -------
        str
            String representation of the element for CSRTrack
        """
        middle = self.physical.middle
        theta = self.physical.rotation.theta + self.physical.global_rotation.theta
        return (
            "quadrupole{\n"
            + self._csrtrack_position(middle, theta, f"screen{n}a")
            + "properties{strength=0.0, alpha=0, horizontal_offset=0,vertical_offset=0}\n"
            + self._csrtrack_position(
                middle.model_copy(update={"z": middle.z + 1e-6}), theta, f"screen{n}b"
            )
            + "}\n"
        )


class WireScannerTranslator(DiagnosticTranslator):
    """
    Translator class for converting a :class:`~laura.models.element.WireScanner`
    element instance into a string or object that can be understood by various
    simulation codes.

    Declares the ``diagnostic`` payload explicitly: the generic
    :class:`DiagnosticTranslator` has no such field, so under ``extra="ignore"``
    the wire geometry would be dropped during ``model_validate`` and never reach
    the output. BDSIM's ``wirescanner`` requires it.
    """

    diagnostic: WireScannerDiagnostic
    """Wire-scanner diagnostic element."""
