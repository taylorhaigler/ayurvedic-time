import SwiftUI

/// Tallies the answers, then reveals the user's constitution: one, two or all three doshas.
struct ResultView: View {
  var constitution: Constitution
  var onRetake: () -> Void
  var onDone: () -> Void
  /// Opens already revealed and scrolled to the lotus, skipping the tally.
  var startsAtLotus = false
  /// Opens already revealed at the top, skipping the tally, for a dosha that's already known.
  var startsRevealed = false

  @State private var isRevealed = false
  @State private var exploring: Dosha?
  /// Takes the person to Today, when the app offers it.
  @Environment(\.openToday) private var openToday
  /// Shared by the open petal and the dosha page it grows into.
  @Namespace private var morph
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
      // Sharing as a small icon in the corner; the page is home now, so there's nothing to dismiss.
      if isRevealed, let keepsake {
        ToolbarItem(placement: .topBarTrailing) {
          ShareLink(item: keepsake,
                    preview: SharePreview("My Dosha constitution: \(constitution.title)", image: keepsake)) {
            // Just the icon, resting on the sky.
            Image(systemName: "square.and.arrow.up")
              .font(.system(size: 15, weight: .light))
              .foregroundStyle(Palette.softInk.opacity(0.8))
              .frame(width: 32, height: 32)
              .tapTarget()
              .contentShape(.rect)
          }
          .accessibilityLabel("Share your dosha")
        }
        .sharedBackgroundVisibility(.hidden)
      }
    }
    // No bar behind the ✓: the page's sky carries on up under it as you scroll.
    .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
    .sensoryFeedback(.success, trigger: isRevealed) { _, _ in settings.haptics }
    .sensoryFeedback(.impact(weight: .light, intensity: 0.5), trigger: merges) { _, _ in settings.haptics }
    .sheet(item: $exploring) { dosha in
      NavigationStack {
        DoshaDetailView(dosha: dosha)
      }
      // The open petal grows into the dosha's page.
      .navigationTransition(.zoom(sourceID: dosha, in: morph))
    }
    .sheet(isPresented: $isShowingPrimer) {
      DoshaPrimerView()
    }
    .onAppear { if startsAtLotus || startsRevealed { isRevealed = true } }
    .task {
      guard !startsAtLotus, !startsRevealed else { return }
      try? await Task.sleep(for: .seconds(reduceMotion ? min(settings.tallyDuration, 0.8) : settings.tallyDuration))
      withAnimation(.smooth(duration: 0.8)) { isRevealed = true }
    }
  }

  /// The bridge from a result to a day: what the blend is for, how this very hour meets it, and
  /// the one clear way onward.
  private var meaning: some View {
    let phase = DayPhase(rawValue: settings.phaseOverride) ?? .at()
    let hour = settings.phaseOverride >= 0 ? phase.representativeHour
      : Double(Calendar.current.component(.hour, from: .now)) + Double(Calendar.current.component(.minute, from: .now)) / 60
    let around = Dosha.at(hour: hour)
    let own = constitution.dominant.first ?? .vata
    return VStack(alignment: .leading, spacing: 14) {
      Eyebrow("What this means")
      Text("Your dosha is your own blend of nature's qualities. It becomes a way to notice how different times, seasons and places meet you.")
        .font(.manrope(16, relativeTo: .body))
        .foregroundStyle(Palette.ink.opacity(0.85))
        .lineSpacing(5)
        .fixedSize(horizontal: false, vertical: true)
      // How this very hour meets the person, along a thin thread in its dosha's colour.
      VStack(alignment: .leading, spacing: 6) {
        Text("Right now, it's a \(around.name) \(phase.name.lowercased()).")
          .font(.fraunces(18, .italic, relativeTo: .body))
          .foregroundStyle(around.softInk)
        Text(LearnTopic.meeting(around, with: own, during: "these hours"))
          .font(.manrope(15, relativeTo: .subheadline))
          .foregroundStyle(Palette.softInk)
          .lineSpacing(4)
          .fixedSize(horizontal: false, vertical: true)
      }
      .padding(.leading, 14)
      .overlay(alignment: .leading) {
        Capsule().fill(around.color.opacity(0.8)).frame(width: 2)
      }
      Button("Explore your day") { openToday?() }
        .buttonStyle(SoftButtonStyle())
        .accessibilityHint("Goes to Today")
    }
  }

  private var revealed: some View {
    ScrollViewReader { proxy in
    ScrollView {
      VStack(alignment: .leading, spacing: 28) {
        header
        ConstitutionBreakdown(constitution: constitution)
          .doshaAppearance(entrance, order: 2)
        meaning
          .doshaAppearance(entrance, order: 3)
        VStack(alignment: .leading, spacing: 14) {
          // A gold eyebrow, like "Your blend" above it.
          Eyebrow(constitution.dominant.count > 1 ? "Explore your doshas" : "Explore your dosha")
            .accessibilityAddTraits(.isHeader)
          // Each petal opens one facet, and each facet goes deeper one layer at a time.
          DoshaLotus(doshas: constitution.dominant, transitionSpace: morph) { exploring = $0 }
            .id("lotus")
            .padding(.top, 6)
        }
        .doshaAppearance(entrance, order: 4)


        // Two quiet links on one line, both dotted, with a dot between.
        HStack(spacing: 8) {
          DoshaGlyph()
            .padding(.trailing, -2)
          closingLink("Learn about all three doshas") { isShowingPrimer = true }
          Text("·")
            .font(.manrope(15, .bold, relativeTo: .subheadline))
            .foregroundStyle(Palette.accent.opacity(0.5))
            .accessibilityHidden(true)
          closingLink("Retake evaluation", action: onRetake)
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
      }
      .padding(.horizontal, 28)
      .padding(.bottom, 32)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(TodaySky(obstacles: []))
    .onAppear {
      guard startsAtLotus else { return }
      Task {
        try? await Task.sleep(for: .milliseconds(150))
        proxy.scrollTo("lotus", anchor: .top)
      }
    }
    }
  }

  private func closingLink(_ title: String, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Text(title)
        .font(.manrope(14, .semibold, relativeTo: .subheadline))
        .foregroundStyle(Palette.accent)
        .overlay(alignment: .bottom) {
          Line()
            .stroke(style: StrokeStyle(lineWidth: 0.8, dash: [1.5, 2.5]))
            .frame(height: 1)
            .offset(y: 3)
            .foregroundStyle(Palette.accent.opacity(0.45))
        }
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .tapTarget()
  }

  private var header: some View {
    VStack(spacing: 18) {
      ZStack(alignment: .bottom) {
        // A few faint arcs rather than many.
        NestedArches(count: 3, spacing: 16)
          .stroke((constitution.dominant.first ?? .vata).deepColor.opacity(0.09), lineWidth: 0.8)
          .frame(width: LayoutScale.of(280), height: LayoutScale.of(170))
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
              .doshaAppearance(nil, order: Double(offset) * 0.5)
          }
        }
      }
      .frame(maxWidth: .infinity)
      .padding(.top, 8)

      VStack(spacing: 10) {
        Eyebrow("Your dosha")
        Text(constitution.title)
          .font(.fraunces(46, .medium, relativeTo: .largeTitle))
          .headlineInk()
          .multilineTextAlignment(.center)
          .minimumScaleFactor(0.7)
        if constitution.kind == .tridoshic {
          Text(constitution.dominant.map(\.name).joined(separator: " · "))
            .font(.fraunces(18, .italic, relativeTo: .headline))
            .foregroundStyle(Palette.softInk)
        }
        Text(constitution.overview)
          .font(.manrope(16, relativeTo: .body))
          .foregroundStyle(Palette.softInk)
          .multilineTextAlignment(.center)
          .lineSpacing(6)
          .padding(.horizontal, 14)
          .padding(.top, 4)
          .fixedSize(horizontal: false, vertical: true)
      }
      .frame(maxWidth: .infinity)
      .accessibilityElement(children: .combine)
      .accessibilityAddTraits(.isHeader)
      .doshaAppearance(entrance, order: 1)
    }
    .contentShape(.rect)
    .contextMenu {
      if let keepsake {
        ShareLink(
          item: keepsake,
          preview: SharePreview("My Dosha constitution: \(constitution.title)", image: keepsake)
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

  /// A single dosha arrives in its element's style; blends share one gentle, unified rise.
  private var entrance: Dosha? { nil }

  private var emblemSize: CGFloat {
    switch constitution.dominant.count {
    case 3: LayoutScale.of(60)
    case 2: LayoutScale.of(76)
    default: LayoutScale.of(96)
    }
  }
}

private extension View {
  /// Brings content in the way its dosha moves: blown in on the air, burning in like a flame,
  /// or arriving like a wave of water. One gentle step after another.
  func doshaAppearance(_ dosha: Dosha?, order: Double) -> some View {
    modifier(DoshaAppearance(dosha: dosha, order: order))
  }
}

private struct DoshaAppearance: ViewModifier {
  /// The element style to arrive in, or nil for a shared, gentle rise.
  var dosha: Dosha?
  var order: Double
  @State private var progress = 0.0
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  func body(content: Content) -> some View {
    Group {
      if reduceMotion {
        content.opacity(progress)
      } else if let dosha {
        content.modifier(DoshaEntrance(dosha: dosha, progress: progress))
      } else {
        content
          .opacity(progress)
          .blur(radius: 3 * (1 - progress))
          .offset(y: 12 * (1 - progress))
      }
    }
    .onAppear {
      withAnimation(animation.delay(0.25 + order * 0.4)) {
        progress = 1
      }
    }
  }

  private var animation: Animation {
    if reduceMotion { return .smooth(duration: 0.6) }
    guard let dosha else { return .easeOut(duration: 1.8) }
    switch dosha {
    case .vata: return .easeOut(duration: 2.0)
    case .pitta: return .easeInOut(duration: 2.0)
    case .kapha: return .easeOut(duration: 2.5)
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
        .opacity(min(1, p * 1.8))
        .blur(radius: 3 * rest)
        .rotationEffect(.degrees(-2 * rest * cos(p * 2.5 * .pi)), anchor: .leading)
        .offset(
          x: -26 * pow(rest, 2) + 3 * sin(p * 2 * .pi) * rest,
          y: -4 * sin(p * .pi) * rest
        )

    case .pitta:
      // Kindled from the bottom up: a bright burning edge climbs through the content,
      // leaving it glowing hot and flickering before it steadies.
      let edge = p * 1.5 - 0.25
      let flicker = p < 1 ? 0.94 + 0.06 * sin(p * 40) : 1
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
          .opacity(rest > 0 ? 0.28 : 0)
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
        .brightness(0.14 * rest)
        .saturation(1 + 0.3 * rest)
        .blur(radius: 2 * rest)
        .scaleEffect(0.98 + 0.02 * p, anchor: .bottom)
        .offset(y: 4 * rest)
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
          .opacity(rest > 0 ? 0.24 : 0)
          .blendMode(.sourceAtop)
        }
        .compositingGroup()
        .mask { WaveRevealShape(progress: p) }
        .scaleEffect(x: 1, y: 1 + 0.025 * sin(p * 2 * .pi) * rest, anchor: .bottom)
        .offset(y: 22 * pow(rest, 2) - 4 * sin(p * .pi) * rest)
        .opacity(min(1, p * 1.4))
    }
  }

  private func clamp(_ value: Double) -> Double { min(max(value, 0), 1) }
}
