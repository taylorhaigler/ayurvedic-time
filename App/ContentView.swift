import SwiftUI

struct ContentView: View {
  @Environment(ConstitutionStore.self) private var store
  @State private var path: [Route] = []

  var body: some View {
    NavigationStack(path: $path) {
      HomeView {
        path = [.evaluation]
      }
      .navigationDestination(for: Route.self) { route in
        switch route {
        case .evaluation:
          EvaluationView { constitution in
            store.save(constitution)
            path = [.result(constitution)]
          }
        case .result(let constitution):
          ResultView(constitution: constitution) {
            path = [.evaluation]
          }
        }
      }
    }
    .tint(Palette.sage)
  }
}

enum Route: Hashable {
  case evaluation
  case result(Constitution)
}
