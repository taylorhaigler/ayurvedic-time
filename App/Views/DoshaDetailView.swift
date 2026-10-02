import SwiftUI

/// The deeper layer of learning about a single dosha: its qualities, expression and balancing rituals.
struct DoshaDetailView: View {
  var dosha: Dosha
  /// Shown when this view is the root of a sheet, rather than pushed within one.
  var showsDone = true

  @Environment(\.dismiss) private var dismiss

  var body: some View {
    ScrollView {
      content
        .padding(.horizontal, 24)
        .padding(.bottom, 32)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(Palette.cream.ignoresSafeArea())
    .navigationTitle(dosha.name)
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      if showsDone {
        ToolbarItem(placement: .confirmationAction) {
          Button("Done", systemImage: "checkmark") { dismiss() }
        }
      }
    }
  }

  private var content: some View {
    let profile = dosha.profile
    return VStack(alignment: .leading, spacing: 26) {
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

      section("Qualities", subtitle: "Gunas") {
        VStack(alignment: .leading, spacing: 8) {
          FlowLayout(spacing: 8) {
            ForEach(profile.qualities, id: \.self) { quality in
              QualityChip(quality: quality, dosha: dosha)
            }
          }
          Text("Tap a quality to see what it means.")
            .font(.manrope(12, relativeTo: .caption))
            .foregroundStyle(Palette.softInk)
        }
      }
      section("In the body") {
        bullets(profile.body)
      }
      section("In the mind") {
        bullets(profile.mind)
      }
      section("Gifts") {
        chips(profile.strengths)
      }
      section("When out of balance") {
        bullets(profile.imbalance)
      }

      VStack(alignment: .leading, spacing: 8) {
        Eyebrow("Balance With", color: dosha.deepColor)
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

      section("Rituals for balance", subtitle: "Daily practices") {
        VStack(alignment: .leading, spacing: 18) {
          ForEach(profile.rituals) { ritual in
            RitualRow(ritual: ritual, dosha: dosha)
          }
        }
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
