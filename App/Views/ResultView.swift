import SwiftUI

/// Reveals the user's constitution and teaches the qualities of each dosha.
struct ResultView: View {
  var constitution: Constitution
  var onRetake: () -> Void

  @State private var focus: Dosha
  @State private var hasAppeared = false
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  init(constitution: Constitution, onRetake: @escaping () -> Void) {
    self.constitution = constitution
    self.onRetake = onRetake
    _focus = State(initialValue: constitution.ranked.first ?? .vata)
  }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 28) {
        reveal
        ConstitutionBreakdown(constitution: constitution, isRevealed: hasAppeared)
        balanceNote
        explore
        DoshaProfileView(dosha: focus)
          .id(focus)
          .transition(.opacity)
        disclaimer
        Button(action: onRetake) {
          HStack(spacing: 10) {
            Image(systemName: "arrow.counterclockwise")
            Text("Retake Evaluation")
          }
          .frame(maxWidth: .infinity)
        }
        .buttonStyle(SoftButtonStyle())
      }
      .padding(.horizontal, 24)
      .padding(.bottom, 32)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(Palette.cream.ignoresSafeArea())
    .navigationBarTitleDisplayMode(.inline)
    .toolbarBackground(Palette.cream, for: .navigationBar)
    .toolbarVisibility(.visible, for: .navigationBar)
    .onAppear {
      withAnimation(reduceMotion ? .default : .smooth(duration: 1.2).delay(0.2)) {
        hasAppeared = true
      }
    }
  }

  private var reveal: some View {
    VStack(spacing: 18) {
      ZStack(alignment: .bottom) {
        NestedArches(count: 8, spacing: 9)
          .stroke((constitution.dominant.first ?? .vata).deepColor.opacity(0.14), lineWidth: 1)
          .frame(width: 260, height: 170)
        HStack(alignment: .bottom, spacing: 12) {
          ForEach(Array(constitution.dominant.enumerated()), id: \.element) { offset, dosha in
            DoshaEmblem(dosha: dosha, size: constitution.dominant.count > 1 ? 70 : 96)
              .opacity(hasAppeared ? 1 : 0)
              .offset(y: hasAppeared || reduceMotion ? 0 : 16)
              .animation(.smooth(duration: 0.9).delay(0.15 * Double(offset)), value: hasAppeared)
          }
        }
      }
      .frame(maxWidth: .infinity)
      .padding(.top, 8)

      VStack(spacing: 10) {
        Eyebrow("Your Constitution")
        Text(constitution.title)
          .font(.fraunces(46, .medium, relativeTo: .largeTitle))
          .foregroundStyle(Palette.ink)
          .multilineTextAlignment(.center)
          .minimumScaleFactor(0.7)
        Text(constitution.subtitle)
          .font(.manrope(17, relativeTo: .body))
          .foregroundStyle(Palette.softInk)
          .multilineTextAlignment(.center)
          .lineSpacing(3)
          .fixedSize(horizontal: false, vertical: true)
      }
      .frame(maxWidth: .infinity)
      .accessibilityElement(children: .combine)
      .accessibilityAddTraits(.isHeader)
    }
  }

  private var balanceNote: some View {
    HStack(alignment: .top, spacing: 14) {
      Image(systemName: "heart")
        .font(.system(size: 18, weight: .light))
        .foregroundStyle(Palette.sage)
        .accessibilityHidden(true)
      Text("We all have all three doshas. Your constitution, or *prakriti*, is the blend you were born with. The key is to keep it in balance.")
        .font(.fraunces(17, .italic, relativeTo: .body))
        .foregroundStyle(Palette.ink.opacity(0.85))
        .lineSpacing(3)
    }
    .padding(20)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(Palette.parchment, in: .rect(cornerRadius: 20, style: .continuous))
  }

  private var explore: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text("Explore the doshas")
        .font(.fraunces(24, .medium, relativeTo: .title2))
        .foregroundStyle(Palette.ink)
        .accessibilityAddTraits(.isHeader)
      Picker("Dosha", selection: $focus.animation(.smooth)) {
        ForEach(constitution.ranked) { dosha in
          Text(dosha.name).tag(dosha)
        }
      }
      .pickerStyle(.segmented)
    }
  }

  private var disclaimer: some View {
    Text("Prana is for education and self-reflection. It isn’t a medical diagnosis; for personal guidance, consult a qualified Ayurvedic practitioner or your doctor.")
      .font(.manrope(12, relativeTo: .caption))
      .foregroundStyle(Palette.softInk)
      .lineSpacing(2)
  }
}
