import SwiftUI

/// The daily home: the sun (or moon) on its path across today's sky, one gentle invitation for this hour,
/// and — once your dosha is known — a quick check-in of how your energy feels.
/// Text sits directly on the sky, in one serif voice and the hour's own colours.
struct TodayView: View {
  var onDiscover: () -> Void
  var onReflect: () -> Void
  var onSettings: () -> Void = {}
  /// Opens the person's dosha (its lotus), or the evaluation if they haven't one yet.

  @Environment(ReflectionStore.self) private var store
  @Environment(TuningSettings.self) private var settings
  @State private var now = Date.now
  /// The topic popped up over the page; held by the app so its overlay can cover the tab bar too.
  @Binding var learning: LearnTopic?
  /// Drives the gentle arrival: the sun rises into place, then the words fade in.
  @State private var hasArrived = false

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
          Group {
            if let constitution = store.constitution, let dosha = constitution.dominant.first {
              moment(constitution, lead: dosha)
                // The check-in gets its own quiet zone, set apart from the invitation.
                .padding(.bottom, 64)
              EnergyCheckIn(phase: phase, season: season, ink: ink, onReflect: onReflect)
                .skyObstacle()
            } else {
              VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 4) {
                  Text("Now:")
                  learnLink("\(phase.dosha.name) time", topic: .time(phase))
                }
                .font(TodayType.detail)
                .foregroundStyle(ink.opacity(0.75))
                invitation
              }
              .padding(.bottom, 44)
              discover
                .skyObstacle()
            }
          }
          .opacity(hasArrived ? 1 : 0)
          .offset(y: hasArrived ? 0 : 8)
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
    .onAppear {
      guard !hasArrived else { return }
      withAnimation(.easeOut(duration: 1.1).delay(0.5)) { hasArrived = true }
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
        // The sun rises gently into place as the page arrives.
        .opacity(hasArrived ? 0.9 : 0)
        .offset(y: hasArrived ? 0 : 36)
        .animation(.easeOut(duration: 1.6), value: hasArrived)
      VStack(alignment: .leading, spacing: 4) {
        Text(phase.name)
          .font(TodayType.phase)
          .foregroundStyle(phase.ink.opacity(0.75))
        HStack(spacing: 5) {
          Text(season.name)
          Text("·")
          learnLink("\(season.dosha.name) season", topic: .season(season))
        }
        .font(TodayType.detail)
        .foregroundStyle(ink.opacity(0.65))
      }
      .skyObstacle()
      .opacity(hasArrived ? 1 : 0)
      .animation(.easeOut(duration: 1).delay(0.3), value: hasArrived)
    }
    // A shorter sky lets the invitation sit nearer the middle of the screen, as the page's hero.
    .frame(height: LayoutScale.of(256))
  }

  /// Words that open a little more to learn, marked by a soft dotted underline. A tap pops up the layers.
  private func learnLink(_ title: String, topic: LearnTopic) -> some View {
    Button {
      withAnimation(.easeOut(duration: 0.3)) { learning = topic }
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
    .accessibilityHint("Learn more")
  }

  // MARK: With a dosha

  /// One small line tying you to the hour, then the single invitation.
  private func moment(_ constitution: Constitution, lead: Dosha) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack(spacing: 10) {
        HStack(spacing: -6) {
          ForEach(constitution.dominant) { dosha in
            Circle().fill(dosha.color).frame(width: 16, height: 16).blur(radius: 2.5)
          }
        }
        HStack(spacing: 4) {
          Text("\(constitution.title), in")
          learnLink("\(phase.dosha.name) time", topic: .time(phase))
        }
        .font(TodayType.detail)
        .foregroundStyle(ink.opacity(0.75))
      }
      invitation
    }
    .skyObstacle()
  }

  private var invitation: some View {
    Text(phase.invitation)
      .font(TodayType.invitation)
      .foregroundStyle(ink.opacity(0.88))
      .lineSpacing(7)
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

/// How are you feeling right now: one soft orb you slide along a spectrum from still to moving.
/// Its colour and word change as it moves; on release it glows, lifts, says "Noted", then settles
/// into a small chip beside the question, which can be tapped to change.
struct EnergyCheckIn: View {
  var phase: DayPhase
  var season: Season
  var ink: Color
  var onReflect: () -> Void

  @Environment(ReflectionStore.self) private var store
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  /// Where the orb sits along the spectrum, from 0 (quiet) to 1 (restless).
  @State private var position = 0.5
  @State private var isDragging = false
  @State private var chosen: Energy?
  /// After a choice is noted, the track folds away into a chip.
  @State private var isSettled = false
  @State private var isNoting = false

  private let energies = Energy.allCases

  private var hovered: Energy {
    energies[min(max(Int((position * Double(energies.count - 1)).rounded()), 0), energies.count - 1)]
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 18) {
      HStack(alignment: .center) {
        Text("How are you feeling right now?")
          .font(TodayType.question)
          .foregroundStyle(ink.opacity(0.9))
        Spacer()
        if isSettled, let chosen {
          Button {
            withAnimation(.easeInOut(duration: 0.5)) { isSettled = false }
          } label: {
            HStack(spacing: 6) {
              Circle().fill(chosen.color).frame(width: 12, height: 12).blur(radius: 1.5)
              Text(chosen.rawValue)
            }
            .font(TodayType.detail)
            .foregroundStyle(ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(chosen.color.opacity(0.35), in: .capsule)
          }
          .buttonStyle(.plain)
          .accessibilityLabel("Feeling \(chosen.rawValue). Change")
          .transition(.opacity.combined(with: .scale(scale: 0.8)))
        }
      }

      if !isSettled {
        spectrum
          .transition(.opacity)
      }

      if isNoting, let chosen {
        HStack(spacing: 14) {
          Text("Noted, feeling \(chosen.rawValue) this \(phase.name.lowercased()).")
            .font(.fraunces(16, .italic, relativeTo: .callout))
            .foregroundStyle(ink.opacity(0.75))
        }
        .transition(.opacity)
      } else if isSettled {
        Button(action: onReflect) {
          Label("Reflect", systemImage: "arrow.right")
            .labelStyle(TrailingIconLabelStyle())
            .font(TodayType.detail)
            .foregroundStyle(ink.opacity(0.8))
        }
        .buttonStyle(.plain)
        .transition(.opacity)
      }
    }
  }

  /// The soft gradient track, the orb that rides it, and the five words beneath.
  private var spectrum: some View {
    GeometryReader { proxy in
      let width = proxy.size.width
      let orb: CGFloat = 54
      let x = orb / 2 + (width - orb) * position
      ZStack(alignment: .topLeading) {
        Capsule()
          .fill(LinearGradient(colors: energies.map(\.color), startPoint: .leading, endPoint: .trailing))
          .frame(height: 6)
          .opacity(0.7)
          .offset(y: orb / 2 - 3)

        // The orb: its colour follows its place on the spectrum.
        BreathingOrb(color: color(at: position), seed: 0)
          .frame(width: orb, height: orb)
          .overlay {
            if chosen != nil && isNoting {
              Circle().fill(color(at: position).opacity(0.5)).blur(radius: 14).scaleEffect(1.5)
            }
          }
          .scaleEffect(isDragging ? 1.12 : (isNoting ? 1.15 : 1))
          .offset(x: x - orb / 2, y: isNoting ? -8 : 0)
          .allowsHitTesting(false)

        // The five words, the one under the orb a little stronger.
        ForEach(Array(energies.enumerated()), id: \.offset) { index, energy in
          let fx = orb / 2 + (width - orb) * Double(index) / Double(energies.count - 1)
          Text(energy.rawValue)
            .font(TodayType.detail)
            .fontWeight(hovered == energy && (isDragging || chosen != nil) ? .semibold : .regular)
            .foregroundStyle(ink.opacity(hovered == energy && (isDragging || chosen != nil) ? 0.9 : 0.45))
            .fixedSize()
            .position(x: fx, y: orb + 22)
        }
      }
      // Drag anywhere along the track (or tap a word) to move the orb there.
      .frame(width: width, height: 94, alignment: .topLeading)
      .contentShape(.rect)
      .gesture(
        DragGesture(minimumDistance: 0)
          .onChanged { value in
            isDragging = true
            isNoting = false
            position = min(max((value.location.x - orb / 2) / (width - orb), 0), 1)
          }
          .onEnded { _ in commit() }
      )
    }
    .frame(height: 94)
    .accessibilityElement()
    .accessibilityLabel("How are you feeling right now?")
    .accessibilityValue(chosen?.rawValue ?? "Not chosen")
    .accessibilityAdjustableAction { direction in
      let step = 1.0 / Double(energies.count - 1)
      position = min(max(position + (direction == .increment ? step : -step), 0), 1)
      commit()
    }
  }

  /// Snaps to the nearest word, saves it for today, glows and notes it, then folds into a chip.
  private func commit() {
    isDragging = false
    let energy = hovered
    withAnimation(.easeOut(duration: 0.4)) {
      position = Double(energies.firstIndex(of: energy) ?? 0) / Double(energies.count - 1)
      chosen = energy
      isNoting = true
    }
    store.record(energy, phase: phase, season: season)
    Task {
      try? await Task.sleep(for: .seconds(reduceMotion ? 1.2 : 2.2))
      guard chosen == energy, !isDragging else { return }
      withAnimation(.easeInOut(duration: 0.6)) {
        isNoting = false
        isSettled = true
      }
    }
  }

  /// The colour along the spectrum at a position, blending between neighbouring energies.
  private func color(at position: Double) -> Color {
    let scaled = position * Double(energies.count - 1)
    let index = min(Int(scaled), energies.count - 2)
    return energies[index].color.mix(with: energies[index + 1].color, by: scaled - Double(index))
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

/// Three text styles for Today: the phase name, the invitation, and small details.
enum TodayType {
  static let phase = Font.fraunces(30, .regular, relativeTo: .title)
  static let invitation = Font.fraunces(25, .regular, relativeTo: .title2)
  static let detail = Font.manrope(14, .medium, relativeTo: .subheadline)
  /// The check-in's question, in the serif voice so it reads as an invitation of its own.
  static let question = Font.fraunces(21, .regular, relativeTo: .title3)
}

/// A soft orb that breathes slowly, each a little out of step with its neighbours.
struct BreathingOrb: View {
  var color: Color
  var seed: Double

  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    TimelineView(.animation(paused: reduceMotion)) { context in
      let breath = reduceMotion ? 0 : sin(context.date.timeIntervalSinceReferenceDate * 0.8 + seed)
      Circle()
        .fill(color)
        .blur(radius: 6)
        .scaleEffect(1 + 0.05 * breath)
    }
  }
}
