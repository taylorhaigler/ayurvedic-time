import SwiftUI

/// A brief summary of a dominant dosha. Its qualities flip to reveal their meaning,
/// and the card opens the dosha's full detail.
struct DoshaSummaryCard: View {
  var dosha: Dosha
  var onExplore: () -> Void

  @State private var pulses = 0
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack(spacing: 14) {
        Image(systemName: dosha.symbol)
          .font(.system(size: 20, weight: .light))
          .foregroundStyle(dosha.deepColor)
          .frame(width: 46, height: 46)
          .background(dosha.tint(0.25), in: .circle)
          .accessibilityHidden(true)
        VStack(alignment: .leading, spacing: 2) {
          Text(dosha.name)
            .font(.fraunces(22, .medium, relativeTo: .title3))
            .foregroundStyle(Palette.accent)
          Text(dosha.elements)
            .font(.manrope(15, relativeTo: .footnote))
            .foregroundStyle(Palette.softInk)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
      }
      FlowLayout(spacing: 6) {
        ForEach(dosha.profile.qualities.prefix(4), id: \.self) { quality in
          QualityChip(quality: quality, dosha: dosha)
        }
      }
      Text(dosha.profile.balanceIntro)
        .font(.fraunces(16, .italic, relativeTo: .callout))
        .foregroundStyle(Palette.ink.opacity(0.85))
        .multilineTextAlignment(.leading)
      Button(action: onExplore) {
        HStack(spacing: 6) {
          Text("Explore \(dosha.name)")
          Image(systemName: "chevron.right")
            .keyframeAnimator(initialValue: 0.0, trigger: pulses) { chevron, nudge in
              chevron.offset(x: nudge * 5)
            } keyframes: { _ in
              SpringKeyframe(1, duration: 0.3, spring: .snappy)
              SpringKeyframe(0, duration: 0.5, spring: .bouncy)
            }
        }
        .font(.manrope(15, .bold, relativeTo: .subheadline))
        .foregroundStyle(dosha.deepColor)
        .frame(minHeight: 44)
        .contentShape(.rect)
        .keyframeAnimator(initialValue: 1.0, trigger: pulses) { link, scale in
          link.scaleEffect(scale, anchor: .leading)
        } keyframes: { _ in
          SpringKeyframe(1.08, duration: 0.3, spring: .snappy)
          SpringKeyframe(1, duration: 0.6, spring: .bouncy)
        }
      }
      .buttonStyle(.plain)
    }
    .padding(.horizontal, 20)
    .padding(.top, 20)
    .padding(.bottom, 10)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background {
      RoundedRectangle(cornerRadius: 22, style: .continuous)
        .fill(dosha.tint(0.08))
        .strokeBorder(dosha.deepColor.opacity(0.15), lineWidth: 1)
    }
    // Tapping anywhere else on the card also opens the dosha's detail.
    .contentShape(.rect(cornerRadius: 22))
    .onTapGesture(perform: onExplore)
    .onScrollVisibilityChange(threshold: 0.9) { isVisible in
      // Invite exploration once, the first time the card is fully in view.
      guard isVisible, pulses == 0, !reduceMotion else { return }
      Task {
        try? await Task.sleep(for: .seconds(0.4))
        pulses += 1
      }
    }
  }
}
