import SwiftUI

/// An illustrated tile for an answer: a swatch of the dosha color with line-art arches and the answer's symbol.
struct OptionArtwork: View {
  var option: QuizOption
  var isSelected: Bool

  var body: some View {
    let dosha = option.dosha
    ZStack {
      LinearGradient(
        colors: [dosha.color, dosha.color.mix(with: Palette.cream, by: isSelected ? 0.12 : 0.3)],
        startPoint: .top,
        endPoint: .bottom
      )
      NestedArches(count: 5, spacing: 6)
        .stroke(dosha.onColor.opacity(0.35), lineWidth: 0.75)
        .padding(.horizontal, 10)
        .padding(.top, 14)
      Image(systemName: option.symbol)
        .font(.system(size: 34, weight: .ultraLight))
        .foregroundStyle(dosha.onColor)
        .symbolEffect(.bounce, value: isSelected)
        .offset(y: 8)
    }
    .clipShape(.rect(cornerRadius: 14, style: .continuous))
    .accessibilityHidden(true)
  }
}
