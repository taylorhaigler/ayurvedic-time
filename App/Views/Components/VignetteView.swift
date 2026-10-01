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

        // An inner arch line, as in hand-drawn arch logos.
        ArchShape()
          .stroke(ink.opacity(0.4), lineWidth: 0.6)
          .padding(size.width * 0.07)

        ForEach(option.scene, id: \.self) { element in
          VignetteStrokes(element: element)
            .stroke(ink.opacity(0.75), style: StrokeStyle(lineWidth: 0.75, lineCap: .round, lineJoin: .round))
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
          Image(systemName: option.symbol.isEmpty ? "circle" : option.symbol)
            .font(.system(size: size.width * 0.3, weight: .ultraLight))
            .foregroundStyle(ink)
            .opacity(option.symbol.isEmpty ? 0 : 1)
            .scaleEffect(x: option.symbolScale.width, y: option.symbolScale.height)
            .background {
              Circle()
                .fill(dosha.color)
                .frame(width: size.width * 0.34, height: size.width * 0.34)
                .opacity(!option.symbol.isEmpty && (option.scene.contains(.rays) || option.scene.contains(.halo)) ? 1 : 0)
            }
            .modifier(SymbolMotion(dosha: dosha, time: isMoving ? time : nil))
            .symbolEffect(.bounce, value: isSelected)
            .position(x: size.width * VignetteLayout.focus.x, y: size.height * VignetteLayout.focus.y)
        }
      }
    }
    .clipShape(ArchShape())
    .accessibilityHidden(true)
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

/// Gives the central symbol a dosha-specific idle motion: a sway, a flicker or a bob.
private struct SymbolMotion: ViewModifier {
  var dosha: Dosha
  var time: TimeInterval?

  func body(content: Content) -> some View {
    let t = time ?? 0
    let active = time != nil
    switch dosha {
    case .vata:
      content
        .rotationEffect(.degrees(active ? sin(t * 2.2) * 8 : 0))
        .offset(x: active ? sin(t * 1.1) * 3 : 0)
    case .pitta:
      content
        .scaleEffect(active ? 1 + sin(t * 7) * 0.03 + sin(t * 3.3) * 0.03 : 1, anchor: .bottom)
    case .kapha:
      content
        .offset(y: active ? sin(t * 1.4) * 3 : 0)
    }
  }
}
