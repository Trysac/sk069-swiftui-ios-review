# Examples

Before (R01, R02):

    struct Profile: View {
        @ObservedObject var model = ProfileModel()
        @State var expanded = false
    }

After:

    struct Profile: View {
        @StateObject private var model = ProfileModel()
        @State private var expanded = false
    }

Before (R06):

    ForEach(0..<items.count) { i in Text(items[i].name) }

After:

    ForEach(items) { item in Text(item.name) }   // Item conforms to Identifiable
