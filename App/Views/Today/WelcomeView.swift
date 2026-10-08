import SwiftUI

/// A first welcome in three quiet pages: how Āyurveda reads time by its qualities, what this very
/// moment feels like, and that each person has a blend of their own. The sun (or the moon) rises
/// to where it is right now as the welcome opens. Tap anywhere to continue, or skip.
struct WelcomeView: View {
  /// Begin the dosha evaluation now.
  var onDiscover: () -> Void
  /// Go to Today, and let the evaluation unfold a question a day.
  var onToday: () -> Void

  @Environment(TuningSettings.self) private var settings
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var page = 0
  /// How far the sun has risen towards its place, from 0 to 1.
  @State private var rise = 0.0
  @State private var hasArrived = false

  private let pageCount = 3

  private var phase: DayPhase { DayPhase(rawValue: settings.phaseOverride) ?? .at() }
  private var season: Season { Season(rawValue: settings.seasonOverride) ?? .at() }
  private var hour: Double {
    if settings.phaseOverride >= 0 { return phase.representativeHour }
    let parts = Calendar.current.dateComponents([.hour, .minute], from: .now)
    return Double(parts.hour ?? 12) + Double(parts.minute ?? 0) / 60
  }
  private var hourDosha: Dosha { Dosha.at(hour: hour) }
  private var ink: Color { phase.ink.mix(with: Palette.ink, by: 0.7) }
  private var isLast: Bool { page == pageCount - 1 }
  /// Once a way in is chosen, the words fade first and the sky melts into the page beneath.
  @State private var isLeaving = false

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      // Skip, always within reach.
      HStack {
        Spacer()
        if !isLast {
          Button("Skip") { leave(onToday) }
            .font(.manrope(16, .medium, relativeTo: .callout))
            .foregroundStyle(ink.opacity(0.85))
            .buttonStyle(.plain)
            .tapTarget()
            .accessibilityHint("Goes to Today")
            .transition(.opacity)
        }
      }
      .frame(height: 44)
      .padding(.horizontal, 28)
      .opacity(isLeaving ? 0 : 1)

      // Today's arc, with the sun or moon rising to where it is now. It stays put between pages.
      SunPath(phase: phase, hour: hour, rise: rise)
        .frame(height: LayoutScale.of(290))
        .opacity(hasArrived ? 0.9 : 0)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 16) {
        Eyebrow(eyebrow)
        headline
          .font(.fraunces(32, relativeTo: .title))
          .headlineInk()
          .lineSpacing(2)
          .fixedSize(horizontal: false, vertical: true)
        words
          .font(.manrope(18, relativeTo: .body))
          .foregroundStyle(ink.opacity(0.9))
          .lineSpacing(6)
          .fixedSize(horizontal: false, vertical: true)
      }
      .padding(.horizontal, 28)
      .padding(.top, 20)
      .id(page)
      .transition(.opacity)
      .opacity(isLeaving ? 0 : 1)

      Spacer(minLength: 24)

      Group {
        if isLast {
          choices
            .padding(.horizontal, 28)
            .transition(.opacity)
        } else {
          // The quiet instruction for moving on.
          Text("Tap to continue")
            .font(.manrope(14, relativeTo: .footnote))
            .foregroundStyle(ink.opacity(0.85))
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
        }
      }
      .opacity(isLeaving ? 0 : 1)
    }
    .padding(.top, 8)
    .padding(.bottom, 36)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .background { TodaySky(obstacles: []) }
    .contentShape(.rect)
    .onTapGesture { advance() }
    .accessibilityElement(children: .contain)
    .accessibilityAction(named: "Continue") { advance() }
    .onAppear {
      withAnimation(.easeOut(duration: 1)) { hasArrived = true }
      // The sun climbs its arc to the present moment.
      withAnimation(reduceMotion ? nil : .easeInOut(duration: 2.6).delay(0.3)) { rise = 1 }
    }
  }

  private func advance() {
    guard !isLast, !isLeaving else { return }
    // A slow crossfade between pages, the sky holding still behind.
    withAnimation(.easeInOut(duration: 0.8)) { page += 1 }
  }

  /// Fades the words, then hands over to Today or the evaluation as the sky melts away.
  private func leave(_ action: @escaping () -> Void) {
    guard !isLeaving else { return }
    withAnimation(.easeInOut(duration: 0.5)) { isLeaving = true }
    Task {
      try? await Task.sleep(for: .milliseconds(450))
      action()
    }
  }

  // MARK: Words

  private var eyebrow: String {
    switch page {
    case 0: "Welcome to Svara"
    case 1: "Right now"
    default: "And you"
    }
  }

  /// A dosha's name in its own colour, as it appears across the app.
  private func name(_ dosha: Dosha) -> Text {
    Text(dosha.name).foregroundStyle(dosha.softInk)
  }

  private var headline: Text {
    switch page {
    case 0:
      Text("Every hour has its own feeling.")
    case 1:
      Text("A ") + name(hourDosha) + Text(" \(phase.name.lowercased()) in ")
        + name(season.dosha) + Text(" \(season.name.lowercased()).")
    default:
      Text("You have a nature of your own.")
    }
  }

  private var words: Text {
    switch page {
    case 0:
      Text("Āyurveda reads the day and the year by their qualities: warm or cool, heavy or light, still or moving.")
    case 1:
      Text("\(Self.sky(phase)): \(Self.hourQualities(hourDosha)) hours, in a \(Self.seasonQualities(season)) season. Each day, Svara offers a small way to meet the hour, and notices how you feel.")
    default:
      Text("Āyurveda calls it your dosha, a blend of ") + name(.vata) + Text(", ") + name(.pitta)
        + Text(" and ") + name(.kapha) + Text(" that is yours alone. Knowing it shows how each hour meets you.")
    }
  }

  /// What the sky is doing right now, in a few words.
  private static func sky(_ phase: DayPhase) -> String {
    switch phase {
    case .dawn: "The sky is pale and still"
    case .sunrise: "The sun is just rising and the light is soft"
    case .morning: "The sun is climbing and the light is fresh"
    case .midday: "The sun is high and the light is bright"
    case .afternoon: "The sun is lowering and the light is warm"
    case .sunset: "The sun is low and the light is golden"
    case .evening: "The moon is rising and the light is low"
    case .night: "The moon is up and the world is quiet"
    }
  }

  /// The qualities of a dosha's hours, in a few words.
  private static func hourQualities(_ dosha: Dosha) -> String {
    switch dosha {
    case .vata: "light, quick and moving"
    case .pitta: "warm, bright and sharp"
    case .kapha: "steady, slow and grounded"
    }
  }

  /// The qualities of a season, in a few words.
  private static func seasonQualities(_ season: Season) -> String {
    switch season {
    case .winter: "cold, still and heavy"
    case .spring: "cool, damp and awakening"
    case .summer: "hot, bright and intense"
    case .autumn: "cool, dry and windy"
    }
  }

  // MARK: The two ways in

  private var choices: some View {
    VStack(alignment: .leading, spacing: 22) {
      VStack(alignment: .leading, spacing: 2) {
        Button("Discover my dosha") { leave(onDiscover) }
          .buttonStyle(SoftButtonStyle())
        Text("A few minutes of questions about your body, mind and rhythms.")
          .font(.manrope(15, relativeTo: .subheadline))
          .foregroundStyle(ink.opacity(0.85))
          .fixedSize(horizontal: false, vertical: true)
      }
      VStack(alignment: .leading, spacing: 2) {
        Button("Begin with Today") { leave(onToday) }
          .buttonStyle(SoftButtonStyle())
        Text("Answer one question a day, and your dosha takes shape over time.")
          .font(.manrope(15, relativeTo: .subheadline))
          .foregroundStyle(ink.opacity(0.85))
          .fixedSize(horizontal: false, vertical: true)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

