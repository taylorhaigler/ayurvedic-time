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

  /// The dosha's hours in one half of the day: by daylight, or by night.
  func hours(atNight: Bool) -> String {
    switch (self, atNight) {
    case (.kapha, false): "6 to 10 in the morning"
    case (.kapha, true): "6 to 10 in the evening"
    case (.pitta, false): "10 to 2 around midday"
    case (.pitta, true): "10 to 2 around midnight"
    case (.vata, false): "2 to 6 in the afternoon"
    case (.vata, true): "2 to 6 before dawn"
    }
  }

  /// The same hours, briefly: "6 to 10 am", "10 am to 2 pm".
  func shortHours(atNight: Bool) -> String {
    switch (self, atNight) {
    case (.kapha, false): "6 to 10 am"
    case (.kapha, true): "6 to 10 pm"
    case (.pitta, false): "10 am to 2 pm"
    case (.pitta, true): "10 pm to 2 am"
    case (.vata, false): "2 to 6 pm"
    case (.vata, true): "2 to 6 am"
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

/// The clock's two views: the day's hours, or the year's seasons.
enum ClockMode {
  case day, year
}

/// A part of the clock that can be tapped to learn about it.
enum ClockPart: Hashable {
  case dosha(Dosha)
  case season(Season)
}

/// The Ayurvedic clock as a soft card over the dimmed screen: a day dial of morning, afternoon and
/// evening whose hours carry Kapha, Pitta and Vata, ringed by the seasons. A small sun or moon and a
/// mark on the season ring show where you are now; tap any part to read about it, then go deeper.
struct ClockOverlay: View {
  var phase: DayPhase
  var season: Season
  var hour: Double
  var constitution: Constitution?
  /// Which view opens first: the day from a time pop-up, the year from a season pop-up.
  var startingMode: ClockMode = .day
  /// Unfolded within a page rather than floating over it: no dimming, card or title.
  var isInline = false
  var onClose: () -> Void

  @State private var mode: ClockMode?
  @State private var selected: ClockPart?
  @State private var depth = 0
  /// Whether "How this impacts you" is open beneath the tapped part.
  @State private var isShowingPersonal = false

  private var currentMode: ClockMode { mode ?? startingMode }

  /// The dosha of this exact hour, where the clock's sun rests.
  private var now: Dosha { Dosha.at(hour: hour) }
  private var shown: ClockPart { selected ?? (currentMode == .day ? .dosha(now) : .season(season)) }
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

  /// Whether now falls in the night half of the clock, 6 in the evening to 6 in the morning.
  private var isNight: Bool { hour < 6 || hour >= 18 }

  /// Three short layers, each adding something new: first about the tapped part, then the year's
  /// rhythm (or the day's, from the year), then a life. How it meets the person's own dosha lives
  /// in "How this impacts your doshas" instead.
  private var layers: [String] {
    let life = "Even a life moves through them: Kapha in childhood, Pitta in the active middle years, and Vata in later life."
    switch shown {
    case .dosha(let dosha):
      return [
        "\(dosha.name) time comes twice a day: \(dosha.hours(atNight: false)), and again \(dosha.hours(atNight: true)).",
        "The year follows the same rhythm: Kapha in late winter and spring, Pitta in summer, and Vata in autumn and early winter.",
        life,
      ]
    case .season(let item):
      return [
        item.inYou,
        "Each day follows the same rhythm, twice over: Kapha from 6 to 10, Pitta from 10 to 2, and Vata from 2 to 6.",
        life,
      ]
    }
  }

  var body: some View {
    if isInline {
      content
    } else {
      ZStack {
        Palette.ink.opacity(0.22)
          .ignoresSafeArea()
          .onTapGesture(perform: onClose)
          .accessibilityHidden(true)

        content
          .padding(.horizontal, 24)
          .padding(.vertical, 26)
          .frame(maxWidth: 370)
          .background { PopupSky().clipShape(.rect(cornerRadius: 28, style: .continuous)) }
          .shadow(color: Palette.ink.opacity(0.16), radius: 28, y: 12)
          .padding(.horizontal, 16)
          .accessibilityAddTraits(.isModal)
      }
    }
  }

  private var content: some View {
      VStack(alignment: .leading, spacing: 18) {
        VStack(alignment: .leading, spacing: 8) {
          if !isInline {
          HStack(alignment: .center) {
            Text("Āyurvedic clock")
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
          }
          // Where you are, plainly, and the switch between views: the day's part, or the season.
          HStack(spacing: 6) {
            if isInline {
              // The same tokens as Today, as a quiet switch: the chosen side rests on a soft wash.
              tokenSwitch(.day, now, phase.name.lowercased())
              Text("·").font(.manrope(16, .bold, relativeTo: .subheadline)).foregroundStyle(ink.opacity(0.5)).padding(.horizontal, 8)
              tokenSwitch(.year, season.dosha, season.name.lowercased())
            } else {
            modeLink(.day, Text("\(phase.name) · ") + Text("\(now.name) time").foregroundStyle(now.deepColor))
            Text("·").foregroundStyle(ink.opacity(0.4))
            modeLink(.year, Text("\(season.name), ") + Text("\(season.dosha.name) season").foregroundStyle(season.dosha.deepColor))
            }
          }
          .font(isInline ? .manrope(16, .medium, relativeTo: .callout) : TodayType.detail)
          .lineLimit(1)
          .minimumScaleFactor(0.85)
        }

        Group {
          if isInline {
            // On Today, the clock is an abstract arc of light rather than a dial.
            RhythmArc(cycle: currentMode == .day ? .day : .year,
                      position: currentMode == .day ? hour : yearPosition, ink: ink,
                      label: currentMode == .day
                        ? Text(phase.name) + Text(" · ") + Text(now.name).foregroundStyle(now.deepColor)
                        : Text(season.name) + Text(" · ") + Text(season.dosha.name).foregroundStyle(season.dosha.deepColor)) { part in
              withAnimation(.easeInOut(duration: 0.4)) {
                selected = part
                isShowingPersonal = false
              }
            }
          } else if currentMode == .day {
            ClockFace(hour: hour, now: now, yours: constitution?.dominant ?? [], dialOpacity: isInline ? 0.28 : 0.55, selected: shown, ink: ink) { part in
              withAnimation(.easeInOut(duration: 0.4)) {
                selected = part
                isShowingPersonal = false
              }
            }
          } else {
            YearFace(yearPosition: yearPosition, season: season, yours: constitution?.dominant ?? [], dialOpacity: isInline ? 0.28 : 0.55, selected: shown, ink: ink) { part in
              withAnimation(.easeInOut(duration: 0.4)) {
                selected = part
                isShowingPersonal = false
              }
            }
          }
        }
        .transition(.opacity)
        .frame(height: isInline ? 290 : 250)
        .frame(maxWidth: .infinity)

        // Everything about the tapped part scrolls within the card, so it never outgrows the screen.
        ScrollViewReader { reader in
        ScrollView {
          VStack(alignment: .leading, spacing: 20) {
            detail
              .id(shown)
              .transition(.opacity)

            if !isInline { personal }

            if depth > 0 {
              VStack(alignment: .leading, spacing: 16) {
                ForEach(0..<min(depth, layers.count), id: \.self) { index in
                  Text(layers[index])
                    .font(.manrope(14, relativeTo: .subheadline))
                    .foregroundStyle(ink)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .id("layer-\(index)")
                    .transition(.opacity.combined(with: .offset(y: 6)))
                }
              }
              .padding(.leading, 14)
              .overlay(alignment: .leading) {
                Capsule().fill(Palette.sand).frame(width: 2)
              }
              .frame(maxWidth: .infinity, alignment: .leading)
              .transition(.opacity)
            }
          }
          .padding(.bottom, 6)
          .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        // Inline, the page itself scrolls, so the words can run their full length.
        .frame(maxHeight: isInline ? nil : 220)
        .fixedSize(horizontal: false, vertical: true)
        // Each new layer scrolls into view as it appears.
        .onChange(of: depth) { _, newDepth in
          guard newDepth > 0 else { return }
          withAnimation(.easeInOut(duration: 0.5)) { reader.scrollTo("layer-\(newDepth - 1)", anchor: .bottom) }
        }
        }

        // Go deeper dissolves once the last layer has been revealed.
        if depth < layers.count && !isInline {
          Button {
            withAnimation(.easeInOut(duration: 0.6)) { depth += 1 }
          } label: {
            Group {
              if isInline {
                // A soft round button with a plus: tap for more.
                Image(systemName: "plus")
                  .font(.system(size: 13, weight: .light))
                  .foregroundStyle(ink.opacity(0.5))
                  .frame(width: 32, height: 32)
                  .background(Circle().fill(Color.white.opacity(0.12)))
                  .overlay(Circle().stroke(ink.opacity(0.1), lineWidth: 0.6))
              } else {
                Label("Go deeper", systemImage: "chevron.down")
                  .font(.manrope(15, .semibold, relativeTo: .subheadline))
                  .foregroundStyle(ink.opacity(0.8))
              }
            }
            .frame(minHeight: 32, alignment: .leading)
            .contentShape(.rect)
          }
          .buttonStyle(.plain)
          .accessibilityLabel("Learn more")
          .transition(.opacity.combined(with: .offset(y: 4)))
        }
      }
  }

  /// The invitation-sized words with a soft plus at their end; tapping reveals the next layer.
  /// Once every layer is showing, the plus is gone and the words are just words.
  @ViewBuilder
  private func invitationWithPlus(_ words: String) -> some View {
    let hasMore = depth < layers.count
    // Once every layer is showing, the plus is left out entirely (an empty symbol would draw a placeholder).
    let plus = hasMore
      ? Text("  ") + Text(Image(systemName: "plus.circle"))
          .font(.system(size: 20, weight: .ultraLight))
          .foregroundStyle(ink.opacity(0.45))
          .baselineOffset(-1)
      : Text("")
    let text = (Text(words).foregroundStyle(ink.opacity(0.88)) + plus)
      .font(TodayType.invitation)
      .lineSpacing(7)
      .fixedSize(horizontal: false, vertical: true)
      .frame(maxWidth: .infinity, alignment: .leading)
    if hasMore {
      Button {
        withAnimation(.easeInOut(duration: 0.6)) { depth += 1 }
      } label: { text.contentShape(.rect) }
        .buttonStyle(.plain)
        .accessibilityHint("Shows more")
    } else {
      text
    }
  }

  /// One half of the summary line, which also switches the clock's view. The view in use is
  /// underlined; the other is softer, with a dotted line inviting a tap.
  /// One side of the clock's switch, drawn as a dosha token.
  private func tokenSwitch(_ target: ClockMode, _ dosha: Dosha, _ moment: String) -> some View {
    let isOn = currentMode == target
    return Button {
      withAnimation(.easeInOut(duration: 0.5)) {
        mode = target
        selected = nil
        depth = 0
        isShowingPersonal = false
      }
    } label: {
      DoshaToken(dosha: dosha, moment: moment, ink: ink, style: isOn ? .chosen : .unchosen, size: 15)
    }
    .buttonStyle(.plain)
    .accessibilityLabel("\(dosha.name) \(moment)")
    .accessibilityAddTraits(isOn ? .isSelected : [])
  }

  private func modeLink(_ target: ClockMode, _ label: Text) -> some View {
    let isOn = currentMode == target
    return Button {
      withAnimation(.easeInOut(duration: 0.5)) {
        mode = target
        selected = nil
        depth = 0
        isShowingPersonal = false
      }
    } label: {
      label
        .foregroundStyle(ink.opacity(isOn ? (isInline ? 0.8 : 0.75) : 0.5))
        .opacity(isOn ? 1 : (isInline ? 0.5 : 0.75))
        // The view in use carries a fine solid line; the other a dotted one, inviting a tap.
        .overlay(alignment: .bottom) {
          Line()
            .stroke(style: StrokeStyle(lineWidth: isOn ? 1 : 0.8, dash: isOn ? [] : [1.5, 2.5]))
            .frame(height: 1)
            .offset(y: 3)
            .foregroundStyle(ink.opacity(isOn ? 0.5 : 0.35))
        }
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(target == .day ? "Day" : "Year")
    .accessibilityAddTraits(isOn ? .isSelected : [])
  }

  /// How the tapped hours or season meet the person's own dosha (or doshas), opened on request.
  /// Before the evaluation, a quiet note that this becomes personal once the dosha is known.
  @ViewBuilder
  private var personal: some View {
    let around: Dosha = { if case .dosha(let d) = shown { return d } else if case .season(let item) = shown { return item.dosha } else { return now } }()
    let when: String = { if case .season = shown { return "this season" } else { return "these hours" } }()
    if let doshas = constitution?.dominant, !doshas.isEmpty {
      VStack(alignment: .leading, spacing: 14) {
        Button {
          withAnimation(.easeInOut(duration: 0.4)) { isShowingPersonal.toggle() }
        } label: {
          HStack(spacing: 8) {
            HStack(spacing: -5) {
              ForEach(doshas) { dosha in
                Circle().fill(dosha.color).frame(width: 13, height: 13).blur(radius: 2)
              }
            }
            Text("How this \(when == "this season" ? "season" : "time of day") impacts your dosha")
              .font(.fraunces(isInline ? 16 : 15, .italic, relativeTo: .callout))
              .foregroundStyle(ink.opacity(0.75))
              .overlay(alignment: .bottom) {
                Line()
                  .stroke(style: StrokeStyle(lineWidth: 0.8, dash: [1.5, 2.5]))
                  .frame(height: 1)
                  .offset(y: 3)
                  .foregroundStyle(ink.opacity(0.4))
              }
            if !isInline {
              Image(systemName: isShowingPersonal ? "chevron.up" : "chevron.down")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(ink.opacity(0.45))
            }
          }
          .contentShape(.rect)
        }
        .buttonStyle(.plain)

        if isShowingPersonal {
          Text(doshas.map { LearnTopic.meeting(around, with: $0, during: when) }.joined(separator: "\n\n"))
            .font(.manrope(14, relativeTo: .subheadline))
            .foregroundStyle(ink)
            .lineSpacing(6)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, 14)
            .overlay(alignment: .leading) {
              Capsule().fill(doshas[0].color.opacity(0.8)).frame(width: 2)
            }
            .transition(.opacity.combined(with: .offset(y: 6)))
        }
      }
    } else {
      Text("Once you know your dosha, you can see how \(when == "this season" ? "this season meets" : "these hours meet") your own nature.")
        .font(.fraunces(14, .italic, relativeTo: .footnote))
        .foregroundStyle(ink.opacity(0.55))
        .fixedSize(horizontal: false, vertical: true)
    }
  }

  /// About the tapped part: a dosha's hours and how they feel, or why a season carries its dosha.
  @ViewBuilder
  private var detail: some View {
    switch shown {
    case .dosha(let dosha):
      VStack(alignment: .leading, spacing: 8) {
        if isInline {
          // In Today's voice: the hours as a quiet line, then how they feel as the invitation.
          Text(dosha.shortHours(atNight: isNight))
            .font(TodayType.detail)
            .foregroundStyle(ink.opacity(0.55))
          // How this meets your dosha, just beneath the time or season it's about.
          personal
            .padding(.top, 4)
            .padding(.bottom, 10)
          // The words run the full width, with a soft plus resting after the last one.
          invitationWithPlus(dosha.hoursFeel)
        } else {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
          Text("\(dosha.name) time")
            .font(.fraunces(19, .medium, relativeTo: .headline))
            .foregroundStyle(dosha.deepColor)
          Text(dosha == now ? "now · \(dosha.hours(atNight: isNight))" : dosha.hours(atNight: isNight))
            .font(TodayType.detail)
            .foregroundStyle(ink.opacity(0.55))
        }
        Text(dosha.hoursFeel)
          .font(.fraunces(15, .italic, relativeTo: .callout))
          .foregroundStyle(ink.opacity(0.8))
          .fixedSize(horizontal: false, vertical: true)
        }
      }
    case .season(let item):
      VStack(alignment: .leading, spacing: 8) {
        if isInline {
          // In Today's voice: the hours as a quiet line, then how they feel as the invitation.
          Text(item.name)
            .font(TodayType.detail)
            .foregroundStyle(ink.opacity(0.55))
          // How this meets your dosha, just beneath the time or season it's about.
          personal
            .padding(.top, 4)
            .padding(.bottom, 10)
          // The words run the full width, with a soft plus resting after the last one.
          invitationWithPlus(item.why)
        } else {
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
}

/// A day dial: twenty-four hours around a circle, noon at the top and midnight at the bottom, so the
/// sun rises on the left and sets on the right as it does in the sky. A soft band names the morning,
/// afternoon and evening; inside, each dosha's hours are washed in its colour, twice a day. Around it,
/// a ring of the seasons. A small sun or moon marks now, with a mark for today on the season ring.
struct ClockFace: View {
  var hour: Double
  var now: Dosha
  /// The person's own doshas, shown at the centre: you, within the day.
  var yours: [Dosha] = []
  /// How solid the dial is: lighter on Today's sky, so the sky shows through.
  var dialOpacity: Double = 0.55
  var selected: ClockPart
  var ink: Color
  var onSelect: (ClockPart) -> Void

  /// An hour of the day as an angle on screen: noon at the top, midnight at the bottom.
  private static func angle(hour: Double) -> Angle {
    .degrees(hour / 24 * 360 + 90)
  }

  private static func point(_ angle: Angle, _ radius: CGFloat, _ center: CGPoint) -> CGPoint {
    CGPoint(x: center.x + radius * cos(angle.radians), y: center.y + radius * sin(angle.radians))
  }

  /// Text set along a ring, upright on every side.
  private static func upright(_ angle: Angle) -> Angle {
    let degrees = (angle.degrees.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
    return angle + .degrees(degrees > 0 && degrees < 180 ? -90 : 90)
  }

  /// The parts of the day, in hours: morning from 4, afternoon from noon, evening from 5.
  private static let parts: [(String, Double, Double)] = [
    ("Morning", 4, 12), ("Afternoon", 12, 17), ("Evening", 17, 28),
  ]

  /// The sky's colour at each hour, for the band around the day.
  static let skyStops: [Gradient.Stop] = [
    .init(color: Color(red: 0.55, green: 0.57, blue: 0.74), location: 0),
    .init(color: Color(red: 0.70, green: 0.66, blue: 0.80), location: 4 / 24),
    // Morning: soft rose and blush.
    .init(color: Color(red: 0.97, green: 0.72, blue: 0.74), location: 6 / 24),
    .init(color: Color(red: 0.99, green: 0.82, blue: 0.80), location: 9 / 24),
    // Midday: bright, pale light.
    .init(color: Color(red: 1.00, green: 0.93, blue: 0.70), location: 12 / 24),
    // Afternoon: deep, warm amber.
    .init(color: Color(red: 0.98, green: 0.76, blue: 0.42), location: 15 / 24),
    .init(color: Color(red: 0.95, green: 0.62, blue: 0.48), location: 17.5 / 24),
    .init(color: Color(red: 0.76, green: 0.66, blue: 0.82), location: 20 / 24),
    .init(color: Color(red: 0.55, green: 0.57, blue: 0.74), location: 1),
  ]

  /// Each dosha's hours, twice a day.
  private static let windows: [(Dosha, Double)] = [
    (.vata, 2), (.kapha, 6), (.pitta, 10), (.vata, 14), (.kapha, 18), (.pitta, 22),
  ]

  private var isNight: Bool { hour < 6 || hour >= 18 }

  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var hasAppeared = false

  /// Whether now falls within the four hours from a start.
  private func isNow(_ start: Double) -> Bool {
    hour >= start && hour < start + 4 || hour + 24 >= start && hour + 24 < start + 4
  }

  var body: some View {
    GeometryReader { proxy in
      let size = min(proxy.size.width, proxy.size.height)
      let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
      let face = size * 0.48
      let band = face * 0.84
      let inner = face * 0.26

      ZStack {
        // The dial.
        Circle()
          .fill(Color.white.opacity(dialOpacity))
          .frame(width: face * 2, height: face * 2)
          .position(center)

        // A soft glow behind the hours we're in, breathing slowly.
        if let current = Self.windows.first(where: { isNow($0.1) }) {
          NowGlow(start: Self.angle(hour: current.1), sweep: .degrees(60), inner: inner, outer: face, color: current.0.color)
        }

        // Each dosha's hours, softly blended: now and the tapped one in colour, the rest pale.
        ForEach(Array(Self.windows.enumerated()), id: \.offset) { _, window in
          let (dosha, start) = window
          // A tapped dosha lights both its windows; until then only the hours we're in stand out.
          let isSelected = selected == .dosha(dosha) && dosha != now
          let isNow = isNow(start)
          Wedge(start: Self.angle(hour: start), sweep: .degrees(60), inner: inner, outer: band)
            .fill(dosha.color.opacity(isSelected ? 0.6 : isNow ? 0.55 : 0.14))
            .blur(radius: 5)
          Text(dosha.name)
            .font(.fraunces(11, .italic, relativeTo: .caption2))
            .foregroundStyle(dosha.deepColor.opacity(isSelected || isNow ? 0.95 : 0.45))
            .position(Self.point(Self.angle(hour: start + 2), (inner + band) / 2, center))
        }

        // The band carries the sky's own colours round the day: night blue, dawn peach, bright
        // midday, a warm afternoon and dusky evening. Morning, afternoon and evening sit within it.
        Circle()
          .stroke(
            AngularGradient(stops: Self.skyStops, center: .center,
                            startAngle: Self.angle(hour: 0), endAngle: Self.angle(hour: 0) + .degrees(360)),
            lineWidth: face - band
          )
          .frame(width: face + band, height: face + band)
          .opacity(0.7)
          .position(center)
        // The hours we're in glow out into the band, so now reads as one soft light.
        if let current = Self.windows.first(where: { isNow($0.1) }) {
          NowGlow(start: Self.angle(hour: current.1), sweep: .degrees(60), inner: band * 0.7, outer: face, color: current.0.color, strength: 0.55)
        }
        // Morning, afternoon and evening follow the curve of the band, stepping aside for the sun.
        ForEach(Self.parts, id: \.0) { name, from, to in
          let isNow = hour >= from && hour < to || hour + 24 >= from && hour + 24 < to
          let centre = (from + to) / 2
          let nudge = isNow && abs(hour - centre) < 1.3 ? (hour < centre ? 1.4 : -1.4) : 0
          CurvedText(text: name, fontName: isNow ? "Fraunces-SemiBold" : "Fraunces-Regular", size: 12,
                     radius: (band + face) / 2, center: center, angle: Self.angle(hour: centre + nudge),
                     color: ink.opacity(isNow ? 0.95 : 0.6))
        }

        // A quiet centre: a soft wash with a small sun or moon.
        Circle()
          .fill(RadialGradient(colors: [Color.white.opacity(0.9), now.color.opacity(0.25)], center: .center, startRadius: 0, endRadius: inner))
          .frame(width: inner * 2, height: inner * 2)
          .position(center)
        YourOrbs(doshas: yours, fallback: isNight ? "moon" : "sun.max", ink: ink)
          .position(center)

        // Now: a small sun or moon on the band, gliding into place as the clock opens.
        RingMarker(degrees: Self.angle(hour: hasAppeared ? hour : hour - 3).degrees, radius: (band + face) / 2,
                   center: center, color: ringColor(Self.skyStops, at: hour / 24))
      }
      .onAppear {
        if reduceMotion { hasAppeared = true } else {
          withAnimation(.easeOut(duration: 1.6).delay(0.2)) { hasAppeared = true }
        }
      }
      .contentShape(.rect)
      .onTapGesture { location in
        let dx = location.x - center.x
        let dy = location.y - center.y
        let distance = hypot(dx, dy)
        var degrees = atan2(dy, dx) * 180 / .pi
        if degrees < 0 { degrees += 360 }
        if distance > face + 2 {
          return
        } else if distance > inner * 0.5 {
          // Back to an hour of the day, then its dosha.
          var tapped = (degrees - 90) / 360 * 24
          if tapped < 0 { tapped += 24 }
          onSelect(.dosha(Dosha.at(hour: tapped)))
        }
      }
    }
    .accessibilityElement()
    .accessibilityLabel("The Ayurvedic day. Now is \(now.name) time.")
  }
}

/// The year as a dial: midsummer at the top and midwinter at the bottom, each season washed in its
/// dosha's colour, the months around the edge, and a small sun marking today. Tap a season to learn
/// about it.
struct YearFace: View {
  /// Where today falls around the year, in months from January.
  var yearPosition: Double
  var season: Season
  /// The person's own doshas, shown at the centre: you, within the year.
  var yours: [Dosha] = []
  /// How solid the dial is: lighter on Today's sky, so the sky shows through.
  var dialOpacity: Double = 0.55
  var selected: ClockPart
  var ink: Color
  var onSelect: (ClockPart) -> Void

  private static func angle(month: Double) -> Angle {
    .degrees((month - 6.5) / 12 * 360 - 90)
  }

  private static func point(_ angle: Angle, _ radius: CGFloat, _ center: CGPoint) -> CGPoint {
    CGPoint(x: center.x + radius * cos(angle.radians), y: center.y + radius * sin(angle.radians))
  }

  private static let seasons: [(Season, Double, Double)] = [
    (.spring, 2, 5), (.summer, 5, 8), (.autumn, 8, 11), (.winter, 11, 14),
  ]

  /// The seasons' colours round the year, from January.
  static let seasonStops: [Gradient.Stop] = [
    .init(color: Color(red: 0.72, green: 0.80, blue: 0.90), location: 0),
    .init(color: Color(red: 0.76, green: 0.87, blue: 0.72), location: 3.5 / 12),
    .init(color: Color(red: 0.99, green: 0.86, blue: 0.58), location: 6.5 / 12),
    .init(color: Color(red: 0.91, green: 0.68, blue: 0.55), location: 9.5 / 12),
    .init(color: Color(red: 0.72, green: 0.80, blue: 0.90), location: 1),
  ]

  /// A small sign for each season, for the centre of the dial.
  private static func sign(for season: Season) -> String {
    switch season {
    case .spring: "camera.macro"
    case .summer: "sun.max"
    case .autumn: "leaf"
    case .winter: "snowflake"
    }
  }

  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var hasAppeared = false

  var body: some View {
    GeometryReader { proxy in
      let size = min(proxy.size.width, proxy.size.height)
      let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
      let face = size * 0.48
      let band = face * 0.84
      let inner = face * 0.22

      ZStack {
        Circle()
          .fill(Color.white.opacity(dialOpacity))
          .frame(width: face * 2, height: face * 2)
          .position(center)

        // A soft glow behind the season we're in, breathing slowly.
        if let current = Self.seasons.first(where: { $0.0 == season }) {
          NowGlow(start: Self.angle(month: current.1), sweep: .degrees(90), inner: inner, outer: face, color: season.dosha.color)
        }

        // Each season, softly blended in its dosha's colour: today's and the tapped one in colour.
        ForEach(Self.seasons, id: \.0) { item, from, to in
          let isNow = item == season
          let isSelected = selected == .season(item)
          Wedge(start: Self.angle(month: from), sweep: .degrees(90), inner: inner, outer: band)
            .fill(item.dosha.color.opacity(isSelected ? 0.6 : isNow ? 0.55 : 0.14))
            .blur(radius: 5)
          Text(item.dosha.name)
            .font(.fraunces(12, .italic, relativeTo: .caption))
            .foregroundStyle(item.dosha.deepColor.opacity(isNow || isSelected ? 0.95 : 0.45))
            .position(Self.point(Self.angle(month: (from + to) / 2), (inner + band) / 2 + 4, center))
        }

        // The band carries the seasons' own colours round the year: winter blue, spring green,
        // summer gold and autumn russet.
        Circle()
          .stroke(
            AngularGradient(stops: Self.seasonStops, center: .center,
                            startAngle: Self.angle(month: 0), endAngle: Self.angle(month: 0) + .degrees(360)),
            lineWidth: face - band
          )
          .frame(width: face + band, height: face + band)
          .opacity(0.7)
          .position(center)

        // The season we're in glows out into the band.
        if let current = Self.seasons.first(where: { $0.0 == season }) {
          NowGlow(start: Self.angle(month: current.1), sweep: .degrees(90), inner: band * 0.7, outer: face, color: season.dosha.color, strength: 0.55)
        }
        // The seasons' names follow the curve of the band, stepping aside for today's mark.
        ForEach(Self.seasons, id: \.0) { item, from, to in
          let isNow = item == season
          let isSelected = selected == .season(item)
          let centre = (from + to) / 2
          let nudge = isNow && abs(yearPosition - centre) < 0.8 ? (yearPosition < centre ? 0.8 : -0.8) : 0
          CurvedText(text: item.name, fontName: isNow || isSelected ? "Fraunces-SemiBold" : "Fraunces-Regular", size: 12,
                     radius: (band + face) / 2, center: center, angle: Self.angle(month: centre + nudge),
                     color: ink.opacity(isNow || isSelected ? 0.95 : 0.6))
        }

        // A quiet centre: a soft wash with the season's sign.
        Circle()
          .fill(RadialGradient(colors: [Color.white.opacity(0.9), season.dosha.color.opacity(0.25)], center: .center, startRadius: 0, endRadius: inner))
          .frame(width: inner * 2, height: inner * 2)
          .position(center)
        YourOrbs(doshas: yours, fallback: Self.sign(for: season), ink: ink)
          .position(center)

        // Today: a small sun on the band, gliding into place as the clock opens.
        RingMarker(degrees: Self.angle(month: hasAppeared ? yearPosition : yearPosition - 1.5).degrees,
                   radius: (band + face) / 2, center: center, color: ringColor(Self.seasonStops, at: yearPosition / 12))
      }
      .onAppear {
        if reduceMotion { hasAppeared = true } else {
          withAnimation(.easeOut(duration: 1.6).delay(0.2)) { hasAppeared = true }
        }
      }
      .contentShape(.rect)
      .onTapGesture { location in
        let dx = location.x - center.x
        let dy = location.y - center.y
        guard hypot(dx, dy) > inner * 0.5, hypot(dx, dy) < face + 4 else { return }
        var fromTop = atan2(dy, dx) * 180 / .pi + 90
        if fromTop < 0 { fromTop += 360 }
        var month = fromTop / 30 + 6.5
        if month >= 12 { month -= 12 }
        let item = Self.seasons.first { month >= $0.1 && month < $0.2 || month + 12 >= $0.1 && month + 12 < $0.2 }?.0 ?? .winter
        onSelect(.season(item))
      }
    }
    .accessibilityElement()
    .accessibilityLabel("The Ayurvedic year. Now is \(season.name), \(season.dosha.name) season.")
  }
}

/// Text set along a circle, each letter turned to follow the curve. Above the centre it reads
/// clockwise; below, anticlockwise, so it's always upright.
struct CurvedText: View {
  var text: String
  var fontName: String
  var size: CGFloat
  var radius: CGFloat
  var center: CGPoint
  /// Where the middle of the text sits, as an angle on screen.
  var angle: Angle
  var color: Color
  var tracking: CGFloat = 0.6

  var body: some View {
    let scaled = size * LayoutScale.factor
    let font = UIFont(name: fontName, size: scaled) ?? .systemFont(ofSize: scaled)
    let letters = text.map { String($0) }
    let widths = letters.map { ($0 as NSString).size(withAttributes: [.font: font]).width + tracking }
    let total = widths.reduce(0, +)
    let degrees = (angle.degrees.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
    let below = degrees > 0 && degrees < 180
    let direction: Double = below ? -1 : 1
    let start = angle.radians - direction * Double(total / radius) / 2

    ZStack {
      ForEach(Array(letters.enumerated()), id: \.offset) { index, letter in
        let before = widths[..<index].reduce(0, +)
        let theta = start + direction * Double((before + widths[index] / 2) / radius)
        Text(letter)
          .font(.custom(fontName, size: scaled))
          .foregroundStyle(color)
          .rotationEffect(.radians(theta + direction * .pi / 2))
          .position(x: center.x + radius * cos(theta), y: center.y + radius * sin(theta))
      }
    }
    .accessibilityElement()
    .accessibilityLabel(text)
  }
}

/// The person's dosha (or doshas) as soft orbs at the centre of the clock, breathing gently, so the
/// clock reads as you, at the centre of time. Before the evaluation, a quiet sign instead.
private struct YourOrbs: View {
  var doshas: [Dosha]
  var fallback: String
  var ink: Color

  var body: some View {
    if doshas.isEmpty {
      Image(systemName: fallback)
        .font(.system(size: 16, weight: .light))
        .foregroundStyle(ink.opacity(0.5))
    } else {
      HStack(spacing: -12) {
        ForEach(Array(doshas.enumerated()), id: \.offset) { index, dosha in
          BreathingOrb(color: dosha.color.opacity(0.85), seed: Double(index))
            .frame(width: 26, height: 26)
        }
      }
      .accessibilityLabel("You: \(doshas.map(\.name).joined(separator: " and "))")
    }
  }
}

/// A soft glow behind the part of the clock we're in, breathing slowly.
private struct NowGlow: View {
  var start: Angle
  var sweep: Angle
  var inner: CGFloat
  var outer: CGFloat
  var color: Color
  /// How strongly it glows, from 0 to 1.
  var strength: Double = 1

  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    TimelineView(.animation(paused: reduceMotion)) { context in
      let breath = reduceMotion ? 0.5 : (sin(context.date.timeIntervalSinceReferenceDate * 0.9) + 1) / 2
      Wedge(start: start, sweep: sweep, inner: inner * 0.8, outer: outer)
        .fill(color.opacity((0.35 + 0.25 * breath) * strength))
        .blur(radius: 12 + 5 * breath)
    }
    .allowsHitTesting(false)
  }
}

/// A small sun or moon resting on a ring, gliding along the curve when its angle changes.
/// The band's colour at a point around it (0 to 1), so the now mark can wear the ring's own colour.
private func ringColor(_ stops: [Gradient.Stop], at location: Double) -> Color {
  let location = min(max(location, 0), 1)
  guard let after = stops.firstIndex(where: { $0.location >= location }), after > 0 else { return stops.first?.color ?? .white }
  let from = stops[after - 1], to = stops[after]
  let span = max(to.location - from.location, 0.0001)
  return from.color.mix(with: to.color, by: (location - from.location) / span)
}

private struct RingMarker: View, Animatable {
  var degrees: Double
  var radius: CGFloat
  var center: CGPoint
  /// The ring's colour where the mark rests.
  var color: Color

  var animatableData: Double {
    get { degrees }
    set { degrees = newValue }
  }

  var body: some View {
    let a = degrees * .pi / 180
    // The ring's own colour, with only a whisper of light around it.
    Circle()
      .fill(color)
      .frame(width: 14, height: 14)
      .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 0.8))
      .shadow(color: color.opacity(0.7), radius: 5)
      .position(x: center.x + radius * cos(a), y: center.y + radius * sin(a))
      .allowsHitTesting(false)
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

/// The day (or the year) as one soft arc of light, echoing the sun's path on Today: the dosha colours
/// flow along it as a single blurred band, its glow fading inward as one form, the night continuing
/// as a faint dotted line, and now marked only by a brighter bloom. Tap the arc to read about that part.
struct RhythmArc: View {
  enum Cycle { case day, year }
  var cycle: Cycle
  /// Hours from midnight for the day; months from January for the year.
  var position: Double
  var ink: Color
  /// Now in words, resting just inside the arc beside the bloom: "Morning · Kapha", "Autumn · Vata".
  var label: Text
  var onSelect: (ClockPart) -> Void

  /// Noon (or midsummer) at the top, sunrise on the left and sunset on the right, as in the sky.
  private func angle(_ value: Double) -> Angle {
    cycle == .day ? .degrees(value / 24 * 360 + 90) : .degrees((value - 6.5) / 12 * 360 - 90)
  }

  /// The doshas round the day, each blending into the next: Kapha, Pitta, then Vata, twice over.
  private static let doshaStops: [Gradient.Stop] = [
    .init(color: Dosha.pitta.color, location: 0),
    .init(color: Dosha.vata.color, location: 4 / 24),
    .init(color: Dosha.kapha.color, location: 8 / 24),
    .init(color: Dosha.pitta.color, location: 12 / 24),
    .init(color: Dosha.vata.color, location: 16 / 24),
    .init(color: Dosha.kapha.color, location: 20 / 24),
    .init(color: Dosha.pitta.color, location: 1),
  ]

  /// The year in its doshas' colours, each season's colour at its middle month.
  private static let seasonDoshaStops: [Gradient.Stop] = [
    .init(color: Season.winter.dosha.color, location: 0),
    .init(color: Season.winter.dosha.color, location: 0.5 / 12),
    .init(color: Season.spring.dosha.color, location: 3.5 / 12),
    .init(color: Season.summer.dosha.color, location: 6.5 / 12),
    .init(color: Season.autumn.dosha.color, location: 9.5 / 12),
    .init(color: Season.winter.dosha.color, location: 1),
  ]

  private var stops: [Gradient.Stop] { cycle == .day ? Self.doshaStops : Self.seasonDoshaStops }

  /// Small signs around the outside: four for the day, four for the seasons.
  /// Each sits at its place on the cycle, in the colour of the dosha that rules it.
  private var marks: [(symbol: String, at: Double, color: Color)] {
    switch cycle {
    case .day:
      // Sunrise on the left, the sun at midday above, the sun lowering through the afternoon on the
      // right, and the moon at midnight below.
      [("sunrise", 6, Dosha.at(hour: 7).deepColor),
       ("sun.max", 12, Dosha.at(hour: 12).deepColor),
       ("sunset", 18, Dosha.at(hour: 17).deepColor),
       ("moon", 0, Dosha.at(hour: 0).deepColor)]
    case .year:
      [("snowflake", 0.5, Season.winter.dosha.deepColor),
       ("camera.macro", 3.5, Season.spring.dosha.deepColor),
       ("sun.max", 6.5, Season.summer.dosha.deepColor),
       ("leaf", 9.5, Season.autumn.dosha.deepColor)]
    }
  }
  private var length: Double { cycle == .day ? 24 : 12 }

  var body: some View {
    GeometryReader { proxy in
      let size = proxy.size
      let radius = min(size.width, size.height) / 2 - 48
      let center = CGPoint(x: size.width / 2, y: size.height / 2)
      let gradient = AngularGradient(stops: stops, center: .center,
                                     startAngle: angle(0), endAngle: angle(0) + .degrees(360))
      // The day's light runs sunrise to sunset; the year's runs from January to today.
      let lit = cycle == .day ? ArcShape(start: angle(6), end: angle(18), radius: radius)
                              : ArcShape(start: angle(0), end: angle(position), radius: radius)
      let nowAngle = angle(position)
      let nowColor = ringColor(stops, at: position / length)
      ZStack {
        // One soft form: a wide, faint glow reaching inward, a blurred band, and a fine line of light.
        lit.stroke(gradient, style: StrokeStyle(lineWidth: 70, lineCap: .round))
          .opacity(0.18).blur(radius: 26)
        lit.stroke(gradient, style: StrokeStyle(lineWidth: 22, lineCap: .round))
          .opacity(0.7).blur(radius: 10)
        lit.stroke(gradient, style: StrokeStyle(lineWidth: 3, lineCap: .round))
          .opacity(0.55).blur(radius: 1)
        // The night, or the months still to come, carry on as a faint dotted line.
        ArcShape(start: cycle == .day ? angle(18) : angle(position), end: cycle == .day ? angle(30) : angle(12), radius: radius)
          .stroke(ink.opacity(0.2), style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [1.5, 5]))
        // Now: only a brighter bloom of light on the arc.
        let point = CGPoint(x: center.x + radius * cos(nowAngle.radians), y: center.y + radius * sin(nowAngle.radians))
        Circle().fill(nowColor).frame(width: 34, height: 34).blur(radius: 10).position(point)
        Circle().fill(Color.white.opacity(0.7)).frame(width: 7, height: 7).blur(radius: 1.5).position(point)
        // The signs of the day or year, just outside the arc.
        ForEach(marks, id: \.symbol) { mark in
          let a = angle(mark.at)
          Image(systemName: mark.symbol)
            .font(.system(size: 13, weight: .light))
            .foregroundStyle(mark.color.opacity(0.6))
            .position(x: center.x + (radius + 30) * cos(a.radians), y: center.y + (radius + 30) * sin(a.radians))
            .accessibilityHidden(true)
        }
        // Now in words, just inside the arc beside the bloom.
        label
          .font(.manrope(12, .medium, relativeTo: .caption))
          .foregroundStyle(ink.opacity(0.6))
          .fixedSize()
          .position(x: center.x + radius * 0.36 * cos(nowAngle.radians),
                    y: center.y + radius * 0.36 * sin(nowAngle.radians))
      }
      .contentShape(.rect)
      .onTapGesture { location in
        let degrees = atan2(location.y - center.y, location.x - center.x) * 180 / .pi
        if cycle == .day {
          let hour = ((degrees - 90) / 360 * 24).truncatingRemainder(dividingBy: 24)
          onSelect(.dosha(Dosha.at(hour: hour < 0 ? hour + 24 : hour)))
        } else {
          var month = (degrees + 90) / 360 * 12 + 6.5
          month = month.truncatingRemainder(dividingBy: 12)
          if month < 0 { month += 12 }
          let season: Season = switch month {
          case 2..<5: .spring
          case 5..<8: .summer
          case 8..<11: .autumn
          default: .winter
          }
          onSelect(.season(season))
        }
      }
    }
    .accessibilityElement()
    .accessibilityLabel(cycle == .day ? "The day's rhythm" : "The year's rhythm")
  }
}

/// An open arc around the centre of its frame.
private struct ArcShape: Shape {
  var start: Angle
  var end: Angle
  var radius: CGFloat

  func path(in rect: CGRect) -> Path {
    var path = Path()
    path.addArc(center: CGPoint(x: rect.midX, y: rect.midY), radius: radius, startAngle: start, endAngle: end, clockwise: false)
    return path
  }
}
