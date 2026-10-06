import SwiftUI

extension Dosha {
  /// The dosha's hours on the Ayurvedic clock, once by day and once by night.
  var clockHours: String {
    switch self {
    case .kapha: "6 to 10, morning and evening"
    case .pitta: "10 to 2, midday and midnight"
    case .vata: "2 to 6, afternoon and before dawn"
    }
  }

  /// Where the dosha's hours begin on a twelve-hour face.
  var clockStart: Double {
    switch self {
    case .kapha: 6
    case .pitta: 10
    case .vata: 2
    }
  }

  /// How the dosha's hours tend to feel.
  var hoursFeel: String {
    switch self {
    case .vata: "Light and quick. The mind is active and creative, though energy can scatter."
    case .pitta: "Warm and focused. Digestion and concentration are at their strongest."
    case .kapha: "Steady and calm, sometimes heavy. A grounded time, good for building momentum."
    }
  }
}

extension Dosha {
  /// Which dosha holds an hour of the day, from 0 to 24.
  static func at(hour: Double) -> Dosha {
    let h = hour.truncatingRemainder(dividingBy: 12)
    if h >= 2 && h < 6 { return .vata }
    if h >= 6 && h < 10 { return .kapha }
    return .pitta
  }
}

/// A part of the clock that can be tapped to learn about it.
enum ClockPart: Hashable {
  case dosha(Dosha)
  case season(Season)
}

/// The Ayurvedic clock as a soft card over the dimmed screen: a traditional clock face whose hours
/// carry Kapha, Pitta and Vata, ringed by the seasons. The hands and a small mark on the season ring
/// show where you are now; tap any part to read about it, then go deeper.
struct ClockOverlay: View {
  var phase: DayPhase
  var season: Season
  var hour: Double
  var constitution: Constitution?
  var onClose: () -> Void

  @State private var selected: ClockPart?
  @State private var depth = 0

  /// The dosha of this exact hour, as the clock's hands show it.
  private var now: Dosha { Dosha.at(hour: hour) }
  private var shown: ClockPart { selected ?? .dosha(now) }
  private var ink: Color { phase.ink.mix(with: Palette.ink, by: 0.45) }

  /// Where today falls around the year, in months from January (0) to December (12). When a season
  /// is being previewed, the middle of that season.
  private var yearPosition: Double {
    let calendar = Calendar.current
    let today = Date.now
    guard Season.at(today) == season else {
      switch season {
      case .spring: return 3.5
      case .summer: return 6.5
      case .autumn: return 9.5
      case .winter: return 0.5
      }
    }
    let month = Double(calendar.component(.month, from: today) - 1)
    let day = Double(calendar.component(.day, from: today) - 1)
    let days = Double(calendar.range(of: .day, in: .month, for: today)?.count ?? 30)
    return month + day / days
  }

  private var timeText: String {
    let h = Int(hour) % 12 == 0 ? 12 : Int(hour) % 12
    let m = Int((hour - Double(Int(hour))) * 60)
    return String(format: "%d:%02d", h, m)
  }

  private var layers: [String] {
    var layers = [
      "Each day moves through the doshas twice: Kapha from 6 to 10, Pitta from 10 to 2, and Vata from 2 to 6, once in daylight and once at night.",
      "The year follows the same rhythm: Kapha in late winter and spring, Pitta in summer, and Vata in autumn and early winter.",
      "Even a life moves through them: Kapha in childhood, Pitta in the active middle years, and Vata in later life.",
    ]
    if let doshas = constitution?.dominant, !doshas.isEmpty {
      layers.append(doshas.map { "As \($0.name), your own qualities are strongest from \($0.clockHours)." }.joined(separator: " "))
    }
    return layers
  }

  var body: some View {
    ZStack {
      Palette.ink.opacity(0.22)
        .ignoresSafeArea()
        .onTapGesture(perform: onClose)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 14) {
        HStack(alignment: .top) {
          VStack(alignment: .leading, spacing: 4) {
            Text("The Ayurvedic clock")
              .font(.fraunces(22, .medium, relativeTo: .title2))
              .foregroundStyle(ink)
            // Where you are, plainly: the time and its dosha, the season and its dosha.
            (Text("Now \(timeText) · ")
              + Text("\(now.name) time").foregroundStyle(now.deepColor)
              + Text(" · \(season.name), ")
              + Text("\(season.dosha.name) season").foregroundStyle(season.dosha.deepColor))
              .font(TodayType.detail)
              .foregroundStyle(ink.opacity(0.65))
          }
          Spacer()
          Button("Close", systemImage: "xmark", action: onClose)
            .labelStyle(.iconOnly)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(ink.opacity(0.5))
            .frame(width: 36, height: 36)
            .contentShape(.rect)
        }

        ClockFace(hour: hour, yearPosition: yearPosition, season: season, now: now, selected: shown, ink: ink) { part in
          withAnimation(.easeInOut(duration: 0.4)) { selected = part }
        }
        .frame(height: 280)
        .frame(maxWidth: .infinity)

        detail
          .id(shown)
          .transition(.opacity)

        if depth > 0 {
          ScrollView {
            VStack(alignment: .leading, spacing: 12) {
              ForEach(0..<min(depth, layers.count), id: \.self) { index in
                Text(layers[index])
                  .font(.manrope(14, relativeTo: .subheadline))
                  .foregroundStyle(ink)
                  .lineSpacing(4)
                  .fixedSize(horizontal: false, vertical: true)
                  .transition(.opacity.combined(with: .offset(y: 6)))
              }
            }
            .padding(.leading, 14)
            .overlay(alignment: .leading) {
              Capsule().fill(Palette.sand).frame(width: 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
          }
          .scrollBounceBehavior(.basedOnSize)
          .frame(maxHeight: 150)
          .fixedSize(horizontal: false, vertical: true)
          .transition(.opacity)
        }

        if depth < layers.count {
          Button {
            withAnimation(.easeInOut(duration: 0.5)) { depth += 1 }
          } label: {
            Label("Go deeper", systemImage: "chevron.down")
              .font(.manrope(15, .semibold, relativeTo: .subheadline))
              .foregroundStyle(ink.opacity(0.8))
              .frame(minHeight: 32, alignment: .leading)
              .contentShape(.rect)
          }
          .buttonStyle(.plain)
        }
      }
      .padding(22)
      .frame(maxWidth: 370)
      .background(Palette.cream, in: .rect(cornerRadius: 28, style: .continuous))
      .shadow(color: Palette.ink.opacity(0.16), radius: 28, y: 12)
      .padding(.horizontal, 16)
      .accessibilityAddTraits(.isModal)
    }
  }

  /// About the tapped part: a dosha's hours and how they feel, or why a season carries its dosha.
  @ViewBuilder
  private var detail: some View {
    switch shown {
    case .dosha(let dosha):
      VStack(alignment: .leading, spacing: 4) {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
          Text("\(dosha.name) time")
            .font(.fraunces(19, .medium, relativeTo: .headline))
            .foregroundStyle(dosha.deepColor)
          Text(dosha == now ? "now · \(dosha.clockHours)" : dosha.clockHours)
            .font(TodayType.detail)
            .foregroundStyle(ink.opacity(0.55))
        }
        Text(dosha.hoursFeel)
          .font(.fraunces(15, .italic, relativeTo: .callout))
          .foregroundStyle(ink.opacity(0.8))
          .fixedSize(horizontal: false, vertical: true)
      }
    case .season(let item):
      VStack(alignment: .leading, spacing: 4) {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
          Text(item.name)
            .font(.fraunces(19, .medium, relativeTo: .headline))
            .foregroundStyle(item.dosha.deepColor)
          Text(item == season ? "now · \(item.dosha.name) season" : "\(item.dosha.name) season")
            .font(TodayType.detail)
            .foregroundStyle(ink.opacity(0.55))
        }
        Text(item.why)
          .font(.fraunces(15, .italic, relativeTo: .callout))
          .foregroundStyle(ink.opacity(0.8))
          .fixedSize(horizontal: false, vertical: true)
      }
    }
  }
}

/// A traditional clock face: a rimmed dial with numerals, minute ticks and two hands, its hours
/// softly washed in Kapha, Pitta and Vata. Around it, a ring of the seasons with a small mark for
/// today. Tap a dosha's hours or a season to learn about it.
struct ClockFace: View {
  var hour: Double
  /// Where today falls around the year, in months from January.
  var yearPosition: Double
  var season: Season
  var now: Dosha
  var selected: ClockPart
  var ink: Color
  var onSelect: (ClockPart) -> Void

  /// Clockwise from the top, as an angle on screen, for an hour on a twelve-hour face.
  private static func angle(hour: Double) -> Angle {
    .degrees(hour.truncatingRemainder(dividingBy: 12) / 12 * 360 - 90)
  }

  /// The season ring puts midsummer at the top and midwinter at the bottom.
  private static func angle(month: Double) -> Angle {
    .degrees((month - 6.5) / 12 * 360 - 90)
  }

  private static func point(_ angle: Angle, _ radius: CGFloat, _ center: CGPoint) -> CGPoint {
    CGPoint(x: center.x + radius * cos(angle.radians), y: center.y + radius * sin(angle.radians))
  }

  /// Each season's span on the ring, in months from January.
  private static let seasons: [(Season, Double, Double)] = [
    (.spring, 2, 5), (.summer, 5, 8), (.autumn, 8, 11), (.winter, 11, 14),
  ]

  var body: some View {
    GeometryReader { proxy in
      let size = min(proxy.size.width, proxy.size.height)
      let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
      let seasonRadius = size * 0.455
      let seasonWidth = size * 0.075
      let face = size * 0.39
      let inner = face * 0.3

      ZStack {
        seasonRing(center: center, radius: seasonRadius, width: seasonWidth)

        // The dial and its rim.
        Circle()
          .fill(Color.white.opacity(0.55))
          .frame(width: face * 2, height: face * 2)
          .position(center)
        Circle()
          .stroke(ink.opacity(0.35), lineWidth: 1.2)
          .frame(width: face * 2, height: face * 2)
          .position(center)

        // The hours washed in their doshas: today's a little stronger, the tapped one strongest.
        ForEach(Dosha.allCases) { dosha in
          ForEach([dosha.clockStart], id: \.self) { start in
            let isSelected = selected == .dosha(dosha)
            Wedge(start: Self.angle(hour: start), sweep: .degrees(120), inner: inner, outer: face - 1)
              .fill(dosha.color.opacity(isSelected ? 0.75 : dosha == now ? 0.5 : 0.25))
            Text(dosha.name)
              .font(.fraunces(12, .italic, relativeTo: .caption))
              .foregroundStyle(dosha.deepColor.opacity(isSelected || dosha == now ? 0.95 : 0.6))
              .position(Self.point(Self.angle(hour: start + 2), face * 0.5, center))
          }
        }

        // Minute and hour ticks.
        ForEach(0..<60, id: \.self) { tick in
          let isHour = tick % 5 == 0
          Path { path in
            let a = Angle.degrees(Double(tick) * 6 - 90)
            path.move(to: Self.point(a, face - (isHour ? 8 : 4), center))
            path.addLine(to: Self.point(a, face - 1, center))
          }
          .stroke(ink.opacity(isHour ? 0.55 : 0.25), lineWidth: isHour ? 1.2 : 0.6)
        }

        // The numerals.
        ForEach(1...12, id: \.self) { numeral in
          Text("\(numeral)")
            .font(.fraunces(13, numeral % 3 == 0 ? .medium : .regular, relativeTo: .footnote))
            .foregroundStyle(ink.opacity(numeral % 3 == 0 ? 0.85 : 0.6))
            .position(Self.point(Self.angle(hour: Double(numeral)), face * 0.8, center))
        }

        // The hands, showing now.
        let minutes = (hour - Double(Int(hour))) * 60
        Hand(angle: Self.angle(hour: hour), length: face * 0.5, width: 3.2)
          .fill(ink.opacity(0.85))
        Hand(angle: .degrees(minutes * 6 - 90), length: face * 0.74, width: 1.8)
          .fill(ink.opacity(0.7))
        Circle().fill(ink.opacity(0.85)).frame(width: 7, height: 7).position(center)
        Circle().fill(Palette.cream).frame(width: 2.5, height: 2.5).position(center)
      }
      .contentShape(.rect)
      .onTapGesture { location in
        let dx = location.x - center.x
        let dy = location.y - center.y
        let distance = hypot(dx, dy)
        // Clockwise from the top, in degrees.
        var degrees = atan2(dy, dx) * 180 / .pi + 90
        if degrees < 0 { degrees += 360 }
        if distance > face + 2 {
          // The season ring: back to months, midsummer at the top.
          var month = degrees / 30 + 6.5
          if month >= 12 { month -= 12 }
          let item = Self.seasons.first { month >= $0.1 && month < $0.2 || month + 12 >= $0.1 && month + 12 < $0.2 }?.0 ?? .winter
          onSelect(.season(item))
        } else if distance > inner * 0.6 {
          onSelect(.dosha(Dosha.at(hour: degrees / 30)))
        }
      }
    }
    .accessibilityElement()
    .accessibilityLabel("The Ayurvedic clock. Now is \(now.name) time, in \(season.name), \(season.dosha.name) season.")
  }

  /// The four seasons as arcs around the dial, each in its dosha's colour, with today's marked.
  private func seasonRing(center: CGPoint, radius: CGFloat, width: CGFloat) -> some View {
    ZStack {
      ForEach(Self.seasons, id: \.0) { item, from, to in
        let isNow = item == season
        let isSelected = selected == .season(item)
        Path { path in
          path.addArc(center: center, radius: radius, startAngle: Self.angle(month: from) + .degrees(1.5),
                      endAngle: Self.angle(month: to) - .degrees(1.5), clockwise: false)
        }
        .stroke(item.dosha.color.opacity(isSelected ? 0.85 : isNow ? 0.6 : 0.25), style: StrokeStyle(lineWidth: width, lineCap: .butt))

        // The name follows the curve, upright on every side, stepping aside for today's mark.
        let centre = (from + to) / 2
        let nudge = isNow && abs(yearPosition - centre) < 0.9 ? (yearPosition < centre ? 0.75 : -0.75) : 0
        let middle = Self.angle(month: centre + nudge)
        let degrees = (middle.degrees.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
        let upright = degrees > 0 && degrees < 180
        Text(item.name)
          .font(.manrope(10, isNow || isSelected ? .bold : .medium, relativeTo: .caption2))
          .tracking(0.8)
          .foregroundStyle(ink.opacity(isNow || isSelected ? 0.85 : 0.5))
          .rotationEffect(middle + .degrees(upright ? -90 : 90))
          .position(Self.point(middle, radius, center))
      }

      // Today: a small glowing mark on the season ring.
      Circle()
        .fill(Color(red: 0.98, green: 0.86, blue: 0.55))
        .frame(width: width * 0.7, height: width * 0.7)
        .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
        .shadow(color: Color.orange.opacity(0.5), radius: 4)
        .position(Self.point(Self.angle(month: yearPosition), radius, center))
    }
  }
}

/// A ring segment between two radii, for washing a dosha's hours on the dial.
private struct Wedge: Shape {
  var start: Angle
  var sweep: Angle
  var inner: CGFloat
  var outer: CGFloat

  func path(in rect: CGRect) -> Path {
    let center = CGPoint(x: rect.midX, y: rect.midY)
    var path = Path()
    path.addArc(center: center, radius: outer, startAngle: start, endAngle: start + sweep, clockwise: false)
    path.addArc(center: center, radius: inner, startAngle: start + sweep, endAngle: start, clockwise: true)
    path.closeSubpath()
    return path
  }
}

/// A clock hand pointing out from the centre, slightly tapered.
private struct Hand: Shape {
  var angle: Angle
  var length: CGFloat
  var width: CGFloat

  func path(in rect: CGRect) -> Path {
    let center = CGPoint(x: rect.midX, y: rect.midY)
    let a = angle.radians
    let tip = CGPoint(x: center.x + length * cos(a), y: center.y + length * sin(a))
    let back = CGPoint(x: center.x - 8 * cos(a), y: center.y - 8 * sin(a))
    let side = CGPoint(x: -sin(a) * width / 2, y: cos(a) * width / 2)
    var path = Path()
    path.move(to: CGPoint(x: back.x + side.x, y: back.y + side.y))
    path.addLine(to: CGPoint(x: tip.x + side.x * 0.35, y: tip.y + side.y * 0.35))
    path.addLine(to: CGPoint(x: tip.x - side.x * 0.35, y: tip.y - side.y * 0.35))
    path.addLine(to: CGPoint(x: back.x - side.x, y: back.y - side.y))
    path.closeSubpath()
    return path
  }
}
