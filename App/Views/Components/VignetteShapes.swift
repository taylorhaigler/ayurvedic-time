import SwiftUI

/// Line-art strokes for a vignette, drawn in the unit space of an arch tile.
/// The central symbol sits at `VignetteLayout.focus`.
struct VignetteStrokes: Shape {
  var element: SceneElement

  func path(in rect: CGRect) -> Path {
    let w = rect.width
    let h = rect.height
    func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
      CGPoint(x: rect.minX + x * w, y: rect.minY + y * h)
    }
    let focus = p(VignetteLayout.focus.x, VignetteLayout.focus.y)
    var path = Path()

    switch element {
    case .rays:
      let count = 18
      for ray in 0..<count {
        let angle = Double(ray) / Double(count) * 2 * .pi
        let inner = w * 0.2
        let outer = w * (ray.isMultiple(of: 2) ? 0.42 : 0.33)
        path.move(to: CGPoint(x: focus.x + cos(angle) * inner, y: focus.y + sin(angle) * inner))
        path.addLine(to: CGPoint(x: focus.x + cos(angle) * outer, y: focus.y + sin(angle) * outer))
      }

    case .halo:
      path.addEllipse(in: CGRect(x: focus.x - w * 0.24, y: focus.y - w * 0.24, width: w * 0.48, height: w * 0.48))

    case .wind:
      path.move(to: p(0.06, 0.62))
      path.addCurve(to: p(0.72, 0.6), control1: p(0.3, 0.56), control2: p(0.5, 0.66))
      path.addArc(center: p(0.72, 0.56), radius: w * 0.07, startAngle: .degrees(90), endAngle: .degrees(-150), clockwise: true)
      path.move(to: p(0.3, 0.7))
      path.addCurve(to: p(0.94, 0.68), control1: p(0.5, 0.66), control2: p(0.74, 0.74))
      path.move(to: p(0.12, 0.22))
      path.addCurve(to: p(0.5, 0.2), control1: p(0.24, 0.18), control2: p(0.38, 0.24))
      path.addArc(center: p(0.5, 0.175), radius: w * 0.045, startAngle: .degrees(90), endAngle: .degrees(-150), clockwise: true)

    case .horizon:
      path.move(to: p(0.08, 0.82))
      path.addLine(to: p(0.92, 0.82))

    case .dunes:
      path.move(to: p(0, 0.84))
      path.addQuadCurve(to: p(1, 0.76), control: p(0.42, 0.68))
      path.move(to: p(0.18, 1))
      path.addQuadCurve(to: p(1, 0.88), control: p(0.62, 0.8))

    case .hills:
      path.move(to: p(0, 0.86))
      path.addQuadCurve(to: p(0.62, 0.84), control: p(0.3, 0.66))
      path.move(to: p(0.38, 0.86))
      path.addQuadCurve(to: p(1, 0.8), control: p(0.72, 0.62))
      path.move(to: p(0, 0.94))
      path.addQuadCurve(to: p(1, 0.92), control: p(0.5, 0.84))

    case .mountains:
      path.move(to: p(0, 0.86))
      path.addLine(to: p(0.3, 0.62))
      path.addLine(to: p(0.46, 0.74))
      path.addLine(to: p(0.68, 0.56))
      path.addLine(to: p(1, 0.84))
      path.move(to: p(0.3, 0.62))
      path.addLine(to: p(0.34, 0.72))
      path.addLine(to: p(0.29, 0.8))
      path.move(to: p(0.68, 0.56))
      path.addLine(to: p(0.63, 0.67))
      path.addLine(to: p(0.68, 0.76))
      path.addLine(to: p(0.64, 0.86))

    case .waves:
      for (row, y) in [0.8, 0.87, 0.94].enumerated() {
        let segments = 4
        let start = row.isMultiple(of: 2) ? 0.04 : 0.1
        path.move(to: p(start, y))
        for segment in 0..<segments {
          let x0 = start + Double(segment) * 0.22
          path.addQuadCurve(to: p(x0 + 0.22, y), control: p(x0 + 0.11, y - (segment.isMultiple(of: 2) ? 0.025 : -0.025)))
        }
      }

    case .ripples:
      for (index, scale) in [0.28, 0.54, 0.82].enumerated() {
        let height = h * (0.035 + 0.03 * Double(index))
        path.addEllipse(in: CGRect(x: rect.midX - w * scale / 2, y: p(0, 0.86).y - height / 2, width: w * scale, height: height))
      }

    case .sprig:
      path.move(to: p(0.1, 1.0))
      path.addQuadCurve(to: p(0.34, 0.6), control: p(0.08, 0.76))
      for (t, side) in [(0.82, 1.0), (0.74, -1.0), (0.68, 1.0), (0.62, -1.0)] {
        let base = p(0.12 + (1 - t) * 0.55, t + 0.02)
        let angle = side > 0 ? -0.5 : -2.3
        let leaf = CGRect(x: 0, y: -w * 0.035, width: w * 0.16, height: w * 0.07)
        path.addEllipse(in: leaf, transform: CGAffineTransform(translationX: base.x, y: base.y).rotated(by: angle))
      }

    case .frond:
      let origin = p(0.5, 0.7)
      let count = 13
      for blade in 0..<count {
        let angle = Double.pi * (1.1 + 0.8 * Double(blade) / Double(count - 1))
        let length = w * 0.36
        path.move(to: origin)
        path.addLine(to: CGPoint(x: origin.x + cos(angle) * length, y: origin.y + sin(angle) * length * 0.9))
      }
      path.move(to: origin)
      path.addLine(to: p(0.5, 1.0))

    case .stairs:
      path.move(to: p(0, 0.94))
      for step in 0..<4 {
        let x = 0.16 * Double(step + 1)
        let y = 0.94 - 0.07 * Double(step)
        path.addLine(to: p(x, y))
        path.addLine(to: p(x, y - 0.07))
      }

    case .crescent, .stars, .dots:
      break
    }
    return path
  }
}

enum VignetteLayout {
  /// Where the central symbol sits, in unit coordinates of the tile.
  static let focus = CGPoint(x: 0.5, y: 0.42)
}
