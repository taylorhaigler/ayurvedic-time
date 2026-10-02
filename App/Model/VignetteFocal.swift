import CoreGraphics

/// The central drawing of an answer's vignette.
enum VignetteFocal: Hashable {
  /// An SF Symbol, drawn at an ultralight weight.
  case symbol(String)
  /// A hand-drawn line figure of a given build.
  case figure(Build)
  /// A hand-drawn line eye.
  case eye(EyeStyle)
  /// A hand-drawn line motif, like a sun, moon or feather.
  case drawing(Motif)
  /// A crescent moon partly hidden behind a cloud.
  case veiledMoon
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

  enum Motif: Hashable {
    case sun
    case risingSun
    case crescent
    case halfMoon
    case fullMoon
    case leaf
    case drop
    case cloud
    case bolt
    case flock
    case bird
    case arrow
    case star
    case lotus
    case feather
    case gem
    case tree
    case butterfly
    case summit
    case nest
    case flame

    /// The drawing's size as fractions of the tile's width.
    var size: CGSize {
      switch self {
      case .risingSun: CGSize(width: 0.66, height: 0.4)
      case .flock: CGSize(width: 0.72, height: 0.5)
      case .bird: CGSize(width: 0.56, height: 0.3)
      case .arrow: CGSize(width: 0.62, height: 0.24)
      case .lotus: CGSize(width: 0.6, height: 0.5)
      case .feather, .tree: CGSize(width: 0.44, height: 0.62)
      case .flame: CGSize(width: 0.36, height: 0.48)
      case .drop: CGSize(width: 0.38, height: 0.48)
      case .bolt: CGSize(width: 0.3, height: 0.5)
      case .butterfly: CGSize(width: 0.56, height: 0.5)
      case .summit: CGSize(width: 0.56, height: 0.5)
      case .nest: CGSize(width: 0.56, height: 0.42)
      case .cloud: CGSize(width: 0.56, height: 0.4)
      case .crescent, .halfMoon, .fullMoon, .sun, .star: CGSize(width: 0.42, height: 0.42)
      case .leaf, .gem: CGSize(width: 0.44, height: 0.44)
      }
    }
  }
}
