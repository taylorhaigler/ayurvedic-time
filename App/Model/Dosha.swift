import SwiftUI

/// One of the three Ayurvedic mind-body energies.
enum Dosha: String, CaseIterable, Identifiable, Codable {
  case vata
  case pitta
  case kapha

  var id: Self { self }

  var name: String {
    switch self {
    case .vata: "Vata"
    case .pitta: "Pitta"
    case .kapha: "Kapha"
    }
  }

  var tagline: String {
    switch self {
    case .vata: "Movement & Creativity"
    case .pitta: "Fire & Transformation"
    case .kapha: "Stability & Nourishment"
    }
  }

  var elements: String {
    switch self {
    case .vata: "Air + Ether"
    case .pitta: "Fire + Water"
    case .kapha: "Earth + Water"
    }
  }

  var symbol: String {
    switch self {
    case .vata: "wind"
    case .pitta: "flame"
    case .kapha: "leaf"
    }
  }

  var color: Color {
    switch self {
    case .vata: Palette.deepDive
    case .pitta: Palette.vintage
    case .kapha: Palette.seaMoss
    }
  }

  /// A deeper shade with enough contrast for text on cream.
  var deepColor: Color {
    switch self {
    case .vata: Palette.deepDiveDeep
    case .pitta: Palette.vintageDeep
    case .kapha: Palette.seaMossDeep
    }
  }

  /// A translucent wash of the dosha color. The amount is scaled so that the
  /// light Vintage and the dark Deep Dive read with similar visual weight.
  func tint(_ amount: Double) -> Color {
    let strength = switch self {
    case .vata: 0.9
    case .pitta: 2.2
    case .kapha: 1.5
    }
    return color.opacity(min(amount * strength, 1))
  }

  var profile: DoshaProfile { DoshaProfile.profile(for: self) }
}
