import SwiftUI

/// The deeper layer of learning about a single dosha: its qualities, expression and balancing rituals.
struct DoshaDetailView: View {
  var dosha: Dosha
  /// Shown when this view is the root of a sheet, rather than pushed within one.
  var showsDone = true

  @Environment(\.dismiss) private var dismiss
  /// Opens the Āyurvedic clock on Today, when the app offers it.
  @Environment(\.openAyurvedicClock) private var openClock
  /// The deeper sections the reader has unfolded; the page opens on the essence alone.
  @State private var openSections: Set<String> = []
  /// Whether the optional practices beneath "Explore what feels…" have been asked for.
  @State private var showsPractices = false
  /// "Learn about all three doshas", opened from the foot of the page.
  @State private var isShowingPrimer = false

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 0) {
        content
        // The way out to all three, unless this page was opened from there already.
        if showsDone {
          Button { isShowingPrimer = true } label: {
            HStack(spacing: 8) {
              DoshaGlyph()
              Text("Learn about all three doshas")
                .font(.manrope(16, .medium, relativeTo: .callout))
                .foregroundStyle(Palette.accent)
                .dottedUnderline(Palette.accent.opacity(0.45))
            }
            .contentShape(.rect)
          }
          .buttonStyle(.plain)
          .tapTarget()
          .frame(maxWidth: .infinity)
          .padding(.top, 48)
        }
      }
        .padding(.horizontal, 28)
        .padding(.bottom, 32)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .defaultScrollAnchor(.top)
    .background(TodaySky(obstacles: []))
    .sheet(isPresented: $isShowingPrimer) { DoshaPrimerView() }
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
      // The essence: who this dosha is and its qualities.
      VStack(alignment: .leading, spacing: 26) {
      VStack(spacing: 10) {
        DoshaEmblem(dosha: dosha, size: 80, twinkles: true, isAlive: true)
        Eyebrow(dosha.elements, color: dosha.deepColor)
        Text(dosha.name)
          .font(.fraunces(40, .medium, relativeTo: .largeTitle))
          .headlineInk()
        Text(dosha.tagline)
          .font(.manrope(15, .medium, relativeTo: .subheadline))
          .foregroundStyle(Palette.softInk)
      }
      .frame(maxWidth: .infinity)
      .padding(.top, 8)
      .accessibilityElement(children: .combine)

      // The same five chapters as the lotus, in the same order, told in full.
      plainChapter(DoshaChapter.essence.title) {
        Text(profile.summary)
          .font(.manrope(16, relativeTo: .body))
          .foregroundStyle(Palette.ink.opacity(0.85))
          .lineSpacing(4)
        VStack(alignment: .leading, spacing: 10) {
          Eyebrow("Its gifts")
          FlowLayout(spacing: 8) {
            ForEach(profile.gifts, id: \.self) { gift in
              QualityChip(quality: gift, dosha: dosha)
            }
          }
        }
        .padding(.top, 4)
      }

      plainChapter(DoshaChapter.qualities.title) {
        FlowLayout(spacing: 8) {
          ForEach(profile.qualities, id: \.self) { quality in
            QualityChip(quality: quality, dosha: dosha)
          }
        }
        Text("Āyurveda describes everything through pairs of opposites, like warm and cool or light and heavy. Things that share a quality are said to strengthen it, and their opposites to soften it.")
          .font(.manrope(15, relativeTo: .subheadline))
          .foregroundStyle(Palette.softInk)
          .lineSpacing(4)
      }

      }

      // Chapters that unfold, each a faint thread of sections that open in place.
      VStack(alignment: .leading, spacing: 34) {
        chapter(DoshaChapter.bodyMind.title) {
          unfolding("In the body") { bullets(profile.body) }
          unfolding("In the mind") { bullets(profile.mind) }
        }
        chapter(DoshaChapter.rhythms.title) {
          unfolding("In the day") {
            VStack(alignment: .leading, spacing: 12) {
              prose(dosha.timeOfDay)
              if let openClock {
                Button {
                  dismiss()
                  openClock()
                } label: {
                  Label("View the Āyurvedic clock", systemImage: "arrow.right")
                    .labelStyle(TrailingIconLabelStyle())
                    .font(.manrope(16, .medium, relativeTo: .callout))
                    .foregroundStyle(dosha.deepColor)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .tapTarget()
              }
            }
          }
          unfolding("In the year") { prose(profile.season) }
          unfolding("Across a lifetime") { prose(dosha.lifeStage) }
        }
        chapter(DoshaChapter.balance.title) {
          // Notice: the qualities Āyurveda describes, to recognise or not.
          unfolding("When \(dosha.name) feels heightened") {
            VStack(alignment: .leading, spacing: 12) {
              Text("You might notice qualities such as:")
                .font(.manrope(15, relativeTo: .subheadline))
                .foregroundStyle(Palette.softInk)
              bullets(profile.heightened)
            }
          }
          // Explore: how Āyurveda traditionally approaches balance, and the practices, if wanted.
          unfolding("Explore what feels \(profile.balancing)") {
            VStack(alignment: .leading, spacing: 18) {
              Text(profile.balanceIntro)
                .font(.manrope(16, relativeTo: .body))
                .foregroundStyle(Palette.ink.opacity(0.85))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
              .padding(18)
              .frame(maxWidth: .infinity, alignment: .leading)
              .background(dosha.tint(0.1), in: .rect(cornerRadius: 20, style: .continuous))

              if showsPractices {
                VStack(alignment: .leading, spacing: 22) {
                  ForEach(Ritual.Moment.allCases, id: \.self) { moment in
                    let kept = profile.rituals.filter { $0.moment == moment }
                    if !kept.isEmpty {
                      VStack(alignment: .leading, spacing: 14) {
                        Eyebrow(moment.title, color: dosha.deepColor)
                        ForEach(kept) { ritual in
                          RitualRow(ritual: ritual, dosha: dosha)
                        }
                      }
                    }
                  }
                }
                .transition(.opacity.combined(with: .offset(y: -6)))
              } else {
                Button {
                  withAnimation(.easeInOut(duration: 0.5)) { showsPractices = true }
                } label: {
                  Label("Explore \(profile.balancing) practices", systemImage: "arrow.right")
                    .labelStyle(TrailingIconLabelStyle())
                    .font(.manrope(16, .medium, relativeTo: .callout))
                    .foregroundStyle(dosha.deepColor)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .tapTarget()
              }
            }
          }
        }
      }
      .padding(.top, 6)
    }
  }

  /// A chapter told straight through, with no sections to unfold: a gold eyebrow and its words.
  private func plainChapter(_ title: String, @ViewBuilder content: () -> some View) -> some View {
    VStack(alignment: .leading, spacing: 14) {
      Eyebrow(title)
      content()
    }
  }

  private func prose(_ text: String) -> some View {
    Text(text)
      .font(.manrope(16, relativeTo: .body))
      .foregroundStyle(Palette.ink.opacity(0.85))
      .lineSpacing(4)
      .fixedSize(horizontal: false, vertical: true)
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
        withAnimation(.easeInOut(duration: 0.5)) {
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
          .font(.manrope(17, isOpen ? .semibold : .medium, relativeTo: .body))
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
      .tapTarget()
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

/// Lets deeper pages, even inside sheets, open the Āyurvedic clock on Today.
extension EnvironmentValues {
  @Entry var openAyurvedicClock: (() -> Void)? = nil
  /// Takes the person to Today, from wherever they are.
  @Entry var openToday: (() -> Void)? = nil
  /// Takes the person to Reflections, where their check-ins gather.
  @Entry var openReflections: (() -> Void)? = nil
}

/// The person's own doshas in full: one page at a time, with a quiet switch between them when
/// there's more than one, like the dosha switch on the clock.
struct YourDoshasView: View {
  var doshas: [Dosha]
  @State private var selected: Dosha?

  var body: some View {
    let shown = selected ?? doshas.first ?? .vata
    NavigationStack {
      DoshaDetailView(dosha: shown)
        .id(shown)
        .transition(.opacity)
        .toolbar {
          if doshas.count > 1 {
            ToolbarItem(placement: .principal) {
              HStack(spacing: 10) {
                ForEach(Array(doshas.enumerated()), id: \.element) { index, dosha in
                  if index > 0 {
                    Text("·").foregroundStyle(Palette.softInk).accessibilityHidden(true)
                  }
                  let isOn = dosha == shown
                  Button {
                    withAnimation(.easeInOut(duration: 0.4)) { selected = dosha }
                  } label: {
                    Text(dosha.name)
                      .font(.manrope(16, .medium, relativeTo: .callout))
                      .foregroundStyle(dosha.softInk)
                      .overlay(alignment: .bottom) {
                        Line()
                          .stroke(style: StrokeStyle(lineWidth: isOn ? 1 : 0.8, dash: isOn ? [] : [1.5, 2.5]))
                          .frame(height: 1)
                          .offset(y: 3)
                          .foregroundStyle(dosha.softInk.opacity(0.6))
                      }
                  }
                  .buttonStyle(.plain)
                  .accessibilityAddTraits(isOn ? .isSelected : [])
                }
              }
            }
            .sharedBackgroundVisibility(.hidden)
          }
        }
    }
  }
}
