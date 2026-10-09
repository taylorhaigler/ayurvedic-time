import SwiftUI

enum AppTab: CaseIterable, Hashable {
  case today, dosha, reflection

  var title: String {
    switch self {
    case .today: "Today"
    case .dosha: "Dosha"
    case .reflection: "Reflection"
    }
  }
}

/// The app's frame: three tabs in a floating bar. Explore lives inside Dosha;
/// Profile opens from the corner of Today.
struct AppRoot: View {
  @Environment(ReflectionStore.self) private var reflections
  @State private var tab: AppTab = .today
  @State private var path: [Route] = []
  @State private var isShowingSettings = false
  @State private var isShowingProfile = false
  @State private var skyObstacles: [CGRect] = []
  @State private var learning: LearnTopic?
  @State private var isAskingQuestion = false
  @State private var isReflecting = false
  @State private var isShowingClock = false
  @State private var revisiting: ReflectionNote?
  /// A feeling kept without words, opened to reflect on or let go.
  @State private var revisitingFeeling: EnergyEntry?
  @State private var clockMode: ClockMode = .day
  /// Whether the first welcome has been seen; Settings can show it again.
  @AppStorage("welcome.seen") private var hasSeenWelcome = false

  @Environment(TuningSettings.self) private var settings

  /// The hour on Today, for colouring the tab bar's glow.
  private var currentPhase: DayPhase { DayPhase(rawValue: settings.phaseOverride) ?? .at() }
  private var currentSeason: Season { Season(rawValue: settings.seasonOverride) ?? .at() }
  /// The hour on Today, from 0 to 24, for marking now on the clock.
  private var currentHour: Double {
    if settings.phaseOverride >= 0 { return currentPhase.representativeHour }
    let parts = Calendar.current.dateComponents([.hour, .minute], from: .now)
    return Double(parts.hour ?? 12) + Double(parts.minute ?? 0) / 60
  }
  @Environment(EvaluationStore.self) private var evaluationStore

  /// The evaluation and its reveal are focused moments, so the tab bar steps aside.
  /// Only the evaluation itself is a focused moment; your result is a page like any other.
  private var showsTabBar: Bool {
    guard tab == .dosha, let last = path.last else { return true }
    if case .evaluation = last { return false }
    return true
  }

  var body: some View {
    // The menu bar sits below the page rather than over it, so it never covers any text.
    VStack(spacing: 0) {
    ZStack {
      switch tab {
      case .today:
        TodayView(
          onDiscover: { tab = .dosha },
          onReflect: { withAnimation(.easeOut(duration: 0.3)) { isReflecting = true } },
          onSettings: { isShowingSettings = true },
          onReveal: { constitution in
            tab = .dosha
            path = [.result(constitution)]
          },
          learning: $learning,
          onOpenQuestion: { withAnimation(.easeOut(duration: 0.3)) { isAskingQuestion = true } },
          isClockOpen: $isShowingClock,
          clockMode: clockMode
        )
      case .dosha:
        ContentView(path: $path, isShowingSettings: $isShowingSettings)
      case .reflection:
        ReflectionView(
          onReflect: { withAnimation(.easeOut(duration: 0.3)) { isReflecting = true } },
          onRevisit: { note in withAnimation(.easeOut(duration: 0.3)) { revisiting = note } },
          onRevisitFeeling: { entry in withAnimation(.easeOut(duration: 0.3)) { revisitingFeeling = entry } },
          onOpenClock: { mode in
            // Opens Today and turns it into the clock, on the day or the season.
            clockMode = mode
            tab = .today
            Task {
              try? await Task.sleep(for: .milliseconds(80))
              withAnimation(.smooth(duration: 0.7)) { isShowingClock = true }
            }
          }
        )
      }
    }
    .frame(maxHeight: .infinity)
    if showsTabBar {
      FloatingTabBar(selection: $tab, glowColor: tab == .today ? currentPhase.orb[0] : Palette.starburst, isNight: currentPhase.isMoon)
        .padding(.top, 6)
        .background(Color.clear)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
    }
    .background {
      // On Today the sky fills the whole screen, behind the tab bar as well.
      // One sky, in the hour's colour, behind every tab.
      TodaySky(obstacles: tab == .today ? skyObstacles : [])
    }
    .onPreferenceChange(SkyObstacleKey.self) { skyObstacles = $0 }
    .environment(\.openToday) {
      withAnimation(.easeInOut(duration: 0.5)) { tab = .today }
    }
    // From any dosha page: back to Today, turned into the clock's day.
    .environment(\.openAyurvedicClock) {
      Task {
        try? await Task.sleep(for: .milliseconds(350))
        clockMode = .day
        tab = .today
        try? await Task.sleep(for: .milliseconds(80))
        withAnimation(.smooth(duration: 0.7)) { isShowingClock = true }
      }
    }
    // A first welcome, over everything, until it's been seen.
    .overlay {
      if !hasSeenWelcome {
        WelcomeView(
          onDiscover: {
            // Into the Discover your dosha page, where the evaluation begins.
            tab = .dosha
            path = []
            withAnimation(.easeInOut(duration: 1.0)) { hasSeenWelcome = true }
          },
          onToday: {
            tab = .today
            withAnimation(.easeInOut(duration: 1.0)) { hasSeenWelcome = true }
          }
        )
        .transition(.opacity)
      }
    }
    // Leaving Today turns the clock back into the page.
    .onChange(of: tab) { _, newTab in
      isShowingClock = false
      // Once the evaluation is done, the lotus opens straight onto your dosha's reveal.
      if newTab == .dosha, path.isEmpty, let constitution = reflections.constitution {
        path = [.revealed(constitution)]
      }
    }
    .overlay {
      // Learn-more pops up over the whole screen, tab bar included.
      if let topic = learning {
        LearnOverlay(
          topic: topic,
          onOpenClock: {
            if case .season = topic { clockMode = .year } else { clockMode = .day }
            withAnimation(.smooth(duration: 0.7)) {
              learning = nil
              isShowingClock = true
            }
          },
          onClose: { withAnimation(.easeIn(duration: 0.25)) { learning = nil } }
        )
        .id(topic.id)
        .transition(.opacity.combined(with: .scale(scale: 0.96)))
      }
      // Today's question pops up the same way.
      if isAskingQuestion {
        DailyQuestionOverlay(
          phase: currentPhase,
          season: currentSeason,
          ink: currentPhase.ink.mix(with: Palette.ink, by: 0.4),
          feeling: reflections.today?.energy,
          onReveal: { constitution in
            isAskingQuestion = false
            tab = .dosha
            path = [.result(constitution)]
          },
          onFullEvaluation: {
            isAskingQuestion = false
            tab = .dosha
            path = [.evaluation(resuming: evaluationStore.saved)]
          },
          onClose: { withAnimation(.easeIn(duration: 0.25)) { isAskingQuestion = false } }
        )
        .transition(.opacity.combined(with: .scale(scale: 0.96)))
      }
      // A kept reflection, opened again.
      if let note = revisiting {
        RevisitOverlay(note: note, onClose: { withAnimation(.easeIn(duration: 0.25)) { revisiting = nil } })
          .id(note.id)
          .transition(.opacity.combined(with: .scale(scale: 0.96)))
      }
      // A feeling kept without words.
      if let entry = revisitingFeeling {
        FeelingOverlay(entry: entry, onClose: { withAnimation(.easeIn(duration: 0.25)) { revisitingFeeling = nil } })
          .id(entry.id)
          .transition(.opacity.combined(with: .scale(scale: 0.96)))
      }
      // And today's reflection.
      if isReflecting {
        ReflectionOverlay(
          phase: currentPhase,
          season: currentSeason,
          ink: currentPhase.ink.mix(with: Palette.ink, by: 0.4),
          onClose: { withAnimation(.easeIn(duration: 0.25)) { isReflecting = false } }
        )
        .transition(.opacity.combined(with: .scale(scale: 0.96)))
      }
    }
    .animation(.easeInOut(duration: 0.35), value: showsTabBar)
    .tint(Palette.accent)
    .onShake { isShowingSettings = true }
    .sheet(isPresented: $isShowingProfile) {
      ProfileView(
        onOpenResult: { constitution in
          isShowingProfile = false
          tab = .dosha
          path = [.result(constitution)]
        },
        onDiscover: {
          isShowingProfile = false
          tab = .dosha
          path = []
        },
        onSettings: {
          isShowingProfile = false
          isShowingSettings = true
        }
      )
      .presentationDetents([.medium, .large])
      .presentationBackground(Palette.cream)
    }
    .sheet(isPresented: $isShowingSettings) {
      SettingsView(
        onPreview: { constitution in
          tab = .dosha
          path = [.result(constitution)]
        },
        onJump: { index in
          tab = .dosha
          path = [.evaluation(resuming: EvaluationProgress(index: index, answers: [:]))]
        }
      )
    }
  }
}

/// A small floating pill of line icons. The active tab glows softly from beneath, like the dosha orbs.
struct FloatingTabBar: View {
  @Binding var selection: AppTab
  /// The glow beneath the active tab; on Today it takes the colour of the sun or moon.
  var glowColor: Color = Palette.starburst
  /// Evening and night show a moon for Today instead of the sun.
  var isNight: Bool = false
  @Namespace private var glow

  var body: some View {
    HStack(spacing: 6) {
      ForEach(AppTab.allCases, id: \.self) { tab in
        Button {
          withAnimation(.easeInOut(duration: 0.5)) { selection = tab }
        } label: {
          ZStack {
            if selection == tab {
              Circle()
                .fill(glowColor.opacity(0.6))
                .frame(width: 34, height: 34)
                .blur(radius: 8)
                .matchedGeometryEffect(id: "glow", in: glow)
            }
            icon(tab)
              .foregroundStyle(selection == tab ? Palette.accent : Palette.softInk.opacity(0.8))
          }
          .frame(width: 60, height: 50)
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .tapTarget()
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(selection == tab ? .isSelected : [])
      }
    }
    .padding(.horizontal, 10)
    .padding(.vertical, 4)
    .background {
      // The sky's own colour where the bar rests, so it melts into the page.
      SkyFloor()
        .clipShape(.capsule)
        .overlay(Capsule().strokeBorder(Palette.line, lineWidth: 0.75))
        .shadow(color: Palette.ink.opacity(0.08), radius: 16, y: 6)
    }
    .padding(.bottom, 6)
    .frame(maxWidth: .infinity)
  }

  @ViewBuilder
  private func icon(_ tab: AppTab) -> some View {
    switch tab {
    case .today:
      // A soft sun in the same fine line as the lotus; a crescent moon from evening on.
      ZStack {
        if isNight {
          MoonMark().stroke(style: StrokeStyle(lineWidth: 1.1, lineJoin: .round)).frame(width: 19, height: 19)
            .transition(.opacity)
        } else {
          SunMark().stroke(style: StrokeStyle(lineWidth: 1.1, lineCap: .round)).frame(width: 24, height: 24)
            .transition(.opacity)
        }
      }
      .frame(width: 27, height: 24)
      .animation(.easeInOut(duration: 0.5), value: isNight)
    case .dosha: LotusShape().stroke(style: StrokeStyle(lineWidth: 1.1, lineJoin: .round)).frame(width: 27, height: 18)
    case .reflection: Image(systemName: "book").font(.system(size: 19, weight: .light))
    }
  }
}

/// A gathering of the person's days: each day's feelings as small orbs through its hours, and the
/// words they chose to keep.
struct ReflectionView: View {
  /// Opens today's reflection, the same pop-up as on Today.
  var onReflect: () -> Void = {}
  /// Opens a kept reflection to read again, edit or remove.
  var onRevisit: (ReflectionNote) -> Void = { _ in }
  /// Opens a feeling kept without words, to reflect on or let go.
  var onRevisitFeeling: (EnergyEntry) -> Void = { _ in }
  /// Opens the Āyurvedic clock, on the day or the year.
  var onOpenClock: (ClockMode) -> Void = { _ in }

  @Environment(ReflectionStore.self) private var store
  @Environment(TuningSettings.self) private var settings
  /// The person's answers to patterns, kept on the device.
  @State private var patternResponses: [String: Bool] =
    (UserDefaults.standard.dictionary(forKey: "reflection.patternResponses") as? [String: Bool]) ?? [:]
  /// Days the person has opened or folded, against how they start.
  @State private var toggled: Set<Date> = []
  /// The feeling suggestion set aside on Day, for this day, part of the day and feeling only.
  @AppStorage("reflection.dismissedSuggestion") private var dismissedSuggestion = ""
  /// Whether any pattern has been answered yet; until then, ✓ and ∼ carry their words beneath.
  @AppStorage("reflection.hasAnsweredAPattern") private var hasAnsweredAPattern = false
  /// Reflections opened to their full words.
  @State private var expandedNotes: Set<UUID> = []
  /// Days whose earlier reflections have been unfolded.
  @State private var showingAllNotes: Set<Date> = []

  /// In Day, today starts open with its open step for the next reflection; in Week, every day starts
  /// folded until tapped.
  /// A tap on a day's name or orbs flips it.
  private func startsOpen(_ day: Date) -> Bool { zoom == .days && Calendar.current.isDateInToday(day) }

  /// Whether a day falls in the current Monday-to-Sunday week.
  private static func isThisWeek(_ day: Date) -> Bool {
    weekCalendar.isDate(day, equalTo: .now, toGranularity: .weekOfYear)
  }

  private func isFolded(_ day: Date) -> Bool { startsOpen(day) == toggled.contains(day) }

  private func toggle(_ day: Date) {
    withAnimation(.easeInOut(duration: 0.5)) {
      if toggled.contains(day) { toggled.remove(day) } else { toggled.insert(day) }
    }
  }
  /// How far back the page is looking: days, weeks, months, seasons or the year.
  @State private var zoom: Zoom = .days
  /// The moment the Week and Season levels centre on: now, or a day or season tapped further out.
  @State private var focus = Date.now
  @State private var lastZoom = Date.distantPast
  /// The live pinch, for a gentle sense of stepping back or in.
  @GestureState private var pinch: CGFloat = 1
  /// Where to scroll after moving closer: a day or a week.
  @State private var scrollTarget: String?
  /// Shared by every level, so a day's orb glides to its place in the next.
  @Namespace private var timeSpace

  private static func dayID(_ day: Date) -> String { "day-\(Int(day.timeIntervalSince1970))" }
  private static func weekID(_ start: Date) -> String { "week-\(Int(start.timeIntervalSince1970))" }

  /// Moves closer to a day: opens the Week level, unfolds the day and scrolls to it.
  private func goCloser(to day: Date, then note: ReflectionNote? = nil) {
    let day = Calendar.current.startOfDay(for: day)
    withAnimation(.easeInOut(duration: 0.5)) {
      focus = day
      zoom = .weeks
    }
    Task {
      try? await Task.sleep(for: .milliseconds(700))
      withAnimation(.easeInOut(duration: 0.5)) { _ = toggled.insert(day) }
      scrollTarget = Self.dayID(day)
      // Then the reflection itself opens over its week.
      if let note {
        try? await Task.sleep(for: .milliseconds(500))
        onRevisit(note)
      }
    }
  }

  /// Within the Week level, unfolds a day and scrolls to it.
  private func show(_ day: Date) {
    if isFolded(day) { toggle(day) }
    scrollTarget = Self.dayID(day)
  }

  /// Moves closer to the week a day fell in.
  private func goCloser(toWeekOf day: Date) {
    guard let start = Self.weekCalendar.dateInterval(of: .weekOfYear, for: day)?.start else { return }
    withAnimation(.easeInOut(duration: 0.5)) {
      focus = day
      zoom = .weeks
    }
    Task {
      try? await Task.sleep(for: .milliseconds(700))
      scrollTarget = Self.weekID(start)
    }
  }

  /// A small, faint arrow for moving between things: patterns, weeks or seasons.
  private func faintArrow(_ symbol: String, label: String, enabled: Bool = true, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Image(systemName: symbol)
        .font(.system(size: 13, weight: .regular))
        .foregroundStyle(Palette.accent.opacity(enabled ? 1 : 0.2))
        .frame(width: 32, height: 32)
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .tapTarget()
    .disabled(!enabled)
    .accessibilityLabel(label)
  }

  /// Faint arrows at either side for stepping to an earlier or later week or season.
  @ViewBuilder
  private var periodArrows: some View {
    if zoom == .weeks || zoom == .seasons {
      let isNow = zoom == .weeks
        ? Self.weekCalendar.isDate(focus, equalTo: .now, toGranularity: .weekOfYear)
        : Season.at(focus) == Season.at(.now) && abs(focus.timeIntervalSinceNow) < 86_400 * 100
      HStack {
        faintArrow("chevron.left", label: zoom == .weeks ? "Earlier week" : "Earlier season") { step(-1) }
        Spacer()
        faintArrow("chevron.right", label: zoom == .weeks ? "Later week" : "Later season", enabled: !isNow) { step(1) }
      }
      .padding(.horizontal, -8)
      .padding(.bottom, -14)
    }
  }

  /// The levels shown: Day, Week and Season. Earlier weeks and seasons are a swipe away, so Month
  /// and Year fold into them.
  static let levels: [Zoom] = [.days, .weeks, .seasons, .year]

  /// Moves the week or season in view one step later (1) or earlier (-1), never past now.
  private func step(_ direction: Int) {
    let calendar = Calendar.current
    let amount = zoom == .weeks ? DateComponents(day: 7 * direction)
      : zoom == .year ? DateComponents(year: direction) : DateComponents(month: 3 * direction)
    guard let next = calendar.date(byAdding: amount, to: focus) else { return }
    let target = next > .now ? Date.now : next
    guard !calendar.isDate(target, inSameDayAs: focus) || direction < 0 else { return }
    withAnimation(.easeInOut(duration: 0.5)) {
      periodDirection = direction
      seasonMonth = nil
      focus = target
      openEvidence = nil
    }
  }

  /// The page's levels of time, from close to far.
  enum Zoom: Int, CaseIterable {
    case days, weeks, months, seasons, year

    var name: String {
      switch self {
      case .days: "Day"
      case .weeks: "Week"
      case .months: "Month"
      case .seasons: "Season"
      case .year: "Year"
      }
    }
  }

  /// A day named gently, without its date: today, yesterday, a weekday this week, then a weekday a
  /// few weeks ago, or within its month.
  static func dayLabel(_ day: Date) -> String {
    let calendar = Calendar.current
    if calendar.isDateInToday(day) { return "Today" }
    if calendar.isDateInYesterday(day) { return "Yesterday" }
    let days = calendar.dateComponents([.day], from: day, to: calendar.startOfDay(for: .now)).day ?? 0
    let weekday = day.formatted(.dateTime.weekday(.wide))
    if days < 7 { return weekday }
    let weeks = days / 7
    if weeks == 1 { return "\(weekday), last week" }
    if weeks < 5 { return "\(weekday), \(weeks) weeks ago" }
    return "A \(weekday) in \(day.formatted(.dateTime.month(.wide)))"
  }

  /// Every day with a check-in or a reflection, newest first.
  private var days: [Date] {
    let calendar = Calendar.current
    let all = store.entries.map(\.date) + store.notes.map(\.date)
    return Set(all.map { calendar.startOfDay(for: $0) }).sorted(by: >)
  }

  /// Consecutive days within the same season, newest first.
  private var seasonGroups: [[Date]] {
    var groups: [[Date]] = []
    for day in days {
      if let last = groups.last?.last, Season.at(last) == Season.at(day),
         abs(last.timeIntervalSince(day)) < 100 * 86_400 {
        groups[groups.count - 1].append(day)
      } else {
        groups.append([day])
      }
    }
    return groups
  }

  /// The span of time the summary looks back over at each level: today, this week, this month,
  /// this season or this year.
  private func summarySpan() -> DateInterval {
    let calendar = Calendar.current
    let now = Date.now
    switch zoom {
    case .days: return calendar.dateInterval(of: .day, for: now) ?? DateInterval(start: now, duration: 86_400)
    case .weeks: return Self.weekCalendar.dateInterval(of: .weekOfYear, for: focus) ?? DateInterval(start: focus, duration: 604_800)
    case .months: return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, duration: 2_592_000)
    case .seasons:
      let months = Self.seasonMonths(of: focus)
      let end = calendar.date(byAdding: .month, value: 1, to: months.last ?? focus) ?? focus
      return DateInterval(start: months.first ?? focus, end: end)
    case .year: return calendar.dateInterval(of: .year, for: focus) ?? DateInterval(start: focus, duration: 31_536_000)
    }
  }

  // MARK: Patterns

  /// A pattern noticed in the person's check-ins: a feeling that keeps returning at one kind of hour,
  /// or how their own dosha meets the hours they feel best in.
  struct Insight: Identifiable {
    var id: String
    var text: String
    var color: Color
    /// The check-ins that make up the pattern, newest first.
    var evidence: [EnergyEntry]
    /// The sentence in pieces, the feeling and dosha words carrying their colours.
    var parts: [(String, Color?)] = []
  }

  /// The pattern in view.
  @State private var insightPage = 0
  @State private var insightDirection = 1
  /// Which way the last week or season step went, so its picture slides in from that side.
  @State private var periodDirection = 1
  /// The month chosen on the season chart; nil follows now, or the season's last month.
  @State private var seasonMonth: Date?
  /// The pattern whose evidence (its days and words) is showing.
  @State private var openEvidence: String?
  /// Matches the dosha page's tighter top margin on shorter screens.
  @State private var isCompact = false
  /// The pattern whose chosen mark is briefly naming itself ("Feels true" or "Not quite").
  @State private var namedAnswer: String?
  /// Patterns just answered "Not quite", lingering a moment before they fade away.
  @State private var settingAside: Set<String> = []

  /// Keeps an answer to a pattern: true for "Feels true", false for "Not quite", which sets it aside.
  private func respond(to insight: Insight, _ feelsTrue: Bool) {
    withAnimation(.easeInOut(duration: 0.5)) {
      hasAnsweredAPattern = true
      patternResponses[insight.id] = feelsTrue
      namedAnswer = insight.id
      if !feelsTrue { settingAside.insert(insight.id) }
    }
    UserDefaults.standard.set(patternResponses, forKey: "reflection.patternResponses")
    Task {
      // The words fade after a moment; a "Not quite" pattern follows soon after.
      try? await Task.sleep(for: .seconds(1.6))
      if namedAnswer == insight.id {
        withAnimation(.easeInOut(duration: 0.5)) { namedAnswer = nil }
      }
      guard !feelsTrue else { return }
      try? await Task.sleep(for: .seconds(1.4))
      withAnimation(.easeInOut(duration: 0.7)) {
        _ = settingAside.remove(insight.id)
        openEvidence = nil
      }
    }
  }

  /// Check-ins the patterns look across, suited to the level: the last month for Day, the last two
  /// weeks for Week, and the month, season or year in view beyond that.
  private var patternEntries: [EnergyEntry] {
    let calendar = Calendar.current
    switch zoom {
    case .days:
      let start = calendar.date(byAdding: .day, value: -30, to: .now) ?? .now
      return store.entries.filter { $0.date >= start }
    case .weeks:
      let start = calendar.date(byAdding: .day, value: -14, to: .now) ?? .now
      return store.entries.filter { $0.date >= start }
    default:
      let span = summarySpan()
      return store.entries.filter { span.contains($0.date) }
    }
  }

  /// Patterns suited to the level, so each view notices something of its own: Day looks at the
  /// part of the day you're in and today so far; Week at the rhythm across days; Month and Season
  /// at feelings that keep returning and the hours that suit your dosha; Year at each season.
  /// Each is shown only once it's earned, and phrased as noticing, never advice.
  private func patternInsights() -> [Insight] {
    switch zoom {
    case .days: return dayInsights()
    case .weeks: return weekInsights()
    case .months, .seasons:
      return [changeInsight()].compactMap { $0 } + repeatedInsights(limit: 1) + [easeInsight()].compactMap { $0 }
    case .year: return seasonInsights()
    }
  }

  private func hourDosha(_ entry: EnergyEntry) -> Dosha {
    let parts = Calendar.current.dateComponents([.hour, .minute], from: entry.date)
    return Dosha.at(hour: Double(parts.hour ?? 12) + Double(parts.minute ?? 0) / 60)
  }

  private func partName(_ entry: EnergyEntry) -> String { DayPhase(rawValue: entry.phase)?.name.lowercased() ?? "day" }

  /// The feelings in a set of check-ins, most frequent first.
  private func ranked(_ entries: [EnergyEntry]) -> [(Energy, Int)] {
    Dictionary(grouping: entries, by: \.energy).map { ($0.key, $0.value.count) }
      .sorted { $0.1 != $1.1 ? $0.1 > $1.1 : $0.0.rawValue < $1.0.rawValue }
  }

  private static let calm: Set<Energy> = [.balanced, .grounded, .mellow]

  /// A pattern as a striking line and, beneath it, what it may mean and what to notice.
  private func insight(_ id: String, _ headline: String, _ meaning: String, color: Color, evidence: [EnergyEntry]) -> Insight {
    Insight(id: id, text: headline + "\n" + meaning, color: color, evidence: evidence.sorted { $0.date > $1.date })
  }

  private func stirred(_ energy: Energy) -> Bool { !Self.calm.contains(energy) }

  /// The dosha of the hours a set of check-ins were made in, as the clock shows it.
  private func dosha(of entries: [EnergyEntry]) -> Dosha {
    Dictionary(grouping: entries, by: hourDosha).max { $0.value.count < $1.value.count }?.key ?? .vata
  }

  /// What a feeling at a dosha's hours may mean, and what may meet it.
  private static func meaning(of energy: Energy, in around: Dosha) -> String {
    let isStirred = !calm.contains(energy)
    switch (isStirred, around) {
    case (true, .vata): return "Vata's quick, moving air peaks in these hours, and you may be carrying it. Something warm and steady can meet it."
    case (true, .pitta): return "Pitta's heat peaks in these hours, and you may be running hot with it. A cooling pause can meet it."
    case (true, .kapha): return "Unusual for steady Kapha hours: something else may be stirring you. Worth noticing what."
    case (false, .vata): return "Even in Vata's moving hours, you hold steady. Notice what's anchoring you."
    case (false, .pitta): return "Pitta's sharp hours seem to settle you. Focus may suit you more than you think."
    case (false, .kapha): return "Kapha's steadiness seems to suit you. These may be good hours to rest into."
    }
  }

  // MARK: Day: this part of the day, and today so far

  private func dayInsights() -> [Insight] {
    let calendar = Calendar.current
    var insights: [Insight] = []
    let nowPhase = DayPhase(rawValue: settings.phaseOverride) ?? .at(.now)
    let nowPart = nowPhase.name.lowercased()
    let parts = calendar.dateComponents([.hour, .minute], from: .now)
    let nowDosha = Dosha.at(hour: settings.phaseOverride >= 0 ? nowPhase.representativeHour
                                : Double(parts.hour ?? 12) + Double(parts.minute ?? 0) / 60)
    // How these same hours have tended to feel over the last month: this part of the day, in the
    // dosha it's in right now, as Today names it.
    let here = patternEntries.filter { partName($0) == nowPart && hourDosha($0) == nowDosha }.sorted { $0.date > $1.date }
    let recent = Array(here.prefix(10))
    if let (top, count) = ranked(recent).first, count >= 3 {
      let around = nowDosha
      insights.append(insight(
        // Named by the day too, so "Not quite" sets it aside for today, not for good.
        "day-\(Int(calendar.startOfDay(for: .now).timeIntervalSince1970))-\(nowPart)-\(top.rawValue)",
        "Lately, \(around.name) \(nowPart)s have \(count * 2 > recent.count ? "mostly" : "often") left you feeling \(top.rawValue).",
        Self.meaning(of: top, in: around),
        color: top.color, evidence: recent.filter { $0.energy == top }))
    }
    // Today so far: where it began, and where it is now.
    let today = store.entries.filter { calendar.isDateInToday($0.date) }.sorted { $0.date < $1.date }
    if today.count >= 2, let first = today.first, let last = today.last {
      let id = "today-\(calendar.startOfDay(for: .now).timeIntervalSince1970)-\(today.count)"
      if first.energy != last.energy {
        insights.append(insight(id,
          "You started today feeling \(first.energy.rawValue), and now feel \(last.energy.rawValue).",
          "What shifted in between? Naming it may help you find your way back, or keep it.",
          color: last.energy.color, evidence: today))
      } else {
        insights.append(insight(id,
          "You've felt \(first.energy.rawValue) all day so far.",
          "A steady thread through changing hours. Notice what's holding it.",
          color: first.energy.color, evidence: today))
      }
    }
    return insights
  }

  // MARK: Week: the rhythm across the days

  private func weekInsights() -> [Insight] {
    let calendar = Calendar.current
    var insights: [Insight] = []
    let entries = patternEntries
    // The calmest part of the day across these two weeks.
    let byPart = Dictionary(grouping: entries, by: partName).filter { $0.value.count >= 3 }
    if let calmest = byPart.max(by: { calmShare($0.value) < calmShare($1.value) }), calmShare(calmest.value) >= 0.5,
       let (top, _) = ranked(calmest.value.filter { Self.calm.contains($0.energy) }).first {
      let around = dosha(of: calmest.value)
      insights.append(insight(
        "week-calm-\(calmest.key)-\(top.rawValue)",
        "These past two weeks, you've felt most at peace in the \(calmest.key)s, often \(top.rawValue).",
        "\(around.name)'s \(Self.essence(around)) may be helping you settle. Whatever you do then is worth protecting.",
        color: top.color, evidence: calmest.value))
    }
    // The day of the week that stirred most.
    let byDay = Dictionary(grouping: entries.filter { stirred($0.energy) }) { calendar.component(.weekday, from: $0.date) }
    if let busiest = byDay.max(by: { $0.value.count < $1.value.count }), busiest.value.count >= 2,
       let (top, _) = ranked(busiest.value).first {
      let day = calendar.weekdaySymbols[busiest.key - 1]
      insights.append(insight(
        "week-day-\(busiest.key)-\(top.rawValue)",
        "\(day)s seem to stir you the most, often leaving you \(top.rawValue).",
        "What fills them? A small pause there might soften the whole week.",
        color: top.color, evidence: busiest.value))
    }
    // These two weeks against the two before.
    let start = calendar.date(byAdding: .day, value: -28, to: .now) ?? .now
    let end = calendar.date(byAdding: .day, value: -14, to: .now) ?? .now
    let before = store.entries.filter { $0.date >= start && $0.date < end }
    if entries.count >= 5, before.count >= 5 {
      let change = calmShare(entries) - calmShare(before)
      if abs(change) >= 0.15 {
        let calmer = change > 0
        insights.append(insight(
          "week-change-\(calmer)-\(calendar.startOfDay(for: .now).timeIntervalSince1970)",
          calmer ? "You've felt calmer these two weeks than the two before."
                 : "You've felt more stirred these two weeks than the two before.",
          calmer ? "Something is working. Notice what's changed, so you can keep it."
                 : "Something has picked up. A slower evening or an earlier night may help you find your footing.",
          color: (calmer ? Energy.grounded : Energy.buzzing).color, evidence: entries))
      }
    }
    return insights
  }

  private func calmShare(_ entries: [EnergyEntry]) -> Double {
    guard !entries.isEmpty else { return 0 }
    return Double(entries.filter { Self.calm.contains($0.energy) }.count) / Double(entries.count)
  }

  // MARK: Month and Season: what's risen, what returns, and the hours that suit you

  /// What this month or season has brought more of than the one before it.
  private func changeInsight() -> Insight? {
    let calendar = Calendar.current
    let span = summarySpan()
    let months = zoom == .seasons ? -3 : -1
    guard let start = calendar.date(byAdding: .month, value: months, to: span.start) else { return nil }
    let now = patternEntries
    let before = store.entries.filter { $0.date >= start && $0.date < span.start }
    guard now.count >= 6, before.count >= 6 else { return nil }
    func share(_ energy: Energy, _ entries: [EnergyEntry]) -> Double {
      Double(entries.filter { $0.energy == energy }.count) / Double(entries.count)
    }
    guard let (energy, rise) = Energy.allCases.map({ ($0, share($0, now) - share($0, before)) }).max(by: { $0.1 < $1.1 }),
          rise >= 0.1 else { return nil }
    let felt = now.filter { $0.energy == energy }
    let part = Dictionary(grouping: felt, by: partName).max { $0.value.count < $1.value.count }?.key
    let season = Season.at(span.start)
    let this = zoom == .seasons ? "This \(season.name.lowercased())" : "This month"
    let that = zoom == .seasons ? Season.at(start).name.lowercased() : "last month"
    let meaning: String = switch season.dosha {
    case .vata: "Autumn's dry, moving air is said to stir Vata in everyone. Warmth and routine are its traditional balance."
    case .pitta: "Summer's heat is said to stoke Pitta. Cooling food and slower afternoons are its traditional balance."
    case .kapha: "The cold and damp of late winter is said to build Kapha. Movement and light, warm meals are its traditional balance."
    }
    return insight(
      "change-\(zoom.rawValue)-\(span.start.timeIntervalSince1970)-\(energy.rawValue)",
      "You've felt \(energy.rawValue) more often \(this.lowercased()) than \(zoom == .seasons ? "in " : "")\(that)"
        + (part.map { ", especially in the \($0)s." } ?? "."),
      meaning, color: energy.color, evidence: felt)
  }

  /// A feeling returning again and again in the same part of the day (other than the one Day shows).
  private func repeatedInsights(limit: Int) -> [Insight] {
    let nowPart = (DayPhase(rawValue: settings.phaseOverride) ?? .at(.now)).name.lowercased()
    let groups = Dictionary(grouping: patternEntries.filter { partName($0) != nowPart }) {
      "\($0.energy.rawValue)|\(partName($0))"
    }
    // Most repeated first; on a tie, the one felt most recently, so the order holds steady.
    let repeated = groups.filter { $0.value.count >= 3 }.sorted {
      $0.value.count != $1.value.count ? $0.value.count > $1.value.count
        : ($0.value.map(\.date).max() ?? .distantPast) > ($1.value.map(\.date).max() ?? .distantPast)
    }
    return repeated.prefix(limit).compactMap { group in
      guard let sample = group.value.first else { return nil }
      let part = partName(sample)
      let around = dosha(of: group.value)
      return insight(
        "time-\(zoom.rawValue)-\(group.key)",
        "This \(zoom.name.lowercased()), \(around.name) \(part)s have often left you feeling \(sample.energy.rawValue).",
        Self.meaning(of: sample.energy, in: around),
        color: sample.energy.color, evidence: group.value)
    }
  }

  /// Your dosha as the lens: the hours you've felt most at ease, and why they might suit you.
  private func easeInsight() -> Insight? {
    let easy = Dictionary(grouping: patternEntries.filter { Self.calm.contains($0.energy) }, by: hourDosha)
    guard let constitution = store.constitution, let own = constitution.dominant.first,
          let best = easy.max(by: { $0.value.count < $1.value.count }), best.value.count >= 3 else { return nil }
    let around = best.key
    let meaning = around == own
      ? "They echo your own \(own.name) nature, which may be why they feel like home."
      : "Their \(Self.essence(around)) may balance your \(own.name) \(Self.essence(own)). Plan what matters into them."
    return insight(
      "dosha-\(constitution.title)-\(around.rawValue)",
      "This \(zoom.name.lowercased()), you've felt most at ease in \(around.name) hours.",
      meaning, color: around.color, evidence: best.value)
  }

  // MARK: Year: each season lived so far

  private func seasonInsights() -> [Insight] {
    let calendar = Calendar.current
    let year = calendar.component(.year, from: focus)
    return yearChapters.reversed().map { season in
      let felt = store.entries.filter { calendar.component(.year, from: $0.date) == year && Season.at($0.date) == season }
      let sentence = Self.observation(felt)
      // "Generally lively in the mornings…" becomes "generally felt lively in the mornings…".
      let rest = sentence.hasPrefix("Generally ")
        ? "generally felt " + sentence.dropFirst("Generally ".count)
        : sentence.prefix(1).lowercased() + sentence.dropFirst()
      let meaning: String = switch season {
      case .autumn: "Autumn is Vata's season, when movement and change are said to rise in everyone."
      case .summer: "Summer is Pitta's season, when heat and intensity are said to build."
      case .winter: "Winter is Kapha's season, when the year slows and gathers its strength."
      case .spring: "Spring is Kapha's thaw, when heaviness is said to loosen and lift."
      }
      return insight("season-\(year)-\(season.rawValue)", "In \(season.name.lowercased()), you \(rest)", meaning,
                     color: season.dosha.color, evidence: felt)
    }
  }

  /// How the hours' dosha meets your own, to close a pattern: ", when Kapha's steadiness meets
  /// your Vata movement." With no dosha yet, just a full stop.
  private func doshaClause(for around: Dosha) -> [(String, Color?)] {
    guard let own = store.constitution?.dominant.first else { return [(".", nil)] }
    if around == own {
      return [(", when your own ", nil), (own.name, own.softInk), (" qualities are at their strongest.", nil)]
    }
    return [(", when \(around.name)'s \(Self.essence(around)) meets your ", nil),
            (own.name, own.softInk), (" \(Self.essence(own)).", nil)]
  }

  /// A single word for what each dosha brings.
  private static func essence(_ dosha: Dosha) -> String {
    switch dosha {
    case .vata: "movement"
    case .pitta: "fire"
    case .kapha: "steadiness"
    }
  }

  /// The patterns still in play: not set aside with "Not quite".
  private var visibleInsights: [Insight] {
    patternInsights().filter { patternResponses[$0.id] != false || settingAside.contains($0.id) }
  }

  /// The patterns one at a time: swipe left or right to move between them. Small dots at the
  /// bottom right show how many there are.
  private func insightPager(_ insights: [Insight]) -> some View {
    let index = min(insightPage, insights.count - 1)
    func move(_ step: Int) {
      withAnimation(.easeInOut(duration: 0.5)) {
        insightDirection = step
        insightPage = (index + step + insights.count) % insights.count
        openEvidence = nil
      }
    }
    return insightCard(insights[index])
      .id(insights[index].id)
      .transition(.asymmetric(
        insertion: .opacity.combined(with: .offset(x: insightDirection >= 0 ? 24 : -24)),
        removal: .opacity.combined(with: .offset(x: insightDirection >= 0 ? -24 : 24))))
      .frame(maxWidth: .infinity, alignment: .leading)
    // Clip a little beyond the edges, so the arrows beside the words stay in view.
    .padding(.horizontal, 16)
    .clipped()
    .padding(.horizontal, -16)
    .contentShape(.rect)
    // The swipe wins over a pattern's tap, so a sideways drag always moves to the next pattern.
    .highPriorityGesture(
      DragGesture(minimumDistance: 20)
        .onEnded { value in
          guard insights.count > 1, abs(value.translation.width) > abs(value.translation.height) else { return }
          move(value.translation.width < 0 ? 1 : -1)
        }
    )
    .onChange(of: insights.count) { _, count in insightPage = min(insightPage, max(count - 1, 0)) }
  }

  /// A faint arrow beside the pattern's words, to the previous (-1) or next (1) one, wrapping round.
  @ViewBuilder
  private func patternArrow(_ direction: Int) -> some View {
    let count = visibleInsights.count
    if count > 1 {
      let index = min(insightPage, count - 1)
      Button {
        withAnimation(.easeInOut(duration: 0.5)) {
          insightDirection = direction
          insightPage = (index + direction + count) % count
          openEvidence = nil
        }
      } label: {
        Image(systemName: direction < 0 ? "chevron.left" : "chevron.right")
          .font(.system(size: 13, weight: .regular))
          .foregroundStyle(Palette.accent)
          .frame(width: 44, height: 44)
          .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .tapTarget()
      .accessibilityLabel(direction < 0 ? "Previous pattern" : "Next pattern")
      .accessibilityValue("Pattern \(index + 1) of \(count)")
    }
  }



  /// One pattern in the pager.
  private func insightCard(_ insight: Insight) -> some View {
    insightBlock(insight, text: insight.text, isLead: true)
  }

  /// A pattern's words with its answers always in view. Tap the words to see the days behind it.
  private func insightBlock(_ insight: Insight, text: String, isLead: Bool) -> some View {
    let answer = patternResponses[insight.id]
    let showsEvidence = openEvidence == insight.id
    let (headline, explanation) = Self.split(text)
    let toggle = { withAnimation(.easeInOut(duration: 0.5)) { openEvidence = showsEvidence ? nil : insight.id } }
    // Set wider apart while their words show beneath, so each caption sits clear under its own mark.
    let answers = HStack(spacing: hasAnsweredAPattern ? 0 : 30) {
      answerButton(insight, feelsTrue: true, answer: answer)
      answerButton(insight, feelsTrue: false, answer: answer)
    }
    .padding(.horizontal, -8)
    return VStack(alignment: .leading, spacing: 10) {
      // A short noticing, large, then its dosha explanation with the answers resting just after it.
      VStack(alignment: .leading, spacing: 8) {
        HStack(alignment: .bottom, spacing: 2) {
          Text(headline)
            .font(.fraunces(19, relativeTo: .title3))
            .foregroundStyle(Palette.ink.opacity(0.9))
            .lineSpacing(2)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
            .onTapGesture(perform: toggle)
          if explanation == nil { answers }
        }
        if let explanation {
          HStack(alignment: .bottom, spacing: 2) {
            Text(explanation)
              .font(.fraunces(15, relativeTo: .subheadline))
              .foregroundStyle(Palette.ink.opacity(0.75))
              .lineSpacing(3)
              .fixedSize(horizontal: false, vertical: true)
              .frame(maxWidth: .infinity, alignment: .leading)
              .contentShape(.rect)
              .onTapGesture(perform: toggle)
            answers
          }
        }
      }
      .multilineTextAlignment(.leading)
      .accessibilityHint(showsEvidence ? "Tap the words to hide the reflections behind this" : "Tap the words to show the reflections behind this")

      if showsEvidence {
        evidenceList(insight)
          .transition(.opacity.combined(with: .offset(y: 4)))
      }
    }
    .padding(.bottom, 14)
  }

  /// A quiet ✓ or ∼ beside the pattern; its name shows just beneath for a moment after the tap.
  private func answerButton(_ insight: Insight, feelsTrue: Bool, answer: Bool?) -> some View {
    let isChosen = answer == feelsTrue
    return Button { respond(to: insight, feelsTrue) } label: {
      Group {
        if feelsTrue {
          Image(systemName: "checkmark").font(.system(size: 13, weight: .regular))
        } else {
          Text("∼").font(.system(.callout, weight: .regular))
        }
      }
      // Full strength, so the answers read clearly (well past WCAG's 3:1 for controls).
      .foregroundStyle(Palette.accent)
      .frame(width: 44, height: 44)
      .contentShape(.rect)
      .overlay(alignment: .bottom) {
        Text(feelsTrue ? "Feels right" : "Not quite")
          .font(.manrope(12, relativeTo: .caption2))
          .foregroundStyle(Palette.softInk)
          .fixedSize()
          .offset(y: 4)
          // Named beneath until the first answer, so ✓ and ∼ explain themselves; after that, only
          // briefly once chosen.
          .opacity((isChosen && namedAnswer == insight.id) || !hasAnsweredAPattern ? 1 : 0)
      }
    }
    .buttonStyle(.plain)
    .offset(y: 12)
    .accessibilityLabel(feelsTrue ? "Feels right" : "Not quite")
    .accessibilityAddTraits(isChosen ? .isSelected : [])
  }

  /// The pattern as a short headline and, when there is one, its dosha explanation beneath.
  private static func split(_ text: String) -> (String, String?) {
    if let line = text.range(of: "\n") {
      return (String(text[..<line.lowerBound]), String(text[line.upperBound...]))
    }
    guard let range = text.range(of: ", when ") else { return (text, nil) }
    let rest = String(text[range.upperBound...]).trimmingCharacters(in: .whitespaces)
    return (String(text[..<range.lowerBound]) + ".", rest.prefix(1).uppercased() + rest.dropFirst())
  }

  /// The pattern whose days are open, if any.
  private var openInsight: Insight? {
    visibleInsights.first { $0.id == openEvidence }
  }

  /// The pattern in view, which quietly lights up its moments in the picture below.
  private var currentInsight: Insight? {
    let insights = visibleInsights
    guard !insights.isEmpty else { return nil }
    return insights[min(insightPage, insights.count - 1)]
  }

  /// The days behind the pattern in view, glowing in the level's picture; swiping moves them.
  private var highlightedDays: Set<Date>? {
    currentInsight.map { Set($0.evidence.map { Calendar.current.startOfDay(for: $0.date) }) }
  }

  /// The three most relevant days behind a pattern: the day, its feeling, and any words kept that day and hour.
  private func evidenceList(_ insight: Insight) -> some View {
    let calendar = Calendar.current
    return VStack(alignment: .leading, spacing: 10) {
      // The most relevant first: days with words kept, then the most recent.
      let ranked = insight.evidence.sorted { a, b in
        let aw = store.notes.contains { calendar.isDate($0.date, inSameDayAs: a.date) && $0.phase == a.phase }
        let bw = store.notes.contains { calendar.isDate($0.date, inSameDayAs: b.date) && $0.phase == b.phase }
        return aw != bw ? aw : a.date > b.date
      }
      ForEach(ranked.prefix(3)) { entry in
        let words = store.notes.first { calendar.isDate($0.date, inSameDayAs: entry.date) && $0.phase == entry.phase }
        HStack(alignment: .top, spacing: 10) {
          DataOrb(energy: entry.energy, size: 8)
            .padding(.top, 5)
          VStack(alignment: .leading, spacing: 2) {
            Text(Self.dayLabel(calendar.startOfDay(for: entry.date)))
              .font(.manrope(12, .medium, relativeTo: .caption))
              .foregroundStyle(Palette.softInk)
            if let words {
              Button { onRevisit(words) } label: {
                Text(words.text)
                  .font(.fraunces(14, .italic, relativeTo: .footnote))
                  .foregroundStyle(Palette.ink.opacity(0.75))
                  .multilineTextAlignment(.leading)
                  .lineLimit(2)
                  .fixedSize(horizontal: false, vertical: true)
              }
              .buttonStyle(.plain)
              .tapTarget()
            }
          }
        }
      }
    }
    .padding(.leading, 12)
    .overlay(alignment: .leading) {
      Capsule().fill(insight.color.opacity(0.6)).frame(width: 1.5)
    }
  }

  private func dottedText(_ text: String) -> some View {
    Text(text)
      .linkStyle(Palette.ink.opacity(0.75), size: 15)
      .contentShape(.rect)
  }

  /// The time or season as a dosha token, dotted, opening the Āyurvedic clock.
  private func clockLink(_ dosha: Dosha, moment: String) -> some View {
    Button { onOpenClock(zoom == .days ? .day : .year) } label: {
      DoshaToken(dosha: dosha, moment: moment, size: 15)
    }
    .buttonStyle(.plain)
    .tapTarget()
    .accessibilityHint("Opens the Āyurvedic clock")
  }

  /// The dosha of the hour we're in, following the Settings preview like the rest of the page.
  private var currentHourDosha: Dosha {
    let calendar = Calendar.current
    let phase = DayPhase(rawValue: settings.phaseOverride) ?? .at(.now)
    let hour = settings.phaseOverride >= 0 ? phase.representativeHour
      : Double(calendar.component(.hour, from: .now)) + Double(calendar.component(.minute, from: .now)) / 60
    return Dosha.at(hour: hour)
  }

  /// The summary's title and the line beneath it, for the level in view.
  private func summaryTitles() -> (String, String) {
    let calendar = Calendar.current
    let now = Date.now
    let season = Season.at(focus)
    switch zoom {
    case .days:
      // Follows the clock, or the time of day previewed in Settings, like Today and the clock do.
      let phase = DayPhase(rawValue: settings.phaseOverride) ?? .at(now)
      let hour = settings.phaseOverride >= 0 ? phase.representativeHour
        : Double(calendar.component(.hour, from: now)) + Double(calendar.component(.minute, from: now)) / 60
      return ("Today, so far", "\(Dosha.at(hour: hour).name) \(phase.name.lowercased())")
    case .weeks:
      let start = Self.weekCalendar.dateInterval(of: .weekOfYear, for: focus)?.start ?? focus
      return ("My week", "Week of \(Self.ordinalDay(start))")
    case .months: return ("My month", now.formatted(.dateTime.month(.wide)))
    case .seasons: return ("My \(season.name.lowercased())", "\(season.dosha.name) \(season.name.lowercased())")
    case .year: return ("My year", String(calendar.component(.year, from: now)))
    }
  }


  /// A look back over the time in view: how the person tended to feel in each part of the day. The
  /// feelings and words themselves live in the view below.
  @ViewBuilder
  private var levelSummary: some View {
    let span = summarySpan()
    let entries = store.entries.filter { span.contains($0.date) }
    VStack(alignment: .leading, spacing: 14) {
        // One pattern at a time, chosen for the time in view. Swipe for the next; tap to see its days.
        let insights = visibleInsights
        if insights.isEmpty {
          // Before there's anything to notice: what will gather here, and how.
          VStack(alignment: .leading, spacing: 10) {
            Eyebrow("Noticing")
            Text("As you leave reflections, noticed patterns will gather here.")
              .font(.fraunces(17, .italic, relativeTo: .callout))
              .foregroundStyle(Palette.softInk)
              .lineSpacing(4)
              .fixedSize(horizontal: false, vertical: true)
          }
          .padding(.bottom, 14)
        } else {
          // A quiet name for what this is, with the faint arrows through the patterns beside it.
          HStack(spacing: 0) {
            Eyebrow("Noticing")
            Spacer()
            // Full 44pt targets, drawn where the small arrows always sat.
            HStack(spacing: 0) {
              patternArrow(-1)
              patternArrow(1)
            }
            .padding(.vertical, -10)
            .padding(.trailing, -9)
          }
          insightPager(insights)
        }
      }
      .padding(.top, 6)
      .frame(maxWidth: .infinity, alignment: .leading)
      // The pattern's feeling glows softly behind its words.
      .background(alignment: .topTrailing) {
        if let insight = currentInsight {
          Circle()
            .fill(insight.color.opacity(0.4))
            .frame(width: 160, height: 160)
            .blur(radius: 45)
            .offset(x: 40, y: -10)
            .allowsHitTesting(false)
            .animation(.easeInOut(duration: 0.6), value: insight.id)
        }
      }
  }

  /// A gentle sentence on how feelings gathered in each part of the day: "Generally lively in the
  /// mornings and mellow in the evenings." A noticing, never a verdict.
  static func observation(_ entries: [EnergyEntry], singleDay: Bool = false) -> String {
    let parts: [(String, [String])] = singleDay
      ? [("morning", ["Morning"]), ("afternoon", ["Afternoon"]), ("evening", ["Evening"])]
      : [("mornings", ["Morning"]), ("afternoons", ["Afternoon"]), ("evenings", ["Evening"])]
    var phrases: [String] = []
    for (label, names) in parts {
      let inPart = entries.filter { names.contains(DayPhase(rawValue: $0.phase)?.name ?? "") }
      guard !inPart.isEmpty else { continue }
      let counts = Dictionary(grouping: inPart, by: \.energy).mapValues(\.count)
      // The most frequent feeling; on a tie, the most recent of them, so the sentence holds steady.
      let latest = inPart.sorted { $0.date < $1.date }.map(\.energy)
      guard let top = counts.max(by: { $0.value != $1.value ? $0.value < $1.value : (latest.lastIndex(of: $0.key) ?? 0) < (latest.lastIndex(of: $1.key) ?? 0) }) else { continue }
      phrases.append("\(top.key.rawValue) in the \(label)")
    }
    guard !phrases.isEmpty else { return "A season of noticing has begun." }
    let joined = phrases.count > 1 ? phrases.dropLast().joined(separator: ", ") + " and " + phrases.last! : phrases[0]
    let sentence = (singleDay ? "" : "Generally ") + joined
    return sentence.prefix(1).uppercased() + sentence.dropFirst() + "."
  }

  /// A day as its feelings and its words. The feelings sit as a quiet row of orbs right beside the
  /// day's name, and every day starts folded: tap the name or the orbs to open it. The words run down
  /// a faint thread, each a single line until tapped; with several, the latest shows first.
  private func dayCard(_ day: Date) -> some View {
    let calendar = Calendar.current
    let isToday = calendar.isDateInToday(day)
    let isTodayInDay = isToday && zoom == .days
    let feelings = entries(on: day).sorted { $0.date < $1.date }
    let notes = store.notes.filter { calendar.isDate($0.date, inSameDayAs: day) }.sorted { $0.date < $1.date }
    let isFolded = isFolded(day)
    let showsAll = showingAllNotes.contains(day) || notes.count < 2
    let shown = showsAll ? notes : Array(notes.suffix(1))
    // How many steps the thread joins: earlier beads, shown words (or the feeling sentence), the open step.
    let steps = (showsAll ? 0 : 1) + max(shown.count, 1) + (isToday ? 1 : 0)
    return VStack(alignment: .leading, spacing: isFolded ? 0 : (isTodayInDay ? 14 : 18)) {
      // Today keeps a quiet label; earlier days show their name and, beside it, how they felt.
      if isToday && zoom == .days {
        levelHeading("Today")
          .padding(.top, 6)
      } else {
      Button { toggle(day) } label: {
        HStack(alignment: .center, spacing: 12) {
          Text(Self.dayLabel(day))
            .font(.fraunces(isToday ? 22 : 18, isToday ? .medium : .regular, relativeTo: .headline))
            .foregroundStyle(Palette.ink.opacity(isToday ? 1 : (isFolded ? 0.7 : 0.9)))
          // Each feeling of the day as its own small orb, so the count shows at a glance.
          HStack(spacing: 4) {
            ForEach(Array(dayColors(day).enumerated()), id: \.offset) { _, color in
              Circle()
                .fill(color)
                .frame(width: 12, height: 12)
                .blur(radius: 1.5)
                .shadow(color: color.opacity(0.5), radius: 3)
            }
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .tapTarget()
      .accessibilityLabel("\(Self.dayLabel(day)), \(feelings.map(\.energy.rawValue).joined(separator: ", "))")
      .accessibilityHint(isFolded ? "Opens this day" : "Folds this day")
      }

      if !isFolded {
        // The day as one thread: earlier words as beads, the latest words, and on today, an open step.
        VStack(alignment: .leading, spacing: 28) {
          if notes.isEmpty {
            // No words that day: a quiet sentence of how it felt instead.
            let sentence = feelings.map { "\($0.energy.rawValue) in the \(DayPhase(rawValue: $0.phase)?.name.lowercased() ?? "day")" }.joined(separator: ", ")
            HStack(spacing: 14) {
              // The day's feeling as a glowing orb beside its sentence.
              LivingOrb(color: feelings.last?.energy.color ?? Palette.sand, size: 10, isOpen: false, seed: 1)
                .frame(width: 16, height: 16)
              Text(sentence.prefix(1).uppercased() + sentence.dropFirst() + ".")
                .font(.fraunces(15, .italic, relativeTo: .callout))
                .foregroundStyle(Palette.softInk)
            }
          } else {
            // Earlier words wait as small beads on the thread itself, in their feelings' colours.
            if !showsAll {
              Button {
                withAnimation(.easeInOut(duration: 0.5)) { _ = showingAllNotes.insert(day) }
              } label: {
                VStack(spacing: 8) {
                  ForEach(notes.dropLast()) { earlier in
                    LivingOrb(color: earlier.energy?.color ?? Palette.sand, size: 8, isOpen: false, seed: earlier.date.timeIntervalSince1970.truncatingRemainder(dividingBy: 6))
                      .frame(width: 14, height: 14)
                  }
                }
                .frame(width: 16)
                .padding(.vertical, 2)
                .contentShape(.rect)
              }
              .buttonStyle(.plain)
              .tapTarget()
              .accessibilityLabel(notes.count == 2 ? "1 earlier reflection" : "\(notes.count - 1) earlier reflections")
            }
            ForEach(shown) { note in
              noteRow(note, caption: [note.energy?.rawValue, DayPhase(rawValue: note.phase)?.name.lowercased()].compactMap { $0 }.joined(separator: " · "))
            }
          }
          // Today ends in an open step: the place the next reflection will go.
          if isToday {
            Button(action: onReflect) {
              HStack(spacing: 14) {
                Circle()
                  .stroke(Palette.ink.opacity(0.35), lineWidth: 1)
                  .frame(width: 9, height: 9)
                  .frame(width: 16, height: 16)
                Text("Add a reflection")
                  .font(.fraunces(16, .italic, relativeTo: .callout))
                  .foregroundStyle(Palette.ink.opacity(0.55))
              }
              .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .tapTarget()
            .accessibilityHint("Opens today's reflection")
          }
        }
        // A faint thread running behind the beads, dots and the open step, when there's more than one.
        .overlay(alignment: .topLeading) {
          if steps > 1 {
            Capsule()
              .fill(Palette.ink.opacity(0.06))
              .frame(width: 1)
              .padding(.leading, 7.4)
              .padding(.vertical, 8)
          }
        }
        .transition(.opacity)
      }
    }
    // More space around each day, a little more still around today.
    .padding(.top, isTodayInDay ? 14 : (isFolded ? 18 : 22))
    .padding(.bottom, isFolded ? 18 : 24)
    .id(Self.dayID(day))
    .frame(maxWidth: .infinity, alignment: .leading)
    .overlay(alignment: .bottom) {
      Rectangle().fill(Palette.ink.opacity(0.07)).frame(height: 0.8)
    }
  }

  /// One reflection, the words first and aligned with their dot, the feeling and time softly beneath.
  /// A single fading line until tapped; then the full words, with Edit to the right.
  private func noteRow(_ note: ReflectionNote, caption: String?, size: CGFloat = 19, inkOpacity: Double = 0.9) -> some View {
    let isOpen = expandedNotes.contains(note.id)
    return HStack(alignment: .top, spacing: 14) {
      // A small glowing orb carries the feeling, level with the first line of words.
      LivingOrb(color: note.energy?.color ?? Palette.sand, size: isOpen ? 12 : 10, isOpen: false, seed: note.date.timeIntervalSince1970.truncatingRemainder(dividingBy: 6))
        .frame(width: 16, height: 16)
        .padding(.top, (size - 12) * LayoutScale.factor)
      VStack(alignment: .leading, spacing: 4) {
        if isOpen {
          Text(note.text)
            .font(.fraunces(size + 2, .italic, relativeTo: .body))
            .foregroundStyle(Palette.ink.opacity(0.9))
            .lineSpacing(7)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        } else {
          // A single line that runs on and fades away, rather than ending in an ellipsis.
          // Held in an overlay so its full length never widens the page.
          Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: (size + 9) * LayoutScale.factor)
            .overlay(alignment: .leading) {
              Text(note.text)
                .font(.fraunces(size, .italic, relativeTo: .body))
                .foregroundStyle(Palette.ink.opacity(inkOpacity))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
            }
            .clipped()
            .mask {
              LinearGradient(stops: [.init(color: .black, location: 0.72), .init(color: .black.opacity(0), location: 1)],
                             startPoint: .leading, endPoint: .trailing)
            }
        }
        HStack(alignment: .firstTextBaseline) {
          if let caption {
            Text(caption)
              .font(.manrope(12, .medium, relativeTo: .caption))
              .foregroundStyle(Palette.softInk.opacity(0.75))
          }
          Spacer()
          // Once open, the reflection can be edited, from the right.
          if isOpen {
            Button { onRevisit(note) } label: {
              Text("Edit")
                .linkStyle(Palette.ink.opacity(0.6), size: 15)
                .padding(.leading, 12)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .tapTarget()
            .transition(.opacity)
          }
        }
      }
      Spacer(minLength: 0)
    }
    .contentShape(.rect)
    .onTapGesture {
      withAnimation(.easeInOut(duration: 0.5)) {
        if isOpen { expandedNotes.remove(note.id) } else { expandedNotes.insert(note.id) }
      }
    }
    .accessibilityAddTraits(.isButton)
    .accessibilityHint(isOpen ? "Shrinks this reflection" : "Opens this reflection in full")
  }

  var body: some View {
    ScrollViewReader { reader in
    ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        Eyebrow("Reflections")
        // The same page from the very first day: before anything's kept, each part waits quietly.
          zoomPicker
          VStack(alignment: .leading, spacing: 20) {
          // A look back over the time in view, changing with the level.
          // What you've noticed: the summary and its patterns, held in one soft wash.
          // On Day, Noticing waits until something's been kept today; every other view keeps it.
          if !(zoom == .days && visibleInsights.isEmpty && store.todayNotes.isEmpty) {
            VStack(alignment: .leading, spacing: 14) {
              levelSummary
            }
            .id(zoom)
            .transition(.modifier(active: TimeSoftening(amount: 1), identity: TimeSoftening(amount: 0)))
            reflectionDivider
          }
          Group {
            switch zoom {
            case .days: dayPage
            case .weeks: weekPage
            case .months: monthsView
            case .seasons: seasonPage
            case .year: yearPage
            }
          }
          // Swipe sideways through earlier weeks or seasons, and back towards now.
          .simultaneousGesture(
            DragGesture(minimumDistance: 30)
              .onEnded { value in
                guard zoom == .weeks || zoom == .seasons || zoom == .year,
                      abs(value.translation.width) > abs(value.translation.height) * 1.5,
                      abs(value.translation.width) > 60 else { return }
                step(value.translation.width < 0 ? 1 : -1)
              }
          )
          .id(zoom)
          // Levels soften in and out, like stepping back from a painting.
          .transition(.modifier(active: TimeSoftening(amount: 1), identity: TimeSoftening(amount: 0)))
          // While pinching, the page leans gently towards the next level.
          .scaleEffect(1 + max(min((pinch - 1) * 0.08, 0.04), -0.04))
          .blur(radius: min(abs(pinch - 1) * 6, 3))
          .opacity(1 - min(abs(pinch - 1) * 0.6, 0.25))
          }
      }
      // The same margins as the dosha page, so the eyebrow stays put when switching tabs.
      .padding(.horizontal, 28)
      .padding(.top, isCompact ? 14 : 24)
      .padding(.bottom, 24)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    // Answers cleared (new samples, or all reflections removed): read them again.
    .onChange(of: store.patternResponsesVersion) {
      patternResponses = (UserDefaults.standard.dictionary(forKey: "reflection.patternResponses") as? [String: Bool]) ?? [:]
    }
    .onGeometryChange(for: Bool.self) { proxy in
      proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom < 870
    } action: { compact in
      isCompact = compact
    }
    .onChange(of: scrollTarget) { _, target in
      guard let target else { return }
      withAnimation(.easeInOut(duration: 0.5)) { reader.scrollTo(target, anchor: .top) }
      scrollTarget = nil
    }
    // Pinch to step back through time, from days to the year, or in again.
    .simultaneousGesture(
      MagnifyGesture()
        .updating($pinch) { value, state, _ in state = value.magnification }
        .onEnded { value in
          let next: Zoom?
          let index = Self.levels.firstIndex(of: zoom) ?? 0
          if value.magnification < 0.85, index + 1 < Self.levels.count { next = Self.levels[index + 1] }
          else if value.magnification > 1.15, index > 0 { next = Self.levels[index - 1] }
          else { next = nil }
          // One pinch, one step.
          guard let next, Date.now.timeIntervalSince(lastZoom) > 0.8 else { return }
          lastZoom = .now
          withAnimation(.easeInOut(duration: 0.5)) {
            focus = .now
            zoom = next
          }
        }
    )
    }
    // The hour's sky, as on Today, so the whole app shares one light.
    .background(TodaySky(obstacles: []))
  }

  // MARK: Levels of time

  /// Day · Week · Month · Season · Year in light type, the level in view darker and bolder.
  /// Pinch moves between them too.
  private var zoomPicker: some View {
    HStack(spacing: 18) {
      ForEach(Self.levels, id: \.self) { level in
        Button {
          withAnimation(.easeInOut(duration: 0.5)) {
            focus = .now
            zoom = level
          }
        } label: {
          // The level in view: darker and bolder; the rest soft.
          Text(level.name)
            .font(.fraunces(17, level == zoom ? .semibold : .regular, relativeTo: .body))
            .foregroundStyle(Palette.accent)
            .padding(.vertical, 4)
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .tapTarget()
        .accessibilityAddTraits(level == zoom ? .isSelected : [])
      }
    }
  }

  /// Every level lays out the same way under the summary: a quiet heading, then that level's picture
  /// of time, with the same spacing throughout.
  private func levelSection<Content: View>(_ heading: String, _ detail: String? = nil, trailing: AnyView? = nil,
                                         @ViewBuilder content: () -> Content) -> some View {
    VStack(alignment: .leading, spacing: 14) {
      if !heading.isEmpty || trailing != nil {
        HStack(alignment: .firstTextBaseline) {
          if !heading.isEmpty { levelHeading(heading, detail) }
          Spacer()
          if let trailing { trailing }
        }
      }
      content()
    }
    .padding(.top, 6)
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  /// A level's heading, kept quiet beneath the summary: a small lead, then the dates it covers.
  private func levelHeading(_ lead: String, _ detail: String? = nil) -> some View {
    (Text(lead).foregroundStyle(Palette.ink.opacity(0.6))
      + Text(detail.map { "  ·  \($0)" } ?? "").foregroundStyle(Palette.softInk.opacity(0.75)))
      .font(.manrope(15, .medium, relativeTo: .footnote))
      .tracking(0.3)
  }

  /// Weeks begin on Monday, so "this week" reads as Monday to Sunday.
  private static var weekCalendar: Calendar {
    var calendar = Calendar.current
    calendar.firstWeekday = 2
    return calendar
  }

  /// A week's dates, such as "October 5–11" or "September 28 – October 4".
  /// "October 5th": the month and an ordinal day.
  private static func ordinalDay(_ date: Date) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .ordinal
    let day = formatter.string(from: NSNumber(value: Calendar.current.component(.day, from: date))) ?? ""
    return "\(date.formatted(.dateTime.month(.wide))) \(day)"
  }

  private static func weekRange(from start: Date) -> String {
    let calendar = Calendar.current
    let end = calendar.date(byAdding: .day, value: 6, to: start) ?? start
    let startText = start.formatted(.dateTime.month(.wide).day())
    if calendar.isDate(start, equalTo: end, toGranularity: .month) {
      return "\(startText)–\(end.formatted(.dateTime.day()))"
    }
    return "\(startText) – \(end.formatted(.dateTime.month(.wide).day()))"
  }

  private func notesOn(_ day: Date) -> [ReflectionNote] {
    store.notes.filter { Calendar.current.isDate($0.date, inSameDayAs: day) }.sorted { $0.date < $1.date }
  }

  private func entries(on day: Date) -> [EnergyEntry] {
    store.entries.filter { Calendar.current.isDate($0.date, inSameDayAs: day) }
  }

  /// Every feeling of a day, from check-ins and reflections, in the order they came.
  private func dayColors(_ day: Date) -> [Color] {
    let calendar = Calendar.current
    let moments: [(Date, Color)] = entries(on: day).map { ($0.date, $0.energy.color) }
      + store.notes.filter { calendar.isDate($0.date, inSameDayAs: day) }.compactMap { note in note.energy.map { (note.date, $0.color) } }
    return moments.sorted { $0.0 < $1.0 }.map(\.1)
  }

  /// A day's feelings as one soft gradient, the same at every level, or a pale wash when nothing was noticed.
  private func dayWash(_ day: Date, tint: Color? = nil) -> some View {
    let colors = dayColors(day)
    let highlight = highlightedDays
    let isLit = highlight?.contains(Calendar.current.startOfDay(for: day)) ?? false
    return RoundedRectangle(cornerRadius: 8, style: .continuous)
      .fill(colors.isEmpty
            // Quiet days take a faint wash of the season's dosha colour, or of sand.
            ? AnyShapeStyle((tint ?? Palette.sand).opacity(tint == nil ? 0.25 : 0.18))
            : AnyShapeStyle(LinearGradient(colors: colors.count == 1 ? [colors[0], colors[0].opacity(0.55)] : colors,
                                           startPoint: .top, endPoint: .bottom)))
      .blur(radius: colors.isEmpty ? 0 : 1.5)
      // With a pattern open, its days glow and the rest step back.
      .shadow(color: (colors.first ?? .clear).opacity(isLit ? 0.9 : 0), radius: isLit ? 6 : 0)
      .opacity(highlight == nil || isLit ? 1 : 0.3)
      .animation(.easeInOut(duration: 0.5), value: isLit)
  }

  // MARK: Day: a vertical timeline

  /// Today as a vertical timeline through morning, afternoon and evening: each feeling and reflection
  /// a moment on one thread, the part of the day we're in gently brighter, and the hours ahead quiet.
  private var dayTimeline: some View {
    let calendar = Calendar.current
    let feelings = entries(on: calendar.startOfDay(for: .now))
    let notes = store.notes.filter { calendar.isDateInToday($0.date) }
    let parts = ["Morning", "Afternoon", "Evening"]
    let nowPart = (DayPhase(rawValue: settings.phaseOverride) ?? .at(.now)).name
    let nowIndex = parts.firstIndex(of: nowPart) ?? 0
    return levelSection("") {
      VStack(alignment: .leading, spacing: 26) {
        // Only the part of the day you're in, and earlier parts that hold reflections.
        ForEach(Array(parts.enumerated()), id: \.offset) { index, part in
          let partFeelings = feelings.filter { DayPhase(rawValue: $0.phase)?.name == part }.sorted { $0.date < $1.date }
          let partNotes = notes.filter { DayPhase(rawValue: $0.phase)?.name == part }.sorted { $0.date < $1.date }
          if index == nowIndex || (index < nowIndex && !(partFeelings.isEmpty && partNotes.isEmpty)) {
            timelinePart(part, feelings: partFeelings, notes: partNotes, isNow: index == nowIndex, isAhead: false)
          }
        }
        // The thread ends in an open step for whatever comes next.
        Button(action: onReflect) {
          HStack(spacing: 14) {
            Circle()
              .stroke(Palette.ink.opacity(0.3), lineWidth: 1)
              .background(Circle().fill(Palette.cream))
              .frame(width: 9, height: 9)
              .frame(width: 16, height: 16)
            Text("Add a reflection")
              .linkStyle(Palette.ink.opacity(0.6), size: 16)
          }
          .padding(.bottom, 4)
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .tapTarget()
        .accessibilityHint("Opens today's reflection")
      }
      // One faint thread through the whole day.
      .overlay(alignment: .topLeading) {
        Capsule()
          .fill(LinearGradient(colors: [Palette.ink.opacity(0.1), Palette.ink.opacity(0.03)], startPoint: .top, endPoint: .bottom))
          .frame(width: 1)
          .padding(.leading, 7.5)
          .padding(.vertical, 6)
      }
    }
  }

  /// `isWeek` keeps the words smaller and leaves out the times, so a whole week sits calmly.
  private func timelinePart(_ part: String, feelings: [EnergyEntry], notes: [ReflectionNote], isNow: Bool, isAhead: Bool, isWeek: Bool = false) -> some View {
    VStack(alignment: .leading, spacing: 14) {
      // The part of the day, marked on the thread.
      HStack(spacing: 14) {
        ZStack {
          Circle()
            .fill(isNow ? Season.at(.now).dosha.color.opacity(0.5) : Palette.cream)
            .overlay(Circle().stroke(Palette.ink.opacity(0.18), lineWidth: 1))
            .frame(width: 8, height: 8)

        }
        .frame(width: 16)
        Text(part.uppercased())
          .font(.manrope(12, .semibold, relativeTo: .caption2))
          .tracking(1.2)
          .foregroundStyle(Palette.ink.opacity(isAhead ? 0.35 : (isNow ? 0.75 : 0.58)))
      }
      if isWeek && !(feelings.isEmpty && notes.isEmpty) {
        // In a week, each part of the day that holds something is marked on the thread itself,
        // with a little more space between parts than within them.
        VStack(alignment: .leading, spacing: 22) {
          ForEach(["Morning", "Afternoon", "Evening"], id: \.self) { part in
            let partFeelings = feelings.filter { DayPhase(rawValue: $0.phase)?.name == part }
            let partNotes = notes.filter { DayPhase(rawValue: $0.phase)?.name == part }
            if !(partFeelings.isEmpty && partNotes.isEmpty) {
              VStack(alignment: .leading, spacing: 12) {
                // The part of the day as a small icon resting on the thread, on the page's own sky.
                Image(systemName: part == "Morning" ? "sunrise" : part == "Afternoon" ? "sun.max" : "moon")
                  .font(.system(size: 10, weight: .light))
                  .foregroundStyle(Palette.softInk.opacity(0.7))
                  .frame(width: 16, height: 14)
                  .accessibilityLabel(part)
                ForEach(moments(partFeelings, partNotes)) { momentRow($0, isWeek: true) }
              }
            }
          }
        }
      } else if !isWeek {
        ForEach(moments(feelings, notes)) { momentRow($0, isWeek: false) }
      }
      if isAhead && feelings.isEmpty && notes.isEmpty {
        HStack(spacing: 14) {
          Color.clear.frame(width: 16, height: 4)
          Text("Still to come")
            .font(.fraunces(14, .italic, relativeTo: .footnote))
            .foregroundStyle(Palette.ink.opacity(0.25))
        }
      }
    }
  }

  /// One moment on the thread: a feeling and the words kept with it, or either on its own.
  struct Moment: Identifiable {
    var id: String
    var entry: EnergyEntry?
    var note: ReflectionNote?
    var date: Date { entry?.date ?? note?.date ?? .now }
  }

  /// Pairs each feeling with its reflection (the same feeling first, then the nearest in time), so a
  /// moment shows as one orb; words or feelings without a partner stand on their own.
  private func moments(_ feelings: [EnergyEntry], _ notes: [ReflectionNote]) -> [Moment] {
    var unused = notes
    var result: [Moment] = []
    for entry in feelings.sorted(by: { $0.date < $1.date }) {
      let match = unused.firstIndex { $0.energy == entry.energy }
        ?? unused.indices.min { abs(unused[$0].date.timeIntervalSince(entry.date)) < abs(unused[$1].date.timeIntervalSince(entry.date)) }
      let note = match.map { unused.remove(at: $0) }
      result.append(Moment(id: entry.id.uuidString, entry: entry, note: note))
    }
    result += unused.map { Moment(id: $0.id.uuidString, entry: nil, note: $0) }
    return result.sorted { $0.date < $1.date }
  }

  /// A moment as one orb: the feeling on a small line, and beneath it the person's own words.
  private func momentRow(_ moment: Moment, isWeek: Bool) -> some View {
    let energy = moment.entry?.energy ?? moment.note?.energy
    let color = energy?.color ?? Palette.sand
    return Button { open(moment) } label: {
      HStack(alignment: .top, spacing: 14) {
        feelingOrb(color, size: 11, isTodayLead: moment.entry?.id == todayLeadID,
                   seed: moment.date.timeIntervalSince1970.truncatingRemainder(dividingBy: 6))
          .frame(width: 16, height: 16)
        VStack(alignment: .leading, spacing: 3) {
          if let energy {
            (Text("Feeling ").foregroundStyle(Palette.ink.opacity(0.7))
              + Text(energy.rawValue).foregroundStyle(energy.textColor)
              )
              .font(.manrope(15, .medium, relativeTo: .footnote))
          }
          if let note = moment.note {
            Text(note.text)
              .font(.fraunces(isWeek ? 16 : 18, .italic, relativeTo: .body))
              .foregroundStyle(Palette.ink.opacity(isWeek ? 0.75 : 0.85))
              .lineLimit(2)
              .multilineTextAlignment(.leading)
              .fixedSize(horizontal: false, vertical: true)
          }
        }
        Spacer(minLength: 0)
      }
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .tapTarget()
  }

  /// A moment opens its reflection, or, for a feeling with no words, the feeling itself.
  func open(_ moment: Moment) {
    if let note = moment.note { onRevisit(note) } else if let entry = moment.entry { onRevisitFeeling(entry) }
  }

  /// A check-in on the thread; it opens its reflection when there is one.
  private func feelingRow(_ entry: EnergyEntry, showsTime: Bool) -> some View {
    Button { if let note = note(for: entry) { onRevisit(note) } else { onRevisitFeeling(entry) } } label: {
      HStack(spacing: 14) {
        feelingOrb(entry.energy.color, size: 11, isTodayLead: entry.id == todayLeadID,
                   seed: entry.date.timeIntervalSince1970.truncatingRemainder(dividingBy: 6))
          .frame(width: 16, height: 16)
        (Text("Feeling ").foregroundStyle(Palette.ink.opacity(0.6))
          + Text(entry.energy.rawValue).foregroundStyle(entry.energy.textColor)
          + Text(showsTime ? "  ·  \(entry.date.formatted(date: .omitted, time: .shortened))" : "").foregroundStyle(Palette.softInk.opacity(0.7)))
          .font(.manrope(15, .medium, relativeTo: .footnote))
        Spacer(minLength: 0)
      }
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .tapTarget()
    .disabled(note(for: entry) == nil)
  }

  // MARK: Week: a soft rhythm

  /// The seven days of this week across morning, afternoon and evening: each feeling a soft orb in
  /// its place, so the week's rhythm shows at a glance. Tap a day to open it below.
  private var weeksView: some View {
    let calendar = Self.weekCalendar
    let start = calendar.dateInterval(of: .weekOfYear, for: focus)?.start ?? focus
    let weekDays = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    let parts = ["Morning", "Afternoon", "Evening"]
    let highlight = highlightedDays
    return levelSection("") {
      HStack(alignment: .top, spacing: 0) {
        // The parts of the day, quietly down the side.
        VStack(alignment: .leading, spacing: 0) {
          // A small sun for morning and moon for evening; afternoon sits quietly between.
          ForEach(parts, id: \.self) { part in
            Group {
              switch part {
              case "Morning": SunMark().stroke(style: StrokeStyle(lineWidth: 0.9, lineCap: .round)).frame(width: 14, height: 14)
              case "Evening": MoonMark().stroke(style: StrokeStyle(lineWidth: 0.9, lineJoin: .round)).frame(width: 10, height: 10)
              default: Color.clear.frame(width: 18, height: 18)
              }
            }
            .foregroundStyle(Palette.softInk.opacity(0.75))
            .frame(height: 40)
          }
        }
        .frame(width: 34, alignment: .leading)
        ForEach(weekDays, id: \.self) { day in
          let isSelected = calendar.isDate(day, inSameDayAs: focus)
          let isLit = highlight?.contains(calendar.startOfDay(for: day)) ?? true
            VStack(spacing: 0) {
              ForEach(parts, id: \.self) { part in
                let colors = entries(on: day).filter { DayPhase(rawValue: $0.phase)?.name == part }.map(\.energy.color)
                ZStack {
                  if colors.isEmpty {
                    Circle().fill(Palette.ink.opacity(day > .now ? 0.05 : 0.1)).frame(width: 4, height: 4)
                  } else {
                    ForEach(Array(entries(on: day).filter { DayPhase(rawValue: $0.phase)?.name == part }.enumerated()), id: \.offset) { index, entry in
                      // Each orb opens its reflection.
                      // Each orb brings its day forward on the thread below.
                      Button { select(day) } label: {
                        feelingOrb(entry.energy.color, size: 15, isTodayLead: entry.id == todayLeadID, seed: Double(index))
                          .contentShape(.circle)
                      }
                      .buttonStyle(.plain)
                      .tapTarget()
                      .offset(x: CGFloat(index) * 5, y: CGFloat(index) * -3)
                    }
                  }
                }
                .frame(height: 40)
              }
              Text(day.formatted(.dateTime.weekday(.narrow)))
                .font(.manrope(12, isSelected ? .bold : .medium, relativeTo: .caption2))
                .foregroundStyle(Palette.ink.opacity(isSelected ? 0.85 : 0.55))
                .frame(width: 22, height: 22)
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
            // Tap a day to bring it forward on the thread below.
            .onTapGesture { select(day) }
            // The chosen day (today, unless another is tapped) holds a faint glow of the season.
            .background {
              if isSelected {
                Capsule().fill(Season.at(.now).dosha.color.opacity(0.18)).padding(.horizontal, 4)
              }
            }
            .opacity(isLit ? 1 : 0.45)
            .animation(.easeInOut(duration: 0.5), value: isLit)
        }
      }
      // The week's days on one faint thread, like the Day view: today, and earlier days that hold
      // reflections, each with its feelings and words.
      VStack(alignment: .leading, spacing: 18) {
        ForEach(weekDays.filter { calendar.isDateInToday($0) || ($0 < .now && !(entries(on: $0).isEmpty && notesOn($0).isEmpty)) }, id: \.self) { day in
          // Only the chosen day opens its feelings and words; the rest show just their names.
          let isChosen = calendar.isDate(day, inSameDayAs: focus)
          timelinePart(day.formatted(.dateTime.weekday(.wide)),
                       feelings: isChosen ? entries(on: day).sorted { $0.date < $1.date } : [],
                       notes: isChosen ? notesOn(day) : [],
                       isNow: calendar.isDate(day, inSameDayAs: focus), isAhead: false, isWeek: true)
            // Other days sit back, so the chosen one leads.
            .opacity(isChosen ? 1 : 0.4)
            .animation(.easeInOut(duration: 0.5), value: focus)
            .contentShape(.rect)
            .onTapGesture { if !isChosen { select(day) } }
            .id(Self.dayID(calendar.startOfDay(for: day)))
        }
      }
      .padding(.top, 12)
      .overlay(alignment: .topLeading) {
        Capsule()
          .fill(LinearGradient(colors: [Palette.ink.opacity(0.1), Palette.ink.opacity(0.03)], startPoint: .top, endPoint: .bottom))
          .frame(width: 1)
          .padding(.leading, 7.5)
          .padding(.top, 18)
          .padding(.bottom, 6)
      }
    }
  }

  /// Brings a day of the week forward and scrolls to it on the thread.
  private func select(_ day: Date) {
    withAnimation(.easeInOut(duration: 0.5)) { focus = day }
    scrollTarget = Self.dayID(Calendar.current.startOfDay(for: day))
  }

  /// Today's first check-in, which travels between levels.
  private var todayLeadID: UUID? {
    entries(on: Calendar.current.startOfDay(for: .now)).min { $0.date < $1.date }?.id
  }

  /// The reflection kept with a check-in: from the same day and part of the day, or failing that,
  /// the closest that day.
  private func note(for entry: EnergyEntry) -> ReflectionNote? {
    let calendar = Calendar.current
    let sameDay = store.notes.filter { calendar.isDate($0.date, inSameDayAs: entry.date) }
    return sameDay.first { $0.phase == entry.phase }
      ?? sameDay.min { abs($0.date.timeIntervalSince(entry.date)) < abs($1.date.timeIntervalSince(entry.date)) }
  }

  /// Tapping an orb opens its reflection; with no words that day, it opens the day itself.
  private func open(_ entry: EnergyEntry) {
    if let note = note(for: entry) {
      onRevisit(note)
    } else {
      goCloser(to: entry.date)
    }
  }

  /// The same thin ring marks today on every level.
  private func todayRing(_ size: CGFloat) -> some View {
    Circle()
      .stroke(Palette.ink.opacity(0.4), lineWidth: 0.8)
      .frame(width: size, height: size)
      .allowsHitTesting(false)
  }

  /// One orb language everywhere: a softly breathing orb in the feeling's colour. Today's first
  /// feeling carries the same identity on every level, so it glides between them.
  @ViewBuilder
  private func feelingOrb(_ color: Color, size: CGFloat, isTodayLead: Bool = false, seed: Double = 0) -> some View {
    let orb = LivingOrb(color: color, size: size, isOpen: false, seed: seed)
      .frame(width: size * 1.6, height: size * 1.6)
    if isTodayLead {
      orb.matchedGeometryEffect(id: "today-orb", in: timeSpace)
    } else {
      orb
    }
  }

  /// The five feelings in their order, from quiet to restless, so the colours always mean the same.
  private var feelingLegend: some View {
    HStack(spacing: 10) {
      ForEach(Energy.allCases) { energy in
        HStack(spacing: 4) {
          Circle().fill(energy.color).frame(width: 7, height: 7)
          Text(energy.rawValue)
            .font(.manrope(12, relativeTo: .caption2))
            .foregroundStyle(Palette.softInk.opacity(0.75))
        }
      }
    }
    .accessibilityElement(children: .combine)
  }

  // MARK: Month: a soft map

  /// The month as a soft map rather than a calendar grid: each day a blurred orb in the colours it
  /// felt, quiet days the faintest, days ahead barely there, today held in a thin ring.
  private var monthsView: some View {
    let calendar = Self.weekCalendar
    let start = calendar.dateInterval(of: .month, for: .now)?.start ?? .now
    let count = calendar.range(of: .day, in: .month, for: start)?.count ?? 30
    let lead = (calendar.component(.weekday, from: start) + 5) % 7
    let cells: [Date?] = Array(repeating: nil, count: lead) + (0..<count).map { calendar.date(byAdding: .day, value: $0, to: start) }
    let rows = stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<min($0 + 7, cells.count)]) }
    let highlight = highlightedDays
    return levelSection("") {
      VStack(spacing: 6) {
        HStack(spacing: 0) {
          ForEach(["M", "T", "W", "T", "F", "S", "S"].indices, id: \.self) { index in
            Text(["M", "T", "W", "T", "F", "S", "S"][index])
              .font(.manrope(12, .medium, relativeTo: .caption2))
              .foregroundStyle(Palette.softInk.opacity(0.85))
              .frame(maxWidth: .infinity)
          }
        }
        ForEach(rows.indices, id: \.self) { row in
          HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { column in
              let day: Date? = column < rows[row].count ? rows[row][column] : nil
              ZStack {
                if let day {
                  let colors = dayColors(day)
                  let isLit = highlight?.contains(calendar.startOfDay(for: day)) ?? true
                  Button {
                    // The orb steps into its week, then opens that day's latest reflection.
                    if let latest = entries(on: day).max(by: { $0.date < $1.date }) {
                      goCloser(to: day, then: note(for: latest))
                    }
                  } label: {
                    ZStack {
                      if colors.isEmpty {
                        // Today, still quiet, is a filled dot a little darker than the rest.
                        Circle()
                          .fill(calendar.isDateInToday(day) ? Palette.ink.opacity(0.4) : Season.at(day).dosha.color.opacity(day > .now ? 0.1 : 0.22))
                          .frame(width: 10, height: 10)
                      } else {
                        feelingOrb(colors.last ?? colors[0], size: 17, isTodayLead: calendar.isDateInToday(day) && todayLeadID != nil,
                                   seed: Double(calendar.component(.day, from: day)))
                      }

                    }
                    .opacity(isLit ? 1 : 0.45)
                    .animation(.easeInOut(duration: 0.5), value: isLit)
                    .frame(width: 40, height: 40)
                    .contentShape(.rect)
                  }
                  .buttonStyle(.plain)
                  .tapTarget()
                  .disabled(colors.isEmpty)
                }
              }
              .frame(maxWidth: .infinity)
              .frame(height: 40)
            }
          }
        }
      }
    }
  }

  // MARK: Season: environmental

  /// The season before (-1) or after (+1) in the year's turn.
  private static func neighbour(of season: Season, by step: Int) -> Season {
    let order: [Season] = [.winter, .spring, .summer, .autumn]
    let index = order.firstIndex(of: season) ?? 0
    return order[(index + step + order.count) % order.count]
  }

  /// A few words on each season's qualities, as Āyurveda describes them.
  private static func seasonQualities(_ season: Season) -> String {
    switch season {
    case .autumn: "Cool, dry, light and moving. The air and the mind may feel the same."
    case .winter: "Cold, still and heavy. A time that draws you inward."
    case .spring: "Moist, soft and waking. Steadiness loosening into growth."
    case .summer: "Hot, bright and sharp. Energy at its most intense."
    }
  }

  /// The season as a landscape: its three months running left to right through a wash of the
  /// season's colour, each check-in an orb placed by when it came and how it felt, from quiet low
  /// to restless high.
  private var seasonsView: some View {
    let calendar = Calendar.current
    let season = Season.at(focus)
    let months = Self.seasonMonths(of: focus)
    let start = months.first ?? .now
    let end = calendar.date(byAdding: .month, value: 1, to: months.last ?? .now) ?? .now
    let length = end.timeIntervalSince(start)
    let inSeason = store.entries.filter { $0.date >= start && $0.date < end }
    let highlight = highlightedDays
    return levelSection("") {
      ZStack(alignment: .topLeading) {
      GeometryReader { proxy in
        let width = proxy.size.width
        let height = proxy.size.height
        ZStack(alignment: .topLeading) {
          // The season's air, with a whisper of the season before fading in from the left and the
          // season after fading out to the right, so it reads as one turn of the cycle.
          RoundedRectangle(cornerRadius: 40, style: .continuous)
            .fill(LinearGradient(stops: [
              .init(color: Self.neighbour(of: season, by: -1).dosha.color.opacity(0.3), location: 0),
              .init(color: season.dosha.color.opacity(0.3), location: 0.2),
              .init(color: season.dosha.color.opacity(0.3), location: 0.8),
              .init(color: Self.neighbour(of: season, by: 1).dosha.color.opacity(0.3), location: 1),
            ], startPoint: .leading, endPoint: .trailing))
            .mask(LinearGradient(colors: [.black, .black.opacity(0.4), .clear], startPoint: .top, endPoint: .bottom))
            .blur(radius: 18)
          ForEach(inSeason) { entry in
            let x = width * entry.date.timeIntervalSince(start) / length
            let level = Double(Energy.allCases.firstIndex(of: entry.energy) ?? 2) / Double(Energy.allCases.count - 1)
            let y = (height - 40) * (1 - level) + 12
            let isLit = highlight?.contains(calendar.startOfDay(for: entry.date)) ?? true
            // Each orb brings its day onto the thread below.
            Button {
              withAnimation(.easeInOut(duration: 0.5)) { focus = calendar.startOfDay(for: entry.date) }
            } label: {
              feelingOrb(entry.energy.color, size: 12, isTodayLead: entry.id == todayLeadID, seed: x / 40)
                .frame(width: 28, height: 28)
                .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .tapTarget()
              .opacity(isLit ? 1 : 0.4)
              .animation(.easeInOut(duration: 0.5), value: isLit)
              .position(x: x, y: y)
          }
        }
      }
      .frame(height: 190)
      }
      // The three months, each centred in its own third of the season.
      HStack(spacing: 0) {
        ForEach(months, id: \.self) { month in
          Text(month.formatted(.dateTime.month(.wide)))
            .font(.manrope(12, calendar.isDate(month, equalTo: .now, toGranularity: .month) ? .semibold : .regular, relativeTo: .caption))
            .foregroundStyle(Palette.ink.opacity(calendar.isDate(month, equalTo: .now, toGranularity: .month) ? 0.8 : 0.55))
            .frame(maxWidth: .infinity)
        }
      }

      // The same thread as Day and Week, for the day chosen above.
      let chosen = calendar.startOfDay(for: focus)
      if !(entries(on: chosen).isEmpty && notesOn(chosen).isEmpty) {
        VStack(alignment: .leading, spacing: 18) {
          timelinePart(chosen.formatted(.dateTime.weekday(.wide).month(.wide).day()),
                       feelings: entries(on: chosen).sorted { $0.date < $1.date },
                       notes: notesOn(chosen), isNow: true, isAhead: false, isWeek: true)
        }
        .padding(.top, 18)
        .overlay(alignment: .topLeading) {
          Capsule()
            .fill(LinearGradient(colors: [Palette.ink.opacity(0.1), Palette.ink.opacity(0.03)], startPoint: .top, endPoint: .bottom))
            .frame(width: 1)
            .padding(.leading, 7.5)
            .padding(.top, 24)
            .padding(.bottom, 6)
        }
        .transition(.opacity)
      } else {
        Text("Tap an orb to see that day.")
          .font(.fraunces(14, .italic, relativeTo: .footnote))
          .foregroundStyle(Palette.softInk.opacity(0.8))
          .frame(maxWidth: .infinity)
          .padding(.top, 12)
      }
    }
  }

  /// The first day of each of the three months in the season a date falls in.
  private static func seasonMonths(of date: Date) -> [Date] {
    let calendar = Calendar.current
    let month = calendar.component(.month, from: date)
    var year = calendar.component(.year, from: date)
    let startMonth: Int
    switch month {
    case 3...5: startMonth = 3
    case 6...8: startMonth = 6
    case 9...11: startMonth = 9
    default:
      startMonth = 12
      if month < 3 { year -= 1 }
    }
    let start = calendar.date(from: DateComponents(year: year, month: startMonth, day: 1)) ?? date
    return (0..<3).compactMap { calendar.date(byAdding: .month, value: $0, to: start) }
  }

  /// Steps from the year into the season a month belongs to.
  private func openSeason(containing month: Date) {
    withAnimation(.easeInOut(duration: 0.5)) {
      focus = Calendar.current.date(byAdding: .day, value: 14, to: month) ?? month
      insightPage = 0
      openEvidence = nil
      zoom = .seasons
    }
  }

  /// The year's seasons in calendar order with how many months each spans: winter's start, spring,
  /// summer, autumn, and winter again in December. The flag marks the season's main stretch.
  private static let yearChapterSpans: [(Season, Int, Bool)] = [
    (.winter, 2, false), (.spring, 3, true), (.summer, 3, true), (.autumn, 3, true), (.winter, 1, true),
  ]

  /// The seasons lived so far this year, each with a chapter.
  private var yearChapters: [Season] {
    let calendar = Calendar.current
    let year = calendar.component(.year, from: focus)
    return [.winter, .spring, .summer, .autumn].filter { season in
      store.entries.contains { calendar.component(.year, from: $0.date) == year && Season.at($0.date) == season }
    }
  }

  private func yearChapter(_ season: Season, year: Int) -> some View {
    let calendar = Calendar.current
    let felt = store.entries.filter { calendar.component(.year, from: $0.date) == year && Season.at($0.date) == season }
    let words = store.notes.filter { calendar.component(.year, from: $0.date) == year && Season.at($0.date) == season }
      .sorted { $0.date > $1.date }.first
    return VStack(alignment: .leading, spacing: 8) {
      HStack(alignment: .firstTextBaseline, spacing: 8) {
        Text(season.name)
          .font(.fraunces(20, .medium, relativeTo: .title3))
          .foregroundStyle(season.dosha.deepColor)
        Text("\(season.dosha.name) season")
          .font(.manrope(12, relativeTo: .caption))
          .foregroundStyle(season.dosha.deepColor.opacity(0.6))
      }
      Text(Self.observation(felt))
        .font(.fraunces(16, relativeTo: .callout))
        .foregroundStyle(Palette.ink.opacity(0.75))
        .fixedSize(horizontal: false, vertical: true)
      if let words {
        Button { onRevisit(words) } label: {
          Text("“\(words.text)”")
            .font(.fraunces(15, .italic, relativeTo: .callout))
            .foregroundStyle(Palette.ink.opacity(0.6))
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        .buttonStyle(.plain)
        .tapTarget()
      }
    }
    .padding(.leading, 14)
    .overlay(alignment: .leading) {
      Capsule().fill(season.dosha.color.opacity(0.7)).frame(width: 2)
    }
  }

  /// Where a date falls around the year, in months from January.
  static func yearPosition(_ date: Date) -> Double {
    let calendar = Calendar.current
    let month = Double(calendar.component(.month, from: date) - 1)
    let day = Double(calendar.component(.day, from: date) - 1)
    let days = Double(calendar.range(of: .day, in: .month, for: date)?.count ?? 30)
    return month + day / days
  }

}

/// A small feeling orb that breathes slowly, with a soft halo, like the feeling orb on Today.
private struct LivingOrb: View {
  var color: Color
  var size: CGFloat
  var isOpen: Bool
  var seed: Double

  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    TimelineView(.animation(paused: reduceMotion)) { context in
      let breath = reduceMotion ? 0 : sin(context.date.timeIntervalSinceReferenceDate * 0.9 + seed)
      ZStack {
        Circle()
          .fill(color.opacity(isOpen ? 0.6 : 0.4))
          .frame(width: size * 1.7, height: size * 1.7)
          .blur(radius: 8)
        Circle()
          .fill(color)
          .frame(width: size, height: size)
          .blur(radius: 1.5)
      }
      .scaleEffect((isOpen ? 1.2 : 1) * (1 + 0.06 * breath))
    }
  }
}

/// A small sun: a circle with eight short, gentle rays set slightly apart from it.
struct SunMark: Shape {
  func path(in rect: CGRect) -> Path {
    let center = CGPoint(x: rect.midX, y: rect.midY)
    let size = min(rect.width, rect.height)
    let core = size * 0.2
    var path = Path()
    path.addEllipse(in: CGRect(x: center.x - core, y: center.y - core, width: core * 2, height: core * 2))
    for index in 0..<8 {
      let angle = Double(index) * .pi / 4
      // Rays alternate long and short, like light rather than spokes.
      let inner = size * 0.32
      let outer = size * (index.isMultiple(of: 2) ? 0.47 : 0.41)
      path.move(to: CGPoint(x: center.x + inner * cos(angle), y: center.y + inner * sin(angle)))
      path.addLine(to: CGPoint(x: center.x + outer * cos(angle), y: center.y + outer * sin(angle)))
    }
    return path
  }
}

/// A slender crescent moon, opening to the right.
struct MoonMark: Shape {
  func path(in rect: CGRect) -> Path {
    let size = min(rect.width, rect.height)
    let r = size / 2
    let center = CGPoint(x: rect.midX, y: rect.midY)
    // The outer arc of the moon, and an inner arc offset to carve the crescent.
    let inner = CGPoint(x: center.x + r * 0.45, y: center.y - r * 0.2)
    let ri = r * 0.85
    let dx = inner.x - center.x, dy = inner.y - center.y
    let d = (dx * dx + dy * dy).squareRoot()
    let a = (r * r - ri * ri + d * d) / (2 * d)
    let h = (r * r - a * a).squareRoot()
    let mx = center.x + a * dx / d, my = center.y + a * dy / d
    let p1 = CGPoint(x: mx + h * dy / d, y: my - h * dx / d)
    let p2 = CGPoint(x: mx - h * dy / d, y: my + h * dx / d)
    func angle(_ p: CGPoint, _ c: CGPoint) -> Angle { .radians(atan2(p.y - c.y, p.x - c.x)) }
    var path = Path()
    path.addArc(center: center, radius: r, startAngle: angle(p1, center), endAngle: angle(p2, center), clockwise: true)
    path.addArc(center: inner, radius: ri, startAngle: angle(p2, inner), endAngle: angle(p1, inner), clockwise: false)
    path.closeSubpath()
    return path
  }
}

/// A level of time softening as it arrives or leaves: a little blur, a little scale, fading.
struct TimeSoftening: ViewModifier {
  var amount: Double

  func body(content: Content) -> some View {
    content
      .blur(radius: 8 * amount)
      .scaleEffect(1 - 0.03 * amount)
      .opacity(1 - amount)
  }
}

/// Your dosha at a glance, the way back into the evaluation, and the testing settings.
struct ProfileView: View {
  var onOpenResult: (Constitution) -> Void
  var onDiscover: () -> Void
  var onSettings: () -> Void

  @Environment(ReflectionStore.self) private var store

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 22) {
        Eyebrow("Profile")
        if let constitution = store.constitution {
          Text(constitution.title)
            .font(.fraunces(40, .medium, relativeTo: .largeTitle))
            .foregroundStyle(Palette.accent)
          Text(constitution.overview)
            .font(.manrope(16, relativeTo: .body))
            .foregroundStyle(Palette.softInk)
            .lineSpacing(5)
          Button("See your full result") { onOpenResult(constitution) }
            .buttonStyle(SoftButtonStyle())
          Button("Retake evaluation", action: onDiscover)
            .font(.manrope(15, .semibold, relativeTo: .subheadline))
            .foregroundStyle(Palette.accent)
        } else {
          Text("Your dosha is waiting to be discovered.")
            .font(.fraunces(28, .medium, relativeTo: .title))
            .foregroundStyle(Palette.accent)
          Button("Discover your dosha", action: onDiscover)
            .buttonStyle(SoftButtonStyle())
        }
        Button("Settings", systemImage: "slider.horizontal.3", action: onSettings)
          .font(.manrope(15, .semibold, relativeTo: .subheadline))
          .foregroundStyle(Palette.softInk)
          .padding(.top, 12)
      }
      .padding(24)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(Palette.cream.ignoresSafeArea())
  }
}

// MARK: - Reflections, laid out as one calm page per level

extension ReflectionView {
  /// The parts of the day in order, with their sign and the dosha whose hours they mostly hold.
  fileprivate static let dayParts: [(name: String, symbol: String, phase: DayPhase)] = [
    ("Morning", "sunrise", .morning), ("Afternoon", "sun.max", .afternoon), ("Evening", "moon", .evening),
  ]

  /// A faint hairline between the pattern and the level below it.
  var reflectionDivider: some View {
    Rectangle().fill(Palette.ink.opacity(0.08)).frame(height: 0.5)
  }

  /// A section's eyebrow, with a quiet note on the right.
  func reflectionHeader(_ title: String, note: String? = nil, @ViewBuilder trailing: () -> some View = { EmptyView() }) -> some View {
    HStack(alignment: .center, spacing: 4) {
      Eyebrow(title)
      Spacer()
      if let note {
        Text(note)
          .font(.manrope(15, relativeTo: .footnote))
          .foregroundStyle(Palette.softInk)
      }
      trailing()
    }
  }

  /// A heading held between its arrows on the left, "‹ YOUR WEEK ›", for stepping to an earlier or
  /// later week, season or year.
  func steppingHeader(_ title: String, atNow: Bool) -> some View {
    HStack(alignment: .center, spacing: 6) {
      faintArrowSmall("chevron.left", enabled: true) { step(-1) }
        // Each arrow keeps a full 44pt target, drawn close to the words.
        .padding(.horizontal, -16)
      Eyebrow(title)
        .padding(.leading, 6)
      faintArrowSmall("chevron.right", enabled: !atNow) { step(1) }
        .padding(.horizontal, -16)
        .padding(.leading, 6)
      Spacer(minLength: 0)
    }
    .padding(.vertical, -9)
    // The first arrow sits in the margin's line, where the eyebrows begin.
    .padding(.leading, 0)
  }

  /// Faint arrows around a quiet label, for stepping to an earlier or later week or season.
  func periodStepper(atNow: Bool) -> some View {
    HStack(spacing: 0) {
      faintArrowSmall("chevron.left", enabled: true) { step(-1) }
      faintArrowSmall("chevron.right", enabled: !atNow) { step(1) }
    }
    // Full 44pt targets, drawn where the small arrows always sat.
    .padding(.vertical, -9)
    .padding(.trailing, -9)
  }

  func faintArrowSmall(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Image(systemName: symbol)
        .font(.system(size: 11, weight: .regular))
        .foregroundStyle(Palette.accent.opacity(enabled ? 1 : 0.2))
        .frame(width: 44, height: 44)
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .tapTarget()
    .disabled(!enabled)
    .accessibilityLabel(symbol == "chevron.left" ? "Earlier" : "Later")
  }

  /// One moment hanging from a thread: a soft orb in its feeling's colour on the thread, a short
  /// line, then the words kept with the feeling quietly beneath. A feeling with no words shows as
  /// a single, smaller line.
  func threadMoment(_ moment: Moment) -> some View {
    let energy = moment.entry?.energy ?? moment.note?.energy
    let words = moment.note?.text.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let isBrief = words.isEmpty
    return Button { open(moment) } label: {
      HStack(alignment: isBrief ? .center : .firstTextBaseline, spacing: 0) {
        DataOrb(energy: energy, size: 9)
          .frame(width: 24)
          .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 5 }
        Rectangle().fill(Palette.ink.opacity(0.1)).frame(width: 8, height: 1)
          .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 5 }
          .padding(.trailing, 12)
        if isBrief {
          // A feeling with no words kept: just the feeling, quietly.
          Text(energy?.rawValue ?? "")
            .font(.fraunces(15, .italic, relativeTo: .callout))
            .foregroundStyle(energy?.textColor ?? Palette.softInk)
            .lineLimit(1)
        } else {
          // The person's own words lead; the feeling rests beneath them.
          VStack(alignment: .leading, spacing: 4) {
            Text(words)
              .font(.fraunces(16, .italic, relativeTo: .callout))
              .foregroundStyle(Palette.ink.opacity(0.85))
              .lineSpacing(2)
              .lineLimit(2)
              .multilineTextAlignment(.leading)
            if let energy {
              Text(energy.rawValue)
                .font(.manrope(12, .medium, relativeTo: .caption))
                .foregroundStyle(energy.textColor)
            }
          }
        }
        Spacer(minLength: 8)
      }
      .padding(.vertical, 4)
      .contentShape(.rect)
    }
    .buttonStyle(SoftPressStyle())
  }

  // MARK: Day

  var dayPage: some View {
    VStack(alignment: .leading, spacing: 22) {
      reflectionHeader("Your day")
      dayThread(Calendar.current.startOfDay(for: .now), allowsAdding: true)
    }
  }

  /// A day as one thread: morning, afternoon and evening, each with its moments hanging from it.
  func dayThread(_ day: Date, allowsAdding: Bool) -> some View {
    let calendar = Calendar.current
    let isToday = calendar.isDateInToday(day)
    let feelings = entries(on: day)
    let notes = notesOn(day)
    let nowPart = (DayPhase(rawValue: settings.phaseOverride) ?? .at(.now)).name
    let nowIndex = isToday ? (Self.dayParts.firstIndex { $0.name == nowPart } ?? 0) : (day < .now ? 3 : -1)
    return VStack(alignment: .leading, spacing: 22) {
      ForEach(Array(Self.dayParts.enumerated()), id: \.offset) { index, part in
        let partMoments = moments(feelings.filter { DayPhase(rawValue: $0.phase)?.name == part.name },
                                  notes.filter { DayPhase(rawValue: $0.phase)?.name == part.name })
        dayPartBlock(part, moments: partMoments, isNow: index == nowIndex,
                     isAhead: index > nowIndex, allowsAdding: allowsAdding && index == nowIndex)
      }
    }
    .overlay(alignment: .topLeading) {
      Capsule()
        .fill(Palette.ink.opacity(0.1))
        .frame(width: 1)
        .padding(.leading, 11.5)
        .padding(.top, 20)
        .padding(.bottom, 10)
    }
  }

  /// Names one suggestion: today, this part of the day, this feeling.
  func suggestionKey(_ feeling: Energy) -> String {
    let phase = DayPhase(rawValue: settings.phaseOverride) ?? .at(.now)
    return "\(Calendar.current.startOfDay(for: .now).timeIntervalSince1970)-\(phase.rawValue)-\(feeling.rawValue)"
  }

  /// How the person feels this part of the day: just chosen on Today, or kept with a reflection.
  var currentFeeling: Energy? {
    if let pending = store.pendingEnergy { return pending }
    let phase = DayPhase(rawValue: settings.phaseOverride) ?? .at(.now)
    guard let today = store.today, today.phase == phase.rawValue else { return nil }
    return today.energy
  }

  func dayPartBlock(_ part: (name: String, symbol: String, phase: DayPhase), moments: [Moment],
                    isNow: Bool, isAhead: Bool, allowsAdding: Bool) -> some View {
    let dosha = Dosha.at(hour: part.phase.representativeHour)
    return VStack(alignment: .leading, spacing: 14) {
      // The part of the day, beside its icon.
      HStack(spacing: 12) {
        Image(systemName: part.symbol)
          .font(.system(size: 15, weight: .light))
          .foregroundStyle(isNow ? dosha.softInk : Palette.ink.opacity(isAhead ? 0.35 : 0.55))
          .frame(width: 24, height: 24)
        Text(part.name.uppercased())
          .font(.manrope(12, .semibold, relativeTo: .caption2)).tracking(1.4)
          .foregroundStyle(Palette.ink.opacity(isNow ? 0.9 : 0.75))
      }
      // Each moment hangs from the thread by a short line, indented beside it.
      ForEach(moments) { moment in
        threadMoment(moment)
      }
      // In the part of the day you're in: what may help with how you feel, then a place to reflect.
      if allowsAdding, let feeling = currentFeeling, suggestionKey(feeling) != dismissedSuggestion {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
          (Text("Feeling \(feeling.rawValue): ").foregroundStyle(feeling.textColor)
            + Text(TodayView.response(to: feeling, in: dosha)).foregroundStyle(Palette.ink.opacity(0.8)))
            .font(.manrope(15, relativeTo: .subheadline))
            .lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
          Spacer(minLength: 0)
          // Set it aside; a different feeling brings a new one.
          Button("Remove suggestion", systemImage: "xmark") {
            withAnimation(.easeInOut(duration: 0.3)) { dismissedSuggestion = suggestionKey(feeling) }
          }
          .labelStyle(.iconOnly)
          .font(.system(size: 11, weight: .medium))
          .foregroundStyle(Palette.ink.opacity(0.45))
          .buttonStyle(.plain)
          .tapTarget()
        }
        .padding(.leading, 44)
        .transition(.opacity)
      }
      if allowsAdding {
        // Hanging from the thread like the moments above it, a short line in from the thread.
        Button(action: onReflect) {
          HStack(spacing: 0) {
            Circle()
              .stroke(Palette.ink.opacity(0.3), lineWidth: 1)
              .frame(width: 10, height: 10)
              .frame(width: 24)
            Rectangle().fill(Palette.ink.opacity(0.1)).frame(width: 8, height: 1)
              .padding(.trailing, 12)
            Text("Add a reflection")
              .linkStyle(Palette.ink.opacity(0.75), size: 16)
          }
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .tapTarget()
      }
    }
  }

  // MARK: Week

  var weekPage: some View {
    let calendar = Self.weekCalendar
    let start = calendar.dateInterval(of: .weekOfYear, for: focus)?.start ?? focus
    let days = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    let weeksBack = calendar.dateComponents([.weekOfYear], from: calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now, to: start).weekOfYear ?? 0
    let chosen = days.first { calendar.isDate($0, inSameDayAs: focus) } ?? days[0]
    return VStack(alignment: .leading, spacing: 22) {
      steppingHeader("Your week", atNow: weeksBack == 0)
      VStack(alignment: .leading, spacing: 22) {
        weekGrid(days, chosen: chosen)
        VStack(alignment: .leading, spacing: 14) {
          Eyebrow(chosen.formatted(.dateTime.weekday(.wide)))
          dayThread(chosen, allowsAdding: false)
        }
      }
      .id(start)
      .transition(periodSlide)
    }
  }

  func weekGrid(_ days: [Date], chosen: Date) -> some View {
    let calendar = Calendar.current
    let highlight = highlightedDays
    return HStack(alignment: .top, spacing: 0) {
      VStack(alignment: .leading, spacing: 0) {
        Color.clear.frame(height: 26)
        ForEach(Self.dayParts, id: \.name) { part in
          Image(systemName: part.symbol).font(.system(size: 13, weight: .light))
            .foregroundStyle(Palette.ink.opacity(0.55)).frame(width: 18)
            .frame(height: 44)
            .accessibilityLabel(part.name)
        }
      }
      .frame(width: 34, alignment: .leading)
      ForEach(days, id: \.self) { day in
        let isChosen = calendar.isDate(day, inSameDayAs: chosen)
        let isLit = highlight?.contains(calendar.startOfDay(for: day)) ?? true
        VStack(spacing: 0) {
          Text(day.formatted(.dateTime.weekday(.narrow)))
            .font(.manrope(12, isChosen ? .bold : .medium, relativeTo: .caption2))
            .foregroundStyle(Palette.ink.opacity(isChosen ? 0.9 : 0.75))
            .frame(height: 26)
          ForEach(Self.dayParts, id: \.name) { part in
            let felt = entries(on: day).filter { DayPhase(rawValue: $0.phase)?.name == part.name }
            ZStack {
              if let last = felt.last {
                DataOrb(energy: last.energy, size: 12, isLit: isLit)
              } else {
                Circle().fill(Palette.ink.opacity(day > .now ? 0.05 : 0.1)).frame(width: 4, height: 4)
              }
            }
            .frame(height: 44)
          }
        }
        .frame(maxWidth: .infinity)
        .background {
          if isChosen { Capsule().fill(Color.white.opacity(0.35)).padding(.horizontal, 3) }
        }
        .contentShape(.rect)
        .onTapGesture { withAnimation(.easeInOut(duration: 0.5)) { focus = day } }
      }
    }
  }

  // MARK: Season

  var seasonPage: some View {
    let calendar = Calendar.current
    let season = Season.at(focus)
    let months = Self.seasonMonths(of: focus)
    let start = months.first ?? .now
    let end = calendar.date(byAdding: .month, value: 1, to: months.last ?? .now) ?? .now
    let atNow = Season.at(.now) == season && Date.now >= start && Date.now < end
    let notes = store.notes.filter { $0.date >= start && $0.date < end }.sorted { $0.date > $1.date }
    let week = Self.weekCalendar
    let thisWeek = week.dateInterval(of: .weekOfYear, for: .now)?.start
    return VStack(alignment: .leading, spacing: 22) {
      steppingHeader(season.name, atNow: atNow)
      VStack(alignment: .leading, spacing: 22) {
        timeChart(start: start, end: end, months: months, chosen: chosenMonth(in: months), narrow: false) { month in
          // Tap a month to bring its words into view below.
          withAnimation(.easeInOut(duration: 0.4)) { seasonMonth = month }
          scrollTarget = Self.threadID(month)
        }
        reflectionDivider
        if !notes.isEmpty {
          // Each month a title, its weeks the stops along the thread.
          sectionedThread(notes,
            section: { calendar.dateInterval(of: .month, for: $0)?.start ?? $0 },
            title: { $0.formatted(.dateTime.month(.wide)) },
            stop: { week.dateInterval(of: .weekOfYear, for: $0)?.start ?? $0 },
            stopLabel: { $0 == thisWeek ? "This week" : "Week of \(Self.ordinalDay($0))" },
            isNow: { $0 == thisWeek }) { stop, inStop in
              withAnimation(.easeInOut(duration: 0.5)) {
                focus = inStop.first?.date ?? stop
                zoom = .weeks
              }
            }
        }
      }
      .id(start)
      .transition(periodSlide)
    }
  }

  // MARK: Year

  var yearPage: some View {
    let calendar = Calendar.current
    let year = calendar.component(.year, from: focus)
    let start = calendar.date(from: DateComponents(year: year, month: 1, day: 1)) ?? .now
    let end = calendar.date(byAdding: .year, value: 1, to: start) ?? .now
    let months = (0..<12).compactMap { calendar.date(byAdding: .month, value: $0, to: start) }
    let atNow = calendar.component(.year, from: .now) == year
    let notes = store.notes.filter { $0.date >= start && $0.date < end }.sorted { $0.date > $1.date }
    let thisMonth = calendar.dateInterval(of: .month, for: .now)?.start
    return VStack(alignment: .leading, spacing: 22) {
      steppingHeader(String(year), atNow: atNow)
      VStack(alignment: .leading, spacing: 22) {
        VStack(spacing: 6) {
          timeChart(start: start, end: end, months: months, chosen: atNow ? thisMonth : nil, narrow: true) { month in
            openSeason(containing: month)
            seasonMonth = month
          }
          // The seasons as quiet chapters beneath their months, in their dosha's colours; tap one to
          // step into it. December's sliver of winter carries no second label.
          GeometryReader { proxy in
            HStack(spacing: 0) {
              ForEach(Array(Self.yearChapterSpans.enumerated()), id: \.offset) { index, span in
                let first = Self.yearChapterSpans.prefix(index).reduce(0) { $0 + $1.1 }
                Button { openSeason(containing: months[min(first, 11)]) } label: {
                  Text(span.1 > 1 ? span.0.name : "")
                    .font(.fraunces(14, relativeTo: .footnote))
                    .foregroundStyle(span.0.dosha.softInk)
                    .lineLimit(1)
                    .frame(width: proxy.size.width * CGFloat(span.1) / 12)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .tapTarget()
              }
            }
          }
          .frame(height: 20)
          .padding(.leading, 34)
        }
        reflectionDivider
        if !notes.isEmpty {
          // Each season a title, its months the stops, a few words from each.
          sectionedThread(notes,
            section: { Self.seasonMonths(of: $0).first ?? $0 },
            title: { Season.at($0).name },
            stop: { calendar.dateInterval(of: .month, for: $0)?.start ?? $0 },
            stopLabel: { $0.formatted(.dateTime.month(.wide)) },
            isNow: { $0 == thisMonth },
            perStop: 3) { stop, _ in
              openSeason(containing: stop)
              seasonMonth = stop
            }
        }
      }
      .id(start)
      .transition(periodSlide)
    }
  }

  /// The month in view on the season chart: the one tapped, else this month, else the season's last.
  func chosenMonth(in months: [Date]) -> Date {
    let calendar = Calendar.current
    if let seasonMonth, months.contains(where: { calendar.isDate($0, equalTo: seasonMonth, toGranularity: .month) }) {
      return seasonMonth
    }
    return months.first { calendar.isDate($0, equalTo: .now, toGranularity: .month) }
      ?? months.last { $0 <= .now } ?? months.first ?? .now
  }

  static func threadID(_ date: Date) -> String { "thread-\(Int(date.timeIntervalSince1970))" }

  /// A week or season slides in from the side it was stepped towards, like turning a page.
  var periodSlide: AnyTransition {
    .asymmetric(
      insertion: .opacity.combined(with: .offset(x: periodDirection >= 0 ? 60 : -60)),
      removal: .opacity.combined(with: .offset(x: periodDirection >= 0 ? -60 : 60)))
  }

  /// Reflections on threads like the day's: a title for each section (a month or a season), stops
  /// along its thread (weeks or months), and the words hanging from them. Tap a stop to step into it.
  func sectionedThread(_ notes: [ReflectionNote],
                       section: @escaping (Date) -> Date, title: @escaping (Date) -> String,
                       stop: @escaping (Date) -> Date, stopLabel: @escaping (Date) -> String,
                       isNow: @escaping (Date) -> Bool, perStop: Int = .max,
                       onStop: @escaping (Date, [ReflectionNote]) -> Void) -> some View {
    // Newest first, kept in order: sections, then their stops.
    var sections: [(Date, [(Date, [ReflectionNote])])] = []
    // A stop belongs to the section it begins in (a week that starts in September stays there),
    // unless that section falls outside the time in view.
    let inView = Set(notes.map { section($0.date) })
    for note in notes {
      let stopKey = stop(note.date)
      let key = inView.contains(section(stopKey)) ? section(stopKey) : section(note.date)
      if sections.last?.0 != key { sections.append((key, [])) }
      if sections[sections.count - 1].1.last?.0 != stopKey { sections[sections.count - 1].1.append((stopKey, [])) }
      let last = sections[sections.count - 1].1.count - 1
      sections[sections.count - 1].1[last].1.append(note)
    }
    return VStack(alignment: .leading, spacing: 32) {
      ForEach(sections, id: \.0) { sectionDate, stops in
        VStack(alignment: .leading, spacing: 14) {
          Eyebrow(title(sectionDate))
          VStack(alignment: .leading, spacing: 22) {
            ForEach(stops, id: \.0) { stopDate, inStop in
              let now = isNow(stopDate)
              VStack(alignment: .leading, spacing: 14) {
                Button { onStop(stopDate, inStop) } label: {
                  HStack(spacing: 12) {
                    Circle()
                      .stroke(Palette.ink.opacity(now ? 0.45 : 0.3), lineWidth: 1)
                      .frame(width: 8, height: 8)
                      .frame(width: 24, height: 24)
                    Text(stopLabel(stopDate).uppercased())
                      .font(.manrope(12, .semibold, relativeTo: .caption2)).tracking(1.4)
                      .foregroundStyle(Palette.ink.opacity(now ? 0.9 : 0.75))
                  }
                  .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .tapTarget()
                ForEach(inStop.prefix(perStop)) { note in
                  threadMoment(Moment(id: note.id.uuidString, entry: nil, note: note))
                }
              }
            }
          }
          .overlay(alignment: .topLeading) {
            Capsule()
              .fill(Palette.ink.opacity(0.1))
              .frame(width: 1)
              .padding(.leading, 11.5)
              .padding(.top, 20)
              .padding(.bottom, 10)
          }
        }
        .id(Self.threadID(sectionDate))
      }
    }
  }

  /// The time in view as a field of feelings: each check-in a small orb in the row of its part of
  /// the day, like the week's grid, with the months beneath when there's room. Tap a month to open it.
  func timeChart(start: Date, end: Date, months: [Date], chosen: Date?, narrow: Bool,
                 onMonth: @escaping (Date) -> Void) -> some View {
    let calendar = Calendar.current
    let length = end.timeIntervalSince(start)
    let inSeason = store.entries.filter { $0.date >= start && $0.date < end }
    let highlight = highlightedDays
    let rowHeight: CGFloat = 44
    return HStack(alignment: .top, spacing: 0) {
      // The parts of the day, as in the week.
      VStack(alignment: .leading, spacing: 0) {
        ForEach(Self.dayParts, id: \.name) { part in
          Image(systemName: part.symbol).font(.system(size: 13, weight: .light))
            .foregroundStyle(Palette.ink.opacity(0.55)).frame(width: 18)
            .frame(height: rowHeight)
            .accessibilityLabel(part.name)
        }
      }
      .frame(width: 34, alignment: .leading)
      VStack(spacing: 10) {
        GeometryReader { proxy in
          let width = proxy.size.width
          ZStack(alignment: .topLeading) {
            ForEach(inSeason) { entry in
              let x = width * entry.date.timeIntervalSince(start) / length
              let row = Self.dayParts.firstIndex { $0.name == DayPhase(rawValue: entry.phase)?.name } ?? 1
              let isLit = highlight?.contains(calendar.startOfDay(for: entry.date)) ?? true
              Button { if let note = note(for: entry) { onRevisit(note) } else { onRevisitFeeling(entry) } } label: {
                DataOrb(energy: entry.energy, size: narrow ? 7 : 9, isLit: isLit)
                  .frame(width: 24, height: 24)
                  .contentShape(.circle)
              }
              .buttonStyle(.plain)
              .tapTarget()
              .position(x: min(max(x, 6), width - 6), y: rowHeight * (CGFloat(row) + 0.5))
            }
          }
        }
        .frame(height: rowHeight * CGFloat(Self.dayParts.count))
        if !narrow {
          HStack(spacing: 0) {
            ForEach(months, id: \.self) { month in
              let isChosen = chosen.map { calendar.isDate(month, equalTo: $0, toGranularity: .month) } ?? false
              Button { onMonth(month) } label: {
                // Each month in the colour of its season's dosha, as the seasons are in the year.
                Text(month.formatted(.dateTime.month(.wide)))
                  .font(.manrope(12, isChosen ? .semibold : .regular, relativeTo: .caption))
                  .foregroundStyle(Season.at(month).dosha.softInk)
                  .frame(maxWidth: .infinity)
                  .padding(.vertical, 6)
                  .contentShape(.rect)
              }
              .buttonStyle(.plain)
              .tapTarget()
              .disabled(month > .now)
              .accessibilityHint("Opens this month")
              .accessibilityAddTraits(isChosen ? .isSelected : [])
            }
          }
        }
      }
    }
  }
}

/// A quiet press: the row softens and settles slightly, a hint it opens without an icon.
struct SoftPressStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .opacity(configuration.isPressed ? 0.55 : 1)
      .scaleEffect(configuration.isPressed ? 0.985 : 1, anchor: .leading)
      .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
  }
}

/// A feeling as a small orb in charts and threads: a soft core in the feeling's own colour with a
/// gentle glow. Moments outside the pattern in view rest quieter.
struct DataOrb: View {
  var energy: Energy?
  var size: CGFloat
  var isLit = true

  var body: some View {
    let color = energy?.color ?? Palette.sand
    Circle()
      .fill(color)
      .frame(width: size, height: size)
      .shadow(color: color.opacity(0.6), radius: size * 0.3)
      .opacity(isLit ? 1 : 0.4)
  }
}
