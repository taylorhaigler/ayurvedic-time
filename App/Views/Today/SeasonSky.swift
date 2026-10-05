import SwiftUI

/// The sky behind the Today page: the colour of the hour, a wide faint arc of the sun's path,
/// and a few drifting signs of the season — falling leaves, snow, petals or summer motes.
struct SeasonSky: View {
  var phase: DayPhase
  var season: Season
  /// Areas holding text or cards, in global coordinates; the season's particles fade away around them.
  var obstacles: [CGRect] = []

  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    GeometryReader { proxy in
      let size = proxy.size
      ZStack(alignment: .topLeading) {
        // A long, gentle fall from the hour's colour into cream, warmed or cooled by the season.
        let top = phase.sky[0].mix(with: season.tint, by: 0.18)
        let bottom = phase.sky[1].mix(with: season.tint, by: 0.06)
        LinearGradient(
          stops: [
            .init(color: top, location: 0),
            .init(color: top.mix(with: bottom, by: 0.45), location: 0.35),
            .init(color: bottom, location: 0.8),
          ],
          startPoint: .top,
          endPoint: .bottom
        )


        // The season drifts down the whole screen, but never over the words.
        let origin = proxy.frame(in: .global).origin
        let local = obstacles.map { $0.offsetBy(dx: -origin.x, dy: -origin.y) }
        TimelineView(.animation(paused: reduceMotion)) { context in
          let time = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
          Canvas { canvas, canvasSize in
            drawSeason(in: &canvas, size: canvasSize, time: time, avoiding: local)
          }
        }
      }
    }
    .allowsHitTesting(false)
    .accessibilityHidden(true)
  }

  /// 0 inside or right beside a text area, rising to 1 a little way off, so particles melt away softly.
  private func clearance(_ point: CGPoint, from rects: [CGRect]) -> Double {
    var nearest = Double.greatestFiniteMagnitude
    for rect in rects {
      let dx = max(rect.minX - point.x, 0, point.x - rect.maxX)
      let dy = max(rect.minY - point.y, 0, point.y - rect.maxY)
      nearest = min(nearest, (dx * dx + dy * dy).squareRoot())
    }
    return min(max((nearest - 6) / 22, 0), 1)
  }

  private func drawSeason(in canvas: inout GraphicsContext, size: CGSize, time: Double, avoiding rects: [CGRect]) {
    let count = season == .summer ? 26 : 22
    for index in 0..<count {
      let seed = Double(index) * 12.9898
      let column = (sin(seed) * 43758.5453).truncatingRemainder(dividingBy: 1).magnitude
      let speed = 0.012 + 0.01 * (cos(seed) * 0.5 + 0.5)
      let offset = Double(index) / Double(count)
      var progress = (time * speed + offset).truncatingRemainder(dividingBy: 1)
      if season == .summer { progress = 1 - progress }
      let sway = sin(time * 0.6 + seed) * 18
      let x = column * size.width + sway
      let y = progress * size.height
      let fade = sin(progress * .pi) * clearance(CGPoint(x: x, y: y), from: rects)
      guard fade > 0.01 else { continue }

      switch season {
      case .autumn:
        let leaf = LineMotifShape(motif: .leaf).path(in: CGRect(x: -7, y: -7, width: 14, height: 14))
        var context = canvas
        context.translateBy(x: x, y: y)
        context.rotate(by: .radians(time * 0.8 + seed))
        context.stroke(leaf, with: .color(Color(red: 0.70, green: 0.45, blue: 0.32).opacity(0.45 * fade)), lineWidth: 0.8)
      case .winter:
        let r = 1.2 + column * 1.6
        canvas.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(Color(red: 0.62, green: 0.66, blue: 0.78).opacity(0.5 * fade)))
      case .spring:
        var context = canvas
        context.translateBy(x: x, y: y)
        context.rotate(by: .radians(time * 0.6 + seed))
        context.fill(Path(ellipseIn: CGRect(x: -4, y: -2.2, width: 8, height: 4.4)), with: .color(Color(red: 0.93, green: 0.70, blue: 0.72).opacity(0.55 * fade)))
      case .summer:
        let flicker = 0.6 + 0.4 * sin(time * 2 + seed)
        let r = 1.4 + column * 1.4
        canvas.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(Color(red: 0.93, green: 0.72, blue: 0.36).opacity(0.5 * fade * flicker)))
      }
    }
  }
}

/// The sun, or at night the moon, softly glowing in the corner of the sky.
struct SkyOrb: View {
  var phase: DayPhase
  var diameter: CGFloat = 190

  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    TimelineView(.animation(paused: reduceMotion)) { context in
      let breath = reduceMotion ? 0 : sin(context.date.timeIntervalSinceReferenceDate * 0.5)
      ZStack {
        Circle()
          .fill(phase.orb[0].opacity(0.25))
          .frame(width: diameter * 1.25, height: diameter * 1.25)
          .blur(radius: 24)
        // A faint halo ring, so the sun or moon feels luminous rather than flat.
        Circle()
          .stroke(phase.orb[0].opacity(0.22), lineWidth: 1)
          .frame(width: diameter * 1.16, height: diameter * 1.16)
        Circle()
          .fill(LinearGradient(
            stops: [
              .init(color: phase.orb[0], location: 0.2),
              .init(color: phase.orb[1], location: 0.6),
              .init(color: phase.orb[1].opacity(phase == .sunrise || phase == .sunset || phase == .dawn ? 0.2 : 1), location: 1),
            ],
            startPoint: .top,
            endPoint: .bottom
          ))
          .frame(width: diameter, height: diameter)
          .blur(radius: 1.5)
        // A soft inner glow toward the upper side.
        Circle()
          .fill(RadialGradient(colors: [Color.white.opacity(0.35), .clear], center: UnitPoint(x: 0.42, y: 0.32), startRadius: 0, endRadius: diameter * 0.45))
          .frame(width: diameter, height: diameter)
        if phase.isMoon {
          // A few soft shadows on the moon's face.
          Circle().fill(phase.orb[0].opacity(0.5)).frame(width: diameter * 0.16).offset(x: -diameter * 0.18, y: -diameter * 0.1).blur(radius: 3)
          Circle().fill(phase.orb[0].opacity(0.4)).frame(width: diameter * 0.1).offset(x: diameter * 0.16, y: diameter * 0.14).blur(radius: 3)
        }
      }
      .scaleEffect(1 + 0.012 * breath)
    }
    .accessibilityHidden(true)
  }
}
