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
  var imbalance: [String]
  var balanceWith: String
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
    summary: "Vata is the energy of movement. Like the wind, it is light, quick and ever-changing, carrying breath, circulation and the flow of thought. When you are mostly Vata, you are light, creative and full of ideas.",
    qualities: [
      Quality(name: "Light", meaning: "Quick to start, quick to tire, easy to lift."),
      Quality(name: "Dry", meaning: "Craves moisture in skin, joints and digestion."),
      Quality(name: "Cool", meaning: "Runs chilly; warmth brings comfort."),
      Quality(name: "Mobile", meaning: "Always in motion, in body and in thought."),
      Quality(name: "Subtle", meaning: "Sensitive to what is felt but unseen."),
      Quality(name: "Rough", meaning: "Prone to dryness, cracking and unevenness."),
    ],
    body: [
      "A slender, light frame with delicate bones",
      "Dry skin and hair that crave moisture",
      "Variable appetite and digestion",
      "Cool hands and feet; sensitive to cold and wind",
      "Light sleep that is easily interrupted",
    ],
    mind: [
      "Quick to learn and quick to forget",
      "Imaginative, curious and enthusiastic",
      "Energy that arrives in bursts and waves",
      "Thoughtful, intuitive and spiritually open",
    ],
    strengths: ["Creativity", "Adaptability", "Intuition", "Enthusiasm"],
    imbalance: [
      "Anxiety, worry and racing thoughts",
      "Restless or interrupted sleep",
      "Dryness, bloating or constipation",
      "Feeling scattered or ungrounded",
    ],
    balanceWith: "Bring more warmth, routine and grounding into your life.",
    season: "Vata is strongest in autumn and early winter, when the air turns cool, dry and windy.",
    rituals: [
      Ritual(name: "Daily Routine", sanskrit: "Dinacharya", detail: "Wake, eat and rest at the same times each day. Rhythm is the most grounding medicine for Vata.", symbol: "sunrise"),
      Ritual(name: "Warm Oil Massage", sanskrit: "Abhyanga", detail: "Massage warm sesame oil into the skin before bathing to nourish dryness and calm the nervous system.", symbol: "drop"),
      Ritual(name: "Sip Warm Water", sanskrit: nil, detail: "Warm water and herbal teas soothe digestion and keep the body hydrated from within.", symbol: "cup.and.saucer"),
      Ritual(name: "Warm, Nourishing Food", sanskrit: nil, detail: "Favor cooked, moist and lightly spiced meals like soups, stews and root vegetables.", symbol: "leaf"),
      Ritual(name: "Restful Sleep", sanskrit: "Nidra", detail: "Dim the lights, reduce screen time and wind down early to invite deep rest.", symbol: "moon.stars"),
    ]
  )

  private static let pitta = DoshaProfile(
    summary: "Pitta is the energy of transformation. Like fire, it is warm, sharp and bright, governing digestion, metabolism and understanding. When you are mostly Pitta, you are passionate, focused and a natural leader.",
    qualities: [
      Quality(name: "Hot", meaning: "Warm in body, strong in appetite and temper."),
      Quality(name: "Sharp", meaning: "A keen mind and penetrating focus."),
      Quality(name: "Light", meaning: "Bright and quick, never weighed down for long."),
      Quality(name: "Oily", meaning: "Soft, supple skin that can tend to shine."),
      Quality(name: "Intense", meaning: "Feels and acts with full force."),
      Quality(name: "Spreading", meaning: "Heat and ideas that radiate outward."),
    ],
    body: [
      "A medium, well-proportioned build",
      "Warm, soft skin that may flush or freckle",
      "A strong, sharp appetite; you feel it when you skip meals",
      "Runs warm and prefers cool weather",
      "Moderate, sound sleep",
    ],
    mind: [
      "Sharp intellect and clear memory",
      "Goal-oriented, organized and determined",
      "Speaks precisely and persuasively",
      "Perceptive with a strong sense of purpose",
    ],
    strengths: ["Focus", "Courage", "Leadership", "Clarity"],
    imbalance: [
      "Irritability, impatience or frustration",
      "Perfectionism and self-criticism",
      "Heartburn, inflammation or skin rashes",
      "Overheating and burnout",
    ],
    balanceWith: "Bring more cooling, relaxation and patience into your life.",
    season: "Pitta is strongest in summer, when the days are long, bright and hot.",
    rituals: [
      Ritual(name: "Cooling, Seasonal Food", sanskrit: nil, detail: "Choose sweet, juicy foods like cucumber, leafy greens and fresh fruit, and walk gently after eating.", symbol: "leaf"),
      Ritual(name: "Yoga & Breathwork", sanskrit: "Pranayama", detail: "Practice slow, non-competitive movement and cooling breath to soften intensity.", symbol: "figure.mind.and.body"),
      Ritual(name: "Time in Nature", sanskrit: nil, detail: "Walk near water or under trees, especially in the cool of morning or evening.", symbol: "tree"),
      Ritual(name: "Coconut Oil Massage", sanskrit: "Abhyanga", detail: "Use cooling coconut oil for self-massage to calm heat in the skin and mind.", symbol: "drop"),
      Ritual(name: "Sacred Scents", sanskrit: nil, detail: "Rose, jasmine, lavender and sandalwood invite loving, cooling awareness.", symbol: "camera.macro"),
    ]
  )

  private static let kapha = DoshaProfile(
    summary: "Kapha is the energy of structure. Like the earth, it is steady, soft and enduring, holding the body together and giving it strength. When you are mostly Kapha, you are calm, kind and strong from within.",
    qualities: [
      Quality(name: "Heavy", meaning: "Grounded, solid and deeply rooted."),
      Quality(name: "Slow", meaning: "Unhurried and deliberate in all things."),
      Quality(name: "Cool", meaning: "Calm and moist, like the earth after rain."),
      Quality(name: "Smooth", meaning: "Soft skin and an easygoing nature."),
      Quality(name: "Stable", meaning: "Steady and consistent, hard to unsettle."),
      Quality(name: "Soft", meaning: "Gentle, tender and nurturing."),
    ],
    body: [
      "A strong, sturdy, well-built frame",
      "Smooth, thick skin and lustrous hair",
      "Slow, steady appetite and digestion",
      "Great stamina and natural endurance",
      "Deep, heavy sleep and long hours of rest",
    ],
    mind: [
      "Slow to learn, but never forgets",
      "Calm, patient and easygoing",
      "Loyal, loving and forgiving",
      "Grounded and emotionally steady",
    ],
    strengths: ["Compassion", "Stability", "Loyalty", "Endurance"],
    imbalance: [
      "Lethargy, heaviness or oversleeping",
      "Stubbornness and resistance to change",
      "Congestion and sluggish digestion",
      "Holding on to things, people or feelings",
    ],
    balanceWith: "Bring more movement, lightness and new energy into your life.",
    season: "Kapha is strongest in late winter and spring, when the earth is cool, damp and heavy.",
    rituals: [
      Ritual(name: "Yoga & Movement", sanskrit: nil, detail: "Invigorating, energizing exercise each morning lifts heaviness and kindles energy.", symbol: "figure.walk"),
      Ritual(name: "Rise with the Sun", sanskrit: "Dinacharya", detail: "Wake early, before 6 a.m. if you can, to meet the day with lightness.", symbol: "sunrise"),
      Ritual(name: "Tongue Scraping", sanskrit: nil, detail: "Gently scrape the tongue each morning to clear residue and awaken the senses.", symbol: "mouth"),
      Ritual(name: "Warm Water with Ginger", sanskrit: nil, detail: "Sipping warm, spiced water supports digestion and gentle detoxification.", symbol: "cup.and.saucer"),
      Ritual(name: "Light, Spiced Food", sanskrit: nil, detail: "Favor warm, light meals with pungent spices, and plenty of vegetables and legumes.", symbol: "flame"),
    ]
  )
}
