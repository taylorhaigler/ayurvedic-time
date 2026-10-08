import SwiftUI

/// The quiet button: sans words on a dotted line, like every link in the app. The prominent style
/// keeps a gold fill for the one big moment, revealing a dosha.
struct SoftButtonStyle: ButtonStyle {
  var prominent = false
  @Environment(\.isEnabled) private var isEnabled

  func makeBody(configuration: Configuration) -> some View {
    if prominent {
      filled(configuration)
    } else {
      configuration.label
        .linkStyle(Palette.accent, size: 17)
        .padding(.vertical, 10)
      .contentShape(.rect)
      .opacity(isEnabled ? (configuration.isPressed ? 0.6 : 1) : 0.4)
      .animation(.snappy, value: configuration.isPressed)
    }
  }

  private func filled(_ configuration: Configuration) -> some View {
    configuration.label
      .font(.manrope(15, .bold, relativeTo: .headline))
      .tracking(1.2)
      .textCase(.uppercase)
      .foregroundStyle(prominent ? Palette.cream : Palette.accent)
      .padding(.horizontal, LayoutScale.of(24))
      .padding(.vertical, LayoutScale.of(16))
      .frame(minHeight: LayoutScale.of(52))
      .background {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
          // The quiet style is a soft veil, so it sits within whatever sky or page is behind it.
          .fill(prominent ? AnyShapeStyle(Palette.accent) : AnyShapeStyle(Color.white.opacity(0.28)))
          .shadow(color: Palette.ink.opacity(prominent ? 0.12 : 0.03), radius: 10, y: 4)
      }
      .opacity(isEnabled ? 1 : 0.4)
      .scaleEffect(configuration.isPressed ? 0.97 : 1)
      .animation(.snappy, value: configuration.isPressed)
  }
}

/// A small, quiet check for closing a sheet: thin, muted and on a faint veil, so it sits within
/// the page rather than standing out from it.
struct SoftDoneButton: View {
  var action: () -> Void

  var body: some View {
    Button(action: action) {
      Image(systemName: "checkmark")
        .font(.system(size: 13, weight: .regular))
        .foregroundStyle(Palette.softInk.opacity(0.8))
        .frame(width: 32, height: 32)
        .tapTarget()
        .background(Circle().fill(Color.white.opacity(0.3)))
        .overlay(Circle().stroke(Palette.ink.opacity(0.08), lineWidth: 0.6))
        .contentShape(.circle)
    }
    .buttonStyle(.plain)
    .accessibilityLabel("Done")
  }
}

/// Grows what can be tapped to at least 44×44 pt around a small control, without moving it or
/// anything near it, so quiet links and icons stay easy to hit.
struct TapTarget: ViewModifier {
  var minimum: CGFloat = 44
  @State private var size: CGSize = .zero

  func body(content: Content) -> some View {
    let dx = max(0, (minimum - size.width) / 2)
    let dy = max(0, (minimum - size.height) / 2)
    content
      .onGeometryChange(for: CGSize.self) { $0.size } action: { size = $0 }
      .padding(.horizontal, dx)
      .padding(.vertical, dy)
      .contentShape(.rect)
      .padding(.horizontal, -dx)
      .padding(.vertical, -dy)
  }
}

extension View {
  /// At least a 44×44 pt tap area, with the control drawn exactly where it was.
  func tapTarget(_ minimum: CGFloat = 44) -> some View { modifier(TapTarget(minimum: minimum)) }
}

extension View {
  /// The app's one link style: plain sans words on a fine dotted line, wherever something can be opened.
  func linkStyle(_ color: Color, size: CGFloat = 16) -> some View {
    font(.manrope(size, .medium, relativeTo: size > 16 ? .body : .callout))
      .foregroundStyle(color)
      .dottedUnderline(color.opacity(0.45))
  }

  /// The app's quiet link mark: a fine dotted line just beneath the words.
  func dottedUnderline(_ color: Color) -> some View {
    overlay(alignment: .bottom) {
      Line()
        .stroke(style: StrokeStyle(lineWidth: 0.8, dash: [1.5, 2.5]))
        .frame(height: 1)
        .offset(y: 3)
        .foregroundStyle(color)
    }
  }
}
