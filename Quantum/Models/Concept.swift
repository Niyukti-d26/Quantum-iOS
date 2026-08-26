import Foundation

/// Represents an individual quantum concept within the Key Concepts module
public struct Concept: Identifiable, Equatable, Hashable, Sendable {
    public let id: String
    public let order: Int
    public let title: String
    public let subtitle: String
    public let iconName: String
    public let badgeColorHex: String
    public let summary: String
    public let theoryMarkdown: String
    public let aiAnalogyTitle: String
    public let aiAnalogyBody: String
    public let classicalComparison: (classical: String, quantum: String)
    public let keyFormulas: [String]
    public let guidedSteps: [GuidedStep]
    public let isInteractiveSupported: Bool

    public init(
        id: String,
        order: Int,
        title: String,
        subtitle: String,
        iconName: String,
        badgeColorHex: String,
        summary: String,
        theoryMarkdown: String,
        aiAnalogyTitle: String,
        aiAnalogyBody: String,
        classicalComparison: (classical: String, quantum: String),
        keyFormulas: [String],
        guidedSteps: [GuidedStep],
        isInteractiveSupported: Bool = true
    ) {
        self.id = id
        self.order = order
        self.title = title
        self.subtitle = subtitle
        self.iconName = iconName
        self.badgeColorHex = badgeColorHex
        self.summary = summary
        self.theoryMarkdown = theoryMarkdown
        self.aiAnalogyTitle = aiAnalogyTitle
        self.aiAnalogyBody = aiAnalogyBody
        self.classicalComparison = classicalComparison
        self.keyFormulas = keyFormulas
        self.guidedSteps = guidedSteps
        self.isInteractiveSupported = isInteractiveSupported
    }

    public static func == (lhs: Concept, rhs: Concept) -> Bool {
        return lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    // MARK: - All Module 1 Concepts

    public static let qubit = Concept(
        id: "qubit",
        order: 1,
        title: "Qubit",
        subtitle: "The Fundamental Quantum Unit",
        iconName: "atom",
        badgeColorHex: "#00F0FF",
        summary: "Unlike a classical bit that is strictly 0 or 1, a qubit lives on a continuous 3D sphere of quantum possibilities.",
        theoryMarkdown: """
        ### What is a Classical Bit?
        In classical computers (like your phone or laptop), information is stored in **bits**. A bit is like a tiny light switch that is either **0 (OFF)** or **1 (ON)**.

        ### What Makes a Qubit Different?
        A **qubit** (quantum bit) is the fundamental building block of quantum computing. A qubit can be in state **|0⟩**, state **|1⟩**, or any continuous quantum linear combination of both.

        ### Quantum Notation: Dirac Bra-Ket
        Physicists write quantum states inside ket brackets: **|ψ⟩**.
        - **|0⟩** represents the standard ground state (North pole of the Bloch Sphere).
        - **|1⟩** represents the excited state (South pole of the Bloch Sphere).

        ### The General Qubit Equation
        A single qubit's state is written as:
        **|ψ⟩ = α|0⟩ + β|1⟩**

        Here, **α** and **β** are complex probability amplitudes. The laws of quantum mechanics require:
        **|α|² + |β|² = 1**
        """,
        aiAnalogyTitle: "The Light Switch vs. The Globe",
        aiAnalogyBody: "A classical bit is like a switch that can only click between the North and South poles. A qubit is like having a private plane that can fly and land at *any point on the entire surface of the globe*.",
        classicalComparison: (
            classical: "Discrete state: strictly 0 OR 1 at all times.",
            quantum: "Continuous state: α|0⟩ + β|1⟩ living on the surface of the Bloch Sphere."
        ),
        keyFormulas: [
            "|ψ⟩ = α|0⟩ + β|1⟩",
            "|α|² + |β|² = 1",
            "P(0) = |α|², P(1) = |β|²"
        ],
        guidedSteps: [
            GuidedStep(
                id: 1,
                title: "Examine Ground State |0⟩",
                instruction: "Notice the state vector pointing straight UP to the North Pole. This is the |0⟩ state.",
                targetActionType: .observeState,
                successMessage: "Great! At the North Pole, P(0) = 100% and P(1) = 0%."
            ),
            GuidedStep(
                id: 2,
                title: "Apply the Pauli-X Gate",
                instruction: "Tap the [ X ] button. The Pauli-X gate acts like a quantum NOT gate, flipping the qubit.",
                highlightGate: "X",
                expectedStateDirac: "|1⟩",
                targetActionType: .applyGate,
                successMessage: "Awesome! The state vector flipped 180° to the South Pole (|1⟩)."
            ),
            GuidedStep(
                id: 3,
                title: "Flip Back with [ X ]",
                instruction: "Tap [ X ] again to return to |0⟩.",
                highlightGate: "X",
                expectedStateDirac: "|0⟩",
                targetActionType: .applyGate,
                successMessage: "Perfect! X applied twice returns to the identity state (X² = I)."
            )
        ]
    )

    public static let superposition = Concept(
        id: "superposition",
        order: 2,
        title: "Superposition",
        subtitle: "Existing in Multiple States Simultaneously",
        iconName: "waveform.path.ecg",
        badgeColorHex: "#A855F7",
        summary: "Superposition allows a quantum computer to explore exponential combinations of solutions at the same time.",
        theoryMarkdown: """
        ### What is Superposition?
        In classical physics, an object must have definite properties at all times. In quantum physics, a system can exist in a linear superposition of multiple basis states simultaneously.

        ### The Hadamard Gate (H)
        The **Hadamard (H)** gate is the gateway to quantum speedup. When applied to the ground state **|0⟩**, it creates an equal superposition:
        **|ψ⟩ = (|0⟩ + |1⟩) / √2**

        ### Equal Probabilities
        When measured, an equal superposition yields:
        - **P(0) = |1/√2|² = 1/2 = 50%**
        - **P(1) = |1/√2|² = 1/2 = 50%**

        ### Quantum Interference
        Superposition is not merely random classical ignorance! Applying Hadamard twice (**H² = I**) produces constructive interference on **|0⟩** and destructive interference on **|1⟩**, returning the state exactly to **|0⟩**!
        """,
        aiAnalogyTitle: "The Spinning Coin Analogy",
        aiAnalogyBody: "Imagine a coin lying on a table—it is firmly Heads OR Tails. But when you spin it vigorously, while in motion it is a dynamic blur of *both Heads and Tails*. In quantum computing, the Hadamard gate starts the spin!",
        classicalComparison: (
            classical: "Must be Heads or Tails; one state at a time.",
            quantum: "A coherent linear wave blend of |0⟩ and |1⟩ before measurement."
        ),
        keyFormulas: [
            "H|0⟩ = (|0⟩ + |1⟩)/√2 = |+⟩",
            "H|1⟩ = (|0⟩ - |1⟩)/√2 = |-⟩",
            "H² = I (Self-Inverse Transformation)"
        ],
        guidedSteps: [
            GuidedStep(
                id: 1,
                title: "Start with Qubit in |0⟩",
                instruction: "Ensure the qubit starts in the ground state |0⟩ at the North Pole.",
                targetActionType: .observeState,
                successMessage: "Qubit is at |0⟩ with 100% probability of 0."
            ),
            GuidedStep(
                id: 2,
                title: "Apply Hadamard Gate [ H ]",
                instruction: "Tap [ H ] to create equal superposition.",
                highlightGate: "H",
                expectedStateDirac: "(|0⟩ + |1⟩)/√2",
                targetActionType: .applyGate,
                successMessage: "Spectacular! The state vector rotated 90° onto the Equator (+X axis)."
            ),
            GuidedStep(
                id: 3,
                title: "Verify 50% / 50% Probabilities",
                instruction: "Look at the Probability Gauge below the 3D sphere. Both |0⟩ and |1⟩ show 50%.",
                targetActionType: .observeState,
                successMessage: "The qubit has equal chances of collapsing into 0 or 1 upon measurement."
            ),
            GuidedStep(
                id: 4,
                title: "Measure the Superposition",
                instruction: "Tap [ Measure ] to force nature to collapse the superposition.",
                targetActionType: .performMeasurement,
                successMessage: "Observed quantum wavefunction collapse! The vector snapped to a single basis state."
            )
        ]
    )

    public static let measurement = Concept(
        id: "measurement",
        order: 3,
        title: "Measurement",
        subtitle: "Wavefunction Collapse & Born's Rule",
        iconName: "scope",
        badgeColorHex: "#EC4899",
        summary: "Observing a quantum system irrevocably collapses its delicate superposition into a classical 0 or 1.",
        theoryMarkdown: """
        ### The Measurement Problem
        In quantum mechanics, measurement is not passive observation. The act of measuring actively **alters** the state of the quantum system.

        ### Wavefunction Collapse
        Before measurement, a qubit can exist in a superposition:
        **|ψ⟩ = α|0⟩ + β|1⟩**

        When we measure the qubit with respect to the standard computational basis:
        1. The qubit instantaneously **collapses** to either **|0⟩** or **|1⟩**.
        2. All superposition and relative phase information is lost.

        ### Born's Rule
        German physicist Max Born discovered that probabilities are determined by the squared magnitudes of the complex amplitudes:
        - **Probability of 0: P(0) = |α|²**
        - **Probability of 1: P(1) = |β|²**

        ### Irreversibility
        Once collapsed, immediately measuring the qubit again will yield the exact same result with 100% certainty, unless another quantum gate is applied.
        """,
        aiAnalogyTitle: "Slapping the Spinning Coin",
        aiAnalogyBody: "When a spinning coin is spinning in mid-air, it has potential for both outcomes. The moment you slap your hand down on it, you force it to settle into a definite state: either Heads or Tails. That slap is quantum measurement.",
        classicalComparison: (
            classical: "Measuring a value reveals what was already there without altering it.",
            quantum: "Measuring forces the wavefunction to collapse into an eigenstate."
        ),
        keyFormulas: [
            "P(0) = |⟨0|ψ⟩|² = |α|²",
            "P(1) = |⟨1|ψ⟩|² = |β|²",
            "|ψ⟩_after ∈ {|0⟩, |1⟩}"
        ],
        guidedSteps: [
            GuidedStep(
                id: 1,
                title: "Prepare Superposition with [ H ]",
                instruction: "Tap [ H ] to place the qubit into an equal superposition.",
                highlightGate: "H",
                expectedStateDirac: "(|0⟩ + |1⟩)/√2",
                targetActionType: .applyGate,
                successMessage: "Superposition ready: 50% chance of 0, 50% chance of 1."
            ),
            GuidedStep(
                id: 2,
                title: "Execute Measurement",
                instruction: "Tap [ Measure ] to collapse the quantum state.",
                targetActionType: .performMeasurement,
                successMessage: "Wavefunction collapsed! Look at the banner to see which state was chosen."
            ),
            GuidedStep(
                id: 3,
                title: "Test State Collapse Repeatability",
                instruction: "Tap [ Measure ] again without applying any gates.",
                targetActionType: .performMeasurement,
                successMessage: "Notice it yielded the same result! Once collapsed, subsequent measurements are deterministic."
            )
        ]
    )

    public static let entanglement = Concept(
        id: "entanglement",
        order: 4,
        title: "Entanglement",
        subtitle: "Spooky Action at a Distance",
        iconName: "link",
        badgeColorHex: "#3B82F6",
        summary: "Two qubits can be linked so intimately that the state of one instantly dictates the state of the other.",
        theoryMarkdown: """
        ### What is Quantum Entanglement?
        Entanglement occurs when a pair or group of qubits cannot be described independently of each other, regardless of the physical distance separating them.

        ### The Bell State |Φ⁺⟩
        The most famous entangled state is the maximally entangled Bell pair:
        **|Φ⁺⟩ = (|00⟩ + |11⟩) / √2**

        In this state:
        - Neither qubit has a definite individual state.
        - If Alice measures Qubit A and gets **|0⟩**, Bob will measure Qubit B and get **|0⟩** with 100% certainty.
        - If Alice gets **|1⟩**, Bob gets **|1⟩**.

        ### Einstein's EPR Paradox
        Albert Einstein famously called this phenomenon **"spooky action at a distance"**. Bell's Theorem proved experimentally that nature is non-local and entanglement is real!
        """,
        aiAnalogyTitle: "The Magic Connected Dice",
        aiAnalogyBody: "Imagine you have two magical 6-sided dice. You keep one in New York and send the other to Tokyo. When you roll your die, it shows a random number—say 4. In Tokyo, the other die magically lands on 4 at the exact same instant, every single time.",
        classicalComparison: (
            classical: "Two independent objects have separate individual states.",
            quantum: "Entangled states cannot be factored into single-qubit states (tensor non-separability)."
        ),
        keyFormulas: [
            "|Φ⁺⟩ = (|00⟩ + |11⟩)/√2",
            "|Ψ⁺⟩ = (|01⟩ + |10⟩)/√2",
            "CNOT(H ⊗ I)|00⟩ = |Φ⁺⟩"
        ],
        guidedSteps: [
            GuidedStep(
                id: 1,
                title: "Explore Bell State Theory",
                instruction: "Review the Bell state equation |Φ⁺⟩ = (|00⟩ + |11⟩)/√2.",
                targetActionType: .readTheory,
                successMessage: "Great foundation! Notice how measuring one qubit immediately collapses both."
            )
        ]
    )

    public static let quantumTeleportation = Concept(
        id: "teleportation",
        order: 5,
        title: "Quantum Teleportation",
        subtitle: "Transmitting Quantum Information Instantly",
        iconName: "bolt.horizontal.circle",
        badgeColorHex: "#10B981",
        summary: "Using a shared entangled pair and two classical bits, an exact quantum state can be reconstructed anywhere in the universe.",
        theoryMarkdown: """
        ### What is Quantum Teleportation?
        Quantum teleportation is a protocol to transmit an unknown quantum state **|ψ⟩** from a sender (Alice) to a receiver (Bob) without transmitting the physical qubit itself.

        ### Protocol Ingredients:
        1. **One unknown qubit |ψ⟩ = α|0⟩ + β|1⟩** (to be transmitted)
        2. **One shared entangled Bell pair** between Alice and Bob
        3. **Two classical bits** sent over conventional channels

        ### Why Classical Communication is Required
        Teleportation does NOT allow faster-than-light communication because Bob cannot reconstruct the state until he receives the 2 classical bits from Alice!

        ### The No-Cloning Theorem
        Quantum states cannot be duplicated. During teleportation, Alice's original state is destroyed by measurement, ensuring the No-Cloning Theorem is preserved.
        """,
        aiAnalogyTitle: "The Quantum Fax Machine",
        aiAnalogyBody: "Instead of scanning and printing a copy (which quantum physics forbids), the quantum teleportation protocol uses a pre-shared entangled link to read the quantum differences, sends 2 text message hints, and shapes Bob's qubit into the exact original state.",
        classicalComparison: (
            classical: "Copying files endlessly without altering the source.",
            quantum: "Destroying the source state upon transmission to reconstruct it at the destination."
        ),
        keyFormulas: [
            "Input: |ψ⟩ ⊗ |Φ⁺⟩",
            "Alice's Bell measurement → 2 Classical Bits",
            "Bob applies X^m2 Z^m1 to reconstruct |ψ⟩"
        ],
        guidedSteps: [
            GuidedStep(
                id: 1,
                title: "Understand the Protocol Flow",
                instruction: "Review the 3-qubit teleportation circuit and protocol steps.",
                targetActionType: .readTheory,
                successMessage: "You have mastered the foundations of Quantum Teleportation!"
            )
        ]
    )

    public static let allConcepts: [Concept] = [
        .qubit,
        .superposition,
        .measurement,
        .entanglement,
        .quantumTeleportation
    ]
}
