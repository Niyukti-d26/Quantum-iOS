import Foundation

/// Represents a single basis state measurement probability and amplitude.
public struct BasisProbability: Identifiable, Equatable, Hashable, Sendable {
    public var id: Int { index }
    public let index: Int
    public let binaryString: String
    public let ketString: String
    public let amplitude: ComplexNumber
    public let probability: Double // |amplitude|² in range [0.0, 1.0]

    public var percentageString: String {
        return String(format: "%.1f%%", probability * 100.0)
    }
}

/// Represents the pure quantum state vector in 2^N dimensional complex Hilbert space:
/// |ψ⟩ = ∑ c_k |k⟩ for k ∈ [0, 2^N - 1], with ∑ |c_k|² = 1.
public struct QuantumStateVector: Equatable, Hashable, Sendable {
    public let numQubits: Int
    public let amplitudes: [ComplexNumber]

    public var dimension: Int {
        return 1 << numQubits
    }

    /// Initializes a state vector with specific amplitudes for N qubits.
    public init(numQubits: Int, amplitudes: [ComplexNumber]) {
        precondition(numQubits >= 1 && numQubits <= 8, "QuantumStateVector supports 1 to 8 qubits.")
        let expectedDim = 1 << numQubits
        precondition(amplitudes.count == expectedDim, "Amplitudes count (\(amplitudes.count)) must equal 2^\(numQubits) = \(expectedDim).")

        // Normalize if needed
        let totalProb = amplitudes.reduce(0.0) { $0 + $1.magnitudeSquared }
        if totalProb > 1e-12 && abs(totalProb - 1.0) > 1e-5 {
            let factor = 1.0 / sqrt(totalProb)
            self.numQubits = numQubits
            self.amplitudes = amplitudes.map { $0 * factor }
        } else {
            self.numQubits = numQubits
            self.amplitudes = amplitudes
        }
    }

    /// Initial ground state |00...0⟩
    public static func groundState(numQubits: Int) -> QuantumStateVector {
        let dim = 1 << numQubits
        var amps = [ComplexNumber](repeating: .zero, count: dim)
        amps[0] = .one
        return QuantumStateVector(numQubits: numQubits, amplitudes: amps)
    }

    /// Initial computational basis state |binary⟩
    public static func basisState(numQubits: Int, index: Int) -> QuantumStateVector {
        let dim = 1 << numQubits
        precondition(index >= 0 && index < dim, "Index out of range for \(numQubits) qubits.")
        var amps = [ComplexNumber](repeating: .zero, count: dim)
        amps[index] = .one
        return QuantumStateVector(numQubits: numQubits, amplitudes: amps)
    }

    // MARK: - Measurement Probabilities

    /// Returns list of all basis state probabilities
    public var probabilities: [BasisProbability] {
        let dim = dimension
        return (0..<dim).map { idx in
            let amp = amplitudes[idx]
            let prob = amp.magnitudeSquared
            let bin = formatBinary(index: idx, bits: numQubits)
            return BasisProbability(
                index: idx,
                binaryString: bin,
                ketString: "|\(bin)⟩",
                amplitude: amp,
                probability: prob
            )
        }
    }

    /// Returns only non-zero basis states (prob > 0.0001)
    public var nonZeroProbabilities: [BasisProbability] {
        return probabilities.filter { $0.probability > 1e-4 }
    }

    // MARK: - Single-Qubit Gate Application

    /// Applies a 2x2 unitary matrix to target qubit t (0 = top wire, numQubits - 1 = bottom wire)
    public func applying(matrix: Matrix2x2, targetQubit: Int) -> QuantumStateVector {
        precondition(targetQubit >= 0 && targetQubit < numQubits, "Target qubit out of bounds.")
        let dim = dimension
        var newAmps = amplitudes

        // Bit position: Qubit 0 is the most-significant bit (bit numQubits - 1 - targetQubit)
        let bitPos = numQubits - 1 - targetQubit
        let bitMask = 1 << bitPos

        let u00 = matrix.m00
        let u01 = matrix.m01
        let u10 = matrix.m10
        let u11 = matrix.m11

        for i in 0..<dim {
            if (i & bitMask) == 0 {
                let i0 = i
                let i1 = i | bitMask

                let a0 = amplitudes[i0]
                let a1 = amplitudes[i1]

                newAmps[i0] = (u00 * a0) + (u01 * a1)
                newAmps[i1] = (u10 * a0) + (u11 * a1)
            }
        }

        return QuantumStateVector(numQubits: numQubits, amplitudes: newAmps)
    }

    /// Applies a QuantumGate to a target qubit
    public func applying(gate: QuantumGate, targetQubit: Int) -> QuantumStateVector {
        guard let matrix = gate.matrix2x2 else {
            fatalError("Gate \(gate.name) is not a single-qubit gate with a 2x2 matrix.")
        }
        return applying(matrix: matrix, targetQubit: targetQubit)
    }

    // MARK: - Multi-Qubit Gate Applications

    /// Applies CNOT gate (CX) with control qubit and target qubit
    public func applyingCNOT(control: Int, target: Int) -> QuantumStateVector {
        precondition(control != target, "Control and target cannot be the same qubit.")
        precondition(control >= 0 && control < numQubits && target >= 0 && target < numQubits)

        let dim = dimension
        var newAmps = amplitudes

        let controlBit = numQubits - 1 - control
        let targetBit = numQubits - 1 - target

        let controlMask = 1 << controlBit
        let targetMask = 1 << targetBit

        for i in 0..<dim {
            // Only perform flip on target when control bit is 1 and target bit is 0
            if (i & controlMask) != 0 && (i & targetMask) == 0 {
                let i0 = i
                let i1 = i | targetMask

                let tmp = newAmps[i0]
                newAmps[i0] = newAmps[i1]
                newAmps[i1] = tmp
            }
        }

        return QuantumStateVector(numQubits: numQubits, amplitudes: newAmps)
    }

    /// Applies SWAP gate between qubit A and qubit B
    public func applyingSWAP(qubitA: Int, qubitB: Int) -> QuantumStateVector {
        if qubitA == qubitB { return self }
        precondition(qubitA >= 0 && qubitA < numQubits && qubitB >= 0 && qubitB < numQubits)

        let dim = dimension
        var newAmps = amplitudes

        let bitA = numQubits - 1 - qubitA
        let bitB = numQubits - 1 - qubitB

        let maskA = 1 << bitA
        let maskB = 1 << bitB

        for i in 0..<dim {
            let bitValA = (i & maskA) != 0 ? 1 : 0
            let bitValB = (i & maskB) != 0 ? 1 : 0

            // If bits differ and bitA is 0, swap with the corresponding state where bitA is 1
            if bitValA == 0 && bitValB == 1 {
                let j = (i | maskA) & ~maskB
                let tmp = newAmps[i]
                newAmps[i] = newAmps[j]
                newAmps[j] = tmp
            }
        }

        return QuantumStateVector(numQubits: numQubits, amplitudes: newAmps)
    }

    /// Applies Controlled-Z (CZ)
    public func applyingCZ(control: Int, target: Int) -> QuantumStateVector {
        precondition(control != target)
        let dim = dimension
        var newAmps = amplitudes

        let controlBit = numQubits - 1 - control
        let targetBit = numQubits - 1 - target

        let controlMask = 1 << controlBit
        let targetMask = 1 << targetBit

        for i in 0..<dim {
            if (i & controlMask) != 0 && (i & targetMask) != 0 {
                newAmps[i] = -newAmps[i]
            }
        }

        return QuantumStateVector(numQubits: numQubits, amplitudes: newAmps)
    }

    // MARK: - Reduced Density Matrix & Single-Qubit Bloch Vector

    /// Computes the 2x2 reduced density matrix ρ_q for qubit `qubit` by tracing out all other qubits:
    /// ρ_q = Tr_{others}(|ψ⟩⟨ψ|)
    public func reducedDensityMatrix(forQubit qubit: Int) -> Matrix2x2 {
        precondition(qubit >= 0 && qubit < numQubits)
        let dim = dimension
        let bitPos = numQubits - 1 - qubit
        let mask = 1 << bitPos

        var rho00 = ComplexNumber.zero
        var rho01 = ComplexNumber.zero
        var rho10 = ComplexNumber.zero
        var rho11 = ComplexNumber.zero

        for i in 0..<dim {
            if (i & mask) == 0 {
                let i0 = i
                let i1 = i | mask

                let a0 = amplitudes[i0]
                let a1 = amplitudes[i1]

                // ρ00 += |a0|²
                rho00.real += a0.magnitudeSquared
                // ρ01 += a0 * a1*
                rho01 = rho01 + (a0 * a1.conjugate)
                // ρ10 += a1 * a0*
                rho10 = rho10 + (a1 * a0.conjugate)
                // ρ11 += |a1|²
                rho11.real += a1.magnitudeSquared
            }
        }

        return Matrix2x2(m00: rho00, m01: rho01, m10: rho10, m11: rho11)
    }

    /// Computes the 3D Bloch vector (x, y, z) for qubit `qubit` from its reduced density matrix.
    /// x = 2 Re(ρ01), y = 2 Im(ρ10) = -2 Im(ρ01), z = ρ00 - ρ11.
    /// Length r = √(x²+y²+z²) is 1.0 for pure state, < 1.0 when entangled!
    public func blochVector(forQubit qubit: Int = 0) -> BlochVector {
        guard qubit >= 0 && qubit < numQubits else {
            return BlochVector(x: 0, y: 0, z: 1, theta: 0, phi: 0)
        }

        if numQubits == 1 {
            let alpha = amplitudes[0]
            let beta = amplitudes[1]

            let x = 2.0 * (alpha.real * beta.real + alpha.imaginary * beta.imaginary)
            let y = 2.0 * (alpha.real * beta.imaginary - alpha.imaginary * beta.real)
            let z = alpha.magnitudeSquared - beta.magnitudeSquared

            let theta = acos(max(-1.0, min(1.0, z)))
            let phi = (abs(x) < 1e-7 && abs(y) < 1e-7) ? 0.0 : atan2(y, x)

            return BlochVector(x: x, y: y, z: z, theta: theta, phi: phi)
        }

        let rho = reducedDensityMatrix(forQubit: qubit)
        let x = 2.0 * rho.m01.real
        let y = -2.0 * rho.m01.imaginary
        let z = rho.m00.real - rho.m11.real

        let r = sqrt(x * x + y * y + z * z)
        let safeZ = (r > 1e-7) ? (z / r) : 0.0
        let theta = acos(max(-1.0, min(1.0, safeZ)))
        let phi = (abs(x) < 1e-7 && abs(y) < 1e-7) ? 0.0 : atan2(y, x)

        return BlochVector(x: x, y: y, z: z, theta: theta, phi: phi)
    }

    // MARK: - Entanglement & Entropy Analysis

    /// Calculates von Neumann entanglement entropy S(ρ_q) in bits: S = -∑ λ_i log2(λ_i).
    /// Range: [0.0, 1.0] bits for a single qubit subsystem.
    /// 0.0 = Separable (No Entanglement). 1.0 = Maximally Entangled.
    public func entanglementEntropy(forQubit qubit: Int = 0) -> Double {
        if numQubits < 2 { return 0.0 }
        let bv = blochVector(forQubit: qubit)
        let r = sqrt(bv.x * bv.x + bv.y * bv.y + bv.z * bv.z)
        let clampedR = min(1.0, max(0.0, r))

        let lambda1 = (1.0 + clampedR) / 2.0
        let lambda2 = (1.0 - clampedR) / 2.0

        var entropy = 0.0
        if lambda1 > 1e-12 {
            entropy -= lambda1 * log2(lambda1)
        }
        if lambda2 > 1e-12 {
            entropy -= lambda2 * log2(lambda2)
        }
        return max(0.0, entropy)
    }

    /// Whether this quantum state exhibits significant entanglement
    public var isEntangled: Bool {
        if numQubits < 2 { return false }
        for q in 0..<numQubits {
            if entanglementEntropy(forQubit: q) > 0.05 {
                return true
            }
        }
        return false
    }

    /// For 2-qubit states, calculates the exact Concurrence C ∈ [0, 1].
    public var concurrence: Double {
        guard numQubits == 2 else { return 0.0 }
        // C(|ψ⟩) = 2 |c00 c11 - c01 c10|
        let c00 = amplitudes[0]
        let c01 = amplitudes[1]
        let c10 = amplitudes[2]
        let c11 = amplitudes[3]

        let det = (c00 * c11) - (c01 * c10)
        return min(1.0, max(0.0, 2.0 * det.magnitude))
    }

    // MARK: - Dirac Bra-Ket String Formatting

    /// Formats the state vector into beautiful Dirac bra-ket notation: e.g. "(|00⟩ + |11⟩)/√2" or "|0⟩"
    public func diracNotation(maxTerms: Int = 6, threshold: Double = 1e-4) -> String {
        let activeTerms = nonZeroProbabilities
        if activeTerms.isEmpty { return "|0⟩" }

        // Common special cases for 1 qubit
        if numQubits == 1 {
            let a0 = amplitudes[0]
            let a1 = amplitudes[1]
            if a0.magnitudeSquared > 0.999 { return "|0⟩" }
            if a1.magnitudeSquared > 0.999 { return "|1⟩" }

            // Check |+⟩ = (|0⟩ + |1⟩)/√2
            if abs(a0.real - 1.0/sqrt(2.0)) < 0.02 && abs(a1.real - 1.0/sqrt(2.0)) < 0.02 {
                return "(|0⟩ + |1⟩)/√2  (|+⟩)"
            }
            // Check |-⟩ = (|0⟩ - |1⟩)/√2
            if abs(a0.real - 1.0/sqrt(2.0)) < 0.02 && abs(a1.real + 1.0/sqrt(2.0)) < 0.02 {
                return "(|0⟩ - |1⟩)/√2  (|-⟩)"
            }
            // Check |+i⟩ = (|0⟩ + i|1⟩)/√2
            if abs(a0.real - 1.0/sqrt(2.0)) < 0.02 && abs(a1.imaginary - 1.0/sqrt(2.0)) < 0.02 {
                return "(|0⟩ + i|1⟩)/√2  (|+i⟩)"
            }
            // Check |-i⟩ = (|0⟩ - i|1⟩)/√2
            if abs(a0.real - 1.0/sqrt(2.0)) < 0.02 && abs(a1.imaginary + 1.0/sqrt(2.0)) < 0.02 {
                return "(|0⟩ - i|1⟩)/√2  (|-i⟩)"
            }
        }

        // Common 2-qubit Bell states
        if numQubits == 2 {
            let c00 = amplitudes[0], c01 = amplitudes[1], c10 = amplitudes[2], c11 = amplitudes[3]
            let invSqrt2 = 1.0 / sqrt(2.0)

            if abs(c00.real - invSqrt2) < 0.02 && abs(c11.real - invSqrt2) < 0.02 && c01.magnitude < 0.01 && c10.magnitude < 0.01 {
                return "(|00⟩ + |11⟩)/√2  (|Φ⁺⟩ Bell State)"
            }
            if abs(c00.real - invSqrt2) < 0.02 && abs(c11.real + invSqrt2) < 0.02 && c01.magnitude < 0.01 && c10.magnitude < 0.01 {
                return "(|00⟩ - |11⟩)/√2  (|Φ⁻⟩ Bell State)"
            }
            if abs(c01.real - invSqrt2) < 0.02 && abs(c10.real - invSqrt2) < 0.02 && c00.magnitude < 0.01 && c11.magnitude < 0.01 {
                return "(|01⟩ + |10⟩)/√2  (|Ψ⁺⟩ Bell State)"
            }
            if abs(c01.real - invSqrt2) < 0.02 && abs(c10.real + invSqrt2) < 0.02 && c00.magnitude < 0.01 && c11.magnitude < 0.01 {
                return "(|01⟩ - |10⟩)/√2  (|Ψ⁻⟩ Singlet State)"
            }
        }

        // Common 3-qubit GHZ state
        if numQubits == 3 {
            let c0 = amplitudes[0], c7 = amplitudes[7]
            let invSqrt2 = 1.0 / sqrt(2.0)
            if abs(c0.real - invSqrt2) < 0.02 && abs(c7.real - invSqrt2) < 0.02 && activeTerms.count == 2 {
                return "(|000⟩ + |111⟩)/√2  (|GHZ⟩ State)"
            }
        }

        // General Dirac term string assembly
        var parts: [String] = []
        let termsToShow = activeTerms.prefix(maxTerms)

        for (idx, item) in termsToShow.enumerated() {
            let amp = item.amplitude
            let ket = item.ketString
            let termStr = formatAmplitude(amp, isFirst: idx == 0) + ket
            parts.append(termStr)
        }

        var result = parts.joined(separator: " ")
        if activeTerms.count > maxTerms {
            result += " + ... (\(activeTerms.count - maxTerms) more terms)"
        }
        return result
    }

    private func formatAmplitude(_ amp: ComplexNumber, isFirst: Bool) -> String {
        let invSqrt2 = 1.0 / sqrt(2.0)
        let half = 0.5

        if abs(amp.magnitude - 1.0) < 1e-4 {
            if amp.real > 0.99 { return isFirst ? "" : "+ " }
            if amp.real < -0.99 { return isFirst ? "-" : "- " }
            if amp.imaginary > 0.99 { return isFirst ? "i" : "+ i" }
            if amp.imaginary < -0.99 { return isFirst ? "-i" : "- i" }
        }

        if abs(amp.magnitude - invSqrt2) < 1e-3 {
            if amp.real > 0.5 { return isFirst ? "1/√2 " : "+ 1/√2 " }
            if amp.real < -0.5 { return isFirst ? "-1/√2 " : "- 1/√2 " }
            if amp.imaginary > 0.5 { return isFirst ? "i/√2 " : "+ i/√2 " }
            if amp.imaginary < -0.5 { return isFirst ? "-i/√2 " : "- i/√2 " }
        }

        if abs(amp.magnitude - half) < 1e-3 {
            if amp.real > 0.4 { return isFirst ? "1/2 " : "+ 1/2 " }
            if amp.real < -0.4 { return isFirst ? "-1/2 " : "- 1/2 " }
        }

        if abs(amp.imaginary) < 1e-4 {
            let sign = amp.real >= 0 ? (isFirst ? "" : "+ ") : (isFirst ? "-" : "- ")
            return String(format: "%@%.2f ", sign, abs(amp.real))
        }

        return "(\(amp.description)) "
    }

    private func formatBinary(index: Int, bits: Int) -> String {
        var str = ""
        for b in (0..<bits).reversed() {
            let bit = (index >> b) & 1
            str += "\(bit)"
        }
        return str
    }
}
