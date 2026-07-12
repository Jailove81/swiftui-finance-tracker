import Foundation
import SwiftData

protocol BudgetRepository {
    func all() throws -> [Budget]
    func add(_ budget: Budget) throws
    func delete(_ budget: Budget) throws
}

@MainActor
final class SwiftDataBudgetRepository: BudgetRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func all() throws -> [Budget] {
        try context.fetch(FetchDescriptor<Budget>())
    }

    func add(_ budget: Budget) throws {
        context.insert(budget)
        try context.save()
    }

    func delete(_ budget: Budget) throws {
        context.delete(budget)
        try context.save()
    }
}
