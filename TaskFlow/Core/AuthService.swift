import Foundation
import Observation

@MainActor
protocol AuthenticationRepository {
    func register(name: String, email: String, password: String, role: TaskFlowRole) throws -> TaskFlowUser
    func signIn(email: String, password: String) throws -> TaskFlowUser
    func restoreSession() throws -> TaskFlowUser?
    func signOut() throws
}

@MainActor
final class LocalAuthenticationRepository: AuthenticationRepository {
    private let defaults: UserDefaults
    private let credentialService = "com.ikikika.taskflow.credentials"
    private let sessionService = "com.ikikika.taskflow.session"
    private let sessionAccount = "active"
    private let usersKey = "taskflow.localUsers"
    private let sessionUserKey = "taskflow.sessionUserID"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func register(name: String, email: String, password: String, role: TaskFlowRole) throws -> TaskFlowUser {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = normalize(email)
        guard !cleanName.isEmpty, isValidEmail(cleanEmail), password.count >= 8 else {
            throw AuthError.invalidRegistration
        }
        var users = try loadUsers()
        guard !users.contains(where: { $0.email == cleanEmail }) else {
            throw AuthError.accountExists
        }

        let user = TaskFlowUser(id: UUID().uuidString, name: cleanName, email: cleanEmail, role: role)
        try KeychainStore.set(password, service: credentialService, account: cleanEmail)
        users.append(user)
        try saveUsers(users)
        try saveSession(for: user)
        return user
    }

    func signIn(email: String, password: String) throws -> TaskFlowUser {
        let cleanEmail = normalize(email)
        guard let user = try loadUsers().first(where: { $0.email == cleanEmail }),
              let storedPassword = try KeychainStore.get(service: credentialService, account: cleanEmail),
              storedPassword == password
        else {
            throw AuthError.invalidCredentials
        }
        try saveSession(for: user)
        return user
    }

    func restoreSession() throws -> TaskFlowUser? {
        guard try KeychainStore.get(service: sessionService, account: sessionAccount) != nil else {
            return nil
        }
        guard let userID = defaults.string(forKey: sessionUserKey),
              let user = try loadUsers().first(where: { $0.id == userID })
        else {
            try signOut()
            return nil
        }
        return user
    }

    func signOut() throws {
        try KeychainStore.remove(service: sessionService, account: sessionAccount)
        defaults.removeObject(forKey: sessionUserKey)
    }

    private func saveSession(for user: TaskFlowUser) throws {
        try KeychainStore.set(UUID().uuidString, service: sessionService, account: sessionAccount)
        defaults.set(user.id, forKey: sessionUserKey)
    }

    private func loadUsers() throws -> [TaskFlowUser] {
        guard let data = defaults.data(forKey: usersKey) else {
            return []
        }
        do {
            return try JSONDecoder().decode([TaskFlowUser].self, from: data)
        } catch {
            throw AuthError.corruptAccountStore
        }
    }

    private func saveUsers(_ users: [TaskFlowUser]) throws {
        let data = try JSONEncoder().encode(users)
        defaults.set(data, forKey: usersKey)
    }

    private func normalize(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private func isValidEmail(_ email: String) -> Bool {
        email.range(
            of: #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#,
            options: .regularExpression
        ) != nil
    }
}

@MainActor
@Observable
final class AuthService {
    private let repository: any AuthenticationRepository
    var user: TaskFlowUser?
    var errorMessage: String?

    init(repository: any AuthenticationRepository = LocalAuthenticationRepository()) {
        self.repository = repository
    }

    func register(name: String, email: String, password: String, role: TaskFlowRole) throws {
        user = try repository.register(name: name, email: email, password: password, role: role)
        errorMessage = nil
    }

    func signIn(email: String, password: String) throws {
        user = try repository.signIn(email: email, password: password)
        errorMessage = nil
    }

    func restoreSession() throws {
        user = try repository.restoreSession()
    }

    func signOut() throws {
        try repository.signOut()
        user = nil
    }
}

enum AuthError: LocalizedError {
    case invalidRegistration
    case accountExists
    case invalidCredentials
    case corruptAccountStore

    var errorDescription: String? {
        switch self {
        case .invalidRegistration:
            "Enter a valid email, a name, and a password with at least eight characters."
        case .accountExists:
            "An account already exists for this email."
        case .invalidCredentials:
            "The email or password is incorrect."
        case .corruptAccountStore:
            "Local account information could not be read. Reinstalling the app may remove the corrupted demo account data."
        }
    }
}
