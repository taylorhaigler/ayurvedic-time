import Foundation

/// A line-art motif that can be layered into an answer's arch vignette.
enum SceneElement: Hashable {
  /// Rays radiating around the central symbol.
  case rays
  /// A thin circle haloing the central symbol.
  case halo
  /// A small crescent moon in the upper corner.
  case crescent
  /// Sparkles and tiny dots scattered across the sky.
  case stars
  /// Loose, scattered dots, like seeds or dust in the air.
  case dots
  /// Curling lines of moving air.
  case wind
  /// A single, quiet horizon line.
  case horizon
  /// Two soft, sweeping desert dunes.
  case dunes
  /// Overlapping rounded hills.
  case hills
  /// Layered mountain peaks with ridgelines.
  case mountains
  /// Gentle rows of water waves.
  case waves
  /// Concentric ripples spreading over still water.
  case ripples
  /// A leafy branch rising from the lower corner.
  case sprig
  /// A fan palm frond.
  case frond
  /// A small flight of steps.
  case stairs
}
