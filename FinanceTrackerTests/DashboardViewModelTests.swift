import XCTest
@testable import FinanceTracker

@MainActor
final class DashboardViewModelTests: XCTestCase {

    private final class InMemoryTransactionRepository: TransactionRepository {
        var storage: [Transaction] = []
        func add(_ transaction: Transaction) throws { storage.append(transaction) }
        func delete(_ transaction: Transaction) throws { storage.removeAll { $0.id == transaction.id } }
        func transactions(in interval: DateInterval) throws -> [Transaction] {
            storage.filter { interval.contains($0.date) }.sorted { $0.date > $1.date }
        }
        func all() throws -> [Transaction] { storage.sorted { $0.date > $1.date } }
    }

    private final class InMemoryBudgetRepository: BudgetRepository {
        var storage: [Budget] = []
        func all() throws -> [Budget] { storage }
        func add(_ budget: Budget) throws { storage.append(budget) }
        func delete(_ budget: Budget) throws { storage.removeAll { $0.id == budget.id } }
    }

    private func makeSUT(transactions: [Transaction] = [], budgets: [Budget] = []) -> DashboardViewModel {
        let transactions = InMemoryTransactionRepository(); transactions.storage = transactions
        let budgetRepo = InMemoryBudgetRepository(); budgetRepo.storage = budgets
        return DashboardViewModel(transactions: transactions, budgets: budgetRepo)
    }

    func testNetCombinesIncomeAndExpense() {
        let sut = makeSUT(transactions: [
            Transaction(amount: 100, kind: .income),
            Transaction(amount: 30, kind: .expense)
        ])
        sut.load()
        XCTAssertEqual(sut.totalIncome, 100)
        XCTAssertEqual(sut.totalSpent, 30)
        XCTAssertEqual(sut.net, 70)
    }

    func testAggregateGroupsByCategoryDescending() {
        let food = Category(name: "Food")
        let result = DashboardViewModel.aggregate([
            Transaction(amount: 10, kind: .expense, category: food),
            Transaction(amount: 15, kind: .expense, category: food),
            Transaction(amount: 5, kind: .expense)
        ])
        XCTAssertEqual(result.first?.category, "Food")
        XCTAssertEqual(result.first?.amount, 25)
        XCTAssertEqual(result.last?.category, "Uncategorized")
    }

    func testRecentIsCappedAtFive() {
        let transactions = (1...8).map { Transaction(amount: Decimal($0), kind: .expense) }
        let sut = makeSUT(transactions: transactions)
        sut.load()
        XCTAssertEqual(sut.recent.count, 5)
    }

    func testBudgetProgressIsComputedOnLoad() {
        let food = Category(name: "Food")
        let sut = makeSUT(
            transactions: [Transaction(amount: 40, kind: .expense, category: food)],
            budgets: [Budget(monthlyLimit: 100, category: food)]
        )
        sut.load()
        XCTAssertEqual(sut.budgetProgress.first?.spent, 40)
        XCTAssertEqual(sut.budgetProgress.first?.isOverBudget, false)
    }
}
