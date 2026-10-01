import SwiftUI

/// Three soft, overlapping orbs introducing Vata, Pitta and Kapha.
struct DoshaTrio: View {
  @State private var isBreathing = false
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    ZStack {
      orb(.pitta)
        .offset(x: 30, y: -78)
      orb(.vata)
        .offset(x: -62, y: 18)
      orb(.kapha)
        .offset(x: 66, y: 50)
    }
    .frame(width: 320, height: 300)
    .onAppear {
      guard !reduceMotion else { return }
      withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
        isBreathing = true
      }
    }
    .accessibilityElement(children: .combine)
  }

  private func orb(_ dosha: Dosha) -> some View {
    ZStack {
      Circle()
        .fill(
          RadialGradient(
            colors: [dosha.color.opacity(0.55), dosha.color.opacity(0.22), dosha.color.opacity(0)],
            center: .center,
            startRadius: 10,
            endRadius: 95
          )
        )
        .frame(width: 190, height: 190)
        .scaleEffect(isBreathing ? 1.05 : 0.96)
      VStack(spacing: 2) {
        Text(dosha.name)
          .font(.fraunces(26, relativeTo: .title2))
          .foregroundStyle(Palette.ink)
        Text(dosha.tagline)
          .font(.manrope(10, .medium, relativeTo: .caption2))
          .foregroundStyle(Palette.softInk)
      }
    }
  }
}
