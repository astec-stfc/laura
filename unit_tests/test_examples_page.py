"""The code on the docs' "Building a machine from scratch" page
(``docs/source/Examples.rst``) runs, block after block, as a reader would run
it. The page's YAML element file is written first, so the block that loads it
has something to read."""

import re
import warnings
from pathlib import Path

PAGE = Path(__file__).parents[1] / "docs" / "source" / "Examples.rst"


def _blocks(language):
    """The page's ``code-block:: language`` bodies, dedented, in order."""
    found = re.findall(rf"\.\. code-block:: {language}\n\n((?:(?:  ).*\n|\n)+)", PAGE.read_text())
    blocks = []
    for body in found:
        lines = body.rstrip("\n").splitlines()
        indent = min(len(line) - len(line.lstrip()) for line in lines if line.strip())
        blocks.append("\n".join(line[indent:] for line in lines))
    return blocks


def test_the_page_runs(tmp_path, monkeypatch):
    monkeypatch.chdir(tmp_path)
    (tmp_path / "INJ-MAG-DIP-01.yaml").write_text(_blocks("yaml")[0])
    namespace = {}
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        for number, block in enumerate(_blocks("python"), 1):
            exec(compile(block, f"Examples.rst block {number}", "exec"), namespace)
