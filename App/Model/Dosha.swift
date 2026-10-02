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
    case .vata: Palette.lilac
    case .pitta: Palette.starburst
    case .kapha: Palette.petal
    }
  }

  /// A deeper shade with enough contrast for text on cream.
  var deepColor: Color {
    switch self {
    case .vata: Palette.lilacDeep
    case .pitta: Palette.starburstDeep
    case .kapha: Palette.petalDeep
    }
  }

  /// A color that reads clearly on top of the full dosha color.
  var onColor: Color {
    switch self {
    case .vata: Palette.lilacDeep
    case .pitta: Palette.starburstDeep
    case .kapha: Palette.petalDeep
    }
  }

  /// An opaque wash of the dosha color mixed into cream. The amount is scaled so that
  /// Lilac, Starburst and Petal read with similar visual weight.
  func tint(_ amount: Double) -> Color {
    let strength = switch self {
    case .vata: 2.0
    case .pitta: 1.9
    case .kapha: 1.9
    }
    return Palette.cream.mix(with: color, by: min(amount * strength, 1))
  }

  var profile: DoshaProfile { DoshaProfile.profile(for: self) }
}
