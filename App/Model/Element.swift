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
    case .ether: Palette.lilac.mix(with: Palette.cream, by: 0.5)
    case .air: Palette.lilac
    case .fire: Palette.starburst
    case .water: Palette.peachy
    case .earth: Palette.petal
    }
  }

  var onColor: Color {
    switch self {
    case .ether, .air: Palette.lilacDeep
    case .fire: Palette.starburstDeep
    case .water, .earth: Palette.petalDeep
    }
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
