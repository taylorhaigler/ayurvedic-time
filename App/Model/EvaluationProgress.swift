import Foundation

/// A snapshot of an unfinished evaluation, so it can be resumed later.
struct EvaluationProgress: Codable, Hashable {
  var index: Int
  var answers: [QuizQuestion.ID: Dosha]
}
