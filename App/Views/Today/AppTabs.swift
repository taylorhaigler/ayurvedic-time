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
  /// Older days the person has opened from their folded row.
  @State private var unfolded: Set<Date> = []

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

  /// A look back over a season: how the person tended to feel in each part of the day, the
  /// feelings as a quiet row of orbs, and a couple of their own words. The current season reads
  /// "so far"; a finished one as a whole.
  @ViewBuilder
  private func seasonSummary(_ group: [Date]) -> some View {
    let calendar = Calendar.current
    let season = Season.at(group[0])
    let isCurrent = Season.at(.now) == season && group.contains { calendar.isDateInToday($0) || $0 > .now.addingTimeInterval(-100 * 86_400) }
    let entries = store.entries.filter { entry in group.contains { calendar.isDate(entry.date, inSameDayAs: $0) } }
    let notes = store.notes.filter { note in group.contains { calendar.isDate(note.date, inSameDayAs: $0) } }
    if !entries.isEmpty {
      VStack(alignment: .leading, spacing: 12) {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
          Text(isCurrent ? "Your \(season.name.lowercased()) so far" : "Your \(season.name.lowercased())")
            .font(.fraunces(21, .medium, relativeTo: .title3))
            .foregroundStyle(season.dosha.deepColor)
          Text("\(season.dosha.name) season")
            .font(.manrope(13, relativeTo: .footnote))
            .foregroundStyle(Palette.softInk)
        }
        Text(Self.observation(entries))
          .font(.fraunces(16, .italic, relativeTo: .callout))
          .foregroundStyle(Palette.ink.opacity(0.85))
          .lineSpacing(4)
          .fixedSize(horizontal: false, vertical: true)
        // The season's feelings, oldest to newest, as a soft row of orbs.
        HStack(spacing: -4) {
          ForEach(entries.suffix(16)) { entry in
            Circle().fill(entry.energy.color).frame(width: 18, height: 18).blur(radius: 2.5)
          }
        }
        ForEach(notes.suffix(2).reversed()) { note in
          Text("“\(note.text)”")
            .font(.fraunces(15, .italic, relativeTo: .callout))
            .foregroundStyle(Palette.ink.opacity(0.7))
            .fixedSize(horizontal: false, vertical: true)
        }
      }
      .padding(.vertical, 22)
      .frame(maxWidth: .infinity, alignment: .leading)
      // No card: a soft wash of the season's dosha colour (lavender for Vata) that melts into the page.
      .background {
        ZStack {
          Ellipse()
            .fill(season.dosha.color.opacity(0.55))
            .padding(.horizontal, -40)
            .blur(radius: 44)
          Ellipse()
            .fill(season.dosha.color.opacity(0.3))
            .offset(x: 70, y: 24)
            .blur(radius: 50)
        }
      }
    }
  }

  /// A gentle sentence on how feelings gathered in each part of the day: "Often lively in the
  /// mornings, mellow in the evenings." A noticing, never a verdict.
  static func observation(_ entries: [EnergyEntry]) -> String {
    let parts: [(String, [String])] = [
      ("mornings", ["Morning"]), ("afternoons", ["Afternoon"]), ("evenings", ["Evening"]),
    ]
    var phrases: [String] = []
    var anyRepeated = false
    for (label, names) in parts {
      let inPart = entries.filter { names.contains(DayPhase(rawValue: $0.phase)?.name ?? "") }
      guard !inPart.isEmpty else { continue }
      let counts = Dictionary(grouping: inPart, by: \.energy).mapValues(\.count)
      guard let top = counts.max(by: { $0.value < $1.value }) else { continue }
      if top.value > 1 { anyRepeated = true }
      phrases.append("\(top.key.rawValue) in the \(label)")
    }
    guard !phrases.isEmpty else { return "A season of noticing has begun." }
    let joined = phrases.count > 1 ? phrases.dropLast().joined(separator: ", ") + " and " + phrases.last! : phrases[0]
    let sentence = (anyRepeated ? "Often " : "") + joined
    return sentence.prefix(1).uppercased() + sentence.dropFirst() + "."
  }

  /// One moment in a day: a feeling checked in, or words kept.
  private enum Moment: Identifiable {
    case feeling(EnergyEntry)
    case words(ReflectionNote)

    var id: UUID {
      switch self {
      case .feeling(let entry): entry.id
      case .words(let note): note.id
      }
    }

    var date: Date {
      switch self {
      case .feeling(let entry): entry.date
      case .words(let note): note.date
      }
    }
  }

  /// A day as a gentle thread from morning to evening: feelings as small orbs, kept words in
  /// front, in the order they came. No box, just space and a fine line between days.
  private func dayCard(_ day: Date) -> some View {
    let calendar = Calendar.current
    let moments = (store.entries.filter { calendar.isDate($0.date, inSameDayAs: day) }.map(Moment.feeling)
      + store.notes.filter { calendar.isDate($0.date, inSameDayAs: day) }.map(Moment.words))
      .sorted { $0.date < $1.date }
    let isOlder = (calendar.dateComponents([.day], from: day, to: calendar.startOfDay(for: .now)).day ?? 0) >= 7
    let isFolded = isOlder && !unfolded.contains(day)
    return VStack(alignment: .leading, spacing: 16) {
      if isFolded {
        // An older day, folded to its name and a quiet row of its feelings. Tap to open.
        Button {
          withAnimation(.easeInOut(duration: 0.4)) { _ = unfolded.insert(day) }
        } label: {
          HStack(spacing: 12) {
            Text(Self.dayLabel(day))
              .font(.fraunces(17, relativeTo: .headline))
              .foregroundStyle(Palette.ink.opacity(0.7))
            Spacer()
            HStack(spacing: -4) {
              ForEach(moments) { moment in
                if case .feeling(let entry) = moment {
                  Circle().fill(entry.energy.color).frame(width: 14, height: 14).blur(radius: 2)
                } else if case .words(let note) = moment {
                  Circle().fill(note.energy?.color ?? Palette.sand).frame(width: 6, height: 6).padding(.horizontal, 4)
                }
              }
            }
          }
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens this day")
      } else {
      Button {
        guard isOlder else { return }
        withAnimation(.easeInOut(duration: 0.4)) { _ = unfolded.remove(day) }
      } label: {
        Text(Self.dayLabel(day))
          .font(.fraunces(19, relativeTo: .headline))
          .foregroundStyle(Palette.ink)
      }
      .buttonStyle(.plain)
      .allowsHitTesting(isOlder)

      VStack(alignment: .leading, spacing: 18) {
        ForEach(moments) { moment in
          switch moment {
          case .feeling(let entry):
            HStack(alignment: .center, spacing: 14) {
              Circle()
                .fill(entry.energy.color)
                .frame(width: 16, height: 16)
                .blur(radius: 2)
              (Text("Feeling \(entry.energy.rawValue)").foregroundStyle(Palette.ink.opacity(0.75))
                + Text(" · \(DayPhase(rawValue: entry.phase)?.name.lowercased() ?? "")").foregroundStyle(Palette.softInk))
                .font(.manrope(13, .medium, relativeTo: .footnote))
            }
          case .words(let note):
            // The words are the heart of the day; tap them to open again.
            Button { onRevisit(note) } label: {
              HStack(alignment: .top, spacing: 14) {
                Circle()
                  .fill(note.energy?.color ?? Palette.sand)
                  .frame(width: 8, height: 8)
                  .frame(width: 16, height: 16)
                  .padding(.top, 2)
                VStack(alignment: .leading, spacing: 4) {
                  Text([note.energy?.rawValue, DayPhase(rawValue: note.phase)?.name.lowercased()].compactMap { $0 }.joined(separator: " · "))
                    .font(.manrope(11, .medium, relativeTo: .caption))
                    .foregroundStyle(Palette.softInk)
                  Text(note.text)
                    .font(.fraunces(18, .italic, relativeTo: .body))
                    .foregroundStyle(Palette.ink.opacity(0.88))
                    .lineSpacing(4)
                    .lineLimit(4)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
              }
              .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens this reflection")
          }
        }
      }
      // The thread of the day, running behind the orbs.
      .overlay(alignment: .topLeading) {
        Capsule()
          .fill(Palette.ink.opacity(0.12))
          .frame(width: 1.5)
          .padding(.leading, 7.25)
          .padding(.vertical, 8)
      }
      .transition(.opacity)
      }
    }
    .padding(.vertical, isFolded ? 16 : 22)
    .frame(maxWidth: .infinity, alignment: .leading)
    .overlay(alignment: .bottom) {
      Rectangle().fill(Palette.ink.opacity(0.08)).frame(height: 0.8)
    }
  }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        Eyebrow("Reflection")
        Text("How your days have felt")
          .font(.fraunces(34, .medium, relativeTo: .largeTitle))
          .foregroundStyle(Palette.accent)
        // Reflect from here too: the same quiet link as on Today.
        HStack(alignment: .firstTextBaseline, spacing: 10) {
          Button(action: onReflect) {
            Text("Add a reflection")
              .font(.fraunces(17, .italic, relativeTo: .callout))
              .foregroundStyle(Palette.ink.opacity(0.75))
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
        if store.entries.isEmpty && store.notes.isEmpty {
          Text("Each day you check in with your energy on Today, it gathers here, so you can begin to notice your own rhythms.")
            .font(.manrope(16, relativeTo: .body))
            .foregroundStyle(Palette.softInk)
            .lineSpacing(4)
        } else {
          // Days gather into seasons, newest first, each opening with a gentle look back.
          VStack(spacing: 0) {
            ForEach(seasonGroups, id: \.first) { group in
              seasonSummary(group)
              ForEach(group, id: \.self) { day in
                dayCard(day)
              }
            }
          }
        }
      }
      .padding(24)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(Palette.cream.ignoresSafeArea())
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
