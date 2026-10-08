import SwiftUI

/// A shareable keepsake of a result: an arch whose bands show the blend of doshas,
/// styled like the evaluation's vignettes.
struct KeepsakeCard: View {
  var constitution: Constitution

  static let size = CGSize(width: 360, height: 460)
  private let arch = CGSize(width: 220, height: 250)
  /// Total thickness of the dosha bands within the arch.
  private let bandDepth: CGFloat = 66

  var body: some View {
    ZStack {
      Palette.cream
      PaperGrain(ink: Palette.accent, seed: 7)
      VStack(spacing: 16) {
        Text("PRANA · YOUR CONSTITUTION")
          .font(.manrope(11, .bold))
          .tracking(2)
          .foregroundStyle(Palette.accent)
        archArt
        VStack(spacing: 6) {
          Text(constitution.title)
            .font(.fraunces(34, .medium))
            .foregroundStyle(Palette.accent)
          Text(constitution.ranked.map { "\($0.name) \(Int((constitution.share(of: $0) * 100).rounded()))%" }.joined(separator: "  ·  "))
            .font(.manrope(12, .semibold))
            .foregroundStyle(Palette.softInk)
          Text("Know your body. Balance your life.")
            .font(.fraunces(13, .italic))
            .foregroundStyle(Palette.softInk)
            .padding(.top, 4)
        }
      }
      .padding(.vertical, 28)
    }
    .frame(width: Self.size.width, height: Self.size.height)
  }

  private var archArt: some View {
    ZStack(alignment: .bottom) {
      // Rainbow bands, outermost for the strongest dosha, each as wide as its share.
      ForEach(Array(bands.enumerated()), id: \.offset) { _, band in
        ArchShape()
          .fill(band.color)
          .frame(width: arch.width - band.inset * 2, height: arch.height - band.inset)
      }
      ArchShape()
        .fill(Palette.cream)
        .frame(width: arch.width - bandDepth * 2, height: arch.height - bandDepth)
      ArchShape()
        .stroke(Palette.accent.opacity(0.7), lineWidth: 0.8)
        .frame(width: arch.width + 14, height: arch.height + 7)
      ArchShape()
        .stroke(Palette.accent.opacity(0.4), lineWidth: 0.6)
        .frame(width: arch.width - bandDepth * 2 - 12, height: arch.height - bandDepth - 6)

      // Lotus, stars and moon at the heart of the arch.
      VStack(spacing: 10) {
        HStack(spacing: 18) {
          Image(systemName: "sparkle").font(.system(size: 9, weight: .light))
          LineMotifShape(motif: .crescent)
            .stroke(Palette.accent, lineWidth: 0.8)
            .frame(width: 18, height: 18)
          Image(systemName: "sparkle").font(.system(size: 9, weight: .light))
        }
        .foregroundStyle(Palette.accent)
        LotusShape()
          .stroke(Palette.accent, style: StrokeStyle(lineWidth: 0.9, lineJoin: .round))
          .frame(width: 58, height: 40)
      }
      .padding(.bottom, 26)

      Rectangle()
        .fill(Palette.accent.opacity(0.6))
        .frame(width: arch.width + 40, height: 0.8)
    }
    .frame(width: arch.width + 40, height: arch.height + 8)
  }

  private var bands: [(color: Color, inset: CGFloat)] {
    var inset: CGFloat = 0
    return constitution.ranked.map { dosha in
      defer { inset += bandDepth * constitution.share(of: dosha) }
      return (dosha.color, inset)
    }
  }
}

extension KeepsakeCard {
  /// Renders the card to an image for sharing.
  @MainActor
  static func image(for constitution: Constitution) -> UIImage? {
    let renderer = ImageRenderer(content: KeepsakeCard(constitution: constitution))
    renderer.scale = 3
    return renderer.uiImage
  }
}
