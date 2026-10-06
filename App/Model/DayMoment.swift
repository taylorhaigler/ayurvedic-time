import SwiftUI

/// The part of the day as Ayurveda's clock describes it, with the dosha whose qualities lead at that hour.
enum DayPhase: Int, CaseIterable, Identifiable {
  case dawn, sunrise, morning, midday, afternoon, sunset, evening, night

  var id: Int { rawValue }

  static func at(_ date: Date = .now) -> DayPhase {
    switch Calendar.current.component(.hour, from: date) {
    case 3..<6: .dawn
    case 6..<8: .sunrise
    case 8..<12: .morning
    case 12..<14: .midday
    case 14..<17: .afternoon
    case 17..<19: .sunset
    case 19..<22: .evening
    default: .night
    }
  }

  /// The part of the day as people see it: morning, afternoon or evening.
  var name: String {
    switch self {
    case .dawn, .sunrise, .morning: "Morning"
    case .midday, .afternoon: "Afternoon"
    case .sunset, .evening, .night: "Evening"
    }
  }

  /// The finer stretch of light behind the sky's colours, for previewing in Settings.
  var lightName: String {
    switch self {
    case .dawn: "Dawn"
    case .sunrise: "Sunrise"
    case .morning: "Morning"
    case .midday: "Midday"
    case .afternoon: "Afternoon"
    case .sunset: "Sunset"
    case .evening: "Evening"
    case .night: "Night"
    }
  }

  /// A short line on how this part of the day feels.
  var line: String {
    switch self {
    case .dawn: "The world is still, and the air is light."
    case .sunrise: "The day is beginning to gather energy."
    case .morning: "The day is steady and full of possibility."
    case .midday: "The sun is high and the fire is bright."
    case .afternoon: "The light moves, and so does the mind."
    case .sunset: "The day is softening into evening."
    case .evening: "The pace slows and the light grows warm."
    case .night: "The world rests and the body restores."
    }
  }

  /// The dosha whose qualities lead at this hour.
  var dosha: Dosha {
    switch self {
    case .dawn, .afternoon: .vata
    case .midday, .night: .pitta
    case .sunrise, .morning, .sunset, .evening: .kapha
    }
  }

  /// A gentle suggestion for this time of day, an invitation rather than a rule.
  var invitation: String {
    switch self {
    case .dawn: "A quiet time for stillness: a few slow breaths, a warm drink, a moment before the day begins."
    case .sunrise: "A nice time for gentle movement, nourishing food, and setting intentions for the day."
    case .morning: "A good time to get moving and begin something that needs steady energy."
    case .midday: "Digestion is strongest now, a good moment for your main meal and focused work."
    case .afternoon: "Energy can scatter now. A short walk, fresh air or a creative task may suit you."
    case .sunset: "A nice time to slow down, step outside and let the day settle."
    case .evening: "A good time for a light meal, warm light and winding down toward rest."
    case .night: "The body is quietly restoring. Rest comes easiest before the late hours."
    }
  }

  /// How this hour meets the person's own dosha.
  func note(for dosha: Dosha) -> String {
    if dosha == self.dosha {
      return "This is \(dosha.name) time, so your own qualities are strongest now."
    }
    switch (self.dosha, dosha) {
    case (.vata, _): return "Vata's lightness fills the air now; something warm and grounding may feel good."
    case (.pitta, _): return "Pitta's heat leads now; notice if you feel sharper, warmer or more driven."
    case (.kapha, _): return "Kapha's steadiness leads now; a little movement can help you feel bright."
    }
  }

  /// The sky behind the page, top to bottom.
  var sky: [Color] {
    switch self {
    case .dawn: [Color(red: 0.90, green: 0.87, blue: 0.93), Palette.cream]
    case .sunrise: [Color(red: 0.98, green: 0.89, blue: 0.83), Palette.cream]
    case .morning: [Color(red: 0.97, green: 0.92, blue: 0.83), Palette.cream]
    case .midday: [Color(red: 0.98, green: 0.89, blue: 0.75), Palette.cream]
    case .afternoon: [Color(red: 0.96, green: 0.89, blue: 0.81), Palette.cream]
    case .sunset: [Color(red: 0.97, green: 0.83, blue: 0.77), Palette.cream]
    case .evening: [Color(red: 0.89, green: 0.85, blue: 0.90), Palette.cream]
    case .night: [Color(red: 0.84, green: 0.85, blue: 0.91), Color(red: 0.95, green: 0.94, blue: 0.95)]
    }
  }

  /// The sun or moon, top to bottom.
  var orb: [Color] {
    switch self {
    case .dawn: [Color(red: 0.88, green: 0.80, blue: 0.88), Color(red: 0.97, green: 0.88, blue: 0.84)]
    case .sunrise: [Color(red: 0.94, green: 0.78, blue: 0.55), Color(red: 0.97, green: 0.83, blue: 0.76)]
    case .morning: [Color(red: 0.95, green: 0.81, blue: 0.53), Color(red: 0.97, green: 0.89, blue: 0.72)]
    case .midday: [Color(red: 0.97, green: 0.72, blue: 0.36), Color(red: 0.98, green: 0.83, blue: 0.60)]
    case .afternoon: [Color(red: 0.95, green: 0.76, blue: 0.49), Color(red: 0.96, green: 0.85, blue: 0.73)]
    case .sunset: [Color(red: 0.93, green: 0.62, blue: 0.49), Color(red: 0.96, green: 0.76, blue: 0.64)]
    case .evening: [Color(red: 0.85, green: 0.77, blue: 0.84), Color(red: 0.94, green: 0.89, blue: 0.91)]
    case .night: [Color(red: 0.93, green: 0.92, blue: 0.96), Color(red: 0.86, green: 0.86, blue: 0.93)]
    }
  }

  var isMoon: Bool { self == .evening || self == .night }

  /// A typical hour within this part of the day, used when previewing it.
  var representativeHour: Double {
    switch self {
    case .dawn: 5
    case .sunrise: 7
    case .morning: 9.5
    case .midday: 12.5
    case .afternoon: 15.5
    case .sunset: 18
    case .evening: 20.5
    case .night: 23.5
    }
  }

  /// How high the sun or moon sits in the header, from 0 (low) to 1 (high).
  var height: Double {
    switch self {
    case .dawn: 0.1
    case .sunrise: 0.35
    case .morning: 0.7
    case .midday: 1
    case .afternoon: 0.7
    case .sunset: 0.3
    case .evening: 0.5
    case .night: 0.85
    }
  }

  /// The colour for the phase name.
  var ink: Color {
    switch self {
    case .dawn, .evening, .night: Color(red: 0.45, green: 0.38, blue: 0.52)
    default: Color(red: 0.74, green: 0.52, blue: 0.40)
    }
  }
}

/// The season, and the dosha that gathers in it.
enum Season: Int, CaseIterable, Identifiable {
  case winter, spring, summer, autumn

  var id: Int { rawValue }

  /// Northern-hemisphere seasons by month.
  static func at(_ date: Date = .now) -> Season {
    switch Calendar.current.component(.month, from: date) {
    case 3...5: .spring
    case 6...8: .summer
    case 9...11: .autumn
    default: .winter
    }
  }

  var name: String {
    switch self {
    case .winter: "Winter"
    case .spring: "Spring"
    case .summer: "Summer"
    case .autumn: "Autumn"
    }
  }

  var dosha: Dosha {
    switch self {
    case .autumn: .vata
    case .summer: .pitta
    case .winter, .spring: .kapha
    }
  }

  var caption: String { "\(name) · \(dosha.name) season" }

  /// A colour the season lends the sky: cool in winter, fresh in spring, golden in summer, russet in autumn.
  var tint: Color {
    switch self {
    case .winter: Color(red: 0.76, green: 0.82, blue: 0.92)
    case .spring: Color(red: 0.80, green: 0.90, blue: 0.80)
    case .summer: Color(red: 0.98, green: 0.84, blue: 0.56)
    case .autumn: Color(red: 0.90, green: 0.70, blue: 0.56)
    }
  }
}
