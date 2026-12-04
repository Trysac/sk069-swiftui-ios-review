// Inert sample: rule patterns inside comments and strings must not fire.
// @ObservedObject var model = Counter()
/* @State var x = 0
   AnyView(Text("a")) */
let sample = "ForEach(0..<3) and @ObservedObject var m = M() and id: \\.self"
