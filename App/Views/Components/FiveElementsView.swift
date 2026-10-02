import SwiftUI

/// The five elements drift in, then gather in pairs to form the three doshas.
/// Water is shared, so it divides to join both Pitta and Kapha.
struct FiveElementsView: View {
  var onSelect: (Dosha) -> Void

  @State private var isFormed = false
  @Environment(TuningSettings.self) private var settings
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  /// Each moving piece of an element and the dosha it joins.
  private static let pieces: [(element: Element, dosha: Dosha, start: CGSize)] = [
    (.ether, .vata, CGSize(width: -112, height: 70)),
    (.air, .vata, CGSize(width: -84, height: -46)),
    (.fire, .pitta, CGSize(width: 0, height: -104)),
    (.water, .pitta, CGSize(width: 84, height: -46)),
    (.water, .kapha, CGSize(width: 84, height: -46)),
    (.earth, .kapha, CGSize(width: 112, height: 70)),
  ]

  var body: some View {
    VStack(spacing: 6) {
      ZStack {
        DoshaTrio(isFormed: isFormed, onSelect: onSelect)
        TimelineView(.animation(paused: isFormed || reduceMotion)) { context in
          let time = context.date.timeIntervalSinceReferenceDate
          ZStack {
            ForEach(Array(Self.pieces.enumerated()), id: \.offset) { index, piece in
              let float = reduceMotion ? 0 : sin(time * 0.8 + Double(index)) * 6
              elementBadge(piece.element, isLabeled: piece.dosha != .kapha || piece.element != .water)
                .accessibilityHidden(piece.dosha == .kapha && piece.element == .water)
                .offset(isFormed ? DoshaTrio.center(of: piece.dosha) : CGSize(width: piece.start.width, height: piece.start.height + float))
                .scaleEffect(isFormed ? 0.4 : 1)
                .opacity(isFormed ? 0 : 1)
            }
          }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(isFormed)
      }
      .frame(width: 320, height: 310)

      Text(isFormed ? "…weave together into three doshas." : "Five elements: ether, air, fire, water, earth…")
        .font(.fraunces(15, .italic, relativeTo: .subheadline))
        .foregroundStyle(Palette.softInk)
        .contentTransition(.opacity)
      .frame(minHeight: 32)
    }
    .task {
      if reduceMotion {
        isFormed = true
        return
      }
      // Float, gather, rest as doshas, then drift apart and begin again.
      while !Task.isCancelled {
        try? await Task.sleep(for: .seconds(settings.elementsHold))
        withAnimation(.smooth(duration: settings.elementsGather)) { isFormed = true }
        let disperse = self.disperse
        let rest = max(settings.loopLength - settings.elementsHold - settings.elementsGather - disperse, 0.6)
        try? await Task.sleep(for: .seconds(settings.elementsGather + rest))
        guard !Task.isCancelled else { return }
        withAnimation(.smooth(duration: disperse)) { isFormed = false }
        try? await Task.sleep(for: .seconds(disperse))
      }
    }
  }

  /// Seconds the doshas take to drift back apart into elements, scaled to the loop.
  private var disperse: Double { min(1.6, settings.loopLength * 0.2) }

  private func elementBadge(_ element: Element, isLabeled: Bool) -> some View {
    VStack(spacing: 6) {
      Image(systemName: element.symbol)
        .font(.system(size: 20, weight: .light))
        .foregroundStyle(element.onColor)
        .frame(width: 58, height: 58)
        .background {
          Circle()
            .fill(element.color)
            .blur(radius: 4)
        }
      Text(element.name)
        .font(.manrope(11, .semibold, relativeTo: .caption))
        .foregroundStyle(Palette.softInk)
        .opacity(isLabeled ? 1 : 0)
    }
  }
}
