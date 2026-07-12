import XCTest
@testable import FinanceTracker

final class BudgetCalculatorTests: XCTestCase {
    private let allTime = DateInterval(start: .distantPast, end: .distantFuture)

    func testSpendAggregatesForCategoryAndExcludesIncome() {
        let food = Category(name: "Food")
        let result = BudgetCalculator.progress(
            budgets: [Budget(monthlyLimit: 100, category: food)],
            transactions: [
                Transaction(amount: 30, kind: .expense, category: food),
                Transaction(amount: 25, kind: .expense, category: food),
                Transaction(amount: 999, kind: .income, category: food)
            ],
            in: allTime
        )
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.spent, 55)
        XCTAssertFalse(result.first?.isOverBudget ?? true)
    }

    func testOverBudgetIsDetectedAndFractionClamped() {
        let fun = Category(name: "Fun")
        let result = BudgetCalculator.progress(
            budgets: [Budget(monthlyLimit: 50, category: fun)],
            transactions: [Transaction(amount: 75, kind: .expense, category: fun)],
            in: allTime
        )
        XCTAssertTrue(result.first?.isOverBudget ?? false)
        XCTAssertEqual(result.first?.remaining, 0)
        XCTAssertEqual(result.first?.fraction, 1)
    }

    func testTransactionsOutsideTheIntervalAreIgnored() {
        let food = Category(name: "Food")
        let lastYear = Calendar.current.date(byAdding: .year, value: -1, to: .now)!
        let thisMonth = Calendar.current.dateInterval(of: .month, for: .now)!
        let result = BudgetCalculator.progress(
            budgets: [Budget(monthlyLimit: 100, category: food)],
            transactions: [Transaction(amount: 40, date: lastYear, kind: .expense, category: food)],
            in: thisMonth
        )
        XCTAssertEqual(result.first?.spent, 0)
    }

    func testBudgetWithoutCategoryIsSkipped() {
        let result = BudgetCalculator.progress(
            budgets: [Budget(monthlyLimit: 100, category: nil)],
            transactions: [],
            in: allTime
        )
        XCTAssertTrue(result.isEmpty)
    }
}
