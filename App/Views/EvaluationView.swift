import SwiftUI

/// Walks through each question of the dosha evaluation. Progress is saved as you go.
struct EvaluationView: View {
  var onComplete: (Constitution) -> Void

  @State private var evaluation: Evaluation
  /// Whether the question is showing; it fades out, changes while hidden, then eases back in.
  @State private var isQuestionVisible = true
  @State private var isTurning = false
  @Environment(EvaluationStore.self) private var store
  @Environment(TuningSettings.self) private var settings
  @Environment(\.dismiss) private var dismiss
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  init(resuming progress: EvaluationProgress?, onComplete: @escaping (Constitution) -> Void) {
    self.onComplete = onComplete
    _evaluation = State(initialValue: Evaluation(resuming: progress))
  }

  var body: some View {
    ScrollViewReader { proxy in
      ScrollView {
        VStack(alignment: .leading, spacing: 14) {
          header
          questionContent
            .id(evaluation.current.id)
            .transition(.identity)
            .opacity(isQuestionVisible ? 1 : 0)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
      }
      .onChange(of: evaluation.index) {
        proxy.scrollTo(Self.topAnchor, anchor: .top)
      }
    }
    .scrollBounceBehavior(.basedOnSize)
    .background(Palette.cream.ignoresSafeArea())
    .safeAreaInset(edge: .bottom) {
      continueButton
    }
    .toolbarVisibility(.hidden, for: .navigationBar)
    .navigationBarBackButtonHidden()
    .sensoryFeedback(.selection, trigger: evaluation.selection) { _, _ in settings.haptics }
    .onChange(of: evaluation.snapshot) { _, snapshot in
      store.save(snapshot)
    }
  }

  private static let topAnchor = "top"

  private var header: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack {
        Eyebrow("What is my Dosha?")
          .id(Self.topAnchor)
        Spacer()
        Button("Save and Exit", systemImage: "xmark") {
          dismiss()
        }
        .labelStyle(.iconOnly)
        .font(.system(size: 15, weight: .medium))
        .foregroundStyle(Palette.softInk)
        .frame(width: 44, height: 44)
        .contentShape(.rect)
        .accessibilityHint("Your answers are saved so you can return later")
      }
      HStack(spacing: 12) {
        Button("Previous Question", systemImage: "chevron.left") {
          turn { evaluation.goBack() }
        }
        .labelStyle(.iconOnly)
        .font(.system(size: 17, weight: .semibold))
        .foregroundStyle(Palette.accent)
        .frame(width: 32, height: 44)
        .contentShape(.rect)
        .opacity(evaluation.isFirst ? 0 : 1)
        .disabled(evaluation.isFirst)

        VStack(alignment: .leading, spacing: 2) {
          HStack(spacing: 10) {
            Text("\(evaluation.index + 1)/\(evaluation.questions.count)")
              .monospacedDigit()
              .contentTransition(.numericText(value: Double(evaluation.index)))
            Text(evaluation.current.category.uppercased())
              .tracking(1.4)
          }
          .font(.manrope(11, .semibold, relativeTo: .caption))
          .foregroundStyle(Palette.accent)
          .accessibilityElement(children: .ignore)
          .accessibilityLabel("Question \(evaluation.index + 1) of \(evaluation.questions.count), \(evaluation.current.category)")
          ProgressVine(
            total: evaluation.questions.count,
            current: evaluation.index,
            isCurrentAnswered: evaluation.selection != nil
          ) { index in
            turn { evaluation.goTo(index) }
          }
        }
      }
    }
  }

  private var questionContent: some View {
    let question = evaluation.current
    let layout: OptionCard.Layout = dynamicTypeSize.isAccessibilitySize ? .row : .column

    return VStack(alignment: .leading, spacing: 14) {
      Text(question.prompt)
        .font(.fraunces(23, relativeTo: .title))
        .foregroundStyle(Palette.accent)
        .lineSpacing(2)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 4)
        .accessibilityAddTraits(.isHeader)

      Group {
        if layout == .column {
          HStack(alignment: .top, spacing: 8) { optionCards(question, layout: layout) }
            .fixedSize(horizontal: false, vertical: true)
        } else {
          VStack(spacing: 10) { optionCards(question, layout: layout) }
        }
      }

      if let selection = evaluation.selection,
         let option = question.options.first(where: { $0.dosha == selection }) {
        detailCallout(option, showsPointer: layout == .column, options: displayOrder(question))
          .id(option.dosha)
          .transition(.opacity.combined(with: .offset(y: -8)))
      }
    }
    .animation(.smooth, value: evaluation.selection)
  }

  /// The answers in an order that varies by question (but stays the same each visit),
  /// so no position always belongs to the same dosha.
  private func displayOrder(_ question: QuizQuestion) -> [QuizOption] {
    // Questions whose answers read as a natural progression keep that order.
    let progressions: [Int: [Dosha]] = [
      1: [.vata, .pitta, .kapha],  // Body frame: slim → medium → sturdy
      4: [.vata, .pitta, .kapha],  // Eyes: lively → intense → soft
      5: [.kapha, .vata, .pitta],  // Energy: slow → variable → steady
      6: [.vata, .kapha, .pitta],  // Appetite: irregular → gentle → strong
    ]
    if let sequence = progressions[question.id] {
      return sequence.compactMap { dosha in question.options.first { $0.dosha == dosha } }
    }
    let orders = [[0, 1, 2], [2, 0, 1], [1, 2, 0], [0, 2, 1], [2, 1, 0], [1, 0, 2]]
    let order = orders[question.id * 5 % orders.count]
    return order.compactMap { question.options.indices.contains($0) ? question.options[$0] : nil }
  }

  private func optionCards(_ question: QuizQuestion, layout: OptionCard.Layout) -> some View {
    ForEach(displayOrder(question)) { option in
      OptionCard(option: option, isSelected: evaluation.selection == option.dosha, layout: layout) {
        evaluation.select(option.dosha)
      }
    }
  }

  private func detailCallout(_ option: QuizOption, showsPointer: Bool, options: [QuizOption]) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      if showsPointer {
        HStack(spacing: 8) {
          ForEach(options) { candidate in
            Image(systemName: "arrow.down")
              .font(.system(size: 12, weight: .light))
              .foregroundStyle(Palette.sandDeep)
              .opacity(candidate.dosha == option.dosha ? 1 : 0)
              .frame(maxWidth: .infinity)
          }
        }
        .accessibilityHidden(true)
      }
      VStack(alignment: .leading, spacing: 4) {
        Text(option.title)
          .font(.fraunces(16, .medium, relativeTo: .headline))
          .foregroundStyle(Palette.sandDeep)
        Text(option.detail)
          .font(.manrope(14, relativeTo: .subheadline))
          .foregroundStyle(Palette.ink.opacity(0.8))
          .lineSpacing(2)
          .fixedSize(horizontal: false, vertical: true)
      }
      .padding(.horizontal, 14)
      .padding(.vertical, 12)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(Palette.cream.mix(with: Palette.sand, by: 0.45), in: .rect(cornerRadius: 16, style: .continuous))
    }
  }

  private var continueButton: some View {
    HStack {
      Spacer()
      Button {
        if evaluation.isLast {
          withAnimation(.smooth) {
            if let constitution = evaluation.advance() {
              onComplete(constitution)
            }
          }
        } else {
          turn { _ = evaluation.advance() }
        }
      } label: {
        HStack(spacing: 10) {
          Text(evaluation.isLast ? "Reveal my Dosha" : "Continue")
          if evaluation.isLast {
            Image(systemName: "sparkles")
              .symbolEffect(.pulse, options: .repeating, isActive: evaluation.selection != nil && !reduceMotion)
          }
        }
      }
      .buttonStyle(SoftButtonStyle(prominent: evaluation.isLast))
      .disabled(evaluation.selection == nil)
      .animation(.smooth, value: evaluation.isLast)
    }
    .padding(.horizontal, 20)
    .padding(.bottom, 8)
    .padding(.top, 8)
    .background(Palette.cream.opacity(0.94).ignoresSafeArea())
  }

  /// Moves between questions gently: the current one fades softly away, the next is put in place
  /// while hidden (so nothing shifts or overlaps), and then it fades into view without moving.
  private func turn(_ change: @escaping () -> Void) {
    guard !isTurning else { return }
    if reduceMotion {
      withAnimation(.easeInOut(duration: 0.3)) { change() }
      return
    }
    isTurning = true
    withAnimation(.easeIn(duration: 0.3)) { isQuestionVisible = false }
    Task {
      try? await Task.sleep(for: .milliseconds(320))
      // Swap instantly while hidden, so the new question is already settled when it appears.
      var instant = Transaction()
      instant.disablesAnimations = true
      withTransaction(instant) { change() }
      try? await Task.sleep(for: .milliseconds(40))
      withAnimation(.easeInOut(duration: 0.6)) { isQuestionVisible = true }
      try? await Task.sleep(for: .milliseconds(600))
      isTurning = false
    }
  }
}

