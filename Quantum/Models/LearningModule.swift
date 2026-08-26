import Foundation

/// Represents a learning curriculum module in the Quantum Learning App
public struct LearningModule: Identifiable, Equatable, Sendable {
    public let id: String
    public let order: Int
    public let title: String
    public let subtitle: String
    public let iconName: String
    public let concepts: [Concept]
    public let status: ModuleStatus

    public enum ModuleStatus: String, Equatable, Sendable {
        case available
        case upcoming
        case locked
    }

    public init(
        id: String,
        order: Int,
        title: String,
        subtitle: String,
        iconName: String,
        concepts: [Concept],
        status: ModuleStatus
    ) {
        self.id = id
        self.order = order
        self.title = title
        self.subtitle = subtitle
        self.iconName = iconName
        self.concepts = concepts
        self.status = status
    }

    // MARK: - Curriculum Roadmap

    /// Active Module 1: Key Concepts
    public static let keyConcepts = LearningModule(
        id: "key-concepts",
        order: 1,
        title: "Key Concepts",
        subtitle: "Qubit, Superposition, Measurement & Entanglement",
        iconName: "atom",
        concepts: Concept.allConcepts,
        status: .available
    )

    /// Future Modules (Architecture Ready)
    public static let quantumGates = LearningModule(
        id: "quantum-gates",
        order: 2,
        title: "Quantum Gates",
        subtitle: "Unitary Rotations, Phase Shifts & Multi-Qubit Gates",
        iconName: "square.grid.2x2",
        concepts: [],
        status: .upcoming
    )

    public static let circuitBuilder = LearningModule(
        id: "circuit-builder",
        order: 3,
        title: "Circuit Builder",
        subtitle: "Interactive 8-Qubit Quantum Circuit Simulator",
        iconName: "point.3.filled.connected.trianglepath.dotted",
        concepts: [],
        status: .upcoming
    )

    public static let algorithms = LearningModule(
        id: "algorithms",
        order: 4,
        title: "Quantum Algorithms",
        subtitle: "Deutsch-Jozsa, Grover Search & Quantum Fourier Transform",
        iconName: "function",
        concepts: [],
        status: .upcoming
    )

    public static let qml = LearningModule(
        id: "qml",
        order: 5,
        title: "Quantum ML",
        subtitle: "Variational Quantum Eigensolver & Quantum Neural Networks",
        iconName: "cpu",
        concepts: [],
        status: .upcoming
    )

    public static let allModules: [LearningModule] = [
        .keyConcepts,
        .quantumGates,
        .circuitBuilder,
        .algorithms,
        .qml
    ]
}
