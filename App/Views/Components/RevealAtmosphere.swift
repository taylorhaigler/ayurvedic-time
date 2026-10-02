import SwiftUI

/// A full-screen pass of the result's elements as it is revealed: a gust of wind streaks,
/// a rising wall of fire, or a wave washing across. Blended constitutions weave their elements
/// together, leading dosha first: wind fans the flame, fire meets water and lifts as steam,
/// wind drives the tide, and in a tridoshic result all three meet in the middle.
/// It plays once over the content, slowly, and never takes touches.
struct RevealAtmosphere: View {
  /// The leading doshas, strongest first.
  var doshas: [Dosha]

  @State private var start = Date.now
  @State private var isFinished = false
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  /// One element's pass within the whole reveal, timed as fractions of its duration.
  private struct Layer {
    var dosha: Dosha
    var start: Double
    var end: Double
    /// How far flames lean into a gust, from 0 (upright) to 1.
    var lean = 0.0
    /// Whether the wave washes in from the trailing edge instead of the leading one.
    var mirrored = false
    /// Whether steam lifts from the water where it has met the fire.
    var steam = false
    /// How strongly the wind ruffles the wave's crest.
    var ripple = 1.0
  }

  private var layers: [Layer] {
    let set = Set(doshas)
    switch doshas.count {
    case 0:
      return []
    case 1:
      return [Layer(dosha: doshas[0], start: 0, end: 1)]
    case 2:
      var lead = Layer(dosha: doshas[0], start: 0, end: 0.72)
      var second = Layer(dosha: doshas[1], start: 0.28, end: 1)
      for index in [0, 1] {
        var layer = index == 0 ? lead : second
        if set == [.vata, .pitta], layer.dosha == .pitta { layer.lean = 1 }
        if set == [.pitta, .kapha], layer.dosha == .kapha { layer.steam = true }
        if set == [.vata, .kapha], layer.dosha == .kapha { layer.ripple = 1.9 }
        if index == 0 { lead = layer } else { second = layer }
      }
      return [lead, second]
    default:
      return [
        // One element after another, barely overlapping, so the blend unfolds calmly.
        Layer(dosha: .vata, start: 0, end: 0.5),
        Layer(dosha: .pitta, start: 0.25, end: 0.75),
        Layer(dosha: .kapha, start: 0.5, end: 1, mirrored: true),
      ]
    }
  }

  /// Seconds for the whole reveal: unhurried, so the result arrives gently.
  private var duration: Double {
    switch doshas.count {
    case 1:
      switch doshas[0] {
      case .vata: 3.6
      case .pitta: 3.2
      case .kapha: 4.0
      }
    case 2: 4.4
    default: 4.6
    }
  }

  var body: some View {
    if !reduceMotion && !isFinished && !doshas.isEmpty {
      TimelineView(.animation) { context in
        let elapsed = context.date.timeIntervalSince(start)
        let overall = elapsed / duration
        if overall < 1 {
          Canvas { canvas, size in
            // Blended results share one soft wash rather than separate passes.
            if doshas.count > 1 {
              canvas.opacity = 0.5
              drawBlend(in: &canvas, size: size, progress: overall, time: elapsed)
              return
            }
            // A light touch: the element passes like a breath over the page.
            canvas.opacity = 0.3
            for layer in layers {
              let progress = (overall - layer.start) / (layer.end - layer.start)
              guard progress > 0, progress < 1 else { continue }
              switch layer.dosha {
              case .vata:
                drawGust(in: &canvas, size: size, progress: progress, ink: layer.dosha.deepColor)
              case .pitta:
                drawFire(in: &canvas, size: size, progress: progress, time: elapsed, lean: layer.lean)
              case .kapha:
                var water = canvas
                if layer.mirrored {
                  water.translateBy(x: size.width, y: 0)
                  water.scaleBy(x: -1, y: 1)
                }
                drawWave(in: &water, size: size, progress: progress, time: elapsed, steam: layer.steam, ripple: layer.ripple)
              }
            }
          }
        }
      }
      .allowsHitTesting(false)
      .accessibilityHidden(true)
      .ignoresSafeArea()
      .onAppear { start = .now }
      .task {
        try? await Task.sleep(for: .seconds(duration))
        isFinished = true
      }
    }
  }

  // MARK: Blends — one shared wash

  /// A single soft wash rising through the page, tinted across with each leading dosha's colour,
  /// carrying a few small signs of each element along its edge: curls of air, sparks, droplets.
  private func drawBlend(in canvas: inout GraphicsContext, size: CGSize, progress: Double, time: Double) {
    let w = size.width
    let h = size.height
    let eased = 1 - pow(1 - progress, 2)
    let front = h * (1.05 - 1.25 * eased)
    let fade = progress < 0.7 ? 1 : (1 - progress) / 0.3
    let band = CGRect(x: 0, y: front, width: w, height: 170)
    let colors = doshas

    canvas.drawLayer { layer in
      layer.fill(Path(band), with: .linearGradient(
        Gradient(colors: colors.map { $0.color.opacity(0.45 * fade) }),
        startPoint: CGPoint(x: 0, y: 0),
        endPoint: CGPoint(x: w, y: 0)
      ))
      layer.blendMode = .destinationIn
      layer.fill(Path(band), with: .linearGradient(
        Gradient(colors: [.black, .clear]),
        startPoint: CGPoint(x: 0, y: front),
        endPoint: CGPoint(x: 0, y: front + 170)
      ))
    }

    for index in 0..<18 {
      let dosha = doshas[index % doshas.count]
      let x = (Double(index) + 0.5) / 18 * w + sin(time * 1.2 + Double(index)) * 6
      let rise = (time * 0.55 + Double(index) * 0.37).truncatingRemainder(dividingBy: 1)
      let y = front - 8 - rise * 56
      let ink = dosha.deepColor.opacity(0.5 * (1 - rise) * fade)
      switch dosha {
      case .vata:
        var curl = Path()
        curl.addArc(center: CGPoint(x: x, y: y), radius: 5, startAngle: .degrees(200), endAngle: .degrees(470), clockwise: false)
        canvas.stroke(curl, with: .color(ink), style: StrokeStyle(lineWidth: 1, lineCap: .round))
      case .pitta:
        canvas.fill(Path(ellipseIn: CGRect(x: x - 1.6, y: y - 1.6, width: 3.2, height: 3.2)), with: .color(ink))
      case .kapha:
        var drop = Path()
        drop.move(to: CGPoint(x: x, y: y - 4))
        drop.addQuadCurve(to: CGPoint(x: x, y: y + 2.5), control: CGPoint(x: x + 4, y: y + 1))
        drop.addQuadCurve(to: CGPoint(x: x, y: y - 4), control: CGPoint(x: x - 4, y: y + 1))
        canvas.stroke(drop, with: .color(ink), style: StrokeStyle(lineWidth: 1))
      }
    }
  }

  // MARK: Vata — a gust of wind

  private func drawGust(in canvas: inout GraphicsContext, size: CGSize, progress: Double, ink: Color) {
    let w = size.width
    let h = size.height
    for streak in 0..<6 {
      let delay = Double(streak % 5) * 0.07 + Double(streak / 5) * 0.12
      let t = min(max((progress - delay) / 0.62, 0), 1)
      guard t > 0, t < 1 else { continue }
      let baseY = h * (0.12 + 0.14 * Double(streak))
      let head = -0.3 * w + t * 1.7 * w
      let length = w * (0.38 + 0.06 * Double(streak % 3))
      let wobble = 10 + 6 * Double(streak % 4)
      func y(at x: Double) -> Double { baseY + sin(x / w * 2 * .pi + Double(streak)) * wobble }

      var path = Path()
      let steps = 24
      for step in 0...steps {
        let x = head - length + length * Double(step) / Double(steps)
        let point = CGPoint(x: x, y: y(at: x))
        step == 0 ? path.move(to: point) : path.addLine(to: point)
      }
      // A loose curl at the head of every other streak.
      if streak.isMultiple(of: 2) {
        let radius = 9 + 3 * Double(streak % 3)
        path.addArc(center: CGPoint(x: head, y: y(at: head) - radius), radius: radius, startAngle: .degrees(90), endAngle: .degrees(-170), clockwise: true)
      }
      let fade = sin(t * .pi)
      canvas.stroke(path, with: .color(ink.opacity(0.55 * fade)), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
    }
    // Seeds and dust carried on the air.
    for seed in 0..<12 {
      let delay = Double(seed % 7) * 0.05
      let t = min(max((progress - delay) / 0.7, 0), 1)
      guard t > 0, t < 1 else { continue }
      let x = -0.1 * w + t * 1.25 * w + Double((seed * 37) % 60) - 30
      let y = h * (0.08 + 0.042 * Double(seed)) + sin(t * 6 + Double(seed)) * 14
      let r = seed.isMultiple(of: 3) ? 2.6 : 1.6
      canvas.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(ink.opacity(0.5 * sin(t * .pi))))
    }
  }

  // MARK: Pitta — a rising wall of fire

  private func drawFire(in canvas: inout GraphicsContext, size: CGSize, progress: Double, time: Double, lean: Double) {
    let dosha = Dosha.pitta
    let w = size.width
    let h = size.height
    let front = h * (1.08 - 1.3 * progress)
    let fade = progress < 0.8 ? 1 : (1 - progress) / 0.2

    // Heat glow trailing below the flame front.
    let glow = Path(CGRect(x: 0, y: front, width: w, height: 140))
    canvas.fill(glow, with: .linearGradient(
      Gradient(colors: [dosha.color.opacity(0.55 * fade), dosha.color.opacity(0)]),
      startPoint: CGPoint(x: 0, y: front),
      endPoint: CGPoint(x: 0, y: front + 140)
    ))

    // Tongues of flame dancing along the front.
    var flames = canvas
    flames.addFilter(.blur(radius: 3))
    let spacing = 30.0
    var x = -spacing / 2
    var index = 0
    while x < w + spacing {
      let height = 18 + 10 * sin(time * 7 + Double(index) * 1.7) + 6 * sin(time * 4.3 + Double(index))
      let half = spacing * 0.62
      var tongue = Path()
      tongue.move(to: CGPoint(x: x - half, y: front))
      // Leaning flames bend their tips downwind, as if fanned by the gust.
      let tipShift = 3 * sin(time * 7 + Double(index)) + lean * height * 0.55
      tongue.addCurve(to: CGPoint(x: x + tipShift, y: front - height), control1: CGPoint(x: x - half + lean * 4, y: front - height * 0.45), control2: CGPoint(x: x - 4 + tipShift * 0.6, y: front - height * 0.7))
      tongue.addCurve(to: CGPoint(x: x + half, y: front), control1: CGPoint(x: x + 4 + tipShift * 0.6, y: front - height * 0.7), control2: CGPoint(x: x + half + lean * 4, y: front - height * 0.45))
      tongue.closeSubpath()
      flames.fill(tongue, with: .linearGradient(
        Gradient(colors: [dosha.deepColor.opacity(0.0), dosha.color.opacity(0.75 * fade), Palette.cream.opacity(0.6 * fade)]),
        startPoint: CGPoint(x: x, y: front - height),
        endPoint: CGPoint(x: x, y: front)
      ))
      x += spacing
      index += 1
    }

    // Sparks rising ahead of the fire.
    for spark in 0..<14 {
      let life = (time * 0.9 + Double(spark) * 0.137).truncatingRemainder(dividingBy: 1)
      let sx = Double((spark * 53) % Int(max(w, 1))) + sin(time * 3 + Double(spark)) * 8 + lean * life * 70
      let sy = front - 20 - life * 150
      let r = spark.isMultiple(of: 4) ? 2.2 : 1.4
      canvas.fill(Path(ellipseIn: CGRect(x: sx - r, y: sy - r, width: r * 2, height: r * 2)), with: .color(dosha.deepColor.opacity((1 - life) * 0.8 * fade)))
    }
  }

  // MARK: Kapha — a wave washing across

  private func drawWave(in canvas: inout GraphicsContext, size: CGSize, progress: Double, time: Double, steam: Bool, ripple: Double) {
    let dosha = Dosha.kapha
    let w = size.width
    let h = size.height
    let eased = 1 - pow(1 - progress, 2)
    let crest = w * (-0.15 + 1.45 * eased)
    let fade = progress < 0.75 ? 1 : (1 - progress) / 0.25
    func edge(at y: Double) -> Double {
      crest + sin(y / h * 3 * .pi + time * 1.6) * 14 + sin(y / h * 7 * .pi - time * 2.4) * 5 * ripple
    }

    // The body of water trailing behind the crest.
    var water = Path()
    let tail = crest - w * 0.45
    water.move(to: CGPoint(x: tail, y: 0))
    let steps = 40
    for step in 0...steps {
      let y = h * Double(step) / Double(steps)
      water.addLine(to: CGPoint(x: edge(at: y), y: y))
    }
    water.addLine(to: CGPoint(x: tail, y: h))
    water.closeSubpath()
    canvas.fill(water, with: .linearGradient(
      Gradient(colors: [dosha.color.opacity(0), dosha.color.opacity(0.32 * fade), dosha.color.opacity(0.5 * fade)]),
      startPoint: CGPoint(x: tail, y: 0),
      endPoint: CGPoint(x: crest + 20, y: 0)
    ))

    // Foam along the crest, with a second line just behind it.
    for (offset, opacity, width) in [(0.0, 0.9, 2.2), (-16.0, 0.5, 1.2), (-34.0, 0.3, 1.0)] {
      var foam = Path()
      for step in 0...steps {
        let y = h * Double(step) / Double(steps)
        let point = CGPoint(x: edge(at: y) + offset, y: y)
        step == 0 ? foam.move(to: point) : foam.addLine(to: point)
      }
      canvas.stroke(foam, with: .color(Palette.cream.opacity(opacity * fade)), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    // Where water has met fire, soft wisps of steam lift behind the crest.
    if steam {
      for wisp in 0..<9 {
        let x = crest - 50 - Double(wisp) * 38
        let base = h * (0.18 + 0.085 * Double(wisp))
        let rise = (time * 0.5 + Double(wisp) * 0.23).truncatingRemainder(dividingBy: 1)
        let y = base - rise * 70
        var curl = Path()
        curl.move(to: CGPoint(x: x, y: y + 34))
        curl.addCurve(to: CGPoint(x: x + 4, y: y - 26), control1: CGPoint(x: x - 16, y: y + 14), control2: CGPoint(x: x + 18, y: y - 6))
        canvas.stroke(curl, with: .color(Palette.cream.opacity(0.75 * (1 - rise) * fade)), style: StrokeStyle(lineWidth: 2, lineCap: .round))
      }
    }

    // Spray thrown ahead of the wave.
    for drop in 0..<12 {
      let y = h * (0.05 + 0.08 * Double(drop))
      let lead = 8 + Double((drop * 29) % 26)
      let r = drop.isMultiple(of: 3) ? 2.4 : 1.5
      let x = edge(at: y) + lead
      canvas.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(dosha.deepColor.opacity(0.35 * fade)))
    }
  }
}

/// A rectangle revealed from the leading edge up to a wavy front, like water washing across.
struct WaveRevealShape: Shape {
  var progress: Double

  var animatableData: Double {
    get { progress }
    set { progress = newValue }
  }

  func path(in rect: CGRect) -> Path {
    let front = rect.minX + rect.width * (progress * 1.4 - 0.2)
    var path = Path()
    path.move(to: CGPoint(x: rect.minX - 40, y: rect.minY))
    let steps = 24
    for step in 0...steps {
      let t = Double(step) / Double(steps)
      let y = rect.minY + rect.height * t
      let x = front + sin(t * 2.4 * .pi + progress * 6) * 10 * (1 - progress)
      path.addLine(to: CGPoint(x: x, y: y))
    }
    path.addLine(to: CGPoint(x: rect.minX - 40, y: rect.maxY))
    path.closeSubpath()
    return path
  }
}
