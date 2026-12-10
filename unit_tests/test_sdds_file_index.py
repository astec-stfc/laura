"""SDDSFile when the SDDS index it asks for is already taken."""

import numpy as np
import pytest

pytest.importorskip("sdds")

from laura.translator.utils.sdds_file import SDDS_Types, SDDSFile  # noqa: E402


def test_a_busy_index_falls_back_to_a_free_one(tmp_path):
    """The sdds package refuses a second object on one index ("Index 1 is already in
    use"); the fallback used to ask for the same slot again, so the file was left
    with no SDDS object and every read failed."""
    path = str(tmp_path / "x.sdds")
    written = SDDSFile(index=1)
    written.add_columns(["x"], [np.array([1.5, 2.5])], [SDDS_Types.SDDS_DOUBLE], ["m"], [""])
    written.write_file(path)  # `written` keeps index 1 busy

    read = SDDSFile(index=1)
    read.read_file(path, page=0)
    assert list(read.columns()["x"].data) == [1.5, 2.5]


def test_type_codes_match_the_sdds_module():
    """The codes go straight to the sdds module; the old pre-64-bit numbering wrote
    SDDS_STRING (8) as a SHORT and SDDS_LONG (4) as a LONG64."""
    import sdds

    reference = sdds.SDDS(0)
    for member in SDDS_Types:
        if member.name not in ("SDDS_BINARY", "SDDS_ASCII"):
            assert member == getattr(reference, member.name), member.name


def test_a_string_parameter_round_trips(tmp_path):
    path = str(tmp_path / "s.sdds")
    written = SDDSFile(index=2)
    written.add_parameter("name", "Q1", type=SDDS_Types.SDDS_STRING)
    written.add_columns(["x"], [np.array([1.0])], [SDDS_Types.SDDS_DOUBLE], ["m"], [""])
    written.write_file(path)

    read = SDDSFile(index=3)
    read.read_file(path, page=0)
    assert np.ravel(read.data["name"]).tolist() == ["Q1"]
    assert "SDDS_STRING" in repr(read._parameters["name"])  # used to raise: 10 was not a known type
