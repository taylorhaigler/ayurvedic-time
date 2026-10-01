import Foundation

/// A daily Ayurvedic practice that helps bring a dosha back into balance.
struct Ritual: Identifiable, Hashable {
  var name: String
  var sanskrit: String?
  var detail: String
  var symbol: String

  var id: String { name }
}
