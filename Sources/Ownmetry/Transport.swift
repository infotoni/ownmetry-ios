import Foundation

/// Envio HTTP al collector (URLSession). Sin dependencias externas.
final class Transport {
    private let config: OwnmetryConfig

    init(config: OwnmetryConfig) {
        self.config = config
    }

    func send(payload: String, completion: @escaping (Bool) -> Void) {
        guard let url = config.endpoint else {
            completion(false)
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("*/*", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(config.token)", forHTTPHeaderField: "Authorization")
        request.httpBody = payload.data(using: .utf8)
        request.timeoutInterval = 5

        URLSession.shared.dataTask(with: request) { _, response, _ in
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            completion(status == 204)
        }.resume()
    }
}
