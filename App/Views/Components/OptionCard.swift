import SwiftUI

/// A selectable answer card, shown as a tall column (or a row at accessibility text sizes).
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
        RoundedRectangle(cornerRadius: 20, style: .continuous)
          .fill(option.dosha.tint(isSelected ? 0.24 : 0.08))
          .shadow(color: option.dosha.deepColor.opacity(isSelected ? 0.18 : 0), radius: 12, y: 6)
      }
      .overlay {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
          .strokeBorder(option.dosha.deepColor.opacity(isSelected ? 0.35 : 0), lineWidth: 1)
      }
      .offset(y: isSelected ? -4 : 0)
      .contentShape(.rect(cornerRadius: 20))
    }
    .buttonStyle(CardPressStyle())
    .animation(.bouncy, value: isSelected)
    .accessibilityLabel(option.title)
    .accessibilityHint(option.detail)
    .accessibilityAddTraits(isSelected ? .isSelected : [])
  }

  private var column: some View {
    VStack(spacing: 12) {
      OptionArtwork(option: option, isSelected: isSelected)
        .aspectRatio(0.56, contentMode: .fit)
      Text(option.quality.uppercased())
        .font(.manrope(10, .bold, relativeTo: .caption2))
        .tracking(1.2)
        .foregroundStyle(option.dosha.deepColor)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .padding(.top, 6)
      Text(option.title)
        .font(.fraunces(15, relativeTo: .subheadline))
        .foregroundStyle(Palette.ink.opacity(0.85))
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
      Spacer(minLength: 12)
      radio
        .padding(.bottom, 10)
    }
  }

  private var row: some View {
    HStack(spacing: 14) {
      OptionArtwork(option: option, isSelected: isSelected)
        .frame(width: 72, height: 110)
      VStack(alignment: .leading, spacing: 4) {
        Text(option.quality.uppercased())
          .font(.manrope(10, .bold, relativeTo: .caption2))
          .tracking(1.2)
          .foregroundStyle(option.dosha.deepColor)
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
        .strokeBorder(option.dosha.deepColor.opacity(0.8), lineWidth: 1.25)
      if isSelected {
        Circle()
          .fill(option.dosha.deepColor)
          .padding(4)
          .transition(.scale.combined(with: .opacity))
      }
      // A soft ripple that blooms outward when the answer is chosen.
      Circle()
        .strokeBorder(option.dosha.deepColor, lineWidth: 1)
        .keyframeAnimator(initialValue: 1.0, trigger: isSelected) { ring, progress in
          ring
            .scaleEffect(1 + progress * 1.2)
            .opacity(isSelected ? (1 - progress) * 0.8 : 0)
        } keyframes: { _ in
          MoveKeyframe(0)
          CubicKeyframe(1, duration: 0.7)
        }
    }
    .frame(width: 22, height: 22)
    .animation(.bouncy, value: isSelected)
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
