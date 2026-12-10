.. _translator-conventions:

Physics conventions
===================

The codes :mod:`LAURA` writes to disagree on units, on what a magnet strength is normalised
to, and on which way a particle's charge bends it. This page collects what you have to give each
code, and what :mod:`LAURA` converts for you. When a result looks wrong but the export ran
cleanly, check here first.

.. _reference-momentum:

Reference momentum
------------------

:mod:`LAURA` stores magnets as integrated strengths and fields, normalised to the design
momentum at each magnet, but it does not know the beam. Codes that need a reference momentum
take it as an argument to the section exporter, or from the beam you track:

.. list-table::
   :header-rows: 1
   :widths: 14 30 56

   * - Code
     - What you give it
     - Used for
   * - Xsuite
     - ``particle_ref`` (``xtrack.Particles``)
     - Cavity edge focusing and the reference momentum's rise through each cavity; solenoid
       strengths. Without it cavities have no edge focusing (with a warning).
   * - BDSIM
     - ``beam`` (``pybdsim.Beam``), ``Brho`` [T·m], ``charge_sign``
     - The beam sets BDSIM's design energy, which BDSIM itself raises through each cavity.
       ``Brho`` normalises solenoids; see :ref:`charge-sign`.
   * - MAD-X
     - ``beam`` (dict, as MAD-X's ``BEAM``), ``Brho`` [T·m]
     - ``beam`` writes ``BEAM`` and ``USE`` around the sequence. ``Brho`` normalises solenoids.
   * - Ocelot, Cheetah
     - ``Brho`` [T·m]; the energy is on the beam you track
     - Solenoid strengths only.
   * - Bmad
     - the section's ``reference_energy`` [eV, total]
     - Written as ``beginning[e_tot]``. A section cut out of a machine may not carry one; set
       it before exporting.
   * - ImpactX
     - ``energy`` [eV, total], defaulting to ``reference_energy``
     - The design particle.
   * - ELEGANT
     - nothing (``p_central`` goes in your ``.ele`` file)
     - ``Brho`` is only for AC dipoles.
   * - GPT
     - ``Brho`` [T·m] at the start
     - Magnet fields; raised after each cavity by an estimate of its gain.
   * - OPAL
     - ``energy``, the momentum pc [MeV] at the start
     - Magnet fields.
   * - RF-Track
     - ``P_Q`` [MV/c]
     - Dipoles only. Left unset, each dipole takes the bunch's momentum when RF-Track
       autophases, so it follows acceleration.
   * - ASTRA, CSRTrack, Genesis, Wake-T, FBPIC
     - nothing
     - The momentum comes from the beam the code is given.

``Brho`` is always the *signed* rigidity ``p / q``: negative for electrons.

.. _charge-sign:

Charge and polarity
-------------------

:mod:`LAURA` follows MAD-X's definition of a normalised strength: positive ``k1`` focuses
horizontally for a *positive* particle. Most codes either track every particle as positive (as
MAD-X does) or take the charge into account themselves. Two exceptions:

* **BDSIM** uses MAD-X's definition but tracks with the real charge, so for electrons every
  normalised strength has to be negated, or the beam is focused in the wrong plane, silently.
  ``to_bdsim(charge_sign=-1)`` does this. It flips ``k1`` to ``k6``, their skew forms, ``ks``,
  ``knl``/``ksl`` and corrector kicks, but not bending angles, which are geometric.
* **GPT** takes ``charge_sign`` too, defaulting to ``-1``, and multiplies ``Brho`` by it, so give
  GPT the unsigned rigidity: a signed one for electrons flips every magnet, silently.

A solenoid's normalised strength ``ks = B / Brho`` changes sign with the charge, which is why
``Brho`` is signed.

.. _cavity-conventions:

RF cavities
-----------

**Strength.** Without a field map, an ``RFCavity``'s ``field_amplitude`` is:

* for a **standing wave**, the voltage across the cavity [V];
* for a **travelling wave**, an amplitude whose voltage is
  ``field_amplitude * (cells + 3.8) * cell_length / sqrt(2)``, as ELEGANT and Bmad define it.

With a field map, ``field_amplitude`` is the peak on-axis field, as ASTRA's ``MaxE``.

**Phase.** ``phase`` is in degrees off crest: ``0`` is the maximum energy gain. Each code's own
convention is converted on export (MAD-X's ``LAG = (90 - phase) / 360``, Xsuite's
``phase`` in radians from zero crossing, and so on).

**Energy gain along the line.** Each code handles the reference energy rising through a cavity
differently:

* Xsuite raises it either side of each cavity, so the beam stays on phase (needs
  ``particle_ref``).
* BDSIM raises its own design energy through each cavity, and :mod:`LAURA` writes each cavity as
  short synchronous slices, so that the beam gains what BDSIM's design particle expects. Slicing
  makes tracking through cavities slower; ``rf_slices_per_wavelength`` (default 10) trades speed
  for accuracy.
* Ocelot, Cheetah, Bmad and ELEGANT carry the energy on the beam, and apply each magnet's
  strength at the beam's momentum there.
* MAD-X's ``TWISS`` does not accelerate.

.. _solenoid-conventions:

Solenoids
---------

A solenoid's ``S0L`` is its integrated field [T·m]. Codes that take a field (ELEGANT ``B``,
Bmad ``bs_field``, ASTRA and GPT through field maps) get it as it is. Codes that take a
normalised ``ks = B / Brho`` (MAD-X, Xsuite, Ocelot, Cheetah, BDSIM) need the rigidity at the
solenoid: pass ``Brho`` (or ``particle_ref`` for Xsuite). Without it the strength is dropped
with a warning (BDSIM writes the solenoid unpowered). Downstream of a cavity, Xsuite and BDSIM
normalise to the raised momentum there.

.. _aperture-conventions:

Apertures
---------

Aperture sizes (``horizontal_size``, ``vertical_size``) are **half** widths, centre to edge, as
MAD-X's and BDSIM's ``aper1``/``aper2``. Crystal sizes are full sizes.

.. _corrector-translation:

Correctors
----------

A positive kick deflects towards positive x (or y), as in MAD-X, Ocelot and Cheetah. Codes
without a matching element get an equivalent:

* **Ocelot** has no two-plane corrector, so a ``CombinedCorrector`` becomes an ``Hcor``
  followed by a ``Vcor``, each half the length; ``to_ocelot`` returns two elements for it.
* **Xsuite** has no corrector element: a corrector is an ``xtrack.Multipole`` with the
  horizontal kick as ``knl[0]`` and the vertical as ``ksl[0]``. Xsuite's positive ``knl``
  deflects towards *negative* x, so ``knl[0]`` is the negated kick.

.. _edge-field-integrals:

Dipole edge field integrals
---------------------------

A dipole's fringe-field focusing uses three fields:

* ``edge_field_integral``, for codes with a single keyword (ELEGANT's and OPAL's ``fint``);
* ``edge_field_integral_entrance`` and ``edge_field_integral_exit``, for codes with one each
  (MAD-X's ``fint``/``fintx``, Ocelot, Xsuite, Cheetah).

All three default to ``None``, and an unset value is left out of the output, so the code's own
default applies. A given entrance or exit value always wins; ``edge_field_integral`` fills in
whichever of the two is unset; and ``edge_field_integral`` is never inferred from the other two,
so a dipole with only entrance and exit values gets no ``fint`` in ELEGANT or OPAL. GPT computes
its fringe field from ``edge_field_integral``, and with none set it switches edge focusing off.

.. _alignment-conventions:

Alignment errors
----------------

``physical.error`` is stored in Bmad's convention: offsets ``dx``/``dy``/``dz``,
``dx_rot = -x_pitch`` and ``dy_rot = -y_pitch``, about the element centre. Each code's own pivot
and signs are converted on export and inverted on import (MAD-X, Xsuite, ELEGANT, Ocelot). A
straight element's roll error adds to its ``tilt``. A bend's ``tilt`` rolls its reference frame,
so its roll error goes to the code's separate field-error term (``ETILT``, ``DPSI``,
``rot_s_rad_no_frame``). MAD-X errors are written as a ``<line>_errors`` macro, run after
``USE``. An error a code cannot represent is dropped with a warning.
