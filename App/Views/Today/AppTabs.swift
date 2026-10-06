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
  @State private var clockMode: ClockMode = .day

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

  /// The onward link from a learn pop-up: to your dosha's (or doshas') qualities in the lotus.
  private var seeQualitiesTitle: String {
    guard let constitution = reflections.constitution else { return "Discover your dosha" }
    return constitution.dominant.count > 1 ? "See your doshas' qualities" : "See your dosha's qualities"
  }

  /// The evaluation and its reveal are focused moments, so the tab bar steps aside.
  private var showsTabBar: Bool { !(tab == .dosha && !path.isEmpty) }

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
          onExplore: {
            tab = .dosha
            path = reflections.constitution.map { [.explore($0)] } ?? []
          },
          onReveal: { constitution in
            tab = .dosha
            path = [.result(constitution)]
          },
          learning: $learning,
          onOpenQuestion: { withAnimation(.easeOut(duration: 0.3)) { isAskingQuestion = true } },
          onOpenClock: {
            clockMode = .day
            withAnimation(.easeOut(duration: 0.3)) { isShowingClock = true }
          }
        )
      case .dosha:
        ContentView(path: $path, isShowingSettings: $isShowingSettings)
      case .reflection:
        ReflectionView(
          onReflect: { withAnimation(.easeOut(duration: 0.3)) { isReflecting = true } },
          onRevisit: { note in withAnimation(.easeOut(duration: 0.3)) { revisiting = note } }
        )
      }
    }
    .frame(maxHeight: .infinity)
    if showsTabBar {
      FloatingTabBar(selection: $tab, glowColor: tab == .today ? currentPhase.orb[0] : Palette.starburst)
        .padding(.top, 6)
        .background(tab == .today ? Color.clear : Palette.cream)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
    }
    .background {
      // On Today the sky fills the whole screen, behind the tab bar as well.
      if tab == .today {
        TodaySky(obstacles: skyObstacles)
      } else {
        Palette.cream.ignoresSafeArea()
      }
    }
    .onPreferenceChange(SkyObstacleKey.self) { skyObstacles = $0 }
    .overlay {
      // Learn-more pops up over the whole screen, tab bar included.
      if let topic = learning {
        LearnOverlay(
          topic: topic,
          constitution: reflections.constitution,
          link: (seeQualitiesTitle, {
            withAnimation(.easeIn(duration: 0.25)) { learning = nil }
            tab = .dosha
            path = reflections.constitution.map { [.explore($0)] } ?? []
          }),
          onOpenClock: {
            if case .season = topic { clockMode = .year } else { clockMode = .day }
            withAnimation(.easeInOut(duration: 0.3)) {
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
      // The Ayurvedic clock, from the sky's arc.
      if isShowingClock {
        ClockOverlay(
          phase: currentPhase,
          season: currentSeason,
          hour: currentHour,
          constitution: reflections.constitution,
          startingMode: clockMode,
          onClose: { withAnimation(.easeIn(duration: 0.25)) { isShowingClock = false } }
        )
        .transition(.opacity.combined(with: .scale(scale: 0.96)))
      }
      // A kept reflection, opened again.
      if let note = revisiting {
        RevisitOverlay(note: note, onClose: { withAnimation(.easeIn(duration: 0.25)) { revisiting = nil } })
          .id(note.id)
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
  @Namespace private var glow

  var body: some View {
    HStack(spacing: 6) {
      ForEach(AppTab.allCases, id: \.self) { tab in
        Button {
          withAnimation(.easeInOut(duration: 0.4)) { selection = tab }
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
              .foregroundStyle(selection == tab ? Palette.accent : Palette.softInk.opacity(0.75))
          }
          .frame(width: 60, height: 50)
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(selection == tab ? .isSelected : [])
      }
    }
    .padding(.horizontal, 10)
    .padding(.vertical, 4)
    .background {
      Capsule()
        .fill(.ultraThinMaterial)
        .overlay(Capsule().fill(Palette.cream.opacity(0.55)))
        .overlay(Capsule().strokeBorder(Palette.line, lineWidth: 0.75))
        .shadow(color: Palette.ink.opacity(0.08), radius: 16, y: 6)
    }
    .padding(.bottom, 6)
    .frame(maxWidth: .infinity)
  }

  @ViewBuilder
  private func icon(_ tab: AppTab) -> some View {
    switch tab {
    case .today: Image(systemName: "sun.max").font(.system(size: 21, weight: .light))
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

  @Environment(ReflectionStore.self) private var store
  /// Days the person has opened or folded, against how they start.
  @State private var toggled: Set<Date> = []
  /// Reflections opened to their full words.
  @State private var expandedNotes: Set<UUID> = []
  /// Days whose earlier reflections have been unfolded.
  @State private var showingAllNotes: Set<Date> = []

  /// Today and yesterday start open, today with its open step for the next reflection; every other
  /// day starts folded.
  /// A tap on a day's name or orbs flips it.
  private func startsOpen(_ day: Date) -> Bool {
    Calendar.current.isDateInToday(day) || Calendar.current.isDateInYesterday(day)
  }

  private func isFolded(_ day: Date) -> Bool { startsOpen(day) == toggled.contains(day) }

  private func toggle(_ day: Date) {
    withAnimation(.easeInOut(duration: 0.5)) {
      if toggled.contains(day) { toggled.remove(day) } else { toggled.insert(day) }
    }
  }
  /// The season orb whose day and words are showing.
  @State private var openOrb: UUID?
  /// How far back the page is looking: days, weeks, months, seasons or the year.
  @State private var zoom: Zoom = .days
  @State private var lastZoom = Date.distantPast
  /// The live pinch, for a gentle sense of stepping back or in.
  @GestureState private var pinch: CGFloat = 1
  /// Where to scroll after moving closer: a day or a week.
  @State private var scrollTarget: String?
  /// Shared by every level, so a day's orb glides to its place in the next.
  @Namespace private var timeSpace

  private static func dayID(_ day: Date) -> String { "day-\(Int(day.timeIntervalSince1970))" }
  private static func weekID(_ start: Date) -> String { "week-\(Int(start.timeIntervalSince1970))" }

  /// Moves closer to a day: opens the Day level there, unfolding it if it was folded.
  private func goCloser(to day: Date) {
    let day = Calendar.current.startOfDay(for: day)
    if startsOpen(day) { toggled.remove(day) } else { toggled.insert(day) }
    withAnimation(.easeInOut(duration: 0.6)) { zoom = .days }
    Task {
      try? await Task.sleep(for: .milliseconds(700))
      scrollTarget = Self.dayID(day)
    }
  }

  /// Moves closer to the week a day fell in.
  private func goCloser(toWeekOf day: Date) {
    guard let start = Self.weekCalendar.dateInterval(of: .weekOfYear, for: day)?.start else { return }
    withAnimation(.easeInOut(duration: 0.6)) { zoom = .weeks }
    Task {
      try? await Task.sleep(for: .milliseconds(700))
      scrollTarget = Self.weekID(start)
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

  /// Days noticed within the last week, newest first.
  private var lastSevenDays: [Date] {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: .now)
    return days.filter { (calendar.dateComponents([.day], from: $0, to: today).day ?? 0) < 7 }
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
    case .weeks: return Self.weekCalendar.dateInterval(of: .weekOfYear, for: now) ?? DateInterval(start: now, duration: 604_800)
    case .months: return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, duration: 2_592_000)
    case .seasons:
      let months = Self.seasonMonths(of: now)
      let end = calendar.date(byAdding: .month, value: 1, to: months.last ?? now) ?? now
      return DateInterval(start: months.first ?? now, end: end)
    case .year: return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, duration: 31_536_000)
    }
  }

  /// The summary's title and the line beneath it, for the level in view.
  private func summaryTitles() -> (String, String) {
    let calendar = Calendar.current
    let now = Date.now
    let season = Season.at(now)
    switch zoom {
    case .days:
      let hour = Double(calendar.component(.hour, from: now)) + Double(calendar.component(.minute, from: now)) / 60
      return ("Your day so far", "\(Dosha.at(hour: hour).name) \(DayPhase.at(now).name.lowercased())")
    case .weeks: return ("Your week so far", "")
    case .months: return ("Your month so far", "")
    case .seasons: return ("Your \(season.name.lowercased()) so far", "\(season.dosha.name) season")
    case .year: return ("Your year so far", "")
    }
  }

  /// A look back over the time in view: how the person tended to feel in each part of the day, the
  /// feelings as glowing orbs, and their words, revealed one orb at a time.
  @ViewBuilder
  private var levelSummary: some View {
    let calendar = Calendar.current
    let season = Season.at(.now)
    let span = summarySpan()
    let entries = store.entries.filter { span.contains($0.date) }.sorted { $0.date < $1.date }
    let notes = store.notes.filter { span.contains($0.date) }
    let (title, subtitle) = summaryTitles()
    VStack(alignment: .leading, spacing: 14) {
        // The page's gentle lead: the time in view, with its dosha or dates beside it.
        ViewThatFits(in: .horizontal) {
          HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(title)
              .font(.fraunces(25, .medium, relativeTo: .title2))
              .foregroundStyle(season.dosha.deepColor)
            if !subtitle.isEmpty {
              Text(subtitle)
                .font(.manrope(13, .medium, relativeTo: .footnote))
                .foregroundStyle(season.dosha.deepColor.opacity(0.6))
            }
          }
          .fixedSize()
          VStack(alignment: .leading, spacing: 4) {
            Text(title)
              .font(.fraunces(25, .medium, relativeTo: .title2))
              .foregroundStyle(season.dosha.deepColor)
            if !subtitle.isEmpty {
              Text(subtitle)
                .font(.manrope(13, .medium, relativeTo: .footnote))
                .foregroundStyle(season.dosha.deepColor.opacity(0.6))
            }
          }
        }
        if entries.isEmpty {
          Text(zoom == .days ? "Nothing noticed yet today." : "Nothing noticed yet.")
            .font(.fraunces(16, .italic, relativeTo: .callout))
            .foregroundStyle(Palette.softInk)
        } else {
        Text(Self.observation(entries, singleDay: zoom == .days))
          .font(.fraunces(16, .italic, relativeTo: .callout))
          .foregroundStyle(Palette.ink.opacity(0.85))
          .lineSpacing(4)
          .fixedSize(horizontal: false, vertical: true)
        // The season's feelings, oldest to newest, as glowing orbs. Tap one to see the day and the
        // words kept with it; the words stay hidden until then.
        HStack(spacing: 6) {
          ForEach(Array(entries.suffix(9).enumerated()), id: \.element.id) { index, entry in
            Button {
              withAnimation(.easeInOut(duration: 0.4)) { openOrb = openOrb == entry.id ? nil : entry.id }
            } label: {
              LivingOrb(color: entry.energy.color, size: 20, isOpen: openOrb == entry.id, seed: Double(index))
                .frame(width: 30, height: 40)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Feeling \(entry.energy.rawValue), \(Self.dayLabel(calendar.startOfDay(for: entry.date)))")
          }
        }
        if let id = openOrb, let entry = entries.first(where: { $0.id == id }) {
          let day = calendar.startOfDay(for: entry.date)
          let words = notes.filter { calendar.isDate($0.date, inSameDayAs: entry.date) }
          VStack(alignment: .leading, spacing: 8) {
            Text("Feeling \(entry.energy.rawValue) · \(Self.dayLabel(day)), \(DayPhase(rawValue: entry.phase)?.name.lowercased() ?? "")")
              .font(.manrope(13, .medium, relativeTo: .footnote))
              .foregroundStyle(Palette.ink.opacity(0.7))
            ForEach(words) { note in
              Button { onRevisit(note) } label: {
                Text("“\(note.text)”")
                  .font(.fraunces(16, .italic, relativeTo: .callout))
                  .foregroundStyle(Palette.ink.opacity(0.8))
                  .multilineTextAlignment(.leading)
                  .fixedSize(horizontal: false, vertical: true)
              }
              .buttonStyle(.plain)
            }
          }
          .transition(.opacity.combined(with: .offset(y: 4)))
        }
        }
      }
      .padding(.top, 18)
      .padding(.bottom, 4)
      .frame(maxWidth: .infinity, alignment: .leading)
      // No card: a soft wash of the season's dosha colour (lavender for Vata) that melts into the page.
      .background {
        // Drawn in a frame wider and taller than the summary, so its fading edges are never cut.
        GeometryReader { proxy in
          ZStack {
            Ellipse()
              .fill(season.dosha.color.opacity(0.55))
              .padding(.horizontal, 40)
              .padding(.vertical, 60)
              .blur(radius: 44)
            Ellipse()
              .fill(season.dosha.color.opacity(0.3))
              .padding(80)
              .offset(x: 70, y: 24)
              .blur(radius: 50)
          }
          .frame(width: proxy.size.width + 160, height: proxy.size.height + 140)
          // Fading softly at its edges and away below, so the page seems to emerge from the season's colour.
          .mask {
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.22),
                                   .init(color: .black, location: 0.5), .init(color: .clear, location: 1)],
                           startPoint: .top, endPoint: .bottom)
          }
          .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .allowsHitTesting(false)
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
    // Today and yesterday share the same quiet label and open thread.
    let isRecent = isToday || calendar.isDateInYesterday(day)
    let feelings = entries(on: day).sorted { $0.date < $1.date }
    let notes = store.notes.filter { calendar.isDate($0.date, inSameDayAs: day) }.sorted { $0.date < $1.date }
    let isFolded = isFolded(day)
    let showsAll = showingAllNotes.contains(day) || notes.count < 2
    let shown = showsAll ? notes : Array(notes.suffix(1))
    // How many steps the thread joins: earlier beads, shown words (or the feeling sentence), the open step.
    let steps = (showsAll ? 0 : 1) + max(shown.count, 1) + (isToday ? 1 : 0)
    return VStack(alignment: .leading, spacing: isFolded ? 0 : (isRecent ? 14 : 20)) {
      // Today keeps a quiet label; earlier days show their name and, beside it, how they felt.
      if isRecent {
        // Tap the quiet label to fold the day, as with the others.
        Button { toggle(day) } label: {
          levelHeading(Self.dayLabel(day))
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
      } else {
      Button { toggle(day) } label: {
        HStack(alignment: .center, spacing: 12) {
          Text(Self.dayLabel(day))
            .font(.fraunces(isToday ? 22 : 18, isToday ? .medium : .regular, relativeTo: .headline))
            .foregroundStyle(Palette.ink.opacity(isToday ? 1 : (isFolded ? 0.7 : 0.9)))
          HStack(spacing: -3) {
            ForEach(Array(feelings.enumerated()), id: \.element.id) { index, entry in
              Circle()
                .fill(entry.energy.color)
                .frame(width: isToday ? 16 : 14, height: isToday ? 16 : 14)
                .blur(radius: 2)
                // The day's first feeling travels between levels.
                .matchedGeometryEffect(id: index == 0 ? AnyHashable(day) : AnyHashable(entry.id), in: timeSpace)
            }
            if isFolded && !notes.isEmpty {
              Circle().fill(Palette.ink.opacity(0.25)).frame(width: 5, height: 5).padding(.leading, 8)
            }
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityLabel("\(Self.dayLabel(day)), \(feelings.map(\.energy.rawValue).joined(separator: ", "))")
      .accessibilityHint(isFolded ? "Opens this day" : "Folds this day")
      }

      if !isFolded {
        // The day as one thread: earlier words as beads, the latest words, and on today, an open step.
        VStack(alignment: .leading, spacing: 22) {
          if notes.isEmpty {
            // No words that day: a quiet sentence of how it felt instead.
            let sentence = feelings.map { "\($0.energy.rawValue) in the \(DayPhase(rawValue: $0.phase)?.name.lowercased() ?? "day")" }.joined(separator: ", ")
            HStack(spacing: 14) {
              Color.clear.frame(width: 16, height: 8)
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
                    Circle()
                      .fill(earlier.energy?.color ?? Palette.sand)
                      .frame(width: 8, height: 8)
                      .shadow(color: (earlier.energy?.color ?? Palette.sand).opacity(0.6), radius: 3)
                  }
                }
                .frame(width: 16)
                .padding(.vertical, 2)
                .contentShape(.rect)
              }
              .buttonStyle(.plain)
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
            .accessibilityHint("Opens today's reflection")
          }
        }
        // A faint thread running behind the beads, dots and the open step, when there's more than one.
        .overlay(alignment: .topLeading) {
          if steps > 1 {
            Capsule()
              .fill(Palette.ink.opacity(0.08))
              .frame(width: 1.2)
              .padding(.leading, 7.4)
              .padding(.vertical, 8)
          }
        }
        .transition(.opacity)
      }
    }
    // More space around each day, a little more still around today.
    .padding(.top, isRecent ? 14 : (isFolded ? 20 : 24))
    .padding(.bottom, isFolded ? 20 : (isRecent ? 28 : 24))
    .id(Self.dayID(day))
    .frame(maxWidth: .infinity, alignment: .leading)
    .overlay(alignment: .bottom) {
      Rectangle().fill(Palette.ink.opacity(0.07)).frame(height: 0.8)
    }
  }

  /// One reflection, the words first and aligned with their dot, the feeling and time softly beneath.
  /// A single fading line until tapped; then the full words, with Edit to the right.
  private func noteRow(_ note: ReflectionNote, caption: String?) -> some View {
    let isOpen = expandedNotes.contains(note.id)
    return HStack(alignment: .top, spacing: 14) {
      // The dot's colour carries the feeling, level with the first line of words.
      Circle()
        .fill(note.energy?.color ?? Palette.sand)
        .frame(width: isOpen ? 10 : 8, height: isOpen ? 10 : 8)
        .frame(width: 16, height: 16)
        .padding(.top, 7 * LayoutScale.factor)
      VStack(alignment: .leading, spacing: 8) {
        if isOpen {
          Text(note.text)
            .font(.fraunces(21, .italic, relativeTo: .body))
            .foregroundStyle(Palette.ink.opacity(0.9))
            .lineSpacing(7)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        } else {
          // A single line that runs on and fades away, rather than ending in an ellipsis.
          // Held in an overlay so its full length never widens the page.
          Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: 28 * LayoutScale.factor)
            .overlay(alignment: .leading) {
              Text(note.text)
                .font(.fraunces(19, .italic, relativeTo: .body))
                .foregroundStyle(Palette.ink.opacity(0.9))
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
              .font(.manrope(11, .medium, relativeTo: .caption))
              .foregroundStyle(Palette.softInk.opacity(0.75))
          }
          Spacer()
          // Once open, the reflection can be edited, from the right.
          if isOpen {
            Button { onRevisit(note) } label: {
              Text("Edit")
                .font(.fraunces(14, .italic, relativeTo: .footnote))
                .foregroundStyle(Palette.ink.opacity(0.6))
                .overlay(alignment: .bottom) {
                  Line()
                    .stroke(style: StrokeStyle(lineWidth: 0.8, dash: [1.5, 2.5]))
                    .frame(height: 1)
                    .offset(y: 3)
                    .foregroundStyle(Palette.ink.opacity(0.35))
                }
                .padding(.leading, 12)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .transition(.opacity)
          }
        }
      }
      Spacer(minLength: 0)
    }
    .contentShape(.rect)
    .onTapGesture {
      withAnimation(.easeInOut(duration: 0.4)) {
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
        Eyebrow("Reflection")
        Text("How your days have felt")
          .font(.fraunces(34, .medium, relativeTo: .largeTitle))
          .foregroundStyle(Palette.accent)
        if store.entries.isEmpty && store.notes.isEmpty {
          Text("Each day you check in with your energy on Today, it gathers here, so you can begin to notice your own rhythms.")
            .font(.manrope(16, relativeTo: .body))
            .foregroundStyle(Palette.softInk)
            .lineSpacing(4)
          addReflectionLink
        } else {
          zoomPicker
          // A look back over the time in view, changing with the level.
          levelSummary
            .id(zoom)
            .transition(.modifier(active: TimeSoftening(amount: 1), identity: TimeSoftening(amount: 0)))
          Group {
            switch zoom {
            case .days:
              // The last seven days; further back lives in Week, Month, Season and Year.
              VStack(alignment: .leading, spacing: 0) {
                // Without a today yet, the way to reflect sits above the days.
                if !(lastSevenDays.first.map { Calendar.current.isDateInToday($0) } ?? false) {
                  addReflectionLink.padding(.top, 12)
                }
                ForEach(lastSevenDays, id: \.self) { day in
                  dayCard(day)
                }
              }
            case .weeks: weeksView
            case .months: monthsView
            case .seasons: seasonsView
            case .year: yearView
            }
          }
          .id(zoom)
          // Levels soften in and out, like stepping back from a painting.
          .transition(.modifier(active: TimeSoftening(amount: 1), identity: TimeSoftening(amount: 0)))
          // While pinching, the page leans gently towards the next level.
          .scaleEffect(1 + max(min((pinch - 1) * 0.08, 0.04), -0.04))
          .blur(radius: min(abs(pinch - 1) * 6, 3))
          .opacity(1 - min(abs(pinch - 1) * 0.6, 0.25))
        }
      }
      .padding(24)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .onChange(of: scrollTarget) { _, target in
      guard let target else { return }
      withAnimation(.easeInOut(duration: 0.6)) { reader.scrollTo(target, anchor: .top) }
      scrollTarget = nil
    }
    // Pinch to step back through time, from days to the year, or in again.
    .simultaneousGesture(
      MagnifyGesture()
        .updating($pinch) { value, state, _ in state = value.magnification }
        .onEnded { value in
          let next: Zoom?
          if value.magnification < 0.85 { next = Zoom(rawValue: zoom.rawValue + 1) }
          else if value.magnification > 1.15 { next = Zoom(rawValue: zoom.rawValue - 1) }
          else { next = nil }
          // One pinch, one step.
          guard let next, Date.now.timeIntervalSince(lastZoom) > 0.8 else { return }
          lastZoom = .now
          withAnimation(.easeInOut(duration: 0.6)) { zoom = next }
        }
    )
    }
    .background(Palette.cream.ignoresSafeArea())
  }

  // MARK: Levels of time

  /// Day · Week · Month · Season · Year in light type, a dotted line beneath the level in view.
  /// Pinch moves between them too.
  private var zoomPicker: some View {
    HStack(spacing: 18) {
      ForEach(Zoom.allCases, id: \.self) { level in
        Button {
          withAnimation(.easeInOut(duration: 0.6)) { zoom = level }
        } label: {
          Text(level.name)
            .font(.fraunces(15, level == zoom ? .medium : .regular, relativeTo: .subheadline))
            .foregroundStyle(Palette.ink.opacity(level == zoom ? 0.8 : 0.4))
            // A dotted line beneath the level in view, gliding as the level changes.
            .overlay(alignment: .bottom) {
              if level == zoom {
                Line()
                  .stroke(style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [1.5, 3]))
                  .frame(height: 1)
                  .foregroundStyle(Palette.ink.opacity(0.5))
                  .offset(y: 5)
                  .matchedGeometryEffect(id: "level-line", in: timeSpace)
              }
            }
            .padding(.bottom, 6)
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(level == zoom ? .isSelected : [])
      }
    }
  }

  /// Reflect from here too: the same quiet link as on Today, beside Today or above the days.
  private var addReflectionLink: some View {
    Button(action: onReflect) {
      Text("Add a reflection")
        .font(.fraunces(15, .italic, relativeTo: .callout))
        .foregroundStyle(Palette.ink.opacity(0.7))
        .overlay(alignment: .bottom) {
          Line()
            .stroke(style: StrokeStyle(lineWidth: 0.8, dash: [1.5, 2.5]))
            .frame(height: 1)
            .offset(y: 3)
            .foregroundStyle(Palette.ink.opacity(0.4))
        }
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityHint("Opens today's reflection")
  }

  /// A level's heading, kept quiet beneath the summary: a small lead, then the dates it covers.
  private func levelHeading(_ lead: String, _ detail: String? = nil) -> some View {
    (Text(lead).foregroundStyle(Palette.ink.opacity(0.6))
      + Text(detail.map { "  ·  \($0)" } ?? "").foregroundStyle(Palette.softInk.opacity(0.75)))
      .font(.manrope(13, .medium, relativeTo: .footnote))
      .tracking(0.3)
  }

  /// Weeks begin on Monday, so "this week" reads as Monday to Sunday.
  private static var weekCalendar: Calendar {
    var calendar = Calendar.current
    calendar.firstWeekday = 2
    return calendar
  }

  /// A week's dates, such as "October 5–11" or "September 28 – October 4".
  private static func weekRange(from start: Date) -> String {
    let calendar = Calendar.current
    let end = calendar.date(byAdding: .day, value: 6, to: start) ?? start
    let startText = start.formatted(.dateTime.month(.wide).day())
    if calendar.isDate(start, equalTo: end, toGranularity: .month) {
      return "\(startText)–\(end.formatted(.dateTime.day()))"
    }
    return "\(startText) – \(end.formatted(.dateTime.month(.wide).day()))"
  }

  private func entries(on day: Date) -> [EnergyEntry] {
    store.entries.filter { Calendar.current.isDate($0.date, inSameDayAs: day) }
  }

  /// A day's feelings as one soft gradient, or a pale wash when nothing was noticed.
  private func dayWash(_ day: Date) -> some View {
    let colors = entries(on: day).map(\.energy.color)
    return RoundedRectangle(cornerRadius: 10, style: .continuous)
      .fill(colors.isEmpty
            ? AnyShapeStyle(Palette.sand.opacity(0.25))
            : AnyShapeStyle(LinearGradient(colors: colors.count == 1 ? [colors[0], colors[0].opacity(0.7)] : colors, startPoint: .top, endPoint: .bottom)))
      .blur(radius: colors.isEmpty ? 0 : 1.5)
  }

  /// The last weeks as rows of seven small skies, one for each day, washed in its feelings.
  private var weeksView: some View {
    let calendar = Self.weekCalendar
    let thisWeek = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
    let starts = Set(days.compactMap { calendar.dateInterval(of: .weekOfYear, for: $0)?.start }).sorted(by: >)
    return VStack(alignment: .leading, spacing: 26) {
      ForEach(starts, id: \.self) { start in
        let ago = calendar.dateComponents([.weekOfYear], from: start, to: thisWeek).weekOfYear ?? 0
        VStack(alignment: .leading, spacing: 10) {
          levelHeading(ago == 0 ? "This week" : ago == 1 ? "Last week" : "\(ago) weeks ago", Self.weekRange(from: start))
          HStack(spacing: 6) {
            ForEach(0..<7, id: \.self) { offset in
              let day = calendar.date(byAdding: .day, value: offset, to: start) ?? start
              VStack(spacing: 5) {
                Button { if !entries(on: day).isEmpty { goCloser(to: day) } } label: {
                  dayWash(day)
                    .matchedGeometryEffect(id: entries(on: day).isEmpty ? AnyHashable("empty-w-\(day)") : AnyHashable(day), in: timeSpace)
                    .frame(height: 54)
                }
                .buttonStyle(.plain)
                .disabled(entries(on: day).isEmpty)
                Text(day.formatted(.dateTime.weekday(.narrow)))
                  .font(.manrope(10, .medium, relativeTo: .caption2))
                  .foregroundStyle(Palette.softInk)
              }
            }
          }
        }
        .id(Self.weekID(start))
      }
    }
  }

  /// Each month as a woven ribbon: a thin thread for every day, coloured by how it felt.
  private var monthsView: some View {
    let calendar = Calendar.current
    let thisMonth = calendar.dateInterval(of: .month, for: .now)?.start ?? .now
    let starts = Set(days.compactMap { calendar.dateInterval(of: .month, for: $0)?.start }).sorted(by: >)
    return VStack(alignment: .leading, spacing: 26) {
      ForEach(starts, id: \.self) { start in
        let ago = calendar.dateComponents([.month], from: start, to: thisMonth).month ?? 0
        VStack(alignment: .leading, spacing: 10) {
          if ago == 0 {
            levelHeading("This month", start.formatted(.dateTime.month(.wide)))
          } else if ago == 1 {
            levelHeading("Last month", start.formatted(.dateTime.month(.wide)))
          } else {
            levelHeading(start.formatted(.dateTime.month(.wide).year()))
          }
          monthRibbon(start, height: 70)
        }
      }
    }
  }

  /// A month's days as threads side by side, each in the colours of how it felt. Days with a feeling
  /// open when tapped, and travel between levels.
  private func monthRibbon(_ start: Date, height: CGFloat) -> some View {
    let calendar = Calendar.current
    let count = calendar.range(of: .day, in: .month, for: start)?.count ?? 30
    return HStack(spacing: height > 40 ? 2 : 1.5) {
      ForEach(0..<count, id: \.self) { offset in
        let day = calendar.date(byAdding: .day, value: offset, to: start) ?? start
        Button { if !entries(on: day).isEmpty { goCloser(to: day) } } label: {
          dayWash(day)
            .matchedGeometryEffect(id: entries(on: day).isEmpty ? AnyHashable("empty-\(day)") : AnyHashable(day), in: timeSpace)
            .frame(height: height)
            .clipShape(Capsule())
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(entries(on: day).isEmpty)
      }
    }
  }

  /// Months stacked as a column of ribbons, each named in its season's dosha colour, drawn the same
  /// way wherever they appear: the season shows its three months, the year all twelve.
  private func monthColumn(_ months: [Date]) -> some View {
    VStack(alignment: .leading, spacing: 10) {
      ForEach(months, id: \.self) { start in
        HStack(alignment: .center, spacing: 12) {
          Text(start.formatted(.dateTime.month(.abbreviated)))
            .font(.fraunces(13, relativeTo: .footnote))
            .foregroundStyle(Season.at(start).dosha.deepColor.opacity(Calendar.current.isDate(start, equalTo: .now, toGranularity: .month) ? 1 : 0.6))
            .frame(width: 32, alignment: .leading)
          monthRibbon(start, height: 26)
        }
      }
    }
  }

  /// The season we're in, as a soft wash of its dosha colour behind the farthest levels.
  private var seasonWash: some View {
    Ellipse()
      .fill(Season.at(.now).dosha.color.opacity(0.28))
      .padding(.horizontal, -60)
      .blur(radius: 60)
      .allowsHitTesting(false)
  }

  /// The season as its three months stacked in a column of ribbons, so the month's threads simply
  /// gather into it. Earlier seasons follow, smaller, beside their look back.
  private var seasonsView: some View {
    let calendar = Calendar.current
    return VStack(alignment: .leading, spacing: 30) {
      if let current = seasonGroups.first {
        VStack(alignment: .leading, spacing: 12) {
          levelHeading("This season", Season.at(current[0]).name)
          monthColumn(Self.seasonMonths(of: current[0]))
        }
      }
      ForEach(seasonGroups.dropFirst(), id: \.first) { group in
        let season = Season.at(group[0])
        let entries = store.entries.filter { entry in group.contains { calendar.isDate(entry.date, inSameDayAs: $0) } }
        VStack(alignment: .leading, spacing: 10) {
          Button { goCloser(to: group[0]) } label: {
            VStack(alignment: .leading, spacing: 4) {
              Text("Your \(season.name.lowercased())")
                .font(.fraunces(18, .medium, relativeTo: .headline))
                .foregroundStyle(season.dosha.deepColor)
              Text(Self.observation(entries))
                .font(.fraunces(14, .italic, relativeTo: .footnote))
                .foregroundStyle(Palette.ink.opacity(0.7))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            }
            .contentShape(.rect)
          }
          .buttonStyle(.plain)
          monthColumn(Self.seasonMonths(of: group[0]))
            .opacity(0.8)
        }
      }
    }
    .background(seasonWash)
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

  /// The year as its twelve months stacked in a column of thin ribbons, each named in its season's
  /// dosha colour, so the year reads as one woven cloth of how it felt.
  private var yearView: some View {
    let calendar = Calendar.current
    let year = calendar.component(.year, from: .now)
    let january = calendar.date(from: DateComponents(year: year, month: 1, day: 1)) ?? .now
    let months = (0..<12).compactMap { calendar.date(byAdding: .month, value: $0, to: january) }
    return VStack(alignment: .leading, spacing: 12) {
      levelHeading("This year", String(year))
      monthColumn(months)
    }
    .background(seasonWash)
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
