import SwiftUI

/// Walks through each question of the dosha evaluation. Progress is saved as you go.
struct EvaluationView: View {
  var onComplete: (Constitution) -> Void

  @State private var evaluation: Evaluation
  @State private var direction: Edge = .trailing
  @State private var isCelebrating = false
  @State private var isFinale = false
  @Environment(EvaluationStore.self) private var store
  @Environment(\.dismiss) private var dismiss
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  init(resuming progress: EvaluationProgress?, onComplete: @escaping (Constitution) -> Void) {
    self.onComplete = onComplete
    _evaluation = State(initialValue: Evaluation(resuming: progress))
  }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        header
        questionContent
          .id(evaluation.current.id)
          .transition(questionTransition)
      }
      .padding(.horizontal, 20)
      .padding(.bottom, 24)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .scrollBounceBehavior(.basedOnSize)
    .background(Palette.cream.ignoresSafeArea())
    .safeAreaInset(edge: .bottom) {
      continueButton
    }
    .toolbarVisibility(.hidden, for: .navigationBar)
    .navigationBarBackButtonHidden()
    .overlay {
      if isFinale {
        finale
          .transition(.opacity)
      }
    }
    .allowsHitTesting(!isCelebrating)
    .sensoryFeedback(.selection, trigger: evaluation.selection)
    .sensoryFeedback(.impact(weight: .light, intensity: 0.7), trigger: isCelebrating)
    .sensoryFeedback(.success, trigger: isFinale)
    .onChange(of: evaluation.snapshot) { _, snapshot in
      store.save(snapshot)
    }
  }

  private var header: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack {
        Eyebrow("What is my Dosha?")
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
          direction = .leading
          withAnimation(.smooth) { evaluation.goBack() }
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
            isCurrentAnswered: evaluation.selection != nil,
            isCelebrating: isCelebrating
          )
        }
      }
    }
  }

  private var questionContent: some View {
    let question = evaluation.current
    let layout: OptionCard.Layout = dynamicTypeSize.isAccessibilitySize ? .row : .column

    return VStack(alignment: .leading, spacing: 22) {
      Text(question.prompt)
        .font(.fraunces(28, relativeTo: .title))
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
        detailCallout(option, showsPointer: layout == .column, options: question.options)
          .id(option.dosha)
          .transition(.opacity.combined(with: .offset(y: -8)))
      }
    }
    .animation(.smooth, value: evaluation.selection)
  }

  private func optionCards(_ question: QuizQuestion, layout: OptionCard.Layout) -> some View {
    ForEach(question.options) { option in
      OptionCard(option: option, isSelected: evaluation.selection == option.dosha, layout: layout) {
        evaluation.select(option.dosha)
      }
    }
  }

  private func detailCallout(_ option: QuizOption, showsPointer: Bool, options: [QuizOption]) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      if showsPointer {
        HStack(spacing: 8) {
          ForEach(options) { candidate in
            Image(systemName: "arrow.down")
              .font(.system(size: 14, weight: .light))
              .foregroundStyle(option.dosha.deepColor)
              .opacity(candidate.dosha == option.dosha ? 1 : 0)
              .frame(maxWidth: .infinity)
          }
        }
        .accessibilityHidden(true)
      }
      VStack(alignment: .leading, spacing: 6) {
        Text(option.title)
          .font(.fraunces(18, .medium, relativeTo: .headline))
          .foregroundStyle(option.dosha.deepColor)
        Text(option.detail)
          .font(.manrope(15, relativeTo: .subheadline))
          .foregroundStyle(Palette.ink.opacity(0.8))
          .lineSpacing(3)
          .fixedSize(horizontal: false, vertical: true)
      }
      .padding(16)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(option.dosha.tint(0.16), in: .rect(cornerRadius: 16, style: .continuous))
    }
  }

  private var continueButton: some View {
    HStack {
      Spacer()
      Button {
        direction = .trailing
        if evaluation.isLast {
          if let constitution = evaluation.advance() {
            playFinale(then: constitution)
          }
        } else {
          withAnimation(.smooth) { _ = evaluation.advance() }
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

  /// The lotus finale: lotuses rise along the waterline, then a large lotus unfolds before the tally.
  private var finale: some View {
    FinaleBloom()
  }

  private func playFinale(then constitution: Constitution) {
    isCelebrating = true
    Task {
      if !reduceMotion {
        try? await Task.sleep(for: .seconds(1.3))
        withAnimation(.smooth(duration: 0.6)) { isFinale = true }
        try? await Task.sleep(for: .seconds(2.6))
      }
      onComplete(constitution)
    }
  }

  private var questionTransition: AnyTransition {
    if reduceMotion { return .opacity }
    let opposite: Edge = direction == .trailing ? .leading : .trailing
    return .asymmetric(
      insertion: .move(edge: direction).combined(with: .opacity),
      removal: .move(edge: opposite).combined(with: .opacity)
    )
  }
}

/// A cream veil with a large lotus unfolding at its center.
private struct FinaleBloom: View {
  @State private var isOpen = false

  var body: some View {
    ZStack {
      Palette.cream.opacity(0.94).ignoresSafeArea()
      VStack(spacing: 28) {
        LotusBloom(isOpen: isOpen)
        Text("Your answers are in bloom")
          .font(.fraunces(22, .italic, relativeTo: .title3))
          .foregroundStyle(Palette.accent)
          .opacity(isOpen ? 1 : 0)
          .offset(y: isOpen ? 0 : 8)
          .animation(.smooth(duration: 0.8).delay(0.8), value: isOpen)
      }
    }
    .accessibilityElement(children: .combine)
    .accessibilityLabel("Your answers are in bloom")
    .task {
      try? await Task.sleep(for: .seconds(0.5))
      isOpen = true
    }
  }
}
