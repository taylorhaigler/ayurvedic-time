import SwiftUI

/// Something on Today that can be opened to learn more: the season's dosha or the hour's.
enum LearnTopic: Identifiable {
  case season(Season)
  /// The hour's phase, the person's own dosha if they know it, and the hour (0–24) now.
  case time(DayPhase, Dosha?, Double)

  var id: String {
    switch self {
    case .season(let season): "season-\(season.rawValue)"
    case .time(let phase, _, _): "time-\(phase.rawValue)"
    }
  }

  var dosha: Dosha {
    switch self {
    case .season(let season): season.dosha
    case .time(let phase, _, _): phase.dosha
    }
  }

  var title: String {
    switch self {
    case .season(let season): "\(season.dosha.name) season"
    case .time(let phase, _, _): "\(phase.dosha.name) time"
    }
  }

  /// The same three steps every time: what's around you, how it may feel, and the idea behind it.
  var layers: [Layer] {
    switch self {
    case .season(let season):
      return [
        Layer(step: .notice, text: season.why, thumb: .scene(season.motif, season.scene)),
        Layer(step: .feel, text: season.inYou, thumb: .figure(season.dosha.build)),
        Layer(step: .understand, text: "Ayurveda reads the year through the doshas: Kapha in late winter and spring, Pitta in summer, Vata in autumn and early winter.", visual: .year(season)),
      ]
    case .time(let phase, let personal, let hour):
      return [
        Layer(step: .notice, text: "\(phase.line) \(phase.feelNotice)", thumb: .scene(phase.motif, phase.scene)),
        Layer(step: .feel, text: personal.map { phase.note(for: $0) } ?? phase.feelInYou, thumb: .figure((personal ?? phase.dosha).build)),
        Layer(step: .understand, text: "Each day moves through the doshas twice: Kapha from 6 to 10, Pitta from 10 to 2, and Vata from 2 to 6, once in daylight and once at night.", visual: .day(hour)),
      ]
    }
  }

  struct Layer {
    var step: Step
    var text: String
    var visual: Visual?
    var thumb: Thumb?
  }

  /// A small arch vignette beside a step.
  enum Thumb {
    case scene(VignetteFocal.Motif, [SceneElement])
    case figure(VignetteFocal.Build)
  }

  enum Step: String {
    case notice = "Notice"
    case feel = "Feel"
    case understand = "Understand"
  }

  enum Visual {
    case year(Season)
    case day(Double)
  }
}

extension Season {
  /// Why this season belongs to its dosha.
  var why: String {
    switch self {
    case .autumn: "The air turns cool, dry, light and windy, the same qualities as Vata. Leaves loosen and everything is in motion."
    case .summer: "Long, bright, hot days carry Pitta's heat and intensity. Nature is at its most vivid and active."
    case .winter: "Cold, damp and still, late winter gathers Kapha's heaviness. Nature rests and holds its strength."
    case .spring: "As the earth thaws, Kapha's moisture and softness are everywhere: rain, mud and new growth."
    }
  }

  /// How the season's qualities may be felt.
  var inYou: String {
    switch self {
    case .autumn: "You may notice it in yourself too: drier skin, a busier mind, lighter sleep, or a rush of new ideas."
    case .summer: "You may feel it as warmth, sharper focus, a stronger appetite or a shorter temper."
    case .winter: "You may feel steadier, slower and more inward, wanting warmth, rest and comfort."
    case .spring: "You may feel heavier or slower to start, then renewed as the days lengthen and warm."
    }
  }
}

extension DayPhase {
  /// What this dosha's hours are like around you.
  var feelNotice: String {
    switch dosha {
    case .vata: "Vata hours feel light and quick."
    case .pitta: "Pitta hours feel warm and bright."
    case .kapha: "Kapha hours feel steady and calm."
    }
  }

  /// How this dosha's hours may feel within you.
  var feelInYou: String {
    switch dosha {
    case .vata: "The mind may feel active and creative, though energy can scatter."
    case .pitta: "Focus and digestion tend to be at their strongest."
    case .kapha: "You may feel grounded, or a little heavy and slow to start."
    }
  }
}

/// A short sheet that walks a topic through Notice, Feel and Understand, one layer at a time,
/// along a thin thread, with a small diagram of the day or year at the end.
struct LayeredInfoSheet: View {
  var topic: LearnTopic

  @State private var depth: Int

  init(topic: LearnTopic, depth: Int = 0) {
    self.topic = topic
    _depth = State(initialValue: depth)
  }

  private var ink: Color { topic.dosha.deepColor.mix(with: Palette.ink, by: 0.45) }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        HStack(spacing: 12) {
          Circle()
            .fill(topic.dosha.color)
            .frame(width: 30, height: 30)
            .blur(radius: 4)
          Text(topic.title)
            .font(.fraunces(28, .medium, relativeTo: .title))
            .foregroundStyle(topic.dosha.deepColor)
        }

        VStack(alignment: .leading, spacing: 22) {
          ForEach(0...min(depth, topic.layers.count - 1), id: \.self) { index in
            layer(topic.layers[index], number: index + 1)
              .transition(.opacity.combined(with: .offset(y: 6)))
          }
        }

        if depth < topic.layers.count - 1 {
          Button {
            withAnimation(.easeInOut(duration: 0.6)) { depth += 1 }
          } label: {
            Label("Go deeper", systemImage: "chevron.down")
              .font(.manrope(15, .semibold, relativeTo: .subheadline))
              .foregroundStyle(topic.dosha.deepColor)
              .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
              .contentShape(.rect)
          }
          .buttonStyle(.plain)
        }
      }
      .padding(26)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
  }

  /// One step on the path: a soft dot on the thread, its name, its words, and any diagram.
  private func layer(_ layer: LearnTopic.Layer, number: Int) -> some View {
    HStack(alignment: .top, spacing: 14) {
      VStack(spacing: 4) {
        // A small soft dot marks each step on the thread.
        Circle()
          .fill(topic.dosha.color)
          .frame(width: 10, height: 10)
          .blur(radius: 1)
          .padding(.top, 6)
        if number < topic.layers.count && number <= depth {
          Capsule()
            .fill(topic.dosha.deepColor.opacity(0.2))
            .frame(width: 1.5)
        }
      }
      VStack(alignment: .leading, spacing: 8) {
        Text(layer.step.rawValue.uppercased())
          .font(.manrope(11, .bold, relativeTo: .caption2))
          .tracking(1.4)
          .foregroundStyle(topic.dosha.deepColor.opacity(0.8))
          .padding(.top, 3)
        HStack(alignment: .top, spacing: 14) {
          Text(layer.text)
            .font(.manrope(16, relativeTo: .body))
            .foregroundStyle(ink)
            .lineSpacing(5)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
          if let thumb = layer.thumb {
            ArchThumb(thumb: thumb, dosha: topic.dosha)
          }
        }
        if let visual = layer.visual {
          Group {
            switch visual {
            case .year(let season): YearRing(current: season)
            case .day(let hour): DayDial(hour: hour)
            }
          }
          .frame(maxWidth: .infinity)
          .padding(.top, 10)
        }
      }
    }
  }
}

/// A ring of the day: Kapha, Pitta and Vata each lead for four hours, twice over, with now marked.
/// Midnight sits at the top, noon at the bottom.
struct DayDial: View {
  var hour: Double
  var diameter: CGFloat = 190

  /// Each dosha's four-hour windows, as start hours.
  private let windows: [(Double, Dosha)] = [(2, .vata), (6, .kapha), (10, .pitta), (14, .vata), (18, .kapha), (22, .pitta)]

  /// The window holding the current hour; before 2am it's the night Pitta window that began at 10pm.
  private var currentWindow: (Double, Dosha) {
    windows.last { $0.0 <= hour } ?? (22, .pitta)
  }

  private var current: Dosha { currentWindow.1 }

  var body: some View {
    ZStack {
      ForEach(Array(windows.enumerated()), id: \.offset) { _, window in
        let isNow = window.0 == currentWindow.0
        Circle()
          .trim(from: window.0 / 24 + 0.003, to: (window.0 + 4) / 24 - 0.003)
          .stroke(window.1.color.opacity(isNow ? 1 : 0.45), style: StrokeStyle(lineWidth: isNow ? 18 : 12, lineCap: .butt))
          .rotationEffect(.degrees(-90))
      }
      // Hour marks.
      ForEach([0, 6, 12, 18], id: \.self) { mark in
        Text(mark == 0 ? "12am" : mark == 12 ? "12pm" : mark == 6 ? "6am" : "6pm")
          .font(.manrope(10, .medium, relativeTo: .caption2))
          .foregroundStyle(Palette.softInk)
          .offset(position(for: Double(mark), radius: diameter / 2 + 22))
      }
      // Now.
      Circle()
        .fill(Palette.ink.opacity(0.75))
        .frame(width: 9, height: 9)
        .overlay(Circle().stroke(Palette.cream, lineWidth: 2))
        .offset(position(for: hour, radius: diameter / 2))
      VStack(spacing: 2) {
        Text("Now")
          .font(.manrope(11, .medium, relativeTo: .caption2))
          .foregroundStyle(Palette.softInk)
        Text(current.name)
          .font(.fraunces(22, relativeTo: .title3))
          .foregroundStyle(current.deepColor)
      }
    }
    .frame(width: diameter, height: diameter)
    .padding(28)
    .accessibilityElement()
    .accessibilityLabel("A ring of the day's dosha hours. Now is \(current.name) time.")
  }

  private func position(for hour: Double, radius: CGFloat) -> CGSize {
    let angle = hour / 24 * 2 * .pi - .pi / 2
    return CGSize(width: cos(angle) * radius, height: sin(angle) * radius)
  }
}

/// A ring of the year in four seasons, each coloured by its dosha, with this season marked.
struct YearRing: View {
  var current: Season
  var diameter: CGFloat = 190

  /// Seasons in calendar order around the ring, winter at the top.
  private let order: [Season] = [.winter, .spring, .summer, .autumn]

  var body: some View {
    ZStack {
      ForEach(Array(order.enumerated()), id: \.offset) { index, season in
        let isNow = season == current
        Circle()
          .trim(from: Double(index) / 4 + 0.004, to: Double(index + 1) / 4 - 0.004)
          .stroke(season.dosha.color.opacity(isNow ? 1 : 0.45), style: StrokeStyle(lineWidth: isNow ? 18 : 12, lineCap: .butt))
          .rotationEffect(.degrees(-90 - 45))
        Text(season.name)
          .font(.manrope(11, isNow ? .bold : .medium, relativeTo: .caption2))
          .foregroundStyle(isNow ? season.dosha.deepColor : Palette.softInk)
          .offset(position(for: Double(index) + 0.5, radius: diameter / 2 + 26))
      }
      VStack(spacing: 2) {
        Text("Now")
          .font(.manrope(11, .medium, relativeTo: .caption2))
          .foregroundStyle(Palette.softInk)
        Text(current.dosha.name)
          .font(.fraunces(22, relativeTo: .title3))
          .foregroundStyle(current.dosha.deepColor)
      }
    }
    .frame(width: diameter, height: diameter)
    .padding(32)
    .accessibilityElement()
    .accessibilityLabel("A ring of the year's seasons. Now is \(current.name), \(current.dosha.name) season.")
  }

  /// A position around the ring for a season index (0 = winter, centred at the top).
  private func position(for index: Double, radius: CGFloat) -> CGSize {
    let angle = (index / 4) * 2 * .pi - .pi / 2 - .pi / 4
    return CGSize(width: cos(angle) * radius, height: sin(angle) * radius)
  }
}

/// A small hand-drawn arch, in the vignettes' line style, illustrating one step.
struct ArchThumb: View {
  var thumb: LearnTopic.Thumb
  var dosha: Dosha

  var body: some View {
    GeometryReader { proxy in
      let size = proxy.size
      ZStack {
        ArchShape().fill(LinearGradient(colors: [dosha.tint(0.35), dosha.tint(0.12)], startPoint: .top, endPoint: .bottom))
        switch thumb {
        case .scene(let motif, let scene):
          ForEach(scene, id: \.self) { element in
            VignetteStrokes(element: element)
              .stroke(dosha.deepColor.opacity(0.55), style: StrokeStyle(lineWidth: 0.6, lineCap: .round, lineJoin: .round))
          }
          LineMotifShape(motif: motif)
            .stroke(dosha.deepColor, style: StrokeStyle(lineWidth: 0.7, lineCap: .round, lineJoin: .round))
            .frame(width: size.width * motif.size.width, height: size.width * motif.size.height)
            .position(x: size.width / 2, y: size.height * VignetteLayout.focus.y)
        case .figure(let build):
          VignetteStrokes(element: .horizon)
            .stroke(dosha.deepColor.opacity(0.55), lineWidth: 0.6)
          LineFigureShape(build: build)
            .stroke(dosha.deepColor, style: StrokeStyle(lineWidth: 0.7, lineCap: .round, lineJoin: .round))
            .frame(width: size.width * 0.9, height: size.height * 0.52)
            .position(x: size.width / 2, y: size.height * 0.82 - size.height * 0.26)
        }
        ArchShape().stroke(dosha.deepColor.opacity(0.5), lineWidth: 0.6)
      }
      .clipShape(ArchShape())
    }
    .frame(width: 58, height: 76)
    .accessibilityHidden(true)
  }
}

extension Dosha {
  /// The body build drawn for this dosha.
  var build: VignetteFocal.Build {
    switch self {
    case .vata: .slender
    case .pitta: .balanced
    case .kapha: .sturdy
    }
  }
}

extension Season {
  var motif: VignetteFocal.Motif {
    switch self {
    case .autumn: .leaves
    case .summer: .sun
    case .winter: .crescent
    case .spring: .lotus
    }
  }

  var scene: [SceneElement] {
    switch self {
    case .autumn: [.wind]
    case .summer: [.rays, .horizon]
    case .winter: [.stars, .hills]
    case .spring: [.ripples]
    }
  }
}

extension DayPhase {
  var motif: VignetteFocal.Motif {
    switch self {
    case .dawn: .star
    case .sunrise, .sunset: .risingSun
    case .morning, .midday: .sun
    case .afternoon: .gust
    case .evening: .crescent
    case .night: .fullMoon
    }
  }

  var scene: [SceneElement] {
    switch self {
    case .midday: [.rays]
    case .afternoon: [.wind]
    case .evening, .night, .dawn: [.stars]
    default: [.horizon]
    }
  }
}

/// A tiny ring of the day's dosha windows, shown beside "Vata time" on Today.
struct MiniDayDial: View {
  var hour: Double

  private let windows: [(Double, Dosha)] = [(2, .vata), (6, .kapha), (10, .pitta), (14, .vata), (18, .kapha), (22, .pitta)]

  var body: some View {
    let start = windows.last { $0.0 <= hour }?.0 ?? 22
    ZStack {
      ForEach(Array(windows.enumerated()), id: \.offset) { _, window in
        Circle()
          .trim(from: window.0 / 24 + 0.01, to: (window.0 + 4) / 24 - 0.01)
          .stroke(window.1.color.opacity(window.0 == start ? 1 : 0.45), lineWidth: window.0 == start ? 3.5 : 2.5)
          .rotationEffect(.degrees(-90))
      }
    }
    .frame(width: 16, height: 16)
    .accessibilityHidden(true)
  }
}

/// A tiny ring of the year's seasons, shown beside "Vata season" on Today.
struct MiniYearRing: View {
  var current: Season
  private let order: [Season] = [.winter, .spring, .summer, .autumn]

  var body: some View {
    ZStack {
      ForEach(Array(order.enumerated()), id: \.offset) { index, season in
        Circle()
          .trim(from: Double(index) / 4 + 0.015, to: Double(index + 1) / 4 - 0.015)
          .stroke(season.dosha.color.opacity(season == current ? 1 : 0.45), lineWidth: season == current ? 3.5 : 2.5)
          .rotationEffect(.degrees(-135))
      }
    }
    .frame(width: 16, height: 16)
    .accessibilityHidden(true)
  }
}
