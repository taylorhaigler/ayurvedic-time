import SwiftUI
import Observation

/// How someone's energy feels in a moment, chosen from five gentle words.
enum Energy: String, CaseIterable, Codable, Identifiable {
  case mellow, grounded, steady, active, restless

  /// Reads earlier check-ins too, when "mellow" was called "quiet".
  init(from decoder: Decoder) throws {
    let raw = try decoder.singleValueContainer().decode(String.self)
    self = raw == "quiet" ? .mellow : (Energy(rawValue: raw) ?? .steady)
  }

  var id: String { rawValue }
  var name: String { rawValue.capitalized }

  var color: Color {
    switch self {
    case .mellow: Color(red: 0.88, green: 0.84, blue: 0.86)
    case .grounded: Color(red: 0.82, green: 0.85, blue: 0.76)
    case .steady: Color(red: 0.91, green: 0.85, blue: 0.70)
    case .active: Color(red: 0.94, green: 0.83, blue: 0.76)
    case .restless: Color(red: 0.88, green: 0.71, blue: 0.66)
    }
  }
}

/// One check-in: an energy, and the moment it was felt in.
struct EnergyEntry: Codable, Identifiable, Hashable {
  var id = UUID()
  var date: Date
  var energy: Energy
  var phase: Int
  var season: Int
}

/// Remembers the person's dosha and their energy check-ins, on the device only.
@Observable
final class ReflectionStore {
  private enum Key {
    static let constitution = "reflection.constitution"
    static let entries = "reflection.entries"
  }

  private(set) var constitution: Constitution?
  private(set) var entries: [EnergyEntry] = []

  init() {
    let defaults = UserDefaults.standard
    if let data = defaults.data(forKey: Key.constitution) {
      constitution = try? JSONDecoder().decode(Constitution.self, from: data)
    }
    if let data = defaults.data(forKey: Key.entries) {
      entries = (try? JSONDecoder().decode([EnergyEntry].self, from: data)) ?? []
    }
  }

  /// The leading dosha, if the evaluation has been completed.
  var dosha: Dosha? { constitution?.dominant.first }

  /// Today's check-in, if there is one.
  var today: EnergyEntry? {
    entries.last { Calendar.current.isDateInToday($0.date) }
  }

  func save(_ constitution: Constitution) {
    self.constitution = constitution
    if let data = try? JSONEncoder().encode(constitution) {
      UserDefaults.standard.set(data, forKey: Key.constitution)
    }
  }

  func forgetConstitution() {
    constitution = nil
    UserDefaults.standard.removeObject(forKey: Key.constitution)
  }

  /// Records today's energy, replacing an earlier choice from the same day.
  func record(_ energy: Energy, phase: DayPhase, season: Season) {
    entries.removeAll { Calendar.current.isDateInToday($0.date) }
    entries.append(EnergyEntry(date: .now, energy: energy, phase: phase.rawValue, season: season.rawValue))
    if let data = try? JSONEncoder().encode(entries) {
      UserDefaults.standard.set(data, forKey: Key.entries)
    }
  }
}
