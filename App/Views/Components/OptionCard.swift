import SwiftUI

/// A selectable answer card, shown as a column (or a row at accessibility text sizes).
struct OptionCard: View {
  var option: QuizOption
  var isSelected: Bool
  var layout: Layout
  var action: () -> Void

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
        RoundedRectangle(cornerRadius: 18, style: .continuous)
          .fill(option.dosha.color.opacity(isSelected ? 0.24 : 0.08))
      }
      .overlay {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
          .strokeBorder(option.dosha.deepColor.opacity(isSelected ? 0.35 : 0), lineWidth: 1)
      }
      .contentShape(.rect(cornerRadius: 18))
    }
    .buttonStyle(.plain)
    .accessibilityLabel("\(option.title), \(option.dosha.name)")
    .accessibilityHint(option.detail)
    .accessibilityAddTraits(isSelected ? .isSelected : [])
  }

  private var column: some View {
    VStack(spacing: 10) {
      OptionArtwork(option: option, isSelected: isSelected)
        .aspectRatio(0.72, contentMode: .fit)
      Text(option.quality.uppercased())
        .font(.manrope(10, .bold, relativeTo: .caption2))
        .tracking(1.2)
        .foregroundStyle(option.dosha.deepColor)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .padding(.top, 4)
      Text(option.title)
        .font(.fraunces(15, relativeTo: .subheadline))
        .foregroundStyle(Palette.ink.opacity(0.85))
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
      Spacer(minLength: 4)
      Text(option.dosha.name)
        .font(.fraunces(16, .medium, relativeTo: .callout))
        .foregroundStyle(option.dosha.deepColor)
      radio
        .padding(.bottom, 6)
    }
  }

  private var row: some View {
    HStack(spacing: 14) {
      OptionArtwork(option: option, isSelected: isSelected)
        .frame(width: 64, height: 80)
      VStack(alignment: .leading, spacing: 4) {
        Text(option.quality.uppercased())
          .font(.manrope(10, .bold, relativeTo: .caption2))
          .tracking(1.2)
          .foregroundStyle(option.dosha.deepColor)
        Text(option.title)
          .font(.fraunces(15, relativeTo: .subheadline))
          .foregroundStyle(Palette.ink)
        Text(option.dosha.name)
          .font(.fraunces(16, .medium, relativeTo: .callout))
          .foregroundStyle(option.dosha.deepColor)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      radio
    }
  }

  private var radio: some View {
    ZStack {
      Circle()
        .strokeBorder(option.dosha.deepColor.opacity(0.8), lineWidth: 1.25)
      if isSelected {
        Circle()
          .fill(option.dosha.deepColor)
          .padding(4)
          .transition(.scale.combined(with: .opacity))
      }
    }
    .frame(width: 22, height: 22)
    .animation(.bouncy, value: isSelected)
  }
}
