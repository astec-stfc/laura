"""
The reference momentum every exporter takes the same way: a signed rigidity ``Brho`` [T m], a ``momentum`` [eV/c]
or a total ``energy`` [eV], for a ``particle`` (electron if unnamed).
"""

from math import sqrt
from typing import NamedTuple, Optional

from ...models.constants import elementary_charge, speed_of_light


class Reference(NamedTuple):
    brho: float
    """Rigidity ``p / q`` [T m], negative for a negative particle."""
    momentum: float
    """Momentum ``p c`` [eV], positive."""
    energy: float
    """Total energy [eV]."""
    mass: float
    """Rest energy [eV]."""
    charge: float
    """Charge [e], signed."""


def reference_momentum(
    *,
    Brho: Optional[float] = None,
    momentum: Optional[float] = None,
    energy: Optional[float] = None,
    particle: Optional[str] = None,
    fallback_energy: Optional[float] = None,
) -> Optional[Reference]:
    """
    The reference from at most one of ``Brho``, ``momentum`` and ``energy`` (zero counts as not given), else from
    ``fallback_energy`` (total [eV], e.g. a section's ``reference_energy``); None if there is nothing to go on.

    A given ``Brho`` keeps its sign; the others take the sign of the particle's charge.

    Raises
    ------
    ValueError
        If more than one is given, or ``energy`` is below the rest energy (as an old pc-in-MeV value would be).
    """
    given = sorted(k for k, v in (("Brho", Brho), ("momentum", momentum), ("energy", energy)) if v)
    if len(given) > 1:
        raise ValueError(f"Give at most one of Brho, momentum and energy; got {', '.join(given)}")
    from beamphysics.species import charge_of, mass_of

    name = particle or "electron"
    mass, charge = mass_of(name), charge_of(name) / elementary_charge
    if Brho:
        p = abs(Brho) * speed_of_light * abs(charge)
    elif momentum:
        if momentum < 0:
            raise ValueError(f"momentum is p c in eV and must be positive; got {momentum!r}")
        p = momentum
    else:
        energy = energy or fallback_energy
        if not energy:
            return None
        if energy < mass:
            raise ValueError(
                f"energy is the total energy in eV, so it cannot be below the {name} rest energy "
                f"({mass:.6g} eV); got {energy!r}"
            )
        p = sqrt(energy**2 - mass**2)
    return Reference(
        brho=Brho or p / (speed_of_light * charge),
        momentum=p,
        energy=energy or sqrt(p**2 + mass**2),  # a given energy stays exact
        mass=mass,
        charge=charge,
    )
