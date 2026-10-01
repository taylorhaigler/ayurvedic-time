import SwiftUI

/// A large lotus whose petals unfold one layer at a time.
struct LotusBloom: View {
  var isOpen: Bool
  var color: Color = Palette.accent

  var body: some View {
    ZStack(alignment: .bottom) {
      Circle()
        .fill(Palette.vintage.opacity(0.55))
        .frame(width: 220, height: 220)
        .blur(radius: 30)
        .scaleEffect(isOpen ? 1 : 0.3)
        .opacity(isOpen ? 1 : 0)
        .offset(y: 60)
        .animation(.smooth(duration: 1.6), value: isOpen)

      petal(.lowLeading, closedAngle: 70, delay: 0.5)
      petal(.lowTrailing, closedAngle: -70, delay: 0.5)
      petal(.risingLeading, closedAngle: 32, delay: 0.25)
      petal(.risingTrailing, closedAngle: -32, delay: 0.25)
      LotusShape(petals: [.center])
        .fill(color)
        .scaleEffect(x: 1, y: isOpen ? 1 : 0.4, anchor: .bottom)
        .opacity(isOpen ? 1 : 0)
        .animation(.bouncy(duration: 0.9, extraBounce: 0.1), value: isOpen)
    }
    .frame(width: 180, height: 122)
    .overlay(alignment: .top) {
      HStack(spacing: 18) {
        Image(systemName: "sparkle").font(.system(size: 10, weight: .light))
        Image(systemName: "sparkle").font(.system(size: 16, weight: .light)).offset(y: -12)
        Image(systemName: "sparkle").font(.system(size: 10, weight: .light))
      }
      .foregroundStyle(color)
      .offset(y: -36)
      .opacity(isOpen ? 1 : 0)
      .scaleEffect(isOpen ? 1 : 0.5)
      .animation(.smooth(duration: 0.8).delay(0.9), value: isOpen)
    }
    .accessibilityHidden(true)
  }

  private func petal(_ petal: LotusShape.Petal, closedAngle: Double, delay: Double) -> some View {
    LotusShape(petals: [petal])
      .fill(color.opacity(petal == .lowLeading || petal == .lowTrailing ? 0.7 : 0.85))
      .rotationEffect(.degrees(isOpen ? 0 : closedAngle), anchor: .bottom)
      .opacity(isOpen ? 1 : 0)
      .animation(.bouncy(duration: 1.1, extraBounce: 0.12).delay(delay), value: isOpen)
  }
}
