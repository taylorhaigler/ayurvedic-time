import SwiftUI

/// The welcome screen introducing the three doshas and the evaluation.
struct HomeView: View {
  var onBegin: () -> Void
  var onResume: () -> Void

  @Environment(EvaluationStore.self) private var store
  @State private var exploring: Dosha?
  @State private var isShowingPrimer = false
  @State private var hasAppeared = false

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        Eyebrow("What is my Dosha?")
        Text("Discover\nyour Dosha")
          .font(.fraunces(46, relativeTo: .largeTitle))
          .foregroundStyle(Palette.accent)
          .lineSpacing(-4)
        Text("Evaluate patterns in your body, mind and daily rhythms to identify your unique constitution.")
          .font(.manrope(19, relativeTo: .title3))
          .foregroundStyle(Palette.ink.opacity(0.85))
          .lineSpacing(4)

        Button {
          isShowingPrimer = true
        } label: {
          HStack(spacing: 8) {
            DoshaGlyph()
            Text("What is a dosha?")
          }
          .font(.manrope(14, .semibold, relativeTo: .subheadline))
          .foregroundStyle(Palette.accent)
          .padding(.leading, 10)
          .padding(.trailing, 14)
          .padding(.vertical, 8)
          .background(Palette.parchment, in: .capsule)
          .contentShape(.capsule)
        }
        .buttonStyle(.plain)

        FiveElementsView { exploring = $0 }
          .frame(maxWidth: .infinity)
          .padding(.vertical, 4)


      }
      .padding(.horizontal, 28)
      .padding(.top, 12)
      .padding(.bottom, 24)
      .frame(maxWidth: .infinity, alignment: .leading)
      .opacity(hasAppeared ? 1 : 0)
      .offset(y: hasAppeared ? 0 : 12)
    }
    .scrollBounceBehavior(.basedOnSize)
    .background(Palette.cream.ignoresSafeArea())
    .safeAreaInset(edge: .bottom) {
      actions
    }
    .toolbarVisibility(.hidden, for: .navigationBar)
    .sheet(item: $exploring) { dosha in
      NavigationStack {
        DoshaDetailView(dosha: dosha)
      }
    }
    .sheet(isPresented: $isShowingPrimer) {
      DoshaPrimerView()
    }
    .onAppear {
      withAnimation(.smooth(duration: 0.8)) { hasAppeared = true }
    }
  }

  @ViewBuilder
  private var actions: some View {
    VStack(alignment: .trailing, spacing: 10) {
      if let saved = store.saved {
        HStack(alignment: .center, spacing: 16) {
          VStack(alignment: .leading, spacing: 2) {
            Text("Welcome back")
              .font(.fraunces(17, .italic, relativeTo: .headline))
              .foregroundStyle(Palette.ink)
            Text("Resume question \(saved.index + 1) of \(QuizQuestion.evaluation.count)")
              .font(.manrope(13, relativeTo: .footnote))
              .foregroundStyle(Palette.softInk)
          }
          Spacer()
          Button("Continue", action: onResume)
            .buttonStyle(SoftButtonStyle(prominent: true))
        }
        Button("Start over", action: onBegin)
          .font(.manrope(14, .semibold, relativeTo: .subheadline))
          .foregroundStyle(Palette.accent)
          // Inset to match the Continue button's label, so the two lines of text end together.
          .padding(.trailing, 24)
      } else {
        Button("Begin", action: onBegin)
          .buttonStyle(SoftButtonStyle())
      }
    }
    .padding(.horizontal, 28)
    .padding(.top, 12)
    .padding(.bottom, 8)
    .frame(maxWidth: .infinity, alignment: .trailing)
    .background(Palette.cream.opacity(0.94).ignoresSafeArea())
  }
}
