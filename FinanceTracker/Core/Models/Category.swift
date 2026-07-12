import Foundation
import SwiftData

@Model
final class Category {
    @Attribute(.unique) var id: UUID
    var name: String
    /// SF Symbol name used across the UI.
    var symbol: String
    var colorHex: String

    init(id: UUID = UUID(), name: String, symbol: String = "tag.fill", colorHex: String = "#4E8CFF") {
        self.id = id
        self.name = name
        self.symbol = symbol
        self.colorHex = colorHex
    }
}
