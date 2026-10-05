import SwiftUI

/// Three overlapping orbs introducing Vata, Pitta and Kapha. They breathe slowly, out of step
/// with one another; tap one to learn more.
struct DoshaTrio: View {
  /// When false, the orbs are hidden so the five elements can gather into them.
  var isFormed = true
  var onSelect: (Dosha) -> Void

  @State private var ripples: [Dosha: Int] = [:]
  @Environment(TuningSettings.self) private var settings
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    ZStack {
      orb(.pitta, phase: 0, drift: CGSize(width: 4, height: -8))
        .offset(Self.center(of: .pitta))
      orb(.vata, phase: 1.4, drift: CGSize(width: -8, height: 4))
        .offset(Self.center(of: .vata))
      orb(.kapha, phase: 2.8, drift: CGSize(width: 8, height: 6))
        .offset(Self.center(of: .kapha))
    }
    .frame(width: 320, height: 310)
  }

  /// Where each dosha's orb sits, relative to the center of the trio.
  static func center(of dosha: Dosha) -> CGSize {
    switch dosha {
    case .pitta: CGSize(width: 30, height: -74)
    case .vata: CGSize(width: -58, height: 20)
    case .kapha: CGSize(width: 62, height: 50)
    }
  }

  private func orb(_ dosha: Dosha, phase: Double, drift: CGSize) -> some View {
    Button {
      ripples[dosha, default: 0] += 1
      onSelect(dosha)
    } label: {
      TimelineView(.animation(paused: reduceMotion)) { context in
        // One full, slow breath: an inhale and exhale.
        let time = context.date.timeIntervalSinceReferenceDate
        let wave = (sin(time * 2 * .pi / max(settings.breathDuration, 1) + phase) + 1) / 2
        let depth = settings.breathDepth
        let breath = reduceMotion ? 0.5 : 0.5 + (wave - 0.5) * depth

        ZStack {
          Circle()
            .fill(dosha.color.opacity(0.35))
            .frame(width: 170, height: 170)
            .blur(radius: 18)
            .scaleEffect(1 + breath * 0.28)
            .opacity(0.4 + breath * 0.6)
          Circle()
            .fill(
              LinearGradient(
                colors: [dosha.color.mix(with: .white, by: 0.12), dosha.color],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
              )
            )
            .frame(width: 150, height: 150)
            .blur(radius: 9)
            .opacity(0.92)
            .scaleEffect(0.86 + breath * 0.22)
          ripple(dosha)
          // Kept within the orb: the tagline wraps onto two short lines instead of spilling past the edge.
          VStack(spacing: 3) {
            Text(dosha.name)
              .font(.fraunces(26, relativeTo: .title2))
              .lineLimit(1)
              .minimumScaleFactor(0.8)
            // Every tagline breaks before the "&", so all three sit on two matching lines.
            Text(dosha.tagline.replacingOccurrences(of: " & ", with: "\n& "))
              .font(.manrope(10, .semibold, relativeTo: .caption2))
              .multilineTextAlignment(.center)
              .lineLimit(2)
              .minimumScaleFactor(0.85)
              .opacity(0.85)
          }
          .frame(width: 96)
          .foregroundStyle(Palette.ink)
          .scaleEffect(0.96 + breath * 0.06)
        }
        .offset(x: drift.width * breath, y: drift.height * breath)
      }
      .scaleEffect(isFormed ? 1 : 0.2)
      .opacity(isFormed ? 1 : 0)
      .contentShape(.circle.inset(by: 40))
    }
    .buttonStyle(OrbButtonStyle())
    .disabled(!isFormed)
    .accessibilityHidden(!isFormed)
    .accessibilityLabel("\(dosha.name), \(dosha.tagline)")
    .accessibilityHint("Learn about \(dosha.name)")
    .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: ripples[dosha, default: 0]) { _, _ in
      settings.haptics
    }
  }

  private func ripple(_ dosha: Dosha) -> some View {
    Circle()
      .strokeBorder(dosha.color, lineWidth: 1.5)
      .frame(width: 150, height: 150)
      .keyframeAnimator(initialValue: 1.0, trigger: ripples[dosha, default: 0]) { ring, progress in
        ring
          .scaleEffect(1 + progress * 0.6)
          .opacity(1 - progress)
      } keyframes: { _ in
        MoveKeyframe(0)
        CubicKeyframe(1, duration: 0.9)
      }
  }
}

/// Gently squishes an orb while it's pressed.
private struct OrbButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed ? 0.92 : 1)
      .animation(.bouncy, value: configuration.isPressed)
  }
}
