import SwiftUI

@main
struct AppDefinition: App {
  @State private var store = EvaluationStore()

  var body: some Scene {
    WindowGroup {
      ContentView()
        .environment(store)
        .preferredColorScheme(.light)
    }
  }
}
