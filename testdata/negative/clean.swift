// Inert sample: a conforming view. Never compiled or executed.
import SwiftUI

@MainActor
final class Counter: ObservableObject {
    @Published var count = 0
}

struct Row: Identifiable {
    let id: Int
    let name: String
}

struct GoodView: View {
    @StateObject private var model = Counter()
    @State private var title = "x"
    let rows: [Row]

    var body: some View {
        ForEach(rows) { row in
            Text(row.name)
        }
    }

    func load() async {
        await MainActor.run { title = "loaded" }
    }
}

// Justification: every access goes through a lock held by the owner.
final class Cache: @unchecked Sendable {}
