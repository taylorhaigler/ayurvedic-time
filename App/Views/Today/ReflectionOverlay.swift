import SwiftUI

extension DayPhase {
  /// A gentle question to reflect on, suited to the hour.
  var reflectionPrompt: String {
    switch self {
    case .dawn: "What's stirring as the day begins?"
    case .sunrise: "How are you meeting the day?"
    case .morning: "How is the morning finding you?"
    case .midday: "How is the day feeling so far?"
    case .afternoon: "What has the day asked of you?"
    case .sunset, .evening: "How did today feel?"
    case .night: "What would you like to remember from today?"
    }
  }
}

/// Today's reflection as a soft card over the dimmed screen: a question for the hour, a quiet space
/// for a few words, and the choice to keep them with today's check-in.
struct ReflectionOverlay: View {
  var phase: DayPhase
  var ink: Color
  var onClose: () -> Void

  @Environment(ReflectionStore.self) private var store
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  @State private var text = ""
  @State private var isKept = false
  @FocusState private var isWriting: Bool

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
    .onAppear {
      text = store.today?.note ?? ""
      isWriting = true
    }
  }

  private var writing: some View {
    VStack(alignment: .leading, spacing: 16) {
      if let feeling = store.today?.energy {
        Text("You're feeling \(feeling.rawValue).")
          .font(.fraunces(16, .italic, relativeTo: .callout))
          .foregroundStyle(ink.opacity(0.7))
      }
      Text(phase.reflectionPrompt)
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
        .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        .opacity(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1)
      }
    }
  }

  /// Saves the words with today's check-in, says "Kept", then closes on its own.
  private func keep() {
    store.keep(reflection: text)
    isWriting = false
    isKept = true
    Task {
      try? await Task.sleep(for: .seconds(reduceMotion ? 1 : 1.6))
      onClose()
    }
  }
}
