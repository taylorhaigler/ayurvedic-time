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
  /// A head, neck and shoulders seen from behind, with hair of a given texture.
  case portrait(HairTexture)
  /// A bowl resting on the ground, in one of three moods.
  case bowl(BowlStyle)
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

  enum HairTexture: Hashable {
    /// A full, frizzy cloud of coils.
    case coily
    /// Fine hair falling straight.
    case straight
    /// Thick, lustrous waves.
    case wavy
  }

  enum BowlStyle: Hashable {
    /// Light and mostly empty, a few grains drifting away on the air.
    case sparse
    /// Full, with strong curls of steam.
    case steaming
    /// Wide and heaped, with one slow curl of steam.
    case heaped
  }

  enum Motif: Hashable {
    case gust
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
    case lamp
    case leaves
    case ember
    case target
    case songbird
    case dandelion
    case key
    case elephant
    case snail
    case kite
    case swans
    case anchor
    case book
    case stump
    case windChime
    case sloth
    case balloon
    case boulder
    case flute
    case notes
    case paintbrush
    case pinwheel

    /// Whether the drawing stands on the ground line rather than floating at the focus.
    var restsOnGround: Bool {
      switch self {
      case .elephant, .snail, .ember, .swans, .anchor, .stump, .summit, .tree, .boulder, .pinwheel: true
      default: false
      }
    }

    /// Whether the drawing hides the scene lines behind it.
    var masksBehind: Bool {
      restsOnGround || self == .sloth || self == .book
    }

    /// The drawing's size as fractions of the tile's width.
    var size: CGSize {
      switch self {
      case .gust: CGSize(width: 0.52, height: 0.36)
      case .risingSun: CGSize(width: 0.66, height: 0.4)
      case .flock: CGSize(width: 0.72, height: 0.5)
      case .bird: CGSize(width: 0.56, height: 0.3)
      case .arrow: CGSize(width: 0.62, height: 0.24)
      case .lotus: CGSize(width: 0.6, height: 0.5)
      case .feather: CGSize(width: 0.44, height: 0.62)
      case .tree: CGSize(width: 0.8, height: 0.86)
      case .flame: CGSize(width: 0.36, height: 0.48)
      case .drop: CGSize(width: 0.38, height: 0.48)
      case .bolt: CGSize(width: 0.3, height: 0.5)
      case .butterfly: CGSize(width: 0.56, height: 0.5)
      case .summit: CGSize(width: 0.72, height: 0.5)
      case .nest: CGSize(width: 0.56, height: 0.42)
      case .cloud: CGSize(width: 0.56, height: 0.4)
      case .lamp: CGSize(width: 0.6, height: 0.5)
      case .target: CGSize(width: 0.56, height: 0.56)
      case .songbird: CGSize(width: 0.66, height: 0.54)
      case .dandelion: CGSize(width: 0.52, height: 0.66)
      case .key: CGSize(width: 0.54, height: 0.3)
      case .elephant: CGSize(width: 0.76, height: 0.54)
      case .snail: CGSize(width: 0.66, height: 0.44)
      case .kite: CGSize(width: 0.62, height: 0.72)
      case .swans: CGSize(width: 0.74, height: 0.56)
      case .anchor: CGSize(width: 0.5, height: 0.62)
      case .book: CGSize(width: 0.56, height: 0.4)
      case .stump: CGSize(width: 0.6, height: 0.46)
      case .windChime: CGSize(width: 0.46, height: 0.7)
      case .sloth: CGSize(width: 0.8, height: 0.74)
      case .balloon: CGSize(width: 0.46, height: 0.7)
      case .boulder: CGSize(width: 0.72, height: 0.5)
      case .flute: CGSize(width: 0.74, height: 0.44)
      case .notes: CGSize(width: 0.78, height: 0.62)
      case .paintbrush: CGSize(width: 0.62, height: 0.66)
      case .pinwheel: CGSize(width: 0.56, height: 0.86)
      case .leaves: CGSize(width: 0.62, height: 0.56)
      case .ember: CGSize(width: 0.54, height: 0.54)
      case .halfMoon, .fullMoon: CGSize(width: 0.52, height: 0.52)
      case .crescent, .sun, .star: CGSize(width: 0.42, height: 0.42)
      case .leaf, .gem: CGSize(width: 0.44, height: 0.44)
      }
    }
  }
}
