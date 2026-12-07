import Foundation
import Observation

/// Persists the signed-in profile behind UserDefaults so the session survives launches.
@Observable
final class SessionStore {
    private static let storageKey = "laperbang.session.user"

    var user: UserProfile?

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.storageKey),
           let profile = try? JSONDecoder().decode(UserProfile.self, from: data) {
            user = profile
        }
    }

    var isSignedIn: Bool { user != nil }

    func signIn(email: String, name: String? = nil) {
        let resolvedName = name?.isEmpty == false ? name! : MockData.defaultUser.name
        user = UserProfile(name: resolvedName, email: email.isEmpty ? MockData.defaultUser.email : email)
        persist()
    }

    func signOut() {
        user = nil
        persist()
    }

    private func persist() {
        if let user, let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        } else {
            UserDefaults.standard.removeObject(forKey: Self.storageKey)
        }
    }
}
