import SwiftUI

@main
struct AppDefinition: App {
  @State private var store = ConstitutionStore()

  var body: some Scene {
    WindowGroup {
      ContentView()
        .environment(store)
        .preferredColorScheme(.light)
    }
  }
}
