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
    case .vata: Palette.teal
    case .pitta: Palette.flamingo
    case .kapha: Palette.mango
    }
  }

  /// A deeper shade with enough contrast for text on cream.
  var deepColor: Color {
    switch self {
    case .vata: Palette.tealDeep
    case .pitta: Palette.flamingoDeep
    case .kapha: Palette.mangoDeep
    }
  }

  /// A color that reads clearly on top of the full dosha color.
  var onColor: Color {
    switch self {
    case .vata: Palette.cream
    case .pitta: Palette.flamingoDeep
    case .kapha: Palette.mangoDeep
    }
  }

  /// An opaque wash of the dosha color mixed into cream. The amount is scaled so that
  /// the light Flamingo and the dark Teal read with similar visual weight.
  func tint(_ amount: Double) -> Color {
    let strength = switch self {
    case .vata: 1.0
    case .pitta: 2.6
    case .kapha: 1.6
    }
    return Palette.cream.mix(with: color, by: min(amount * strength, 1))
  }

  var profile: DoshaProfile { DoshaProfile.profile(for: self) }
}
