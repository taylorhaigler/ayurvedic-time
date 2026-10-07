import SwiftUI
import UIKit

/// A selectable answer card, shown as a tall column (or a row at accessibility text sizes).
struct OptionCard: View {
  var option: QuizOption
  var isSelected: Bool
  var layout: Layout
  var action: () -> Void

  @State private var columnWidth: CGFloat = 0

  enum Layout {
    case column
    case row
  }

  var body: some View {
    Button(action: action) {
      Group {
        switch layout {
        case .column: column
        case .row: row
        }
      }
      .padding(8)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
          // A light veil over the sky; the chosen card warms to sand.
          .fill(isSelected ? AnyShapeStyle(Palette.sand.opacity(0.55)) : AnyShapeStyle(Color.white.opacity(0.2)))
          .shadow(color: Palette.sandDeep.opacity(isSelected ? 0.16 : 0), radius: 12, y: 6)
      }
      .overlay {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
          .strokeBorder(Palette.sandDeep.opacity(isSelected ? 0.35 : 0), lineWidth: 1)
      }
      .contentShape(.rect(cornerRadius: 20))
    }
    .buttonStyle(CardPressStyle())
    .animation(.smooth, value: isSelected)
    .accessibilityLabel(option.title)
    .accessibilityHint(option.detail)
    .accessibilityAddTraits(isSelected ? .isSelected : [])
  }

  private var column: some View {
    VStack(spacing: 12) {
      VignetteView(option: option, isSelected: isSelected)
        .aspectRatio(0.545, contentMode: .fit)
        // Lets the sky show through a little, so the scene belongs to the page.
        .compositingGroup()
        .opacity(isSelected ? 0.95 : 0.78)
      Text(option.quality.uppercased())
        .font(.manrope(10, .bold, relativeTo: .caption2))
        .tracking(1.2)
        .foregroundStyle(Palette.sandDeep)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .padding(.top, 6)
      Text(option.title)
        .font(.fraunces(titleSize, relativeTo: .subheadline))
        .foregroundStyle(Palette.ink.opacity(0.85))
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
      Spacer(minLength: 8)
      radio
        .padding(.bottom, 8)
    }
    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { columnWidth = $0 }
  }

  /// The largest title size (up to the design's 15 pt) at which every word fits on its own line,
  /// so long words like "overthinking" are never split across lines in narrow columns.
  private var titleSize: CGFloat {
    let base: CGFloat = 15
    guard columnWidth > 0 else { return base }
    let words = option.title.split(separator: " ").map(String.init)
    var size = base
    while size > 10 {
      let points = UIFontMetrics(forTextStyle: .subheadline).scaledValue(for: size * LayoutScale.factor)
      guard let font = UIFont(name: Font.FrauncesWeight.regular.rawValue, size: points) else { return base }
      let widest = words.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
      if widest <= columnWidth - 2 { return size }
      size -= 0.5
    }
    return size
  }

  private var row: some View {
    HStack(spacing: 14) {
      VignetteView(option: option, isSelected: isSelected)
        .frame(width: 72, height: 110)
        .compositingGroup()
        .opacity(isSelected ? 0.95 : 0.78)
      VStack(alignment: .leading, spacing: 4) {
        Text(option.quality.uppercased())
          .font(.manrope(10, .bold, relativeTo: .caption2))
          .tracking(1.2)
          .foregroundStyle(Palette.sandDeep)
        Text(option.title)
          .font(.fraunces(15, relativeTo: .subheadline))
          .foregroundStyle(Palette.ink)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      radio
    }
  }

  private var radio: some View {
    ZStack {
      Circle()
        .strokeBorder(Palette.sandDeep.opacity(0.8), lineWidth: 1.25)
      if isSelected {
        Circle()
          .fill(Palette.sandDeep)
          .padding(4)
          .transition(.scale.combined(with: .opacity))
      }
    }
    .frame(width: 22, height: 22)
    .animation(.smooth, value: isSelected)
  }
}

/// Lets a card sink slightly under the finger.
private struct CardPressStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed ? 0.97 : 1)
      .animation(.snappy, value: configuration.isPressed)
  }
}
