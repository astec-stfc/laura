.. _translator:

Translating to simulation codes
===============================

:mod:`LAURA` turns a machine, or any part of it, into input for a tracking code: a text file
for codes such as ELEGANT, MAD-X or ASTRA, or a Python object for codes such as Xsuite, Ocelot
or BDSIM. The same lattice goes to every code, so results can be compared directly.

* :doc:`Translator/Codes` -- every code, what to call, and a worked example for each.
* :doc:`Translator/Conventions` -- reference momentum, charge, cavities, solenoids and
  apertures: what each code needs from you.
* :doc:`Translator/Walkthrough` -- one stretch of JFEL in five codes, and how they compare.
* :doc:`Translator/Fields` -- field maps and wakefields.

.. toctree::
   :hidden:

   Translator/Codes
   Translator/Conventions
   Translator/Walkthrough

.. warning::

   Not every element type, nor every option of every code, is supported. An element a code
   cannot represent is either listed with a warning or written as a drift. If something you need
   is missing, please raise an issue `here <https://github.com/astec-stfc/laura/issues>`_.

Quick start
-----------

Load a machine, cut out the stretch you want, and export it:

.. code-block:: python

   import xtrack as xt
   from laura import LAURA
   from laura.translator.converters.section import SectionLatticeTranslator
   from laura_lattices import JFEL  # pip install "laura-lattices @ git+https://github.com/astec-stfc/laura-lattices@v0.1.4"

   machine = LAURA(lattice=JFEL)
   section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
   translator = SectionLatticeTranslator.from_section(section)

   line = translator.to_xsuite(
       beam_length=1000,
       particle_ref=xt.Particles(mass0=xt.ELECTRON_MASS_EV, q0=-1, p0c=35e6),
   )

Every code works the same way: one ``to_<code>()`` method on the translator. The full example,
and one for each other code, is in :doc:`Translator/Codes`.

.. _translator-levels:

Elements, sections, layouts and models
--------------------------------------

There is a translator for each level of the model:

.. list-table::
   :header-rows: 1
   :widths: 14 40 46

   * - Level
     - Translator
     - ``to_<code>()`` returns
   * - Section
     - ``SectionLatticeTranslator.from_section(section)``
     - one lattice: a ``Line``, a ``MagneticLattice``, a file's text...
   * - Layout
     - ``MachineLayoutTranslator.from_layout(layout)``
     - one lattice per section, in a dict keyed by section name
   * - Model
     - ``MachineModelTranslator.from_machine(machine)``
     - a dict keyed by layout, then section
   * - Element
     - ``translate_elements([element, ...])``
     - a dict of element translators, each with its own ``to_<code>()``

The section is where translation happens; layouts and models call it for each of their sections.
A few codes write a whole layout as one file instead (ELEGANT and Genesis with a ``LINE`` per
section, PALS and NARAD with branches); :doc:`Translator/Codes` lists which.

.. note::

   Each section of a layout is exported on its own, starting from the reference momentum you
   pass. For a code that needs one (``particle_ref`` for Xsuite, ``beam`` for BDSIM), every
   section after the first would start at the wrong momentum. To track through several
   sections, export them as one section (below).

.. _translator-part-of-a-machine:

Translating part of a machine
-----------------------------

``define_section`` cuts any stretch of a beam path into one section, ready for a single
lattice:

.. code-block:: python

   # by element name
   section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01")
   # or by arc length along the path [m]; an element the cut runs through is kept whole
   section = machine.define_section(10.0, 30.0, path="JFELFULL", name="cut")

The start and end may each be an element name or an s position, and ``path`` picks the beam
path (the default layout otherwise). The elements are copies, with the path's settings and
positions applied, so the machine itself is not changed.

``define_layout`` takes the same arguments but keeps the sections, trimmed at either end, for
``MachineLayoutTranslator.from_layout``. To export a whole layout as one line (a ring, for
instance), use ``MachineLayoutTranslator.from_layout(layout).as_section()``.

To list the elements in a stretch without cutting it out, use
``machine.elements_between(start, end)``.

.. _translator-automatic:

What the translator does for you
--------------------------------

* **Drifts** are inserted between elements, from their positions (OPAL places elements at
  absolute positions and fills the gaps itself).
* **Field maps and wakefields** are found through the machine's ``master_lattice`` and written to
  the translator's ``directory`` (default ``"."``) in each code's format; see
  :doc:`Translator/Fields`.
* **Functional parameters** (see :ref:`functional-parameters`) stay symbolic where the code has
  variables -- MAD-X, ELEGANT, Bmad, BDSIM and Xsuite -- so changing one there changes every
  element that uses it. Other codes get numbers.
* **Alignment errors** are converted to each code's convention; see
  :ref:`alignment-conventions`.
* **Unsupported elements** are reported with a warning, and written as drifts where that keeps
  the lattice's length.

.. _revolution-frequency:

Revolution frequency
--------------------

Sections, layouts and models have an optional ``revolution_frequency`` [Hz], for lattices that
are (part of) a ring. Xsuite passes it to AC dipoles. Set it at whichever level is convenient:
layouts and models hand their value down to any section that does not set its own.
