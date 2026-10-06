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

  /// Answers given so far, across the full evaluation and daily questions alike.
  var answers: [QuizQuestion.ID: Dosha] { saved?.answers ?? [:] }

  var isComplete: Bool { answers.count == QuizQuestion.evaluation.count }

  /// Records one answer, keeping the evaluation's place at the first question still unanswered.
  func answer(_ question: QuizQuestion, with dosha: Dosha) {
    var answers = self.answers
    answers[question.id] = dosha
    let firstOpen = QuizQuestion.evaluation.firstIndex { answers[$0.id] == nil } ?? (QuizQuestion.evaluation.count - 1)
    save(EvaluationProgress(index: firstOpen, answers: answers))
  }

  /// The constitution the answers point to so far.
  var tally: Constitution {
    var scores = Dictionary(uniqueKeysWithValues: Dosha.allCases.map { ($0, 0) })
    for dosha in answers.values { scores[dosha, default: 0] += 1 }
    return Constitution(scores: scores, date: .now)
  }

  func clear() {
    saved = nil
    UserDefaults.standard.removeObject(forKey: Self.key)
  }
}
