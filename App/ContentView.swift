import SwiftUI

struct ContentView: View {
  @Environment(EvaluationStore.self) private var store
  @State private var path: [Route] = []
  @State private var isShowingSettings = false

  var body: some View {
    NavigationStack(path: $path) {
      HomeView(
        onBegin: {
          store.clear()
          path = [.evaluation(resuming: nil)]
        },
        onResume: {
          path = [.evaluation(resuming: store.saved)]
        },
        onSettings: { isShowingSettings = true }
      )
      .navigationDestination(for: Route.self) { route in
        switch route {
        case .evaluation(let progress):
          EvaluationView(resuming: progress) { constitution in
            store.clear()
            path = [.result(constitution)]
          }
        case .result(let constitution):
          ResultView(
            constitution: constitution,
            onRetake: { path = [.evaluation(resuming: nil)] },
            onDone: { path = [] }
          )
        }
      }
    }
    .tint(Palette.accent)
    .onShake { isShowingSettings = true }
    .sheet(isPresented: $isShowingSettings) {
      SettingsView(
        onPreview: { path = [.result($0)] },
        onJump: { path = [.evaluation(resuming: EvaluationProgress(index: $0, answers: [:]))] }
      )
    }
  }
}

enum Route: Hashable {
  case evaluation(resuming: EvaluationProgress?)
  case result(Constitution)
}
