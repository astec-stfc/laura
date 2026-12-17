.. _getting-started:

Getting started
===============

This page loads a machine, looks around it, changes it, cuts a piece out of it, and saves it.
It uses JFEL, a public example machine from
`laura-lattices <https://github.com/astec-stfc/laura-lattices>`_:

.. code-block:: bash

   pip install laura-accelerator
   pip install "laura-lattices @ git+https://github.com/astec-stfc/laura-lattices@v0.1.4"

The whole script is ``examples/getting_started.py``, and runs in the test suite. ``pip`` does not
install the examples; download them, for this version of :mod:`LAURA`, as
:download:`laura-examples.zip <laura-examples.zip>`.

Load a machine
--------------

A machine is its elements, the *sections* they are grouped into, and the *layouts*: the beam
paths that string sections together (see :doc:`Architecture/Lattice`). A laura-lattices machine
loads in one line:

.. literalinclude:: ../../examples/getting_started.py
   :language: python
   :start-after: # --- load
   :end-before: # --- look

.. code-block:: text

   398 elements in 25 sections
   layouts: ['JFELFULL']; the default is JFELFULL
   JFELFULL runs through HRG1, S01, L01, S02, L02, S03, L03, S04, ..., L09, FEL

Your own machine loads the same way, from its files:
``LAURA(element_list=..., section=..., layout=...)``.

Look at an element
------------------

Each element is an object, with its properties grouped by kind: ``physical`` (length, position),
``magnetic``, ``cavity``, ``simulation`` and so on (see :doc:`Architecture/Element`):

.. literalinclude:: ../../examples/getting_started.py
   :language: python
   :start-after: # --- look
   :end-before: # --- find

.. code-block:: text

   JFEL-S02-MAG-QUAD-01: a Quadrupole in section S02
     length 0.1287 m, centre at z = 3.5272 m
     k1l = 1.3 1/m

Find elements
-------------

``get_quadrupoles``, ``get_dipoles``, ``get_rf_cavities`` and their siblings find elements by
type; ``elements_between`` finds everything between two elements. Both follow the default path
unless given ``path=``. ``arc_lengths`` gives each element's position along a path:

.. literalinclude:: ../../examples/getting_started.py
   :language: python
   :start-after: # --- find
   :end-before: # --- change

.. code-block:: text

   quadrupoles in S02: ['JFEL-S02-MAG-QUAD-01', ..., 'JFEL-S02-MAG-QUAD-05']
   21 elements from S02 to the end of L02
   the L02 cavity starts at s = 6.798 m

Change it
---------

Set a value on the element, and everything that uses it -- every export, every saved file --
sees the new one:

.. literalinclude:: ../../examples/getting_started.py
   :language: python
   :start-after: # --- change
   :end-before: # --- cut

Cut out a piece
---------------

``define_section`` makes one section out of any stretch of a path, given element names or s
positions [m]. This is what you hand to a simulation code: see :ref:`translator` and
:doc:`Translator/Codes`.

.. literalinclude:: ../../examples/getting_started.py
   :language: python
   :start-after: # --- cut
   :end-before: # --- save

.. code-block:: text

   S02_L02: 21 elements, from JFEL-S02-SIM-APER-01 to JFEL-S03-SIM-APER-01

Save it
-------

``export_machine`` writes one YAML file per element, plus the sections and layouts, which load
back as any machine does (see :doc:`Interfaces` for the other formats):

.. literalinclude:: ../../examples/getting_started.py
   :language: python
   :start-after: # --- save

.. code-block:: text

   saved to output/jfel_yaml/
   reloaded: 398 elements; k1l of JFEL-S02-MAG-QUAD-01 is 1.5

Next
----

* :doc:`Architecture/index` -- how elements, sections, layouts and models fit together.
* :ref:`translator` -- exporting to ELEGANT, MAD-X, Xsuite, BDSIM and the rest.
* :doc:`Examples` -- building elements and lattices from scratch.
