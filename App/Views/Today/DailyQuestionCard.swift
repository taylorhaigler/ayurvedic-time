import SwiftUI

/// The link to today's question on Today: a small row of lotuses, one bloomed for each answer, with
/// "Today's question" beneath. Its words change once today's question is answered or set aside.
struct DailyQuestionLink: View {
  var ink: Color
  var onOpen: () -> Void

  @Environment(EvaluationStore.self) private var evaluation
  @Environment(DailyQuestions.self) private var daily

  private var answered: Int { evaluation.answers.count }
  private var total: Int { QuizQuestion.evaluation.count }

  private var title: String {
    if evaluation.isComplete { return "Your dosha is ready to discover" }
    if daily.isSkippedToday { return "Today's question · set aside" }
    if daily.answeredToday > 0 { return "Today's question · answered" }
    return "Today's question"
  }

  var body: some View {
    Button(action: onOpen) {
      VStack(alignment: .leading, spacing: 10) {
        LotusProgress(ink: ink)
        HStack(spacing: 10) {
          Text(title)
            .font(.fraunces(17, .italic, relativeTo: .callout))
            .foregroundStyle(ink.opacity(0.8))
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
      }
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityHint("Opens today's question")
  }
}

/// Fourteen small marks, a lotus blooming for each question answered.
struct LotusProgress: View {
  var ink: Color

  @Environment(EvaluationStore.self) private var evaluation

  var body: some View {
    HStack(spacing: 4) {
      ForEach(QuizQuestion.evaluation) { question in
        if evaluation.answers[question.id] != nil {
          LotusShape().fill(Palette.accent.opacity(0.75)).frame(width: 15, height: 10)
        } else {
          Circle().fill(ink.opacity(0.22)).frame(width: 4, height: 4).frame(width: 15, height: 10)
        }
      }
    }
    .accessibilityElement()
    .accessibilityLabel("\(evaluation.answers.count) of \(QuizQuestion.evaluation.count) questions answered")
  }
}

/// Today's question as a soft card over the dimmed screen. The question suits the moment, answers
/// share the full evaluation's saved progress, a hint shows where the answers lean, and once all are
/// answered the dosha is ready to reveal.
struct DailyQuestionOverlay: View {
  var phase: DayPhase
  var season: Season
  var ink: Color
  /// The feeling chosen in today's check-in, if any, to tie the question to.
  var feeling: Energy?
  var onReveal: (Constitution) -> Void
  var onFullEvaluation: () -> Void
  var onClose: () -> Void

  @Environment(EvaluationStore.self) private var evaluation
  @Environment(DailyQuestions.self) private var daily
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  @State private var selected: Dosha?
  @State private var justAnswered = false
  /// Set once the person chooses to keep going, so the day's limit doesn't stop them.
  @State private var keepGoing = false

  private let total = QuizQuestion.evaluation.count
  private var answered: Int { evaluation.answers.count }

  private var isAsking: Bool {
    !justAnswered && !evaluation.isComplete && (daily.canAnswerMore || keepGoing) && question != nil
  }

  private var question: QuizQuestion? {
    DailyQuestions.question(for: phase, season: season, answered: evaluation.answers)
  }

  var body: some View {
    ZStack {
      Palette.ink.opacity(0.22)
        .ignoresSafeArea()
        .onTapGesture(perform: onClose)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 16) {
        HStack {
          Text("Today's question")
            .font(TodayType.detail)
            .foregroundStyle(ink.opacity(0.7))
          Spacer()
          // While asking, the count shows this question's place; otherwise how many are answered.
          Text("\(min(answered + (isAsking ? 1 : 0), total)) of \(total)")
            .font(TodayType.detail)
            .foregroundStyle(ink.opacity(0.5))
          Button("Close", systemImage: "xmark", action: onClose)
            .labelStyle(.iconOnly)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(ink.opacity(0.5))
            .frame(width: 36, height: 36)
            .contentShape(.rect)
        }

        Group {
          if evaluation.isComplete && !justAnswered {
            ready
          } else if justAnswered {
            noted
          } else if daily.canAnswerMore || keepGoing, let question {
            ask(question)
          } else {
            rested
          }
        }
        .transition(.opacity)
      }
      .padding(22)
      .frame(maxWidth: 370)
      .background(Palette.cream, in: .rect(cornerRadius: 28, style: .continuous))
      .shadow(color: Palette.ink.opacity(0.16), radius: 28, y: 12)
      .padding(.horizontal, 16)
      .accessibilityAddTraits(.isModal)
    }
    .animation(.easeInOut(duration: 0.5), value: justAnswered)
    .animation(.easeInOut(duration: 0.5), value: answered)
  }

  // MARK: Asking

  private func ask(_ question: QuizQuestion) -> some View {
    VStack(alignment: .leading, spacing: 16) {
      if let feeling {
        Text("You're feeling \(feeling.rawValue).")
          .font(.fraunces(16, .italic, relativeTo: .callout))
          .foregroundStyle(ink.opacity(0.7))
      }
      Text(question.prompt)
        .font(TodayType.question)
        .foregroundStyle(ink.opacity(0.9))
        .fixedSize(horizontal: false, vertical: true)

      HStack(alignment: .top, spacing: 10) {
        ForEach(question.displayOptions) { option in
          optionView(option) { answer(question, with: option.dosha) }
        }
      }
      .id(question.id)

      HStack {
        Button("Not today") {
          daily.skipToday()
          onClose()
        }
        Spacer()
        Button(action: onFullEvaluation) {
          Label("Full evaluation", systemImage: "arrow.right")
            .labelStyle(TrailingIconLabelStyle())
        }
      }
      .font(TodayType.detail)
      .foregroundStyle(ink.opacity(0.6))
      .buttonStyle(.plain)
    }
  }

  /// A medium vignette with its quality and title beneath.
  private func optionView(_ option: QuizOption, action: @escaping () -> Void) -> some View {
    let isChosen = selected == option.dosha
    return Button(action: action) {
      VStack(spacing: 8) {
        VignetteView(option: option, isSelected: isChosen)
          .frame(width: 84, height: 124)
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
      .padding(.vertical, 8)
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
    VStack(alignment: .leading, spacing: 14) {
      Text(evaluation.isComplete ? "That was the last question." : "Noted. Your dosha is taking shape.")
        .font(.fraunces(20, .italic, relativeTo: .title3))
        .foregroundStyle(ink.opacity(0.85))
      LotusProgress(ink: ink)
      if !evaluation.isComplete && answered >= 5 { lean }
      if evaluation.isComplete {
        Button { justAnswered = false } label: {
          Label("See what's next", systemImage: "arrow.right").labelStyle(TrailingIconLabelStyle())
        }
        .font(TodayType.detail)
        .foregroundStyle(ink.opacity(0.8))
        .buttonStyle(.plain)
      }

      if !evaluation.isComplete {
        // Keep going one question at a time, or open the whole evaluation.
        HStack(spacing: 16) {
          // A quiet pill, so the choice to continue never feels like a push.
          Button {
            keepGoing = true
            justAnswered = false
          } label: {
            Label("Next question", systemImage: "arrow.right")
              .labelStyle(TrailingIconLabelStyle())
              .font(TodayType.detail)
              .foregroundStyle(ink.opacity(0.85))
              .padding(.horizontal, 16)
              .padding(.vertical, 10)
              .background(Palette.sand.opacity(0.45), in: .capsule)
          }
          .buttonStyle(.plain)
          Button(action: onFullEvaluation) {
            Label("Full evaluation", systemImage: "arrow.right")
              .labelStyle(TrailingIconLabelStyle())
              .font(TodayType.detail)
              .foregroundStyle(ink.opacity(0.75))
          }
          .buttonStyle(.plain)
        }
        .padding(.top, 4)
      }
    }
  }

  /// When today's questions are done or set aside.
  private var rested: some View {
    VStack(alignment: .leading, spacing: 14) {
      Text(daily.isSkippedToday ? "No question today. There's always tomorrow." : "That's enough for today. Another question tomorrow.")
        .font(.fraunces(19, .italic, relativeTo: .body))
        .foregroundStyle(ink.opacity(0.75))
      LotusProgress(ink: ink)
      if answered >= 5 { lean }
      if daily.isSkippedToday {
        Button {
          withAnimation(.easeInOut(duration: 0.5)) { daily.unskipToday() }
        } label: {
          Label("Ask me today after all", systemImage: "arrow.right")
            .labelStyle(TrailingIconLabelStyle())
            .font(TodayType.detail)
            .foregroundStyle(ink.opacity(0.8))
        }
        .buttonStyle(.plain)
      }
      // For anyone who'd rather not wait for tomorrow.
      Button(action: onFullEvaluation) {
        Label("Continue with the full evaluation", systemImage: "arrow.right")
          .labelStyle(TrailingIconLabelStyle())
          .font(TodayType.detail)
          .foregroundStyle(ink.opacity(0.7))
      }
      .buttonStyle(.plain)
    }
  }

  // MARK: Emerging lens and reveal

  /// After five answers, a soft hint of where the answers lean, offered as a preview that may change.
  private var lean: some View {
    let leaning = evaluation.tally.dominant
    let names = leaning.map(\.name)
    let joined = names.count > 1 ? names.dropLast().joined(separator: ", ") + " and " + (names.last ?? "") : (names.first ?? "")
    return HStack(alignment: .firstTextBaseline, spacing: 8) {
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
    VStack(alignment: .leading, spacing: 16) {
      Text("Your dosha is ready to discover.")
        .font(TodayType.question)
        .foregroundStyle(ink.opacity(0.9))
      LotusProgress(ink: ink)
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
