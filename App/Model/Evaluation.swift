import Foundation
import Observation

/// Drives a single run through the dosha evaluation.
@Observable
final class Evaluation {
  let questions: [QuizQuestion]
  private(set) var index = 0
  private(set) var answers: [QuizQuestion.ID: Dosha] = [:]

  init(questions: [QuizQuestion] = QuizQuestion.evaluation, resuming progress: EvaluationProgress? = nil) {
    self.questions = questions
    if let progress {
      index = min(max(progress.index, 0), questions.count - 1)
      answers = progress.answers
    }
  }

  var snapshot: EvaluationProgress {
    EvaluationProgress(index: index, answers: answers)
  }

  var current: QuizQuestion { questions[index] }
  var selection: Dosha? { answers[current.id] }
  var isFirst: Bool { index == 0 }
  var isLast: Bool { index == questions.count - 1 }

  /// Progress through the evaluation, counting the current question once it's answered.
  var progress: Double {
    let answered = Double(index) + (selection == nil ? 0 : 1)
    return answered / Double(questions.count)
  }

  func select(_ dosha: Dosha) {
    answers[current.id] = dosha
  }

  func goBack() {
    guard !isFirst else { return }
    index -= 1
  }

  /// Returns to an earlier question, keeping every answer given so far.
  func goTo(_ target: Int) {
    guard target >= 0, target < index else { return }
    index = target
  }

  /// Moves to the next question, or returns the finished constitution after the last one.
  func advance() -> Constitution? {
    guard selection != nil else { return nil }
    if isLast {
      return constitution
    }
    index += 1
    return nil
  }

  private var constitution: Constitution {
    var scores = Dictionary(uniqueKeysWithValues: Dosha.allCases.map { ($0, 0) })
    for dosha in answers.values {
      scores[dosha, default: 0] += 1
    }
    return Constitution(scores: scores, date: .now)
  }
}
