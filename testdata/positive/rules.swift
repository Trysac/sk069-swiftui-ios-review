// Inert sample for scanner tests. Never compiled or executed.
import SwiftUI

class Counter: ObservableObject {
    @Published var count = 0
}

struct BadView: View {
    @ObservedObject var model = Counter()
    @State var title = "x"
    var items: [Int] = []

    var body: some View {
        List(items.sorted(), id: \.self) { item in
            Text("\(item)")
        }
        ForEach(0..<items.count) { i in Text("\(i)") }
        AnyView(Text("hi"))
    }

    func load() async {
        DispatchQueue.main.async { self.items = [] }
    }
}

struct Box: @unchecked Sendable {}
