import SwiftUI

/// Something on Today that can be opened to learn more: the season's dosha or the hour's.
enum LearnTopic: Identifiable, Equatable {
  case season(Season)
  /// A part of the day, with the dosha of its exact hour.
  case time(DayPhase, Dosha)

  var id: String {
    switch self {
    case .season(let season): "season-\(season.rawValue)"
    case .time(let phase, let dosha): "time-\(phase.rawValue)-\(dosha.rawValue)"
    }
  }

  /// The small label above a pop-up's title.
  var eyebrow: String {
    switch self {
    case .season: "This season"
    case .time: "This time of day"
    }
  }

  var dosha: Dosha {
    switch self {
    case .season(let season): season.dosha
    case .time(_, let dosha): dosha
    }
  }

  var title: String {
    switch self {
    case .season(let season): "\(season.dosha.name) season"
    case .time(_, let dosha): "\(dosha.name) time"
    }
  }

  /// The first thing to notice: a few qualities, set apart by dots.
  var qualities: String {
    switch self {
    case .season(let season):
      switch season {
      case .autumn: "Cool · dry · light · mobile"
      case .summer: "Hot · bright · sharp · intense"
      case .winter: "Cold · heavy · still · slow"
      case .spring: "Cool · moist · soft · heavy"
      }
    case .time(_, let dosha):
      switch dosha {
      case .vata: "Light · quick · moving"
      case .pitta: "Warm · sharp · focused"
      case .kapha: "Steady · calm · grounded"
      }
    }
  }

  /// Why it's described this way, in one sentence, as tradition rather than fact.
  var explanation: String {
    switch self {
    case .season(let season):
      switch season {
      case .autumn: return "Autumn is traditionally associated with Vata qualities as the air becomes cooler, drier and more changeable."
      case .summer: return "Summer is traditionally associated with Pitta qualities as the days grow long, bright and hot."
      case .winter: return "Winter is traditionally associated with Kapha qualities as the cold deepens and nature slows to rest."
      case .spring: return "Spring is traditionally associated with Kapha qualities as the earth thaws, damp and soft with new growth."
      }
    case .time(let phase, let dosha):
      let night: Set<DayPhase> = [.evening, .night, .dawn]
      let when: String
      let nouns: String
      switch dosha {
      case .kapha:
        when = [.sunset, .evening, .night].contains(phase) ? "the evening" : "the morning"
        nouns = "steadiness, heaviness and calm"
      case .pitta:
        when = night.contains(phase) ? "the middle of the night" : "the middle of the day"
        nouns = "warmth, sharpness and focus"
      case .vata:
        when = night.contains(phase) ? "the hours before dawn" : "the afternoon"
        nouns = "lightness, movement and change"
      }
      return "Traditionally, \(when) is associated with \(dosha.name) qualities: \(nouns)."
    }
  }

  /// The way deeper, into the Āyurvedic clock's day or year.
  var exploreTitle: String { "View the Āyurvedic clock" }

  /// How a surrounding dosha (of the season or hour) meets one of the person's own.
  /// How a season's dosha meets the person's over the weeks, in a single short line, worded apart
  /// from the hour's so the two never repeat.
  static func seasonMeeting(_ around: Dosha, with own: Dosha) -> String {
    switch (around, own) {
    case (.vata, .pitta): return "Over these weeks, its cool, dry air may calm your fire."
    case (.vata, .kapha): return "Over these weeks, its lightness may help you feel less heavy."
    case (.pitta, .vata): return "Over these weeks, its warmth may bring your cool nature some ease."
    case (.pitta, .kapha): return "Over these weeks, its brightness may lift and motivate you."
    case (.kapha, .vata): return "Over these weeks, its stillness may help you settle."
    case (.kapha, .pitta): return "Over these weeks, its cool calm may help you slow down."
    default: return "Over these weeks, its qualities may gather in you. Notice where they help, and where they tip too far."
    }
  }

  /// How a moment's dosha meets the person's, in a single short line.
  static func briefMeeting(_ around: Dosha, with own: Dosha) -> String {
    if around == own {
      let qualities = own.profile.qualities.prefix(3).map { $0.name.lowercased() }.joined(separator: ", ")
      return "Its qualities are yours too: \(qualities). You may feel them more strongly than most."
    }
    switch (around, own) {
    case (.vata, .pitta): return "Its cool, light air may ease your heat, though its movement can unsettle."
    case (.vata, .kapha): return "Its lightness and movement may lift your steadiness."
    case (.pitta, .vata): return "Its warmth may comfort your cool nature, though its intensity can tire."
    case (.pitta, .kapha): return "Its warmth and brightness may energise your calm."
    case (.kapha, .vata): return "Its steadiness may ground your restlessness."
    case (.kapha, .pitta): return "Its coolness and calm may soften your fire."
    default: return ""
    }
  }

  static func meeting(_ around: Dosha, with own: Dosha, during when: String) -> String {
    if around == own {
      let qualities = own.profile.qualities.prefix(3).map { $0.name.lowercased() }.joined(separator: ", ")
      return "Your \(own.name) nature shares the qualities of \(when): \(qualities). You might notice them more strongly than most, both what they bring and where they can tip too far."
    }
    switch (around, own) {
    case (.vata, .pitta): return "As Pitta, you may find Vata's cool, light air eases your heat, though its dryness and movement can leave you more restless than usual."
    case (.vata, .kapha): return "As Kapha, you may find Vata's lightness and movement lift your steadiness, a welcome freshness, though its cold can feel sharp."
    case (.pitta, .vata): return "As Vata, you may find Pitta's warmth comforting to your cool nature, though its intensity can tire you if you're already running fast."
    case (.pitta, .kapha): return "As Kapha, you may find Pitta's warmth and brightness energise your calm, helping you feel lighter and more motivated."
    case (.kapha, .vata): return "As Vata, you may find Kapha's steadiness grounds your restlessness, though its cold and damp can leave you chilled."
    case (.kapha, .pitta): return "As Pitta, you may find Kapha's coolness and calm soften your fire, a time when you may feel more at ease."
    default: return ""
    }
  }
}

extension Season {
  /// Why this season belongs to its dosha.
  var why: String {
    switch self {
    case .autumn: "The air turns cool, dry, light and windy, the same qualities as Vata. Leaves loosen and everything is in motion."
    case .summer: "Long, bright, hot days carry Pitta's heat and intensity. Nature is at its most vivid and active."
    case .winter: "Cold, damp and still, late winter gathers Kapha's heaviness. Nature rests and holds its strength."
    case .spring: "As the earth thaws, Kapha's moisture and softness are everywhere: rain, mud and new growth."
    }
  }

  /// How the season's qualities may be felt.
  var inYou: String {
    switch self {
    case .autumn: "You may notice it in yourself too: drier skin, a busier mind, lighter sleep, or a rush of new ideas."
    case .summer: "You may feel it as warmth, sharper focus, a stronger appetite or a shorter temper."
    case .winter: "You may feel steadier, slower and more inward, wanting warmth, rest and comfort."
    case .spring: "You may feel heavier or slower to start, then renewed as the days lengthen and warm."
    }
  }
}

extension DayPhase {
  /// How this dosha's hours tend to feel.
  var feel: String {
    switch dosha {
    case .vata: "Vata hours feel light and quick. The mind is active and creative, though energy can scatter."
    case .pitta: "Pitta hours feel warm and focused. Digestion and concentration are at their strongest."
    case .kapha: "Kapha hours feel steady and calm, sometimes heavy. It is a grounded time, good for building momentum."
    }
  }
}

/// A soft card that pops up over a dimmed Today, the first step into Āyurveda: what this moment is
/// (its name and qualities), one line on why it's described that way, and the way deeper into the
/// Āyurvedic clock, where the fuller story waits.
struct LearnOverlay: View {
  var topic: LearnTopic
  /// Opens the Āyurvedic clock, on the day for a time or the year for a season.
  var onOpenClock: () -> Void = {}
  var onClose: () -> Void

  private var ink: Color { topic.dosha.deepColor.mix(with: Palette.ink, by: 0.45) }

  var body: some View {
    ZStack {
      // Tap outside the card to close.
      Palette.ink.opacity(0.22)
        .ignoresSafeArea()
        .onTapGesture(perform: onClose)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 18) {
        HStack(alignment: .top, spacing: 12) {
          // Notice: what this moment is called, and how it feels.
          VStack(alignment: .leading, spacing: 8) {
            Eyebrow(topic.eyebrow)
            Text(topic.title)
              .font(.fraunces(26, relativeTo: .title2))
              .headlineInk()
            Text(topic.qualities)
              .font(.fraunces(18, .italic, relativeTo: .body))
              .foregroundStyle(topic.dosha.softInk)
          }
          Spacer()
          Button("Close", systemImage: "xmark", action: onClose)
            .labelStyle(.iconOnly)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(ink.opacity(0.7))
            .frame(width: 36, height: 36)
            .tapTarget()
            .contentShape(.rect)
        }

        // Explore: why it's described this way, in one line.
        Text(topic.explanation)
          .font(.manrope(16, relativeTo: .body))
          .foregroundStyle(ink.opacity(0.9))
          .lineSpacing(5)
          .fixedSize(horizontal: false, vertical: true)

        // What the word means, for anyone meeting it for the first time.
        Text("\(topic.dosha.name) is one of Āyurveda's three doshas: names for the qualities found in nature, and in each of us.")
          .font(.manrope(14, relativeTo: .footnote))
          .foregroundStyle(ink.opacity(0.8))
          .lineSpacing(3)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, -6)

        // Understand: the way deeper, only when asked for.
        Button(action: onOpenClock) {
          Label(topic.exploreTitle, systemImage: "arrow.right")
            .labelStyle(TrailingIconLabelStyle())
            .font(.fraunces(17, .italic, relativeTo: .callout))
            .foregroundStyle(topic.dosha.deepColor)
            .frame(minHeight: 36)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .tapTarget()
      }
      .padding(24)
      .frame(maxWidth: 360)
      .background { PopupSky().clipShape(.rect(cornerRadius: 28, style: .continuous)) }
      .shadow(color: Palette.ink.opacity(0.16), radius: 28, y: 12)
      .padding(.horizontal, 22)
      .accessibilityAddTraits(.isModal)
    }
  }
}
