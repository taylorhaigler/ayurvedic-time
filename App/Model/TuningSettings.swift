import Foundation
import Observation

/// Fine-tuning controls for the app's motion and scoring, adjusted from the hidden settings pane.
@Observable
final class TuningSettings {
  enum Key {
    static let breathDepth = "tuning.breathDepth"
    static let breathDuration = "tuning.breathDuration"
    static let elementsHold = "tuning.elementsHold"
    static let elementsGather = "tuning.elementsGather"
    static let loopLength = "tuning.loopLength"
    static let tallyDuration = "tuning.tallyDuration"
    static let answerMotion = "tuning.answerMotion"
    static let motionSpeed = "tuning.motionSpeed"
    static let haptics = "tuning.haptics"
    static let blendThreshold = "tuning.blendThreshold"
    static let phaseOverride = "tuning.phaseOverride"
    static let seasonOverride = "tuning.seasonOverride"
  }

  enum Default {
    static let breathDepth = 1.0
    static let breathDuration = 5.0
    static let elementsHold = 2.4
    static let elementsGather = 2.2
    static let loopLength = 8.0
    static let tallyDuration = 1.8
    static let answerMotion = true
    static let motionSpeed = 1.0
    static let haptics = true
    static let blendThreshold = 0.75
    static let phaseOverride = -1
    static let seasonOverride = -1
  }

  /// How far the dosha orbs swell as they breathe, relative to the default.
  var breathDepth: Double { didSet { save(breathDepth, Key.breathDepth) } }
  /// Seconds for one full breath of the dosha orbs.
  var breathDuration: Double { didSet { save(breathDuration, Key.breathDuration) } }
  /// Seconds the five elements float before gathering.
  var elementsHold: Double { didSet { save(elementsHold, Key.elementsHold) } }
  /// Seconds the elements take to gather into the doshas.
  var elementsGather: Double { didSet { save(elementsGather, Key.elementsGather) } }
  /// Seconds for one full loop of the elements gathering and parting.
  var loopLength: Double { didSet { save(loopLength, Key.loopLength) } }
  /// Seconds "Tallying your answers…" shows before the result.
  var tallyDuration: Double { didSet { save(tallyDuration, Key.tallyDuration) } }
  /// Whether chosen answers play their breeze, embers or ripples.
  var answerMotion: Bool { didSet { save(answerMotion, Key.answerMotion) } }
  /// Speed of the answer motion, relative to the default.
  var motionSpeed: Double { didSet { save(motionSpeed, Key.motionSpeed) } }
  /// Whether the app plays haptic feedback.
  var haptics: Bool { didSet { save(haptics, Key.haptics) } }
  /// A dosha counts as leading when it scores at least this share of the top dosha.
  var blendThreshold: Double { didSet { save(blendThreshold, Key.blendThreshold) } }
  /// A time of day to show on Today instead of the clock's (-1 follows the clock).
  var phaseOverride: Int { didSet { save(phaseOverride, Key.phaseOverride) } }
  /// A season to show on Today instead of the calendar's (-1 follows the calendar).
  var seasonOverride: Int { didSet { save(seasonOverride, Key.seasonOverride) } }

  init() {
    let defaults = UserDefaults.standard
    func double(_ key: String, _ fallback: Double) -> Double {
      defaults.object(forKey: key) == nil ? fallback : defaults.double(forKey: key)
    }
    func bool(_ key: String, _ fallback: Bool) -> Bool {
      defaults.object(forKey: key) == nil ? fallback : defaults.bool(forKey: key)
    }
    breathDepth = double(Key.breathDepth, Default.breathDepth)
    breathDuration = double(Key.breathDuration, Default.breathDuration)
    elementsHold = double(Key.elementsHold, Default.elementsHold)
    elementsGather = double(Key.elementsGather, Default.elementsGather)
    loopLength = double(Key.loopLength, Default.loopLength)
    tallyDuration = double(Key.tallyDuration, Default.tallyDuration)
    answerMotion = bool(Key.answerMotion, Default.answerMotion)
    motionSpeed = double(Key.motionSpeed, Default.motionSpeed)
    haptics = bool(Key.haptics, Default.haptics)
    blendThreshold = double(Key.blendThreshold, Default.blendThreshold)
    phaseOverride = defaults.object(forKey: Key.phaseOverride) == nil ? Default.phaseOverride : defaults.integer(forKey: Key.phaseOverride)
    seasonOverride = defaults.object(forKey: Key.seasonOverride) == nil ? Default.seasonOverride : defaults.integer(forKey: Key.seasonOverride)
  }

  func resetToDefaults() {
    breathDepth = Default.breathDepth
    breathDuration = Default.breathDuration
    elementsHold = Default.elementsHold
    elementsGather = Default.elementsGather
    loopLength = Default.loopLength
    tallyDuration = Default.tallyDuration
    answerMotion = Default.answerMotion
    motionSpeed = Default.motionSpeed
    haptics = Default.haptics
    blendThreshold = Default.blendThreshold
    phaseOverride = Default.phaseOverride
    seasonOverride = Default.seasonOverride
  }

  private func save(_ value: Any, _ key: String) {
    UserDefaults.standard.set(value, forKey: key)
  }
}
