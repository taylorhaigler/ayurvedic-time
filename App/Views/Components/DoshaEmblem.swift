import SwiftUI

/// A line-art arch framing a dosha's elemental symbol, with small sparkles above.
struct DoshaEmblem: View {
  var dosha: Dosha
  var size: CGFloat = 96
  var twinkles = false
  /// Plays the dosha's breeze, embers or ripples inside the arch, with a matching sway, flicker or bob.
  var isAlive = false

  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(TuningSettings.self) private var settings

  private var isMoving: Bool { isAlive && settings.answerMotion && !reduceMotion }

  var body: some View {
    VStack(spacing: size * 0.06) {
      HStack(spacing: size * 0.05) {
        sparkle(scale: 0.08)
        sparkle(scale: 0.12)
        sparkle(scale: 0.08)
      }
      ZStack {
        ArchShape()
          .fill(LinearGradient(colors: [dosha.color, dosha.color.mix(with: Palette.cream, by: 0.25)], startPoint: .top, endPoint: .bottom))
        ArchShape()
          .stroke(dosha.deepColor.opacity(0.7), lineWidth: 1)
        ArchShape()
          .stroke(dosha.onColor.opacity(0.5), lineWidth: 0.75)
          .padding(size * 0.07)
        // A hand-drawn scene in the same line language as the quiz vignettes.
        ZStack {
          ForEach(scene, id: \.self) { element in
            VignetteGround(element: element).fill(dosha.onColor.opacity(0.1))
          }
          ForEach(scene, id: \.self) { element in
            VignetteStrokes(element: element)
              .stroke(dosha.onColor.opacity(0.75), style: StrokeStyle(lineWidth: Self.line, lineCap: .round, lineJoin: .round))
          }
          if isMoving {
            ElementalMotion(dosha: dosha, isActive: true, speed: settings.motionSpeed, ink: dosha.onColor)
          }
          GeometryReader { proxy in
            TimelineView(.animation(paused: !isMoving)) { context in
              LineMotifShape(motif: motif)
                .stroke(dosha.onColor, style: StrokeStyle(lineWidth: Self.line, lineCap: .round, lineJoin: .round))
                .frame(width: proxy.size.width * motif.size.width * 1.1, height: proxy.size.width * motif.size.height * 1.1)
                .modifier(SymbolMotion(dosha: dosha, time: isMoving ? context.date.timeIntervalSinceReferenceDate * settings.motionSpeed : nil))
                .position(x: proxy.size.width / 2, y: proxy.size.height * VignetteLayout.focus.y)
            }
          }
        }
        .clipShape(ArchShape())
      }
      .frame(width: size, height: size * 1.2)
      Image(systemName: "diamond")
        .font(.system(size: size * 0.07, weight: .ultraLight))
        .foregroundStyle(dosha.deepColor.opacity(0.6))
    }
    .accessibilityHidden(true)
  }

  /// Outline sparkles that twinkle gently, matching the vignettes' stars.
  private func sparkle(scale: CGFloat) -> some View {
    TimelineView(.animation(paused: !twinkles || reduceMotion)) { context in
      let glow = twinkles && !reduceMotion ? 0.5 + 0.5 * sin(context.date.timeIntervalSinceReferenceDate * 1.6 + Double(scale) * 40) : 1
      SparkleShape()
        .stroke(dosha.deepColor.opacity(0.4 + 0.4 * glow), lineWidth: Self.line)
        .frame(width: size * scale * 1.3, height: size * scale * 1.3)
    }
  }

  /// One light line weight for every drawn line in the emblem.
  private static let line: CGFloat = 0.7

  /// The central drawing for each dosha.
  private var motif: VignetteFocal.Motif {
    switch dosha {
    case .vata: .gust
    case .pitta: .flame
    case .kapha: .lotus
    }
  }

  /// The surrounding scene: air and stars, sun rays over the horizon, still water among hills.
  private var scene: [SceneElement] {
    switch dosha {
    case .vata: [.horizon, .wind]
    case .pitta: [.horizon, .rays]
    case .kapha: [.hills, .ripples]
    }
  }
}
