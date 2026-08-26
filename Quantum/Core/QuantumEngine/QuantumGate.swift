import Foundation

/// Defines all supported quantum gate types.
public enum QuantumGateType: String, CaseIterable, Identifiable, Sendable {
    case hadamard = "H"
    case pauliX = "X"
    case pauliY = "Y"
    case pauliZ = "Z"
    case phaseS = "S"
    case phaseT = "T"
    case cnot = "CNOT"
    case swap = "SWAP"
    case cz = "CZ"
    case rx = "Rx"
    case ry = "Ry"
    case rz = "Rz"
    case measure = "M"
    case barrier = "Barrier"

    public var id: String { rawValue }

    public var isMultiQubit: Bool {
        switch self {
        case .cnot, .swap, .cz: return true
        default: return false
        }
    }

    public var requiredQubitCount: Int {
        switch self {
        case .cnot, .swap, .cz: return 2
        default: return 1
        }
    }
}

/// Represents a quantum gate with unitary matrix definition, mathematical formulas, and educational descriptions.
public struct QuantumGate: Identifiable, Equatable, Hashable, Sendable {
    public let id: String
    public let type: QuantumGateType
    public let name: String
    public let symbol: String
    public let subtitle: String
    public let matrix2x2: Matrix2x2?
    public let latexFormula: String
    public let matrixString: String
    public let pedagogicalExplanation: String
    public let blochEffect: String
    public let truthTableDescription: String
    public let badgeColorHex: String

    public var matrix: Matrix2x2 {
        return matrix2x2 ?? Matrix2x2.identity
    }

    public var isMultiQubit: Bool {
        return type.isMultiQubit
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    public init(
        id: String,
        type: QuantumGateType,
        name: String,
        symbol: String,
        subtitle: String,
        matrix2x2: Matrix2x2? = nil,
        latexFormula: String,
        matrixString: String,
        pedagogicalExplanation: String,
        blochEffect: String,
        truthTableDescription: String = "",
        badgeColorHex: String = "#00D2FF"
    ) {
        self.id = id
        self.type = type
        self.name = name
        self.symbol = symbol
        self.subtitle = subtitle
        self.matrix2x2 = matrix2x2
        self.latexFormula = latexFormula
        self.matrixString = matrixString
        self.pedagogicalExplanation = pedagogicalExplanation
        self.blochEffect = blochEffect
        self.truthTableDescription = truthTableDescription
        self.badgeColorHex = badgeColorHex
    }

    // MARK: - Standard Single-Qubit Gates

    /// Hadamard Gate (H)
    public static let hadamard = QuantumGate(
        id: "hadamard",
        type: .hadamard,
        name: "Hadamard",
        symbol: "H",
        subtitle: "Creates Superposition",
        matrix2x2: Matrix2x2(
            m00: .oneOverSqrt2, m01: .oneOverSqrt2,
            m10: .oneOverSqrt2, m11: -.oneOverSqrt2
        ),
        latexFormula: "H = \\frac{1}{\\sqrt{2}}\\begin{bmatrix} 1 & 1 \\\\ 1 & -1 \\end{bmatrix}",
        matrixString: "1/√2 [ 1   1\n       1  -1 ]",
        pedagogicalExplanation: "Transforms basis state |0⟩ into equal superposition (|0⟩ + |1⟩)/√2 and |1⟩ into (|0⟩ - |1⟩)/√2. It rotates the state 180° around the diagonal X+Z axis.",
        blochEffect: "Moves |0⟩ (North pole) to |+⟩ on the +X axis (Equator).",
        truthTableDescription: "|0⟩ → (|0⟩+|1⟩)/√2 (50% 0, 50% 1)\n|1⟩ → (|0⟩-|1⟩)/√2 (50% 0, 50% 1)",
        badgeColorHex: "#00E5FF"
    )

    /// Pauli-X Gate (NOT / Bit-Flip)
    public static let pauliX = QuantumGate(
        id: "pauliX",
        type: .pauliX,
        name: "Pauli-X",
        symbol: "X",
        subtitle: "Bit Flip (Quantum NOT)",
        matrix2x2: Matrix2x2(
            m00: .zero, m01: .one,
            m10: .one,  m11: .zero
        ),
        latexFormula: "X = \\begin{bmatrix} 0 & 1 \\\\ 1 & 0 \\end{bmatrix}",
        matrixString: "[ 0  1\n  1  0 ]",
        pedagogicalExplanation: "Flips |0⟩ to |1⟩ and |1⟩ to |0⟩. Exactly like a classical NOT gate, but can act on superpositions.",
        blochEffect: "180° rotation around the X-axis. Flips North pole (|0⟩) to South pole (|1⟩).",
        truthTableDescription: "|0⟩ → |1⟩\n|1⟩ → |0⟩",
        badgeColorHex: "#FF2A6D"
    )

    /// Pauli-Y Gate (Bit + Phase Flip)
    public static let pauliY = QuantumGate(
        id: "pauliY",
        type: .pauliY,
        name: "Pauli-Y",
        symbol: "Y",
        subtitle: "Bit & Phase Flip",
        matrix2x2: Matrix2x2(
            m00: .zero,     m01: .minusI,
            m10: .i,        m11: .zero
        ),
        latexFormula: "Y = \\begin{bmatrix} 0 & -i \\\\ i & 0 \\end{bmatrix}",
        matrixString: "[ 0  -i\n  i   0 ]",
        pedagogicalExplanation: "Flips the bit and adds a complex phase factor i. Maps |0⟩ to i|1⟩ and |1⟩ to -i|0⟩.",
        blochEffect: "180° rotation around the Y-axis.",
        truthTableDescription: "|0⟩ → i|1⟩\n|1⟩ → -i|0⟩",
        badgeColorHex: "#05D9E8"
    )

    /// Pauli-Z Gate (Phase Flip)
    public static let pauliZ = QuantumGate(
        id: "pauliZ",
        type: .pauliZ,
        name: "Pauli-Z",
        symbol: "Z",
        subtitle: "Phase Flip",
        matrix2x2: Matrix2x2(
            m00: .one,  m01: .zero,
            m10: .zero, m11: .minusOne
        ),
        latexFormula: "Z = \\begin{bmatrix} 1 & 0 \\\\ 0 & -1 \\end{bmatrix}",
        matrixString: "[ 1   0\n  0  -1 ]",
        pedagogicalExplanation: "Leaves |0⟩ unchanged and flips the relative phase of |1⟩ to -|1⟩.",
        blochEffect: "180° rotation around the Z-axis (longitude inversion).",
        truthTableDescription: "|0⟩ → |0⟩\n|1⟩ → -|1⟩",
        badgeColorHex: "#D1F7FF"
    )

    /// Phase Gate (S Gate = √Z)
    public static let phaseS = QuantumGate(
        id: "phaseS",
        type: .phaseS,
        name: "Phase (S)",
        symbol: "S",
        subtitle: "90° Phase Shift",
        matrix2x2: Matrix2x2(
            m00: .one,  m01: .zero,
            m10: .zero, m11: .i
        ),
        latexFormula: "S = \\begin{bmatrix} 1 & 0 \\\\ 0 & i \\end{bmatrix}",
        matrixString: "[ 1  0\n  0  i ]",
        pedagogicalExplanation: "Applies a +90° (π/2) phase rotation to |1⟩. Two S gates equal one Pauli-Z gate.",
        blochEffect: "90° counter-clockwise rotation around the Z-axis.",
        truthTableDescription: "|0⟩ → |0⟩\n|1⟩ → i|1⟩",
        badgeColorHex: "#9B51E0"
    )

    /// T Gate (π/8 Gate = √S)
    public static let phaseT = QuantumGate(
        id: "phaseT",
        type: .phaseT,
        name: "T Gate",
        symbol: "T",
        subtitle: "45° Phase Shift",
        matrix2x2: Matrix2x2(
            m00: .one,  m01: .zero,
            m10: .zero, m11: ComplexNumber.fromPolar(r: 1.0, theta: Double.pi / 4.0)
        ),
        latexFormula: "T = \\begin{bmatrix} 1 & 0 \\\\ 0 & e^{i\\pi/4} \\end{bmatrix}",
        matrixString: "[ 1         0       \n  0  (1+i)/√2 ]",
        pedagogicalExplanation: "Applies a +45° (π/4) phase rotation to |1⟩. Two T gates equal an S gate. Essential for universal quantum fault tolerance.",
        blochEffect: "45° rotation around the Z-axis.",
        truthTableDescription: "|0⟩ → |0⟩\n|1⟩ → e^{iπ/4}|1⟩",
        badgeColorHex: "#BB6BD9"
    )

    // MARK: - Multi-Qubit Gates

    /// CNOT (Controlled-NOT / CX)
    public static let cnot = QuantumGate(
        id: "cnot",
        type: .cnot,
        name: "CNOT",
        symbol: "CX",
        subtitle: "Controlled-NOT / Entangler",
        matrix2x2: nil,
        latexFormula: "CNOT = \\begin{bmatrix} 1 & 0 & 0 & 0 \\\\ 0 & 1 & 0 & 0 \\\\ 0 & 0 & 0 & 1 \\\\ 0 & 0 & 1 & 0 \\end{bmatrix}",
        matrixString: "[ 1 0 0 0\n  0 1 0 0\n  0 0 0 1\n  0 0 1 0 ]",
        pedagogicalExplanation: "Flips the target qubit if and only if the control qubit is |1⟩. Combined with Hadamard, it creates quantum entanglement (Bell states).",
        blochEffect: "Creates 2-qubit entanglement. When entangled, individual qubits move to the center of the sphere.",
        truthTableDescription: "|00⟩ → |00⟩\n|01⟩ → |01⟩\n|10⟩ → |11⟩\n|11⟩ → |10⟩",
        badgeColorHex: "#00F5D4"
    )

    /// SWAP Gate
    public static let swap = QuantumGate(
        id: "swap",
        type: .swap,
        name: "SWAP",
        symbol: "SWAP",
        subtitle: "Exchanges Two Qubits",
        matrix2x2: nil,
        latexFormula: "SWAP = \\begin{bmatrix} 1 & 0 & 0 & 0 \\\\ 0 & 0 & 1 & 0 \\\\ 0 & 1 & 0 & 0 \\\\ 0 & 0 & 0 & 1 \\end{bmatrix}",
        matrixString: "[ 1 0 0 0\n  0 0 1 0\n  0 1 0 0\n  0 0 0 1 ]",
        pedagogicalExplanation: "Exchanges the quantum states of two qubits: |q0 q1⟩ becomes |q1 q0⟩.",
        blochEffect: "Swaps the state vectors of the two selected qubits.",
        truthTableDescription: "|00⟩ → |00⟩\n|01⟩ → |10⟩\n|10⟩ → |01⟩\n|11⟩ → |11⟩",
        badgeColorHex: "#F72585"
    )

    /// Controlled-Z (CZ)
    public static let cz = QuantumGate(
        id: "cz",
        type: .cz,
        name: "CZ",
        symbol: "CZ",
        subtitle: "Controlled Phase Flip",
        matrix2x2: nil,
        latexFormula: "CZ = \\begin{bmatrix} 1 & 0 & 0 & 0 \\\\ 0 & 1 & 0 & 0 \\\\ 0 & 0 & 1 & 0 \\\\ 0 & 0 & 0 & -1 \\end{bmatrix}",
        matrixString: "[ 1 0 0  0\n  0 1 0  0\n  0 0 1  0\n  0 0 0 -1 ]",
        pedagogicalExplanation: "Flips the phase of the target qubit only when both control and target qubits are |1⟩.",
        blochEffect: "Controlled Z rotation on target qubit.",
        truthTableDescription: "|00⟩ → |00⟩\n|01⟩ → |01⟩\n|10⟩ → |10⟩\n|11⟩ → -|11⟩",
        badgeColorHex: "#7209B7"
    )

    // MARK: - Parameterized Rotations

    public static func rotationX(theta: Double) -> QuantumGate {
        let half = theta / 2.0
        return QuantumGate(
            id: "rx_\(Int(theta * 100))",
            type: .rx,
            name: "Rx(\(String(format: "%.2f", theta)))",
            symbol: "Rx",
            subtitle: "X-Axis Rotation",
            matrix2x2: Matrix2x2(
                m00: ComplexNumber(real: cos(half), imaginary: 0),
                m01: ComplexNumber(real: 0, imaginary: -sin(half)),
                m10: ComplexNumber(real: 0, imaginary: -sin(half)),
                m11: ComplexNumber(real: cos(half), imaginary: 0)
            ),
            latexFormula: "R_x(\\theta) = \\cos(\\theta/2)I - i\\sin(\\theta/2)X",
            matrixString: "[ cos(θ/2)   -i sin(θ/2)\n -i sin(θ/2)    cos(θ/2) ]",
            pedagogicalExplanation: "Rotates the state vector on the Bloch sphere by angle θ around the X-axis.",
            blochEffect: "Continuous rotation around the X-axis by \(String(format: "%.1f°", theta * 180 / .pi)).",
            badgeColorHex: "#FF9E00"
        )
    }

    public static func rotationY(theta: Double) -> QuantumGate {
        let half = theta / 2.0
        return QuantumGate(
            id: "ry_\(Int(theta * 100))",
            type: .ry,
            name: "Ry(\(String(format: "%.2f", theta)))",
            symbol: "Ry",
            subtitle: "Y-Axis Rotation",
            matrix2x2: Matrix2x2(
                m00: ComplexNumber(real: cos(half), imaginary: 0),
                m01: ComplexNumber(real: -sin(half), imaginary: 0),
                m10: ComplexNumber(real: sin(half), imaginary: 0),
                m11: ComplexNumber(real: cos(half), imaginary: 0)
            ),
            latexFormula: "R_y(\\theta) = \\cos(\\theta/2)I - i\\sin(\\theta/2)Y",
            matrixString: "[ cos(θ/2)  -sin(θ/2)\n  sin(θ/2)   cos(θ/2) ]",
            pedagogicalExplanation: "Rotates the state vector on the Bloch sphere by angle θ around the Y-axis.",
            blochEffect: "Continuous rotation around the Y-axis by \(String(format: "%.1f°", theta * 180 / .pi)).",
            badgeColorHex: "#FFB703"
        )
    }

    public static func rotationZ(theta: Double) -> QuantumGate {
        let half = theta / 2.0
        return QuantumGate(
            id: "rz_\(Int(theta * 100))",
            type: .rz,
            name: "Rz(\(String(format: "%.2f", theta)))",
            symbol: "Rz",
            subtitle: "Z-Axis Rotation",
            matrix2x2: Matrix2x2(
                m00: ComplexNumber.fromPolar(r: 1.0, theta: -half),
                m01: .zero,
                m10: .zero,
                m11: ComplexNumber.fromPolar(r: 1.0, theta: half)
            ),
            latexFormula: "R_z(\\theta) = \\cos(\\theta/2)I - i\\sin(\\theta/2)Z",
            matrixString: "[ e^{-iθ/2}      0     \n     0       e^{iθ/2} ]",
            pedagogicalExplanation: "Rotates the state vector on the Bloch sphere by angle θ around the Z-axis.",
            blochEffect: "Continuous rotation around the Z-axis by \(String(format: "%.1f°", theta * 180 / .pi)).",
            badgeColorHex: "#E0AAFF"
        )
    }

    // MARK: - Toolboxes

    public static let coreGates: [QuantumGate] = [
        .hadamard,
        .pauliX,
        .pauliY,
        .pauliZ,
        .phaseS,
        .phaseT,
        .cnot,
        .swap
    ]

    public static let allAvailableGates: [QuantumGate] = [
        .hadamard,
        .pauliX,
        .pauliY,
        .pauliZ,
        .phaseS,
        .phaseT,
        .cnot,
        .swap,
        .cz
    ]

    public static let primaryGates: [QuantumGate] = coreGates
}
