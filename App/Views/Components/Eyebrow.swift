import SwiftUI

/// A small, tracked uppercase label used above headings.
struct Eyebrow: View {
  var text: String
  var color: Color = Palette.sage

  init(_ text: String, color: Color = Palette.sage) {
    self.text = text
    self.color = color
  }

  var body: some View {
    Text(text.uppercased())
      .font(.eyebrow)
      .tracking(1.6)
      .foregroundStyle(color)
  }
}
