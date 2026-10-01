import SwiftUI

/// Answer-specific motion: a passing breeze for Vata, rising embers for Pitta, spreading ripples for Kapha.
struct ElementalMotion: View {
  var dosha: Dosha
  var isActive: Bool
  var speed = 1.0
  var ink: Color

  var body: some View {
    TimelineView(.animation(paused: !isActive)) { context in
      let time = context.date.timeIntervalSinceReferenceDate * speed
      Canvas { canvas, size in
        guard isActive else { return }
        switch dosha {
        case .vata: drawBreeze(in: &canvas, size: size, time: time)
        case .pitta: drawEmbers(in: &canvas, size: size, time: time)
        case .kapha: drawRipples(in: &canvas, size: size, time: time)
        }
      }
    }
    .allowsHitTesting(false)
    .transition(.opacity)
  }

  private func drawBreeze(in canvas: inout GraphicsContext, size: CGSize, time: TimeInterval) {
    for gust in 0..<3 {
      let period = 2.6
      let progress = ((time + Double(gust) * 0.9).truncatingRemainder(dividingBy: period)) / period
      let y = size.height * (0.3 + 0.18 * Double(gust))
      let x = -size.width * 0.5 + progress * size.width * 1.6
      var gustPath = Path()
      gustPath.move(to: CGPoint(x: x, y: y))
      gustPath.addCurve(
        to: CGPoint(x: x + size.width * 0.45, y: y - 2),
        control1: CGPoint(x: x + size.width * 0.15, y: y - 6),
        control2: CGPoint(x: x + size.width * 0.3, y: y + 5)
      )
      let fade = sin(progress * .pi)
      canvas.stroke(gustPath, with: .color(ink.opacity(0.8 * fade)), style: StrokeStyle(lineWidth: 0.9, lineCap: .round))
    }
  }

  private func drawEmbers(in canvas: inout GraphicsContext, size: CGSize, time: TimeInterval) {
    for ember in 0..<9 {
      let period = 2.2 + Double(ember % 3) * 0.5
      let progress = ((time + Double(ember) * 0.37).truncatingRemainder(dividingBy: period)) / period
      let baseX = size.width * (0.2 + 0.6 * Double((ember * 37) % 9) / 8)
      let x = baseX + sin(progress * 6 + Double(ember)) * 4
      let y = size.height * (0.95 - progress * 0.75)
      let radius = 1.2 + Double(ember % 2) * 0.8
      let fade = sin(progress * .pi)
      canvas.fill(
        Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
        with: .color(ink.opacity(0.9 * fade))
      )
    }
  }

  private func drawRipples(in canvas: inout GraphicsContext, size: CGSize, time: TimeInterval) {
    for ring in 0..<3 {
      let period = 3.0
      let progress = ((time + Double(ring)).truncatingRemainder(dividingBy: period)) / period
      let width = size.width * (0.1 + progress * 0.95)
      let height = width * 0.18
      let rect = CGRect(x: size.width / 2 - width / 2, y: size.height * 0.86 - height / 2, width: width, height: height)
      canvas.stroke(Path(ellipseIn: rect), with: .color(ink.opacity(0.8 * (1 - progress))), lineWidth: 0.9)
    }
  }
}
