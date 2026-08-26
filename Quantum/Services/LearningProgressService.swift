import Foundation
import Combine

/// Tracks student completion progress across concepts and modules
public final class LearningProgressService: ObservableObject {
    public static let shared = LearningProgressService()

    @Published public private(set) var completedConceptIDs: Set<String> = []
    @Published public var activeConceptID: String = "qubit"

    private let progressKey = "quantum_completed_concept_ids"

    public init() {
        loadProgress()
    }

    private func loadProgress() {
        if let savedArray = UserDefaults.standard.stringArray(forKey: progressKey) {
            self.completedConceptIDs = Set(savedArray)
        } else {
            // Default initial state: Qubit completed (20% progress as in the example mockup)
            self.completedConceptIDs = ["qubit"]
        }
    }

    public func markConceptCompleted(id: String) {
        completedConceptIDs.insert(id)
        saveProgress()
    }

    public func toggleConceptCompletion(id: String) {
        if completedConceptIDs.contains(id) {
            completedConceptIDs.remove(id)
        } else {
            completedConceptIDs.insert(id)
        }
        saveProgress()
    }

    public func isConceptCompleted(id: String) -> Bool {
        return completedConceptIDs.contains(id)
    }

    public var progressPercentage: Double {
        let total = Double(Concept.allConcepts.count)
        guard total > 0 else { return 0 }
        let completed = Double(completedConceptIDs.count)
        return min(1.0, completed / total)
    }

    public var progressPercentageInt: Int {
        return Int(round(progressPercentage * 100))
    }

    public func resetProgress() {
        completedConceptIDs.removeAll()
        saveProgress()
    }

    private func saveProgress() {
        UserDefaults.standard.set(Array(completedConceptIDs), forKey: progressKey)
    }
}
