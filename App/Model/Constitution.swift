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
      case .vata: return "Vata is the energy of air and space, traditionally the force behind movement, from breath to thought. People with a lot of Vata are often described as light on their feet, quick to imagine and quick to change, with energy that arrives in bright bursts, like the wind."
      case .pitta: return "Pitta is the energy of fire and water, traditionally the force of transformation, turning food into energy and experience into understanding. People with a lot of Pitta are often described as focused, warm and driven, with a sharp mind and a strong sense of purpose, like the midday sun."
      case .kapha: return "Kapha is the energy of earth and water, traditionally the force behind structure, strength and steadiness. People with a lot of Kapha are often described as calm, patient and caring, slow to change and deeply loyal, like fertile ground."
      }
    case .dual:
      switch Set(dominant) {
      case [.vata, .pitta]: return "Your blend carries the air of Vata and the fire of Pitta. It's often described as imagination paired with focus: ideas arrive quickly, with the drive to act on them, like wind fanning a flame."
      case [.pitta, .kapha]: return "Your blend carries the fire of Pitta and the earth of Kapha. It's often described as sharp focus paired with deep endurance: warm yet grounded, like sun on fertile soil."
      default: return "Your blend carries the air of Vata and the earth of Kapha, two cool energies. It's often described as light and imaginative one moment, calm and steady the next, like mist settling over hills."
      }
    case .tridoshic:
      return "All three doshas meet in near-equal measure in your blend. It's often described as drawing on Vata's creativity, Pitta's focus and Kapha's steadiness as each moment calls for it, like the full cycle of a day."
    }
  }

  /// The overview in brief, for the reveal: the elements and one image of the blend.
  var brief: String {
    switch kind {
    case .single:
      switch dominant[0] {
      case .vata: return "Vata is the energy of air and space, often described as light, quick to imagine and quick to change, like the wind."
      case .pitta: return "Pitta is the energy of fire and water, often described as focused, warm and driven, like the midday sun."
      case .kapha: return "Kapha is the energy of earth and water, often described as calm, patient and steady, like fertile ground."
      }
    case .dual:
      switch Set(dominant) {
      case [.vata, .pitta]: return "Your blend carries the air of Vata and the fire of Pitta, often described as imagination paired with focus, like wind fanning a flame."
      case [.pitta, .kapha]: return "Your blend carries the fire of Pitta and the earth of Kapha, often described as sharp focus paired with deep endurance, like sun on fertile soil."
      default: return "Your blend carries the air of Vata and the earth of Kapha, often described as light one moment and steady the next, like mist settling over hills."
      }
    case .tridoshic:
      return "All three doshas meet in near-equal measure in your blend, drawing on creativity, focus and steadiness as each moment calls for it."
    }
  }

  enum Kind {
    case single
    case dual
    case tridoshic
  }
}
