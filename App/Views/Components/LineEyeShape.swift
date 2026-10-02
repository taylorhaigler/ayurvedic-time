import SwiftUI

/// An almond-shaped eye drawn in fine lines, with an iris ring and pupil.
struct LineEyeShape: Shape {
  var style: VignetteFocal.EyeStyle

  func path(in rect: CGRect) -> Path {
    let center = CGPoint(x: rect.midX, y: rect.midY)
    let halfWidth = rect.width / 2
    let lid = rect.height / 2
    var path = Path()

    // Upper and lower lids.
    path.move(to: CGPoint(x: center.x - halfWidth, y: center.y))
    path.addQuadCurve(to: CGPoint(x: center.x + halfWidth, y: center.y), control: CGPoint(x: center.x, y: center.y - lid * 2))
    path.addQuadCurve(to: CGPoint(x: center.x - halfWidth, y: center.y), control: CGPoint(x: center.x, y: center.y + lid * 2))

    // Iris and pupil.
    let iris = lid * (style == .soft ? 0.92 : 0.86)
    path.addEllipse(in: CGRect(x: center.x - iris, y: center.y - iris, width: iris * 2, height: iris * 2))
    let pupil = iris * (style == .intense ? 0.5 : 0.36)
    path.addEllipse(in: CGRect(x: center.x - pupil, y: center.y - pupil, width: pupil * 2, height: pupil * 2))

    switch style {
    case .intense:
      // A second ring for a focused, piercing gaze.
      let ring = iris * 0.72
      path.addEllipse(in: CGRect(x: center.x - ring, y: center.y - ring, width: ring * 2, height: ring * 2))
    case .soft:
      // Soft lashes along the upper lid.
      for lash in 0..<7 {
        let t = 0.18 + 0.64 * CGFloat(lash) / 6
        let x = center.x - halfWidth + t * halfWidth * 2
        // A point on the quadratic upper lid at parameter t.
        let y = center.y + (1 - t) * t * 2 * (-lid * 2)
        let lean = (t - 0.5) * 0.9
        // Each lash curls gently outward from the lid.
        path.move(to: CGPoint(x: x, y: y))
        path.addQuadCurve(
          to: CGPoint(x: x + lean * lid * 1.3, y: y - lid * 0.72),
          control: CGPoint(x: x + lean * lid * 0.1, y: y - lid * 0.6)
        )
      }
      // A gentle crease above the lid.
      path.move(to: CGPoint(x: center.x - halfWidth * 0.7, y: center.y - lid * 1.35))
      path.addQuadCurve(to: CGPoint(x: center.x + halfWidth * 0.7, y: center.y - lid * 1.35), control: CGPoint(x: center.x, y: center.y - lid * 2.3))
    case .lively:
      break
    }
    return path
  }
}
