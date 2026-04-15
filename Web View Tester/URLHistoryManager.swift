import Foundation

struct URLHistoryItem: Codable, Identifiable {
    let id: UUID
    var url: String
    var testMethod: String
    var testedAt: Date

    init(url: String, testMethod: String, testedAt: Date = Date()) {
        self.id = UUID()
        self.url = url
        self.testMethod = testMethod
        self.testedAt = testedAt
    }
}

@Observable
final class URLHistoryManager {
    private static let storageKey = "urlHistory"
    private let kvStore = NSUbiquitousKeyValueStore.default

    var items: [URLHistoryItem] = []

    init() {
        load()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(kvStoreDidChange(_:)),
            name: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: kvStore
        )
        kvStore.synchronize()
    }

    func addEntry(url: String, method: String) {
        let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        // If same URL already exists, update its date and method
        if let index = items.firstIndex(where: { $0.url == trimmed }) {
            items[index].testedAt = Date()
            items[index].testMethod = method
        } else {
            items.insert(URLHistoryItem(url: trimmed, testMethod: method), at: 0)
        }

        // Keep sorted newest first
        items.sort { $0.testedAt > $1.testedAt }
        save()
    }

    func delete(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        save()
    }

    func deleteItem(_ item: URLHistoryItem) {
        items.removeAll { $0.id == item.id }
        save()
    }

    func clearAll() {
        items.removeAll()
        save()
    }

    // MARK: - Persistence
    // Saves to both UserDefaults (reliable local storage) and
    // NSUbiquitousKeyValueStore (iCloud cross-device sync).

    private func save() {
        guard let data = try? JSONEncoder().encode(items) else { return }
        UserDefaults.standard.set(data, forKey: Self.storageKey)
        kvStore.set(data, forKey: Self.storageKey)
        kvStore.synchronize()
    }

    private func load() {
        // Prefer iCloud data if available, otherwise fall back to local
        let data = kvStore.data(forKey: Self.storageKey)
            ?? UserDefaults.standard.data(forKey: Self.storageKey)
        if let data, let decoded = try? JSONDecoder().decode([URLHistoryItem].self, from: data) {
            items = decoded.sorted { $0.testedAt > $1.testedAt }
        }
    }

    @objc private func kvStoreDidChange(_ notification: Notification) {
        DispatchQueue.main.async { [weak self] in
            self?.load()
            // Sync iCloud data down to local storage
            if let self, let data = try? JSONEncoder().encode(self.items) {
                UserDefaults.standard.set(data, forKey: Self.storageKey)
            }
        }
    }
}
