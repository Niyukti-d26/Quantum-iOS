import Foundation
import Combine

/// Student profile data model
public struct StudentProfile: Codable, Equatable, Sendable {
    public var name: String
    public var role: String
    public var university: String
    public var avatarSymbol: String

    public static let `default` = StudentProfile(
        name: "Student",
        role: "Quantum Physics Undergraduate",
        university: "Quantum University",
        avatarSymbol: "person.crop.circle.fill"
    )
}

/// Authentication & Student Session Service
public final class AuthenticationService: ObservableObject {
    public static let shared = AuthenticationService()

    @Published public var isAuthenticated: Bool = true
    @Published public var studentProfile: StudentProfile = .default

    private let authKey = "quantum_app_is_authenticated"
    private let profileKey = "quantum_app_student_profile"

    public init() {
        loadSession()
    }

    private func loadSession() {
        if UserDefaults.standard.object(forKey: authKey) != nil {
            self.isAuthenticated = UserDefaults.standard.bool(forKey: authKey)
        } else {
            self.isAuthenticated = true // Default logged in for smooth onboarding
        }

        if let data = UserDefaults.standard.data(forKey: profileKey),
           let savedProfile = try? JSONDecoder().decode(StudentProfile.self, from: data) {
            self.studentProfile = savedProfile
        }
    }

    public func login(name: String = "Student") {
        self.studentProfile.name = name.isEmpty ? "Student" : name
        self.isAuthenticated = true
        saveSession()
    }

    public func logout() {
        self.isAuthenticated = false
        saveSession()
    }

    public func updateProfile(name: String, university: String) {
        self.studentProfile.name = name
        self.studentProfile.university = university
        saveSession()
    }

    private func saveSession() {
        UserDefaults.standard.set(isAuthenticated, forKey: authKey)
        if let data = try? JSONEncoder().encode(studentProfile) {
            UserDefaults.standard.set(data, forKey: profileKey)
        }
    }
}
