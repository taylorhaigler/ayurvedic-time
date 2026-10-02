import Foundation

/// A line-art motif that can be layered into an answer's arch vignette.
enum SceneElement: Hashable {
  // Sky and light
  /// Rays radiating around the central symbol.
  case rays
  /// A thin circle around the central symbol (or a head, when drawn alone).
  case halo
  /// A small crescent moon in the upper corner.
  case crescent
  /// Sparkles and tiny dots scattered across the sky.
  case stars
  /// Loose, scattered dots, like seeds or dust in the air.
  case dots
  /// Curling lines of moving air.
  case wind
  /// Extra streams of dry, gusting wind across the middle of the sky.
  case gusts
  /// Slanted strokes of falling rain.
  case rain
  /// Sharp, zigzag lines of tension.
  case jagged
  /// An unwinding spiral of thought.
  case spiral

  // Land and water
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
  /// Tall grass blades bending in a cool breeze along the ground.
  case grass
  /// A fan palm frond.
  case frond
  /// A small flight of steps.
  case stairs
  /// A balanced stack of stones.
  case cairn

  // Body and senses
  /// Dry, branching cracks, like parched earth.
  case cracks
  /// Small droplets of dew.
  case dew
  /// Curly strands of hair falling from a head.
  case curlyStrands
  /// Fine, straight strands of hair.
  case straightStrands
  /// Thick, flowing waves of hair.
  case wavyStrands
  /// Quick glance lines darting beside an eye.
  case glances

  // Rhythms
  /// An energy line that surges and dips.
  case energyWaves
  /// An energy line that climbs quickly and holds strong.
  case energySteady
  /// An energy line that rises slowly and steadily.
  case energyRise
  /// A rounded bowl.
  case bowl
  /// Rising curls of steam.
  case steam
  /// Many quick sound arcs, like rapid speech.
  case soundRapid
  /// Crisp, precise sound bars.
  case soundSharp
  /// Long, gentle sound waves.
  case soundSoft
  /// Two sweeping painterly strokes.
  case brushStrokes
}
