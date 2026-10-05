import Foundation

/// The outcome of an evaluation: how strongly each dosha is expressed.
struct Constitution: Codable, Hashable {
  var scores: [Dosha: Int]
  var date: Date

  /// A secondary dosha counts as dominant when it scores at least this share of the leading one.
  /// Adjustable from the hidden settings pane.
  private static var closeness: Double {
    let defaults = UserDefaults.standard
    let key = TuningSettings.Key.blendThreshold
    return defaults.object(forKey: key) == nil ? TuningSettings.Default.blendThreshold : defaults.double(forKey: key)
  }

  var total: Int { scores.values.reduce(0, +) }

  func score(for dosha: Dosha) -> Int { scores[dosha] ?? 0 }

  func share(of dosha: Dosha) -> Double {
    total == 0 ? 0 : Double(score(for: dosha)) / Double(total)
  }

  /// Doshas ordered from strongest to weakest.
  var ranked: [Dosha] {
    Dosha.allCases.sorted { score(for: $0) > score(for: $1) }
  }

  /// One, two or all three doshas that shape this constitution.
  var dominant: [Dosha] {
    let ranked = ranked
    guard let top = ranked.first, score(for: top) > 0 else { return [] }
    let threshold = Double(score(for: top)) * Self.closeness
    return ranked.filter { Double(score(for: $0)) >= threshold }
  }

  var kind: Kind {
    switch dominant.count {
    case 3: .tridoshic
    case 2: .dual
    default: .single
    }
  }

  var title: String {
    switch kind {
    case .tridoshic: "Tridoshic"
    case .single, .dual: dominant.map(\.name).joined(separator: "–")
    }
  }

  var subtitle: String {
    switch kind {
    case .single:
      "Your constitution is mostly \(dominant[0].name), the energy of \(dominant[0].tagline.lowercased())."
    case .dual:
      "Two energies lead in you, \(dominant[0].name) and \(dominant[1].name), woven together."
    case .tridoshic:
      "All three doshas live in you in near-equal measure, a rare, naturally balanced blend."
    }
  }

  /// A short, descriptive introduction to the constitution: what it is, not what to do.
  var overview: String {
    switch kind {
    case .single:
      switch dominant[0] {
      case .vata: return "Vata is the energy of air and space, the force behind every movement in you, from breath to thought. You tend to be light on your feet, quick to imagine and quick to change, with energy that arrives in bright bursts. Like the wind, you bring freshness wherever you go."
      case .pitta: return "Pitta is the energy of fire and water, the force of transformation that turns food into energy and experience into understanding. You tend to be focused, warm and driven, with a sharp mind and a strong sense of purpose. Like the midday sun, you bring clarity and heat."
      case .kapha: return "Kapha is the energy of earth and water, the force that gives you structure, strength and steadiness. You tend to be calm, patient and caring, slow to change and deeply loyal once committed. Like fertile ground, you offer stability and nourishment to those around you."
      }
    case .dual:
      switch Set(dominant) {
      case [.vata, .pitta]: return "You carry the air of Vata and the fire of Pitta. Ideas arrive quickly and you have the drive to act on them, a blend of imagination and focus. Like wind fanning a flame, you move with energy and spark."
      case [.pitta, .kapha]: return "You carry the fire of Pitta and the earth of Kapha. You pair sharp focus with deep endurance: ambitious yet steady, warm yet grounded. Like sun on fertile soil, you bring both drive and staying power."
      default: return "You carry the air of Vata and the earth of Kapha, two cool energies that meet in you. You can be light and imaginative one moment, calm and steady the next. Like mist settling over hills, you hold both movement and stillness."
      }
    case .tridoshic:
      return "All three doshas live in you in near-equal measure, a rare and balanced blend. You can draw on Vata's creativity, Pitta's focus and Kapha's steadiness as each moment calls for it. Like the full cycle of a day, you move through every quality in turn."
    }
  }

  enum Kind {
    case single
    case dual
    case tridoshic
  }
}
