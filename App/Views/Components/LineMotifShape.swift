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
    case .gust:
      // Three streams of moving air, each ending in a loose curl.
      path.move(to: p(0.02, 0.3))
      path.addCurve(to: p(0.68, 0.3), control1: p(0.24, 0.24), control2: p(0.48, 0.36))
      path.addArc(center: p(0.68, 0.17), radius: h * 0.13, startAngle: .degrees(90), endAngle: .degrees(-160), clockwise: true)
      path.move(to: p(0.1, 0.56))
      path.addCurve(to: p(0.84, 0.54), control1: p(0.36, 0.5), control2: p(0.62, 0.6))
      path.addArc(center: p(0.84, 0.42), radius: h * 0.12, startAngle: .degrees(90), endAngle: .degrees(-160), clockwise: true)
      path.move(to: p(0.0, 0.8))
      path.addCurve(to: p(0.52, 0.8), control1: p(0.18, 0.76), control2: p(0.36, 0.84))
      path.addArc(center: p(0.52, 0.91), radius: h * 0.11, startAngle: .degrees(-90), endAngle: .degrees(160), clockwise: false)

    case .lamp:
      // A clay diya, its small flame burning clear and steady from the spout.
      path.move(to: p(0.04, 0.6))
      path.addCurve(to: p(0.6, 0.62), control1: p(0.06, 1.0), control2: p(0.56, 1.0))
      path.addLine(to: p(0.78, 0.5))
      path.addQuadCurve(to: p(0.04, 0.6), control: p(0.36, 0.5))
      path.move(to: p(0.04, 0.6))
      path.addQuadCurve(to: p(0.62, 0.6), control: p(0.32, 0.72))
      // The wick and flame.
      path.move(to: p(0.74, 0.5))
      path.addLine(to: p(0.75, 0.44))
      path.move(to: p(0.75, 0.44))
      path.addCurve(to: p(0.74, 0.02), control1: p(0.62, 0.34), control2: p(0.64, 0.14))
      path.addCurve(to: p(0.75, 0.44), control1: p(0.84, 0.14), control2: p(0.88, 0.34))
      path.move(to: p(0.75, 0.38))
      path.addQuadCurve(to: p(0.745, 0.2), control: p(0.7, 0.3))
      // A soft glow of light lines.
      for (x0, y0, x1, y1) in [(0.56, 0.12, 0.5, 0.06), (0.94, 0.12, 1.0, 0.06), (0.98, 0.3, 1.04, 0.3), (0.52, 0.3, 0.46, 0.3)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
        path.move(to: p(x0, y0))
        path.addLine(to: p(x1, y1))
      }

    case .leaves:
      // Three leaves tumbling on the wind, each turned a different way.
      let leaf = LineMotifShape(motif: .leaf).path(in: CGRect(x: 0, y: 0, width: w * 0.42, height: w * 0.42))
      for (x, y, angle, scale) in [(0.28, 0.28, -0.4, 1.25), (0.74, 0.5, 0.9, 1.0), (0.34, 0.8, 2.3, 0.82)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
        let center = p(x, y)
        let transform = CGAffineTransform(translationX: center.x, y: center.y)
          .rotated(by: angle)
          .scaledBy(x: scale, y: scale)
          .translatedBy(x: -w * 0.21, y: -w * 0.21)
        path.addPath(leaf, transform: transform)
      }

    case .ember:
      // A glowing coal with tongues of flame and rising sparks.
      path.move(to: p(0.1, 0.92))
      path.addCurve(to: p(0.36, 0.64), control1: p(0.04, 0.76), control2: p(0.2, 0.64))
      path.addQuadCurve(to: p(0.64, 0.62), control: p(0.5, 0.58))
      path.addCurve(to: p(0.92, 0.9), control1: p(0.84, 0.62), control2: p(0.98, 0.76))
      path.addQuadCurve(to: p(0.1, 0.92), control: p(0.5, 0.98))
      // Short glowing cracks in the coal.
      path.move(to: p(0.24, 0.8))
      path.addLine(to: p(0.3, 0.86))
      path.move(to: p(0.7, 0.78))
      path.addLine(to: p(0.66, 0.86))
      path.addLine(to: p(0.72, 0.9))
      // Three tongues of flame, the middle one tallest.
      for (x, top, width) in [(0.32, 0.3, 0.08), (0.5, 0.06, 0.11), (0.68, 0.26, 0.08)] as [(CGFloat, CGFloat, CGFloat)] {
        path.move(to: p(x - width, 0.62))
        path.addCurve(to: p(x + 0.02, top), control1: p(x - width * 1.4, 0.48), control2: p(x - width * 0.2, top + 0.14))
        path.addCurve(to: p(x + width, 0.62), control1: p(x + width * 0.9, top + 0.16), control2: p(x + width * 1.4, 0.48))
      }
      // Sparks.
      for (x, y) in [(0.2, 0.2), (0.84, 0.12), (0.7, 0.02), (0.9, 0.36)] as [(CGFloat, CGFloat)] {
        path.move(to: p(x, y))
        path.addLine(to: p(x + 0.02, y - 0.05))
      }

    case .target:
      // An arrow lodged dead centre: words that land exactly where they're meant.
      let center = p(0.6, 0.42)
      for radius in [0.38, 0.26, 0.14] as [CGFloat] {
        path.addEllipse(in: circle(0.6, 0.42, radius))
      }
      path.addEllipse(in: circle(0.6, 0.42, 0.03))
      path.move(to: center)
      path.addLine(to: p(0.08, 0.94))
      // Fletching at the tail.
      for offset in [0.0, 0.06] as [CGFloat] {
        let base = p(0.08 + offset, 0.94 - offset)
        path.move(to: base)
        path.addLine(to: CGPoint(x: base.x - w * 0.02, y: base.y - h * 0.1))
        path.move(to: base)
        path.addLine(to: CGPoint(x: base.x + w * 0.08, y: base.y + h * 0.02))
      }
      // A small burst where it struck.
      for angle in [-0.4, 0.5, 1.4, 2.6] as [CGFloat] {
        let inner = min(w, h) * 0.05
        let outer = min(w, h) * 0.1
        path.move(to: CGPoint(x: center.x + cos(angle) * inner, y: center.y + sin(angle) * inner))
        path.addLine(to: CGPoint(x: center.x + cos(angle) * outer, y: center.y + sin(angle) * outer))
      }

    case .songbird:
      // A bird perched on a branch, singing slow, rounded notes.
      path.move(to: p(0.0, 0.86))
      path.addQuadCurve(to: p(1.0, 0.78), control: p(0.5, 0.92))
      path.move(to: p(0.74, 0.82))
      path.addQuadCurve(to: p(0.84, 0.94), control: p(0.82, 0.84))
      // Head, back and tail.
      path.addEllipse(in: circle(0.5, 0.36, 0.09))
      path.move(to: p(0.44, 0.42))
      path.addCurve(to: p(0.24, 0.68), control1: p(0.32, 0.44), control2: p(0.24, 0.56))
      path.addLine(to: p(0.06, 0.78))
      path.addLine(to: p(0.22, 0.76))
      // Belly and breast.
      path.addCurve(to: p(0.54, 0.72), control1: p(0.3, 0.82), control2: p(0.48, 0.82))
      path.addCurve(to: p(0.57, 0.42), control1: p(0.62, 0.62), control2: p(0.62, 0.48))
      // Wing.
      path.move(to: p(0.38, 0.5))
      path.addCurve(to: p(0.22, 0.7), control1: p(0.44, 0.6), control2: p(0.34, 0.7))
      // Open beak and eye.
      path.move(to: p(0.58, 0.33))
      path.addLine(to: p(0.67, 0.3))
      path.move(to: p(0.58, 0.37))
      path.addLine(to: p(0.66, 0.4))
      path.addEllipse(in: circle(0.52, 0.34, 0.012))
      // Legs gripping the branch.
      for x in [0.38, 0.45] as [CGFloat] {
        path.move(to: p(x, 0.79))
        path.addLine(to: p(x + 0.01, 0.87))
      }
      // Rounded notes of song.
      let mouth = p(0.68, 0.35)
      for radius in [0.08, 0.15, 0.22] as [CGFloat] {
        let r = w * radius
        path.move(to: CGPoint(x: mouth.x + cos(-0.55) * r, y: mouth.y + sin(-0.55) * r))
        path.addArc(center: mouth, radius: r, startAngle: .radians(-0.55), endAngle: .radians(0.55), clockwise: false)
      }

    case .dandelion:
      // Gathered in a moment and scattered just as fast: seeds lifting off on the wind.
      let head = p(0.42, 0.4)
      path.move(to: p(0.36, 1.0))
      path.addQuadCurve(to: head, control: p(0.3, 0.7))
      path.addEllipse(in: circle(0.42, 0.4, 0.035))
      func seed(from base: CGPoint, angle: CGFloat, length: CGFloat) {
        let tip = CGPoint(x: base.x + cos(angle) * length, y: base.y + sin(angle) * length)
        path.move(to: base)
        path.addLine(to: tip)
        for spread in [-0.5, 0.0, 0.5] as [CGFloat] {
          path.move(to: tip)
          path.addLine(to: CGPoint(x: tip.x + cos(angle + spread) * length * 0.28, y: tip.y + sin(angle + spread) * length * 0.28))
        }
      }
      // Seeds still on the head, thinned out on the windward side.
      for index in 0..<11 {
        let angle = CGFloat.pi * (0.55 + 1.3 * CGFloat(index) / 10)
        seed(from: head, angle: angle, length: w * 0.2)
      }
      // Seeds drifting away.
      for (x, y, angle) in [(0.72, 0.3, -0.9), (0.84, 0.14, -1.2), (0.86, 0.42, -0.6), (0.98, 0.26, -1.0)] as [(CGFloat, CGFloat, CGFloat)] {
        seed(from: p(x, y), angle: angle, length: w * 0.12)
      }

    case .key:
      // A key cut true: recall that opens exactly the right door.
      path.addEllipse(in: circle(0.2, 0.5, 0.4))
      path.addEllipse(in: circle(0.2, 0.5, 0.17))
      path.move(to: p(0.37, 0.42))
      path.addLine(to: p(0.96, 0.42))
      path.addLine(to: p(0.96, 0.58))
      path.addLine(to: p(0.37, 0.58))
      for (x0, x1, depth) in [(0.72, 0.78, 0.9), (0.84, 0.9, 0.78)] as [(CGFloat, CGFloat, CGFloat)] {
        path.move(to: p(x0, 0.58))
        path.addLine(to: p(x0, depth))
        path.addLine(to: p(x1, depth))
        path.addLine(to: p(x1, 0.58))
      }

    case .elephant:
      // An elephant, who never forgets, walking slow and steady.
      path.move(to: p(0.14, 0.98))
      path.addLine(to: p(0.15, 0.66))
      path.addCurve(to: p(0.5, 0.16), control1: p(0.1, 0.36), control2: p(0.28, 0.16))
      path.addCurve(to: p(0.7, 0.24), control1: p(0.6, 0.16), control2: p(0.66, 0.18))
      path.addCurve(to: p(0.87, 0.36), control1: p(0.78, 0.14), control2: p(0.88, 0.22))
      path.addCurve(to: p(0.92, 0.86), control1: p(0.88, 0.52), control2: p(0.95, 0.7))
      path.addQuadCurve(to: p(0.85, 0.9), control: p(0.9, 0.97))
      path.addCurve(to: p(0.77, 0.52), control1: p(0.85, 0.74), control2: p(0.81, 0.6))
      path.addLine(to: p(0.72, 0.62))
      path.addLine(to: p(0.72, 0.98))
      path.addLine(to: p(0.61, 0.98))
      path.addLine(to: p(0.61, 0.72))
      path.addQuadCurve(to: p(0.32, 0.72), control: p(0.47, 0.78))
      path.addLine(to: p(0.32, 0.98))
      path.closeSubpath()
      // Ear, eye, tusk and tail.
      path.move(to: p(0.65, 0.27))
      path.addCurve(to: p(0.64, 0.6), control1: p(0.5, 0.28), control2: p(0.48, 0.56))
      path.addEllipse(in: circle(0.79, 0.34, 0.018))
      path.move(to: p(0.79, 0.56))
      path.addQuadCurve(to: p(0.88, 0.62), control: p(0.81, 0.65))
      path.move(to: p(0.15, 0.48))
      path.addQuadCurve(to: p(0.1, 0.66), control: p(0.09, 0.54))
      // Inner legs, a step behind.
      path.move(to: p(0.22, 0.86))
      path.addLine(to: p(0.22, 0.98))
      path.move(to: p(0.68, 0.86))
      path.addLine(to: p(0.68, 0.98))

    case .snail:
      // A snail, unhurried and unmoved, carrying its house.
      path.move(to: p(0.04, 0.95))
      path.addLine(to: p(0.78, 0.95))
      path.addCurve(to: p(0.88, 0.6), control1: p(0.9, 0.95), control2: p(0.92, 0.72))
      path.addQuadCurve(to: p(0.78, 0.62), control: p(0.82, 0.52))
      path.addCurve(to: p(0.68, 0.86), control1: p(0.76, 0.74), control2: p(0.74, 0.84))
      // The spiral shell.
      let shell = p(0.4, 0.6)
      let turns = 2.6
      let steps = 90
      let maxRadius = h * 0.36
      for step in 0...steps {
        let t = CGFloat(step) / CGFloat(steps)
        let angle = t * turns * 2 * .pi + .pi / 2
        let radius = maxRadius * (0.08 + 0.92 * (1 - t))
        let point = CGPoint(x: shell.x + cos(angle) * radius * 1.05, y: shell.y + sin(angle) * radius)
        step == 0 ? path.move(to: point) : path.addLine(to: point)
      }
      // Antennae with little eyes.
      for (base, tip) in [(p(0.84, 0.56), p(0.9, 0.28)), (p(0.8, 0.57), p(0.76, 0.3))] {
        path.move(to: base)
        path.addQuadCurve(to: tip, control: CGPoint(x: (base.x + tip.x) / 2 + w * 0.02, y: (base.y + tip.y) / 2))
        path.addEllipse(in: CGRect(x: tip.x - h * 0.03, y: tip.y - h * 0.03, width: h * 0.06, height: h * 0.06))
      }

    case .kite:
      // A kite riding the wind, free and joyful, its tail dancing behind.
      let top = p(0.68, 0.02)
      let right = p(0.96, 0.24)
      let bottom = p(0.62, 0.48)
      let left = p(0.42, 0.18)
      path.move(to: top)
      path.addLine(to: right)
      path.addLine(to: bottom)
      path.addLine(to: left)
      path.closeSubpath()
      path.move(to: top)
      path.addLine(to: bottom)
      path.move(to: left)
      path.addLine(to: right)
      // The tail, with little bows along it.
      path.move(to: bottom)
      path.addCurve(to: p(0.34, 0.74), control1: p(0.58, 0.62), control2: p(0.3, 0.56))
      path.addCurve(to: p(0.08, 0.98), control1: p(0.38, 0.9), control2: p(0.12, 0.8))
      for (x, y, angle) in [(0.5, 0.6, 0.6), (0.36, 0.76, -0.3), (0.2, 0.9, 0.5)] as [(CGFloat, CGFloat, CGFloat)] {
        let center = p(x, y)
        let size = w * 0.05
        for side in [-1.0, 1.0] as [CGFloat] {
          let a = angle + (side < 0 ? .pi : 0)
          let tipA = CGPoint(x: center.x + cos(a - 0.5) * size, y: center.y + sin(a - 0.5) * size)
          let tipB = CGPoint(x: center.x + cos(a + 0.5) * size, y: center.y + sin(a + 0.5) * size)
          path.move(to: center)
          path.addLine(to: tipA)
          path.addLine(to: tipB)
          path.closeSubpath()
        }
      }

    case .swans:
      // Two swans facing one another, their necks drawing a heart: loyal and devoted.
      var swan = Path()
      // Body, from the breast round the belly to the raised tail and along the back.
      swan.move(to: p(0.47, 0.84))
      swan.addCurve(to: p(0.1, 0.88), control1: p(0.42, 0.99), control2: p(0.16, 0.99))
      swan.addLine(to: p(0.02, 0.7))
      swan.addCurve(to: p(0.34, 0.76), control1: p(0.12, 0.78), control2: p(0.24, 0.72))
      // Folded wing.
      swan.move(to: p(0.14, 0.84))
      swan.addQuadCurve(to: p(0.38, 0.82), control: p(0.26, 0.72))
      // Neck rising into the heart's lobe, the head bowing to meet its mate.
      swan.move(to: p(0.47, 0.82))
      swan.addCurve(to: p(0.25, 0.42), control1: p(0.36, 0.7), control2: p(0.22, 0.56))
      swan.addCurve(to: p(0.4, 0.17), control1: p(0.26, 0.28), control2: p(0.32, 0.17))
      swan.addCurve(to: p(0.49, 0.33), control1: p(0.46, 0.17), control2: p(0.5, 0.24))
      swan.addLine(to: p(0.495, 0.41))
      swan.addEllipse(in: CGRect(x: rect.minX + w * 0.425, y: rect.minY + h * 0.245, width: w * 0.022, height: w * 0.022))
      path.addPath(swan)
      path.addPath(swan, transform: CGAffineTransform(translationX: rect.minX * 2 + w, y: 0).scaledBy(x: -1, y: 1))

    case .anchor:
      // An anchor sunk and settled: stubborn, steady, hard to move.
      path.addEllipse(in: CGRect(x: rect.minX + w * 0.43, y: rect.minY, width: w * 0.14, height: w * 0.14))
      path.move(to: p(0.5, 0.12 + 0.02))
      path.addLine(to: p(0.5, 0.94))
      path.move(to: p(0.28, 0.27))
      path.addLine(to: p(0.72, 0.27))
      path.addEllipse(in: CGRect(x: rect.minX + w * 0.22, y: rect.minY + h * 0.27 - w * 0.03, width: w * 0.06, height: w * 0.06))
      path.addEllipse(in: CGRect(x: rect.minX + w * 0.72, y: rect.minY + h * 0.27 - w * 0.03, width: w * 0.06, height: w * 0.06))
      path.move(to: p(0.1, 0.62))
      path.addCurve(to: p(0.9, 0.62), control1: p(0.12, 1.0), control2: p(0.88, 1.0))
      for side in [-1.0, 1.0] as [CGFloat] {
        let tip = p(0.5 + side * 0.4, 0.62)
        path.move(to: CGPoint(x: tip.x - side * w * 0.1, y: tip.y + h * 0.08))
        path.addLine(to: tip)
        path.addLine(to: CGPoint(x: tip.x + side * w * 0.04, y: tip.y + h * 0.1))
      }
      // Silt settled around its base.
      path.move(to: p(0.22, 1.0))
      path.addQuadCurve(to: p(0.38, 0.99), control: p(0.3, 0.95))
      path.move(to: p(0.62, 0.99))
      path.addQuadCurve(to: p(0.78, 1.0), control: p(0.7, 0.95))

    case .book:
      // An open book, its lines crisp and clear: details recalled exactly.
      for side in [-1.0, 1.0] as [CGFloat] {
        func q(_ x: CGFloat, _ y: CGFloat) -> CGPoint { p(0.5 + side * x, y) }
        path.move(to: q(0, 0.18))
        path.addQuadCurve(to: q(0.47, 0.12), control: q(0.24, 0.02))
        path.addLine(to: q(0.47, 0.84))
        path.addQuadCurve(to: q(0, 0.92), control: q(0.24, 0.74))
        for row in 0..<4 {
          let y = 0.3 + 0.13 * CGFloat(row)
          path.move(to: q(0.07, y + 0.02))
          path.addQuadCurve(to: q(row == 3 ? 0.28 : 0.4, y - 0.02), control: q(0.2, y - 0.06))
        }
      }
      path.move(to: p(0.5, 0.18))
      path.addLine(to: p(0.5, 0.92))
      // A ribbon marking the page.
      path.move(to: p(0.5, 0.92))
      path.addLine(to: p(0.54, 1.0))
      path.addLine(to: p(0.5, 0.97))
      path.addLine(to: p(0.47, 1.0))
      path.closeSubpath()

    case .stump:
      // A tree stump showing its rings, every year kept, with new growth springing from it.
      path.addEllipse(in: CGRect(x: rect.minX + w * 0.06, y: rect.minY + h * 0.08, width: w * 0.88, height: h * 0.3))
      for (scale, dx) in [(0.68, 0.01), (0.44, -0.01), (0.2, 0.0)] as [(CGFloat, CGFloat)] {
        path.addEllipse(in: CGRect(x: rect.minX + w * (0.5 + dx - 0.44 * scale), y: rect.minY + h * (0.23 - 0.15 * scale), width: w * 0.88 * scale, height: h * 0.3 * scale))
      }
      // Sides flaring into roots.
      path.move(to: p(0.06, 0.23))
      path.addCurve(to: p(0.0, 0.98), control1: p(0.08, 0.6), control2: p(0.06, 0.88))
      path.move(to: p(0.94, 0.23))
      path.addCurve(to: p(1.0, 0.98), control1: p(0.92, 0.6), control2: p(0.94, 0.88))
      path.move(to: p(0.32, 0.98))
      path.addQuadCurve(to: p(0.26, 0.8), control: p(0.27, 0.9))
      path.move(to: p(0.7, 0.98))
      path.addQuadCurve(to: p(0.75, 0.82), control: p(0.74, 0.92))
      // Bark.
      for (x0, y0, x1, y1) in [(0.2, 0.46, 0.22, 0.72), (0.42, 0.5, 0.41, 0.8), (0.6, 0.48, 0.61, 0.74), (0.8, 0.44, 0.78, 0.68)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
        path.move(to: p(x0, y0))
        path.addLine(to: p(x1, y1))
      }
      // A small sprout.
      path.move(to: p(0.74, 0.2))
      path.addQuadCurve(to: p(0.76, -0.06), control: p(0.72, 0.06))
      path.move(to: p(0.75, 0.04))
      path.addQuadCurve(to: p(0.88, -0.04), control: p(0.84, 0.06))
      path.addQuadCurve(to: p(0.75, 0.04), control: p(0.8, -0.08))

    case .windChime:
      // A wind chime singing in the breeze: light, joyful, playful.
      path.move(to: p(0.5, 0.0))
      path.addLine(to: p(0.5, 0.08))
      path.addEllipse(in: CGRect(x: rect.minX + w * 0.12, y: rect.minY + h * 0.08, width: w * 0.76, height: h * 0.07))
      for (x, top, length) in [(0.2, 0.3, 0.3), (0.38, 0.26, 0.4), (0.62, 0.27, 0.36), (0.8, 0.32, 0.26)] as [(CGFloat, CGFloat, CGFloat)] {
        path.move(to: p(x, 0.14))
        path.addLine(to: p(x, top))
        path.addRoundedRect(in: CGRect(x: rect.minX + w * (x - 0.04), y: rect.minY + h * top, width: w * 0.08, height: h * length), cornerSize: CGSize(width: w * 0.03, height: w * 0.03))
      }
      // Clapper and sail.
      path.move(to: p(0.5, 0.15))
      path.addLine(to: p(0.5, 0.52))
      path.addEllipse(in: CGRect(x: rect.minX + w * 0.44, y: rect.minY + h * 0.52, width: w * 0.12, height: w * 0.12))
      path.move(to: p(0.5, 0.52 + 0.12 * w / h))
      path.addLine(to: p(0.5, 0.74))
      path.move(to: p(0.5, 0.74))
      path.addQuadCurve(to: p(0.56, 1.0), control: p(0.64, 0.84))
      path.addQuadCurve(to: p(0.5, 0.74), control: p(0.46, 0.86))
      // Notes ringing out.
      for radius in [0.1, 0.16] as [CGFloat] {
        let center = p(0.86, 0.5)
        path.move(to: CGPoint(x: center.x + cos(-0.5) * w * radius, y: center.y + sin(-0.5) * w * radius))
        path.addArc(center: center, radius: w * radius, startAngle: .radians(-0.5), endAngle: .radians(0.5), clockwise: false)
      }

    case .sloth:
      // A sloth asleep on its branch, in no hurry at all.
      path.move(to: p(0.0, 0.14))
      path.addQuadCurve(to: p(1.0, 0.1), control: p(0.5, 0.2))
      path.move(to: p(0.88, 0.11))
      path.addQuadCurve(to: p(0.98, 0.0), control: p(0.96, 0.08))
      path.addQuadCurve(to: p(0.88, 0.11), control: p(0.9, 0.02))
      // Body and head.
      path.addEllipse(in: CGRect(x: rect.minX + w * 0.24, y: rect.minY + h * 0.28, width: w * 0.52, height: h * 0.4))
      path.addEllipse(in: circle(0.5, 0.7, 0.17))
      // Long arms reaching up, claws hooked over the branch.
      for side in [-1.0, 1.0] as [CGFloat] {
        func q(_ x: CGFloat, _ y: CGFloat) -> CGPoint { p(0.5 + side * x, y) }
        path.move(to: q(0.2, 0.36))
        path.addCurve(to: q(0.3, 0.17), control1: q(0.26, 0.3), control2: q(0.3, 0.24))
        path.move(to: q(0.12, 0.3))
        path.addCurve(to: q(0.22, 0.16), control1: q(0.16, 0.26), control2: q(0.2, 0.2))
        for offset in [0.0, 0.04] as [CGFloat] {
          path.move(to: q(0.24 + offset, 0.17))
          path.addQuadCurve(to: q(0.27 + offset, 0.2), control: q(0.29 + offset, 0.1))
        }
      }
      // The sleepy face: eye patches, closed eyes, a soft smile.
      for side in [-1.0, 1.0] as [CGFloat] {
        let center = p(0.5 + side * 0.075, 0.68)
        let patch = CGRect(x: -w * 0.05, y: -h * 0.035, width: w * 0.1, height: h * 0.07)
        path.addEllipse(in: patch, transform: CGAffineTransform(translationX: center.x, y: center.y).rotated(by: side * 0.4))
        path.move(to: CGPoint(x: center.x - w * 0.025, y: center.y))
        path.addQuadCurve(to: CGPoint(x: center.x + w * 0.025, y: center.y), control: CGPoint(x: center.x, y: center.y + h * 0.02))
      }
      path.addEllipse(in: CGRect(x: rect.minX + w * 0.485, y: rect.minY + h * 0.73, width: w * 0.03, height: h * 0.02))
      path.move(to: p(0.46, 0.79))
      path.addQuadCurve(to: p(0.54, 0.79), control: p(0.5, 0.82))

    case .balloon:
      // A hot-air balloon drifting free and joyful on the breeze.
      path.move(to: p(0.5, 0.0))
      path.addCurve(to: p(0.4, 0.66), control1: p(-0.08, 0.02), control2: p(0.06, 0.46))
      path.addLine(to: p(0.6, 0.66))
      path.addCurve(to: p(0.5, 0.0), control1: p(0.94, 0.46), control2: p(1.08, 0.02))
      // Gores down the envelope.
      path.move(to: p(0.5, 0.0))
      path.addCurve(to: p(0.46, 0.66), control1: p(0.28, 0.12), control2: p(0.3, 0.46))
      path.move(to: p(0.5, 0.0))
      path.addCurve(to: p(0.54, 0.66), control1: p(0.72, 0.12), control2: p(0.7, 0.46))
      // A band around its widest part.
      path.move(to: p(0.1, 0.32))
      path.addQuadCurve(to: p(0.9, 0.32), control: p(0.5, 0.4))
      // Ropes and basket.
      path.move(to: p(0.4, 0.66))
      path.addLine(to: p(0.42, 0.84))
      path.move(to: p(0.6, 0.66))
      path.addLine(to: p(0.58, 0.84))
      path.addRoundedRect(in: CGRect(x: rect.minX + w * 0.4, y: rect.minY + h * 0.84, width: w * 0.2, height: h * 0.12), cornerSize: CGSize(width: w * 0.02, height: w * 0.02))

    case .boulder:
      // A great faceted stone settled into the earth: immovable, unhurried.
      let outline: [(CGFloat, CGFloat)] = [(0.12, 1.0), (0.15, 0.62), (0.3, 0.3), (0.52, 0.16), (0.76, 0.26), (0.9, 0.56), (0.9, 1.0)]
      path.move(to: p(outline[0].0, outline[0].1))
      for point in outline.dropFirst() { path.addLine(to: p(point.0, point.1)) }
      path.closeSubpath()
      // Facets catching the light.
      for line in [
        [(0.3, 0.3), (0.42, 0.56), (0.36, 1.0)],
        [(0.52, 0.16), (0.6, 0.48), (0.42, 0.56)],
        [(0.76, 0.26), (0.6, 0.48), (0.7, 1.0)],
        [(0.15, 0.62), (0.42, 0.56)],
      ] as [[(CGFloat, CGFloat)]] {
        path.move(to: p(line[0].0, line[0].1))
        for point in line.dropFirst() { path.addLine(to: p(point.0, point.1)) }
      }
      // Pebbles resting at its foot.
      path.addEllipse(in: CGRect(x: rect.minX + w * 0.0, y: rect.minY + h * 0.88, width: w * 0.1, height: h * 0.12))
      path.addEllipse(in: CGRect(x: rect.minX + w * 0.92, y: rect.minY + h * 0.9, width: w * 0.08, height: h * 0.1))

    case .flute:
      // A bamboo flute and its slow, melodic notes drifting away.
      var flute = Path()
      flute.addRoundedRect(in: CGRect(x: -0.46, y: -0.045, width: 0.92, height: 0.09), cornerSize: CGSize(width: 0.04, height: 0.04))
      flute.addEllipse(in: CGRect(x: -0.36, y: -0.018, width: 0.05, height: 0.036))
      for index in 0..<6 {
        let x = -0.04 + 0.075 * CGFloat(index)
        flute.addEllipse(in: CGRect(x: x, y: -0.015, width: 0.034, height: 0.03))
      }
      for x in [-0.42, -0.4, 0.4, 0.42] as [CGFloat] {
        flute.move(to: CGPoint(x: x, y: -0.045))
        flute.addLine(to: CGPoint(x: x, y: 0.045))
      }
      let along = CGAffineTransform(translationX: rect.minX + w * 0.46, y: rect.minY + h * 0.74)
        .rotated(by: -0.18)
        .scaledBy(x: w * 0.98, y: w * 0.98)
      path.addPath(flute, transform: along)
      // Notes rising on a gentle current.
      path.move(to: p(0.86, 0.5))
      path.addCurve(to: p(0.98, 0.04), control1: p(0.98, 0.42), control2: p(0.84, 0.2))
      for (x, y) in [(0.74, 0.3), (0.9, 0.14)] as [(CGFloat, CGFloat)] {
        let head = CGRect(x: -w * 0.03, y: -w * 0.02, width: w * 0.06, height: w * 0.04)
        path.addEllipse(in: head, transform: CGAffineTransform(translationX: rect.minX + w * x, y: rect.minY + h * y).rotated(by: -0.4))
        let stem = CGPoint(x: rect.minX + w * (x + 0.026), y: rect.minY + h * y - w * 0.01)
        path.move(to: stem)
        path.addLine(to: CGPoint(x: stem.x, y: stem.y - w * 0.12))
        path.addQuadCurve(to: CGPoint(x: stem.x + w * 0.05, y: stem.y - w * 0.05), control: CGPoint(x: stem.x + w * 0.06, y: stem.y - w * 0.09))
      }

    case .paintbrush:
      // A brush mid-stroke, trailing a free, joyful swirl of paint.
      var brush = Path()
      brush.move(to: .zero)
      brush.addQuadCurve(to: CGPoint(x: 0.24, y: -0.07), control: CGPoint(x: 0.06, y: -0.07))
      brush.addLine(to: CGPoint(x: 0.24, y: 0.07))
      brush.addQuadCurve(to: .zero, control: CGPoint(x: 0.06, y: 0.07))
      brush.addRect(CGRect(x: 0.24, y: -0.065, width: 0.11, height: 0.13))
      brush.move(to: CGPoint(x: 0.35, y: -0.05))
      brush.addLine(to: CGPoint(x: 0.94, y: -0.03))
      brush.addQuadCurve(to: CGPoint(x: 0.94, y: 0.03), control: CGPoint(x: 0.99, y: 0))
      brush.addLine(to: CGPoint(x: 0.35, y: 0.05))
      brush.move(to: CGPoint(x: 0.29, y: -0.065))
      brush.addLine(to: CGPoint(x: 0.29, y: 0.065))
      let tip = p(0.4, 0.62)
      path.addPath(brush, transform: CGAffineTransform(translationX: tip.x, y: tip.y).rotated(by: -0.82).scaledBy(x: w * 0.8, y: w * 0.8))
      // The painted swirl.
      path.move(to: tip)
      path.addCurve(to: p(0.1, 0.7), control1: p(0.3, 0.74), control2: p(0.14, 0.58))
      path.addCurve(to: p(0.32, 0.94), control1: p(0.06, 0.84), control2: p(0.18, 0.98))
      path.addCurve(to: p(0.74, 0.84), control1: p(0.46, 0.9), control2: p(0.58, 0.8))
      path.move(to: p(0.36, 0.66))
      path.addCurve(to: p(0.16, 0.72), control1: p(0.28, 0.74), control2: p(0.18, 0.64))
      // Flecks of paint.
      for (x, y, r) in [(0.82, 0.78, 0.018), (0.88, 0.86, 0.012), (0.22, 0.5, 0.014)] as [(CGFloat, CGFloat, CGFloat)] {
        path.addEllipse(in: CGRect(x: rect.minX + w * (x - r), y: rect.minY + h * y - w * r, width: w * r * 2, height: w * r * 2))
      }

    case .notes:
      // Slow, melodic notes drifting along a gentle line of song.
      path.move(to: p(0.0, 0.86))
      path.addCurve(to: p(1.0, 0.7), control1: p(0.3, 0.98), control2: p(0.62, 0.56))
      func head(_ x: CGFloat, _ y: CGFloat, open: Bool = false) -> CGPoint {
        let size = CGRect(x: -w * 0.045, y: -w * 0.03, width: w * 0.09, height: w * 0.06)
        let transform = CGAffineTransform(translationX: rect.minX + w * x, y: rect.minY + h * y).rotated(by: -0.4)
        path.addEllipse(in: size, transform: transform)
        if open {
          path.addEllipse(in: size.insetBy(dx: w * 0.022, dy: w * 0.014), transform: transform)
        }
        return CGPoint(x: rect.minX + w * (x + 0.04), y: rect.minY + h * y - w * 0.012)
      }
      // A pair of beamed notes.
      let first = head(0.16, 0.66)
      let second = head(0.38, 0.58)
      let rise = w * 0.24
      path.move(to: first)
      path.addLine(to: CGPoint(x: first.x, y: first.y - rise))
      path.move(to: second)
      path.addLine(to: CGPoint(x: second.x, y: second.y - rise))
      path.move(to: CGPoint(x: first.x, y: first.y - rise))
      path.addLine(to: CGPoint(x: second.x, y: second.y - rise))
      path.move(to: CGPoint(x: first.x, y: first.y - rise + w * 0.04))
      path.addLine(to: CGPoint(x: second.x, y: second.y - rise + w * 0.04))
      // A long, open note, held.
      let held = head(0.62, 0.42, open: true)
      path.move(to: held)
      path.addLine(to: CGPoint(x: held.x, y: held.y - rise))
      // A single note with a soft flag.
      let single = head(0.84, 0.28)
      path.move(to: single)
      path.addLine(to: CGPoint(x: single.x, y: single.y - rise * 0.9))
      path.addQuadCurve(to: CGPoint(x: single.x + w * 0.07, y: single.y - rise * 0.45), control: CGPoint(x: single.x + w * 0.09, y: single.y - rise * 0.7))

    case .pinwheel:
      // A pinwheel planted in the ground, spun by the breeze: light, playful and free.
      let hub = CGPoint(x: rect.midX, y: rect.minY + w * 0.44)
      let reach = w * 0.42
      func at(_ degrees: Double, _ radius: CGFloat) -> CGPoint {
        CGPoint(x: hub.x + cos(degrees * .pi / 180) * radius, y: hub.y + sin(degrees * .pi / 180) * radius)
      }
      // The stick, down to the ground.
      path.move(to: CGPoint(x: hub.x, y: hub.y + w * 0.04))
      path.addLine(to: CGPoint(x: hub.x, y: rect.maxY))
      // Four blades, each folded and curling toward the next.
      for blade in 0..<4 {
        let angle = -45.0 + 90.0 * Double(blade)
        path.move(to: hub)
        path.addLine(to: at(angle, reach))
        path.addQuadCurve(to: at(angle + 90, reach * 0.4), control: at(angle + 52, reach * 0.95))
        path.closeSubpath()
        // The fold down the middle of each blade.
        path.move(to: hub)
        path.addLine(to: at(angle + 28, reach * 0.62))
      }
      path.addEllipse(in: CGRect(x: hub.x - w * 0.03, y: hub.y - w * 0.03, width: w * 0.06, height: w * 0.06))
      // A sense of spin.
      for (start, end, radius) in [(200.0, 250.0, 1.18), (20.0, 70.0, 1.18)] {
        path.move(to: at(start, reach * radius))
        path.addArc(center: hub, radius: reach * radius, startAngle: .degrees(start), endAngle: .degrees(end), clockwise: false)
      }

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
      // The whole disc, with the lit half open and the shadowed half finely hatched.
      let radius = min(w, h) * 0.4
      let center = p(0.5, 0.5)
      path.addEllipse(in: circle(0.5, 0.5, 0.4))
      path.move(to: CGPoint(x: center.x, y: center.y - radius))
      path.addLine(to: CGPoint(x: center.x, y: center.y + radius))
      for row in 1...9 {
        let dy = radius * (CGFloat(row) / 5 - 1)
        let half = sqrt(max(0, radius * radius - dy * dy))
        guard half > radius * 0.18 else { continue }
        path.move(to: CGPoint(x: center.x - half + radius * 0.1, y: center.y + dy))
        path.addLine(to: CGPoint(x: center.x - radius * 0.08, y: center.y + dy))
      }

    case .fullMoon:
      path.addEllipse(in: circle(0.5, 0.5, 0.34))
      path.addEllipse(in: circle(0.64, 0.36, 0.05))
      // A soft shadow along one edge, for roundness.
      path.move(to: p(0.32, 0.3))
      path.addQuadCurve(to: p(0.32, 0.7), control: p(0.22, 0.5))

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
      // A full, spreading tree, deep-rooted and long-lived.
      let crown = CGPoint(x: 0.5, y: 0.34)
      let bumps = 13
      for index in 0...bumps {
        let angle = Double(index) / Double(bumps) * 2 * .pi + .pi / 2
        let wobble = index.isMultiple(of: 2) ? 1.0 : 0.94
        let point = p(crown.x + cos(angle) * 0.46 * wobble, crown.y + sin(angle) * 0.32 * wobble)
        if index == 0 {
          path.move(to: point)
        } else {
          let mid = (Double(index) - 0.5) / Double(bumps) * 2 * .pi + .pi / 2
          path.addQuadCurve(to: point, control: p(crown.x + cos(mid) * 0.53, crown.y + sin(mid) * 0.38))
        }
      }
      path.closeSubpath()
      // Inner clusters of leaves.
      for (x, y, r, start, end) in [(0.3, 0.3, 0.12, 200.0, 340.0), (0.62, 0.22, 0.13, 190.0, 330.0), (0.7, 0.44, 0.11, 160.0, 300.0), (0.4, 0.48, 0.1, 170.0, 320.0)] as [(CGFloat, CGFloat, CGFloat, Double, Double)] {
        let center = p(x, y)
        path.move(to: CGPoint(x: center.x + cos(start * .pi / 180) * w * r, y: center.y + sin(start * .pi / 180) * w * r * 0.8))
        path.addArc(center: center, radius: w * r, startAngle: .degrees(start), endAngle: .degrees(end), clockwise: false)
      }
      // Trunk with branches reaching into the crown.
      path.move(to: p(0.44, 0.98))
      path.addCurve(to: p(0.46, 0.6), control1: p(0.47, 0.86), control2: p(0.47, 0.7))
      path.addLine(to: p(0.32, 0.5))
      path.move(to: p(0.46, 0.66))
      path.addLine(to: p(0.5, 0.52))
      path.addLine(to: p(0.48, 0.42))
      path.move(to: p(0.56, 0.98))
      path.addCurve(to: p(0.54, 0.62), control1: p(0.53, 0.86), control2: p(0.53, 0.72))
      path.addLine(to: p(0.68, 0.52))
      // Roots.
      for (x, y) in [(0.3, 1.0), (0.38, 0.99), (0.64, 0.99), (0.72, 1.0)] as [(CGFloat, CGFloat)] {
        path.move(to: p(x < 0.5 ? 0.45 : 0.55, 0.95))
        path.addQuadCurve(to: p(x, y), control: p((x + 0.5) / 2, 0.95))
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
      // A peak rising from the ground, its snowcap catching the light: driven and sure.
      path.move(to: p(0.0, 1.0))
      path.addLine(to: p(0.5, 0.04))
      path.addLine(to: p(1.0, 1.0))
      // A lower shoulder ridge behind.
      path.move(to: p(0.7, 0.42))
      path.addLine(to: p(0.84, 0.3))
      path.addLine(to: p(1.0, 0.56))
      // Snowcap.
      path.move(to: p(0.36, 0.31))
      path.addLine(to: p(0.43, 0.38))
      path.addLine(to: p(0.5, 0.31))
      path.addLine(to: p(0.57, 0.39))
      path.addLine(to: p(0.64, 0.31))
      // A ridge line down the face.
      path.move(to: p(0.5, 0.31))
      path.addLine(to: p(0.54, 0.56))
      path.addLine(to: p(0.48, 0.78))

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
