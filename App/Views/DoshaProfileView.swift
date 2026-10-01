import SwiftUI

/// Educational detail about a single dosha: its qualities, expression and balancing rituals.
struct DoshaProfileView: View {
  var dosha: Dosha

  var body: some View {
    let profile = dosha.profile
    VStack(alignment: .leading, spacing: 26) {
      HStack(alignment: .center, spacing: 16) {
        DoshaEmblem(dosha: dosha, size: 54)
        VStack(alignment: .leading, spacing: 4) {
          Eyebrow(dosha.elements, color: dosha.deepColor)
          Text("Mostly \(dosha.name)")
            .font(.fraunces(28, .medium, relativeTo: .title))
            .foregroundStyle(Palette.ink)
          Text(dosha.tagline)
            .font(.manrope(14, .medium, relativeTo: .subheadline))
            .foregroundStyle(Palette.softInk)
        }
      }

      Text(profile.summary)
        .font(.manrope(16, relativeTo: .body))
        .foregroundStyle(Palette.ink.opacity(0.85))
        .lineSpacing(4)

      section("Qualities", subtitle: "Gunas") {
        chips(profile.qualities)
      }
      section("In the body") {
        bullets(profile.body)
      }
      section("In the mind") {
        bullets(profile.mind)
      }
      section("Your gifts") {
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
      .background(dosha.color.opacity(0.14), in: .rect(cornerRadius: 20, style: .continuous))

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
          .foregroundStyle(Palette.ink)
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
          .background(dosha.color.opacity(0.16), in: .capsule)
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
