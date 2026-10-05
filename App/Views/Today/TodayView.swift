import SwiftUI

/// The daily home: where you are in the day and the year, a gentle invitation for this hour,
/// and — once your dosha is known — a quick check-in of how your energy feels.
struct TodayView: View {
  var onDiscover: () -> Void
  var onReflect: () -> Void
  var onProfile: () -> Void = {}

  @Environment(ReflectionStore.self) private var store
  @Environment(TuningSettings.self) private var settings
  @State private var now = Date.now
  @State private var obstacles: [CGRect] = []

  private var phase: DayPhase { DayPhase(rawValue: settings.phaseOverride) ?? .at(now) }
  private var season: Season { Season(rawValue: settings.seasonOverride) ?? .at(now) }

  var body: some View {
    ZStack(alignment: .top) {
      SeasonSky(phase: phase, season: season, obstacles: obstacles)
        .ignoresSafeArea()
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          header
          if let constitution = store.constitution, let dosha = constitution.dominant.first {
            doshaRow(constitution, lead: dosha).skyObstacle()
            momentCard(dosha).skyObstacle()
            EnergyCheckIn(phase: phase, season: season, onReflect: onReflect).skyObstacle()
          } else {
            Text(phase.invitation)
              .font(.fraunces(30, .medium, relativeTo: .title))
              .foregroundStyle(Palette.accent)
              .lineSpacing(2)
              .fixedSize(horizontal: false, vertical: true)
              .skyObstacle()
            discoverCard.skyObstacle()
          }
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 28)
      }
      .scrollBounceBehavior(.basedOnSize)
      .onPreferenceChange(SkyObstacleKey.self) { obstacles = $0 }
    }
    .overlay(alignment: .topTrailing) {
      // Profile lives quietly in the corner rather than in the tab bar.
      Button("Profile", systemImage: "person", action: onProfile)
        .labelStyle(.iconOnly)
        .font(.system(size: 17, weight: .light))
        .foregroundStyle(Palette.softInk)
        .frame(width: 40, height: 40)
        .background(.ultraThinMaterial, in: .circle)
        .padding(.trailing, 20)
        .padding(.top, 4)
    }
    .animation(.easeInOut(duration: 0.8), value: phase)
    .animation(.easeInOut(duration: 0.8), value: season)
    .task {
      // Keep the sky in step with the clock.
      while !Task.isCancelled {
        try? await Task.sleep(for: .seconds(60))
        now = .now
      }
    }
  }

  // MARK: Header

  private var header: some View {
    ZStack(alignment: .topLeading) {
      SkyOrb(phase: phase, diameter: LayoutScale.of(156))
        .frame(maxWidth: .infinity, alignment: .trailing)
        .offset(x: 22, y: (1 - phase.height) * 40)
      VStack(alignment: .leading, spacing: 14) {
        Text(phase.name.uppercased())
          .font(.manrope(26, .regular, relativeTo: .title))
          .tracking(5)
          .foregroundStyle(phase.ink)
        Rectangle()
          .fill(phase.ink.opacity(0.5))
          .frame(width: 72, height: 1)
        Text(phase.line)
          .font(.fraunces(19, relativeTo: .title3))
          .foregroundStyle(phase.ink.opacity(0.9))
          .lineSpacing(3)
          .frame(maxWidth: 170, alignment: .leading)
          .fixedSize(horizontal: false, vertical: true)
        Text(season.caption.uppercased())
          .font(.manrope(11, .semibold, relativeTo: .caption))
          .tracking(1.4)
          .foregroundStyle(Palette.softInk)
          .padding(.top, 4)
      }
      .skyObstacle()
      .padding(.top, 12)
    }
    .frame(minHeight: LayoutScale.of(228), alignment: .top)
    .accessibilityElement(children: .combine)
  }

  // MARK: With a dosha

  private func doshaRow(_ constitution: Constitution, lead: Dosha) -> some View {
    HStack(spacing: 16) {
      ZStack {
        ForEach(Array(constitution.dominant.enumerated()), id: \.element) { index, dosha in
          Circle()
            .fill(dosha.color.opacity(0.8))
            .frame(width: 56, height: 56)
            .blur(radius: 8)
            .offset(x: CGFloat(index) * 14 - CGFloat(constitution.dominant.count - 1) * 7)
        }
      }
      .frame(width: 76, height: 70)
      VStack(alignment: .leading, spacing: 2) {
        Text("YOUR DOSHA")
          .font(.manrope(11, .semibold, relativeTo: .caption))
          .tracking(1.4)
          .foregroundStyle(Palette.softInk)
        Text(constitution.title)
          .font(.fraunces(34, relativeTo: .largeTitle))
          .foregroundStyle(Palette.accent)
          .minimumScaleFactor(0.7)
          .lineLimit(1)
        Text(lead.profile.qualities.prefix(3).map(\.name).joined(separator: "  ·  "))
          .font(.manrope(15, relativeTo: .subheadline))
          .foregroundStyle(lead.deepColor.opacity(0.8))
      }
    }
    .accessibilityElement(children: .combine)
  }

  private func momentCard(_ dosha: Dosha) -> some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack {
        Text("IN THIS MOMENT")
          .font(.manrope(11, .semibold, relativeTo: .caption))
          .tracking(1.4)
          .foregroundStyle(Palette.softInk)
        Spacer()
        Text("\(phase.dosha.name) time")
          .font(.manrope(11, .semibold, relativeTo: .caption))
          .foregroundStyle(phase.dosha.deepColor)
          .padding(.horizontal, 10)
          .padding(.vertical, 4)
          .background(phase.dosha.tint(0.2), in: .capsule)
      }
      Text(phase.invitation)
        .font(.fraunces(18, relativeTo: .title3))
        .foregroundStyle(Palette.ink.opacity(0.85))
        .lineSpacing(3)
        .fixedSize(horizontal: false, vertical: true)
      Text(phase.note(for: dosha))
        .font(.manrope(14, relativeTo: .subheadline))
        .foregroundStyle(Palette.softInk)
        .lineSpacing(3)
        .fixedSize(horizontal: false, vertical: true)
    }
    .padding(20)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(Color.white.opacity(0.55), in: .rect(cornerRadius: 22, style: .continuous))
  }

  // MARK: Without a dosha

  private var discoverCard: some View {
    Button(action: onDiscover) {
      VStack(alignment: .leading, spacing: 18) {
        HStack {
          Text("DISCOVER YOUR DOSHA")
            .font(.manrope(12, .semibold, relativeTo: .caption))
            .tracking(1.6)
            .foregroundStyle(Palette.softInk)
          Spacer()
          Image(systemName: "arrow.right")
            .font(.system(size: 17, weight: .light))
            .foregroundStyle(Palette.accent)
        }
        HStack(spacing: -26) {
          ForEach(Dosha.allCases) { dosha in
            ZStack {
              Circle()
                .fill(dosha.color.opacity(0.75))
                .frame(width: 104, height: 104)
                .blur(radius: 12)
              Text(dosha.name)
                .font(.fraunces(18, relativeTo: .headline))
                .foregroundStyle(dosha.deepColor)
            }
          }
        }
        .frame(maxWidth: .infinity)
      }
      .padding(22)
      .background(Color.white.opacity(0.55), in: .rect(cornerRadius: 22, style: .continuous))
      .contentShape(.rect(cornerRadius: 22))
    }
    .buttonStyle(.plain)
    .accessibilityLabel("Discover your dosha")
  }
}

/// Five soft orbs for how your energy feels today; a choice leads gently into reflection.
struct EnergyCheckIn: View {
  var phase: DayPhase
  var season: Season
  var onReflect: () -> Void

  @Environment(ReflectionStore.self) private var store

  private var chosen: Energy? { store.today?.energy }

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text("HOW DOES YOUR ENERGY FEEL TODAY?")
        .font(.manrope(11, .semibold, relativeTo: .caption))
        .tracking(1.4)
        .foregroundStyle(Palette.softInk)
      HStack(spacing: 0) {
        ForEach(Energy.allCases) { energy in
          Button {
            withAnimation(.easeInOut(duration: 0.5)) {
              store.record(energy, phase: phase, season: season)
            }
          } label: {
            VStack(spacing: 10) {
              Circle()
                .fill(energy.color)
                .frame(width: 46, height: 46)
                .blur(radius: 5)
                .scaleEffect(chosen == energy ? 1.18 : 1)
              Text(energy.rawValue)
                .font(.manrope(13, chosen == energy ? .semibold : .regular, relativeTo: .footnote))
                .foregroundStyle(chosen == energy ? Palette.ink : Palette.softInk)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            }
            .opacity(chosen == nil || chosen == energy ? 1 : 0.5)
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
          }
          .buttonStyle(.plain)
          .accessibilityLabel(energy.name)
          .accessibilityAddTraits(chosen == energy ? .isSelected : [])
        }
      }
      if let chosen {
        VStack(alignment: .leading, spacing: 8) {
          Text("Feeling \(chosen.rawValue) this \(phase.name.lowercased()). Noticing is enough.")
            .font(.fraunces(16, .italic, relativeTo: .callout))
            .foregroundStyle(Palette.softInk)
            .fixedSize(horizontal: false, vertical: true)
          Button(action: onReflect) {
            Label("Reflect on it", systemImage: "arrow.right")
              .labelStyle(TrailingIconLabelStyle())
              .font(.manrope(15, .semibold, relativeTo: .subheadline))
              .foregroundStyle(Palette.accent)
          }
          .buttonStyle(.plain)
        }
        .transition(.opacity)
      }
    }
    .padding(22)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(Color.white.opacity(0.55), in: .rect(cornerRadius: 22, style: .continuous))
  }
}

/// Places a label's icon after its title, like an arrow pointing onward.
struct TrailingIconLabelStyle: LabelStyle {
  func makeBody(configuration: Configuration) -> some View {
    HStack(spacing: 6) {
      configuration.title
      configuration.icon
    }
  }
}

/// Collects the global frames of text and cards, so the season's particles can drift around them.
struct SkyObstacleKey: PreferenceKey {
  static var defaultValue: [CGRect] = []
  static func reduce(value: inout [CGRect], nextValue: () -> [CGRect]) {
    value.append(contentsOf: nextValue())
  }
}

extension View {
  /// Keeps the season's falling leaves, snow and petals from drifting over this view.
  func skyObstacle() -> some View {
    background {
      GeometryReader { proxy in
        Color.clear.preference(key: SkyObstacleKey.self, value: [proxy.frame(in: .global)])
      }
    }
  }
}
