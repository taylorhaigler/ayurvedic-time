import SwiftUI
import Observation

/// How someone's energy feels in a moment, chosen from five gentle words.
enum Energy: String, CaseIterable, Codable, Identifiable {
  case mellow, grounded, balanced, lively, buzzing

  /// Reads earlier check-ins too, saved under the feelings' former names.
  init(from decoder: Decoder) throws {
    let raw = try decoder.singleValueContainer().decode(String.self)
    let former: [String: Energy] = ["quiet": .mellow, "steady": .balanced, "active": .lively, "restless": .buzzing]
    self = Energy(rawValue: raw) ?? former[raw] ?? .balanced
  }

  var id: String { rawValue }
  var name: String { rawValue.capitalized }

  /// A deeper tone of the feeling's colour, for words set in it.
  var textColor: Color {
    switch self {
    case .mellow: Color(red: 0.55, green: 0.42, blue: 0.52)
    case .grounded: Color(red: 0.42, green: 0.52, blue: 0.36)
    case .balanced: Color(red: 0.62, green: 0.50, blue: 0.24)
    case .lively: Color(red: 0.74, green: 0.44, blue: 0.30)
    case .buzzing: Color(red: 0.70, green: 0.34, blue: 0.30)
    }
  }

  var color: Color {
    switch self {
    case .mellow: Color(red: 0.88, green: 0.84, blue: 0.86)
    case .grounded: Color(red: 0.82, green: 0.85, blue: 0.76)
    case .balanced: Color(red: 0.91, green: 0.85, blue: 0.70)
    case .lively: Color(red: 0.94, green: 0.83, blue: 0.76)
    case .buzzing: Color(red: 0.88, green: 0.71, blue: 0.66)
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
  /// A note kept with the check-in by an earlier version; moved into the reflections on launch.
  var note: String?
}

/// A few words the person chose to keep, with the feeling and hour they were written in.
struct ReflectionNote: Codable, Identifiable, Hashable {
  var id = UUID()
  var date: Date
  var text: String
  var energy: Energy?
  var phase: Int
}

/// Remembers the person's dosha and their energy check-ins, on the device only.
@Observable
final class ReflectionStore {
  private enum Key {
    static let constitution = "reflection.constitution"
    static let entries = "reflection.entries"
    static let notes = "reflection.notes"
  }

  private(set) var constitution: Constitution?
  private(set) var entries: [EnergyEntry] = []
  private(set) var notes: [ReflectionNote] = []

  init() {
    let defaults = UserDefaults.standard
    if let data = defaults.data(forKey: Key.constitution) {
      constitution = try? JSONDecoder().decode(Constitution.self, from: data)
    }
    if let data = defaults.data(forKey: Key.entries) {
      entries = (try? JSONDecoder().decode([EnergyEntry].self, from: data)) ?? []
    }
    if let data = defaults.data(forKey: Key.notes) {
      notes = (try? JSONDecoder().decode([ReflectionNote].self, from: data)) ?? []
    }
    // Notes once kept on a check-in become reflections of their own.
    if entries.contains(where: { $0.note != nil }) {
      for index in entries.indices {
        guard let text = entries[index].note else { continue }
        notes.append(ReflectionNote(date: entries[index].date, text: text, energy: entries[index].energy, phase: entries[index].phase))
        entries[index].note = nil
      }
      notes.sort { $0.date < $1.date }
      saveEntries()
      saveNotes()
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

  /// Today's reflections, earliest first.
  var todayNotes: [ReflectionNote] {
    notes.filter { Calendar.current.isDateInToday($0.date) }
  }

  /// Records how the person feels now. A change within the same part of the day replaces the
  /// earlier choice; a new part of the day adds to the day's rhythm.
  func record(_ energy: Energy, phase: DayPhase, season: Season) {
    if let last = entries.last, Calendar.current.isDateInToday(last.date), last.phase == phase.rawValue {
      entries.removeLast()
    }
    entries.append(EnergyEntry(date: .now, energy: energy, phase: phase.rawValue, season: season.rawValue))
    saveEntries()
  }

  /// Keeps a new reflection alongside today's feeling.
  func addReflection(_ text: String, phase: DayPhase) {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return }
    notes.append(ReflectionNote(date: .now, text: trimmed, energy: today?.energy, phase: phase.rawValue))
    saveNotes()
  }

  /// Changes the words of a kept reflection; empty words remove it.
  func updateReflection(_ note: ReflectionNote, text: String) {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
    if trimmed.isEmpty { notes.remove(at: index) } else { notes[index].text = trimmed }
    saveNotes()
  }

  func removeReflection(_ note: ReflectionNote) {
    notes.removeAll { $0.id == note.id }
    saveNotes()
  }

  private func saveNotes() {
    if let data = try? JSONEncoder().encode(notes) {
      UserDefaults.standard.set(data, forKey: Key.notes)
    }
  }

  private func saveEntries() {
    if let data = try? JSONEncoder().encode(entries) {
      UserDefaults.standard.set(data, forKey: Key.entries)
    }
  }
}
