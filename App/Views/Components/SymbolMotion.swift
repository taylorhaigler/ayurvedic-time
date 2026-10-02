import SwiftUI

/// Gives the central symbol a dosha-specific idle motion: a sway, a flicker or a bob.
struct SymbolMotion: ViewModifier {
  var dosha: Dosha
  var time: TimeInterval?

  func body(content: Content) -> some View {
    let t = time ?? 0
    let active = time != nil
    switch dosha {
    case .vata:
      content
        .rotationEffect(.degrees(active ? sin(t * 2.2) * 8 : 0))
        .offset(x: active ? sin(t * 1.1) * 3 : 0)
    case .pitta:
      content
        .scaleEffect(active ? 1 + sin(t * 7) * 0.03 + sin(t * 3.3) * 0.03 : 1, anchor: .bottom)
    case .kapha:
      content
        .offset(y: active ? sin(t * 1.4) * 3 : 0)
    }
  }
}
