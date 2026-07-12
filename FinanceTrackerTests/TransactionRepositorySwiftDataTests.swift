import XCTest
import SwiftData
@testable import FinanceTracker

@MainActor
final class TransactionRepositorySwiftDataTests: XCTestCase {
    private func makeRepository() -> SwiftDataTransactionRepository {
        let container = ModelContainer.inMemory()
        return SwiftDataTransactionRepository(context: container.mainContext)
    }

    func testAddThenFetchAll() throws {
        let repo = makeRepository()
        try repo.add(Transaction(amount: 10, kind: .expense))
        try repo.add(Transaction(amount: 20, kind: .income))
        XCTAssertEqual(try repo.all().count, 2)
    }

    func testDeleteRemovesTransaction() throws {
        let repo = makeRepository()
        let transaction = Transaction(amount: 10, kind: .expense)
        try repo.add(transaction)
        try repo.delete(transaction)
        XCTAssertTrue(try repo.all().isEmpty)
    }

    func testFetchByIntervalFiltersByDate() throws {
        let repo = makeRepository()
        let now = Date.now
        let lastYear = Calendar.current.date(byAdding: .year, value: -1, to: now)!
        try repo.add(Transaction(amount: 10, date: now, kind: .expense))
        try repo.add(Transaction(amount: 20, date: lastYear, kind: .expense))

        let thisMonth = Calendar.current.dateInterval(of: .month, for: now)!
        let results = try repo.transactions(in: thisMonth)

        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.amount, 10)
    }
}
