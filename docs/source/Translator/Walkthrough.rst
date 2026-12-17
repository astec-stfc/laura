.. _translator-walkthrough:

One lattice, five codes
=======================

The same stretch of JFEL, exported to Xsuite, Ocelot, Cheetah, Bmad and ELEGANT and compared.
It is S02 to the end of L02: five quadrupoles, four correctors and a 4 m travelling-wave cavity
taking the beam from 35 to 118 MeV. Each code starts from the same Twiss parameters
(β = 10 m, α = 0 in both planes) and reports the β functions and the reference energy at the
end. MAD-X is left out because its ``TWISS`` does not accelerate.

The script is ``examples/jfel_five_codes.py`` in :download:`laura-examples.zip
<../laura-examples.zip>`. It skips Bmad and ELEGANT when they are not
installed, and runs in the test suite.

.. literalinclude:: ../../../examples/jfel_five_codes.py
   :language: python

Results
-------

.. code-block:: text

   code        beta_x [m]  beta_y [m]  energy [MeV]
   xsuite           2.375      10.845       118.256
   ocelot           2.703       8.757       118.259
   cheetah          2.380      10.845       118.259
   bmad             2.360      10.826       118.259
   elegant          2.374      10.881       118.408

Xsuite, Cheetah, Bmad and ELEGANT agree on the β functions to within 1%. Their small
differences come from each code's model of the cavity's focusing.

**Ocelot** is the exception, 14% and 19% off, because :mod:`LAURA` writes every cavity as
Ocelot's ``Cavity``, which focuses as a standing wave, while L02 is a travelling wave: the other
codes apply travelling-wave edge focusing. Ocelot's own ``TWCavity`` gives β = 2.374 m and
10.820 m here, in line with the rest, but warns that it is unfinished, so :mod:`LAURA` does not
use it. For a travelling-wave linac at low energy, take Ocelot's optics through the cavity
with care.

**ELEGANT** gains 0.15 MeV (0.2%) more in the cavity than the others: its ``RFCW`` model of a
travelling-wave structure differs slightly from the hard-edge cavities of the other codes.

The codes that model the cavity from its voltage agree on the energy to within 0.003 MeV.
