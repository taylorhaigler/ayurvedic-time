import SwiftUI

/// A detailed line-art scene inside an arch: the answer's symbol with layered motifs, and
/// a dosha-specific motion (breeze, embers or ripples) that plays while selected.
struct VignetteView: View {
  var option: QuizOption
  var isSelected: Bool

  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(TuningSettings.self) private var settings

  private var isMoving: Bool { isSelected && settings.answerMotion && !reduceMotion }

  var body: some View {
    let dosha = option.dosha
    let ink = dosha.onColor
    GeometryReader { proxy in
      let size = proxy.size
      ZStack {
        LinearGradient(
          colors: [dosha.color, dosha.color.mix(with: Palette.cream, by: isSelected ? 0.12 : 0.3)],
          startPoint: .top,
          endPoint: .bottom
        )

        // A soft light behind the central drawing.
        RadialGradient(
          colors: [Palette.cream.opacity(dosha == .vata ? 0.28 : 0.45), Palette.cream.opacity(0)],
          center: UnitPoint(x: VignetteLayout.focus.x, y: VignetteLayout.focus.y),
          startRadius: 0,
          endRadius: size.width * 0.6
        )

        // Tonal fills beneath land, water and energy lines.
        ForEach(option.scene, id: \.self) { element in
          VignetteGround(element: element)
            .fill(ink.opacity(0.1))
        }

        PaperGrain(ink: ink, seed: option.title.count &* 31 &+ option.dosha.rawValue.count)

        // A double inner arch line, as in hand-drawn arch logos.
        ArchShape()
          .stroke(ink.opacity(0.45), lineWidth: 0.6)
          .padding(size.width * 0.06)
        ArchShape()
          .stroke(ink.opacity(0.25), lineWidth: 0.5)
          .padding(size.width * 0.095)

        ForEach(option.scene, id: \.self) { element in
          VignetteStrokes(element: element)
            .stroke(ink.opacity(0.8), style: StrokeStyle(lineWidth: 0.7, lineCap: .round, lineJoin: .round))
        }

        if option.scene.contains(.stars) {
          stars(in: size, ink: ink)
        }
        if option.scene.contains(.dots) {
          dots(in: size, ink: ink)
        }
        if option.scene.contains(.crescent) {
          Image(systemName: "moon.fill")
            .font(.system(size: size.width * 0.12))
            .foregroundStyle(ink.opacity(0.85))
            .position(x: size.width * 0.74, y: size.height * 0.16)
        }

        ElementalMotion(dosha: dosha, isActive: isMoving, speed: settings.motionSpeed, ink: ink)

        TimelineView(.animation(paused: !isMoving)) { context in
          let time = context.date.timeIntervalSinceReferenceDate * settings.motionSpeed
          focalArt(in: size, ink: ink)
            .modifier(SymbolMotion(dosha: dosha, time: isMoving ? time : nil))
        }
      }
    }
    .clipShape(ArchShape())
    .accessibilityHidden(true)
  }

  /// The tile's color at a given height, so drawings can mask the lines behind them.
  private func backdrop(at y: Double) -> Color {
    option.dosha.color.mix(with: Palette.cream, by: (isSelected ? 0.12 : 0.3) * y)
  }

  /// The tile's color near its glowing center.
  private var glowBackdrop: Color {
    backdrop(at: 0.42).mix(with: Palette.cream, by: option.dosha == .vata ? 0.24 : 0.38)
  }

  @ViewBuilder
  private func focalArt(in size: CGSize, ink: Color) -> some View {
    let focus = CGPoint(x: size.width * VignetteLayout.focus.x, y: size.height * VignetteLayout.focus.y)
    let line = StrokeStyle(lineWidth: 0.9, lineCap: .round, lineJoin: .round)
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
      LineMotifShape(motif: motif)
        .stroke(ink, style: line)
        .frame(width: size.width * motif.size.width, height: size.width * motif.size.height)
        .position(focus)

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

  private func stars(in size: CGSize, ink: Color) -> some View {
    ZStack {
      ForEach(Array([(0.22, 0.17, 0.11), (0.8, 0.27, 0.08), (0.16, 0.36, 0.06), (0.62, 0.12, 0.06)].enumerated()), id: \.offset) { _, star in
        Image(systemName: "sparkle")
          .font(.system(size: size.width * star.2, weight: .light))
          .foregroundStyle(ink.opacity(0.85))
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
