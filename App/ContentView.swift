import SwiftUI

struct ContentView: View {
  @Binding var path: [Route]
  @Binding var isShowingSettings: Bool

  @Environment(EvaluationStore.self) private var store
  @Environment(ReflectionStore.self) private var reflections

  var body: some View {
    NavigationStack(path: $path) {
      HomeView(
        onBegin: {
          store.clear()
          path = [.evaluation(resuming: nil)]
        },
        onResume: {
          path = [.evaluation(resuming: store.saved)]
        }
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
          // The result becomes the lens for Today.
          .onAppear { reflections.save(constitution) }
        case .revealed(let constitution):
          // Your dosha, already known: the reveal page with no tally first.
          ResultView(
            constitution: constitution,
            onRetake: { path = [.evaluation(resuming: nil)] },
            onDone: { path = [] },
            startsRevealed: true
          )
        case .explore(let constitution):
          // Straight to the lotus, without the tally and reveal.
          ResultView(
            constitution: constitution,
            onRetake: { path = [.evaluation(resuming: nil)] },
            onDone: { path = [] },
            startsAtLotus: true
          )
        }
      }
    }
    .tint(Palette.accent)
  }
}

enum Route: Hashable {
  case evaluation(resuming: EvaluationProgress?)
  case result(Constitution)
  case explore(Constitution)
  case revealed(Constitution)
}
