import SwiftUI

/// A simple five-petal blossom, drawn as rounded petals around a center.
struct BlossomShape: Shape {
  var petals = 5

  func path(in rect: CGRect) -> Path {
    let center = CGPoint(x: rect.midX, y: rect.midY)
    let radius = min(rect.width, rect.height) / 2
    let petalLength = radius
    let petalWidth = radius * 0.72
    var path = Path()
    for petal in 0..<petals {
      let angle = Double(petal) / Double(petals) * 2 * .pi
      let petalRect = CGRect(x: -petalWidth / 2, y: -petalLength, width: petalWidth, height: petalLength)
      let transform = CGAffineTransform(translationX: center.x, y: center.y).rotated(by: angle)
      path.addEllipse(in: petalRect, transform: transform)
    }
    return path
  }
}
