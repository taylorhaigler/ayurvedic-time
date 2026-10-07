import SwiftUI

/// The deeper layer of learning about a single dosha: its qualities, expression and balancing rituals.
struct DoshaDetailView: View {
  var dosha: Dosha
  /// Shown when this view is the root of a sheet, rather than pushed within one.
  var showsDone = true

  @Environment(\.dismiss) private var dismiss
  /// The deeper sections the reader has unfolded; the page opens on the essence alone.
  @State private var openSections: Set<String> = []

  var body: some View {
    ScrollViewReader { reader in
      ScrollView {
        content {
          // Opens the first section if none is open yet, then glides down to the chapters.
          withAnimation(.easeInOut(duration: 0.45)) {
            if openSections.isEmpty { openSections.insert("In the body") }
          }
          Task {
            try? await Task.sleep(for: .milliseconds(150))
            withAnimation(.easeInOut(duration: 0.7)) { reader.scrollTo("chapters", anchor: .top) }
          }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 32)
        .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
    .defaultScrollAnchor(.top)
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

  private func content(goDeeper: @escaping () -> Void) -> some View {
    let profile = dosha.profile
    return VStack(alignment: .leading, spacing: 26) {
      // The essence: who this dosha is and its qualities.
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

      // A quiet cue that there's more, gliding down to the chapters.
      Button(action: goDeeper) {
        HStack(spacing: 6) {
          Text("Go deeper")
            .font(.fraunces(16, .italic, relativeTo: .callout))
          Image(systemName: "chevron.down")
            .font(.system(size: 11, weight: .regular))
        }
        .foregroundStyle(Palette.accent.opacity(0.8))
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityHint("Moves to the sections below")
      }

      // Two short chapters, each a faint thread of sections that unfold in place.
      VStack(alignment: .leading, spacing: 34) {
        chapter("How it shows up") {
          unfolding("In the body") { bullets(profile.body) }
          unfolding("In the mind") { bullets(profile.mind) }
          unfolding("Gifts") {
            FlowLayout(spacing: 8) {
              ForEach(profile.gifts, id: \.self) { gift in
                QualityChip(quality: gift, dosha: dosha)
              }
            }
          }
        }
        chapter("Finding balance") {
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
      }
      .id("chapters")
      .padding(.top, 6)
    }
  }

  /// A chapter: a small gold eyebrow over its sections, strung on one faint thread like the
  /// Reflection timeline.
  private func chapter(_ title: String, @ViewBuilder content: () -> some View) -> some View {
    VStack(alignment: .leading, spacing: 16) {
      Eyebrow(title)
      VStack(alignment: .leading, spacing: 20) {
        content()
      }
      .overlay(alignment: .topLeading) {
        Capsule()
          .fill(LinearGradient(colors: [Palette.ink.opacity(0.12), Palette.ink.opacity(0.04)], startPoint: .top, endPoint: .bottom))
          .frame(width: 1)
          .padding(.leading, 7.5)
          .padding(.vertical, 12)
      }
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
        HStack(spacing: 14) {
          // A node on the thread: hollow until the section is opened, then filled in the dosha's colour.
          Circle()
            .fill(isOpen ? dosha.color.opacity(0.7) : Palette.cream)
            .overlay(Circle().stroke(isOpen ? dosha.color : Palette.ink.opacity(0.22), lineWidth: 1))
            .frame(width: 9, height: 9)
            .frame(width: 16)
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
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityAddTraits(.isHeader)
      .accessibilityHint(isOpen ? "Folds this section" : "Unfolds this section")
      if isOpen {
        content()
          .padding(.leading, 30)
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
