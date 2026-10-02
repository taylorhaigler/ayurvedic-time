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
        let inner = w * 0.29
        let outer = w * (ray.isMultiple(of: 2) ? 0.46 : 0.38)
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
      groundArc(&path, in: rect, at: VignetteLayout.ground)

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
      path.addPath(SprigShape().path(in: rect))

    case .grass:
      // Blades of grass along the ground, all bending the same way in a cool breeze.
      for blade in 0..<17 {
        let x = 0.03 + 0.058 * Double(blade)
        let height = 0.06 + 0.05 * Double((blade * 7) % 5) / 4
        let lean = 0.03 + 0.012 * Double(blade % 3)
        // Follow the horizon's gentle arc.
        let base = VignetteLayout.ground + 0.015 - 0.06 * x * (1 - x)
        path.move(to: p(x, base))
        path.addQuadCurve(to: p(x + lean, base - height), control: p(x + 0.004, base - height * 0.6))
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

    case .rain:
      for (x, y) in [(0.3, 0.56), (0.45, 0.6), (0.6, 0.55), (0.72, 0.62), (0.36, 0.7), (0.54, 0.72), (0.24, 0.66), (0.66, 0.76)] {
        path.move(to: p(x, y))
        path.addLine(to: p(x - 0.04, y + 0.06))
      }

    case .jagged:
      for side in [-1.0, 1.0] {
        let x0 = 0.5 + side * 0.24
        path.move(to: p(x0, 0.22))
        path.addLine(to: p(x0 + side * 0.08, 0.3))
        path.addLine(to: p(x0 - side * 0.02, 0.36))
        path.addLine(to: p(x0 + side * 0.12, 0.46))
        path.addLine(to: p(x0 + side * 0.02, 0.52))
        path.addLine(to: p(x0 + side * 0.14, 0.62))
      }
      path.move(to: p(0.06, 0.82))
      for step in 0..<8 {
        path.addLine(to: p(0.06 + 0.11 * Double(step + 1), step.isMultiple(of: 2) ? 0.76 : 0.84))
      }

    case .spiral:
      let turns = 2.6
      let steps = 120
      for step in 0...steps {
        let t = Double(step) / Double(steps)
        let angle = t * turns * 2 * .pi
        let radius = w * (0.05 + 0.36 * t)
        let point = CGPoint(x: focus.x + cos(angle) * radius, y: focus.y + sin(angle) * radius)
        step == 0 ? path.move(to: point) : path.addLine(to: point)
      }

    case .cairn:
      var base = p(0, VignetteLayout.ground).y
      for width in [0.5, 0.4, 0.32, 0.24, 0.16] {
        let height = width * w * 0.42
        path.addEllipse(in: CGRect(x: rect.midX - w * width / 2, y: base - height, width: w * width, height: height))
        base -= height * 0.94
      }

    case .cracks:
      // Parched, cracked earth spreading across the whole lower half.
      for line in [
        [(0.0, 0.58), (0.16, 0.62), (0.28, 0.56), (0.44, 0.63), (0.6, 0.57), (0.76, 0.62), (1.0, 0.56)],
        [(0.0, 0.76), (0.12, 0.72), (0.3, 0.78), (0.5, 0.73), (0.68, 0.8), (0.86, 0.74), (1.0, 0.78)],
        [(0.04, 0.94), (0.22, 0.9), (0.4, 0.96), (0.62, 0.9), (0.8, 0.95), (1.0, 0.91)],
      ] as [[(CGFloat, CGFloat)]] {
        path.move(to: p(line[0].0, line[0].1))
        for point in line.dropFirst() { path.addLine(to: p(point.0, point.1)) }
      }
      // Branching cracks joining the rows.
      for (x0, y0, x1, y1, x2, y2) in [
        (0.16, 0.62, 0.14, 0.68, 0.12, 0.72), (0.44, 0.63, 0.47, 0.68, 0.5, 0.73), (0.76, 0.62, 0.8, 0.68, 0.86, 0.74),
        (0.3, 0.78, 0.26, 0.84, 0.22, 0.9), (0.68, 0.8, 0.64, 0.85, 0.62, 0.9), (0.5, 0.73, 0.53, 0.78, 0.56, 0.8),
        (0.28, 0.56, 0.3, 0.5, 0.26, 0.46), (0.6, 0.57, 0.62, 0.52, 0.66, 0.48), (0.9, 0.75, 0.94, 0.82, 0.92, 0.9),
      ] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] {
        path.move(to: p(x0, y0))
        path.addLine(to: p(x1, y1))
        path.addLine(to: p(x2, y2))
      }

    case .gusts:
      for (y, start, end, curl) in [(0.32, 0.18, 0.86, true), (0.44, 0.04, 0.64, true), (0.5, 0.4, 0.98, false)] as [(CGFloat, CGFloat, CGFloat, Bool)] {
        path.move(to: p(start, y))
        path.addCurve(to: p(end, y - 0.01), control1: p(start + (end - start) * 0.35, y - 0.04), control2: p(start + (end - start) * 0.65, y + 0.03))
        if curl {
          path.addArc(center: p(end, y - 0.035), radius: w * 0.05, startAngle: .degrees(90), endAngle: .degrees(-150), clockwise: true)
        }
      }

    case .dew:
      for (x, y, size) in [(0.22, 0.7, 0.07), (0.72, 0.66, 0.06), (0.44, 0.8, 0.08), (0.8, 0.84, 0.05), (0.18, 0.88, 0.05), (0.62, 0.92, 0.05), (0.2, 0.3, 0.05), (0.82, 0.24, 0.06)] {
        let top = p(x, y)
        let radius = w * size / 2
        let bottom = CGPoint(x: top.x, y: top.y + radius * 2.6)
        path.move(to: top)
        path.addQuadCurve(to: CGPoint(x: top.x + radius, y: bottom.y - radius), control: CGPoint(x: top.x + radius * 0.4, y: top.y + radius))
        path.addArc(center: CGPoint(x: top.x, y: bottom.y - radius), radius: radius, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
        path.addQuadCurve(to: top, control: CGPoint(x: top.x - radius * 0.4, y: top.y + radius))
      }

    case .curlyStrands, .straightStrands, .wavyStrands:
      let headRadius = w * 0.24
      let count = element == .wavyStrands ? 9 : 7
      for strand in 0..<count {
        let angle = Double.pi * (1.05 + 0.9 * Double(strand) / Double(count - 1))
        let start = CGPoint(x: focus.x + cos(angle) * headRadius, y: focus.y + sin(angle) * headRadius)
        let side: CGFloat = start.x < focus.x ? -1 : 1
        let spread = abs(start.x - focus.x) / headRadius
        let endX = focus.x + side * (headRadius + w * 0.06 * spread + w * 0.02)
        let end = CGPoint(x: endX, y: rect.minY + h * (0.78 + 0.06 * spread))
        path.move(to: start)
        switch element {
        case .straightStrands:
          path.addCurve(
            to: end,
            control1: CGPoint(x: start.x + side * w * 0.2 * spread, y: start.y - h * 0.02),
            control2: CGPoint(x: endX, y: focus.y)
          )
        case .wavyStrands:
          let mid = CGPoint(x: endX - side * w * 0.04, y: (start.y + end.y) / 2 + h * 0.06)
          path.addCurve(to: mid, control1: CGPoint(x: start.x + side * w * 0.28 * spread, y: start.y), control2: CGPoint(x: mid.x + side * w * 0.12, y: mid.y - h * 0.1))
          path.addCurve(to: end, control1: CGPoint(x: mid.x - side * w * 0.1, y: mid.y + h * 0.06), control2: CGPoint(x: end.x + side * w * 0.08, y: end.y - h * 0.08))
        default:
          // Curls: a sweep down the side, finished with a small loop.
          let curl = CGPoint(x: endX, y: end.y - h * 0.06)
          path.addCurve(to: curl, control1: CGPoint(x: start.x + side * w * 0.3 * spread, y: start.y), control2: CGPoint(x: endX + side * w * 0.12, y: focus.y + h * 0.12))
          path.addArc(center: CGPoint(x: curl.x - side * w * 0.035, y: curl.y), radius: w * 0.035, startAngle: .degrees(side > 0 ? 0 : 180), endAngle: .degrees(side > 0 ? 359 : -179), clockwise: side < 0)
        }
      }

    case .glances:
      for side in [-1.0, 1.0] {
        for (offset, length) in [(-0.05, 0.08), (0.0, 0.12), (0.05, 0.08)] {
          let x = 0.5 + side * 0.3
          path.move(to: p(x, 0.42 + offset))
          path.addLine(to: p(x + side * length, 0.42 + offset * 1.6))
        }
      }

    case .energyWaves:
      restlessHills(&path, in: rect)

    case .energySteady:
      path.move(to: p(0.06, 0.9))
      path.addCurve(to: p(0.34, 0.68), control1: p(0.16, 0.9), control2: p(0.22, 0.68))
      path.addLine(to: p(0.94, 0.68))
      path.move(to: p(0.06, 0.94))
      path.addLine(to: p(0.94, 0.94))

    case .energyRise:
      path.move(to: p(0.06, 0.9))
      path.addCurve(to: p(0.94, 0.66), control1: p(0.4, 0.9), control2: p(0.6, 0.66))
      path.move(to: p(0.06, 0.94))
      path.addLine(to: p(0.94, 0.94))

    case .bowl:
      let rim = CGRect(x: rect.minX + w * 0.18, y: focus.y - h * 0.02, width: w * 0.64, height: h * 0.05)
      path.addEllipse(in: rim)
      path.move(to: CGPoint(x: rim.minX, y: rim.midY))
      path.addQuadCurve(to: CGPoint(x: rim.maxX, y: rim.midY), control: CGPoint(x: rect.midX, y: rim.midY + h * 0.26))
      path.move(to: p(0.4, focus.y / h + 0.15))
      path.addLine(to: p(0.6, focus.y / h + 0.15))

    case .steam:
      for x in [0.36, 0.5, 0.64] {
        path.move(to: p(x, 0.36))
        path.addCurve(to: p(x, 0.14), control1: p(x - 0.07, 0.3), control2: p(x + 0.07, 0.2))
      }

    case .soundRapid:
      // Quick ripples of sound on either side of the speech bubbles.
      for radius in [0.26, 0.32, 0.38, 0.44] {
        let r = w * radius
        for (start, end) in [(-35.0, 35.0), (145.0, 215.0)] {
          let angle = start * .pi / 180
          path.move(to: CGPoint(x: focus.x + cos(angle) * r, y: focus.y + sin(angle) * r))
          path.addArc(center: focus, radius: r, startAngle: .degrees(start), endAngle: .degrees(end), clockwise: false)
        }
      }

    case .soundSharp:
      for (index, height) in [0.06, 0.14, 0.22, 0.1, 0.18, 0.08, 0.04].enumerated() {
        let x = 0.2 + 0.1 * Double(index)
        path.move(to: p(x, 0.8 - height / 2))
        path.addLine(to: p(x, 0.8 + height / 2))
      }

    case .soundSoft:
      for (row, y) in [0.72, 0.82].enumerated() {
        path.move(to: p(0.04, y))
        for segment in 0..<2 {
          let x0 = 0.04 + 0.46 * Double(segment)
          let lift = (segment.isMultiple(of: 2) ? -0.035 : 0.035) * (row == 0 ? 1 : -1)
          path.addQuadCurve(to: p(x0 + 0.46, y), control: p(x0 + 0.23, y + lift * 2))
        }
      }

    case .brushStrokes:
      path.move(to: p(0.06, 0.8))
      path.addCurve(to: p(0.94, 0.66), control1: p(0.3, 0.6), control2: p(0.6, 0.92))
      path.move(to: p(0.1, 0.9))
      path.addCurve(to: p(0.9, 0.8), control1: p(0.36, 0.76), control2: p(0.62, 0.98))
      path.move(to: p(0.16, 0.7))
      path.addQuadCurve(to: p(0.44, 0.66), control: p(0.3, 0.6))

    case .crescent, .stars, .dots:
      break
    }
    return path
  }
}

enum VignetteLayout {
  /// Where the central symbol sits, in unit coordinates of the tile.
  static let focus = CGPoint(x: 0.5, y: 0.42)
  /// The height of the shared ground line, as a fraction of the tile's height.
  static let ground: CGFloat = 0.82

  /// Scene elements that already give the vignette a ground or base of its own.
  static let groundingElements: Set<SceneElement> = [
    .horizon, .dunes, .hills, .mountains, .waves, .ripples, .cracks, .jagged,
    .energyWaves, .energySteady, .energyRise, .soundSoft, .soundSharp,
  ]
}

/// Uneven hills that rise and fall without settling, for energy that comes in waves.
private func restlessHills(_ path: inout Path, in rect: CGRect) {
  func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
    CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
  }
  path.move(to: p(0, 0.82))
  var previous: CGFloat = 0
  for (x, valley, peak) in [(0.2, 0.8, 0.62), (0.4, 0.83, 0.72), (0.6, 0.79, 0.58), (0.8, 0.83, 0.74), (1.0, 0.8, 0.66)] as [(CGFloat, CGFloat, CGFloat)] {
    path.addQuadCurve(to: p(x, valley), control: p((previous + x) / 2, peak))
    previous = x
  }
}

/// A gentle arc across the tile, rising slightly in the middle like a distant horizon.
private func groundArc(_ path: inout Path, in rect: CGRect, at y: CGFloat) {
  path.move(to: CGPoint(x: rect.minX, y: rect.minY + (y + 0.015) * rect.height))
  path.addQuadCurve(
    to: CGPoint(x: rect.maxX, y: rect.minY + (y + 0.015) * rect.height),
    control: CGPoint(x: rect.midX, y: rect.minY + (y - 0.015) * rect.height)
  )
}

/// Soft tonal fills beneath a vignette's landforms, water and energy lines, for a sense of depth.
struct VignetteGround: Shape {
  var element: SceneElement

  func path(in rect: CGRect) -> Path {
    let w = rect.width
    let h = rect.height
    func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
      CGPoint(x: rect.minX + x * w, y: rect.minY + y * h)
    }
    func closeToBottom(_ path: inout Path, from start: CGFloat, to end: CGFloat) {
      path.addLine(to: p(end, 1))
      path.addLine(to: p(start, 1))
      path.closeSubpath()
    }
    var path = Path()

    switch element {
    case .horizon:
      groundArc(&path, in: rect, at: VignetteLayout.ground)
      closeToBottom(&path, from: 0, to: 1)

    case .dunes:
      path.move(to: p(0, 0.84))
      path.addQuadCurve(to: p(1, 0.76), control: p(0.42, 0.68))
      closeToBottom(&path, from: 0, to: 1)
      path.move(to: p(0.18, 1))
      path.addQuadCurve(to: p(1, 0.88), control: p(0.62, 0.8))
      closeToBottom(&path, from: 0.18, to: 1)

    case .hills:
      path.move(to: p(0, 0.86))
      path.addQuadCurve(to: p(0.62, 0.84), control: p(0.3, 0.66))
      closeToBottom(&path, from: 0, to: 0.62)
      path.move(to: p(0.38, 0.86))
      path.addQuadCurve(to: p(1, 0.8), control: p(0.72, 0.62))
      closeToBottom(&path, from: 0.38, to: 1)

    case .mountains:
      path.move(to: p(0, 0.86))
      path.addLine(to: p(0.3, 0.62))
      path.addLine(to: p(0.46, 0.74))
      path.addLine(to: p(0.68, 0.56))
      path.addLine(to: p(1, 0.84))
      closeToBottom(&path, from: 0, to: 1)

    case .waves:
      groundArc(&path, in: rect, at: 0.79)
      closeToBottom(&path, from: 0, to: 1)

    case .ripples:
      groundArc(&path, in: rect, at: 0.81)
      closeToBottom(&path, from: 0, to: 1)

    case .energyWaves:
      restlessHills(&path, in: rect)
      closeToBottom(&path, from: 0, to: 1)

    case .energySteady:
      path.move(to: p(0.06, 0.9))
      path.addCurve(to: p(0.34, 0.68), control1: p(0.16, 0.9), control2: p(0.22, 0.68))
      path.addLine(to: p(0.94, 0.68))
      path.addLine(to: p(0.94, 0.94))
      path.addLine(to: p(0.06, 0.94))
      path.closeSubpath()

    case .energyRise:
      path.move(to: p(0.06, 0.9))
      path.addCurve(to: p(0.94, 0.66), control1: p(0.4, 0.9), control2: p(0.6, 0.66))
      path.addLine(to: p(0.94, 0.94))
      path.addLine(to: p(0.06, 0.94))
      path.closeSubpath()

    case .bowl:
      let focusY = rect.minY + h * VignetteLayout.focus.y
      let rim = CGRect(x: rect.minX + w * 0.18, y: focusY - h * 0.02, width: w * 0.64, height: h * 0.05)
      path.move(to: CGPoint(x: rim.minX, y: rim.midY))
      path.addQuadCurve(to: CGPoint(x: rim.maxX, y: rim.midY), control: CGPoint(x: rect.midX, y: rim.midY + h * 0.26))
      path.closeSubpath()

    default:
      break
    }
    return path
  }
}

/// A fine, deterministic speckle that gives each tile the feel of printed paper.
struct PaperGrain: View {
  var ink: Color
  var seed: Int

  var body: some View {
    Canvas { context, size in
      var state = UInt64(truncatingIfNeeded: seed &* 2_654_435_761 &+ 1)
      func next() -> Double {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return Double(state >> 33) / Double(UInt64(1) << 31)
      }
      for _ in 0..<220 {
        let x = next() * size.width
        let y = next() * size.height
        let radius = 0.3 + next() * 0.45
        context.fill(
          Path(ellipseIn: CGRect(x: x, y: y, width: radius * 2, height: radius * 2)),
          with: .color(ink.opacity(0.05 + next() * 0.07))
        )
      }
    }
    .allowsHitTesting(false)
  }
}
