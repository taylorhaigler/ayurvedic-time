import SwiftUI

/// A quality chip that flips over, like a card, to reveal a one-line meaning.
struct QualityChip: View {
  var quality: DoshaProfile.Quality
  var dosha: Dosha

  @State private var isShowingMeaning = false
  @State private var angle = 0.0
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    Button(action: flip) {
      Group {
        if isShowingMeaning {
          HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(quality.name)
              .font(.manrope(13, .bold, relativeTo: .footnote))
            Text(quality.meaning)
              .font(.fraunces(14, .italic, relativeTo: .footnote))
              .fixedSize(horizontal: false, vertical: true)
          }
          .multilineTextAlignment(.leading)
          .padding(.horizontal, 14)
          .padding(.vertical, 8)
          .background(dosha.tint(0.26), in: .rect(cornerRadius: 16, style: .continuous))
        } else {
          Text(quality.name)
            .font(.manrope(13, .semibold, relativeTo: .footnote))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(dosha.tint(0.16), in: .capsule)
        }
      }
      .foregroundStyle(dosha.deepColor)
      .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(isShowingMeaning ? "\(quality.name): \(quality.meaning)" : quality.name)
    .accessibilityHint(isShowingMeaning ? "Hides the meaning" : "Shows what this quality means")
  }

  private func flip() {
    guard !reduceMotion else {
      withAnimation(.smooth) { isShowingMeaning.toggle() }
      return
    }
    Task {
      // Turn edge-on, swap faces, then turn the rest of the way.
      withAnimation(.easeIn(duration: 0.16)) { angle = 90 }
      try? await Task.sleep(for: .seconds(0.16))
      var swap = Transaction()
      swap.disablesAnimations = true
      withTransaction(swap) {
        isShowingMeaning.toggle()
        angle = -90
      }
      withAnimation(.bouncy(duration: 0.4, extraBounce: 0.1)) { angle = 0 }
    }
  }
}
