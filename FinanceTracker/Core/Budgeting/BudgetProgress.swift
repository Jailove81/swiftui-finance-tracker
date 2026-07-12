import Foundation

/// A view-ready snapshot of one budget's status for a period.
struct BudgetProgress: Identifiable, Equatable {
    let id: UUID
    let categoryName: String
    let symbol: String
    let colorHex: String
    let limit: Decimal
    let spent: Decimal

    var remaining: Decimal { max(limit - spent, 0) }
    var isOverBudget: Bool { spent > limit }

    /// Clamped 0...1 for progress bars; use `isOverBudget` to signal overflow.
    var fraction: Double {
        guard limit > 0 else { return 0 }
        let ratio = NSDecimalNumber(decimal: spent).doubleValue
            / NSDecimalNumber(decimal: limit).doubleValue
        return min(max(ratio, 0), 1)
    }
}

/// Pure computation of budget progress — no persistence, trivially unit-testable.
enum BudgetCalculator {
    static func progress(
        budgets: [Budget],
        transactions: [Transaction],
        in interval: DateInterval
    ) -> [BudgetProgress] {
        budgets.compactMap { budget in
            guard let category = budget.category else { return nil }
            let spent = transactions
                .filter { transaction in
                    transaction.kind == .expense
                        && transaction.category?.id == category.id
                        && interval.contains(transaction.date)
                }
                .reduce(Decimal(0)) { $0 + $1.amount }

            return BudgetProgress(
                id: budget.id,
                categoryName: category.name,
                symbol: category.symbol,
                colorHex: category.colorHex,
                limit: budget.monthlyLimit,
                spent: spent
            )
        }
        .sorted { $0.categoryName < $1.categoryName }
    }
}
