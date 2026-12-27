import Foundation

/// Cola acotada en memoria (20 eventos), procesada en serie sin bloquear la app.
final class EventQueue {
    private let transport: Transport
    private let maxSize: Int
    private let queue = DispatchQueue(label: "com.ownmetry.sdk.queue")
    private var pending: [String] = []

    init(transport: Transport, maxSize: Int = 20) {
        self.transport = transport
        self.maxSize = maxSize
    }

    func enqueue(payload: String) {
        queue.async { [weak self] in
            guard let self = self else { return }
            if self.pending.count >= self.maxSize { self.pending.removeFirst() }
            self.pending.append(payload)
            self.drain()
        }
    }

    func clear() {
        queue.async { [weak self] in self?.pending.removeAll() }
    }

    private func drain() {
        guard let payload = pending.first else { return }
        pending.removeFirst()
        let semaphore = DispatchSemaphore(value: 0)
        var confirmed = false
        transport.send(payload: payload) { ok in
            confirmed = ok
            semaphore.signal()
        }
        _ = semaphore.wait(timeout: .now() + 6)
        if confirmed {
            drain()
        }
        // Si no se confirma, el evento se descarta; el resto queda en cola para
        // el siguiente enqueue.
    }
}
