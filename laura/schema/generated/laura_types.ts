export type ControlVariableName = string;
export type TwissMatchName = string;
export type MatrixTransformName = string;
export type ElectrostaticSeparatorName = string;
export type ACDipoleName = string;
export type HorizontalACDipoleName = string;
export type VerticalACDipoleName = string;
export type WireName = string;
export type BeamBeamName = string;
export type RFMultipoleName = string;
export type StageName = string;
export type VacuumGaugeName = string;
export type LaserName = string;
export type ShutterName = string;
export type ValveName = string;
export type MarkerName = string;
export type ApertureName = string;
export type CollimatorName = string;
export type TargetName = string;
export type CrystalName = string;
export type DriftName = string;
export type LightingName = string;
export type PowerSupplyName = string;
export type SectionLatticeName = string;
export type MachineLayoutName = string;
export type MagnetName = string;
export type RFCavityName = string;
export type RFDeflectingCavityName = string;
export type CrabCavityName = string;
export type WakefieldName = string;
export type LowLevelRFName = string;
export type RFModulatorName = string;
export type RFProtectionName = string;
export type RFHeartbeatName = string;
export type PIDName = string;
export type DiagnosticName = string;
export type BeamPositionMonitorName = string;
export type BeamArrivalMonitorName = string;
export type BunchLengthMonitorName = string;
export type CameraName = string;
export type ScreenName = string;
export type WireScannerName = string;
export type ChargeDiagnosticName = string;
export type WallCurrentMonitorName = string;
export type FaradayCupMonitorName = string;
export type IntegratedCurrentTransformerName = string;
export type PhotonMonitorName = string;
export type PlasmaName = string;
export type PlasmaLensName = string;
export type LaserEnergyMeterName = string;
export type LaserHalfWavePlateName = string;
export type LaserMirrorName = string;
export type LaserAttenuatorName = string;
export type DipoleName = string;
export type QuadrupoleName = string;
export type SextupoleName = string;
export type OctupoleName = string;
export type DecapoleName = string;
export type HorizontalCorrectorName = string;
export type VerticalCorrectorName = string;
export type CombinedCorrectorName = string;
export type SolenoidName = string;
export type CombinedSolenoidQuadrupoleName = string;
export type WigglerName = string;
export type NonLinearLensName = string;
export type AcceleratorElementName = string;
export type StandardElementName = string;
export type ElementName = string;
export type PhysicalAcceleratorElementName = string;
/**
* Input types for accelerator elements.
*/
export enum IOTypeEnum {
    
    /** Electrical current. */
    current = "current",
    /** Electrical voltage. */
    voltage = "voltage",
    /** Phase in radians. */
    phase = "phase",
    /** Control setpoint. */
    setpoint = "setpoint",
    /** On/Off state. */
    on_off_state = "on_off_state",
    /** Open/Closed state. */
    open_closed_state = "open_closed_state",
    /** Physical position. */
    position = "position",
    /** Physical rotation. */
    rotation = "rotation",
    /** Electrical power. */
    power = "power",
    /** Gas pressure. */
    pressure = "pressure",
    /** Electrical charge. */
    charge = "charge",
    /** Absolute timing. */
    absolute_time = "absolute_time",
    /** Relative timing. */
    relative_time = "relative_time",
    /** Shot number. */
    shot_number = "shot_number",
    /** Single value. */
    value = "value",
    /** Multivalued waveform. */
    waveform = "waveform",
    /** Magnetic field. */
    magnetic_field = "magnetic_field",
};
/**
* Kind of quantity a control variable carries.
*/
export enum ControlTypeEnum {
    
    /** Single numeric value. */
    scalar = "scalar",
    /** Two-state value. */
    binary = "binary",
    /** Enumerated state, mapped through ``states``. */
    state = "state",
    /** Textual value. */
    string = "string",
    /** Array-valued trace. */
    waveform = "waveform",
    /** Value with associated statistics (the default). */
    statistical = "statistical",
};
/**
* Numeric storage type of a control variable's value, or of an individual element of a waveform's array.
*/
export enum NumericDtypeEnum {
    
    /** Signed 8-bit integer. */
    int8 = "int8",
    /** Signed 16-bit integer. */
    int16 = "int16",
    /** Signed 32-bit integer. */
    int32 = "int32",
    /** Signed 64-bit integer. */
    int64 = "int64",
    /** Unsigned 8-bit integer. */
    uint8 = "uint8",
    /** Unsigned 16-bit integer. */
    uint16 = "uint16",
    /** Unsigned 32-bit integer. */
    uint32 = "uint32",
    /** Unsigned 64-bit integer. */
    uint64 = "uint64",
    /** Single-precision float. */
    float32 = "float32",
    /** Double-precision float. */
    float64 = "float64",
};
/**
* Cross-sectional shape of a beam-pipe aperture. `scraper` is a jaw geometry rather than a pipe shape -- the extents are rectangular, but the jaws are positioned independently, so it maps to ASTRA's Scr_X/Scr_Y (not Col_X/Col_Y) and BDSIM's jcol (not rcol). It therefore has no gmad `apertureType`.
*/
export enum ApertureShapeEnum {
    
    circular = "circular",
    rectangular = "rectangular",
    elliptical = "elliptical",
    planar = "planar",
    /** Scraper jaws rather than a fixed pipe cross-section. */
    scraper = "scraper",
};
/**
* Where along the element an aperture is checked. Following PALS ``ApertureP.location``.
*/
export enum ApertureLocationEnum {
    
    entrance_end = "entrance_end",
    center = "center",
    exit_end = "exit_end",
    both_ends = "both_ends",
    everywhere = "everywhere",
    /** Defined but never checked -- distinct from ``active: false``, which switches off an aperture that is otherwise placed. */
    nowhere = "nowhere",
};
/**
* Whether the reference orbit closes on itself. Mirrors Bmad's ``parameter[geometry]``.
*/
export enum LatticeGeometryEnum {
    
    /** Single-pass beamline such as a linac or transfer line. Twiss parameters propagate from a specified starting condition. */
    open = "open",
    /** Recirculating machine such as a storage ring, for which closed orbits and periodic Twiss parameters are computed. */
    closed = "closed",
};
/**
* Cross-sectional shape of a beam-pipe aperture.
*/
export enum BeampipeShapeEnum {
    
    circular = "circular",
    rectangular = "rectangular",
    elliptical = "elliptical",
};
/**
* How a sampled waveform behaves between the points it was sampled at.
*/
export enum WaveformInterpolationEnum {
    
    /** Straight line between neighbouring knots. What every tracking code does by default. */
    linear = "linear",
    /** Each knot's value holds until the next one, so the waveform is a staircase. */
    hold = "hold",
    /** Cubic spline through the knots, for a measured trace sampled too coarsely for straight lines. */
    spline = "spline",
};
/**
* Bending plane enum.
*/
export enum BendingPlaneEnum {
    
    /** Horizontal bending plane. */
    Horizontal = "Horizontal",
    /** Vertical bending plane. */
    Vertical = "Vertical",
    /** Combined Horizontal and Vertical bending plane. */
    Combined = "Combined",
};
/**
* High-level category organising elements by function within the accelerator.  Corresponds to the YAML ``hardware_class`` field.
*/
export enum HardwareClassEnum {
    
    /** Magnetic focusing or bending element. */
    Magnet = "Magnet",
    /** Beam-diagnostic instrument. */
    Diagnostic = "Diagnostic",
    /** Radio-frequency accelerating or deflecting structure. */
    RF = "RF",
    /** Vacuum instrumentation (gauges, valves). */
    Vacuum = "Vacuum",
    /** Laser optical element or complete laser system. */
    Laser = "Laser",
    /** Plasma-based accelerating stage. */
    Plasma = "Plasma",
    /** Control-system feedback element. */
    Feedback = "Feedback",
    /** Virtual survey marker with no physical aperture. */
    Marker = "Marker",
    /** Mechanical aperture or collimator. */
    Aperture = "Aperture",
    /** Motorised positioning stage. */
    Stage = "Stage",
    /** Experimental-hall lighting element. */
    Lighting = "Lighting",
    /** Beam or laser shutter. */
    Shutter = "Shutter",
    /** Passive wakefield structure. */
    Wakefield = "Wakefield",
    /** Virtual Twiss-parameter matching point. */
    TwissMatch = "TwissMatch",
    /** Drift element. */
    Drift = "Drift",
    /** Generic element. */
    Generic = "Generic",
    /** Beam monitor element. */
    Monitor = "Monitor",
    /** Simulation element. */
    Simulation = "Simulation",
    /** Electrostatic deflecting separator. */
    ElectrostaticSeparator = "ElectrostaticSeparator",
    /** AC dipole / tune exciter. */
    ACDipole = "ACDipole",
    /** Current-carrying wire for beam-beam compensation. */
    Wire = "Wire",
    /** Weak-strong beam-beam interaction. */
    BeamBeam = "BeamBeam",
    /** RF-driven multipole kick. */
    RFMultipole = "RFMultipole",
    /** Material placed in the beam to interact with it: a radiator, converter or foil. */
    Target = "Target",
};
/**
* Polarization state of a laser beam.
*/
export enum LaserPolarizationEnum {
    
    linear = "linear",
    circular = "circular",
    elliptical = "elliptical",
};
/**
* Transverse intensity profile model for a laser beam.
*/
export enum LaserProfileTypeEnum {
    
    gaussian = "gaussian",
    laguerre_gaussian = "laguerre-gaussian",
    /** Donut-like Laguerre-Gaussian mode, in which a single azimuthal mode is kept rather than the cosine combination of +m and -m. */
    laguerre_gaussian_donut = "laguerre-gaussian-donut",
    flattened_gaussian = "flattened-gaussian",
    file = "file",
};
/**
* What a laser attached to a plasma stage is for.
*/
export enum LaserRoleEnum {
    
    /** Drives the plasma wake (laser wakefield acceleration). */
    driver = "driver",
    /** Injects electrons into a wake driven by something else, e.g. by ionizing a dopant inside a beam-driven wake (plasma photocathode). It does not drive the wake, so codes neither boost to its frame nor follow it with the moving window. */
    injector = "injector",
};


/**
 * Cartesian position in the global accelerator coordinate system. All components are in metres.
 */
export interface Position {
    /** Horizontal component [m]. */
    x?: number,
    /** Vertical component [m]. */
    y?: number,
    /** Longitudinal (beam-direction) component [m]. */
    z?: number,
}


/**
 * Euler-angle rotation relative to the global coordinate system. All angles are in radians, bounded to [-pi, pi]. The composition is Rz(psi) . Rx(phi) . Ry(theta), as implemented by laura.utils.rotation_matrix.euler_angles_to_rotation_matrix; each angle below names the axis that factor turns about. psi and theta were described the other way round until 2026-09-01, which is how the Bmad importer came to read x_pitch (a rotation about y) into psi.
 */
export interface Rotation {
    /** Rotation about the horizontal (x) axis [rad]. */
    phi?: number,
    /** Rotation about the longitudinal (z) axis [rad]. */
    psi?: number,
    /** Rotation about the vertical (y) axis [rad]. */
    theta?: number,
}


/**
 * Alignment position and rotation errors for a physically-located element.
 */
export interface ElementPositionError {
    /** Positional misalignment error [m]. */
    position?: Position,
    /** Angular misalignment error [rad]. */
    rotation?: Rotation,
}


/**
 * Survey-measured position and rotation of an element. Structure is identical to ElementPositionError.
 */
export interface ElementSurvey {
    /** Surveyed position. */
    position?: Position,
    /** Surveyed rotation. */
    rotation?: Rotation,
}


/**
 * Positions an element relative to a named reference element's local frame. The ``offset`` field is expressed in the reference element's local frame at the chosen ``point`` (start / middle / end).  Use ``world_offset`` instead to supply an offset already in global world coordinates.
 */
export interface ReferencePlacement {
    /** Name of the reference element. */
    element: string,
    /** Which point on the reference element to use as the origin frame: 'start', 'middle', or 'end'. */
    point?: string,
    /** Offset expressed in the reference element's local frame at the chosen point. */
    offset?: Position,
    /** Offset already expressed in global world coordinates. */
    world_offset?: Position,
    /** Scalar offset [m] along the local beam direction (s-axis) from the reference point.  Equivalent to ``offset: [0, 0, s_offset]`` but expressed as a single number.  Mutually exclusive with ``offset`` and ``world_offset``. */
    s_offset?: number,
}


/**
 * Physical placement data: position, rotation, length, and associated survey / alignment-error information.
 */
export interface PhysicalElement {
    /** Longitudinal midpoint (centre) of the element. Also accepted as ``position`` or ``centre`` in YAML. */
    middle?: Position,
    /** Datum reference position. */
    datum?: Position,
    /** Local rotation in the global frame. */
    rotation?: Rotation,
    /** Accumulated global rotation including parent-frame contributions. */
    global_rotation?: Rotation,
    /** Alignment errors. */
    error?: ElementPositionError,
    /** Survey-measured position and rotation. */
    survey?: ElementSurvey,
    /** Effective length along the beam axis [m]. */
    length?: number,
    /** Bending angle in the horizontal plane [rad]. Derived from ``magnetic.angle`` when available. */
    physical_angle?: number,
    /** Place this element relative to another element's frame instead of using absolute world coordinates.  Mutually exclusive with ``middle``/``position``/``centre`` and ``s``. */
    reference_placement?: ReferencePlacement,
    /** Arc-length position [m] along the design trajectory (s=0 at the global origin along +Z).  Alternative to absolute world coordinates (``middle``/``position``/``centre``) and ``reference_placement``. Converted to {x,y,z} by LAURA during lattice assembly. */
    s?: number,
    /** Which point of the element the ``s`` value refers to: ``start``, ``middle``, or ``end``.  Defaults to ``middle``. */
    s_point?: string,
}


/**
 * A single process-variable entry mapping a logical name to a control-system PV identifier.
 */
export interface ControlVariable {
    /** Logical name: the variable's key under ``variables``, so not written inside the variable itself. */
    name: string,
    /** Protocol-specific PV name (e.g., EPICS PV address). */
    identifier?: string,
    /** Data type, held as a Python type and serialised by name (e.g., ``float``, ``int``, ``str``). */
    dtype?: string,
    /** How the variable is reached (e.g., ``CA``, ``PVA``); NARAD's ``access_protocol`` spells these out (``EPICS Channel Access``). */
    protocol?: string,
    /** Physical units string (e.g., ``A``, ``T/m``). */
    units?: string,
    /** Human-readable description. */
    description?: string,
    /** Whether the variable is read-only. */
    read_only?: boolean,
    /** Last-read value. Scalar for most control types; a list for ``waveform``. */
    value?: Any,
    /** Kind of quantity this variable carries. Written in YAML as ``type``. */
    type?: string,
    /** Dotted attribute path on the owning element that ``expression`` writes to (e.g., ``magnetic.k1l``). Not a set-point value. */
    target?: string,
    /** Expression graph computing the value written to ``target``, as nested mappings of the form ``{op: mul, args: [<symbol>, <symbol>]}``, where a symbol is a variable name or a dotted attribute path. Operators are ``add``, ``sub``, ``mul``, ``truediv`` and ``pow``. */
    expression?: string,
    /** Numeric type of the value, or of one element of the array for ``control_type: waveform``. Distinct from ``dtype``, which names the Python container. */
    element_dtype?: string,
    /** Maximum array dimensions of a waveform, in numpy order (``[rows, columns]`` for an image).  Each entry is a positive integer, a dotted attribute path on the owning element, or a ``*``-separated product of those. */
    shape?: Any[],
    /** Mapping of state name to underlying control-system value, for ``control_type: state``. */
    states?: string,
    /** Name of the readback variable this set-point drives. */
    readback?: string,
    /** Name of the set-point variable this readback follows. */
    setpoint?: string,
    /** What the variable is to its element (e.g., ``Setpoint``, ``Readback``, ``MaximumLimit``), in NARAD's ``SignalRoleEnum`` terms. */
    role?: string,
    /** The quantity the variable carries, independent of its PV name (e.g., ``MagnetCurrentSetpoint``), in NARAD's ``CanonicalSignalTypeEnum`` terms. */
    canonical_type?: string,
    /** The physical kind of quantity (e.g., ``ElectricCurrent``), in NARAD's ``QuantityKindEnum`` terms. */
    quantity_kind?: string,
    /** Signal generating this variable's value over time, as ``{function: <import path>, **kwargs}`` -- see ``laura.utils.signals``. Stored with ``function`` as a fully qualified import path so it resolves without LAURA. */
    update?: string,
    /** Response model describing how this variable's readback follows its set-point, as ``{model: <import path>, **kwargs}`` -- see ``laura.utils.dynamics``. Only meaningful alongside ``readback`` or ``setpoint``. */
    dynamics?: string,
}


/**
 * Collection of process-variable definitions for an element's control interface.
 */
export interface ControlsInformation {
    /** Named control variables keyed by logical name. */
    variables?: {[index: ControlVariableName]: ControlVariable },
}


/**
 * Shutter interlock configuration.
 */
export interface ShutterElement {
    /** Names of the interlocks guarding this shutter. */
    interlocks?: string[],
}


/**
 * Vacuum valve configuration (no additional fields).
 */
export interface ValveElement {
}


/**
 * Lighting element (no additional fields currently defined).
 */
export interface LightingElement {
}


/**
 * Virtual Twiss-parameter matching point -- a zero-length marker that defines the desired optical functions at a location in the lattice.
 */
export interface TwissMatch extends PhysicalAcceleratorElement {
}


/**
 * Transfer-map element with zero-, first-, and second-order coefficients.
 */
export interface MatrixTransform extends PhysicalAcceleratorElement {
}


/**
 * Static electrostatic transverse-deflection element.
 */
export interface ElectrostaticSeparator extends PhysicalAcceleratorElement {
}


/**
 * Base class for horizontal and vertical AC-dipole tune exciters.
 */
export interface ACDipole extends PhysicalAcceleratorElement {
}


/**
 * Horizontally deflecting AC-dipole tune exciter.
 */
export interface HorizontalACDipole extends ACDipole {
}


/**
 * Vertically deflecting AC-dipole tune exciter.
 */
export interface VerticalACDipole extends ACDipole {
}


/**
 * Current-carrying wire for long-range beam-beam compensation.
 */
export interface Wire extends PhysicalAcceleratorElement {
}


/**
 * Weak-strong beam-beam interaction element.
 */
export interface BeamBeam extends PhysicalAcceleratorElement {
}


/**
 * Thin RF-driven multipole kick.
 */
export interface RFMultipole extends PhysicalAcceleratorElement {
}


/**
 * Motorised positioning stage.
 */
export interface Stage extends PhysicalAcceleratorElement {
}


/**
 * Vacuum-pressure gauge.
 */
export interface VacuumGauge extends PhysicalAcceleratorElement {
}


/**
 * Laser system element (full laser setup including beam parameters).
 */
export interface Laser extends PhysicalAcceleratorElement {
    /** Laser-beam parameters. */
    laser?: LaserElement,
}


/**
 * Beam or laser shutter with interlock logic.
 */
export interface Shutter extends PhysicalAcceleratorElement {
    /** Shutter interlock configuration. */
    shutter?: ShutterElement,
}


/**
 * Transverse aperture geometry for drift-space checks and collimators.
 */
export interface ApertureElement {
    /** Number of aperture sub-elements (e.g., for multi-leaf collimators). */
    number_of_elements?: number,
    /** Horizontal half aperture, centre to edge [m]. */
    horizontal_size?: number,
    /** Vertical half aperture, centre to edge [m]. */
    vertical_size?: number,
    /** Horizontal position of the aperture centre on the element axis [m]. */
    horizontal_offset?: number,
    /** Vertical position of the aperture centre on the element axis [m]. */
    vertical_offset?: number,
    /** Cross-sectional aperture shape. */
    shape?: string,
    /** Where along the element the aperture is checked. */
    location?: string,
    /** Material of the aperture jaws or collimator body. */
    material?: string,
    /** Longitudinal thickness of the aperture material [m]. */
    thickness?: number,
    /** Whether the aperture is applied. False keeps the definition without checking against it. */
    active?: boolean,
    /** Whether the aperture follows the element's misalignment rather than staying on the design orbit. */
    shifts_with_body?: boolean,
    /** Radius for circular apertures [m]. */
    radius?: number,
    /** Upstream / inner extent [m]. */
    negative_extent?: number,
    /** Downstream / outer extent [m]. */
    positive_extent?: number,
}


/**
 * Vacuum gate valve.
 */
export interface Valve extends PhysicalAcceleratorElement {
    /** Valve configuration. */
    valve?: ValveElement,
}


/**
 * Virtual survey marker -- a zero-length reference point used for alignment.
 */
export interface Marker extends PhysicalAcceleratorElement {
}


/**
 * Mechanical aperture restriction in the beam pipe.
 */
export interface Aperture extends PhysicalAcceleratorElement {
    /** Aperture geometry parameters. */
    aperture?: ApertureElement,
}


/**
 * Movable collimator jaw (extends Aperture).
 */
export interface Collimator extends Aperture {
}


/**
 * A block of material in the beam, which the beam passes through and interacts with: a radiator, a converter, a foil. Its thickness along the beam is ``physical.length``. Modelled by BDSIM;  codes without material interactions treat it as a drift.
 */
export interface Target extends PhysicalAcceleratorElement {
    /** Transverse shape of the block. */
    target?: TargetElement,
}


/**
 * Transverse shape of a target block.
 */
export interface TargetElement {
    /** Full transverse size of the block [m]: the side of a square block, or the diameter of a round one. BDSIM's default if unset. */
    transverse_size?: number,
    /** A round block (a cylinder along the beam) rather than a square one. */
    circular?: boolean,
}


/**
 * A bent crystal in the beam, which channels particles along its planes (or, off alignment, reflects or scatters them). Its thickness along the beam is ``physical.length``, and it is centred on the beam axis.
 */
export interface Crystal extends PhysicalAcceleratorElement {
    /** Crystal geometry, orientation and lattice. */
    crystal?: CrystalElement,
}


/**
 * Geometry, orientation and lattice of a bent crystal. The lattice defaults are silicon's (diamond cubic).
 */
export interface CrystalElement {
    /** Geant4 channelling data for the crystal and its planes: the common prefix of its ``_pot``/``_efx``/``_efy``/``_atd``/``_eld`` files (e.g. ``data/Si220pl``): absolute, relative to the lattice, or with ``$master_lattice$``. */
    data_file?: string,
    /** Horizontal bending angle of the crystal's planes over its length [rad]; the angle a fully channelled particle is deflected by. */
    bending_angle?: number,
    /** Angle of the crystal planes at its entrance to the beam axis [rad]: 0 aligns them for channelling; beyond the critical angle, but within the bend, gives volume reflection; beyond the bend, amorphous scattering. */
    entrance_angle?: number,
    /** Full horizontal size of the crystal [m]. */
    horizontal_size?: number,
    /** Full vertical size of the crystal [m]. */
    vertical_size?: number,
    /** Unit-cell edges a, b, c [m]. Silicon's if unset. */
    lattice_constants?: number[],
    /** Unit-cell angles alpha, beta, gamma [rad]. Right angles if unset. */
    lattice_angles?: number[],
    /** Crystallographic space group number. Silicon's (227) if unset. */
    space_group?: number,
}


/**
 * Field-free drift space between elements.
 */
export interface Drift extends PhysicalAcceleratorElement {
}


/**
 * Experimental-hall lighting element.
 */
export interface Lighting extends StandardElement {
    /** Lighting configuration. */
    lights?: LightingElement,
}


/**
 * Generic power-supply unit providing control/setpoint-driven outputs (for example current/voltage) to other accelerator components.
 */
export interface PowerSupply extends StandardElement {
}


/**
 * How finely a code should resolve CSR and space charge over one section.
On the section: a bunch compressor is run with one binning and the linac around it with another.  The switches that turn the effects on stay per-element, as they can vary.
All fields is optional; absence means "use the code's defaults".
 */
export interface SpaceChargeSettings {
    /** Longitudinal bins the bunch is divided into to build the collective field. */
    number_of_bins?: number,
    /** Distance between collective-field recalculations. */
    step_size?: number,
    /** Full height of the vacuum chamber for CSR shielding. */
    chamber_height?: number,
    /** Number of image charges to sum when modelling wall shielding. */
    shield_images?: number,
    /** Width of a particle's deposition kernel, counted in bins. */
    bin_span?: number,
    /** Transverse beam size below which a slice is treated as having none. */
    sigma_cutoff?: number,
}


/**
 * An ordered list of element names defining a contiguous beamline section.
 */
export interface SectionLattice {
    /** Unique section name. */
    name: string,
    /** Name of the master lattice this section belongs to. */
    master_lattice?: string,
    /** Whether the reference orbit closes on itself. Per-section rather than per-machine because a forked branch may differ from its parent. */
    geometry?: string,
    /** Reference total energy of the design particle [eV]. */
    reference_energy?: number,
    /** Resolution of the collective-field calculation over this section. */
    space_charge?: SpaceChargeSettings,
    /** Ordered list of element names in this section. */
    elements?: string[],
    /** Cross-sectional beam pipe aperture shape. */
    beampipe_aperture_type?: string,
    /** Size of beam pipe [m]. A single value for a circular aperture, or two values (horizontal, vertical) for a rectangular or elliptical one. */
    beampipe_size?: number,
    /** Beam pipe material */
    beampipe_material?: string,
}


/**
 * One traversal of one section by one beam path.
 */
export interface LayoutPass {
    /** Name of the section traversed on this pass. */
    section: string,
    /** 1 if this pass traverses the section forwards, -1 if backwards. A property of the path, not of the section. */
    direction?: number,
    /** Multipass occurrence number, counting from 1. Absent for an ordinary single traversal and for repetition, where each occurrence is a separate device with its own section. */
    number?: number,
}


/**
 * An ordered list of section names defining a beamline layout (a contiguous sequence of sections).
 */
export interface MachineLayout {
    /** Unique layout name. */
    name: string,
    /** Name of the master lattice this layout belongs to. */
    master_lattice?: string,
    /** Design particle species for this layout, overriding the machine-wide value. Free text rather than an enum because the accepted set includes arbitrary ions (e.g. ``#12C+3``) alongside the fundamental particles. */
    particle?: string,
    /** Ordered list of section names. */
    sections?: string[],
    /** The beam order, one entry per section traversal. Distinct from sections, which is keyed by name and so cannot express a section entered twice. */
    passes?: LayoutPass[],
}


/**
 * Top-level container for a complete accelerator lattice: elements, sections, layouts, and named lattice configurations.
 */
export interface MachineModel {
    /** Machine-wide design particle species, overridable per layout. Free text rather than an enum because the accepted set includes arbitrary ions (e.g. ``#12C+3``) alongside the fundamental particles. */
    particle?: string,
    /** All elements in the machine, keyed by name. */
    elements?: {[index: AcceleratorElementName]: AcceleratorElement },
    /** All named beamline sections. */
    sections?: {[index: SectionLatticeName]: SectionLattice },
    /** All named beamline layouts. */
    layouts?: {[index: MachineLayoutName]: MachineLayout },
    /** Cross-sectional beam pipe aperture shape. */
    beampipe_aperture_type?: string,
    /** Size of beam pipe [m]. A single value for a circular aperture, or two values (horizontal, vertical) for a rectangular or elliptical one. */
    beampipe_size?: number,
    /** Beam pipe material */
    beampipe_material?: string,
}


/**
 * An unconstrained serializable matrix value. The handwritten matrix model validates dense arrays and named coefficient mappings into NumPy arrays.
 */
export interface MatrixValue {
}


/**
 * A pulse shape sampled at a sparse set of points, for a device whose strength is a program rather than a constant: an injection kicker, an extraction septum, a tune exciter driven from a measured trace. Only the knots are stored, and the value between them follows ``interpolation``.
 */
export interface SampledWaveform {
    /** Sample times, measured from the moment the device fires [s]. Must be non-decreasing and the same length as ``factor``. */
    time?: number[],
    /** Strength at each of the times in ``time``, as a fraction of the element's nominal strength; 1.0 is full strength. */
    factor?: number[],
    /** How the strength behaves between the sampled knots. */
    interpolation?: string,
}


/**
 * Base simulation attributes: field-map files, reference positions, and optional tracking controls for simulation codes.
 */
export interface SimulationElement {
    /** Number of integration kicks. */
    n_kicks?: number,
    /** Number of bins used in longitudinal space-charge calculations. */
    lsc_bins?: number,
    /** Whether coherent synchrotron radiation effects are enabled. */
    csr_enable?: boolean,
    /** Whether longitudinal space-charge effects are enabled. Off by default. */
    lsc_enable?: boolean,
    /** Phase-space tracking algorithm requested from the target code. */
    tracking_method?: string,
    /** Method used to calculate the element's 6x6 transfer matrix. */
    mat6_calc_method?: string,
    /** Spin-tracking algorithm requested from the target code. */
    spin_tracking_method?: string,
    /** Order of the target code's integration formula. */
    integration_order?: number,
    /** Number of integration steps through the element. */
    num_steps?: number,
    /** Longitudinal integration step size [m]. */
    deltaL?: number,
    /** Coherent-synchrotron-radiation tracking method. */
    csr_method?: string,
    /** Space-charge tracking method. */
    space_charge_method?: string,
    /** Longitudinal step size between CSR kicks [m]. */
    csrdz?: number,
    /** Smoothing control for field or wake interpolation. */
    smooth?: number,
    /** Horizontal simulation offset from the reference orbit [m]. */
    horizontal_offset?: number,
    /** Vertical simulation offset from the reference orbit [m]. */
    vertical_offset?: number,
    /** Path to the 3-D field-map file. */
    field_definition?: string,
    /** Path to the wakefield impedance file. */
    wakefield_definition?: string,
    /** Whether the wakefield named by wakefield_definition is applied. Set false to track the element without its wakefield while keeping the definition itself. */
    wakefield_enable?: boolean,
    /** Longitudinal origin of the field map [m]. */
    field_reference_position?: string,
    /** Multiplicative scale factor applied to the field map. */
    scale_field?: number,
}


/**
 * Simulation attributes specific to magnets: integrator settings, fringe-field model, and radiation flags.
 */
export interface MagnetSimulationElement extends SimulationElement {
    /** Field amplitude scaling for magnet tracking. */
    field_amplitude?: number,
    /** Number of longitudinal slices for thick-lens tracking. */
    n_slices?: number,
    /** Per-simulation override of the magnet's fringe-field integral. Absent means "use ``MagneticElement.edge_field_integral``". */
    edge_field_integral?: number,
    /** Entrance-edge effects: 0 off, 1 on (raised to 3 for second-order edges), 2 or 3 that ELEGANT method. */
    edge1_effects?: number,
    /** Exit-edge effects: 0 off, 1 on (raised to 3 for second-order edges), 2 or 3 that ELEGANT method. */
    edge2_effects?: number,
    /** Which fringe-field model to integrate:  none, soft_edge_only, hard_edge_only, full, sad_full, linear_edge or basic_bend. Absent means default for that code. */
    fringe_model?: string,
    /** Enable synchrotron-radiation energy loss. */
    sr_enable?: boolean,
    /** Enable incoherent synchrotron-radiation emittance growth. */
    isr_enable?: boolean,
    /** Number of longitudinal bins for the CSR mesh. */
    csr_bins?: number,
    /** Include higher-order (sextupole+) field components. */
    nonlinear?: boolean,
    /** Half-width of the current-profile smoothing kernel. */
    smoothing_half_width?: number,
    /** Order of a bend's hard-edge fringe map, 1 (linear) or 2 (adds the second-order terms). Unset / default is second order. */
    edge_order?: number,
    /** Number of points used to smooth the field map [ASTRA]. */
    smooth_points?: number,
}


/**
 * Simulation attributes for RF cavity elements.
 */
export interface RFCavitySimulationElement extends SimulationElement {
    /** Time column in the wake file. */
    t_column?: string,
    /** Longitudinal position column in the wake file. */
    z_column?: string,
    /** Horizontal wake column in the wake file. */
    wx_column?: string,
    /** Vertical wake column in the wake file. */
    wy_column?: string,
    /** Longitudinal wake column in the wake file. */
    wz_column?: string,
    /** Flag indicating whether the cavity changes reference momentum. */
    change_p0?: number,
    /** Apply entrance focusing. */
    end1_focus?: number,
    /** Apply exit focusing. */
    end2_focus?: number,
    /** Cavity body focusing model. */
    body_focus_model?: string,
    /** Number of current bins. */
    current_bins?: number,
    /** Flag indicating current-bin interpolation. */
    interpolate_current_bins?: number,
    /** Flag indicating current-bin smoothing. */
    smooth_current_bins?: number,
    /** Peak longitudinal electric field. */
    ez_peak?: number,
    /** Cavity field file name. */
    field_file_name?: string,
    /** Wake file name. */
    wakefile?: string,
    /** Longitudinal wake file name. */
    zwakefile?: string,
    /** Transverse wake file name. */
    trwakefile?: string,
    /** Cavity field amplitude. */
    field_amplitude: number,
}


/**
 * Simulation attributes for passive wakefield structures.
 */
export interface WakefieldSimulationElement extends SimulationElement {
    /** Time column in the wake file. */
    t_column?: string,
    /** Longitudinal position column in the wake file. */
    z_column?: string,
    /** Horizontal wake column in the wake file. */
    wx_column?: string,
    /** Vertical wake column in the wake file. */
    wy_column?: string,
    /** Longitudinal wake column in the wake file. */
    wz_column?: string,
    /** Allow beams longer than the wakefield. */
    allow_long_beam?: boolean,
    /** Use bunched beam mode. */
    bunched_beam?: boolean,
    /** Allow wakefield to change bunch momentum. */
    change_momentum?: boolean,
    /** Wake scaling factor. */
    factor?: number,
    /** Interpolate points in wake file. */
    interpolate?: boolean,
    /** Factor by which to scale wake kicks. */
    scale_kick?: number,
    /** x-component of the longitudinal direction vector. */
    scale_field_ex?: number,
    /** y-component of the longitudinal direction vector. */
    scale_field_ey?: number,
    /** z-component of the longitudinal direction vector. */
    scale_field_ez?: number,
    /** x-component of the horizontal direction vector. */
    scale_field_hx?: number,
    /** y-component of the horizontal direction vector. */
    scale_field_hy?: number,
    /** z-component of the horizontal direction vector. */
    scale_field_hz?: number,
    /** Interpolation between equidistant and equal-charge grids. */
    equal_grid?: number,
    /** Interpolation method for ASTRA. */
    interpolation_method?: number,
    /** Sub-binning parameter. */
    subbins?: number,
}


/**
 * Simulation attributes for field-free drift sections.
 */
export interface DriftSimulationElement extends SimulationElement {
    /** Flag to allow interpolation of computed LSC wake. */
    lsc_interpolate?: number,
    /** Use Stupakov formula. */
    use_stupakov?: number,
    /** High-frequency cutoff start for LSC. */
    lsc_high_frequency_cutoff_start?: number,
    /** High-frequency cutoff end for LSC. */
    lsc_high_frequency_cutoff_end?: number,
    /** Low-frequency cutoff start for LSC. */
    lsc_low_frequency_cutoff_start?: number,
    /** Low-frequency cutoff end for LSC. */
    lsc_low_frequency_cutoff_end?: number,
}


/**
 * Simulation attributes for beam-diagnostic elements.
 */
export interface DiagnosticSimulationElement extends SimulationElement {
    /** Output filename for diagnostic data. */
    output_filename?: string,
}


/**
 * Simulation attributes for plasma-accelerator stages.
 */
export interface PlasmaSimulationElement extends SimulationElement {
    /** Wakefield model identifier. */
    wakefield_model?: string,
    /** Pusher used to evolve bunch particles in time. */
    bunch_pusher?: string,
    /** Time-step control for bunch evolution (or 'auto'). */
    dt_bunch?: string,
    /** Number of distribution dumps during the plasma stage. */
    n_out?: number,
    /** Minimum longitudinal position of the simulation box [m]. */
    min_longitudinal_position?: number,
    /** Maximum longitudinal position of the simulation box [m]. */
    max_longitudinal_position?: number,
    /** Lower z bound of the plasma loaded at t = 0 in a PIC code such as FBPIC [m]; defaults to the box lower edge. Plasma injected later by the moving window is bounded only by the density profile. */
    plasma_min_longitudinal_position?: number,
    /** Upper z bound of the plasma loaded at t = 0 in a PIC code such as FBPIC [m]; defaults to the box upper edge. Plasma injected later by the moving window is bounded only by the density profile. */
    plasma_max_longitudinal_position?: number,
    /** Number of grid points in the longitudinal direction. */
    n_longitudinal?: number,
    /** Number of grid points in the radial direction. */
    n_radial?: number,
    /** Number of plasma particles per radial cell. */
    particles_per_radial_cell?: number,
    /** Number of plasma particles per longitudinal cell. */
    particles_per_longitudinal_cell?: number,
    /** Number of plasma particles per angular cell. */
    particles_per_angular_cell?: number,
    /** Radial extent of the simulation box [m]. */
    r_max?: number,
    /** Maximum radial extension of the plasma column. */
    r_max_plasma?: number,
    /** Minimum radial extension of the plasma column [m]. Non-zero gives a hollow channel, with no plasma inside this radius. Codes that assume a filled column ignore it. */
    r_min_plasma?: number,
    /** Radial extent of the ionizable species in a PIC code [m]; defaults to that of the plasma. Restricting it to where the driver or injection laser can ionize saves macroparticles. */
    r_max_ionizable?: number,
    /** Interval for plasma wakefield updates. */
    dz_fields?: number,
    /** Pusher used to evolve the plasma in time. */
    plasma_pusher?: string,
    /** Whether the driver is evolved by a laser-envelope solver as the stage is tracked, rather than held at its initial profile. Applies to codes that model the laser as an envelope; a full PIC code such as FBPIC always resolves the laser on the grid and ignores this. */
    laser_evolution?: boolean,
    /** Number of envelope-solver steps taken per wakefield step. Raise it where the envelope evolves faster than the wake it drives. */
    laser_envelope_substeps?: number,
    /** Number of longitudinal grid points for the laser-envelope solver, if it is to run on a finer grid than the wakefield. Defaults to the wakefield grid's n_longitudinal. */
    laser_envelope_n_longitudinal?: number,
    /** Number of radial grid points for the laser-envelope solver, if it is to run on a finer grid than the wakefield. Defaults to the wakefield grid's n_radial. */
    laser_envelope_n_radial?: number,
    /** Whether the envelope solver carries an explicit phase term, which allows a coarser longitudinal grid at the cost of a more expensive step. */
    laser_envelope_use_phase?: boolean,
    /** Whether the plasma ions move in the wake rather than forming a fixed background. Matters for dense or long-duration drivers, where the ions collapse onto the axis. Applies to Wake-T's quasi-static models. */
    ion_motion?: boolean,
    /** Mass of the plasma ions [kg], with ion_motion. Defaults to the proton mass (a hydrogen plasma). */
    ion_mass?: number,
    /** Electrons freed from each plasma ion, i.e. its ionization level, so that the ion density is density / free_electrons_per_ion. */
    free_electrons_per_ion?: number,
    /** Whether the wakefields acting on each bunch are computed on a finer grid that follows the bunch, rather than on the plasma grid. Resolves narrow witness bunches without refining the whole box. Applies to Wake-T's quasi-static models. */
    use_adaptive_grids?: boolean,
    /** Number of radial points in each adaptive grid, with use_adaptive_grids. */
    adaptive_grid_n_radial?: number,
    /** Radial extent of each adaptive grid [m], with use_adaptive_grids; if unset, it follows the bunch, covering its outermost particle. */
    adaptive_grid_r_max?: number,
    /** Upper limit on the radial extent of an adaptive grid that follows its bunch [m]; particles beyond it see the plasma-grid fields. */
    adaptive_grid_r_lim?: number,
}


/**
 * Simulation attributes for Twiss-matching points.
 */
export interface TwissMatchSimulationElement extends SimulationElement {
    /** Horizontal beta. */
    beta_x?: number,
    /** Vertical beta. */
    beta_y?: number,
    /** Horizontal alpha. */
    alpha_x?: number,
    /** Vertical alpha. */
    alpha_y?: number,
    /** Horizontal dispersion. */
    eta_x?: number,
    /** Vertical dispersion. */
    eta_y?: number,
    /** Horizontal dispersion derivative. */
    eta_xp?: number,
    /** Vertical dispersion derivative. */
    eta_yp?: number,
    /** Compute transform from tracked beam properties. */
    from_beam?: boolean,
}


/**
 * Zero- through third-order transfer-map coefficients for a matrix transform element (x, px, y, py, z, pz): z = -beta c dt, and pz = dp/p0.
 */
export interface MatrixTransformSimulationElement extends SimulationElement {
    /** Whether to apply the transfer map. */
    apply?: boolean,
    /** C-matrix (zeroth-order transfer vector). */
    c_matrix?: MatrixValue,
    /** R-matrix (first-order transfer matrix). */
    r_matrix?: MatrixValue,
    /** T-matrix (second-order transfer tensor). */
    t_matrix?: MatrixValue,
    /** U-matrix (third-order transfer tensor). */
    u_matrix?: MatrixValue,
    /** Sparse quaternion Taylor terms. Each term stores a quaternion component index, coefficient, and six orbital exponents. */
    spin_taylor?: MatrixValue,
}


/**
 * Simulation attributes for a static electrostatic separator.
 */
export interface ElectrostaticSeparatorSimulationElement extends SimulationElement {
    /** Horizontal deflecting electric field [V/m]. */
    horizontal_field?: number,
    /** Vertical deflecting electric field [V/m]. */
    vertical_field?: number,
    /** Rotation about the beam axis [rad]. */
    tilt?: number,
}


/**
 * Simulation attributes for an AC dipole / tune exciter.
 */
export interface ACDipoleSimulationElement extends SimulationElement {
    /** Peak kick voltage/amplitude of the exciter. */
    field_amplitude?: number,
    /** Drive frequency [Hz]. */
    frequency?: number,
    /** Phase lag [deg]. */
    phase?: number,
    /** Turn numbers [ramp1, ramp2, ramp3, ramp4] defining the drive ramp. */
    ramp?: number[],
    /** Sampled pulse shape, for a device whose strength is a program rather than a sinusoid -- an injection kicker or an extraction septum. */
    waveform?: SampledWaveform,
}


/**
 * Simulation attributes for a compensating wire.
 */
export interface WireSimulationElement extends SimulationElement {
    /** Current carried by the wire [A]. */
    current?: number,
    /** Effective interaction length [m]. */
    interaction_length?: number,
}


/**
 * Simulation attributes for a weak-strong beam-beam interaction.
 */
export interface BeamBeamSimulationElement extends SimulationElement {
    /** Opposing-beam particle charge in units of the elementary charge. */
    charge?: number,
    /** Number of particles in the opposing bunch. */
    n_particles?: number,
    /** Horizontal RMS size of the opposing bunch [m]. */
    horizontal_sigma?: number,
    /** Vertical RMS size of the opposing bunch [m]. */
    vertical_sigma?: number,
    /** Opposing-bunch length for the 3-D weak-strong model [m]. */
    width?: number,
}


/**
 * Simulation attributes for a thin RF multipole kick.
 */
export interface RFMultipoleSimulationElement extends SimulationElement {
    /** RF frequency [Hz]. */
    frequency?: number,
    /** Overall phase lag [deg]. */
    phase?: number,
    /** Longitudinal voltage [V]. */
    field_amplitude?: number,
    /** Integrated normal multipole strengths, dipole through decapole. */
    knl?: number[],
    /** Integrated skew multipole strengths, dipole through decapole. */
    ksl?: number[],
    /** Normal multipole phases [deg], dipole through decapole. */
    pnl?: number[],
    /** Skew multipole phases [deg], dipole through decapole. */
    psl?: number[],
}


/**
 * Base class for all magnetic focusing and bending elements. (Named ``MagnetBaseElement`` in the schema to avoid collision with the ``magnetic`` composition-model class; maps to ``Magnet`` in Python.)
 */
export interface Magnet extends PhysicalAcceleratorElement {
    /** Magnetic field parameters. */
    magnetic?: MagneticElement,
    /** Degaussing-cycle parameters. */
    degauss?: DegaussableElement,
}


/**
 * Individual multipole field component, characterised by order and integrated normal / skew strengths at a reference radius.
 */
export interface Multipole {
    /** Multipole order (0 = dipole, 1 = quadrupole, ?). */
    order?: number,
    /** Integrated normal (upright) multipole strength [T.m^{1-n}]. */
    normal?: number,
    /** Integrated skew (rotated) multipole strength [T.m^{1-n}]. */
    skew?: number,
    /** Reference radius for multipole normalisation [m]. */
    radius?: number,
}


/**
 * Complete set of integrated multipole strengths up to decapole order, as named slots for efficient element look-up.
 */
export interface Multipoles {
    /** Integrated dipole field. */
    K0L?: Multipole,
    /** Integrated quadrupole gradient. */
    K1L?: Multipole,
    /** Integrated sextupole strength. */
    K2L?: Multipole,
    /** Integrated octupole strength. */
    K3L?: Multipole,
    /** Integrated decapole strength. */
    K4L?: Multipole,
}


/**
 * Polynomial fit of integrated field strength as a function of magnet current.
 */
export interface FieldIntegral {
    /** Polynomial coefficients ordered from lowest to highest degree: ``FieldIntegral = sum c_n . I^n``. */
    coefficients?: number[],
}


/**
 * Bi-linear saturation model mapping magnet current to integrated field strength (K-value conversion).
 */
export interface LinearSaturationFit {
    /** Linear slope of the unsaturated region. */
    m?: number,
    /** Current at which saturation begins [A]. */
    I_max?: number,
    /** Saturation fraction (slope ratio below/above I_max). */
    f?: number,
    /** Quadratic saturation coefficient. */
    a?: number,
    /** Current offset [A]. */
    I0?: number,
    /** Constant offset term. */
    d?: number,
    /** Effective magnetic length [m]. */
    L?: number,
}


/**
 * Magnetic field parameters for a beamline magnet, including multipole components, field integrals, and geometric edge parameters.
 */
export interface MagneticElement {
    /** Principal multipole order (0 = dipole, 1 = quad, ?). */
    order?: number,
    /** Whether the magnet is rotated 45? to produce a skew field component. */
    skew?: boolean,
    /** Magnetic (effective) length [m]. */
    length?: number,
    /** Integrated multipole field components. */
    multipoles?: Multipoles,
    /** Systematic (design) multipole errors at the reference radius. */
    systematic_multipoles?: Multipoles,
    /** Random multipole errors at the reference radius. */
    random_multipoles?: Multipoles,
    /** Polynomial calibration of integrated field vs. current. */
    field_integral_coefficients?: FieldIntegral,
    /** Bi-linear saturation calibration. */
    linear_saturation_coefficients?: LinearSaturationFit,
    /** Power-supply settle time after a change [s]. */
    settle_time?: number,
    /** Fringe-field entrance edge angle [rad]. */
    entrance_edge_angle?: Any,
    /** Fringe-field exit edge angle [rad]. */
    exit_edge_angle?: Any,
    /** Full gap between pole faces [m]. */
    gap?: number,
    /** Magnet bore radius [m]. */
    bore?: number,
    /** Principal bending / focusing plane (``Horizontal``, ``Vertical``, or ``Combined``). */
    plane?: string,
    /** Physical width of the magnet in the bending plane [m]. */
    width?: number,
    /** Global tilt about the beam axis [rad]. */
    tilt?: number,
    /** Enge fringe-field integral parameter (dimensionless), used as the single combined value by codes that only support one edge focussing keyword. Unset (None) by default. If given, it also becomes the default for any of edge_field_integral_entrance/edge_field_integral_exit that are themselves not given (see MagneticElement.resolve_edge_field_integrals). */
    edge_field_integral?: number,
    /** Fringe-field integral for entrance-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly. */
    edge_field_integral_entrance?: number,
    /** Fringe-field integral for exit-edge focussing. Unset (None) by default unless edge_field_integral is given; always overrides edge_field_integral when set explicitly. */
    edge_field_integral_exit?: number,
    /** Full gap between pole faces at the exit face [m]. Absent means the same as ``gap``. See ``edge_field_integral_exit``. */
    exit_gap?: number,
    /** Hwang-Lee fringe-field integral K0 (dimensionless; PRAB 18, 122401, eqs. 28-34), both faces. Absent means a tanh profile's value. K2 is ``edge_field_integral``. */
    fringe_k0?: number,
    /** Hwang-Lee fringe-field integral K1; see ``fringe_k0``. */
    fringe_k1?: number,
    /** Hwang-Lee fringe-field integral K3; see ``fringe_k0``. */
    fringe_k3?: number,
    /** Hwang-Lee fringe-field integral K4; see ``fringe_k0``. */
    fringe_k4?: number,
    /** Hwang-Lee fringe-field integral K5; see ``fringe_k0``. */
    fringe_k5?: number,
    /** Hwang-Lee fringe-field integral K6; see ``fringe_k0``. */
    fringe_k6?: number,
    /** Coefficient controlling the fringe-field roll-off rate. */
    fringe_field_coefficient?: number,
    /** Peak field gradient [T/m] (quads) or peak field [T] (dipoles). */
    gradient?: number,
    /** Integrated bending angle [rad]. Dipoles only. Part of the data model (lattice YAML may set it), but derived from multipoles.K0L rather than stored. */
    angle?: number,
}


/**
 * Degaussing (demagnetisation cycle) parameters for magnets that require a field-reset procedure.
 */
export interface DegaussableElement {
    /** Current tolerance band during the degauss cycle [A]. */
    tolerance?: number,
    /** Sequence of peak currents applied during the degauss cycle [A]. */
    values?: number[],
    /** Number of degauss steps per half-cycle. */
    steps?: number,
}


/**
 * Accelerating RF cavity.
 */
export interface RFCavity extends PhysicalAcceleratorElement {
    /** RF structure parameters. */
    cavity?: RFCavityElement,
}


/**
 * Transverse-deflecting (streak) RF cavity.
 */
export interface RFDeflectingCavity extends RFCavity {
    /** RF structure parameters. */
    cavity?: RFDeflectingCavityElement,
}


/**
 * Transverse-deflecting crab cavity for crossing-angle compensation.
 */
export interface CrabCavity extends RFCavity {
    /** Crab-cavity RF structure parameters. */
    cavity?: RFDeflectingCavityElement,
}


/**
 * Passive wakefield structure (dielectric, corrugated, etc.).
 */
export interface Wakefield extends PhysicalAcceleratorElement {
    /** Wakefield structure parameters. */
    cavity?: WakefieldElement,
}


/**
 * Low-level RF (LLRF) controller.
 */
export interface LowLevelRF extends StandardElement {
    /** LLRF parameters. */
    llrf?: LowLevelRFElement,
}


/**
 * RF modulator (klystron driver) element.
 */
export interface RFModulator extends StandardElement {
    /** Modulator parameters. */
    modulator?: RFModulatorElement,
}


/**
 * RF protection system element.
 */
export interface RFProtection extends StandardElement {
    /** RF protection parameters. */
    protection?: RFProtectionElement,
}


/**
 * RF timing heartbeat / signal-monitor element.
 */
export interface RFHeartbeat extends StandardElement {
    /** RF heartbeat parameters. */
    heartbeat?: RFHeartbeatElement,
}


/**
 * Proportional-integral-derivative (PID) feedback controller.
 */
export interface PID extends StandardElement {
    /** PID gain parameters. */
    pid?: PIDElement,
}


/**
 * RF cavity accelerating-structure parameters.
 */
export interface RFCavityElement {
    /** Length of a single cell [m]. */
    cell_length?: number,
    /** Length of the coupling cell [m]. */
    coupling_cell_length?: number,
    /** Design Lorentz factor. */
    design_gamma?: number,
    /** Design peak power [W]. */
    design_power?: number,
    /** Operating frequency [Hz]. */
    frequency?: number,
    /** Number of cells. */
    n_cells?: number,
    /** On-crest phase offset providing maximum energy gain [deg]. */
    crest?: number,
    /** Operating phase offset [deg]. */
    phase?: number,
    /** Shunt impedance [M?/m]. */
    shunt_impedance?: number,
    /** Mode fraction numerator. */
    mode_numerator?: number,
    /** Mode fraction denominator. */
    mode_denominator?: number,
    /** RF structure type (e.g., ``SW`` standing-wave, ``TW`` travelling-wave). */
    structure_type?: string,
    /** Attenuation constant ? of a travelling-wave structure [Np/m]. */
    attenuation_constant?: number,
    /** Calibration constant relating measured power to cavity gradient. */
    power_calibration?: number[],
    /** Calibration relating measured signal to gradient [MV/m per a.u.]. */
    gradient_calibration?: number[],
}


/**
 * Passive wakefield structure parameters.
 */
export interface WakefieldElement {
    /** Length of a single cell [m]. */
    cell_length?: number,
    /** Number of cells. */
    n_cells?: number,
    /** Length of the coupling cell [m]. */
    coupling_cell_length?: number,
}


/**
 * Transverse-deflecting RF cavity parameters -- a subset of RFCavityElement for streak-mode operation.
 */
export interface RFDeflectingCavityElement {
    /** Length of a single cell [m]. */
    cell_length?: number,
    /** Length of the coupling cell [m]. */
    coupling_cell_length?: number,
    /** On-crest phase offset providing maximum energy gain [deg]. */
    crest?: number,
    /** Design Lorentz factor. */
    design_gamma?: number,
    /** Design peak power [W]. */
    design_power?: number,
    /** Operating frequency [Hz]. */
    frequency?: number,
    /** Number of cells. */
    n_cells?: number,
    /** Operating phase offset [deg]. */
    phase?: number,
    /** Shunt impedance [M?/m]. */
    shunt_impedance?: number,
    /** Mode fraction numerator. */
    mode_numerator?: number,
    /** Mode fraction denominator. */
    mode_denominator?: number,
}


/**
 * PID feedback-controller parameters.
 */
export interface PIDElement {
    /** Proportional gain. */
    Kp?: number,
    /** Integral gain. */
    Ki?: number,
    /** Derivative gain. */
    Kd?: number,
    /** Forward channel index. */
    forward_channel?: number,
    /** Probe channel index. */
    probe_channel?: number,
    /** Enable command/value. */
    enable?: string,
    /** Disable command/value. */
    disable?: string,
    /** Phase tuning range. */
    phase_range?: PIDPhaseRange,
    /** Phase weighting range. */
    phase_weight_range?: PIDWeightRange,
}


/**
 * Numeric min/max range for PID phase control.
 */
export interface PIDPhaseRange {
    /** Minimum value. */
    min?: number,
    /** Maximum value. */
    max?: number,
}


/**
 * Numeric min/max range for PID phase weighting.
 */
export interface PIDWeightRange extends PIDPhaseRange {
}


/**
 * LLRF trace metadata.
 */
export interface Trace {
    /** Number of points in a trace. */
    data_size?: number,
    /** Number of one-record trace entries. */
    data_count?: number,
    /** Chunk size for one-record traces. */
    data_chunk_size?: number,
    /** Number of leading zeros in a trace. */
    number_of_start_zeros?: number,
}


/**
 * Names for LLRF channels 1..8.
 */
export interface ChannelNames {
    ch1?: string,
    ch2?: string,
    ch3?: string,
    ch4?: string,
    ch5?: string,
    ch6?: string,
    ch7?: string,
    ch8?: string,
}


/**
 * Start/end window timing definition.
 */
export interface LLRFTiming {
    /** Start time. */
    start?: number,
    /** End time. */
    end?: number,
}


/**
 * Collection of timing windows for key LLRF channels.
 */
export interface LLRFTimings {
    /** Timing for klystron forward power. */
    klystron_forward?: LLRFTiming,
    /** Timing for klystron reverse power. */
    klystron_reverse?: LLRFTiming,
    /** Timing for cavity forward power. */
    cavity_forward?: LLRFTiming,
    /** Timing for cavity reverse power. */
    cavity_reverse?: LLRFTiming,
    /** Timing for cavity probe. */
    cavity_probe?: LLRFTiming,
}


/**
 * Low-level RF (LLRF) system parameters.
 */
export interface LowLevelRFElement {
    /** Trace metadata. */
    trace?: Trace,
    /** Maximum allowed amplitude. */
    max_amplitude?: number,
    /** Channel labels. */
    channel_names?: ChannelNames,
    /** Cavity crest phase. */
    crest_phase?: number,
    /** Timing windows for LLRF channels. */
    timings?: LLRFTimings,
}


/**
 * RF modulator (klystron driver) parameters.
 */
export interface RFModulatorElement {
}


/**
 * RF protection system parameters.
 */
export interface RFProtectionElement {
    /** Protection system type. */
    prot_type?: string,
}


/**
 * RF heartbeat / timing-monitor element parameters.
 */
export interface RFHeartbeatElement {
}


/**
 * Base class for all beam-diagnostic instruments.
 */
export interface Diagnostic extends PhysicalAcceleratorElement {
    /** Instrument-specific diagnostic parameters. */
    diagnostic?: DiagnosticElement,
}


/**
 * Beam-position monitor (BPM).
 */
export interface BeamPositionMonitor extends Diagnostic {
    /** Instrument-specific diagnostic parameters. */
    diagnostic?: BPMDiagnosticElement,
}


/**
 * Beam-arrival-time monitor (BAM).
 */
export interface BeamArrivalMonitor extends Diagnostic {
    /** Instrument-specific diagnostic parameters. */
    diagnostic?: BAMDiagnosticElement,
}


/**
 * Bunch-length monitor (BLM / CDR detector).
 */
export interface BunchLengthMonitor extends Diagnostic {
    /** Instrument-specific diagnostic parameters. */
    diagnostic?: BLMDiagnosticElement,
}


/**
 * Camera-based beam-profile monitor.
 */
export interface Camera extends Diagnostic {
    /** Instrument-specific diagnostic parameters. */
    diagnostic?: CameraDiagnosticElement,
}


/**
 * Scintillator or OTR screen with an associated camera.
 */
export interface Screen extends Diagnostic {
    /** Instrument-specific diagnostic parameters. */
    diagnostic?: ScreenDiagnosticElement,
}


/**
 * Wire scanner: thin wires stepped through the beam to measure its transverse profile. Not to be confused with ``Wire``, the current-carrying beam-beam compensation element.
 */
export interface WireScanner extends Diagnostic {
    /** Instrument-specific diagnostic parameters. */
    diagnostic?: WireScannerDiagnosticElement,
}


/**
 * Base class for charge-measurement diagnostics.
 */
export interface ChargeDiagnostic extends Diagnostic {
    /** Instrument-specific diagnostic parameters. */
    diagnostic?: ChargeDiagnosticElement,
}


/**
 * Wall-current monitor (WCM) for non-destructive charge measurement.
 */
export interface WallCurrentMonitor extends ChargeDiagnostic {
}


/**
 * Faraday cup for destructive charge measurement.
 */
export interface FaradayCupMonitor extends ChargeDiagnostic {
}


/**
 * Integrated current transformer (ICT) for non-destructive single-shot charge measurement.
 */
export interface IntegratedCurrentTransformer extends ChargeDiagnostic {
}


/**
 * Photon intensity monitor.
 */
export interface PhotonMonitor extends Diagnostic {
    /** Instrument-specific diagnostic parameters. */
    diagnostic?: PhotonIntensityMonitorDiagnostic,
}


/**
 * Base class for diagnostic instrument sub-models.  Concrete sub-models extend this with instrument-specific fields.
 */
export interface DiagnosticElement {
}


/**
 * Beam-position monitor (BPM) diagnostic data.
 */
export interface BPMDiagnosticElement extends DiagnosticElement {
    /** BPM type (e.g., ``Stripline``, ``Cavity``, ``Button``). Accepted in YAML as ``bpm_type``. */
    type?: string,
}


/**
 * Beam-arrival monitor (BAM) diagnostic data.
 */
export interface BAMDiagnosticElement extends DiagnosticElement {
    /** BAM type. Accepted in YAML as ``bam_type``. */
    type?: string,
}


/**
 * Photon intensity monitor diagnostic data.
 */
export interface PhotonIntensityMonitorDiagnostic extends DiagnosticElement {
    /** Photon intensity monitor type. Accepted in YAML as ``intensity_monitor_type``. */
    type?: string,
    /** Measured photon intensity. */
    intensity?: number,
}


/**
 * Bunch-length monitor (BLM) diagnostic data.
 */
export interface BLMDiagnosticElement extends DiagnosticElement {
    /** BLM type (e.g., ``CDR``). Accepted in YAML as ``blm_type``. */
    type?: string,
}


/**
 * Intercepting wire-scanner diagnostic: a thin wire swept through the beam to measure its transverse profile. Distinct from a Wire element, which carries a current to act on the beam rather than to intercept it.
 */
export interface WireScannerDiagnosticElement extends DiagnosticElement {
    /** Diameter of the scanning wire [m]. */
    wire_diameter?: number,
    /** Length of the scanning wire [m]. */
    wire_length?: number,
}


/**
 * Scintillator or OTR screen diagnostic data.
 */
export interface ScreenDiagnosticElement extends DiagnosticElement {
    /** Screen type (e.g., ``OTR``, ``YAG``). */
    type?: string,
    /** Whether the screen has an associated camera. */
    has_camera?: boolean,
    /** Name of the associated camera element. */
    camera_name?: string,
    /** List of attached devices. */
    devices?: string[],
}


/**
 * Charge-measurement diagnostic data (base for ICT, FCM, WCM).
 */
export interface ChargeDiagnosticElement extends DiagnosticElement {
    /** Charge-diagnostic type. Accepted in YAML as ``charge_type``. */
    type?: string,
}


/**
 * Indices into camera pixel-analysis result arrays.
 */
export interface CameraPixelResultsIndices {
    /** Beam centroid index in x. */
    x?: number,
    /** Beam centroid index in y. */
    y?: number,
    /** Beam sigma index in x. */
    x_sigma?: number,
    /** Beam sigma index in y. */
    y_sigma?: number,
    /** Beam covariance index. */
    covariance?: number,
}


/**
 * Names of camera pixel-analysis result arrays.
 */
export interface CameraPixelResultsNames {
    /** Beam centroid name in x. */
    x?: string,
    /** Beam centroid name in y. */
    y?: string,
    /** Beam sigma name in x. */
    x_sigma?: string,
    /** Beam sigma name in y. */
    y_sigma?: string,
    /** Beam covariance name. */
    covariance?: string,
}


/**
 * Camera analysis mask parameters.
 */
export interface CameraMask {
    /** Center of the mask in pixels [x, y]. */
    middle?: number[],
    /** Mask radius in pixels [x, y]. */
    radius?: number[],
    /** Maximum mask radius in pixels [x, y]. */
    maximum?: number[],
    /** If True, use maximum mask radius constraints. */
    use_maximum_values?: boolean,
}


/**
 * Camera sensor hardware configuration.
 */
export interface CameraSensor {
    /** Raw sensor pixel count in x. */
    x_pixels?: number,
    /** Raw sensor pixel count in y. */
    y_pixels?: number,
    /** Pixel binning factor in x. */
    x_scale_factor?: number,
    /** Pixel binning factor in y. */
    y_scale_factor?: number,
    /** Average pixel value for beam detection. */
    beam_pixel_average?: number,
    /** Sensor optical center in pixels [x, y]. */
    middle?: number[],
    /** Pixel-to-mm scale factor in x. */
    x_pixels_to_mm?: number,
    /** Pixel-to-mm scale factor in y. */
    y_pixels_to_mm?: number,
    /** Minimum pixel positions [x, y]. */
    minimum?: number[],
    /** Maximum pixel positions [x, y]. */
    maximum?: number[],
    /** Camera bit depth. */
    bit_depth?: number,
    /** Operating center positions in pixels [x, y]. */
    operating_middle?: number[],
    /** Mechanical center of the camera in pixels [x, y]. */
    mechanical_middle?: number[],
}


/**
 * Camera diagnostic data, including sensor parameters, analysis mask, and pixel-to-mm scale factors.
 */
export interface CameraDiagnosticElement extends DiagnosticElement {
    /** Camera type / model string (e.g., ``PCO``, ``Manta``). Accepted in YAML as ``CAM_TYPE``. */
    type?: string,
    /** Image width reported by the control system [pix]. */
    x_pixels?: number,
    /** Image height reported by the control system [pix]. */
    y_pixels?: number,
    /** Camera rotation relative to the screen plane [deg]. */
    rotation?: number,
    /** True if the image is mirrored left-right. */
    flipped_horizontally?: boolean,
    /** True if the image is mirrored top-bottom. */
    flipped_vertically?: boolean,
    /** Name of the screen element to which this camera is attached. */
    screen_name?: string,
    /** True if the camera mount includes an LED backlight. */
    has_led?: boolean,
    /** Indices of pixel analysis result arrays. */
    pixel_results_indices?: CameraPixelResultsIndices,
    /** Names of pixel analysis result arrays. */
    pixel_results_names?: CameraPixelResultsNames,
    /** Camera analysis mask configuration. */
    mask?: CameraMask,
    /** Camera sensor hardware configuration. */
    sensor?: CameraSensor,
}


/**
 * Plasma-accelerator stage, driven either by the laser defined in ``laser`` or, if there is none, by the incoming particle beam.
 */
export interface Plasma extends PhysicalAcceleratorElement {
    /** Plasma channel parameters. */
    plasma?: PlasmaElement,
    /** Laser driving the plasma stage. Leave unset for a beam-driven stage, where the driver is part of the incoming beam. */
    laser?: LaserElement,
}


/**
 * Active plasma lens: a discharge capillary whose current produces an azimuthal magnetic field that focuses the beam in both planes.
 */
export interface PlasmaLens extends PhysicalAcceleratorElement {
    /** Focusing gradient of the lens field [T/m]. */
    focusing_strength?: number,
    /** Whether the plasma wakefields excited by the beam in the capillary are also modelled; needs ``plasma.density`` and the grid settings in ``simulation``. */
    wakefields?: boolean,
    /** Capillary plasma, used only when ``wakefields`` is True. */
    plasma?: PlasmaElement,
}


/**
 * Laser pulse-energy diagnostic (photodiode / pyroelectric).
 */
export interface LaserEnergyMeter extends StandardElement {
    /** Energy-meter instrument parameters. */
    laser?: LaserEnergyMeterElement,
}


/**
 * Half-wave plate for laser polarisation rotation.
 */
export interface LaserHalfWavePlate extends StandardElement {
    /** Half-wave plate parameters. */
    laser?: LaserHalfWavePlateElement,
}


/**
 * Laser steering or focusing mirror.
 */
export interface LaserMirror extends StandardElement {
    /** Mirror steering parameters. */
    laser?: LaserMirrorElement,
}


/**
 * Mirror steering parameters for a laser mirror.
 */
export interface LaserMirrorElement {
    /** Maximum step size for mirror adjustment. */
    step_max?: number,
    /** Mirror sense/interlock configuration. */
    sense?: LaserMirrorSense,
    /** Vertical control channel index. */
    vertical_channel?: number,
    /** Horizontal control channel index. */
    horizontal_channel?: number,
}


/**
 * Mirror sense switch values.
 */
export interface LaserMirrorSense {
    /** Left sense value. */
    left?: number,
    /** Right sense value. */
    right?: number,
    /** Up sense value. */
    up?: number,
    /** Down sense value. */
    down?: number,
}


/**
 * Laser power attenuator (waveplate + polariser combination).
 */
export interface LaserAttenuator extends StandardElement {
    /** Maximum attenuation angle [deg]. */
    maximum?: number,
    /** Minimum attenuation angle [deg]. */
    minimum?: number,
}


/**
 * Laser-beam parameters (wavelength, pulse energy, profile, etc.) for a laser element or laser-driven plasma stage.
 */
export interface LaserElement {
    /** Whether the laser drives the wake or only injects electrons into a wake driven by the beam. */
    role?: string,
    /** Peak normalised vector potential. When set it is used as-is; otherwise it is derived from pulse_energy, waist and pulse_duration_fwhm assuming a Gaussian pulse. */
    a0?: number,
    /** Initial longitudinal position of the laser pulse centre [m], in the co-moving frame in which the bunch centroid (or reference particle) sits at zero. */
    initial_position?: number,
    /** Laser beam waist (1/e^2 radius) [m]. */
    waist?: number,
    /** Laser wavelength [m]. */
    wavelength?: number,
    /** Laser pulse energy [J]. */
    pulse_energy?: number,
    /** Pulse duration at FWHM [s]. */
    pulse_duration_fwhm?: number,
    /** Path to a field-map file giving the laser's time profile: a LaserTimeProfile field map with columns t [s], relative to the bunch centroid (positive towards the tail), and Ex, the field envelope in any units. When set it replaces the Gaussian pulse_duration_fwhm, and pulse_energy is the integral of the power over the profile. */
    field_definition?: string,
    /** Focal (waist) position at the start, in the same frame as initial_position [m]. */
    focal_position?: number,
    /** Carrier-envelope phase [rad]. */
    cep_phase?: number,
    /** Laser polarization state. Codes that model the laser envelope (Wake-T) scale the ponderomotive force by it, so it must be set; linear unless stated otherwise. */
    polarization?: string,
    /** Transverse intensity profile model. */
    profile_type?: string,
    /** Radial Laguerre-Gaussian mode index p (for ``profile_type = laguerre-gaussian``). */
    laguerre_polynomial_order_p?: number,
    /** Azimuthal order of Laguerre-Gaussian polynomial mode (for ``profile_type = laguerre-gaussian``). */
    laguerre_polynomial_order_m?: number,
    /** Flatness order N of a flattened-Gaussian profile (for ``profile_type = flattened-gaussian``). */
    flatness?: number,
    /** Laser propagation direction; +1 means laser  and particles co-propagate, -1 means they counter-propagate. */
    propagation_direction?: number,
    /** Laser polarization angle with respect to the x-axis. */
    polarization_angle?: number,
    /** The amount of temporal chirp, at focus (in the lab frame). */
    temporal_chirp_2nd_order?: number,
    /** Angle between the particle beam's direction and the laser's axis, for a laser colliding with the beam at its focus [rad]: 0 is head-on (counter-propagating). */
    collision_angle?: number,
}


/**
 * Laser energy-meter sub-model (no additional fields).
 */
export interface LaserEnergyMeterElement {
}


/**
 * Half-wave plate sub-model (no additional fields).
 */
export interface LaserHalfWavePlateElement {
}


/**
 * Plasma parameters for a laser- or beam-driven plasma stage or plasma lens.
 */
export interface PlasmaElement {
    /** Plasma (electron) number density [m^-^3]. */
    density?: number,
    /** Plasma species name (e.g., ``electron``). */
    species?: string,
    /** Entrance density-ramp length [m]. */
    ramp_up?: number,
    /** Flat-top plateau length [m]. */
    plateau?: number,
    /** Exit density-ramp length [m]. */
    ramp_down?: number,
    /** Exponential decay length of the density ramp [m]. */
    ramp_decay_length?: number,
    /** If True, use the longitudinal profile chosen by density_profile_type; if False, the density is uniform along the stage. Either way it is multiplied by any parabolic channel. */
    density_profile?: boolean,
    /** Longitudinal position at which the density profile begins [m]. ramp_up, plateau and ramp_down are measured from here, and the density is zero upstream of it. */
    density_profile_start?: number,
    /** Shape of the longitudinal density profile used when density_profile is True. ``decaying`` is a 1/(1 + dz/ramp_decay_length)^2 ramp either side of the plateau; ``linear`` ramps linearly over ramp_up and ramp_down; ``tabulated`` interpolates density_profile_positions against density_profile_values; ``custom`` calls density_profile_function. */
    density_profile_type?: string,
    /** Dotted path to a callable ``f(z, r) -> relative density``, written as ``package.module:function`` or ``package.module.function``. Used when density_profile_type is ``custom``. */
    density_profile_function?: string,
    /** Longitudinal positions [m] of a tabulated density profile, used when density_profile_type is ``tabulated``. */
    density_profile_positions?: number[],
    /** Density values at density_profile_positions, relative to density, used when density_profile_type is ``tabulated``. */
    density_profile_values?: number[],
    /** Parabolic coefficient of a transverse density channel [m^-^2]. The longitudinal profile is multiplied by ``1 + parabolic_coefficient * r^2``. */
    parabolic_coefficient?: number,
    /** Initial temperature of the plasma species [eV], assumed isotropic and Maxwellian. Zero means a cold plasma, which is the usual assumption for a laser-wakefield stage; a finite value matters where the initial momentum spread competes with the wake, as in a plasma lens or a low-amplitude wake. */
    temperature?: number,
    /** Whether a further, ionizable species is present alongside the plasma defined above, with electrons freed from it by the driver field as the stage is tracked. This is what makes ionization injection possible; the plasma above is then the pre-ionized background, and may have zero density if the whole gas is to be ionized by the driver. Only PIC codes that model ionization use it. */
    ionizable?: boolean,
    /** Atomic symbol of the ionizable species, e.g. ``N`` or ``He`` (not ``Nitrogen``). Required when ionizable is True. */
    ionization_element?: string,
    /** Number density of the ionizable species [m^-^3], counting atoms rather than electrons. Defaults to density. A dopant is typically a small fraction of the background. */
    ionization_density?: number,
    /** Ionization level the atoms start at; 0 for a neutral atom. Starting part-way up avoids spending macroparticles on levels the driver ionizes far ahead of the wake, as with the first five levels of nitrogen. */
    ionization_initial_level?: number,
    /** Highest ionization level the atoms may reach. Defaults to the physical limit for the element. */
    ionization_max_level?: number,
}



export interface DipoleMagnet extends MagneticElement {
}



export interface Dipole extends Magnet {
}



export interface QuadrupoleMagnet extends MagneticElement {
}



export interface Quadrupole extends Magnet {
}


/**
 * Sextupole magnet field, principal multipole order 2.
 */
export interface SextupoleMagnet extends MagneticElement {
}


/**
 * Sextupole chromaticity-correction magnet.
 */
export interface Sextupole extends Magnet {
}


/**
 * Octupole magnet field, principal multipole order 3.
 */
export interface OctupoleMagnet extends MagneticElement {
}


/**
 * Octupole magnet.
 */
export interface Octupole extends Magnet {
}


/**
 * Decapole magnet field, principal multipole order 4.
 */
export interface DecapoleMagnet extends MagneticElement {
}


/**
 * Decapole magnet.
 */
export interface Decapole extends Magnet {
}


/**
 * Steering-corrector field. A dipole magnet whose order-0 multipole is addressed by beam plane: the normal component is the horizontal kick and the skew component is the vertical kick. Inherits from  DipoleMagnet / MagneticElement.
 */
export interface CorrectorMagnet extends DipoleMagnet {
    /** Horizontal deflection [rad]. May be a functional expression. Derived from multipoles.K0L.normal. */
    horizontal_kick?: number,
    /** Vertical deflection [rad]. May be a functional expression. Derived from multipoles.K0L.skew. */
    vertical_kick?: number,
}


/**
 * Horizontal steering corrector.
 */
export interface HorizontalCorrector extends Dipole {
}


/**
 * Vertical steering corrector.
 */
export interface VerticalCorrector extends Dipole {
}


/**
 * The pair of steering-corrector fields inside one combined corrector.
 */
export interface CombinedCorrectorMagnet {
    /** Horizontal-plane corrector field, with its own calibration. */
    horizontal?: CorrectorMagnet,
    /** Vertical-plane corrector field, with its own calibration. */
    vertical?: CorrectorMagnet,
}


/**
 * Combined horizontal/vertical steering corrector, naming the two single-plane correctors it stands in for.
 */
export interface CombinedCorrector extends Dipole {
    /** Name of the horizontal-plane corrector element. */
    Horizontal_Corrector?: string,
    /** Name of the vertical-plane corrector element. */
    Vertical_Corrector?: string,
}


/**
 * Solenoid integrated axial field components ``S0L``–``S12L`` [T.m].
 */
export interface SolenoidFields {
    /** Integrated solenoid field, order 0 [T.m]. */
    S0L?: number,
    /** Integrated solenoid field, order 1 [T.m]. */
    S1L?: number,
    /** Integrated solenoid field, order 2 [T.m]. */
    S2L?: number,
    /** Integrated solenoid field, order 3 [T.m]. */
    S3L?: number,
    /** Integrated solenoid field, order 4 [T.m]. */
    S4L?: number,
    /** Integrated solenoid field, order 5 [T.m]. */
    S5L?: number,
    /** Integrated solenoid field, order 6 [T.m]. */
    S6L?: number,
    /** Integrated solenoid field, order 7 [T.m]. */
    S7L?: number,
    /** Integrated solenoid field, order 8 [T.m]. */
    S8L?: number,
    /** Integrated solenoid field, order 9 [T.m]. */
    S9L?: number,
    /** Integrated solenoid field, order 10 [T.m]. */
    S10L?: number,
    /** Integrated solenoid field, order 11 [T.m]. */
    S11L?: number,
    /** Integrated solenoid field, order 12 [T.m]. */
    S12L?: number,
}


/**
 * Solenoid field model, including systematic and random field errors and the current-to-field calibration.
 */
export interface SolenoidMagnet {
    /** Magnetic length [m]. */
    length?: number,
    /** Global tilt about the beam axis [rad]. */
    tilt?: number,
    /** Principal solenoid multipole order. */
    order?: number,
    /** Radius of the coil [m], which sets the length of the fringe fields. Unset means a hard-edge solenoid. */
    coil_radius?: number,
    /** Nominal integrated axial field components. */
    fields?: SolenoidFields,
    /** Systematic field errors. */
    systematic_fields?: SolenoidFields,
    /** Random field errors. */
    random_fields?: SolenoidFields,
    /** Polynomial current-to-integrated-field coefficients. */
    field_integral_coefficients?: FieldIntegral,
    /** Linear-plus-saturation fit of field against current. */
    linear_saturation_coefficients?: LinearSaturationFit,
    /** Time to wait after a set before the field is stable [s]. */
    settle_time?: number,
}


/**
 * Solenoid focusing magnet.
 */
export interface Solenoid extends Magnet {
}


/**
 * Combined solenoid and quadrupole magnetic field.
 */
export interface CombinedSolenoidQuadrupoleMagnet extends MagneticElement {
    /** Nominal integrated axial solenoid field components. */
    solenoid_fields?: SolenoidFields,
}


/**
 * Magnet combining coaxial solenoid and quadrupole fields.
 */
export interface CombinedSolenoidQuadrupole extends Magnet {
}


/**
 * Periodic wiggler/undulator field.
 */
export interface WigglerMagnet {
    /** Magnetic length [m]. */
    length?: number,
    /** Global tilt about the beam axis [rad]. */
    tilt?: number,
    /** Deflection parameter K. May be a functional expression. */
    strength?: number,
    /** Peak on-axis field [T]. */
    peak_magnetic_field?: number,
    /** Magnetic period length [m]. */
    period?: number,
    /** Number of full magnetic periods. */
    num_periods?: number,
    /** True for a helical device, False for planar. */
    helical?: boolean,
    /** Quadratic field roll-off in x [1/m^2]. */
    quadratic_roll_off_x?: number,
    /** Quadratic field roll-off in y [1/m^2]. */
    quadratic_roll_off_y?: number,
    /** Transverse field gradient in x [1/m]. */
    transverse_gradient_x?: number,
    /** Transverse field gradient in y [1/m]. */
    transverse_gradient_y?: number,
}


/**
 * Wiggler / undulator insertion device.
 */
export interface Wiggler extends Magnet {
    /** Laser co-propagating through the wiggler: a laser heater or modulator,  or the drive laser of an inverse-Compton source. */
    laser?: LaserElement,
}


/**
 * Integrable-optics non-linear lens field.  See the MAD-X manual and Danilov/Nagaitsev, PAC2011 WEP070.
 */
export interface NonLinearLensMagnet {
    /** Magnetic length [m]. */
    length?: number,
    /** Global tilt about the beam axis [rad]. */
    tilt?: number,
    /** Integrated lens strength (MAD-X ``knll``). May be a functional expression. */
    integrated_strength?: number,
    /** Dimensional parameter setting the transverse scale (MAD-X ``cnll``). May be a functional expression. */
    dimensional_parameter?: number,
}


/**
 * Non-linear integrable-optics lens.
 */
export interface NonLinearLens extends Magnet {
}


/**
 * Any value; the slot's ``any_of`` says which.
 */
export interface Any {
}


/**
 * Power-supply electrical limits for a beamline element.
 */
export interface ElectricalElement {
    /** Minimum current [A]. */
    min_i?: number,
    /** Maximum current [A]. */
    max_i?: number,
    /** Read-back vs. set-point tolerance fraction (default 0.1 = 10 %). */
    read_tolerance?: number,
}


/**
 * Manufacturer and serial-number metadata.
 */
export interface ManufacturerElement {
    /** Name of the manufacturer. */
    manufacturer?: string,
    /** Manufacturer serial number. */
    serial_number?: string,
}


/**
 * Links to engineering drawings and design files.
 */
export interface ReferenceElement {
    /** Engineering-drawing identifiers or URIs. */
    drawings?: string[],
    /** Design-file paths or URIs. */
    design_files?: string[],
}


/**
 * Root base class for all LAURA accelerator elements.  Every lattice element is an instance of a concrete subclass identified by ``hardware_type``.
 */
export interface AcceleratorElement {
    /** Unique element name within the machine. */
    name: string,
    /** Functional category (e.g., ``Magnet``, ``Diagnostic``). */
    hardware_class: string,
    /** Python class name used for ELEMENT_REGISTRY dispatch.  Identifies the concrete subclass to instantiate when loading from YAML. */
    hardware_type?: string,
    /** Model or variant name within the hardware type (e.g., ``Generic``, ``TESLA``). */
    hardware_model?: string,
    /** Machine area label grouping related elements (e.g., ``LINAC``, ``BA1``). */
    machine_area?: string,
    /** Alternative internal name used by the control system when the physical name is inaccessible. */
    virtual_name?: string,
    /** Human-readable aliases for the element. Populated from ``name_alias`` in YAML. Accepts a single string or a list of strings. */
    alias?: string[],
    /** If set, this element is a logical sub-component of the named parent element. */
    subelement?: string,
    /** If set, this element's definition is merged on top of the named element's at load time, so it need only state what differs. Populated from ``inherit`` in YAML (see ``YAML_Loader.resolve_inheritance``). Unrelated to ``subelement``, which is a physical part-of relationship rather than a definitional one. */
    inherits_from?: string,
    /** Signal types this element consumes (e.g. ``[current, voltage]``). */
    inputs?: string,
    /** Signal types this element produces (e.g. ``[power, phase]``). */
    outputs?: string,
    /** Names of elements feeding this one, whose ``outputs`` supply its ``inputs``. */
    upstream?: AcceleratorElementName[],
    /** Names of elements this one feeds; the inverse of ``upstream``. */
    downstream?: AcceleratorElementName[],
}


/**
 * Accelerator element with control-system, electrical, manufacturer, simulation, and reference sub-models.
 */
export interface StandardElement extends AcceleratorElement {
    /** Simulation / tracking attributes. */
    simulation?: SimulationElement,
    /** Power-supply electrical limits. */
    electrical?: ElectricalElement,
    /** Manufacturer and serial-number data. */
    manufacturer?: ManufacturerElement,
    /** Control-system process-variable definitions. */
    controls?: ControlsInformation,
    /** Links to design drawings and files. */
    reference?: ReferenceElement,
}


/**
 * Concrete schema counterpart of the Python ``Element`` wrapper class. Inherits standard element composition fields.
 */
export interface Element extends StandardElement {
}


/**
 * Accelerator element with a well-defined physical position and orientation in the beamline.
 */
export interface PhysicalAcceleratorElement extends Element {
    /** Position, rotation, and length data. */
    physical?: PhysicalElement,
    /** Aperture of the element. */
    aperture?: ApertureElement,
    /** Element material. */
    material?: string,
}



