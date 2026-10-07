import SwiftUI

/// A gentle, pill-shaped button with uppercase Manrope type.
struct SoftButtonStyle: ButtonStyle {
  var prominent = false
  @Environment(\.isEnabled) private var isEnabled

  func makeBody(configuration: Configuration) -> some View {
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
