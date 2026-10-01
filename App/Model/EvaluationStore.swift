import Foundation
import Observation

/// Remembers an in-progress evaluation across launches so the user can exit and return later.
@Observable
final class EvaluationStore {
  private static let key = "evaluationProgress"

  private(set) var saved: EvaluationProgress?

  init() {
    if let data = UserDefaults.standard.data(forKey: Self.key) {
      saved = try? JSONDecoder().decode(EvaluationProgress.self, from: data)
    }
  }

  func save(_ progress: EvaluationProgress) {
    guard !progress.answers.isEmpty else { return clear() }
    saved = progress
    if let data = try? JSONEncoder().encode(progress) {
      UserDefaults.standard.set(data, forKey: Self.key)
    }
  }

  func clear() {
    saved = nil
    UserDefaults.standard.removeObject(forKey: Self.key)
  }
}
