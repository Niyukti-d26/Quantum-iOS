import Foundation
import Combine

/// Manages the structured learning sections for an individual concept
public final class ConceptLearningViewModel: ObservableObject {
    public let concept: Concept
    @Published public var selectedSection: SectionTab = .theory
    @Published public var currentStepIndex: Int = 0
    @Published public var guidedStepSuccessMessage: String?
    @Published public var showSuccessToast: Bool = false

    private let progressService: LearningProgressService

    public enum SectionTab: String, CaseIterable, Identifiable {
        case theory = "Theory"
        case aiAnalogy = "AI Analogy"
        case guided = "Guided Step"
        case playground = "Try It"

        public var id: String { rawValue }
        public var iconName: String {
            switch self {
            case .theory: return "book.closed.fill"
            case .aiAnalogy: return "sparkles"
            case .guided: return "list.bullet.clipboard.fill"
            case .playground: return "cube.transparent.fill"
            }
        }
    }

    public init(
        concept: Concept,
        progressService: LearningProgressService = .shared
    ) {
        self.concept = concept
        self.progressService = progressService
    }

    public var isCompleted: Bool {
        return progressService.isConceptCompleted(id: concept.id)
    }

    public var currentGuidedStep: GuidedStep? {
        guard currentStepIndex >= 0 && currentStepIndex < concept.guidedSteps.count else {
            return nil
        }
        return concept.guidedSteps[currentStepIndex]
    }

    public var totalSteps: Int {
        return concept.guidedSteps.count
    }

    public func advanceStep() {
        if currentStepIndex + 1 < concept.guidedSteps.count {
            currentStepIndex += 1
            guidedStepSuccessMessage = nil
        } else {
            // Mark concept completed!
            progressService.markConceptCompleted(id: concept.id)
            guidedStepSuccessMessage = "🎉 Concept Mastered! You've completed all guided steps."
            showSuccessToast = true
        }
    }

    public func restartGuidedSteps() {
        currentStepIndex = 0
        guidedStepSuccessMessage = nil
    }

    public func validateAction(gate: QuantumGate? = nil, isMeasurement: Bool = false, currentState: QuantumState) {
        guard let step = currentGuidedStep else { return }

        var isSuccess = false

        switch step.targetActionType {
        case .applyGate:
            if let gate = gate, let expectedGate = step.highlightGate, gate.symbol == expectedGate {
                isSuccess = true
            }
        case .performMeasurement:
            if isMeasurement {
                isSuccess = true
            }
        case .observeState:
            isSuccess = true
        case .readTheory:
            isSuccess = true
        case .resetQubit:
            if currentState.isClose(to: .zero) {
                isSuccess = true
            }
        case .complete:
            isSuccess = true
        }

        if isSuccess {
            guidedStepSuccessMessage = step.successMessage
            showSuccessToast = true
        }
    }
}
