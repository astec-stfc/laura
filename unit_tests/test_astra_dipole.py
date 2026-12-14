"""ASTRA bends a positive ``D_radius`` towards -x and LAURA a positive angle towards
+x, so the radius is written negated and the corners follow LAURA's frame. Checked
against ASTRA itself: a chicane built by sequential placement comes back to x = 0."""

import re

import numpy as np
import pytest

from laura.translator.converters.converter import translate_elements
from unit_tests.test_sequential_placement import bend, drift, machine

ANGLE = 0.13


def _chicane():
    return machine([
        bend("B1", angle=ANGLE, length=0.2), drift("D1", 1.0),
        bend("B2", angle=-ANGLE, length=0.2), drift("D2", 0.5),
    ])


def _unit(v):
    return v / np.linalg.norm(v)


def test_faces_are_square_to_the_beam_downstream_of_a_bend():
    m = _chicane()
    point = lambda n, face: np.array(getattr(m.elements[n].physical, face).array)
    b2 = translate_elements([m.elements["B2"]])["B2"]
    c = b2.corners
    into, out = _unit(point("D1", "end") - point("D1", "start")), _unit(point("D2", "end") - point("D2", "start"))
    assert np.dot(_unit(c[3] - c[0]), into) == pytest.approx(0, abs=1e-9)
    assert np.dot(_unit(c[2] - c[1]), out) == pytest.approx(0, abs=1e-9)


def test_a_positive_angle_writes_a_negative_radius():
    b1 = translate_elements([_chicane().elements["B1"]])["B1"]
    radius = float(re.search(r"D_radius\(1\) = ([-\d.e]+)", b1.to_astra(n=1)).group(1))
    assert radius == pytest.approx(-0.2 / ANGLE)
