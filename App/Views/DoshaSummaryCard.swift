import SwiftUI

/// A brief, tappable summary of a dominant dosha, opening its full detail.
struct DoshaSummaryCard: View {
  var dosha: Dosha
  var onExplore: () -> Void

  var body: some View {
    Button(action: onExplore) {
      VStack(alignment: .leading, spacing: 14) {
        HStack(spacing: 14) {
          Image(systemName: dosha.symbol)
            .font(.system(size: 20, weight: .light))
            .foregroundStyle(dosha.deepColor)
            .frame(width: 46, height: 46)
            .background(dosha.tint(0.25), in: .circle)
          VStack(alignment: .leading, spacing: 2) {
            Text(dosha.name)
              .font(.fraunces(22, .medium, relativeTo: .title3))
              .foregroundStyle(Palette.accent)
            Text(dosha.elements)
              .font(.manrope(13, relativeTo: .footnote))
              .foregroundStyle(Palette.softInk)
          }
        }
        FlowLayout(spacing: 6) {
          ForEach(dosha.profile.qualities.prefix(4), id: \.self) { quality in
            Text(quality)
              .font(.manrope(13, .semibold, relativeTo: .footnote))
              .foregroundStyle(dosha.deepColor)
              .padding(.horizontal, 12)
              .padding(.vertical, 6)
              .background(dosha.tint(0.16), in: .capsule)
          }
        }
        Text(dosha.profile.balanceWith)
          .font(.fraunces(16, .italic, relativeTo: .callout))
          .foregroundStyle(Palette.ink.opacity(0.85))
          .multilineTextAlignment(.leading)
        HStack(spacing: 6) {
          Text("Explore \(dosha.name)")
          Image(systemName: "chevron.right")
        }
        .font(.manrope(14, .bold, relativeTo: .subheadline))
        .foregroundStyle(dosha.deepColor)
      }
      .padding(20)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
          .fill(dosha.tint(0.08))
          .strokeBorder(dosha.deepColor.opacity(0.15), lineWidth: 1)
      }
      .contentShape(.rect(cornerRadius: 22))
    }
    .buttonStyle(SummaryPressStyle())
  }
}

private struct SummaryPressStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed ? 0.98 : 1)
      .animation(.snappy, value: configuration.isPressed)
  }
}
