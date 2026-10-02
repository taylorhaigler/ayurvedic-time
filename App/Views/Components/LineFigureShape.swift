import SwiftUI

/// A standing figure drawn as a single flowing outline with a round head, in the spirit of
/// hand-drawn line illustration. Fills the rect's height; its width follows the build.
struct LineFigureShape: Shape {
  var build: VignetteFocal.Build

  /// Half the shoulder width, as a fraction of the figure's height. The builds differ gently.
  private var shoulder: CGFloat {
    switch build {
    case .slender: 0.163
    case .balanced: 0.19
    case .sturdy: 0.198
    }
  }

  /// Waist and hip widths relative to the shoulders: an athletic V for Pitta,
  /// a straight line for Vata, and a fuller, grounded middle for Kapha.
  private var proportions: (waist: CGFloat, hip: CGFloat) {
    switch build {
    case .slender: (0.7, 0.8)
    case .balanced: (0.6, 0.76)
    case .sturdy: (0.82, 0.94)
    }
  }

  func path(in rect: CGRect) -> Path {
    let h = rect.height
    // x is measured from the center line in units of height; y from the top.
    func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
      CGPoint(x: rect.midX + x * h, y: rect.minY + y * h)
    }
    let b = shoulder
    let neck: CGFloat = 0.032 + b * 0.05
    let waist = b * proportions.waist
    let hip = b * proportions.hip
    let ankle = 0.05 + b * 0.3
    let instep: CGFloat = 0.03
    // Fuller shoulders and upper arms on the athletic build.
    let arm: CGFloat = build == .balanced ? 0.058 : 0.04

    var path = Path()

    // Head
    path.addEllipse(in: CGRect(x: rect.midX - 0.068 * h, y: rect.minY, width: 0.136 * h, height: 0.15 * h))

    // Body outline: down the right side, between the legs, and up the left side.
    // An athletic build shows a little definition across the chest.
    if build == .balanced {
      path.move(to: p(-0.07, 0.3))
      path.addQuadCurve(to: p(-0.005, 0.31), control: p(-0.04, 0.33))
      path.move(to: p(0.07, 0.3))
      path.addQuadCurve(to: p(0.005, 0.31), control: p(0.04, 0.33))
    }

    path.move(to: p(neck, 0.16))
    path.addLine(to: p(neck, 0.19))
    path.addQuadCurve(to: p(b, 0.235), control: p(neck + 0.02, 0.22))
    // Outer arm down to the hand.
    path.addCurve(to: p(b + 0.03, 0.56), control1: p(b + arm, 0.27), control2: p(b + 0.035, 0.42))
    path.addQuadCurve(to: p(b - 0.025, 0.56), control: p(b + 0.005, 0.6))
    // Inner arm up to the armpit.
    path.addCurve(to: p(b - 0.04, 0.3), control1: p(b - 0.025, 0.46), control2: p(b - 0.04, 0.36))
    // Side of the torso to the waist and hip.
    path.addQuadCurve(to: p(waist, 0.47), control: p(waist + 0.005, 0.38))
    path.addQuadCurve(to: p(hip, 0.58), control: p(hip + 0.01, 0.52))
    // Outer leg down to the foot.
    path.addCurve(to: p(ankle, 0.97), control1: p(hip + 0.005, 0.74), control2: p(ankle + 0.015, 0.88))
    path.addLine(to: p(instep, 0.98))
    // Inner leg up to the crotch.
    path.addCurve(to: p(0, 0.62), control1: p(instep - 0.004, 0.84), control2: p(0.012, 0.66))
    // Mirror the left side back up to the neck.
    path.addCurve(to: p(-instep, 0.98), control1: p(-0.012, 0.66), control2: p(-(instep - 0.004), 0.84))
    path.addLine(to: p(-ankle, 0.97))
    path.addCurve(to: p(-hip, 0.58), control1: p(-(ankle + 0.015), 0.88), control2: p(-(hip + 0.005), 0.74))
    path.addQuadCurve(to: p(-waist, 0.47), control: p(-(hip + 0.01), 0.52))
    path.addQuadCurve(to: p(-(b - 0.04), 0.3), control: p(-(waist + 0.005), 0.38))
    path.addCurve(to: p(-(b - 0.025), 0.56), control1: p(-(b - 0.04), 0.36), control2: p(-(b - 0.025), 0.46))
    path.addQuadCurve(to: p(-(b + 0.03), 0.56), control: p(-(b + 0.005), 0.6))
    path.addCurve(to: p(-b, 0.235), control1: p(-(b + 0.035), 0.42), control2: p(-(b + arm), 0.27))
    path.addQuadCurve(to: p(-neck, 0.19), control: p(-(neck + 0.02), 0.22))
    path.addLine(to: p(-neck, 0.16))
    return path
  }
}
