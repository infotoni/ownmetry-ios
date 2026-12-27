import Foundation
import UIKit

/// Punto de entrada del SDK de Ownmetry para iOS.
///
///   Ownmetry.shared.configure(OwnmetryConfig(...))
///   Ownmetry.shared.consent(true)
///   Ownmetry.shared.screen("/checkout")
///   Ownmetry.shared.track("compra", properties: ["plan": "pro"])
public final class Ownmetry {
    public static let shared = Ownmetry()

    private var config: OwnmetryConfig?
    private var identity: IdentityStore?
    private var queue: EventQueue?
    private var consented = false
    private var currentPath = "/"

    private init() {}

    /// Configura la fuente. Se llama una vez (p. ej. en el arranque de la app).
    public func configure(_ cfg: OwnmetryConfig) {
        config = cfg
        identity = IdentityStore()
        queue = EventQueue(transport: Transport(config: cfg))
        consented = false
    }

    /// Señal de consentimiento. Sin `true` no se envía nada; `false` borra la cola.
    public func consent(_ granted: Bool) {
        consented = granted
        if !granted {
            queue?.clear()
            currentPath = "/"
        }
    }

    /// Registra una pantalla como page_view (equivale a una página) y la deja como ruta actual.
    public func screen(_ path: String) {
        currentPath = normalizePath(path)
        track("page_view")
    }

    /// Registra un evento personalizado en la pantalla actual.
    public func track(_ name: String, properties: [String: Any] = [:]) {
        guard name.range(of: "^[a-z][a-z0-9_]{0,63}$", options: .regularExpression) != nil else { return }
        guard let cfg = config, let identity = identity, consented else { return }

        var event: [String: Any] = [
            "schema_version": 1,
            "site_id": cfg.siteId,
            "event_id": UUID().uuidString.lowercased(),
            "name": name,
            "path": currentPath,
            "client_at": isoNow(),
            "session_id": identity.sessionId(idleSeconds: cfg.sessionIdleSeconds),
            "visitor_id": identity.visitorId(),
            "properties": sanitize(properties),
            "consent": "granted",
        ]
        if let lang = language() { event["lang"] = lang }
        if let screen = screenSize() { event["screen"] = screen }
        identity.touch()

        guard let data = try? JSONSerialization.data(withJSONObject: event, options: []),
              let payload = String(data: data, encoding: .utf8) else { return }
        queue?.enqueue(payload: payload)
    }

    private func normalizePath(_ path: String) -> String {
        let trimmed = path
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return trimmed.isEmpty ? "/" : "/" + trimmed
    }

    private func sanitize(_ properties: [String: Any]) -> [String: Any] {
        var out: [String: Any] = [:]
        for (key, value) in properties {
            if out.count >= 10 { break }
            switch value {
            case let s as String where s.count <= 128:
                out[key] = s
            case let b as Bool:
                out[key] = b
            case let n as NSNumber where n.doubleValue.isFinite:
                out[key] = n
            default:
                break
            }
        }
        return out
    }

    private func language() -> String? {
        let identifier = Locale.current.identifier.replacingOccurrences(of: "_", with: "-")
        return identifier.isEmpty ? nil : identifier
    }

    private func screenSize() -> String? {
        let bounds = UIScreen.main.bounds
        let scale = UIScreen.main.scale
        let w = Int(bounds.width * scale)
        let h = Int(bounds.height * scale)
        return w > 0 && h > 0 ? "\(w)x\(h)" : nil
    }

    private func isoNow() -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.string(from: Date())
    }
}
