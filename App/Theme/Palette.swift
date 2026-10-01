import SwiftUI

/// The warm, organic palette used throughout Prana.
enum Palette {
  static let cream = Color(red: 0.984, green: 0.969, blue: 0.941)
  static let parchment = Color(red: 0.957, green: 0.937, blue: 0.898)
  static let ink = Color(red: 0.169, green: 0.165, blue: 0.149)
  static let softInk = Color(red: 0.388, green: 0.373, blue: 0.345)
  static let line = Color(red: 0.169, green: 0.165, blue: 0.149).opacity(0.12)

  /// A deepened "Branch" olive used for buttons and app chrome, distinct from the dosha colors.
  static let accent = Color(red: 0.384, green: 0.353, blue: 0.212)

  /// Deep Dive · #2A6B70
  static let deepDive = Color(red: 0.165, green: 0.420, blue: 0.439)
  static let deepDiveDeep = Color(red: 0.122, green: 0.325, blue: 0.341)
  /// Vintage · #DFC2AC
  static let vintage = Color(red: 0.875, green: 0.761, blue: 0.675)
  static let vintageDeep = Color(red: 0.561, green: 0.373, blue: 0.247)
  /// Sea Moss · #8BAB94
  static let seaMoss = Color(red: 0.545, green: 0.671, blue: 0.580)
  static let seaMossDeep = Color(red: 0.294, green: 0.420, blue: 0.333)
}
