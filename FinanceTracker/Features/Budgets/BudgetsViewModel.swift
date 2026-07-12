import Foundation
import Observation

@Observable
@MainActor
final class BudgetsViewModel {
    private let budgetsRepo: BudgetRepository
    private let transactionsRepo: TransactionRepository
    private let categoriesRepo: CategoryRepository
    private let calendar: Calendar

    var progress: [BudgetProgress] = []
    var budgets: [Budget] = []
    var categories: [Category] = []
    var errorMessage: String?

    init(
        budgets: BudgetRepository,
        transactions: TransactionRepository,
        categories: CategoryRepository,
        calendar: Calendar = .current
    ) {
        self.budgetsRepo = budgets
        self.transactionsRepo = transactions
        self.categoriesRepo = categories
        self.calendar = calendar
    }

    /// Categories that don't already have a budget — the only ones you can add.
    var availableCategories: [Category] {
        let budgeted = Set(budgets.compactMap { $0.category?.id })
        return categories.filter { !budgeted.contains($0.id) }
    }

    func load() {
        do {
            budgets = try budgetsRepo.all()
            categories = try categoriesRepo.all()
            let interval = calendar.dateInterval(of: .month, for: .now)
                ?? DateInterval(start: .now, duration: 0)
            let transactions = try transactionsRepo.transactions(in: interval)
            progress = BudgetCalculator.progress(budgets: budgets, transactions: transactions, in: interval)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func add(limit: Decimal, categoryID: UUID?) {
        guard let category = categories.first(where: { $0.id == categoryID }) else { return }
        do {
            try budgetsRepo.add(Budget(monthlyLimit: limit, category: category))
            load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ item: BudgetProgress) {
        guard let budget = budgets.first(where: { $0.id == item.id }) else { return }
        do {
            try budgetsRepo.delete(budget)
            load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
