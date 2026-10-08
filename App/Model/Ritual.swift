import Foundation

/// A daily Āyurvedic practice that helps bring a dosha back into balance.
struct Ritual: Identifiable, Hashable {
  var name: String
  var sanskrit: String?
  var detail: String
  var symbol: String
  /// When in the day the practice is traditionally kept.
  var moment: Moment = .day

  enum Moment: CaseIterable {
    case morning, day, evening

    var title: String {
      switch self {
      case .morning: "Morning"
      case .day: "Through the day"
      case .evening: "Evening"
      }
    }
  }

  var id: String { name }
}
