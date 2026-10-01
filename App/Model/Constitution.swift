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

  enum Kind {
    case single
    case dual
    case tridoshic
  }
}
