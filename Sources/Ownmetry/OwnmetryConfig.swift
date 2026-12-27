import Foundation

/// Configuracion de una fuente no-web (app movil).
public struct OwnmetryConfig {
    public let base: String
    public let siteId: String
    public let token: String
    public let sessionIdleSeconds: TimeInterval

    public init(base: String, siteId: String, token: String, sessionIdleSeconds: TimeInterval = 30 * 60) {
        self.base = base
        self.siteId = siteId
        self.token = token
        self.sessionIdleSeconds = sessionIdleSeconds
    }

    var endpoint: URL? {
        let trimmed = base.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return URL(string: trimmed + "/collect.php")
    }
}
