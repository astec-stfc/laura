from pybdsim.Builder import (
    Aperture,
    BLM,
    Drift,
    ECol,
    HKicker,
    Kicker,
    Laser,
    Marker,
    Multipole,
    Octupole,
    Quadrupole,
    Decapole,
    RBend,
    RCol,
    RFCavity,
    SBend,
    Sextupole,
    Solenoid,
    Undulator,
    VKicker,
    WireScanner,
    Rmat,
    Element,
    CrystalCol,
)


class Target(Element):
    """gmad's ``target``, a block of material in the beam; pybdsim has no builder for it."""

    def __init__(self, name, l, material, **kwargs):
        Element.__init__(self, name, "target", l=l, material=material, **kwargs)


class RFX(Element):
    """gmad's ``rfx``: a transverse electric field, uniform in space and sinusoidal in
    time, deflecting in x (``tilt`` turns it); pybdsim has no builder for it."""

    def __init__(self, name, l, gradient, **kwargs):
        Element.__init__(self, name, "rfx", l=l, gradient=gradient, **kwargs)


bdsim_conversion_rules = {
    "Dipole": SBend,
    "Solenoid": Solenoid,
    "Quadrupole": Quadrupole,
    "Sextupole": Sextupole,
    "Octupole": Octupole,
    "Decapole": Decapole,
    "Beam_Position_Monitor": Marker,
    "Beam_Arrival_Monitor": Drift,
    "Bunch_Length_Monitor": Drift,
    "Screen": Marker,
    "WireScanner": WireScanner,
    "Camera": Marker,
    "ChargeDiagnostic": Marker,
    "Photon_Monitor": Marker,
    "Collimator": ECol,
    "Monitor": Marker,
    "Wall_Current_Monitor": Drift,
    "Integrated_Current_Transformer": Drift,
    "Faraday_Cup_Monitor": Drift,
    "RFDeflectingCavity": RFX,
    "CrabCavity": RFX,
    "RFCavity": RFCavity,
    "Aperture": RCol,
    "Shutter": Drift,
    "Valve": Drift,
    "Bellows": Drift,
    "Cleaner": Drift,
    "Drift": Drift,
    "Scatter": Marker,
    "APContour": Marker,
    "FEL_Modulator": Undulator,
    "Wiggler": Undulator,
    "Wakefield": Marker,
    "Watch_Point": Marker,
    "Combined_Corrector": Kicker,
    "Horizontal_Corrector": HKicker,
    "Vertical_Corrector": VKicker,
    "Marker": Marker,
    "Laser": Laser,
    "Plasma": Drift,
    "Target": Target,
    "Crystal": CrystalCol,
    "Diagnostic": Marker,
    "TwissMatch": Marker,
    "MatrixTransform": Rmat,
    "RFMultipole": Multipole,
}
