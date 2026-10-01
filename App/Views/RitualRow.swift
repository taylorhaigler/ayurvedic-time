import SwiftUI

/// A balancing practice with a line-art icon.
struct RitualRow: View {
  var ritual: Ritual
  var dosha: Dosha

  var body: some View {
    HStack(alignment: .top, spacing: 16) {
      Image(systemName: ritual.symbol)
        .font(.system(size: 22, weight: .ultraLight))
        .foregroundStyle(dosha.deepColor)
        .frame(width: 52, height: 52)
        .background(dosha.color.opacity(0.12), in: .circle)
        .overlay(Circle().strokeBorder(dosha.deepColor.opacity(0.35), lineWidth: 0.75))
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 4) {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
          Text(ritual.name)
            .font(.fraunces(17, .medium, relativeTo: .headline))
            .foregroundStyle(Palette.ink)
          if let sanskrit = ritual.sanskrit {
            Text(sanskrit)
              .font(.fraunces(15, .italic, relativeTo: .subheadline))
              .foregroundStyle(dosha.deepColor)
          }
        }
        Text(ritual.detail)
          .font(.manrope(14, relativeTo: .subheadline))
          .foregroundStyle(Palette.softInk)
          .lineSpacing(2)
          .fixedSize(horizontal: false, vertical: true)
      }
    }
    .accessibilityElement(children: .combine)
  }
}
