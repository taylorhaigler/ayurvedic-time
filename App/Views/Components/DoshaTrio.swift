import SwiftUI

/// Three soft, overlapping orbs introducing Vata, Pitta and Kapha. Tap one to learn more.
struct DoshaTrio: View {
  var onSelect: (Dosha) -> Void

  @State private var isBreathing = false
  @State private var ripples: [Dosha: Int] = [:]
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    ZStack {
      orb(.pitta, breathDelay: 0)
        .offset(x: 30, y: -78)
      orb(.vata, breathDelay: 0.6)
        .offset(x: -62, y: 18)
      orb(.kapha, breathDelay: 1.2)
        .offset(x: 66, y: 50)
    }
    .frame(width: 320, height: 300)
    .onAppear {
      guard !reduceMotion else { return }
      isBreathing = true
    }
  }

  private func orb(_ dosha: Dosha, breathDelay: Double) -> some View {
    Button {
      ripples[dosha, default: 0] += 1
      onSelect(dosha)
    } label: {
      ZStack {
        Circle()
          .fill(
            RadialGradient(
              colors: [dosha.tint(0.6), dosha.tint(0.25), dosha.tint(0)],
              center: .center,
              startRadius: 10,
              endRadius: 95
            )
          )
          .frame(width: 190, height: 190)
          .scaleEffect(isBreathing ? 1.05 : 0.95)
          .animation(
            isBreathing ? .easeInOut(duration: 4).repeatForever(autoreverses: true).delay(breathDelay) : .default,
            value: isBreathing
          )
        Circle()
          .strokeBorder(dosha.deepColor.opacity(0.5), lineWidth: 1)
          .frame(width: 90, height: 90)
          .keyframeAnimator(initialValue: 1.0, trigger: ripples[dosha, default: 0]) { ring, progress in
            ring
              .scaleEffect(1 + progress * 1.1)
              .opacity(1 - progress)
          } keyframes: { _ in
            MoveKeyframe(0)
            CubicKeyframe(1, duration: 0.9)
          }
        VStack(spacing: 2) {
          Text(dosha.name)
            .font(.fraunces(26, relativeTo: .title2))
            .foregroundStyle(Palette.ink)
          Text(dosha.tagline)
            .font(.manrope(10, .medium, relativeTo: .caption2))
            .foregroundStyle(Palette.softInk)
        }
      }
      .contentShape(.circle.inset(by: 40))
    }
    .buttonStyle(OrbButtonStyle())
    .accessibilityLabel("\(dosha.name), \(dosha.tagline)")
    .accessibilityHint("Learn about \(dosha.name)")
    .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: ripples[dosha, default: 0])
  }
}

/// Gently squishes an orb while it's pressed.
private struct OrbButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed ? 0.94 : 1)
      .animation(.bouncy, value: configuration.isPressed)
  }
}
