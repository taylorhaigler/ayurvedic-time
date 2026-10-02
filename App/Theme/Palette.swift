import SwiftUI

/// The warm, organic palette used throughout Prana.
enum Palette {
  static let cream = Color(red: 0.984, green: 0.969, blue: 0.941)
  static let parchment = Color(red: 0.957, green: 0.937, blue: 0.898)
  static let ink = Color(red: 0.169, green: 0.165, blue: 0.149)
  static let softInk = Color(red: 0.388, green: 0.373, blue: 0.345)
  static let line = Color(red: 0.169, green: 0.165, blue: 0.149).opacity(0.12)

  /// A deep gold for headings, icons and buttons.
  static let accent = Color(red: 0.541, green: 0.392, blue: 0.125)

  /// Teal · #00515B
  static let teal = Color(red: 0.0, green: 0.318, blue: 0.357)
  static let tealDeep = Color(red: 0.0, green: 0.247, blue: 0.282)
  /// Flamingo · #EEC7BE
  static let flamingo = Color(red: 0.933, green: 0.780, blue: 0.745)
  static let flamingoDeep = Color(red: 0.561, green: 0.302, blue: 0.255)
  /// Mango · #E2B055
  static let mango = Color(red: 0.886, green: 0.690, blue: 0.333)
  static let mangoDeep = Color(red: 0.420, green: 0.294, blue: 0.055)
  /// Sky · #DCF4F7
  static let sky = Color(red: 0.863, green: 0.957, blue: 0.969)
}
