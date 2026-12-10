.. _translator-codes:

Codes
=====

One section per code: what to call, what it needs, what it returns, and what may surprise you.
Most examples export the same stretch of the public JFEL lattice (S02 to the end of L02: five
quadrupoles, four correctors and a 4 m cavity taking the beam from 35 to about 118 MeV/c) and,
where the code runs from Python, track a beam through it. Genesis uses JFEL's undulators,
CSRTrack its bunch compressor, and Wake-T and FBPIC the plasma stages of laura-lattices'
PLASMA collection. They are in ``examples/translators/`` of
:download:`laura-examples.zip <../laura-examples.zip>` (``pip`` does not install them), and are
run in the test suite, so they work with this version of :mod:`LAURA`. They need laura-lattices:

.. code-block:: bash

   pip install "laura-lattices @ git+https://github.com/astec-stfc/laura-lattices@v0.1.4"

Each starts the same way (see :ref:`translator` for cutting out other stretches):

.. code-block:: python

   from laura import LAURA
   from laura.translator.converters.section import SectionLatticeTranslator
   from laura_lattices import JFEL

   machine = LAURA(lattice=JFEL)
   section = machine.define_section("JFEL-S02-SIM-APER-01", "JFEL-S03-SIM-APER-01", name="S02_L02")
   translator = SectionLatticeTranslator.from_section(section)

Every exporter is a method of the section translator. Layouts and models fan out over their
sections and return a dict of results, keyed by section name (and layout name, for a model),
except where the table says otherwise. What each code needs for its reference momentum is
collected in :ref:`reference-momentum`.

.. list-table::
   :header-rows: 1
   :widths: 13 22 30 35

   * - Code
     - Section method
     - Returns
     - Layout and model
   * - :ref:`Xsuite <code-xsuite>`
     - ``to_xsuite``
     - ``xtrack.Line``
     - per section
   * - :ref:`BDSIM <code-bdsim>`
     - ``to_bdsim``
     - ``pybdsim.Builder.Machine``
     - per section
   * - :ref:`MAD-X <code-madx>`
     - ``to_madx``
     - MAD-X input text
     - per section
   * - :ref:`ELEGANT <code-elegant>`
     - ``to_elegant``
     - ``.lte`` text
     - one file, with a ``LINE`` per section and layout
   * - :ref:`Bmad <code-bmad>`
     - ``to_bmad``
     - Bmad lattice text
     - per section; ``to_bmad_multipass`` for one multipass file
   * - :ref:`Ocelot <code-ocelot>`
     - ``to_ocelot``
     - ``MagneticLattice``
     - per section
   * - :ref:`Cheetah <code-cheetah>`
     - ``to_cheetah``
     - ``cheetah.Segment``
     - per section
   * - :ref:`ASTRA <code-astra>`
     - ``to_astra``
     - ASTRA input text
     - per section
   * - :ref:`GPT <code-gpt>`
     - ``to_gpt``
     - GPT input text
     - section only
   * - :ref:`OPAL <code-opal>`
     - ``to_opal``
     - OPAL input text
     - section only
   * - :ref:`CSRTrack <code-csrtrack>`
     - ``to_csrtrack``
     - CSRTrack input text
     - section only
   * - :ref:`Genesis 4 <code-genesis>`
     - ``to_genesis``
     - lattice text
     - one file
   * - :ref:`RF-Track <rftrack-translator>`
     - ``to_rftrack``, ``to_rftrack_volume``
     - ``Lattice``, ``Volume``
     - per section (``Lattice`` only)
   * - :ref:`ImpactX <code-impactx>`
     - ``to_impactx``
     - list of element dicts
     - per section
   * - :ref:`Wake-T <code-waket>`
     - ``to_wake_t``
     - ``Beamline``
     - section only
   * - :ref:`FBPIC <code-fbpic>`
     - ``to_fbpic``
     - list of FBPIC objects
     - section only
   * - :ref:`PALS <code-pals>`
     - ``to_pals``
     - ``*.pals.yaml`` text
     - one file; ``to_pals_multipass`` too
   * - :ref:`NARAD <code-narad>`
     - ``to_narad``
     - ``*.narad.yaml`` text
     - one file (layout only)
   * - :ref:`Slipstream <code-slipstream>`
     - ``to_slipstream``
     - list of ``SlipstreamElement``
     - section only

.. _support-matrix:

What each element becomes
-------------------------

For every element type that can sit in a lattice, what each code is given: the code's own
element (or class), *drift* where it is written as a drift (it keeps its length but does
nothing), -- where the code reports it as unsupported, and ✓ for codes whose translator builds
each element itself. NARAD and FBPIC are not listed: NARAD writes every element, and FBPIC only
plasma stages.

This says which element something becomes, not which of its settings carry over: a dipole
written to a code without edge angles still loses them. The tables are generated from
:mod:`LAURA`'s conversion rules (``tools/support_matrix.py``) and checked against real exports
in the test suite.

.. include:: support_matrix.rst

.. _code-xsuite:

Xsuite
------

``to_xsuite(beam_length, env=None, particle_ref=None, save=False, turns=1)`` returns an
``xtrack.Line``. ``beam_length`` is the number of particles you will track (for monitors).
Pass ``particle_ref`` whenever the line has cavities: it gives them their edge focusing and
keeps the beam on phase as the reference momentum rises. ``save`` writes the line to
``{directory}/{name}.xsuite.json``.

.. literalinclude:: ../../../examples/translators/xsuite_example.py
   :language: python

* Structure wakefields are not written (a warning says so); SIMBA adds them itself.
* Each cavity with ``particle_ref`` becomes six elements: ``NAME_entrance``, ``NAME_p0c``,
  ``NAME``, ``NAME_p0c_exit``, ``NAME_zeta`` and ``NAME_exit``.
* Functional parameters stay symbolic, as variables of the ``xtrack.Environment``.

.. _code-bdsim:

BDSIM
-----

``to_bdsim(save=False, beam=None, charge_sign=1, integrator_set="bdsimmatrix", Brho=0.0,
rf_slices_per_wavelength=10)`` returns a ``pybdsim`` ``Machine``; ``save`` writes
``{directory}/{name}.gmad`` and its component files. Give it a ``beam`` (BDSIM needs one to
run), ``charge_sign=-1`` for electrons, and ``Brho`` if there are solenoids.

.. literalinclude:: ../../../examples/translators/bdsim_example.py
   :language: python

* Every marker, screen and BPM gets a sampler, so a diagnostic exported as a drift has none.
* Each RF cavity is written as synchronous slices ``NAME_1`` to ``NAME_n``, at least 2.5 mm
  long. BDSIM's cavity field is uniform along the element and phased to its centre, so a long
  cavity written whole gives the beam almost nothing. Tracking through the slices is slower
  (about ten times at the default).
* At the layout level there is no ``beam`` argument; add one to each section's ``Machine``.

.. _code-madx:
.. _madx-translator:

MAD-X
-----

``to_madx(beam=None, refer="entry", Brho=0.0)`` returns MAD-X input: a ``SEQUENCE``, with
elements at their entrance (``refer="centre"`` for ``MAKETHIN`` and ``TRACK``). With ``beam``
(keys as MAD-X's ``BEAM``) it also writes ``BEAM`` and ``USE``; without it, MAD-X stops with
*"USE - sequence without beam"* until you add them.

.. literalinclude:: ../../../examples/translators/madx_example.py
   :language: python

* A travelling-wave cavity is an ``RFCAVITY`` with its travelling-wave voltage, as MAD-X's
  ``TWCAVITY`` does not accelerate. An elliptical or circular aperture is an ``ECOLLIMATOR``.
* Functional parameters are MAD-X variables, and elements refer to them with ``:=``, so
  changing ``madx.globals["name"]`` changes every element that uses it.
* At the layout level, ``beam`` is keyed by section name.

.. _code-elegant:

ELEGANT
-------

``to_elegant(charge=None, Brho=0.0)`` returns the ``.lte`` text, with a ``LINE`` named after the
section. The reference momentum is ``p_central`` in your ``.ele`` command file, not in the
lattice. At the layout and model levels ``to_elegant`` returns one file, with a ``LINE`` per
section and per layout.

.. literalinclude:: ../../../examples/translators/elegant_example.py
   :language: python

* Field maps and wake files are written to ``directory``.
* Functional parameters are written as RPN variables.

.. _code-bmad:

Bmad
----

``to_bmad(particle=None, space_charge_n_bin=None, initial_twiss=None)`` returns a standalone
Bmad lattice: parameters, element definitions, a ``line`` and ``use``. The starting energy is
the section's ``reference_energy``, so set it on a section cut out of a machine.

.. literalinclude:: ../../../examples/translators/bmad_example.py
   :language: python

* Overlapping elements are written with ``superimpose`` over a drift-filled backbone.
* Field profiles and wakes go in sidecar files, called from the lattice.
* A multipass layout (an ERL, say) exports with ``MachineLayoutTranslator.to_bmad_multipass``.

.. _code-ocelot:

Ocelot
------

``to_ocelot(save=False, Brho=0.0)`` returns a ``MagneticLattice``. The energy belongs to the
beam you track; ``Brho`` only normalises solenoids.

.. literalinclude:: ../../../examples/translators/ocelot_example.py
   :language: python

* A ``CombinedCorrector`` becomes an ``Hcor`` and a ``Vcor``, each half the length.
* Every cavity is an Ocelot ``Cavity``, which focuses as a standing wave, even for a
  travelling-wave structure (Ocelot's ``TWCavity`` is unfinished). At low energy this changes the
  optics through the cavity; see :doc:`Walkthrough`.

.. _code-cheetah:

Cheetah
-------

``to_cheetah(save=False, Brho=0.0)`` returns a ``cheetah.Segment``. As with Ocelot, the energy
belongs to the beam.

.. literalinclude:: ../../../examples/translators/cheetah_example.py
   :language: python

* The elements are double precision, so build the beam with ``dtype=torch.float64``, and make
  every tensor you pass it ``float64`` too; Cheetah refuses to mix the two.

.. _code-astra:

ASTRA
-----

``to_astra()`` returns the ASTRA input file. The run settings (``&NEWRUN``, ``&CHARGE`` and so
on) come from the translator's ``astra_headers``. ASTRA tracks through field maps, which are
written to ``directory`` in ASTRA's format.

.. literalinclude:: ../../../examples/translators/astra_example.py
   :language: python

* ASTRA names its output files by z, so a section with many closely spaced screens may need
  splitting.

.. _code-gpt:

GPT
---

``to_gpt(startz, endz, Brho=0.0, dtmin=None, charge_sign=-1, aperture_dtmax=False)`` returns
the GPT input file; the header comes from ``gpt_headers``. ``Brho`` is the rigidity at the start,
raised after each cavity by an estimate of its gain. Field maps are written to ``directory`` as
GDF. GPT translation is less thoroughly tested than the others.

.. literalinclude:: ../../../examples/translators/gpt_example.py
   :language: python

.. _code-opal:

OPAL
----

``to_opal(Brho=None, momentum=None, energy=None, particle=None, breakstr="")`` returns the OPAL
input file; the reference momentum (see :ref:`reference-momentum`) turns ``k1`` into OPAL's
gradients. OPAL's file holds its run settings as well as the lattice, so set
``opal_headers`` first, with all six of ``option``, ``distribution``, ``fieldsolver``, ``beam``,
``track`` and ``run`` (a ``KeyError`` names any missing). Unlike the other text codes, elements are
placed at their absolute positions and OPAL fills the gaps itself. A solenoid needs a field map.
OPAL translation is less thoroughly tested than the others.

.. literalinclude:: ../../../examples/translators/opal_example.py
   :language: python

.. _code-csrtrack:

CSRTrack
--------

``to_csrtrack()`` returns the CSRTrack input file, for short sections such as a bunch
compressor. Set ``csrtrack_headers`` first: ``particles``, ``track_step``, ``tracker`` and
``monitor``, and ``forces`` to include CSR.

.. literalinclude:: ../../../examples/translators/csrtrack_example.py
   :language: python

.. _code-genesis:

Genesis 4
---------

``to_genesis(split_element=None, chicanes=None)`` returns a Genesis 4 lattice. ``split_element``
splits it into two (for a two-stage FEL); ``chicanes`` describes chicanes by their ``r56``.

.. literalinclude:: ../../../examples/translators/genesis_example.py
   :language: python

.. _rftrack-translator:

RF-Track
--------

``to_rftrack(save=False, sc_nsteps=0)`` returns a ``Lattice``, tracked with a
``Bunch6d``. ``to_rftrack_volume(save=False)`` returns a ``Volume``, tracked with a
``Bunch6dT``, which RF-Track recommends near the cathode and wherever space charge dominates:
every element sits at its own position, so overlapping fields (a solenoid around a gun) add up.
Dipoles take RF-Track's momentum over charge from the reference momentum (see
:ref:`reference-momentum`); with none given it is left to ``autophase()``, which follows the beam
through each cavity, so neither falls back on ``reference_energy``. ``P_Q`` [MV/c] still works but
is deprecated. RF-Track is under a CERN licence: install it yourself with ``pip install rf_track``.

.. literalinclude:: ../../../examples/translators/rftrack_example.py
   :language: python

* A cavity with a field map is tracked through the map, as in ASTRA, so its length is the map's
  (L02's is 4.099 m against the element's 4.067 m) and its energy gain follows the real field
  rather than the voltage the other codes use.
* ``autophase()`` phases each cavity to the reference particle; :mod:`LAURA`'s phase is then
  applied off crest.
* ``save=True`` writes ``{directory}/{name}.rftrack.py``, a script that rebuilds the lattice with only
  ``RF_Track`` and ``numpy``.
* Correctors are created at zero strength, to be set at run time.
* A cavity with no field becomes a ``Drift``: RF-Track loses every particle in a zero-field RF
  element.
* ``sc_nsteps`` applies space-charge kicks per element in a ``Lattice``; a ``Volume`` uses the
  ``sc_dt_mm`` tracking option instead.

.. _code-impactx:

ImpactX
-------

``to_impactx(model="exact", energy=None, particle="electron", save=False, field_maps=False)``
returns a list of element dicts, as ImpactX's ``KnownElementsList.from_dicts`` reads them;
``save`` writes ``{directory}/{name}.impactx.json``. ``model`` picks the fidelity
(``"linear"``, ``"paraxial"`` or ``"exact"``). ImpactX comes from conda-forge.

.. literalinclude:: ../../../examples/translators/impactx_example.py
   :language: python

.. _code-waket:

Wake-T
------

``to_wake_t()`` returns a Wake-T ``Beamline``, for plasma stages: a ``Plasma`` element with a
``laser`` block is laser-driven, without one beam-driven. A ``PlasmaLens`` becomes an
``ActivePlasmaLens``.

.. literalinclude:: ../../../examples/translators/wake_t_example.py
   :language: python

.. _code-fbpic:

FBPIC
-----

``to_fbpic()`` returns the stage's plasma elements, ready to set up an FBPIC simulation (density
profile, and laser if there is one); building and running the FBPIC ``Simulation`` is left to the
caller, as SIMBA does.

.. literalinclude:: ../../../examples/translators/fbpic_example.py
   :language: python

.. _code-pals:

PALS
----

``to_pals(particle=None)`` returns the text of a ``*.pals.yaml`` file, with the section as one
branch. Overlapping elements are superimposed, and phases are in radians.

.. literalinclude:: ../../../examples/translators/pals_example.py
   :language: python

.. _code-narad:

NARAD
-----

``to_narad(particle=None)`` returns the text of a ``*.narad.yaml`` file, with the section as one
beamline. At the layout level it returns one file for the layout.

.. literalinclude:: ../../../examples/translators/narad_example.py
   :language: python

.. _code-slipstream:

Slipstream
----------

``to_slipstream()`` returns a list of ``SlipstreamElement`` records, with the drifts, for the
`Slipstream <https://github.com/astec-stfc/slipstream>`_ tracking package to build its own
elements from.

.. literalinclude:: ../../../examples/translators/slipstream_example.py
   :language: python
