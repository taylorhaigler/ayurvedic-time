import SwiftUI

/// Tallies the answers, then reveals the user's constitution: one, two or all three doshas.
struct ResultView: View {
  var constitution: Constitution
  var onRetake: () -> Void
  var onDone: () -> Void

  @State private var isRevealed = false
  @State private var exploring: Dosha?
  @State private var isShowingPrimer = false
  @State private var merges: [Dosha: Int] = [:]
  @State private var keepsake: Image?
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(TuningSettings.self) private var settings

  var body: some View {
    ZStack {
      Palette.cream.ignoresSafeArea()
      if isRevealed {
        revealed
          .transition(.opacity)
      } else {
        TallyingView()
          .transition(.opacity.combined(with: .scale(scale: 0.9)))
      }
    }
    .navigationBarBackButtonHidden()
    .toolbar {
      if isRevealed {
        ToolbarItem(placement: .confirmationAction) {
          Button("Done", systemImage: "checkmark", action: onDone)
        }
      }
    }
    .toolbarBackground(Palette.cream, for: .navigationBar)
    .sensoryFeedback(.success, trigger: isRevealed) { _, _ in settings.haptics }
    .sensoryFeedback(.impact(weight: .light, intensity: 0.5), trigger: merges) { _, _ in settings.haptics }
    .sheet(item: $exploring) { dosha in
      NavigationStack {
        DoshaDetailView(dosha: dosha)
      }
    }
    .sheet(isPresented: $isShowingPrimer) {
      DoshaPrimerView()
    }
    .task {
      try? await Task.sleep(for: .seconds(reduceMotion ? min(settings.tallyDuration, 0.8) : settings.tallyDuration))
      withAnimation(.smooth(duration: 0.8)) { isRevealed = true }
    }
  }

  private var revealed: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 28) {
        header
        ConstitutionBreakdown(constitution: constitution)
          .staggeredAppearance(order: 2)
        VStack(alignment: .leading, spacing: 14) {
          Text(constitution.dominant.count > 1 ? "Your leading doshas" : "Your leading dosha")
            .font(.fraunces(22, .medium, relativeTo: .title2))
            .foregroundStyle(Palette.accent)
            .accessibilityAddTraits(.isHeader)
          ForEach(constitution.dominant) { dosha in
            DoshaSummaryCard(dosha: dosha) { exploring = dosha }
          }
        }
        .staggeredAppearance(order: 3)

        Button("Learn about all three doshas", systemImage: "leaf") {
          isShowingPrimer = true
        }
        .font(.manrope(15, .semibold, relativeTo: .subheadline))
        .foregroundStyle(Palette.accent)
        .frame(maxWidth: .infinity)
        .staggeredAppearance(order: 4)

        Text("For education and self-reflection, not medical advice.")
          .font(.manrope(12, relativeTo: .caption))
          .foregroundStyle(Palette.softInk)
          .frame(maxWidth: .infinity)

        Button(action: onRetake) {
          Text("Retake Evaluation")
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(SoftButtonStyle())
      }
      .padding(.horizontal, 24)
      .padding(.bottom, 32)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
  }

  private var header: some View {
    VStack(spacing: 18) {
      ZStack(alignment: .bottom) {
        NestedArches(count: 8, spacing: 9)
          .stroke((constitution.dominant.first ?? .vata).deepColor.opacity(0.14), lineWidth: 1)
          .frame(width: 280, height: 170)
        HStack(alignment: .bottom, spacing: 12) {
          ForEach(Array(constitution.dominant.enumerated()), id: \.element) { offset, dosha in
            DoshaEmblem(dosha: dosha, size: emblemSize, twinkles: true, isAlive: true)
              // A soft swell as the elements merge into the arch.
              .keyframeAnimator(initialValue: 1.0, trigger: merges[dosha, default: 0]) { emblem, scale in
                emblem.scaleEffect(scale, anchor: .bottom)
              } keyframes: { _ in
                SpringKeyframe(1.07, duration: 0.25, spring: .snappy)
                SpringKeyframe(1, duration: 0.6, spring: .bouncy)
              }
              .overlay {
                ElementOrbit(dosha: dosha, radius: emblemSize * 0.72, delay: 0.9 + Double(offset) * 0.3) {
                  merges[dosha, default: 0] += 1
                }
                .offset(y: emblemSize * 0.08)
              }
              .staggeredAppearance(order: Double(offset) * 0.5, rise: 24)
          }
        }
      }
      .frame(maxWidth: .infinity)
      .padding(.top, 8)

      VStack(spacing: 10) {
        Eyebrow("Your Constitution")
        Text(constitution.title)
          .font(.fraunces(46, .medium, relativeTo: .largeTitle))
          .foregroundStyle(Palette.accent)
          .multilineTextAlignment(.center)
          .minimumScaleFactor(0.7)
        if constitution.kind == .tridoshic {
          Text(constitution.dominant.map(\.name).joined(separator: " · "))
            .font(.fraunces(18, .italic, relativeTo: .headline))
            .foregroundStyle(Palette.softInk)
        }
        Text(constitution.subtitle)
          .font(.manrope(17, relativeTo: .body))
          .foregroundStyle(Palette.softInk)
          .multilineTextAlignment(.center)
          .lineSpacing(3)
          .fixedSize(horizontal: false, vertical: true)
        if keepsake != nil {
          Label("Press and hold to save or share a keepsake", systemImage: "hand.tap")
            .font(.manrope(12, relativeTo: .caption))
            .foregroundStyle(Palette.softInk)
            .padding(.top, 4)
        }
      }
      .frame(maxWidth: .infinity)
      .accessibilityElement(children: .combine)
      .accessibilityAddTraits(.isHeader)
      .staggeredAppearance(order: 1)
    }
    .contentShape(.rect)
    .contextMenu {
      if let keepsake {
        ShareLink(
          item: keepsake,
          preview: SharePreview("My Prana constitution: \(constitution.title)", image: keepsake)
        ) {
          Label("Share Keepsake", systemImage: "square.and.arrow.up")
        }
      }
    } preview: {
      KeepsakeCard(constitution: constitution)
    }
    .task {
      if let image = KeepsakeCard.image(for: constitution) {
        keepsake = Image(uiImage: image)
      }
    }
  }

  private var emblemSize: CGFloat {
    switch constitution.dominant.count {
    case 3: 60
    case 2: 76
    default: 96
    }
  }
}

private extension View {
  /// Fades and lifts content into place, one gentle step after another.
  func staggeredAppearance(order: Double, rise: CGFloat = 14) -> some View {
    modifier(StaggeredAppearance(order: order, rise: rise))
  }
}

private struct StaggeredAppearance: ViewModifier {
  var order: Double
  var rise: CGFloat
  @State private var isVisible = false
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(TuningSettings.self) private var settings

  func body(content: Content) -> some View {
    content
      .opacity(isVisible ? 1 : 0)
      .offset(y: isVisible || reduceMotion ? 0 : rise)
      .onAppear {
        withAnimation(.smooth(duration: 0.9).delay(0.15 + order * 0.25)) {
          isVisible = true
        }
      }
  }
}
