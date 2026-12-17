"""Genesis 4: export JFEL's undulator line as a Genesis 4 lattice.

The FEL section: undulators with quadrupoles between them. Genesis also needs
a main input file (beam, field, run); this writes the lattice it reads.
"""

from pathlib import Path

from laura_lattices import JFEL

from laura import LAURA
from laura.translator.converters.section import SectionLatticeTranslator

output = Path("output") / "genesis"
output.mkdir(parents=True, exist_ok=True)

machine = LAURA(lattice=JFEL)
fel = machine.sections["FEL"]
translator = SectionLatticeTranslator.from_section(fel)

# split_element splits the lattice in two (a two-stage FEL); chicanes adds
# chicanes by their R56
text = translator.to_genesis()
(output / "FEL.lat").write_text(text)
print(f"wrote {output / 'FEL.lat'}; it begins:")
print("\n".join(text.splitlines()[:4]))
