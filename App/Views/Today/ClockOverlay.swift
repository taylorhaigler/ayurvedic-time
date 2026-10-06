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

/// The Ayurvedic clock as a soft card over the dimmed screen: a twelve-hour face where Kapha, Pitta
/// and Vata each hold four hours, with the seasons around it and a glowing mark for now. Tap a dosha
/// to read about its hours, then go deeper into the day, the year and a life.
struct ClockOverlay: View {
  var phase: DayPhase
  var season: Season
  var hour: Double
  var constitution: Constitution?
  var onClose: () -> Void

  @State private var selected: Dosha?
  @State private var depth = 0

  private var now: Dosha { phase.dosha }
  private var shown: Dosha { selected ?? now }
  private var ink: Color { phase.ink.mix(with: Palette.ink, by: 0.45) }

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

      VStack(alignment: .leading, spacing: 16) {
        HStack {
          Text("The Ayurvedic clock")
            .font(.fraunces(22, .medium, relativeTo: .title2))
            .foregroundStyle(ink)
          Spacer()
          Button("Close", systemImage: "xmark", action: onClose)
            .labelStyle(.iconOnly)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(ink.opacity(0.5))
            .frame(width: 36, height: 36)
            .contentShape(.rect)
        }

        ClockFace(hour: hour, isMoon: phase.isMoon, season: season, now: now, selected: shown, ink: ink) { dosha in
          withAnimation(.easeInOut(duration: 0.4)) { selected = dosha }
        }
        .frame(height: 250)
        .frame(maxWidth: .infinity)

        // The chosen dosha's hours, how they feel, and its first qualities.
        VStack(alignment: .leading, spacing: 4) {
          HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(shown.name)
              .font(.fraunces(19, .medium, relativeTo: .headline))
              .foregroundStyle(shown.deepColor)
            Text(shown == now ? "now · \(shown.clockHours)" : shown.clockHours)
              .font(TodayType.detail)
              .foregroundStyle(ink.opacity(0.55))
          }
          Text(shown.hoursFeel)
            .font(.fraunces(15, .italic, relativeTo: .callout))
            .foregroundStyle(ink.opacity(0.8))
            .fixedSize(horizontal: false, vertical: true)
        }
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
        .frame(maxHeight: 180)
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
}

/// A twelve-hour face: noon at the top, Pitta across the top, Vata down the right, Kapha down the
/// left, the four seasons around the edge, and a small glowing mark at the present hour.
struct ClockFace: View {
  var hour: Double
  var isMoon: Bool
  var season: Season
  var now: Dosha
  var selected: Dosha
  var ink: Color
  var onSelect: (Dosha) -> Void

  /// Clockwise from the top, in degrees, for an hour on a twelve-hour face.
  private static func angle(_ hour: Double) -> Angle {
    .degrees(hour.truncatingRemainder(dividingBy: 12) / 12 * 360 - 90)
  }

  private static func point(_ angle: Angle, _ radius: CGFloat, _ center: CGPoint) -> CGPoint {
    CGPoint(x: center.x + radius * cos(angle.radians), y: center.y + radius * sin(angle.radians))
  }

  var body: some View {
    GeometryReader { proxy in
      let size = min(proxy.size.width, proxy.size.height)
      let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
      let ring = size * 0.32
      let seasonRadius = size * 0.47

      ZStack {
        // The three dosha washes.
        ForEach(Dosha.allCases) { dosha in
          let start = Self.angle(dosha.clockStart)
          Path { path in
            path.addArc(center: center, radius: ring, startAngle: start, endAngle: start + .degrees(120), clockwise: false)
          }
          .stroke(dosha.color.opacity(dosha == selected ? 0.9 : 0.45), style: StrokeStyle(lineWidth: size * 0.16))
          .blur(radius: 3)

          let middle = start + .degrees(60)
          Text(dosha.name)
            .font(.fraunces(14, dosha == selected ? .medium : .regular, relativeTo: .footnote))
            .foregroundStyle(dosha.deepColor.opacity(dosha == selected ? 1 : 0.7))
            .position(Self.point(middle, ring, center))
        }

        // The hours where one dosha gives way to the next.
        ForEach([2.0, 6, 10], id: \.self) { mark in
          Text("\(Int(mark))")
            .font(.manrope(11, .medium, relativeTo: .caption2))
            .foregroundStyle(ink.opacity(0.5))
            .position(Self.point(Self.angle(mark), size * 0.115, center))
        }

        // The seasons around the edge, today's a little stronger.
        ForEach(Array(zip([Season.summer, .autumn, .winter, .spring], [0.0, 3, 6, 9])), id: \.0) { item, at in
          Text(item.name)
            .font(.manrope(12, item == season ? .semibold : .regular, relativeTo: .caption))
            .foregroundStyle(ink.opacity(item == season ? 0.85 : 0.4))
            .position(Self.point(Self.angle(at), seasonRadius, center))
        }

        // Now: a small sun or moon resting on the ring.
        Circle()
          .fill(isMoon ? Color.white.opacity(0.9) : Color(red: 0.98, green: 0.86, blue: 0.55))
          .frame(width: 14, height: 14)
          .shadow(color: (isMoon ? Color.white : Color.orange).opacity(0.6), radius: 6)
          .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
          .position(Self.point(Self.angle(hour), ring, center))
      }
      .contentShape(.rect)
      .onTapGesture { location in
        let dx = location.x - center.x
        let dy = location.y - center.y
        guard hypot(dx, dy) > size * 0.15 else { return }
        // Clockwise from the top, as hours on the face.
        var degrees = atan2(dy, dx) * 180 / .pi + 90
        if degrees < 0 { degrees += 360 }
        let tapped = degrees / 30
        let dosha: Dosha = (tapped >= 2 && tapped < 6) ? .vata : (tapped >= 6 && tapped < 10) ? .kapha : .pitta
        onSelect(dosha)
      }
    }
    .accessibilityElement()
    .accessibilityLabel("The Ayurvedic clock. Now is \(now.name) time, in \(season.name).")
  }
}
