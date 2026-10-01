import SwiftUI

/// The welcome screen introducing the three doshas and the evaluation.
struct HomeView: View {
  var onBegin: () -> Void
  @Environment(ConstitutionStore.self) private var store

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        Eyebrow("Dosha Evaluation")
        Text("Discover\nyour Dosha")
          .font(.fraunces(46, relativeTo: .largeTitle))
          .foregroundStyle(Palette.sage)
          .lineSpacing(-4)
        Text("Evaluate patterns in your body, mind and daily rhythms to identify your unique constitution.")
          .font(.manrope(19, relativeTo: .title3))
          .foregroundStyle(Palette.ink.opacity(0.85))
          .lineSpacing(4)

        DoshaTrio()
          .frame(maxWidth: .infinity)
          .padding(.vertical, 8)

        note

        if let latest = store.latest {
          latestResult(latest)
        }
      }
      .padding(.horizontal, 28)
      .padding(.top, 12)
      .padding(.bottom, 24)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(Palette.cream.ignoresSafeArea())
    .safeAreaInset(edge: .bottom) {
      HStack {
        Spacer()
        Button(action: onBegin) {
          HStack(spacing: 10) {
            Text(store.latest == nil ? "Begin" : "Retake")
            Image(systemName: "arrow.right")
          }
        }
        .buttonStyle(SoftButtonStyle())
      }
      .padding(.horizontal, 28)
      .padding(.bottom, 8)
    }
    .toolbarVisibility(.hidden, for: .navigationBar)
  }

  private var note: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("Know your body. Balance your life.")
        .font(.fraunces(18, .italic, relativeTo: .headline))
        .foregroundStyle(Palette.ink)
      Text("In Ayurveda, every person is a unique blend of three energies, or doshas. We all have all three; the key is learning which lead in you, and how to keep them in balance.")
        .font(.manrope(15, relativeTo: .subheadline))
        .foregroundStyle(Palette.softInk)
        .lineSpacing(3)
      Text("14 gentle questions · about 3 minutes")
        .font(.manrope(13, .semibold, relativeTo: .footnote))
        .foregroundStyle(Palette.sage)
        .padding(.top, 4)
    }
    .padding(20)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(Palette.parchment, in: .rect(cornerRadius: 20, style: .continuous))
  }

  private func latestResult(_ constitution: Constitution) -> some View {
    NavigationLink(value: Route.result(constitution)) {
      HStack(spacing: 16) {
        HStack(spacing: -10) {
          ForEach(constitution.dominant) { dosha in
            Image(systemName: dosha.symbol)
              .font(.system(size: 18, weight: .light))
              .foregroundStyle(dosha.deepColor)
              .frame(width: 44, height: 44)
              .background(dosha.color.opacity(0.3), in: .circle)
              .overlay(Circle().strokeBorder(Palette.cream, lineWidth: 2))
          }
        }
        VStack(alignment: .leading, spacing: 2) {
          Eyebrow("Your Constitution")
          Text(constitution.title)
            .font(.fraunces(22, .medium, relativeTo: .title3))
            .foregroundStyle(Palette.ink)
          Text(constitution.date, format: .dateTime.month().day().year())
            .font(.manrope(13, relativeTo: .footnote))
            .foregroundStyle(Palette.softInk)
        }
        Spacer()
        Image(systemName: "chevron.right")
          .font(.system(size: 14, weight: .semibold))
          .foregroundStyle(Palette.softInk)
      }
      .padding(16)
      .background {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
          .strokeBorder(Palette.line, lineWidth: 1)
      }
      .contentShape(.rect(cornerRadius: 20))
    }
    .buttonStyle(.plain)
  }
}
