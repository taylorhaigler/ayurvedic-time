import SwiftUI

/// The result explored as a lotus: each petal is one facet of the dosha, closed until tapped.
/// An opened petal shows a single line first, then reveals more, layer by layer, as the person
/// chooses to go deeper. Nothing is shown as a list up front; there is always something left to open.
struct DoshaLotus: View {
  /// The leading doshas, strongest first.
  var doshas: [Dosha]
  var onExplore: (Dosha) -> Void

  @State private var selected: Dosha
  @State private var focus: Facet?
  /// Lets the open petal grow into the dosha's full page.
  var transitionSpace: Namespace.ID?
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  init(doshas: [Dosha], transitionSpace: Namespace.ID? = nil, onExplore: @escaping (Dosha) -> Void) {
    self.doshas = doshas
    self.transitionSpace = transitionSpace
    self.onExplore = onExplore
    _selected = State(initialValue: doshas.first ?? .vata)
  }

  /// The five chapters, one per petal, from the core outward, the same as on the dosha's full page.
  typealias Facet = DoshaChapter

  /// Where a chapter's petal sits on the flower.
  private func petalShape(_ facet: Facet) -> LotusShape.Petal {
    switch facet {
    case .essence: .center
    // LotusShape's "leading" petals are drawn on the right, so the left-hand facets take "trailing".
    case .qualities: .risingTrailing
    case .bodyMind: .risingLeading
    case .rhythms: .lowTrailing
    case .balance: .lowLeading
    }
  }

  /// Where a petal's label sits around the lotus, in unit coordinates of its frame.
  private func labelPosition(_ facet: Facet) -> UnitPoint {
    switch facet {
    case .essence: UnitPoint(x: 0.5, y: -0.1)
    case .qualities: UnitPoint(x: 0.1, y: 0.0)
    case .bodyMind: UnitPoint(x: 0.9, y: 0.0)
    case .rhythms: UnitPoint(x: 0.0, y: 0.52)
    case .balance: UnitPoint(x: 1.0, y: 0.52)
    }
  }

  /// A short line introducing what a petal holds.
  private func intro(_ facet: Facet) -> String {
    let name = selected.name
    switch facet {
    case .essence: return "The heart of \(name): what it is made of, and what it moves."
    case .qualities: return "Qualities describe how \(name) feels, the way you might describe the weather."
    case .bodyMind: return "How \(name) is often described in the body and the mind."
    case .rhythms: return "When \(name) is traditionally strongest, through the day and the year."
    case .balance: return "How Āyurveda traditionally explores balance for \(name)."
    }
  }

  var body: some View {
    VStack(spacing: 18) {
      if doshas.count > 1 {
        doshaPicker
      }
      lotus
        .frame(width: 252, height: 168)
        .padding(.top, 26)
        .padding(.horizontal, 44)
        .frame(maxWidth: .infinity)
      // A quiet hint beneath the flower, read once you've seen what to tap.
      if focus == nil {
        Text("Tap a petal")
          .font(.fraunces(14, .italic, relativeTo: .footnote))
          .foregroundStyle(Palette.softInk)
          .frame(maxWidth: .infinity)
          .padding(.top, 6)
          .transition(.opacity)
      }

      if let focus {
        layerCard(focus)
          .padding(.top, 14)
          .id("\(selected)-\(focus)")
          .transition(.opacity)
      }
    }
    .animation(.easeInOut(duration: 0.5), value: focus)
    .animation(.easeInOut(duration: 0.5), value: selected)
  }

  // MARK: Lotus

  private var lotus: some View {
    ZStack {
      // Drawn back to front so the centre petal sits on top and receives its own taps.
      ForEach([Facet.rhythms, .balance, .qualities, .bodyMind, .essence], id: \.self) { facet in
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
            .font(.manrope(12, .bold, relativeTo: .caption2))
            .tracking(1.2)
            .foregroundStyle(focus == facet ? selected.deepColor : Palette.softInk.opacity(0.7))
            .fixedSize()
            .position(x: proxy.size.width * labelPosition(facet).x, y: proxy.size.height * labelPosition(facet).y)
            .allowsHitTesting(false)
        }
      }
    }
  }

  private func petal(_ facet: Facet) -> some View {
    // Only one petal is open at a time.
    let isOpen = focus == facet
    let isFocused = isOpen
    let shape = LotusShape(petals: [petalShape(facet)])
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
        } label: {
          Text(dosha.name)
            .font(.manrope(16, .medium, relativeTo: .callout))
            .foregroundStyle(dosha.softInk)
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
        .tapTarget()
        .accessibilityAddTraits(isOn ? .isSelected : [])
      }
    }
    .frame(maxWidth: .infinity)
  }

  // MARK: The petal card

  /// One short note on a petal's thread: an optional label, a line, or a row of qualities.
  private struct Note {
    var label: String?
    var text: String?
    var pills: [DoshaProfile.Quality] = []
  }

  /// A first look only: one or two short notes per chapter. The lists, gifts and practices wait on
  /// the dosha's full page.
  private func notes(_ facet: Facet) -> [Note] {
    let profile = selected.profile
    switch facet {
    case .essence:
      return [
        Note(text: "\(selected.name) is made of \(selected.elements.lowercased()), the energy of \(selected.tagline.lowercased())."),
        Note(text: selected.role),
      ]
    case .qualities:
      return [
        Note(pills: profile.qualities),
        Note(text: "Āyurveda describes everything through pairs of opposites, like warm and cool or light and heavy."),
      ]
    case .bodyMind:
      return [
        Note(label: "In the body", text: profile.body.first.map { $0 + "." }),
        Note(label: "In the mind", text: profile.mind.first.map { $0 + "." }),
      ]
    case .rhythms:
      return [
        Note(label: "In the day", text: selected.timeOfDay),
        Note(label: "In the year", text: profile.season),
      ]
    case .balance:
      let noticed = profile.heightened.prefix(2).map { $0.lowercased() }.joined(separator: " or ")
      return [
        Note(label: "When \(selected.name) feels heightened", text: "You might notice \(noticed)."),
        Note(label: "Explore what feels \(profile.balancing)", text: profile.balanceIntro),
      ]
    }
  }

  /// One warm ink for all of a card's text, drawn from the dosha's own colour so the card reads as one piece.
  private var bodyInk: Color { selected.deepColor.mix(with: Palette.ink, by: 0.45) }

  private func layerCard(_ facet: Facet) -> some View {
    VStack(alignment: .leading, spacing: 14) {
      Text(facet.title)
        .font(.fraunces(22, .medium, relativeTo: .title3))
        .foregroundStyle(selected.deepColor)

      Text(intro(facet))
        .font(.fraunces(17, .italic, relativeTo: .callout))
        .foregroundStyle(bodyInk.opacity(0.85))
        .lineSpacing(4)
        .fixedSize(horizontal: false, vertical: true)

      // The notes rest on a thin thread with a node for each, like the dosha's full page.
      VStack(alignment: .leading, spacing: 16) {
        ForEach(Array(notes(facet).enumerated()), id: \.offset) { _, note in
          noteView(note)
        }
      }
      .overlay(alignment: .topLeading) {
        Capsule()
          .fill(selected.deepColor.opacity(0.2))
          .frame(width: 1)
          .padding(.leading, 7.5)
          .padding(.vertical, 10)
      }

      // The way deeper, in the same voice as every other.
      Button { onExplore(selected) } label: {
        Label("Learn more", systemImage: "arrow.right")
          .labelStyle(TrailingIconLabelStyle())
          .font(.fraunces(17, .italic, relativeTo: .callout))
          .foregroundStyle(selected.deepColor)
          .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .tapTarget()
      .accessibilityLabel("Learn more about \(selected.name)")
      .padding(.top, 4)
    }
    .padding(.horizontal, 22)
    .padding(.vertical, 22)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(selected.tint(0.12), in: .rect(cornerRadius: 18, style: .continuous))
    .modifier(TransitionSource(id: selected, space: transitionSpace))
  }

  private func noteView(_ note: Note) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 14) {
      // A node on the thread, filled in the dosha's colour.
      Circle()
        .fill(selected.color.opacity(0.7))
        .overlay(Circle().stroke(selected.color, lineWidth: 1))
        .frame(width: 9, height: 9)
        .frame(width: 16)
        .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 5 }
      VStack(alignment: .leading, spacing: 6) {
        if let label = note.label {
          Text(label)
            .font(.fraunces(17, .italic, relativeTo: .callout))
            .foregroundStyle(selected.deepColor)
        }
        if let text = note.text, !text.isEmpty {
          Text(text)
            .font(.manrope(16, relativeTo: .body))
            .foregroundStyle(bodyInk)
            .lineSpacing(5)
            .fixedSize(horizontal: false, vertical: true)
        }
        if !note.pills.isEmpty {
          FlowLayout(spacing: 6) {
            ForEach(note.pills, id: \.self) { quality in
              QualityChip(quality: quality, dosha: selected)
            }
          }
        }
      }
    }
  }
}

/// Marks a view as where a zoom transition begins, when there's a namespace to share.
private struct TransitionSource: ViewModifier {
  var id: Dosha
  var space: Namespace.ID?

  func body(content: Content) -> some View {
    if let space {
      content.matchedTransitionSource(id: id, in: space)
    } else {
      content
    }
  }
}
