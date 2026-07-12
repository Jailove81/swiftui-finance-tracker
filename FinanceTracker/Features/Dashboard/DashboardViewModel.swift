import Foundation
import Observation

@Observable
@MainActor
final class DashboardViewModel {
    private let transactionsRepo: TransactionRepository
    private let budgetsRepo: BudgetRepository
    private let calendar: Calendar

    var month: Date = .now
    var totalSpent: Decimal = 0
    var totalIncome: Decimal = 0
    var byCategory: [CategorySpend] = []
    var recent: [Transaction] = []
    var budgetProgress: [BudgetProgress] = []
    var isLoading = false
    var errorMessage: String?

    init(
        transactions: TransactionRepository,
        budgets: BudgetRepository,
        calendar: Calendar = .current
    ) {
        self.transactionsRepo = transactions
        self.budgetsRepo = budgets
        self.calendar = calendar
    }

    var net: Decimal { totalIncome - totalSpent }

    var monthTitle: String {
        month.formatted(.dateTime.month(.wide).year())
    }

    func load() {
        isLoading = true
        defer { isLoading = false }
        do {
            let interval = calendar.dateInterval(of: .month, for: month)
                ?? DateInterval(start: month, duration: 0)
            let transactions = try transactionsRepo.transactions(in: interval)

            totalSpent = transactions.filter { $0.kind == .expense }.reduce(0) { $0 + $1.amount }
            totalIncome = transactions.filter { $0.kind == .income }.reduce(0) { $0 + $1.amount }
            byCategory = Self.aggregate(transactions)
            recent = Array(transactions.prefix(5))
            budgetProgress = BudgetCalculator.progress(
                budgets: try budgetsRepo.all(),
                transactions: transactions,
                in: interval
            )
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func changeMonth(by delta: Int) {
        guard let newMonth = calendar.date(byAdding: .month, value: delta, to: month) else { return }
        month = newMonth
        load()
    }

    /// Pure aggregation — unit-tested without a store.
    static func aggregate(_ transactions: [Transaction]) -> [CategorySpend] {
        let expenses = transactions.filter { $0.kind == .expense }
        let groups = Dictionary(grouping: expenses) { $0.category?.name ?? "Uncategorized" }
        return groups
            .map { CategorySpend(category: $0.key, amount: $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.amount > $1.amount }
    }
}

struct CategorySpend: Identifiable, Equatable {
    var id: String { category }
    let category: String
    let amount: Decimal

    var doubleValue: Double { NSDecimalNumber(decimal: amount).doubleValue }
}
