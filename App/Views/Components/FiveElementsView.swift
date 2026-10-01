import SwiftUI

/// The five elements drift in, then gather in pairs to form the three doshas.
/// Water is shared, so it divides to join both Pitta and Kapha.
struct FiveElementsView: View {
  var onSelect: (Dosha) -> Void

  @State private var isFormed = false
  @State private var cycle = 0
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

      HStack(spacing: 8) {
        Text(isFormed ? "…weave together into three doshas." : "Five elements: ether, air, fire, water, earth…")
          .font(.fraunces(15, .italic, relativeTo: .subheadline))
          .foregroundStyle(Palette.softInk)
          .contentTransition(.opacity)
        if isFormed && !reduceMotion {
          Button("Replay", systemImage: "arrow.counterclockwise") {
            cycle += 1
          }
          .labelStyle(.iconOnly)
          .font(.system(size: 13, weight: .semibold))
          .foregroundStyle(Palette.accent)
          .frame(width: 32, height: 32)
          .contentShape(.rect)
          .transition(.opacity)
        }
      }
      .frame(minHeight: 32)
    }
    .task(id: cycle) {
      if reduceMotion {
        isFormed = true
        return
      }
      withAnimation(.smooth(duration: 1.0)) { isFormed = false }
      try? await Task.sleep(for: .seconds(settings.elementsHold))
      withAnimation(.smooth(duration: settings.elementsGather)) { isFormed = true }
    }
  }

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
