import SwiftUI

/// Fraunces for display and headings, Manrope for body copy.
/// Both scale with Dynamic Type relative to a system text style, and with the screen size.
extension Font {
  enum FrauncesWeight: String {
    case regular = "Fraunces-Regular"
    case medium = "Fraunces-Medium"
    case semibold = "Fraunces-SemiBold"
    case italic = "Fraunces-Italic"
  }

  enum ManropeWeight: String {
    case regular = "Manrope-Regular"
    case medium = "Manrope-Medium"
    case semibold = "Manrope-SemiBold"
    case bold = "Manrope-Bold"
  }

  static func fraunces(_ size: CGFloat, _ weight: FrauncesWeight = .regular, relativeTo style: TextStyle = .body) -> Font {
    .custom(weight.rawValue, size: readable(size), relativeTo: style)
  }

  static func manrope(_ size: CGFloat, _ weight: ManropeWeight = .regular, relativeTo style: TextStyle = .body) -> Font {
    .custom(weight.rawValue, size: readable(size), relativeTo: style)
  }

  /// The size for this screen: smaller phones scale type down a little, but never below 12pt, so
  /// small labels stay readable before Dynamic Type adds anything.
  static func readable(_ size: CGFloat) -> CGFloat {
    max(size * LayoutScale.factor, min(size, 12))
  }

  /// Small, widely tracked uppercase labels like "DOSHA EVALUATION".
  static let eyebrow = Font.manrope(13, .bold, relativeTo: .caption)
}
