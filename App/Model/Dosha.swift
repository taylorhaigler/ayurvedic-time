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
    case .vata: Palette.lavender
    case .pitta: Palette.gold
    case .kapha: Palette.teal
    }
  }

  /// A deeper shade with enough contrast for text on cream.
  var deepColor: Color {
    switch self {
    case .vata: Palette.lavenderDeep
    case .pitta: Palette.goldDeep
    case .kapha: Palette.tealDeep
    }
  }

  var profile: DoshaProfile { DoshaProfile.profile(for: self) }
}
