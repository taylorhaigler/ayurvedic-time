import SwiftUI

/// The daily home: the sun (or moon) on its path across today's sky, one gentle invitation for this hour,
/// and — once your dosha is known — a quick check-in of how your energy feels.
/// Text sits directly on the sky, in one serif voice and the hour's own colours.
struct TodayView: View {
  var onDiscover: () -> Void
  var onReflect: () -> Void
  var onSettings: () -> Void = {}
  /// Reveals a constitution reached through the daily questions.
  var onReveal: (Constitution) -> Void = { _ in }
  /// Opens the person's dosha (its lotus), or the evaluation if they haven't one yet.

  @Environment(ReflectionStore.self) private var store
  @Environment(DailyQuestions.self) private var daily
  @Environment(TuningSettings.self) private var settings
  @State private var now = Date.now
  /// The topic popped up over the page; held by the app so its overlay can cover the tab bar too.
  @Binding var learning: LearnTopic?
  /// Opens today's question over the page.
  var onOpenQuestion: () -> Void = {}
  /// Whether the page has turned into the Āyurvedic clock, from a tap on the sun's path.
  @Binding var isClockOpen: Bool
  /// Which face the clock opens on: the day, or the year from a season pop-up.
  var clockMode: ClockMode = .day
  /// Drives the gentle arrival: the sun rises into place, then the words fade in.
  @State private var hasArrived = false
  @State private var isDiscoveryOpen = false
  /// Whether the dosha's own line beneath the recommendation is open.
  @State private var isPersonalOpen = false
  /// The dosha whose page is open from today's discovery.
  @State private var learningDosha: Dosha?
  @State private var isSettlingFromClock = false

  private var phase: DayPhase { DayPhase(rawValue: settings.phaseOverride) ?? .at(now) }
  private var season: Season { Season(rawValue: settings.seasonOverride) ?? .at(now) }

  /// The hour of the day, from 0 to 24, used to place the sun on its path.
  private var hour: Double {
    if settings.phaseOverride >= 0 { return phase.representativeHour }
    let parts = Calendar.current.dateComponents([.hour, .minute], from: now)
    return Double(parts.hour ?? 12) + Double(parts.minute ?? 0) / 60
  }

  /// The hour's text colour, deepened for reading.
  private var ink: Color { phase.ink.mix(with: Palette.ink, by: 0.7) }

  var body: some View {
    GeometryReader { screen in
    ZStack(alignment: .top) {
      ScrollView {
        if isClockOpen {
          clockPage
            .frame(minHeight: screen.size.height, alignment: .top)
            // The sun's arc swells into the clock's ring.
            .transition(.opacity.combined(with: .scale(scale: 0.8, anchor: .top)))
        } else {
        VStack(alignment: .leading, spacing: 0) {
          // The recommendation follows the hour and season closely, as one thought.
          header
            .padding(.bottom, 10)
          Group {
            if let constitution = store.constitution, !constitution.dominant.isEmpty {
              // The recommendation, led by the person's own dosha; a tap on it unfolds the same
              // hour in their own terms.
              personalInvitation(constitution)
                .padding(.bottom, 24)
              // A quiet second thought beneath the invitation; a tap unfolds it.
              VStack(alignment: .leading, spacing: 12) {
                discoveryLabel
                if isDiscoveryOpen {
                  discovery(DailyDiscovery(doshas: constitution.dominant, season: season, date: now))
                }
              }
              .skyObstacle()

              // The check-in rests at the bottom of the screen, in its own quiet zone.
              Spacer(minLength: 56)
              EnergyCheckIn(phase: phase, season: season, ink: ink, onReflect: onReflect)
                .skyObstacle()
            } else {
              invitation
                .padding(.bottom, 32)
              // Today's question and its lotuses rest beneath the invitation.
              DailyQuestionLink(ink: ink, onOpen: onOpenQuestion)
                .skyObstacle()
              Spacer(minLength: 48)
              EnergyCheckIn(phase: phase, season: season, ink: ink, onReflect: onReflect)
                .skyObstacle()
            }
          }
          .opacity(hasArrived ? 1 : 0)
          .offset(y: hasArrived ? 0 : 8)
        }
        .padding(.horizontal, 28)
        // The check-in rests a little above the menu bar.
        .padding(.bottom, 28)
        // At least a screen tall, so the check-in can sit at the bottom.
        .frame(minHeight: screen.size.height, alignment: .top)
        .transition(.opacity.combined(with: .scale(scale: 1.04, anchor: .top)))
        }
      }
      .scrollBounceBehavior(.basedOnSize)
      // Let soft glows spill a little past the scroll edge, but never far enough to slip under the menu.
      .scrollClipDisabled()
      .clipShape(Rectangle().inset(by: -18))
    }
    .overlay(alignment: .topTrailing) {
      // Testing tools: preview any dosha, time of day or season. The clock has its own close here.
      SettingsButton(action: onSettings, color: ink.opacity(0.7))
        .opacity(isClockOpen ? 0 : 1)
        .allowsHitTesting(!isClockOpen && !isSettlingFromClock)
    }
    .onAppear {
      guard !hasArrived else { return }
      withAnimation(.easeOut(duration: 1.1).delay(0.5)) { hasArrived = true }
    }
    .animation(.easeInOut(duration: 0.8), value: phase)
    .animation(.easeInOut(duration: 0.8), value: season)
    // Learn about a dosha, from today's discovery: its own page, the same one as in Explore.
    .sheet(item: $learningDosha) { dosha in
      NavigationStack {
        DoshaDetailView(dosha: dosha)
      }
    }
    .task {
      // Keep the sky in step with the clock.
      while !Task.isCancelled {
        try? await Task.sleep(for: .seconds(60))
        now = .now
      }
    }
    }
  }

  // MARK: The clock

  private func openClock() {
    withAnimation(.smooth(duration: 0.7)) { isClockOpen = true }
  }

  /// Turns the clock back into the page. Settings, which shares the close button's corner, waits a
  /// moment before it can be tapped, so the same tap never opens it.
  private func closeClock() {
    isSettlingFromClock = true
    withAnimation(.smooth(duration: 0.7)) { isClockOpen = false }
    Task {
      try? await Task.sleep(for: .milliseconds(700))
      isSettlingFromClock = false
    }
  }

  /// The page as the Āyurvedic clock, resting on the same sky.
  private var clockPage: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack(alignment: .center) {
        Eyebrow("Āyurvedic clock")
        Spacer()
        Button("Back to today", systemImage: "xmark", action: closeClock)
        .labelStyle(.iconOnly)
        .font(.system(size: 15, weight: .regular))
        .foregroundStyle(ink.opacity(0.7))
        .frame(width: 44, height: 44)
        .contentShape(.rect)
        .padding(.trailing, -12)
      }
      ClockOverlay(phase: phase, season: season, hour: hour, constitution: store.constitution,
                   startingMode: clockMode, isInline: true,
                   onClose: closeClock, onLearnDosha: { learningDosha = $0 })
    }
    .padding(.horizontal, 28)
    .padding(.top, 8)
    .padding(.bottom, 28)
  }

  // MARK: Header

  /// The sun on today's arc, with the name of the hour and the season quietly beneath it.
  private var header: some View {
    ZStack(alignment: .bottomLeading) {
      SunPath(phase: phase, hour: hour)
        // A tap anywhere on the sky's arc opens the full Āyurvedic clock.
        .contentShape(.rect)
        .onTapGesture(perform: openClock)
        .accessibilityElement()
        .accessibilityLabel("The Āyurvedic clock")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { openClock() }
        .padding(.horizontal, -26)
        // The sun rises gently into place as the page arrives.
        .opacity(hasArrived ? 0.9 : 0)
        // Sitting a little lower, so the sun clears the status bar.
        .offset(y: hasArrived ? 26 : 62)
        .animation(.easeOut(duration: 1.6), value: hasArrived)
      VStack(alignment: .leading, spacing: 2) {
        Text(phase.name)
          .font(TodayType.phase)
          .foregroundStyle(phase.ink)
        // The hour's and season's doshas rest for now (momentLine); the sun opens them in the clock.
      }
      .skyObstacle()
      .opacity(hasArrived ? 1 : 0)
      .animation(.easeOut(duration: 1).delay(0.3), value: hasArrived)
    }
    // A shorter sky lets the invitation sit nearer the middle of the screen, as the page's hero.
    .frame(height: LayoutScale.of(196))
  }

  // MARK: With a dosha

  /// One small line tying you to the hour, then the single invitation.
  /// One quiet sentence beneath the hour: "Kapha morning in Vata season". The two dosha words
  /// are softly tinted in their own colours and open their pop-ups. Your own dosha shows as a small orb.
  private var momentLine: some View {
    HStack(spacing: 4) {
      // Kapha morning · Vata autumn, each opening its pop-up.
      doshaWord(Dosha.at(hour: hour), moment: phase.name.lowercased(), topic: .time(phase, Dosha.at(hour: hour)))
      Text("·").font(.manrope(16, .bold, relativeTo: .subheadline)).foregroundStyle(ink.opacity(0.5)).padding(.horizontal, 8)
      doshaWord(season.dosha, moment: season.name.lowercased(), topic: .season(season))
    }
    .font(TodayType.detail)
    .foregroundStyle(ink.opacity(0.85))
    .lineLimit(1)
    .minimumScaleFactor(0.85)
  }

  /// The moment as a dosha token, opening its pop-up when tapped.
  private func doshaWord(_ dosha: Dosha, moment: String, topic: LearnTopic) -> some View {
    Button {
      withAnimation(.easeOut(duration: 0.3)) { learning = topic }
    } label: {
      DoshaToken(dosha: dosha, moment: moment, ink: ink, size: 15)
    }
    .buttonStyle(.plain)
    .tapTarget()
    .accessibilityHint("Learn about \(topic.title)")
  }

  /// Today's discovery: just its topic at first; a tap unfolds the insight beneath.
  /// The "Today's discovery" label beside the hour's name; a tap unfolds the insight below.
  private var discoveryLabel: some View {
    Button {
      withAnimation(.easeInOut(duration: 0.5)) { isDiscoveryOpen.toggle() }
    } label: {
      HStack(alignment: .firstTextBaseline, spacing: 10) {
        Text("Today's discovery")
          .linkStyle(ink.opacity(0.75), size: 16)
      }
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .tapTarget()
    .accessibilityHint(isDiscoveryOpen ? "Hides today's discovery" : "Reveals today's discovery")
  }

  /// Today's discovery, unfolded: one thing worth knowing, and a way to learn more, only if you'd like to.
  private func discovery(_ discovery: DailyDiscovery) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      // Along a thin thread in the dosha's colour: one thing worth knowing.
      VStack(alignment: .leading, spacing: 8) {
        Text(discovery.concept)
          .font(.manrope(16, relativeTo: .body))
          .foregroundStyle(ink.opacity(0.9))
          .lineSpacing(5)
      }
      .fixedSize(horizontal: false, vertical: true)
      .padding(.leading, 14)
      .overlay(alignment: .leading) {
        Capsule().fill(discovery.dosha.color.opacity(0.8)).frame(width: 2)
      }
      Button { learningDosha = discovery.dosha } label: {
        Text("Learn more")
          .linkStyle(discovery.dosha.deepColor, size: 15)
          .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .tapTarget()
      .accessibilityLabel("Learn more about \(discovery.dosha.name)")
      .padding(.top, 2)
      // In line with the words above it, inside the thread.
      .padding(.leading, 14)
    }
    .transition(.opacity.combined(with: .offset(y: -4)))
  }


  private var invitation: some View {
    Text(phase.invitation)
      .font(TodayType.invitation)
      .foregroundStyle(ink.opacity(0.88))
      .lineSpacing(7)
      .fixedSize(horizontal: false, vertical: true)
      .skyObstacle()
  }

  /// The recommendation with the person's dosha as a small orb before its first line. Tapping the
  /// orb unfolds, just beneath, how this hour meets their dosha and one thing that may help.
  private func personalInvitation(_ constitution: Constitution) -> some View {
    let lead = constitution.dominant.first ?? .vata
    return VStack(alignment: .leading, spacing: 14) {
      // The orb rests before the first line only; the lines that follow run the full width.
      (Text("\u{2003}").tracking(6 + CGFloat(constitution.dominant.count - 1) * 9) + Text(phase.invitation))
        .font(TodayType.invitation)
        .foregroundStyle(ink.opacity(0.88))
        .lineSpacing(7)
        .fixedSize(horizontal: false, vertical: true)
        .overlay(alignment: .topLeading) {
          Button {
            withAnimation(.easeInOut(duration: 0.5)) { isPersonalOpen.toggle() }
          } label: {
            HStack(spacing: -5) {
              ForEach(constitution.dominant) { dosha in
                Circle().fill(dosha.color).frame(width: 14, height: 14).blur(radius: 1.5)
              }
            }
            // A soft glow while open, so it reads as the way back.
            .background {
              Circle().fill(lead.color.opacity(isPersonalOpen ? 0.35 : 0)).frame(width: 30, height: 30).blur(radius: 6)
            }
            .contentShape(.rect)
          }
          .buttonStyle(.plain)
          .tapTarget()
          // Centred on the first letter's middle.
          .padding(.top, 8)
          .accessibilityLabel("Your \(constitution.title)")
          .accessibilityHint(isPersonalOpen ? "Hides how this hour meets your dosha" : "Shows how this hour meets your dosha")
        }
      if isPersonalOpen {
        Text(Self.meeting(Dosha.at(hour: hour), constitution: constitution, part: phase.name.lowercased()))
          .font(.manrope(16, relativeTo: .body))
          .foregroundStyle(ink.opacity(0.85))
          .lineSpacing(5)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.leading, 14)
          .overlay(alignment: .leading) {
            Capsule().fill(lead.color.opacity(0.8)).frame(width: 2)
          }
          .transition(.opacity.combined(with: .offset(y: -4)))
      }
    }
    .skyObstacle()
  }

  /// How this part of the day meets the person's dosha, and one thing that may help.
  static func meeting(_ around: Dosha, constitution: Constitution, part: String) -> String {
    let own = constitution.dominant.first ?? .vata
    if constitution.dominant.contains(around) {
      let help = switch around {
      case .vata: "A warm drink and a steady pace may keep you anchored."
      case .pitta: "Leave space to cool off between tasks."
      case .kapha: "Moving early may keep the heaviness from settling in."
      }
      return "As \(constitution.title), you may feel this \(part) more strongly than most. \(help)"
    }
    switch (around, own) {
    case (.vata, .pitta): return "As Pitta, this \(part)'s cool, light air may ease your heat. A good time for ideas over pushing."
    case (.vata, .kapha): return "As Kapha, this \(part)'s lightness may lift you. Follow the urge to move."
    case (.pitta, .vata): return "As Vata, this \(part)'s warmth may steady you. A good time to finish what you've started."
    case (.pitta, .kapha): return "As Kapha, this \(part)'s warmth may wake you up. Use it for the task you've been putting off."
    case (.kapha, .vata): return "As Vata, this \(part)'s steadiness may ground you. Let a slower rhythm hold you."
    case (.kapha, .pitta): return "As Pitta, this \(part)'s calm may soften your fire. Let things take the time they take."
    default: return ""
    }
  }

  /// What might help, given how the person feels and the hour's dosha.
  static func response(to feeling: Energy, in around: Dosha) -> String {
    switch (feeling, around) {
    case (.buzzing, .vata): "a few slow breaths before the next thing may help you settle."
    case (.buzzing, .pitta): "something cooling and unhurried may soften the edge."
    case (.buzzing, .kapha): "let this steady hour help you settle."
    case (.lively, .vata): "put that spark into one thing, rather than many."
    case (.lively, .pitta): "a good hour to focus it. Leave room to cool down after."
    case (.lively, .kapha): "use it to get moving while the hour feels heavy."
    case (.balanced, _): "notice what's helping you feel this way, and keep it close."
    case (.grounded, .vata): "a good anchor in a moving hour. A creative task may suit you."
    case (.grounded, .pitta): "steadiness suits this hour. Take on something that needs focus."
    case (.grounded, .kapha): "gentle movement may keep grounded from turning heavy."
    case (.mellow, .vata): "rest is welcome. Something warm may help you stay steady."
    case (.mellow, .pitta): "a quiet moment can cool the day's heat. Let it be easy."
    case (.mellow, .kapha): "fresh air or a brisk walk may lift the heaviness of this hour."
    }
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
    .tapTarget()
    .accessibilityLabel("Discover your dosha")
  }
}

/// Today's arc across the sky, with the sun (or at night the moon) resting where it is right now.
/// Near sunrise and sunset it sits low and partly off the edge of the screen.
struct SunPath: View, Animatable {
  var phase: DayPhase
  var hour: Double
  /// How far the sun or moon has risen towards its place, from the start of its arc (0) to now (1).
  var rise: Double = 1

  var animatableData: Double {
    get { rise }
    set { rise = newValue }
  }

  /// How far along today's arc the sun or moon has travelled, from 0 to 1.
  private var progress: Double {
    let value: Double
    if phase.isMoon {
      value = (hour >= 19.5 ? hour - 19.5 : hour + 4.5) / 10
    } else {
      value = (hour - 5.5) / 14
    }
    let now = min(max(value, 0.03), 0.97)
    return 0.03 + (now - 0.03) * rise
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
        // The Āyurvedic clock as soft washes along the arc: each dosha's hours in its own colour,
        // the hours we're in a little stronger.
        ForEach(Array(windows.enumerated()), id: \.offset) { _, window in
          let isNow = progress >= window.from && progress <= window.to
          Self.segment(window.from, window.to, start, control, end)
            .stroke(window.dosha.color.opacity(isNow ? 0.8 : 0.5), style: StrokeStyle(lineWidth: 22, lineCap: .round))
            .blur(radius: 9)
        }

        Path { path in
          path.move(to: start)
          path.addQuadCurve(to: end, control: control)
        }
        .stroke(phase.ink.opacity(0.28), style: StrokeStyle(lineWidth: 0.8, dash: [2, 5]))

        SkyOrb(phase: phase, diameter: LayoutScale.of(200))
          .position(point)
      }
    }
  }

  /// The dosha windows along today's arc, as fractions of it. The sun's arc runs 5:30 to 19:30;
  /// the moon's runs 19:30 to 5:30. Kapha holds 6–10, Pitta 10–2 and Vata 2–6, by day and by night.
  private var windows: [(dosha: Dosha, from: Double, to: Double)] {
    if phase.isMoon {
      let at: (Double) -> Double = { hour in (hour >= 19.5 ? hour - 19.5 : hour + 4.5) / 10 }
      return [(.kapha, 0, at(22)), (.pitta, at(22), at(2)), (.vata, at(2), 1)]
    }
    let at: (Double) -> Double = { hour in (hour - 5.5) / 14 }
    return [(.vata, 0, at(6)), (.kapha, at(6), at(10)), (.pitta, at(10), at(14)), (.vata, at(14), at(18)), (.kapha, at(18), 1)]
  }

  /// The stretch of the curve between two points along it, traced finely so it follows the arc.
  private static func segment(_ from: Double, _ to: Double, _ a: CGPoint, _ c: CGPoint, _ b: CGPoint) -> Path {
    Path { path in
      let steps = 40
      for step in 0...steps {
        let t = from + (to - from) * Double(step) / Double(steps)
        let point = curve(t, a, c, b)
        if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
      }
    }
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
/// Its colour and word change as it moves; on release it glows, lifts, then settles
/// into a small chip beside the question, which can be tapped to change.
struct EnergyCheckIn: View {
  var phase: DayPhase
  var season: Season
  var ink: Color
  var onReflect: () -> Void

  @Environment(ReflectionStore.self) private var store
  @Environment(DailyQuestions.self) private var daily
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  /// Where the orb sits along the spectrum, from 0 (quiet) to 1 (restless).
  @State private var position = 0.5
  /// The measured centre of each feeling word, so the orb's stops rest right over the words.
  @State private var wordCentres: [CGFloat] = []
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
    // Once settled, the Reflect line sits close beneath the question.
    VStack(alignment: .leading, spacing: isSettled && !isNoting ? 2 : 18) {
      HStack(alignment: .center) {
        Text("How does this moment feel?")
          .font(TodayType.question)
          .foregroundStyle(ink.opacity(0.9))
        Spacer()
        if isSettled, let chosen {
          // The chosen feeling rests as a small glowing orb, its word at the centre.
          Button {
            withAnimation(.easeInOut(duration: 0.5)) { isSettled = false }
          } label: {
            ZStack {
              // A wide, faint halo and a softened core, so the orb melts into the sky.
              Circle()
                .fill(chosen.color.opacity(0.35))
                .frame(width: 96, height: 96)
                .blur(radius: 20)
              BreathingOrb(color: chosen.color.opacity(0.55), seed: 1)
                .frame(width: 60, height: 60)
                .blur(radius: 4)
              Text(chosen.rawValue)
                .font(TodayType.detail)
                .foregroundStyle(ink)
                .fixedSize()
            }
            // The glow spills beyond a slim row, so Reflect can sit close beneath.
            .frame(width: 72, height: 34)
            .contentShape(.rect)
          }
          .buttonStyle(.plain)
          .tapTarget()
          .accessibilityLabel("Feeling \(chosen.rawValue). Change")
          .transition(.opacity.combined(with: .scale(scale: 0.8)))
        }
      }

      if !isSettled {
        spectrum
          .transition(.opacity)
      }

      if isSettled && !isNoting {
        // The feeling is kept only with a reflection.
        HStack(alignment: .firstTextBaseline, spacing: 10) {
          // Styled like "Today's discovery": a quiet italic with a dotted underline.
          Button(action: onReflect) {
            Text("Reflect")
              .linkStyle(ink.opacity(0.75), size: 16)
              .contentShape(.rect)
          }
          .buttonStyle(.plain)
          .tapTarget()
          .accessibilityHint("Opens today's reflection")
        }
        .transition(.opacity)
      }
    }
    // A feeling chosen but not yet reflected on rests as the orb.
    .onAppear { settle(on: store.pendingEnergy) }
    // Changed in the reflection pop-up, it changes here too; once a reflection is kept, the slider
    // returns, ready for the next moment.
    .onChange(of: store.pendingEnergy) { _, energy in
      guard !isDragging, !isNoting else { return }
      withAnimation(.easeInOut(duration: 0.5)) {
        if let energy {
          settle(on: energy)
        } else {
          chosen = nil
          isSettled = false
          position = 0.5
        }
      }
    }
  }

  private func settle(on energy: Energy?) {
    guard let energy else { return }
    chosen = energy
    position = Double(energies.firstIndex(of: energy) ?? 0) / Double(energies.count - 1)
    isSettled = true
  }

  /// The orb's stops: the centres of the five words, or even fifths until they're measured.
  private func stops(_ width: CGFloat) -> [CGFloat] {
    if wordCentres.count == energies.count, wordCentres.allSatisfy({ $0 > 0 }) { return wordCentres }
    return (0..<energies.count).map { width / 10 + width * 0.8 * CGFloat($0) / CGFloat(energies.count - 1) }
  }

  /// Where a place on the spectrum (0 to 1) sits across the track, gliding from word to word.
  private func spot(_ position: Double, width: CGFloat) -> CGFloat {
    let points = stops(width)
    let scaled = min(max(position, 0), 1) * Double(points.count - 1)
    let index = min(Int(scaled), points.count - 2)
    return points[index] + (points[index + 1] - points[index]) * (scaled - Double(index))
  }

  /// The place on the spectrum (0 to 1) under a point on the track.
  private func place(_ x: CGFloat, width: CGFloat) -> Double {
    let points = stops(width)
    guard x > points[0] else { return 0 }
    for index in 0..<(points.count - 1) where x <= points[index + 1] {
      let t = (x - points[index]) / max(points[index + 1] - points[index], 1)
      return (Double(index) + t) / Double(points.count - 1)
    }
    return 1
  }

  /// The soft gradient track, the orb that rides it, and the five words beneath.
  private var spectrum: some View {
    GeometryReader { proxy in
      let width = proxy.size.width
      let orb: CGFloat = 54
      let x = spot(position, width: width)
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

        // The five words in gold with equal gaps between them, edge to edge, the one under the orb
        // a little stronger.
        HStack(spacing: 0) {
          ForEach(Array(energies.enumerated()), id: \.offset) { index, energy in
            if index > 0 { Spacer(minLength: 6) }
            Text(energy.rawValue)
              .font(TodayType.detail)
              .fontWeight(hovered == energy && (isDragging || chosen != nil) ? .semibold : .regular)
              .foregroundStyle(Palette.accent)
              .fixedSize()
              .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named("spectrum")).midX } action: { centre in
                if wordCentres.count != energies.count { wordCentres = Array(repeating: 0, count: energies.count) }
                wordCentres[index] = centre
              }
          }
        }
        .frame(width: width)
        .offset(y: orb + 12)
      }
      .coordinateSpace(.named("spectrum"))
      // Drag anywhere along the track (or tap a word) to move the orb there.
      .frame(width: width, height: 94, alignment: .topLeading)
      .contentShape(.rect)
      .gesture(
        DragGesture(minimumDistance: 0)
          .onChanged { value in
            isDragging = true
            isNoting = false
            position = place(value.location.x, width: width)
          }
          .onEnded { _ in commit() }
      )
    }
    .frame(height: 94)
    .accessibilityElement()
    .accessibilityLabel("How does this moment feel?")
    .accessibilityValue(chosen?.rawValue ?? "Not chosen")
    .accessibilityAdjustableAction { direction in
      let step = 1.0 / Double(energies.count - 1)
      position = min(max(position + (direction == .increment ? step : -step), 0), 1)
      commit()
    }
  }

  /// Snaps to the nearest word, glows, then folds into a chip with Reflect beneath.
  private func commit() {
    isDragging = false
    let energy = hovered
    withAnimation(.easeOut(duration: 0.4)) {
      position = Double(energies.firstIndex(of: energy) ?? 0) / Double(energies.count - 1)
      chosen = energy
      isNoting = true
    }
    // Held, not stored: it's kept only if a reflection follows.
    store.pendingEnergy = energy
    Task {
      try? await Task.sleep(for: .seconds(reduceMotion ? 0.6 : 0.9))
      guard chosen == energy, !isDragging else { return }
      withAnimation(.easeInOut(duration: 0.5)) {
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

/// The hour's sky for pop-up cards: the page's own gradient, cut from wherever the card sits on
/// screen, so a card reads as a lighter pane of the same sky rather than a different one.
struct PopupSky: View {
  @Environment(TuningSettings.self) private var settings

  var body: some View {
    let phase = DayPhase(rawValue: settings.phaseOverride) ?? .at()
    let season = Season(rawValue: settings.seasonOverride) ?? .at()
    GeometryReader { proxy in
      let frame = proxy.frame(in: .global)
      let screen = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.screen.bounds.size
        ?? CGSize(width: frame.width, height: 852)
      SeasonSky.gradient(phase: phase, season: season)
        .frame(width: screen.width, height: screen.height)
        .offset(x: -frame.minX, y: -frame.minY)
    }
    .allowsHitTesting(false)
  }
}

extension Dosha {
  /// A dosha colour for words: its deep tone lifted only as far as still reads at 4.5:1 on every
  /// hour's sky (WCAG AA).
  var softInk: Color {
    switch self {
    case .vata: deepColor.mix(with: color, by: 0.12)
    case .pitta: deepColor
    case .kapha: deepColor.mix(with: color, by: 0.05)
    }
  }
}

/// The app's one way of naming a moment: "Kapha morning" or "Vata autumn", the dosha in its
/// softened colour and the moment in ink. `style` sets its line: dotted for a link or the other side
/// of a switch, solid for the side shown, or none.
struct DoshaToken: View {
  enum Style { case link, chosen, unchosen, plain }
  var dosha: Dosha
  /// "morning", "autumn".
  var moment: String
  var ink: Color = Palette.ink
  var style: Style = .link
  var size: CGFloat = 15

  var body: some View {
    HStack(spacing: 7) {
      (Text(dosha.name).foregroundStyle(dosha.softInk) + Text(" \(moment)").foregroundStyle(ink.opacity(0.85)))
        .font(.manrope(size, .medium, relativeTo: .subheadline))
        // Dotted for a link or the side of a switch you can move to; a fine solid line for the side shown.
        .overlay(alignment: .bottom) {
          if style != .plain {
            Line()
              .stroke(style: StrokeStyle(lineWidth: style == .chosen ? 1 : 0.8, dash: style == .chosen ? [] : [1.5, 2.5]))
              .frame(height: 1)
              .offset(y: 3)
              .foregroundStyle(dosha.softInk.opacity(style == .chosen ? 0.6 : 0.5))
          }
        }
    }
    .contentShape(.rect)
  }
}

/// The one sign that there's more to read: a soft downward chevron resting beneath the words.
struct MoreChevron: View {
  var color: Color = Palette.ink
  var action: () -> Void

  var body: some View {
    Button(action: action) {
      Image(systemName: "chevron.down")
        .font(.system(size: 15, weight: .light))
        .foregroundStyle(color.opacity(0.7))
        .frame(maxWidth: .infinity, minHeight: 24, alignment: .topLeading)
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .tapTarget()
    .accessibilityLabel("Show more")
  }
}

/// Headlines in the hour's own ink, the peach-brown of Today's "Morning", on every screen.
struct HeadlineInk: ViewModifier {
  @Environment(TuningSettings.self) private var settings

  func body(content: Content) -> some View {
    let phase = DayPhase(rawValue: settings.phaseOverride) ?? .at()
    content.foregroundStyle(phase.ink)
  }
}

extension View {
  func headlineInk() -> some View { modifier(HeadlineInk()) }
}

/// The sky's colour at the very bottom of the screen, where the menu bar rests, so the bar melts
/// into the page rather than sitting on it.
struct SkyFloor: View {
  @Environment(TuningSettings.self) private var settings

  var body: some View {
    let phase = DayPhase(rawValue: settings.phaseOverride) ?? .at()
    let season = Season(rawValue: settings.seasonOverride) ?? .at()
    phase.sky[1].mix(with: season.tint, by: 0.06)
  }
}

/// Three text styles for Today: the phase name, the invitation, and small details.
enum TodayType {
  static let phase = Font.fraunces(30, .regular, relativeTo: .title)
  static let invitation = Font.fraunces(25, .regular, relativeTo: .title2)
  static let detail = Font.manrope(15, .medium, relativeTo: .subheadline)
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

/// Today's discovery: one small Āyurvedic idea, an invitation to notice it in your own day, and a way
/// to learn more. It changes each day, turning between your own doshas and the season's.
struct DailyDiscovery {
  /// The person's leading doshas: one, two or all three.
  var doshas: [Dosha]
  var season: Season
  var date: Date

  private var day: Int { Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1 }

  /// The dosha today's idea is about: your own on most days, the season's every third day.
  var dosha: Dosha {
    if day % 3 == 0 || doshas.isEmpty { return season.dosha }
    return doshas[day % doshas.count]
  }

  /// Today's nugget: one specific thing Āyurveda holds about the dosha.
  var concept: String {
    let ideas = Self.ideas(for: dosha)
    return ideas[(day / 3) % ideas.count]
  }

  private static func ideas(for dosha: Dosha) -> [String] {
    switch dosha {
    case .vata: [
      "Āyurveda holds that Vata moves everything in the body, from breath and heartbeat to the flow of thought. When Vata is steady, the other doshas are said to follow.",
      "Vata's hours, roughly 2 to 6 in the afternoon and before dawn, are traditionally thought best for creative and reflective work.",
      "Āyurveda describes five forms of Vata, each moving a different way: prana is the one drawn in with every breath.",
    ]
    case .pitta: [
      "Āyurveda calls the digestive fire agni, and sees it as Pitta at work: turning food into energy and experience into understanding.",
      "Pitta peaks around midday, which is why Āyurveda traditionally makes lunch the largest meal of the day.",
      "Pitta is linked with the eyes. In Āyurveda, seeing clearly, in sight and in judgement, is one of Pitta's gifts.",
    ]
    case .kapha: [
      "Āyurveda calls Kapha the body's glue: it holds tissues together, cushions the joints and keeps everything moist.",
      "Kapha's morning hours, roughly 6 to 10, feel slow and heavy, which is why Āyurveda suggests rising before 6 to start the day lighter.",
      "Āyurveda links Kapha with ojas, the essence said to sustain immunity, steadiness and contentment.",
    ]
    }
  }
}
