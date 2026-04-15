import SwiftUI

struct HistoryView: View {
    @Environment(URLHistoryManager.self) private var historyManager
    @State private var searchText = ""
    @State private var expandedItems: Set<UUID> = []
    var onSelectURL: (String) -> Void

    private var filteredItems: [URLHistoryItem] {
        if searchText.isEmpty {
            return historyManager.items
        }
        let query = searchText.lowercased()
        return historyManager.items.filter {
            $0.url.lowercased().contains(query) || $0.testMethod.lowercased().contains(query)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if historyManager.items.isEmpty {
                    ContentUnavailableView(
                        "No History",
                        systemImage: "clock.arrow.circlepath",
                        description: Text("URLs you test will appear here.")
                    )
                } else if filteredItems.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                } else {
                    List {
                        ForEach(filteredItems) { item in
                            Button {
                                onSelectURL(item.url)
                            } label: {
                                historyRow(item)
                            }
                            .tint(.primary)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    historyManager.deleteItem(item)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .searchable(text: $searchText, prompt: "Search URLs")
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .navigationTitle("History")
            .toolbar {
                if !historyManager.items.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Clear All", role: .destructive) {
                            historyManager.clearAll()
                        }
                        .tint(.red)
                    }
                }
            }
        }
    }

    private func historyRow(_ item: URLHistoryItem) -> some View {
        let isExpanded = expandedItems.contains(item.id)

        return HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .top, spacing: 6) {
                    Text(item.url)
                        .font(.system(.subheadline, design: .monospaced))
                        .lineLimit(isExpanded ? nil : 2)

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            if isExpanded {
                                expandedItems.remove(item.id)
                            } else {
                                expandedItems.insert(item.id)
                            }
                        }
                    } label: {
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }

                HStack(spacing: 8) {
                    methodBadge(item.testMethod)
                    Text("\(item.testedAt, style: .relative) ago")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button {
                historyManager.deleteItem(item)
            } label: {
                Image(systemName: "trash")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 2)
    }

    private func methodBadge(_ method: String) -> some View {
        let color: Color = switch method {
        case "ASWebAuthentication": .green
        case "WKWebView": .blue
        case "SFSafariViewController": .orange
        case "External Browser": .indigo
        default: .gray
        }

        return Text(method)
            .font(.caption2.bold())
            .foregroundStyle(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 4))
    }
}
