import Foundation
import FirebaseFirestore

struct Favourite: Identifiable, Hashable {
    let id: String
    let addedAt: Date

    init(id: String, data: [String: Any]) {
        self.id = id
        self.addedAt = (data["addedAt"] as? Timestamp)?.dateValue() ?? Date()
    }
}
