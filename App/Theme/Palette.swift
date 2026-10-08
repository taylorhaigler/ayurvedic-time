import SwiftUI

/// The warm, organic palette used throughout Dosha.
enum Palette {
  static let cream = Color(red: 0.984, green: 0.969, blue: 0.941)
  static let parchment = Color(red: 0.957, green: 0.937, blue: 0.898)
  static let ink = Color(red: 0.169, green: 0.165, blue: 0.149)
  static let softInk = Color(red: 0.375, green: 0.360, blue: 0.332)
  static let line = Color(red: 0.169, green: 0.165, blue: 0.149).opacity(0.12)

  /// A deep gold for headings, icons and buttons, dark enough for small text on every hour's sky
  /// (WCAG AA, 4.5:1).
  static let accent = Color(red: 0.479, green: 0.334, blue: 0.037)

  /// Lilac · #CEAABB
  static let lilac = Color(red: 0.808, green: 0.667, blue: 0.733)
  static let lilacDeep = Color(red: 0.400, green: 0.259, blue: 0.333)
  /// Starburst · #FCB870
  static let starburst = Color(red: 0.988, green: 0.722, blue: 0.439)
  static let starburstDeep = Color(red: 0.498, green: 0.298, blue: 0.059)
  /// Petal · #F7AB8D
  static let petal = Color(red: 0.969, green: 0.671, blue: 0.553)
  static let petalDeep = Color(red: 0.533, green: 0.243, blue: 0.161)
  /// Peachy · #FBD3C1
  static let peachy = Color(red: 0.984, green: 0.827, blue: 0.757)

  /// A neutral warm sand for the evaluation's answers, so no answer is coloured by its dosha.
  static let sand = Color(red: 0.914, green: 0.863, blue: 0.776)
  static let sandDeep = Color(red: 0.400, green: 0.310, blue: 0.196)
}
