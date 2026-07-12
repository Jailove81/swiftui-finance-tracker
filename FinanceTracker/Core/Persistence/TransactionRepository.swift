import Foundation
import SwiftData

/// Abstraction over persistence so view models depend on a protocol, not SwiftData.
/// This boundary is what keeps the app unit-testable without a live store.
protocol TransactionRepository {
    func add(_ transaction: Transaction) throws
    func delete(_ transaction: Transaction) throws
    func transactions(in interval: DateInterval) throws -> [Transaction]
    func all() throws -> [Transaction]
}

@MainActor
final class SwiftDataTransactionRepository: TransactionRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func add(_ transaction: Transaction) throws {
        context.insert(transaction)
        try context.save()
    }

    func delete(_ transaction: Transaction) throws {
        context.delete(transaction)
        try context.save()
    }

    func transactions(in interval: DateInterval) throws -> [Transaction] {
        let start = interval.start
        let end = interval.end
        let predicate = #Predicate<Transaction> { $0.date >= start && $0.date < end }
        let descriptor = FetchDescriptor<Transaction>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    func all() throws -> [Transaction] {
        try context.fetch(
            FetchDescriptor<Transaction>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        )
    }
}
