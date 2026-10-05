import SwiftUI

/// The result explored as a small deck of cards, one per facet of the dosha, each with a little drawn icon.
/// Move through the cards one by one (swipe or the arrows); within a card, go deeper layer by layer.
/// Nothing is shown as a list up front; there is always something left to open.
struct DoshaLotus: View {
  /// The leading doshas, strongest first.
  var doshas: [Dosha]
  var onExplore: (Dosha) -> Void

  @State private var selected: Dosha
  /// The card showing now, as an index into the facets.
  @State private var index = 0
  /// How deep each card has been opened, so returning to a card keeps its place.
  @State private var depths: [Facet: Int] = [:]
  /// Which way the deck last moved, for the card's slide.
  @State private var forward = true
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  init(doshas: [Dosha], onExplore: @escaping (Dosha) -> Void) {
    self.doshas = doshas
    self.onExplore = onExplore
    _selected = State(initialValue: doshas.first ?? .vata)
  }

  /// The five facets, one per card, from the core outward.
  enum Facet: CaseIterable, Hashable {
    case essence, qualities, mind, body, rhythm

    var title: String {
      switch self {
      case .essence: "Essence"
      case .qualities: "Qualities"
      case .mind: "Mind"
      case .body: "Body"
      case .rhythm: "Rhythm"
      }
    }

    /// A short line introducing what this card holds.
    var intro: String {
      switch self {
      case .essence: "The heart of your dosha: what it is made of and what it moves in you."
      case .qualities: "Qualities describe what your dosha feels like, the way you might describe the weather."
      case .mind: "How your dosha shapes the way you think, feel and learn."
      case .body: "How your dosha shows up in your build, skin, sleep and digestion."
      case .rhythm: "When your dosha is strongest: across the year, the day and a lifetime."
      }
    }
  }

  private var facets: [Facet] { Facet.allCases }
  private var current: Facet { facets[index] }

  /// The depth of the card showing now.
  private var depth: Int {
    get { depths[current, default: 0] }
    nonmutating set { depths[current] = newValue }
  }

  var body: some View {
    VStack(spacing: 18) {
      if doshas.count > 1 {
        doshaPicker
      }
      Text(doshas.count > 1 ? "Explore each dosha one card at a time." : "Explore your dosha one card at a time.")
        .font(.fraunces(16, .italic, relativeTo: .callout))
        .foregroundStyle(Palette.softInk)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)

      layerCard(current)
        .id("\(selected)-\(current)")
        .transition(.asymmetric(
          insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
          removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity)
        ))
        .gesture(
          DragGesture(minimumDistance: 24)
            .onEnded { value in
              if value.translation.width < -40 { step(1) }
              if value.translation.width > 40 { step(-1) }
            }
        )

      deckControls
    }
    .clipped()
    .animation(.easeInOut(duration: 0.5), value: selected)
  }

  /// Arrows either side of a row of small dots, one per card.
  private var deckControls: some View {
    HStack {
      Button { step(-1) } label: {
        Image(systemName: "chevron.left")
          .font(.system(size: 15, weight: .medium))
          .frame(width: 44, height: 44)
          .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .opacity(index > 0 ? 1 : 0.25)
      .disabled(index == 0)
      .accessibilityLabel("Previous card")

      Spacer()
      HStack(spacing: 8) {
        ForEach(facets.indices, id: \.self) { i in
          Circle()
            .fill(selected.deepColor.opacity(i == index ? 0.8 : 0.2))
            .frame(width: i == index ? 8 : 6, height: i == index ? 8 : 6)
        }
      }
      .accessibilityElement()
      .accessibilityLabel("Card \(index + 1) of \(facets.count): \(current.title)")
      Spacer()

      Button { step(1) } label: {
        HStack(spacing: 6) {
          Text(index < facets.count - 1 ? facets[index + 1].title : "")
            .font(.manrope(14, .semibold, relativeTo: .subheadline))
          Image(systemName: "chevron.right")
            .font(.system(size: 15, weight: .medium))
        }
        .frame(minWidth: 44, minHeight: 44)
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .opacity(index < facets.count - 1 ? 1 : 0.25)
      .disabled(index == facets.count - 1)
      .accessibilityLabel("Next card")
    }
    .foregroundStyle(selected.deepColor)
  }

  private func step(_ delta: Int) {
    let next = index + delta
    guard facets.indices.contains(next) else { return }
    forward = delta > 0
    withAnimation(reduceMotion ? .easeInOut(duration: 0.3) : .easeInOut(duration: 0.45)) { index = next }
  }

  private var doshaPicker: some View {
    HStack(spacing: 8) {
      ForEach(doshas) { dosha in
        Button {
          selected = dosha
          index = 0
          depths = [:]
        } label: {
          Text(dosha.name)
            .font(.manrope(14, .semibold, relativeTo: .subheadline))
            .foregroundStyle(dosha == selected ? dosha.deepColor : Palette.softInk)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(dosha == selected ? dosha.tint(0.3) : Palette.parchment, in: .capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(dosha == selected ? .isSelected : [])
      }
    }
  }

  // MARK: Layers

  /// One layer of a facet: a line of prose, a short list, or both.
  private struct Layer {
    var text: String?
    var items: [String] = []
    /// Qualities shown as pills that open to their meaning.
    var pills: [DoshaProfile.Quality] = []
  }

  /// Descriptions only: what each facet of the dosha is and means, never advice.
  private func layers(_ facet: Facet) -> [Layer] {
    let profile = selected.profile
    switch facet {
    case .essence:
      return [
        Layer(text: "\(selected.name) is made of \(selected.elements.lowercased()), the energy of \(selected.tagline.lowercased())."),
        Layer(text: role),
        Layer(text: "Its gifts:", pills: profile.gifts),
      ]
    case .qualities:
      return [
        Layer(pills: profile.qualities),
        Layer(text: "Ayurveda uses simple pairs of opposites, like warm and cool or light and heavy, to describe everything: food, weather, places and people."),
        Layer(text: "Your dosha is the set of qualities you have most of. Things that share them make them stronger, and their opposites soften them."),
      ]
    case .mind:
      return [
        Layer(text: profile.mind.first.map { $0 + "." }),
        Layer(items: Array(profile.mind.dropFirst())),
        Layer(text: "When out of balance, \(selected.name) can show up as:", items: profile.imbalance),
      ]
    case .body:
      return [
        Layer(text: profile.body.first.map { $0 + "." }),
        Layer(items: Array(profile.body.dropFirst())),
      ]
    case .rhythm:
      return [
        Layer(text: profile.season),
        Layer(text: timeOfDay),
        Layer(text: lifeStage),
      ]
    }
  }

  /// What the dosha governs in the body and mind.
  private var role: String {
    switch selected {
    case .vata: "Vata governs all movement: breath, circulation, the nervous system and the flow of thought."
    case .pitta: "Pitta governs transformation: digestion, metabolism, body heat and the sharpness of understanding."
    case .kapha: "Kapha governs structure and cohesion: the body's strength, its fluids and joints, and steadiness of mind."
    }
  }

  /// When the dosha is strongest in the day, as the Ayurvedic clock describes it.
  private var timeOfDay: String {
    switch selected {
    case .vata: "In the day, Vata time is 2 to 6, at dawn and in the late afternoon, when the air feels light and the mind quick."
    case .pitta: "In the day, Pitta time is 10 to 2, at midday and around midnight, when heat and focus peak."
    case .kapha: "In the day, Kapha time is 6 to 10, in the morning and evening, when things feel slow, calm and heavy."
    }
  }

  /// The stage of life the dosha is said to shape most.
  private var lifeStage: String {
    switch selected {
    case .vata: "Across a lifetime, Vata grows strongest in later life, a season of reflection and wisdom."
    case .pitta: "Across a lifetime, Pitta is strongest in adulthood, the years of ambition and doing."
    case .kapha: "Across a lifetime, Kapha is strongest in childhood, the years of growth and building."
    }
  }

  /// One warm ink for all of a card's text, drawn from the dosha's own colour so the card reads as one piece.
  private var bodyInk: Color { selected.deepColor.mix(with: Palette.ink, by: 0.45) }

  private func layerCard(_ facet: Facet) -> some View {
    let all = layers(facet)
    return VStack(alignment: .leading, spacing: 14) {
      HStack(spacing: 12) {
        FacetIcon(facet: facet, dosha: selected)
        Text(facet.title)
          .font(.fraunces(22, .medium, relativeTo: .title3))
          .foregroundStyle(selected.deepColor)
        Spacer()
      }

      Text(facet.intro)
        .font(.fraunces(17, .italic, relativeTo: .callout))
        .foregroundStyle(bodyInk.opacity(0.85))
        .lineSpacing(4)
        .fixedSize(horizontal: false, vertical: true)

      // Layers unfold downward along a thin thread, one beneath the next.
      VStack(alignment: .leading, spacing: 16) {
        ForEach(0...min(depth, all.count - 1), id: \.self) { index in
          layerView(all[index], isNewest: index == depth)
            .transition(.opacity.combined(with: .offset(y: 6)))
        }
      }
      .padding(.leading, 16)
      .overlay(alignment: .leading) {
        Capsule()
          .fill(selected.deepColor.opacity(0.25))
          .frame(width: 2)
      }
      .accessibilityElement(children: .contain)
      .accessibilityLabel("Layer \(depth + 1) of \(all.count)")

      if depth < all.count - 1 {
        Button {
          withAnimation(.easeInOut(duration: 0.6)) { depth += 1 }
        } label: {
          Label("Go deeper", systemImage: "chevron.down")
            .font(.manrope(15, .semibold, relativeTo: .subheadline))
            .foregroundStyle(selected.deepColor)
            .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
      } else {
        Button {
          onExplore(selected)
        } label: {
          Label("Explore \(selected.name) in full", systemImage: "arrow.up.right")
            .font(.manrope(15, .semibold, relativeTo: .subheadline))
            .foregroundStyle(selected.deepColor)
        }
        .buttonStyle(.plain)
        .padding(.top, 14)
      }
    }
    .padding(.horizontal, 22)
    .padding(.vertical, 22)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(selected.tint(0.12), in: .rect(cornerRadius: 18, style: .continuous))
  }

  private func layerView(_ layer: Layer, isNewest: Bool) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      if let text = layer.text, !text.isEmpty {
        Text(text)
          .font(.manrope(16, relativeTo: .body))
          .foregroundStyle(bodyInk)
          .lineSpacing(5)
          .fixedSize(horizontal: false, vertical: true)
      }
      if !layer.pills.isEmpty {
        FlowLayout(spacing: 6) {
          ForEach(layer.pills, id: \.self) { quality in
            QualityChip(quality: quality, dosha: selected)
          }
        }
      }
      ForEach(layer.items, id: \.self) { item in
        HStack(alignment: .firstTextBaseline, spacing: 8) {
          Circle()
            .fill(selected.deepColor.opacity(0.6))
            .frame(width: 4, height: 4)
            .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 1 }
          Text(item)
            .font(.manrope(16, relativeTo: .body))
            .foregroundStyle(bodyInk)
            .lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
        }
      }
    }
  }
}

/// A small, soft round icon for each card, drawn in the app's line style.
struct FacetIcon: View {
  var facet: DoshaLotus.Facet
  var dosha: Dosha

  var body: some View {
    ZStack {
      Circle().fill(dosha.tint(0.35))
      Group {
        switch facet {
        case .essence:
          LotusShape().stroke(dosha.deepColor, style: StrokeStyle(lineWidth: 1, lineJoin: .round))
            .frame(width: 22, height: 15)
        case .qualities:
          LineMotifShape(motif: .leaf).stroke(dosha.deepColor, style: StrokeStyle(lineWidth: 1, lineCap: .round, lineJoin: .round))
            .frame(width: 19, height: 19)
        case .mind:
          LineMotifShape(motif: .star).stroke(dosha.deepColor, style: StrokeStyle(lineWidth: 1, lineCap: .round, lineJoin: .round))
            .frame(width: 18, height: 18)
        case .body:
          LineFigureShape(build: dosha.build).stroke(dosha.deepColor, style: StrokeStyle(lineWidth: 1, lineCap: .round, lineJoin: .round))
            .frame(width: 22, height: 22)
        case .rhythm:
          LineMotifShape(motif: .risingSun).stroke(dosha.deepColor, style: StrokeStyle(lineWidth: 1, lineCap: .round, lineJoin: .round))
            .frame(width: 24, height: 15)
        }
      }
    }
    .frame(width: 40, height: 40)
    .accessibilityHidden(true)
  }
}

extension Dosha {
  /// The body build drawn for this dosha.
  var build: VignetteFocal.Build {
    switch self {
    case .vata: .slender
    case .pitta: .balanced
    case .kapha: .sturdy
    }
  }
}
