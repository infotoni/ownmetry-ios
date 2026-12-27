import Foundation

/// Identidad de primera parte (visitor_id y session_id) persistida en UserDefaults.
final class IdentityStore {
    private let defaults = UserDefaults.standard
    private static let keyVisitor = "ownmetry.visitor_id"
    private static let keySession = "ownmetry.session_id"
    private static let keyLastSeen = "ownmetry.last_seen_at"

    /// Identificador aleatorio por instalacion (se genera una vez).
    func visitorId() -> String {
        if let existing = defaults.string(forKey: Self.keyVisitor) { return existing }
        let id = randomId(24)
        defaults.set(id, forKey: Self.keyVisitor)
        return id
    }

    /// Sesion renovada tras `idleSeconds` de inactividad.
    func sessionId(idleSeconds: TimeInterval) -> String {
        let now = Date().timeIntervalSince1970
        let last = defaults.double(forKey: Self.keyLastSeen)
        if let existing = defaults.string(forKey: Self.keySession),
           last == 0 || now - last <= idleSeconds {
            return existing
        }
        let id = "s" + randomId(16)
        defaults.set(id, forKey: Self.keySession)
        return id
    }

    func touch() {
        defaults.set(Date().timeIntervalSince1970, forKey: Self.keyLastSeen)
    }

    private func randomId(_ length: Int) -> String {
        let alphabet = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-"
        return String((0..<length).map { _ in alphabet.randomElement()! })
    }
}
