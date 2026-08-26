import Foundation
import Combine

/// ViewModel for the student Dashboard home screen
public final class DashboardViewModel: ObservableObject {
    @Published public var currentModule: LearningModule = .keyConcepts
    @Published public var allModules: [LearningModule] = LearningModule.allModules

    private let progressService: LearningProgressService
    private let authService: AuthenticationService
    private var cancellables = Set<AnyCancellable>()

    public init(
        progressService: LearningProgressService = .shared,
        authService: AuthenticationService = .shared
    ) {
        self.progressService = progressService
        self.authService = authService

        progressService.$completedConceptIDs
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    public var studentName: String {
        return authService.studentProfile.name
    }

    public var progressPercentage: Double {
        return progressService.progressPercentage
    }

    public var progressPercentageInt: Int {
        return progressService.progressPercentageInt
    }

    public func isConceptCompleted(_ concept: Concept) -> Bool {
        return progressService.isConceptCompleted(id: concept.id)
    }

    public var nextConceptToLearn: Concept {
        for concept in Concept.allConcepts {
            if !progressService.isConceptCompleted(id: concept.id) {
                return concept
            }
        }
        return Concept.allConcepts.first ?? .qubit
    }
}
