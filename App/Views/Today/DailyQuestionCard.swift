import SwiftUI

/// The evaluation, one or two questions a day, on Today. The question suits the moment (sleep in the
/// evening, appetite at midday), answers share the full evaluation's saved progress, a soft hint shows
/// where the answers lean, and once all are answered the dosha is ready to reveal.
struct DailyQuestionCard: View {
  var phase: DayPhase
  var season: Season
  var ink: Color
  /// The feeling chosen in today's check-in, if any, to tie the question to.
  var feeling: Energy?
  var onReveal: (Constitution) -> Void
  var onFullEvaluation: () -> Void

  @Environment(EvaluationStore.self) private var evaluation
  @Environment(DailyQuestions.self) private var daily
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  @State private var selected: Dosha?
  /// Today's question stays folded until tapped.
  @State private var isOpen = false
  /// Shown just after answering, before offering another.
  @State private var justAnswered = false

  private let total = QuizQuestion.evaluation.count
  private var answered: Int { evaluation.answers.count }

  private var question: QuizQuestion? {
    DailyQuestions.question(for: phase, season: season, answered: evaluation.answers)
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      if evaluation.isComplete {
        ready
      } else if justAnswered {
        noted
      } else if daily.canAnswerMore, let question {
        if isOpen {
          ask(question)
        } else {
          folded
        }
      } else {
        rested
      }
      if !evaluation.isComplete && answered >= 5 {
        lean
      }
    }
    .animation(.easeInOut(duration: 0.5), value: justAnswered)
    .animation(.easeInOut(duration: 0.5), value: isOpen)
    .animation(.easeInOut(duration: 0.5), value: answered)
  }

  // MARK: Asking

  /// Just the invitation to open today's question, marked by a soft dotted underline.
  private var folded: some View {
    Button {
      withAnimation(.easeInOut(duration: 0.5)) { isOpen = true }
    } label: {
      HStack(spacing: 8) {
        Text("Today's question")
          .font(.fraunces(17, .italic, relativeTo: .callout))
          .foregroundStyle(ink.opacity(0.75))
          .overlay(alignment: .bottom) {
            Line()
              .stroke(style: StrokeStyle(lineWidth: 0.8, dash: [1.5, 2.5]))
              .frame(height: 1)
              .offset(y: 3)
              .foregroundStyle(ink.opacity(0.4))
          }
        Text("\(answered) of \(total)")
          .font(TodayType.detail)
          .foregroundStyle(ink.opacity(0.45))
      }
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityHint("Opens today's question")
  }

  private func ask(_ question: QuizQuestion) -> some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack {
        Text("Today's question")
          .font(TodayType.detail)
          .foregroundStyle(ink.opacity(0.7))
        Spacer()
        Text("\(answered + 1) of \(total)")
          .font(TodayType.detail)
          .foregroundStyle(ink.opacity(0.5))
      }
      if let feeling {
        Text("You're feeling \(feeling.rawValue).")
          .font(.fraunces(16, .italic, relativeTo: .callout))
          .foregroundStyle(ink.opacity(0.7))
      }
      Text(question.prompt)
        .font(TodayType.question)
        .foregroundStyle(ink.opacity(0.9))
        .fixedSize(horizontal: false, vertical: true)

      HStack(alignment: .top, spacing: 14) {
        ForEach(question.displayOptions) { option in
          compactOption(option) { answer(question, with: option.dosha) }
        }
      }
      .id(question.id)
      .transition(.opacity)

      HStack {
        Button("Not today") {
          withAnimation(.easeInOut(duration: 0.5)) { daily.skipToday() }
        }
        Spacer()
        Button(action: onFullEvaluation) {
          Label("Take the full evaluation", systemImage: "arrow.right")
            .labelStyle(TrailingIconLabelStyle())
        }
      }
      .font(TodayType.detail)
      .foregroundStyle(ink.opacity(0.65))
      .buttonStyle(.plain)
    }
  }

  /// A small vignette with its quality and title beneath, sized for Today.
  private func compactOption(_ option: QuizOption, action: @escaping () -> Void) -> some View {
    let isChosen = selected == option.dosha
    return Button(action: action) {
      VStack(spacing: 8) {
        VignetteView(option: option, isSelected: isChosen)
          .frame(width: 62, height: 92)
        Text(option.quality.uppercased())
          .font(.manrope(9, .bold, relativeTo: .caption2))
          .tracking(1)
          .foregroundStyle(Palette.sandDeep)
        Text(option.title)
          .font(.fraunces(13, relativeTo: .footnote))
          .foregroundStyle(ink.opacity(0.8))
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)
      }
      .frame(maxWidth: .infinity)
      .padding(.vertical, 10)
      .background(Palette.sand.opacity(isChosen ? 0.45 : 0), in: .rect(cornerRadius: 16, style: .continuous))
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .opacity(selected == nil || isChosen ? 1 : 0.4)
    .accessibilityLabel(option.title)
    .accessibilityAddTraits(isChosen ? .isSelected : [])
  }

  private func answer(_ question: QuizQuestion, with dosha: Dosha) {
    withAnimation(.easeInOut(duration: 0.3)) { selected = dosha }
    Task {
      try? await Task.sleep(for: .milliseconds(reduceMotion ? 300 : 700))
      evaluation.answer(question, with: dosha)
      daily.recordAnswer()
      selected = nil
      justAnswered = true
    }
  }

  // MARK: After answering

  private var noted: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text(evaluation.isComplete ? "That was the last question." : "Noted. Your dosha is taking shape.")
        .font(.fraunces(19, .italic, relativeTo: .title3))
        .foregroundStyle(ink.opacity(0.8))
      progress
      HStack(spacing: 20) {
        if daily.canAnswerMore && !evaluation.isComplete {
          Button {
            justAnswered = false
            isOpen = true
          } label: {
            Label("Answer another", systemImage: "arrow.right")
              .labelStyle(TrailingIconLabelStyle())
          }
        }
        Button(evaluation.isComplete ? "Continue" : "Another tomorrow") {
          justAnswered = false
          isOpen = false
        }
        .foregroundStyle(ink.opacity(0.55))
      }
      .font(TodayType.detail)
      .foregroundStyle(ink.opacity(0.8))
      .buttonStyle(.plain)
    }
  }

  /// When today's questions are done or set aside.
  private var rested: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text(daily.isSkippedToday ? "No question today. There's always tomorrow." : "That's enough for today. Another question tomorrow.")
        .font(.fraunces(18, .italic, relativeTo: .body))
        .foregroundStyle(ink.opacity(0.7))
      progress
      if daily.isSkippedToday {
        Button {
          withAnimation(.easeInOut(duration: 0.5)) {
            daily.unskipToday()
            isOpen = true
          }
        } label: {
          Label("Ask me today after all", systemImage: "arrow.right")
            .labelStyle(TrailingIconLabelStyle())
            .font(TodayType.detail)
            .foregroundStyle(ink.opacity(0.75))
        }
        .buttonStyle(.plain)
      }
    }
  }

  /// Small lotuses, one blooming for each answer.
  private var progress: some View {
    HStack(spacing: 4) {
      ForEach(QuizQuestion.evaluation) { question in
        if evaluation.answers[question.id] != nil {
          LotusShape().fill(Palette.accent.opacity(0.75)).frame(width: 14, height: 9)
        } else {
          Circle().fill(ink.opacity(0.2)).frame(width: 4, height: 4).frame(width: 14, height: 9)
        }
      }
    }
    .accessibilityElement()
    .accessibilityLabel("\(answered) of \(total) questions answered")
  }

  // MARK: Emerging lens and reveal

  /// After five answers, a soft hint of where the answers lean, offered as a preview that may change.
  private var lean: some View {
    let leaning = evaluation.tally.dominant
    let names = leaning.map(\.name)
    let joined = names.count > 1 ? names.dropLast().joined(separator: ", ") + " and " + (names.last ?? "") : (names.first ?? "")
    return HStack(spacing: 8) {
      HStack(spacing: -5) {
        ForEach(leaning) { dosha in
          Circle().fill(dosha.color).frame(width: 12, height: 12).blur(radius: 2)
        }
      }
      Text("So far your answers lean toward \(joined). This may still change.")
        .font(.fraunces(15, .italic, relativeTo: .footnote))
        .foregroundStyle(ink.opacity(0.65))
        .fixedSize(horizontal: false, vertical: true)
    }
  }

  private var ready: some View {
    VStack(alignment: .leading, spacing: 14) {
      Text("Your dosha is ready to discover.")
        .font(TodayType.question)
        .foregroundStyle(ink.opacity(0.9))
      progress
      Button {
        let constitution = evaluation.tally
        evaluation.clear()
        onReveal(constitution)
      } label: {
        Label("Reveal my dosha", systemImage: "sparkles")
      }
      .buttonStyle(SoftButtonStyle(prominent: true))
    }
  }
}
