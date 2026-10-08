import SwiftUI

extension DayPhase {
  /// A gentle question to reflect on, suited to the hour.
  var reflectionPrompt: String {
    switch self {
    case .dawn: "What's stirring as the day begins?"
    case .sunrise: "How are you meeting the day?"
    case .morning: "How is the morning unfolding?"
    case .midday: "What are you noticing so far today?"
    case .afternoon: "What has the day asked of you?"
    case .sunset, .evening: "What has today felt like?"
    case .night: "What would you like to remember from today?"
    }
  }

  /// The question for reflecting again, once some words are already kept today.
  var followUpPrompt: String {
    switch self {
    case .dawn, .sunrise, .morning: "How is the morning unfolding?"
    case .midday, .afternoon: "How has the day moved since?"
    case .sunset, .evening, .night: "What's settling as the day ends?"
    }
  }
}

/// Today's reflection as a soft card over the dimmed screen: the feeling, which can be changed, any
/// words already kept today, a question for the hour, and a fresh space to keep another reflection.
struct ReflectionOverlay: View {
  var phase: DayPhase
  var season: Season
  var ink: Color
  var onClose: () -> Void

  @Environment(ReflectionStore.self) private var store
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  @State private var text = ""
  @State private var isKept = false
  @State private var isChangingFeeling = false
  /// The feeling this reflection is written in: the one chosen on Today, or one chosen here.
  @State private var current: Energy?
  @FocusState private var isWriting: Bool

  private var hasWords: Bool { !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

  var body: some View {
    ZStack {
      Palette.ink.opacity(0.22)
        .ignoresSafeArea()
        .onTapGesture(perform: onClose)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 16) {
        HStack {
          Eyebrow("Today's reflection")
          Spacer()
          Button("Close", systemImage: "xmark", action: onClose)
            .labelStyle(.iconOnly)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(ink.opacity(0.7))
            .frame(width: 36, height: 36)
            .tapTarget()
            .contentShape(.rect)
        }

        if isKept {
          HStack(spacing: 10) {
            LotusShape().fill(Palette.accent.opacity(0.75)).frame(width: 18, height: 12)
            Text("Kept.")
              .font(.fraunces(20, .italic, relativeTo: .title3))
              .foregroundStyle(ink.opacity(0.85))
          }
          .transition(.opacity)
        } else {
          writing
            .transition(.opacity)
        }
      }
      .padding(22)
      .frame(maxWidth: 370)
      .background { PopupSky().clipShape(.rect(cornerRadius: 28, style: .continuous)) }
      .shadow(color: Palette.ink.opacity(0.16), radius: 28, y: 12)
      .padding(.horizontal, 16)
      .accessibilityAddTraits(.isModal)
    }
    .animation(.easeInOut(duration: 0.5), value: isKept)
    .animation(.easeInOut(duration: 0.5), value: isChangingFeeling)
    .onAppear {
      current = store.pendingEnergy
      isWriting = true
    }
  }

  private var writing: some View {
    VStack(alignment: .leading, spacing: 16) {
      feeling
      if !store.todayNotes.isEmpty { earlier }

      Text(store.todayNotes.isEmpty ? phase.reflectionPrompt : phase.followUpPrompt)
        .font(TodayType.question)
        .foregroundStyle(ink.opacity(0.9))
        .fixedSize(horizontal: false, vertical: true)

      // A soft, borderless space to write in.
      TextField("What are you noticing right now?", text: $text, axis: .vertical)
        .font(.fraunces(17, .italic, relativeTo: .body))
        .foregroundStyle(ink)
        .lineLimit(3...6)
        .focused($isWriting)
        .padding(14)
        .background(Palette.sand.opacity(0.3), in: .rect(cornerRadius: 16, style: .continuous))

      HStack {
        Button("Not now", action: onClose)
          .font(TodayType.detail)
          .foregroundStyle(ink.opacity(0.85))
          .buttonStyle(.plain)
          .tapTarget()
        Spacer()
        Button(action: keep) {
          Text("Keep")
            .font(TodayType.detail)
            .foregroundStyle(ink.opacity(0.85))
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Palette.sand.opacity(0.45), in: .capsule)
        }
        .buttonStyle(.plain)
        .tapTarget()
        .disabled(!hasWords)
        .opacity(hasWords ? 1 : 0.5)
      }
    }
  }

  // MARK: Feeling

  /// "You're feeling mellow · change", which opens five small orbs to choose a new feeling from.
  @ViewBuilder
  private var feeling: some View {
    if let current {
      VStack(alignment: .leading, spacing: 12) {
        Button {
          isChangingFeeling.toggle()
        } label: {
          HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("You're feeling \(current.rawValue).")
              .font(.fraunces(16, .italic, relativeTo: .callout))
              .foregroundStyle(ink.opacity(0.85))
            Text(isChangingFeeling ? "done" : "change")
              .font(TodayType.detail)
              .foregroundStyle(ink.opacity(0.85))
          }
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .tapTarget()

        if isChangingFeeling {
          feelingOrbs(current: current)
        }
      }
    } else {
      // No check-in yet today, as when reflecting from the Reflection tab: choose a feeling here.
      VStack(alignment: .leading, spacing: 12) {
        Text("How does this moment feel?")
          .font(.fraunces(16, .italic, relativeTo: .callout))
          .foregroundStyle(ink.opacity(0.7))
        feelingOrbs(current: nil)
      }
    }
  }

  /// Five small orbs to choose a feeling from, saved as today's check-in.
  private func feelingOrbs(current: Energy?) -> some View {
    HStack(spacing: 0) {
      ForEach(Energy.allCases) { energy in
        Button {
          self.current = energy
          store.pendingEnergy = energy
          Task {
            try? await Task.sleep(for: .milliseconds(500))
            isChangingFeeling = false
          }
        } label: {
          VStack(spacing: 6) {
            Circle()
              .fill(energy.color)
              .frame(width: 30, height: 30)
              .blur(radius: 3)
              .scaleEffect(energy == current ? 1.25 : 1)
            Text(energy.rawValue)
              .font(.manrope(12, energy == current ? .semibold : .medium, relativeTo: .caption))
              .foregroundStyle(ink.opacity(energy == current ? 0.9 : 0.5))
          }
          .frame(maxWidth: .infinity)
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .tapTarget()
        .accessibilityAddTraits(energy == current ? .isSelected : [])
      }
    }
    .animation(.easeInOut(duration: 0.3), value: current)
    .transition(.opacity)
  }

  // MARK: Earlier today

  /// Words already kept today, along a thin thread, each with the hour it was written in.
  private var earlier: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 12) {
        ForEach(store.todayNotes) { note in
          VStack(alignment: .leading, spacing: 3) {
            Text([note.energy?.rawValue, DayPhase(rawValue: note.phase)?.name.lowercased()].compactMap { $0 }.joined(separator: " · "))
              .font(.manrope(12, .medium, relativeTo: .caption))
              .foregroundStyle(ink.opacity(0.85))
            Text(note.text)
              .font(.fraunces(15, .italic, relativeTo: .callout))
              .foregroundStyle(ink.opacity(0.8))
              .fixedSize(horizontal: false, vertical: true)
          }
          .frame(maxWidth: .infinity, alignment: .leading)
          .contentShape(.rect)
          .contextMenu {
            Button("Remove", systemImage: "trash", role: .destructive) {
              withAnimation(.easeInOut(duration: 0.3)) { store.removeReflection(note) }
            }
          }
        }
      }
      .padding(.leading, 14)
      .overlay(alignment: .leading) {
        Capsule().fill(Palette.sand).frame(width: 2)
      }
    }
    .scrollBounceBehavior(.basedOnSize)
    .frame(maxHeight: 150)
    .fixedSize(horizontal: false, vertical: true)
  }

  /// Keeps the words as a new reflection, says "Kept", then closes on its own.
  private func keep() {
    store.addReflection(text, feeling: current, phase: phase, season: season)
    isWriting = false
    isKept = true
    Task {
      try? await Task.sleep(for: .seconds(reduceMotion ? 1 : 1.6))
      onClose()
    }
  }
}

/// A kept reflection, opened again as a soft card: when it was written and how it felt, the moment's
/// dosha and season, and the words themselves, which can be edited or let go.
struct RevisitOverlay: View {
  var note: ReflectionNote
  var onClose: () -> Void

  @Environment(ReflectionStore.self) private var store

  @State private var isEditing = false
  @State private var text = ""
  @State private var isRemoving = false
  @FocusState private var isWriting: Bool

  private var phase: DayPhase { DayPhase(rawValue: note.phase) ?? .morning }
  private var season: Season { Season.at(note.date) }
  /// The feeling as it is now, after any change made here.
  private var feeling: Energy? { store.notes.first { $0.id == note.id }?.energy }
  private var ink: Color { phase.ink.mix(with: Palette.ink, by: 0.7) }

  /// The dosha of the hour it was written, as the clock shows it.
  private var momentDosha: Dosha {
    let parts = Calendar.current.dateComponents([.hour, .minute], from: note.date)
    return Dosha.at(hour: Double(parts.hour ?? 12) + Double(parts.minute ?? 0) / 60)
  }

  var body: some View {
    ZStack {
      Palette.ink.opacity(0.22)
        .ignoresSafeArea()
        .onTapGesture(perform: onClose)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 18) {
        HStack {
          Eyebrow(ReflectionView.dayLabel(Calendar.current.startOfDay(for: note.date)))
          Spacer()
          Button("Close", systemImage: "xmark", action: onClose)
            .labelStyle(.iconOnly)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(ink.opacity(0.7))
            .frame(width: 36, height: 36)
            .tapTarget()
            .contentShape(.rect)
        }

        // The moment it belongs to: the feeling, and the hour's and season's doshas.
        HStack(alignment: .center, spacing: 12) {
          if let energy = feeling {
            Circle().fill(energy.color).frame(width: 30, height: 30).blur(radius: 3)
          }
          VStack(alignment: .leading, spacing: 3) {
            // The feeling can be changed, let go, or added if there wasn't one.
            Menu {
              Picker("Feeling", selection: Binding(
                get: { feeling },
                set: { energy in withAnimation(.easeInOut(duration: 0.3)) { store.changeFeeling(of: note, to: energy) } }
              )) {
                ForEach(Energy.allCases) { Text($0.rawValue.capitalized).tag(Optional($0)) }
              }
              if feeling != nil {
                Divider()
                Button("Remove feeling", systemImage: "trash", role: .destructive) {
                  withAnimation(.easeInOut(duration: 0.3)) { store.changeFeeling(of: note, to: nil) }
                }
              }
            } label: {
              Text(feeling.map { "Feeling \($0.rawValue)" } ?? "Add a feeling")
                .font(.fraunces(17, .medium, relativeTo: .headline))
                .foregroundStyle(ink)
                .dottedUnderline(ink.opacity(0.35))
            }
            .accessibilityHint("Change or remove this feeling")
            (Text(momentDosha.name).foregroundStyle(momentDosha.softInk) + Text(" \(phase.name.lowercased())")
              + Text("  ·  ")
              + Text(season.dosha.name).foregroundStyle(season.dosha.softInk) + Text(" \(season.name.lowercased())"))
              .font(TodayType.detail)
              .foregroundStyle(ink.opacity(0.85))
          }
        }

        if isRemoving {
          Text("Let go.")
            .font(.fraunces(20, .italic, relativeTo: .title3))
            .foregroundStyle(ink.opacity(0.8))
            .transition(.opacity)
        } else if isEditing {
          TextField("What are you noticing right now?", text: $text, axis: .vertical)
            .font(.fraunces(18, .italic, relativeTo: .body))
            .foregroundStyle(ink)
            .lineLimit(3...8)
            .focused($isWriting)
            .padding(14)
            .background(Palette.sand.opacity(0.3), in: .rect(cornerRadius: 16, style: .continuous))
            .transition(.opacity)
        } else {
          Text(note.text)
            .font(.fraunces(20, .italic, relativeTo: .title3))
            .foregroundStyle(ink.opacity(0.9))
            .lineSpacing(6)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, 14)
            .overlay(alignment: .leading) {
              Capsule().fill(feeling?.color ?? Palette.sand).frame(width: 2)
            }
            .transition(.opacity)
        }

        if !isRemoving {
          HStack {
            Button(isEditing ? "Cancel" : "Remove") {
              if isEditing {
                withAnimation(.easeInOut(duration: 0.3)) { isEditing = false }
              } else {
                remove()
              }
            }
            .font(TodayType.detail)
            .foregroundStyle(ink.opacity(0.85))
            .buttonStyle(.plain)
            .tapTarget()
            Spacer()
            Button {
              if isEditing { keep() } else {
                text = note.text
                withAnimation(.easeInOut(duration: 0.3)) { isEditing = true }
                isWriting = true
              }
            } label: {
              Text(isEditing ? "Keep" : "Edit")
                .font(TodayType.detail)
                .foregroundStyle(ink.opacity(0.85))
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Palette.sand.opacity(0.45), in: .capsule)
            }
            .buttonStyle(.plain)
            .tapTarget()
          }
        }
      }
      .padding(.horizontal, 24)
      .padding(.vertical, 26)
      .frame(maxWidth: 370)
      .background { PopupSky().clipShape(.rect(cornerRadius: 28, style: .continuous)) }
      .shadow(color: Palette.ink.opacity(0.16), radius: 28, y: 12)
      .padding(.horizontal, 16)
      .accessibilityAddTraits(.isModal)
    }
  }

  private func keep() {
    store.updateReflection(note, text: text)
    isWriting = false
    onClose()
  }

  /// Removes the reflection with a soft "Let go.", then closes.
  private func remove() {
    withAnimation(.easeInOut(duration: 0.5)) { isRemoving = true }
    Task {
      try? await Task.sleep(for: .seconds(1.1))
      store.removeReflection(note)
      onClose()
    }
  }
}

/// A feeling kept without words, opened as a soft card like a reflection: the feeling (which can be
/// changed), its moment, and the choice to write a reflection for it or let it go.
struct FeelingOverlay: View {
  var entry: EnergyEntry
  var onClose: () -> Void

  @Environment(ReflectionStore.self) private var store
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  @State private var text = ""
  @State private var isKept = false
  @State private var isRemoving = false
  @FocusState private var isWriting: Bool

  private var phase: DayPhase { DayPhase(rawValue: entry.phase) ?? .morning }
  private var season: Season { Season(rawValue: entry.season) ?? Season.at(entry.date) }
  private var ink: Color { phase.ink.mix(with: Palette.ink, by: 0.7) }
  /// The feeling as it is now, after any change made here.
  private var feeling: Energy { store.entries.first { $0.id == entry.id }?.energy ?? entry.energy }
  private var hasWords: Bool { !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

  private var momentDosha: Dosha {
    let parts = Calendar.current.dateComponents([.hour, .minute], from: entry.date)
    return Dosha.at(hour: Double(parts.hour ?? 12) + Double(parts.minute ?? 0) / 60)
  }

  var body: some View {
    ZStack {
      Palette.ink.opacity(0.22)
        .ignoresSafeArea()
        .onTapGesture(perform: onClose)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 18) {
        HStack {
          Eyebrow(ReflectionView.dayLabel(Calendar.current.startOfDay(for: entry.date)))
          Spacer()
          Button("Close", systemImage: "xmark", action: onClose)
            .labelStyle(.iconOnly)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(ink.opacity(0.7))
            .frame(width: 36, height: 36)
            .tapTarget()
            .contentShape(.rect)
        }

        // The moment: the feeling, and the hour's and season's doshas.
        HStack(alignment: .center, spacing: 12) {
          Circle().fill(feeling.color).frame(width: 30, height: 30).blur(radius: 3)
          VStack(alignment: .leading, spacing: 3) {
            Menu {
              Picker("Feeling", selection: Binding(
                get: { feeling },
                set: { energy in withAnimation(.easeInOut(duration: 0.3)) { store.changeFeeling(entry, to: energy) } }
              )) {
                ForEach(Energy.allCases) { Text($0.rawValue.capitalized).tag($0) }
              }
            } label: {
              Text("Feeling \(feeling.rawValue)")
                .font(.fraunces(17, .medium, relativeTo: .headline))
                .foregroundStyle(ink)
                .dottedUnderline(ink.opacity(0.35))
            }
            .accessibilityHint("Change this feeling")
            (Text(momentDosha.name).foregroundStyle(momentDosha.softInk) + Text(" \(phase.name.lowercased())")
              + Text("  ·  ")
              + Text(season.dosha.name).foregroundStyle(season.dosha.softInk) + Text(" \(season.name.lowercased())"))
              .font(TodayType.detail)
              .foregroundStyle(ink.opacity(0.85))
          }
        }

        if isRemoving {
          Text("Let go.")
            .font(.fraunces(20, .italic, relativeTo: .title3))
            .foregroundStyle(ink.opacity(0.8))
            .transition(.opacity)
        } else if isKept {
          HStack(spacing: 10) {
            LotusShape().fill(Palette.accent.opacity(0.75)).frame(width: 18, height: 12)
            Text("Kept.")
              .font(.fraunces(20, .italic, relativeTo: .title3))
              .foregroundStyle(ink.opacity(0.85))
          }
          .transition(.opacity)
        } else {
          // Continue into a reflection, right here.
          TextField(Calendar.current.isDateInToday(entry.date) ? phase.reflectionPrompt : "What do you remember of this moment?",
                    text: $text, axis: .vertical)
            .font(.fraunces(17, .italic, relativeTo: .body))
            .foregroundStyle(ink)
            .lineLimit(3...6)
            .focused($isWriting)
            .padding(14)
            .background(Palette.sand.opacity(0.3), in: .rect(cornerRadius: 16, style: .continuous))
            .transition(.opacity)

          HStack {
            Button("Remove", action: remove)
              .font(TodayType.detail)
              .foregroundStyle(ink.opacity(0.85))
              .buttonStyle(.plain)
              .tapTarget()
              .accessibilityHint("Lets this feeling go")
            Spacer()
            Button(action: keep) {
              Text("Reflect")
                .font(TodayType.detail)
                .foregroundStyle(ink.opacity(0.85))
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Palette.sand.opacity(0.45), in: .capsule)
            }
            .buttonStyle(.plain)
            .tapTarget()
            .disabled(!hasWords)
            .opacity(hasWords ? 1 : 0.5)
            .accessibilityHint("Keeps your words with this feeling")
          }
        }
      }
      .padding(.horizontal, 24)
      .padding(.vertical, 26)
      .frame(maxWidth: 370)
      .background { PopupSky().clipShape(.rect(cornerRadius: 28, style: .continuous)) }
      .shadow(color: Palette.ink.opacity(0.16), radius: 28, y: 12)
      .padding(.horizontal, 16)
      .accessibilityAddTraits(.isModal)
    }
    .animation(.easeInOut(duration: 0.5), value: isKept)
  }

  /// Keeps the words with this feeling, says "Kept", then closes.
  private func keep() {
    store.addReflection(text, to: entry)
    isWriting = false
    isKept = true
    Task {
      try? await Task.sleep(for: .seconds(reduceMotion ? 1 : 1.4))
      onClose()
    }
  }

  /// Lets the feeling go with a soft "Let go.", then closes.
  private func remove() {
    isWriting = false
    withAnimation(.easeInOut(duration: 0.5)) { isRemoving = true }
    Task {
      try? await Task.sleep(for: .seconds(1.1))
      store.removeFeeling(entry)
      onClose()
    }
  }
}
