import SwiftUI

/// A gentle introduction to what the doshas are, leading into each dosha's detail.
struct DoshaPrimerView: View {
  /// Shown as a sheet it offers Done; as a tab it doesn't.
  var showsDone = true

  @Environment(\.dismiss) private var dismiss

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(alignment: .leading, spacing: 22) {
          Eyebrow("The Three Doshas")
          Text("What is a dosha?")
            .font(.fraunces(36, .medium, relativeTo: .largeTitle))
            .foregroundStyle(Palette.accent)
          Text("Ayurveda sees all of nature as five elements: ether, air, fire, water and earth. In us, they combine into three energies, or doshas, that shape how we look, think and feel.")
            .font(.manrope(16, relativeTo: .body))
            .foregroundStyle(Palette.ink.opacity(0.85))
            .lineSpacing(4)
          Text("We all have all three. The blend you’re born with is your *prakriti*, your natural constitution.")
            .font(.fraunces(17, .italic, relativeTo: .body))
            .foregroundStyle(Palette.softInk)
            .lineSpacing(3)

          VStack(spacing: 12) {
            ForEach(Dosha.allCases) { dosha in
              NavigationLink(value: dosha) {
                DoshaRow(dosha: dosha)
              }
              .buttonStyle(.plain)
            }
          }
          .padding(.top, 4)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
      }
      .background(Palette.cream.ignoresSafeArea())
      .navigationDestination(for: Dosha.self) { dosha in
        DoshaDetailView(dosha: dosha, showsDone: false)
      }
      .toolbar {
        if showsDone {
          ToolbarItem(placement: .topBarTrailing) {
            SoftDoneButton { dismiss() }
          }
          .sharedBackgroundVisibility(.hidden)
        }
      }
    }
  }
}

/// A compact, tappable introduction to one dosha.
private struct DoshaRow: View {
  var dosha: Dosha

  var body: some View {
    HStack(spacing: 16) {
      Image(systemName: dosha.symbol)
        .font(.system(size: 20, weight: .light))
        .foregroundStyle(dosha.deepColor)
        .frame(width: 48, height: 48)
        .background(dosha.tint(0.25), in: .circle)
      VStack(alignment: .leading, spacing: 2) {
        Text(dosha.name)
          .font(.fraunces(20, .medium, relativeTo: .title3))
          .foregroundStyle(Palette.accent)
        Text("\(dosha.elements) · \(dosha.tagline)")
          .font(.manrope(13, relativeTo: .footnote))
          .foregroundStyle(Palette.softInk)
      }
      Spacer()
      Image(systemName: "chevron.right")
        .font(.system(size: 13, weight: .semibold))
        .foregroundStyle(Palette.softInk)
    }
    .padding(14)
    .background(dosha.tint(0.08), in: .rect(cornerRadius: 18, style: .continuous))
    .contentShape(.rect(cornerRadius: 18))
  }
}
