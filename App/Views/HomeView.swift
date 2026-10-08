import SwiftUI

/// The welcome screen introducing the three doshas and the evaluation.
struct HomeView: View {
  var onBegin: () -> Void
  var onResume: () -> Void

  @Environment(EvaluationStore.self) private var store
  @State private var exploring: Dosha?
  @Namespace private var morph
  @State private var isShowingPrimer = false
  @State private var hasAppeared = false
  /// Shorter screens (like iPhone 14 Pro) tighten the spacing so everything fits without shrinking.
  @State private var isCompact = false

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: isCompact ? 10 : 20) {
        Eyebrow("What is my Dosha?")
        Text("Discover your Dosha")
          .font(.fraunces(34, relativeTo: .title))
          .headlineInk()
        Text("A few playful questions about your body, mind and daily rhythms reveal your dosha: your own blend of nature's qualities.")
          .font(.manrope(17, relativeTo: .body))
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
          // A dotted line, like every quiet link in the app, rather than a chip.
          .overlay(alignment: .bottom) {
            Line()
              .stroke(style: StrokeStyle(lineWidth: 0.8, dash: [1.5, 2.5]))
              .frame(height: 1)
              .offset(y: 4)
              .foregroundStyle(Palette.accent.opacity(0.45))
              .padding(.leading, 30)
          }
          .padding(.vertical, 6)
          .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .tapTarget()

        // The elements and their caption scale with the screen, keeping their designed proportions.
        FiveElementsView { exploring = $0 }
          .matchedTransitionSource(id: "elements", in: morph)
          .scaleEffect(LayoutScale.factor, anchor: .top)
          .frame(height: 348 * LayoutScale.factor, alignment: .top)
          .frame(maxWidth: .infinity)
          // A little breathing room below the "What is a dosha?" button.
          .padding(.top, isCompact ? 30 : 44)
          .padding(.bottom, isCompact ? -6 : 4)


      }
      .padding(.horizontal, 28)
      .padding(.top, isCompact ? 14 : 24)
      .padding(.bottom, 24)
      .frame(maxWidth: .infinity, alignment: .leading)
      .opacity(hasAppeared ? 1 : 0)
      .offset(y: hasAppeared ? 0 : 12)
    }
    .scrollBounceBehavior(.basedOnSize)
    // The hour's sky, as on Today, so the whole app shares one light.
    .background(TodaySky(obstacles: []))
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
      // The dosha grows out of the elements rather than sliding up from below.
      .navigationTransition(.zoom(sourceID: "elements", in: morph))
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
            .buttonStyle(SoftButtonStyle())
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
    // No band behind the button: it rests straight on the sky.
  }
}
