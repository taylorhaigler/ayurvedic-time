import SwiftUI

/// A still waterline where a lotus blooms for every answered question.
struct ProgressVine: View {
  var total: Int
  var current: Int
  var isCurrentAnswered: Bool
  /// When true, every lotus rises in a wave along the waterline.
  var isCelebrating = false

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
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("Progress")
    .accessibilityValue("\(answered) of \(total) answered")
  }

  @ViewBuilder
  private func node(_ index: Int) -> some View {
    if index < answered {
      LotusShape()
        .fill(Palette.accent.opacity(index == current ? 1 : 0.8))
        .overlay {
          // A hairline of cream lets each petal read on its own.
          LotusShape().stroke(Palette.cream, lineWidth: 0.6)
        }
        .frame(width: 19, height: 13)
        .keyframeAnimator(initialValue: 0.0, trigger: isCelebrating) { lotus, lift in
          lotus
            .scaleEffect(1 + lift * 0.4, anchor: .bottom)
            .offset(y: -lift * 4)
        } keyframes: { _ in
          LinearKeyframe(0, duration: Double(index) * 0.06)
          SpringKeyframe(1, duration: 0.45, spring: .bouncy)
          SpringKeyframe(0, duration: 0.6, spring: .smooth)
        }
        .offset(y: -6)
        .transition(.scale(scale: 0.05, anchor: .bottom).combined(with: .opacity))
    } else if index == current {
      Circle()
        .strokeBorder(Palette.accent, lineWidth: 1.25)
        .background(Circle().fill(Palette.cream))
        .frame(width: 9, height: 9)
        .phaseAnimator(reduceMotion ? [1.0] : [1.0, 1.35]) { bud, scale in
          bud.scaleEffect(scale)
        } animation: { _ in
          .easeInOut(duration: 1.2)
        }
    } else {
      Circle()
        .fill(Palette.accent.opacity(0.3))
        .frame(width: 4, height: 4)
    }
  }
}

