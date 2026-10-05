import SwiftUI

/// The welcome screen introducing the three doshas and the evaluation.
struct HomeView: View {
  var onBegin: () -> Void
  var onResume: () -> Void
  var onSettings: () -> Void = {}

  @Environment(EvaluationStore.self) private var store
  @State private var exploring: Dosha?
  @State private var isShowingPrimer = false
  @State private var hasAppeared = false
  /// Shorter screens (like iPhone 14 Pro) tighten the spacing so everything fits without shrinking.
  @State private var isCompact = false

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: isCompact ? 13 : 20) {
        Eyebrow("What is my Dosha?")
        Text("Discover\nyour Dosha")
          .font(.fraunces(46, relativeTo: .largeTitle))
          .foregroundStyle(Palette.accent)
          .lineSpacing(-4)
        Text("Evaluate patterns in your body, mind and daily rhythms to identify your unique constitution.")
          .font(.manrope(19, relativeTo: .title3))
          .foregroundStyle(Palette.ink.opacity(0.85))
          .lineSpacing(4)

        HStack {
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
          Spacer()
          // Testing tools: previews of every result and a jump to any question.
          Button("Settings", systemImage: "slider.horizontal.3", action: onSettings)
            .labelStyle(.iconOnly)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(Palette.accent)
            .frame(width: 44, height: 44)
            .contentShape(.rect)
        }

        // The elements and their caption scale with the screen, keeping their designed proportions.
        FiveElementsView { exploring = $0 }
          .scaleEffect(LayoutScale.factor, anchor: .top)
          .frame(height: 348 * LayoutScale.factor, alignment: .top)
          .frame(maxWidth: .infinity)
          // A little breathing room below the "What is a dosha?" button.
          .padding(.top, isCompact ? 8 : 16)
          .padding(.bottom, isCompact ? -6 : 4)


      }
      .padding(.horizontal, 28)
      .padding(.top, isCompact ? 0 : 12)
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
    .onGeometryChange(for: Bool.self) { proxy in
      proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom < 870
    } action: { compact in
      isCompact = compact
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
            // Clears the saved progress but stays here, so Begin can be pressed when ready.
            Button("Start over") {
              withAnimation(.smooth) { store.clear() }
            }
              .font(.manrope(14, .semibold, relativeTo: .subheadline))
              .foregroundStyle(Palette.accent)
              .padding(.top, 6)
          }
          Spacer()
          Button("Continue", action: onResume)
            .buttonStyle(SoftButtonStyle(prominent: true))
        }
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
