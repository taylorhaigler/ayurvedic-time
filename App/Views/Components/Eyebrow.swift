import SwiftUI

/// A small, tracked uppercase label used above headings.
struct Eyebrow: View {
  var text: String
  var color: Color = Palette.accent
  /// A larger size where an eyebrow leads a whole page, as on the welcome.
  var size: CGFloat?

  init(_ text: String, color: Color = Palette.accent, size: CGFloat? = nil) {
    self.text = text
    self.color = color
    self.size = size
  }

  var body: some View {
    Text(text.uppercased())
      .font(size.map { .manrope($0, .bold, relativeTo: .caption) } ?? .eyebrow)
      .tracking(size.map { $0 * 0.13 } ?? 1.6)
      .foregroundStyle(color)
  }
}
