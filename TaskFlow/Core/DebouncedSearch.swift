import Foundation
import Observation

@MainActor
@Observable
final class DebouncedSearch {
    private(set) var value = ""
    @ObservationIgnored private var pendingUpdate: Task<Void, Never>?

    func update(_ text: String) {
        pendingUpdate?.cancel()
        pendingUpdate = Task {
            do {
                try await Task.sleep(for: .milliseconds(250))
            } catch is CancellationError {
                return
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            value = text
        }
    }
}
