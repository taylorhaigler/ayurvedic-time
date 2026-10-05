import SwiftUI

@main
struct AppDefinition: App {
  @State private var store = EvaluationStore()
  @State private var settings = TuningSettings()
  @State private var reflections = ReflectionStore()

  var body: some Scene {
    WindowGroup {
      AppRoot()
        .environment(store)
        .environment(settings)
        .environment(reflections)
        .preferredColorScheme(.light)
    }
  }
}
