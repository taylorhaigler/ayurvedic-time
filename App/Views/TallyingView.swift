import SwiftUI

/// A brief, calming interlude while the answers are gathered: three orbs circle and drift together.
struct TallyingView: View {
  @State private var isSpinning = false
  @State private var isGathered = false
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    VStack(spacing: 36) {
      ZStack {
        ForEach(Array(Dosha.allCases.enumerated()), id: \.element) { offset, dosha in
          // Soft, glowing orbs with blurred edges, like the dosha orbs on the home screen.
          ZStack {
            Circle()
              .fill(dosha.color.opacity(0.35))
              .frame(width: 96, height: 96)
              .blur(radius: 14)
            Circle()
              .fill(LinearGradient(
                colors: [dosha.color.mix(with: .white, by: 0.12), dosha.color],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
              ))
              .frame(width: 76, height: 76)
              .blur(radius: 6)
              .opacity(0.92)
          }
            .offset(y: isGathered ? -14 : -58)
            .rotationEffect(.degrees(Double(offset) * 120))
        }
      }
      .rotationEffect(.degrees(isSpinning ? 360 : 0))
      .frame(width: 200, height: 200)

      Text("Tallying your answers…")
        .font(.fraunces(20, .italic, relativeTo: .title3))
        .foregroundStyle(Palette.softInk)
    }
    .accessibilityElement(children: .combine)
    .onAppear {
      guard !reduceMotion else { return }
      withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
        isSpinning = true
      }
      withAnimation(.easeInOut(duration: 2)) {
        isGathered = true
      }
    }
  }
}
