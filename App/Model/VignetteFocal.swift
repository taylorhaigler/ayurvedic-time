import Foundation

/// The central drawing of an answer's vignette.
enum VignetteFocal: Hashable {
  /// An SF Symbol, drawn at an ultralight weight.
  case symbol(String)
  /// A hand-drawn line figure of a given build.
  case figure(Build)
  /// A hand-drawn line eye.
  case eye(EyeStyle)
  /// No central drawing; the scene's line art stands on its own.
  case none

  enum Build: Hashable {
    case slender
    case balanced
    case sturdy
  }

  enum EyeStyle: Hashable {
    /// Small and quick.
    case lively
    /// Bright and piercing.
    case intense
    /// Large and gentle, with lashes.
    case soft
  }
}
