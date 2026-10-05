import SwiftUI

/// The daily home: the sun (or moon) on its path across today's sky, one gentle invitation for this hour,
/// and — once your dosha is known — a quick check-in of how your energy feels.
/// Text sits directly on the sky, in one serif voice and the hour's own colours.
struct TodayView: View {
  var onDiscover: () -> Void
  var onReflect: () -> Void
  var onSettings: () -> Void = {}
  /// Opens the person's dosha (its lotus), or the evaluation if they haven't one yet.
  var onSeeDosha: () -> Void = {}

  @Environment(ReflectionStore.self) private var store
  @Environment(TuningSettings.self) private var settings
  @State private var now = Date.now
  @State private var learning: LearnTopic?
  @State private var peeking: String?

  private var phase: DayPhase { DayPhase(rawValue: settings.phaseOverride) ?? .at(now) }
  private var season: Season { Season(rawValue: settings.seasonOverride) ?? .at(now) }

  /// The hour of the day, from 0 to 24, used to place the sun on its path.
  private var hour: Double {
    if settings.phaseOverride >= 0 { return phase.representativeHour }
    let parts = Calendar.current.dateComponents([.hour, .minute], from: now)
    return Double(parts.hour ?? 12) + Double(parts.minute ?? 0) / 60
  }

  /// The hour's text colour, deepened for reading.
  private var ink: Color { phase.ink.mix(with: Palette.ink, by: 0.4) }

  var body: some View {
    ZStack(alignment: .top) {
      ScrollView {
        VStack(alignment: .leading, spacing: 0) {
          header
            .padding(.bottom, 28)
          if let constitution = store.constitution, let dosha = constitution.dominant.first {
            moment(constitution, lead: dosha)
              .padding(.bottom, 44)
            EnergyCheckIn(phase: phase, season: season, ink: ink, onReflect: onReflect)
              .skyObstacle()
          } else {
            VStack(alignment: .leading, spacing: 16) {
              HStack(spacing: 4) {
                Text("Now:")
                learnLink("\(phase.dosha.name) time", topic: .time(phase, nil))
              }
              .font(.manrope(14, .medium, relativeTo: .subheadline))
              .foregroundStyle(ink.opacity(0.8))
              invitation
            }
            .padding(.bottom, 44)
            discover
              .skyObstacle()
          }
        }
        .padding(.horizontal, 26)
        .padding(.bottom, 28)
      }
      .scrollBounceBehavior(.basedOnSize)
    }
    .overlay(alignment: .topTrailing) {
      // Testing tools: preview any dosha, time of day or season.
      SettingsButton(action: onSettings, color: ink.opacity(0.55))
    }
    .sheet(item: $learning) { topic in
      LayeredInfoSheet(topic: topic, link: seeDoshaLink)
        .presentationDetents([.medium, .large])
        .presentationBackground(Palette.cream)
    }
    .animation(.easeInOut(duration: 0.8), value: phase)
    .animation(.easeInOut(duration: 0.8), value: season)
    .task {
      // Keep the sky in step with the clock.
      while !Task.isCancelled {
        try? await Task.sleep(for: .seconds(60))
        now = .now
      }
    }
  }

  // MARK: Header

  /// The sun on today's arc, with the name of the hour and the season quietly beneath it.
  private var header: some View {
    ZStack(alignment: .bottomLeading) {
      SunPath(phase: phase, hour: hour)
        .padding(.horizontal, -26)
      VStack(alignment: .leading, spacing: 4) {
        Text(phase.name)
          .font(.fraunces(30, .regular, relativeTo: .title))
          .foregroundStyle(phase.ink.opacity(0.75))
        HStack(spacing: 5) {
          Text(season.name)
          Text("·")
          learnLink("\(season.dosha.name) season", topic: .season(season))
        }
        .font(.manrope(13, .medium, relativeTo: .footnote))
        .foregroundStyle(ink.opacity(0.65))
      }
      .skyObstacle()
    }
    .frame(height: LayoutScale.of(318))
  }

  /// Words that open a little more to learn, marked by a soft dotted underline.
  /// How far a peek floats above its link: high enough to clear the header text.
  private func peekLift(for topic: LearnTopic) -> CGFloat {
    if case .season = topic { return -108 }
    return -156
  }

  /// The onward link from a learn sheet: to your own dosha's lotus, or to discovering it.
  private var seeDoshaLink: (title: String, action: () -> Void) {
    let title = store.dosha.map { "See your \($0.name) qualities" } ?? "Discover your dosha"
    return (title, {
      learning = nil
      Task {
        try? await Task.sleep(for: .milliseconds(350))
        onSeeDosha()
      }
    })
  }

  /// Tap to open the layers; hold for a one-line peek that floats just above the words.
  private func learnLink(_ title: String, topic: LearnTopic) -> some View {
    Button {
      // A release right after a peek shouldn't also open the sheet.
      if peeking == topic.id { return }
      learning = topic
    } label: {
      Text(title)
        .overlay(alignment: .bottom) {
          Line()
            .stroke(style: StrokeStyle(lineWidth: 0.8, dash: [1.5, 2.5]))
            .frame(height: 1)
            .offset(y: 3)
            .opacity(0.6)
        }
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .simultaneousGesture(
      LongPressGesture(minimumDuration: 0.35).onEnded { _ in
        withAnimation(.easeOut(duration: 0.3)) { peeking = topic.id }
        Task {
          try? await Task.sleep(for: .seconds(3))
          if peeking == topic.id {
            withAnimation(.easeIn(duration: 0.4)) { peeking = nil }
          }
        }
      }
    )
      .overlay(alignment: .topLeading) {
        if peeking == topic.id {
          Text(topic.peek)
            .font(.fraunces(15, .italic, relativeTo: .callout))
            .foregroundStyle(ink)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
            .frame(width: 240, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial, in: .rect(cornerRadius: 14, style: .continuous))
            .background(topic.dosha.tint(0.2), in: .rect(cornerRadius: 14, style: .continuous))
            .shadow(color: Palette.ink.opacity(0.1), radius: 10, y: 4)
            // Floats up into the open sky, clear of the time of day and season.
            .offset(y: peekLift(for: topic))
            .transition(.opacity.combined(with: .offset(y: 4)))
            .allowsHitTesting(false)
        }
      }
      .zIndex(peeking == topic.id ? 1 : 0)
      .accessibilityAddTraits(.isButton)
      .accessibilityHint("Learn more. Touch and hold for a quick peek.")
  }

  // MARK: With a dosha

  /// One small line tying you to the hour, then the single invitation.
  private func moment(_ constitution: Constitution, lead: Dosha) -> some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack(spacing: 10) {
        HStack(spacing: -6) {
          ForEach(constitution.dominant) { dosha in
            Circle().fill(dosha.color).frame(width: 16, height: 16).blur(radius: 2.5)
          }
        }
        HStack(spacing: 4) {
          Text("\(constitution.title), in")
          learnLink("\(phase.dosha.name) time", topic: .time(phase, lead))
        }
        .font(.manrope(14, .medium, relativeTo: .subheadline))
        .foregroundStyle(ink.opacity(0.8))
      }
      invitation
    }
    .skyObstacle()
  }

  private var invitation: some View {
    Text(phase.invitation)
      .font(.fraunces(27, .regular, relativeTo: .title))
      .foregroundStyle(ink)
      .lineSpacing(4)
      .fixedSize(horizontal: false, vertical: true)
      .skyObstacle()
  }

  // MARK: Without a dosha

  private var discover: some View {
    Button(action: onDiscover) {
      VStack(alignment: .leading, spacing: 14) {
        HStack(spacing: -24) {
          ForEach(Dosha.allCases) { dosha in
            ZStack {
              Circle()
                .fill(dosha.color.opacity(0.7))
                .frame(width: 92, height: 92)
                .blur(radius: 12)
              Text(dosha.name)
                .font(.fraunces(16, relativeTo: .headline))
                .foregroundStyle(dosha.deepColor)
            }
          }
        }
        HStack(spacing: 8) {
          Text("Discover your dosha")
            .font(.fraunces(22, .regular, relativeTo: .title3))
          Image(systemName: "arrow.right")
            .font(.system(size: 16, weight: .light))
        }
        .foregroundStyle(ink)
      }
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityLabel("Discover your dosha")
  }
}

/// Today's arc across the sky, with the sun (or at night the moon) resting where it is right now.
/// Near sunrise and sunset it sits low and partly off the edge of the screen.
struct SunPath: View {
  var phase: DayPhase
  var hour: Double

  /// How far along today's arc the sun or moon has travelled, from 0 to 1.
  private var progress: Double {
    let value: Double
    if phase.isMoon {
      value = (hour >= 19.5 ? hour - 19.5 : hour + 4.5) / 10
    } else {
      value = (hour - 5.5) / 14
    }
    return min(max(value, 0.03), 0.97)
  }

  var body: some View {
    GeometryReader { proxy in
      let w = proxy.size.width
      let h = proxy.size.height
      let start = CGPoint(x: -70, y: h * 0.9)
      let control = CGPoint(x: w / 2, y: -h * 0.42)
      let end = CGPoint(x: w + 70, y: h * 0.9)
      let point = Self.curve(progress, start, control, end)
      ZStack {
        Path { path in
          path.move(to: start)
          path.addQuadCurve(to: end, control: control)
        }
        .stroke(phase.ink.opacity(0.28), style: StrokeStyle(lineWidth: 0.8, dash: [2, 5]))

        SkyOrb(phase: phase, diameter: LayoutScale.of(200))
          .position(point)
      }
    }
    .allowsHitTesting(false)
    .accessibilityHidden(true)
  }

  /// A point along a quadratic curve.
  private static func curve(_ t: Double, _ a: CGPoint, _ c: CGPoint, _ b: CGPoint) -> CGPoint {
    let u = 1 - t
    let x = u * u * a.x + 2 * t * u * c.x + t * t * b.x
    let y = u * u * a.y + 2 * t * u * c.y + t * t * b.y
    return CGPoint(x: x, y: y)
  }
}

/// Five soft orbs for how your energy feels; a choice leads gently into reflection.
struct EnergyCheckIn: View {
  var phase: DayPhase
  var season: Season
  var ink: Color
  var onReflect: () -> Void

  @Environment(ReflectionStore.self) private var store
  /// Each visit begins with the orbs unselected; a choice is still saved for the day.
  @State private var chosen: Energy?

  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      Text("How does your energy feel?")
        .font(.fraunces(22, .regular, relativeTo: .title3))
        .foregroundStyle(ink)
      HStack(spacing: 0) {
        ForEach(Energy.allCases) { energy in
          Button {
            withAnimation(.easeInOut(duration: 0.5)) {
              chosen = energy
              store.record(energy, phase: phase, season: season)
            }
          } label: {
            VStack(spacing: 10) {
              Circle()
                .fill(energy.color)
                .frame(width: 48, height: 48)
                .blur(radius: 5)
                .scaleEffect(chosen == energy ? 1.2 : 1)
              Text(energy.rawValue)
                .font(.manrope(12, chosen == energy ? .semibold : .regular, relativeTo: .caption))
                .foregroundStyle(chosen == energy ? ink : ink.opacity(0.6))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            }
            .opacity(chosen == nil || chosen == energy ? 1 : 0.45)
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
          }
          .buttonStyle(.plain)
          .accessibilityLabel(energy.name)
          .accessibilityAddTraits(chosen == energy ? .isSelected : [])
        }
      }
      if chosen != nil {
        HStack(spacing: 16) {
          Text("Noted.")
            .font(.fraunces(17, .italic, relativeTo: .callout))
            .foregroundStyle(ink.opacity(0.7))
          Button(action: onReflect) {
            Label("Reflect", systemImage: "arrow.right")
              .labelStyle(TrailingIconLabelStyle())
              .font(.manrope(15, .semibold, relativeTo: .subheadline))
              .foregroundStyle(ink)
          }
          .buttonStyle(.plain)
        }
        .transition(.opacity)
      }
    }
  }
}

/// Places a label's icon after its title, like an arrow pointing onward.
struct TrailingIconLabelStyle: LabelStyle {
  func makeBody(configuration: Configuration) -> some View {
    HStack(spacing: 6) {
      configuration.title
      configuration.icon
    }
  }
}

/// Collects the global frames of text and cards, so the season's particles can drift around them.
struct SkyObstacleKey: PreferenceKey {
  static var defaultValue: [CGRect] = []
  static func reduce(value: inout [CGRect], nextValue: () -> [CGRect]) {
    value.append(contentsOf: nextValue())
  }
}

extension View {
  /// Keeps the season's falling leaves, snow and petals from drifting over this view.
  func skyObstacle() -> some View {
    background {
      GeometryReader { proxy in
        Color.clear.preference(key: SkyObstacleKey.self, value: [proxy.frame(in: .global)])
      }
    }
  }
}

/// A straight horizontal line across its frame.
struct Line: Shape {
  func path(in rect: CGRect) -> Path {
    Path { path in
      path.move(to: CGPoint(x: rect.minX, y: rect.midY))
      path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
    }
  }
}

/// The sliders icon that opens Settings, in the same top-right spot on every home screen.
struct SettingsButton: View {
  var action: () -> Void
  var color: Color = Palette.accent

  var body: some View {
    Button("Settings", systemImage: "slider.horizontal.3", action: action)
      .labelStyle(.iconOnly)
      .font(.system(size: 17, weight: .regular))
      .foregroundStyle(color)
      .frame(width: 44, height: 44)
      .contentShape(.rect)
      .padding(.trailing, 14)
  }
}

/// The Today sky, kept in step with the clock (or the settings preview). It spans the whole screen,
/// behind the tab bar too, so the season can drift all the way down.
struct TodaySky: View {
  var obstacles: [CGRect]

  @Environment(TuningSettings.self) private var settings
  @State private var now = Date.now

  var body: some View {
    SeasonSky(
      phase: DayPhase(rawValue: settings.phaseOverride) ?? .at(now),
      season: Season(rawValue: settings.seasonOverride) ?? .at(now),
      obstacles: obstacles
    )
    .ignoresSafeArea()
    .task {
      while !Task.isCancelled {
        try? await Task.sleep(for: .seconds(60))
        now = .now
      }
    }
  }
}
