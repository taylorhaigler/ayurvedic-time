import SwiftUI
import UIKit

extension Notification.Name {
  static let deviceDidShake = Notification.Name("deviceDidShake")
}

extension UIWindow {
  open override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
    if motion == .motionShake {
      NotificationCenter.default.post(name: .deviceDidShake, object: nil)
    }
    super.motionEnded(motion, with: event)
  }
}

extension View {
  /// Runs an action when the device is shaken.
  func onShake(perform action: @escaping () -> Void) -> some View {
    onReceive(NotificationCenter.default.publisher(for: .deviceDidShake)) { _ in
      action()
    }
  }
}
