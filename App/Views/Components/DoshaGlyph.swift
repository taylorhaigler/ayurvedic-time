import SwiftUI

/// A tiny abstract mark of three overlapping circles, one for each dosha.
struct DoshaGlyph: View {
  var size: CGFloat = 18

  var body: some View {
    let dot = size * 0.58
    ZStack {
      Circle().fill(Dosha.pitta.color)
        .frame(width: dot, height: dot)
        .offset(y: -size * 0.2)
      Circle().fill(Dosha.vata.color.opacity(0.85))
        .frame(width: dot, height: dot)
        .offset(x: -size * 0.2, y: size * 0.14)
      Circle().fill(Dosha.kapha.color.opacity(0.9))
        .frame(width: dot, height: dot)
        .offset(x: size * 0.2, y: size * 0.14)
    }
    .frame(width: size, height: size)
    .accessibilityHidden(true)
  }
}
