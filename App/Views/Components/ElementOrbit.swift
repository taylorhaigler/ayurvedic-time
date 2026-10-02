import SwiftUI

/// A dosha's two elements circling its arch for a moment before drifting in and merging with it,
/// echoing the five elements on the home screen.
struct ElementOrbit: View {
  var dosha: Dosha
  /// Horizontal radius of the orbit, in points.
  var radius: CGFloat
  var delay: Double = 0
  var onMerge: () -> Void = {}

  @State private var isVisible = false
  @State private var isMerged = false
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    TimelineView(.animation(paused: isMerged || reduceMotion)) { context in
      let time = context.date.timeIntervalSinceReferenceDate
      ZStack {
        ForEach(Array(dosha.elementPair.enumerated()), id: \.offset) { index, element in
          let angle = time * 1.5 + Double(index) * .pi
          badge(element)
            .offset(x: cos(angle) * radius, y: sin(angle) * radius * 0.42)
            // Elements passing behind the arch dim slightly, for a sense of depth.
            .opacity(sin(angle) < 0 ? 0.65 : 1)
        }
      }
    }
    .scaleEffect(isMerged ? 0.05 : 1)
    .opacity(isVisible && !isMerged ? 1 : 0)
    .allowsHitTesting(false)
    .accessibilityHidden(true)
    .task {
      guard !reduceMotion else { return }
      try? await Task.sleep(for: .seconds(0.4 + delay))
      withAnimation(.smooth(duration: 0.6)) { isVisible = true }
      try? await Task.sleep(for: .seconds(2.4))
      withAnimation(.smooth(duration: 0.8)) { isMerged = true }
      try? await Task.sleep(for: .seconds(0.6))
      onMerge()
    }
  }

  private func badge(_ element: Element) -> some View {
    Image(systemName: element.symbol)
      .font(.system(size: 11, weight: .light))
      .foregroundStyle(element.onColor)
      .frame(width: 26, height: 26)
      .background(element.color, in: .circle)
      .overlay(Circle().strokeBorder(Palette.cream.opacity(0.8), lineWidth: 1))
  }
}
