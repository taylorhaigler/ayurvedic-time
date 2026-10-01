import SwiftUI

/// One of the five great elements (pancha mahabhuta) from which the doshas arise.
enum Element: String, CaseIterable, Identifiable {
  case ether
  case air
  case fire
  case water
  case earth

  var id: Self { self }

  var name: String { rawValue.capitalized }

  var symbol: String {
    switch self {
    case .ether: "sparkles"
    case .air: "wind"
    case .fire: "flame"
    case .water: "drop"
    case .earth: "mountain.2"
    }
  }

  var color: Color {
    switch self {
    case .ether: Palette.deepDive.mix(with: Palette.cream, by: 0.45)
    case .air: Palette.deepDive
    case .fire: Palette.vintage.mix(with: Palette.vintageDeep, by: 0.25)
    case .water: Palette.seaMoss.mix(with: Palette.deepDive, by: 0.35)
    case .earth: Palette.seaMoss
    }
  }

  var onColor: Color {
    self == .fire ? Palette.vintageDeep : Palette.cream
  }
}

extension Dosha {
  /// The two elements that combine to form this dosha.
  var elementPair: [Element] {
    switch self {
    case .vata: [.ether, .air]
    case .pitta: [.fire, .water]
    case .kapha: [.water, .earth]
    }
  }
}
