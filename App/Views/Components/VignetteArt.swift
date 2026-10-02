import SwiftUI

/// A four-pointed sparkle drawn as a fine outline, to match the vignettes' line art.
struct SparkleShape: Shape {
  func path(in rect: CGRect) -> Path {
    let center = CGPoint(x: rect.midX, y: rect.midY)
    let radius = min(rect.width, rect.height) / 2
    let points = [CGPoint(x: 0, y: -1), CGPoint(x: 1, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: -1, y: 0)]
    var path = Path()
    path.move(to: CGPoint(x: center.x, y: center.y - radius))
    for index in 1...4 {
      let point = points[index % 4]
      let pinch = radius * 0.14
      path.addQuadCurve(
        to: CGPoint(x: center.x + point.x * radius, y: center.y + point.y * radius),
        control: CGPoint(x: center.x + (points[index - 1].x + point.x) * pinch, y: center.y + (points[index - 1].y + point.y) * pinch)
      )
    }
    path.closeSubpath()
    return path
  }
}

// MARK: - Portrait

/// Shared proportions for the hair portrait, in unit coordinates of the tile
/// (x as a fraction of width, y as a fraction of height; the head radius as a fraction of width).
private enum Portrait {
  static let head = CGPoint(x: 0.5, y: 0.36)
  static let headRadius: CGFloat = 0.2
}

/// Head, neck and shoulders seen from behind, standing in for the figure in the hair vignettes.
/// When `closed`, the outline is closed along the bottom edge so it can be filled.
struct PortraitBodyShape: Shape {
  var closed = false

  func path(in rect: CGRect) -> Path {
    let w = rect.width
    let h = rect.height
    func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
      CGPoint(x: rect.minX + x * w, y: rect.minY + y * h)
    }
    var path = Path()
    let head = p(Portrait.head.x, Portrait.head.y)
    let r = Portrait.headRadius * w
    path.addEllipse(in: CGRect(x: head.x - r, y: head.y - r, width: r * 2, height: r * 2))

    // Down the left shoulder to the bottom, across, and back up the right.
    path.move(to: p(0.42, 0.46))
    path.addLine(to: p(0.42, 0.55))
    path.addQuadCurve(to: p(0.15, 0.635), control: p(0.38, 0.6))
    path.addCurve(to: p(0.05, 0.78), control1: p(0.08, 0.65), control2: p(0.05, 0.71))
    path.addLine(to: p(0.04, 1.02))
    if closed {
      path.addLine(to: p(0.96, 1.02))
    } else {
      path.move(to: p(0.96, 1.02))
    }
    path.addLine(to: p(0.95, 0.78))
    path.addCurve(to: p(0.85, 0.635), control1: p(0.95, 0.71), control2: p(0.92, 0.65))
    path.addQuadCurve(to: p(0.58, 0.55), control: p(0.62, 0.6))
    path.addLine(to: p(0.58, 0.46))
    if closed { path.closeSubpath() }
    return path
  }
}

/// Hair over the back of the portrait's head. The silhouette is a closed shape for filling and
/// outlining; the strands are the finer texture lines inside it.
struct PortraitHairShape: Shape {
  var texture: VignetteFocal.HairTexture
  var part: Part

  enum Part {
    case silhouette
    case strands
  }

  func path(in rect: CGRect) -> Path {
    let w = rect.width
    let h = rect.height
    let center = CGPoint(x: rect.minX + Portrait.head.x * w, y: rect.minY + Portrait.head.y * h)
    let r = Portrait.headRadius * w
    func y(_ unit: CGFloat) -> CGFloat { rect.minY + unit * h }
    var path = Path()

    switch texture {
    case .straight:
      // Fine hair falling straight past the shoulders.
      let radius = r * 1.06
      let hem = y(0.665)
      if part == .silhouette {
        path.addArc(center: center, radius: radius, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        // Sides that hug in slightly, softly rounded at the ends.
        path.addQuadCurve(to: CGPoint(x: center.x + radius - w * 0.012, y: hem - h * 0.02), control: CGPoint(x: center.x + radius + w * 0.004, y: center.y + h * 0.12))
        path.addQuadCurve(to: CGPoint(x: center.x + radius - w * 0.05, y: hem), control: CGPoint(x: center.x + radius - w * 0.014, y: hem))
        path.addQuadCurve(to: CGPoint(x: center.x, y: hem + h * 0.006), control: CGPoint(x: center.x + radius * 0.4, y: hem + h * 0.01))
        path.addQuadCurve(to: CGPoint(x: center.x - radius + w * 0.05, y: hem), control: CGPoint(x: center.x - radius * 0.4, y: hem + h * 0.004))
        path.addQuadCurve(to: CGPoint(x: center.x - radius + w * 0.012, y: hem - h * 0.02), control: CGPoint(x: center.x - radius + w * 0.014, y: hem))
        path.addQuadCurve(to: CGPoint(x: center.x - radius, y: center.y), control: CGPoint(x: center.x - radius - w * 0.004, y: center.y + h * 0.12))
        path.closeSubpath()
      } else {
        // Strands fanning from the crown and falling straight.
        for fraction in [-0.72, -0.44, -0.16, 0.16, 0.44, 0.72] as [CGFloat] {
          let angle = fraction * 1.25
          let start = CGPoint(x: center.x + sin(angle) * radius * 0.72, y: center.y - cos(angle) * radius * 0.72)
          let end = CGPoint(x: center.x + fraction * (radius - w * 0.03), y: hem - h * (0.01 + abs(fraction) * 0.012))
          path.move(to: start)
          path.addQuadCurve(to: end, control: CGPoint(x: end.x + fraction * w * 0.03, y: center.y + h * 0.02))
        }
      }

    case .wavy:
      // Thick, lustrous waves with volume at the sides and a scalloped hem.
      let radius = r * 1.16
      let hem = y(0.73)
      func side(_ s: CGFloat, inset: CGFloat) -> (CGPoint, CGPoint, CGPoint, CGPoint, CGPoint, CGPoint, CGPoint) {
        let x = center.x + s * (radius - inset)
        return (
          CGPoint(x: x + s * w * 0.04, y: y(0.555)),
          CGPoint(x: x + s * w * 0.04, y: center.y + h * 0.05),
          CGPoint(x: x - s * w * 0.05, y: y(0.5)),
          CGPoint(x: x + s * w * 0.015, y: hem),
          CGPoint(x: x + s * w * 0.11, y: y(0.61)),
          CGPoint(x: x - s * w * 0.03, y: y(0.68)),
          CGPoint(x: x, y: center.y)
        )
      }
      if part == .silhouette {
        let right = side(1, inset: 0)
        let left = side(-1, inset: 0)
        path.move(to: left.6)
        path.addArc(center: center, radius: radius, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        path.addCurve(to: right.0, control1: right.1, control2: right.2)
        path.addCurve(to: right.3, control1: right.4, control2: right.5)
        // Scalloped hem from right to left.
        let scallops = 4
        for index in 0..<scallops {
          let t0 = CGFloat(index) / CGFloat(scallops)
          let t1 = CGFloat(index + 1) / CGFloat(scallops)
          let x0 = right.3.x + (left.3.x - right.3.x) * t0
          let x1 = right.3.x + (left.3.x - right.3.x) * t1
          path.addQuadCurve(to: CGPoint(x: x1, y: hem), control: CGPoint(x: (x0 + x1) / 2, y: hem + h * 0.03))
        }
        path.addCurve(to: left.0, control1: left.5, control2: left.4)
        path.addCurve(to: left.6, control1: left.2, control2: left.1)
        path.closeSubpath()
      } else {
        for (s, inset) in [(-1.0, 0.3), (-1.0, 0.62), (1.0, 0.3), (1.0, 0.62)] as [(CGFloat, CGFloat)] {
          let line = side(s, inset: r * inset)
          let topAngle = s < 0 ? 205.0 : -25.0
          let start = CGPoint(
            x: center.x + cos(topAngle * .pi / 180) * radius * (1 - inset * 0.55),
            y: center.y + sin(topAngle * .pi / 180) * radius * (1 - inset * 0.55)
          )
          path.move(to: start)
          path.addCurve(to: line.0, control1: line.1, control2: line.2)
          path.addCurve(to: CGPoint(x: line.3.x, y: hem - h * 0.02), control1: line.4, control2: line.5)
        }
        // A parting swept to one side, where the waves begin.
        path.move(to: CGPoint(x: center.x + radius * 0.12, y: center.y - radius * 0.98))
        path.addQuadCurve(to: CGPoint(x: center.x - radius * 0.62, y: center.y - radius * 0.1), control: CGPoint(x: center.x - radius * 0.2, y: center.y - radius * 0.62))
      }

    case .coily:
      // Long, voluminous curls: a bumpy mane falling past the shoulders, filled with coils.
      let radius = r * 1.38
      let hem = y(0.75)
      let flare = w * 0.1
      /// Half the mane's width at a given height.
      func halfWidth(at height: CGFloat) -> CGFloat {
        if height <= center.y {
          let dy = center.y - height
          return sqrt(max(0, radius * radius - dy * dy))
        }
        let t = min(1, (height - center.y) / (hem - center.y))
        return radius + flare * t * (2 - t)
      }
      if part == .silhouette {
        // Trace the mane's envelope, then join the points with outward bumps.
        var points: [CGPoint] = []
        for index in 0...10 {
          let angle = Double.pi * (1 + Double(index) / 10)
          points.append(CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius))
        }
        for index in 1...5 {
          let height = center.y + (hem - center.y) * CGFloat(index) / 5
          points.append(CGPoint(x: center.x + halfWidth(at: height), y: height))
        }
        for index in 1...4 {
          let x = center.x + halfWidth(at: hem) * (1 - 2 * CGFloat(index) / 5)
          points.append(CGPoint(x: x, y: hem + (index.isMultiple(of: 2) ? h * 0.008 : 0)))
        }
        for index in 0...4 {
          let height = hem - (hem - center.y) * CGFloat(index) / 5
          points.append(CGPoint(x: center.x - halfWidth(at: height), y: height))
        }
        let centroid = CGPoint(x: center.x, y: (center.y + hem) / 2 - h * 0.04)
        path.move(to: points[0])
        for index in 1...points.count {
          let point = points[index % points.count]
          let previous = points[index - 1]
          let mid = CGPoint(x: (previous.x + point.x) / 2, y: (previous.y + point.y) / 2)
          var normal = CGPoint(x: -(point.y - previous.y), y: point.x - previous.x)
          let length = max(sqrt(normal.x * normal.x + normal.y * normal.y), 0.001)
          normal = CGPoint(x: normal.x / length, y: normal.y / length)
          if normal.x * (mid.x - centroid.x) + normal.y * (mid.y - centroid.y) < 0 {
            normal = CGPoint(x: -normal.x, y: -normal.y)
          }
          let bump = w * (index.isMultiple(of: 3) ? 0.026 : 0.018)
          path.addQuadCurve(to: point, control: CGPoint(x: mid.x + normal.x * bump, y: mid.y + normal.y * bump))
        }
        path.closeSubpath()
      } else {
        // Springy locks: each one a chain of loose loops falling from the crown to the ends.
        // Kept small and open, so the curls read as texture rather than pattern.
        let loop = w * 0.03
        let pitch = w * 0.019
        for fraction in [-0.66, -0.22, 0.22, 0.66] as [CGFloat] {
          let top = center.y - sqrt(max(0, 1 - fraction * fraction)) * radius * 0.72
          let bottom = hem - h * (0.03 + abs(fraction) * 0.02)
          let turns = (bottom - top) / (pitch * 2 * .pi)
          let steps = Int(turns * 18)
          let phase = Double(fraction) * 3
          for step in 0...steps {
            let theta = CGFloat(step) / 18 * 2 * .pi
            let y0 = top + pitch * theta
            let column = center.x + fraction * (halfWidth(at: y0) - loop * 1.6)
            let side: CGFloat = fraction < 0 ? -1 : 1
            let point = CGPoint(
              x: column + side * loop * cos(theta + phase),
              y: y0 - loop * 0.8 * sin(theta + phase)
            )
            step == 0 ? path.move(to: point) : path.addLine(to: point)
          }
        }
      }
    }
    return path
  }
}

// MARK: - Bowls

/// A bowl resting on the vignette's ground line, in one of three moods.
/// The fill part is the bowl's body (and heaped food) for masking lines behind it.
struct LineBowlShape: Shape {
  var style: VignetteFocal.BowlStyle
  var part: Part

  enum Part {
    case fill
    case stroke
  }

  func path(in rect: CGRect) -> Path {
    let w = rect.width
    let h = rect.height
    func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
      CGPoint(x: rect.minX + x * w, y: rect.minY + y * h)
    }
    let ground = VignetteLayout.ground
    let half: CGFloat = style == .heaped ? 0.33 : style == .sparse ? 0.24 : 0.29
    let rimY = ground - 0.13
    let footY = ground - 0.016

    var bowl = Path()
    let rim = CGRect(x: rect.minX + (0.5 - half) * w, y: rect.minY + (rimY - 0.025) * h, width: half * 2 * w, height: 0.05 * h)
    if part == .stroke { bowl.addEllipse(in: rim) }
    bowl.move(to: p(0.5 - half, rimY))
    bowl.addCurve(to: p(0.42, footY), control1: p(0.5 - half, rimY + 0.07), control2: p(0.3, footY))
    bowl.addLine(to: p(0.58, footY))
    bowl.addCurve(to: p(0.5 + half, rimY), control1: p(0.7, footY), control2: p(0.5 + half, rimY + 0.07))
    if part == .fill {
      bowl.addQuadCurve(to: p(0.5 - half, rimY), control: p(0.5, rimY - 0.03))
      bowl.closeSubpath()
    } else {
      // A small foot ring.
      bowl.move(to: p(0.43, footY))
      bowl.addLine(to: p(0.44, ground))
      bowl.addLine(to: p(0.56, ground))
      bowl.addLine(to: p(0.57, footY))
    }

    var path = Path()
    switch style {
    case .sparse:
      // A small, light bowl, nearly empty, its last few grains lifting away on the air.
      path.addPath(bowl)
      if part == .stroke {
        // The far inner wall, showing how little is left.
        path.move(to: p(0.5 - half + 0.02, rimY + 0.004))
        path.addQuadCurve(to: p(0.5 + half - 0.02, rimY + 0.004), control: p(0.5, rimY + 0.022))
        for (x, y) in [(0.46, rimY + 0.05), (0.52, rimY + 0.056)] {
          path.move(to: p(x, y))
          path.addLine(to: p(x + 0.026, y + 0.002))
        }
        // Grains drifting up and away, spreading out as they go.
        for (index, (x, y)) in [(0.56, rimY - 0.03), (0.62, rimY - 0.08), (0.66, rimY - 0.14), (0.74, rimY - 0.19), (0.8, rimY - 0.27), (0.7, rimY - 0.31)].enumerated() {
          let tilt = 0.012 * Double(index % 3) - 0.01
          path.move(to: p(x, y))
          path.addLine(to: p(x + 0.026, y + tilt))
        }
      }

    case .steaming:
      // A full bowl sending up strong, quick curls of steam.
      path.addPath(bowl)
      if part == .stroke {
        path.move(to: p(0.26, rimY + 0.006))
        path.addQuadCurve(to: p(0.74, rimY + 0.006), control: p(0.5, rimY + 0.03))
        for (index, x) in [0.37, 0.5, 0.63].enumerated() {
          let top = index == 1 ? 0.36 : 0.42
          path.move(to: p(x, rimY - 0.04))
          path.addCurve(to: p(x, (rimY - 0.04 + top) / 2), control1: p(x - 0.07, rimY - 0.08), control2: p(x - 0.07, (rimY + top) / 2 + 0.02))
          path.addCurve(to: p(x, top), control1: p(x + 0.07, (rimY + top) / 2 - 0.04), control2: p(x + 0.06, top + 0.04))
        }
      }

    case .heaped:
      // A wide, generous bowl with a soft mound of rice and one slow curl of steam.
      var mound = Path()
      mound.move(to: p(0.5 - half + 0.04, rimY))
      mound.addCurve(to: p(0.5 + half - 0.04, rimY), control1: p(0.28, rimY - 0.12), control2: p(0.72, rimY - 0.12))
      if part == .fill {
        mound.closeSubpath()
        path.addPath(mound)
        path.addPath(bowl)
      } else {
        path.addPath(bowl)
        path.addPath(mound)
        for (x, y) in [(0.38, 0.63), (0.5, 0.605), (0.6, 0.625), (0.44, 0.66), (0.56, 0.655)] {
          path.move(to: p(x, y))
          path.addLine(to: p(x + 0.025, y + 0.006))
        }
        path.move(to: p(0.5, 0.56))
        path.addCurve(to: p(0.53, 0.36), control1: p(0.42, 0.5), control2: p(0.6, 0.44))
      }
    }
    return path
  }
}

// MARK: - Sprig

/// A leafy branch rising from the lower-left corner, with almond leaves joined to the stem.
struct SprigShape: Shape {
  func path(in rect: CGRect) -> Path {
    let w = rect.width
    let h = rect.height
    func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
      CGPoint(x: rect.minX + x * w, y: rect.minY + y * h)
    }
    let start = p(0.1, 1.0)
    let control = p(0.08, 0.76)
    let end = p(0.34, 0.6)
    func stem(_ t: CGFloat) -> (point: CGPoint, angle: CGFloat) {
      let u = 1 - t
      let point = CGPoint(
        x: u * u * start.x + 2 * u * t * control.x + t * t * end.x,
        y: u * u * start.y + 2 * u * t * control.y + t * t * end.y
      )
      let dx = 2 * u * (control.x - start.x) + 2 * t * (end.x - control.x)
      let dy = 2 * u * (control.y - start.y) + 2 * t * (end.y - control.y)
      return (point, atan2(dy, dx))
    }

    var path = Path()
    path.move(to: start)
    path.addQuadCurve(to: end, control: control)

    func leaf(at base: CGPoint, angle: CGFloat, length: CGFloat) {
      let tip = CGPoint(x: base.x + cos(angle) * length, y: base.y + sin(angle) * length)
      let mid = CGPoint(x: (base.x + tip.x) / 2, y: (base.y + tip.y) / 2)
      let normal = CGPoint(x: -sin(angle) * length * 0.32, y: cos(angle) * length * 0.32)
      path.move(to: base)
      path.addQuadCurve(to: tip, control: CGPoint(x: mid.x + normal.x, y: mid.y + normal.y))
      path.addQuadCurve(to: base, control: CGPoint(x: mid.x - normal.x, y: mid.y - normal.y))
      // A centre vein that stops short of the tip.
      path.move(to: base)
      path.addLine(to: CGPoint(x: base.x + cos(angle) * length * 0.78, y: base.y + sin(angle) * length * 0.78))
    }

    for (t, side) in [(0.3, -1.0), (0.46, 1.0), (0.62, -1.0), (0.78, 1.0)] as [(CGFloat, CGFloat)] {
      let node = stem(t)
      leaf(at: node.point, angle: node.angle + side * 0.85, length: w * (0.15 - t * 0.04))
    }
    let tip = stem(1)
    leaf(at: tip.point, angle: tip.angle, length: w * 0.11)
    return path
  }
}
