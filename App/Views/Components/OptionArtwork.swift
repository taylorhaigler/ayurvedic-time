import SwiftUI

/// A soft, illustrated tile for an answer: a tinted gradient with line-art arches and the answer's symbol.
struct OptionArtwork: View {
  var option: QuizOption
  var isSelected: Bool

  var body: some View {
    let dosha = option.dosha
    ZStack {
      LinearGradient(
        colors: [dosha.color.opacity(isSelected ? 0.55 : 0.32), dosha.color.opacity(0.10)],
        startPoint: .top,
        endPoint: .bottom
      )
      NestedArches(count: 5, spacing: 6)
        .stroke(dosha.deepColor.opacity(0.18), lineWidth: 0.75)
        .padding(.horizontal, 10)
        .padding(.top, 14)
      Image(systemName: option.symbol)
        .font(.system(size: 34, weight: .ultraLight))
        .foregroundStyle(dosha.deepColor)
        .symbolEffect(.bounce, value: isSelected)
        .offset(y: 8)
    }
    .clipShape(.rect(cornerRadius: 14, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: 14, style: .continuous)
        .strokeBorder(dosha.deepColor.opacity(0.15), lineWidth: 0.5)
    }
    .accessibilityHidden(true)
  }
}
