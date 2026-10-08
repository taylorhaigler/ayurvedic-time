import Foundation
import Observation

/// Today's place in the gradual evaluation: how many questions were answered today, and whether
/// the person chose "Not today". Stored on the device and reset each new day.
@Observable
final class DailyQuestions {
  private enum Key {
    static let date = "daily.date"
    static let count = "daily.count"
    static let skipped = "daily.skipped"
  }

  /// Up to this many questions are offered in one day.
  static let dailyLimit = 3

  private(set) var answeredToday = 0
  private(set) var isSkippedToday = false

  init() { load() }

  /// Questions that suit each part of the day, so the question feels relevant to now.
  static func preferred(for phase: DayPhase, season: Season) -> [Int] {
    switch phase {
    case .dawn: [13, 3, 4]
    case .sunrise, .morning: [5, 1, 2]
    case .midday: [6, 11, 4]
    case .afternoon: [12, 11, 8]
    case .sunset: [7, 9, 8]
    case .evening: [9, 14, 8]
    case .night: [10, 14, 13]
    }
  }

  /// The question to offer now: one suited to the moment if still open, otherwise the next open one.
  static func question(for phase: DayPhase, season: Season, answered: [QuizQuestion.ID: Dosha]) -> QuizQuestion? {
    let open = QuizQuestion.evaluation.filter { answered[$0.id] == nil }
    for id in preferred(for: phase, season: season) {
      if let question = open.first(where: { $0.id == id }) { return question }
    }
    return open.first
  }

  var canAnswerMore: Bool { answeredToday < Self.dailyLimit && !isSkippedToday }

  func recordAnswer() {
    refreshDay()
    answeredToday += 1
    UserDefaults.standard.set(answeredToday, forKey: Key.count)
  }

  func skipToday() {
    refreshDay()
    isSkippedToday = true
    UserDefaults.standard.set(true, forKey: Key.skipped)
  }

  /// Changes a "Not today" back, so today's question can be asked after all.
  func unskipToday() {
    isSkippedToday = false
    UserDefaults.standard.set(false, forKey: Key.skipped)
  }

  /// Starts today's question afresh: nothing answered or set aside today.
  func reset() {
    answeredToday = 0
    isSkippedToday = false
    UserDefaults.standard.set(0, forKey: Key.count)
    UserDefaults.standard.set(false, forKey: Key.skipped)
  }

  private func load() {
    refreshDay()
    let defaults = UserDefaults.standard
    answeredToday = defaults.integer(forKey: Key.count)
    isSkippedToday = defaults.bool(forKey: Key.skipped)
  }

  /// Starts a fresh day's count when the date has changed.
  private func refreshDay() {
    let defaults = UserDefaults.standard
    let today = Calendar.current.startOfDay(for: .now)
    if let stored = defaults.object(forKey: Key.date) as? Date, Calendar.current.isDate(stored, inSameDayAs: today) { return }
    defaults.set(today, forKey: Key.date)
    defaults.set(0, forKey: Key.count)
    defaults.set(false, forKey: Key.skipped)
    answeredToday = 0
    isSkippedToday = false
  }
}
