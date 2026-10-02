import Foundation

/// A single question in the dosha evaluation, with one answer per dosha.
struct QuizQuestion: Identifiable, Hashable {
  var id: Int
  var category: String
  var prompt: String
  var options: [QuizOption]
}

/// An answer that reflects one dosha's tendency.
struct QuizOption: Identifiable, Hashable {
  var dosha: Dosha
  /// A one-word quality, shown as a small uppercase label.
  var quality: String
  var title: String
  var detail: String
  /// The vignette's central drawing.
  var focal: VignetteFocal
  /// Line-art motifs composed around the focal drawing in the answer's vignette.
  var scene: [SceneElement]

  var id: Dosha { dosha }
}

extension QuizQuestion {
  /// Questions adapted from the Kripalu "What's Your Dosha?" quiz and the Ayurveda body-type guide.
  static let evaluation: [QuizQuestion] = [
    QuizQuestion(id: 1, category: "Body Frame", prompt: "How would you describe your natural body frame?", options: [
      QuizOption(dosha: .vata, quality: "Light", title: "Thin, slim, small frame", detail: "Slender bones and a light build. You may find it hard to gain weight.", focal: .figure(.slender), scene: [.stars, .wind, .horizon]),
      QuizOption(dosha: .pitta, quality: "Medium", title: "Medium, athletic build", detail: "Well-proportioned with good muscle tone. Weight stays fairly stable.", focal: .figure(.balanced), scene: [.rays, .horizon]),
      QuizOption(dosha: .kapha, quality: "Sturdy", title: "Strong, solid, well-built", detail: "A broad, grounded frame. You gain weight easily and lose it slowly.", focal: .figure(.sturdy), scene: [.mountains, .horizon]),
    ]),
    QuizQuestion(id: 2, category: "Skin", prompt: "How does your skin usually feel?", options: [
      QuizOption(dosha: .vata, quality: "Dry", title: "Dry, rough, cool", detail: "Thin skin that dries out easily, especially in wind and cold.", focal: .symbol("hand.raised"), scene: [.cracks, .wind]),
      QuizOption(dosha: .pitta, quality: "Warm", title: "Warm, soft, sensitive", detail: "Prone to flushing, freckles or breakouts, and sensitive to the sun.", focal: .symbol("hand.raised"), scene: [.rays]),
      QuizOption(dosha: .kapha, quality: "Smooth", title: "Smooth, thick, cool", detail: "Soft, well-moisturized skin that tends toward oiliness.", focal: .symbol("hand.raised"), scene: [.dew, .ripples]),
    ]),
    QuizQuestion(id: 3, category: "Hair", prompt: "Which best describes your natural hair?", options: [
      QuizOption(dosha: .vata, quality: "Dry", title: "Dry, frizzy or curly", detail: "Hair that tangles easily and can feel brittle at the ends.", focal: .none, scene: [.halo, .curlyStrands, .stars]),
      QuizOption(dosha: .pitta, quality: "Fine", title: "Straight and fine", detail: "Soft, fine hair that may thin or gray early.", focal: .none, scene: [.halo, .straightStrands]),
      QuizOption(dosha: .kapha, quality: "Lustrous", title: "Thick and lustrous", detail: "Abundant, wavy hair with a natural shine.", focal: .none, scene: [.halo, .wavyStrands, .sprig]),
    ]),
    QuizQuestion(id: 4, category: "Eyes", prompt: "How would you describe your eyes?", options: [
      QuizOption(dosha: .vata, quality: "Lively", title: "Small, dry, active", detail: "Eyes that move quickly and can feel dry or tired.", focal: .eye(.lively), scene: [.glances, .stars]),
      QuizOption(dosha: .pitta, quality: "Intense", title: "Medium, bright, piercing", detail: "A focused, intense gaze. Sensitive to bright light.", focal: .eye(.intense), scene: [.rays]),
      QuizOption(dosha: .kapha, quality: "Soft", title: "Large, calm, gentle", detail: "Big, soft eyes with thick lashes and a steady gaze.", focal: .eye(.soft), scene: [.crescent, .hills]),
    ]),
    QuizQuestion(id: 5, category: "Energy", prompt: "How does your energy usually move through the day?", options: [
      QuizOption(dosha: .vata, quality: "Variable", title: "Comes in waves", detail: "Periods of high energy and periods of low energy throughout the day.", focal: .symbol("wind"), scene: [.energyWaves, .stars]),
      QuizOption(dosha: .pitta, quality: "Steady", title: "Strong and consistent", detail: "Focused, driven energy that carries you through a full day.", focal: .symbol("flame"), scene: [.energySteady, .rays]),
      QuizOption(dosha: .kapha, quality: "Slow", title: "Gradual and sustained", detail: "Slow to get going, but with great stamina once you do.", focal: .symbol("tortoise"), scene: [.energyRise]),
    ]),
    QuizQuestion(id: 6, category: "Appetite", prompt: "How would you describe your appetite?", options: [
      QuizOption(dosha: .vata, quality: "Irregular", title: "Irregular, variable", detail: "Some days ravenous, other days you forget to eat.", focal: .none, scene: [.bowl, .dots, .crescent]),
      QuizOption(dosha: .pitta, quality: "Strong", title: "Strong and sharp", detail: "You feel hungry often and can get irritable if you skip a meal.", focal: .none, scene: [.bowl, .steam, .horizon]),
      QuizOption(dosha: .kapha, quality: "Gentle", title: "Slow and steady", detail: "A modest appetite. You can skip a meal without much trouble.", focal: .none, scene: [.bowl, .sprig]),
    ]),
    QuizQuestion(id: 7, category: "Climate", prompt: "Which weather leaves you feeling your best?", options: [
      QuizOption(dosha: .vata, quality: "Warm", title: "Warm and humid", detail: "Cold, dry and windy days leave you chilled and unsettled.", focal: .symbol("sun.horizon"), scene: [.waves, .horizon, .stars]),
      QuizOption(dosha: .pitta, quality: "Cool", title: "Cool and breezy", detail: "Heat and strong sun quickly make you uncomfortable.", focal: .symbol("snowflake"), scene: [.stars, .mountains]),
      QuizOption(dosha: .kapha, quality: "Dry", title: "Warm and dry", detail: "Cold, damp days make you feel heavy and sluggish.", focal: .symbol("sun.max"), scene: [.rays, .dunes]),
    ]),
    QuizQuestion(id: 8, category: "Speech", prompt: "How do you tend to speak?", options: [
      QuizOption(dosha: .vata, quality: "Quick", title: "Fast and plentiful", detail: "Words flow quickly, sometimes jumping from topic to topic.", focal: .symbol("bubble.left.and.bubble.right"), scene: [.soundRapid, .dots]),
      QuizOption(dosha: .pitta, quality: "Precise", title: "Sharp and concise", detail: "Clear, direct and persuasive. You say exactly what you mean.", focal: .symbol("quote.bubble"), scene: [.soundSharp]),
      QuizOption(dosha: .kapha, quality: "Calm", title: "Slow and melodic", detail: "A soothing, thoughtful voice. You choose your words with care.", focal: .symbol("ellipsis.bubble"), scene: [.soundSoft]),
    ]),
    QuizQuestion(id: 9, category: "Stress", prompt: "How do you usually handle stress?", options: [
      QuizOption(dosha: .vata, quality: "Anxious", title: "Worry and overthinking", detail: "Your mind races and you may feel fearful or unsettled.", focal: .symbol("cloud"), scene: [.rain, .wind]),
      QuizOption(dosha: .pitta, quality: "Heated", title: "Irritable, impatient", detail: "You become frustrated, critical or quick to anger.", focal: .symbol("bolt"), scene: [.jagged]),
      QuizOption(dosha: .kapha, quality: "Withdrawn", title: "Suppress or ignore", detail: "You pull inward, avoid the problem or reach for comfort.", focal: .symbol("house"), scene: [.hills, .sprig]),
    ]),
    QuizQuestion(id: 10, category: "Sleep", prompt: "What is your sleep usually like?", options: [
      QuizOption(dosha: .vata, quality: "Light", title: "Light and restless", detail: "You wake easily and may find it hard to fall back asleep.", focal: .symbol("moon"), scene: [.wind, .stars, .dots]),
      QuizOption(dosha: .pitta, quality: "Moderate", title: "Sound but not deep", detail: "You sleep well and wake ready to go, often a little warm.", focal: .symbol("moon.stars"), scene: [.horizon, .dunes]),
      QuizOption(dosha: .kapha, quality: "Deep", title: "Deep, heavy, long", detail: "You love to sleep in and can feel groggy on waking.", focal: .symbol("bed.double"), scene: [.stars, .crescent]),
    ]),
    QuizQuestion(id: 11, category: "Mind", prompt: "What is your mind like?", options: [
      QuizOption(dosha: .vata, quality: "Creative", title: "Curious, overactive", detail: "Full of ideas and imagination, with many projects at once.", focal: .symbol("sparkles"), scene: [.spiral]),
      QuizOption(dosha: .pitta, quality: "Sharp", title: "Intelligent, determined", detail: "Analytical and goal-oriented, with a strong will.", focal: .symbol("scope"), scene: [.halo, .stairs]),
      QuizOption(dosha: .kapha, quality: "Calm", title: "Calm, loving, steady", detail: "Patient and content. Few things ruffle you.", focal: .symbol("heart"), scene: [.ripples, .sprig]),
    ]),
    QuizQuestion(id: 12, category: "Memory", prompt: "How does your memory work?", options: [
      QuizOption(dosha: .vata, quality: "Quick", title: "Learn fast, forget fast", detail: "You pick things up quickly, but they slip away just as fast.", focal: .symbol("hare"), scene: [.wind, .dunes]),
      QuizOption(dosha: .pitta, quality: "Clear", title: "Sharp and accurate", detail: "You remember details clearly and recall them with ease.", focal: .symbol("lightbulb"), scene: [.rays]),
      QuizOption(dosha: .kapha, quality: "Lasting", title: "Slow to learn, never forget", detail: "It takes time to commit something to memory, but then it stays.", focal: .symbol("books.vertical"), scene: [.horizon, .sprig]),
    ]),
    QuizQuestion(id: 13, category: "Personality", prompt: "Which words feel most like you?", options: [
      QuizOption(dosha: .vata, quality: "Free", title: "Creative, joyful, intuitive", detail: "Lively, expressive and introspective, with a love of new things.", focal: .symbol("paintpalette"), scene: [.brushStrokes, .stars]),
      QuizOption(dosha: .pitta, quality: "Driven", title: "Brave, perceptive, efficient", detail: "Ambitious and competitive, a natural leader.", focal: .symbol("trophy"), scene: [.stairs, .rays]),
      QuizOption(dosha: .kapha, quality: "Devoted", title: "Loyal, nurturing, kind", detail: "Responsible and sensitive, a faithful friend to many.", focal: .symbol("hands.and.sparkles"), scene: [.halo, .sprig]),
    ]),
    QuizQuestion(id: 14, category: "Out of Balance", prompt: "When you’re out of balance, you tend to become…", options: [
      QuizOption(dosha: .vata, quality: "Scattered", title: "Restless, indecisive", detail: "You struggle to settle, choose or follow through.", focal: .symbol("arrow.left.arrow.right"), scene: [.wind, .dots]),
      QuizOption(dosha: .pitta, quality: "Fiery", title: "Critical, jealous", detail: "You become judgmental of yourself and others.", focal: .symbol("flame"), scene: [.jagged]),
      QuizOption(dosha: .kapha, quality: "Stuck", title: "Stubborn, sluggish", detail: "You resist change and find it hard to get moving.", focal: .none, scene: [.cairn, .dots]),
    ]),
  ]
}

