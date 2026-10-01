import SwiftUI

/// A row of rounded segments that fill gradually as the evaluation progresses.
struct SegmentedProgress: View {
  var progress: Double
  var segments = 7

  var body: some View {
    HStack(spacing: 4) {
      ForEach(0..<segments, id: \.self) { segment in
        let fill = min(max(progress * Double(segments) - Double(segment), 0), 1)
        Capsule()
          .strokeBorder(Palette.sage.opacity(0.35), lineWidth: 1)
          .background(alignment: .leading) {
            GeometryReader { proxy in
              Capsule()
                .fill(Palette.sage)
                .frame(width: proxy.size.width * fill)
            }
          }
          .clipShape(.capsule)
      }
    }
    .frame(height: 8)
    .animation(.smooth, value: progress)
    .accessibilityElement()
    .accessibilityLabel("Progress")
    .accessibilityValue(Text(progress, format: .percent.precision(.fractionLength(0))))
  }
}
