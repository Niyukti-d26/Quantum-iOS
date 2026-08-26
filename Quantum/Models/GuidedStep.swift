import Foundation

/// Represents a single guided learning step in the interactive tutorial
public struct GuidedStep: Identifiable, Equatable, Sendable {
    public let id: Int
    public let title: String
    public let instruction: String
    public let highlightGate: String? // Gate symbol to highlight e.g. "H"
    public let expectedStateDirac: String?
    public let targetActionType: ActionType
    public let successMessage: String
    public let tipText: String?

    public enum ActionType: String, Equatable, Sendable {
        case readTheory
        case applyGate
        case observeState
        case performMeasurement
        case resetQubit
        case complete
    }

    public init(
        id: Int,
        title: String,
        instruction: String,
        highlightGate: String? = nil,
        expectedStateDirac: String? = nil,
        targetActionType: ActionType,
        successMessage: String,
        tipText: String? = nil
    ) {
        self.id = id
        self.title = title
        self.instruction = instruction
        self.highlightGate = highlightGate
        self.expectedStateDirac = expectedStateDirac
        self.targetActionType = targetActionType
        self.successMessage = successMessage
        self.tipText = tipText
    }
}
