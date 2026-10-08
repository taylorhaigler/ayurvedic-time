import SwiftUI

/// A first welcome in three quiet pages: how Ayurveda reads time by its qualities, what this very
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

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      // Skip, always within reach.
      HStack {
        Spacer()
        if !isLast {
          Button("Skip", action: onToday)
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

      // Today's arc, with the sun or moon rising to where it is now.
      SunPath(phase: phase, hour: hour, rise: rise)
        .frame(height: LayoutScale.of(240))
        .opacity(hasArrived ? 0.9 : 0)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 16) {
        Eyebrow(eyebrow)
        Text(headline)
          .font(.fraunces(30, relativeTo: .title))
          .headlineInk()
          .fixedSize(horizontal: false, vertical: true)
        Text(words)
          .font(.manrope(18, relativeTo: .body))
          .foregroundStyle(ink.opacity(0.9))
          .lineSpacing(6)
          .fixedSize(horizontal: false, vertical: true)
      }
      .padding(.horizontal, 28)
      .padding(.top, 28)
      .id(page)
      .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 10)), removal: .opacity))

      Spacer(minLength: 24)

      if isLast {
        choices
          .padding(.horizontal, 28)
          .transition(.opacity)
      } else {
        // The quiet instruction for moving on.
        Text("Tap anywhere to continue  ·  \(page + 1) of \(pageCount)")
          .font(.manrope(14, relativeTo: .footnote))
          .foregroundStyle(ink.opacity(0.85))
          .frame(maxWidth: .infinity)
          .accessibilityHidden(true)
      }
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
    guard !isLast else { return }
    withAnimation(.easeInOut(duration: 0.5)) { page += 1 }
  }

  // MARK: Words

  private var eyebrow: String {
    switch page {
    case 0: "Welcome to Svara"
    case 1: "Right now"
    default: "And you"
    }
  }

  private var headline: String {
    switch page {
    case 0: "Ayurveda reads time by how it feels."
    case 1: "It's a \(hourDosha.name) \(phase.name.lowercased()) in \(season.dosha.name) \(season.name.lowercased())."
    default: "You carry these qualities too."
    }
  }

  private var words: String {
    switch page {
    case 0:
      "Every hour of the day and every season carries its own qualities: warm or cool, heavy or light, still or moving."
    case 1:
      "\(Self.hourQualities(hourDosha).capitalizingFirst) hours, within a \(Self.seasonQualities(season)) season. Svara follows these rhythms with you."
    default:
      "Ayurveda calls your own blend of them your dosha. Knowing it shows how each hour and season meets you."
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
        Button("Discover my dosha", action: onDiscover)
          .buttonStyle(SoftButtonStyle())
        Text("A few minutes of questions about your body, mind and rhythms.")
          .font(.manrope(15, relativeTo: .subheadline))
          .foregroundStyle(ink.opacity(0.85))
          .fixedSize(horizontal: false, vertical: true)
      }
      VStack(alignment: .leading, spacing: 2) {
        Button("Begin with Today", action: onToday)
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

private extension String {
  var capitalizingFirst: String { prefix(1).uppercased() + dropFirst() }
}
