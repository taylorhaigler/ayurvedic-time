import SwiftUI

enum AppTab: CaseIterable, Hashable {
  case today, dosha, explore, reflection, profile

  var title: String {
    switch self {
    case .today: "Today"
    case .dosha: "Dosha"
    case .explore: "Explore"
    case .reflection: "Reflection"
    case .profile: "Profile"
    }
  }
}

/// The app's frame: five tabs, with the dosha evaluation living under Dosha.
struct AppRoot: View {
  @Environment(ReflectionStore.self) private var reflections
  @State private var tab: AppTab = .today
  @State private var path: [Route] = []
  @State private var isShowingSettings = false

  /// The evaluation and its reveal are focused moments, so the tab bar steps aside.
  private var showsTabBar: Bool { !(tab == .dosha && !path.isEmpty) }

  var body: some View {
    ZStack {
      switch tab {
      case .today:
        TodayView(onDiscover: { tab = .dosha }, onReflect: { tab = .reflection })
      case .dosha:
        ContentView(path: $path, isShowingSettings: $isShowingSettings)
      case .explore:
        DoshaPrimerView(showsDone: false)
      case .reflection:
        ReflectionView()
      case .profile:
        ProfileView(
          onOpenResult: { constitution in
            tab = .dosha
            path = [.result(constitution)]
          },
          onDiscover: { tab = .dosha; path = [] },
          onSettings: { isShowingSettings = true }
        )
      }
    }
    .safeAreaInset(edge: .bottom, spacing: 0) {
      if showsTabBar {
        AppTabBar(selection: $tab)
          .transition(.move(edge: .bottom).combined(with: .opacity))
      }
    }
    .animation(.easeInOut(duration: 0.35), value: showsTabBar)
    .tint(Palette.accent)
    .onShake { isShowingSettings = true }
    .sheet(isPresented: $isShowingSettings) {
      SettingsView(
        onPreview: { constitution in
          tab = .dosha
          path = [.result(constitution)]
        },
        onJump: { index in
          tab = .dosha
          path = [.evaluation(resuming: EvaluationProgress(index: index, answers: [:]))]
        }
      )
    }
  }
}

/// A quiet row of line icons along the bottom of the screen.
struct AppTabBar: View {
  @Binding var selection: AppTab

  var body: some View {
    VStack(spacing: 0) {
      Rectangle()
        .fill(Palette.line)
        .frame(height: 1)
      HStack(spacing: 0) {
        ForEach(AppTab.allCases, id: \.self) { tab in
          Button {
            selection = tab
          } label: {
            VStack(spacing: 5) {
              icon(tab)
                .frame(width: 28, height: 24)
              Text(tab.title)
                .font(.manrope(11, selection == tab ? .bold : .medium, relativeTo: .caption2))
            }
            .foregroundStyle(selection == tab ? Palette.accent : Palette.softInk.opacity(0.85))
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
            .padding(.bottom, 2)
            .contentShape(.rect)
          }
          .buttonStyle(.plain)
          .accessibilityLabel(tab.title)
          .accessibilityAddTraits(selection == tab ? .isSelected : [])
        }
      }
    }
    .background(Palette.cream.ignoresSafeArea(edges: .bottom))
  }

  @ViewBuilder
  private func icon(_ tab: AppTab) -> some View {
    switch tab {
    case .today: Image(systemName: "sun.max").font(.system(size: 21, weight: .light))
    case .dosha: Image(systemName: "drop").font(.system(size: 20, weight: .light))
    case .explore: LotusShape().stroke(style: StrokeStyle(lineWidth: 1.1, lineJoin: .round)).frame(width: 27, height: 18)
    case .reflection: Image(systemName: "book").font(.system(size: 19, weight: .light))
    case .profile: Image(systemName: "person").font(.system(size: 20, weight: .light))
    }
  }
}

/// A gathering of the person's energy check-ins.
struct ReflectionView: View {
  @Environment(ReflectionStore.self) private var store

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        Eyebrow("Reflection")
        Text("How your days have felt")
          .font(.fraunces(34, .medium, relativeTo: .largeTitle))
          .foregroundStyle(Palette.accent)
        if store.entries.isEmpty {
          Text("Each day you check in with your energy on Today, it gathers here, so you can begin to notice your own rhythms.")
            .font(.manrope(16, relativeTo: .body))
            .foregroundStyle(Palette.softInk)
            .lineSpacing(4)
        } else {
          VStack(spacing: 12) {
            ForEach(store.entries.reversed()) { entry in
              HStack(spacing: 14) {
                Circle()
                  .fill(entry.energy.color)
                  .frame(width: 40, height: 40)
                  .blur(radius: 4)
                VStack(alignment: .leading, spacing: 2) {
                  Text(entry.energy.name)
                    .font(.fraunces(19, relativeTo: .headline))
                    .foregroundStyle(Palette.ink)
                  Text([DayPhase(rawValue: entry.phase)?.name, Season(rawValue: entry.season)?.name].compactMap { $0 }.joined(separator: " · "))
                    .font(.manrope(13, relativeTo: .footnote))
                    .foregroundStyle(Palette.softInk)
                }
                Spacer()
                Text(entry.date, format: .dateTime.day().month(.abbreviated))
                  .font(.manrope(13, relativeTo: .footnote))
                  .foregroundStyle(Palette.softInk)
              }
              .padding(16)
              .background(Color.white.opacity(0.55), in: .rect(cornerRadius: 18, style: .continuous))
            }
          }
        }
      }
      .padding(24)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(Palette.cream.ignoresSafeArea())
  }
}

/// Your dosha at a glance, the way back into the evaluation, and the testing settings.
struct ProfileView: View {
  var onOpenResult: (Constitution) -> Void
  var onDiscover: () -> Void
  var onSettings: () -> Void

  @Environment(ReflectionStore.self) private var store

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 22) {
        Eyebrow("Profile")
        if let constitution = store.constitution {
          Text(constitution.title)
            .font(.fraunces(40, .medium, relativeTo: .largeTitle))
            .foregroundStyle(Palette.accent)
          Text(constitution.overview)
            .font(.manrope(16, relativeTo: .body))
            .foregroundStyle(Palette.softInk)
            .lineSpacing(5)
          Button("See your full result") { onOpenResult(constitution) }
            .buttonStyle(SoftButtonStyle())
          Button("Retake evaluation", action: onDiscover)
            .font(.manrope(15, .semibold, relativeTo: .subheadline))
            .foregroundStyle(Palette.accent)
        } else {
          Text("Your dosha is waiting to be discovered.")
            .font(.fraunces(28, .medium, relativeTo: .title))
            .foregroundStyle(Palette.accent)
          Button("Discover your dosha", action: onDiscover)
            .buttonStyle(SoftButtonStyle())
        }
        Button("Settings", systemImage: "slider.horizontal.3", action: onSettings)
          .font(.manrope(15, .semibold, relativeTo: .subheadline))
          .foregroundStyle(Palette.softInk)
          .padding(.top, 12)
      }
      .padding(24)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(Palette.cream.ignoresSafeArea())
  }
}
