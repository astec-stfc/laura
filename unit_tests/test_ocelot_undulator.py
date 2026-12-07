"""A planar undulator in Ocelot: tracked by Runge-Kutta about the reference particle."""

import warnings

import numpy as np
import pytest

from laura.models.element import Wiggler
from unit_tests.test_misalignment_export import section


def test_the_reference_leaves_an_undulator_on_axis():
    """26.x's ``RungeKuttaOcelotTM`` takes the reference's own wiggle out, as every
    other map leaves the beam; ``RungeKuttaTM`` left it in everyone's coordinates."""
    pytest.importorskip("ocelot")
    from ocelot.cpbd.beam import ParticleArray
    from ocelot.cpbd.navi import Navigator
    from ocelot.cpbd.track import track
    from ocelot.cpbd.transformations import runge_kutta

    if not hasattr(runge_kutta, "RungeKuttaOcelotTM"):
        pytest.skip("Ocelot before 26 has only RungeKuttaTM")
    wiggler = Wiggler(name="W1", machine_area="S", physical={"middle": {"z": 0.75}, "length": 1.5})
    wiggler.magnetic.length = 1.5
    wiggler.magnetic.peak_magnetic_field = 0.7
    wiggler.magnetic.period = 0.03
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        lattice = section(wiggler).to_ocelot()
        assert lattice.method[next(k for k in lattice.method if getattr(k, "__name__", "") == "Undulator")] is (
            runge_kutta.RungeKuttaOcelotTM
        )
        particles = ParticleArray(2)
        particles.rparticles[:] = np.array([[0.0] * 6, [1e-4, 0, 0, 0, 0, 0]]).T
        particles.E = 0.25
        track(lattice, particles, Navigator(lattice), print_progress=False)
    reference, offset = particles.rparticles.T
    np.testing.assert_array_equal(reference, 0.0)
    assert offset[0] == pytest.approx(1e-4, rel=1e-3)
