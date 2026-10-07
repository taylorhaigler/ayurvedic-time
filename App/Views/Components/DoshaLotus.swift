import SwiftUI

/// The result explored along a faint thread: each stop is one facet of the dosha, closed until
/// tapped. An opened facet shows a single line first, then reveals more, layer by layer, as the
/// person chooses to go deeper. Nothing is shown as a list up front; there is always something left to open.
struct DoshaLotus: View {
  /// The leading doshas, strongest first.
  var doshas: [Dosha]
  var onExplore: (Dosha) -> Void

  @State private var selected: Dosha
  @State private var focus: Facet?
  @State private var depth = 0
  @State private var card = 0

  /// The three cards of the story, in order.
  enum Card: CaseIterable, Hashable {
    case who, feel, balance

    var title: String {
      switch self {
      case .who: "Who you are"
      case .feel: "How you feel it"
      case .balance: "Finding balance"
      }
    }
  }
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  init(doshas: [Dosha], onExplore: @escaping (Dosha) -> Void) {
    self.doshas = doshas
    self.onExplore = onExplore
    _selected = State(initialValue: doshas.first ?? .vata)
  }

  /// The five facets, one per petal, from the core outward.
  enum Facet: CaseIterable, Hashable {
    case essence, qualities, mind, body, rhythm

    var petal: LotusShape.Petal {
      switch self {
      case .essence: .center
      // LotusShape's "leading" petals are drawn on the right, so the left-hand facets take "trailing".
      case .qualities: .risingTrailing
      case .mind: .risingLeading
      case .body: .lowTrailing
      case .rhythm: .lowLeading
      }
    }

    var title: String {
      switch self {
      case .essence: "Essence"
      case .qualities: "Qualities"
      case .mind: "Mind"
      case .body: "Body"
      case .rhythm: "Rhythm"
      }
    }

    /// A short line introducing what this petal holds.
    var intro: String {
      switch self {
      case .essence: "The heart of your dosha: what it is made of and what it moves in you."
      case .qualities: "Qualities describe what your dosha feels like, the way you might describe the weather."
      case .mind: "How your dosha shapes the way you think, feel and learn."
      case .body: "How your dosha shows up in your build, skin, sleep and digestion."
      case .rhythm: "When your dosha is strongest: across the year, the day and a lifetime."
      }
    }

    /// Where the petal's label sits around the lotus, in unit coordinates of its frame.
    var labelPosition: UnitPoint {
      switch self {
      case .essence: UnitPoint(x: 0.5, y: -0.1)
      case .qualities: UnitPoint(x: 0.1, y: 0.0)
      case .mind: UnitPoint(x: 0.9, y: 0.0)
      case .body: UnitPoint(x: 0.0, y: 0.52)
      case .rhythm: UnitPoint(x: 1.0, y: 0.52)
      }
    }
  }


  var body: some View {
    VStack(alignment: .leading, spacing: 18) {
      if doshas.count > 1 {
        doshaPicker
      }
      // Three cards to swipe through: who you are, how you feel it, finding balance.
      TabView(selection: $card) {
        ForEach(Array(Card.allCases.enumerated()), id: \.element) { index, item in
          storyCard(item)
            .padding(.horizontal, 2)
            .tag(index)
        }
      }
      .tabViewStyle(.page(indexDisplayMode: .never))
      .frame(height: 280)
      .id(selected)
      // Small dots in the dosha's colour show which card is in view.
      HStack(spacing: 7) {
        ForEach(Card.allCases.indices, id: \.self) { index in
          Circle()
            .fill(selected.deepColor.opacity(index == card ? 0.7 : 0.2))
            .frame(width: 6, height: 6)
        }
      }
      .frame(maxWidth: .infinity)
      .accessibilityHidden(true)
    }
    .animation(.easeInOut(duration: 0.5), value: focus)
    .animation(.easeInOut(duration: 0.5), value: selected)
  }

  /// One stop on the thread: a node and the facet's name, opening its layers beneath when tapped.
  private func threadStop(_ facet: Facet) -> some View {
    let isOpen = focus == facet
    let all = layers(facet)
    return VStack(alignment: .leading, spacing: 12) {
      Button {
        withAnimation(.easeInOut(duration: 0.5)) {
          if isOpen { focus = nil } else { focus = facet; depth = 0 }
        }
      } label: {
        HStack(spacing: 14) {
          // Hollow until opened, then filled in the dosha's colour.
          Circle()
            .fill(isOpen ? selected.color.opacity(0.7) : Palette.cream)
            .overlay(Circle().stroke(isOpen ? selected.color : Palette.ink.opacity(0.22), lineWidth: 1))
            .frame(width: 9, height: 9)
            .frame(width: 16)
          Text(facet.title)
            .font(.fraunces(isOpen ? 20 : 18, isOpen ? .medium : .regular, relativeTo: .title3))
            .italic(!isOpen)
            .foregroundStyle(Palette.accent)
            .overlay(alignment: .bottom) {
              if !isOpen {
                Line()
                  .stroke(style: StrokeStyle(lineWidth: 0.8, dash: [1.5, 2.5]))
                  .frame(height: 1)
                  .offset(y: 3)
                  .foregroundStyle(Palette.accent.opacity(0.4))
              }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityAddTraits(.isHeader)
      .accessibilityHint(isOpen ? "Folds this section" : "Opens this section")

      if isOpen {
        VStack(alignment: .leading, spacing: 14) {
          Text(facet.intro)
            .font(.fraunces(17, .italic, relativeTo: .callout))
            .foregroundStyle(bodyInk.opacity(0.85))
            .lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
          VStack(alignment: .leading, spacing: 16) {
            ForEach(0...min(depth, all.count - 1), id: \.self) { index in
              layerView(all[index], isNewest: index == depth)
                .transition(.opacity.combined(with: .offset(y: 6)))
            }
          }
          if depth < all.count - 1 {
            MoreChevron {
              withAnimation(.easeInOut(duration: 0.5)) { depth += 1 }
            }
            .padding(.top, -6)
          } else {
            HStack {
              Spacer()
              Button {
                onExplore(selected)
              } label: {
                HStack(spacing: 8) {
                  Text("Explore \(selected.name) in full")
                  Image(systemName: "arrow.right").font(.system(size: 14, weight: .light))
                }
                .font(.fraunces(18, .italic, relativeTo: .callout))
                .foregroundStyle(selected.deepColor)
                .contentShape(.rect)
              }
              .buttonStyle(.plain)
            }
            .padding(.top, 6)
          }
        }
        .padding(.leading, 30)
        .id("\(selected)-\(facet)")
        .transition(.opacity.combined(with: .offset(y: -6)))
      }
    }
  }

  // MARK: Lotus

  private var lotus: some View {
    ZStack {
      // Drawn back to front so the centre petal sits on top and receives its own taps.
      ForEach([Facet.body, .rhythm, .qualities, .mind, .essence], id: \.self) { facet in
        petal(facet)
      }
    }
    // Resting straight on the page's sky, on one faint line of still water.
    .overlay(alignment: .bottom) {
      Capsule().fill(selected.deepColor.opacity(0.18)).frame(width: 190, height: 1)
        .offset(y: 16)
        .allowsHitTesting(false)
    }
    .overlay {
      GeometryReader { proxy in
        ForEach(Facet.allCases, id: \.self) { facet in
          Text(facet.title.uppercased())
            .font(.manrope(10, .bold, relativeTo: .caption2))
            .tracking(1.2)
            .foregroundStyle(focus == facet ? selected.deepColor : Palette.softInk.opacity(0.7))
            .fixedSize()
            .position(x: proxy.size.width * facet.labelPosition.x, y: proxy.size.height * facet.labelPosition.y)
            .allowsHitTesting(false)
        }
      }
    }
  }

  private func petal(_ facet: Facet) -> some View {
    // Only one petal is open at a time.
    let isOpen = focus == facet
    let isFocused = isOpen
    let shape = LotusShape(petals: [facet.petal])
    // Every petal blushes from a pale base to its tip; the open one deepens and lifts.
    return shape
      .fill(LinearGradient(
        colors: isOpen
          ? [selected.color.mix(with: Palette.cream, by: 0.15), selected.color]
          : [Palette.cream, selected.tint(0.22)],
        startPoint: .bottom,
        endPoint: .top
      ))
      .overlay {
        shape.stroke(selected.deepColor.opacity(isOpen ? 0.6 : 0.28), lineWidth: isFocused ? 1.25 : 0.9)
      }
      .shadow(color: selected.deepColor.opacity(isOpen ? 0.18 : 0), radius: 8, y: 4)
      .scaleEffect(isOpen ? 1.04 : 0.96, anchor: .bottom)
      .contentShape(shape)
      .onTapGesture { open(facet) }
      .accessibilityElement()
      .accessibilityLabel("\(facet.title) petal")
      .accessibilityHint(isOpen ? "Shows this facet again" : "Opens this facet of \(selected.name)")
      .accessibilityAddTraits(.isButton)
  }

  private func open(_ facet: Facet) {
    withAnimation(reduceMotion ? .easeInOut(duration: 0.3) : .easeOut(duration: 0.7)) {
      focus = facet
      depth = 0
    }
  }

  /// The doshas as a quiet switch, like the clock's: the one shown has a fine solid line in its
  /// colour, the other is softer with a dotted line.
  private var doshaPicker: some View {
    HStack(spacing: 0) {
      ForEach(Array(doshas.enumerated()), id: \.element) { index, dosha in
        if index > 0 {
          Text("·")
            .font(.manrope(16, .bold, relativeTo: .subheadline))
            .foregroundStyle(Palette.softInk.opacity(0.6))
            .padding(.horizontal, 10)
            .accessibilityHidden(true)
        }
        let isOn = dosha == selected
        Button {
          selected = dosha
          focus = nil
          depth = 0
          card = 0
        } label: {
          Text(dosha.name)
            .font(.manrope(16, .medium, relativeTo: .callout))
            .foregroundStyle(dosha.softInk)
            .opacity(isOn ? 1 : 0.55)
            .overlay(alignment: .bottom) {
              Line()
                .stroke(style: StrokeStyle(lineWidth: isOn ? 1 : 0.8, dash: isOn ? [] : [1.5, 2.5]))
                .frame(height: 1)
                .offset(y: 3)
                .foregroundStyle(dosha.softInk.opacity(isOn ? 0.6 : 0.45))
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
      }
    }
    .frame(maxWidth: .infinity)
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

  /// One card: a short headline and two or three lines, in a soft wash of the dosha's colour.
  private func storyCard(_ item: Card) -> some View {
    let profile = selected.profile
    return VStack(alignment: .leading, spacing: 14) {
      Eyebrow(item.title, color: selected.deepColor)
      switch item {
      case .who:
        cardLine("\(selected.name) is made of \(selected.elements.lowercased()), the energy of \(selected.tagline.lowercased()).")
        FlowLayout(spacing: 6) {
          ForEach(profile.qualities, id: \.self) { quality in
            QualityChip(quality: quality, dosha: selected)
          }
        }
      case .feel:
        if let body = profile.body.first { cardPoint("In your body", body) }
        if let mind = profile.mind.first { cardPoint("In your mind", mind) }
      case .balance:
        cardLine(profile.balanceWith)
        cardPoint("Your time", timeOfDay.replacingOccurrences(of: "In the day, ", with: ""))
        Spacer(minLength: 0)
        HStack {
          Spacer()
          Button { onExplore(selected) } label: {
            HStack(spacing: 8) {
              Text("Explore \(selected.name) in full")
              Image(systemName: "arrow.right").font(.system(size: 14, weight: .light))
            }
            .font(.fraunces(17, .italic, relativeTo: .callout))
            .foregroundStyle(selected.deepColor)
            .contentShape(.rect)
          }
          .buttonStyle(.plain)
        }
      }
      Spacer(minLength: 0)
    }
    .padding(22)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .background(selected.tint(0.12), in: .rect(cornerRadius: 20, style: .continuous))
  }

  private func cardLine(_ text: String) -> some View {
    Text(text)
      .font(.fraunces(19, relativeTo: .title3))
      .foregroundStyle(bodyInk)
      .lineSpacing(5)
      .fixedSize(horizontal: false, vertical: true)
  }

  private func cardPoint(_ label: String, _ text: String) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(label)
        .font(.fraunces(14, .italic, relativeTo: .footnote))
        .foregroundStyle(selected.deepColor.opacity(0.8))
      Text(text.hasSuffix(".") ? text : text + ".")
        .font(.manrope(16, relativeTo: .body))
        .foregroundStyle(bodyInk)
        .lineSpacing(4)
        .fixedSize(horizontal: false, vertical: true)
    }
  }

  private func layerCard(_ facet: Facet) -> some View {
    let all = layers(facet)
    return VStack(alignment: .leading, spacing: 14) {
      HStack {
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
        MoreChevron {
          withAnimation(.easeInOut(duration: 0.5)) { depth += 1 }
        }
        .padding(.top, -8)
      } else {
        // The way onward, resting at the right of the card like every quiet button.
        HStack {
          Spacer()
          Button {
            onExplore(selected)
          } label: {
            HStack(spacing: 8) {
              Text("Explore \(selected.name) in full")
              Image(systemName: "arrow.right").font(.system(size: 14, weight: .light))
            }
            .font(.fraunces(18, .italic, relativeTo: .callout))
            .foregroundStyle(selected.deepColor)
            .contentShape(.rect)
          }
          .buttonStyle(.plain)
        }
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
