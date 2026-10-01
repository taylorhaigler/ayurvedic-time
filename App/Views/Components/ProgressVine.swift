import SwiftUI

/// A growing vine that sprouts a leaf for every answered question.
struct ProgressVine: View {
  var total: Int
  var current: Int
  var isCurrentAnswered: Bool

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
    let isUp = index.isMultiple(of: 2)
    if index < answered {
      Image(systemName: "leaf.fill")
        .font(.system(size: 13))
        .foregroundStyle(Palette.accent.opacity(index == current ? 1 : 0.75))
        .rotationEffect(.degrees(isUp ? -25 : 115))
        .offset(y: isUp ? -6 : 6)
        .transition(.scale(scale: 0.1, anchor: isUp ? .bottomLeading : .topLeading).combined(with: .opacity))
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
