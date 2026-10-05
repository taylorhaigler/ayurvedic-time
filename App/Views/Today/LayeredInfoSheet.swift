import SwiftUI

/// Something on Today that can be opened to learn more: the season's dosha or the hour's.
enum LearnTopic: Identifiable {
  case season(Season)
  /// The hour, and the person's own dosha if they know it.
  case time(DayPhase, Dosha?)

  var id: String {
    switch self {
    case .season(let season): "season-\(season.rawValue)"
    case .time(let phase, _): "time-\(phase.rawValue)"
    }
  }

  var dosha: Dosha {
    switch self {
    case .season(let season): season.dosha
    case .time(let phase, _): phase.dosha
    }
  }

  var title: String {
    switch self {
    case .season(let season): "\(season.dosha.name) season"
    case .time(let phase, _): "\(phase.dosha.name) time"
    }
  }

  /// A single line for a quick peek when the link is held.
  var peek: String {
    let text: String
    switch self {
    case .season(let season): text = season.why
    case .time(let phase, _): text = phase.feel
    }
    return text.split(separator: ".").first.map { $0 + "." } ?? text
  }

  var intro: String {
    switch self {
    case .season(let season): "\(season.name) carries the qualities of \(season.dosha.name)."
    case .time(let phase, _): "\(phase.name) carries the qualities of \(phase.dosha.name)."
    }
  }

  /// Information that unfolds one layer at a time, from the simplest idea outward.
  var layers: [String] {
    switch self {
    case .season(let season):
      return [season.why, season.inYou, "Ayurveda follows three seasons of the doshas through the year: Kapha in late winter and spring, Pitta in summer, and Vata in autumn and early winter. Noticing which one surrounds you is a way of reading time through nature rather than the calendar."]
    case .time(let phase, let personal):
      var layers = [phase.feel, "Ayurveda divides each day into two cycles of the doshas. Kapha leads from 6 to 10, Pitta from 10 to 2, and Vata from 2 to 6, once in daylight and once at night."]
      if let personal { layers.append(phase.note(for: personal)) }
      return layers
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

/// A short sheet that unfolds a topic layer by layer, along a thin thread, as the person goes deeper.
struct LayeredInfoSheet: View {
  var topic: LearnTopic
  /// A gentle link onward to the person's own dosha, e.g. "See your Vata qualities".
  var link: (title: String, action: () -> Void)? = nil

  @State private var depth = 0
  @Environment(\.dismiss) private var dismiss

  private var ink: Color { topic.dosha.deepColor.mix(with: Palette.ink, by: 0.45) }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        HStack(spacing: 12) {
          Circle()
            .fill(topic.dosha.color)
            .frame(width: 30, height: 30)
            .blur(radius: 4)
          Text(topic.title)
            .font(.fraunces(28, .medium, relativeTo: .title))
            .foregroundStyle(topic.dosha.deepColor)
        }
        Text(topic.intro)
          .font(.fraunces(18, .italic, relativeTo: .callout))
          .foregroundStyle(ink.opacity(0.85))
          .fixedSize(horizontal: false, vertical: true)

        VStack(alignment: .leading, spacing: 16) {
          ForEach(0...min(depth, topic.layers.count - 1), id: \.self) { index in
            Text(topic.layers[index])
              .font(.manrope(16, relativeTo: .body))
              .foregroundStyle(ink)
              .lineSpacing(5)
              .fixedSize(horizontal: false, vertical: true)
              .transition(.opacity.combined(with: .offset(y: 6)))
          }
        }
        .padding(.leading, 16)
        .overlay(alignment: .leading) {
          Capsule().fill(topic.dosha.deepColor.opacity(0.25)).frame(width: 2)
        }

        if depth < topic.layers.count - 1 {
          Button {
            withAnimation(.easeInOut(duration: 0.6)) { depth += 1 }
          } label: {
            Label("Go deeper", systemImage: "chevron.down")
              .font(.manrope(15, .semibold, relativeTo: .subheadline))
              .foregroundStyle(topic.dosha.deepColor)
              .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
              .contentShape(.rect)
          }
          .buttonStyle(.plain)
        }

        if let link {
          Button(action: link.action) {
            Label(link.title, systemImage: "arrow.right")
              .labelStyle(TrailingIconLabelStyle())
              .font(.fraunces(17, .italic, relativeTo: .callout))
              .foregroundStyle(ink)
          }
          .buttonStyle(.plain)
          .padding(.top, 8)
        }
      }
      .padding(26)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
  }
}
