import SwiftUI

/// Hand-drawn line motifs for the center of a vignette, in the spirit of celestial arch illustrations.
/// Each is drawn within its rect using unit coordinates.
struct LineMotifShape: Shape {
  var motif: VignetteFocal.Motif

  func path(in rect: CGRect) -> Path {
    let w = rect.width
    let h = rect.height
    func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
      CGPoint(x: rect.minX + x * w, y: rect.minY + y * h)
    }
    func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> CGRect {
      let radius = r * min(w, h)
      return CGRect(x: rect.minX + x * w - radius, y: rect.minY + y * h - radius, width: radius * 2, height: radius * 2)
    }
    var path = Path()

    switch motif {
    case .sun:
      path.addEllipse(in: circle(0.5, 0.5, 0.3))
      path.addEllipse(in: circle(0.5, 0.5, 0.19))

    case .risingSun:
      let center = p(0.5, 0.82)
      let radius = w * 0.26
      path.addArc(center: center, radius: radius, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
      path.addArc(center: center, radius: radius * 0.66, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
      path.move(to: p(0.04, 0.82))
      path.addLine(to: p(0.96, 0.82))
      for ray in 0..<7 {
        let angle = Double.pi * (1.1 + 0.8 * Double(ray) / 6)
        path.move(to: CGPoint(x: center.x + cos(angle) * radius * 1.22, y: center.y + sin(angle) * radius * 1.22))
        path.addLine(to: CGPoint(x: center.x + cos(angle) * radius * (ray.isMultiple(of: 2) ? 1.6 : 1.45), y: center.y + sin(angle) * radius * (ray.isMultiple(of: 2) ? 1.6 : 1.45)))
      }

    case .crescent:
      path.move(to: p(0.6, 0.06))
      path.addCurve(to: p(0.6, 0.94), control1: p(-0.02, 0.1), control2: p(-0.02, 0.9))
      path.addCurve(to: p(0.6, 0.06), control1: p(0.24, 0.76), control2: p(0.24, 0.24))

    case .halfMoon:
      path.addArc(center: p(0.5, 0.5), radius: min(w, h) * 0.34, startAngle: .degrees(90), endAngle: .degrees(270), clockwise: false)
      path.closeSubpath()
      path.addEllipse(in: circle(0.4, 0.38, 0.05))
      path.addEllipse(in: circle(0.36, 0.62, 0.035))

    case .fullMoon:
      path.addEllipse(in: circle(0.5, 0.5, 0.34))
      path.addEllipse(in: circle(0.4, 0.4, 0.06))
      path.addEllipse(in: circle(0.6, 0.58, 0.08))
      path.addEllipse(in: circle(0.44, 0.66, 0.035))

    case .leaf:
      path.move(to: p(0.16, 0.9))
      path.addLine(to: p(0.26, 0.78))
      path.addCurve(to: p(0.86, 0.1), control1: p(0.18, 0.44), control2: p(0.5, 0.12))
      path.addCurve(to: p(0.26, 0.78), control1: p(0.86, 0.46), control2: p(0.6, 0.78))
      path.move(to: p(0.26, 0.78))
      path.addQuadCurve(to: p(0.86, 0.1), control: p(0.5, 0.5))
      for (t, side) in [(0.3, 1.0), (0.45, -1.0), (0.55, 1.0), (0.7, -1.0)] {
        let base = p(0.26 + 0.6 * t, 0.78 - 0.68 * t + 0.04)
        path.move(to: base)
        path.addLine(to: CGPoint(x: base.x + (side > 0 ? 0.14 : -0.02) * w, y: base.y + (side > 0 ? 0.02 : -0.16) * h))
      }

    case .drop:
      path.move(to: p(0.5, 0.02))
      path.addCurve(to: p(0.5, 0.98), control1: p(0.42, 0.24), control2: p(-0.06, 0.52))
      path.addCurve(to: p(0.5, 0.02), control1: p(1.06, 0.52), control2: p(0.58, 0.24))
      path.move(to: p(0.3, 0.6))
      path.addQuadCurve(to: p(0.44, 0.84), control: p(0.28, 0.78))

    case .cloud:
      path.move(to: p(0.12, 0.74))
      path.addArc(center: p(0.27, 0.6), radius: w * 0.15, startAngle: .degrees(135), endAngle: .degrees(-60), clockwise: false)
      path.addArc(center: p(0.5, 0.44), radius: w * 0.2, startAngle: .degrees(195), endAngle: .degrees(-20), clockwise: false)
      path.addArc(center: p(0.74, 0.6), radius: w * 0.14, startAngle: .degrees(-110), endAngle: .degrees(60), clockwise: false)
      path.addLine(to: p(0.12, 0.74))

    case .bolt:
      path.move(to: p(0.6, 0.02))
      path.addLine(to: p(0.28, 0.54))
      path.addLine(to: p(0.5, 0.54))
      path.addLine(to: p(0.38, 0.98))
      path.addLine(to: p(0.74, 0.4))
      path.addLine(to: p(0.52, 0.4))
      path.addLine(to: p(0.68, 0.02))
      path.closeSubpath()

    case .flock:
      for (x, y, size) in [(0.24, 0.42, 0.13), (0.5, 0.22, 0.1), (0.7, 0.56, 0.14), (0.44, 0.74, 0.08), (0.86, 0.3, 0.07)] {
        bird(&path, at: p(x, y), span: w * size)
      }

    case .bird:
      bird(&path, at: p(0.5, 0.56), span: w * 0.4)

    case .arrow:
      path.move(to: p(0.06, 0.5))
      path.addLine(to: p(0.94, 0.5))
      path.move(to: p(0.8, 0.36))
      path.addLine(to: p(0.94, 0.5))
      path.addLine(to: p(0.8, 0.64))
      for offset in [0.0, 0.07, 0.14] {
        path.move(to: p(0.08 + offset, 0.5))
        path.addLine(to: p(0.02 + offset, 0.36))
        path.move(to: p(0.08 + offset, 0.5))
        path.addLine(to: p(0.02 + offset, 0.64))
      }

    case .star:
      sparkle(&path, center: p(0.5, 0.5), radius: min(w, h) * 0.46)
      path.addEllipse(in: circle(0.5, 0.5, 0.06))

    case .lotus:
      path.addPath(LotusShape().path(in: CGRect(x: rect.minX, y: rect.minY + h * 0.18, width: w, height: h * 0.68)))

    case .feather:
      path.move(to: p(0.18, 0.96))
      path.addQuadCurve(to: p(0.82, 0.04), control: p(0.4, 0.4))
      path.move(to: p(0.3, 0.72))
      path.addCurve(to: p(0.82, 0.04), control1: p(0.0, 0.5), control2: p(0.44, 0.06))
      path.addCurve(to: p(0.3, 0.72), control1: p(0.96, 0.34), control2: p(0.66, 0.66))
      for t in stride(from: 0.2, through: 0.8, by: 0.12) {
        let base = p(0.18 + 0.64 * t + (1 - t) * 0.08, 0.96 - 0.92 * t - 0.06)
        path.move(to: base)
        path.addLine(to: CGPoint(x: base.x + w * 0.1, y: base.y + h * 0.04))
      }
      // A notch in the vane, for a hand-drawn feel.
      path.move(to: p(0.66, 0.42))
      path.addLine(to: p(0.74, 0.46))

    case .gem:
      path.move(to: p(0.3, 0.16))
      path.addLine(to: p(0.7, 0.16))
      path.addLine(to: p(0.94, 0.38))
      path.addLine(to: p(0.5, 0.96))
      path.addLine(to: p(0.06, 0.38))
      path.closeSubpath()
      path.move(to: p(0.06, 0.38))
      path.addLine(to: p(0.94, 0.38))
      path.move(to: p(0.3, 0.16))
      path.addLine(to: p(0.38, 0.38))
      path.addLine(to: p(0.5, 0.96))
      path.addLine(to: p(0.62, 0.38))
      path.addLine(to: p(0.7, 0.16))
      path.move(to: p(0.38, 0.38))
      path.addLine(to: p(0.5, 0.16))
      path.addLine(to: p(0.62, 0.38))

    case .tree:
      path.addEllipse(in: CGRect(x: rect.minX + w * 0.14, y: rect.minY, width: w * 0.72, height: h * 0.56))
      path.move(to: p(0.5, 0.92))
      path.addLine(to: p(0.5, 0.3))
      path.move(to: p(0.5, 0.48))
      path.addLine(to: p(0.34, 0.28))
      path.move(to: p(0.5, 0.4))
      path.addLine(to: p(0.66, 0.22))
      // Roots spreading wide and deep.
      for (x, y) in [(0.16, 1.0), (0.32, 0.98), (0.68, 0.98), (0.84, 1.0)] {
        path.move(to: p(0.5, 0.86))
        path.addQuadCurve(to: p(x, y), control: p((0.5 + x) / 2, 0.88))
      }

    case .butterfly:
      path.move(to: p(0.5, 0.26))
      path.addLine(to: p(0.5, 0.84))
      for side in [-1.0, 1.0] {
        func m(_ x: CGFloat) -> CGFloat { 0.5 + CGFloat(side) * x }
        path.move(to: p(0.5, 0.36))
        path.addCurve(to: p(0.5, 0.56), control1: p(m(0.62), 0.0), control2: p(m(0.6), 0.6))
        path.move(to: p(0.5, 0.56))
        path.addCurve(to: p(0.5, 0.72), control1: p(m(0.46), 0.56), control2: p(m(0.34), 0.98))
        path.move(to: p(0.5, 0.28))
        path.addQuadCurve(to: p(m(0.16), 0.04), control: p(m(0.04), 0.1))
        // A small wing marking.
        path.addEllipse(in: circle(m(0.26), 0.36, 0.04))
      }

    case .summit:
      path.move(to: p(0.02, 0.96))
      path.addLine(to: p(0.5, 0.3))
      path.addLine(to: p(0.98, 0.96))
      path.move(to: p(0.36, 0.5))
      path.addLine(to: p(0.44, 0.56))
      path.addLine(to: p(0.5, 0.5))
      path.addLine(to: p(0.57, 0.57))
      path.addLine(to: p(0.65, 0.51))
      path.move(to: p(0.5, 0.3))
      path.addLine(to: p(0.5, 0.02))
      path.addLine(to: p(0.74, 0.09))
      path.addLine(to: p(0.5, 0.16))

    case .nest:
      for (x, y) in [(0.36, 0.44), (0.5, 0.38), (0.64, 0.44)] {
        path.addEllipse(in: CGRect(x: rect.minX + (x - 0.09) * w, y: rect.minY + (y - 0.13) * h, width: w * 0.18, height: h * 0.26))
      }
      path.addEllipse(in: CGRect(x: rect.minX + w * 0.1, y: rect.minY + h * 0.5, width: w * 0.8, height: h * 0.12))
      path.move(to: p(0.1, 0.56))
      path.addQuadCurve(to: p(0.9, 0.56), control: p(0.5, 1.16))
      for (start, end) in [((0.18, 0.64), (0.74, 0.8)), ((0.26, 0.78), (0.82, 0.64)), ((0.34, 0.86), (0.66, 0.84))] {
        path.move(to: p(start.0, start.1))
        path.addQuadCurve(to: p(end.0, end.1), control: p(0.5, (start.1 + end.1) / 2 + 0.06))
      }

    case .flame:
      // An outer flame with two flickering tongues, and a calm inner flame.
      path.move(to: p(0.5, 0.98))
      path.addCurve(to: p(0.26, 0.38), control1: p(0.1, 0.94), control2: p(0.06, 0.58))
      path.addCurve(to: p(0.44, 0.5), control1: p(0.32, 0.46), control2: p(0.4, 0.5))
      path.addCurve(to: p(0.56, 0.02), control1: p(0.4, 0.3), control2: p(0.64, 0.2))
      path.addCurve(to: p(0.66, 0.44), control1: p(0.62, 0.2), control2: p(0.7, 0.34))
      path.addCurve(to: p(0.8, 0.26), control1: p(0.72, 0.4), control2: p(0.8, 0.34))
      path.addCurve(to: p(0.5, 0.98), control1: p(0.98, 0.56), control2: p(0.9, 0.96))
      path.move(to: p(0.5, 0.92))
      path.addCurve(to: p(0.5, 0.52), control1: p(0.3, 0.88), control2: p(0.36, 0.66))
      path.addCurve(to: p(0.5, 0.92), control1: p(0.64, 0.66), control2: p(0.7, 0.88))
    }
    return path
  }

  private func bird(_ path: inout Path, at center: CGPoint, span: CGFloat) {
    path.move(to: CGPoint(x: center.x - span, y: center.y - span * 0.1))
    path.addQuadCurve(to: center, control: CGPoint(x: center.x - span * 0.45, y: center.y - span * 0.62))
    path.addQuadCurve(to: CGPoint(x: center.x + span, y: center.y - span * 0.1), control: CGPoint(x: center.x + span * 0.45, y: center.y - span * 0.62))
  }

  private func sparkle(_ path: inout Path, center: CGPoint, radius: CGFloat) {
    let points = [CGPoint(x: 0, y: -1), CGPoint(x: 1, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: -1, y: 0)]
    path.move(to: CGPoint(x: center.x, y: center.y - radius))
    for index in 1...4 {
      let point = points[index % 4]
      let pinch = radius * 0.12
      path.addQuadCurve(
        to: CGPoint(x: center.x + point.x * radius, y: center.y + point.y * radius),
        control: CGPoint(x: center.x + (points[index - 1].x + point.x) * pinch, y: center.y + (points[index - 1].y + point.y) * pinch)
      )
    }
  }
}
