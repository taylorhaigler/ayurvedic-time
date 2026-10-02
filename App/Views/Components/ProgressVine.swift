import SwiftUI

/// A still waterline where a lotus blooms for every answered question.
struct ProgressVine: View {
  var total: Int
  var current: Int
  var isCurrentAnswered: Bool
  /// Called with a past question's index when its lotus is tapped.
  var onSelect: (Int) -> Void = { _ in }

  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  private var answered: Int { current + (isCurrentAnswered ? 1 : 0) }

  var body: some View {
    GeometryReader { proxy in
      let step = proxy.size.width / CGFloat(total)
      ZStack(alignment: .leading) {
        Capsule()
          .fill(Palette.accent.opacity(0.15))
          .frame(height: 1)
        Capsule()
          .fill(Palette.accent.opacity(0.7))
          .frame(width: step * (CGFloat(current) + 0.5), height: 1.25)
        HStack(spacing: 0) {
          ForEach(0..<total, id: \.self) { index in
            node(index)
              .frame(width: step)
          }
        }
      }
      .frame(maxHeight: .infinity)
    }
    .frame(height: 30)
    .animation(.bouncy(duration: 0.5, extraBounce: 0.15), value: answered)
    .animation(.smooth, value: current)
    .accessibilityElement(children: .contain)
    .accessibilityLabel("Progress, \(answered) of \(total) answered")
  }

  @ViewBuilder
  private func node(_ index: Int) -> some View {
    if index < current {
      // Past questions: tap a lotus to return there.
      Button {
        onSelect(index)
      } label: {
        lotus(index)
          .frame(maxWidth: .infinity, minHeight: 30)
          .contentShape(.rect)
      }
      .buttonStyle(LotusButtonStyle())
      .accessibilityLabel("Return to question \(index + 1)")
    } else if index < answered {
      lotus(index)
        .accessibilityHidden(true)
    } else if index == current {
      currentBud
    } else {
      Circle()
        .fill(Palette.accent.opacity(0.3))
        .frame(width: 4, height: 4)
        .accessibilityHidden(true)
    }
  }

  private func lotus(_ index: Int) -> some View {
    LotusShape()
      .fill(Palette.accent.opacity(index == current ? 1 : 0.8))
      .overlay {
        // A hairline of cream lets each petal read on its own.
        LotusShape().stroke(Palette.cream, lineWidth: 0.6)
      }
      .frame(width: 19, height: 13)
      .offset(y: -6)
      .transition(.scale(scale: 0.05, anchor: .bottom).combined(with: .opacity))
  }

  private var currentBud: some View {
    Circle()
      .strokeBorder(Palette.accent, lineWidth: 1.25)
      .background(Circle().fill(Palette.cream))
      .frame(width: 9, height: 9)
      .phaseAnimator(reduceMotion ? [1.0] : [1.0, 1.35]) { bud, scale in
        bud.scaleEffect(scale)
      } animation: { _ in
        .easeInOut(duration: 1.2)
      }
      .accessibilityHidden(true)
  }
}

/// Lets a lotus dip and brighten under the finger.
private struct LotusButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed ? 1.25 : 1, anchor: .bottom)
      .animation(.bouncy, value: configuration.isPressed)
  }
}
