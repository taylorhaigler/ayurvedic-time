import SwiftUI

@main
struct AppDefinition: App {
  @State private var store = EvaluationStore()
  @State private var settings = TuningSettings()
  @State private var reflections = ReflectionStore()
  @State private var daily = DailyQuestions()

  var body: some Scene {
    WindowGroup {
      AppRoot()
        .environment(store)
        .environment(settings)
        .environment(reflections)
        .environment(daily)
        .preferredColorScheme(.light)
    }
  }
}
