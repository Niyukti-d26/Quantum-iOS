import Foundation

/// Item for rendering in the multi-shot measurement histogram chart
public struct ShotHistogramBar: Identifiable, Equatable, Hashable, Sendable {
    public var id: String { ketString }
    public let ketString: String
    public let binaryString: String
    public let count: Int
    public let frequencyPercentage: Double // 0.0 - 100.0
    public let theoreticalPercentage: Double // 0.0 - 100.0

    public var countFormatted: String {
        return "\(count)"
    }

    public var percentageFormatted: String {
        return String(format: "%.1f%%", frequencyPercentage)
    }

    public var theoreticalFormatted: String {
        return String(format: "%.1f%%", theoreticalPercentage)
    }
}

/// Result of running an N-qubit multi-shot Monte Carlo measurement experiment
public struct MultiQubitShotResult: Equatable, Sendable {
    public let totalShots: Int
    public let numQubits: Int
    public let counts: [String: Int]
    public let theoreticalProbabilities: [String: Double]
    public let bars: [ShotHistogramBar]
    public let timestamp: Date

    public init(
        totalShots: Int,
        numQubits: Int,
        counts: [String: Int],
        theoreticalProbabilities: [String: Double],
        timestamp: Date = Date()
    ) {
        self.totalShots = totalShots
        self.numQubits = numQubits
        self.counts = counts
        self.theoreticalProbabilities = theoreticalProbabilities
        self.timestamp = timestamp

        // Build sorted bars
        let allKets = Array(Set(counts.keys).union(theoreticalProbabilities.keys)).sorted()
        self.bars = allKets.compactMap { ket in
            let c = counts[ket] ?? 0
            let freq = totalShots > 0 ? (Double(c) / Double(totalShots)) * 100.0 : 0.0
            let theo = (theoreticalProbabilities[ket] ?? 0.0) * 100.0
            if c == 0 && theo < 0.01 { return nil }
            let bin = ket.replacingOccurrences(of: "|", with: "").replacingOccurrences(of: "⟩", with: "")
            return ShotHistogramBar(
                ketString: ket,
                binaryString: bin,
                count: c,
                frequencyPercentage: freq,
                theoreticalPercentage: theo
            )
        }
    }
}

/// Represents a single measurement outcome for 1-qubit or multi-qubit states
public struct MeasurementOutcome: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let measuredBit: Int // 0 or 1 for single qubit
    public let measuredKet: String
    public let collapsedState: QuantumState
    public let preMeasurementState: QuantumState
    public let prob0: Double
    public let prob1: Double
    public let timestamp: Date

    public init(
        measuredBit: Int,
        collapsedState: QuantumState,
        preMeasurementState: QuantumState,
        prob0: Double,
        prob1: Double,
        timestamp: Date = Date()
    ) {
        self.id = UUID()
        self.measuredBit = measuredBit
        self.measuredKet = "|\(measuredBit)⟩"
        self.collapsedState = collapsedState
        self.preMeasurementState = preMeasurementState
        self.prob0 = prob0
        self.prob1 = prob1
        self.timestamp = timestamp
    }

    public var resultLabel: String {
        return measuredKet
    }
}

/// Multi-shot experiment result summary for 1 qubit
public struct MultiShotResult: Equatable, Sendable {
    public let totalShots: Int
    public let count0: Int
    public let count1: Int
    public let percentage0: Double
    public let percentage1: Double
    public let expectedProb0: Double
    public let expectedProb1: Double

    public init(count0: Int, count1: Int, expectedProb0: Double, expectedProb1: Double) {
        self.count0 = count0
        self.count1 = count1
        self.totalShots = count0 + count1
        self.percentage0 = totalShots > 0 ? (Double(count0) / Double(totalShots)) * 100.0 : 0.0
        self.percentage1 = totalShots > 0 ? (Double(count1) / Double(totalShots)) * 100.0 : 0.0
        self.expectedProb0 = expectedProb0
        self.expectedProb1 = expectedProb1
    }
}

/// Measurement Engine executing Born-rule quantum projection, multi-qubit sampling, and collapse
public final class MeasurementEngine: Sendable {
    public static let shared = MeasurementEngine()

    public init() {}

    /// Performs a single projective measurement on a 1-qubit QuantumState
    public func measure(state: QuantumState) -> MeasurementOutcome {
        let p0 = state.prob0
        let p1 = state.prob1
        let randomVal = Double.random(in: 0.0..<1.0)

        let measuredBit: Int
        let collapsed: QuantumState

        if randomVal < p0 {
            measuredBit = 0
            collapsed = .zero
        } else {
            measuredBit = 1
            collapsed = .one
        }

        return MeasurementOutcome(
            measuredBit: measuredBit,
            collapsedState: collapsed,
            preMeasurementState: state,
            prob0: p0,
            prob1: p1
        )
    }

    /// Simulates multiple measurement shots for 1-qubit states
    public func runShots(state: QuantumState, shots: Int = 100) -> MultiShotResult {
        var count0 = 0
        var count1 = 0
        let p0 = state.prob0

        for _ in 0..<shots {
            let r = Double.random(in: 0.0..<1.0)
            if r < p0 {
                count0 += 1
            } else {
                count1 += 1
            }
        }

        return MultiShotResult(
            count0: count0,
            count1: count1,
            expectedProb0: p0,
            expectedProb1: state.prob1
        )
    }

    /// Performs a rigorous multi-qubit Monte Carlo sampling on a general QuantumStateVector (1 to 8 qubits)
    public func sampleShots(state: QuantumStateVector, shots: Int = 1000) -> MultiQubitShotResult {
        let probs = state.probabilities
        var counts: [String: Int] = [:]
        var theoDict: [String: Double] = [:]

        for p in probs {
            counts[p.ketString] = 0
            theoDict[p.ketString] = p.probability
        }

        // Build Cumulative Distribution Function (CDF)
        var cumulativeProbs: [(ket: String, cdf: Double)] = []
        var runningSum = 0.0

        for p in probs {
            runningSum += p.probability
            cumulativeProbs.append((ket: p.ketString, cdf: runningSum))
        }

        // Sample shots using binary search or linear search on CDF
        for _ in 0..<shots {
            let r = Double.random(in: 0.0..<max(1e-12, runningSum))
            for item in cumulativeProbs {
                if r <= item.cdf {
                    counts[item.ket, default: 0] += 1
                    break
                }
            }
        }

        return MultiQubitShotResult(
            totalShots: shots,
            numQubits: state.numQubits,
            counts: counts,
            theoreticalProbabilities: theoDict
        )
    }

    /// Collapses an N-qubit state vector to a single basis state based on Born's rule
    public func collapseState(state: QuantumStateVector) -> (measuredKet: String, collapsedState: QuantumStateVector) {
        let sample = sampleShots(state: state, shots: 1)
        guard let firstBar = sample.bars.first(where: { $0.count > 0 }) else {
            return ("|0⟩", QuantumStateVector.groundState(numQubits: state.numQubits))
        }

        let ket = firstBar.ketString
        let bin = firstBar.binaryString
        let index = Int(bin, radix: 2) ?? 0

        let collapsed = QuantumStateVector.basisState(numQubits: state.numQubits, index: index)
        return (ket, collapsed)
    }
}
