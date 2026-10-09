import SwiftUI

/// A first welcome in three quiet pages: how Āyurveda reads time by its qualities, what this very
/// moment feels like, and that each person has a blend of their own. The sun (or the moon) rises
/// to where it is right now as the welcome opens. Tap anywhere to continue, or skip.
struct WelcomeView: View {
  /// Begin the dosha evaluation now.
  var onDiscover: () -> Void
  /// Go to Today, and let the evaluation unfold a question a day.
  var onToday: () -> Void

  @Environment(TuningSettings.self) private var settings
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var page = 0
  /// How far the sun has risen towards its place, from 0 to 1.
  @State private var rise = 0.0
  @State private var hasArrived = false

  private let pageCount = 2

  private var phase: DayPhase { DayPhase(rawValue: settings.phaseOverride) ?? .at() }
  private var hour: Double {
    if settings.phaseOverride >= 0 { return phase.representativeHour }
    let parts = Calendar.current.dateComponents([.hour, .minute], from: .now)
    return Double(parts.hour ?? 12) + Double(parts.minute ?? 0) / 60
  }
  private var ink: Color { phase.ink.mix(with: Palette.ink, by: 0.7) }
  private var isLast: Bool { page == pageCount - 1 }
  /// Once a way in is chosen, the words fade first and the sky melts into the page beneath.
  @State private var isLeaving = false
  /// Where the welcome is heading, so the sky can answer: the sun glides into Today, or the doshas bloom.
  @State private var exit: Exit?
  /// "What is a dosha?", opened from the word itself.
  @State private var isShowingPrimer = false

  private enum Exit { case today, discover }

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      // Skip, always within reach.
      HStack {
        Spacer()
        // Quiet, so it melts toward the sun, but always there.
        Button("Skip") { leave(to: .today) }
          .font(.manrope(15, relativeTo: .callout))
          // Quiet, but clear enough to read against the sun (WCAG AA, 4.5:1).
          .foregroundStyle(ink.opacity(0.8))
          .buttonStyle(.plain)
          .tapTarget()
          .accessibilityHint("Goes to Today")
      }
      .frame(height: 44)
      .padding(.horizontal, 28)
      .opacity(isLeaving ? 0 : 1)
      // Always drawn above the sun.
      .zIndex(1)

      // Today's arc, with the sun or moon rising to where it is now. It stays put between pages.
      SunPath(phase: phase, hour: hour, rise: rise)
        .frame(height: LayoutScale.of(exit == .today ? 196 : 130))
        .offset(y: exit == .today ? -44 : 0)
        .opacity(hasArrived ? (exit == .discover ? 0.3 : 0.9) : 0)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 16) {
        if let eyebrow { Eyebrow(eyebrow, size: 16) }
        headline
          .font(.fraunces(32, relativeTo: .title))
          .headlineInk()
          .lineSpacing(2)
          .fixedSize(horizontal: false, vertical: true)
        words
          .font(.manrope(17, relativeTo: .body))
          .foregroundStyle(ink.opacity(0.9))
          .lineSpacing(6)
          .fixedSize(horizontal: false, vertical: true)
          .tint(ink.opacity(0.9))
          .environment(\.openURL, OpenURLAction { _ in
            isShowingPrimer = true
            return .handled
          })
        // The second page's closing line, a little closer than a full paragraph break.
        if page == 1 {
          Text("Discover yours, then notice how the changing rhythms of time meet you.")
            .font(.manrope(17, relativeTo: .body))
            .foregroundStyle(ink.opacity(0.9))
            .lineSpacing(6)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 6)
        }
      }
      .padding(.horizontal, 28)
      .padding(.top, 12)
      .id(page)
      .transition(.opacity)
      .opacity(isLeaving ? 0 : 1)

      Group {
        if isLast {
          // The two ways in follow the words closely, so the page reads as one piece.
          choices
            .padding(.horizontal, 28)
            .padding(.top, 36)
            .transition(.opacity)
          Spacer(minLength: 24)
        } else {
          Spacer(minLength: 24)
          // The quiet instruction for moving on.
          Text("Tap to continue")
            .font(.manrope(15, relativeTo: .footnote))
            .foregroundStyle(ink.opacity(0.85))
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
        }
      }
      .opacity(isLeaving ? 0 : 1)
    }
    .padding(.top, 8)
    .padding(.bottom, 36)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .background { TodaySky(obstacles: []) }
    .overlay { if exit == .discover { DoshaBloom() } }
    .sheet(isPresented: $isShowingPrimer) { DoshaPrimerView() }
    .contentShape(.rect)
    .onTapGesture { advance() }
    // Swipe back to an earlier page, or on to the next.
    .simultaneousGesture(
      DragGesture(minimumDistance: 30)
        .onEnded { value in
          guard abs(value.translation.width) > abs(value.translation.height) * 1.5,
                abs(value.translation.width) > 50 else { return }
          value.translation.width > 0 ? goBack() : advance()
        }
    )
    .accessibilityElement(children: .contain)
    .accessibilityAction(named: "Continue") { advance() }
    .accessibilityAction(named: "Back") { goBack() }
    .onAppear {
      withAnimation(.easeOut(duration: 1)) { hasArrived = true }
      // The sun climbs its arc to the present moment.
      withAnimation(reduceMotion ? nil : .easeInOut(duration: 2.6).delay(0.3)) { rise = 1 }
    }
  }

  private func advance() {
    guard !isLast, !isLeaving else { return }
    // A slow crossfade between pages, the sky holding still behind.
    withAnimation(.easeInOut(duration: 0.8)) { page += 1 }
  }

  private func goBack() {
    guard page > 0, !isLeaving else { return }
    withAnimation(.easeInOut(duration: 0.8)) { page -= 1 }
  }

  /// Fades the words, then hands over to Today or the evaluation as the sky melts away.
  private func leave(to destination: Exit) {
    guard !isLeaving else { return }
    withAnimation(.easeInOut(duration: 0.9)) {
      isLeaving = true
      exit = destination
    }
    Task {
      try? await Task.sleep(for: .milliseconds(850))
      destination == .today ? onToday() : onDiscover()
    }
  }

  // MARK: Words

  /// Only the first page carries a small title; the others let the headline speak.
  private var eyebrow: String? {
    page == 0 ? "Welcome to Svara" : nil
  }

  private var headline: Text {
    switch page {
    case 0: Text("In Āyurveda, time is shaped by nature")
    default: Text("Notice what is unique to you")
    }
  }

  /// The second page's words, with "dosha" a gentle link to what a dosha is.
  private var dosha: AttributedString {
    var start = AttributedString("Āyurveda recognizes that the same qualities of nature come together uniquely in each person, known as a ")
    start.font = .manrope(17, relativeTo: .body)
    var word = AttributedString("dosha")
    word.font = .manrope(17, .medium, relativeTo: .body)
    word.link = URL(string: "svara://what-is-a-dosha")
    word.underlineStyle = Text.LineStyle(pattern: .dot, color: ink.opacity(0.5))
    var end = AttributedString(".")
    end.font = .manrope(17, relativeTo: .body)
    return start + word + end
  }

  private var words: Text {
    switch page {
    case 0:
      Text("Svara helps you explore the rhythms of the day and seasons, and notice how they shape your experience.")
    default:
      Text(dosha)
    }
  }

  // MARK: The two ways in

  private var choices: some View {
    let questions = QuizQuestion.evaluation.count
    return VStack(alignment: .leading, spacing: 12) {
      wayIn("Discover my dosha", "\(questions) questions · 5 minutes", hint: "Opens Discover your dosha") {
        leave(to: .discover)
      } mark: {
        LotusShape().stroke(style: StrokeStyle(lineWidth: 1.1, lineJoin: .round)).frame(width: 27, height: 18)
      }
      wayIn("Begin with Today", "One question a day", hint: "Goes to Today, with a question each day") {
        leave(to: .today)
      } mark: {
        Group {
          if phase.isMoon {
            MoonMark().stroke(style: StrokeStyle(lineWidth: 1.1, lineJoin: .round)).frame(width: 19, height: 19)
          } else {
            SunMark().stroke(style: StrokeStyle(lineWidth: 1.1, lineCap: .round)).frame(width: 24, height: 24)
          }
        }
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  /// One way in as a soft card: the tab's own mark, the choice, and what it asks of you.
  private func wayIn(_ title: String, _ detail: String, hint: String, action: @escaping () -> Void,
                     @ViewBuilder mark: () -> some View) -> some View {
    Button(action: action) {
      HStack(spacing: 16) {
        mark()
          .foregroundStyle(Palette.accent)
          .frame(width: 30)
        VStack(alignment: .leading, spacing: 3) {
          Text(title)
            .font(.fraunces(20, .italic, relativeTo: .title3))
            .foregroundStyle(Palette.accent)
          Text(detail)
            .font(.manrope(15, relativeTo: .subheadline))
            .foregroundStyle(ink.opacity(0.85))
            .lineLimit(1)
            .minimumScaleFactor(0.85)
        }
        Spacer(minLength: 8)
        Image(systemName: "arrow.right")
          .font(.system(size: 14, weight: .light))
          .foregroundStyle(Palette.accent)
      }
      .padding(.horizontal, 18)
      .padding(.vertical, 16)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
          // A faint veil, so the choices sit within the sky rather than on top of it.
          .fill(Color.white.opacity(0.14))
          .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
              .strokeBorder(Palette.ink.opacity(0.05), lineWidth: 0.75)
          }
      }
      .contentShape(.rect)
    }
    .buttonStyle(SoftPressStyle())
    .accessibilityHint(hint)
  }
}

/// Three dosha orbs blooming open, the sky's answer to beginning the evaluation.
private struct DoshaBloom: View {
  @State private var isOpen = false

  var body: some View {
    GeometryReader { proxy in
      let centre = CGPoint(x: proxy.size.width / 2, y: proxy.size.height * 0.45)
      let spread: CGFloat = isOpen ? 62 : 8
      ZStack {
        ForEach(Array([Dosha.pitta, .vata, .kapha].enumerated()), id: \.offset) { index, dosha in
          let angle = Angle.degrees(-90 + Double(index) * 120)
          Circle()
            .fill(dosha.color)
            .frame(width: 150, height: 150)
            .blur(radius: 18)
            .scaleEffect(isOpen ? 1 : 0.2)
            .opacity(isOpen ? 0.85 : 0)
            .position(x: centre.x + spread * cos(angle.radians), y: centre.y + spread * sin(angle.radians))
        }
      }
    }
    .allowsHitTesting(false)
    .accessibilityHidden(true)
    .onAppear { withAnimation(.easeOut(duration: 0.9)) { isOpen = true } }
  }
}
