import SwiftUI

/// Walks through each question of the dosha evaluation.
struct EvaluationView: View {
  var onComplete: (Constitution) -> Void

  @State private var evaluation = Evaluation()
  @State private var direction: Edge = .trailing
  @Environment(\.dismiss) private var dismiss
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
    .sensoryFeedback(.selection, trigger: evaluation.selection)
  }

  private var header: some View {
    VStack(alignment: .leading, spacing: 10) {
      Eyebrow("Dosha Evaluation")
      HStack(spacing: 12) {
        Button("Back", systemImage: "chevron.left") {
          if evaluation.isFirst {
            dismiss()
          } else {
            direction = .leading
            withAnimation(.smooth) { evaluation.goBack() }
          }
        }
        .labelStyle(.iconOnly)
        .font(.system(size: 17, weight: .semibold))
        .foregroundStyle(Palette.sage)
        .frame(width: 32, height: 44)
        .contentShape(.rect)

        VStack(alignment: .leading, spacing: 6) {
          HStack(spacing: 10) {
            Text("\(evaluation.index + 1)/\(evaluation.questions.count)")
            Text(evaluation.current.category.uppercased())
              .tracking(1.4)
          }
          .font(.manrope(11, .semibold, relativeTo: .caption))
          .foregroundStyle(Palette.sage)
          .accessibilityElement(children: .combine)
          .accessibilityLabel("Question \(evaluation.index + 1) of \(evaluation.questions.count), \(evaluation.current.category)")
          SegmentedProgress(progress: evaluation.progress)
        }
      }
    }
    .padding(.top, 8)
  }

  private var questionContent: some View {
    let question = evaluation.current
    let layout: OptionCard.Layout = dynamicTypeSize.isAccessibilitySize ? .row : .column

    return VStack(alignment: .leading, spacing: 20) {
      Text(question.prompt)
        .font(.fraunces(28, relativeTo: .title))
        .foregroundStyle(Palette.ink)
        .lineSpacing(2)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 8)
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
          .transition(.opacity.combined(with: .move(edge: .top)))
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
      .background(option.dosha.color.opacity(0.16), in: .rect(cornerRadius: 16, style: .continuous))
    }
  }

  private var continueButton: some View {
    HStack {
      Spacer()
      Button {
        direction = .trailing
        withAnimation(.smooth) {
          if let constitution = evaluation.advance() {
            onComplete(constitution)
          }
        }
      } label: {
        HStack(spacing: 10) {
          Text(evaluation.isLast ? "Reveal my Dosha" : "Continue")
          Image(systemName: evaluation.isLast ? "sparkles" : "arrow.right")
        }
      }
      .buttonStyle(SoftButtonStyle(prominent: evaluation.isLast))
      .disabled(evaluation.selection == nil)
    }
    .padding(.horizontal, 20)
    .padding(.bottom, 8)
    .padding(.top, 8)
    .background(Palette.cream.opacity(0.92).ignoresSafeArea())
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
