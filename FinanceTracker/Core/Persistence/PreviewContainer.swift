import Foundation
import SwiftData

extension ModelContainer {
    /// An in-memory container for previews and tests (no data written to disk).
    @MainActor
    static func inMemory() -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        // swiftlint:disable:next force_try
        return try! ModelContainer(
            for: Transaction.self, Category.self, Budget.self,
            configurations: configuration
        )
    }

    /// In-memory container pre-populated with sample data for SwiftUI previews.
    @MainActor
    static func previewSeeded() -> ModelContainer {
        let container = inMemory()
        SampleData.seed(into: container.mainContext)
        return container
    }
}

enum SampleData {
    @MainActor
    static func seed(into context: ModelContext) {
        let food = Category(name: "Food", symbol: "fork.knife", colorHex: "#FF6B6B")
        let transport = Category(name: "Transport", symbol: "car.fill", colorHex: "#4E8CFF")
        let fun = Category(name: "Fun", symbol: "gamecontroller.fill", colorHex: "#2ECC71")
        [food, transport, fun].forEach { context.insert($0) }

        context.insert(Transaction(amount: 2500, note: "Salary", kind: .income))
        context.insert(Transaction(amount: 42, note: "Groceries", kind: .expense, category: food))
        context.insert(Transaction(amount: 15, note: "Bus pass", kind: .expense, category: transport))
        context.insert(Transaction(amount: 60, note: "Concert", kind: .expense, category: fun))

        context.insert(Budget(monthlyLimit: 300, category: food))
        context.insert(Budget(monthlyLimit: 100, category: transport))

        try? context.save()
    }
}
