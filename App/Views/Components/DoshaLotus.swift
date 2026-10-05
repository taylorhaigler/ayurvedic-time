import SwiftUI

/// The result explored as a lotus: each petal is one facet of the dosha, closed until tapped.
/// An opened petal shows a single line first, then reveals more, layer by layer, as the person
/// chooses to go deeper. Nothing is shown as a list up front; there is always something left to open.
struct DoshaLotus: View {
  /// The leading doshas, strongest first.
  var doshas: [Dosha]
  var onExplore: (Dosha) -> Void

  @State private var selected: Dosha
  @State private var opened: [Dosha: Set<Facet>] = [:]
  @State private var focus: Facet?
  @State private var depth = 0
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  init(doshas: [Dosha], onExplore: @escaping (Dosha) -> Void) {
    self.doshas = doshas
    self.onExplore = onExplore
    _selected = State(initialValue: doshas.first ?? .vata)
  }

  /// The five facets, one per petal, from the core outward.
  enum Facet: CaseIterable, Hashable {
    case essence, qualities, mind, body, balance

    var petal: LotusShape.Petal {
      switch self {
      case .essence: .center
      // LotusShape's "leading" petals are drawn on the right, so the left-hand facets take "trailing".
      case .qualities: .risingTrailing
      case .mind: .risingLeading
      case .body: .lowTrailing
      case .balance: .lowLeading
      }
    }

    var title: String {
      switch self {
      case .essence: "Essence"
      case .qualities: "Qualities"
      case .mind: "Mind"
      case .body: "Body"
      case .balance: "Balance"
      }
    }

    /// Where the petal's label sits around the lotus, in unit coordinates of its frame.
    var labelPosition: UnitPoint {
      switch self {
      case .essence: UnitPoint(x: 0.5, y: -0.1)
      case .qualities: UnitPoint(x: 0.1, y: 0.0)
      case .mind: UnitPoint(x: 0.9, y: 0.0)
      case .body: UnitPoint(x: 0.0, y: 0.52)
      case .balance: UnitPoint(x: 1.0, y: 0.52)
      }
    }
  }

  private var openedHere: Set<Facet> { opened[selected, default: []] }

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

      Text(openedHere.isEmpty ? "Tap a petal to begin." : "\(openedHere.count) of \(Facet.allCases.count) petals open")
        .font(.fraunces(15, .italic, relativeTo: .subheadline))
        .foregroundStyle(Palette.softInk)
        .contentTransition(.opacity)

      if let focus {
        layerCard(focus)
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
      ForEach([Facet.body, .balance, .qualities, .mind, .essence], id: \.self) { facet in
        petal(facet)
      }
    }
    .overlay {
      GeometryReader { proxy in
        ForEach(Facet.allCases, id: \.self) { facet in
          Text(facet.title.uppercased())
            .font(.manrope(10, .bold, relativeTo: .caption2))
            .tracking(1.2)
            .foregroundStyle(openedHere.contains(facet) ? selected.deepColor : Palette.softInk.opacity(0.7))
            .fixedSize()
            .position(x: proxy.size.width * facet.labelPosition.x, y: proxy.size.height * facet.labelPosition.y)
            .allowsHitTesting(false)
        }
      }
    }
  }

  private func petal(_ facet: Facet) -> some View {
    let isOpen = openedHere.contains(facet)
    let isFocused = focus == facet
    let shape = LotusShape(petals: [facet.petal])
    return shape
      .fill(isOpen ? selected.color.opacity(isFocused ? 0.95 : 0.7) : selected.tint(0.1))
      .overlay {
        shape.stroke(isOpen ? selected.deepColor.opacity(0.7) : Palette.softInk.opacity(0.35), lineWidth: isFocused ? 1.5 : 1)
      }
      .scaleEffect(isOpen ? 1 : 0.94, anchor: .bottom)
      .contentShape(shape)
      .onTapGesture { open(facet) }
      .accessibilityElement()
      .accessibilityLabel("\(facet.title) petal")
      .accessibilityHint(isOpen ? "Shows this facet again" : "Opens this facet of \(selected.name)")
      .accessibilityAddTraits(.isButton)
  }

  private func open(_ facet: Facet) {
    withAnimation(reduceMotion ? .easeInOut(duration: 0.3) : .easeOut(duration: 0.7)) {
      opened[selected, default: []].insert(facet)
      focus = facet
      depth = 0
    }
  }

  private var doshaPicker: some View {
    HStack(spacing: 8) {
      ForEach(doshas) { dosha in
        Button {
          selected = dosha
          focus = nil
          depth = 0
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
  }

  private func layers(_ facet: Facet) -> [Layer] {
    let profile = selected.profile
    let sentences = profile.summary.split(separator: ".").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    switch facet {
    case .essence:
      return [
        Layer(text: (sentences.first ?? profile.summary) + "."),
        Layer(text: sentences.dropFirst().map { $0 + "." }.joined(separator: " ")),
        Layer(text: "\(selected.name) is made of \(selected.elements.lowercased()): \(selected.tagline.lowercased())."),
      ]
    case .qualities:
      return [
        Layer(text: "Your nature is " + profile.qualities.prefix(3).map { $0.name.lowercased() }.joined(separator: ", ") + "."),
        Layer(items: profile.qualities.map { "\($0.name): \($0.meaning)" }),
        Layer(text: "Ayurveda describes everything through pairs of opposite qualities. Like increases like, and opposites bring balance."),
      ]
    case .mind:
      return [
        Layer(text: profile.mind.first.map { $0 + "." }),
        Layer(items: Array(profile.mind.dropFirst())),
        Layer(text: "Your gifts: " + profile.strengths.joined(separator: ", ").lowercased() + "."),
      ]
    case .body:
      return [
        Layer(text: profile.body.first.map { $0 + "." }),
        Layer(items: Array(profile.body.dropFirst())),
        Layer(text: profile.season),
      ]
    case .balance:
      return [
        Layer(text: profile.balanceWith),
        Layer(text: "When out of balance, you may notice:", items: profile.imbalance),
        Layer(text: "Small rituals that help:", items: profile.rituals.prefix(3).map { "\($0.name): \($0.detail)" }),
      ]
    }
  }

  private func layerCard(_ facet: Facet) -> some View {
    let all = layers(facet)
    return VStack(alignment: .leading, spacing: 14) {
      HStack {
        Text(facet.title)
          .font(.fraunces(20, .medium, relativeTo: .title3))
          .foregroundStyle(selected.deepColor)
        Spacer()
        // How deep this petal goes, and how far you've gone.
        HStack(spacing: 5) {
          ForEach(0..<all.count, id: \.self) { index in
            Circle()
              .fill(index <= depth ? selected.deepColor : selected.deepColor.opacity(0.2))
              .frame(width: 6, height: 6)
          }
        }
        .accessibilityElement()
        .accessibilityLabel("Layer \(depth + 1) of \(all.count)")
      }

      ForEach(0...min(depth, all.count - 1), id: \.self) { index in
        layerView(all[index], isNewest: index == depth)
          .transition(.opacity.combined(with: .offset(y: 6)))
      }

      if depth < all.count - 1 {
        Button {
          withAnimation(.easeInOut(duration: 0.6)) { depth += 1 }
        } label: {
          Label("Go deeper", systemImage: "chevron.down")
            .font(.manrope(14, .semibold, relativeTo: .subheadline))
            .foregroundStyle(Palette.accent)
            .frame(maxWidth: .infinity, minHeight: 36, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
      } else {
        Button {
          onExplore(selected)
        } label: {
          Label("Explore \(selected.name) in full", systemImage: "arrow.up.right")
            .font(.manrope(14, .semibold, relativeTo: .subheadline))
            .foregroundStyle(Palette.accent)
        }
        .buttonStyle(.plain)
      }
    }
    .padding(18)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(selected.tint(0.12), in: .rect(cornerRadius: 18, style: .continuous))
  }

  private func layerView(_ layer: Layer, isNewest: Bool) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      if let text = layer.text, !text.isEmpty {
        Text(text)
          .font(isNewest ? .fraunces(17, relativeTo: .body) : .manrope(14, relativeTo: .subheadline))
          .foregroundStyle(Palette.ink.opacity(isNewest ? 0.9 : 0.65))
          .fixedSize(horizontal: false, vertical: true)
      }
      ForEach(layer.items, id: \.self) { item in
        HStack(alignment: .firstTextBaseline, spacing: 8) {
          Circle()
            .fill(selected.deepColor.opacity(0.6))
            .frame(width: 4, height: 4)
            .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 1 }
          Text(item)
            .font(.manrope(14, relativeTo: .subheadline))
            .foregroundStyle(Palette.ink.opacity(isNewest ? 0.85 : 0.65))
            .fixedSize(horizontal: false, vertical: true)
        }
      }
    }
  }
}
