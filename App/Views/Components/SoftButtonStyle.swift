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
      .padding(.horizontal, 24)
      .padding(.vertical, 16)
      .frame(minHeight: 52)
      .background {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
          .fill(prominent ? AnyShapeStyle(Palette.accent) : AnyShapeStyle(Palette.parchment.mix(with: Palette.accent, by: 0.16)))
          .shadow(color: Palette.ink.opacity(prominent ? 0.12 : 0.05), radius: 10, y: 4)
      }
      .opacity(isEnabled ? 1 : 0.4)
      .scaleEffect(configuration.isPressed ? 0.97 : 1)
      .animation(.snappy, value: configuration.isPressed)
  }
}
