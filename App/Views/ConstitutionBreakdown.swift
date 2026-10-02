import SwiftUI

/// Shows how much each dosha contributed to the user's answers. The three colors first swirl
/// together like watercolor, then soak into the bars as the percentages count up.
struct ConstitutionBreakdown: View {
  var constitution: Constitution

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
    VStack(alignment: .leading, spacing: 18) {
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
    .padding(20)
    .background {
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .fill(.white.opacity(0.6))
        .strokeBorder(Palette.line, lineWidth: 1)
    }
    .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: didFinishCounting) { _, finished in
      finished && settings.haptics
    }
    .task { await play() }
  }

  private var rows: some View {
    VStack(alignment: .leading, spacing: 18) {
      ForEach(constitution.ranked) { dosha in
        let share = constitution.share(of: dosha)
        let value = shown[dosha] ?? 0
        VStack(alignment: .leading, spacing: 8) {
          HStack(alignment: .firstTextBaseline) {
            Image(systemName: dosha.symbol)
              .font(.system(size: 15, weight: .light))
              .foregroundStyle(dosha.deepColor)
              .accessibilityHidden(true)
            Text(dosha.name)
              .font(.fraunces(19, .medium, relativeTo: .headline))
              .foregroundStyle(Palette.accent)
            Text(dosha.elements)
              .font(.manrope(13, relativeTo: .footnote))
              .foregroundStyle(Palette.softInk)
            Spacer()
            Text(value, format: .percent.precision(.fractionLength(0)))
              .font(.manrope(15, .semibold, relativeTo: .subheadline))
              .foregroundStyle(dosha.deepColor)
              .monospacedDigit()
              .contentTransition(.numericText(value: value))
          }
          GeometryReader { proxy in
            ZStack(alignment: .leading) {
              Capsule().fill(dosha.tint(0.15))
              // The fill bleeds in softly, like wet paint, then sharpens.
              Capsule()
                .fill(dosha.color)
                .frame(width: proxy.size.width * value)
                .blur(radius: didFinishCounting || reduceMotion ? 0 : 3)
            }
          }
          .frame(height: 8)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(dosha.name), \(dosha.elements)")
        .accessibilityValue(Text(share, format: .percent.precision(.fractionLength(0))))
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
          let radius = 26 + sin(time * 2 + Double(index)) * 8
          Circle()
            .fill(dosha.color.opacity(0.75))
            .frame(width: 74, height: 74)
            .blur(radius: 14)
            .offset(x: cos(angle) * radius * 1.6, y: sin(angle) * radius * 0.6)
            .blendMode(.multiply)
        }
      }
      .frame(maxWidth: .infinity)
    }
    .frame(height: 140)
    .accessibilityHidden(true)
  }
}
