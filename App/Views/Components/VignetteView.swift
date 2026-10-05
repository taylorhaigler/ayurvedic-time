import SwiftUI

/// A detailed line-art scene inside an arch: the answer's symbol with layered motifs, and
/// a dosha-specific motion (breeze, embers or ripples) that plays while selected.
struct VignetteView: View {
  var option: QuizOption
  var isSelected: Bool

  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(TuningSettings.self) private var settings

  private var isMoving: Bool { isSelected && settings.answerMotion && !reduceMotion }

  /// Colour comes from the subject drawn, never from the dosha.
  private var tone: VignetteTone { VignetteTone(for: option) }

  /// Unchosen cards rest a little lighter; the chosen one deepens and fills in.
  private var strength: Double { isSelected ? 1 : 0.72 }

  /// A per-card offset so idle motion never moves in lockstep.
  private var phase: Double { Double(option.title.count % 7) * 0.9 }

  /// The answer's scene, with a shared horizon added when nothing else grounds the drawing.
  private var scene: [SceneElement] {
    if case .portrait = option.focal { return option.scene }
    if option.scene.contains(where: VignetteLayout.groundingElements.contains) { return option.scene }
    return option.scene + [.horizon]
  }

  /// Line weights, from the central drawing down to the faint arch frame.
  private enum Weight {
    static let focal: CGFloat = 1.1
    static let scene: CGFloat = 0.7
    static let frame: CGFloat = 0.5
  }

  var body: some View {
    let dosha = option.dosha
    let ink = tone.ink
    GeometryReader { proxy in
      let size = proxy.size
      ZStack {
        LinearGradient(
          colors: [tone.background, tone.background.mix(with: Palette.cream, by: isSelected ? 0.1 : 0.32)],
          startPoint: .top,
          endPoint: .bottom
        )

        // A soft light behind the central drawing.
        RadialGradient(
          colors: [Palette.cream.opacity(isSelected ? 0.65 : 0.35), Palette.cream.opacity(0)],
          center: UnitPoint(x: VignetteLayout.focus.x, y: VignetteLayout.focus.y),
          startRadius: 0,
          endRadius: size.width * 0.6
        )

        // Tonal fills beneath land, water and energy lines, fading toward the bottom.
        ForEach(scene, id: \.self) { element in
          VignetteGround(element: element)
            .fill(LinearGradient(
              colors: [ink.opacity(0.13), ink.opacity(0.03)],
              startPoint: UnitPoint(x: 0.5, y: 0.6),
              endPoint: .bottom
            ))
        }

        PaperGrain(ink: ink, seed: option.title.count &* 31 &+ option.dosha.rawValue.count)

        // A double inner arch line, as in hand-drawn arch logos.
        ArchShape()
          .stroke(ink.opacity(0.4), lineWidth: Weight.frame)
          .padding(size.width * 0.06)
        ArchShape()
          .stroke(ink.opacity(0.22), lineWidth: Weight.frame * 0.8)
          .padding(size.width * 0.095)

        ForEach(scene, id: \.self) { element in
          VignetteStrokes(element: element)
            .stroke(ink.opacity(0.78 * strength), style: sceneLine)
        }

        if scene.contains(.stars) {
          TimelineView(.animation(paused: reduceMotion)) { context in
            stars(in: size, ink: ink.opacity(strength), time: context.date.timeIntervalSinceReferenceDate)
          }
        }
        if scene.contains(.dots) {
          dots(in: size, ink: ink)
        }
        if scene.contains(.crescent) {
          LineMotifShape(motif: .crescent)
            .stroke(ink.opacity(0.8), style: sceneLine)
            .frame(width: size.width * 0.15, height: size.width * 0.15)
            .position(x: size.width * 0.74, y: size.height * 0.16)
        }

        ElementalMotion(dosha: dosha, isActive: isMoving, speed: settings.motionSpeed, ink: ink)

        // Every card breathes gently and alike; only the chosen one moves in its element's way.
        TimelineView(.animation(paused: reduceMotion)) { context in
          let time = context.date.timeIntervalSinceReferenceDate * settings.motionSpeed
          let breath = sin(time * 0.9 + phase)
          focalArt(in: size, ink: ink.opacity(isSelected ? 1 : 0.85))
            .modifier(SymbolMotion(dosha: dosha, time: isMoving && focalCanMove ? time : nil))
            .scaleEffect(reduceMotion || isMoving ? 1 : 1 + 0.014 * breath, anchor: .bottom)
            .offset(y: reduceMotion || isMoving ? 0 : -1.5 * breath)
        }
      }
    }
    .clipShape(ArchShape())
    .accessibilityHidden(true)
  }

  /// Full-tile drawings (portraits and bowls) stay put; swaying them would swing the whole scene.
  private var focalCanMove: Bool {
    switch option.focal {
    case .portrait, .bowl: false
    default: true
    }
  }

  private var sceneLine: StrokeStyle {
    StrokeStyle(lineWidth: Weight.scene, lineCap: .round, lineJoin: .round)
  }

  /// The tile's color at a given height, so drawings can mask the lines behind them.
  private func backdrop(at y: Double) -> Color {
    tone.background.mix(with: Palette.cream, by: (isSelected ? 0.1 : 0.32) * y)
  }

  /// The tile's color near its glowing center.
  private var glowBackdrop: Color {
    backdrop(at: 0.42).mix(with: Palette.cream, by: 0.38)
  }

  @ViewBuilder
  private func focalArt(in size: CGSize, ink: Color) -> some View {
    let focus = CGPoint(x: size.width * VignetteLayout.focus.x, y: size.height * VignetteLayout.focus.y)
    let line = StrokeStyle(lineWidth: isSelected ? Weight.focal * 1.25 : Weight.focal, lineCap: .round, lineJoin: .round)
    switch option.focal {
    case .figure(let build):
      // Standing on the horizon, about half the arch's height.
      let height = size.height * 0.5
      ZStack {
        LineFigureShape(build: build).fill(backdrop(at: 0.6))
        LineFigureShape(build: build).stroke(ink, style: line)
      }
      .frame(width: size.width * 0.9, height: height)
      .position(x: size.width / 2, y: size.height * 0.82 - height / 2)

    case .eye(let style):
      let width = size.width * (style == .lively ? 0.42 : style == .intense ? 0.56 : 0.66)
      let height = width * (style == .soft ? 0.38 : 0.34)
      ZStack {
        LineEyeShape(style: style).stroke(ink, style: line)
      }
      .frame(width: width, height: height)
      .position(focus)

    case .symbol(let name):
      // Fit every symbol in the same box so wide and tall icons read at a similar size.
      let box = CGSize(width: size.width * 0.44, height: size.width * 0.34)
      Image(systemName: name)
        .resizable()
        .scaledToFit()
        .font(.system(size: box.height, weight: .ultraLight))
        .foregroundStyle(ink)
        .frame(width: box.width, height: box.height)
        .symbolEffect(.bounce, value: isSelected)
        .position(focus)

    case .drawing(let motif):
      let frame = CGSize(width: size.width * motif.size.width, height: size.width * motif.size.height)
      ZStack {
        // Grounded drawings mask the lines behind them, like the figures.
        if motif.masksBehind {
          LineMotifShape(motif: motif).fill(backdrop(at: motif.restsOnGround ? 0.7 : 0.42))
        }
        LineMotifShape(motif: motif).stroke(ink, style: line)
      }
      .frame(width: frame.width, height: frame.height)
      .position(motif.restsOnGround ? CGPoint(x: size.width / 2, y: size.height * VignetteLayout.ground - frame.height / 2) : focus)

    case .portrait(let texture):
      // Fills mask the lines behind the body and hair, as with the standing figures.
      ZStack {
        PortraitBodyShape(closed: true).fill(backdrop(at: 0.75))
        PortraitBodyShape().stroke(ink, style: line)
        PortraitHairShape(texture: texture, part: .silhouette).fill(backdrop(at: 0.4))
        PortraitHairShape(texture: texture, part: .silhouette).stroke(ink, style: line)
        PortraitHairShape(texture: texture, part: .strands).stroke(ink.opacity(0.7), style: sceneLine)
      }
      // Slightly smaller than the tile, standing on its bottom edge, so the frame can breathe.
      .frame(width: size.width * 0.84, height: size.height * 0.84)
      .position(x: size.width / 2, y: size.height * 0.58)

    case .bowl(let style):
      ZStack {
        LineBowlShape(style: style, part: .fill).fill(backdrop(at: 0.7))
        LineBowlShape(style: style, part: .stroke).stroke(ink, style: line)
      }
      .frame(width: size.width, height: size.height)
      .position(x: size.width / 2, y: size.height / 2)

    case .veiledMoon:
      // A crescent drifting behind a cloud: quiet withdrawal.
      let moon = size.width * 0.3
      let cloud = CGSize(width: size.width * 0.5, height: size.width * 0.36)
      ZStack {
        LineMotifShape(motif: .crescent)
          .stroke(ink, style: line)
          .frame(width: moon, height: moon)
          .offset(x: size.width * 0.08, y: -size.width * 0.1)
        ZStack {
          LineMotifShape(motif: .cloud).fill(glowBackdrop)
          LineMotifShape(motif: .cloud).stroke(ink, style: line)
        }
        .frame(width: cloud.width, height: cloud.height)
        .offset(x: -size.width * 0.06, y: size.width * 0.06)
      }
      .position(focus)

    case .none:
      EmptyView()
    }
  }

  private func stars(in size: CGSize, ink: Color, time: Double) -> some View {
    ZStack {
      ForEach(Array([(0.22, 0.17, 0.11), (0.8, 0.27, 0.085), (0.16, 0.36, 0.07), (0.62, 0.12, 0.065)].enumerated()), id: \.offset) { _, star in
        SparkleShape()
          .stroke(ink.opacity(0.55 + 0.3 * (0.5 + 0.5 * sin(time * 1.3 + star.0 * 9))), style: sceneLine)
          .frame(width: size.width * star.2, height: size.width * star.2)
          .position(x: size.width * star.0, y: size.height * star.1)
      }
      ForEach(Array([(0.38, 0.1), (0.86, 0.14), (0.3, 0.27), (0.88, 0.4)].enumerated()), id: \.offset) { _, dot in
        Circle()
          .fill(ink.opacity(0.7))
          .frame(width: 2, height: 2)
          .position(x: size.width * dot.0, y: size.height * dot.1)
      }
    }
  }

  private func dots(in size: CGSize, ink: Color) -> some View {
    ZStack {
      ForEach(Array([(0.2, 0.56), (0.32, 0.64), (0.7, 0.58), (0.82, 0.68), (0.5, 0.72), (0.14, 0.74), (0.62, 0.8), (0.86, 0.86)].enumerated()), id: \.offset) { index, dot in
        Circle()
          .fill(ink.opacity(0.6))
          .frame(width: index.isMultiple(of: 3) ? 3 : 2, height: index.isMultiple(of: 3) ? 3 : 2)
          .position(x: size.width * dot.0, y: size.height * dot.1)
      }
    }
  }
}
