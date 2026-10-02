import SwiftUI

/// A line-art arch framing a dosha's elemental symbol, with small sparkles above.
struct DoshaEmblem: View {
  var dosha: Dosha
  var size: CGFloat = 96
  var twinkles = false
  /// Plays the dosha's breeze, embers or ripples inside the arch, with a matching sway, flicker or bob.
  var isAlive = false

  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(TuningSettings.self) private var settings

  private var isMoving: Bool { isAlive && settings.answerMotion && !reduceMotion }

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
        if isMoving {
          ElementalMotion(dosha: dosha, isActive: true, speed: settings.motionSpeed, ink: dosha.onColor)
            .clipShape(ArchShape())
        }
        TimelineView(.animation(paused: !isMoving)) { context in
          Image(systemName: dosha.symbol)
            .font(.system(size: size * 0.32, weight: .ultraLight))
            .foregroundStyle(dosha.onColor)
            .modifier(SymbolMotion(dosha: dosha, time: isMoving ? context.date.timeIntervalSinceReferenceDate * settings.motionSpeed : nil))
            .offset(y: size * 0.06)
        }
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
