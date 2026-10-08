import SwiftUI

/// Shows how much each dosha contributed to the user's answers. The three colors first swirl
/// together like watercolor, then soak into the bars as the percentages count up.
struct ConstitutionBreakdown: View {
  var constitution: Constitution
  /// Opens a dosha's full page from its name, when offered.
  var onOpen: ((Dosha) -> Void)? = nil

  @State private var phase = Phase.mixing
  @State private var shown: [Dosha: Double] = [:]
  @State private var didFinishCounting = false
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(TuningSettings.self) private var settings

  private enum Phase {
    case mixing
    case settled
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Eyebrow("Your Blend")
      ZStack {
        rows
          .opacity(phase == .settled ? 1 : 0)
        if phase == .mixing {
          WatercolorSwirl(doshas: constitution.ranked)
            .transition(.opacity.combined(with: .scale(scale: 1.4)))
        }
      }
    }
    // No card: the blend sits straight on the page's sky.
    .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: didFinishCounting) { _, finished in
      finished && settings.haptics
    }
    .task { await play() }
  }

  /// One soft bar shared by the three doshas in proportion, with each name and share beneath.
  private var rows: some View {
    let ranked = constitution.ranked
    return VStack(alignment: .leading, spacing: 10) {
      GeometryReader { proxy in
        HStack(spacing: 3) {
          ForEach(ranked) { dosha in
            Capsule()
              .fill(dosha.color)
              .frame(width: max((proxy.size.width - 6) * (shown[dosha] ?? 0), 0))
          }
          Spacer(minLength: 0)
        }
        .blur(radius: didFinishCounting || reduceMotion ? 0 : 3)
        .background(Capsule().fill(Palette.sand.opacity(0.25)))
        .clipShape(.capsule)
      }
      .frame(height: 6)

      HStack(alignment: .firstTextBaseline, spacing: 0) {
        ForEach(Array(ranked.enumerated()), id: \.element) { index, dosha in
          let value = shown[dosha] ?? 0
          // Each name is a way into that dosha's full page.
          Button { onOpen?(dosha) } label: {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
              Image(systemName: dosha.symbol)
                .font(.system(size: 12, weight: .light))
                .foregroundStyle(dosha.deepColor)
                .accessibilityHidden(true)
              Text(dosha.name)
                .font(.manrope(14, .semibold, relativeTo: .subheadline))
                .foregroundStyle(dosha.deepColor)
                .dottedUnderline(dosha.deepColor.opacity(onOpen == nil ? 0 : 0.45))
              Text(value, format: .percent.precision(.fractionLength(0)))
                .font(.manrope(14, relativeTo: .subheadline))
                .foregroundStyle(dosha.deepColor)
                .monospacedDigit()
                .contentTransition(.numericText(value: value))
            }
            .contentShape(.rect)
          }
          .buttonStyle(.plain)
          .tapTarget()
          .disabled(onOpen == nil)
          .frame(maxWidth: .infinity, alignment: index == 0 ? .leading : (index == ranked.count - 1 ? .trailing : .center))
          .accessibilityElement(children: .ignore)
          .accessibilityLabel(dosha.name)
          .accessibilityValue(Text(constitution.share(of: dosha), format: .percent.precision(.fractionLength(0))))
          .accessibilityAddTraits(onOpen == nil ? [] : .isButton)
          .accessibilityAction { onOpen?(dosha) }
        }
      }
    }
  }

  private func play() async {
    let finalShares = Dictionary(uniqueKeysWithValues: Dosha.allCases.map { ($0, constitution.share(of: $0)) })
    if reduceMotion {
      phase = .settled
      shown = finalShares
      didFinishCounting = true
      return
    }
    try? await Task.sleep(for: .seconds(1.6))
    withAnimation(.smooth(duration: 0.7)) { phase = .settled }
    try? await Task.sleep(for: .seconds(0.3))
    withAnimation(.smooth(duration: 1.4)) { shown = finalShares }
    try? await Task.sleep(for: .seconds(1.4))
    withAnimation(.smooth(duration: 0.5)) { didFinishCounting = true }
  }
}

/// Three soft blooms of color circling and blending into one another.
private struct WatercolorSwirl: View {
  var doshas: [Dosha]

  var body: some View {
    TimelineView(.animation) { context in
      let time = context.date.timeIntervalSinceReferenceDate
      ZStack {
        ForEach(Array(doshas.enumerated()), id: \.element) { index, dosha in
          let angle = time * 1.4 + Double(index) * 2 * .pi / 3
          let radius = 20 + sin(time * 2 + Double(index)) * 6
          Circle()
            .fill(dosha.color.opacity(0.75))
            .frame(width: 52, height: 52)
            .blur(radius: 12)
            .offset(x: cos(angle) * radius * 1.6, y: sin(angle) * radius * 0.6)
            .blendMode(.multiply)
        }
      }
      .frame(maxWidth: .infinity)
    }
    .frame(height: 70)
    .accessibilityHidden(true)
  }
}
