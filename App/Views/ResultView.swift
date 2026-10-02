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
    .overlay {
      if isRevealed {
        RevealAtmosphere(doshas: constitution.dominant)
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
          .doshaAppearance(lead, order: 2)
        VStack(alignment: .leading, spacing: 14) {
          Text(constitution.dominant.count > 1 ? "Your leading doshas" : "Your leading dosha")
            .font(.fraunces(22, .medium, relativeTo: .title2))
            .foregroundStyle(Palette.accent)
            .accessibilityAddTraits(.isHeader)
          ForEach(constitution.dominant) { dosha in
            DoshaSummaryCard(dosha: dosha) { exploring = dosha }
          }
        }
        .doshaAppearance(lead, order: 3)

        Button("Learn about all three doshas", systemImage: "leaf") {
          isShowingPrimer = true
        }
        .font(.manrope(15, .semibold, relativeTo: .subheadline))
        .foregroundStyle(Palette.accent)
        .frame(maxWidth: .infinity)
        .doshaAppearance(lead, order: 4)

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
              .doshaAppearance(dosha, order: Double(offset) * 0.5)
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
          Label("Press to save or share your dosha", systemImage: "hand.tap")
            .font(.manrope(12, .semibold, relativeTo: .caption))
            .foregroundStyle(Palette.accent)
            .padding(.top, 4)
        }
      }
      .frame(maxWidth: .infinity)
      .accessibilityElement(children: .combine)
      .accessibilityAddTraits(.isHeader)
      .doshaAppearance(lead, order: 1)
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

  /// The leading dosha, whose element sets how the result arrives.
  private var lead: Dosha { constitution.dominant.first ?? .vata }

  private var emblemSize: CGFloat {
    switch constitution.dominant.count {
    case 3: 60
    case 2: 76
    default: 96
    }
  }
}

private extension View {
  /// Brings content in the way its dosha moves: blown in on the air, burning in like a flame,
  /// or arriving like a wave of water. One gentle step after another.
  func doshaAppearance(_ dosha: Dosha, order: Double) -> some View {
    modifier(DoshaAppearance(dosha: dosha, order: order))
  }
}

private struct DoshaAppearance: ViewModifier {
  var dosha: Dosha
  var order: Double
  @State private var progress = 0.0
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  func body(content: Content) -> some View {
    Group {
      if reduceMotion {
        content.opacity(progress)
      } else {
        content.modifier(DoshaEntrance(dosha: dosha, progress: progress))
      }
    }
    .onAppear {
      withAnimation(animation.delay(0.3 + order * 0.5)) {
        progress = 1
      }
    }
  }

  private var animation: Animation {
    if reduceMotion { return .smooth(duration: 0.6) }
    switch dosha {
    case .vata: return .easeOut(duration: 2.4)
    case .pitta: return .easeInOut(duration: 2.4)
    case .kapha: return .easeOut(duration: 3.0)
    }
  }
}

/// The frame-by-frame look of a dosha entrance at a given progress, from 0 (hidden) to 1 (settled).
private struct DoshaEntrance: ViewModifier, Animatable {
  var dosha: Dosha
  var progress: Double

  var animatableData: Double {
    get { progress }
    set { progress = newValue }
  }

  func body(content: Content) -> some View {
    let p = min(max(progress, 0), 1)
    let rest = 1 - p
    switch dosha {
    case .vata:
      // Swept in from the side on a strong gust, tumbling and fluttering before it settles.
      content
        .opacity(min(1, p * 2))
        .blur(radius: 10 * rest)
        .rotationEffect(.degrees(-14 * rest * cos(p * 3 * .pi)), anchor: .leading)
        .scaleEffect(x: 1 + 0.12 * rest, y: 1 - 0.06 * rest, anchor: .leading)
        .offset(
          x: -160 * pow(rest, 2) + 14 * sin(p * 2.5 * .pi) * rest,
          y: -26 * sin(p * .pi) * rest
        )

    case .pitta:
      // Kindled from the bottom up: a bright burning edge climbs through the content,
      // leaving it glowing hot and flickering before it steadies.
      let edge = p * 1.5 - 0.25
      let flicker = p < 1 ? 0.82 + 0.18 * sin(p * 52) : 1
      content
        .overlay {
          LinearGradient(
            stops: [
              .init(color: .clear, location: clamp(edge - 0.32)),
              .init(color: dosha.color, location: clamp(edge - 0.12)),
              .init(color: Palette.cream, location: clamp(edge - 0.02)),
              .init(color: .clear, location: max(clamp(edge), clamp(edge - 0.02) + 0.001)),
            ],
            startPoint: .bottom,
            endPoint: .top
          )
          .opacity(rest > 0 ? 0.95 : 0)
          .blendMode(.sourceAtop)
        }
        .compositingGroup()
        .mask {
          LinearGradient(
            stops: [
              .init(color: .black, location: clamp(edge - 0.18)),
              .init(color: .clear, location: max(clamp(edge), clamp(edge - 0.18) + 0.001)),
            ],
            startPoint: .bottom,
            endPoint: .top
          )
        }
        .brightness(0.32 * rest)
        .saturation(1 + 0.8 * rest)
        .blur(radius: 4 * rest)
        .scaleEffect(0.94 + 0.06 * p, anchor: .bottom)
        .offset(y: 10 * rest)
        .opacity(min(1, p * 1.6) * flicker)

    case .kapha:
      // Carried in on a wave: a wavy water line washes across, tinting the content as it passes,
      // and it rises and settles with a soft swell.
      let edge = p * 1.4 - 0.2
      content
        .overlay {
          LinearGradient(
            stops: [
              .init(color: .clear, location: clamp(edge - 0.4)),
              .init(color: dosha.color, location: clamp(edge - 0.08)),
              .init(color: .clear, location: max(clamp(edge + 0.04), clamp(edge - 0.08) + 0.001)),
            ],
            startPoint: .leading,
            endPoint: .trailing
          )
          .opacity(rest > 0 ? 0.9 : 0)
          .blendMode(.sourceAtop)
        }
        .compositingGroup()
        .mask { WaveRevealShape(progress: p) }
        .scaleEffect(x: 1, y: 1 + 0.08 * sin(p * 2 * .pi) * rest, anchor: .bottom)
        .offset(y: 60 * pow(rest, 2) - 12 * sin(p * .pi) * rest)
        .opacity(min(1, p * 1.4))
    }
  }

  private func clamp(_ value: Double) -> Double { min(max(value, 0), 1) }
}
