import SwiftUI

/// A vignette's colour, taken from what it depicts rather than its dosha:
/// moons at dusk blue, suns and flames in amber, plants in sage, water in sea glass,
/// air in pale sky, stone and clay in earth. Anything else stays a neutral sand.
enum VignetteTone {
  case night, sun, plant, water, air, earth, sand

  var background: Color {
    switch self {
    case .night: Color(red: 0.776, green: 0.780, blue: 0.863)
    case .sun: Color(red: 0.965, green: 0.851, blue: 0.671)
    case .plant: Color(red: 0.820, green: 0.867, blue: 0.765)
    case .water: Color(red: 0.776, green: 0.871, blue: 0.867)
    case .air: Color(red: 0.863, green: 0.902, blue: 0.929)
    case .earth: Color(red: 0.886, green: 0.808, blue: 0.729)
    case .sand: Palette.sand
    }
  }

  var ink: Color {
    switch self {
    case .night: Color(red: 0.204, green: 0.212, blue: 0.369)
    case .sun: Color(red: 0.471, green: 0.298, blue: 0.098)
    case .plant: Color(red: 0.231, green: 0.322, blue: 0.200)
    case .water: Color(red: 0.165, green: 0.318, blue: 0.333)
    case .air: Color(red: 0.231, green: 0.333, blue: 0.408)
    case .earth: Color(red: 0.408, green: 0.263, blue: 0.169)
    case .sand: Palette.sandDeep
    }
  }

  init(for option: QuizOption) {
    switch option.focal {
    case .veiledMoon: self = .night
    case .bowl: self = .earth
    case .figure, .portrait, .eye, .symbol: self = .sand
    case .none: self = option.scene.contains(.cracks) ? .earth : .sand
    case .drawing(let motif):
      switch motif {
      case .crescent, .halfMoon, .fullMoon, .star: self = .night
      case .sun, .risingSun, .flame, .ember, .lamp, .bolt, .target, .key: self = .sun
      case .leaf, .leaves, .tree, .stump, .lotus, .dandelion, .nest, .butterfly: self = .plant
      case .drop, .swans, .cloud: self = .water
      case .gust, .flock, .bird, .songbird, .feather, .kite, .balloon, .pinwheel, .windChime, .notes, .flute, .arrow, .paintbrush: self = .air
      case .boulder, .anchor, .elephant, .snail, .summit, .gem, .sloth: self = .earth
      case .book: self = .sand
      }
    }
  }
}
