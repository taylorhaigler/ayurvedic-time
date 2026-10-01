import SwiftUI

/// Shows how much each dosha contributed to the user's answers.
struct ConstitutionBreakdown: View {
  var constitution: Constitution
  @State private var isRevealed = false

  var body: some View {
    VStack(alignment: .leading, spacing: 18) {
      Eyebrow("Your Blend")
      ForEach(constitution.ranked) { dosha in
        let share = constitution.share(of: dosha)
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
            Text(share, format: .percent.precision(.fractionLength(0)))
              .font(.manrope(15, .semibold, relativeTo: .subheadline))
              .foregroundStyle(dosha.deepColor)
              .monospacedDigit()
          }
          GeometryReader { proxy in
            ZStack(alignment: .leading) {
              Capsule().fill(dosha.tint(0.15))
              Capsule()
                .fill(dosha.color)
                .frame(width: proxy.size.width * (isRevealed ? share : 0))
            }
          }
          .frame(height: 8)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(dosha.name), \(dosha.elements)")
        .accessibilityValue(Text(share, format: .percent.precision(.fractionLength(0))))
      }
    }
    .onAppear {
      withAnimation(.smooth(duration: 1.4).delay(0.8)) { isRevealed = true }
    }
    .padding(20)
    .background {
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .fill(.white.opacity(0.6))
        .strokeBorder(Palette.line, lineWidth: 1)
    }
  }
}
