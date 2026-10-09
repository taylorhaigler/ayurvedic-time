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
    case .mellow: Color(red: 0.45, green: 0.32, blue: 0.42)
    case .grounded: Color(red: 0.28, green: 0.38, blue: 0.22)
    case .balanced: Color(red: 0.46, green: 0.34, blue: 0.05)
    case .lively: Color(red: 0.56, green: 0.27, blue: 0.13)
    case .buzzing: Color(red: 0.60, green: 0.25, blue: 0.21)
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
  /// A feeling chosen on Today but not yet kept: it's only stored once a reflection goes with it.
  var pendingEnergy: Energy?
  /// Bumped when answers to patterns are cleared, so Reflections reads them again.
  private(set) var patternResponsesVersion = 0

  init() {
    defer {
      // For demos: launching with -fillSamples starts on a fresh sample year.
      if ProcessInfo.processInfo.arguments.contains("-fillSamples") { fillWithSampleReflections() }
    }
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

  /// Keeps a new reflection with the feeling it was written in. The feeling is stored only here,
  /// alongside the words, never on its own.
  func addReflection(_ text: String, feeling: Energy?, phase: DayPhase, season: Season) {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return }
    if let feeling { record(feeling, phase: phase, season: season) }
    notes.append(ReflectionNote(date: .now, text: trimmed, energy: feeling, phase: phase.rawValue))
    saveNotes()
    pendingEnergy = nil
  }

  /// Changes the words of a kept reflection; empty words remove it.
  func updateReflection(_ note: ReflectionNote, text: String) {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
    if trimmed.isEmpty { notes.remove(at: index) } else { notes[index].text = trimmed }
    saveNotes()
  }

  /// Keeps words with a feeling already kept, in that feeling's own moment.
  func addReflection(_ text: String, to entry: EnergyEntry) {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return }
    let energy = entries.first { $0.id == entry.id }?.energy ?? entry.energy
    notes.append(ReflectionNote(date: entry.date, text: trimmed, energy: energy, phase: entry.phase))
    notes.sort { $0.date < $1.date }
    saveNotes()
  }

  /// Changes a check-in's feeling.
  func changeFeeling(_ entry: EnergyEntry, to energy: Energy) {
    guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
    entries[index].energy = energy
    saveEntries()
  }

  /// Lets a check-in's feeling go.
  func removeFeeling(_ entry: EnergyEntry) {
    entries.removeAll { $0.id == entry.id }
    saveEntries()
  }

  /// Changes, or lets go of, the feeling kept with a reflection, and the check-in it was kept with.
  func changeFeeling(of note: ReflectionNote, to energy: Energy?) {
    guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
    let calendar = Calendar.current
    if let old = notes[index].energy,
       let paired = entries.firstIndex(where: {
         calendar.isDate($0.date, inSameDayAs: note.date) && $0.phase == note.phase && $0.energy == old
       }) {
      if let energy { entries[paired].energy = energy } else { entries.remove(at: paired) }
      saveEntries()
    }
    notes[index].energy = energy
    saveNotes()
  }

  func removeReflection(_ note: ReflectionNote) {
    notes.removeAll { $0.id == note.id }
    saveNotes()
  }

  // MARK: Testing

  /// Clears every check-in and reflection, for seeing Svara as a new person would.
  func removeAllReflections() {
    entries = []
    notes = []
    UserDefaults.standard.removeObject(forKey: "reflection.patternResponses")
    patternResponsesVersion += 1
    saveEntries()
    saveNotes()
  }

  /// Replaces the check-ins and reflections with three weeks of believable samples, ending
  /// yesterday, so patterns and threads have something to show.
  func fillWithSampleReflections() {
    let calendar = Calendar.current
    let words: [Energy: [String]] = [
      .grounded: [
        "A gentle evening, ready for sleep.", "Stayed in and journaled. Felt rooted.",
        "Slow walk after dinner. Heavy but content.", "Candle, tea and a long bath.",
        "Evening walk under the trees. Shoulders finally dropped.", "Cooked soup from scratch. Very settled.",
        "Phone off by nine. The quiet felt good.", "Stretched on the floor for twenty minutes. Back in my body.",
        "Watered the plants and sat with them a while.", "Long dinner, no rush. Felt held.",
        "Rain on the window, a blanket, a book.", "Warm milk with nutmeg before bed.",
      ],
      .balanced: [
        "Warm meal, calm mind.", "Unhurried lunch with a friend.",
        "Even keel right through the middle of the day.", "Clear and productive over lunch.",
        "Called my sister. Felt held and calm afterwards.", "Ate outside in the sun. Everything felt in its place.",
        "Finished one thing properly before starting the next.", "Steady day. Nothing pulled me off course.",
        "A good conversation and a good lunch.", "Took the long way back from the shop. Just right.",
        "Worked in one place all morning. Focused, not forced.",
      ],
      .lively: [
        "Up early, sketching ideas over coffee.", "Woke early and went for a run before work.",
        "Bright cold morning, cycled to the studio. Lots of ideas.", "Early swim. Felt light and strong.",
        "Sun through the curtains at six. Up and moving.", "Wrote three pages before breakfast.",
        "Danced in the kitchen while the kettle boiled.", "Fresh air, fast walk, a new idea for the project.",
        "Said yes to a spontaneous plan. Glad I did.", "Long ride along the river. Buzzing in a good way.",
      ],
      .buzzing: [
        "Restless after lunch, kept jumping between tasks.", "The wind picked up and so did my thoughts.",
        "Too many tabs open in my head this afternoon.", "Coffee too late again. Scattered and a little wired.",
        "Couldn't sit still in the meeting.", "Started four things, finished none.",
        "Skipped lunch and felt it by three.", "Heart racing before the presentation.",
        "Cold, dry wind all day. Couldn't settle.", "Scrolled for an hour instead of resting.",
        "Snapped at someone over nothing. Too hot, too rushed.",
      ],
      .mellow: [
        "Tired but content. Read a few pages and slept well.", "A quiet, slow morning.",
        "Low energy, but gentle with myself.", "Hard to get going. Stayed under the duvet a while.",
        "Grey morning, slow start, second cup of tea.", "Napped after lunch. Needed it.",
        "Heavy-headed until midday.", "Soft, sleepy evening. Early night.",
        "Dark outside by four. Wanted only to curl up.",
      ],
    ]
    // Moments right through the day, so every hour's dosha has a history of its own and a pattern
    // can be noticed whatever the time: dawn and afternoon (Vata), early morning and evening
    // (Kapha), late morning, midday and night (Pitta).
    let slots: [(hour: Int, minute: Int)] = [
      (5, 40), (7, 50), (10, 40), (12, 40), (15, 30), (18, 40), (20, 30), (22, 40),
    ]
    /// How these hours tend to feel, leaning a little with the season.
    func feelings(_ around: Dosha, hour: Int, _ season: Season) -> [Energy] {
      switch (around, season) {
      case (.vata, _) where hour < 7: [.lively, .mellow, .lively, .balanced]
      case (.vata, .autumn): [.buzzing, .buzzing, .lively, .buzzing, .balanced]
      case (.vata, .winter): [.mellow, .buzzing, .balanced, .mellow]
      case (.vata, _): [.buzzing, .lively, .balanced, .buzzing]
      case (.kapha, .winter) where hour < 12: [.mellow, .mellow, .grounded, .mellow, .lively]
      case (.kapha, _) where hour < 12: [.lively, .lively, .balanced, .lively, .mellow]
      case (.kapha, .winter): [.grounded, .mellow, .grounded, .grounded]
      case (.kapha, _): [.grounded, .grounded, .balanced, .grounded, .mellow]
      case (.pitta, .summer) where hour < 20: [.balanced, .buzzing, .lively, .balanced]
      case (.pitta, _) where hour < 20: [.balanced, .balanced, .lively, .balanced, .buzzing]
      case (.pitta, _): [.mellow, .grounded, .mellow, .buzzing]
      }
    }
    var newEntries: [EnergyEntry] = []
    var newNotes: [ReflectionNote] = []
    var used: [Energy: Int] = [:]
    let today = calendar.startOfDay(for: .now)
    // A year back to now: most days, four or five moments each, an uneven rhythm like a person's.
    for daysAgo in stride(from: 364, through: 0, by: -1) {
      guard let day = calendar.date(byAdding: .day, value: -daysAgo, to: today) else { continue }
      // A few quiet days each month, kept by no one.
      if daysAgo > 0 && (daysAgo * 7) % 11 == 0 { continue }
      for (index, slot) in slots.enumerated() {
        guard let date = calendar.date(bySettingHour: slot.hour, minute: slot.minute + (daysAgo % 4) * 5,
                                       second: 0, of: day) else { continue }
        // Today, every moment already passed, so "today so far" has something to notice.
        if daysAgo == 0 && date > .now { continue }
        if daysAgo > 0 && (daysAgo * 5 + index * 3) % 8 >= 5 { continue }
        let season = Season.at(date)
        let phase = DayPhase.at(date)
        let around = Dosha.at(hour: Double(slot.hour) + Double(slot.minute) / 60)
        let options = feelings(around, hour: slot.hour, season)
        let energy = options[(daysAgo + index * 2) % options.count]
        newEntries.append(EnergyEntry(date: date, energy: energy, phase: phase.rawValue, season: season.rawValue))
        // Every feeling kept has words with it, as in the app.
        if let lines = words[energy] {
          let count = used[energy, default: 0]
          used[energy] = count + 1
          newNotes.append(ReflectionNote(date: date.addingTimeInterval(120), text: lines[(count * 7) % lines.count],
                                         energy: energy, phase: phase.rawValue))
        }
      }
    }
    // Today opens with an early swim.
    if let first = newEntries.firstIndex(where: { calendar.isDateInToday($0.date) }) {
      newEntries[first].energy = .lively
      if let note = newNotes.firstIndex(where: { calendar.isDateInToday($0.date) }) {
        newNotes[note].text = "Woke up early and went for a swim."
        newNotes[note].energy = .lively
      }
    }
    entries = newEntries
    notes = newNotes
    pendingEnergy = nil
    // Fresh samples start with fresh patterns: earlier answers to them are let go.
    UserDefaults.standard.removeObject(forKey: "reflection.patternResponses")
    patternResponsesVersion += 1
    saveEntries()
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
