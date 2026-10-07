import SwiftUI

/// The deeper layer of learning about a single dosha: its qualities, expression and balancing rituals.
struct DoshaDetailView: View {
  var dosha: Dosha
  /// Shown when this view is the root of a sheet, rather than pushed within one.
  var showsDone = true

  @Environment(\.dismiss) private var dismiss
  /// The deeper sections the reader has unfolded; the page opens on the essence alone.
  @State private var openSections: Set<String> = []
  /// The visible height of the page, so the essence fills the first screen on its own.
  @State private var pageHeight: CGFloat = 0

  var body: some View {
    ScrollView {
      content
        .padding(.horizontal, 24)
        .padding(.bottom, 32)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { pageHeight = $0 }
    // Always open at the top, even as the first screen settles to its full height.
    .defaultScrollAnchor(.top)
    .defaultScrollAnchor(.top, for: .sizeChanges)
    .background(Palette.cream.ignoresSafeArea())
    .navigationTitle(dosha.name)
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      if showsDone {
        ToolbarItem(placement: .topBarTrailing) {
          SoftDoneButton { dismiss() }
        }
        .sharedBackgroundVisibility(.hidden)
      }
    }
  }

  private var content: some View {
    let profile = dosha.profile
    return VStack(alignment: .leading, spacing: 26) {
      // The essence: who this dosha is and its qualities, filling the first screen by itself.
      VStack(alignment: .leading, spacing: 26) {
      VStack(spacing: 10) {
        DoshaEmblem(dosha: dosha, size: 80, twinkles: true, isAlive: true)
        Eyebrow(dosha.elements, color: dosha.deepColor)
        Text(dosha.name)
          .font(.fraunces(40, .medium, relativeTo: .largeTitle))
          .foregroundStyle(Palette.accent)
        Text(dosha.tagline)
          .font(.manrope(15, .medium, relativeTo: .subheadline))
          .foregroundStyle(Palette.softInk)
      }
      .frame(maxWidth: .infinity)
      .padding(.top, 8)
      .accessibilityElement(children: .combine)

      Text(profile.summary)
        .font(.manrope(16, relativeTo: .body))
        .foregroundStyle(Palette.ink.opacity(0.85))
        .lineSpacing(4)

      section("Qualities") {
        VStack(alignment: .leading, spacing: 8) {
          FlowLayout(spacing: 8) {
            ForEach(profile.qualities, id: \.self) { quality in
              QualityChip(quality: quality, dosha: dosha)
            }
          }
        }
      }
      }
      .frame(minHeight: max(pageHeight + 16, 0), alignment: .top)

      // The rest waits beneath as quiet invitations, each unfolding in place when tapped.
      VStack(alignment: .leading, spacing: 22) {
        unfolding("In the body") { bullets(profile.body) }
        unfolding("In the mind") { bullets(profile.mind) }
        unfolding("Gifts") {
          FlowLayout(spacing: 8) {
            ForEach(profile.gifts, id: \.self) { gift in
              QualityChip(quality: gift, dosha: dosha)
            }
          }
        }
        unfolding("When out of balance") { bullets(profile.imbalance) }
        unfolding("Balance") {
          VStack(alignment: .leading, spacing: 8) {
            Text(profile.balanceWith)
              .font(.fraunces(20, .italic, relativeTo: .title3))
              .foregroundStyle(Palette.ink)
            Text(profile.season)
              .font(.manrope(14, relativeTo: .subheadline))
              .foregroundStyle(Palette.softInk)
              .lineSpacing(3)
          }
          .padding(20)
          .frame(maxWidth: .infinity, alignment: .leading)
          .background(dosha.tint(0.14), in: .rect(cornerRadius: 20, style: .continuous))
        }
        unfolding("Rituals for balance") {
          VStack(alignment: .leading, spacing: 18) {
            ForEach(profile.rituals) { ritual in
              RitualRow(ritual: ritual, dosha: dosha)
            }
          }
        }
      }
      .padding(.top, 4)
    }
  }

  /// A section folded behind an italic label on a dotted line, like "Today's discovery".
  private func unfolding(_ title: String, @ViewBuilder content: () -> some View) -> some View {
    let isOpen = openSections.contains(title)
    return VStack(alignment: .leading, spacing: 14) {
      Button {
        withAnimation(.easeInOut(duration: 0.45)) {
          if isOpen { openSections.remove(title) } else { openSections.insert(title) }
        }
      } label: {
        Text(title)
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
          .frame(maxWidth: .infinity, alignment: .leading)
          .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityAddTraits(.isHeader)
      .accessibilityHint(isOpen ? "Folds this section" : "Unfolds this section")
      if isOpen {
        content()
          .transition(.opacity.combined(with: .offset(y: -6)))
      }
    }
  }

  private func section(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> some View) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack(alignment: .firstTextBaseline, spacing: 8) {
        Text(title)
          .font(.fraunces(20, .medium, relativeTo: .title3))
          .foregroundStyle(Palette.accent)
        if let subtitle {
          Text(subtitle)
            .font(.fraunces(15, .italic, relativeTo: .subheadline))
            .foregroundStyle(Palette.softInk)
        }
      }
      .accessibilityElement(children: .combine)
      .accessibilityAddTraits(.isHeader)
      content()
    }
  }

  private func chips(_ items: [String]) -> some View {
    FlowLayout(spacing: 8) {
      ForEach(items, id: \.self) { item in
        Text(item)
          .font(.manrope(14, .semibold, relativeTo: .subheadline))
          .foregroundStyle(dosha.deepColor)
          .padding(.horizontal, 14)
          .padding(.vertical, 8)
          .background(dosha.tint(0.16), in: .capsule)
          .overlay(Capsule().strokeBorder(dosha.deepColor.opacity(0.2), lineWidth: 0.75))
      }
    }
  }

  private func bullets(_ items: [String]) -> some View {
    VStack(alignment: .leading, spacing: 10) {
      ForEach(items, id: \.self) { item in
        HStack(alignment: .firstTextBaseline, spacing: 12) {
          Image(systemName: "diamond.fill")
            .font(.system(size: 6))
            .foregroundStyle(dosha.color)
            .accessibilityHidden(true)
          Text(item)
            .font(.manrope(15, relativeTo: .subheadline))
            .foregroundStyle(Palette.ink.opacity(0.85))
            .lineSpacing(2)
        }
      }
    }
  }
}
