bdsim_unsupported = [
    "Plasma",
    "ActivePlasmaLens",
    "CrabCavity",
    "RFDeflectingCavity",
    "CombinedSolenoidQuadrupole",
    "NonLinearLens",
    "ElectrostaticSeparator",
    "BeamBeam",
    "Horizontal_AC_Dipole",
    "Vertical_AC_Dipole",
    "Wire",
]


def use_before_samplers(main_file: str) -> None:
    """
    Move the ``use`` line of a main ``.gmad`` file written by ``pybdsim.Builder.Machine.Write``
    to just after the sequence include. pybdsim 3.9 writes ``use`` last, after the samplers, but
    BDSIM (1.7 and 1.8) looks each sampler up in the beamline already in use ("current beamline
    doesn't contain element"). Earlier pybdsim put ``use`` in the sequence file: nothing to move.
    """
    with open(main_file) as f:
        lines = f.readlines()
    use = [line for line in lines if line.startswith("use,")]
    rest = [line for line in lines if not line.startswith("use,")]
    sequence = [
        i for i, line in enumerate(rest)
        if line.startswith("include") and line.rstrip().endswith("_sequence.gmad;")
    ]
    if len(use) != 1 or not sequence:
        return
    rest.insert(sequence[0] + 1, use[0])
    with open(main_file, "w") as f:
        f.writelines(rest)