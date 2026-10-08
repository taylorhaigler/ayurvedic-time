import SwiftUI

/// Concentric line-art arches, echoing the rainbow motif of Āyurvedic illustration.
struct NestedArches: Shape {
  var count = 7
  var spacing: CGFloat = 7

  func path(in rect: CGRect) -> Path {
    var path = Path()
    let outer = rect.width / 2
    for ring in 0..<count {
      let radius = outer - CGFloat(ring) * spacing
      guard radius > 0 else { break }
      let center = CGPoint(x: rect.midX, y: rect.minY + outer)
      path.move(to: CGPoint(x: center.x - radius, y: rect.maxY))
      path.addLine(to: CGPoint(x: center.x - radius, y: center.y))
      path.addArc(center: center, radius: radius, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
      path.addLine(to: CGPoint(x: center.x + radius, y: rect.maxY))
    }
    return path
  }
}
