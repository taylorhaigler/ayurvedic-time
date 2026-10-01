import SwiftUI

@main
struct AppDefinition: App {
  @State private var store = EvaluationStore()
  @State private var settings = TuningSettings()

  var body: some Scene {
    WindowGroup {
      ContentView()
        .environment(store)
        .environment(settings)
        .preferredColorScheme(.light)
    }
  }
}
