import Foundation

/// Represents an instantiated gate placed at a specific time step and wire in the quantum circuit.
public struct CircuitGateInstance: Identifiable, Equatable, Hashable, Sendable {
    public let id: UUID
    public var gate: QuantumGate
    public var targetQubit: Int
    public var controlQubit: Int?
    public var secondQubit: Int?
    public var timeStep: Int
    public var parameter: Double?

    public init(
        id: UUID = UUID(),
        gate: QuantumGate,
        targetQubit: Int,
        controlQubit: Int? = nil,
        secondQubit: Int? = nil,
        timeStep: Int,
        parameter: Double? = nil
    ) {
        self.id = id
        self.gate = gate
        self.targetQubit = targetQubit
        self.controlQubit = controlQubit
        self.secondQubit = secondQubit
        self.timeStep = timeStep
        self.parameter = parameter
    }

    /// User-friendly label for the gate operation
    public var displayLabel: String {
        switch gate.type {
        case .cnot:
            if let c = controlQubit {
                return "CNOT (q\(c) → q\(targetQubit))"
            }
            return "CNOT"
        case .swap:
            if let s = secondQubit {
                return "SWAP (q\(targetQubit) ↔ q\(s))"
            }
            return "SWAP"
        case .cz:
            if let c = controlQubit {
                return "CZ (q\(c) & q\(targetQubit))"
            }
            return "CZ"
        default:
            return "\(gate.name) on q\(targetQubit)"
        }
    }

    /// All qubits touched by this gate instance
    public var involvedQubits: [Int] {
        var list = [targetQubit]
        if let c = controlQubit, !list.contains(c) { list.append(c) }
        if let s = secondQubit, !list.contains(s) { list.append(s) }
        return list.sorted()
    }
}
