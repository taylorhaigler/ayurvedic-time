import UIKit

/// The app is designed on iPhone 17 Pro (402 × 874 pt). On smaller screens, such as iPhone 14 Pro,
/// type and key fixed-size elements scale down together so every screen fits without crowding.
enum LayoutScale {
  static let factor: CGFloat = {
    let bounds = UIScreen.main.bounds
    let width = min(bounds.width, bounds.height)
    let height = max(bounds.width, bounds.height)
    let fit = min(width / 402, height / 874)
    guard fit < 0.999 else { return 1 }
    return max(0.8, fit * 0.95)
  }()

  /// Scales a design measurement for the current screen.
  static func of(_ value: CGFloat) -> CGFloat { value * factor }
}
