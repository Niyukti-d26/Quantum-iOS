import Foundation

/// Result of evaluating the entire circuit step-by-step
public struct CircuitSimulationResult: Sendable {
    public let states: [QuantumStateVector] // count = timeSteps + 1
    public let transitions: [StepTransition]
    public let finalState: QuantumStateVector

    public init(states: [QuantumStateVector], transitions: [StepTransition]) {
        self.states = states
        self.transitions = transitions
        self.finalState = states.last ?? QuantumStateVector.groundState(numQubits: 1)
    }
}

/// Represents an editable quantum circuit with 1 to 8 qubits, multiple time steps, and full simulation capabilities.
public struct QuantumCircuit: Equatable, Sendable {
    public var numQubits: Int {
        didSet {
            numQubits = min(8, max(1, numQubits))
            // Remove gates on qubits that no longer exist
            gates.removeAll { gate in
                gate.targetQubit >= numQubits ||
                (gate.controlQubit != nil && gate.controlQubit! >= numQubits) ||
                (gate.secondQubit != nil && gate.secondQubit! >= numQubits)
            }
        }
    }
    public var maxTimeSteps: Int
    public var gates: [CircuitGateInstance]

    public init(numQubits: Int = 2, maxTimeSteps: Int = 8, gates: [CircuitGateInstance] = []) {
        self.numQubits = min(8, max(1, numQubits))
        self.maxTimeSteps = max(4, maxTimeSteps)
        self.gates = gates
    }

    // MARK: - Gate Management

    /// Adds or replaces a gate at (targetQubit, timeStep)
    public mutating func addGate(_ gate: QuantumGate, atQubit targetQubit: Int, timeStep: Int, controlQubit: Int? = nil, secondQubit: Int? = nil, parameter: Double? = nil) {
        precondition(targetQubit < numQubits)

        // Clear existing gate at that exact qubit & timeStep
        gates.removeAll { $0.timeStep == timeStep && $0.targetQubit == targetQubit }
        if let ctrl = controlQubit {
            gates.removeAll { $0.timeStep == timeStep && $0.targetQubit == ctrl }
        }
        if let sec = secondQubit {
            gates.removeAll { $0.timeStep == timeStep && $0.targetQubit == sec }
        }

        let instance = CircuitGateInstance(
            gate: gate,
            targetQubit: targetQubit,
            controlQubit: controlQubit,
            secondQubit: secondQubit,
            timeStep: timeStep,
            parameter: parameter
        )
        gates.append(instance)

        // Expand time steps if needed
        if timeStep >= maxTimeSteps {
            maxTimeSteps = timeStep + 2
        }
    }

    /// Removes gate with matching ID
    public mutating func removeGate(id: UUID) {
        gates.removeAll { $0.id == id }
    }

    /// Removes gate at specific grid coordinate
    public mutating func removeGate(atQubit qubit: Int, timeStep: Int) {
        gates.removeAll { inst in
            inst.timeStep == timeStep && (inst.targetQubit == qubit || inst.controlQubit == qubit || inst.secondQubit == qubit)
        }
    }

    /// Moves a gate instance to a new position
    public mutating func moveGate(id: UUID, toQubit: Int, toTimeStep: Int) {
        guard let index = gates.firstIndex(where: { $0.id == id }) else { return }
        var gate = gates[index]
        gates.remove(at: index)

        // Adjust controls if multi-qubit
        if gate.gate.type == .cnot || gate.gate.type == .cz {
            if let c = gate.controlQubit, c == toQubit {
                gate.controlQubit = (toQubit == 0) ? min(numQubits - 1, 1) : 0
            }
        } else if gate.gate.type == .swap {
            if let s = gate.secondQubit, s == toQubit {
                gate.secondQubit = (toQubit == 0) ? min(numQubits - 1, 1) : 0
            }
        }

        gate.targetQubit = toQubit
        gate.timeStep = toTimeStep
        gates.append(gate)
    }

    /// Clears all gates in the circuit
    public mutating func clear() {
        gates.removeAll()
    }

    // MARK: - Simulation

    /// Evaluates the circuit step by step and returns all intermediate states and transition diagnostics
    public func simulate() -> CircuitSimulationResult {
        var current = QuantumStateVector.groundState(numQubits: numQubits)
        var stateHistory: [QuantumStateVector] = [current]
        var transitions: [StepTransition] = []

        // Find maximum active step
        let highestStep = gates.map(\.timeStep).max() ?? 0
        let totalStepsToSimulate = max(highestStep + 1, 1)

        for step in 0..<totalStepsToSimulate {
            // Find all gates at this time step
            let stepGates = gates.filter { $0.timeStep == step }

            if stepGates.isEmpty {
                // No gate at this step; state persists
                stateHistory.append(current)
                transitions.append(StepTransition(
                    stepIndex: step,
                    beforeState: current,
                    gateInstance: nil,
                    afterState: current
                ))
            } else {
                var stepState = current
                var primaryGate: CircuitGateInstance? = nil

                for gateInst in stepGates {
                    primaryGate = gateInst
                    stepState = applyGateInstance(gateInst, to: stepState)
                }

                transitions.append(StepTransition(
                    stepIndex: step,
                    beforeState: current,
                    gateInstance: primaryGate,
                    afterState: stepState
                ))

                current = stepState
                stateHistory.append(current)
            }
        }

        return CircuitSimulationResult(states: stateHistory, transitions: transitions)
    }

    private func applyGateInstance(_ inst: CircuitGateInstance, to state: QuantumStateVector) -> QuantumStateVector {
        switch inst.gate.type {
        case .hadamard, .pauliX, .pauliY, .pauliZ, .phaseS, .phaseT:
            return state.applying(gate: inst.gate, targetQubit: inst.targetQubit)

        case .rx:
            let theta = inst.parameter ?? (.pi / 2.0)
            let g = QuantumGate.rotationX(theta: theta)
            return state.applying(gate: g, targetQubit: inst.targetQubit)

        case .ry:
            let theta = inst.parameter ?? (.pi / 2.0)
            let g = QuantumGate.rotationY(theta: theta)
            return state.applying(gate: g, targetQubit: inst.targetQubit)

        case .rz:
            let theta = inst.parameter ?? (.pi / 2.0)
            let g = QuantumGate.rotationZ(theta: theta)
            return state.applying(gate: g, targetQubit: inst.targetQubit)

        case .cnot:
            let c = inst.controlQubit ?? ((inst.targetQubit == 0) ? 1 : 0)
            return state.applyingCNOT(control: c, target: inst.targetQubit)

        case .swap:
            let s = inst.secondQubit ?? ((inst.targetQubit == 0) ? 1 : 0)
            return state.applyingSWAP(qubitA: inst.targetQubit, qubitB: s)

        case .cz:
            let c = inst.controlQubit ?? ((inst.targetQubit == 0) ? 1 : 0)
            return state.applyingCZ(control: c, target: inst.targetQubit)

        case .barrier, .measure:
            return state
        }
    }

    // MARK: - Algorithm Presets Library

    public static let presetBellState: QuantumCircuit = {
        var c = QuantumCircuit(numQubits: 2, maxTimeSteps: 4)
        c.addGate(.hadamard, atQubit: 0, timeStep: 0)
        c.addGate(.cnot, atQubit: 1, timeStep: 1, controlQubit: 0)
        return c
    }()

    public static let presetSuperposition: QuantumCircuit = {
        var c = QuantumCircuit(numQubits: 1, maxTimeSteps: 3)
        c.addGate(.hadamard, atQubit: 0, timeStep: 0)
        return c
    }()

    public static let presetPhaseInterference: QuantumCircuit = {
        var c = QuantumCircuit(numQubits: 1, maxTimeSteps: 4)
        c.addGate(.hadamard, atQubit: 0, timeStep: 0)
        c.addGate(.pauliZ, atQubit: 0, timeStep: 1)
        c.addGate(.hadamard, atQubit: 0, timeStep: 2)
        return c
    }()

    public static let presetGHZState: QuantumCircuit = {
        var c = QuantumCircuit(numQubits: 3, maxTimeSteps: 5)
        c.addGate(.hadamard, atQubit: 0, timeStep: 0)
        c.addGate(.cnot, atQubit: 1, timeStep: 1, controlQubit: 0)
        c.addGate(.cnot, atQubit: 2, timeStep: 2, controlQubit: 1)
        return c
    }()

    public static let presetQuantumTeleportation: QuantumCircuit = {
        var c = QuantumCircuit(numQubits: 3, maxTimeSteps: 6)
        // Prepare arbitrary state on q0: H + S
        c.addGate(.hadamard, atQubit: 0, timeStep: 0)
        c.addGate(.phaseS, atQubit: 0, timeStep: 1)

        // Create Bell pair on q1, q2
        c.addGate(.hadamard, atQubit: 1, timeStep: 0)
        c.addGate(.cnot, atQubit: 2, timeStep: 1, controlQubit: 1)

        // Bell measurement on q0, q1
        c.addGate(.cnot, atQubit: 1, timeStep: 2, controlQubit: 0)
        c.addGate(.hadamard, atQubit: 0, timeStep: 3)

        // Conditional corrections to q2 (teleported state)
        c.addGate(.cnot, atQubit: 2, timeStep: 4, controlQubit: 1)
        c.addGate(.cz, atQubit: 2, timeStep: 5, controlQubit: 0)
        return c
    }()

    public static let presetSuperdenseCoding: QuantumCircuit = {
        var c = QuantumCircuit(numQubits: 2, maxTimeSteps: 5)
        // Step 0-1: Create shared Bell state
        c.addGate(.hadamard, atQubit: 0, timeStep: 0)
        c.addGate(.cnot, atQubit: 1, timeStep: 1, controlQubit: 0)

        // Step 2: Alice encodes '11' with Z then X on qubit 0
        c.addGate(.pauliZ, atQubit: 0, timeStep: 2)
        c.addGate(.pauliX, atQubit: 0, timeStep: 3)

        // Step 3: Bob decodes Bell state
        c.addGate(.cnot, atQubit: 1, timeStep: 4, controlQubit: 0)
        return c
    }()

    public static let presetDeutschAlgorithm: QuantumCircuit = {
        var c = QuantumCircuit(numQubits: 2, maxTimeSteps: 5)
        // Prepare target q1 in |1⟩ then Hadamard both
        c.addGate(.pauliX, atQubit: 1, timeStep: 0)
        c.addGate(.hadamard, atQubit: 0, timeStep: 1)
        c.addGate(.hadamard, atQubit: 1, timeStep: 1)

        // Balanced Oracle f(x) = x (CNOT q0 -> q1)
        c.addGate(.cnot, atQubit: 1, timeStep: 2, controlQubit: 0)

        // Final Hadamard on q0 to detect balance
        c.addGate(.hadamard, atQubit: 0, timeStep: 3)
        return c
    }()

    public static let presetGroverSearch: QuantumCircuit = {
        var c = QuantumCircuit(numQubits: 2, maxTimeSteps: 6)
        // Equal superposition on 2 qubits
        c.addGate(.hadamard, atQubit: 0, timeStep: 0)
        c.addGate(.hadamard, atQubit: 1, timeStep: 0)

        // Oracle marking |11⟩ (CZ gate)
        c.addGate(.cz, atQubit: 1, timeStep: 1, controlQubit: 0)

        // Grover Diffusion Operator (H -> X -> CZ -> X -> H)
        c.addGate(.hadamard, atQubit: 0, timeStep: 2)
        c.addGate(.hadamard, atQubit: 1, timeStep: 2)
        c.addGate(.pauliX, atQubit: 0, timeStep: 3)
        c.addGate(.pauliX, atQubit: 1, timeStep: 3)
        c.addGate(.cz, atQubit: 1, timeStep: 4, controlQubit: 0)
        c.addGate(.pauliX, atQubit: 0, timeStep: 5)
        c.addGate(.pauliX, atQubit: 1, timeStep: 5)
        return c
    }()

    public static let presetQuantumFourierTransform: QuantumCircuit = {
        var c = QuantumCircuit(numQubits: 3, maxTimeSteps: 7)
        c.addGate(.hadamard, atQubit: 0, timeStep: 0)
        c.addGate(.phaseS, atQubit: 0, timeStep: 1) // controlled S simulation
        c.addGate(.phaseT, atQubit: 0, timeStep: 2)
        c.addGate(.hadamard, atQubit: 1, timeStep: 3)
        c.addGate(.phaseS, atQubit: 1, timeStep: 4)
        c.addGate(.hadamard, atQubit: 2, timeStep: 5)
        c.addGate(.swap, atQubit: 0, timeStep: 6, secondQubit: 2)
        return c
    }()
}
