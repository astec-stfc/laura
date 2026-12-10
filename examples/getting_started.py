"""Getting started with LAURA: load a machine, look around it, change it,
cut a piece out of it, and save it.

Uses JFEL, a public example machine from laura-lattices:

    pip install "laura-lattices @ git+https://github.com/astec-stfc/laura-lattices@v0.1.4"
"""

from pathlib import Path

from laura_lattices import JFEL

from laura import LAURA
from laura.exporters.yaml_exporter import export_machine

# --- load ------------------------------------------------------------------
# a machine is its elements, the sections they are grouped into, and the
# layouts (beam paths) that string sections together
machine = LAURA(lattice=JFEL)
print(f"{len(machine.elements)} elements in {len(machine.sections)} sections")
print(f"layouts: {list(machine.lattices)}; the default is {machine.default_path}")
layout = machine.lattices[machine.default_path]
print(f"{layout.name} runs through {', '.join(layout.sections)}")

# --- look at an element ----------------------------------------------------
quad = machine.get_element("JFEL-S02-MAG-QUAD-01")
print(f"\n{quad.name}: a {quad.hardware_type} in section {quad.machine_area}")
print(f"  length {quad.physical.length:.4f} m, centre at z = {quad.physical.middle.z:.4f} m")
print(f"  k1l = {quad.magnetic.k1l} 1/m")

# --- find elements ---------------------------------------------------------
# by type, along the default path, between two elements (both included)
quads = machine.get_quadrupoles("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01")
print(f"\nquadrupoles in S02: {quads}")
everything = machine.elements_between("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01")
print(f"{len(everything)} elements from S02 to the end of L02")

# positions along the beam path: the arc length of each element's entrance
s = layout.arc_lengths()
print(f"the L02 cavity starts at s = {s['JFEL-L02-LIN-CAV-01']:.3f} m")

# --- change it -------------------------------------------------------------
quad.magnetic.k1l = 1.5  # every export from now on uses the new strength

# --- cut out a piece -------------------------------------------------------
# one section from S02 to the end of L02, by element name or by s [m];
# its elements are copies, so changing them leaves the machine alone
piece = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
print(f"\n{piece.name}: {len(piece.order)} elements, from {piece.order[0]} to {piece.order[-1]}")
# this is what goes to a simulation code: see the translator examples

# --- save it ---------------------------------------------------------------
# one YAML file per element, plus _sections.yaml and _layouts.yaml
output = Path("output") / "jfel_yaml"
export_machine(path=str(output), machine=machine, overwrite=True)
print(f"\nsaved to {output}/")
reloaded = LAURA(
    element_list=str(output),
    section=str(output / "_sections.yaml"),
    layout=str(output / "_layouts.yaml"),
)
print(f"reloaded: {len(reloaded.elements)} elements; "
      f"k1l of {quad.name} is {reloaded.get_element(quad.name).magnetic.k1l}")
