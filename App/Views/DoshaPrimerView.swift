import SwiftUI

/// A gentle introduction to what the doshas are, leading into each dosha's detail.
struct DoshaPrimerView: View {
  /// Shown as a sheet it offers Done; as a tab it doesn't.
  var showsDone = true

  @Environment(\.dismiss) private var dismiss
  @Namespace private var morph

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(alignment: .leading, spacing: 22) {
          Eyebrow("The Three Doshas")
          Text("What is a dosha?")
            .font(TodayType.phase)
            .headlineInk()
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
              .matchedTransitionSource(id: dosha, in: morph)
            }
          }
          .padding(.top, 4)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
      }
      .background(TodaySky(obstacles: []))
      .navigationDestination(for: Dosha.self) { dosha in
        DoshaDetailView(dosha: dosha, showsDone: false)
          // The card opens into its dosha's page.
          .navigationTransition(.zoom(sourceID: dosha, in: morph))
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
        // The name dotted like every link, so the whole card reads as something to open.
        Text(dosha.name)
          .font(.fraunces(20, .medium, relativeTo: .title3))
          .foregroundStyle(Palette.accent)
          .overlay(alignment: .bottom) {
            Line()
              .stroke(style: StrokeStyle(lineWidth: 0.8, dash: [1.5, 2.5]))
              .frame(height: 1)
              .offset(y: 3)
              .foregroundStyle(Palette.accent.opacity(0.4))
          }
        Text("\(dosha.elements) · \(dosha.tagline)")
          .font(.manrope(13, relativeTo: .footnote))
          .foregroundStyle(Palette.softInk)
      }
      Spacer(minLength: 0)
    }
    .padding(16)
    // A soft raised card in the dosha's tint, with a faint edge, inviting a tap.
    .background(dosha.tint(0.16), in: .rect(cornerRadius: 20, style: .continuous))
    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(dosha.deepColor.opacity(0.12), lineWidth: 0.75))
    .shadow(color: dosha.deepColor.opacity(0.08), radius: 10, y: 4)
    .contentShape(.rect(cornerRadius: 18))
  }
}
