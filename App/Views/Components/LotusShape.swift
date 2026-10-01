import SwiftUI

/// A five-petal lotus: a tall center petal, two rising side petals and two low, outstretched ones.
/// Drawn in a unit space roughly 1.5 times wider than tall. Draw a subset of petals to animate them separately.
struct LotusShape: Shape {
  var petals: Set<Petal> = Set(Petal.allCases)

  enum Petal: CaseIterable {
    case center
    case risingLeading
    case risingTrailing
    case lowLeading
    case lowTrailing
  }

  func path(in rect: CGRect) -> Path {
    func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
      CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
    }

    var path = Path()

    if petals.contains(.center) {
      path.move(to: p(0.5, 0.98))
      path.addCurve(to: p(0.5, 0.0), control1: p(0.37, 0.75), control2: p(0.39, 0.25))
      path.addCurve(to: p(0.5, 0.98), control1: p(0.61, 0.25), control2: p(0.63, 0.75))
    }

    for (side, petal) in [(-1.0, Petal.risingLeading), (1.0, Petal.risingTrailing)] where petals.contains(petal) {
      func m(_ x: CGFloat) -> CGFloat { 0.5 + CGFloat(side) * (x - 0.5) }
      path.move(to: p(m(0.48), 1.0))
      path.addCurve(to: p(m(0.15), 0.08), control1: p(m(0.28), 0.86), control2: p(m(0.12), 0.52))
      path.addCurve(to: p(m(0.48), 1.0), control1: p(m(0.34), 0.24), control2: p(m(0.43), 0.6))
    }

    for (side, petal) in [(-1.0, Petal.lowLeading), (1.0, Petal.lowTrailing)] where petals.contains(petal) {
      func m(_ x: CGFloat) -> CGFloat { 0.5 + CGFloat(side) * (x - 0.5) }
      path.move(to: p(m(0.47), 1.0))
      path.addCurve(to: p(m(0.0), 0.66), control1: p(m(0.34), 0.72), control2: p(m(0.14), 0.6))
      path.addCurve(to: p(m(0.47), 1.0), control1: p(m(0.12), 0.88), control2: p(m(0.32), 1.04))
    }

    return path
  }
}
