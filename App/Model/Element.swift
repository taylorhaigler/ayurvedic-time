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
    case .ether: Palette.sky
    case .air: Palette.teal.mix(with: Palette.sky, by: 0.35)
    case .fire: Palette.flamingo.mix(with: Palette.flamingoDeep, by: 0.25)
    case .water: Palette.sky.mix(with: Palette.teal, by: 0.25)
    case .earth: Palette.mango
    }
  }

  var onColor: Color {
    switch self {
    case .air: Palette.cream
    case .fire: Palette.flamingoDeep
    case .ether, .water: Palette.tealDeep
    case .earth: Palette.mangoDeep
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
