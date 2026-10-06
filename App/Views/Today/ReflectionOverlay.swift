import SwiftUI

extension DayPhase {
  /// A gentle question to reflect on, suited to the hour.
  var reflectionPrompt: String {
    switch self {
    case .dawn: "What's stirring as the day begins?"
    case .sunrise: "How are you meeting the day?"
    case .morning: "How is the morning unfolding?"
    case .midday: "How is the day feeling so far?"
    case .afternoon: "What has the day asked of you?"
    case .sunset, .evening: "How did today feel?"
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
          Text("Today's reflection")
            .font(TodayType.detail)
            .foregroundStyle(ink.opacity(0.7))
          Spacer()
          Button("Close", systemImage: "xmark", action: onClose)
            .labelStyle(.iconOnly)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(ink.opacity(0.5))
            .frame(width: 36, height: 36)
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
      .background(Palette.cream, in: .rect(cornerRadius: 28, style: .continuous))
      .shadow(color: Palette.ink.opacity(0.16), radius: 28, y: 12)
      .padding(.horizontal, 16)
      .accessibilityAddTraits(.isModal)
    }
    .animation(.easeInOut(duration: 0.5), value: isKept)
    .animation(.easeInOut(duration: 0.4), value: isChangingFeeling)
    .onAppear { isWriting = true }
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
      TextField("An opportunity to reflect on how you are feeling", text: $text, axis: .vertical)
        .font(.fraunces(17, .italic, relativeTo: .body))
        .foregroundStyle(ink)
        .lineLimit(3...6)
        .focused($isWriting)
        .padding(14)
        .background(Palette.sand.opacity(0.3), in: .rect(cornerRadius: 16, style: .continuous))

      HStack {
        Button("Not now", action: onClose)
          .font(TodayType.detail)
          .foregroundStyle(ink.opacity(0.6))
          .buttonStyle(.plain)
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
        .disabled(!hasWords)
        .opacity(hasWords ? 1 : 0.5)
      }
    }
  }

  // MARK: Feeling

  /// "You're feeling mellow · change", which opens five small orbs to choose a new feeling from.
  @ViewBuilder
  private var feeling: some View {
    if let current = store.today?.energy {
      VStack(alignment: .leading, spacing: 12) {
        Button {
          isChangingFeeling.toggle()
        } label: {
          HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("You're feeling \(current.rawValue).")
              .font(.fraunces(16, .italic, relativeTo: .callout))
              .foregroundStyle(ink.opacity(0.7))
            Text(isChangingFeeling ? "done" : "change")
              .font(TodayType.detail)
              .foregroundStyle(ink.opacity(0.45))
          }
          .contentShape(.rect)
        }
        .buttonStyle(.plain)

        if isChangingFeeling {
          feelingOrbs(current: current)
        }
      }
    } else {
      // No check-in yet today, as when reflecting from the Reflection tab: choose a feeling here.
      VStack(alignment: .leading, spacing: 12) {
        Text("How are you feeling?")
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
          store.record(energy, phase: phase, season: season)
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
              .font(.manrope(11, energy == current ? .semibold : .medium, relativeTo: .caption))
              .foregroundStyle(ink.opacity(energy == current ? 0.9 : 0.5))
          }
          .frame(maxWidth: .infinity)
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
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
              .font(.manrope(11, .medium, relativeTo: .caption))
              .foregroundStyle(ink.opacity(0.45))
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
    store.addReflection(text, phase: phase)
    isWriting = false
    isKept = true
    Task {
      try? await Task.sleep(for: .seconds(reduceMotion ? 1 : 1.6))
      onClose()
    }
  }
}
