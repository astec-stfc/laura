-- # Class: Any Description: Any value; the slot's ``any_of`` says which.
--     * Slot: id
-- # Class: ElectricalElement Description: Power-supply electrical limits for a beamline element.
--     * Slot: id
--     * Slot: min_i Description: Minimum current [A].
--     * Slot: max_i Description: Maximum current [A].
--     * Slot: read_tolerance Description: Read-back vs. set-point tolerance fraction (default 0.1 = 10 %).
-- # Class: ManufacturerElement Description: Manufacturer and serial-number metadata.
--     * Slot: id
--     * Slot: manufacturer Description: Name of the manufacturer.
--     * Slot: serial_number Description: Manufacturer serial number.
-- # Class: ReferenceElement Description: Links to engineering drawings and design files.
--     * Slot: id
-- # Class: AcceleratorElement Description: Root base class for all LAURA accelerator elements.  Every lattice element is an instance of a concrete subclass identified by ``hardware_type``.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: MachineModel_id Description: Autocreated FK slot
-- # Class: StandardElement Description: Accelerator element with control-system, electrical, manufacturer, simulation, and reference sub-models.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Element Description: Concrete schema counterpart of the Python ``Element`` wrapper class. Inherits standard element composition fields.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: PhysicalAcceleratorElement Description: Accelerator element with a well-defined physical position and orientation in the beamline.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Position Description: Cartesian position in the global accelerator coordinate system. All components are in metres.
--     * Slot: id
--     * Slot: x Description: Horizontal component [m].
--     * Slot: y Description: Vertical component [m].
--     * Slot: z Description: Longitudinal (beam-direction) component [m].
-- # Class: Rotation Description: Euler-angle rotation relative to the global coordinate system. All angles are in radians, bounded to [-pi, pi]. The composition is Rz(psi) . Rx(phi) . Ry(theta), as implemented by laura.utils.rotation_matrix.euler_angles_to_rotation_matrix; each angle below names the axis that factor turns about. psi and theta were described the other way round until 2026-09-01, which is how the Bmad importer came to read x_pitch (a rotation about y) into psi.
--     * Slot: id
--     * Slot: phi Description: Rotation about the horizontal (x) axis [rad].
--     * Slot: psi Description: Rotation about the longitudinal (z) axis [rad].
--     * Slot: theta Description: Rotation about the vertical (y) axis [rad].
-- # Class: ElementPositionError Description: Alignment position and rotation errors for a physically-located element.
--     * Slot: id
--     * Slot: position_id Description: Positional misalignment error [m].
--     * Slot: rotation_id Description: Angular misalignment error [rad].
-- # Class: ElementSurvey Description: Survey-measured position and rotation of an element. Structure is identical to ElementPositionError.
--     * Slot: id
--     * Slot: position_id Description: Surveyed position.
--     * Slot: rotation_id Description: Surveyed rotation.
-- # Class: ReferencePlacement Description: Positions an element relative to a named reference element's local frame. The ``offset`` field is expressed in the reference element's local frame at the chosen ``point`` (start / middle / end).  Use ``world_offset`` instead to supply an offset already in global world coordinates.
--     * Slot: id
--     * Slot: element Description: Name of the reference element.
--     * Slot: point Description: Which point on the reference element to use as the origin frame: 'start', 'middle', or 'end'.
--     * Slot: s_offset Description: Scalar offset [m] along the local beam direction (s-axis) from the reference point.  Equivalent to ``offset: [0, 0, s_offset]`` but expressed as a single number.  Mutually exclusive with ``offset`` and ``world_offset``.
--     * Slot: offset_id Description: Offset expressed in the reference element's local frame at the chosen point.
--     * Slot: world_offset_id Description: Offset already expressed in global world coordinates.
-- # Class: PhysicalElement Description: Physical placement data: position, rotation, length, and associated survey / alignment-error information.
--     * Slot: id
--     * Slot: length Description: Effective length along the beam axis [m].
--     * Slot: physical_angle Description: Bending angle in the horizontal plane [rad]. Derived from ``magnetic.angle`` when available.
--     * Slot: s Description: Arc-length position [m] along the design trajectory (s=0 at the global origin along +Z).  Alternative to absolute world coordinates (``middle``/``position``/``centre``) and ``reference_placement``. Converted to {x,y,z} by LAURA during lattice assembly.
--     * Slot: s_point Description: Which point of the element the ``s`` value refers to: ``start``, ``middle``, or ``end``.  Defaults to ``middle``.
--     * Slot: middle_id Description: Longitudinal midpoint (centre) of the element. Also accepted as ``position`` or ``centre`` in YAML.
--     * Slot: datum_id Description: Datum reference position.
--     * Slot: rotation_id Description: Local rotation in the global frame.
--     * Slot: global_rotation_id Description: Accumulated global rotation including parent-frame contributions.
--     * Slot: error_id Description: Alignment errors.
--     * Slot: survey_id Description: Survey-measured position and rotation.
--     * Slot: reference_placement_id Description: Place this element relative to another element's frame instead of using absolute world coordinates.  Mutually exclusive with ``middle``/``position``/``centre`` and ``s``.
-- # Class: ControlVariable Description: A single process-variable entry mapping a logical name to a control-system PV identifier.
--     * Slot: name Description: Logical name: the variable's key under ``variables``, so not written inside the variable itself.
--     * Slot: identifier Description: Protocol-specific PV name (e.g., EPICS PV address).
--     * Slot: dtype Description: Data type, held as a Python type and serialised by name (e.g., ``float``, ``int``, ``str``).
--     * Slot: protocol Description: How the variable is reached (e.g., ``CA``, ``PVA``); NARAD's ``access_protocol`` spells these out (``EPICS Channel Access``).
--     * Slot: units Description: Physical units string (e.g., ``A``, ``T/m``).
--     * Slot: description Description: Human-readable description.
--     * Slot: read_only Description: Whether the variable is read-only.
--     * Slot: type Description: Kind of quantity this variable carries. Written in YAML as ``type``.
--     * Slot: target Description: Dotted attribute path on the owning element that ``expression`` writes to (e.g., ``magnetic.k1l``). Not a set-point value.
--     * Slot: expression Description: Expression graph computing the value written to ``target``, as nested mappings of the form ``{op: mul, args: [<symbol>, <symbol>]}``, where a symbol is a variable name or a dotted attribute path. Operators are ``add``, ``sub``, ``mul``, ``truediv`` and ``pow``.
--     * Slot: element_dtype Description: Numeric type of the value, or of one element of the array for ``control_type: waveform``. Distinct from ``dtype``, which names the Python container.
--     * Slot: states Description: Mapping of state name to underlying control-system value, for ``control_type: state``.
--     * Slot: readback Description: Name of the readback variable this set-point drives.
--     * Slot: setpoint Description: Name of the set-point variable this readback follows.
--     * Slot: role Description: What the variable is to its element (e.g., ``Setpoint``, ``Readback``, ``MaximumLimit``), in NARAD's ``SignalRoleEnum`` terms.
--     * Slot: canonical_type Description: The quantity the variable carries, independent of its PV name (e.g., ``MagnetCurrentSetpoint``), in NARAD's ``CanonicalSignalTypeEnum`` terms.
--     * Slot: quantity_kind Description: The physical kind of quantity (e.g., ``ElectricCurrent``), in NARAD's ``QuantityKindEnum`` terms.
--     * Slot: update Description: Signal generating this variable's value over time, as ``{function: <import path>, **kwargs}`` -- see ``laura.utils.signals``. Stored with ``function`` as a fully qualified import path so it resolves without LAURA.
--     * Slot: dynamics Description: Response model describing how this variable's readback follows its set-point, as ``{model: <import path>, **kwargs}`` -- see ``laura.utils.dynamics``. Only meaningful alongside ``readback`` or ``setpoint``.
--     * Slot: ControlsInformation_id Description: Autocreated FK slot
--     * Slot: value_id Description: Last-read value. Scalar for most control types; a list for ``waveform``.
-- # Class: ControlsInformation Description: Collection of process-variable definitions for an element's control interface.
--     * Slot: id
-- # Class: ShutterElement Description: Shutter interlock configuration.
--     * Slot: id
-- # Class: ValveElement Description: Vacuum valve configuration (no additional fields).
--     * Slot: id
-- # Class: LightingElement Description: Lighting element (no additional fields currently defined).
--     * Slot: id
-- # Class: TwissMatch Description: Virtual Twiss-parameter matching point -- a zero-length marker that defines the desired optical functions at a location in the lattice.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: MatrixTransform Description: Transfer-map element with zero-, first-, and second-order coefficients.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: ElectrostaticSeparator Description: Static electrostatic transverse-deflection element.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Abstract Class: ACDipole Description: Base class for horizontal and vertical AC-dipole tune exciters.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Horizontal_AC_Dipole Description: Horizontally deflecting AC-dipole tune exciter.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Vertical_AC_Dipole Description: Vertically deflecting AC-dipole tune exciter.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Wire Description: Current-carrying wire for long-range beam-beam compensation.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: BeamBeam Description: Weak-strong beam-beam interaction element.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: RFMultipole Description: Thin RF-driven multipole kick.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Stage Description: Motorised positioning stage.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: VacuumGauge Description: Vacuum-pressure gauge.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Laser Description: Laser system element (full laser setup including beam parameters).
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: laser_id Description: Laser-beam parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Shutter Description: Beam or laser shutter with interlock logic.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: shutter_id Description: Shutter interlock configuration.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: ApertureElement Description: Transverse aperture geometry for drift-space checks and collimators.
--     * Slot: id
--     * Slot: number_of_elements Description: Number of aperture sub-elements (e.g., for multi-leaf collimators).
--     * Slot: horizontal_size Description: Horizontal half aperture, centre to edge [m].
--     * Slot: vertical_size Description: Vertical half aperture, centre to edge [m].
--     * Slot: horizontal_offset Description: Horizontal position of the aperture centre on the element axis [m].
--     * Slot: vertical_offset Description: Vertical position of the aperture centre on the element axis [m].
--     * Slot: shape Description: Cross-sectional aperture shape.
--     * Slot: location Description: Where along the element the aperture is checked.
--     * Slot: material Description: Material of the aperture jaws or collimator body.
--     * Slot: thickness Description: Longitudinal thickness of the aperture material [m].
--     * Slot: active Description: Whether the aperture is applied. False keeps the definition without checking against it.
--     * Slot: shifts_with_body Description: Whether the aperture follows the element's misalignment rather than staying on the design orbit.
--     * Slot: radius Description: Radius for circular apertures [m].
--     * Slot: negative_extent Description: Upstream / inner extent [m].
--     * Slot: positive_extent Description: Downstream / outer extent [m].
-- # Class: Valve Description: Vacuum gate valve.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: valve_id Description: Valve configuration.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Marker Description: Virtual survey marker -- a zero-length reference point used for alignment.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Aperture Description: Mechanical aperture restriction in the beam pipe.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: aperture_id Description: Aperture geometry parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Collimator Description: Movable collimator jaw (extends Aperture).
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: aperture_id Description: Aperture geometry parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Target Description: A block of material in the beam, which the beam passes through and interacts with: a radiator, a converter, a foil. Its thickness along the beam is ``physical.length``. Modelled by BDSIM;  codes without material interactions treat it as a drift.
--     * Slot: material Description: Material of the block, by a name BDSIM / Geant4 knows (``tungsten``, ``copper``, ``G4_W``...).
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: target_id Description: Transverse shape of the block.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: TargetElement Description: Transverse shape of a target block.
--     * Slot: id
--     * Slot: transverse_size Description: Full transverse size of the block [m]: the side of a square block, or the diameter of a round one. BDSIM's default if unset.
--     * Slot: circular Description: A round block (a cylinder along the beam) rather than a square one.
-- # Class: Crystal Description: A bent crystal in the beam, which channels particles along its planes (or, off alignment, reflects or scatters them). Its thickness along the beam is ``physical.length``, and it is centred on the beam axis.
--     * Slot: material Description: Material of the crystal, by a name Geant4 knows (``G4_Si``, ``G4_Ge``...). Needed to translate it to BDSIM.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: crystal_id Description: Crystal geometry, orientation and lattice.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: CrystalElement Description: Geometry, orientation and lattice of a bent crystal. The lattice defaults are silicon's (diamond cubic).
--     * Slot: id
--     * Slot: data_file Description: Geant4 channelling data for the crystal and its planes: the common prefix of its ``_pot``/``_efx``/``_efy``/``_atd``/``_eld`` files (e.g. ``data/Si220pl``): absolute, relative to the lattice, or with ``$master_lattice$``.
--     * Slot: bending_angle Description: Horizontal bending angle of the crystal's planes over its length [rad]; the angle a fully channelled particle is deflected by.
--     * Slot: entrance_angle Description: Angle of the crystal planes at its entrance to the beam axis [rad]: 0 aligns them for channelling; beyond the critical angle, but within the bend, gives volume reflection; beyond the bend, amorphous scattering.
--     * Slot: horizontal_size Description: Full horizontal size of the crystal [m].
--     * Slot: vertical_size Description: Full vertical size of the crystal [m].
--     * Slot: space_group Description: Crystallographic space group number. Silicon's (227) if unset.
-- # Class: Drift Description: Field-free drift space between elements.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Lighting Description: Experimental-hall lighting element.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: lights_id Description: Lighting configuration.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: PowerSupply Description: Generic power-supply unit providing control/setpoint-driven outputs (for example current/voltage) to other accelerator components.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: SpaceChargeSettings Description: How finely a code should resolve CSR and space charge over one section.On the section: a bunch compressor is run with one binning and the linac around it with another.  The switches that turn the effects on stay per-element, as they can vary.All fields is optional; absence means "use the code's defaults".
--     * Slot: id
--     * Slot: number_of_bins Description: Longitudinal bins the bunch is divided into to build the collective field.
--     * Slot: step_size Description: Distance between collective-field recalculations.
--     * Slot: chamber_height Description: Full height of the vacuum chamber for CSR shielding.
--     * Slot: shield_images Description: Number of image charges to sum when modelling wall shielding.
--     * Slot: bin_span Description: Width of a particle's deposition kernel, counted in bins.
--     * Slot: sigma_cutoff Description: Transverse beam size below which a slice is treated as having none.
-- # Class: SectionLattice Description: An ordered list of element names defining a contiguous beamline section.
--     * Slot: name Description: Unique section name.
--     * Slot: master_lattice Description: Name of the master lattice this section belongs to.
--     * Slot: geometry Description: Whether the reference orbit closes on itself. Per-section rather than per-machine because a forked branch may differ from its parent.
--     * Slot: reference_energy Description: Reference total energy of the design particle [eV].
--     * Slot: beampipe_aperture_type Description: Cross-sectional beam pipe aperture shape.
--     * Slot: beampipe_size Description: Size of beam pipe [m]. A single value for a circular aperture, or two values (horizontal, vertical) for a rectangular or elliptical one.
--     * Slot: beampipe_material Description: Beam pipe material
--     * Slot: MachineModel_id Description: Autocreated FK slot
--     * Slot: space_charge_id Description: Resolution of the collective-field calculation over this section.
-- # Class: LayoutPass Description: One traversal of one section by one beam path.
--     * Slot: id
--     * Slot: section Description: Name of the section traversed on this pass.
--     * Slot: direction Description: 1 if this pass traverses the section forwards, -1 if backwards. A property of the path, not of the section.
--     * Slot: number Description: Multipass occurrence number, counting from 1. Absent for an ordinary single traversal and for repetition, where each occurrence is a separate device with its own section.
-- # Class: MachineLayout Description: An ordered list of section names defining a beamline layout (a contiguous sequence of sections).
--     * Slot: name Description: Unique layout name.
--     * Slot: master_lattice Description: Name of the master lattice this layout belongs to.
--     * Slot: particle Description: Design particle species for this layout, overriding the machine-wide value. Free text rather than an enum because the accepted set includes arbitrary ions (e.g. ``#12C+3``) alongside the fundamental particles.
--     * Slot: MachineModel_id Description: Autocreated FK slot
-- # Class: MachineModel Description: Top-level container for a complete accelerator lattice: elements, sections, layouts, and named lattice configurations.
--     * Slot: id
--     * Slot: particle Description: Machine-wide design particle species, overridable per layout. Free text rather than an enum because the accepted set includes arbitrary ions (e.g. ``#12C+3``) alongside the fundamental particles.
--     * Slot: beampipe_aperture_type Description: Cross-sectional beam pipe aperture shape.
--     * Slot: beampipe_size Description: Size of beam pipe [m]. A single value for a circular aperture, or two values (horizontal, vertical) for a rectangular or elliptical one.
--     * Slot: beampipe_material Description: Beam pipe material
-- # Class: MatrixValue Description: An unconstrained serializable matrix value. The handwritten matrix model validates dense arrays and named coefficient mappings into NumPy arrays.
--     * Slot: id
-- # Class: SampledWaveform Description: A pulse shape sampled at a sparse set of points, for a device whose strength is a program rather than a constant: an injection kicker, an extraction septum, a tune exciter driven from a measured trace. Only the knots are stored, and the value between them follows ``interpolation``.
--     * Slot: id
--     * Slot: interpolation Description: How the strength behaves between the sampled knots.
-- # Class: SimulationElement Description: Base simulation attributes: field-map files, reference positions, and optional tracking controls for simulation codes.
--     * Slot: id
--     * Slot: n_kicks Description: Number of integration kicks.
--     * Slot: lsc_bins Description: Number of bins used in longitudinal space-charge calculations.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the target code's integration formula.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal integration step size [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Longitudinal step size between CSR kicks [m].
--     * Slot: smooth Description: Smoothing control for field or wake interpolation.
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
-- # Class: MagnetSimulationElement Description: Simulation attributes specific to magnets: integrator settings, fringe-field model, and radiation flags.
--     * Slot: id
--     * Slot: field_amplitude Description: Field amplitude scaling for magnet tracking.
--     * Slot: n_slices Description: Number of longitudinal slices for thick-lens tracking.
--     * Slot: edge_field_integral Description: Per-simulation override of the magnet's fringe-field integral. Absent means "use ``MagneticElement.edge_field_integral``".
--     * Slot: edge1_effects Description: Entrance-edge effects: 0 off, 1 on (raised to 3 for second-order edges), 2 or 3 that ELEGANT method.
--     * Slot: edge2_effects Description: Exit-edge effects: 0 off, 1 on (raised to 3 for second-order edges), 2 or 3 that ELEGANT method.
--     * Slot: fringe_model Description: Which fringe-field model to integrate:  none, soft_edge_only, hard_edge_only, full, sad_full, linear_edge or basic_bend. Absent means default for that code.
--     * Slot: sr_enable Description: Enable synchrotron-radiation energy loss.
--     * Slot: isr_enable Description: Enable incoherent synchrotron-radiation emittance growth.
--     * Slot: csr_bins Description: Number of longitudinal bins for the CSR mesh.
--     * Slot: nonlinear Description: Include higher-order (sextupole+) field components.
--     * Slot: smoothing_half_width Description: Half-width of the current-profile smoothing kernel.
--     * Slot: edge_order Description: Order of a bend's hard-edge fringe map, 1 (linear) or 2 (adds the second-order terms). Unset / default is second order.
--     * Slot: smooth_points Description: Number of points used to smooth the field map [ASTRA].
--     * Slot: n_kicks Description: Number of integration kicks.
--     * Slot: lsc_bins Description: Number of bins used in longitudinal space-charge calculations.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the symplectic integrator.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal step-size override for thick-lens integration [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Longitudinal step size between CSR kicks [m].
--     * Slot: smooth Description: Number of smoothing passes applied to the field map (ASTRA Q_smooth / S_smooth).
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
-- # Class: RFCavitySimulationElement Description: Simulation attributes for RF cavity elements.
--     * Slot: id
--     * Slot: t_column Description: Time column in the wake file.
--     * Slot: z_column Description: Longitudinal position column in the wake file.
--     * Slot: wx_column Description: Horizontal wake column in the wake file.
--     * Slot: wy_column Description: Vertical wake column in the wake file.
--     * Slot: wz_column Description: Longitudinal wake column in the wake file.
--     * Slot: change_p0 Description: Flag indicating whether the cavity changes reference momentum.
--     * Slot: end1_focus Description: Apply entrance focusing.
--     * Slot: end2_focus Description: Apply exit focusing.
--     * Slot: body_focus_model Description: Cavity body focusing model.
--     * Slot: current_bins Description: Number of current bins.
--     * Slot: interpolate_current_bins Description: Flag indicating current-bin interpolation.
--     * Slot: smooth_current_bins Description: Flag indicating current-bin smoothing.
--     * Slot: ez_peak Description: Peak longitudinal electric field.
--     * Slot: field_file_name Description: Cavity field file name.
--     * Slot: wakefile Description: Wake file name.
--     * Slot: zwakefile Description: Longitudinal wake file name.
--     * Slot: trwakefile Description: Transverse wake file name.
--     * Slot: field_amplitude Description: Cavity field amplitude.
--     * Slot: n_kicks Description: Number of cavity kicks to apply. Unset leaves it to the code.
--     * Slot: lsc_bins Description: Number of longitudinal space-charge bins.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the target code's integration formula.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal integration step size [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Longitudinal step size between CSR kicks [m].
--     * Slot: smooth Description: Cavity smoothing parameter.
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
-- # Class: WakefieldSimulationElement Description: Simulation attributes for passive wakefield structures.
--     * Slot: id
--     * Slot: t_column Description: Time column in the wake file.
--     * Slot: z_column Description: Longitudinal position column in the wake file.
--     * Slot: wx_column Description: Horizontal wake column in the wake file.
--     * Slot: wy_column Description: Vertical wake column in the wake file.
--     * Slot: wz_column Description: Longitudinal wake column in the wake file.
--     * Slot: allow_long_beam Description: Allow beams longer than the wakefield.
--     * Slot: bunched_beam Description: Use bunched beam mode.
--     * Slot: change_momentum Description: Allow wakefield to change bunch momentum.
--     * Slot: factor Description: Wake scaling factor.
--     * Slot: interpolate Description: Interpolate points in wake file.
--     * Slot: scale_kick Description: Factor by which to scale wake kicks.
--     * Slot: scale_field_ex Description: x-component of the longitudinal direction vector.
--     * Slot: scale_field_ey Description: y-component of the longitudinal direction vector.
--     * Slot: scale_field_ez Description: z-component of the longitudinal direction vector.
--     * Slot: scale_field_hx Description: x-component of the horizontal direction vector.
--     * Slot: scale_field_hy Description: y-component of the horizontal direction vector.
--     * Slot: scale_field_hz Description: z-component of the horizontal direction vector.
--     * Slot: equal_grid Description: Interpolation between equidistant and equal-charge grids.
--     * Slot: interpolation_method Description: Interpolation method for ASTRA.
--     * Slot: subbins Description: Sub-binning parameter.
--     * Slot: n_kicks Description: Number of integration kicks.
--     * Slot: lsc_bins Description: Number of bins used in longitudinal space-charge calculations.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the target code's integration formula.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal integration step size [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Longitudinal step size between CSR kicks [m].
--     * Slot: smooth Description: Smoothing parameter for Gaussian interpolation.
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
-- # Class: DriftSimulationElement Description: Simulation attributes for field-free drift sections.
--     * Slot: id
--     * Slot: lsc_interpolate Description: Flag to allow interpolation of computed LSC wake.
--     * Slot: use_stupakov Description: Use Stupakov formula.
--     * Slot: lsc_high_frequency_cutoff_start Description: High-frequency cutoff start for LSC.
--     * Slot: lsc_high_frequency_cutoff_end Description: High-frequency cutoff end for LSC.
--     * Slot: lsc_low_frequency_cutoff_start Description: Low-frequency cutoff start for LSC.
--     * Slot: lsc_low_frequency_cutoff_end Description: Low-frequency cutoff end for LSC.
--     * Slot: n_kicks Description: Number of integration kicks.
--     * Slot: lsc_bins Description: Number of bins for LSC calculations.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the target code's integration formula.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal integration step size [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Step size for CSR calculations.
--     * Slot: smooth Description: Smoothing control for field or wake interpolation.
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
-- # Class: DiagnosticSimulationElement Description: Simulation attributes for beam-diagnostic elements.
--     * Slot: id
--     * Slot: output_filename Description: Output filename for diagnostic data.
--     * Slot: n_kicks Description: Number of integration kicks.
--     * Slot: lsc_bins Description: Number of bins used in longitudinal space-charge calculations.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the target code's integration formula.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal integration step size [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Longitudinal step size between CSR kicks [m].
--     * Slot: smooth Description: Smoothing control for field or wake interpolation.
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
-- # Class: PlasmaSimulationElement Description: Simulation attributes for plasma-accelerator stages.
--     * Slot: id
--     * Slot: wakefield_model Description: Wakefield model identifier.
--     * Slot: bunch_pusher Description: Pusher used to evolve bunch particles in time.
--     * Slot: dt_bunch Description: Time-step control for bunch evolution (or 'auto').
--     * Slot: n_out Description: Number of distribution dumps during the plasma stage.
--     * Slot: min_longitudinal_position Description: Minimum longitudinal position of the simulation box [m].
--     * Slot: max_longitudinal_position Description: Maximum longitudinal position of the simulation box [m].
--     * Slot: plasma_min_longitudinal_position Description: Lower z bound of the plasma loaded at t = 0 in a PIC code such as FBPIC [m]; defaults to the box lower edge. Plasma injected later by the moving window is bounded only by the density profile.
--     * Slot: plasma_max_longitudinal_position Description: Upper z bound of the plasma loaded at t = 0 in a PIC code such as FBPIC [m]; defaults to the box upper edge. Plasma injected later by the moving window is bounded only by the density profile.
--     * Slot: n_longitudinal Description: Number of grid points in the longitudinal direction.
--     * Slot: n_radial Description: Number of grid points in the radial direction.
--     * Slot: particles_per_radial_cell Description: Number of plasma particles per radial cell.
--     * Slot: particles_per_longitudinal_cell Description: Number of plasma particles per longitudinal cell.
--     * Slot: particles_per_angular_cell Description: Number of plasma particles per angular cell.
--     * Slot: r_max Description: Radial extent of the simulation box [m].
--     * Slot: r_max_plasma Description: Maximum radial extension of the plasma column.
--     * Slot: r_min_plasma Description: Minimum radial extension of the plasma column [m]. Non-zero gives a hollow channel, with no plasma inside this radius. Codes that assume a filled column ignore it.
--     * Slot: r_max_ionizable Description: Radial extent of the ionizable species in a PIC code [m]; defaults to that of the plasma. Restricting it to where the driver or injection laser can ionize saves macroparticles.
--     * Slot: dz_fields Description: Interval for plasma wakefield updates.
--     * Slot: plasma_pusher Description: Pusher used to evolve the plasma in time.
--     * Slot: laser_evolution Description: Whether the driver is evolved by a laser-envelope solver as the stage is tracked, rather than held at its initial profile. Applies to codes that model the laser as an envelope; a full PIC code such as FBPIC always resolves the laser on the grid and ignores this.
--     * Slot: laser_envelope_substeps Description: Number of envelope-solver steps taken per wakefield step. Raise it where the envelope evolves faster than the wake it drives.
--     * Slot: laser_envelope_n_longitudinal Description: Number of longitudinal grid points for the laser-envelope solver, if it is to run on a finer grid than the wakefield. Defaults to the wakefield grid's n_longitudinal.
--     * Slot: laser_envelope_n_radial Description: Number of radial grid points for the laser-envelope solver, if it is to run on a finer grid than the wakefield. Defaults to the wakefield grid's n_radial.
--     * Slot: laser_envelope_use_phase Description: Whether the envelope solver carries an explicit phase term, which allows a coarser longitudinal grid at the cost of a more expensive step.
--     * Slot: ion_motion Description: Whether the plasma ions move in the wake rather than forming a fixed background. Matters for dense or long-duration drivers, where the ions collapse onto the axis. Applies to Wake-T's quasi-static models.
--     * Slot: ion_mass Description: Mass of the plasma ions [kg], with ion_motion. Defaults to the proton mass (a hydrogen plasma).
--     * Slot: free_electrons_per_ion Description: Electrons freed from each plasma ion, i.e. its ionization level, so that the ion density is density / free_electrons_per_ion.
--     * Slot: use_adaptive_grids Description: Whether the wakefields acting on each bunch are computed on a finer grid that follows the bunch, rather than on the plasma grid. Resolves narrow witness bunches without refining the whole box. Applies to Wake-T's quasi-static models.
--     * Slot: adaptive_grid_n_radial Description: Number of radial points in each adaptive grid, with use_adaptive_grids.
--     * Slot: adaptive_grid_r_max Description: Radial extent of each adaptive grid [m], with use_adaptive_grids; if unset, it follows the bunch, covering its outermost particle.
--     * Slot: adaptive_grid_r_lim Description: Upper limit on the radial extent of an adaptive grid that follows its bunch [m]; particles beyond it see the plasma-grid fields.
--     * Slot: n_kicks Description: Number of integration kicks.
--     * Slot: lsc_bins Description: Number of bins used in longitudinal space-charge calculations.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the target code's integration formula.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal integration step size [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Longitudinal step size between CSR kicks [m].
--     * Slot: smooth Description: Smoothing control for field or wake interpolation.
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
-- # Class: TwissMatchSimulationElement Description: Simulation attributes for Twiss-matching points.
--     * Slot: id
--     * Slot: beta_x Description: Horizontal beta.
--     * Slot: beta_y Description: Vertical beta.
--     * Slot: alpha_x Description: Horizontal alpha.
--     * Slot: alpha_y Description: Vertical alpha.
--     * Slot: eta_x Description: Horizontal dispersion.
--     * Slot: eta_y Description: Vertical dispersion.
--     * Slot: eta_xp Description: Horizontal dispersion derivative.
--     * Slot: eta_yp Description: Vertical dispersion derivative.
--     * Slot: from_beam Description: Compute transform from tracked beam properties.
--     * Slot: n_kicks Description: Number of integration kicks.
--     * Slot: lsc_bins Description: Number of bins used in longitudinal space-charge calculations.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the target code's integration formula.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal integration step size [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Longitudinal step size between CSR kicks [m].
--     * Slot: smooth Description: Smoothing control for field or wake interpolation.
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
-- # Class: MatrixTransformSimulationElement Description: Zero- through third-order transfer-map coefficients for a matrix transform element (x, px, y, py, z, pz): z = -beta c dt, and pz = dp/p0.
--     * Slot: id
--     * Slot: apply Description: Whether to apply the transfer map.
--     * Slot: n_kicks Description: Number of integration kicks.
--     * Slot: lsc_bins Description: Number of bins used in longitudinal space-charge calculations.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the target code's integration formula.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal integration step size [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Longitudinal step size between CSR kicks [m].
--     * Slot: smooth Description: Smoothing control for field or wake interpolation.
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
--     * Slot: c_matrix_id Description: C-matrix (zeroth-order transfer vector).
--     * Slot: r_matrix_id Description: R-matrix (first-order transfer matrix).
--     * Slot: t_matrix_id Description: T-matrix (second-order transfer tensor).
--     * Slot: u_matrix_id Description: U-matrix (third-order transfer tensor).
--     * Slot: spin_taylor_id Description: Sparse quaternion Taylor terms. Each term stores a quaternion component index, coefficient, and six orbital exponents.
-- # Class: ElectrostaticSeparatorSimulationElement Description: Simulation attributes for a static electrostatic separator.
--     * Slot: id
--     * Slot: horizontal_field Description: Horizontal deflecting electric field [V/m].
--     * Slot: vertical_field Description: Vertical deflecting electric field [V/m].
--     * Slot: tilt Description: Rotation about the beam axis [rad].
--     * Slot: n_kicks Description: Number of integration kicks.
--     * Slot: lsc_bins Description: Number of bins used in longitudinal space-charge calculations.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the target code's integration formula.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal integration step size [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Longitudinal step size between CSR kicks [m].
--     * Slot: smooth Description: Smoothing control for field or wake interpolation.
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
-- # Class: ACDipoleSimulationElement Description: Simulation attributes for an AC dipole / tune exciter.
--     * Slot: id
--     * Slot: field_amplitude Description: Peak kick voltage/amplitude of the exciter.
--     * Slot: frequency Description: Drive frequency [Hz].
--     * Slot: phase Description: Phase lag [deg].
--     * Slot: n_kicks Description: Number of integration kicks.
--     * Slot: lsc_bins Description: Number of bins used in longitudinal space-charge calculations.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the target code's integration formula.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal integration step size [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Longitudinal step size between CSR kicks [m].
--     * Slot: smooth Description: Smoothing control for field or wake interpolation.
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
--     * Slot: waveform_id Description: Sampled pulse shape, for a device whose strength is a program rather than a sinusoid -- an injection kicker or an extraction septum.
-- # Class: WireSimulationElement Description: Simulation attributes for a compensating wire.
--     * Slot: id
--     * Slot: current Description: Current carried by the wire [A].
--     * Slot: interaction_length Description: Effective interaction length [m].
--     * Slot: n_kicks Description: Number of integration kicks.
--     * Slot: lsc_bins Description: Number of bins used in longitudinal space-charge calculations.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the target code's integration formula.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal integration step size [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Longitudinal step size between CSR kicks [m].
--     * Slot: smooth Description: Smoothing control for field or wake interpolation.
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
-- # Class: BeamBeamSimulationElement Description: Simulation attributes for a weak-strong beam-beam interaction.
--     * Slot: id
--     * Slot: charge Description: Opposing-beam particle charge in units of the elementary charge.
--     * Slot: n_particles Description: Number of particles in the opposing bunch.
--     * Slot: horizontal_sigma Description: Horizontal RMS size of the opposing bunch [m].
--     * Slot: vertical_sigma Description: Vertical RMS size of the opposing bunch [m].
--     * Slot: width Description: Opposing-bunch length for the 3-D weak-strong model [m].
--     * Slot: n_kicks Description: Number of integration kicks.
--     * Slot: lsc_bins Description: Number of bins used in longitudinal space-charge calculations.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the target code's integration formula.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal integration step size [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Longitudinal step size between CSR kicks [m].
--     * Slot: smooth Description: Smoothing control for field or wake interpolation.
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
-- # Class: RFMultipoleSimulationElement Description: Simulation attributes for a thin RF multipole kick.
--     * Slot: id
--     * Slot: frequency Description: RF frequency [Hz].
--     * Slot: phase Description: Overall phase lag [deg].
--     * Slot: field_amplitude Description: Longitudinal voltage [V].
--     * Slot: n_kicks Description: Number of integration kicks.
--     * Slot: lsc_bins Description: Number of bins used in longitudinal space-charge calculations.
--     * Slot: csr_enable Description: Whether coherent synchrotron radiation effects are enabled.
--     * Slot: lsc_enable Description: Whether longitudinal space-charge effects are enabled. Off by default.
--     * Slot: tracking_method Description: Phase-space tracking algorithm requested from the target code.
--     * Slot: mat6_calc_method Description: Method used to calculate the element's 6x6 transfer matrix.
--     * Slot: spin_tracking_method Description: Spin-tracking algorithm requested from the target code.
--     * Slot: integration_order Description: Order of the target code's integration formula.
--     * Slot: num_steps Description: Number of integration steps through the element.
--     * Slot: deltaL Description: Longitudinal integration step size [m].
--     * Slot: csr_method Description: Coherent-synchrotron-radiation tracking method.
--     * Slot: space_charge_method Description: Space-charge tracking method.
--     * Slot: csrdz Description: Longitudinal step size between CSR kicks [m].
--     * Slot: smooth Description: Smoothing control for field or wake interpolation.
--     * Slot: horizontal_offset Description: Horizontal simulation offset from the reference orbit [m].
--     * Slot: vertical_offset Description: Vertical simulation offset from the reference orbit [m].
--     * Slot: field_definition Description: Path to the 3-D field-map file.
--     * Slot: wakefield_definition Description: Path to the wakefield impedance file.
--     * Slot: wakefield_enable Description: Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself.
--     * Slot: field_reference_position Description: Longitudinal origin of the field map [m].
--     * Slot: scale_field Description: Multiplicative scale factor applied to the field map.
-- # Class: Magnet Description: Base class for all magnetic focusing and bending elements. (Named ``MagnetBaseElement`` in the schema to avoid collision with the ``magnetic`` composition-model class; maps to ``Magnet`` in Python.)
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: magnetic_id Description: Magnetic field parameters.
--     * Slot: degauss_id Description: Degaussing-cycle parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Multipole Description: Individual multipole field component, characterised by order and integrated normal / skew strengths at a reference radius.
--     * Slot: id
--     * Slot: order Description: Multipole order (0 = dipole, 1 = quadrupole, ?).
--     * Slot: normal Description: Integrated normal (upright) multipole strength [T.m^{1-n}].
--     * Slot: skew Description: Integrated skew (rotated) multipole strength [T.m^{1-n}].
--     * Slot: radius Description: Reference radius for multipole normalisation [m].
-- # Class: Multipoles Description: Complete set of integrated multipole strengths up to decapole order, as named slots for efficient element look-up.
--     * Slot: id
--     * Slot: K0L_id Description: Integrated dipole field.
--     * Slot: K1L_id Description: Integrated quadrupole gradient.
--     * Slot: K2L_id Description: Integrated sextupole strength.
--     * Slot: K3L_id Description: Integrated octupole strength.
--     * Slot: K4L_id Description: Integrated decapole strength.
-- # Class: FieldIntegral Description: Polynomial fit of integrated field strength as a function of magnet current.
--     * Slot: id
-- # Class: LinearSaturationFit Description: Bi-linear saturation model mapping magnet current to integrated field strength (K-value conversion).
--     * Slot: id
--     * Slot: m Description: Linear slope of the unsaturated region.
--     * Slot: I_max Description: Current at which saturation begins [A].
--     * Slot: f Description: Saturation fraction (slope ratio below/above I_max).
--     * Slot: a Description: Quadratic saturation coefficient.
--     * Slot: I0 Description: Current offset [A].
--     * Slot: d Description: Constant offset term.
--     * Slot: L Description: Effective magnetic length [m].
-- # Class: MagneticElement Description: Magnetic field parameters for a beamline magnet, including multipole components, field integrals, and geometric edge parameters.
--     * Slot: id
--     * Slot: order Description: Principal multipole order (0 = dipole, 1 = quad, ?).
--     * Slot: skew Description: Whether the magnet is rotated 45? to produce a skew field component.
--     * Slot: length Description: Magnetic (effective) length [m].
--     * Slot: settle_time Description: Power-supply settle time after a change [s].
--     * Slot: gap Description: Full gap between pole faces [m].
--     * Slot: bore Description: Magnet bore radius [m].
--     * Slot: plane Description: Principal bending / focusing plane (``Horizontal``, ``Vertical``, or ``Combined``).
--     * Slot: width Description: Physical width of the magnet in the bending plane [m].
--     * Slot: tilt Description: Global tilt about the beam axis [rad].
--     * Slot: edge_field_integral Description: Enge fringe-field integral parameter (dimensionless), used as the single combined value by codes that only support one edge focussing keyword. Unset (None) by default. If given, it also becomes the default for any of edge_field_integral_entrance/edge_field_integral_exit that are themselves not given (see MagneticElement.resolve_edge_field_integrals).
--     * Slot: edge_field_integral_entrance Description: Fringe-field integral for entrance-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: edge_field_integral_exit Description: Fringe-field integral for exit-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: exit_gap Description: Full gap between pole faces at the exit face [m]. Absent means the same as ``gap``. See ``edge_field_integral_exit``.
--     * Slot: fringe_k0 Description: Hwang-Lee fringe-field integral K0 (dimensionless; PRAB 18, 122401, eqs. 28-34), both faces. Absent means a tanh profile's value. K2 is ``edge_field_integral``.
--     * Slot: fringe_k1 Description: Hwang-Lee fringe-field integral K1; see ``fringe_k0``.
--     * Slot: fringe_k3 Description: Hwang-Lee fringe-field integral K3; see ``fringe_k0``.
--     * Slot: fringe_k4 Description: Hwang-Lee fringe-field integral K4; see ``fringe_k0``.
--     * Slot: fringe_k5 Description: Hwang-Lee fringe-field integral K5; see ``fringe_k0``.
--     * Slot: fringe_k6 Description: Hwang-Lee fringe-field integral K6; see ``fringe_k0``.
--     * Slot: fringe_field_coefficient Description: Coefficient controlling the fringe-field roll-off rate.
--     * Slot: gradient Description: Peak field gradient [T/m] (quads) or peak field [T] (dipoles).
--     * Slot: angle Description: Integrated bending angle [rad]. Dipoles only. Part of the data model (lattice YAML may set it), but derived from multipoles.K0L rather than stored.
--     * Slot: multipoles_id Description: Integrated multipole field components.
--     * Slot: systematic_multipoles_id Description: Systematic (design) multipole errors at the reference radius.
--     * Slot: random_multipoles_id Description: Random multipole errors at the reference radius.
--     * Slot: field_integral_coefficients_id Description: Polynomial calibration of integrated field vs. current.
--     * Slot: linear_saturation_coefficients_id Description: Bi-linear saturation calibration.
--     * Slot: entrance_edge_angle_id Description: Fringe-field entrance edge angle [rad].
--     * Slot: exit_edge_angle_id Description: Fringe-field exit edge angle [rad].
-- # Class: DegaussableElement Description: Degaussing (demagnetisation cycle) parameters for magnets that require a field-reset procedure.
--     * Slot: id
--     * Slot: tolerance Description: Current tolerance band during the degauss cycle [A].
--     * Slot: steps Description: Number of degauss steps per half-cycle.
-- # Class: RFCavity Description: Accelerating RF cavity.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: cavity_id Description: RF structure parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: RFDeflectingCavity Description: Transverse-deflecting (streak) RF cavity.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: cavity_id Description: RF structure parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: CrabCavity Description: Transverse-deflecting crab cavity for crossing-angle compensation.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: cavity_id Description: Crab-cavity RF structure parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Wakefield Description: Passive wakefield structure (dielectric, corrugated, etc.).
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: cavity_id Description: Wakefield structure parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: LowLevelRF Description: Low-level RF (LLRF) controller.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: llrf_id Description: LLRF parameters.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: RFModulator Description: RF modulator (klystron driver) element.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: modulator_id Description: Modulator parameters.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: RFProtection Description: RF protection system element.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: protection_id Description: RF protection parameters.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: RFHeartbeat Description: RF timing heartbeat / signal-monitor element.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: heartbeat_id Description: RF heartbeat parameters.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: PID Description: Proportional-integral-derivative (PID) feedback controller.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: pid_id Description: PID gain parameters.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: RFCavityElement Description: RF cavity accelerating-structure parameters.
--     * Slot: id
--     * Slot: cell_length Description: Length of a single cell [m].
--     * Slot: coupling_cell_length Description: Length of the coupling cell [m].
--     * Slot: design_gamma Description: Design Lorentz factor.
--     * Slot: design_power Description: Design peak power [W].
--     * Slot: frequency Description: Operating frequency [Hz].
--     * Slot: n_cells Description: Number of cells.
--     * Slot: crest Description: On-crest phase offset providing maximum energy gain [deg].
--     * Slot: phase Description: Operating phase offset [deg].
--     * Slot: shunt_impedance Description: Shunt impedance [M?/m].
--     * Slot: mode_numerator Description: Mode fraction numerator.
--     * Slot: mode_denominator Description: Mode fraction denominator.
--     * Slot: structure_type Description: RF structure type (e.g., ``SW`` standing-wave, ``TW`` travelling-wave).
--     * Slot: attenuation_constant Description: Attenuation constant ? of a travelling-wave structure [Np/m].
-- # Class: WakefieldElement Description: Passive wakefield structure parameters.
--     * Slot: id
--     * Slot: cell_length Description: Length of a single cell [m].
--     * Slot: n_cells Description: Number of cells.
--     * Slot: coupling_cell_length Description: Length of the coupling cell [m].
-- # Class: RFDeflectingCavityElement Description: Transverse-deflecting RF cavity parameters -- a subset of RFCavityElement for streak-mode operation.
--     * Slot: id
--     * Slot: cell_length Description: Length of a single cell [m].
--     * Slot: coupling_cell_length Description: Length of the coupling cell [m].
--     * Slot: crest Description: On-crest phase offset providing maximum energy gain [deg].
--     * Slot: design_gamma Description: Design Lorentz factor.
--     * Slot: design_power Description: Design peak power [W].
--     * Slot: frequency Description: Operating frequency [Hz].
--     * Slot: n_cells Description: Number of cells.
--     * Slot: phase Description: Operating phase offset [deg].
--     * Slot: shunt_impedance Description: Shunt impedance [M?/m].
--     * Slot: mode_numerator Description: Mode fraction numerator.
--     * Slot: mode_denominator Description: Mode fraction denominator.
-- # Class: PIDElement Description: PID feedback-controller parameters.
--     * Slot: id
--     * Slot: Kp Description: Proportional gain.
--     * Slot: Ki Description: Integral gain.
--     * Slot: Kd Description: Derivative gain.
--     * Slot: forward_channel Description: Forward channel index.
--     * Slot: probe_channel Description: Probe channel index.
--     * Slot: enable Description: Enable command/value.
--     * Slot: disable Description: Disable command/value.
--     * Slot: phase_range_id Description: Phase tuning range.
--     * Slot: phase_weight_range_id Description: Phase weighting range.
-- # Class: PIDPhaseRange Description: Numeric min/max range for PID phase control.
--     * Slot: id
--     * Slot: min Description: Minimum value.
--     * Slot: max Description: Maximum value.
-- # Class: PIDWeightRange Description: Numeric min/max range for PID phase weighting.
--     * Slot: id
--     * Slot: min Description: Minimum value.
--     * Slot: max Description: Maximum value.
-- # Class: Trace Description: LLRF trace metadata.
--     * Slot: id
--     * Slot: data_size Description: Number of points in a trace.
--     * Slot: data_count Description: Number of one-record trace entries.
--     * Slot: data_chunk_size Description: Chunk size for one-record traces.
--     * Slot: number_of_start_zeros Description: Number of leading zeros in a trace.
-- # Class: ChannelNames Description: Names for LLRF channels 1..8.
--     * Slot: id
--     * Slot: ch1
--     * Slot: ch2
--     * Slot: ch3
--     * Slot: ch4
--     * Slot: ch5
--     * Slot: ch6
--     * Slot: ch7
--     * Slot: ch8
-- # Class: LLRFTiming Description: Start/end window timing definition.
--     * Slot: id
--     * Slot: start Description: Start time.
--     * Slot: end Description: End time.
-- # Class: LLRFTimings Description: Collection of timing windows for key LLRF channels.
--     * Slot: id
--     * Slot: klystron_forward_id Description: Timing for klystron forward power.
--     * Slot: klystron_reverse_id Description: Timing for klystron reverse power.
--     * Slot: cavity_forward_id Description: Timing for cavity forward power.
--     * Slot: cavity_reverse_id Description: Timing for cavity reverse power.
--     * Slot: cavity_probe_id Description: Timing for cavity probe.
-- # Class: LowLevelRFElement Description: Low-level RF (LLRF) system parameters.
--     * Slot: id
--     * Slot: max_amplitude Description: Maximum allowed amplitude.
--     * Slot: crest_phase Description: Cavity crest phase.
--     * Slot: trace_id Description: Trace metadata.
--     * Slot: channel_names_id Description: Channel labels.
--     * Slot: timings_id Description: Timing windows for LLRF channels.
-- # Class: RFModulatorElement Description: RF modulator (klystron driver) parameters.
--     * Slot: id
-- # Class: RFProtectionElement Description: RF protection system parameters.
--     * Slot: id
--     * Slot: prot_type Description: Protection system type.
-- # Class: RFHeartbeatElement Description: RF heartbeat / timing-monitor element parameters.
--     * Slot: id
-- # Class: Diagnostic Description: Base class for all beam-diagnostic instruments.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: diagnostic_id Description: Instrument-specific diagnostic parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: BeamPositionMonitor Description: Beam-position monitor (BPM).
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: diagnostic_id Description: Instrument-specific diagnostic parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: BeamArrivalMonitor Description: Beam-arrival-time monitor (BAM).
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: diagnostic_id Description: Instrument-specific diagnostic parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: BunchLengthMonitor Description: Bunch-length monitor (BLM / CDR detector).
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: diagnostic_id Description: Instrument-specific diagnostic parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Camera Description: Camera-based beam-profile monitor.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: diagnostic_id Description: Instrument-specific diagnostic parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Screen Description: Scintillator or OTR screen with an associated camera.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: diagnostic_id Description: Instrument-specific diagnostic parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: WireScanner Description: Wire scanner: thin wires stepped through the beam to measure its transverse profile. Not to be confused with ``Wire``, the current-carrying beam-beam compensation element.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: diagnostic_id Description: Instrument-specific diagnostic parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: ChargeDiagnostic Description: Base class for charge-measurement diagnostics.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: diagnostic_id Description: Instrument-specific diagnostic parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: WallCurrentMonitor Description: Wall-current monitor (WCM) for non-destructive charge measurement.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: diagnostic_id Description: Instrument-specific diagnostic parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: FaradayCupMonitor Description: Faraday cup for destructive charge measurement.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: diagnostic_id Description: Instrument-specific diagnostic parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: IntegratedCurrentTransformer Description: Integrated current transformer (ICT) for non-destructive single-shot charge measurement.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: diagnostic_id Description: Instrument-specific diagnostic parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: PhotonMonitor Description: Photon intensity monitor.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: diagnostic_id Description: Instrument-specific diagnostic parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: DiagnosticElement Description: Base class for diagnostic instrument sub-models.  Concrete sub-models extend this with instrument-specific fields.
--     * Slot: id
-- # Class: BPMDiagnosticElement Description: Beam-position monitor (BPM) diagnostic data.
--     * Slot: id
--     * Slot: type Description: BPM type (e.g., ``Stripline``, ``Cavity``, ``Button``). Accepted in YAML as ``bpm_type``.
-- # Class: BAMDiagnosticElement Description: Beam-arrival monitor (BAM) diagnostic data.
--     * Slot: id
--     * Slot: type Description: BAM type. Accepted in YAML as ``bam_type``.
-- # Class: PhotonIntensityMonitorDiagnostic Description: Photon intensity monitor diagnostic data.
--     * Slot: id
--     * Slot: type Description: Photon intensity monitor type. Accepted in YAML as ``intensity_monitor_type``.
--     * Slot: intensity Description: Measured photon intensity.
-- # Class: BLMDiagnosticElement Description: Bunch-length monitor (BLM) diagnostic data.
--     * Slot: id
--     * Slot: type Description: BLM type (e.g., ``CDR``). Accepted in YAML as ``blm_type``.
-- # Class: WireScannerDiagnosticElement Description: Intercepting wire-scanner diagnostic: a thin wire swept through the beam to measure its transverse profile. Distinct from a Wire element, which carries a current to act on the beam rather than to intercept it.
--     * Slot: id
--     * Slot: wire_diameter Description: Diameter of the scanning wire [m].
--     * Slot: wire_length Description: Length of the scanning wire [m].
-- # Class: ScreenDiagnosticElement Description: Scintillator or OTR screen diagnostic data.
--     * Slot: id
--     * Slot: type Description: Screen type (e.g., ``OTR``, ``YAG``).
--     * Slot: has_camera Description: Whether the screen has an associated camera.
--     * Slot: camera_name Description: Name of the associated camera element.
-- # Class: ChargeDiagnosticElement Description: Charge-measurement diagnostic data (base for ICT, FCM, WCM).
--     * Slot: id
--     * Slot: type Description: Charge-diagnostic type. Accepted in YAML as ``charge_type``.
-- # Class: CameraPixelResultsIndices Description: Indices into camera pixel-analysis result arrays.
--     * Slot: id
--     * Slot: x Description: Beam centroid index in x.
--     * Slot: y Description: Beam centroid index in y.
--     * Slot: x_sigma Description: Beam sigma index in x.
--     * Slot: y_sigma Description: Beam sigma index in y.
--     * Slot: covariance Description: Beam covariance index.
-- # Class: CameraPixelResultsNames Description: Names of camera pixel-analysis result arrays.
--     * Slot: id
--     * Slot: x Description: Beam centroid name in x.
--     * Slot: y Description: Beam centroid name in y.
--     * Slot: x_sigma Description: Beam sigma name in x.
--     * Slot: y_sigma Description: Beam sigma name in y.
--     * Slot: covariance Description: Beam covariance name.
-- # Class: CameraMask Description: Camera analysis mask parameters.
--     * Slot: id
--     * Slot: use_maximum_values Description: If True, use maximum mask radius constraints.
-- # Class: CameraSensor Description: Camera sensor hardware configuration.
--     * Slot: id
--     * Slot: x_pixels Description: Raw sensor pixel count in x.
--     * Slot: y_pixels Description: Raw sensor pixel count in y.
--     * Slot: x_scale_factor Description: Pixel binning factor in x.
--     * Slot: y_scale_factor Description: Pixel binning factor in y.
--     * Slot: beam_pixel_average Description: Average pixel value for beam detection.
--     * Slot: x_pixels_to_mm Description: Pixel-to-mm scale factor in x.
--     * Slot: y_pixels_to_mm Description: Pixel-to-mm scale factor in y.
--     * Slot: bit_depth Description: Camera bit depth.
-- # Class: CameraDiagnosticElement Description: Camera diagnostic data, including sensor parameters, analysis mask, and pixel-to-mm scale factors.
--     * Slot: id
--     * Slot: type Description: Camera type / model string (e.g., ``PCO``, ``Manta``). Accepted in YAML as ``CAM_TYPE``.
--     * Slot: x_pixels Description: Image width reported by the control system [pix].
--     * Slot: y_pixels Description: Image height reported by the control system [pix].
--     * Slot: rotation Description: Camera rotation relative to the screen plane [deg].
--     * Slot: flipped_horizontally Description: True if the image is mirrored left-right.
--     * Slot: flipped_vertically Description: True if the image is mirrored top-bottom.
--     * Slot: screen_name Description: Name of the screen element to which this camera is attached.
--     * Slot: has_led Description: True if the camera mount includes an LED backlight.
--     * Slot: pixel_results_indices_id Description: Indices of pixel analysis result arrays.
--     * Slot: pixel_results_names_id Description: Names of pixel analysis result arrays.
--     * Slot: mask_id Description: Camera analysis mask configuration.
--     * Slot: sensor_id Description: Camera sensor hardware configuration.
-- # Class: Plasma Description: Plasma-accelerator stage, driven either by the laser defined in ``laser`` or, if there is none, by the incoming particle beam.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: plasma_id Description: Plasma channel parameters.
--     * Slot: laser_id Description: Laser driving the plasma stage. Leave unset for a beam-driven stage, where the driver is part of the incoming beam.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: PlasmaLens Description: Active plasma lens: a discharge capillary whose current produces an azimuthal magnetic field that focuses the beam in both planes.
--     * Slot: focusing_strength Description: Focusing gradient of the lens field [T/m].
--     * Slot: wakefields Description: Whether the plasma wakefields excited by the beam in the capillary are also modelled; needs ``plasma.density`` and the grid settings in ``simulation``.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: plasma_id Description: Capillary plasma, used only when ``wakefields`` is True.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: LaserEnergyMeter Description: Laser pulse-energy diagnostic (photodiode / pyroelectric).
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: laser_id Description: Energy-meter instrument parameters.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: LaserHalfWavePlate Description: Half-wave plate for laser polarisation rotation.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: laser_id Description: Half-wave plate parameters.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: LaserMirror Description: Laser steering or focusing mirror.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: laser_id Description: Mirror steering parameters.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: LaserMirrorElement Description: Mirror steering parameters for a laser mirror.
--     * Slot: id
--     * Slot: step_max Description: Maximum step size for mirror adjustment.
--     * Slot: vertical_channel Description: Vertical control channel index.
--     * Slot: horizontal_channel Description: Horizontal control channel index.
--     * Slot: sense_id Description: Mirror sense/interlock configuration.
-- # Class: LaserMirrorSense Description: Mirror sense switch values.
--     * Slot: id
--     * Slot: left Description: Left sense value.
--     * Slot: right Description: Right sense value.
--     * Slot: up Description: Up sense value.
--     * Slot: down Description: Down sense value.
-- # Class: LaserAttenuator Description: Laser power attenuator (waveplate + polariser combination).
--     * Slot: maximum Description: Maximum attenuation angle [deg].
--     * Slot: minimum Description: Minimum attenuation angle [deg].
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: LaserElement Description: Laser-beam parameters (wavelength, pulse energy, profile, etc.) for a laser element or laser-driven plasma stage.
--     * Slot: id
--     * Slot: role Description: Whether the laser drives the wake or only injects electrons into a wake driven by the beam.
--     * Slot: a0 Description: Peak normalised vector potential. When set it is used as-is; otherwise it is derived from pulse_energy, waist and pulse_duration_fwhm assuming a Gaussian pulse.
--     * Slot: initial_position Description: Initial longitudinal position of the laser pulse centre [m], in the co-moving frame in which the bunch centroid (or reference particle) sits at zero.
--     * Slot: waist Description: Laser beam waist (1/e^2 radius) [m].
--     * Slot: wavelength Description: Laser wavelength [m].
--     * Slot: pulse_energy Description: Laser pulse energy [J].
--     * Slot: pulse_duration_fwhm Description: Pulse duration at FWHM [s].
--     * Slot: field_definition Description: Path to a field-map file giving the laser's time profile: a LaserTimeProfile field map with columns t [s], relative to the bunch centroid (positive towards the tail), and Ex, the field envelope in any units. When set it replaces the Gaussian pulse_duration_fwhm, and pulse_energy is the integral of the power over the profile.
--     * Slot: focal_position Description: Focal (waist) position at the start, in the same frame as initial_position [m].
--     * Slot: cep_phase Description: Carrier-envelope phase [rad].
--     * Slot: polarization Description: Laser polarization state. Codes that model the laser envelope (Wake-T) scale the ponderomotive force by it, so it must be set; linear unless stated otherwise.
--     * Slot: profile_type Description: Transverse intensity profile model.
--     * Slot: laguerre_polynomial_order_p Description: Radial Laguerre-Gaussian mode index p (for ``profile_type = laguerre-gaussian``).
--     * Slot: laguerre_polynomial_order_m Description: Azimuthal order of Laguerre-Gaussian polynomial mode (for ``profile_type = laguerre-gaussian``).
--     * Slot: flatness Description: Flatness order N of a flattened-Gaussian profile (for ``profile_type = flattened-gaussian``).
--     * Slot: propagation_direction Description: Laser propagation direction; +1 means laser  and particles co-propagate, -1 means they counter-propagate.
--     * Slot: polarization_angle Description: Laser polarization angle with respect to the x-axis.
--     * Slot: temporal_chirp_2nd_order Description: The amount of temporal chirp, at focus (in the lab frame).
--     * Slot: collision_angle Description: Angle between the particle beam's direction and the laser's axis, for a laser colliding with the beam at its focus [rad]: 0 is head-on (counter-propagating).
-- # Class: LaserEnergyMeterElement Description: Laser energy-meter sub-model (no additional fields).
--     * Slot: id
-- # Class: LaserHalfWavePlateElement Description: Half-wave plate sub-model (no additional fields).
--     * Slot: id
-- # Class: PlasmaElement Description: Plasma parameters for a laser- or beam-driven plasma stage or plasma lens.
--     * Slot: id
--     * Slot: density Description: Plasma (electron) number density [m^-^3].
--     * Slot: species Description: Plasma species name (e.g., ``electron``).
--     * Slot: ramp_up Description: Entrance density-ramp length [m].
--     * Slot: plateau Description: Flat-top plateau length [m].
--     * Slot: ramp_down Description: Exit density-ramp length [m].
--     * Slot: ramp_decay_length Description: Exponential decay length of the density ramp [m].
--     * Slot: density_profile Description: If True, use the longitudinal profile chosen by density_profile_type; if False, the density is uniform along the stage. Either way it is multiplied by any parabolic channel.
--     * Slot: density_profile_start Description: Longitudinal position at which the density profile begins [m]. ramp_up, plateau and ramp_down are measured from here, and the density is zero upstream of it.
--     * Slot: density_profile_type Description: Shape of the longitudinal density profile used when density_profile is True. ``decaying`` is a 1/(1 + dz/ramp_decay_length)^2 ramp either side of the plateau; ``linear`` ramps linearly over ramp_up and ramp_down; ``tabulated`` interpolates density_profile_positions against density_profile_values; ``custom`` calls density_profile_function.
--     * Slot: density_profile_function Description: Dotted path to a callable ``f(z, r) -> relative density``, written as ``package.module:function`` or ``package.module.function``. Used when density_profile_type is ``custom``.
--     * Slot: parabolic_coefficient Description: Parabolic coefficient of a transverse density channel [m^-^2]. The longitudinal profile is multiplied by ``1 + parabolic_coefficient * r^2``.
--     * Slot: temperature Description: Initial temperature of the plasma species [eV], assumed isotropic and Maxwellian. Zero means a cold plasma, which is the usual assumption for a laser-wakefield stage; a finite value matters where the initial momentum spread competes with the wake, as in a plasma lens or a low-amplitude wake.
--     * Slot: ionizable Description: Whether a further, ionizable species is present alongside the plasma defined above, with electrons freed from it by the driver field as the stage is tracked. This is what makes ionization injection possible; the plasma above is then the pre-ionized background, and may have zero density if the whole gas is to be ionized by the driver. Only PIC codes that model ionization use it.
--     * Slot: ionization_element Description: Atomic symbol of the ionizable species, e.g. ``N`` or ``He`` (not ``Nitrogen``). Required when ionizable is True.
--     * Slot: ionization_density Description: Number density of the ionizable species [m^-^3], counting atoms rather than electrons. Defaults to density. A dopant is typically a small fraction of the background.
--     * Slot: ionization_initial_level Description: Ionization level the atoms start at; 0 for a neutral atom. Starting part-way up avoids spending macroparticles on levels the driver ionizes far ahead of the wake, as with the first five levels of nitrogen.
--     * Slot: ionization_max_level Description: Highest ionization level the atoms may reach. Defaults to the physical limit for the element.
-- # Class: DipoleMagnet
--     * Slot: id
--     * Slot: order Description: Principal multipole order (0 = dipole, 1 = quad, ?).
--     * Slot: skew Description: Whether the magnet is rotated 45? to produce a skew field component.
--     * Slot: length Description: Magnetic (effective) length [m].
--     * Slot: settle_time Description: Power-supply settle time after a change [s].
--     * Slot: gap Description: Full gap between pole faces [m].
--     * Slot: bore Description: Magnet bore radius [m].
--     * Slot: plane Description: Principal bending / focusing plane (``Horizontal``, ``Vertical``, or ``Combined``).
--     * Slot: width Description: Physical width of the magnet in the bending plane [m].
--     * Slot: tilt Description: Global tilt about the beam axis [rad].
--     * Slot: edge_field_integral Description: Enge fringe-field integral parameter (dimensionless), used as the single combined value by codes that only support one edge focussing keyword. Unset (None) by default. If given, it also becomes the default for any of edge_field_integral_entrance/edge_field_integral_exit that are themselves not given (see MagneticElement.resolve_edge_field_integrals).
--     * Slot: edge_field_integral_entrance Description: Fringe-field integral for entrance-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: edge_field_integral_exit Description: Fringe-field integral for exit-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: exit_gap Description: Full gap between pole faces at the exit face [m]. Absent means the same as ``gap``. See ``edge_field_integral_exit``.
--     * Slot: fringe_k0 Description: Hwang-Lee fringe-field integral K0 (dimensionless; PRAB 18, 122401, eqs. 28-34), both faces. Absent means a tanh profile's value. K2 is ``edge_field_integral``.
--     * Slot: fringe_k1 Description: Hwang-Lee fringe-field integral K1; see ``fringe_k0``.
--     * Slot: fringe_k3 Description: Hwang-Lee fringe-field integral K3; see ``fringe_k0``.
--     * Slot: fringe_k4 Description: Hwang-Lee fringe-field integral K4; see ``fringe_k0``.
--     * Slot: fringe_k5 Description: Hwang-Lee fringe-field integral K5; see ``fringe_k0``.
--     * Slot: fringe_k6 Description: Hwang-Lee fringe-field integral K6; see ``fringe_k0``.
--     * Slot: fringe_field_coefficient Description: Coefficient controlling the fringe-field roll-off rate.
--     * Slot: gradient Description: Peak field gradient [T/m] (quads) or peak field [T] (dipoles).
--     * Slot: angle Description: Integrated bending angle [rad]. Dipoles only. Part of the data model (lattice YAML may set it), but derived from multipoles.K0L rather than stored.
--     * Slot: multipoles_id Description: Integrated multipole field components.
--     * Slot: systematic_multipoles_id Description: Systematic (design) multipole errors at the reference radius.
--     * Slot: random_multipoles_id Description: Random multipole errors at the reference radius.
--     * Slot: field_integral_coefficients_id Description: Polynomial calibration of integrated field vs. current.
--     * Slot: linear_saturation_coefficients_id Description: Bi-linear saturation calibration.
--     * Slot: entrance_edge_angle_id Description: Fringe-field entrance edge angle [rad].
--     * Slot: exit_edge_angle_id Description: Fringe-field exit edge angle [rad].
-- # Class: Dipole
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: magnetic_id Description: Magnetic field parameters.
--     * Slot: degauss_id Description: Degaussing-cycle parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: QuadrupoleMagnet
--     * Slot: id
--     * Slot: order Description: Principal multipole order (0 = dipole, 1 = quad, ?).
--     * Slot: skew Description: Whether the magnet is rotated 45? to produce a skew field component.
--     * Slot: length Description: Magnetic (effective) length [m].
--     * Slot: settle_time Description: Power-supply settle time after a change [s].
--     * Slot: gap Description: Full gap between pole faces [m].
--     * Slot: bore Description: Magnet bore radius [m].
--     * Slot: plane Description: Principal bending / focusing plane (``Horizontal``, ``Vertical``, or ``Combined``).
--     * Slot: width Description: Physical width of the magnet in the bending plane [m].
--     * Slot: tilt Description: Global tilt about the beam axis [rad].
--     * Slot: edge_field_integral Description: Enge fringe-field integral parameter (dimensionless), used as the single combined value by codes that only support one edge focussing keyword. Unset (None) by default. If given, it also becomes the default for any of edge_field_integral_entrance/edge_field_integral_exit that are themselves not given (see MagneticElement.resolve_edge_field_integrals).
--     * Slot: edge_field_integral_entrance Description: Fringe-field integral for entrance-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: edge_field_integral_exit Description: Fringe-field integral for exit-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: exit_gap Description: Full gap between pole faces at the exit face [m]. Absent means the same as ``gap``. See ``edge_field_integral_exit``.
--     * Slot: fringe_k0 Description: Hwang-Lee fringe-field integral K0 (dimensionless; PRAB 18, 122401, eqs. 28-34), both faces. Absent means a tanh profile's value. K2 is ``edge_field_integral``.
--     * Slot: fringe_k1 Description: Hwang-Lee fringe-field integral K1; see ``fringe_k0``.
--     * Slot: fringe_k3 Description: Hwang-Lee fringe-field integral K3; see ``fringe_k0``.
--     * Slot: fringe_k4 Description: Hwang-Lee fringe-field integral K4; see ``fringe_k0``.
--     * Slot: fringe_k5 Description: Hwang-Lee fringe-field integral K5; see ``fringe_k0``.
--     * Slot: fringe_k6 Description: Hwang-Lee fringe-field integral K6; see ``fringe_k0``.
--     * Slot: fringe_field_coefficient Description: Coefficient controlling the fringe-field roll-off rate.
--     * Slot: gradient Description: Peak field gradient [T/m] (quads) or peak field [T] (dipoles).
--     * Slot: angle Description: Integrated bending angle [rad]. Dipoles only. Part of the data model (lattice YAML may set it), but derived from multipoles.K0L rather than stored.
--     * Slot: multipoles_id Description: Integrated multipole field components.
--     * Slot: systematic_multipoles_id Description: Systematic (design) multipole errors at the reference radius.
--     * Slot: random_multipoles_id Description: Random multipole errors at the reference radius.
--     * Slot: field_integral_coefficients_id Description: Polynomial calibration of integrated field vs. current.
--     * Slot: linear_saturation_coefficients_id Description: Bi-linear saturation calibration.
--     * Slot: entrance_edge_angle_id Description: Fringe-field entrance edge angle [rad].
--     * Slot: exit_edge_angle_id Description: Fringe-field exit edge angle [rad].
-- # Class: Quadrupole
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: magnetic_id Description: Magnetic field parameters.
--     * Slot: degauss_id Description: Degaussing-cycle parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: SextupoleMagnet Description: Sextupole magnet field, principal multipole order 2.
--     * Slot: id
--     * Slot: order Description: Principal multipole order (0 = dipole, 1 = quad, ?).
--     * Slot: skew Description: Whether the magnet is rotated 45? to produce a skew field component.
--     * Slot: length Description: Magnetic (effective) length [m].
--     * Slot: settle_time Description: Power-supply settle time after a change [s].
--     * Slot: gap Description: Full gap between pole faces [m].
--     * Slot: bore Description: Magnet bore radius [m].
--     * Slot: plane Description: Principal bending / focusing plane (``Horizontal``, ``Vertical``, or ``Combined``).
--     * Slot: width Description: Physical width of the magnet in the bending plane [m].
--     * Slot: tilt Description: Global tilt about the beam axis [rad].
--     * Slot: edge_field_integral Description: Enge fringe-field integral parameter (dimensionless), used as the single combined value by codes that only support one edge focussing keyword. Unset (None) by default. If given, it also becomes the default for any of edge_field_integral_entrance/edge_field_integral_exit that are themselves not given (see MagneticElement.resolve_edge_field_integrals).
--     * Slot: edge_field_integral_entrance Description: Fringe-field integral for entrance-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: edge_field_integral_exit Description: Fringe-field integral for exit-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: exit_gap Description: Full gap between pole faces at the exit face [m]. Absent means the same as ``gap``. See ``edge_field_integral_exit``.
--     * Slot: fringe_k0 Description: Hwang-Lee fringe-field integral K0 (dimensionless; PRAB 18, 122401, eqs. 28-34), both faces. Absent means a tanh profile's value. K2 is ``edge_field_integral``.
--     * Slot: fringe_k1 Description: Hwang-Lee fringe-field integral K1; see ``fringe_k0``.
--     * Slot: fringe_k3 Description: Hwang-Lee fringe-field integral K3; see ``fringe_k0``.
--     * Slot: fringe_k4 Description: Hwang-Lee fringe-field integral K4; see ``fringe_k0``.
--     * Slot: fringe_k5 Description: Hwang-Lee fringe-field integral K5; see ``fringe_k0``.
--     * Slot: fringe_k6 Description: Hwang-Lee fringe-field integral K6; see ``fringe_k0``.
--     * Slot: fringe_field_coefficient Description: Coefficient controlling the fringe-field roll-off rate.
--     * Slot: gradient Description: Peak field gradient [T/m] (quads) or peak field [T] (dipoles).
--     * Slot: angle Description: Integrated bending angle [rad]. Dipoles only. Part of the data model (lattice YAML may set it), but derived from multipoles.K0L rather than stored.
--     * Slot: multipoles_id Description: Integrated multipole field components.
--     * Slot: systematic_multipoles_id Description: Systematic (design) multipole errors at the reference radius.
--     * Slot: random_multipoles_id Description: Random multipole errors at the reference radius.
--     * Slot: field_integral_coefficients_id Description: Polynomial calibration of integrated field vs. current.
--     * Slot: linear_saturation_coefficients_id Description: Bi-linear saturation calibration.
--     * Slot: entrance_edge_angle_id Description: Fringe-field entrance edge angle [rad].
--     * Slot: exit_edge_angle_id Description: Fringe-field exit edge angle [rad].
-- # Class: Sextupole Description: Sextupole chromaticity-correction magnet.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: magnetic_id Description: Magnetic field parameters.
--     * Slot: degauss_id Description: Degaussing-cycle parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: OctupoleMagnet Description: Octupole magnet field, principal multipole order 3.
--     * Slot: id
--     * Slot: order Description: Principal multipole order (0 = dipole, 1 = quad, ?).
--     * Slot: skew Description: Whether the magnet is rotated 45? to produce a skew field component.
--     * Slot: length Description: Magnetic (effective) length [m].
--     * Slot: settle_time Description: Power-supply settle time after a change [s].
--     * Slot: gap Description: Full gap between pole faces [m].
--     * Slot: bore Description: Magnet bore radius [m].
--     * Slot: plane Description: Principal bending / focusing plane (``Horizontal``, ``Vertical``, or ``Combined``).
--     * Slot: width Description: Physical width of the magnet in the bending plane [m].
--     * Slot: tilt Description: Global tilt about the beam axis [rad].
--     * Slot: edge_field_integral Description: Enge fringe-field integral parameter (dimensionless), used as the single combined value by codes that only support one edge focussing keyword. Unset (None) by default. If given, it also becomes the default for any of edge_field_integral_entrance/edge_field_integral_exit that are themselves not given (see MagneticElement.resolve_edge_field_integrals).
--     * Slot: edge_field_integral_entrance Description: Fringe-field integral for entrance-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: edge_field_integral_exit Description: Fringe-field integral for exit-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: exit_gap Description: Full gap between pole faces at the exit face [m]. Absent means the same as ``gap``. See ``edge_field_integral_exit``.
--     * Slot: fringe_k0 Description: Hwang-Lee fringe-field integral K0 (dimensionless; PRAB 18, 122401, eqs. 28-34), both faces. Absent means a tanh profile's value. K2 is ``edge_field_integral``.
--     * Slot: fringe_k1 Description: Hwang-Lee fringe-field integral K1; see ``fringe_k0``.
--     * Slot: fringe_k3 Description: Hwang-Lee fringe-field integral K3; see ``fringe_k0``.
--     * Slot: fringe_k4 Description: Hwang-Lee fringe-field integral K4; see ``fringe_k0``.
--     * Slot: fringe_k5 Description: Hwang-Lee fringe-field integral K5; see ``fringe_k0``.
--     * Slot: fringe_k6 Description: Hwang-Lee fringe-field integral K6; see ``fringe_k0``.
--     * Slot: fringe_field_coefficient Description: Coefficient controlling the fringe-field roll-off rate.
--     * Slot: gradient Description: Peak field gradient [T/m] (quads) or peak field [T] (dipoles).
--     * Slot: angle Description: Integrated bending angle [rad]. Dipoles only. Part of the data model (lattice YAML may set it), but derived from multipoles.K0L rather than stored.
--     * Slot: multipoles_id Description: Integrated multipole field components.
--     * Slot: systematic_multipoles_id Description: Systematic (design) multipole errors at the reference radius.
--     * Slot: random_multipoles_id Description: Random multipole errors at the reference radius.
--     * Slot: field_integral_coefficients_id Description: Polynomial calibration of integrated field vs. current.
--     * Slot: linear_saturation_coefficients_id Description: Bi-linear saturation calibration.
--     * Slot: entrance_edge_angle_id Description: Fringe-field entrance edge angle [rad].
--     * Slot: exit_edge_angle_id Description: Fringe-field exit edge angle [rad].
-- # Class: Octupole Description: Octupole magnet.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: magnetic_id Description: Magnetic field parameters.
--     * Slot: degauss_id Description: Degaussing-cycle parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Decapole_Magnet Description: Decapole magnet field, principal multipole order 4.
--     * Slot: id
--     * Slot: order Description: Principal multipole order (0 = dipole, 1 = quad, ?).
--     * Slot: skew Description: Whether the magnet is rotated 45? to produce a skew field component.
--     * Slot: length Description: Magnetic (effective) length [m].
--     * Slot: settle_time Description: Power-supply settle time after a change [s].
--     * Slot: gap Description: Full gap between pole faces [m].
--     * Slot: bore Description: Magnet bore radius [m].
--     * Slot: plane Description: Principal bending / focusing plane (``Horizontal``, ``Vertical``, or ``Combined``).
--     * Slot: width Description: Physical width of the magnet in the bending plane [m].
--     * Slot: tilt Description: Global tilt about the beam axis [rad].
--     * Slot: edge_field_integral Description: Enge fringe-field integral parameter (dimensionless), used as the single combined value by codes that only support one edge focussing keyword. Unset (None) by default. If given, it also becomes the default for any of edge_field_integral_entrance/edge_field_integral_exit that are themselves not given (see MagneticElement.resolve_edge_field_integrals).
--     * Slot: edge_field_integral_entrance Description: Fringe-field integral for entrance-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: edge_field_integral_exit Description: Fringe-field integral for exit-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: exit_gap Description: Full gap between pole faces at the exit face [m]. Absent means the same as ``gap``. See ``edge_field_integral_exit``.
--     * Slot: fringe_k0 Description: Hwang-Lee fringe-field integral K0 (dimensionless; PRAB 18, 122401, eqs. 28-34), both faces. Absent means a tanh profile's value. K2 is ``edge_field_integral``.
--     * Slot: fringe_k1 Description: Hwang-Lee fringe-field integral K1; see ``fringe_k0``.
--     * Slot: fringe_k3 Description: Hwang-Lee fringe-field integral K3; see ``fringe_k0``.
--     * Slot: fringe_k4 Description: Hwang-Lee fringe-field integral K4; see ``fringe_k0``.
--     * Slot: fringe_k5 Description: Hwang-Lee fringe-field integral K5; see ``fringe_k0``.
--     * Slot: fringe_k6 Description: Hwang-Lee fringe-field integral K6; see ``fringe_k0``.
--     * Slot: fringe_field_coefficient Description: Coefficient controlling the fringe-field roll-off rate.
--     * Slot: gradient Description: Peak field gradient [T/m] (quads) or peak field [T] (dipoles).
--     * Slot: angle Description: Integrated bending angle [rad]. Dipoles only. Part of the data model (lattice YAML may set it), but derived from multipoles.K0L rather than stored.
--     * Slot: multipoles_id Description: Integrated multipole field components.
--     * Slot: systematic_multipoles_id Description: Systematic (design) multipole errors at the reference radius.
--     * Slot: random_multipoles_id Description: Random multipole errors at the reference radius.
--     * Slot: field_integral_coefficients_id Description: Polynomial calibration of integrated field vs. current.
--     * Slot: linear_saturation_coefficients_id Description: Bi-linear saturation calibration.
--     * Slot: entrance_edge_angle_id Description: Fringe-field entrance edge angle [rad].
--     * Slot: exit_edge_angle_id Description: Fringe-field exit edge angle [rad].
-- # Class: Decapole Description: Decapole magnet.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: magnetic_id Description: Magnetic field parameters.
--     * Slot: degauss_id Description: Degaussing-cycle parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Corrector_Magnet Description: Steering-corrector field. A dipole magnet whose order-0 multipole is addressed by beam plane: the normal component is the horizontal kick and the skew component is the vertical kick. Inherits from  DipoleMagnet / MagneticElement.
--     * Slot: id
--     * Slot: horizontal_kick Description: Horizontal deflection [rad]. May be a functional expression. Derived from multipoles.K0L.normal.
--     * Slot: vertical_kick Description: Vertical deflection [rad]. May be a functional expression. Derived from multipoles.K0L.skew.
--     * Slot: order Description: Principal multipole order (0 = dipole, 1 = quad, ?).
--     * Slot: skew Description: Whether the magnet is rotated 45? to produce a skew field component.
--     * Slot: length Description: Magnetic (effective) length [m].
--     * Slot: settle_time Description: Power-supply settle time after a change [s].
--     * Slot: gap Description: Full gap between pole faces [m].
--     * Slot: bore Description: Magnet bore radius [m].
--     * Slot: plane Description: Principal bending / focusing plane (``Horizontal``, ``Vertical``, or ``Combined``).
--     * Slot: width Description: Physical width of the magnet in the bending plane [m].
--     * Slot: tilt Description: Global tilt about the beam axis [rad].
--     * Slot: edge_field_integral Description: Enge fringe-field integral parameter (dimensionless), used as the single combined value by codes that only support one edge focussing keyword. Unset (None) by default. If given, it also becomes the default for any of edge_field_integral_entrance/edge_field_integral_exit that are themselves not given (see MagneticElement.resolve_edge_field_integrals).
--     * Slot: edge_field_integral_entrance Description: Fringe-field integral for entrance-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: edge_field_integral_exit Description: Fringe-field integral for exit-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: exit_gap Description: Full gap between pole faces at the exit face [m]. Absent means the same as ``gap``. See ``edge_field_integral_exit``.
--     * Slot: fringe_k0 Description: Hwang-Lee fringe-field integral K0 (dimensionless; PRAB 18, 122401, eqs. 28-34), both faces. Absent means a tanh profile's value. K2 is ``edge_field_integral``.
--     * Slot: fringe_k1 Description: Hwang-Lee fringe-field integral K1; see ``fringe_k0``.
--     * Slot: fringe_k3 Description: Hwang-Lee fringe-field integral K3; see ``fringe_k0``.
--     * Slot: fringe_k4 Description: Hwang-Lee fringe-field integral K4; see ``fringe_k0``.
--     * Slot: fringe_k5 Description: Hwang-Lee fringe-field integral K5; see ``fringe_k0``.
--     * Slot: fringe_k6 Description: Hwang-Lee fringe-field integral K6; see ``fringe_k0``.
--     * Slot: fringe_field_coefficient Description: Coefficient controlling the fringe-field roll-off rate.
--     * Slot: gradient Description: Peak field gradient [T/m] (quads) or peak field [T] (dipoles).
--     * Slot: angle Description: Integrated bending angle [rad]. Dipoles only. Part of the data model (lattice YAML may set it), but derived from multipoles.K0L rather than stored.
--     * Slot: multipoles_id Description: Integrated multipole field components.
--     * Slot: systematic_multipoles_id Description: Systematic (design) multipole errors at the reference radius.
--     * Slot: random_multipoles_id Description: Random multipole errors at the reference radius.
--     * Slot: field_integral_coefficients_id Description: Polynomial calibration of integrated field vs. current.
--     * Slot: linear_saturation_coefficients_id Description: Bi-linear saturation calibration.
--     * Slot: entrance_edge_angle_id Description: Fringe-field entrance edge angle [rad].
--     * Slot: exit_edge_angle_id Description: Fringe-field exit edge angle [rad].
-- # Class: HorizontalCorrector Description: Horizontal steering corrector.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: magnetic_id Description: Magnetic field parameters.
--     * Slot: degauss_id Description: Degaussing-cycle parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: VerticalCorrector Description: Vertical steering corrector.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: magnetic_id Description: Magnetic field parameters.
--     * Slot: degauss_id Description: Degaussing-cycle parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: CombinedCorrectorMagnet Description: The pair of steering-corrector fields inside one combined corrector.
--     * Slot: id
--     * Slot: horizontal_id Description: Horizontal-plane corrector field, with its own calibration.
--     * Slot: vertical_id Description: Vertical-plane corrector field, with its own calibration.
-- # Class: CombinedCorrector Description: Combined horizontal/vertical steering corrector, naming the two single-plane correctors it stands in for.
--     * Slot: Horizontal_Corrector Description: Name of the horizontal-plane corrector element.
--     * Slot: Vertical_Corrector Description: Name of the vertical-plane corrector element.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: magnetic_id Description: Magnetic field parameters.
--     * Slot: degauss_id Description: Degaussing-cycle parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: SolenoidFields Description: Solenoid integrated axial field components ``S0L``–``S12L`` [T.m].
--     * Slot: id
--     * Slot: S0L Description: Integrated solenoid field, order 0 [T.m].
--     * Slot: S1L Description: Integrated solenoid field, order 1 [T.m].
--     * Slot: S2L Description: Integrated solenoid field, order 2 [T.m].
--     * Slot: S3L Description: Integrated solenoid field, order 3 [T.m].
--     * Slot: S4L Description: Integrated solenoid field, order 4 [T.m].
--     * Slot: S5L Description: Integrated solenoid field, order 5 [T.m].
--     * Slot: S6L Description: Integrated solenoid field, order 6 [T.m].
--     * Slot: S7L Description: Integrated solenoid field, order 7 [T.m].
--     * Slot: S8L Description: Integrated solenoid field, order 8 [T.m].
--     * Slot: S9L Description: Integrated solenoid field, order 9 [T.m].
--     * Slot: S10L Description: Integrated solenoid field, order 10 [T.m].
--     * Slot: S11L Description: Integrated solenoid field, order 11 [T.m].
--     * Slot: S12L Description: Integrated solenoid field, order 12 [T.m].
-- # Class: Solenoid_Magnet Description: Solenoid field model, including systematic and random field errors and the current-to-field calibration.
--     * Slot: id
--     * Slot: length Description: Magnetic length [m].
--     * Slot: tilt Description: Global tilt about the beam axis [rad].
--     * Slot: order Description: Principal solenoid multipole order.
--     * Slot: coil_radius Description: Radius of the coil [m], which sets the length of the fringe fields. Unset means a hard-edge solenoid.
--     * Slot: settle_time Description: Time to wait after a set before the field is stable [s].
--     * Slot: fields_id Description: Nominal integrated axial field components.
--     * Slot: systematic_fields_id Description: Systematic field errors.
--     * Slot: random_fields_id Description: Random field errors.
--     * Slot: field_integral_coefficients_id Description: Polynomial current-to-integrated-field coefficients.
--     * Slot: linear_saturation_coefficients_id Description: Linear-plus-saturation fit of field against current.
-- # Class: Solenoid Description: Solenoid focusing magnet.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: magnetic_id Description: Magnetic field parameters.
--     * Slot: degauss_id Description: Degaussing-cycle parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: CombinedSolenoidQuadrupoleMagnet Description: Combined solenoid and quadrupole magnetic field.
--     * Slot: id
--     * Slot: order Description: Principal multipole order (0 = dipole, 1 = quad, ?).
--     * Slot: skew Description: Whether the magnet is rotated 45? to produce a skew field component.
--     * Slot: length Description: Magnetic (effective) length [m].
--     * Slot: settle_time Description: Power-supply settle time after a change [s].
--     * Slot: gap Description: Full gap between pole faces [m].
--     * Slot: bore Description: Magnet bore radius [m].
--     * Slot: plane Description: Principal bending / focusing plane (``Horizontal``, ``Vertical``, or ``Combined``).
--     * Slot: width Description: Physical width of the magnet in the bending plane [m].
--     * Slot: tilt Description: Global tilt about the beam axis [rad].
--     * Slot: edge_field_integral Description: Enge fringe-field integral parameter (dimensionless), used as the single combined value by codes that only support one edge focussing keyword. Unset (None) by default. If given, it also becomes the default for any of edge_field_integral_entrance/edge_field_integral_exit that are themselves not given (see MagneticElement.resolve_edge_field_integrals).
--     * Slot: edge_field_integral_entrance Description: Fringe-field integral for entrance-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: edge_field_integral_exit Description: Fringe-field integral for exit-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly.
--     * Slot: exit_gap Description: Full gap between pole faces at the exit face [m]. Absent means the same as ``gap``. See ``edge_field_integral_exit``.
--     * Slot: fringe_k0 Description: Hwang-Lee fringe-field integral K0 (dimensionless; PRAB 18, 122401, eqs. 28-34), both faces. Absent means a tanh profile's value. K2 is ``edge_field_integral``.
--     * Slot: fringe_k1 Description: Hwang-Lee fringe-field integral K1; see ``fringe_k0``.
--     * Slot: fringe_k3 Description: Hwang-Lee fringe-field integral K3; see ``fringe_k0``.
--     * Slot: fringe_k4 Description: Hwang-Lee fringe-field integral K4; see ``fringe_k0``.
--     * Slot: fringe_k5 Description: Hwang-Lee fringe-field integral K5; see ``fringe_k0``.
--     * Slot: fringe_k6 Description: Hwang-Lee fringe-field integral K6; see ``fringe_k0``.
--     * Slot: fringe_field_coefficient Description: Coefficient controlling the fringe-field roll-off rate.
--     * Slot: gradient Description: Peak field gradient [T/m] (quads) or peak field [T] (dipoles).
--     * Slot: angle Description: Integrated bending angle [rad]. Dipoles only. Part of the data model (lattice YAML may set it), but derived from multipoles.K0L rather than stored.
--     * Slot: solenoid_fields_id Description: Nominal integrated axial solenoid field components.
--     * Slot: multipoles_id Description: Integrated multipole field components.
--     * Slot: systematic_multipoles_id Description: Systematic (design) multipole errors at the reference radius.
--     * Slot: random_multipoles_id Description: Random multipole errors at the reference radius.
--     * Slot: field_integral_coefficients_id Description: Polynomial calibration of integrated field vs. current.
--     * Slot: linear_saturation_coefficients_id Description: Bi-linear saturation calibration.
--     * Slot: entrance_edge_angle_id Description: Fringe-field entrance edge angle [rad].
--     * Slot: exit_edge_angle_id Description: Fringe-field exit edge angle [rad].
-- # Class: CombinedSolenoidQuadrupole Description: Magnet combining coaxial solenoid and quadrupole fields.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: magnetic_id Description: Magnetic field parameters.
--     * Slot: degauss_id Description: Degaussing-cycle parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: Wiggler_Magnet Description: Periodic wiggler/undulator field.
--     * Slot: id
--     * Slot: length Description: Magnetic length [m].
--     * Slot: tilt Description: Global tilt about the beam axis [rad].
--     * Slot: strength Description: Deflection parameter K. May be a functional expression.
--     * Slot: peak_magnetic_field Description: Peak on-axis field [T].
--     * Slot: period Description: Magnetic period length [m].
--     * Slot: num_periods Description: Number of full magnetic periods.
--     * Slot: helical Description: True for a helical device, False for planar.
--     * Slot: quadratic_roll_off_x Description: Quadratic field roll-off in x [1/m^2].
--     * Slot: quadratic_roll_off_y Description: Quadratic field roll-off in y [1/m^2].
--     * Slot: transverse_gradient_x Description: Transverse field gradient in x [1/m].
--     * Slot: transverse_gradient_y Description: Transverse field gradient in y [1/m].
-- # Class: Wiggler Description: Wiggler / undulator insertion device.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: laser_id Description: Laser co-propagating through the wiggler: a laser heater or modulator,  or the drive laser of an inverse-Compton source.
--     * Slot: magnetic_id Description: Magnetic field parameters.
--     * Slot: degauss_id Description: Degaussing-cycle parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: NonLinearLensMagnet Description: Integrable-optics non-linear lens field.  See the MAD-X manual and Danilov/Nagaitsev, PAC2011 WEP070.
--     * Slot: id
--     * Slot: length Description: Magnetic length [m].
--     * Slot: tilt Description: Global tilt about the beam axis [rad].
--     * Slot: integrated_strength Description: Integrated lens strength (MAD-X ``knll``). May be a functional expression.
--     * Slot: dimensional_parameter Description: Dimensional parameter setting the transverse scale (MAD-X ``cnll``). May be a functional expression.
-- # Class: NonLinearLens Description: Non-linear integrable-optics lens.
--     * Slot: material Description: Element material.
--     * Slot: name Description: Unique element name within the machine.
--     * Slot: hardware_class Description: Functional category (e.g., ``Magnet``, ``Diagnostic``).
--     * Slot: hardware_type Description: Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML.
--     * Slot: hardware_model Description: Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``).
--     * Slot: machine_area Description: Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``).
--     * Slot: virtual_name Description: Alternative internal name used by the control system when the physical name is inaccessible.
--     * Slot: subelement Description: If set, this element is a logical sub-component of the named parent element.
--     * Slot: inherits_from Description: If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one.
--     * Slot: magnetic_id Description: Magnetic field parameters.
--     * Slot: degauss_id Description: Degaussing-cycle parameters.
--     * Slot: physical_id Description: Position, rotation, and length data.
--     * Slot: aperture_id Description: Aperture of the element.
--     * Slot: simulation_id Description: Simulation / tracking attributes.
--     * Slot: electrical_id Description: Power-supply electrical limits.
--     * Slot: manufacturer_id Description: Manufacturer and serial-number data.
--     * Slot: controls_id Description: Control-system process-variable definitions.
--     * Slot: reference_id Description: Links to design drawings and files.
-- # Class: ReferenceElement_drawings
--     * Slot: ReferenceElement_id Description: Autocreated FK slot
--     * Slot: drawings Description: Engineering-drawing identifiers or URIs.
-- # Class: ReferenceElement_design_files
--     * Slot: ReferenceElement_id Description: Autocreated FK slot
--     * Slot: design_files Description: Design-file paths or URIs.
-- # Class: AcceleratorElement_alias
--     * Slot: AcceleratorElement_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: AcceleratorElement_inputs
--     * Slot: AcceleratorElement_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: AcceleratorElement_outputs
--     * Slot: AcceleratorElement_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: AcceleratorElement_upstream
--     * Slot: AcceleratorElement_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: AcceleratorElement_downstream
--     * Slot: AcceleratorElement_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: StandardElement_alias
--     * Slot: StandardElement_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: StandardElement_inputs
--     * Slot: StandardElement_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: StandardElement_outputs
--     * Slot: StandardElement_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: StandardElement_upstream
--     * Slot: StandardElement_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: StandardElement_downstream
--     * Slot: StandardElement_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Element_alias
--     * Slot: Element_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Element_inputs
--     * Slot: Element_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Element_outputs
--     * Slot: Element_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Element_upstream
--     * Slot: Element_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Element_downstream
--     * Slot: Element_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: PhysicalAcceleratorElement_alias
--     * Slot: PhysicalAcceleratorElement_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: PhysicalAcceleratorElement_inputs
--     * Slot: PhysicalAcceleratorElement_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: PhysicalAcceleratorElement_outputs
--     * Slot: PhysicalAcceleratorElement_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: PhysicalAcceleratorElement_upstream
--     * Slot: PhysicalAcceleratorElement_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: PhysicalAcceleratorElement_downstream
--     * Slot: PhysicalAcceleratorElement_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: ControlVariable_shape
--     * Slot: ControlVariable_name Description: Autocreated FK slot
--     * Slot: shape_id Description: Maximum array dimensions of a waveform, in numpy order (``[rows, columns]`` for an image).  Each entry is a positive integer, a dotted attribute path on the owning element, or a ``*``-separated product of those.
-- # Class: ShutterElement_interlocks
--     * Slot: ShutterElement_id Description: Autocreated FK slot
--     * Slot: interlocks Description: Names of the interlocks guarding this shutter.
-- # Class: TwissMatch_alias
--     * Slot: TwissMatch_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: TwissMatch_inputs
--     * Slot: TwissMatch_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: TwissMatch_outputs
--     * Slot: TwissMatch_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: TwissMatch_upstream
--     * Slot: TwissMatch_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: TwissMatch_downstream
--     * Slot: TwissMatch_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: MatrixTransform_alias
--     * Slot: MatrixTransform_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: MatrixTransform_inputs
--     * Slot: MatrixTransform_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: MatrixTransform_outputs
--     * Slot: MatrixTransform_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: MatrixTransform_upstream
--     * Slot: MatrixTransform_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: MatrixTransform_downstream
--     * Slot: MatrixTransform_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: ElectrostaticSeparator_alias
--     * Slot: ElectrostaticSeparator_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: ElectrostaticSeparator_inputs
--     * Slot: ElectrostaticSeparator_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: ElectrostaticSeparator_outputs
--     * Slot: ElectrostaticSeparator_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: ElectrostaticSeparator_upstream
--     * Slot: ElectrostaticSeparator_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: ElectrostaticSeparator_downstream
--     * Slot: ElectrostaticSeparator_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: ACDipole_alias
--     * Slot: ACDipole_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: ACDipole_inputs
--     * Slot: ACDipole_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: ACDipole_outputs
--     * Slot: ACDipole_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: ACDipole_upstream
--     * Slot: ACDipole_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: ACDipole_downstream
--     * Slot: ACDipole_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Horizontal_AC_Dipole_alias
--     * Slot: Horizontal_AC_Dipole_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Horizontal_AC_Dipole_inputs
--     * Slot: Horizontal_AC_Dipole_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Horizontal_AC_Dipole_outputs
--     * Slot: Horizontal_AC_Dipole_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Horizontal_AC_Dipole_upstream
--     * Slot: Horizontal_AC_Dipole_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Horizontal_AC_Dipole_downstream
--     * Slot: Horizontal_AC_Dipole_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Vertical_AC_Dipole_alias
--     * Slot: Vertical_AC_Dipole_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Vertical_AC_Dipole_inputs
--     * Slot: Vertical_AC_Dipole_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Vertical_AC_Dipole_outputs
--     * Slot: Vertical_AC_Dipole_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Vertical_AC_Dipole_upstream
--     * Slot: Vertical_AC_Dipole_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Vertical_AC_Dipole_downstream
--     * Slot: Vertical_AC_Dipole_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Wire_alias
--     * Slot: Wire_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Wire_inputs
--     * Slot: Wire_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Wire_outputs
--     * Slot: Wire_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Wire_upstream
--     * Slot: Wire_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Wire_downstream
--     * Slot: Wire_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: BeamBeam_alias
--     * Slot: BeamBeam_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: BeamBeam_inputs
--     * Slot: BeamBeam_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: BeamBeam_outputs
--     * Slot: BeamBeam_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: BeamBeam_upstream
--     * Slot: BeamBeam_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: BeamBeam_downstream
--     * Slot: BeamBeam_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: RFMultipole_alias
--     * Slot: RFMultipole_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: RFMultipole_inputs
--     * Slot: RFMultipole_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: RFMultipole_outputs
--     * Slot: RFMultipole_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: RFMultipole_upstream
--     * Slot: RFMultipole_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: RFMultipole_downstream
--     * Slot: RFMultipole_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Stage_alias
--     * Slot: Stage_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Stage_inputs
--     * Slot: Stage_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Stage_outputs
--     * Slot: Stage_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Stage_upstream
--     * Slot: Stage_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Stage_downstream
--     * Slot: Stage_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: VacuumGauge_alias
--     * Slot: VacuumGauge_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: VacuumGauge_inputs
--     * Slot: VacuumGauge_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: VacuumGauge_outputs
--     * Slot: VacuumGauge_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: VacuumGauge_upstream
--     * Slot: VacuumGauge_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: VacuumGauge_downstream
--     * Slot: VacuumGauge_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Laser_alias
--     * Slot: Laser_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Laser_inputs
--     * Slot: Laser_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Laser_outputs
--     * Slot: Laser_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Laser_upstream
--     * Slot: Laser_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Laser_downstream
--     * Slot: Laser_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Shutter_alias
--     * Slot: Shutter_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Shutter_inputs
--     * Slot: Shutter_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Shutter_outputs
--     * Slot: Shutter_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Shutter_upstream
--     * Slot: Shutter_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Shutter_downstream
--     * Slot: Shutter_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Valve_alias
--     * Slot: Valve_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Valve_inputs
--     * Slot: Valve_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Valve_outputs
--     * Slot: Valve_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Valve_upstream
--     * Slot: Valve_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Valve_downstream
--     * Slot: Valve_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Marker_alias
--     * Slot: Marker_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Marker_inputs
--     * Slot: Marker_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Marker_outputs
--     * Slot: Marker_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Marker_upstream
--     * Slot: Marker_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Marker_downstream
--     * Slot: Marker_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Aperture_alias
--     * Slot: Aperture_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Aperture_inputs
--     * Slot: Aperture_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Aperture_outputs
--     * Slot: Aperture_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Aperture_upstream
--     * Slot: Aperture_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Aperture_downstream
--     * Slot: Aperture_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Collimator_alias
--     * Slot: Collimator_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Collimator_inputs
--     * Slot: Collimator_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Collimator_outputs
--     * Slot: Collimator_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Collimator_upstream
--     * Slot: Collimator_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Collimator_downstream
--     * Slot: Collimator_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Target_alias
--     * Slot: Target_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Target_inputs
--     * Slot: Target_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Target_outputs
--     * Slot: Target_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Target_upstream
--     * Slot: Target_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Target_downstream
--     * Slot: Target_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Crystal_alias
--     * Slot: Crystal_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Crystal_inputs
--     * Slot: Crystal_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Crystal_outputs
--     * Slot: Crystal_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Crystal_upstream
--     * Slot: Crystal_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Crystal_downstream
--     * Slot: Crystal_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: CrystalElement_lattice_constants
--     * Slot: CrystalElement_id Description: Autocreated FK slot
--     * Slot: lattice_constants Description: Unit-cell edges a, b, c [m]. Silicon's if unset.
-- # Class: CrystalElement_lattice_angles
--     * Slot: CrystalElement_id Description: Autocreated FK slot
--     * Slot: lattice_angles Description: Unit-cell angles alpha, beta, gamma [rad]. Right angles if unset.
-- # Class: Drift_alias
--     * Slot: Drift_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Drift_inputs
--     * Slot: Drift_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Drift_outputs
--     * Slot: Drift_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Drift_upstream
--     * Slot: Drift_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Drift_downstream
--     * Slot: Drift_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Lighting_alias
--     * Slot: Lighting_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Lighting_inputs
--     * Slot: Lighting_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Lighting_outputs
--     * Slot: Lighting_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Lighting_upstream
--     * Slot: Lighting_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Lighting_downstream
--     * Slot: Lighting_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: PowerSupply_alias
--     * Slot: PowerSupply_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: PowerSupply_inputs
--     * Slot: PowerSupply_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: PowerSupply_outputs
--     * Slot: PowerSupply_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: PowerSupply_upstream
--     * Slot: PowerSupply_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: PowerSupply_downstream
--     * Slot: PowerSupply_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: SectionLattice_elements
--     * Slot: SectionLattice_name Description: Autocreated FK slot
--     * Slot: elements Description: Ordered list of element names in this section.
-- # Class: MachineLayout_sections
--     * Slot: MachineLayout_name Description: Autocreated FK slot
--     * Slot: sections Description: Ordered list of section names.
-- # Class: MachineLayout_passes
--     * Slot: MachineLayout_name Description: Autocreated FK slot
--     * Slot: passes_id Description: The beam order, one entry per section traversal. Distinct from sections, which is keyed by name and so cannot express a section entered twice.
-- # Class: SampledWaveform_time
--     * Slot: SampledWaveform_id Description: Autocreated FK slot
--     * Slot: time Description: Sample times, measured from the moment the device fires [s]. Must be non-decreasing and the same length as ``factor``.
-- # Class: SampledWaveform_factor
--     * Slot: SampledWaveform_id Description: Autocreated FK slot
--     * Slot: factor Description: Strength at each of the times in ``time``, as a fraction of the element's nominal strength; 1.0 is full strength.
-- # Class: ACDipoleSimulationElement_ramp
--     * Slot: ACDipoleSimulationElement_id Description: Autocreated FK slot
--     * Slot: ramp Description: Turn numbers [ramp1, ramp2, ramp3, ramp4] defining the drive ramp.
-- # Class: RFMultipoleSimulationElement_knl
--     * Slot: RFMultipoleSimulationElement_id Description: Autocreated FK slot
--     * Slot: knl Description: Integrated normal multipole strengths, dipole through decapole.
-- # Class: RFMultipoleSimulationElement_ksl
--     * Slot: RFMultipoleSimulationElement_id Description: Autocreated FK slot
--     * Slot: ksl Description: Integrated skew multipole strengths, dipole through decapole.
-- # Class: RFMultipoleSimulationElement_pnl
--     * Slot: RFMultipoleSimulationElement_id Description: Autocreated FK slot
--     * Slot: pnl Description: Normal multipole phases [deg], dipole through decapole.
-- # Class: RFMultipoleSimulationElement_psl
--     * Slot: RFMultipoleSimulationElement_id Description: Autocreated FK slot
--     * Slot: psl Description: Skew multipole phases [deg], dipole through decapole.
-- # Class: Magnet_alias
--     * Slot: Magnet_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Magnet_inputs
--     * Slot: Magnet_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Magnet_outputs
--     * Slot: Magnet_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Magnet_upstream
--     * Slot: Magnet_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Magnet_downstream
--     * Slot: Magnet_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: FieldIntegral_coefficients
--     * Slot: FieldIntegral_id Description: Autocreated FK slot
--     * Slot: coefficients Description: Polynomial coefficients ordered from lowest to highest degree: ``FieldIntegral = sum c_n . I^n``.
-- # Class: DegaussableElement_values
--     * Slot: DegaussableElement_id Description: Autocreated FK slot
--     * Slot: values Description: Sequence of peak currents applied during the degauss cycle [A].
-- # Class: RFCavity_alias
--     * Slot: RFCavity_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: RFCavity_inputs
--     * Slot: RFCavity_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: RFCavity_outputs
--     * Slot: RFCavity_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: RFCavity_upstream
--     * Slot: RFCavity_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: RFCavity_downstream
--     * Slot: RFCavity_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: RFDeflectingCavity_alias
--     * Slot: RFDeflectingCavity_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: RFDeflectingCavity_inputs
--     * Slot: RFDeflectingCavity_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: RFDeflectingCavity_outputs
--     * Slot: RFDeflectingCavity_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: RFDeflectingCavity_upstream
--     * Slot: RFDeflectingCavity_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: RFDeflectingCavity_downstream
--     * Slot: RFDeflectingCavity_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: CrabCavity_alias
--     * Slot: CrabCavity_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: CrabCavity_inputs
--     * Slot: CrabCavity_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: CrabCavity_outputs
--     * Slot: CrabCavity_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: CrabCavity_upstream
--     * Slot: CrabCavity_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: CrabCavity_downstream
--     * Slot: CrabCavity_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Wakefield_alias
--     * Slot: Wakefield_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Wakefield_inputs
--     * Slot: Wakefield_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Wakefield_outputs
--     * Slot: Wakefield_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Wakefield_upstream
--     * Slot: Wakefield_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Wakefield_downstream
--     * Slot: Wakefield_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: LowLevelRF_alias
--     * Slot: LowLevelRF_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: LowLevelRF_inputs
--     * Slot: LowLevelRF_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: LowLevelRF_outputs
--     * Slot: LowLevelRF_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: LowLevelRF_upstream
--     * Slot: LowLevelRF_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: LowLevelRF_downstream
--     * Slot: LowLevelRF_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: RFModulator_alias
--     * Slot: RFModulator_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: RFModulator_inputs
--     * Slot: RFModulator_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: RFModulator_outputs
--     * Slot: RFModulator_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: RFModulator_upstream
--     * Slot: RFModulator_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: RFModulator_downstream
--     * Slot: RFModulator_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: RFProtection_alias
--     * Slot: RFProtection_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: RFProtection_inputs
--     * Slot: RFProtection_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: RFProtection_outputs
--     * Slot: RFProtection_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: RFProtection_upstream
--     * Slot: RFProtection_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: RFProtection_downstream
--     * Slot: RFProtection_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: RFHeartbeat_alias
--     * Slot: RFHeartbeat_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: RFHeartbeat_inputs
--     * Slot: RFHeartbeat_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: RFHeartbeat_outputs
--     * Slot: RFHeartbeat_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: RFHeartbeat_upstream
--     * Slot: RFHeartbeat_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: RFHeartbeat_downstream
--     * Slot: RFHeartbeat_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: PID_alias
--     * Slot: PID_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: PID_inputs
--     * Slot: PID_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: PID_outputs
--     * Slot: PID_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: PID_upstream
--     * Slot: PID_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: PID_downstream
--     * Slot: PID_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: RFCavityElement_power_calibration
--     * Slot: RFCavityElement_id Description: Autocreated FK slot
--     * Slot: power_calibration Description: Calibration constant relating measured power to cavity gradient.
-- # Class: RFCavityElement_gradient_calibration
--     * Slot: RFCavityElement_id Description: Autocreated FK slot
--     * Slot: gradient_calibration Description: Calibration relating measured signal to gradient [MV/m per a.u.].
-- # Class: Diagnostic_alias
--     * Slot: Diagnostic_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Diagnostic_inputs
--     * Slot: Diagnostic_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Diagnostic_outputs
--     * Slot: Diagnostic_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Diagnostic_upstream
--     * Slot: Diagnostic_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Diagnostic_downstream
--     * Slot: Diagnostic_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: BeamPositionMonitor_alias
--     * Slot: BeamPositionMonitor_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: BeamPositionMonitor_inputs
--     * Slot: BeamPositionMonitor_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: BeamPositionMonitor_outputs
--     * Slot: BeamPositionMonitor_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: BeamPositionMonitor_upstream
--     * Slot: BeamPositionMonitor_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: BeamPositionMonitor_downstream
--     * Slot: BeamPositionMonitor_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: BeamArrivalMonitor_alias
--     * Slot: BeamArrivalMonitor_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: BeamArrivalMonitor_inputs
--     * Slot: BeamArrivalMonitor_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: BeamArrivalMonitor_outputs
--     * Slot: BeamArrivalMonitor_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: BeamArrivalMonitor_upstream
--     * Slot: BeamArrivalMonitor_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: BeamArrivalMonitor_downstream
--     * Slot: BeamArrivalMonitor_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: BunchLengthMonitor_alias
--     * Slot: BunchLengthMonitor_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: BunchLengthMonitor_inputs
--     * Slot: BunchLengthMonitor_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: BunchLengthMonitor_outputs
--     * Slot: BunchLengthMonitor_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: BunchLengthMonitor_upstream
--     * Slot: BunchLengthMonitor_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: BunchLengthMonitor_downstream
--     * Slot: BunchLengthMonitor_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Camera_alias
--     * Slot: Camera_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Camera_inputs
--     * Slot: Camera_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Camera_outputs
--     * Slot: Camera_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Camera_upstream
--     * Slot: Camera_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Camera_downstream
--     * Slot: Camera_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Screen_alias
--     * Slot: Screen_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Screen_inputs
--     * Slot: Screen_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Screen_outputs
--     * Slot: Screen_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Screen_upstream
--     * Slot: Screen_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Screen_downstream
--     * Slot: Screen_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: WireScanner_alias
--     * Slot: WireScanner_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: WireScanner_inputs
--     * Slot: WireScanner_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: WireScanner_outputs
--     * Slot: WireScanner_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: WireScanner_upstream
--     * Slot: WireScanner_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: WireScanner_downstream
--     * Slot: WireScanner_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: ChargeDiagnostic_alias
--     * Slot: ChargeDiagnostic_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: ChargeDiagnostic_inputs
--     * Slot: ChargeDiagnostic_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: ChargeDiagnostic_outputs
--     * Slot: ChargeDiagnostic_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: ChargeDiagnostic_upstream
--     * Slot: ChargeDiagnostic_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: ChargeDiagnostic_downstream
--     * Slot: ChargeDiagnostic_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: WallCurrentMonitor_alias
--     * Slot: WallCurrentMonitor_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: WallCurrentMonitor_inputs
--     * Slot: WallCurrentMonitor_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: WallCurrentMonitor_outputs
--     * Slot: WallCurrentMonitor_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: WallCurrentMonitor_upstream
--     * Slot: WallCurrentMonitor_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: WallCurrentMonitor_downstream
--     * Slot: WallCurrentMonitor_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: FaradayCupMonitor_alias
--     * Slot: FaradayCupMonitor_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: FaradayCupMonitor_inputs
--     * Slot: FaradayCupMonitor_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: FaradayCupMonitor_outputs
--     * Slot: FaradayCupMonitor_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: FaradayCupMonitor_upstream
--     * Slot: FaradayCupMonitor_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: FaradayCupMonitor_downstream
--     * Slot: FaradayCupMonitor_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: IntegratedCurrentTransformer_alias
--     * Slot: IntegratedCurrentTransformer_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: IntegratedCurrentTransformer_inputs
--     * Slot: IntegratedCurrentTransformer_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: IntegratedCurrentTransformer_outputs
--     * Slot: IntegratedCurrentTransformer_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: IntegratedCurrentTransformer_upstream
--     * Slot: IntegratedCurrentTransformer_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: IntegratedCurrentTransformer_downstream
--     * Slot: IntegratedCurrentTransformer_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: PhotonMonitor_alias
--     * Slot: PhotonMonitor_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: PhotonMonitor_inputs
--     * Slot: PhotonMonitor_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: PhotonMonitor_outputs
--     * Slot: PhotonMonitor_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: PhotonMonitor_upstream
--     * Slot: PhotonMonitor_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: PhotonMonitor_downstream
--     * Slot: PhotonMonitor_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: ScreenDiagnosticElement_devices
--     * Slot: ScreenDiagnosticElement_id Description: Autocreated FK slot
--     * Slot: devices Description: List of attached devices.
-- # Class: CameraMask_middle
--     * Slot: CameraMask_id Description: Autocreated FK slot
--     * Slot: middle Description: Center of the mask in pixels [x, y].
-- # Class: CameraMask_radius
--     * Slot: CameraMask_id Description: Autocreated FK slot
--     * Slot: radius Description: Mask radius in pixels [x, y].
-- # Class: CameraMask_maximum
--     * Slot: CameraMask_id Description: Autocreated FK slot
--     * Slot: maximum Description: Maximum mask radius in pixels [x, y].
-- # Class: CameraSensor_middle
--     * Slot: CameraSensor_id Description: Autocreated FK slot
--     * Slot: middle Description: Sensor optical center in pixels [x, y].
-- # Class: CameraSensor_minimum
--     * Slot: CameraSensor_id Description: Autocreated FK slot
--     * Slot: minimum Description: Minimum pixel positions [x, y].
-- # Class: CameraSensor_maximum
--     * Slot: CameraSensor_id Description: Autocreated FK slot
--     * Slot: maximum Description: Maximum pixel positions [x, y].
-- # Class: CameraSensor_operating_middle
--     * Slot: CameraSensor_id Description: Autocreated FK slot
--     * Slot: operating_middle Description: Operating center positions in pixels [x, y].
-- # Class: CameraSensor_mechanical_middle
--     * Slot: CameraSensor_id Description: Autocreated FK slot
--     * Slot: mechanical_middle Description: Mechanical center of the camera in pixels [x, y].
-- # Class: Plasma_alias
--     * Slot: Plasma_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Plasma_inputs
--     * Slot: Plasma_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Plasma_outputs
--     * Slot: Plasma_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Plasma_upstream
--     * Slot: Plasma_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Plasma_downstream
--     * Slot: Plasma_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: PlasmaLens_alias
--     * Slot: PlasmaLens_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: PlasmaLens_inputs
--     * Slot: PlasmaLens_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: PlasmaLens_outputs
--     * Slot: PlasmaLens_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: PlasmaLens_upstream
--     * Slot: PlasmaLens_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: PlasmaLens_downstream
--     * Slot: PlasmaLens_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: LaserEnergyMeter_alias
--     * Slot: LaserEnergyMeter_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: LaserEnergyMeter_inputs
--     * Slot: LaserEnergyMeter_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: LaserEnergyMeter_outputs
--     * Slot: LaserEnergyMeter_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: LaserEnergyMeter_upstream
--     * Slot: LaserEnergyMeter_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: LaserEnergyMeter_downstream
--     * Slot: LaserEnergyMeter_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: LaserHalfWavePlate_alias
--     * Slot: LaserHalfWavePlate_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: LaserHalfWavePlate_inputs
--     * Slot: LaserHalfWavePlate_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: LaserHalfWavePlate_outputs
--     * Slot: LaserHalfWavePlate_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: LaserHalfWavePlate_upstream
--     * Slot: LaserHalfWavePlate_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: LaserHalfWavePlate_downstream
--     * Slot: LaserHalfWavePlate_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: LaserMirror_alias
--     * Slot: LaserMirror_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: LaserMirror_inputs
--     * Slot: LaserMirror_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: LaserMirror_outputs
--     * Slot: LaserMirror_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: LaserMirror_upstream
--     * Slot: LaserMirror_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: LaserMirror_downstream
--     * Slot: LaserMirror_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: LaserAttenuator_alias
--     * Slot: LaserAttenuator_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: LaserAttenuator_inputs
--     * Slot: LaserAttenuator_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: LaserAttenuator_outputs
--     * Slot: LaserAttenuator_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: LaserAttenuator_upstream
--     * Slot: LaserAttenuator_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: LaserAttenuator_downstream
--     * Slot: LaserAttenuator_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: PlasmaElement_density_profile_positions
--     * Slot: PlasmaElement_id Description: Autocreated FK slot
--     * Slot: density_profile_positions Description: Longitudinal positions [m] of a tabulated density profile, used when density_profile_type is ``tabulated``.
-- # Class: PlasmaElement_density_profile_values
--     * Slot: PlasmaElement_id Description: Autocreated FK slot
--     * Slot: density_profile_values Description: Density values at density_profile_positions, relative to density, used when density_profile_type is ``tabulated``.
-- # Class: Dipole_alias
--     * Slot: Dipole_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Dipole_inputs
--     * Slot: Dipole_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Dipole_outputs
--     * Slot: Dipole_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Dipole_upstream
--     * Slot: Dipole_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Dipole_downstream
--     * Slot: Dipole_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Quadrupole_alias
--     * Slot: Quadrupole_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Quadrupole_inputs
--     * Slot: Quadrupole_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Quadrupole_outputs
--     * Slot: Quadrupole_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Quadrupole_upstream
--     * Slot: Quadrupole_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Quadrupole_downstream
--     * Slot: Quadrupole_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Sextupole_alias
--     * Slot: Sextupole_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Sextupole_inputs
--     * Slot: Sextupole_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Sextupole_outputs
--     * Slot: Sextupole_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Sextupole_upstream
--     * Slot: Sextupole_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Sextupole_downstream
--     * Slot: Sextupole_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Octupole_alias
--     * Slot: Octupole_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Octupole_inputs
--     * Slot: Octupole_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Octupole_outputs
--     * Slot: Octupole_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Octupole_upstream
--     * Slot: Octupole_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Octupole_downstream
--     * Slot: Octupole_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Decapole_alias
--     * Slot: Decapole_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Decapole_inputs
--     * Slot: Decapole_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Decapole_outputs
--     * Slot: Decapole_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Decapole_upstream
--     * Slot: Decapole_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Decapole_downstream
--     * Slot: Decapole_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: HorizontalCorrector_alias
--     * Slot: HorizontalCorrector_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: HorizontalCorrector_inputs
--     * Slot: HorizontalCorrector_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: HorizontalCorrector_outputs
--     * Slot: HorizontalCorrector_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: HorizontalCorrector_upstream
--     * Slot: HorizontalCorrector_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: HorizontalCorrector_downstream
--     * Slot: HorizontalCorrector_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: VerticalCorrector_alias
--     * Slot: VerticalCorrector_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: VerticalCorrector_inputs
--     * Slot: VerticalCorrector_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: VerticalCorrector_outputs
--     * Slot: VerticalCorrector_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: VerticalCorrector_upstream
--     * Slot: VerticalCorrector_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: VerticalCorrector_downstream
--     * Slot: VerticalCorrector_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: CombinedCorrector_alias
--     * Slot: CombinedCorrector_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: CombinedCorrector_inputs
--     * Slot: CombinedCorrector_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: CombinedCorrector_outputs
--     * Slot: CombinedCorrector_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: CombinedCorrector_upstream
--     * Slot: CombinedCorrector_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: CombinedCorrector_downstream
--     * Slot: CombinedCorrector_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Solenoid_alias
--     * Slot: Solenoid_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Solenoid_inputs
--     * Slot: Solenoid_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Solenoid_outputs
--     * Slot: Solenoid_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Solenoid_upstream
--     * Slot: Solenoid_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Solenoid_downstream
--     * Slot: Solenoid_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: CombinedSolenoidQuadrupole_alias
--     * Slot: CombinedSolenoidQuadrupole_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: CombinedSolenoidQuadrupole_inputs
--     * Slot: CombinedSolenoidQuadrupole_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: CombinedSolenoidQuadrupole_outputs
--     * Slot: CombinedSolenoidQuadrupole_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: CombinedSolenoidQuadrupole_upstream
--     * Slot: CombinedSolenoidQuadrupole_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: CombinedSolenoidQuadrupole_downstream
--     * Slot: CombinedSolenoidQuadrupole_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: Wiggler_alias
--     * Slot: Wiggler_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: Wiggler_inputs
--     * Slot: Wiggler_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: Wiggler_outputs
--     * Slot: Wiggler_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: Wiggler_upstream
--     * Slot: Wiggler_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: Wiggler_downstream
--     * Slot: Wiggler_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.
-- # Class: NonLinearLens_alias
--     * Slot: NonLinearLens_name Description: Autocreated FK slot
--     * Slot: alias Description: Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings.
-- # Class: NonLinearLens_inputs
--     * Slot: NonLinearLens_name Description: Autocreated FK slot
--     * Slot: inputs Description: Signal types this element consumes (e.g. ``[current, voltage]``).
-- # Class: NonLinearLens_outputs
--     * Slot: NonLinearLens_name Description: Autocreated FK slot
--     * Slot: outputs Description: Signal types this element produces (e.g. ``[power, phase]``).
-- # Class: NonLinearLens_upstream
--     * Slot: NonLinearLens_name Description: Autocreated FK slot
--     * Slot: upstream_name Description: Names of elements feeding this one, whose ``outputs`` supply its ``inputs``.
-- # Class: NonLinearLens_downstream
--     * Slot: NonLinearLens_name Description: Autocreated FK slot
--     * Slot: downstream_name Description: Names of elements this one feeds; the inverse of ``upstream``.

CREATE TABLE "Any" (
	id INTEGER NOT NULL,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_Any_id" ON "Any" (id);

CREATE TABLE "ElectricalElement" (
	id INTEGER NOT NULL,
	min_i FLOAT,
	max_i FLOAT,
	read_tolerance FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_ElectricalElement_id" ON "ElectricalElement" (id);

CREATE TABLE "ManufacturerElement" (
	id INTEGER NOT NULL,
	manufacturer TEXT,
	serial_number TEXT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_ManufacturerElement_id" ON "ManufacturerElement" (id);

CREATE TABLE "ReferenceElement" (
	id INTEGER NOT NULL,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_ReferenceElement_id" ON "ReferenceElement" (id);

CREATE TABLE "Position" (
	id INTEGER NOT NULL,
	x FLOAT,
	y FLOAT,
	z FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_Position_id" ON "Position" (id);

CREATE TABLE "Rotation" (
	id INTEGER NOT NULL,
	phi FLOAT,
	psi FLOAT,
	theta FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_Rotation_id" ON "Rotation" (id);

CREATE TABLE "ControlsInformation" (
	id INTEGER NOT NULL,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_ControlsInformation_id" ON "ControlsInformation" (id);

CREATE TABLE "ShutterElement" (
	id INTEGER NOT NULL,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_ShutterElement_id" ON "ShutterElement" (id);

CREATE TABLE "ValveElement" (
	id INTEGER NOT NULL,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_ValveElement_id" ON "ValveElement" (id);

CREATE TABLE "LightingElement" (
	id INTEGER NOT NULL,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_LightingElement_id" ON "LightingElement" (id);

CREATE TABLE "ApertureElement" (
	id INTEGER NOT NULL,
	number_of_elements INTEGER,
	horizontal_size FLOAT,
	vertical_size FLOAT,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	shape VARCHAR(11),
	location VARCHAR(12),
	material TEXT,
	thickness FLOAT,
	active BOOLEAN,
	shifts_with_body BOOLEAN,
	radius FLOAT,
	negative_extent FLOAT,
	positive_extent FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_ApertureElement_id" ON "ApertureElement" (id);

CREATE TABLE "TargetElement" (
	id INTEGER NOT NULL,
	transverse_size FLOAT,
	circular BOOLEAN,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_TargetElement_id" ON "TargetElement" (id);

CREATE TABLE "CrystalElement" (
	id INTEGER NOT NULL,
	data_file TEXT,
	bending_angle FLOAT,
	entrance_angle FLOAT,
	horizontal_size FLOAT,
	vertical_size FLOAT,
	space_group INTEGER,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_CrystalElement_id" ON "CrystalElement" (id);

CREATE TABLE "SpaceChargeSettings" (
	id INTEGER NOT NULL,
	number_of_bins INTEGER,
	step_size FLOAT,
	chamber_height FLOAT,
	shield_images INTEGER,
	bin_span INTEGER,
	sigma_cutoff FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_SpaceChargeSettings_id" ON "SpaceChargeSettings" (id);

CREATE TABLE "LayoutPass" (
	id INTEGER NOT NULL,
	section TEXT NOT NULL,
	direction INTEGER,
	number INTEGER,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_LayoutPass_id" ON "LayoutPass" (id);

CREATE TABLE "MachineModel" (
	id INTEGER NOT NULL,
	particle TEXT,
	beampipe_aperture_type VARCHAR(11),
	beampipe_size FLOAT,
	beampipe_material TEXT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_MachineModel_id" ON "MachineModel" (id);

CREATE TABLE "MatrixValue" (
	id INTEGER NOT NULL,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_MatrixValue_id" ON "MatrixValue" (id);

CREATE TABLE "SampledWaveform" (
	id INTEGER NOT NULL,
	interpolation VARCHAR(6),
	PRIMARY KEY (id)
);
CREATE INDEX "ix_SampledWaveform_id" ON "SampledWaveform" (id);

CREATE TABLE "SimulationElement" (
	id INTEGER NOT NULL,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth FLOAT,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_SimulationElement_id" ON "SimulationElement" (id);

CREATE TABLE "MagnetSimulationElement" (
	id INTEGER NOT NULL,
	field_amplitude FLOAT,
	n_slices INTEGER,
	edge_field_integral FLOAT,
	edge1_effects INTEGER,
	edge2_effects INTEGER,
	fringe_model TEXT,
	sr_enable BOOLEAN,
	isr_enable BOOLEAN,
	csr_bins INTEGER,
	nonlinear BOOLEAN,
	smoothing_half_width INTEGER,
	edge_order INTEGER,
	smooth_points FLOAT,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth INTEGER,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_MagnetSimulationElement_id" ON "MagnetSimulationElement" (id);

CREATE TABLE "RFCavitySimulationElement" (
	id INTEGER NOT NULL,
	t_column TEXT,
	z_column TEXT,
	wx_column TEXT,
	wy_column TEXT,
	wz_column TEXT,
	change_p0 INTEGER,
	end1_focus INTEGER,
	end2_focus INTEGER,
	body_focus_model TEXT,
	current_bins INTEGER,
	interpolate_current_bins INTEGER,
	smooth_current_bins INTEGER,
	ez_peak FLOAT,
	field_file_name TEXT,
	wakefile TEXT,
	zwakefile TEXT,
	trwakefile TEXT,
	field_amplitude FLOAT NOT NULL,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth INTEGER,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_RFCavitySimulationElement_id" ON "RFCavitySimulationElement" (id);

CREATE TABLE "WakefieldSimulationElement" (
	id INTEGER NOT NULL,
	t_column TEXT,
	z_column TEXT,
	wx_column TEXT,
	wy_column TEXT,
	wz_column TEXT,
	allow_long_beam BOOLEAN,
	bunched_beam BOOLEAN,
	change_momentum BOOLEAN,
	factor FLOAT,
	interpolate BOOLEAN,
	scale_kick FLOAT,
	scale_field_ex FLOAT,
	scale_field_ey FLOAT,
	scale_field_ez FLOAT,
	scale_field_hx FLOAT,
	scale_field_hy FLOAT,
	scale_field_hz FLOAT,
	equal_grid FLOAT,
	interpolation_method INTEGER,
	subbins INTEGER,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth FLOAT,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_WakefieldSimulationElement_id" ON "WakefieldSimulationElement" (id);

CREATE TABLE "DriftSimulationElement" (
	id INTEGER NOT NULL,
	lsc_interpolate INTEGER,
	use_stupakov INTEGER,
	lsc_high_frequency_cutoff_start FLOAT,
	lsc_high_frequency_cutoff_end FLOAT,
	lsc_low_frequency_cutoff_start FLOAT,
	lsc_low_frequency_cutoff_end FLOAT,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth FLOAT,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_DriftSimulationElement_id" ON "DriftSimulationElement" (id);

CREATE TABLE "DiagnosticSimulationElement" (
	id INTEGER NOT NULL,
	output_filename TEXT,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth FLOAT,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_DiagnosticSimulationElement_id" ON "DiagnosticSimulationElement" (id);

CREATE TABLE "PlasmaSimulationElement" (
	id INTEGER NOT NULL,
	wakefield_model TEXT,
	bunch_pusher TEXT,
	dt_bunch TEXT,
	n_out INTEGER,
	min_longitudinal_position FLOAT,
	max_longitudinal_position FLOAT,
	plasma_min_longitudinal_position FLOAT,
	plasma_max_longitudinal_position FLOAT,
	n_longitudinal INTEGER,
	n_radial INTEGER,
	particles_per_radial_cell INTEGER,
	particles_per_longitudinal_cell INTEGER,
	particles_per_angular_cell INTEGER,
	r_max FLOAT,
	r_max_plasma FLOAT,
	r_min_plasma FLOAT,
	r_max_ionizable FLOAT,
	dz_fields FLOAT,
	plasma_pusher TEXT,
	laser_evolution BOOLEAN,
	laser_envelope_substeps INTEGER,
	laser_envelope_n_longitudinal INTEGER,
	laser_envelope_n_radial INTEGER,
	laser_envelope_use_phase BOOLEAN,
	ion_motion BOOLEAN,
	ion_mass FLOAT,
	free_electrons_per_ion INTEGER,
	use_adaptive_grids BOOLEAN,
	adaptive_grid_n_radial INTEGER,
	adaptive_grid_r_max FLOAT,
	adaptive_grid_r_lim FLOAT,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth FLOAT,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_PlasmaSimulationElement_id" ON "PlasmaSimulationElement" (id);

CREATE TABLE "TwissMatchSimulationElement" (
	id INTEGER NOT NULL,
	beta_x FLOAT,
	beta_y FLOAT,
	alpha_x FLOAT,
	alpha_y FLOAT,
	eta_x FLOAT,
	eta_y FLOAT,
	eta_xp FLOAT,
	eta_yp FLOAT,
	from_beam BOOLEAN,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth FLOAT,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_TwissMatchSimulationElement_id" ON "TwissMatchSimulationElement" (id);

CREATE TABLE "ElectrostaticSeparatorSimulationElement" (
	id INTEGER NOT NULL,
	horizontal_field FLOAT,
	vertical_field FLOAT,
	tilt FLOAT,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth FLOAT,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_ElectrostaticSeparatorSimulationElement_id" ON "ElectrostaticSeparatorSimulationElement" (id);

CREATE TABLE "WireSimulationElement" (
	id INTEGER NOT NULL,
	current FLOAT,
	interaction_length FLOAT,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth FLOAT,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_WireSimulationElement_id" ON "WireSimulationElement" (id);

CREATE TABLE "BeamBeamSimulationElement" (
	id INTEGER NOT NULL,
	charge FLOAT,
	n_particles FLOAT,
	horizontal_sigma FLOAT,
	vertical_sigma FLOAT,
	width FLOAT,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth FLOAT,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_BeamBeamSimulationElement_id" ON "BeamBeamSimulationElement" (id);

CREATE TABLE "RFMultipoleSimulationElement" (
	id INTEGER NOT NULL,
	frequency FLOAT,
	phase FLOAT,
	field_amplitude FLOAT,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth FLOAT,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_RFMultipoleSimulationElement_id" ON "RFMultipoleSimulationElement" (id);

CREATE TABLE "Multipole" (
	id INTEGER NOT NULL,
	"order" INTEGER,
	normal FLOAT,
	skew FLOAT,
	radius FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_Multipole_id" ON "Multipole" (id);

CREATE TABLE "FieldIntegral" (
	id INTEGER NOT NULL,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_FieldIntegral_id" ON "FieldIntegral" (id);

CREATE TABLE "LinearSaturationFit" (
	id INTEGER NOT NULL,
	m FLOAT,
	"I_max" FLOAT,
	f FLOAT,
	a FLOAT,
	"I0" FLOAT,
	d FLOAT,
	"L" FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_LinearSaturationFit_id" ON "LinearSaturationFit" (id);

CREATE TABLE "DegaussableElement" (
	id INTEGER NOT NULL,
	tolerance FLOAT,
	steps INTEGER,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_DegaussableElement_id" ON "DegaussableElement" (id);

CREATE TABLE "RFCavityElement" (
	id INTEGER NOT NULL,
	cell_length FLOAT,
	coupling_cell_length FLOAT,
	design_gamma FLOAT,
	design_power FLOAT,
	frequency FLOAT,
	n_cells FLOAT,
	crest FLOAT,
	phase FLOAT,
	shunt_impedance FLOAT,
	mode_numerator FLOAT,
	mode_denominator INTEGER,
	structure_type TEXT,
	attenuation_constant FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_RFCavityElement_id" ON "RFCavityElement" (id);

CREATE TABLE "WakefieldElement" (
	id INTEGER NOT NULL,
	cell_length FLOAT,
	n_cells FLOAT,
	coupling_cell_length FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_WakefieldElement_id" ON "WakefieldElement" (id);

CREATE TABLE "RFDeflectingCavityElement" (
	id INTEGER NOT NULL,
	cell_length FLOAT,
	coupling_cell_length FLOAT,
	crest FLOAT,
	design_gamma FLOAT,
	design_power FLOAT,
	frequency FLOAT,
	n_cells FLOAT,
	phase FLOAT,
	shunt_impedance FLOAT,
	mode_numerator FLOAT,
	mode_denominator INTEGER,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_RFDeflectingCavityElement_id" ON "RFDeflectingCavityElement" (id);

CREATE TABLE "PIDPhaseRange" (
	id INTEGER NOT NULL,
	min FLOAT,
	max FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_PIDPhaseRange_id" ON "PIDPhaseRange" (id);

CREATE TABLE "PIDWeightRange" (
	id INTEGER NOT NULL,
	min FLOAT,
	max FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_PIDWeightRange_id" ON "PIDWeightRange" (id);

CREATE TABLE "Trace" (
	id INTEGER NOT NULL,
	data_size INTEGER,
	data_count INTEGER,
	data_chunk_size INTEGER,
	number_of_start_zeros INTEGER,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_Trace_id" ON "Trace" (id);

CREATE TABLE "ChannelNames" (
	id INTEGER NOT NULL,
	ch1 TEXT,
	ch2 TEXT,
	ch3 TEXT,
	ch4 TEXT,
	ch5 TEXT,
	ch6 TEXT,
	ch7 TEXT,
	ch8 TEXT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_ChannelNames_id" ON "ChannelNames" (id);

CREATE TABLE "LLRFTiming" (
	id INTEGER NOT NULL,
	start FLOAT,
	"end" FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_LLRFTiming_id" ON "LLRFTiming" (id);

CREATE TABLE "RFModulatorElement" (
	id INTEGER NOT NULL,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_RFModulatorElement_id" ON "RFModulatorElement" (id);

CREATE TABLE "RFProtectionElement" (
	id INTEGER NOT NULL,
	prot_type TEXT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_RFProtectionElement_id" ON "RFProtectionElement" (id);

CREATE TABLE "RFHeartbeatElement" (
	id INTEGER NOT NULL,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_RFHeartbeatElement_id" ON "RFHeartbeatElement" (id);

CREATE TABLE "DiagnosticElement" (
	id INTEGER NOT NULL,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_DiagnosticElement_id" ON "DiagnosticElement" (id);

CREATE TABLE "BPMDiagnosticElement" (
	id INTEGER NOT NULL,
	type TEXT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_BPMDiagnosticElement_id" ON "BPMDiagnosticElement" (id);

CREATE TABLE "BAMDiagnosticElement" (
	id INTEGER NOT NULL,
	type TEXT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_BAMDiagnosticElement_id" ON "BAMDiagnosticElement" (id);

CREATE TABLE "PhotonIntensityMonitorDiagnostic" (
	id INTEGER NOT NULL,
	type TEXT,
	intensity FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_PhotonIntensityMonitorDiagnostic_id" ON "PhotonIntensityMonitorDiagnostic" (id);

CREATE TABLE "BLMDiagnosticElement" (
	id INTEGER NOT NULL,
	type TEXT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_BLMDiagnosticElement_id" ON "BLMDiagnosticElement" (id);

CREATE TABLE "WireScannerDiagnosticElement" (
	id INTEGER NOT NULL,
	wire_diameter FLOAT,
	wire_length FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_WireScannerDiagnosticElement_id" ON "WireScannerDiagnosticElement" (id);

CREATE TABLE "ScreenDiagnosticElement" (
	id INTEGER NOT NULL,
	type TEXT,
	has_camera BOOLEAN,
	camera_name TEXT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_ScreenDiagnosticElement_id" ON "ScreenDiagnosticElement" (id);

CREATE TABLE "ChargeDiagnosticElement" (
	id INTEGER NOT NULL,
	type TEXT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_ChargeDiagnosticElement_id" ON "ChargeDiagnosticElement" (id);

CREATE TABLE "CameraPixelResultsIndices" (
	id INTEGER NOT NULL,
	x INTEGER,
	y INTEGER,
	x_sigma INTEGER,
	y_sigma INTEGER,
	covariance INTEGER,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_CameraPixelResultsIndices_id" ON "CameraPixelResultsIndices" (id);

CREATE TABLE "CameraPixelResultsNames" (
	id INTEGER NOT NULL,
	x TEXT,
	y TEXT,
	x_sigma TEXT,
	y_sigma TEXT,
	covariance TEXT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_CameraPixelResultsNames_id" ON "CameraPixelResultsNames" (id);

CREATE TABLE "CameraMask" (
	id INTEGER NOT NULL,
	use_maximum_values BOOLEAN,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_CameraMask_id" ON "CameraMask" (id);

CREATE TABLE "CameraSensor" (
	id INTEGER NOT NULL,
	x_pixels INTEGER,
	y_pixels INTEGER,
	x_scale_factor INTEGER,
	y_scale_factor INTEGER,
	beam_pixel_average FLOAT,
	x_pixels_to_mm FLOAT,
	y_pixels_to_mm FLOAT,
	bit_depth INTEGER,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_CameraSensor_id" ON "CameraSensor" (id);

CREATE TABLE "LaserMirrorSense" (
	id INTEGER NOT NULL,
	"left" FLOAT,
	"right" FLOAT,
	up FLOAT,
	down FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_LaserMirrorSense_id" ON "LaserMirrorSense" (id);

CREATE TABLE "LaserElement" (
	id INTEGER NOT NULL,
	role VARCHAR(8),
	a0 FLOAT,
	initial_position FLOAT,
	waist FLOAT,
	wavelength FLOAT,
	pulse_energy FLOAT,
	pulse_duration_fwhm FLOAT,
	field_definition TEXT,
	focal_position FLOAT,
	cep_phase FLOAT,
	polarization VARCHAR(10),
	profile_type VARCHAR(23),
	laguerre_polynomial_order_p INTEGER,
	laguerre_polynomial_order_m INTEGER,
	flatness INTEGER,
	propagation_direction INTEGER,
	polarization_angle FLOAT,
	temporal_chirp_2nd_order FLOAT,
	collision_angle FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_LaserElement_id" ON "LaserElement" (id);

CREATE TABLE "LaserEnergyMeterElement" (
	id INTEGER NOT NULL,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_LaserEnergyMeterElement_id" ON "LaserEnergyMeterElement" (id);

CREATE TABLE "LaserHalfWavePlateElement" (
	id INTEGER NOT NULL,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_LaserHalfWavePlateElement_id" ON "LaserHalfWavePlateElement" (id);

CREATE TABLE "PlasmaElement" (
	id INTEGER NOT NULL,
	density FLOAT,
	species TEXT,
	ramp_up FLOAT,
	plateau FLOAT,
	ramp_down FLOAT,
	ramp_decay_length FLOAT,
	density_profile BOOLEAN,
	density_profile_start FLOAT,
	density_profile_type TEXT,
	density_profile_function TEXT,
	parabolic_coefficient FLOAT,
	temperature FLOAT,
	ionizable BOOLEAN,
	ionization_element TEXT,
	ionization_density FLOAT,
	ionization_initial_level INTEGER,
	ionization_max_level INTEGER,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_PlasmaElement_id" ON "PlasmaElement" (id);

CREATE TABLE "SolenoidFields" (
	id INTEGER NOT NULL,
	"S0L" FLOAT,
	"S1L" FLOAT,
	"S2L" FLOAT,
	"S3L" FLOAT,
	"S4L" FLOAT,
	"S5L" FLOAT,
	"S6L" FLOAT,
	"S7L" FLOAT,
	"S8L" FLOAT,
	"S9L" FLOAT,
	"S10L" FLOAT,
	"S11L" FLOAT,
	"S12L" FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_SolenoidFields_id" ON "SolenoidFields" (id);

CREATE TABLE "Wiggler_Magnet" (
	id INTEGER NOT NULL,
	length FLOAT,
	tilt FLOAT,
	strength FLOAT,
	peak_magnetic_field FLOAT,
	period FLOAT,
	num_periods INTEGER,
	helical BOOLEAN,
	quadratic_roll_off_x FLOAT,
	quadratic_roll_off_y FLOAT,
	transverse_gradient_x FLOAT,
	transverse_gradient_y FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_Wiggler_Magnet_id" ON "Wiggler_Magnet" (id);

CREATE TABLE "NonLinearLensMagnet" (
	id INTEGER NOT NULL,
	length FLOAT,
	tilt FLOAT,
	integrated_strength FLOAT,
	dimensional_parameter FLOAT,
	PRIMARY KEY (id)
);
CREATE INDEX "ix_NonLinearLensMagnet_id" ON "NonLinearLensMagnet" (id);

CREATE TABLE "AcceleratorElement" (
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	"MachineModel_id" INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY("MachineModel_id") REFERENCES "MachineModel" (id)
);
CREATE INDEX "ix_AcceleratorElement_name" ON "AcceleratorElement" (name);

CREATE TABLE "StandardElement" (
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_StandardElement_name" ON "StandardElement" (name);

CREATE TABLE "Element" (
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Element_name" ON "Element" (name);

CREATE TABLE "ElementPositionError" (
	id INTEGER NOT NULL,
	position_id INTEGER,
	rotation_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(position_id) REFERENCES "Position" (id),
	FOREIGN KEY(rotation_id) REFERENCES "Rotation" (id)
);
CREATE INDEX "ix_ElementPositionError_id" ON "ElementPositionError" (id);

CREATE TABLE "ElementSurvey" (
	id INTEGER NOT NULL,
	position_id INTEGER,
	rotation_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(position_id) REFERENCES "Position" (id),
	FOREIGN KEY(rotation_id) REFERENCES "Rotation" (id)
);
CREATE INDEX "ix_ElementSurvey_id" ON "ElementSurvey" (id);

CREATE TABLE "ReferencePlacement" (
	id INTEGER NOT NULL,
	element TEXT NOT NULL,
	point TEXT,
	s_offset FLOAT,
	offset_id INTEGER,
	world_offset_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(offset_id) REFERENCES "Position" (id),
	FOREIGN KEY(world_offset_id) REFERENCES "Position" (id)
);
CREATE INDEX "ix_ReferencePlacement_id" ON "ReferencePlacement" (id);

CREATE TABLE "ControlVariable" (
	name TEXT NOT NULL,
	identifier TEXT,
	dtype TEXT,
	protocol TEXT,
	units TEXT,
	description TEXT,
	read_only BOOLEAN,
	type VARCHAR(11),
	target TEXT,
	expression TEXT,
	element_dtype VARCHAR(7),
	states TEXT,
	readback TEXT,
	setpoint TEXT,
	role TEXT,
	canonical_type TEXT,
	quantity_kind TEXT,
	"update" TEXT,
	dynamics TEXT,
	"ControlsInformation_id" INTEGER,
	value_id INTEGER,
	PRIMARY KEY (name, identifier, dtype, protocol, units, description, read_only, type, target, expression, element_dtype, states, readback, setpoint, role, canonical_type, quantity_kind, "update", dynamics, "ControlsInformation_id", value_id),
	UNIQUE ("ControlsInformation_id", name),
	FOREIGN KEY("ControlsInformation_id") REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(value_id) REFERENCES "Any" (id)
);
CREATE INDEX "ix_ControlVariable_target" ON "ControlVariable" (target);
CREATE INDEX "ix_ControlVariable_setpoint" ON "ControlVariable" (setpoint);
CREATE INDEX "ix_ControlVariable_units" ON "ControlVariable" (units);
CREATE INDEX "ix_ControlVariable_expression" ON "ControlVariable" (expression);
CREATE INDEX "ix_ControlVariable_dtype" ON "ControlVariable" (dtype);
CREATE INDEX "ix_ControlVariable_description" ON "ControlVariable" (description);
CREATE INDEX "ix_ControlVariable_role" ON "ControlVariable" (role);
CREATE INDEX "ix_ControlVariable_dynamics" ON "ControlVariable" (dynamics);
CREATE INDEX "ix_ControlVariable_element_dtype" ON "ControlVariable" (element_dtype);
CREATE INDEX "ix_ControlVariable_protocol" ON "ControlVariable" (protocol);
CREATE INDEX "ix_ControlVariable_canonical_type" ON "ControlVariable" (canonical_type);
CREATE INDEX "ix_ControlVariable_read_only" ON "ControlVariable" (read_only);
CREATE INDEX "ix_ControlVariable_ControlsInformation_id" ON "ControlVariable" ("ControlsInformation_id");
CREATE INDEX "ix_ControlVariable_states" ON "ControlVariable" (states);
CREATE INDEX "ix_ControlVariable_quantity_kind" ON "ControlVariable" (quantity_kind);
CREATE INDEX "ix_ControlVariable_type" ON "ControlVariable" (type);
CREATE INDEX "ix_ControlVariable_name" ON "ControlVariable" (name);
CREATE INDEX "ix_ControlVariable_readback" ON "ControlVariable" (readback);
CREATE INDEX "ix_ControlVariable_update" ON "ControlVariable" ("update");
CREATE INDEX "ix_ControlVariable_identifier" ON "ControlVariable" (identifier);
CREATE INDEX "ix_ControlVariable_value_id" ON "ControlVariable" (value_id);
CREATE INDEX "ControlVariable_ControlsInformation_id_name_idx" ON "ControlVariable" ("ControlsInformation_id", name);

CREATE TABLE "Lighting" (
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	lights_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(lights_id) REFERENCES "LightingElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Lighting_name" ON "Lighting" (name);

CREATE TABLE "PowerSupply" (
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_PowerSupply_name" ON "PowerSupply" (name);

CREATE TABLE "SectionLattice" (
	name TEXT NOT NULL,
	master_lattice TEXT,
	geometry VARCHAR(6),
	reference_energy FLOAT,
	beampipe_aperture_type VARCHAR(11),
	beampipe_size FLOAT,
	beampipe_material TEXT,
	"MachineModel_id" INTEGER,
	space_charge_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY("MachineModel_id") REFERENCES "MachineModel" (id),
	FOREIGN KEY(space_charge_id) REFERENCES "SpaceChargeSettings" (id)
);
CREATE INDEX "ix_SectionLattice_name" ON "SectionLattice" (name);

CREATE TABLE "MachineLayout" (
	name TEXT NOT NULL,
	master_lattice TEXT,
	particle TEXT,
	"MachineModel_id" INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY("MachineModel_id") REFERENCES "MachineModel" (id)
);
CREATE INDEX "ix_MachineLayout_name" ON "MachineLayout" (name);

CREATE TABLE "MatrixTransformSimulationElement" (
	id INTEGER NOT NULL,
	apply BOOLEAN,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth FLOAT,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	c_matrix_id INTEGER,
	r_matrix_id INTEGER,
	t_matrix_id INTEGER,
	u_matrix_id INTEGER,
	spin_taylor_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(c_matrix_id) REFERENCES "MatrixValue" (id),
	FOREIGN KEY(r_matrix_id) REFERENCES "MatrixValue" (id),
	FOREIGN KEY(t_matrix_id) REFERENCES "MatrixValue" (id),
	FOREIGN KEY(u_matrix_id) REFERENCES "MatrixValue" (id),
	FOREIGN KEY(spin_taylor_id) REFERENCES "MatrixValue" (id)
);
CREATE INDEX "ix_MatrixTransformSimulationElement_id" ON "MatrixTransformSimulationElement" (id);

CREATE TABLE "ACDipoleSimulationElement" (
	id INTEGER NOT NULL,
	field_amplitude FLOAT,
	frequency FLOAT,
	phase FLOAT,
	n_kicks INTEGER,
	lsc_bins INTEGER,
	csr_enable BOOLEAN,
	lsc_enable BOOLEAN,
	tracking_method TEXT,
	mat6_calc_method TEXT,
	spin_tracking_method TEXT,
	integration_order INTEGER,
	num_steps INTEGER,
	"deltaL" FLOAT,
	csr_method TEXT,
	space_charge_method TEXT,
	csrdz FLOAT,
	smooth FLOAT,
	horizontal_offset FLOAT,
	vertical_offset FLOAT,
	field_definition TEXT,
	wakefield_definition TEXT,
	wakefield_enable BOOLEAN,
	field_reference_position TEXT,
	scale_field FLOAT,
	waveform_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(waveform_id) REFERENCES "SampledWaveform" (id)
);
CREATE INDEX "ix_ACDipoleSimulationElement_id" ON "ACDipoleSimulationElement" (id);

CREATE TABLE "Multipoles" (
	id INTEGER NOT NULL,
	"K0L_id" INTEGER,
	"K1L_id" INTEGER,
	"K2L_id" INTEGER,
	"K3L_id" INTEGER,
	"K4L_id" INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY("K0L_id") REFERENCES "Multipole" (id),
	FOREIGN KEY("K1L_id") REFERENCES "Multipole" (id),
	FOREIGN KEY("K2L_id") REFERENCES "Multipole" (id),
	FOREIGN KEY("K3L_id") REFERENCES "Multipole" (id),
	FOREIGN KEY("K4L_id") REFERENCES "Multipole" (id)
);
CREATE INDEX "ix_Multipoles_id" ON "Multipoles" (id);

CREATE TABLE "RFModulator" (
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	modulator_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(modulator_id) REFERENCES "RFModulatorElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_RFModulator_name" ON "RFModulator" (name);

CREATE TABLE "RFProtection" (
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	protection_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(protection_id) REFERENCES "RFProtectionElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_RFProtection_name" ON "RFProtection" (name);

CREATE TABLE "RFHeartbeat" (
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	heartbeat_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(heartbeat_id) REFERENCES "RFHeartbeatElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_RFHeartbeat_name" ON "RFHeartbeat" (name);

CREATE TABLE "PIDElement" (
	id INTEGER NOT NULL,
	"Kp" FLOAT,
	"Ki" FLOAT,
	"Kd" FLOAT,
	forward_channel INTEGER,
	probe_channel INTEGER,
	enable TEXT,
	disable TEXT,
	phase_range_id INTEGER,
	phase_weight_range_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(phase_range_id) REFERENCES "PIDPhaseRange" (id),
	FOREIGN KEY(phase_weight_range_id) REFERENCES "PIDWeightRange" (id)
);
CREATE INDEX "ix_PIDElement_id" ON "PIDElement" (id);

CREATE TABLE "LLRFTimings" (
	id INTEGER NOT NULL,
	klystron_forward_id INTEGER,
	klystron_reverse_id INTEGER,
	cavity_forward_id INTEGER,
	cavity_reverse_id INTEGER,
	cavity_probe_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(klystron_forward_id) REFERENCES "LLRFTiming" (id),
	FOREIGN KEY(klystron_reverse_id) REFERENCES "LLRFTiming" (id),
	FOREIGN KEY(cavity_forward_id) REFERENCES "LLRFTiming" (id),
	FOREIGN KEY(cavity_reverse_id) REFERENCES "LLRFTiming" (id),
	FOREIGN KEY(cavity_probe_id) REFERENCES "LLRFTiming" (id)
);
CREATE INDEX "ix_LLRFTimings_id" ON "LLRFTimings" (id);

CREATE TABLE "CameraDiagnosticElement" (
	id INTEGER NOT NULL,
	type TEXT,
	x_pixels INTEGER,
	y_pixels INTEGER,
	rotation FLOAT,
	flipped_horizontally BOOLEAN,
	flipped_vertically BOOLEAN,
	screen_name TEXT,
	has_led BOOLEAN,
	pixel_results_indices_id INTEGER,
	pixel_results_names_id INTEGER,
	mask_id INTEGER,
	sensor_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(pixel_results_indices_id) REFERENCES "CameraPixelResultsIndices" (id),
	FOREIGN KEY(pixel_results_names_id) REFERENCES "CameraPixelResultsNames" (id),
	FOREIGN KEY(mask_id) REFERENCES "CameraMask" (id),
	FOREIGN KEY(sensor_id) REFERENCES "CameraSensor" (id)
);
CREATE INDEX "ix_CameraDiagnosticElement_id" ON "CameraDiagnosticElement" (id);

CREATE TABLE "LaserEnergyMeter" (
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	laser_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(laser_id) REFERENCES "LaserEnergyMeterElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_LaserEnergyMeter_name" ON "LaserEnergyMeter" (name);

CREATE TABLE "LaserHalfWavePlate" (
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	laser_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(laser_id) REFERENCES "LaserHalfWavePlateElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_LaserHalfWavePlate_name" ON "LaserHalfWavePlate" (name);

CREATE TABLE "LaserMirrorElement" (
	id INTEGER NOT NULL,
	step_max FLOAT,
	vertical_channel INTEGER,
	horizontal_channel INTEGER,
	sense_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(sense_id) REFERENCES "LaserMirrorSense" (id)
);
CREATE INDEX "ix_LaserMirrorElement_id" ON "LaserMirrorElement" (id);

CREATE TABLE "LaserAttenuator" (
	maximum FLOAT,
	minimum FLOAT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_LaserAttenuator_name" ON "LaserAttenuator" (name);

CREATE TABLE "Solenoid_Magnet" (
	id INTEGER NOT NULL,
	length FLOAT,
	tilt FLOAT,
	"order" INTEGER,
	coil_radius FLOAT,
	settle_time FLOAT,
	fields_id INTEGER,
	systematic_fields_id INTEGER,
	random_fields_id INTEGER,
	field_integral_coefficients_id INTEGER,
	linear_saturation_coefficients_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(fields_id) REFERENCES "SolenoidFields" (id),
	FOREIGN KEY(systematic_fields_id) REFERENCES "SolenoidFields" (id),
	FOREIGN KEY(random_fields_id) REFERENCES "SolenoidFields" (id),
	FOREIGN KEY(field_integral_coefficients_id) REFERENCES "FieldIntegral" (id),
	FOREIGN KEY(linear_saturation_coefficients_id) REFERENCES "LinearSaturationFit" (id)
);
CREATE INDEX "ix_Solenoid_Magnet_id" ON "Solenoid_Magnet" (id);

CREATE TABLE "ReferenceElement_drawings" (
	"ReferenceElement_id" INTEGER,
	drawings TEXT,
	PRIMARY KEY ("ReferenceElement_id", drawings),
	FOREIGN KEY("ReferenceElement_id") REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_ReferenceElement_drawings_ReferenceElement_id" ON "ReferenceElement_drawings" ("ReferenceElement_id");
CREATE INDEX "ix_ReferenceElement_drawings_drawings" ON "ReferenceElement_drawings" (drawings);

CREATE TABLE "ReferenceElement_design_files" (
	"ReferenceElement_id" INTEGER,
	design_files TEXT,
	PRIMARY KEY ("ReferenceElement_id", design_files),
	FOREIGN KEY("ReferenceElement_id") REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_ReferenceElement_design_files_ReferenceElement_id" ON "ReferenceElement_design_files" ("ReferenceElement_id");
CREATE INDEX "ix_ReferenceElement_design_files_design_files" ON "ReferenceElement_design_files" (design_files);

CREATE TABLE "ShutterElement_interlocks" (
	"ShutterElement_id" INTEGER,
	interlocks TEXT,
	PRIMARY KEY ("ShutterElement_id", interlocks),
	FOREIGN KEY("ShutterElement_id") REFERENCES "ShutterElement" (id)
);
CREATE INDEX "ix_ShutterElement_interlocks_ShutterElement_id" ON "ShutterElement_interlocks" ("ShutterElement_id");
CREATE INDEX "ix_ShutterElement_interlocks_interlocks" ON "ShutterElement_interlocks" (interlocks);

CREATE TABLE "CrystalElement_lattice_constants" (
	"CrystalElement_id" INTEGER,
	lattice_constants FLOAT,
	PRIMARY KEY ("CrystalElement_id", lattice_constants),
	FOREIGN KEY("CrystalElement_id") REFERENCES "CrystalElement" (id)
);
CREATE INDEX "ix_CrystalElement_lattice_constants_lattice_constants" ON "CrystalElement_lattice_constants" (lattice_constants);
CREATE INDEX "ix_CrystalElement_lattice_constants_CrystalElement_id" ON "CrystalElement_lattice_constants" ("CrystalElement_id");

CREATE TABLE "CrystalElement_lattice_angles" (
	"CrystalElement_id" INTEGER,
	lattice_angles FLOAT,
	PRIMARY KEY ("CrystalElement_id", lattice_angles),
	FOREIGN KEY("CrystalElement_id") REFERENCES "CrystalElement" (id)
);
CREATE INDEX "ix_CrystalElement_lattice_angles_lattice_angles" ON "CrystalElement_lattice_angles" (lattice_angles);
CREATE INDEX "ix_CrystalElement_lattice_angles_CrystalElement_id" ON "CrystalElement_lattice_angles" ("CrystalElement_id");

CREATE TABLE "SampledWaveform_time" (
	"SampledWaveform_id" INTEGER,
	time FLOAT,
	PRIMARY KEY ("SampledWaveform_id", time),
	FOREIGN KEY("SampledWaveform_id") REFERENCES "SampledWaveform" (id)
);
CREATE INDEX "ix_SampledWaveform_time_time" ON "SampledWaveform_time" (time);
CREATE INDEX "ix_SampledWaveform_time_SampledWaveform_id" ON "SampledWaveform_time" ("SampledWaveform_id");

CREATE TABLE "SampledWaveform_factor" (
	"SampledWaveform_id" INTEGER,
	factor FLOAT,
	PRIMARY KEY ("SampledWaveform_id", factor),
	FOREIGN KEY("SampledWaveform_id") REFERENCES "SampledWaveform" (id)
);
CREATE INDEX "ix_SampledWaveform_factor_factor" ON "SampledWaveform_factor" (factor);
CREATE INDEX "ix_SampledWaveform_factor_SampledWaveform_id" ON "SampledWaveform_factor" ("SampledWaveform_id");

CREATE TABLE "RFMultipoleSimulationElement_knl" (
	"RFMultipoleSimulationElement_id" INTEGER,
	knl FLOAT,
	PRIMARY KEY ("RFMultipoleSimulationElement_id", knl),
	FOREIGN KEY("RFMultipoleSimulationElement_id") REFERENCES "RFMultipoleSimulationElement" (id)
);
CREATE INDEX "ix_RFMultipoleSimulationElement_knl_knl" ON "RFMultipoleSimulationElement_knl" (knl);
CREATE INDEX "ix_RFMultipoleSimulationElement_knl_RFMultipoleSimulationElement_id" ON "RFMultipoleSimulationElement_knl" ("RFMultipoleSimulationElement_id");

CREATE TABLE "RFMultipoleSimulationElement_ksl" (
	"RFMultipoleSimulationElement_id" INTEGER,
	ksl FLOAT,
	PRIMARY KEY ("RFMultipoleSimulationElement_id", ksl),
	FOREIGN KEY("RFMultipoleSimulationElement_id") REFERENCES "RFMultipoleSimulationElement" (id)
);
CREATE INDEX "ix_RFMultipoleSimulationElement_ksl_ksl" ON "RFMultipoleSimulationElement_ksl" (ksl);
CREATE INDEX "ix_RFMultipoleSimulationElement_ksl_RFMultipoleSimulationElement_id" ON "RFMultipoleSimulationElement_ksl" ("RFMultipoleSimulationElement_id");

CREATE TABLE "RFMultipoleSimulationElement_pnl" (
	"RFMultipoleSimulationElement_id" INTEGER,
	pnl FLOAT,
	PRIMARY KEY ("RFMultipoleSimulationElement_id", pnl),
	FOREIGN KEY("RFMultipoleSimulationElement_id") REFERENCES "RFMultipoleSimulationElement" (id)
);
CREATE INDEX "ix_RFMultipoleSimulationElement_pnl_RFMultipoleSimulationElement_id" ON "RFMultipoleSimulationElement_pnl" ("RFMultipoleSimulationElement_id");
CREATE INDEX "ix_RFMultipoleSimulationElement_pnl_pnl" ON "RFMultipoleSimulationElement_pnl" (pnl);

CREATE TABLE "RFMultipoleSimulationElement_psl" (
	"RFMultipoleSimulationElement_id" INTEGER,
	psl FLOAT,
	PRIMARY KEY ("RFMultipoleSimulationElement_id", psl),
	FOREIGN KEY("RFMultipoleSimulationElement_id") REFERENCES "RFMultipoleSimulationElement" (id)
);
CREATE INDEX "ix_RFMultipoleSimulationElement_psl_psl" ON "RFMultipoleSimulationElement_psl" (psl);
CREATE INDEX "ix_RFMultipoleSimulationElement_psl_RFMultipoleSimulationElement_id" ON "RFMultipoleSimulationElement_psl" ("RFMultipoleSimulationElement_id");

CREATE TABLE "FieldIntegral_coefficients" (
	"FieldIntegral_id" INTEGER,
	coefficients FLOAT,
	PRIMARY KEY ("FieldIntegral_id", coefficients),
	FOREIGN KEY("FieldIntegral_id") REFERENCES "FieldIntegral" (id)
);
CREATE INDEX "ix_FieldIntegral_coefficients_FieldIntegral_id" ON "FieldIntegral_coefficients" ("FieldIntegral_id");
CREATE INDEX "ix_FieldIntegral_coefficients_coefficients" ON "FieldIntegral_coefficients" (coefficients);

CREATE TABLE "DegaussableElement_values" (
	"DegaussableElement_id" INTEGER,
	"values" FLOAT,
	PRIMARY KEY ("DegaussableElement_id", "values"),
	FOREIGN KEY("DegaussableElement_id") REFERENCES "DegaussableElement" (id)
);
CREATE INDEX "ix_DegaussableElement_values_values" ON "DegaussableElement_values" ("values");
CREATE INDEX "ix_DegaussableElement_values_DegaussableElement_id" ON "DegaussableElement_values" ("DegaussableElement_id");

CREATE TABLE "RFCavityElement_power_calibration" (
	"RFCavityElement_id" INTEGER,
	power_calibration FLOAT,
	PRIMARY KEY ("RFCavityElement_id", power_calibration),
	FOREIGN KEY("RFCavityElement_id") REFERENCES "RFCavityElement" (id)
);
CREATE INDEX "ix_RFCavityElement_power_calibration_power_calibration" ON "RFCavityElement_power_calibration" (power_calibration);
CREATE INDEX "ix_RFCavityElement_power_calibration_RFCavityElement_id" ON "RFCavityElement_power_calibration" ("RFCavityElement_id");

CREATE TABLE "RFCavityElement_gradient_calibration" (
	"RFCavityElement_id" INTEGER,
	gradient_calibration FLOAT,
	PRIMARY KEY ("RFCavityElement_id", gradient_calibration),
	FOREIGN KEY("RFCavityElement_id") REFERENCES "RFCavityElement" (id)
);
CREATE INDEX "ix_RFCavityElement_gradient_calibration_gradient_calibration" ON "RFCavityElement_gradient_calibration" (gradient_calibration);
CREATE INDEX "ix_RFCavityElement_gradient_calibration_RFCavityElement_id" ON "RFCavityElement_gradient_calibration" ("RFCavityElement_id");

CREATE TABLE "ScreenDiagnosticElement_devices" (
	"ScreenDiagnosticElement_id" INTEGER,
	devices TEXT,
	PRIMARY KEY ("ScreenDiagnosticElement_id", devices),
	FOREIGN KEY("ScreenDiagnosticElement_id") REFERENCES "ScreenDiagnosticElement" (id)
);
CREATE INDEX "ix_ScreenDiagnosticElement_devices_ScreenDiagnosticElement_id" ON "ScreenDiagnosticElement_devices" ("ScreenDiagnosticElement_id");
CREATE INDEX "ix_ScreenDiagnosticElement_devices_devices" ON "ScreenDiagnosticElement_devices" (devices);

CREATE TABLE "CameraMask_middle" (
	"CameraMask_id" INTEGER,
	middle FLOAT,
	PRIMARY KEY ("CameraMask_id", middle),
	FOREIGN KEY("CameraMask_id") REFERENCES "CameraMask" (id)
);
CREATE INDEX "ix_CameraMask_middle_CameraMask_id" ON "CameraMask_middle" ("CameraMask_id");
CREATE INDEX "ix_CameraMask_middle_middle" ON "CameraMask_middle" (middle);

CREATE TABLE "CameraMask_radius" (
	"CameraMask_id" INTEGER,
	radius FLOAT,
	PRIMARY KEY ("CameraMask_id", radius),
	FOREIGN KEY("CameraMask_id") REFERENCES "CameraMask" (id)
);
CREATE INDEX "ix_CameraMask_radius_CameraMask_id" ON "CameraMask_radius" ("CameraMask_id");
CREATE INDEX "ix_CameraMask_radius_radius" ON "CameraMask_radius" (radius);

CREATE TABLE "CameraMask_maximum" (
	"CameraMask_id" INTEGER,
	maximum FLOAT,
	PRIMARY KEY ("CameraMask_id", maximum),
	FOREIGN KEY("CameraMask_id") REFERENCES "CameraMask" (id)
);
CREATE INDEX "ix_CameraMask_maximum_CameraMask_id" ON "CameraMask_maximum" ("CameraMask_id");
CREATE INDEX "ix_CameraMask_maximum_maximum" ON "CameraMask_maximum" (maximum);

CREATE TABLE "CameraSensor_middle" (
	"CameraSensor_id" INTEGER,
	middle FLOAT,
	PRIMARY KEY ("CameraSensor_id", middle),
	FOREIGN KEY("CameraSensor_id") REFERENCES "CameraSensor" (id)
);
CREATE INDEX "ix_CameraSensor_middle_CameraSensor_id" ON "CameraSensor_middle" ("CameraSensor_id");
CREATE INDEX "ix_CameraSensor_middle_middle" ON "CameraSensor_middle" (middle);

CREATE TABLE "CameraSensor_minimum" (
	"CameraSensor_id" INTEGER,
	minimum FLOAT,
	PRIMARY KEY ("CameraSensor_id", minimum),
	FOREIGN KEY("CameraSensor_id") REFERENCES "CameraSensor" (id)
);
CREATE INDEX "ix_CameraSensor_minimum_CameraSensor_id" ON "CameraSensor_minimum" ("CameraSensor_id");
CREATE INDEX "ix_CameraSensor_minimum_minimum" ON "CameraSensor_minimum" (minimum);

CREATE TABLE "CameraSensor_maximum" (
	"CameraSensor_id" INTEGER,
	maximum FLOAT,
	PRIMARY KEY ("CameraSensor_id", maximum),
	FOREIGN KEY("CameraSensor_id") REFERENCES "CameraSensor" (id)
);
CREATE INDEX "ix_CameraSensor_maximum_CameraSensor_id" ON "CameraSensor_maximum" ("CameraSensor_id");
CREATE INDEX "ix_CameraSensor_maximum_maximum" ON "CameraSensor_maximum" (maximum);

CREATE TABLE "CameraSensor_operating_middle" (
	"CameraSensor_id" INTEGER,
	operating_middle FLOAT,
	PRIMARY KEY ("CameraSensor_id", operating_middle),
	FOREIGN KEY("CameraSensor_id") REFERENCES "CameraSensor" (id)
);
CREATE INDEX "ix_CameraSensor_operating_middle_CameraSensor_id" ON "CameraSensor_operating_middle" ("CameraSensor_id");
CREATE INDEX "ix_CameraSensor_operating_middle_operating_middle" ON "CameraSensor_operating_middle" (operating_middle);

CREATE TABLE "CameraSensor_mechanical_middle" (
	"CameraSensor_id" INTEGER,
	mechanical_middle FLOAT,
	PRIMARY KEY ("CameraSensor_id", mechanical_middle),
	FOREIGN KEY("CameraSensor_id") REFERENCES "CameraSensor" (id)
);
CREATE INDEX "ix_CameraSensor_mechanical_middle_mechanical_middle" ON "CameraSensor_mechanical_middle" (mechanical_middle);
CREATE INDEX "ix_CameraSensor_mechanical_middle_CameraSensor_id" ON "CameraSensor_mechanical_middle" ("CameraSensor_id");

CREATE TABLE "PlasmaElement_density_profile_positions" (
	"PlasmaElement_id" INTEGER,
	density_profile_positions FLOAT,
	PRIMARY KEY ("PlasmaElement_id", density_profile_positions),
	FOREIGN KEY("PlasmaElement_id") REFERENCES "PlasmaElement" (id)
);
CREATE INDEX "ix_PlasmaElement_density_profile_positions_density_profile_positions" ON "PlasmaElement_density_profile_positions" (density_profile_positions);
CREATE INDEX "ix_PlasmaElement_density_profile_positions_PlasmaElement_id" ON "PlasmaElement_density_profile_positions" ("PlasmaElement_id");

CREATE TABLE "PlasmaElement_density_profile_values" (
	"PlasmaElement_id" INTEGER,
	density_profile_values FLOAT,
	PRIMARY KEY ("PlasmaElement_id", density_profile_values),
	FOREIGN KEY("PlasmaElement_id") REFERENCES "PlasmaElement" (id)
);
CREATE INDEX "ix_PlasmaElement_density_profile_values_density_profile_values" ON "PlasmaElement_density_profile_values" (density_profile_values);
CREATE INDEX "ix_PlasmaElement_density_profile_values_PlasmaElement_id" ON "PlasmaElement_density_profile_values" ("PlasmaElement_id");

CREATE TABLE "PhysicalElement" (
	id INTEGER NOT NULL,
	length FLOAT,
	physical_angle FLOAT,
	s FLOAT,
	s_point TEXT,
	middle_id INTEGER,
	datum_id INTEGER,
	rotation_id INTEGER,
	global_rotation_id INTEGER,
	error_id INTEGER,
	survey_id INTEGER,
	reference_placement_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(middle_id) REFERENCES "Position" (id),
	FOREIGN KEY(datum_id) REFERENCES "Position" (id),
	FOREIGN KEY(rotation_id) REFERENCES "Rotation" (id),
	FOREIGN KEY(global_rotation_id) REFERENCES "Rotation" (id),
	FOREIGN KEY(error_id) REFERENCES "ElementPositionError" (id),
	FOREIGN KEY(survey_id) REFERENCES "ElementSurvey" (id),
	FOREIGN KEY(reference_placement_id) REFERENCES "ReferencePlacement" (id)
);
CREATE INDEX "ix_PhysicalElement_id" ON "PhysicalElement" (id);

CREATE TABLE "MagneticElement" (
	id INTEGER NOT NULL,
	"order" INTEGER,
	skew BOOLEAN,
	length FLOAT,
	settle_time FLOAT,
	gap FLOAT,
	bore FLOAT,
	plane VARCHAR(10),
	width FLOAT,
	tilt FLOAT,
	edge_field_integral FLOAT,
	edge_field_integral_entrance FLOAT,
	edge_field_integral_exit FLOAT,
	exit_gap FLOAT,
	fringe_k0 FLOAT,
	fringe_k1 FLOAT,
	fringe_k3 FLOAT,
	fringe_k4 FLOAT,
	fringe_k5 FLOAT,
	fringe_k6 FLOAT,
	fringe_field_coefficient FLOAT,
	gradient FLOAT,
	angle FLOAT,
	multipoles_id INTEGER,
	systematic_multipoles_id INTEGER,
	random_multipoles_id INTEGER,
	field_integral_coefficients_id INTEGER,
	linear_saturation_coefficients_id INTEGER,
	entrance_edge_angle_id INTEGER,
	exit_edge_angle_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(systematic_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(random_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(field_integral_coefficients_id) REFERENCES "FieldIntegral" (id),
	FOREIGN KEY(linear_saturation_coefficients_id) REFERENCES "LinearSaturationFit" (id),
	FOREIGN KEY(entrance_edge_angle_id) REFERENCES "Any" (id),
	FOREIGN KEY(exit_edge_angle_id) REFERENCES "Any" (id)
);
CREATE INDEX "ix_MagneticElement_id" ON "MagneticElement" (id);

CREATE TABLE "PID" (
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	pid_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(pid_id) REFERENCES "PIDElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_PID_name" ON "PID" (name);

CREATE TABLE "LowLevelRFElement" (
	id INTEGER NOT NULL,
	max_amplitude FLOAT,
	crest_phase FLOAT,
	trace_id INTEGER,
	channel_names_id INTEGER,
	timings_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(trace_id) REFERENCES "Trace" (id),
	FOREIGN KEY(channel_names_id) REFERENCES "ChannelNames" (id),
	FOREIGN KEY(timings_id) REFERENCES "LLRFTimings" (id)
);
CREATE INDEX "ix_LowLevelRFElement_id" ON "LowLevelRFElement" (id);

CREATE TABLE "LaserMirror" (
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	laser_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(laser_id) REFERENCES "LaserMirrorElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_LaserMirror_name" ON "LaserMirror" (name);

CREATE TABLE "DipoleMagnet" (
	id INTEGER NOT NULL,
	"order" INTEGER,
	skew BOOLEAN,
	length FLOAT,
	settle_time FLOAT,
	gap FLOAT,
	bore FLOAT,
	plane VARCHAR(10),
	width FLOAT,
	tilt FLOAT,
	edge_field_integral FLOAT,
	edge_field_integral_entrance FLOAT,
	edge_field_integral_exit FLOAT,
	exit_gap FLOAT,
	fringe_k0 FLOAT,
	fringe_k1 FLOAT,
	fringe_k3 FLOAT,
	fringe_k4 FLOAT,
	fringe_k5 FLOAT,
	fringe_k6 FLOAT,
	fringe_field_coefficient FLOAT,
	gradient FLOAT,
	angle FLOAT,
	multipoles_id INTEGER,
	systematic_multipoles_id INTEGER,
	random_multipoles_id INTEGER,
	field_integral_coefficients_id INTEGER,
	linear_saturation_coefficients_id INTEGER,
	entrance_edge_angle_id INTEGER,
	exit_edge_angle_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(systematic_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(random_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(field_integral_coefficients_id) REFERENCES "FieldIntegral" (id),
	FOREIGN KEY(linear_saturation_coefficients_id) REFERENCES "LinearSaturationFit" (id),
	FOREIGN KEY(entrance_edge_angle_id) REFERENCES "Any" (id),
	FOREIGN KEY(exit_edge_angle_id) REFERENCES "Any" (id)
);
CREATE INDEX "ix_DipoleMagnet_id" ON "DipoleMagnet" (id);

CREATE TABLE "QuadrupoleMagnet" (
	id INTEGER NOT NULL,
	"order" INTEGER,
	skew BOOLEAN,
	length FLOAT,
	settle_time FLOAT,
	gap FLOAT,
	bore FLOAT,
	plane VARCHAR(10),
	width FLOAT,
	tilt FLOAT,
	edge_field_integral FLOAT,
	edge_field_integral_entrance FLOAT,
	edge_field_integral_exit FLOAT,
	exit_gap FLOAT,
	fringe_k0 FLOAT,
	fringe_k1 FLOAT,
	fringe_k3 FLOAT,
	fringe_k4 FLOAT,
	fringe_k5 FLOAT,
	fringe_k6 FLOAT,
	fringe_field_coefficient FLOAT,
	gradient FLOAT,
	angle FLOAT,
	multipoles_id INTEGER,
	systematic_multipoles_id INTEGER,
	random_multipoles_id INTEGER,
	field_integral_coefficients_id INTEGER,
	linear_saturation_coefficients_id INTEGER,
	entrance_edge_angle_id INTEGER,
	exit_edge_angle_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(systematic_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(random_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(field_integral_coefficients_id) REFERENCES "FieldIntegral" (id),
	FOREIGN KEY(linear_saturation_coefficients_id) REFERENCES "LinearSaturationFit" (id),
	FOREIGN KEY(entrance_edge_angle_id) REFERENCES "Any" (id),
	FOREIGN KEY(exit_edge_angle_id) REFERENCES "Any" (id)
);
CREATE INDEX "ix_QuadrupoleMagnet_id" ON "QuadrupoleMagnet" (id);

CREATE TABLE "SextupoleMagnet" (
	id INTEGER NOT NULL,
	"order" INTEGER,
	skew BOOLEAN,
	length FLOAT,
	settle_time FLOAT,
	gap FLOAT,
	bore FLOAT,
	plane VARCHAR(10),
	width FLOAT,
	tilt FLOAT,
	edge_field_integral FLOAT,
	edge_field_integral_entrance FLOAT,
	edge_field_integral_exit FLOAT,
	exit_gap FLOAT,
	fringe_k0 FLOAT,
	fringe_k1 FLOAT,
	fringe_k3 FLOAT,
	fringe_k4 FLOAT,
	fringe_k5 FLOAT,
	fringe_k6 FLOAT,
	fringe_field_coefficient FLOAT,
	gradient FLOAT,
	angle FLOAT,
	multipoles_id INTEGER,
	systematic_multipoles_id INTEGER,
	random_multipoles_id INTEGER,
	field_integral_coefficients_id INTEGER,
	linear_saturation_coefficients_id INTEGER,
	entrance_edge_angle_id INTEGER,
	exit_edge_angle_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(systematic_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(random_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(field_integral_coefficients_id) REFERENCES "FieldIntegral" (id),
	FOREIGN KEY(linear_saturation_coefficients_id) REFERENCES "LinearSaturationFit" (id),
	FOREIGN KEY(entrance_edge_angle_id) REFERENCES "Any" (id),
	FOREIGN KEY(exit_edge_angle_id) REFERENCES "Any" (id)
);
CREATE INDEX "ix_SextupoleMagnet_id" ON "SextupoleMagnet" (id);

CREATE TABLE "OctupoleMagnet" (
	id INTEGER NOT NULL,
	"order" INTEGER,
	skew BOOLEAN,
	length FLOAT,
	settle_time FLOAT,
	gap FLOAT,
	bore FLOAT,
	plane VARCHAR(10),
	width FLOAT,
	tilt FLOAT,
	edge_field_integral FLOAT,
	edge_field_integral_entrance FLOAT,
	edge_field_integral_exit FLOAT,
	exit_gap FLOAT,
	fringe_k0 FLOAT,
	fringe_k1 FLOAT,
	fringe_k3 FLOAT,
	fringe_k4 FLOAT,
	fringe_k5 FLOAT,
	fringe_k6 FLOAT,
	fringe_field_coefficient FLOAT,
	gradient FLOAT,
	angle FLOAT,
	multipoles_id INTEGER,
	systematic_multipoles_id INTEGER,
	random_multipoles_id INTEGER,
	field_integral_coefficients_id INTEGER,
	linear_saturation_coefficients_id INTEGER,
	entrance_edge_angle_id INTEGER,
	exit_edge_angle_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(systematic_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(random_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(field_integral_coefficients_id) REFERENCES "FieldIntegral" (id),
	FOREIGN KEY(linear_saturation_coefficients_id) REFERENCES "LinearSaturationFit" (id),
	FOREIGN KEY(entrance_edge_angle_id) REFERENCES "Any" (id),
	FOREIGN KEY(exit_edge_angle_id) REFERENCES "Any" (id)
);
CREATE INDEX "ix_OctupoleMagnet_id" ON "OctupoleMagnet" (id);

CREATE TABLE "Decapole_Magnet" (
	id INTEGER NOT NULL,
	"order" INTEGER,
	skew BOOLEAN,
	length FLOAT,
	settle_time FLOAT,
	gap FLOAT,
	bore FLOAT,
	plane VARCHAR(10),
	width FLOAT,
	tilt FLOAT,
	edge_field_integral FLOAT,
	edge_field_integral_entrance FLOAT,
	edge_field_integral_exit FLOAT,
	exit_gap FLOAT,
	fringe_k0 FLOAT,
	fringe_k1 FLOAT,
	fringe_k3 FLOAT,
	fringe_k4 FLOAT,
	fringe_k5 FLOAT,
	fringe_k6 FLOAT,
	fringe_field_coefficient FLOAT,
	gradient FLOAT,
	angle FLOAT,
	multipoles_id INTEGER,
	systematic_multipoles_id INTEGER,
	random_multipoles_id INTEGER,
	field_integral_coefficients_id INTEGER,
	linear_saturation_coefficients_id INTEGER,
	entrance_edge_angle_id INTEGER,
	exit_edge_angle_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(systematic_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(random_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(field_integral_coefficients_id) REFERENCES "FieldIntegral" (id),
	FOREIGN KEY(linear_saturation_coefficients_id) REFERENCES "LinearSaturationFit" (id),
	FOREIGN KEY(entrance_edge_angle_id) REFERENCES "Any" (id),
	FOREIGN KEY(exit_edge_angle_id) REFERENCES "Any" (id)
);
CREATE INDEX "ix_Decapole_Magnet_id" ON "Decapole_Magnet" (id);

CREATE TABLE "Corrector_Magnet" (
	id INTEGER NOT NULL,
	horizontal_kick FLOAT,
	vertical_kick FLOAT,
	"order" INTEGER,
	skew BOOLEAN,
	length FLOAT,
	settle_time FLOAT,
	gap FLOAT,
	bore FLOAT,
	plane VARCHAR(10),
	width FLOAT,
	tilt FLOAT,
	edge_field_integral FLOAT,
	edge_field_integral_entrance FLOAT,
	edge_field_integral_exit FLOAT,
	exit_gap FLOAT,
	fringe_k0 FLOAT,
	fringe_k1 FLOAT,
	fringe_k3 FLOAT,
	fringe_k4 FLOAT,
	fringe_k5 FLOAT,
	fringe_k6 FLOAT,
	fringe_field_coefficient FLOAT,
	gradient FLOAT,
	angle FLOAT,
	multipoles_id INTEGER,
	systematic_multipoles_id INTEGER,
	random_multipoles_id INTEGER,
	field_integral_coefficients_id INTEGER,
	linear_saturation_coefficients_id INTEGER,
	entrance_edge_angle_id INTEGER,
	exit_edge_angle_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(systematic_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(random_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(field_integral_coefficients_id) REFERENCES "FieldIntegral" (id),
	FOREIGN KEY(linear_saturation_coefficients_id) REFERENCES "LinearSaturationFit" (id),
	FOREIGN KEY(entrance_edge_angle_id) REFERENCES "Any" (id),
	FOREIGN KEY(exit_edge_angle_id) REFERENCES "Any" (id)
);
CREATE INDEX "ix_Corrector_Magnet_id" ON "Corrector_Magnet" (id);

CREATE TABLE "CombinedSolenoidQuadrupoleMagnet" (
	id INTEGER NOT NULL,
	"order" INTEGER,
	skew BOOLEAN,
	length FLOAT,
	settle_time FLOAT,
	gap FLOAT,
	bore FLOAT,
	plane VARCHAR(10),
	width FLOAT,
	tilt FLOAT,
	edge_field_integral FLOAT,
	edge_field_integral_entrance FLOAT,
	edge_field_integral_exit FLOAT,
	exit_gap FLOAT,
	fringe_k0 FLOAT,
	fringe_k1 FLOAT,
	fringe_k3 FLOAT,
	fringe_k4 FLOAT,
	fringe_k5 FLOAT,
	fringe_k6 FLOAT,
	fringe_field_coefficient FLOAT,
	gradient FLOAT,
	angle FLOAT,
	solenoid_fields_id INTEGER,
	multipoles_id INTEGER,
	systematic_multipoles_id INTEGER,
	random_multipoles_id INTEGER,
	field_integral_coefficients_id INTEGER,
	linear_saturation_coefficients_id INTEGER,
	entrance_edge_angle_id INTEGER,
	exit_edge_angle_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(solenoid_fields_id) REFERENCES "SolenoidFields" (id),
	FOREIGN KEY(multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(systematic_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(random_multipoles_id) REFERENCES "Multipoles" (id),
	FOREIGN KEY(field_integral_coefficients_id) REFERENCES "FieldIntegral" (id),
	FOREIGN KEY(linear_saturation_coefficients_id) REFERENCES "LinearSaturationFit" (id),
	FOREIGN KEY(entrance_edge_angle_id) REFERENCES "Any" (id),
	FOREIGN KEY(exit_edge_angle_id) REFERENCES "Any" (id)
);
CREATE INDEX "ix_CombinedSolenoidQuadrupoleMagnet_id" ON "CombinedSolenoidQuadrupoleMagnet" (id);

CREATE TABLE "AcceleratorElement_alias" (
	"AcceleratorElement_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("AcceleratorElement_name", alias),
	FOREIGN KEY("AcceleratorElement_name") REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_AcceleratorElement_alias_AcceleratorElement_name" ON "AcceleratorElement_alias" ("AcceleratorElement_name");
CREATE INDEX "ix_AcceleratorElement_alias_alias" ON "AcceleratorElement_alias" (alias);

CREATE TABLE "AcceleratorElement_inputs" (
	"AcceleratorElement_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("AcceleratorElement_name", inputs),
	FOREIGN KEY("AcceleratorElement_name") REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_AcceleratorElement_inputs_inputs" ON "AcceleratorElement_inputs" (inputs);
CREATE INDEX "ix_AcceleratorElement_inputs_AcceleratorElement_name" ON "AcceleratorElement_inputs" ("AcceleratorElement_name");

CREATE TABLE "AcceleratorElement_outputs" (
	"AcceleratorElement_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("AcceleratorElement_name", outputs),
	FOREIGN KEY("AcceleratorElement_name") REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_AcceleratorElement_outputs_outputs" ON "AcceleratorElement_outputs" (outputs);
CREATE INDEX "ix_AcceleratorElement_outputs_AcceleratorElement_name" ON "AcceleratorElement_outputs" ("AcceleratorElement_name");

CREATE TABLE "AcceleratorElement_upstream" (
	"AcceleratorElement_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("AcceleratorElement_name", upstream_name),
	FOREIGN KEY("AcceleratorElement_name") REFERENCES "AcceleratorElement" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_AcceleratorElement_upstream_AcceleratorElement_name" ON "AcceleratorElement_upstream" ("AcceleratorElement_name");
CREATE INDEX "ix_AcceleratorElement_upstream_upstream_name" ON "AcceleratorElement_upstream" (upstream_name);

CREATE TABLE "AcceleratorElement_downstream" (
	"AcceleratorElement_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("AcceleratorElement_name", downstream_name),
	FOREIGN KEY("AcceleratorElement_name") REFERENCES "AcceleratorElement" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_AcceleratorElement_downstream_downstream_name" ON "AcceleratorElement_downstream" (downstream_name);
CREATE INDEX "ix_AcceleratorElement_downstream_AcceleratorElement_name" ON "AcceleratorElement_downstream" ("AcceleratorElement_name");

CREATE TABLE "StandardElement_alias" (
	"StandardElement_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("StandardElement_name", alias),
	FOREIGN KEY("StandardElement_name") REFERENCES "StandardElement" (name)
);
CREATE INDEX "ix_StandardElement_alias_alias" ON "StandardElement_alias" (alias);
CREATE INDEX "ix_StandardElement_alias_StandardElement_name" ON "StandardElement_alias" ("StandardElement_name");

CREATE TABLE "StandardElement_inputs" (
	"StandardElement_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("StandardElement_name", inputs),
	FOREIGN KEY("StandardElement_name") REFERENCES "StandardElement" (name)
);
CREATE INDEX "ix_StandardElement_inputs_inputs" ON "StandardElement_inputs" (inputs);
CREATE INDEX "ix_StandardElement_inputs_StandardElement_name" ON "StandardElement_inputs" ("StandardElement_name");

CREATE TABLE "StandardElement_outputs" (
	"StandardElement_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("StandardElement_name", outputs),
	FOREIGN KEY("StandardElement_name") REFERENCES "StandardElement" (name)
);
CREATE INDEX "ix_StandardElement_outputs_outputs" ON "StandardElement_outputs" (outputs);
CREATE INDEX "ix_StandardElement_outputs_StandardElement_name" ON "StandardElement_outputs" ("StandardElement_name");

CREATE TABLE "StandardElement_upstream" (
	"StandardElement_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("StandardElement_name", upstream_name),
	FOREIGN KEY("StandardElement_name") REFERENCES "StandardElement" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_StandardElement_upstream_upstream_name" ON "StandardElement_upstream" (upstream_name);
CREATE INDEX "ix_StandardElement_upstream_StandardElement_name" ON "StandardElement_upstream" ("StandardElement_name");

CREATE TABLE "StandardElement_downstream" (
	"StandardElement_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("StandardElement_name", downstream_name),
	FOREIGN KEY("StandardElement_name") REFERENCES "StandardElement" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_StandardElement_downstream_downstream_name" ON "StandardElement_downstream" (downstream_name);
CREATE INDEX "ix_StandardElement_downstream_StandardElement_name" ON "StandardElement_downstream" ("StandardElement_name");

CREATE TABLE "Element_alias" (
	"Element_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Element_name", alias),
	FOREIGN KEY("Element_name") REFERENCES "Element" (name)
);
CREATE INDEX "ix_Element_alias_Element_name" ON "Element_alias" ("Element_name");
CREATE INDEX "ix_Element_alias_alias" ON "Element_alias" (alias);

CREATE TABLE "Element_inputs" (
	"Element_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Element_name", inputs),
	FOREIGN KEY("Element_name") REFERENCES "Element" (name)
);
CREATE INDEX "ix_Element_inputs_inputs" ON "Element_inputs" (inputs);
CREATE INDEX "ix_Element_inputs_Element_name" ON "Element_inputs" ("Element_name");

CREATE TABLE "Element_outputs" (
	"Element_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Element_name", outputs),
	FOREIGN KEY("Element_name") REFERENCES "Element" (name)
);
CREATE INDEX "ix_Element_outputs_outputs" ON "Element_outputs" (outputs);
CREATE INDEX "ix_Element_outputs_Element_name" ON "Element_outputs" ("Element_name");

CREATE TABLE "Element_upstream" (
	"Element_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Element_name", upstream_name),
	FOREIGN KEY("Element_name") REFERENCES "Element" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Element_upstream_upstream_name" ON "Element_upstream" (upstream_name);
CREATE INDEX "ix_Element_upstream_Element_name" ON "Element_upstream" ("Element_name");

CREATE TABLE "Element_downstream" (
	"Element_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Element_name", downstream_name),
	FOREIGN KEY("Element_name") REFERENCES "Element" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Element_downstream_downstream_name" ON "Element_downstream" (downstream_name);
CREATE INDEX "ix_Element_downstream_Element_name" ON "Element_downstream" ("Element_name");

CREATE TABLE "ControlVariable_shape" (
	"ControlVariable_name" TEXT,
	shape_id INTEGER,
	PRIMARY KEY ("ControlVariable_name", shape_id),
	FOREIGN KEY("ControlVariable_name") REFERENCES "ControlVariable" (name),
	FOREIGN KEY(shape_id) REFERENCES "Any" (id)
);
CREATE INDEX "ix_ControlVariable_shape_ControlVariable_name" ON "ControlVariable_shape" ("ControlVariable_name");
CREATE INDEX "ix_ControlVariable_shape_shape_id" ON "ControlVariable_shape" (shape_id);

CREATE TABLE "Lighting_alias" (
	"Lighting_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Lighting_name", alias),
	FOREIGN KEY("Lighting_name") REFERENCES "Lighting" (name)
);
CREATE INDEX "ix_Lighting_alias_Lighting_name" ON "Lighting_alias" ("Lighting_name");
CREATE INDEX "ix_Lighting_alias_alias" ON "Lighting_alias" (alias);

CREATE TABLE "Lighting_inputs" (
	"Lighting_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Lighting_name", inputs),
	FOREIGN KEY("Lighting_name") REFERENCES "Lighting" (name)
);
CREATE INDEX "ix_Lighting_inputs_Lighting_name" ON "Lighting_inputs" ("Lighting_name");
CREATE INDEX "ix_Lighting_inputs_inputs" ON "Lighting_inputs" (inputs);

CREATE TABLE "Lighting_outputs" (
	"Lighting_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Lighting_name", outputs),
	FOREIGN KEY("Lighting_name") REFERENCES "Lighting" (name)
);
CREATE INDEX "ix_Lighting_outputs_outputs" ON "Lighting_outputs" (outputs);
CREATE INDEX "ix_Lighting_outputs_Lighting_name" ON "Lighting_outputs" ("Lighting_name");

CREATE TABLE "Lighting_upstream" (
	"Lighting_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Lighting_name", upstream_name),
	FOREIGN KEY("Lighting_name") REFERENCES "Lighting" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Lighting_upstream_upstream_name" ON "Lighting_upstream" (upstream_name);
CREATE INDEX "ix_Lighting_upstream_Lighting_name" ON "Lighting_upstream" ("Lighting_name");

CREATE TABLE "Lighting_downstream" (
	"Lighting_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Lighting_name", downstream_name),
	FOREIGN KEY("Lighting_name") REFERENCES "Lighting" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Lighting_downstream_Lighting_name" ON "Lighting_downstream" ("Lighting_name");
CREATE INDEX "ix_Lighting_downstream_downstream_name" ON "Lighting_downstream" (downstream_name);

CREATE TABLE "PowerSupply_alias" (
	"PowerSupply_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("PowerSupply_name", alias),
	FOREIGN KEY("PowerSupply_name") REFERENCES "PowerSupply" (name)
);
CREATE INDEX "ix_PowerSupply_alias_PowerSupply_name" ON "PowerSupply_alias" ("PowerSupply_name");
CREATE INDEX "ix_PowerSupply_alias_alias" ON "PowerSupply_alias" (alias);

CREATE TABLE "PowerSupply_inputs" (
	"PowerSupply_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("PowerSupply_name", inputs),
	FOREIGN KEY("PowerSupply_name") REFERENCES "PowerSupply" (name)
);
CREATE INDEX "ix_PowerSupply_inputs_PowerSupply_name" ON "PowerSupply_inputs" ("PowerSupply_name");
CREATE INDEX "ix_PowerSupply_inputs_inputs" ON "PowerSupply_inputs" (inputs);

CREATE TABLE "PowerSupply_outputs" (
	"PowerSupply_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("PowerSupply_name", outputs),
	FOREIGN KEY("PowerSupply_name") REFERENCES "PowerSupply" (name)
);
CREATE INDEX "ix_PowerSupply_outputs_outputs" ON "PowerSupply_outputs" (outputs);
CREATE INDEX "ix_PowerSupply_outputs_PowerSupply_name" ON "PowerSupply_outputs" ("PowerSupply_name");

CREATE TABLE "PowerSupply_upstream" (
	"PowerSupply_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("PowerSupply_name", upstream_name),
	FOREIGN KEY("PowerSupply_name") REFERENCES "PowerSupply" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_PowerSupply_upstream_PowerSupply_name" ON "PowerSupply_upstream" ("PowerSupply_name");
CREATE INDEX "ix_PowerSupply_upstream_upstream_name" ON "PowerSupply_upstream" (upstream_name);

CREATE TABLE "PowerSupply_downstream" (
	"PowerSupply_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("PowerSupply_name", downstream_name),
	FOREIGN KEY("PowerSupply_name") REFERENCES "PowerSupply" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_PowerSupply_downstream_downstream_name" ON "PowerSupply_downstream" (downstream_name);
CREATE INDEX "ix_PowerSupply_downstream_PowerSupply_name" ON "PowerSupply_downstream" ("PowerSupply_name");

CREATE TABLE "SectionLattice_elements" (
	"SectionLattice_name" TEXT,
	elements TEXT,
	PRIMARY KEY ("SectionLattice_name", elements),
	FOREIGN KEY("SectionLattice_name") REFERENCES "SectionLattice" (name)
);
CREATE INDEX "ix_SectionLattice_elements_SectionLattice_name" ON "SectionLattice_elements" ("SectionLattice_name");
CREATE INDEX "ix_SectionLattice_elements_elements" ON "SectionLattice_elements" (elements);

CREATE TABLE "MachineLayout_sections" (
	"MachineLayout_name" TEXT,
	sections TEXT,
	PRIMARY KEY ("MachineLayout_name", sections),
	FOREIGN KEY("MachineLayout_name") REFERENCES "MachineLayout" (name)
);
CREATE INDEX "ix_MachineLayout_sections_MachineLayout_name" ON "MachineLayout_sections" ("MachineLayout_name");
CREATE INDEX "ix_MachineLayout_sections_sections" ON "MachineLayout_sections" (sections);

CREATE TABLE "MachineLayout_passes" (
	"MachineLayout_name" TEXT,
	passes_id INTEGER,
	PRIMARY KEY ("MachineLayout_name", passes_id),
	FOREIGN KEY("MachineLayout_name") REFERENCES "MachineLayout" (name),
	FOREIGN KEY(passes_id) REFERENCES "LayoutPass" (id)
);
CREATE INDEX "ix_MachineLayout_passes_MachineLayout_name" ON "MachineLayout_passes" ("MachineLayout_name");
CREATE INDEX "ix_MachineLayout_passes_passes_id" ON "MachineLayout_passes" (passes_id);

CREATE TABLE "ACDipoleSimulationElement_ramp" (
	"ACDipoleSimulationElement_id" INTEGER,
	ramp INTEGER,
	PRIMARY KEY ("ACDipoleSimulationElement_id", ramp),
	FOREIGN KEY("ACDipoleSimulationElement_id") REFERENCES "ACDipoleSimulationElement" (id)
);
CREATE INDEX "ix_ACDipoleSimulationElement_ramp_ACDipoleSimulationElement_id" ON "ACDipoleSimulationElement_ramp" ("ACDipoleSimulationElement_id");
CREATE INDEX "ix_ACDipoleSimulationElement_ramp_ramp" ON "ACDipoleSimulationElement_ramp" (ramp);

CREATE TABLE "RFModulator_alias" (
	"RFModulator_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("RFModulator_name", alias),
	FOREIGN KEY("RFModulator_name") REFERENCES "RFModulator" (name)
);
CREATE INDEX "ix_RFModulator_alias_alias" ON "RFModulator_alias" (alias);
CREATE INDEX "ix_RFModulator_alias_RFModulator_name" ON "RFModulator_alias" ("RFModulator_name");

CREATE TABLE "RFModulator_inputs" (
	"RFModulator_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("RFModulator_name", inputs),
	FOREIGN KEY("RFModulator_name") REFERENCES "RFModulator" (name)
);
CREATE INDEX "ix_RFModulator_inputs_inputs" ON "RFModulator_inputs" (inputs);
CREATE INDEX "ix_RFModulator_inputs_RFModulator_name" ON "RFModulator_inputs" ("RFModulator_name");

CREATE TABLE "RFModulator_outputs" (
	"RFModulator_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("RFModulator_name", outputs),
	FOREIGN KEY("RFModulator_name") REFERENCES "RFModulator" (name)
);
CREATE INDEX "ix_RFModulator_outputs_RFModulator_name" ON "RFModulator_outputs" ("RFModulator_name");
CREATE INDEX "ix_RFModulator_outputs_outputs" ON "RFModulator_outputs" (outputs);

CREATE TABLE "RFModulator_upstream" (
	"RFModulator_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("RFModulator_name", upstream_name),
	FOREIGN KEY("RFModulator_name") REFERENCES "RFModulator" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_RFModulator_upstream_RFModulator_name" ON "RFModulator_upstream" ("RFModulator_name");
CREATE INDEX "ix_RFModulator_upstream_upstream_name" ON "RFModulator_upstream" (upstream_name);

CREATE TABLE "RFModulator_downstream" (
	"RFModulator_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("RFModulator_name", downstream_name),
	FOREIGN KEY("RFModulator_name") REFERENCES "RFModulator" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_RFModulator_downstream_RFModulator_name" ON "RFModulator_downstream" ("RFModulator_name");
CREATE INDEX "ix_RFModulator_downstream_downstream_name" ON "RFModulator_downstream" (downstream_name);

CREATE TABLE "RFProtection_alias" (
	"RFProtection_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("RFProtection_name", alias),
	FOREIGN KEY("RFProtection_name") REFERENCES "RFProtection" (name)
);
CREATE INDEX "ix_RFProtection_alias_alias" ON "RFProtection_alias" (alias);
CREATE INDEX "ix_RFProtection_alias_RFProtection_name" ON "RFProtection_alias" ("RFProtection_name");

CREATE TABLE "RFProtection_inputs" (
	"RFProtection_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("RFProtection_name", inputs),
	FOREIGN KEY("RFProtection_name") REFERENCES "RFProtection" (name)
);
CREATE INDEX "ix_RFProtection_inputs_RFProtection_name" ON "RFProtection_inputs" ("RFProtection_name");
CREATE INDEX "ix_RFProtection_inputs_inputs" ON "RFProtection_inputs" (inputs);

CREATE TABLE "RFProtection_outputs" (
	"RFProtection_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("RFProtection_name", outputs),
	FOREIGN KEY("RFProtection_name") REFERENCES "RFProtection" (name)
);
CREATE INDEX "ix_RFProtection_outputs_RFProtection_name" ON "RFProtection_outputs" ("RFProtection_name");
CREATE INDEX "ix_RFProtection_outputs_outputs" ON "RFProtection_outputs" (outputs);

CREATE TABLE "RFProtection_upstream" (
	"RFProtection_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("RFProtection_name", upstream_name),
	FOREIGN KEY("RFProtection_name") REFERENCES "RFProtection" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_RFProtection_upstream_RFProtection_name" ON "RFProtection_upstream" ("RFProtection_name");
CREATE INDEX "ix_RFProtection_upstream_upstream_name" ON "RFProtection_upstream" (upstream_name);

CREATE TABLE "RFProtection_downstream" (
	"RFProtection_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("RFProtection_name", downstream_name),
	FOREIGN KEY("RFProtection_name") REFERENCES "RFProtection" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_RFProtection_downstream_downstream_name" ON "RFProtection_downstream" (downstream_name);
CREATE INDEX "ix_RFProtection_downstream_RFProtection_name" ON "RFProtection_downstream" ("RFProtection_name");

CREATE TABLE "RFHeartbeat_alias" (
	"RFHeartbeat_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("RFHeartbeat_name", alias),
	FOREIGN KEY("RFHeartbeat_name") REFERENCES "RFHeartbeat" (name)
);
CREATE INDEX "ix_RFHeartbeat_alias_RFHeartbeat_name" ON "RFHeartbeat_alias" ("RFHeartbeat_name");
CREATE INDEX "ix_RFHeartbeat_alias_alias" ON "RFHeartbeat_alias" (alias);

CREATE TABLE "RFHeartbeat_inputs" (
	"RFHeartbeat_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("RFHeartbeat_name", inputs),
	FOREIGN KEY("RFHeartbeat_name") REFERENCES "RFHeartbeat" (name)
);
CREATE INDEX "ix_RFHeartbeat_inputs_inputs" ON "RFHeartbeat_inputs" (inputs);
CREATE INDEX "ix_RFHeartbeat_inputs_RFHeartbeat_name" ON "RFHeartbeat_inputs" ("RFHeartbeat_name");

CREATE TABLE "RFHeartbeat_outputs" (
	"RFHeartbeat_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("RFHeartbeat_name", outputs),
	FOREIGN KEY("RFHeartbeat_name") REFERENCES "RFHeartbeat" (name)
);
CREATE INDEX "ix_RFHeartbeat_outputs_outputs" ON "RFHeartbeat_outputs" (outputs);
CREATE INDEX "ix_RFHeartbeat_outputs_RFHeartbeat_name" ON "RFHeartbeat_outputs" ("RFHeartbeat_name");

CREATE TABLE "RFHeartbeat_upstream" (
	"RFHeartbeat_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("RFHeartbeat_name", upstream_name),
	FOREIGN KEY("RFHeartbeat_name") REFERENCES "RFHeartbeat" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_RFHeartbeat_upstream_RFHeartbeat_name" ON "RFHeartbeat_upstream" ("RFHeartbeat_name");
CREATE INDEX "ix_RFHeartbeat_upstream_upstream_name" ON "RFHeartbeat_upstream" (upstream_name);

CREATE TABLE "RFHeartbeat_downstream" (
	"RFHeartbeat_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("RFHeartbeat_name", downstream_name),
	FOREIGN KEY("RFHeartbeat_name") REFERENCES "RFHeartbeat" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_RFHeartbeat_downstream_downstream_name" ON "RFHeartbeat_downstream" (downstream_name);
CREATE INDEX "ix_RFHeartbeat_downstream_RFHeartbeat_name" ON "RFHeartbeat_downstream" ("RFHeartbeat_name");

CREATE TABLE "LaserEnergyMeter_alias" (
	"LaserEnergyMeter_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("LaserEnergyMeter_name", alias),
	FOREIGN KEY("LaserEnergyMeter_name") REFERENCES "LaserEnergyMeter" (name)
);
CREATE INDEX "ix_LaserEnergyMeter_alias_alias" ON "LaserEnergyMeter_alias" (alias);
CREATE INDEX "ix_LaserEnergyMeter_alias_LaserEnergyMeter_name" ON "LaserEnergyMeter_alias" ("LaserEnergyMeter_name");

CREATE TABLE "LaserEnergyMeter_inputs" (
	"LaserEnergyMeter_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("LaserEnergyMeter_name", inputs),
	FOREIGN KEY("LaserEnergyMeter_name") REFERENCES "LaserEnergyMeter" (name)
);
CREATE INDEX "ix_LaserEnergyMeter_inputs_inputs" ON "LaserEnergyMeter_inputs" (inputs);
CREATE INDEX "ix_LaserEnergyMeter_inputs_LaserEnergyMeter_name" ON "LaserEnergyMeter_inputs" ("LaserEnergyMeter_name");

CREATE TABLE "LaserEnergyMeter_outputs" (
	"LaserEnergyMeter_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("LaserEnergyMeter_name", outputs),
	FOREIGN KEY("LaserEnergyMeter_name") REFERENCES "LaserEnergyMeter" (name)
);
CREATE INDEX "ix_LaserEnergyMeter_outputs_outputs" ON "LaserEnergyMeter_outputs" (outputs);
CREATE INDEX "ix_LaserEnergyMeter_outputs_LaserEnergyMeter_name" ON "LaserEnergyMeter_outputs" ("LaserEnergyMeter_name");

CREATE TABLE "LaserEnergyMeter_upstream" (
	"LaserEnergyMeter_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("LaserEnergyMeter_name", upstream_name),
	FOREIGN KEY("LaserEnergyMeter_name") REFERENCES "LaserEnergyMeter" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_LaserEnergyMeter_upstream_upstream_name" ON "LaserEnergyMeter_upstream" (upstream_name);
CREATE INDEX "ix_LaserEnergyMeter_upstream_LaserEnergyMeter_name" ON "LaserEnergyMeter_upstream" ("LaserEnergyMeter_name");

CREATE TABLE "LaserEnergyMeter_downstream" (
	"LaserEnergyMeter_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("LaserEnergyMeter_name", downstream_name),
	FOREIGN KEY("LaserEnergyMeter_name") REFERENCES "LaserEnergyMeter" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_LaserEnergyMeter_downstream_LaserEnergyMeter_name" ON "LaserEnergyMeter_downstream" ("LaserEnergyMeter_name");
CREATE INDEX "ix_LaserEnergyMeter_downstream_downstream_name" ON "LaserEnergyMeter_downstream" (downstream_name);

CREATE TABLE "LaserHalfWavePlate_alias" (
	"LaserHalfWavePlate_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("LaserHalfWavePlate_name", alias),
	FOREIGN KEY("LaserHalfWavePlate_name") REFERENCES "LaserHalfWavePlate" (name)
);
CREATE INDEX "ix_LaserHalfWavePlate_alias_alias" ON "LaserHalfWavePlate_alias" (alias);
CREATE INDEX "ix_LaserHalfWavePlate_alias_LaserHalfWavePlate_name" ON "LaserHalfWavePlate_alias" ("LaserHalfWavePlate_name");

CREATE TABLE "LaserHalfWavePlate_inputs" (
	"LaserHalfWavePlate_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("LaserHalfWavePlate_name", inputs),
	FOREIGN KEY("LaserHalfWavePlate_name") REFERENCES "LaserHalfWavePlate" (name)
);
CREATE INDEX "ix_LaserHalfWavePlate_inputs_inputs" ON "LaserHalfWavePlate_inputs" (inputs);
CREATE INDEX "ix_LaserHalfWavePlate_inputs_LaserHalfWavePlate_name" ON "LaserHalfWavePlate_inputs" ("LaserHalfWavePlate_name");

CREATE TABLE "LaserHalfWavePlate_outputs" (
	"LaserHalfWavePlate_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("LaserHalfWavePlate_name", outputs),
	FOREIGN KEY("LaserHalfWavePlate_name") REFERENCES "LaserHalfWavePlate" (name)
);
CREATE INDEX "ix_LaserHalfWavePlate_outputs_LaserHalfWavePlate_name" ON "LaserHalfWavePlate_outputs" ("LaserHalfWavePlate_name");
CREATE INDEX "ix_LaserHalfWavePlate_outputs_outputs" ON "LaserHalfWavePlate_outputs" (outputs);

CREATE TABLE "LaserHalfWavePlate_upstream" (
	"LaserHalfWavePlate_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("LaserHalfWavePlate_name", upstream_name),
	FOREIGN KEY("LaserHalfWavePlate_name") REFERENCES "LaserHalfWavePlate" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_LaserHalfWavePlate_upstream_upstream_name" ON "LaserHalfWavePlate_upstream" (upstream_name);
CREATE INDEX "ix_LaserHalfWavePlate_upstream_LaserHalfWavePlate_name" ON "LaserHalfWavePlate_upstream" ("LaserHalfWavePlate_name");

CREATE TABLE "LaserHalfWavePlate_downstream" (
	"LaserHalfWavePlate_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("LaserHalfWavePlate_name", downstream_name),
	FOREIGN KEY("LaserHalfWavePlate_name") REFERENCES "LaserHalfWavePlate" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_LaserHalfWavePlate_downstream_LaserHalfWavePlate_name" ON "LaserHalfWavePlate_downstream" ("LaserHalfWavePlate_name");
CREATE INDEX "ix_LaserHalfWavePlate_downstream_downstream_name" ON "LaserHalfWavePlate_downstream" (downstream_name);

CREATE TABLE "LaserAttenuator_alias" (
	"LaserAttenuator_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("LaserAttenuator_name", alias),
	FOREIGN KEY("LaserAttenuator_name") REFERENCES "LaserAttenuator" (name)
);
CREATE INDEX "ix_LaserAttenuator_alias_LaserAttenuator_name" ON "LaserAttenuator_alias" ("LaserAttenuator_name");
CREATE INDEX "ix_LaserAttenuator_alias_alias" ON "LaserAttenuator_alias" (alias);

CREATE TABLE "LaserAttenuator_inputs" (
	"LaserAttenuator_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("LaserAttenuator_name", inputs),
	FOREIGN KEY("LaserAttenuator_name") REFERENCES "LaserAttenuator" (name)
);
CREATE INDEX "ix_LaserAttenuator_inputs_inputs" ON "LaserAttenuator_inputs" (inputs);
CREATE INDEX "ix_LaserAttenuator_inputs_LaserAttenuator_name" ON "LaserAttenuator_inputs" ("LaserAttenuator_name");

CREATE TABLE "LaserAttenuator_outputs" (
	"LaserAttenuator_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("LaserAttenuator_name", outputs),
	FOREIGN KEY("LaserAttenuator_name") REFERENCES "LaserAttenuator" (name)
);
CREATE INDEX "ix_LaserAttenuator_outputs_outputs" ON "LaserAttenuator_outputs" (outputs);
CREATE INDEX "ix_LaserAttenuator_outputs_LaserAttenuator_name" ON "LaserAttenuator_outputs" ("LaserAttenuator_name");

CREATE TABLE "LaserAttenuator_upstream" (
	"LaserAttenuator_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("LaserAttenuator_name", upstream_name),
	FOREIGN KEY("LaserAttenuator_name") REFERENCES "LaserAttenuator" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_LaserAttenuator_upstream_upstream_name" ON "LaserAttenuator_upstream" (upstream_name);
CREATE INDEX "ix_LaserAttenuator_upstream_LaserAttenuator_name" ON "LaserAttenuator_upstream" ("LaserAttenuator_name");

CREATE TABLE "LaserAttenuator_downstream" (
	"LaserAttenuator_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("LaserAttenuator_name", downstream_name),
	FOREIGN KEY("LaserAttenuator_name") REFERENCES "LaserAttenuator" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_LaserAttenuator_downstream_LaserAttenuator_name" ON "LaserAttenuator_downstream" ("LaserAttenuator_name");
CREATE INDEX "ix_LaserAttenuator_downstream_downstream_name" ON "LaserAttenuator_downstream" (downstream_name);

CREATE TABLE "PhysicalAcceleratorElement" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_PhysicalAcceleratorElement_name" ON "PhysicalAcceleratorElement" (name);

CREATE TABLE "TwissMatch" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "TwissMatchSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_TwissMatch_name" ON "TwissMatch" (name);

CREATE TABLE "MatrixTransform" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MatrixTransformSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_MatrixTransform_name" ON "MatrixTransform" (name);

CREATE TABLE "ElectrostaticSeparator" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "ElectrostaticSeparatorSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_ElectrostaticSeparator_name" ON "ElectrostaticSeparator" (name);

CREATE TABLE "ACDipole" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "ACDipoleSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_ACDipole_name" ON "ACDipole" (name);

CREATE TABLE "Horizontal_AC_Dipole" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "ACDipoleSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Horizontal_AC_Dipole_name" ON "Horizontal_AC_Dipole" (name);

CREATE TABLE "Vertical_AC_Dipole" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "ACDipoleSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Vertical_AC_Dipole_name" ON "Vertical_AC_Dipole" (name);

CREATE TABLE "Wire" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "WireSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Wire_name" ON "Wire" (name);

CREATE TABLE "BeamBeam" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "BeamBeamSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_BeamBeam_name" ON "BeamBeam" (name);

CREATE TABLE "RFMultipole" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "RFMultipoleSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_RFMultipole_name" ON "RFMultipole" (name);

CREATE TABLE "Stage" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Stage_name" ON "Stage" (name);

CREATE TABLE "VacuumGauge" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_VacuumGauge_name" ON "VacuumGauge" (name);

CREATE TABLE "Laser" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	laser_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(laser_id) REFERENCES "LaserElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Laser_name" ON "Laser" (name);

CREATE TABLE "Shutter" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	shutter_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(shutter_id) REFERENCES "ShutterElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Shutter_name" ON "Shutter" (name);

CREATE TABLE "Valve" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	valve_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(valve_id) REFERENCES "ValveElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Valve_name" ON "Valve" (name);

CREATE TABLE "Marker" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Marker_name" ON "Marker" (name);

CREATE TABLE "Aperture" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	aperture_id INTEGER,
	physical_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Aperture_name" ON "Aperture" (name);

CREATE TABLE "Collimator" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	aperture_id INTEGER,
	physical_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Collimator_name" ON "Collimator" (name);

CREATE TABLE "Target" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	target_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(target_id) REFERENCES "TargetElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Target_name" ON "Target" (name);

CREATE TABLE "Crystal" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	crystal_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(crystal_id) REFERENCES "CrystalElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Crystal_name" ON "Crystal" (name);

CREATE TABLE "Drift" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "DriftSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Drift_name" ON "Drift" (name);

CREATE TABLE "Magnet" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	magnetic_id INTEGER,
	degauss_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(magnetic_id) REFERENCES "MagneticElement" (id),
	FOREIGN KEY(degauss_id) REFERENCES "DegaussableElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MagnetSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Magnet_name" ON "Magnet" (name);

CREATE TABLE "RFCavity" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	cavity_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(cavity_id) REFERENCES "RFCavityElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "RFCavitySimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_RFCavity_name" ON "RFCavity" (name);

CREATE TABLE "RFDeflectingCavity" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	cavity_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(cavity_id) REFERENCES "RFDeflectingCavityElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "RFCavitySimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_RFDeflectingCavity_name" ON "RFDeflectingCavity" (name);

CREATE TABLE "CrabCavity" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	cavity_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(cavity_id) REFERENCES "RFDeflectingCavityElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "RFCavitySimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_CrabCavity_name" ON "CrabCavity" (name);

CREATE TABLE "Wakefield" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	cavity_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(cavity_id) REFERENCES "WakefieldElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "WakefieldSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Wakefield_name" ON "Wakefield" (name);

CREATE TABLE "LowLevelRF" (
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	llrf_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(llrf_id) REFERENCES "LowLevelRFElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "SimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_LowLevelRF_name" ON "LowLevelRF" (name);

CREATE TABLE "Diagnostic" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	diagnostic_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(diagnostic_id) REFERENCES "DiagnosticElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "DiagnosticSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Diagnostic_name" ON "Diagnostic" (name);

CREATE TABLE "BeamPositionMonitor" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	diagnostic_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(diagnostic_id) REFERENCES "BPMDiagnosticElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "DiagnosticSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_BeamPositionMonitor_name" ON "BeamPositionMonitor" (name);

CREATE TABLE "BeamArrivalMonitor" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	diagnostic_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(diagnostic_id) REFERENCES "BAMDiagnosticElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "DiagnosticSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_BeamArrivalMonitor_name" ON "BeamArrivalMonitor" (name);

CREATE TABLE "BunchLengthMonitor" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	diagnostic_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(diagnostic_id) REFERENCES "BLMDiagnosticElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "DiagnosticSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_BunchLengthMonitor_name" ON "BunchLengthMonitor" (name);

CREATE TABLE "Camera" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	diagnostic_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(diagnostic_id) REFERENCES "CameraDiagnosticElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "DiagnosticSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Camera_name" ON "Camera" (name);

CREATE TABLE "Screen" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	diagnostic_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(diagnostic_id) REFERENCES "ScreenDiagnosticElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "DiagnosticSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Screen_name" ON "Screen" (name);

CREATE TABLE "WireScanner" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	diagnostic_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(diagnostic_id) REFERENCES "WireScannerDiagnosticElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "DiagnosticSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_WireScanner_name" ON "WireScanner" (name);

CREATE TABLE "ChargeDiagnostic" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	diagnostic_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(diagnostic_id) REFERENCES "ChargeDiagnosticElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "DiagnosticSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_ChargeDiagnostic_name" ON "ChargeDiagnostic" (name);

CREATE TABLE "WallCurrentMonitor" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	diagnostic_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(diagnostic_id) REFERENCES "ChargeDiagnosticElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "DiagnosticSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_WallCurrentMonitor_name" ON "WallCurrentMonitor" (name);

CREATE TABLE "FaradayCupMonitor" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	diagnostic_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(diagnostic_id) REFERENCES "ChargeDiagnosticElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "DiagnosticSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_FaradayCupMonitor_name" ON "FaradayCupMonitor" (name);

CREATE TABLE "IntegratedCurrentTransformer" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	diagnostic_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(diagnostic_id) REFERENCES "ChargeDiagnosticElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "DiagnosticSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_IntegratedCurrentTransformer_name" ON "IntegratedCurrentTransformer" (name);

CREATE TABLE "PhotonMonitor" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	diagnostic_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(diagnostic_id) REFERENCES "PhotonIntensityMonitorDiagnostic" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "DiagnosticSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_PhotonMonitor_name" ON "PhotonMonitor" (name);

CREATE TABLE "Plasma" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	plasma_id INTEGER,
	laser_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(plasma_id) REFERENCES "PlasmaElement" (id),
	FOREIGN KEY(laser_id) REFERENCES "LaserElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "PlasmaSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Plasma_name" ON "Plasma" (name);

CREATE TABLE "PlasmaLens" (
	focusing_strength FLOAT,
	wakefields BOOLEAN,
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	plasma_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(plasma_id) REFERENCES "PlasmaElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "PlasmaSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_PlasmaLens_name" ON "PlasmaLens" (name);

CREATE TABLE "Dipole" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	magnetic_id INTEGER,
	degauss_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(magnetic_id) REFERENCES "DipoleMagnet" (id),
	FOREIGN KEY(degauss_id) REFERENCES "DegaussableElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MagnetSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Dipole_name" ON "Dipole" (name);

CREATE TABLE "Quadrupole" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	magnetic_id INTEGER,
	degauss_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(magnetic_id) REFERENCES "QuadrupoleMagnet" (id),
	FOREIGN KEY(degauss_id) REFERENCES "DegaussableElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MagnetSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Quadrupole_name" ON "Quadrupole" (name);

CREATE TABLE "Sextupole" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	magnetic_id INTEGER,
	degauss_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(magnetic_id) REFERENCES "SextupoleMagnet" (id),
	FOREIGN KEY(degauss_id) REFERENCES "DegaussableElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MagnetSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Sextupole_name" ON "Sextupole" (name);

CREATE TABLE "Octupole" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	magnetic_id INTEGER,
	degauss_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(magnetic_id) REFERENCES "OctupoleMagnet" (id),
	FOREIGN KEY(degauss_id) REFERENCES "DegaussableElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MagnetSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Octupole_name" ON "Octupole" (name);

CREATE TABLE "Decapole" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	magnetic_id INTEGER,
	degauss_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(magnetic_id) REFERENCES "Decapole_Magnet" (id),
	FOREIGN KEY(degauss_id) REFERENCES "DegaussableElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MagnetSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Decapole_name" ON "Decapole" (name);

CREATE TABLE "HorizontalCorrector" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	magnetic_id INTEGER,
	degauss_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(magnetic_id) REFERENCES "Corrector_Magnet" (id),
	FOREIGN KEY(degauss_id) REFERENCES "DegaussableElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MagnetSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_HorizontalCorrector_name" ON "HorizontalCorrector" (name);

CREATE TABLE "VerticalCorrector" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	magnetic_id INTEGER,
	degauss_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(magnetic_id) REFERENCES "Corrector_Magnet" (id),
	FOREIGN KEY(degauss_id) REFERENCES "DegaussableElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MagnetSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_VerticalCorrector_name" ON "VerticalCorrector" (name);

CREATE TABLE "CombinedCorrectorMagnet" (
	id INTEGER NOT NULL,
	horizontal_id INTEGER,
	vertical_id INTEGER,
	PRIMARY KEY (id),
	FOREIGN KEY(horizontal_id) REFERENCES "Corrector_Magnet" (id),
	FOREIGN KEY(vertical_id) REFERENCES "Corrector_Magnet" (id)
);
CREATE INDEX "ix_CombinedCorrectorMagnet_id" ON "CombinedCorrectorMagnet" (id);

CREATE TABLE "Solenoid" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	magnetic_id INTEGER,
	degauss_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(magnetic_id) REFERENCES "Solenoid_Magnet" (id),
	FOREIGN KEY(degauss_id) REFERENCES "DegaussableElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MagnetSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Solenoid_name" ON "Solenoid" (name);

CREATE TABLE "CombinedSolenoidQuadrupole" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	magnetic_id INTEGER,
	degauss_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(magnetic_id) REFERENCES "CombinedSolenoidQuadrupoleMagnet" (id),
	FOREIGN KEY(degauss_id) REFERENCES "DegaussableElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MagnetSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_CombinedSolenoidQuadrupole_name" ON "CombinedSolenoidQuadrupole" (name);

CREATE TABLE "Wiggler" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	laser_id INTEGER,
	magnetic_id INTEGER,
	degauss_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(laser_id) REFERENCES "LaserElement" (id),
	FOREIGN KEY(magnetic_id) REFERENCES "Wiggler_Magnet" (id),
	FOREIGN KEY(degauss_id) REFERENCES "DegaussableElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MagnetSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_Wiggler_name" ON "Wiggler" (name);

CREATE TABLE "NonLinearLens" (
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	magnetic_id INTEGER,
	degauss_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(magnetic_id) REFERENCES "NonLinearLensMagnet" (id),
	FOREIGN KEY(degauss_id) REFERENCES "DegaussableElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MagnetSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_NonLinearLens_name" ON "NonLinearLens" (name);

CREATE TABLE "PID_alias" (
	"PID_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("PID_name", alias),
	FOREIGN KEY("PID_name") REFERENCES "PID" (name)
);
CREATE INDEX "ix_PID_alias_alias" ON "PID_alias" (alias);
CREATE INDEX "ix_PID_alias_PID_name" ON "PID_alias" ("PID_name");

CREATE TABLE "PID_inputs" (
	"PID_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("PID_name", inputs),
	FOREIGN KEY("PID_name") REFERENCES "PID" (name)
);
CREATE INDEX "ix_PID_inputs_inputs" ON "PID_inputs" (inputs);
CREATE INDEX "ix_PID_inputs_PID_name" ON "PID_inputs" ("PID_name");

CREATE TABLE "PID_outputs" (
	"PID_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("PID_name", outputs),
	FOREIGN KEY("PID_name") REFERENCES "PID" (name)
);
CREATE INDEX "ix_PID_outputs_PID_name" ON "PID_outputs" ("PID_name");
CREATE INDEX "ix_PID_outputs_outputs" ON "PID_outputs" (outputs);

CREATE TABLE "PID_upstream" (
	"PID_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("PID_name", upstream_name),
	FOREIGN KEY("PID_name") REFERENCES "PID" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_PID_upstream_upstream_name" ON "PID_upstream" (upstream_name);
CREATE INDEX "ix_PID_upstream_PID_name" ON "PID_upstream" ("PID_name");

CREATE TABLE "PID_downstream" (
	"PID_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("PID_name", downstream_name),
	FOREIGN KEY("PID_name") REFERENCES "PID" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_PID_downstream_PID_name" ON "PID_downstream" ("PID_name");
CREATE INDEX "ix_PID_downstream_downstream_name" ON "PID_downstream" (downstream_name);

CREATE TABLE "LaserMirror_alias" (
	"LaserMirror_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("LaserMirror_name", alias),
	FOREIGN KEY("LaserMirror_name") REFERENCES "LaserMirror" (name)
);
CREATE INDEX "ix_LaserMirror_alias_alias" ON "LaserMirror_alias" (alias);
CREATE INDEX "ix_LaserMirror_alias_LaserMirror_name" ON "LaserMirror_alias" ("LaserMirror_name");

CREATE TABLE "LaserMirror_inputs" (
	"LaserMirror_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("LaserMirror_name", inputs),
	FOREIGN KEY("LaserMirror_name") REFERENCES "LaserMirror" (name)
);
CREATE INDEX "ix_LaserMirror_inputs_LaserMirror_name" ON "LaserMirror_inputs" ("LaserMirror_name");
CREATE INDEX "ix_LaserMirror_inputs_inputs" ON "LaserMirror_inputs" (inputs);

CREATE TABLE "LaserMirror_outputs" (
	"LaserMirror_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("LaserMirror_name", outputs),
	FOREIGN KEY("LaserMirror_name") REFERENCES "LaserMirror" (name)
);
CREATE INDEX "ix_LaserMirror_outputs_LaserMirror_name" ON "LaserMirror_outputs" ("LaserMirror_name");
CREATE INDEX "ix_LaserMirror_outputs_outputs" ON "LaserMirror_outputs" (outputs);

CREATE TABLE "LaserMirror_upstream" (
	"LaserMirror_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("LaserMirror_name", upstream_name),
	FOREIGN KEY("LaserMirror_name") REFERENCES "LaserMirror" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_LaserMirror_upstream_upstream_name" ON "LaserMirror_upstream" (upstream_name);
CREATE INDEX "ix_LaserMirror_upstream_LaserMirror_name" ON "LaserMirror_upstream" ("LaserMirror_name");

CREATE TABLE "LaserMirror_downstream" (
	"LaserMirror_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("LaserMirror_name", downstream_name),
	FOREIGN KEY("LaserMirror_name") REFERENCES "LaserMirror" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_LaserMirror_downstream_downstream_name" ON "LaserMirror_downstream" (downstream_name);
CREATE INDEX "ix_LaserMirror_downstream_LaserMirror_name" ON "LaserMirror_downstream" ("LaserMirror_name");

CREATE TABLE "CombinedCorrector" (
	"Horizontal_Corrector" TEXT,
	"Vertical_Corrector" TEXT,
	material TEXT,
	name TEXT NOT NULL,
	hardware_class VARCHAR(22) NOT NULL,
	hardware_type TEXT,
	hardware_model TEXT,
	machine_area TEXT,
	virtual_name TEXT,
	subelement TEXT,
	inherits_from TEXT,
	magnetic_id INTEGER,
	degauss_id INTEGER,
	physical_id INTEGER,
	aperture_id INTEGER,
	simulation_id INTEGER,
	electrical_id INTEGER,
	manufacturer_id INTEGER,
	controls_id INTEGER,
	reference_id INTEGER,
	PRIMARY KEY (name),
	FOREIGN KEY(magnetic_id) REFERENCES "CombinedCorrectorMagnet" (id),
	FOREIGN KEY(degauss_id) REFERENCES "DegaussableElement" (id),
	FOREIGN KEY(physical_id) REFERENCES "PhysicalElement" (id),
	FOREIGN KEY(aperture_id) REFERENCES "ApertureElement" (id),
	FOREIGN KEY(simulation_id) REFERENCES "MagnetSimulationElement" (id),
	FOREIGN KEY(electrical_id) REFERENCES "ElectricalElement" (id),
	FOREIGN KEY(manufacturer_id) REFERENCES "ManufacturerElement" (id),
	FOREIGN KEY(controls_id) REFERENCES "ControlsInformation" (id),
	FOREIGN KEY(reference_id) REFERENCES "ReferenceElement" (id)
);
CREATE INDEX "ix_CombinedCorrector_name" ON "CombinedCorrector" (name);

CREATE TABLE "PhysicalAcceleratorElement_alias" (
	"PhysicalAcceleratorElement_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("PhysicalAcceleratorElement_name", alias),
	FOREIGN KEY("PhysicalAcceleratorElement_name") REFERENCES "PhysicalAcceleratorElement" (name)
);
CREATE INDEX "ix_PhysicalAcceleratorElement_alias_PhysicalAcceleratorElement_name" ON "PhysicalAcceleratorElement_alias" ("PhysicalAcceleratorElement_name");
CREATE INDEX "ix_PhysicalAcceleratorElement_alias_alias" ON "PhysicalAcceleratorElement_alias" (alias);

CREATE TABLE "PhysicalAcceleratorElement_inputs" (
	"PhysicalAcceleratorElement_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("PhysicalAcceleratorElement_name", inputs),
	FOREIGN KEY("PhysicalAcceleratorElement_name") REFERENCES "PhysicalAcceleratorElement" (name)
);
CREATE INDEX "ix_PhysicalAcceleratorElement_inputs_inputs" ON "PhysicalAcceleratorElement_inputs" (inputs);
CREATE INDEX "ix_PhysicalAcceleratorElement_inputs_PhysicalAcceleratorElement_name" ON "PhysicalAcceleratorElement_inputs" ("PhysicalAcceleratorElement_name");

CREATE TABLE "PhysicalAcceleratorElement_outputs" (
	"PhysicalAcceleratorElement_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("PhysicalAcceleratorElement_name", outputs),
	FOREIGN KEY("PhysicalAcceleratorElement_name") REFERENCES "PhysicalAcceleratorElement" (name)
);
CREATE INDEX "ix_PhysicalAcceleratorElement_outputs_outputs" ON "PhysicalAcceleratorElement_outputs" (outputs);
CREATE INDEX "ix_PhysicalAcceleratorElement_outputs_PhysicalAcceleratorElement_name" ON "PhysicalAcceleratorElement_outputs" ("PhysicalAcceleratorElement_name");

CREATE TABLE "PhysicalAcceleratorElement_upstream" (
	"PhysicalAcceleratorElement_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("PhysicalAcceleratorElement_name", upstream_name),
	FOREIGN KEY("PhysicalAcceleratorElement_name") REFERENCES "PhysicalAcceleratorElement" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_PhysicalAcceleratorElement_upstream_upstream_name" ON "PhysicalAcceleratorElement_upstream" (upstream_name);
CREATE INDEX "ix_PhysicalAcceleratorElement_upstream_PhysicalAcceleratorElement_name" ON "PhysicalAcceleratorElement_upstream" ("PhysicalAcceleratorElement_name");

CREATE TABLE "PhysicalAcceleratorElement_downstream" (
	"PhysicalAcceleratorElement_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("PhysicalAcceleratorElement_name", downstream_name),
	FOREIGN KEY("PhysicalAcceleratorElement_name") REFERENCES "PhysicalAcceleratorElement" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_PhysicalAcceleratorElement_downstream_downstream_name" ON "PhysicalAcceleratorElement_downstream" (downstream_name);
CREATE INDEX "ix_PhysicalAcceleratorElement_downstream_PhysicalAcceleratorElement_name" ON "PhysicalAcceleratorElement_downstream" ("PhysicalAcceleratorElement_name");

CREATE TABLE "TwissMatch_alias" (
	"TwissMatch_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("TwissMatch_name", alias),
	FOREIGN KEY("TwissMatch_name") REFERENCES "TwissMatch" (name)
);
CREATE INDEX "ix_TwissMatch_alias_TwissMatch_name" ON "TwissMatch_alias" ("TwissMatch_name");
CREATE INDEX "ix_TwissMatch_alias_alias" ON "TwissMatch_alias" (alias);

CREATE TABLE "TwissMatch_inputs" (
	"TwissMatch_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("TwissMatch_name", inputs),
	FOREIGN KEY("TwissMatch_name") REFERENCES "TwissMatch" (name)
);
CREATE INDEX "ix_TwissMatch_inputs_inputs" ON "TwissMatch_inputs" (inputs);
CREATE INDEX "ix_TwissMatch_inputs_TwissMatch_name" ON "TwissMatch_inputs" ("TwissMatch_name");

CREATE TABLE "TwissMatch_outputs" (
	"TwissMatch_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("TwissMatch_name", outputs),
	FOREIGN KEY("TwissMatch_name") REFERENCES "TwissMatch" (name)
);
CREATE INDEX "ix_TwissMatch_outputs_TwissMatch_name" ON "TwissMatch_outputs" ("TwissMatch_name");
CREATE INDEX "ix_TwissMatch_outputs_outputs" ON "TwissMatch_outputs" (outputs);

CREATE TABLE "TwissMatch_upstream" (
	"TwissMatch_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("TwissMatch_name", upstream_name),
	FOREIGN KEY("TwissMatch_name") REFERENCES "TwissMatch" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_TwissMatch_upstream_upstream_name" ON "TwissMatch_upstream" (upstream_name);
CREATE INDEX "ix_TwissMatch_upstream_TwissMatch_name" ON "TwissMatch_upstream" ("TwissMatch_name");

CREATE TABLE "TwissMatch_downstream" (
	"TwissMatch_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("TwissMatch_name", downstream_name),
	FOREIGN KEY("TwissMatch_name") REFERENCES "TwissMatch" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_TwissMatch_downstream_TwissMatch_name" ON "TwissMatch_downstream" ("TwissMatch_name");
CREATE INDEX "ix_TwissMatch_downstream_downstream_name" ON "TwissMatch_downstream" (downstream_name);

CREATE TABLE "MatrixTransform_alias" (
	"MatrixTransform_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("MatrixTransform_name", alias),
	FOREIGN KEY("MatrixTransform_name") REFERENCES "MatrixTransform" (name)
);
CREATE INDEX "ix_MatrixTransform_alias_MatrixTransform_name" ON "MatrixTransform_alias" ("MatrixTransform_name");
CREATE INDEX "ix_MatrixTransform_alias_alias" ON "MatrixTransform_alias" (alias);

CREATE TABLE "MatrixTransform_inputs" (
	"MatrixTransform_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("MatrixTransform_name", inputs),
	FOREIGN KEY("MatrixTransform_name") REFERENCES "MatrixTransform" (name)
);
CREATE INDEX "ix_MatrixTransform_inputs_MatrixTransform_name" ON "MatrixTransform_inputs" ("MatrixTransform_name");
CREATE INDEX "ix_MatrixTransform_inputs_inputs" ON "MatrixTransform_inputs" (inputs);

CREATE TABLE "MatrixTransform_outputs" (
	"MatrixTransform_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("MatrixTransform_name", outputs),
	FOREIGN KEY("MatrixTransform_name") REFERENCES "MatrixTransform" (name)
);
CREATE INDEX "ix_MatrixTransform_outputs_MatrixTransform_name" ON "MatrixTransform_outputs" ("MatrixTransform_name");
CREATE INDEX "ix_MatrixTransform_outputs_outputs" ON "MatrixTransform_outputs" (outputs);

CREATE TABLE "MatrixTransform_upstream" (
	"MatrixTransform_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("MatrixTransform_name", upstream_name),
	FOREIGN KEY("MatrixTransform_name") REFERENCES "MatrixTransform" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_MatrixTransform_upstream_upstream_name" ON "MatrixTransform_upstream" (upstream_name);
CREATE INDEX "ix_MatrixTransform_upstream_MatrixTransform_name" ON "MatrixTransform_upstream" ("MatrixTransform_name");

CREATE TABLE "MatrixTransform_downstream" (
	"MatrixTransform_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("MatrixTransform_name", downstream_name),
	FOREIGN KEY("MatrixTransform_name") REFERENCES "MatrixTransform" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_MatrixTransform_downstream_downstream_name" ON "MatrixTransform_downstream" (downstream_name);
CREATE INDEX "ix_MatrixTransform_downstream_MatrixTransform_name" ON "MatrixTransform_downstream" ("MatrixTransform_name");

CREATE TABLE "ElectrostaticSeparator_alias" (
	"ElectrostaticSeparator_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("ElectrostaticSeparator_name", alias),
	FOREIGN KEY("ElectrostaticSeparator_name") REFERENCES "ElectrostaticSeparator" (name)
);
CREATE INDEX "ix_ElectrostaticSeparator_alias_ElectrostaticSeparator_name" ON "ElectrostaticSeparator_alias" ("ElectrostaticSeparator_name");
CREATE INDEX "ix_ElectrostaticSeparator_alias_alias" ON "ElectrostaticSeparator_alias" (alias);

CREATE TABLE "ElectrostaticSeparator_inputs" (
	"ElectrostaticSeparator_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("ElectrostaticSeparator_name", inputs),
	FOREIGN KEY("ElectrostaticSeparator_name") REFERENCES "ElectrostaticSeparator" (name)
);
CREATE INDEX "ix_ElectrostaticSeparator_inputs_inputs" ON "ElectrostaticSeparator_inputs" (inputs);
CREATE INDEX "ix_ElectrostaticSeparator_inputs_ElectrostaticSeparator_name" ON "ElectrostaticSeparator_inputs" ("ElectrostaticSeparator_name");

CREATE TABLE "ElectrostaticSeparator_outputs" (
	"ElectrostaticSeparator_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("ElectrostaticSeparator_name", outputs),
	FOREIGN KEY("ElectrostaticSeparator_name") REFERENCES "ElectrostaticSeparator" (name)
);
CREATE INDEX "ix_ElectrostaticSeparator_outputs_outputs" ON "ElectrostaticSeparator_outputs" (outputs);
CREATE INDEX "ix_ElectrostaticSeparator_outputs_ElectrostaticSeparator_name" ON "ElectrostaticSeparator_outputs" ("ElectrostaticSeparator_name");

CREATE TABLE "ElectrostaticSeparator_upstream" (
	"ElectrostaticSeparator_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("ElectrostaticSeparator_name", upstream_name),
	FOREIGN KEY("ElectrostaticSeparator_name") REFERENCES "ElectrostaticSeparator" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_ElectrostaticSeparator_upstream_ElectrostaticSeparator_name" ON "ElectrostaticSeparator_upstream" ("ElectrostaticSeparator_name");
CREATE INDEX "ix_ElectrostaticSeparator_upstream_upstream_name" ON "ElectrostaticSeparator_upstream" (upstream_name);

CREATE TABLE "ElectrostaticSeparator_downstream" (
	"ElectrostaticSeparator_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("ElectrostaticSeparator_name", downstream_name),
	FOREIGN KEY("ElectrostaticSeparator_name") REFERENCES "ElectrostaticSeparator" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_ElectrostaticSeparator_downstream_downstream_name" ON "ElectrostaticSeparator_downstream" (downstream_name);
CREATE INDEX "ix_ElectrostaticSeparator_downstream_ElectrostaticSeparator_name" ON "ElectrostaticSeparator_downstream" ("ElectrostaticSeparator_name");

CREATE TABLE "ACDipole_alias" (
	"ACDipole_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("ACDipole_name", alias),
	FOREIGN KEY("ACDipole_name") REFERENCES "ACDipole" (name)
);
CREATE INDEX "ix_ACDipole_alias_alias" ON "ACDipole_alias" (alias);
CREATE INDEX "ix_ACDipole_alias_ACDipole_name" ON "ACDipole_alias" ("ACDipole_name");

CREATE TABLE "ACDipole_inputs" (
	"ACDipole_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("ACDipole_name", inputs),
	FOREIGN KEY("ACDipole_name") REFERENCES "ACDipole" (name)
);
CREATE INDEX "ix_ACDipole_inputs_ACDipole_name" ON "ACDipole_inputs" ("ACDipole_name");
CREATE INDEX "ix_ACDipole_inputs_inputs" ON "ACDipole_inputs" (inputs);

CREATE TABLE "ACDipole_outputs" (
	"ACDipole_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("ACDipole_name", outputs),
	FOREIGN KEY("ACDipole_name") REFERENCES "ACDipole" (name)
);
CREATE INDEX "ix_ACDipole_outputs_outputs" ON "ACDipole_outputs" (outputs);
CREATE INDEX "ix_ACDipole_outputs_ACDipole_name" ON "ACDipole_outputs" ("ACDipole_name");

CREATE TABLE "ACDipole_upstream" (
	"ACDipole_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("ACDipole_name", upstream_name),
	FOREIGN KEY("ACDipole_name") REFERENCES "ACDipole" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_ACDipole_upstream_ACDipole_name" ON "ACDipole_upstream" ("ACDipole_name");
CREATE INDEX "ix_ACDipole_upstream_upstream_name" ON "ACDipole_upstream" (upstream_name);

CREATE TABLE "ACDipole_downstream" (
	"ACDipole_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("ACDipole_name", downstream_name),
	FOREIGN KEY("ACDipole_name") REFERENCES "ACDipole" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_ACDipole_downstream_ACDipole_name" ON "ACDipole_downstream" ("ACDipole_name");
CREATE INDEX "ix_ACDipole_downstream_downstream_name" ON "ACDipole_downstream" (downstream_name);

CREATE TABLE "Horizontal_AC_Dipole_alias" (
	"Horizontal_AC_Dipole_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Horizontal_AC_Dipole_name", alias),
	FOREIGN KEY("Horizontal_AC_Dipole_name") REFERENCES "Horizontal_AC_Dipole" (name)
);
CREATE INDEX "ix_Horizontal_AC_Dipole_alias_alias" ON "Horizontal_AC_Dipole_alias" (alias);
CREATE INDEX "ix_Horizontal_AC_Dipole_alias_Horizontal_AC_Dipole_name" ON "Horizontal_AC_Dipole_alias" ("Horizontal_AC_Dipole_name");

CREATE TABLE "Horizontal_AC_Dipole_inputs" (
	"Horizontal_AC_Dipole_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Horizontal_AC_Dipole_name", inputs),
	FOREIGN KEY("Horizontal_AC_Dipole_name") REFERENCES "Horizontal_AC_Dipole" (name)
);
CREATE INDEX "ix_Horizontal_AC_Dipole_inputs_inputs" ON "Horizontal_AC_Dipole_inputs" (inputs);
CREATE INDEX "ix_Horizontal_AC_Dipole_inputs_Horizontal_AC_Dipole_name" ON "Horizontal_AC_Dipole_inputs" ("Horizontal_AC_Dipole_name");

CREATE TABLE "Horizontal_AC_Dipole_outputs" (
	"Horizontal_AC_Dipole_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Horizontal_AC_Dipole_name", outputs),
	FOREIGN KEY("Horizontal_AC_Dipole_name") REFERENCES "Horizontal_AC_Dipole" (name)
);
CREATE INDEX "ix_Horizontal_AC_Dipole_outputs_Horizontal_AC_Dipole_name" ON "Horizontal_AC_Dipole_outputs" ("Horizontal_AC_Dipole_name");
CREATE INDEX "ix_Horizontal_AC_Dipole_outputs_outputs" ON "Horizontal_AC_Dipole_outputs" (outputs);

CREATE TABLE "Horizontal_AC_Dipole_upstream" (
	"Horizontal_AC_Dipole_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Horizontal_AC_Dipole_name", upstream_name),
	FOREIGN KEY("Horizontal_AC_Dipole_name") REFERENCES "Horizontal_AC_Dipole" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Horizontal_AC_Dipole_upstream_Horizontal_AC_Dipole_name" ON "Horizontal_AC_Dipole_upstream" ("Horizontal_AC_Dipole_name");
CREATE INDEX "ix_Horizontal_AC_Dipole_upstream_upstream_name" ON "Horizontal_AC_Dipole_upstream" (upstream_name);

CREATE TABLE "Horizontal_AC_Dipole_downstream" (
	"Horizontal_AC_Dipole_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Horizontal_AC_Dipole_name", downstream_name),
	FOREIGN KEY("Horizontal_AC_Dipole_name") REFERENCES "Horizontal_AC_Dipole" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Horizontal_AC_Dipole_downstream_downstream_name" ON "Horizontal_AC_Dipole_downstream" (downstream_name);
CREATE INDEX "ix_Horizontal_AC_Dipole_downstream_Horizontal_AC_Dipole_name" ON "Horizontal_AC_Dipole_downstream" ("Horizontal_AC_Dipole_name");

CREATE TABLE "Vertical_AC_Dipole_alias" (
	"Vertical_AC_Dipole_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Vertical_AC_Dipole_name", alias),
	FOREIGN KEY("Vertical_AC_Dipole_name") REFERENCES "Vertical_AC_Dipole" (name)
);
CREATE INDEX "ix_Vertical_AC_Dipole_alias_alias" ON "Vertical_AC_Dipole_alias" (alias);
CREATE INDEX "ix_Vertical_AC_Dipole_alias_Vertical_AC_Dipole_name" ON "Vertical_AC_Dipole_alias" ("Vertical_AC_Dipole_name");

CREATE TABLE "Vertical_AC_Dipole_inputs" (
	"Vertical_AC_Dipole_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Vertical_AC_Dipole_name", inputs),
	FOREIGN KEY("Vertical_AC_Dipole_name") REFERENCES "Vertical_AC_Dipole" (name)
);
CREATE INDEX "ix_Vertical_AC_Dipole_inputs_inputs" ON "Vertical_AC_Dipole_inputs" (inputs);
CREATE INDEX "ix_Vertical_AC_Dipole_inputs_Vertical_AC_Dipole_name" ON "Vertical_AC_Dipole_inputs" ("Vertical_AC_Dipole_name");

CREATE TABLE "Vertical_AC_Dipole_outputs" (
	"Vertical_AC_Dipole_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Vertical_AC_Dipole_name", outputs),
	FOREIGN KEY("Vertical_AC_Dipole_name") REFERENCES "Vertical_AC_Dipole" (name)
);
CREATE INDEX "ix_Vertical_AC_Dipole_outputs_Vertical_AC_Dipole_name" ON "Vertical_AC_Dipole_outputs" ("Vertical_AC_Dipole_name");
CREATE INDEX "ix_Vertical_AC_Dipole_outputs_outputs" ON "Vertical_AC_Dipole_outputs" (outputs);

CREATE TABLE "Vertical_AC_Dipole_upstream" (
	"Vertical_AC_Dipole_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Vertical_AC_Dipole_name", upstream_name),
	FOREIGN KEY("Vertical_AC_Dipole_name") REFERENCES "Vertical_AC_Dipole" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Vertical_AC_Dipole_upstream_upstream_name" ON "Vertical_AC_Dipole_upstream" (upstream_name);
CREATE INDEX "ix_Vertical_AC_Dipole_upstream_Vertical_AC_Dipole_name" ON "Vertical_AC_Dipole_upstream" ("Vertical_AC_Dipole_name");

CREATE TABLE "Vertical_AC_Dipole_downstream" (
	"Vertical_AC_Dipole_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Vertical_AC_Dipole_name", downstream_name),
	FOREIGN KEY("Vertical_AC_Dipole_name") REFERENCES "Vertical_AC_Dipole" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Vertical_AC_Dipole_downstream_Vertical_AC_Dipole_name" ON "Vertical_AC_Dipole_downstream" ("Vertical_AC_Dipole_name");
CREATE INDEX "ix_Vertical_AC_Dipole_downstream_downstream_name" ON "Vertical_AC_Dipole_downstream" (downstream_name);

CREATE TABLE "Wire_alias" (
	"Wire_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Wire_name", alias),
	FOREIGN KEY("Wire_name") REFERENCES "Wire" (name)
);
CREATE INDEX "ix_Wire_alias_alias" ON "Wire_alias" (alias);
CREATE INDEX "ix_Wire_alias_Wire_name" ON "Wire_alias" ("Wire_name");

CREATE TABLE "Wire_inputs" (
	"Wire_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Wire_name", inputs),
	FOREIGN KEY("Wire_name") REFERENCES "Wire" (name)
);
CREATE INDEX "ix_Wire_inputs_Wire_name" ON "Wire_inputs" ("Wire_name");
CREATE INDEX "ix_Wire_inputs_inputs" ON "Wire_inputs" (inputs);

CREATE TABLE "Wire_outputs" (
	"Wire_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Wire_name", outputs),
	FOREIGN KEY("Wire_name") REFERENCES "Wire" (name)
);
CREATE INDEX "ix_Wire_outputs_outputs" ON "Wire_outputs" (outputs);
CREATE INDEX "ix_Wire_outputs_Wire_name" ON "Wire_outputs" ("Wire_name");

CREATE TABLE "Wire_upstream" (
	"Wire_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Wire_name", upstream_name),
	FOREIGN KEY("Wire_name") REFERENCES "Wire" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Wire_upstream_upstream_name" ON "Wire_upstream" (upstream_name);
CREATE INDEX "ix_Wire_upstream_Wire_name" ON "Wire_upstream" ("Wire_name");

CREATE TABLE "Wire_downstream" (
	"Wire_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Wire_name", downstream_name),
	FOREIGN KEY("Wire_name") REFERENCES "Wire" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Wire_downstream_Wire_name" ON "Wire_downstream" ("Wire_name");
CREATE INDEX "ix_Wire_downstream_downstream_name" ON "Wire_downstream" (downstream_name);

CREATE TABLE "BeamBeam_alias" (
	"BeamBeam_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("BeamBeam_name", alias),
	FOREIGN KEY("BeamBeam_name") REFERENCES "BeamBeam" (name)
);
CREATE INDEX "ix_BeamBeam_alias_alias" ON "BeamBeam_alias" (alias);
CREATE INDEX "ix_BeamBeam_alias_BeamBeam_name" ON "BeamBeam_alias" ("BeamBeam_name");

CREATE TABLE "BeamBeam_inputs" (
	"BeamBeam_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("BeamBeam_name", inputs),
	FOREIGN KEY("BeamBeam_name") REFERENCES "BeamBeam" (name)
);
CREATE INDEX "ix_BeamBeam_inputs_inputs" ON "BeamBeam_inputs" (inputs);
CREATE INDEX "ix_BeamBeam_inputs_BeamBeam_name" ON "BeamBeam_inputs" ("BeamBeam_name");

CREATE TABLE "BeamBeam_outputs" (
	"BeamBeam_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("BeamBeam_name", outputs),
	FOREIGN KEY("BeamBeam_name") REFERENCES "BeamBeam" (name)
);
CREATE INDEX "ix_BeamBeam_outputs_outputs" ON "BeamBeam_outputs" (outputs);
CREATE INDEX "ix_BeamBeam_outputs_BeamBeam_name" ON "BeamBeam_outputs" ("BeamBeam_name");

CREATE TABLE "BeamBeam_upstream" (
	"BeamBeam_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("BeamBeam_name", upstream_name),
	FOREIGN KEY("BeamBeam_name") REFERENCES "BeamBeam" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_BeamBeam_upstream_BeamBeam_name" ON "BeamBeam_upstream" ("BeamBeam_name");
CREATE INDEX "ix_BeamBeam_upstream_upstream_name" ON "BeamBeam_upstream" (upstream_name);

CREATE TABLE "BeamBeam_downstream" (
	"BeamBeam_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("BeamBeam_name", downstream_name),
	FOREIGN KEY("BeamBeam_name") REFERENCES "BeamBeam" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_BeamBeam_downstream_BeamBeam_name" ON "BeamBeam_downstream" ("BeamBeam_name");
CREATE INDEX "ix_BeamBeam_downstream_downstream_name" ON "BeamBeam_downstream" (downstream_name);

CREATE TABLE "RFMultipole_alias" (
	"RFMultipole_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("RFMultipole_name", alias),
	FOREIGN KEY("RFMultipole_name") REFERENCES "RFMultipole" (name)
);
CREATE INDEX "ix_RFMultipole_alias_RFMultipole_name" ON "RFMultipole_alias" ("RFMultipole_name");
CREATE INDEX "ix_RFMultipole_alias_alias" ON "RFMultipole_alias" (alias);

CREATE TABLE "RFMultipole_inputs" (
	"RFMultipole_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("RFMultipole_name", inputs),
	FOREIGN KEY("RFMultipole_name") REFERENCES "RFMultipole" (name)
);
CREATE INDEX "ix_RFMultipole_inputs_inputs" ON "RFMultipole_inputs" (inputs);
CREATE INDEX "ix_RFMultipole_inputs_RFMultipole_name" ON "RFMultipole_inputs" ("RFMultipole_name");

CREATE TABLE "RFMultipole_outputs" (
	"RFMultipole_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("RFMultipole_name", outputs),
	FOREIGN KEY("RFMultipole_name") REFERENCES "RFMultipole" (name)
);
CREATE INDEX "ix_RFMultipole_outputs_RFMultipole_name" ON "RFMultipole_outputs" ("RFMultipole_name");
CREATE INDEX "ix_RFMultipole_outputs_outputs" ON "RFMultipole_outputs" (outputs);

CREATE TABLE "RFMultipole_upstream" (
	"RFMultipole_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("RFMultipole_name", upstream_name),
	FOREIGN KEY("RFMultipole_name") REFERENCES "RFMultipole" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_RFMultipole_upstream_upstream_name" ON "RFMultipole_upstream" (upstream_name);
CREATE INDEX "ix_RFMultipole_upstream_RFMultipole_name" ON "RFMultipole_upstream" ("RFMultipole_name");

CREATE TABLE "RFMultipole_downstream" (
	"RFMultipole_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("RFMultipole_name", downstream_name),
	FOREIGN KEY("RFMultipole_name") REFERENCES "RFMultipole" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_RFMultipole_downstream_downstream_name" ON "RFMultipole_downstream" (downstream_name);
CREATE INDEX "ix_RFMultipole_downstream_RFMultipole_name" ON "RFMultipole_downstream" ("RFMultipole_name");

CREATE TABLE "Stage_alias" (
	"Stage_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Stage_name", alias),
	FOREIGN KEY("Stage_name") REFERENCES "Stage" (name)
);
CREATE INDEX "ix_Stage_alias_Stage_name" ON "Stage_alias" ("Stage_name");
CREATE INDEX "ix_Stage_alias_alias" ON "Stage_alias" (alias);

CREATE TABLE "Stage_inputs" (
	"Stage_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Stage_name", inputs),
	FOREIGN KEY("Stage_name") REFERENCES "Stage" (name)
);
CREATE INDEX "ix_Stage_inputs_inputs" ON "Stage_inputs" (inputs);
CREATE INDEX "ix_Stage_inputs_Stage_name" ON "Stage_inputs" ("Stage_name");

CREATE TABLE "Stage_outputs" (
	"Stage_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Stage_name", outputs),
	FOREIGN KEY("Stage_name") REFERENCES "Stage" (name)
);
CREATE INDEX "ix_Stage_outputs_outputs" ON "Stage_outputs" (outputs);
CREATE INDEX "ix_Stage_outputs_Stage_name" ON "Stage_outputs" ("Stage_name");

CREATE TABLE "Stage_upstream" (
	"Stage_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Stage_name", upstream_name),
	FOREIGN KEY("Stage_name") REFERENCES "Stage" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Stage_upstream_Stage_name" ON "Stage_upstream" ("Stage_name");
CREATE INDEX "ix_Stage_upstream_upstream_name" ON "Stage_upstream" (upstream_name);

CREATE TABLE "Stage_downstream" (
	"Stage_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Stage_name", downstream_name),
	FOREIGN KEY("Stage_name") REFERENCES "Stage" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Stage_downstream_downstream_name" ON "Stage_downstream" (downstream_name);
CREATE INDEX "ix_Stage_downstream_Stage_name" ON "Stage_downstream" ("Stage_name");

CREATE TABLE "VacuumGauge_alias" (
	"VacuumGauge_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("VacuumGauge_name", alias),
	FOREIGN KEY("VacuumGauge_name") REFERENCES "VacuumGauge" (name)
);
CREATE INDEX "ix_VacuumGauge_alias_alias" ON "VacuumGauge_alias" (alias);
CREATE INDEX "ix_VacuumGauge_alias_VacuumGauge_name" ON "VacuumGauge_alias" ("VacuumGauge_name");

CREATE TABLE "VacuumGauge_inputs" (
	"VacuumGauge_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("VacuumGauge_name", inputs),
	FOREIGN KEY("VacuumGauge_name") REFERENCES "VacuumGauge" (name)
);
CREATE INDEX "ix_VacuumGauge_inputs_VacuumGauge_name" ON "VacuumGauge_inputs" ("VacuumGauge_name");
CREATE INDEX "ix_VacuumGauge_inputs_inputs" ON "VacuumGauge_inputs" (inputs);

CREATE TABLE "VacuumGauge_outputs" (
	"VacuumGauge_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("VacuumGauge_name", outputs),
	FOREIGN KEY("VacuumGauge_name") REFERENCES "VacuumGauge" (name)
);
CREATE INDEX "ix_VacuumGauge_outputs_VacuumGauge_name" ON "VacuumGauge_outputs" ("VacuumGauge_name");
CREATE INDEX "ix_VacuumGauge_outputs_outputs" ON "VacuumGauge_outputs" (outputs);

CREATE TABLE "VacuumGauge_upstream" (
	"VacuumGauge_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("VacuumGauge_name", upstream_name),
	FOREIGN KEY("VacuumGauge_name") REFERENCES "VacuumGauge" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_VacuumGauge_upstream_upstream_name" ON "VacuumGauge_upstream" (upstream_name);
CREATE INDEX "ix_VacuumGauge_upstream_VacuumGauge_name" ON "VacuumGauge_upstream" ("VacuumGauge_name");

CREATE TABLE "VacuumGauge_downstream" (
	"VacuumGauge_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("VacuumGauge_name", downstream_name),
	FOREIGN KEY("VacuumGauge_name") REFERENCES "VacuumGauge" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_VacuumGauge_downstream_VacuumGauge_name" ON "VacuumGauge_downstream" ("VacuumGauge_name");
CREATE INDEX "ix_VacuumGauge_downstream_downstream_name" ON "VacuumGauge_downstream" (downstream_name);

CREATE TABLE "Laser_alias" (
	"Laser_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Laser_name", alias),
	FOREIGN KEY("Laser_name") REFERENCES "Laser" (name)
);
CREATE INDEX "ix_Laser_alias_Laser_name" ON "Laser_alias" ("Laser_name");
CREATE INDEX "ix_Laser_alias_alias" ON "Laser_alias" (alias);

CREATE TABLE "Laser_inputs" (
	"Laser_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Laser_name", inputs),
	FOREIGN KEY("Laser_name") REFERENCES "Laser" (name)
);
CREATE INDEX "ix_Laser_inputs_Laser_name" ON "Laser_inputs" ("Laser_name");
CREATE INDEX "ix_Laser_inputs_inputs" ON "Laser_inputs" (inputs);

CREATE TABLE "Laser_outputs" (
	"Laser_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Laser_name", outputs),
	FOREIGN KEY("Laser_name") REFERENCES "Laser" (name)
);
CREATE INDEX "ix_Laser_outputs_outputs" ON "Laser_outputs" (outputs);
CREATE INDEX "ix_Laser_outputs_Laser_name" ON "Laser_outputs" ("Laser_name");

CREATE TABLE "Laser_upstream" (
	"Laser_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Laser_name", upstream_name),
	FOREIGN KEY("Laser_name") REFERENCES "Laser" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Laser_upstream_upstream_name" ON "Laser_upstream" (upstream_name);
CREATE INDEX "ix_Laser_upstream_Laser_name" ON "Laser_upstream" ("Laser_name");

CREATE TABLE "Laser_downstream" (
	"Laser_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Laser_name", downstream_name),
	FOREIGN KEY("Laser_name") REFERENCES "Laser" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Laser_downstream_downstream_name" ON "Laser_downstream" (downstream_name);
CREATE INDEX "ix_Laser_downstream_Laser_name" ON "Laser_downstream" ("Laser_name");

CREATE TABLE "Shutter_alias" (
	"Shutter_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Shutter_name", alias),
	FOREIGN KEY("Shutter_name") REFERENCES "Shutter" (name)
);
CREATE INDEX "ix_Shutter_alias_Shutter_name" ON "Shutter_alias" ("Shutter_name");
CREATE INDEX "ix_Shutter_alias_alias" ON "Shutter_alias" (alias);

CREATE TABLE "Shutter_inputs" (
	"Shutter_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Shutter_name", inputs),
	FOREIGN KEY("Shutter_name") REFERENCES "Shutter" (name)
);
CREATE INDEX "ix_Shutter_inputs_inputs" ON "Shutter_inputs" (inputs);
CREATE INDEX "ix_Shutter_inputs_Shutter_name" ON "Shutter_inputs" ("Shutter_name");

CREATE TABLE "Shutter_outputs" (
	"Shutter_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Shutter_name", outputs),
	FOREIGN KEY("Shutter_name") REFERENCES "Shutter" (name)
);
CREATE INDEX "ix_Shutter_outputs_Shutter_name" ON "Shutter_outputs" ("Shutter_name");
CREATE INDEX "ix_Shutter_outputs_outputs" ON "Shutter_outputs" (outputs);

CREATE TABLE "Shutter_upstream" (
	"Shutter_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Shutter_name", upstream_name),
	FOREIGN KEY("Shutter_name") REFERENCES "Shutter" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Shutter_upstream_upstream_name" ON "Shutter_upstream" (upstream_name);
CREATE INDEX "ix_Shutter_upstream_Shutter_name" ON "Shutter_upstream" ("Shutter_name");

CREATE TABLE "Shutter_downstream" (
	"Shutter_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Shutter_name", downstream_name),
	FOREIGN KEY("Shutter_name") REFERENCES "Shutter" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Shutter_downstream_downstream_name" ON "Shutter_downstream" (downstream_name);
CREATE INDEX "ix_Shutter_downstream_Shutter_name" ON "Shutter_downstream" ("Shutter_name");

CREATE TABLE "Valve_alias" (
	"Valve_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Valve_name", alias),
	FOREIGN KEY("Valve_name") REFERENCES "Valve" (name)
);
CREATE INDEX "ix_Valve_alias_alias" ON "Valve_alias" (alias);
CREATE INDEX "ix_Valve_alias_Valve_name" ON "Valve_alias" ("Valve_name");

CREATE TABLE "Valve_inputs" (
	"Valve_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Valve_name", inputs),
	FOREIGN KEY("Valve_name") REFERENCES "Valve" (name)
);
CREATE INDEX "ix_Valve_inputs_Valve_name" ON "Valve_inputs" ("Valve_name");
CREATE INDEX "ix_Valve_inputs_inputs" ON "Valve_inputs" (inputs);

CREATE TABLE "Valve_outputs" (
	"Valve_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Valve_name", outputs),
	FOREIGN KEY("Valve_name") REFERENCES "Valve" (name)
);
CREATE INDEX "ix_Valve_outputs_Valve_name" ON "Valve_outputs" ("Valve_name");
CREATE INDEX "ix_Valve_outputs_outputs" ON "Valve_outputs" (outputs);

CREATE TABLE "Valve_upstream" (
	"Valve_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Valve_name", upstream_name),
	FOREIGN KEY("Valve_name") REFERENCES "Valve" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Valve_upstream_upstream_name" ON "Valve_upstream" (upstream_name);
CREATE INDEX "ix_Valve_upstream_Valve_name" ON "Valve_upstream" ("Valve_name");

CREATE TABLE "Valve_downstream" (
	"Valve_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Valve_name", downstream_name),
	FOREIGN KEY("Valve_name") REFERENCES "Valve" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Valve_downstream_Valve_name" ON "Valve_downstream" ("Valve_name");
CREATE INDEX "ix_Valve_downstream_downstream_name" ON "Valve_downstream" (downstream_name);

CREATE TABLE "Marker_alias" (
	"Marker_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Marker_name", alias),
	FOREIGN KEY("Marker_name") REFERENCES "Marker" (name)
);
CREATE INDEX "ix_Marker_alias_alias" ON "Marker_alias" (alias);
CREATE INDEX "ix_Marker_alias_Marker_name" ON "Marker_alias" ("Marker_name");

CREATE TABLE "Marker_inputs" (
	"Marker_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Marker_name", inputs),
	FOREIGN KEY("Marker_name") REFERENCES "Marker" (name)
);
CREATE INDEX "ix_Marker_inputs_Marker_name" ON "Marker_inputs" ("Marker_name");
CREATE INDEX "ix_Marker_inputs_inputs" ON "Marker_inputs" (inputs);

CREATE TABLE "Marker_outputs" (
	"Marker_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Marker_name", outputs),
	FOREIGN KEY("Marker_name") REFERENCES "Marker" (name)
);
CREATE INDEX "ix_Marker_outputs_Marker_name" ON "Marker_outputs" ("Marker_name");
CREATE INDEX "ix_Marker_outputs_outputs" ON "Marker_outputs" (outputs);

CREATE TABLE "Marker_upstream" (
	"Marker_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Marker_name", upstream_name),
	FOREIGN KEY("Marker_name") REFERENCES "Marker" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Marker_upstream_upstream_name" ON "Marker_upstream" (upstream_name);
CREATE INDEX "ix_Marker_upstream_Marker_name" ON "Marker_upstream" ("Marker_name");

CREATE TABLE "Marker_downstream" (
	"Marker_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Marker_name", downstream_name),
	FOREIGN KEY("Marker_name") REFERENCES "Marker" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Marker_downstream_downstream_name" ON "Marker_downstream" (downstream_name);
CREATE INDEX "ix_Marker_downstream_Marker_name" ON "Marker_downstream" ("Marker_name");

CREATE TABLE "Aperture_alias" (
	"Aperture_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Aperture_name", alias),
	FOREIGN KEY("Aperture_name") REFERENCES "Aperture" (name)
);
CREATE INDEX "ix_Aperture_alias_Aperture_name" ON "Aperture_alias" ("Aperture_name");
CREATE INDEX "ix_Aperture_alias_alias" ON "Aperture_alias" (alias);

CREATE TABLE "Aperture_inputs" (
	"Aperture_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Aperture_name", inputs),
	FOREIGN KEY("Aperture_name") REFERENCES "Aperture" (name)
);
CREATE INDEX "ix_Aperture_inputs_Aperture_name" ON "Aperture_inputs" ("Aperture_name");
CREATE INDEX "ix_Aperture_inputs_inputs" ON "Aperture_inputs" (inputs);

CREATE TABLE "Aperture_outputs" (
	"Aperture_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Aperture_name", outputs),
	FOREIGN KEY("Aperture_name") REFERENCES "Aperture" (name)
);
CREATE INDEX "ix_Aperture_outputs_outputs" ON "Aperture_outputs" (outputs);
CREATE INDEX "ix_Aperture_outputs_Aperture_name" ON "Aperture_outputs" ("Aperture_name");

CREATE TABLE "Aperture_upstream" (
	"Aperture_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Aperture_name", upstream_name),
	FOREIGN KEY("Aperture_name") REFERENCES "Aperture" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Aperture_upstream_upstream_name" ON "Aperture_upstream" (upstream_name);
CREATE INDEX "ix_Aperture_upstream_Aperture_name" ON "Aperture_upstream" ("Aperture_name");

CREATE TABLE "Aperture_downstream" (
	"Aperture_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Aperture_name", downstream_name),
	FOREIGN KEY("Aperture_name") REFERENCES "Aperture" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Aperture_downstream_downstream_name" ON "Aperture_downstream" (downstream_name);
CREATE INDEX "ix_Aperture_downstream_Aperture_name" ON "Aperture_downstream" ("Aperture_name");

CREATE TABLE "Collimator_alias" (
	"Collimator_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Collimator_name", alias),
	FOREIGN KEY("Collimator_name") REFERENCES "Collimator" (name)
);
CREATE INDEX "ix_Collimator_alias_alias" ON "Collimator_alias" (alias);
CREATE INDEX "ix_Collimator_alias_Collimator_name" ON "Collimator_alias" ("Collimator_name");

CREATE TABLE "Collimator_inputs" (
	"Collimator_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Collimator_name", inputs),
	FOREIGN KEY("Collimator_name") REFERENCES "Collimator" (name)
);
CREATE INDEX "ix_Collimator_inputs_inputs" ON "Collimator_inputs" (inputs);
CREATE INDEX "ix_Collimator_inputs_Collimator_name" ON "Collimator_inputs" ("Collimator_name");

CREATE TABLE "Collimator_outputs" (
	"Collimator_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Collimator_name", outputs),
	FOREIGN KEY("Collimator_name") REFERENCES "Collimator" (name)
);
CREATE INDEX "ix_Collimator_outputs_Collimator_name" ON "Collimator_outputs" ("Collimator_name");
CREATE INDEX "ix_Collimator_outputs_outputs" ON "Collimator_outputs" (outputs);

CREATE TABLE "Collimator_upstream" (
	"Collimator_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Collimator_name", upstream_name),
	FOREIGN KEY("Collimator_name") REFERENCES "Collimator" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Collimator_upstream_Collimator_name" ON "Collimator_upstream" ("Collimator_name");
CREATE INDEX "ix_Collimator_upstream_upstream_name" ON "Collimator_upstream" (upstream_name);

CREATE TABLE "Collimator_downstream" (
	"Collimator_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Collimator_name", downstream_name),
	FOREIGN KEY("Collimator_name") REFERENCES "Collimator" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Collimator_downstream_Collimator_name" ON "Collimator_downstream" ("Collimator_name");
CREATE INDEX "ix_Collimator_downstream_downstream_name" ON "Collimator_downstream" (downstream_name);

CREATE TABLE "Target_alias" (
	"Target_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Target_name", alias),
	FOREIGN KEY("Target_name") REFERENCES "Target" (name)
);
CREATE INDEX "ix_Target_alias_alias" ON "Target_alias" (alias);
CREATE INDEX "ix_Target_alias_Target_name" ON "Target_alias" ("Target_name");

CREATE TABLE "Target_inputs" (
	"Target_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Target_name", inputs),
	FOREIGN KEY("Target_name") REFERENCES "Target" (name)
);
CREATE INDEX "ix_Target_inputs_Target_name" ON "Target_inputs" ("Target_name");
CREATE INDEX "ix_Target_inputs_inputs" ON "Target_inputs" (inputs);

CREATE TABLE "Target_outputs" (
	"Target_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Target_name", outputs),
	FOREIGN KEY("Target_name") REFERENCES "Target" (name)
);
CREATE INDEX "ix_Target_outputs_outputs" ON "Target_outputs" (outputs);
CREATE INDEX "ix_Target_outputs_Target_name" ON "Target_outputs" ("Target_name");

CREATE TABLE "Target_upstream" (
	"Target_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Target_name", upstream_name),
	FOREIGN KEY("Target_name") REFERENCES "Target" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Target_upstream_upstream_name" ON "Target_upstream" (upstream_name);
CREATE INDEX "ix_Target_upstream_Target_name" ON "Target_upstream" ("Target_name");

CREATE TABLE "Target_downstream" (
	"Target_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Target_name", downstream_name),
	FOREIGN KEY("Target_name") REFERENCES "Target" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Target_downstream_Target_name" ON "Target_downstream" ("Target_name");
CREATE INDEX "ix_Target_downstream_downstream_name" ON "Target_downstream" (downstream_name);

CREATE TABLE "Crystal_alias" (
	"Crystal_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Crystal_name", alias),
	FOREIGN KEY("Crystal_name") REFERENCES "Crystal" (name)
);
CREATE INDEX "ix_Crystal_alias_Crystal_name" ON "Crystal_alias" ("Crystal_name");
CREATE INDEX "ix_Crystal_alias_alias" ON "Crystal_alias" (alias);

CREATE TABLE "Crystal_inputs" (
	"Crystal_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Crystal_name", inputs),
	FOREIGN KEY("Crystal_name") REFERENCES "Crystal" (name)
);
CREATE INDEX "ix_Crystal_inputs_Crystal_name" ON "Crystal_inputs" ("Crystal_name");
CREATE INDEX "ix_Crystal_inputs_inputs" ON "Crystal_inputs" (inputs);

CREATE TABLE "Crystal_outputs" (
	"Crystal_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Crystal_name", outputs),
	FOREIGN KEY("Crystal_name") REFERENCES "Crystal" (name)
);
CREATE INDEX "ix_Crystal_outputs_outputs" ON "Crystal_outputs" (outputs);
CREATE INDEX "ix_Crystal_outputs_Crystal_name" ON "Crystal_outputs" ("Crystal_name");

CREATE TABLE "Crystal_upstream" (
	"Crystal_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Crystal_name", upstream_name),
	FOREIGN KEY("Crystal_name") REFERENCES "Crystal" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Crystal_upstream_Crystal_name" ON "Crystal_upstream" ("Crystal_name");
CREATE INDEX "ix_Crystal_upstream_upstream_name" ON "Crystal_upstream" (upstream_name);

CREATE TABLE "Crystal_downstream" (
	"Crystal_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Crystal_name", downstream_name),
	FOREIGN KEY("Crystal_name") REFERENCES "Crystal" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Crystal_downstream_Crystal_name" ON "Crystal_downstream" ("Crystal_name");
CREATE INDEX "ix_Crystal_downstream_downstream_name" ON "Crystal_downstream" (downstream_name);

CREATE TABLE "Drift_alias" (
	"Drift_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Drift_name", alias),
	FOREIGN KEY("Drift_name") REFERENCES "Drift" (name)
);
CREATE INDEX "ix_Drift_alias_Drift_name" ON "Drift_alias" ("Drift_name");
CREATE INDEX "ix_Drift_alias_alias" ON "Drift_alias" (alias);

CREATE TABLE "Drift_inputs" (
	"Drift_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Drift_name", inputs),
	FOREIGN KEY("Drift_name") REFERENCES "Drift" (name)
);
CREATE INDEX "ix_Drift_inputs_inputs" ON "Drift_inputs" (inputs);
CREATE INDEX "ix_Drift_inputs_Drift_name" ON "Drift_inputs" ("Drift_name");

CREATE TABLE "Drift_outputs" (
	"Drift_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Drift_name", outputs),
	FOREIGN KEY("Drift_name") REFERENCES "Drift" (name)
);
CREATE INDEX "ix_Drift_outputs_Drift_name" ON "Drift_outputs" ("Drift_name");
CREATE INDEX "ix_Drift_outputs_outputs" ON "Drift_outputs" (outputs);

CREATE TABLE "Drift_upstream" (
	"Drift_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Drift_name", upstream_name),
	FOREIGN KEY("Drift_name") REFERENCES "Drift" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Drift_upstream_upstream_name" ON "Drift_upstream" (upstream_name);
CREATE INDEX "ix_Drift_upstream_Drift_name" ON "Drift_upstream" ("Drift_name");

CREATE TABLE "Drift_downstream" (
	"Drift_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Drift_name", downstream_name),
	FOREIGN KEY("Drift_name") REFERENCES "Drift" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Drift_downstream_Drift_name" ON "Drift_downstream" ("Drift_name");
CREATE INDEX "ix_Drift_downstream_downstream_name" ON "Drift_downstream" (downstream_name);

CREATE TABLE "Magnet_alias" (
	"Magnet_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Magnet_name", alias),
	FOREIGN KEY("Magnet_name") REFERENCES "Magnet" (name)
);
CREATE INDEX "ix_Magnet_alias_Magnet_name" ON "Magnet_alias" ("Magnet_name");
CREATE INDEX "ix_Magnet_alias_alias" ON "Magnet_alias" (alias);

CREATE TABLE "Magnet_inputs" (
	"Magnet_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Magnet_name", inputs),
	FOREIGN KEY("Magnet_name") REFERENCES "Magnet" (name)
);
CREATE INDEX "ix_Magnet_inputs_Magnet_name" ON "Magnet_inputs" ("Magnet_name");
CREATE INDEX "ix_Magnet_inputs_inputs" ON "Magnet_inputs" (inputs);

CREATE TABLE "Magnet_outputs" (
	"Magnet_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Magnet_name", outputs),
	FOREIGN KEY("Magnet_name") REFERENCES "Magnet" (name)
);
CREATE INDEX "ix_Magnet_outputs_outputs" ON "Magnet_outputs" (outputs);
CREATE INDEX "ix_Magnet_outputs_Magnet_name" ON "Magnet_outputs" ("Magnet_name");

CREATE TABLE "Magnet_upstream" (
	"Magnet_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Magnet_name", upstream_name),
	FOREIGN KEY("Magnet_name") REFERENCES "Magnet" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Magnet_upstream_upstream_name" ON "Magnet_upstream" (upstream_name);
CREATE INDEX "ix_Magnet_upstream_Magnet_name" ON "Magnet_upstream" ("Magnet_name");

CREATE TABLE "Magnet_downstream" (
	"Magnet_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Magnet_name", downstream_name),
	FOREIGN KEY("Magnet_name") REFERENCES "Magnet" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Magnet_downstream_downstream_name" ON "Magnet_downstream" (downstream_name);
CREATE INDEX "ix_Magnet_downstream_Magnet_name" ON "Magnet_downstream" ("Magnet_name");

CREATE TABLE "RFCavity_alias" (
	"RFCavity_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("RFCavity_name", alias),
	FOREIGN KEY("RFCavity_name") REFERENCES "RFCavity" (name)
);
CREATE INDEX "ix_RFCavity_alias_alias" ON "RFCavity_alias" (alias);
CREATE INDEX "ix_RFCavity_alias_RFCavity_name" ON "RFCavity_alias" ("RFCavity_name");

CREATE TABLE "RFCavity_inputs" (
	"RFCavity_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("RFCavity_name", inputs),
	FOREIGN KEY("RFCavity_name") REFERENCES "RFCavity" (name)
);
CREATE INDEX "ix_RFCavity_inputs_RFCavity_name" ON "RFCavity_inputs" ("RFCavity_name");
CREATE INDEX "ix_RFCavity_inputs_inputs" ON "RFCavity_inputs" (inputs);

CREATE TABLE "RFCavity_outputs" (
	"RFCavity_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("RFCavity_name", outputs),
	FOREIGN KEY("RFCavity_name") REFERENCES "RFCavity" (name)
);
CREATE INDEX "ix_RFCavity_outputs_outputs" ON "RFCavity_outputs" (outputs);
CREATE INDEX "ix_RFCavity_outputs_RFCavity_name" ON "RFCavity_outputs" ("RFCavity_name");

CREATE TABLE "RFCavity_upstream" (
	"RFCavity_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("RFCavity_name", upstream_name),
	FOREIGN KEY("RFCavity_name") REFERENCES "RFCavity" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_RFCavity_upstream_RFCavity_name" ON "RFCavity_upstream" ("RFCavity_name");
CREATE INDEX "ix_RFCavity_upstream_upstream_name" ON "RFCavity_upstream" (upstream_name);

CREATE TABLE "RFCavity_downstream" (
	"RFCavity_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("RFCavity_name", downstream_name),
	FOREIGN KEY("RFCavity_name") REFERENCES "RFCavity" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_RFCavity_downstream_RFCavity_name" ON "RFCavity_downstream" ("RFCavity_name");
CREATE INDEX "ix_RFCavity_downstream_downstream_name" ON "RFCavity_downstream" (downstream_name);

CREATE TABLE "RFDeflectingCavity_alias" (
	"RFDeflectingCavity_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("RFDeflectingCavity_name", alias),
	FOREIGN KEY("RFDeflectingCavity_name") REFERENCES "RFDeflectingCavity" (name)
);
CREATE INDEX "ix_RFDeflectingCavity_alias_alias" ON "RFDeflectingCavity_alias" (alias);
CREATE INDEX "ix_RFDeflectingCavity_alias_RFDeflectingCavity_name" ON "RFDeflectingCavity_alias" ("RFDeflectingCavity_name");

CREATE TABLE "RFDeflectingCavity_inputs" (
	"RFDeflectingCavity_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("RFDeflectingCavity_name", inputs),
	FOREIGN KEY("RFDeflectingCavity_name") REFERENCES "RFDeflectingCavity" (name)
);
CREATE INDEX "ix_RFDeflectingCavity_inputs_inputs" ON "RFDeflectingCavity_inputs" (inputs);
CREATE INDEX "ix_RFDeflectingCavity_inputs_RFDeflectingCavity_name" ON "RFDeflectingCavity_inputs" ("RFDeflectingCavity_name");

CREATE TABLE "RFDeflectingCavity_outputs" (
	"RFDeflectingCavity_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("RFDeflectingCavity_name", outputs),
	FOREIGN KEY("RFDeflectingCavity_name") REFERENCES "RFDeflectingCavity" (name)
);
CREATE INDEX "ix_RFDeflectingCavity_outputs_RFDeflectingCavity_name" ON "RFDeflectingCavity_outputs" ("RFDeflectingCavity_name");
CREATE INDEX "ix_RFDeflectingCavity_outputs_outputs" ON "RFDeflectingCavity_outputs" (outputs);

CREATE TABLE "RFDeflectingCavity_upstream" (
	"RFDeflectingCavity_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("RFDeflectingCavity_name", upstream_name),
	FOREIGN KEY("RFDeflectingCavity_name") REFERENCES "RFDeflectingCavity" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_RFDeflectingCavity_upstream_upstream_name" ON "RFDeflectingCavity_upstream" (upstream_name);
CREATE INDEX "ix_RFDeflectingCavity_upstream_RFDeflectingCavity_name" ON "RFDeflectingCavity_upstream" ("RFDeflectingCavity_name");

CREATE TABLE "RFDeflectingCavity_downstream" (
	"RFDeflectingCavity_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("RFDeflectingCavity_name", downstream_name),
	FOREIGN KEY("RFDeflectingCavity_name") REFERENCES "RFDeflectingCavity" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_RFDeflectingCavity_downstream_RFDeflectingCavity_name" ON "RFDeflectingCavity_downstream" ("RFDeflectingCavity_name");
CREATE INDEX "ix_RFDeflectingCavity_downstream_downstream_name" ON "RFDeflectingCavity_downstream" (downstream_name);

CREATE TABLE "CrabCavity_alias" (
	"CrabCavity_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("CrabCavity_name", alias),
	FOREIGN KEY("CrabCavity_name") REFERENCES "CrabCavity" (name)
);
CREATE INDEX "ix_CrabCavity_alias_alias" ON "CrabCavity_alias" (alias);
CREATE INDEX "ix_CrabCavity_alias_CrabCavity_name" ON "CrabCavity_alias" ("CrabCavity_name");

CREATE TABLE "CrabCavity_inputs" (
	"CrabCavity_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("CrabCavity_name", inputs),
	FOREIGN KEY("CrabCavity_name") REFERENCES "CrabCavity" (name)
);
CREATE INDEX "ix_CrabCavity_inputs_CrabCavity_name" ON "CrabCavity_inputs" ("CrabCavity_name");
CREATE INDEX "ix_CrabCavity_inputs_inputs" ON "CrabCavity_inputs" (inputs);

CREATE TABLE "CrabCavity_outputs" (
	"CrabCavity_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("CrabCavity_name", outputs),
	FOREIGN KEY("CrabCavity_name") REFERENCES "CrabCavity" (name)
);
CREATE INDEX "ix_CrabCavity_outputs_outputs" ON "CrabCavity_outputs" (outputs);
CREATE INDEX "ix_CrabCavity_outputs_CrabCavity_name" ON "CrabCavity_outputs" ("CrabCavity_name");

CREATE TABLE "CrabCavity_upstream" (
	"CrabCavity_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("CrabCavity_name", upstream_name),
	FOREIGN KEY("CrabCavity_name") REFERENCES "CrabCavity" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_CrabCavity_upstream_upstream_name" ON "CrabCavity_upstream" (upstream_name);
CREATE INDEX "ix_CrabCavity_upstream_CrabCavity_name" ON "CrabCavity_upstream" ("CrabCavity_name");

CREATE TABLE "CrabCavity_downstream" (
	"CrabCavity_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("CrabCavity_name", downstream_name),
	FOREIGN KEY("CrabCavity_name") REFERENCES "CrabCavity" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_CrabCavity_downstream_CrabCavity_name" ON "CrabCavity_downstream" ("CrabCavity_name");
CREATE INDEX "ix_CrabCavity_downstream_downstream_name" ON "CrabCavity_downstream" (downstream_name);

CREATE TABLE "Wakefield_alias" (
	"Wakefield_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Wakefield_name", alias),
	FOREIGN KEY("Wakefield_name") REFERENCES "Wakefield" (name)
);
CREATE INDEX "ix_Wakefield_alias_alias" ON "Wakefield_alias" (alias);
CREATE INDEX "ix_Wakefield_alias_Wakefield_name" ON "Wakefield_alias" ("Wakefield_name");

CREATE TABLE "Wakefield_inputs" (
	"Wakefield_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Wakefield_name", inputs),
	FOREIGN KEY("Wakefield_name") REFERENCES "Wakefield" (name)
);
CREATE INDEX "ix_Wakefield_inputs_Wakefield_name" ON "Wakefield_inputs" ("Wakefield_name");
CREATE INDEX "ix_Wakefield_inputs_inputs" ON "Wakefield_inputs" (inputs);

CREATE TABLE "Wakefield_outputs" (
	"Wakefield_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Wakefield_name", outputs),
	FOREIGN KEY("Wakefield_name") REFERENCES "Wakefield" (name)
);
CREATE INDEX "ix_Wakefield_outputs_outputs" ON "Wakefield_outputs" (outputs);
CREATE INDEX "ix_Wakefield_outputs_Wakefield_name" ON "Wakefield_outputs" ("Wakefield_name");

CREATE TABLE "Wakefield_upstream" (
	"Wakefield_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Wakefield_name", upstream_name),
	FOREIGN KEY("Wakefield_name") REFERENCES "Wakefield" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Wakefield_upstream_Wakefield_name" ON "Wakefield_upstream" ("Wakefield_name");
CREATE INDEX "ix_Wakefield_upstream_upstream_name" ON "Wakefield_upstream" (upstream_name);

CREATE TABLE "Wakefield_downstream" (
	"Wakefield_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Wakefield_name", downstream_name),
	FOREIGN KEY("Wakefield_name") REFERENCES "Wakefield" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Wakefield_downstream_downstream_name" ON "Wakefield_downstream" (downstream_name);
CREATE INDEX "ix_Wakefield_downstream_Wakefield_name" ON "Wakefield_downstream" ("Wakefield_name");

CREATE TABLE "LowLevelRF_alias" (
	"LowLevelRF_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("LowLevelRF_name", alias),
	FOREIGN KEY("LowLevelRF_name") REFERENCES "LowLevelRF" (name)
);
CREATE INDEX "ix_LowLevelRF_alias_LowLevelRF_name" ON "LowLevelRF_alias" ("LowLevelRF_name");
CREATE INDEX "ix_LowLevelRF_alias_alias" ON "LowLevelRF_alias" (alias);

CREATE TABLE "LowLevelRF_inputs" (
	"LowLevelRF_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("LowLevelRF_name", inputs),
	FOREIGN KEY("LowLevelRF_name") REFERENCES "LowLevelRF" (name)
);
CREATE INDEX "ix_LowLevelRF_inputs_inputs" ON "LowLevelRF_inputs" (inputs);
CREATE INDEX "ix_LowLevelRF_inputs_LowLevelRF_name" ON "LowLevelRF_inputs" ("LowLevelRF_name");

CREATE TABLE "LowLevelRF_outputs" (
	"LowLevelRF_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("LowLevelRF_name", outputs),
	FOREIGN KEY("LowLevelRF_name") REFERENCES "LowLevelRF" (name)
);
CREATE INDEX "ix_LowLevelRF_outputs_LowLevelRF_name" ON "LowLevelRF_outputs" ("LowLevelRF_name");
CREATE INDEX "ix_LowLevelRF_outputs_outputs" ON "LowLevelRF_outputs" (outputs);

CREATE TABLE "LowLevelRF_upstream" (
	"LowLevelRF_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("LowLevelRF_name", upstream_name),
	FOREIGN KEY("LowLevelRF_name") REFERENCES "LowLevelRF" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_LowLevelRF_upstream_upstream_name" ON "LowLevelRF_upstream" (upstream_name);
CREATE INDEX "ix_LowLevelRF_upstream_LowLevelRF_name" ON "LowLevelRF_upstream" ("LowLevelRF_name");

CREATE TABLE "LowLevelRF_downstream" (
	"LowLevelRF_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("LowLevelRF_name", downstream_name),
	FOREIGN KEY("LowLevelRF_name") REFERENCES "LowLevelRF" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_LowLevelRF_downstream_LowLevelRF_name" ON "LowLevelRF_downstream" ("LowLevelRF_name");
CREATE INDEX "ix_LowLevelRF_downstream_downstream_name" ON "LowLevelRF_downstream" (downstream_name);

CREATE TABLE "Diagnostic_alias" (
	"Diagnostic_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Diagnostic_name", alias),
	FOREIGN KEY("Diagnostic_name") REFERENCES "Diagnostic" (name)
);
CREATE INDEX "ix_Diagnostic_alias_Diagnostic_name" ON "Diagnostic_alias" ("Diagnostic_name");
CREATE INDEX "ix_Diagnostic_alias_alias" ON "Diagnostic_alias" (alias);

CREATE TABLE "Diagnostic_inputs" (
	"Diagnostic_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Diagnostic_name", inputs),
	FOREIGN KEY("Diagnostic_name") REFERENCES "Diagnostic" (name)
);
CREATE INDEX "ix_Diagnostic_inputs_inputs" ON "Diagnostic_inputs" (inputs);
CREATE INDEX "ix_Diagnostic_inputs_Diagnostic_name" ON "Diagnostic_inputs" ("Diagnostic_name");

CREATE TABLE "Diagnostic_outputs" (
	"Diagnostic_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Diagnostic_name", outputs),
	FOREIGN KEY("Diagnostic_name") REFERENCES "Diagnostic" (name)
);
CREATE INDEX "ix_Diagnostic_outputs_outputs" ON "Diagnostic_outputs" (outputs);
CREATE INDEX "ix_Diagnostic_outputs_Diagnostic_name" ON "Diagnostic_outputs" ("Diagnostic_name");

CREATE TABLE "Diagnostic_upstream" (
	"Diagnostic_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Diagnostic_name", upstream_name),
	FOREIGN KEY("Diagnostic_name") REFERENCES "Diagnostic" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Diagnostic_upstream_upstream_name" ON "Diagnostic_upstream" (upstream_name);
CREATE INDEX "ix_Diagnostic_upstream_Diagnostic_name" ON "Diagnostic_upstream" ("Diagnostic_name");

CREATE TABLE "Diagnostic_downstream" (
	"Diagnostic_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Diagnostic_name", downstream_name),
	FOREIGN KEY("Diagnostic_name") REFERENCES "Diagnostic" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Diagnostic_downstream_Diagnostic_name" ON "Diagnostic_downstream" ("Diagnostic_name");
CREATE INDEX "ix_Diagnostic_downstream_downstream_name" ON "Diagnostic_downstream" (downstream_name);

CREATE TABLE "BeamPositionMonitor_alias" (
	"BeamPositionMonitor_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("BeamPositionMonitor_name", alias),
	FOREIGN KEY("BeamPositionMonitor_name") REFERENCES "BeamPositionMonitor" (name)
);
CREATE INDEX "ix_BeamPositionMonitor_alias_alias" ON "BeamPositionMonitor_alias" (alias);
CREATE INDEX "ix_BeamPositionMonitor_alias_BeamPositionMonitor_name" ON "BeamPositionMonitor_alias" ("BeamPositionMonitor_name");

CREATE TABLE "BeamPositionMonitor_inputs" (
	"BeamPositionMonitor_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("BeamPositionMonitor_name", inputs),
	FOREIGN KEY("BeamPositionMonitor_name") REFERENCES "BeamPositionMonitor" (name)
);
CREATE INDEX "ix_BeamPositionMonitor_inputs_inputs" ON "BeamPositionMonitor_inputs" (inputs);
CREATE INDEX "ix_BeamPositionMonitor_inputs_BeamPositionMonitor_name" ON "BeamPositionMonitor_inputs" ("BeamPositionMonitor_name");

CREATE TABLE "BeamPositionMonitor_outputs" (
	"BeamPositionMonitor_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("BeamPositionMonitor_name", outputs),
	FOREIGN KEY("BeamPositionMonitor_name") REFERENCES "BeamPositionMonitor" (name)
);
CREATE INDEX "ix_BeamPositionMonitor_outputs_BeamPositionMonitor_name" ON "BeamPositionMonitor_outputs" ("BeamPositionMonitor_name");
CREATE INDEX "ix_BeamPositionMonitor_outputs_outputs" ON "BeamPositionMonitor_outputs" (outputs);

CREATE TABLE "BeamPositionMonitor_upstream" (
	"BeamPositionMonitor_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("BeamPositionMonitor_name", upstream_name),
	FOREIGN KEY("BeamPositionMonitor_name") REFERENCES "BeamPositionMonitor" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_BeamPositionMonitor_upstream_upstream_name" ON "BeamPositionMonitor_upstream" (upstream_name);
CREATE INDEX "ix_BeamPositionMonitor_upstream_BeamPositionMonitor_name" ON "BeamPositionMonitor_upstream" ("BeamPositionMonitor_name");

CREATE TABLE "BeamPositionMonitor_downstream" (
	"BeamPositionMonitor_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("BeamPositionMonitor_name", downstream_name),
	FOREIGN KEY("BeamPositionMonitor_name") REFERENCES "BeamPositionMonitor" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_BeamPositionMonitor_downstream_BeamPositionMonitor_name" ON "BeamPositionMonitor_downstream" ("BeamPositionMonitor_name");
CREATE INDEX "ix_BeamPositionMonitor_downstream_downstream_name" ON "BeamPositionMonitor_downstream" (downstream_name);

CREATE TABLE "BeamArrivalMonitor_alias" (
	"BeamArrivalMonitor_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("BeamArrivalMonitor_name", alias),
	FOREIGN KEY("BeamArrivalMonitor_name") REFERENCES "BeamArrivalMonitor" (name)
);
CREATE INDEX "ix_BeamArrivalMonitor_alias_alias" ON "BeamArrivalMonitor_alias" (alias);
CREATE INDEX "ix_BeamArrivalMonitor_alias_BeamArrivalMonitor_name" ON "BeamArrivalMonitor_alias" ("BeamArrivalMonitor_name");

CREATE TABLE "BeamArrivalMonitor_inputs" (
	"BeamArrivalMonitor_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("BeamArrivalMonitor_name", inputs),
	FOREIGN KEY("BeamArrivalMonitor_name") REFERENCES "BeamArrivalMonitor" (name)
);
CREATE INDEX "ix_BeamArrivalMonitor_inputs_BeamArrivalMonitor_name" ON "BeamArrivalMonitor_inputs" ("BeamArrivalMonitor_name");
CREATE INDEX "ix_BeamArrivalMonitor_inputs_inputs" ON "BeamArrivalMonitor_inputs" (inputs);

CREATE TABLE "BeamArrivalMonitor_outputs" (
	"BeamArrivalMonitor_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("BeamArrivalMonitor_name", outputs),
	FOREIGN KEY("BeamArrivalMonitor_name") REFERENCES "BeamArrivalMonitor" (name)
);
CREATE INDEX "ix_BeamArrivalMonitor_outputs_outputs" ON "BeamArrivalMonitor_outputs" (outputs);
CREATE INDEX "ix_BeamArrivalMonitor_outputs_BeamArrivalMonitor_name" ON "BeamArrivalMonitor_outputs" ("BeamArrivalMonitor_name");

CREATE TABLE "BeamArrivalMonitor_upstream" (
	"BeamArrivalMonitor_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("BeamArrivalMonitor_name", upstream_name),
	FOREIGN KEY("BeamArrivalMonitor_name") REFERENCES "BeamArrivalMonitor" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_BeamArrivalMonitor_upstream_BeamArrivalMonitor_name" ON "BeamArrivalMonitor_upstream" ("BeamArrivalMonitor_name");
CREATE INDEX "ix_BeamArrivalMonitor_upstream_upstream_name" ON "BeamArrivalMonitor_upstream" (upstream_name);

CREATE TABLE "BeamArrivalMonitor_downstream" (
	"BeamArrivalMonitor_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("BeamArrivalMonitor_name", downstream_name),
	FOREIGN KEY("BeamArrivalMonitor_name") REFERENCES "BeamArrivalMonitor" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_BeamArrivalMonitor_downstream_downstream_name" ON "BeamArrivalMonitor_downstream" (downstream_name);
CREATE INDEX "ix_BeamArrivalMonitor_downstream_BeamArrivalMonitor_name" ON "BeamArrivalMonitor_downstream" ("BeamArrivalMonitor_name");

CREATE TABLE "BunchLengthMonitor_alias" (
	"BunchLengthMonitor_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("BunchLengthMonitor_name", alias),
	FOREIGN KEY("BunchLengthMonitor_name") REFERENCES "BunchLengthMonitor" (name)
);
CREATE INDEX "ix_BunchLengthMonitor_alias_BunchLengthMonitor_name" ON "BunchLengthMonitor_alias" ("BunchLengthMonitor_name");
CREATE INDEX "ix_BunchLengthMonitor_alias_alias" ON "BunchLengthMonitor_alias" (alias);

CREATE TABLE "BunchLengthMonitor_inputs" (
	"BunchLengthMonitor_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("BunchLengthMonitor_name", inputs),
	FOREIGN KEY("BunchLengthMonitor_name") REFERENCES "BunchLengthMonitor" (name)
);
CREATE INDEX "ix_BunchLengthMonitor_inputs_BunchLengthMonitor_name" ON "BunchLengthMonitor_inputs" ("BunchLengthMonitor_name");
CREATE INDEX "ix_BunchLengthMonitor_inputs_inputs" ON "BunchLengthMonitor_inputs" (inputs);

CREATE TABLE "BunchLengthMonitor_outputs" (
	"BunchLengthMonitor_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("BunchLengthMonitor_name", outputs),
	FOREIGN KEY("BunchLengthMonitor_name") REFERENCES "BunchLengthMonitor" (name)
);
CREATE INDEX "ix_BunchLengthMonitor_outputs_outputs" ON "BunchLengthMonitor_outputs" (outputs);
CREATE INDEX "ix_BunchLengthMonitor_outputs_BunchLengthMonitor_name" ON "BunchLengthMonitor_outputs" ("BunchLengthMonitor_name");

CREATE TABLE "BunchLengthMonitor_upstream" (
	"BunchLengthMonitor_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("BunchLengthMonitor_name", upstream_name),
	FOREIGN KEY("BunchLengthMonitor_name") REFERENCES "BunchLengthMonitor" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_BunchLengthMonitor_upstream_upstream_name" ON "BunchLengthMonitor_upstream" (upstream_name);
CREATE INDEX "ix_BunchLengthMonitor_upstream_BunchLengthMonitor_name" ON "BunchLengthMonitor_upstream" ("BunchLengthMonitor_name");

CREATE TABLE "BunchLengthMonitor_downstream" (
	"BunchLengthMonitor_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("BunchLengthMonitor_name", downstream_name),
	FOREIGN KEY("BunchLengthMonitor_name") REFERENCES "BunchLengthMonitor" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_BunchLengthMonitor_downstream_downstream_name" ON "BunchLengthMonitor_downstream" (downstream_name);
CREATE INDEX "ix_BunchLengthMonitor_downstream_BunchLengthMonitor_name" ON "BunchLengthMonitor_downstream" ("BunchLengthMonitor_name");

CREATE TABLE "Camera_alias" (
	"Camera_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Camera_name", alias),
	FOREIGN KEY("Camera_name") REFERENCES "Camera" (name)
);
CREATE INDEX "ix_Camera_alias_alias" ON "Camera_alias" (alias);
CREATE INDEX "ix_Camera_alias_Camera_name" ON "Camera_alias" ("Camera_name");

CREATE TABLE "Camera_inputs" (
	"Camera_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Camera_name", inputs),
	FOREIGN KEY("Camera_name") REFERENCES "Camera" (name)
);
CREATE INDEX "ix_Camera_inputs_inputs" ON "Camera_inputs" (inputs);
CREATE INDEX "ix_Camera_inputs_Camera_name" ON "Camera_inputs" ("Camera_name");

CREATE TABLE "Camera_outputs" (
	"Camera_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Camera_name", outputs),
	FOREIGN KEY("Camera_name") REFERENCES "Camera" (name)
);
CREATE INDEX "ix_Camera_outputs_outputs" ON "Camera_outputs" (outputs);
CREATE INDEX "ix_Camera_outputs_Camera_name" ON "Camera_outputs" ("Camera_name");

CREATE TABLE "Camera_upstream" (
	"Camera_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Camera_name", upstream_name),
	FOREIGN KEY("Camera_name") REFERENCES "Camera" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Camera_upstream_Camera_name" ON "Camera_upstream" ("Camera_name");
CREATE INDEX "ix_Camera_upstream_upstream_name" ON "Camera_upstream" (upstream_name);

CREATE TABLE "Camera_downstream" (
	"Camera_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Camera_name", downstream_name),
	FOREIGN KEY("Camera_name") REFERENCES "Camera" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Camera_downstream_Camera_name" ON "Camera_downstream" ("Camera_name");
CREATE INDEX "ix_Camera_downstream_downstream_name" ON "Camera_downstream" (downstream_name);

CREATE TABLE "Screen_alias" (
	"Screen_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Screen_name", alias),
	FOREIGN KEY("Screen_name") REFERENCES "Screen" (name)
);
CREATE INDEX "ix_Screen_alias_Screen_name" ON "Screen_alias" ("Screen_name");
CREATE INDEX "ix_Screen_alias_alias" ON "Screen_alias" (alias);

CREATE TABLE "Screen_inputs" (
	"Screen_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Screen_name", inputs),
	FOREIGN KEY("Screen_name") REFERENCES "Screen" (name)
);
CREATE INDEX "ix_Screen_inputs_inputs" ON "Screen_inputs" (inputs);
CREATE INDEX "ix_Screen_inputs_Screen_name" ON "Screen_inputs" ("Screen_name");

CREATE TABLE "Screen_outputs" (
	"Screen_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Screen_name", outputs),
	FOREIGN KEY("Screen_name") REFERENCES "Screen" (name)
);
CREATE INDEX "ix_Screen_outputs_outputs" ON "Screen_outputs" (outputs);
CREATE INDEX "ix_Screen_outputs_Screen_name" ON "Screen_outputs" ("Screen_name");

CREATE TABLE "Screen_upstream" (
	"Screen_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Screen_name", upstream_name),
	FOREIGN KEY("Screen_name") REFERENCES "Screen" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Screen_upstream_Screen_name" ON "Screen_upstream" ("Screen_name");
CREATE INDEX "ix_Screen_upstream_upstream_name" ON "Screen_upstream" (upstream_name);

CREATE TABLE "Screen_downstream" (
	"Screen_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Screen_name", downstream_name),
	FOREIGN KEY("Screen_name") REFERENCES "Screen" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Screen_downstream_Screen_name" ON "Screen_downstream" ("Screen_name");
CREATE INDEX "ix_Screen_downstream_downstream_name" ON "Screen_downstream" (downstream_name);

CREATE TABLE "WireScanner_alias" (
	"WireScanner_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("WireScanner_name", alias),
	FOREIGN KEY("WireScanner_name") REFERENCES "WireScanner" (name)
);
CREATE INDEX "ix_WireScanner_alias_WireScanner_name" ON "WireScanner_alias" ("WireScanner_name");
CREATE INDEX "ix_WireScanner_alias_alias" ON "WireScanner_alias" (alias);

CREATE TABLE "WireScanner_inputs" (
	"WireScanner_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("WireScanner_name", inputs),
	FOREIGN KEY("WireScanner_name") REFERENCES "WireScanner" (name)
);
CREATE INDEX "ix_WireScanner_inputs_inputs" ON "WireScanner_inputs" (inputs);
CREATE INDEX "ix_WireScanner_inputs_WireScanner_name" ON "WireScanner_inputs" ("WireScanner_name");

CREATE TABLE "WireScanner_outputs" (
	"WireScanner_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("WireScanner_name", outputs),
	FOREIGN KEY("WireScanner_name") REFERENCES "WireScanner" (name)
);
CREATE INDEX "ix_WireScanner_outputs_WireScanner_name" ON "WireScanner_outputs" ("WireScanner_name");
CREATE INDEX "ix_WireScanner_outputs_outputs" ON "WireScanner_outputs" (outputs);

CREATE TABLE "WireScanner_upstream" (
	"WireScanner_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("WireScanner_name", upstream_name),
	FOREIGN KEY("WireScanner_name") REFERENCES "WireScanner" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_WireScanner_upstream_WireScanner_name" ON "WireScanner_upstream" ("WireScanner_name");
CREATE INDEX "ix_WireScanner_upstream_upstream_name" ON "WireScanner_upstream" (upstream_name);

CREATE TABLE "WireScanner_downstream" (
	"WireScanner_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("WireScanner_name", downstream_name),
	FOREIGN KEY("WireScanner_name") REFERENCES "WireScanner" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_WireScanner_downstream_WireScanner_name" ON "WireScanner_downstream" ("WireScanner_name");
CREATE INDEX "ix_WireScanner_downstream_downstream_name" ON "WireScanner_downstream" (downstream_name);

CREATE TABLE "ChargeDiagnostic_alias" (
	"ChargeDiagnostic_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("ChargeDiagnostic_name", alias),
	FOREIGN KEY("ChargeDiagnostic_name") REFERENCES "ChargeDiagnostic" (name)
);
CREATE INDEX "ix_ChargeDiagnostic_alias_alias" ON "ChargeDiagnostic_alias" (alias);
CREATE INDEX "ix_ChargeDiagnostic_alias_ChargeDiagnostic_name" ON "ChargeDiagnostic_alias" ("ChargeDiagnostic_name");

CREATE TABLE "ChargeDiagnostic_inputs" (
	"ChargeDiagnostic_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("ChargeDiagnostic_name", inputs),
	FOREIGN KEY("ChargeDiagnostic_name") REFERENCES "ChargeDiagnostic" (name)
);
CREATE INDEX "ix_ChargeDiagnostic_inputs_ChargeDiagnostic_name" ON "ChargeDiagnostic_inputs" ("ChargeDiagnostic_name");
CREATE INDEX "ix_ChargeDiagnostic_inputs_inputs" ON "ChargeDiagnostic_inputs" (inputs);

CREATE TABLE "ChargeDiagnostic_outputs" (
	"ChargeDiagnostic_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("ChargeDiagnostic_name", outputs),
	FOREIGN KEY("ChargeDiagnostic_name") REFERENCES "ChargeDiagnostic" (name)
);
CREATE INDEX "ix_ChargeDiagnostic_outputs_outputs" ON "ChargeDiagnostic_outputs" (outputs);
CREATE INDEX "ix_ChargeDiagnostic_outputs_ChargeDiagnostic_name" ON "ChargeDiagnostic_outputs" ("ChargeDiagnostic_name");

CREATE TABLE "ChargeDiagnostic_upstream" (
	"ChargeDiagnostic_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("ChargeDiagnostic_name", upstream_name),
	FOREIGN KEY("ChargeDiagnostic_name") REFERENCES "ChargeDiagnostic" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_ChargeDiagnostic_upstream_ChargeDiagnostic_name" ON "ChargeDiagnostic_upstream" ("ChargeDiagnostic_name");
CREATE INDEX "ix_ChargeDiagnostic_upstream_upstream_name" ON "ChargeDiagnostic_upstream" (upstream_name);

CREATE TABLE "ChargeDiagnostic_downstream" (
	"ChargeDiagnostic_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("ChargeDiagnostic_name", downstream_name),
	FOREIGN KEY("ChargeDiagnostic_name") REFERENCES "ChargeDiagnostic" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_ChargeDiagnostic_downstream_downstream_name" ON "ChargeDiagnostic_downstream" (downstream_name);
CREATE INDEX "ix_ChargeDiagnostic_downstream_ChargeDiagnostic_name" ON "ChargeDiagnostic_downstream" ("ChargeDiagnostic_name");

CREATE TABLE "WallCurrentMonitor_alias" (
	"WallCurrentMonitor_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("WallCurrentMonitor_name", alias),
	FOREIGN KEY("WallCurrentMonitor_name") REFERENCES "WallCurrentMonitor" (name)
);
CREATE INDEX "ix_WallCurrentMonitor_alias_alias" ON "WallCurrentMonitor_alias" (alias);
CREATE INDEX "ix_WallCurrentMonitor_alias_WallCurrentMonitor_name" ON "WallCurrentMonitor_alias" ("WallCurrentMonitor_name");

CREATE TABLE "WallCurrentMonitor_inputs" (
	"WallCurrentMonitor_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("WallCurrentMonitor_name", inputs),
	FOREIGN KEY("WallCurrentMonitor_name") REFERENCES "WallCurrentMonitor" (name)
);
CREATE INDEX "ix_WallCurrentMonitor_inputs_WallCurrentMonitor_name" ON "WallCurrentMonitor_inputs" ("WallCurrentMonitor_name");
CREATE INDEX "ix_WallCurrentMonitor_inputs_inputs" ON "WallCurrentMonitor_inputs" (inputs);

CREATE TABLE "WallCurrentMonitor_outputs" (
	"WallCurrentMonitor_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("WallCurrentMonitor_name", outputs),
	FOREIGN KEY("WallCurrentMonitor_name") REFERENCES "WallCurrentMonitor" (name)
);
CREATE INDEX "ix_WallCurrentMonitor_outputs_WallCurrentMonitor_name" ON "WallCurrentMonitor_outputs" ("WallCurrentMonitor_name");
CREATE INDEX "ix_WallCurrentMonitor_outputs_outputs" ON "WallCurrentMonitor_outputs" (outputs);

CREATE TABLE "WallCurrentMonitor_upstream" (
	"WallCurrentMonitor_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("WallCurrentMonitor_name", upstream_name),
	FOREIGN KEY("WallCurrentMonitor_name") REFERENCES "WallCurrentMonitor" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_WallCurrentMonitor_upstream_WallCurrentMonitor_name" ON "WallCurrentMonitor_upstream" ("WallCurrentMonitor_name");
CREATE INDEX "ix_WallCurrentMonitor_upstream_upstream_name" ON "WallCurrentMonitor_upstream" (upstream_name);

CREATE TABLE "WallCurrentMonitor_downstream" (
	"WallCurrentMonitor_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("WallCurrentMonitor_name", downstream_name),
	FOREIGN KEY("WallCurrentMonitor_name") REFERENCES "WallCurrentMonitor" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_WallCurrentMonitor_downstream_downstream_name" ON "WallCurrentMonitor_downstream" (downstream_name);
CREATE INDEX "ix_WallCurrentMonitor_downstream_WallCurrentMonitor_name" ON "WallCurrentMonitor_downstream" ("WallCurrentMonitor_name");

CREATE TABLE "FaradayCupMonitor_alias" (
	"FaradayCupMonitor_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("FaradayCupMonitor_name", alias),
	FOREIGN KEY("FaradayCupMonitor_name") REFERENCES "FaradayCupMonitor" (name)
);
CREATE INDEX "ix_FaradayCupMonitor_alias_FaradayCupMonitor_name" ON "FaradayCupMonitor_alias" ("FaradayCupMonitor_name");
CREATE INDEX "ix_FaradayCupMonitor_alias_alias" ON "FaradayCupMonitor_alias" (alias);

CREATE TABLE "FaradayCupMonitor_inputs" (
	"FaradayCupMonitor_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("FaradayCupMonitor_name", inputs),
	FOREIGN KEY("FaradayCupMonitor_name") REFERENCES "FaradayCupMonitor" (name)
);
CREATE INDEX "ix_FaradayCupMonitor_inputs_inputs" ON "FaradayCupMonitor_inputs" (inputs);
CREATE INDEX "ix_FaradayCupMonitor_inputs_FaradayCupMonitor_name" ON "FaradayCupMonitor_inputs" ("FaradayCupMonitor_name");

CREATE TABLE "FaradayCupMonitor_outputs" (
	"FaradayCupMonitor_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("FaradayCupMonitor_name", outputs),
	FOREIGN KEY("FaradayCupMonitor_name") REFERENCES "FaradayCupMonitor" (name)
);
CREATE INDEX "ix_FaradayCupMonitor_outputs_outputs" ON "FaradayCupMonitor_outputs" (outputs);
CREATE INDEX "ix_FaradayCupMonitor_outputs_FaradayCupMonitor_name" ON "FaradayCupMonitor_outputs" ("FaradayCupMonitor_name");

CREATE TABLE "FaradayCupMonitor_upstream" (
	"FaradayCupMonitor_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("FaradayCupMonitor_name", upstream_name),
	FOREIGN KEY("FaradayCupMonitor_name") REFERENCES "FaradayCupMonitor" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_FaradayCupMonitor_upstream_FaradayCupMonitor_name" ON "FaradayCupMonitor_upstream" ("FaradayCupMonitor_name");
CREATE INDEX "ix_FaradayCupMonitor_upstream_upstream_name" ON "FaradayCupMonitor_upstream" (upstream_name);

CREATE TABLE "FaradayCupMonitor_downstream" (
	"FaradayCupMonitor_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("FaradayCupMonitor_name", downstream_name),
	FOREIGN KEY("FaradayCupMonitor_name") REFERENCES "FaradayCupMonitor" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_FaradayCupMonitor_downstream_downstream_name" ON "FaradayCupMonitor_downstream" (downstream_name);
CREATE INDEX "ix_FaradayCupMonitor_downstream_FaradayCupMonitor_name" ON "FaradayCupMonitor_downstream" ("FaradayCupMonitor_name");

CREATE TABLE "IntegratedCurrentTransformer_alias" (
	"IntegratedCurrentTransformer_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("IntegratedCurrentTransformer_name", alias),
	FOREIGN KEY("IntegratedCurrentTransformer_name") REFERENCES "IntegratedCurrentTransformer" (name)
);
CREATE INDEX "ix_IntegratedCurrentTransformer_alias_alias" ON "IntegratedCurrentTransformer_alias" (alias);
CREATE INDEX "ix_IntegratedCurrentTransformer_alias_IntegratedCurrentTransformer_name" ON "IntegratedCurrentTransformer_alias" ("IntegratedCurrentTransformer_name");

CREATE TABLE "IntegratedCurrentTransformer_inputs" (
	"IntegratedCurrentTransformer_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("IntegratedCurrentTransformer_name", inputs),
	FOREIGN KEY("IntegratedCurrentTransformer_name") REFERENCES "IntegratedCurrentTransformer" (name)
);
CREATE INDEX "ix_IntegratedCurrentTransformer_inputs_inputs" ON "IntegratedCurrentTransformer_inputs" (inputs);
CREATE INDEX "ix_IntegratedCurrentTransformer_inputs_IntegratedCurrentTransformer_name" ON "IntegratedCurrentTransformer_inputs" ("IntegratedCurrentTransformer_name");

CREATE TABLE "IntegratedCurrentTransformer_outputs" (
	"IntegratedCurrentTransformer_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("IntegratedCurrentTransformer_name", outputs),
	FOREIGN KEY("IntegratedCurrentTransformer_name") REFERENCES "IntegratedCurrentTransformer" (name)
);
CREATE INDEX "ix_IntegratedCurrentTransformer_outputs_outputs" ON "IntegratedCurrentTransformer_outputs" (outputs);
CREATE INDEX "ix_IntegratedCurrentTransformer_outputs_IntegratedCurrentTransformer_name" ON "IntegratedCurrentTransformer_outputs" ("IntegratedCurrentTransformer_name");

CREATE TABLE "IntegratedCurrentTransformer_upstream" (
	"IntegratedCurrentTransformer_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("IntegratedCurrentTransformer_name", upstream_name),
	FOREIGN KEY("IntegratedCurrentTransformer_name") REFERENCES "IntegratedCurrentTransformer" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_IntegratedCurrentTransformer_upstream_IntegratedCurrentTransformer_name" ON "IntegratedCurrentTransformer_upstream" ("IntegratedCurrentTransformer_name");
CREATE INDEX "ix_IntegratedCurrentTransformer_upstream_upstream_name" ON "IntegratedCurrentTransformer_upstream" (upstream_name);

CREATE TABLE "IntegratedCurrentTransformer_downstream" (
	"IntegratedCurrentTransformer_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("IntegratedCurrentTransformer_name", downstream_name),
	FOREIGN KEY("IntegratedCurrentTransformer_name") REFERENCES "IntegratedCurrentTransformer" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_IntegratedCurrentTransformer_downstream_downstream_name" ON "IntegratedCurrentTransformer_downstream" (downstream_name);
CREATE INDEX "ix_IntegratedCurrentTransformer_downstream_IntegratedCurrentTransformer_name" ON "IntegratedCurrentTransformer_downstream" ("IntegratedCurrentTransformer_name");

CREATE TABLE "PhotonMonitor_alias" (
	"PhotonMonitor_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("PhotonMonitor_name", alias),
	FOREIGN KEY("PhotonMonitor_name") REFERENCES "PhotonMonitor" (name)
);
CREATE INDEX "ix_PhotonMonitor_alias_PhotonMonitor_name" ON "PhotonMonitor_alias" ("PhotonMonitor_name");
CREATE INDEX "ix_PhotonMonitor_alias_alias" ON "PhotonMonitor_alias" (alias);

CREATE TABLE "PhotonMonitor_inputs" (
	"PhotonMonitor_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("PhotonMonitor_name", inputs),
	FOREIGN KEY("PhotonMonitor_name") REFERENCES "PhotonMonitor" (name)
);
CREATE INDEX "ix_PhotonMonitor_inputs_inputs" ON "PhotonMonitor_inputs" (inputs);
CREATE INDEX "ix_PhotonMonitor_inputs_PhotonMonitor_name" ON "PhotonMonitor_inputs" ("PhotonMonitor_name");

CREATE TABLE "PhotonMonitor_outputs" (
	"PhotonMonitor_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("PhotonMonitor_name", outputs),
	FOREIGN KEY("PhotonMonitor_name") REFERENCES "PhotonMonitor" (name)
);
CREATE INDEX "ix_PhotonMonitor_outputs_outputs" ON "PhotonMonitor_outputs" (outputs);
CREATE INDEX "ix_PhotonMonitor_outputs_PhotonMonitor_name" ON "PhotonMonitor_outputs" ("PhotonMonitor_name");

CREATE TABLE "PhotonMonitor_upstream" (
	"PhotonMonitor_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("PhotonMonitor_name", upstream_name),
	FOREIGN KEY("PhotonMonitor_name") REFERENCES "PhotonMonitor" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_PhotonMonitor_upstream_upstream_name" ON "PhotonMonitor_upstream" (upstream_name);
CREATE INDEX "ix_PhotonMonitor_upstream_PhotonMonitor_name" ON "PhotonMonitor_upstream" ("PhotonMonitor_name");

CREATE TABLE "PhotonMonitor_downstream" (
	"PhotonMonitor_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("PhotonMonitor_name", downstream_name),
	FOREIGN KEY("PhotonMonitor_name") REFERENCES "PhotonMonitor" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_PhotonMonitor_downstream_downstream_name" ON "PhotonMonitor_downstream" (downstream_name);
CREATE INDEX "ix_PhotonMonitor_downstream_PhotonMonitor_name" ON "PhotonMonitor_downstream" ("PhotonMonitor_name");

CREATE TABLE "Plasma_alias" (
	"Plasma_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Plasma_name", alias),
	FOREIGN KEY("Plasma_name") REFERENCES "Plasma" (name)
);
CREATE INDEX "ix_Plasma_alias_alias" ON "Plasma_alias" (alias);
CREATE INDEX "ix_Plasma_alias_Plasma_name" ON "Plasma_alias" ("Plasma_name");

CREATE TABLE "Plasma_inputs" (
	"Plasma_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Plasma_name", inputs),
	FOREIGN KEY("Plasma_name") REFERENCES "Plasma" (name)
);
CREATE INDEX "ix_Plasma_inputs_Plasma_name" ON "Plasma_inputs" ("Plasma_name");
CREATE INDEX "ix_Plasma_inputs_inputs" ON "Plasma_inputs" (inputs);

CREATE TABLE "Plasma_outputs" (
	"Plasma_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Plasma_name", outputs),
	FOREIGN KEY("Plasma_name") REFERENCES "Plasma" (name)
);
CREATE INDEX "ix_Plasma_outputs_outputs" ON "Plasma_outputs" (outputs);
CREATE INDEX "ix_Plasma_outputs_Plasma_name" ON "Plasma_outputs" ("Plasma_name");

CREATE TABLE "Plasma_upstream" (
	"Plasma_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Plasma_name", upstream_name),
	FOREIGN KEY("Plasma_name") REFERENCES "Plasma" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Plasma_upstream_upstream_name" ON "Plasma_upstream" (upstream_name);
CREATE INDEX "ix_Plasma_upstream_Plasma_name" ON "Plasma_upstream" ("Plasma_name");

CREATE TABLE "Plasma_downstream" (
	"Plasma_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Plasma_name", downstream_name),
	FOREIGN KEY("Plasma_name") REFERENCES "Plasma" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Plasma_downstream_downstream_name" ON "Plasma_downstream" (downstream_name);
CREATE INDEX "ix_Plasma_downstream_Plasma_name" ON "Plasma_downstream" ("Plasma_name");

CREATE TABLE "PlasmaLens_alias" (
	"PlasmaLens_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("PlasmaLens_name", alias),
	FOREIGN KEY("PlasmaLens_name") REFERENCES "PlasmaLens" (name)
);
CREATE INDEX "ix_PlasmaLens_alias_alias" ON "PlasmaLens_alias" (alias);
CREATE INDEX "ix_PlasmaLens_alias_PlasmaLens_name" ON "PlasmaLens_alias" ("PlasmaLens_name");

CREATE TABLE "PlasmaLens_inputs" (
	"PlasmaLens_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("PlasmaLens_name", inputs),
	FOREIGN KEY("PlasmaLens_name") REFERENCES "PlasmaLens" (name)
);
CREATE INDEX "ix_PlasmaLens_inputs_PlasmaLens_name" ON "PlasmaLens_inputs" ("PlasmaLens_name");
CREATE INDEX "ix_PlasmaLens_inputs_inputs" ON "PlasmaLens_inputs" (inputs);

CREATE TABLE "PlasmaLens_outputs" (
	"PlasmaLens_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("PlasmaLens_name", outputs),
	FOREIGN KEY("PlasmaLens_name") REFERENCES "PlasmaLens" (name)
);
CREATE INDEX "ix_PlasmaLens_outputs_PlasmaLens_name" ON "PlasmaLens_outputs" ("PlasmaLens_name");
CREATE INDEX "ix_PlasmaLens_outputs_outputs" ON "PlasmaLens_outputs" (outputs);

CREATE TABLE "PlasmaLens_upstream" (
	"PlasmaLens_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("PlasmaLens_name", upstream_name),
	FOREIGN KEY("PlasmaLens_name") REFERENCES "PlasmaLens" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_PlasmaLens_upstream_upstream_name" ON "PlasmaLens_upstream" (upstream_name);
CREATE INDEX "ix_PlasmaLens_upstream_PlasmaLens_name" ON "PlasmaLens_upstream" ("PlasmaLens_name");

CREATE TABLE "PlasmaLens_downstream" (
	"PlasmaLens_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("PlasmaLens_name", downstream_name),
	FOREIGN KEY("PlasmaLens_name") REFERENCES "PlasmaLens" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_PlasmaLens_downstream_downstream_name" ON "PlasmaLens_downstream" (downstream_name);
CREATE INDEX "ix_PlasmaLens_downstream_PlasmaLens_name" ON "PlasmaLens_downstream" ("PlasmaLens_name");

CREATE TABLE "Dipole_alias" (
	"Dipole_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Dipole_name", alias),
	FOREIGN KEY("Dipole_name") REFERENCES "Dipole" (name)
);
CREATE INDEX "ix_Dipole_alias_Dipole_name" ON "Dipole_alias" ("Dipole_name");
CREATE INDEX "ix_Dipole_alias_alias" ON "Dipole_alias" (alias);

CREATE TABLE "Dipole_inputs" (
	"Dipole_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Dipole_name", inputs),
	FOREIGN KEY("Dipole_name") REFERENCES "Dipole" (name)
);
CREATE INDEX "ix_Dipole_inputs_inputs" ON "Dipole_inputs" (inputs);
CREATE INDEX "ix_Dipole_inputs_Dipole_name" ON "Dipole_inputs" ("Dipole_name");

CREATE TABLE "Dipole_outputs" (
	"Dipole_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Dipole_name", outputs),
	FOREIGN KEY("Dipole_name") REFERENCES "Dipole" (name)
);
CREATE INDEX "ix_Dipole_outputs_Dipole_name" ON "Dipole_outputs" ("Dipole_name");
CREATE INDEX "ix_Dipole_outputs_outputs" ON "Dipole_outputs" (outputs);

CREATE TABLE "Dipole_upstream" (
	"Dipole_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Dipole_name", upstream_name),
	FOREIGN KEY("Dipole_name") REFERENCES "Dipole" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Dipole_upstream_Dipole_name" ON "Dipole_upstream" ("Dipole_name");
CREATE INDEX "ix_Dipole_upstream_upstream_name" ON "Dipole_upstream" (upstream_name);

CREATE TABLE "Dipole_downstream" (
	"Dipole_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Dipole_name", downstream_name),
	FOREIGN KEY("Dipole_name") REFERENCES "Dipole" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Dipole_downstream_Dipole_name" ON "Dipole_downstream" ("Dipole_name");
CREATE INDEX "ix_Dipole_downstream_downstream_name" ON "Dipole_downstream" (downstream_name);

CREATE TABLE "Quadrupole_alias" (
	"Quadrupole_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Quadrupole_name", alias),
	FOREIGN KEY("Quadrupole_name") REFERENCES "Quadrupole" (name)
);
CREATE INDEX "ix_Quadrupole_alias_Quadrupole_name" ON "Quadrupole_alias" ("Quadrupole_name");
CREATE INDEX "ix_Quadrupole_alias_alias" ON "Quadrupole_alias" (alias);

CREATE TABLE "Quadrupole_inputs" (
	"Quadrupole_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Quadrupole_name", inputs),
	FOREIGN KEY("Quadrupole_name") REFERENCES "Quadrupole" (name)
);
CREATE INDEX "ix_Quadrupole_inputs_inputs" ON "Quadrupole_inputs" (inputs);
CREATE INDEX "ix_Quadrupole_inputs_Quadrupole_name" ON "Quadrupole_inputs" ("Quadrupole_name");

CREATE TABLE "Quadrupole_outputs" (
	"Quadrupole_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Quadrupole_name", outputs),
	FOREIGN KEY("Quadrupole_name") REFERENCES "Quadrupole" (name)
);
CREATE INDEX "ix_Quadrupole_outputs_outputs" ON "Quadrupole_outputs" (outputs);
CREATE INDEX "ix_Quadrupole_outputs_Quadrupole_name" ON "Quadrupole_outputs" ("Quadrupole_name");

CREATE TABLE "Quadrupole_upstream" (
	"Quadrupole_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Quadrupole_name", upstream_name),
	FOREIGN KEY("Quadrupole_name") REFERENCES "Quadrupole" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Quadrupole_upstream_upstream_name" ON "Quadrupole_upstream" (upstream_name);
CREATE INDEX "ix_Quadrupole_upstream_Quadrupole_name" ON "Quadrupole_upstream" ("Quadrupole_name");

CREATE TABLE "Quadrupole_downstream" (
	"Quadrupole_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Quadrupole_name", downstream_name),
	FOREIGN KEY("Quadrupole_name") REFERENCES "Quadrupole" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Quadrupole_downstream_downstream_name" ON "Quadrupole_downstream" (downstream_name);
CREATE INDEX "ix_Quadrupole_downstream_Quadrupole_name" ON "Quadrupole_downstream" ("Quadrupole_name");

CREATE TABLE "Sextupole_alias" (
	"Sextupole_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Sextupole_name", alias),
	FOREIGN KEY("Sextupole_name") REFERENCES "Sextupole" (name)
);
CREATE INDEX "ix_Sextupole_alias_Sextupole_name" ON "Sextupole_alias" ("Sextupole_name");
CREATE INDEX "ix_Sextupole_alias_alias" ON "Sextupole_alias" (alias);

CREATE TABLE "Sextupole_inputs" (
	"Sextupole_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Sextupole_name", inputs),
	FOREIGN KEY("Sextupole_name") REFERENCES "Sextupole" (name)
);
CREATE INDEX "ix_Sextupole_inputs_inputs" ON "Sextupole_inputs" (inputs);
CREATE INDEX "ix_Sextupole_inputs_Sextupole_name" ON "Sextupole_inputs" ("Sextupole_name");

CREATE TABLE "Sextupole_outputs" (
	"Sextupole_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Sextupole_name", outputs),
	FOREIGN KEY("Sextupole_name") REFERENCES "Sextupole" (name)
);
CREATE INDEX "ix_Sextupole_outputs_outputs" ON "Sextupole_outputs" (outputs);
CREATE INDEX "ix_Sextupole_outputs_Sextupole_name" ON "Sextupole_outputs" ("Sextupole_name");

CREATE TABLE "Sextupole_upstream" (
	"Sextupole_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Sextupole_name", upstream_name),
	FOREIGN KEY("Sextupole_name") REFERENCES "Sextupole" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Sextupole_upstream_Sextupole_name" ON "Sextupole_upstream" ("Sextupole_name");
CREATE INDEX "ix_Sextupole_upstream_upstream_name" ON "Sextupole_upstream" (upstream_name);

CREATE TABLE "Sextupole_downstream" (
	"Sextupole_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Sextupole_name", downstream_name),
	FOREIGN KEY("Sextupole_name") REFERENCES "Sextupole" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Sextupole_downstream_Sextupole_name" ON "Sextupole_downstream" ("Sextupole_name");
CREATE INDEX "ix_Sextupole_downstream_downstream_name" ON "Sextupole_downstream" (downstream_name);

CREATE TABLE "Octupole_alias" (
	"Octupole_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Octupole_name", alias),
	FOREIGN KEY("Octupole_name") REFERENCES "Octupole" (name)
);
CREATE INDEX "ix_Octupole_alias_alias" ON "Octupole_alias" (alias);
CREATE INDEX "ix_Octupole_alias_Octupole_name" ON "Octupole_alias" ("Octupole_name");

CREATE TABLE "Octupole_inputs" (
	"Octupole_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Octupole_name", inputs),
	FOREIGN KEY("Octupole_name") REFERENCES "Octupole" (name)
);
CREATE INDEX "ix_Octupole_inputs_inputs" ON "Octupole_inputs" (inputs);
CREATE INDEX "ix_Octupole_inputs_Octupole_name" ON "Octupole_inputs" ("Octupole_name");

CREATE TABLE "Octupole_outputs" (
	"Octupole_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Octupole_name", outputs),
	FOREIGN KEY("Octupole_name") REFERENCES "Octupole" (name)
);
CREATE INDEX "ix_Octupole_outputs_Octupole_name" ON "Octupole_outputs" ("Octupole_name");
CREATE INDEX "ix_Octupole_outputs_outputs" ON "Octupole_outputs" (outputs);

CREATE TABLE "Octupole_upstream" (
	"Octupole_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Octupole_name", upstream_name),
	FOREIGN KEY("Octupole_name") REFERENCES "Octupole" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Octupole_upstream_Octupole_name" ON "Octupole_upstream" ("Octupole_name");
CREATE INDEX "ix_Octupole_upstream_upstream_name" ON "Octupole_upstream" (upstream_name);

CREATE TABLE "Octupole_downstream" (
	"Octupole_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Octupole_name", downstream_name),
	FOREIGN KEY("Octupole_name") REFERENCES "Octupole" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Octupole_downstream_downstream_name" ON "Octupole_downstream" (downstream_name);
CREATE INDEX "ix_Octupole_downstream_Octupole_name" ON "Octupole_downstream" ("Octupole_name");

CREATE TABLE "Decapole_alias" (
	"Decapole_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Decapole_name", alias),
	FOREIGN KEY("Decapole_name") REFERENCES "Decapole" (name)
);
CREATE INDEX "ix_Decapole_alias_Decapole_name" ON "Decapole_alias" ("Decapole_name");
CREATE INDEX "ix_Decapole_alias_alias" ON "Decapole_alias" (alias);

CREATE TABLE "Decapole_inputs" (
	"Decapole_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Decapole_name", inputs),
	FOREIGN KEY("Decapole_name") REFERENCES "Decapole" (name)
);
CREATE INDEX "ix_Decapole_inputs_Decapole_name" ON "Decapole_inputs" ("Decapole_name");
CREATE INDEX "ix_Decapole_inputs_inputs" ON "Decapole_inputs" (inputs);

CREATE TABLE "Decapole_outputs" (
	"Decapole_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Decapole_name", outputs),
	FOREIGN KEY("Decapole_name") REFERENCES "Decapole" (name)
);
CREATE INDEX "ix_Decapole_outputs_outputs" ON "Decapole_outputs" (outputs);
CREATE INDEX "ix_Decapole_outputs_Decapole_name" ON "Decapole_outputs" ("Decapole_name");

CREATE TABLE "Decapole_upstream" (
	"Decapole_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Decapole_name", upstream_name),
	FOREIGN KEY("Decapole_name") REFERENCES "Decapole" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Decapole_upstream_Decapole_name" ON "Decapole_upstream" ("Decapole_name");
CREATE INDEX "ix_Decapole_upstream_upstream_name" ON "Decapole_upstream" (upstream_name);

CREATE TABLE "Decapole_downstream" (
	"Decapole_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Decapole_name", downstream_name),
	FOREIGN KEY("Decapole_name") REFERENCES "Decapole" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Decapole_downstream_downstream_name" ON "Decapole_downstream" (downstream_name);
CREATE INDEX "ix_Decapole_downstream_Decapole_name" ON "Decapole_downstream" ("Decapole_name");

CREATE TABLE "HorizontalCorrector_alias" (
	"HorizontalCorrector_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("HorizontalCorrector_name", alias),
	FOREIGN KEY("HorizontalCorrector_name") REFERENCES "HorizontalCorrector" (name)
);
CREATE INDEX "ix_HorizontalCorrector_alias_alias" ON "HorizontalCorrector_alias" (alias);
CREATE INDEX "ix_HorizontalCorrector_alias_HorizontalCorrector_name" ON "HorizontalCorrector_alias" ("HorizontalCorrector_name");

CREATE TABLE "HorizontalCorrector_inputs" (
	"HorizontalCorrector_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("HorizontalCorrector_name", inputs),
	FOREIGN KEY("HorizontalCorrector_name") REFERENCES "HorizontalCorrector" (name)
);
CREATE INDEX "ix_HorizontalCorrector_inputs_inputs" ON "HorizontalCorrector_inputs" (inputs);
CREATE INDEX "ix_HorizontalCorrector_inputs_HorizontalCorrector_name" ON "HorizontalCorrector_inputs" ("HorizontalCorrector_name");

CREATE TABLE "HorizontalCorrector_outputs" (
	"HorizontalCorrector_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("HorizontalCorrector_name", outputs),
	FOREIGN KEY("HorizontalCorrector_name") REFERENCES "HorizontalCorrector" (name)
);
CREATE INDEX "ix_HorizontalCorrector_outputs_HorizontalCorrector_name" ON "HorizontalCorrector_outputs" ("HorizontalCorrector_name");
CREATE INDEX "ix_HorizontalCorrector_outputs_outputs" ON "HorizontalCorrector_outputs" (outputs);

CREATE TABLE "HorizontalCorrector_upstream" (
	"HorizontalCorrector_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("HorizontalCorrector_name", upstream_name),
	FOREIGN KEY("HorizontalCorrector_name") REFERENCES "HorizontalCorrector" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_HorizontalCorrector_upstream_upstream_name" ON "HorizontalCorrector_upstream" (upstream_name);
CREATE INDEX "ix_HorizontalCorrector_upstream_HorizontalCorrector_name" ON "HorizontalCorrector_upstream" ("HorizontalCorrector_name");

CREATE TABLE "HorizontalCorrector_downstream" (
	"HorizontalCorrector_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("HorizontalCorrector_name", downstream_name),
	FOREIGN KEY("HorizontalCorrector_name") REFERENCES "HorizontalCorrector" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_HorizontalCorrector_downstream_HorizontalCorrector_name" ON "HorizontalCorrector_downstream" ("HorizontalCorrector_name");
CREATE INDEX "ix_HorizontalCorrector_downstream_downstream_name" ON "HorizontalCorrector_downstream" (downstream_name);

CREATE TABLE "VerticalCorrector_alias" (
	"VerticalCorrector_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("VerticalCorrector_name", alias),
	FOREIGN KEY("VerticalCorrector_name") REFERENCES "VerticalCorrector" (name)
);
CREATE INDEX "ix_VerticalCorrector_alias_alias" ON "VerticalCorrector_alias" (alias);
CREATE INDEX "ix_VerticalCorrector_alias_VerticalCorrector_name" ON "VerticalCorrector_alias" ("VerticalCorrector_name");

CREATE TABLE "VerticalCorrector_inputs" (
	"VerticalCorrector_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("VerticalCorrector_name", inputs),
	FOREIGN KEY("VerticalCorrector_name") REFERENCES "VerticalCorrector" (name)
);
CREATE INDEX "ix_VerticalCorrector_inputs_VerticalCorrector_name" ON "VerticalCorrector_inputs" ("VerticalCorrector_name");
CREATE INDEX "ix_VerticalCorrector_inputs_inputs" ON "VerticalCorrector_inputs" (inputs);

CREATE TABLE "VerticalCorrector_outputs" (
	"VerticalCorrector_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("VerticalCorrector_name", outputs),
	FOREIGN KEY("VerticalCorrector_name") REFERENCES "VerticalCorrector" (name)
);
CREATE INDEX "ix_VerticalCorrector_outputs_outputs" ON "VerticalCorrector_outputs" (outputs);
CREATE INDEX "ix_VerticalCorrector_outputs_VerticalCorrector_name" ON "VerticalCorrector_outputs" ("VerticalCorrector_name");

CREATE TABLE "VerticalCorrector_upstream" (
	"VerticalCorrector_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("VerticalCorrector_name", upstream_name),
	FOREIGN KEY("VerticalCorrector_name") REFERENCES "VerticalCorrector" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_VerticalCorrector_upstream_upstream_name" ON "VerticalCorrector_upstream" (upstream_name);
CREATE INDEX "ix_VerticalCorrector_upstream_VerticalCorrector_name" ON "VerticalCorrector_upstream" ("VerticalCorrector_name");

CREATE TABLE "VerticalCorrector_downstream" (
	"VerticalCorrector_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("VerticalCorrector_name", downstream_name),
	FOREIGN KEY("VerticalCorrector_name") REFERENCES "VerticalCorrector" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_VerticalCorrector_downstream_downstream_name" ON "VerticalCorrector_downstream" (downstream_name);
CREATE INDEX "ix_VerticalCorrector_downstream_VerticalCorrector_name" ON "VerticalCorrector_downstream" ("VerticalCorrector_name");

CREATE TABLE "Solenoid_alias" (
	"Solenoid_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Solenoid_name", alias),
	FOREIGN KEY("Solenoid_name") REFERENCES "Solenoid" (name)
);
CREATE INDEX "ix_Solenoid_alias_alias" ON "Solenoid_alias" (alias);
CREATE INDEX "ix_Solenoid_alias_Solenoid_name" ON "Solenoid_alias" ("Solenoid_name");

CREATE TABLE "Solenoid_inputs" (
	"Solenoid_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Solenoid_name", inputs),
	FOREIGN KEY("Solenoid_name") REFERENCES "Solenoid" (name)
);
CREATE INDEX "ix_Solenoid_inputs_inputs" ON "Solenoid_inputs" (inputs);
CREATE INDEX "ix_Solenoid_inputs_Solenoid_name" ON "Solenoid_inputs" ("Solenoid_name");

CREATE TABLE "Solenoid_outputs" (
	"Solenoid_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Solenoid_name", outputs),
	FOREIGN KEY("Solenoid_name") REFERENCES "Solenoid" (name)
);
CREATE INDEX "ix_Solenoid_outputs_Solenoid_name" ON "Solenoid_outputs" ("Solenoid_name");
CREATE INDEX "ix_Solenoid_outputs_outputs" ON "Solenoid_outputs" (outputs);

CREATE TABLE "Solenoid_upstream" (
	"Solenoid_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Solenoid_name", upstream_name),
	FOREIGN KEY("Solenoid_name") REFERENCES "Solenoid" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Solenoid_upstream_Solenoid_name" ON "Solenoid_upstream" ("Solenoid_name");
CREATE INDEX "ix_Solenoid_upstream_upstream_name" ON "Solenoid_upstream" (upstream_name);

CREATE TABLE "Solenoid_downstream" (
	"Solenoid_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Solenoid_name", downstream_name),
	FOREIGN KEY("Solenoid_name") REFERENCES "Solenoid" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Solenoid_downstream_Solenoid_name" ON "Solenoid_downstream" ("Solenoid_name");
CREATE INDEX "ix_Solenoid_downstream_downstream_name" ON "Solenoid_downstream" (downstream_name);

CREATE TABLE "CombinedSolenoidQuadrupole_alias" (
	"CombinedSolenoidQuadrupole_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("CombinedSolenoidQuadrupole_name", alias),
	FOREIGN KEY("CombinedSolenoidQuadrupole_name") REFERENCES "CombinedSolenoidQuadrupole" (name)
);
CREATE INDEX "ix_CombinedSolenoidQuadrupole_alias_CombinedSolenoidQuadrupole_name" ON "CombinedSolenoidQuadrupole_alias" ("CombinedSolenoidQuadrupole_name");
CREATE INDEX "ix_CombinedSolenoidQuadrupole_alias_alias" ON "CombinedSolenoidQuadrupole_alias" (alias);

CREATE TABLE "CombinedSolenoidQuadrupole_inputs" (
	"CombinedSolenoidQuadrupole_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("CombinedSolenoidQuadrupole_name", inputs),
	FOREIGN KEY("CombinedSolenoidQuadrupole_name") REFERENCES "CombinedSolenoidQuadrupole" (name)
);
CREATE INDEX "ix_CombinedSolenoidQuadrupole_inputs_inputs" ON "CombinedSolenoidQuadrupole_inputs" (inputs);
CREATE INDEX "ix_CombinedSolenoidQuadrupole_inputs_CombinedSolenoidQuadrupole_name" ON "CombinedSolenoidQuadrupole_inputs" ("CombinedSolenoidQuadrupole_name");

CREATE TABLE "CombinedSolenoidQuadrupole_outputs" (
	"CombinedSolenoidQuadrupole_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("CombinedSolenoidQuadrupole_name", outputs),
	FOREIGN KEY("CombinedSolenoidQuadrupole_name") REFERENCES "CombinedSolenoidQuadrupole" (name)
);
CREATE INDEX "ix_CombinedSolenoidQuadrupole_outputs_CombinedSolenoidQuadrupole_name" ON "CombinedSolenoidQuadrupole_outputs" ("CombinedSolenoidQuadrupole_name");
CREATE INDEX "ix_CombinedSolenoidQuadrupole_outputs_outputs" ON "CombinedSolenoidQuadrupole_outputs" (outputs);

CREATE TABLE "CombinedSolenoidQuadrupole_upstream" (
	"CombinedSolenoidQuadrupole_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("CombinedSolenoidQuadrupole_name", upstream_name),
	FOREIGN KEY("CombinedSolenoidQuadrupole_name") REFERENCES "CombinedSolenoidQuadrupole" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_CombinedSolenoidQuadrupole_upstream_CombinedSolenoidQuadrupole_name" ON "CombinedSolenoidQuadrupole_upstream" ("CombinedSolenoidQuadrupole_name");
CREATE INDEX "ix_CombinedSolenoidQuadrupole_upstream_upstream_name" ON "CombinedSolenoidQuadrupole_upstream" (upstream_name);

CREATE TABLE "CombinedSolenoidQuadrupole_downstream" (
	"CombinedSolenoidQuadrupole_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("CombinedSolenoidQuadrupole_name", downstream_name),
	FOREIGN KEY("CombinedSolenoidQuadrupole_name") REFERENCES "CombinedSolenoidQuadrupole" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_CombinedSolenoidQuadrupole_downstream_downstream_name" ON "CombinedSolenoidQuadrupole_downstream" (downstream_name);
CREATE INDEX "ix_CombinedSolenoidQuadrupole_downstream_CombinedSolenoidQuadrupole_name" ON "CombinedSolenoidQuadrupole_downstream" ("CombinedSolenoidQuadrupole_name");

CREATE TABLE "Wiggler_alias" (
	"Wiggler_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("Wiggler_name", alias),
	FOREIGN KEY("Wiggler_name") REFERENCES "Wiggler" (name)
);
CREATE INDEX "ix_Wiggler_alias_Wiggler_name" ON "Wiggler_alias" ("Wiggler_name");
CREATE INDEX "ix_Wiggler_alias_alias" ON "Wiggler_alias" (alias);

CREATE TABLE "Wiggler_inputs" (
	"Wiggler_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("Wiggler_name", inputs),
	FOREIGN KEY("Wiggler_name") REFERENCES "Wiggler" (name)
);
CREATE INDEX "ix_Wiggler_inputs_inputs" ON "Wiggler_inputs" (inputs);
CREATE INDEX "ix_Wiggler_inputs_Wiggler_name" ON "Wiggler_inputs" ("Wiggler_name");

CREATE TABLE "Wiggler_outputs" (
	"Wiggler_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("Wiggler_name", outputs),
	FOREIGN KEY("Wiggler_name") REFERENCES "Wiggler" (name)
);
CREATE INDEX "ix_Wiggler_outputs_Wiggler_name" ON "Wiggler_outputs" ("Wiggler_name");
CREATE INDEX "ix_Wiggler_outputs_outputs" ON "Wiggler_outputs" (outputs);

CREATE TABLE "Wiggler_upstream" (
	"Wiggler_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("Wiggler_name", upstream_name),
	FOREIGN KEY("Wiggler_name") REFERENCES "Wiggler" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Wiggler_upstream_Wiggler_name" ON "Wiggler_upstream" ("Wiggler_name");
CREATE INDEX "ix_Wiggler_upstream_upstream_name" ON "Wiggler_upstream" (upstream_name);

CREATE TABLE "Wiggler_downstream" (
	"Wiggler_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("Wiggler_name", downstream_name),
	FOREIGN KEY("Wiggler_name") REFERENCES "Wiggler" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_Wiggler_downstream_downstream_name" ON "Wiggler_downstream" (downstream_name);
CREATE INDEX "ix_Wiggler_downstream_Wiggler_name" ON "Wiggler_downstream" ("Wiggler_name");

CREATE TABLE "NonLinearLens_alias" (
	"NonLinearLens_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("NonLinearLens_name", alias),
	FOREIGN KEY("NonLinearLens_name") REFERENCES "NonLinearLens" (name)
);
CREATE INDEX "ix_NonLinearLens_alias_NonLinearLens_name" ON "NonLinearLens_alias" ("NonLinearLens_name");
CREATE INDEX "ix_NonLinearLens_alias_alias" ON "NonLinearLens_alias" (alias);

CREATE TABLE "NonLinearLens_inputs" (
	"NonLinearLens_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("NonLinearLens_name", inputs),
	FOREIGN KEY("NonLinearLens_name") REFERENCES "NonLinearLens" (name)
);
CREATE INDEX "ix_NonLinearLens_inputs_inputs" ON "NonLinearLens_inputs" (inputs);
CREATE INDEX "ix_NonLinearLens_inputs_NonLinearLens_name" ON "NonLinearLens_inputs" ("NonLinearLens_name");

CREATE TABLE "NonLinearLens_outputs" (
	"NonLinearLens_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("NonLinearLens_name", outputs),
	FOREIGN KEY("NonLinearLens_name") REFERENCES "NonLinearLens" (name)
);
CREATE INDEX "ix_NonLinearLens_outputs_outputs" ON "NonLinearLens_outputs" (outputs);
CREATE INDEX "ix_NonLinearLens_outputs_NonLinearLens_name" ON "NonLinearLens_outputs" ("NonLinearLens_name");

CREATE TABLE "NonLinearLens_upstream" (
	"NonLinearLens_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("NonLinearLens_name", upstream_name),
	FOREIGN KEY("NonLinearLens_name") REFERENCES "NonLinearLens" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_NonLinearLens_upstream_NonLinearLens_name" ON "NonLinearLens_upstream" ("NonLinearLens_name");
CREATE INDEX "ix_NonLinearLens_upstream_upstream_name" ON "NonLinearLens_upstream" (upstream_name);

CREATE TABLE "NonLinearLens_downstream" (
	"NonLinearLens_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("NonLinearLens_name", downstream_name),
	FOREIGN KEY("NonLinearLens_name") REFERENCES "NonLinearLens" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_NonLinearLens_downstream_downstream_name" ON "NonLinearLens_downstream" (downstream_name);
CREATE INDEX "ix_NonLinearLens_downstream_NonLinearLens_name" ON "NonLinearLens_downstream" ("NonLinearLens_name");

CREATE TABLE "CombinedCorrector_alias" (
	"CombinedCorrector_name" TEXT,
	alias TEXT,
	PRIMARY KEY ("CombinedCorrector_name", alias),
	FOREIGN KEY("CombinedCorrector_name") REFERENCES "CombinedCorrector" (name)
);
CREATE INDEX "ix_CombinedCorrector_alias_CombinedCorrector_name" ON "CombinedCorrector_alias" ("CombinedCorrector_name");
CREATE INDEX "ix_CombinedCorrector_alias_alias" ON "CombinedCorrector_alias" (alias);

CREATE TABLE "CombinedCorrector_inputs" (
	"CombinedCorrector_name" TEXT,
	inputs VARCHAR(17),
	PRIMARY KEY ("CombinedCorrector_name", inputs),
	FOREIGN KEY("CombinedCorrector_name") REFERENCES "CombinedCorrector" (name)
);
CREATE INDEX "ix_CombinedCorrector_inputs_inputs" ON "CombinedCorrector_inputs" (inputs);
CREATE INDEX "ix_CombinedCorrector_inputs_CombinedCorrector_name" ON "CombinedCorrector_inputs" ("CombinedCorrector_name");

CREATE TABLE "CombinedCorrector_outputs" (
	"CombinedCorrector_name" TEXT,
	outputs VARCHAR(17),
	PRIMARY KEY ("CombinedCorrector_name", outputs),
	FOREIGN KEY("CombinedCorrector_name") REFERENCES "CombinedCorrector" (name)
);
CREATE INDEX "ix_CombinedCorrector_outputs_outputs" ON "CombinedCorrector_outputs" (outputs);
CREATE INDEX "ix_CombinedCorrector_outputs_CombinedCorrector_name" ON "CombinedCorrector_outputs" ("CombinedCorrector_name");

CREATE TABLE "CombinedCorrector_upstream" (
	"CombinedCorrector_name" TEXT,
	upstream_name TEXT,
	PRIMARY KEY ("CombinedCorrector_name", upstream_name),
	FOREIGN KEY("CombinedCorrector_name") REFERENCES "CombinedCorrector" (name),
	FOREIGN KEY(upstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_CombinedCorrector_upstream_CombinedCorrector_name" ON "CombinedCorrector_upstream" ("CombinedCorrector_name");
CREATE INDEX "ix_CombinedCorrector_upstream_upstream_name" ON "CombinedCorrector_upstream" (upstream_name);

CREATE TABLE "CombinedCorrector_downstream" (
	"CombinedCorrector_name" TEXT,
	downstream_name TEXT,
	PRIMARY KEY ("CombinedCorrector_name", downstream_name),
	FOREIGN KEY("CombinedCorrector_name") REFERENCES "CombinedCorrector" (name),
	FOREIGN KEY(downstream_name) REFERENCES "AcceleratorElement" (name)
);
CREATE INDEX "ix_CombinedCorrector_downstream_downstream_name" ON "CombinedCorrector_downstream" (downstream_name);
CREATE INDEX "ix_CombinedCorrector_downstream_CombinedCorrector_name" ON "CombinedCorrector_downstream" ("CombinedCorrector_name");

