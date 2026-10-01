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
          Circle()
            .fill(dosha.color.opacity(0.9))
            .frame(width: 70, height: 70)
            .blur(radius: 1.5)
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
