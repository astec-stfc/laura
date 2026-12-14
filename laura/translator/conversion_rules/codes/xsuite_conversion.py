try:
    from xtrack.beam_elements import Bend as Bend_xs
    from xtrack.beam_elements import Cavity as Cavity_xs
    from xtrack.beam_elements import CrabCavity as CrabCavity_xs
    from xtrack.beam_elements import DipoleEdge as DipoleEdge_xs
    from xtrack.beam_elements import Drift as Drift_xs
    from xtrack.beam_elements import Magnet as Magnet_xs
    from xtrack.beam_elements import Marker as Marker_xs
    from xtrack.beam_elements import Multipole as Multipole_xs
    from xtrack.beam_elements import NonLinearLens as NonLinearLens_xs
    from xtrack.beam_elements import Octupole as Octupole_xs
    from xtrack.beam_elements import Quadrupole as Quadrupole_xs
    from xtrack.beam_elements import RBend as RBend_xs
    from xtrack.beam_elements import SecondOrderTaylorMap as SecondOrderTaylorMap_xs
    from xtrack.beam_elements import Sextupole as Sextupole_xs
    from xtrack.beam_elements import Solenoid as Solenoid_xs
    from xtrack.beam_elements import UniformSolenoid as UniformSolenoid_xs
    from xtrack.monitors import ParticlesMonitor as ParticlesMonitor_xs
    import xtrack.monitors as _xs_monitors
    import xtrack.beam_elements as _xs_elements

    # a drift that holds a misalignment, for passive hardware (xtrack >= 0.114.1)
    Device_xs = getattr(_xs_elements, "Device", Drift_xs)
    BeamStatsMonitor_xs = getattr(_xs_monitors, "BeamStatsMonitor", None) or _xs_monitors.BeamPositionMonitor

    _XSUITE_AVAILABLE = True
except ImportError as _err:
    raise ImportError(
        'xsuite is not installed. Install with: pip install "laura-accelerator[xsuite]"'
    ) from _err

from laura.models.element import (
    CrabCavity,
    Dipole,
    Drift,
    Magnet,
    Marker,
    MatrixTransform,
    NonLinearLens,
    Octupole,
    Quadrupole,
    RFCavity,
    Sextupole,
    Solenoid,
)

xsuite_conversion_rules_reverse = {
    Bend_xs: Dipole,
    RBend_xs: Dipole,
    DipoleEdge_xs: Marker,
    Solenoid_xs: Solenoid,
    Quadrupole_xs: Quadrupole,
    Sextupole_xs: Sextupole,
    Octupole_xs: Octupole,
    Cavity_xs: RFCavity,
    Drift_xs: Drift,
    UniformSolenoid_xs: Solenoid,
    NonLinearLens_xs: NonLinearLens,
    Multipole_xs: Magnet,
    Magnet_xs: Magnet,
    Marker_xs: Marker,
    SecondOrderTaylorMap_xs: MatrixTransform,
    CrabCavity_xs: CrabCavity,
}

xsuite_conversion_rules = {
    "Dipole": Bend_xs,
    "Solenoid": UniformSolenoid_xs,
    "Quadrupole": Quadrupole_xs,
    "Sextupole": Sextupole_xs,
    "Octupole": Octupole_xs,
    "Decapole": Multipole_xs,
    "Beam_Position_Monitor": BeamStatsMonitor_xs,
    "Beam_Arrival_Monitor": Device_xs,
    "Bunch_Length_Monitor": Device_xs,
    "Screen": ParticlesMonitor_xs,
    "Marker": Marker_xs,
    "Diagnostic": Marker_xs,
    "WireScanner": Marker_xs,
    "Rcollimator": Device_xs,
    "Collimator": Device_xs,
    "Monitor": Marker_xs,
    "Wall_Current_Monitor": Device_xs,
    "Integrated_Current_Transformer": Device_xs,
    "Faraday_Cup_Monitor": Device_xs,
    "RFCavity": Cavity_xs,
    "RFDeflectingCavity": CrabCavity_xs,
    "Aperture": Drift_xs,
    "Target": Device_xs,
    "Crystal": Device_xs,
    "Shutter": Device_xs,
    "Valve": Device_xs,
    "Bellows": Device_xs,
    "Cleaner": Device_xs,
    "Drift": Drift_xs,
    "NonLinearLens": NonLinearLens_xs,
    "Combined_Corrector": Magnet_xs,
    "Horizontal_Corrector": Magnet_xs,
    "Vertical_Corrector": Magnet_xs,
    "Scatter": Marker_xs,
    "APContour": Marker_xs,
    "Center": Marker_xs,
    "FEL_Modulator": Drift_xs,
    "Wiggler": Drift_xs,
    "Charge": Marker_xs,
    "Wakefield": Marker_xs,
    "Watch_Point": ParticlesMonitor_xs,
    "Laser": Drift_xs,
    "TwissMatch": Drift_xs,
    "MatrixTransform": SecondOrderTaylorMap_xs,
    "CrabCavity": CrabCavity_xs,
}
