import Foundation

/// Educational content describing a dosha's qualities and how to balance it.
struct DoshaProfile {
  /// One of the gunas (qualities) that characterize a dosha, with a short explanation.
  struct Quality: Hashable {
    var name: String
    var meaning: String
  }

  var summary: String
  var qualities: [Quality]
  var body: [String]
  var mind: [String]
  var strengths: [String]
  /// Qualities you might notice when the dosha feels heightened, as Āyurveda traditionally
  /// describes them: observations to recognise or not, never symptoms.
  var heightened: [String]
  /// What feels balancing for this dosha, in one word: "grounding", "cooling" or "activating".
  var balancing: String
  /// How Āyurveda traditionally approaches balance for this dosha, as a framework to explore.
  var balanceIntro: String
  var season: String
  var rituals: [Ritual]
}

extension DoshaProfile {
  static func profile(for dosha: Dosha) -> DoshaProfile {
    switch dosha {
    case .vata: vata
    case .pitta: pitta
    case .kapha: kapha
    }
  }

  private static let vata = DoshaProfile(
    summary: "Vata is the energy of movement. Like the wind, it is light, quick and ever-changing, carrying breath, circulation and the flow of thought. Those with a lot of Vata are often described as light, creative and full of ideas.",
    qualities: [
      Quality(name: "Light", meaning: "Often described as quick in movement and thought, with a light, slender build."),
      Quality(name: "Dry", meaning: "You might notice skin, hair or joints that tend towards dryness."),
      Quality(name: "Cool", meaning: "Often associated with feeling cold, especially in the hands and feet."),
      Quality(name: "Mobile", meaning: "Traditionally linked with constant movement, in body and mind."),
      Quality(name: "Subtle", meaning: "Often described as sensitive to moods and feelings others might miss."),
      Quality(name: "Rough", meaning: "Associated with rough textures, and routines that vary from day to day."),
    ],
    body: [
      "Often a slender, light frame",
      "Skin and hair that may tend towards dryness",
      "Appetite and digestion that can vary",
      "A sensitivity to cold and wind",
      "Lighter sleep that may be easily interrupted",
    ],
    mind: [
      "Often quick to learn, and quick to forget",
      "Described as imaginative, curious and enthusiastic",
      "Energy that may arrive in bursts and waves",
      "Often thoughtful, intuitive and open",
    ],
    strengths: ["Creativity", "Adaptability", "Intuition", "Enthusiasm"],
    heightened: [
      "Feeling scattered",
      "Increased movement or restlessness",
      "Difficulty settling",
      "Dryness or lightness",
    ],
    balancing: "grounding",
    balanceIntro: "Within Āyurveda, qualities that are opposite to Vata's light, mobile nature are traditionally used to explore balance.",
    season: "Vata is traditionally strongest in autumn and early winter, when the air turns cool, dry and windy.",
    rituals: [
      Ritual(name: "Daily Routine", sanskrit: "Dinacharya", detail: "A steady daily rhythm, waking, eating and resting at similar times, is traditionally considered grounding for Vata.", symbol: "sunrise", moment: .day),
      Ritual(name: "Warm Oil Massage", sanskrit: "Abhyanga", detail: "Self-massage with warm sesame oil before bathing is a traditional practice, often described as warming and settling.", symbol: "drop", moment: .morning),
      Ritual(name: "Sip Warm Water", sanskrit: nil, detail: "Warm water and herbal teas are traditionally favoured when Vata feels heightened.", symbol: "cup.and.saucer", moment: .day),
      Ritual(name: "Warm, Nourishing Food", sanskrit: nil, detail: "Cooked, moist and lightly spiced meals, like soups, stews and root vegetables, are often described as grounding.", symbol: "leaf", moment: .day),
      Ritual(name: "Restful Sleep", sanskrit: "Nidra", detail: "Dimming the lights and winding down early is a traditional way to invite deeper rest.", symbol: "moon.stars", moment: .evening),
    ]
  )

  private static let pitta = DoshaProfile(
    summary: "Pitta is the energy of transformation. Like fire, it is warm, sharp and bright, governing digestion, metabolism and understanding. Those with a lot of Pitta are often described as passionate, focused and natural leaders.",
    qualities: [
      Quality(name: "Hot", meaning: "Often associated with running warm, with a strong appetite."),
      Quality(name: "Sharp", meaning: "Traditionally linked with a sharp, focused mind and clear speech."),
      Quality(name: "Light", meaning: "Often described as bright energy that rarely feels weighed down."),
      Quality(name: "Oily", meaning: "You might notice soft skin that can shine or flush easily."),
      Quality(name: "Intense", meaning: "Associated with feeling things strongly and giving everything."),
      Quality(name: "Spreading", meaning: "Often described as warmth and ideas that reach out to others."),
    ],
    body: [
      "Often a medium, well-proportioned build",
      "Warm, soft skin that may flush or freckle",
      "A strong, sharp appetite that may be felt when meals are skipped",
      "Tending to run warm, and to prefer cooler weather",
      "Often moderate, sound sleep",
    ],
    mind: [
      "Often a sharp intellect and clear memory",
      "Described as goal-oriented, organized and determined",
      "Speech that tends to be precise and persuasive",
      "Often perceptive, with a strong sense of purpose",
    ],
    strengths: ["Focus", "Courage", "Leadership", "Clarity"],
    heightened: [
      "Intensity",
      "Impatience",
      "Feeling overheated",
      "Difficulty slowing down",
    ],
    balancing: "cooling",
    balanceIntro: "Within Āyurveda, qualities that are opposite to Pitta's hot, sharp nature are traditionally used to explore balance.",
    season: "Pitta is traditionally strongest in summer, when the days are long, bright and hot.",
    rituals: [
      Ritual(name: "Cooling, Seasonal Food", sanskrit: nil, detail: "Sweet, juicy foods like cucumber, leafy greens and fresh fruit are traditionally considered cooling.", symbol: "leaf", moment: .day),
      Ritual(name: "Yoga & Breathwork", sanskrit: "Pranayama", detail: "Slow, non-competitive movement and cooling breath are often described as softening intensity.", symbol: "figure.mind.and.body", moment: .morning),
      Ritual(name: "Time in Nature", sanskrit: nil, detail: "Time near water or under trees, in the cool of morning or evening, is traditionally considered calming for Pitta.", symbol: "tree", moment: .evening),
      Ritual(name: "Coconut Oil Massage", sanskrit: "Abhyanga", detail: "Self-massage with coconut oil is a traditional practice, often described as cooling.", symbol: "drop", moment: .evening),
      Ritual(name: "Sacred Scents", sanskrit: nil, detail: "Rose, jasmine, lavender and sandalwood are scents traditionally associated with coolness and calm.", symbol: "camera.macro", moment: .evening),
    ]
  )

  private static let kapha = DoshaProfile(
    summary: "Kapha is the energy of structure. Like the earth, it is steady, soft and enduring, holding the body together and giving it strength. Those with a lot of Kapha are often described as calm, kind and strong from within.",
    qualities: [
      Quality(name: "Heavy", meaning: "Often described as solid and grounded, with deep sleep."),
      Quality(name: "Slow", meaning: "Associated with taking time and moving at a steady pace."),
      Quality(name: "Cool", meaning: "Traditionally linked with staying calm and even-tempered."),
      Quality(name: "Smooth", meaning: "Often described as soft skin and an easygoing nature."),
      Quality(name: "Stable", meaning: "Associated with steadiness and dependability, hard to unsettle."),
      Quality(name: "Soft", meaning: "Often described as gentle, caring and affectionate."),
    ],
    body: [
      "Often a strong, sturdy frame",
      "Smooth skin and lustrous hair",
      "A slow, steady appetite and digestion",
      "Often great stamina and endurance",
      "Deep, long sleep",
    ],
    mind: [
      "Often slow to learn, but slow to forget",
      "Described as calm, patient and easygoing",
      "Often loyal, loving and forgiving",
      "Often grounded and emotionally steady",
    ],
    strengths: ["Compassion", "Stability", "Loyalty", "Endurance"],
    heightened: [
      "Heaviness",
      "Sluggishness",
      "Difficulty getting moving",
      "Feeling overly settled",
    ],
    balancing: "activating",
    balanceIntro: "Within Āyurveda, qualities that are opposite to Kapha's heavy, slow nature are traditionally used to explore balance.",
    season: "Kapha is traditionally strongest in late winter and spring, when the earth is cool, damp and heavy.",
    rituals: [
      Ritual(name: "Yoga & Movement", sanskrit: nil, detail: "Energising movement, especially in the morning, is traditionally considered lightening for Kapha.", symbol: "figure.walk", moment: .morning),
      Ritual(name: "Rise with the Sun", sanskrit: "Dinacharya", detail: "Waking early, around sunrise, is a traditional way to meet the day with lightness.", symbol: "sunrise", moment: .morning),
      Ritual(name: "Tongue Scraping", sanskrit: nil, detail: "Gently scraping the tongue each morning is a traditional Āyurvedic practice, often described as awakening.", symbol: "mouth", moment: .morning),
      Ritual(name: "Warm Water with Ginger", sanskrit: nil, detail: "Warm, spiced water is traditionally favoured for its warming, enlivening quality.", symbol: "cup.and.saucer", moment: .day),
      Ritual(name: "Light, Spiced Food", sanskrit: nil, detail: "Warm, light meals with pungent spices and plenty of vegetables are often described as activating.", symbol: "flame", moment: .day),
    ]
  )
}

extension DoshaProfile {
  /// The dosha's gifts, each with a line on how it shows up in a person.
  var gifts: [Quality] {
    strengths.map { Quality(name: $0, meaning: Self.giftMeaning($0)) }
  }

  /// How each of a dosha's gifts shows up in a person.
  static func giftMeaning(_ name: String) -> String {
    switch name {
    case "Creativity": "Ideas arrive easily and connect in new ways."
    case "Adaptability": "Often described as adjusting quickly when plans or places change."
    case "Intuition": "Associated with sensing what is felt but left unspoken."
    case "Enthusiasm": "Excitement that can lift others and set things moving."
    case "Focus": "Often described as giving full attention and seeing a task through."
    case "Courage": "Associated with meeting challenges directly and speaking openly."
    case "Leadership": "Others may look to this clarity and drive."
    case "Clarity": "Often described as seeing to the heart of a problem quickly."
    case "Compassion": "Associated with caring deeply and offering comfort freely."
    case "Stability": "Often described as staying steady when everything shifts."
    case "Loyalty": "Associated with devotion that lasts for the long run."
    case "Endurance": "Often described as deep reserves of strength and stamina."
    default: ""
    }
  }
}

/// The five chapters every dosha is told through, in the same order on the lotus and on its full
/// page: what it is, how it feels, how it shows up, when it's strongest, and how balance is explored.
enum DoshaChapter: CaseIterable, Hashable {
  case essence, qualities, bodyMind, rhythms, balance

  var title: String {
    switch self {
    case .essence: "Essence"
    case .qualities: "Qualities"
    case .bodyMind: "Body & mind"
    case .rhythms: "Rhythms"
    case .balance: "Balance"
    }
  }
}

extension Dosha {
  /// What the dosha is traditionally said to govern.
  var role: String {
    switch self {
    case .vata: "Within Āyurveda, Vata is said to govern all movement: breath, circulation and the flow of thought."
    case .pitta: "Within Āyurveda, Pitta is said to govern transformation: digestion, warmth and the sharpness of understanding."
    case .kapha: "Within Āyurveda, Kapha is said to govern structure: the body's strength and steadiness of mind."
    }
  }

  /// When the dosha is traditionally strongest in the day.
  var timeOfDay: String {
    switch self {
    case .vata: "Vata time is 2 to 6, in the late afternoon and before dawn, when the air feels light and the mind quick."
    case .pitta: "Pitta time is 10 to 2, at midday and around midnight, when warmth and focus peak."
    case .kapha: "Kapha time is 6 to 10, in the morning and evening, when things feel slow, calm and steady."
    }
  }

  /// The stage of life the dosha is traditionally said to shape most.
  var lifeStage: String {
    switch self {
    case .vata: "Across a lifetime, Vata is said to grow strongest in later life, a season of reflection and wisdom."
    case .pitta: "Across a lifetime, Pitta is said to be strongest in adulthood, the years of ambition and doing."
    case .kapha: "Across a lifetime, Kapha is said to be strongest in childhood, the years of growth and building."
    }
  }
}
