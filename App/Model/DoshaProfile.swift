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
      Quality(name: "Light", meaning: "Like a breeze, lightness rises and moves easily. In you: a slight frame, quick energy and a mind that lifts into ideas."),
      Quality(name: "Dry", meaning: "Like autumn air, dryness absorbs moisture. In you: skin, hair and joints that tend toward dryness."),
      Quality(name: "Cool", meaning: "Like a windy morning, coolness lowers heat. In you: cool hands and feet and a sensitivity to cold."),
      Quality(name: "Mobile", meaning: "Like moving air, mobility never stays still. In you: restless energy, quick speech and thoughts that leap."),
      Quality(name: "Subtle", meaning: "Like space itself, subtlety reaches into the finest places. In you: sensitivity to atmosphere, mood and the unspoken."),
      Quality(name: "Rough", meaning: "Like bark or parched earth, roughness is uneven to the touch. In you: dry, textured skin and rhythms that vary."),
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
      Quality(name: "Hot", meaning: "Like the midday sun, heat transforms whatever it meets. In you: a warm body, a strong appetite and a quick temper."),
      Quality(name: "Sharp", meaning: "Like a blade, sharpness cuts through. In you: a keen intellect, precise words and penetrating focus."),
      Quality(name: "Light", meaning: "Like a flame, lightness flickers upward. In you: a medium build, bright energy and a mind that is rarely weighed down."),
      Quality(name: "Oily", meaning: "Like warm oil, this quality is slick and penetrating. In you: soft, supple skin that can shine or flush."),
      Quality(name: "Intense", meaning: "Like a fire at full blaze, intensity holds nothing back. In you: strong feelings, strong opinions and full commitment."),
      Quality(name: "Spreading", meaning: "Like heat radiating from a fire, this quality moves outward. In you: warmth, influence and ideas that reach others."),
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
      Quality(name: "Heavy", meaning: "Like stone or rich soil, heaviness settles and grounds. In you: a solid build, deep sleep and a sense of weight and presence."),
      Quality(name: "Slow", meaning: "Like a river in summer, slowness moves at its own pace. In you: unhurried movement, steady digestion and careful decisions."),
      Quality(name: "Cool", meaning: "Like the earth after rain, coolness is calm and moist. In you: a cool body and an even, unflustered temperament."),
      Quality(name: "Smooth", meaning: "Like a river stone, smoothness has no rough edges. In you: soft skin and an easygoing, harmonious nature."),
      Quality(name: "Stable", meaning: "Like a mountain, stability stays where it is. In you: steady energy, lasting memory and calm under pressure."),
      Quality(name: "Soft", meaning: "Like moss or fresh clay, softness yields gently. In you: a tender heart and a nurturing, affectionate way."),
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
