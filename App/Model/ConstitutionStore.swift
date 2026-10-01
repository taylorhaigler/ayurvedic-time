import Foundation
import Observation

/// Remembers the most recent evaluation result across launches.
@Observable
final class ConstitutionStore {
  private static let key = "latestConstitution"

  private(set) var latest: Constitution?

  init() {
    if let data = UserDefaults.standard.data(forKey: Self.key) {
      latest = try? JSONDecoder().decode(Constitution.self, from: data)
    }
  }

  func save(_ constitution: Constitution) {
    latest = constitution
    if let data = try? JSONEncoder().encode(constitution) {
      UserDefaults.standard.set(data, forKey: Self.key)
    }
  }
}
