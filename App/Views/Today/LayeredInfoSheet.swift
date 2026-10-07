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

  var intro: String {
    switch self {
    case .season(let season): "\(season.name) carries the qualities of \(season.dosha.name)."
    case .time(_, let dosha): "These hours carry the qualities of \(dosha.name)."
    }
  }

  /// Information that unfolds one layer at a time: what's around you, what it means for your own
  /// dosha (or doshas), and the Ayurvedic cycle behind it.
  func layers(for constitution: Constitution?) -> [String] {
    let doshas = constitution?.dominant ?? []
    switch self {
    case .season(let season):
      var layers = [season.why]
      if doshas.isEmpty {
        layers.append(season.inYou)
      } else {
        layers.append(doshas.map { Self.meeting(season.dosha, with: $0, during: "this season") }.joined(separator: "\n\n"))
      }
      layers.append("Ayurveda follows the doshas through the year: Kapha in late winter and spring, Pitta in summer, and Vata in autumn and early winter.")
      return layers
    case .time(_, let dosha):
      var layers = [dosha.hoursFeel]
      if doshas.isEmpty {
        layers.append("Once you know your dosha, you can notice how these hours meet your own nature.")
      } else {
        layers.append(doshas.map { Self.meeting(dosha, with: $0, during: "these hours") }.joined(separator: "\n\n"))
      }
      layers.append("Each day moves through the doshas twice: Kapha from 6 to 10, Pitta from 10 to 2, and Vata from 2 to 6, once in daylight and once at night.")
      return layers
    }
  }

  /// How a surrounding dosha (of the season or hour) meets one of the person's own.
  static func meeting(_ around: Dosha, with own: Dosha, during when: String) -> String {
    if around == own {
      let qualities = own.profile.qualities.prefix(3).map { $0.name.lowercased() }.joined(separator: ", ")
      return "Your \(own.name) nature shares the qualities of \(when): \(qualities). You may feel them more strongly than most, in both their gifts and their excess."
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

/// A soft card that pops up over a dimmed Today: the topic's intro, then layers along a thin thread,
/// one "Go deeper" at a time, ending with a link onward to your dosha's qualities.
struct LearnOverlay: View {
  var topic: LearnTopic
  var constitution: Constitution?
  var link: (title: String, action: () -> Void)
  /// Opens the Āyurvedic clock, on the day for a time or the year for a season.
  var onOpenClock: () -> Void = {}
  var onClose: () -> Void

  @State private var depth = 0

  private var ink: Color { topic.dosha.deepColor.mix(with: Palette.ink, by: 0.45) }
  private var layers: [String] { topic.layers(for: constitution) }

  var body: some View {
    ZStack {
      // Tap outside the card to close.
      Palette.ink.opacity(0.22)
        .ignoresSafeArea()
        .onTapGesture(perform: onClose)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 16) {
        HStack(alignment: .top, spacing: 12) {
          // Like every page: a gold eyebrow, then the headline in the hour's ink.
          VStack(alignment: .leading, spacing: 8) {
            Eyebrow(topic.eyebrow)
            Text(topic.title)
              .font(.fraunces(26, relativeTo: .title2))
              .headlineInk()
          }
          Spacer()
          Button("Close", systemImage: "xmark", action: onClose)
            .labelStyle(.iconOnly)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(ink.opacity(0.5))
            .frame(width: 36, height: 36)
            .contentShape(.rect)
        }

        Text(topic.intro)
          .font(.fraunces(17, .italic, relativeTo: .callout))
          .foregroundStyle(ink.opacity(0.85))
          .fixedSize(horizontal: false, vertical: true)

        ScrollView {
          VStack(alignment: .leading, spacing: 14) {
            ForEach(0...min(depth, layers.count - 1), id: \.self) { index in
              Text(layers[index])
                .font(.manrope(15, relativeTo: .subheadline))
                .foregroundStyle(ink)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
                .transition(.opacity.combined(with: .offset(y: 6)))
            }
          }
          .padding(.leading, 14)
          .overlay(alignment: .leading) {
            Capsule().fill(topic.dosha.color.opacity(0.8)).frame(width: 2)
          }
          .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxHeight: 340)
        .fixedSize(horizontal: false, vertical: true)

        if depth < layers.count - 1 {
          Button {
            withAnimation(.easeInOut(duration: 0.5)) { depth += 1 }
          } label: {
            Label("Go deeper", systemImage: "chevron.down")
              .font(.manrope(15, .semibold, relativeTo: .subheadline))
              .foregroundStyle(topic.dosha.deepColor)
              .frame(maxWidth: .infinity, minHeight: 36, alignment: .leading)
              .contentShape(.rect)
          }
          .buttonStyle(.plain)
        } else {
          Button(action: link.action) {
            Label(link.title, systemImage: "arrow.right")
              .labelStyle(TrailingIconLabelStyle())
              .font(.fraunces(17, .italic, relativeTo: .callout))
              .foregroundStyle(topic.dosha.deepColor)
              .frame(minHeight: 36)
          }
          .buttonStyle(.plain)
          .transition(.opacity)
        }

        // Always within reach: the whole cycle on the Āyurvedic clock.
        Button(action: onOpenClock) {
          HStack(spacing: 8) {
            Image(systemName: "circle.dotted")
              .font(.system(size: 13, weight: .light))
            Text("See it on the Āyurvedic clock")
              .font(.fraunces(15, .italic, relativeTo: .callout))
              .overlay(alignment: .bottom) {
                Line()
                  .stroke(style: StrokeStyle(lineWidth: 0.8, dash: [1.5, 2.5]))
                  .frame(height: 1)
                  .offset(y: 3)
                  .opacity(0.6)
              }
          }
          .foregroundStyle(ink.opacity(0.7))
          .frame(minHeight: 32)
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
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
