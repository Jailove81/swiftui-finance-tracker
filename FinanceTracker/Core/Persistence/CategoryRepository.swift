import Foundation
import SwiftData

protocol CategoryRepository {
    func all() throws -> [Category]
    func add(_ category: Category) throws
    func seedDefaultsIfEmpty() throws
}

@MainActor
final class SwiftDataCategoryRepository: CategoryRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func all() throws -> [Category] {
        try context.fetch(FetchDescriptor<Category>(sortBy: [SortDescriptor(\.name)]))
    }

    func add(_ category: Category) throws {
        context.insert(category)
        try context.save()
    }

    func seedDefaultsIfEmpty() throws {
        let existing = try context.fetch(FetchDescriptor<Category>())
        guard existing.isEmpty else { return }
        for category in Category.defaults {
            context.insert(category)
        }
        try context.save()
    }
}

extension Category {
    /// Seeded on first launch so the app is usable immediately.
    static var defaults: [Category] {
        [
            Category(name: "Food", symbol: "fork.knife", colorHex: "#FF6B6B"),
            Category(name: "Transport", symbol: "car.fill", colorHex: "#4E8CFF"),
            Category(name: "Shopping", symbol: "bag.fill", colorHex: "#8E7CFF"),
            Category(name: "Bills", symbol: "bolt.fill", colorHex: "#F4A261"),
            Category(name: "Fun", symbol: "gamecontroller.fill", colorHex: "#2ECC71")
        ]
    }
}
