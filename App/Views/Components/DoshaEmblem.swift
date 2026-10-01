import SwiftUI

/// A line-art arch framing a dosha's elemental symbol, with small sparkles above.
struct DoshaEmblem: View {
  var dosha: Dosha
  var size: CGFloat = 96
  var twinkles = false

  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    VStack(spacing: size * 0.06) {
      HStack(spacing: size * 0.05) {
        sparkle(scale: 0.08)
        sparkle(scale: 0.12)
        sparkle(scale: 0.08)
      }
      ZStack {
        ArchShape()
          .fill(LinearGradient(colors: [dosha.color, dosha.color.mix(with: Palette.cream, by: 0.25)], startPoint: .top, endPoint: .bottom))
        ArchShape()
          .stroke(dosha.deepColor.opacity(0.7), lineWidth: 1)
        ArchShape()
          .stroke(dosha.onColor.opacity(0.5), lineWidth: 0.75)
          .padding(size * 0.07)
        Image(systemName: dosha.symbol)
          .font(.system(size: size * 0.32, weight: .ultraLight))
          .foregroundStyle(dosha.onColor)
          .offset(y: size * 0.06)
      }
      .frame(width: size, height: size * 1.2)
      Image(systemName: "diamond")
        .font(.system(size: size * 0.07, weight: .light))
        .foregroundStyle(dosha.deepColor.opacity(0.6))
    }
    .accessibilityHidden(true)
  }

  private func sparkle(scale: CGFloat) -> some View {
    Image(systemName: "sparkle")
      .font(.system(size: size * scale, weight: .light))
      .foregroundStyle(dosha.deepColor.opacity(0.7))
      .symbolEffect(.pulse, options: .repeating, isActive: twinkles && !reduceMotion)
  }
}
